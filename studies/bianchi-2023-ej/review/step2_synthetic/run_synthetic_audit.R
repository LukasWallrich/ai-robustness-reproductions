#!/usr/bin/env Rscript
# Synthetic executability audit for Bianchi, Giorcelli & Martino (2023) Tier 1 plan
# Builds synthetic data strictly from dossier/schema_summary.md and intake/codebook/stata_variables.md
# and executes every specification, contrast, gate, reported cell, and fallback once.

suppressPackageStartupMessages({
  library(haven)
  library(data.table)
  library(fixest)
  library(jsonlite)
})

set.seed(20261208L)
out_dir <- "review/step2_synthetic"
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

cat("=== Environment Check ===\n")
cat("R:", as.character(getRversion()), "\n")
cat("fixest:", as.character(packageVersion("fixest")), "\n")
cat("data.table:", as.character(packageVersion("data.table")), "\n")
cat("haven:", as.character(packageVersion("haven")), "\n")
cat("CPU threads (fixest default):", getFixest_nthreads(), "\n\n")

# ------------------------------------------------------------------------------
# Helper functions matching plan conventions
# ------------------------------------------------------------------------------
ssc_stata <- ssc(K.adj = TRUE, K.fixef = "nonnested", G.adj = TRUE, t.df = "min")

# Test fixef.rm argument options in fixest 0.14.2
cat("=== Testing fixef.rm and ssc argument aliases ===\n")
dt_tiny <- data.table(y = rnorm(20), x = rnorm(20), fe = rep(1:10, each = 2), cl = rep(1:5, each = 4))
for (opt in c("singleton", "singletons", "perfect_fit")) {
  res <- tryCatch({
    feols(y ~ x | fe, data = dt_tiny, cluster = ~cl, fixef.rm = opt, ssc = ssc_stata)
    "OK"
  }, error = function(e) paste("ERROR:", conditionMessage(e)))
  cat(sprintf("  fixef.rm = '%s': %s\n", opt, res))
}

# Stata xtile equivalent (R quantile type = 2, category k if c(k-1) < x <= c(k))
stata_xtile <- function(x, n) {
  out <- rep(NA_integer_, length(x))
  ok <- !is.na(x)
  xv <- x[ok]
  probs <- seq(1, n - 1) / n
  cuts <- as.numeric(quantile(xv, probs = probs, type = 2, names = FALSE))
  # Category 1: x <= cuts[1]; category k: cuts[k-1] < x <= cuts[k]; category n: x > cuts[n-1]
  cat_idx <- rep(1L, length(xv))
  for (c_val in cuts) {
    cat_idx <- cat_idx + as.integer(xv > c_val)
  }
  out[ok] <- cat_idx
  out
}

# Linear contrast with clustered VCOV and t-distribution on G - 1 df
lincom_t <- function(fit, vcov_mat, w, level = 0.95, df = NULL) {
  b <- coef(fit)
  nm <- names(w)
  if (!all(nm %in% names(b)) || any(is.na(b[nm]))) {
    return(list(est = NA_real_, se = NA_real_, lo = NA_real_, hi = NA_real_, ok = FALSE))
  }
  bv <- b[nm]
  Vv <- vcov_mat[nm, nm, drop = FALSE]
  est <- sum(w * bv)
  v <- as.numeric(t(w) %*% Vv %*% w)
  if (!is.finite(v) || v <= 0) {
    return(list(est = est, se = NA_real_, lo = NA_real_, hi = NA_real_, ok = FALSE))
  }
  se <- sqrt(v)
  if (is.null(df)) {
    # extract G - 1 from fixest
    df <- degrees_freedom(fit, type = "t", vcov = vcov_mat)
  }
  crit <- qt(1 - (1 - level) / 2, df = df)
  list(est = est, se = se, lo = est - crit * se, hi = est + crit * se, df = df, ok = TRUE)
}

# Minimal interpolation repair for impossible values (T1-02 / T1-06 F1)
interp_impossible <- function(dt, col, bad_fn) {
  x <- copy(dt[[col]])
  yr <- dt$year
  pc <- dt$pro_com
  bad <- !is.na(x) & bad_fn(x)
  n_bad <- sum(bad)
  if (n_bad == 0L) return(list(values = x, n_bad = 0L, n_repaired = 0L, n_nodonor = 0L))
  bad_pcs <- unique(pc[bad])
  n_rep <- 0L
  n_no <- 0L
  for (p in bad_pcs) {
    idx <- which(pc == p)
    ord <- idx[order(yr[idx])]
    vals <- x[ord]
    yrs <- yr[ord]
    is_b <- !is.na(vals) & bad_fn(vals)
    valid <- !is.na(vals) & !bad_fn(vals)
    if (!any(valid)) {
      vals[is_b] <- NA_real_
      n_no <- n_no + sum(is_b)
    } else if (sum(valid) == 1L) {
      vals[is_b] <- vals[valid][1L]
      n_rep <- n_rep + sum(is_b)
    } else {
      vals[is_b] <- approx(x = yrs[valid], y = vals[valid], xout = yrs[is_b], rule = 2)$y
      n_rep <- n_rep + sum(is_b)
    }
    x[ord] <- vals
  }
  list(values = x, n_bad = n_bad, n_repaired = n_rep, n_nodonor = n_no)
}

# ------------------------------------------------------------------------------
# 1. Build small synthetic datasets matching schema_summary.md
# ------------------------------------------------------------------------------
build_synthetic <- function(n_pairs = 60L, n_reg = 4L, n_pro = 16L, seed = 20261208L) {
  set.seed(seed)
  # ~4 treated + ~3 control neighbours per pair, plus unmatched + capitals
  muni_list <- list()
  pro_com_id <- 1000L
  for (p in seq_len(n_pairs)) {
    pair_code <- 10000L + p
    reg_t <- ((p - 1L) %% n_reg) + 1L
    pro_t <- ((p - 1L) %% n_pro) + 1L
    # Control seed can be in same or different province within region
    pro_c <- if (runif(1) < 0.6) pro_t else ((pro_t) %% n_pro) + 1L
    reg_c <- ((pro_c - 1L) %% n_reg) + 1L
    n_t <- sample(3:5, 1L)
    n_c <- sample(2:4, 1L)
    for (k in seq_len(n_t)) {
      pro_com_id <- pro_com_id + 1L
      muni_list[[length(muni_list) + 1L]] <- data.table(
        pro_com = pro_com_id, cod_reg = reg_t, cod_pro = pro_t, capoluogo = 0L,
        layer1_matched_bomb = 1L, layer1_matched_nobomb = 0L,
        layer1_matched_layer1 = as.integer(k <= 2L),
        pro_com_bombed_layer_match = pair_code
      )
    }
    for (k in seq_len(n_c)) {
      pro_com_id <- pro_com_id + 1L
      muni_list[[length(muni_list) + 1L]] <- data.table(
        pro_com = pro_com_id, cod_reg = reg_c, cod_pro = pro_c, capoluogo = 0L,
        layer1_matched_bomb = 0L, layer1_matched_nobomb = 1L,
        layer1_matched_layer1 = as.integer(k <= 2L),
        pro_com_bombed_layer_match = pair_code
      )
    }
  }
  # Add unmatched non-capitals and capitals
  for (k in seq_len(40L)) {
    pro_com_id <- pro_com_id + 1L
    reg_u <- ((k - 1L) %% n_reg) + 1L
    pro_u <- ((k - 1L) %% n_pro) + 1L
    muni_list[[length(muni_list) + 1L]] <- data.table(
      pro_com = pro_com_id, cod_reg = reg_u, cod_pro = pro_u,
      capoluogo = as.integer(k <= 8L),
      layer1_matched_bomb = 0L, layer1_matched_nobomb = 0L,
      layer1_matched_layer1 = 0L,
      pro_com_bombed_layer_match = NA_integer_
    )
  }
  muni <- rbindlist(muni_list)
  M <- nrow(muni)
  # Time-invariant municipal covariates
  muni[, pop_1991 := round(exp(rnorm(M, 7.6, 1.2)))]
  muni[pop_1991 < 30, pop_1991 := 30]
  # Ensure some municipalities > 15,000 for runoff threshold diagnostic
  big_idx <- sample(which(muni$capoluogo == 0L & (muni$layer1_matched_bomb == 1L | muni$layer1_matched_nobomb == 1L)),
                    max(12L, round(M * 0.06)))
  muni[big_idx, pop_1991 := round(runif(.N, 16000, 65000))]
  muni[, superficie_1991 := round(exp(rnorm(M, 3.0, 0.9)), 2)]
  muni[, altitudine_minima := sample(0:1200, M, replace = TRUE)]
  muni[, rural := rbinom(M, 1L, 0.65)]
  muni[, urban := 1L - rural]
  muni[, litorale := rbinom(M, 1L, 0.08)]
  muni[, pop_dec := stata_xtile(pop_1991, 10L)]
  muni[, alt_dec := stata_xtile(altitudine_minima, 10L)]
  muni[, lat := runif(M, 37, 46)]
  muni[, lng := runif(M, 7, 17)]
  # ~1.5% missing coordinates, ~1.5% missing rural/pop_dec/alt_dec
  muni[sample(M, max(1L, round(0.015 * M))), `:=`(lat = NA_real_, lng = NA_real_)]
  muni[sample(M, max(1L, round(0.01 * M))), rural := NA_integer_]
  muni[sample(M, max(1L, round(0.005 * M))), pop_dec := NA_integer_]
  muni[sample(M, max(1L, round(0.005 * M))), alt_dec := NA_integer_]
  # Political competition vars (mean_term in [1.0, 2.5], include 1.0 and >= 2.0 in both arms)
  muni[, mean_term := sample(c(1.0, 1.25, 1.5, 1.75, 2.0, 2.25, 2.5), M, replace = TRUE,
                             prob = c(0.20, 0.15, 0.20, 0.15, 0.15, 0.10, 0.05))]
  muni[sample(M, max(1L, round(0.04 * M))), mean_term := NA_real_]
  muni[, tot_runoff_post := fifelse(pop_1991 > 15000, rpois(M, 1.5), 0L)]
  muni[is.na(mean_term), tot_runoff_post := NA_integer_]
  muni[, numero_confinanti := sample(2:15, M, replace = TRUE)]
  muni[, contr_15_all := round(runif(M, 45, 95), 2)]
  muni[, giovani_con_figli_91 := round(runif(M, 5, 40), 2)]
  muni[sample(M, max(1L, round(0.03 * M))), giovani_con_figli_91 := NA_real_]

  # --- balance_sheets (1990-2010, 21 years) ---
  bs_years <- 1990:2010
  bs <- muni[rep(seq_len(M), each = length(bs_years))]
  bs[, year := rep(bs_years, times = M)]
  bs[, post := as.integer(year >= 1993L)]
  bs[, layer1_match_post := layer1_matched_bomb * post]
  bs[, region_year := as.integer(factor(paste(cod_reg, year, sep = "_")))]
  bs[, province_year := as.integer(factor(paste(cod_pro, year, sep = "_")))]
  bs[, alt_year := fifelse(is.na(alt_dec), NA_integer_, as.integer(factor(paste(alt_dec, year, sep = "_"))))]
  bs[, rural_year := fifelse(is.na(rural), NA_integer_, as.integer(factor(paste(rural, year, sep = "_"))))]
  bs[, pop_year := fifelse(is.na(pop_dec), NA_integer_, as.integer(factor(paste(pop_dec, year, sep = "_"))))]

  # Panel A outcomes
  bs[, rev_tributi_tot_cap := 150 + 12 * layer1_match_post + 0.001 * pop_1991 + rnorm(.N, 0, 25)]
  bs[, rev_trasferimenti_tot_cap := 500 - 18 * layer1_match_post + rnorm(.N, 0, 35)]
  bs[, rev_tot_cap := 1600 - 50 * layer1_match_post + rnorm(.N, 0, 150)]
  bs[, spe_tot_cap := 1600 - 50 * layer1_match_post + rnorm(.N, 0, 150)]
  bs[, deficit_cap := rnorm(.N, 0, 20)]

  # Panel C controls & outcomes (1998-2010 only)
  bs[, popolazione_residente := fifelse(year >= 1998L, pop_1991 * (1 + rnorm(.N, 0.02, 0.03)), NA_real_)]
  bs[, superficie_ha := fifelse(year >= 1998L, superficie_1991 * 100, NA_real_)]
  # Inject impossible values into matched non-capital sample!
  cand_bad <- which(bs$year >= 1998L & bs$capoluogo == 0L & (bs$layer1_matched_bomb == 1L | bs$layer1_matched_nobomb == 1L))
  bs[cand_bad[1L], `:=`(popolazione_residente = 3.120701e+09, superficie_ha = 3.120701e+09)]
  bs[cand_bad[2L], popolazione_residente := 0]
  bs[cand_bad[3L], superficie_ha := 0]

  bs[, have_asilo := fifelse(year >= 1998L, rbinom(.N, 1L, plogis(0.3 + 0.2 * layer1_matched_bomb + 0.0001 * pop_1991)), NA_integer_)]
  bs[, share_asilo := fifelse(year >= 1998L, pmax(0, 0.9 + 0.18 * layer1_matched_bomb + rnorm(.N, 0, 0.5)), NA_real_)]
  # strutture_asilo observed for ~60% of 1998-2010 rows, high zero share
  obs_str <- bs$year >= 1998L & runif(nrow(bs)) < 0.62
  bs[, strutture_asilo := fifelse(obs_str, pmin(7L, rpois(.N, exp(-1.1 + 0.2 * layer1_matched_bomb + 0.00003 * pop_1991))), NA_integer_)]
  bs[, share_spe_servizi := fifelse(year >= 1998L, 54 + 1.2 * layer1_matched_bomb + rnorm(.N, 0, 8), NA_real_)]
  bs[, have_econ_dev := fifelse(year >= 1998L, rbinom(.N, 1L, plogis(0.4 + 0.25 * layer1_matched_bomb)), NA_integer_)]
  bs[, have_infraction := fifelse(year >= 2000L, rbinom(.N, 1L, 0.5), NA_integer_)]
  bs[, share_sociale := fifelse(year >= 1998L, pmax(0, 8 + 0.5 * layer1_matched_bomb + rnorm(.N, 0, 3)), NA_real_)]

  # Political competition in balance sheets (Table A10)
  bs[, term := fifelse(year >= 1995L, sample(1:3, .N, replace = TRUE, prob = c(0.75, 0.24, 0.01)), NA_integer_)]
  bs[, term_l1 := term * layer1_matched_bomb]
  bs[, runoff := fifelse(year >= 1995L, fifelse(pop_1991 > 15000, rbinom(.N, 1L, 0.4), 0L), NA_integer_)]
  bs[, runoff_l1 := runoff * layer1_matched_bomb]
  bs[, numero_confinanti_l1 := numero_confinanti * layer1_matched_bomb]
  bs[, contr_15_all_l1 := contr_15_all * layer1_matched_bomb]

  # Drop lat/lng from balance_sheets (not in real balance_sheets.dta)
  bs[, `:=`(lat = NULL, lng = NULL)]

  # --- census_asc (1971, 1981, 1991, 2001, 2011) ---
  asc_years <- c(1971L, 1981L, 1991L, 2001L, 2011L)
  asc <- muni[rep(seq_len(M), each = length(asc_years))]
  asc[, year := rep(asc_years, times = M)]
  asc[, post := as.integer(year >= 2001L)]
  asc[, layer1_match_post := layer1_matched_bomb * post]
  asc[, region_year := as.integer(factor(paste(cod_reg, year, sep = "_")))]
  asc[, province_year := as.integer(factor(paste(cod_pro, year, sep = "_")))]
  asc[, bombed_match_year := fifelse(is.na(pro_com_bombed_layer_match), NA_integer_,
                                     as.integer(factor(paste(pro_com_bombed_layer_match, year, sep = "_"))))]
  asc[, alt_year := fifelse(is.na(alt_dec), NA_integer_, as.integer(factor(paste(alt_dec, year, sep = "_"))))]
  asc[, rural_year := fifelse(is.na(rural), NA_integer_, as.integer(factor(paste(rural, year, sep = "_"))))]
  asc[, pop_year := fifelse(is.na(pop_dec), NA_integer_, as.integer(factor(paste(pop_dec, year, sep = "_"))))]
  asc[, pop_residente := round(pop_1991 * (1 + 0.05 * (year - 1991) / 10))]
  asc[, superficie_census := superficie_1991]
  # Nursery variables observed 1991, 2001, 2011; iscritti_nido_2 is non-integer float with ~13% zeros
  asc[, sotto_3 := fifelse(year >= 1981L, pmax(0L, round(pop_residente * runif(.N, 0.015, 0.04))), NA_integer_)]
  z_s3_cand <- which(asc$year >= 1991L)
  asc[sample(z_s3_cand, max(1L, round(0.005 * length(z_s3_cand)))), sotto_3 := 0L]
  raw_pup <- exp(log(pmax(1, asc$pop_residente)) - 5.2 + 0.2 * asc$layer1_match_post + rnorm(nrow(asc), 0, 0.5))
  zero_mask <- runif(nrow(asc)) < 0.13
  asc[, iscritti_nido_2 := fifelse(year >= 1991L, fifelse(zero_mask, 0.0, round(raw_pup, 2)), NA_real_)]
  asc[, ihs_iscritti := asinh(iscritti_nido_2)]
  asc[, share_iscritti_2 := fifelse(year >= 1991L & sotto_3 > 0, 100 * iscritti_nido_2 / sotto_3, NA_real_)]
  # Inject a few >100% impossible shares
  ok_sh <- which(!is.na(asc$share_iscritti_2) & asc$capoluogo == 0L & (asc$layer1_matched_bomb == 1L | asc$layer1_matched_nobomb == 1L))
  asc[ok_sh[1:3], share_iscritti_2 := c(150.0, 220.0, 400.0)]
  asc[, iscritti_2_cap := fifelse(year >= 1991L, 100 * iscritti_nido_2 / pop_residente, NA_real_)]
  asc[, share_sotto_3 := fifelse(year >= 1981L, 100 * sotto_3 / pop_residente, NA_real_)]
  asc[, pop_straniera := fifelse(year >= 1991L, rpois(.N, pmax(1, 0.02 * pop_residente)), NA_integer_)]
  # Table A10 census political vars
  asc[, mean_term_post := mean_term * post]
  asc[, l1_mean_term_post := layer1_matched_bomb * mean_term * post]
  asc[, tot_runoff_post := tot_runoff_post * post]
  asc[, l1_tot_runoff_post := layer1_matched_bomb * tot_runoff_post]
  asc[, numero_confinanti_post := numero_confinanti * post]
  asc[, l1_numero_confinanti_post := layer1_matched_bomb * numero_confinanti * post]
  asc[, contr_15_all_post := contr_15_all * post]
  asc[, l1_contr_15_all_post := layer1_matched_bomb * contr_15_all * post]
  # Remove layer1_matched_layer1 and lat/lng from census_asc to mirror real schema!
  asc[, `:=`(layer1_matched_layer1 = NULL, lat = NULL, lng = NULL)]

  # --- census_8mila (1951-2011, 7 waves) ---
  c8_years <- c(1951L, 1961L, 1971L, 1981L, 1991L, 2001L, 2011L)
  c8 <- muni[rep(seq_len(M), each = length(c8_years))]
  c8[, year := rep(c8_years, times = M)]
  c8[, post := as.integer(year >= 2001L)]
  c8[, layer1_match_post := layer1_matched_bomb * post]
  for (i in seq_along(c8_years)) {
    yr <- c8_years[i]
    c8[, (paste0("yd", i)) := as.integer(year == yr)]
    c8[, (paste0("layer1_matched_bomb_", yr)) := as.integer(layer1_matched_bomb == 1L & year == yr)]
  }
  c8[, region_year := as.integer(factor(paste(cod_reg, year, sep = "_")))]
  c8[, province_year := as.integer(factor(paste(cod_pro, year, sep = "_")))]
  c8[, bombed_match_year := fifelse(is.na(pro_com_bombed_layer_match), NA_integer_,
                                    as.integer(factor(paste(pro_com_bombed_layer_match, year, sep = "_"))))]
  c8[, alt_year := fifelse(is.na(alt_dec), NA_integer_, as.integer(factor(paste(alt_dec, year, sep = "_"))))]
  c8[, rural_year := fifelse(is.na(rural), NA_integer_, as.integer(factor(paste(rural, year, sep = "_"))))]
  c8[, pop_year := fifelse(is.na(pop_dec), NA_integer_, as.integer(factor(paste(pop_dec, year, sep = "_"))))]
  c8[, popolazione_residente := round(pop_1991 * (1 + 0.04 * (year - 1991) / 10))]
  c8[, pop_residente := pop_1991]
  c8[, giovani_con_figli := fifelse(year >= 1991L, giovani_con_figli_91, NA_real_)]
  # Labour counts (positive, right-skewed)
  trend_f <- 0.12 + 0.015 * (c8$year - 1951) / 10
  c8[, attivi_f := pmax(1, round(popolazione_residente * trend_f * exp(0.05 * layer1_matched_bomb_2001 + 0.07 * layer1_matched_bomb_2011 + rnorm(.N, 0, 0.08))))]
  c8[, occupati_f := pmax(1, round(attivi_f * runif(.N, 0.85, 0.96)))]
  c8[, attivi_m := pmax(7, round(popolazione_residente * 0.28 * exp(rnorm(.N, 0, 0.05))))]
  c8[, occupati_m := pmax(7, round(attivi_m * runif(.N, 0.90, 0.97)))]
  c8[, diff_m_f_attivi := attivi_m - attivi_f]
  c8[, diff_m_f_occupati := occupati_m - occupati_f]
  c8[, cap_attivi_f := pmin(100, pmax(1, 100 * attivi_f / (0.33 * popolazione_residente)))]
  c8[, cap_occupati_f := pmin(100, pmax(1, 100 * occupati_f / (0.33 * popolazione_residente)))]

  list(balance_sheets = bs, census_asc = asc, census_8mila = c8)
}

cat("\n=== Building and Writing/Reading Small Synthetic .dta Files ===\n")
t0 <- proc.time()
syn <- build_synthetic(n_pairs = 60L, n_reg = 4L, n_pro = 16L)
write_dta(syn$balance_sheets, file.path(out_dir, "balance_sheets.dta"))
write_dta(syn$census_asc, file.path(out_dir, "census_asc.dta"))
write_dta(syn$census_8mila, file.path(out_dir, "census_8mila.dta"))

bs <- as.data.table(read_dta(file.path(out_dir, "balance_sheets.dta")))
asc <- as.data.table(read_dta(file.path(out_dir, "census_asc.dta")))
c8 <- as.data.table(read_dta(file.path(out_dir, "census_8mila.dta")))
cat(sprintf("Synthetic DTA round-trip OK in %.2fs | bs=%d, asc=%d, c8=%d\n",
            (proc.time() - t0)[["elapsed"]], nrow(bs), nrow(asc), nrow(c8)))

# Apply common sample rules
bs_s <- bs[capoluogo != 1 & (layer1_matched_bomb == 1 | layer1_matched_nobomb == 1) & year <= 2010]
asc_s <- asc[capoluogo != 1 & (layer1_matched_bomb == 1 | layer1_matched_nobomb == 1)]
c8_s <- c8[capoluogo != 1 & (layer1_matched_bomb == 1 | layer1_matched_nobomb == 1)]

# Construct seed_id and merge coords / 1991 controls
make_seed <- function(dt) {
  dt[, seed_id := fifelse(is.na(pro_com_bombed_layer_match),
                          paste0("singleton_", pro_com),
                          paste0(pro_com_bombed_layer_match, "_", layer1_matched_bomb))]
}
make_seed(bs_s); make_seed(asc_s); make_seed(c8_s)

coords <- unique(c8[, .(pro_com, lat, lng)])
bs_s <- merge(bs_s, coords, by = "pro_com", all.x = TRUE)
asc_s <- merge(asc_s, coords, by = "pro_com", all.x = TRUE)

c91_asc <- asc[year == 1991, .(pro_com, pop_residente_1991 = pop_residente,
                               superficie_census_1991 = superficie_census,
                               iscritti_nido_2_1991 = iscritti_nido_2)]
c91_asc[, has_iscritti_1991 := as.integer(!is.na(iscritti_nido_2_1991) & iscritti_nido_2_1991 > 0)]
pre_spe <- bs[year %in% 1990:1992, .(spe_tot_cap_pre = mean(spe_tot_cap, na.rm = TRUE)), by = pro_com]
bs_s <- merge(bs_s, c91_asc, by = "pro_com", all.x = TRUE)
bs_s <- merge(bs_s, pre_spe, by = "pro_com", all.x = TRUE)
asc_s <- merge(asc_s, unique(c8[, .(pro_com, layer1_matched_layer1)]), by = "pro_com", all.x = TRUE)
asc_s <- merge(asc_s, c91_asc[, .(pro_com, pop_residente_1991)], by = "pro_com", all.x = TRUE)

timings <- list()
time_it <- function(name, expr) {
  t_start <- proc.time()[["elapsed"]]
  val <- force(expr)
  dt_sec <- proc.time()[["elapsed"]] - t_start
  timings[[name]] <<- dt_sec
  cat(sprintf("[PASS] %-28s | %.3fs\n", name, dt_sec))
  val
}

cat("\n=== Running All Locked Checks (T1-01 .. T1-09), Gates & Fallbacks ===\n")

# ------------------------------------------------------------------------------
# T1-01: Seed clustering + alternative clusters + Conley spatial HAC
# ------------------------------------------------------------------------------
t1_01_res <- time_it("T1-01 (core + reported)", {
  # C1 Panel B
  c1_pb_vars <- c("iscritti_nido_2", "share_iscritti_2", "iscritti_2_cap", "ihs_iscritti")
  pb_fits <- lapply(c1_pb_vars, function(v) {
    feols(as.formula(paste(v, "~ layer1_match_post | region_year + pro_com + year")),
          data = asc_s, cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata)
  })
  names(pb_fits) <- c1_pb_vars

  # C1 Panel C
  c1_pc_vars <- c("have_asilo", "share_asilo", "strutture_asilo", "share_spe_servizi", "have_econ_dev")
  pc_fits <- lapply(c1_pc_vars, function(v) {
    feols(as.formula(paste(v, "~ layer1_matched_bomb + popolazione_residente + rural + superficie_ha + litorale | region_year + year")),
          data = bs_s, cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata)
  })
  names(pc_fits) <- c1_pc_vars

  # Panel A first stage
  pa_fits <- lapply(c("rev_tributi_tot_cap", "rev_trasferimenti_tot_cap"), function(v) {
    feols(as.formula(paste(v, "~ layer1_match_post | region_year + pro_com + year + alt_year + rural_year + pop_year")),
          data = bs_s, cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata)
  })

  # C2-A Figure 3 + Figure A6 rates
  c2_vars <- c("attivi_f", "occupati_f", "diff_m_f_attivi", "diff_m_f_occupati", "cap_attivi_f", "cap_occupati_f")
  c2_fits <- lapply(c2_vars, function(v) {
    feols(as.formula(paste(v, "~ layer1_matched_bomb_1951 + layer1_matched_bomb_1961 + layer1_matched_bomb_1971 + layer1_matched_bomb_1981 + layer1_matched_bomb_2001 + layer1_matched_bomb_2011 | region_year + pro_com + alt_year + rural_year + pop_year")),
          data = c8_s, cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata)
  })
  names(c2_fits) <- c2_vars

  # Seed VCOV & gate checks
  v_seed_pup <- vcov(pb_fits$iscritti_nido_2, cluster = ~seed_id, ssc = ssc_stata)
  v_pair_pup <- vcov(pb_fits$iscritti_nido_2, cluster = ~pro_com_bombed_layer_match, ssc = ssc_stata)
  v_prov_pup <- vcov(pb_fits$iscritti_nido_2, cluster = ~cod_pro, ssc = ssc_stata)
  v_2way_pup <- vcov(pb_fits$iscritti_nido_2, cluster = ~cod_pro + pro_com_bombed_layer_match, ssc = ssc_stata)
  g_seed_pup <- length(unique(asc_s[!is.na(iscritti_nido_2)]$seed_id))
  stopifnot(is.finite(v_seed_pup[1, 1]), v_seed_pup[1, 1] > 0, g_seed_pup >= 50L)

  # gap_emp_post contrast under seed clustering
  v_seed_gap <- vcov(c2_fits$diff_m_f_occupati, cluster = ~seed_id, ssc = ssc_stata)
  gap_lc <- lincom_t(c2_fits$diff_m_f_occupati, v_seed_gap,
                     c(layer1_matched_bomb_2001 = -0.5, layer1_matched_bomb_2011 = -0.5), level = 0.90)
  stopifnot(gap_lc$ok)

  # TEST CONLEY HAC directly on fit with NA lat/lng in data!
  conley_test <- list()
  for (cut_km in c(50, 100, 250, 1000)) {
    conley_test[[as.character(cut_km)]] <- tryCatch({
      vc <- vcov_conley(pb_fits$iscritti_nido_2, lat = "lat", lon = "lng", cutoff = cut_km)
      list(ok = TRUE, se = sqrt(vc[1, 1]))
    }, error = function(e) list(ok = FALSE, err = conditionMessage(e)))
  }
  # Also test Conley after filtering non-missing lat/lng
  asc_s_geo <- asc_s[!is.na(lat) & !is.na(lng)]
  pb_geo <- feols(iscritti_nido_2 ~ layer1_match_post | region_year + pro_com + year,
                  data = asc_s_geo, cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata)
  conley_geo <- vcov_conley(pb_geo, lat = "lat", lon = "lng", cutoff = 100)

  list(pb_fits = pb_fits, pc_fits = pc_fits, c2_fits = c2_fits,
       conley_raw = conley_test, conley_geo_se = sqrt(conley_geo[1, 1]), g_seed = g_seed_pup)
})
cat("  T1-01 Conley on data with ~1.5% NA coords:\n")
for (k in names(t1_01_res$conley_raw)) {
  r <- t1_01_res$conley_raw[[k]]
  cat(sprintf("    cutoff=%4s km -> ok=%s %s\n", k, r$ok, if (r$ok) sprintf("se=%.4f", r$se) else r$err))
}
cat(sprintf("  T1-01 Conley on non-NA coords (100 km): se=%.4f\n", t1_01_res$conley_geo_se))

# ------------------------------------------------------------------------------
# T1-02: 1991 census controls in Table 5 Panel C + reported cells & gates
# ------------------------------------------------------------------------------
t1_02_res <- time_it("T1-02 (core + reported)", {
  pc_vars <- c("have_asilo", "share_asilo", "strutture_asilo", "share_spe_servizi", "have_econ_dev")
  # Descriptive gate 1: impossible values count
  bad_pop <- function(x) x <= 0 | x > 3e6
  bad_area <- function(x) x <= 0 | x > 2e5
  n_bad_pop <- sum(!is.na(bs_s$popolazione_residente) & bad_pop(bs_s$popolazione_residente))
  n_bad_area <- sum(!is.na(bs_s$superficie_ha) & bad_area(bs_s$superficie_ha))
  # Descriptive gate 2: have_asilo vs strutture_asilo > 0
  xtab <- bs_s[year >= 1998, .N, by = .(layer1_matched_bomb, have_asilo, str_pos = fifelse(is.na(strutture_asilo), -1L, as.integer(strutture_asilo > 0)))]
  # Core 1991 controls + minimal interpolation + altitude + baseline diagnostic
  bs_s[, pop_interp := interp_impossible(bs_s, "popolazione_residente", bad_pop)$values]
  bs_s[, area_interp := interp_impossible(bs_s, "superficie_ha", bad_area)$values]
  fits_1991 <- lapply(pc_vars, function(v) {
    feols(as.formula(paste(v, "~ layer1_matched_bomb + pop_residente_1991 + rural + superficie_census_1991 + litorale | region_year + year")),
          data = bs_s, cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata)
  })
  fits_interp <- lapply(pc_vars[1:3], function(v) {
    feols(as.formula(paste(v, "~ layer1_matched_bomb + pop_interp + rural + area_interp + litorale | region_year + year")),
          data = bs_s, cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata)
  })
  fits_alt <- lapply(pc_vars[1:3], function(v) {
    feols(as.formula(paste(v, "~ layer1_matched_bomb + pop_residente_1991 + rural + superficie_census_1991 + litorale + altitudine_minima | region_year + year")),
          data = bs_s, cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata)
  })
  fits_base <- lapply(pc_vars[1:3], function(v) {
    feols(as.formula(paste(v, "~ layer1_matched_bomb + pop_residente_1991 + rural + superficie_census_1991 + litorale + iscritti_nido_2_1991 + has_iscritti_1991 + spe_tot_cap_pre | region_year + year")),
          data = bs_s, cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata)
  })
  list(n_bad_pop = n_bad_pop, n_bad_area = n_bad_area, xtab_rows = nrow(xtab),
       ok = all(sapply(c(fits_1991, fits_interp, fits_alt, fits_base), function(f) is.finite(se(f)[["layer1_matched_bomb"]]))))
})
stopifnot(t1_02_res$ok)

# ------------------------------------------------------------------------------
# T1-03: Province-year FE instead of region-year FE
# ------------------------------------------------------------------------------
t1_03_res <- time_it("T1-03 (core + reported)", {
  pb_py <- lapply(c("iscritti_nido_2", "share_iscritti_2", "iscritti_2_cap", "ihs_iscritti"), function(v) {
    feols(as.formula(paste(v, "~ layer1_match_post | province_year + pro_com + year")),
          data = asc_s, cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata)
  })
  pc_py <- lapply(c("have_asilo", "share_asilo", "strutture_asilo", "share_spe_servizi", "have_econ_dev"), function(v) {
    feols(as.formula(paste(v, "~ layer1_matched_bomb + popolazione_residente + rural + superficie_ha + litorale | province_year + year")),
          data = bs_s, cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata)
  })
  c2_py <- lapply(c("attivi_f", "occupati_f", "diff_m_f_attivi", "diff_m_f_occupati"), function(v) {
    feols(as.formula(paste(v, "~ layer1_matched_bomb_1951 + layer1_matched_bomb_1961 + layer1_matched_bomb_1971 + layer1_matched_bomb_1981 + layer1_matched_bomb_2001 + layer1_matched_bomb_2011 | province_year + pro_com + alt_year + rural_year + pop_year")),
          data = c8_s, cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata)
  })
  # Gate: one-arm province-years
  py_arms <- c8_s[, .(n_arms = uniqueN(layer1_matched_bomb), n_treat = sum(layer1_matched_bomb == 1L)), by = province_year]
  # Pre-reform Wald test
  w_pre <- wald(c2_py[[1]], keep = "1951|1961|1971|1981", print = FALSE)
  list(one_arm_py = sum(py_arms$n_arms == 1L), wald_p = w_pre$p, ok = is.finite(w_pre$p))
})
stopifnot(t1_03_res$ok)

# ------------------------------------------------------------------------------
# T1-04: Matched-pair-by-year FE + Fallback F1 + layer1_matched_layer1 subsample
# ------------------------------------------------------------------------------
t1_04_res <- time_it("T1-04 (core + F1 + rep)", {
  pb_mp <- lapply(c("iscritti_nido_2", "share_iscritti_2", "iscritti_2_cap", "ihs_iscritti"), function(v) {
    feols(as.formula(paste(v, "~ layer1_match_post | region_year + pro_com + year + bombed_match_year")),
          data = asc_s, cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata)
  })
  pc_mp <- lapply(c("have_asilo", "share_asilo", "strutture_asilo"), function(v) {
    feols(as.formula(paste(v, "~ layer1_matched_bomb + popolazione_residente + rural + superficie_ha + litorale | region_year + year + pro_com_bombed_layer_match^year")),
          data = bs_s, cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata)
  })
  c2_mp <- lapply(c("attivi_f", "occupati_f", "diff_m_f_attivi", "diff_m_f_occupati"), function(v) {
    feols(as.formula(paste(v, "~ layer1_matched_bomb_1951 + layer1_matched_bomb_1961 + layer1_matched_bomb_1971 + layer1_matched_bomb_1981 + layer1_matched_bomb_2001 + layer1_matched_bomb_2011 | region_year + pro_com + alt_year + rural_year + pop_year + bombed_match_year")),
          data = c8_s, cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata)
  })
  # Support gate check on fitted sample
  fit_rows <- if (length(pc_mp[[1]]$obs_selection$obsRemoved) > 0) bs_s[-abs(pc_mp[[1]]$obs_selection$obsRemoved)] else bs_s
  both_pairs <- fit_rows[, .(both = uniqueN(layer1_matched_bomb) == 2L), by = pro_com_bombed_layer_match][both == TRUE, .N]
  # Test Fallback F1 on panel C (trigger simulated via artificial single-arm pair-years in 20% of pairs)
  bs_f1 <- copy(bs_s)
  drop_pairs <- unique(bs_f1$pro_com_bombed_layer_match)[1:15]
  bs_f1[pro_com_bombed_layer_match %in% drop_pairs & layer1_matched_bomb == 1L & year %% 2 == 0, strutture_asilo := NA_integer_]
  bs_f1[pro_com_bombed_layer_match %in% drop_pairs & layer1_matched_bomb == 0L & year %% 2 == 1, strutture_asilo := NA_integer_]
  prim_fail <- feols(strutture_asilo ~ layer1_matched_bomb + popolazione_residente + rural + superficie_ha + litorale | region_year + year + pro_com_bombed_layer_match^year,
                     data = bs_f1, cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata)
  f1_fit <- feols(strutture_asilo ~ layer1_matched_bomb + popolazione_residente + rural + superficie_ha + litorale | region_year + year + pro_com_bombed_layer_match,
                  data = bs_f1, cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata)
  # Directly matched subsample reported cell
  c2_sub <- feols(attivi_f ~ layer1_matched_bomb_1951 + layer1_matched_bomb_1961 + layer1_matched_bomb_1971 + layer1_matched_bomb_1981 + layer1_matched_bomb_2001 + layer1_matched_bomb_2011 | region_year + pro_com + alt_year + rural_year + pop_year,
                  data = c8_s[layer1_matched_layer1 == 1L], cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata)
  asc_sub <- feols(iscritti_nido_2 ~ layer1_match_post | region_year + pro_com + year,
                   data = asc_s[layer1_matched_layer1 == 1L], cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata)
  list(both_pairs = both_pairs, f1_ok = is.finite(se(f1_fit)[["layer1_matched_bomb"]]),
       sub_ok = is.finite(se(c2_sub)[["layer1_matched_bomb_2001"]]) && is.finite(se(asc_sub)[["layer1_match_post"]]))
})
stopifnot(t1_04_res$f1_ok, t1_04_res$sub_ok)

# ------------------------------------------------------------------------------
# T1-05: Trend terms + baseline bins + impossible shares + per-child PPML + A10 trends
# ------------------------------------------------------------------------------
t1_05_res <- time_it("T1-05 (separate + rep)", {
  asc_cc <- asc_s[!is.na(alt_year) & !is.na(rural_year) & !is.na(pop_year)]
  pb_tr <- lapply(c("iscritti_nido_2", "share_iscritti_2", "iscritti_2_cap", "ihs_iscritti"), function(v) {
    feols(as.formula(paste(v, "~ layer1_match_post | region_year + pro_com + year + alt_year + rural_year + pop_year")),
          data = asc_cc, cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata)
  })
  # Baseline bins (1991 outcome: 0 bin + deciles of positive values via type-2 quantiles)
  b91 <- asc_s[year == 1991 & !is.na(iscritti_nido_2), .(pro_com, y91 = iscritti_nido_2)]
  b91[, bin91 := 0L]
  pos_idx <- which(b91$y91 > 0)
  b91[pos_idx, bin91 := stata_xtile(y91, 10L)]
  asc_b <- merge(asc_s, b91[, .(pro_com, bin91)], by = "pro_com", all.x = TRUE)
  fit_bins <- feols(iscritti_nido_2 ~ layer1_match_post | region_year + pro_com + year + bin91^year,
                    data = asc_b, cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata)
  # Impossible shares screened & capped
  asc_sh_drop <- copy(asc_s)[share_iscritti_2 > 100, share_iscritti_2 := NA_real_]
  asc_sh_cap <- copy(asc_s)[share_iscritti_2 > 100, share_iscritti_2 := 100]
  f_sh_drop <- feols(share_iscritti_2 ~ layer1_match_post | region_year + pro_com + year, data = asc_sh_drop, cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata)
  f_sh_cap <- feols(share_iscritti_2 ~ layer1_match_post | region_year + pro_com + year, data = asc_sh_cap, cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata)
  # Per-child rate PPML with offset log(sotto_3)
  f_rate <- fepois(iscritti_nido_2 ~ layer1_match_post | region_year + pro_com + year,
                   data = asc_s[!is.na(sotto_3) & sotto_3 > 0], offset = ~log(sotto_3),
                   cluster = ~pro_com, glm.iter = 1000, glm.tol = 1e-8, fixef.tol = 1e-8, ssc = ssc_stata)
  # Table A10 census columns with trends added
  f_a10_tr <- feols(iscritti_nido_2 ~ layer1_match_post + mean_term_post + l1_mean_term_post + numero_confinanti_post + l1_numero_confinanti_post + contr_15_all_post + l1_contr_15_all_post | region_year + pro_com + alt_year + rural_year + pop_year,
                    data = asc_cc, cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata)
  list(ok = is.finite(se(fit_bins)[1]) && is.finite(se(f_sh_drop)[1]) && is.finite(se(f_sh_cap)[1]) &&
            isTRUE(f_rate$convStatus) && is.finite(se(f_a10_tr)[["l1_mean_term_post"]]))
})
stopifnot(t1_05_res$ok)

# ------------------------------------------------------------------------------
# T1-06: Poisson PPML + exact level mapping + Fallback F1 + leverage diagnostic
# ------------------------------------------------------------------------------
t1_06_res <- time_it("T1-06 (core + F1 + rep)", {
  # Pupils (non-integer non-negative float!)
  f_pup <- fepois(iscritti_nido_2 ~ layer1_match_post | region_year + pro_com + year,
                  data = asc_s, cluster = ~pro_com, glm.iter = 1000, glm.tol = 1e-8, fixef.tol = 1e-8, ssc = ssc_stata)
  # Public nursery WITH impossible 3.12e9 control value (test whether fepois errors or fails convStatus!)
  f_str_raw_res <- tryCatch({
    fit <- fepois(strutture_asilo ~ layer1_matched_bomb + popolazione_residente + rural + superficie_ha + litorale | region_year + year,
                  data = bs_s, cluster = ~pro_com, glm.iter = 1000, glm.tol = 1e-8, fixef.tol = 1e-8, ssc = ssc_stata)
    list(status = "completed", conv = fit$convStatus, b = coef(fit)[["layer1_matched_bomb"]], se = se(fit)[["layer1_matched_bomb"]])
  }, error = function(e) list(status = "error", msg = conditionMessage(e)))

  # Fallback F1: interpolated size controls
  f_str_f1 <- fepois(strutture_asilo ~ layer1_matched_bomb + pop_interp + rural + area_interp + litorale | region_year + year,
                     data = bs_s, cluster = ~pro_com, glm.iter = 1000, glm.tol = 1e-8, fixef.tol = 1e-8, ssc = ssc_stata)

  # C2-A Figure 3 Poisson
  f_lf <- fepois(attivi_f ~ layer1_matched_bomb_1951 + layer1_matched_bomb_1961 + layer1_matched_bomb_1971 + layer1_matched_bomb_1981 + layer1_matched_bomb_2001 + layer1_matched_bomb_2011 | region_year + pro_com + alt_year + rural_year + pop_year,
                 data = c8_s, cluster = ~pro_com, glm.iter = 1000, glm.tol = 1e-8, fixef.tol = 1e-8, ssc = ssc_stata)
  f_emp <- fepois(occupati_f ~ layer1_matched_bomb_1951 + layer1_matched_bomb_1961 + layer1_matched_bomb_1971 + layer1_matched_bomb_1981 + layer1_matched_bomb_2001 + layer1_matched_bomb_2011 | region_year + pro_com + alt_year + rural_year + pop_year,
                  data = c8_s, cluster = ~pro_com, glm.iter = 1000, glm.tol = 1e-8, fixef.tol = 1e-8, ssc = ssc_stata)

  # Check exact mapping & CI type for fepois!
  ci_pup_95 <- confint(f_pup, level = 0.95)
  df_pup <- degrees_freedom(f_pup, type = "t")
  ybar_pup <- mean(asc_s[layer1_match_post == 1L & !is.na(iscritti_nido_2)]$iscritti_nido_2)
  b_pup <- coef(f_pup)[["layer1_match_post"]]
  att_pup <- (1 - exp(-b_pup)) * ybar_pup
  # Verify Poisson FOC: sum(y) vs sum(fitted) on treated post rows
  obs_rm <- f_pup$obs_selection$obsRemoved
  kept <- if (length(obs_rm) > 0) asc_s[-abs(obs_rm)] else asc_s
  kept[, mu := fitted(f_pup)]
  foc_diff <- abs(sum(kept[layer1_match_post == 1L]$iscritti_nido_2) - sum(kept[layer1_match_post == 1L]$mu))

  # Leverage reported cell (drop > 99th percentile of 1991 pop, type 7)
  p99 <- as.numeric(quantile(unique(c8_s[year == 1991, .(pro_com, pop_residente)])$pop_residente, 0.99, type = 7, na.rm = TRUE))
  f_lev <- feols(attivi_f ~ layer1_matched_bomb_1951 + layer1_matched_bomb_1961 + layer1_matched_bomb_1971 + layer1_matched_bomb_1981 + layer1_matched_bomb_2001 + layer1_matched_bomb_2011 | region_year + pro_com + alt_year + rural_year + pop_year,
                 data = c8_s[pop_residente <= p99], cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata)

  list(f_pup_conv = f_pup$convStatus, f_str_raw = f_str_raw_res, f_str_f1_conv = f_str_f1$convStatus,
       f_lf_conv = f_lf$convStatus, f_emp_conv = f_emp$convStatus,
       foc_diff = foc_diff, att_pup = att_pup, df_pup = df_pup,
       ci_pup = as.numeric(ci_pup_95[1, ]), lev_ok = is.finite(se(f_lev)[["layer1_matched_bomb_2001"]]))
})
cat(sprintf("  T1-06 public_nursery raw with 3.12e9: status=%s conv=%s b=%s se=%s\n",
            t1_06_res$f_str_raw$status,
            as.character(t1_06_res$f_str_raw$conv),
            as.character(round(t1_06_res$f_str_raw$b %||% NA, 4)),
            as.character(round(t1_06_res$f_str_raw$se %||% NA, 4))))
cat(sprintf("  T1-06 FOC |sum(y)-sum(mu)| on treated post pupils: %.3e | fepois t-df=%s\n",
            t1_06_res$foc_diff, as.character(t1_06_res$df_pup)))
stopifnot(isTRUE(t1_06_res$f_pup_conv), isTRUE(t1_06_res$f_str_f1_conv),
          isTRUE(t1_06_res$f_lf_conv), isTRUE(t1_06_res$f_emp_conv), t1_06_res$lev_ok)

# ------------------------------------------------------------------------------
# T1-07: Figure A4 young-parent difference + Bonferroni/Holm + denominator + occupati_f
# ------------------------------------------------------------------------------
t1_07_res <- time_it("T1-07 (core + reported)", {
  c8_nc <- copy(c8[capoluogo != 1])
  # Stata xtile on ALL non-capital municipalities at year == 1991
  m91 <- c8_nc[year == 1991, .(pro_com, g91 = giovani_con_figli)]
  m91[, d10 := stata_xtile(g91, 10L)]
  m91[, t3  := stata_xtile(g91, 3L)]
  m91[, q4  := stata_xtile(g91, 4L)]
  m91[, `:=`(
    above_med = as.integer(!is.na(d10) & d10 > 5L),
    top_tert  = as.integer(!is.na(t3)  & t3  > 2L),
    top_quart = as.integer(!is.na(q4)  & q4  > 3L),
    mod_miss  = as.integer(is.na(g91))
  )]
  c8_a4 <- merge(c8_nc[layer1_matched_bomb == 1 | layer1_matched_nobomb == 1],
                 m91[, .(pro_com, above_med, top_tert, top_quart, mod_miss)], by = "pro_com", all.x = TRUE)
  make_seed(c8_a4)
  run_a4 <- function(dt, outcome, grp_var) {
    d <- copy(dt)
    g <- d[[grp_var]]
    yrs <- c(1951L, 1961L, 1971L, 1981L, 2001L, 2011L)
    rhs <- c()
    for (yr in yrs) {
      yd <- as.integer(d$year == yr)
      n1 <- paste0("D_", yr); n2 <- paste0("Dq_", yr); n3 <- paste0("q_", yr)
      d[, (n1) := layer1_matched_bomb * yd]
      d[, (n2) := layer1_matched_bomb * yd * g]
      d[, (n3) := yd * g]
      rhs <- c(rhs, n1, n2, n3)
    }
    feols(as.formula(paste(outcome, "~", paste(rhs, collapse = " + "), "| region_year + pro_com + alt_year + rural_year + pop_year")),
          data = d, cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata)
  }
  f_q4 <- run_a4(c8_a4, "attivi_f", "top_quart")
  f_t3 <- run_a4(c8_a4, "attivi_f", "top_tert")
  f_m2 <- run_a4(c8_a4, "attivi_f", "above_med")
  f_q4_emp <- run_a4(c8_a4, "occupati_f", "top_quart")
  V_q4 <- vcov(f_q4, ssc = ssc_stata)
  top_01 <- lincom_t(f_q4, V_q4, c(D_2001 = 1, Dq_2001 = 1), level = 0.90)
  diff_01 <- lincom_t(f_q4, V_q4, c(Dq_2001 = 1), level = 0.90)
  diff_11 <- lincom_t(f_q4, V_q4, c(Dq_2011 = 1), level = 0.90)
  # Bonferroni (1 - 0.10/6) & Holm p-values across 6 contrasts
  p6 <- c(pvalue(f_m2)[c("Dq_2001", "Dq_2011")],
          pvalue(f_t3)[c("Dq_2001", "Dq_2011")],
          pvalue(f_q4)[c("Dq_2001", "Dq_2011")])
  holm_p <- p.adjust(p6, method = "holm")
  # Denominator reconstruction
  mean_pre_all <- mean(c8_a4[year <= 1991]$attivi_f)
  mean_pre_q4  <- mean(c8_a4[year <= 1991 & top_quart == 1L]$attivi_f)
  list(ok = top_01$ok && diff_01$ok && diff_11$ok && all(is.finite(holm_p)) &&
            is.finite(se(f_q4_emp)[["Dq_2001"]]) && mean_pre_all > 0 && mean_pre_q4 > 0)
})
stopifnot(t1_07_res$ok)

# ------------------------------------------------------------------------------
# T1-08: Pre-reform differential trend continuation
# ------------------------------------------------------------------------------
t1_08_res <- time_it("T1-08 (core + reported)", {
  out <- list()
  for (v in c("attivi_f", "occupati_f", "diff_m_f_attivi", "diff_m_f_occupati")) {
    fit <- t1_01_res$c2_fits[[v]]
    V <- vcov(fit, ssc = ssc_stata)
    # s = (-20 d51 - 10 d61 + 10 d81) / 1000
    w_s <- c(layer1_matched_bomb_1951 = -20/1000, layer1_matched_bomb_1961 = -10/1000, layer1_matched_bomb_1981 = 10/1000)
    w_01 <- c(layer1_matched_bomb_2001 = 1, layer1_matched_bomb_1951 = 0.2, layer1_matched_bomb_1961 = 0.1, layer1_matched_bomb_1981 = -0.1)
    w_11 <- c(layer1_matched_bomb_2011 = 1, layer1_matched_bomb_1951 = 0.4, layer1_matched_bomb_1961 = 0.2, layer1_matched_bomb_1981 = -0.2)
    lc_s <- lincom_t(fit, V, w_s, level = 0.90)
    lc_01 <- lincom_t(fit, V, w_01, level = 0.90)
    lc_11 <- lincom_t(fit, V, w_11, level = 0.90)
    stopifnot(lc_s$ok, lc_01$ok, lc_11$ok)
    if (v == "diff_m_f_occupati") {
      w_gap <- c(layer1_matched_bomb_2001 = -0.5, layer1_matched_bomb_2011 = -0.5,
                 layer1_matched_bomb_1951 = -0.3, layer1_matched_bomb_1961 = -0.15, layer1_matched_bomb_1981 = 0.15)
      lc_gap <- lincom_t(fit, V, w_gap, level = 0.90)
      stopifnot(lc_gap$ok)
    }
    out[[v]] <- TRUE
  }
  # Verify nonidentified gate when a pre-reform wave is absent
  c8_no51 <- c8_s[year != 1951]
  f_no51 <- feols(attivi_f ~ layer1_matched_bomb_1951 + layer1_matched_bomb_1961 + layer1_matched_bomb_1971 + layer1_matched_bomb_1981 + layer1_matched_bomb_2001 + layer1_matched_bomb_2011 | region_year + pro_com + alt_year + rural_year + pop_year,
                  data = c8_no51, cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata)
  gate_nonid <- !("layer1_matched_bomb_1951" %in% names(coef(f_no51))) || is.na(coef(f_no51)["layer1_matched_bomb_1951"])
  list(ok = all(unlist(out)) && gate_nonid)
})
stopifnot(t1_08_res$ok)

# ------------------------------------------------------------------------------
# T1-09: Political competition moderation (Figure A9 + Table A10 reported cells)
# ------------------------------------------------------------------------------
t1_09_res <- time_it("T1-09 (core + reported)", {
  d9 <- copy(c8_s)
  d9[, `:=`(
    numero_confinanti_post = numero_confinanti * post,
    l1_numero_confinanti_post = layer1_matched_bomb * numero_confinanti * post,
    contr_15_all_post = contr_15_all * post,
    l1_contr_15_all_post = layer1_matched_bomb * contr_15_all * post
  )]
  yrs <- c(1951L, 1961L, 1971L, 1981L, 2001L, 2011L)
  rhs <- c()
  for (yr in yrs) {
    yd <- as.integer(d9$year == yr)
    n1 <- paste0("l1_D_", yr); n2 <- paste0("l1_mt_", yr); n3 <- paste0("mt_", yr)
    d9[, (n1) := layer1_matched_bomb * yd]
    d9[, (n2) := layer1_matched_bomb * mean_term * yd]
    d9[, (n3) := mean_term * yd]
    rhs <- c(rhs, n1, n2, n3)
  }
  rhs <- c(rhs, "numero_confinanti_post", "l1_numero_confinanti_post", "contr_15_all_post", "l1_contr_15_all_post")
  f_a9_lf <- feols(as.formula(paste("attivi_f ~", paste(rhs, collapse = " + "), "| region_year + pro_com + alt_year + rural_year + pop_year")),
                   data = d9, cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata)
  f_a9_emp <- feols(as.formula(paste("occupati_f ~", paste(rhs, collapse = " + "), "| region_year + pro_com + alt_year + rural_year + pop_year")),
                    data = d9, cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata)
  # Support gate: mean_term <= 1 and >= 2 in each arm
  sup <- d9[!is.na(mean_term), .(has_le1 = any(mean_term <= 1), has_ge2 = any(mean_term >= 2)), by = layer1_matched_bomb]
  stopifnot(all(sup$has_le1), all(sup$has_ge2))
  # Contrasts: -b for 2001 and 2011, plus effects at 0 and 3
  V9 <- vcov(f_a9_lf, ssc = ssc_stata)
  c_01 <- lincom_t(f_a9_lf, V9, c(l1_mt_2001 = -1), level = 0.90)
  c_11 <- lincom_t(f_a9_lf, V9, c(l1_mt_2011 = -1), level = 0.90)
  e0_01 <- lincom_t(f_a9_lf, V9, c(l1_D_2001 = 1), level = 0.90)
  e3_01 <- lincom_t(f_a9_lf, V9, c(l1_D_2001 = 1, l1_mt_2001 = 3), level = 0.90)

  # Table A10 balance-sheet slopes (as coded, then + T1-02 controls, then + pop > 15k)
  bs_s[, pop_gt15k := as.integer(pop_residente_1991 > 15000)]
  bs_s[, pop_gt15k_l1 := pop_gt15k * layer1_matched_bomb]
  f_a10_bs_t <- feols(share_sociale ~ layer1_matched_bomb + term + term_l1 + numero_confinanti + numero_confinanti_l1 + contr_15_all + contr_15_all_l1 + superficie_ha + litorale + urban + popolazione_residente | region_year + year,
                      data = bs_s, cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata)
  f_a10_bs_r <- feols(share_sociale ~ layer1_matched_bomb + runoff + runoff_l1 + numero_confinanti + numero_confinanti_l1 + contr_15_all + contr_15_all_l1 + pop_gt15k + pop_gt15k_l1 + superficie_ha + litorale + urban + popolazione_residente | region_year + year,
                      data = bs_s, cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata)
  # Table A10 census runoff + pop > 15k x post & x layer1_match_post
  asc_s[, pop_gt15k_post := as.integer(pop_residente_1991 > 15000) * post]
  asc_s[, pop_gt15k_l1_post := as.integer(pop_residente_1991 > 15000) * layer1_match_post]
  f_a10_asc_r <- feols(iscritti_nido_2 ~ layer1_match_post + tot_runoff_post + l1_tot_runoff_post + numero_confinanti_post + l1_numero_confinanti_post + contr_15_all_post + l1_contr_15_all_post + pop_gt15k_post + pop_gt15k_l1_post | region_year + pro_com,
                       data = asc_s, cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata)
  # Post-treatment moderator diagnostic
  f_mod_bs <- feols(term ~ layer1_matched_bomb + popolazione_residente + rural + superficie_ha + litorale | region_year + year,
                    data = bs_s, cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata)
  f_mod_c8 <- feols(mean_term ~ layer1_matched_bomb | cod_reg,
                    data = c8_s[year == 1991], cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata)

  list(ok = c_01$ok && c_11$ok && e0_01$ok && e3_01$ok &&
            is.finite(se(f_a9_emp)[["l1_mt_2001"]]) && is.finite(se(f_a10_bs_t)[["term_l1"]]) &&
            is.finite(se(f_a10_bs_r)[["runoff_l1"]]) && is.finite(se(f_a10_asc_r)[["l1_tot_runoff_post"]]) &&
            is.finite(se(f_mod_bs)[["layer1_matched_bomb"]]) && is.finite(se(f_mod_c8)[["layer1_matched_bomb"]]))
})
stopifnot(t1_09_res$ok)

# ------------------------------------------------------------------------------
# 2. Full-scale synthetic timing benchmark (exact schema dimensions: 314 pairs,
#    ~2,442 matched municipalities, 20 regions, 110 provinces)
# ------------------------------------------------------------------------------
cat("\n=== Full-Scale Synthetic Timing Benchmark (314 pairs, 20 regions, 110 provinces) ===\n")
t_gen <- proc.time()[["elapsed"]]
big <- build_synthetic(n_pairs = 314L, n_reg = 20L, n_pro = 110L, seed = 20261209L)
cat(sprintf("Generated full-scale synthetic in %.2fs | matched muni=%d\n",
            proc.time()[["elapsed"]] - t_gen,
            nrow(unique(big$census_8mila[capoluogo != 1 & (layer1_matched_bomb == 1 | layer1_matched_nobomb == 1), .(pro_com)]))))

bs_b  <- big$balance_sheets[capoluogo != 1 & (layer1_matched_bomb == 1 | layer1_matched_nobomb == 1) & year <= 2010]
asc_b <- big$census_asc[capoluogo != 1 & (layer1_matched_bomb == 1 | layer1_matched_nobomb == 1)]
c8_b  <- big$census_8mila[capoluogo != 1 & (layer1_matched_bomb == 1 | layer1_matched_nobomb == 1)]
make_seed(bs_b); make_seed(asc_b); make_seed(c8_b)
coords_b <- unique(big$census_8mila[, .(pro_com, lat, lng)])
bs_b  <- merge(bs_b, coords_b, by = "pro_com", all.x = TRUE)
asc_b <- merge(asc_b, coords_b, by = "pro_com", all.x = TRUE)

bench <- list()
b_time <- function(label, expr) {
  t1 <- proc.time()[["elapsed"]]
  val <- force(expr)
  dt <- proc.time()[["elapsed"]] - t1
  bench[[label]] <<- dt
  cat(sprintf("  %-42s: %.3fs\n", label, dt))
  val
}

f_pb_big <- b_time("feols Panel B (1 outcome, reg-yr)",
  feols(iscritti_nido_2 ~ layer1_match_post | region_year + pro_com + year,
        data = asc_b, cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata))
f_pc_big <- b_time("feols Panel C (1 outcome, reg-yr)",
  feols(have_asilo ~ layer1_matched_bomb + popolazione_residente + rural + superficie_ha + litorale | region_year + year,
        data = bs_b, cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata))
f_pa_big <- b_time("feols Panel A (1 outcome, reg-yr+trends)",
  feols(rev_tributi_tot_cap ~ layer1_match_post | region_year + pro_com + year + alt_year + rural_year + pop_year,
        data = bs_b, cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata))
f_c2_big <- b_time("feols Figure 3 (1 outcome, reg-yr)",
  feols(attivi_f ~ layer1_matched_bomb_1951 + layer1_matched_bomb_1961 + layer1_matched_bomb_1971 + layer1_matched_bomb_1981 + layer1_matched_bomb_2001 + layer1_matched_bomb_2011 | region_year + pro_com + alt_year + rural_year + pop_year,
        data = c8_b, cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata))

# T1-01 Conley benchmarks (the potentially expensive step!)
bs_b_geo  <- bs_b[!is.na(lat) & !is.na(lng)]
c8_b_geo  <- c8_b[!is.na(lat) & !is.na(lng)]
asc_b_geo <- asc_b[!is.na(lat) & !is.na(lng)]
f_pc_geo  <- feols(have_asilo ~ layer1_matched_bomb + popolazione_residente + rural + superficie_ha + litorale | region_year + year,
                   data = bs_b_geo, cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata)
f_c2_geo  <- feols(attivi_f ~ layer1_matched_bomb_1951 + layer1_matched_bomb_1961 + layer1_matched_bomb_1971 + layer1_matched_bomb_1981 + layer1_matched_bomb_2001 + layer1_matched_bomb_2011 | region_year + pro_com + alt_year + rural_year + pop_year,
                   data = c8_b_geo, cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata)
f_pb_geo  <- feols(iscritti_nido_2 ~ layer1_match_post | region_year + pro_com + year,
                   data = asc_b_geo, cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata)

b_time("vcov_conley Panel B (1000 km)", vcov_conley(f_pb_geo, lat = "lat", lon = "lng", cutoff = 1000))
b_time("vcov_conley Panel C (1000 km)", vcov_conley(f_pc_geo, lat = "lat", lon = "lng", cutoff = 1000))
b_time("vcov_conley Figure 3 (1000 km)", vcov_conley(f_c2_geo, lat = "lat", lon = "lng", cutoff = 1000))

# T1-04 Pair-by-year FE benchmarks
b_time("feols Panel C + pair^year (T1-04)",
  feols(have_asilo ~ layer1_matched_bomb + popolazione_residente + rural + superficie_ha + litorale | region_year + year + pro_com_bombed_layer_match^year,
        data = bs_b, cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata))
b_time("feols Panel C + pair additive (T1-04 F1)",
  feols(have_asilo ~ layer1_matched_bomb + popolazione_residente + rural + superficie_ha + litorale | region_year + year + pro_com_bombed_layer_match,
        data = bs_b, cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata))
b_time("feols Figure 3 + pair^year (T1-04)",
  feols(attivi_f ~ layer1_matched_bomb_1951 + layer1_matched_bomb_1961 + layer1_matched_bomb_1971 + layer1_matched_bomb_1981 + layer1_matched_bomb_2001 + layer1_matched_bomb_2011 | region_year + pro_com + alt_year + rural_year + pop_year + bombed_match_year,
        data = c8_b, cluster = ~pro_com, fixef.rm = "singletons", ssc = ssc_stata))

# T1-06 Poisson PPML benchmarks
b_time("fepois Panel B pupils (T1-06)",
  fepois(iscritti_nido_2 ~ layer1_match_post | region_year + pro_com + year,
         data = asc_b, cluster = ~pro_com, glm.iter = 1000, glm.tol = 1e-8, fixef.tol = 1e-8, ssc = ssc_stata))
bs_b[, pop_interp := interp_impossible(bs_b, "popolazione_residente", function(x) x <= 0 | x > 3e6)$values]
bs_b[, area_interp := interp_impossible(bs_b, "superficie_ha", function(x) x <= 0 | x > 2e5)$values]
b_time("fepois Panel C public_nursery (T1-06 F1)",
  fepois(strutture_asilo ~ layer1_matched_bomb + pop_interp + rural + area_interp + litorale | region_year + year,
         data = bs_b, cluster = ~pro_com, glm.iter = 1000, glm.tol = 1e-8, fixef.tol = 1e-8, ssc = ssc_stata))
b_time("fepois Figure 3 attivi_f (T1-06)",
  fepois(attivi_f ~ layer1_matched_bomb_1951 + layer1_matched_bomb_1961 + layer1_matched_bomb_1971 + layer1_matched_bomb_1981 + layer1_matched_bomb_2001 + layer1_matched_bomb_2011 | region_year + pro_com + alt_year + rural_year + pop_year,
         data = c8_b, cluster = ~pro_com, glm.iter = 1000, glm.tol = 1e-8, fixef.tol = 1e-8, ssc = ssc_stata))

write_json(list(small_timings = timings, fullscale_bench = bench,
                t1_01_conley = t1_01_res$conley_raw, t1_06_str_raw = t1_06_res$f_str_raw),
           file.path(out_dir, "audit_timings.json"), auto_unbox = TRUE, pretty = TRUE)
cat("\nSaved review/step2_synthetic/audit_timings.json\nALL SYNTHETIC CHECKS COMPLETED.\n")
