# Step 2C synthetic executability audit for Pennington et al. (2020)
# Exercises every locked specification, anchor, cross-check, gate, fallback,
# contrast, seed and diagnostic in protocol/tier1_plan.md & protocol/checks.json.

suppressPackageStartupMessages({
  library(R.matlab)
  library(readxl)
  library(dplyr)
  library(tidyr)
  library(afex)
  library(emmeans)
  library(robustbase)
  library(lme4)
  library(lmerTest)
  library(psych)
  library(car)
  library(boot)
  library(jsonlite)
})

RNGkind("Mersenne-Twister", "Inversion", "Rejection")
set.seed(20261215)

out_dir <- "review/step2_synthetic"
mat_dir <- file.path(out_dir, "mat_small")
dir.create(mat_dir, recursive = TRUE, showWarnings = FALSE)

# Helper: half-away-from-zero rounding to 2 decimals (T1-03 step 2)
round_half_away <- function(x, digits = 2) {
  s <- 10^digits
  sign(x) * floor(abs(x) * s + 0.5 + 1e-12) / s
}

# Helper: one-pass 3-SD replacement to nearest observed value within 3 SD in same tail (T1-05)
replace_3sd_onepass <- function(x) {
  m <- mean(x)
  s <- sd(x)
  if (!is.finite(s) || s == 0) return(x)
  hi_cut <- m + 3 * s
  lo_cut <- m - 3 * s
  hi_idx <- which(x > hi_cut)
  lo_idx <- which(x < lo_cut)
  if (length(hi_idx) > 0L) {
    in_range <- x[x <= hi_cut]
    x[hi_idx] <- max(in_range)
  }
  if (length(lo_idx) > 0L) {
    in_range <- x[x >= lo_cut]
    x[lo_idx] <- min(in_range)
  }
  x
}

# ---------------------------------------------------------------------------
# 1. Generate synthetic dataset matching dossier/schema_summary.md
# ---------------------------------------------------------------------------
generate_synthetic <- function(n_final = 40L, n_low_acc = 8L, n_nondrink = 1L,
                               n_incons = 1L, write_mats = TRUE, seed = 20261215L) {
  set.seed(seed)
  n_raw <- n_final + n_low_acc + n_nondrink + n_incons

  # Literal IDs: include 1 numeric ID, 1 numeric-prefix collision, 1 exceptional crosswalk mismatch
  ids_wb <- sprintf("P%03dA", seq_len(n_raw))
  ids_wb[1] <- "101"        # numeric ID stored as integer in Excel
  ids_wb[2] <- "101B"       # collides with "101" if numeric prefix extracted
  ids_mat <- ids_wb
  ids_mat[3] <- "P003A_MAT" # exceptional mismatch (matches uniquely on age, sex, 10 AUDIT items)

  age <- sample(18:45, n_raw, replace = TRUE)
  sex <- sample(c(1L, 2L), n_raw, replace = TRUE, prob = c(0.35, 0.65))
  # Make participant 3 uniquely identifiable on age/sex/AUDIT
  age[3] <- 44L
  sex[3] <- 1L

  # Counterbalance orders (1 = 1,2,3,4; 2 = 4,3,2,1)
  cb <- rep(c(1L, 2L), length.out = n_raw)

  # AUDIT 10 items (1-8: 0..4; 9-10: 0,2,4)
  audit_mat <- matrix(0L, nrow = n_raw, ncol = 10L)
  for (j in 1:8) audit_mat[, j] <- sample(0:4, n_raw, replace = TRUE, prob = c(0.35, 0.25, 0.2, 0.15, 0.05))
  for (j in 9:10) audit_mat[, j] <- sample(c(0L, 2L, 4L), n_raw, replace = TRUE, prob = c(0.7, 0.2, 0.1))
  # Ensure all retained drinkers have AUDIT > 0; nondrinker has AUDIT == 0
  for (i in seq_len(n_raw)) {
    if (sum(audit_mat[i, ]) == 0L) audit_mat[i, 1] <- 2L
  }
  idx_nondrink <- n_final + n_low_acc + seq_len(n_nondrink)
  idx_incons <- n_final + n_low_acc + n_nondrink + seq_len(n_incons)
  idx_low_acc <- n_final + seq_len(n_low_acc)
  audit_mat[idx_nondrink, ] <- 0L
  audit_total <- rowSums(audit_mat)

  # ACQ 12 items (1-7, items 3, 8, 11 already reversed in ACQ_Raw)
  acq_mat <- matrix(sample(1:7, n_raw * 12L, replace = TRUE), nrow = n_raw, ncol = 12L)
  acq_total <- rowSums(acq_mat)

  # DMQ 12 items (1-5)
  dmq_mat <- matrix(sample(1:5, n_raw * 12L, replace = TRUE), nrow = n_raw, ncol = 12L)
  dmq_total <- rowSums(dmq_mat)
  enh <- rowMeans(dmq_mat[, c(4, 5, 10)])
  soc <- rowMeans(dmq_mat[, c(1, 6, 8)])
  cop_true <- rowMeans(dmq_mat[, c(2, 3, 9)])
  conf_true <- rowMeans(dmq_mat[, c(7, 11, 12)])

  # 128 stimulus basenames and Box_Coordinates Correct lookup
  # Matched target positions across beer/lemonade and wine/cola; box 1 never used; absent = 0
  bevs <- c("beer", "cola", "wine", "lemonade")
  pos_pair1 <- rep(2:17, length.out = 16L)
  pos_pair2 <- rep(8:23, length.out = 16L)
  correct_lookup <- do.call(rbind, lapply(seq_along(bevs), function(b) {
    bv <- bevs[b]
    pos_vec <- if (bv %in% c("beer", "lemonade")) pos_pair1 else pos_pair2
    data.frame(
      basename = c(sprintf("%s_present_%02d.tif", bv, 1:16),
                   sprintf("%s_absent_%02d.tif", bv, 1:16)),
      beverage = bv,
      target = ifelse(bv %in% c("beer", "wine"), "Alcoholic", "Non-alcoholic"),
      presence = rep(c("Present", "Absent"), each = 16L),
      expected_box = c(pos_vec, rep(0L, 16L)),
      stringsAsFactors = FALSE
    )
  }))

  # Display random effects
  disp_eff <- rnorm(nrow(correct_lookup), 0, 0.12)
  names(disp_eff) <- correct_lookup$basename

  # Participant-level latent speed and AB effect
  u_speed <- rnorm(n_raw, 0, 0.45)
  u_ab <- 0.14 + 0.012 * (audit_total - mean(audit_total)) + rnorm(n_raw, 0, 0.20)
  u_pres <- rnorm(n_raw, 0, 0.25)

  # Build trial-level data (32 x 4 per participant)
  trial_list <- vector("list", n_raw)
  vis_raw_rows <- vector("list", n_raw)

  for (i in seq_len(n_raw)) {
    blk_vec <- if (cb[i] == 1L) 1:4 else 4:1
    onset_mat <- matrix(0, 32, 4)
    rt_raw_mat <- matrix(0, 32, 4)
    resp_box_mat <- matrix(0L, 32, 4)
    stim_b <- vector("list", 4)

    # Accuracy probability: high for retained, low (< 50%) for idx_low_acc
    p_acc <- if (i %in% idx_low_acc) {
      if (i == idx_low_acc[1]) 0.0 else 0.35 # first low-acc has missing RT cells (0 correct)
    } else {
      0.96
    }

    bev_rt_means <- numeric(8)
    bev_acc <- numeric(8)
    names(bev_rt_means) <- c("BeerT.Lemo_Abs", "BeerT.Lemo_Pres",
                             "CokeT.Wine_Abs", "CokeT.Wine_Pres",
                             "WineT.Coke_Abs", "WineT.Coke_Pres",
                             "LemoT.Beer_Abs", "LemoT.Beer_Pres")
    names(bev_acc) <- paste0(names(bev_rt_means), "_Acc")

    part_trials <- vector("list", 4)
    t_clock <- 150000 + i * 1000
    for (b in 1:4) {
      bv <- bevs[b]
      sub_lk <- correct_lookup[correct_lookup$beverage == bv, ]
      ord <- sample.int(32L)
      sub_lk <- sub_lk[ord, ]
      stim_b[[b]] <- sub_lk$basename

      is_alc <- bv %in% c("beer", "wine")
      is_abs <- sub_lk$presence == "Absent"
      pos_shift <- 0.04 * (4 - blk_vec[b]) # small block-order practice

      mu_rt <- 2.10 + u_speed[i] +
        ifelse(is_abs, 0.95 + u_pres[i], 0) +
        ifelse(is_alc, -0.5 * u_ab[i], 0.5 * u_ab[i]) +
        pos_shift + disp_eff[sub_lk$basename]
      rt_true <- pmax(0.25, mu_rt + rnorm(32L, 0, 0.35))
      # Inject one slow participant for T1-03 outlier replacement
      if (i == 5L) rt_true <- rt_true + 2.8
      if (i == 6L) rt_true[is_abs & !is_alc] <- rt_true[is_abs & !is_alc] + 4.2

      is_corr <- rbinom(32L, 1L, p_acc) == 1L
      # Guarantee >= 2 correct per cell for retained participants
      if (!(i %in% idx_low_acc)) {
        for (pr in c("Present", "Absent")) {
          idx_pr <- which(sub_lk$presence == pr)
          if (sum(is_corr[idx_pr]) < 12L) is_corr[idx_pr[1:12]] <- TRUE
        }
      }
      rbox <- ifelse(is_corr, sub_lk$expected_box,
                     ifelse(sub_lk$expected_box == 0L, 1L, 0L))

      onsets <- t_clock + seq_len(32L) * 5
      t_clock <- max(onsets) + 50
      onset_mat[, b] <- onsets
      rt_raw_mat[, b] <- rt_true - onsets # negative stored response_time (schema line 206, 241)
      resp_box_mat[, b] <- rbox

      # Store beverage x presence means & accuracies
      tag <- switch(bv, beer = "BeerT.Lemo", cola = "CokeT.Wine",
                    wine = "WineT.Coke", lemonade = "LemoT.Beer")
      for (pr in c("Absent", "Present")) {
        idx_pr <- which(sub_lk$presence == pr)
        cname <- paste0(tag, "_", ifelse(pr == "Absent", "Abs", "Pres"))
        bev_acc[paste0(cname, "_Acc")] <- mean(is_corr[idx_pr])
        corr_rts <- rt_true[idx_pr][is_corr[idx_pr]]
        bev_rt_means[cname] <- if (length(corr_rts) > 0L) mean(corr_rts) else NA_real_
      }

      part_trials[[b]] <- data.frame(
        id_wb = ids_wb[i], id_mat = ids_mat[i],
        beverage = bv,
        target = sub_lk$target,
        presence = sub_lk$presence,
        display = tolower(trimws(sub_lk$basename)),
        expected_box = sub_lk$expected_box,
        response_box = rbox,
        correct = is_corr,
        rt = rt_true,
        trial_in_block = seq_len(32L),
        block_pos = blk_vec[b],
        stringsAsFactors = FALSE
      )
    }

    if (write_mats) {
      writeMat(
        file.path(mat_dir, sprintf("VS_%03d.mat", i)),
        subID = ids_mat[i], sex = sex[i], age = age[i], CB = cb[i],
        block = matrix(blk_vec, nrow = 1L),
        onset = onset_mat,
        response_time = rt_raw_mat,
        response_box = resp_box_mat,
        stim_b1 = stim_b[[1]], stim_b2 = stim_b[[2]],
        stim_b3 = stim_b[[3]], stim_b4 = stim_b[[4]]
      )
      writeMat(
        file.path(mat_dir, sprintf("AUDIT_%03d.mat", i)),
        subID = ids_mat[i], sex = sex[i], age = age[i], CB = cb[i],
        audit = matrix(audit_mat[i, ], nrow = 1L)
      )
    }

    trial_list[[i]] <- do.call(rbind, part_trials)

    alc_abs <- mean(c(bev_rt_means["BeerT.Lemo_Abs"], bev_rt_means["WineT.Coke_Abs"]), na.rm = FALSE)
    alc_pres <- mean(c(bev_rt_means["BeerT.Lemo_Pres"], bev_rt_means["WineT.Coke_Pres"]), na.rm = FALSE)
    nonalc_abs <- mean(c(bev_rt_means["CokeT.Wine_Abs"], bev_rt_means["LemoT.Beer_Abs"]), na.rm = FALSE)
    nonalc_pres <- mean(c(bev_rt_means["CokeT.Wine_Pres"], bev_rt_means["LemoT.Beer_Pres"]), na.rm = FALSE)

    vis_raw_rows[[i]] <- c(
      list(ID = ids_wb[i], Sex = sex[i], Age = age[i]),
      as.list(bev_rt_means), as.list(bev_acc),
      list(Alcohol_Absent = alc_abs, Alcohol_Present = alc_pres,
           NonAlcohol_Absent = nonalc_abs, NonAlcohol_Present = nonalc_pres)
    )
  }

  vis_raw <- bind_rows(vis_raw_rows)
  notes_audit <- rep("", n_raw)
  notes_audit[idx_incons] <- "Inconsistent responding"
  audit_raw <- data.frame(ID = ids_wb, Sex = sex, Age = age, audit_mat,
                          AUDIT_TOTAL = audit_total, Notes = notes_audit,
                          stringsAsFactors = FALSE)
  names(audit_raw)[4:13] <- paste0("AUDIT", 1:10)

  acq_raw <- data.frame(ID = ids_wb, Sex = sex, Age = age, acq_mat,
                        ACQ_Total = acq_total, stringsAsFactors = FALSE)
  names(acq_raw)[4:15] <- paste0("acq.", 1:12)

  dmq_raw <- data.frame(ID = ids_wb, Sex = sex, Age = age, dmq_mat,
                        DMQ_TOTAL = dmq_total, stringsAsFactors = FALSE)
  names(dmq_raw)[4:15] <- paste0("dmq.", 1:12)

  # Build Analysis Data (retained n_final rows), with 2-decimal rounding & 3-SD replacement on 2 participants
  keep <- seq_len(n_final)
  an <- data.frame(
    Notes = rep("", n_final),
    ID = ids_wb[keep],
    Sex = sex[keep],
    Age = age[keep],
    AUDIT_TOTAL = audit_total[keep],
    ACQ_Total = acq_total[keep],
    DMQ_TOTAL = dmq_total[keep],
    Enhancement = enh[keep],
    Social = soc[keep],
    Coping = conf_true[keep],     # swapped per schema line 240
    Conformity = cop_true[keep],  # swapped per schema line 240
    Alc_Absent = round_half_away(vis_raw$Alcohol_Absent[keep], 2),
    Alc_Present = round_half_away(vis_raw$Alcohol_Present[keep], 2),
    NonAlc_Absent = round_half_away(vis_raw$NonAlcohol_Absent[keep], 2),
    NonAlc_Present = round_half_away(vis_raw$NonAlcohol_Present[keep], 2),
    stringsAsFactors = FALSE
  )

  # Apply 3-SD next-value replacement to cells exceeding 3 SD & note affected rows
  rt_cols <- c("Alc_Absent", "Alc_Present", "NonAlc_Absent", "NonAlc_Present")
  flagged <- rep(FALSE, n_final)
  for (col in rt_cols) {
    z <- (an[[col]] - mean(an[[col]])) / sd(an[[col]])
    bad <- which(abs(z) > 3)
    if (length(bad) > 0L) {
      flagged[bad] <- TRUE
      an[[col]] <- replace_3sd_onepass(an[[col]])
    }
  }
  an$Notes[flagged] <- "Outlier >3SD replaced with next highest score"
  an$Alc_Stimuli <- (an$Alc_Present + an$Alc_Absent) / 2
  an$NonAlc_Stimuli <- (an$NonAlc_Present + an$NonAlc_Absent) / 2
  an$Alcohol_AB_Mdiff <- an$NonAlc_Stimuli - an$Alc_Stimuli
  an[["AUDIT\u200E_Z"]] <- as.numeric(scale(an$AUDIT_TOTAL))

  list(
    n_raw = n_raw, n_final = n_final,
    analysis_data = an, vis_raw = vis_raw,
    audit_raw = audit_raw, acq_raw = acq_raw, dmq_raw = dmq_raw,
    correct_lookup = correct_lookup,
    trials = bind_rows(trial_list),
    cb_map = data.frame(ID = ids_wb, id_mat = ids_mat, CB = cb, stringsAsFactors = FALSE)
  )
}

cat("=== Generating small synthetic dataset (N_raw = 50, N_final = 40) ===\n")
t_gen <- system.time({
  syn <- generate_synthetic(n_final = 40L, n_low_acc = 8L, n_nondrink = 1L,
                            n_incons = 1L, write_mats = TRUE, seed = 20261215L)
})[["elapsed"]]
saveRDS(syn, file.path(out_dir, "synthetic_small.rds"))
cat(sprintf("Generated small synthetic + 100 MAT files in %.3f s\n", t_gen))

# ---------------------------------------------------------------------------
# 2. Test G-ID (crosswalk gate) & G-DEC (decode gate) from MAT files
# ---------------------------------------------------------------------------
timings <- list()

t_gates <- system.time({
  vs_files <- sort(list.files(mat_dir, pattern = "^VS_.*\\.mat$", full.names = TRUE))
  au_files <- sort(list.files(mat_dir, pattern = "^AUDIT_.*\\.mat$", full.names = TRUE))
  au_df <- do.call(rbind, lapply(au_files, function(f) {
    m <- readMat(f)
    data.frame(
      id_mat = as.character(m$subID),
      sex = as.integer(m$sex),
      age = as.integer(m$age),
      CB = as.integer(m$CB),
      audit_sig = paste(as.integer(m$audit), collapse = ","),
      stringsAsFactors = FALSE
    )
  }))

  # G-ID crosswalk for retained rows
  an <- syn$analysis_data
  au_wb <- syn$audit_raw
  au_wb$audit_sig <- apply(au_wb[, paste0("AUDIT", 1:10)], 1, paste, collapse = ",")

  exact_hit <- an$ID %in% au_df$id_mat
  unmatched_wb <- an$ID[!exact_hit]
  unmatched_mat <- setdiff(au_df$id_mat, syn$audit_raw$ID)
  stopifnot(length(unmatched_wb) == 1L, length(unmatched_mat) == 1L)
  wb_row <- au_wb[au_wb$ID == unmatched_wb, ]
  mat_row <- au_df[au_df$id_mat == unmatched_mat, ]
  stopifnot(wb_row$Age == mat_row$age, wb_row$Sex == mat_row$sex,
            wb_row$audit_sig == mat_row$audit_sig)

  id_xwalk <- setNames(an$ID, an$ID)
  id_xwalk[unmatched_wb] <- unmatched_mat

  # Read VisualSearch MAT files for retained participants & test G-DEC
  bevs <- c("beer", "cola", "wine", "lemonade")
  lk <- syn$correct_lookup
  lk$key <- tolower(trimws(lk$basename))
  dec_list <- vector("list", nrow(an))
  order_df <- data.frame(ID = an$ID, CB = NA_integer_, block_str = NA_character_,
                         o = NA_real_, stringsAsFactors = FALSE)
  vs_by_id <- setNames(vs_files, vapply(vs_files, function(f) as.character(readMat(f)$subID), ""))

  for (idx in seq_len(nrow(an))) {
    wid <- an$ID[idx]
    mid <- id_xwalk[[wid]]
    m <- readMat(vs_by_id[[mid]])
    blk <- as.integer(m$block)
    bstr <- paste(blk, collapse = ",")
    stopifnot(bstr %in% c("1,2,3,4", "4,3,2,1"))
    order_df$CB[idx] <- as.integer(m$CB)
    order_df$block_str[idx] <- bstr
    order_df$o[idx] <- ifelse(bstr == "1,2,3,4", 1, -1)

    p_rows <- vector("list", 4)
    for (b in 1:4) {
      stims <- tolower(trimws(unlist(m[[paste0("stim.b", b)]])))
      hit <- match(stims, lk$key)
      stopifnot(!anyNA(hit))
      rt_dec <- as.numeric(m$response.time[, b]) + as.numeric(m$onset[, b])
      rbox <- as.integer(m$response.box[, b])
      ebox <- lk$expected_box[hit]
      p_rows[[b]] <- data.frame(
        ID = wid, beverage = bevs[b],
        target = lk$target[hit], presence = lk$presence[hit],
        display = stims, expected_box = ebox,
        response_box = rbox, correct = (rbox == ebox),
        rt = rt_dec, trial_in_block = seq_len(32L),
        stringsAsFactors = FALSE
      )
    }
    dec_list[[idx]] <- do.call(rbind, p_rows)
  }
  dec_trials <- bind_rows(dec_list)
  stopifnot(all(is.finite(dec_trials$rt) & dec_trials$rt > 0))
  # Verify 128 distinct displays and 16 present / 16 absent per beverage
  disp_chk <- dec_trials %>% group_by(ID) %>% summarise(nd = n_distinct(display), .groups = "drop")
  stopifnot(all(disp_chk$nd == 128L))
  # Compare against vis_raw
  vis_ret <- syn$vis_raw[match(an$ID, syn$vis_raw$ID), ]
  n_cells <- 0L; n_match <- 0L
  for (i in seq_len(nrow(an))) {
    wid <- an$ID[i]
    sub <- dec_trials[dec_trials$ID == wid, ]
    for (b in 1:4) {
      bv <- bevs[b]
      tag <- switch(bv, beer = "BeerT.Lemo", cola = "CokeT.Wine",
                    wine = "WineT.Coke", lemonade = "LemoT.Beer")
      for (pr in c("Absent", "Present")) {
        n_cells <- n_cells + 1L
        cname <- paste0(tag, "_", ifelse(pr == "Absent", "Abs", "Pres"))
        s2 <- sub[sub$beverage == bv & sub$presence == pr, ]
        nc_dec <- sum(s2$correct)
        nc_rel <- round(16 * vis_ret[[paste0(cname, "_Acc")]][i])
        rt_dec <- mean(s2$rt[s2$correct])
        rt_rel <- vis_ret[[cname]][i]
        if (nc_dec == nc_rel && abs(rt_dec - rt_rel) <= 0.005) n_match <- n_match + 1L
      }
    }
  }
  stopifnot(n_match / n_cells >= 0.99)
})[["elapsed"]]
timings$gates_gid_gdec <- t_gates
cat(sprintf("G-ID & G-DEC passed (%d/%d cells matched) in %.3f s\n", n_match, n_cells, t_gates))

# ---------------------------------------------------------------------------
# 3. Anchors A1 & A2 + cross-check with afex::aov_ez
# ---------------------------------------------------------------------------
an$D <- ((an$NonAlc_Present - an$Alc_Present) + (an$NonAlc_Absent - an$Alc_Absent)) / 2
a1_t <- t.test(an$D)
an_long <- an %>%
  select(ID, Alc_Present, Alc_Absent, NonAlc_Present, NonAlc_Absent) %>%
  pivot_longer(-ID, names_to = "cell", values_to = "rt") %>%
  separate(cell, into = c("target", "presence"), sep = "_")
a1_aov <- suppressMessages(aov_ez("ID", "rt", data = an_long,
                                  within = c("target", "presence"), type = 3))
stopifnot(abs(unname(a1_t$statistic)^2 - a1_aov$anova_table["target", "F"]) < 1e-8)

a2_lm <- lm(Alcohol_AB_Mdiff ~ AUDIT_TOTAL, data = an)
stopifnot(all(is.finite(coef(a2_lm))))
cat("Anchors A1 (t^2 == F verified) & A2 verified.\n")

# ---------------------------------------------------------------------------
# 4. T1-01: Block order in the model (C1 & C2, + cross-check + diagnostics)
# ---------------------------------------------------------------------------
timings$T1_01 <- system.time({
  d01 <- left_join(an, order_df, by = "ID")
  m01_c1 <- lm(D ~ o, data = d01)
  ci01_c1 <- confint(m01_c1)["(Intercept)", ]

  # Cross-check with afex::aov_ez + emmeans equal weights
  d01_long <- left_join(an_long, order_df[, c("ID", "block_str")], by = "ID") %>%
    mutate(order = factor(block_str))
  aov01 <- suppressMessages(aov_ez("ID", "rt", data = d01_long,
                                   within = c("target", "presence"),
                                   between = "order", type = 3))
  em01 <- emmeans(aov01, ~ target)
  con01 <- contrast(em01, list(NonAlc_minus_Alc = c(-1, 1)))
  con01_s <- summary(con01, infer = c(TRUE, TRUE))
  t_lm <- summary(m01_c1)$coefficients["(Intercept)", "t value"]
  F_aov <- aov01$anova_table["target", "F"]
  stopifnot(abs(coef(m01_c1)["(Intercept)"] - con01_s$estimate) < 1e-10)
  stopifnot(abs(t_lm^2 - F_aov) < 1e-8)
  stopifnot(abs(ci01_c1[1] - con01_s$lower.CL) < 1e-8)

  # C2 leg
  m01_c2 <- lm(Alcohol_AB_Mdiff ~ AUDIT_TOTAL + o, data = d01)
  ci01_c2 <- confint(m01_c2)["AUDIT_TOTAL", ]
  # Unlabelled diagnostics
  tab_ord <- table(syn$cb_map$CB, seq_len(syn$n_raw) <= syn$n_final)
  ft_ord <- fisher.test(tab_ord)
  m01_int <- lm(Alcohol_AB_Mdiff ~ AUDIT_TOTAL * o, data = d01)
  stopifnot(all(is.finite(ci01_c2)), is.finite(ft_ord$p.value))
})[["elapsed"]]
cat(sprintf("T1-01 passed (lm == aov_ez/emmeans verified) in %.3f s\n", timings$T1_01))

# ---------------------------------------------------------------------------
# 5. T1-02: Robust MM regression (Primary KS2014 + Fallbacks F1 & F2 + diagnostics)
# ---------------------------------------------------------------------------
timings$T1_02_primary <- system.time({
  set.seed(20200131)
  w_p <- character()
  fit02_p <- withCallingHandlers(
    lmrob(Alcohol_AB_Mdiff ~ AUDIT_TOTAL, data = an, setting = "KS2014"),
    warning = function(w) { w_p <<- c(w_p, conditionMessage(w)); invokeRestart("muffleWarning") }
  )
  s02_p <- summary(fit02_p)$coefficients["AUDIT_TOTAL", ]
  ci02_p <- s02_p["Estimate"] + c(-1, 1) * qt(0.975, nrow(an) - 2) * s02_p["Std. Error"]
  stopifnot(fit02_p$converged, length(w_p) == 0L, all(is.finite(ci02_p)))
})[["elapsed"]]

timings$T1_02_F1 <- system.time({
  set.seed(20200131)
  base_ks <- lmrob.control(setting = "KS2014")
  ctrl_f1 <- lmrob.control(setting = "KS2014",
                           max.it = base_ks$max.it * 10L,
                           k.max = base_ks$k.max * 10L,
                           maxit.scale = base_ks$maxit.scale * 10L,
                           nResample = 5000L)
  w_f1 <- character()
  fit02_f1 <- withCallingHandlers(
    lmrob(Alcohol_AB_Mdiff ~ AUDIT_TOTAL, data = an, control = ctrl_f1),
    warning = function(w) { w_f1 <<- c(w_f1, conditionMessage(w)); invokeRestart("muffleWarning") }
  )
  stopifnot(fit02_f1$converged, length(w_f1) == 0L)
})[["elapsed"]]

timings$T1_02_F2 <- system.time({
  set.seed(20200131)
  w_f2 <- character()
  fit02_f2 <- withCallingHandlers(
    lmrob(Alcohol_AB_Mdiff ~ AUDIT_TOTAL, data = an),
    warning = function(w) { w_f2 <<- c(w_f2, conditionMessage(w)); invokeRestart("muffleWarning") }
  )
  stopifnot(fit02_f2$converged, length(w_f2) == 0L)
  # Diagnostics
  loo_b <- vapply(seq_len(nrow(an)), function(i) coef(lm(Alcohol_AB_Mdiff ~ AUDIT_TOTAL, data = an[-i, ]))[["AUDIT_TOTAL"]], 0)
  dfb <- dfbetas(a2_lm)[, "AUDIT_TOTAL"]
  hats <- hatvalues(a2_lm)
  cooks <- cooks.distance(a2_lm)
  sp <- suppressWarnings(cor.test(an$AUDIT_TOTAL, an$Alcohol_AB_Mdiff, method = "spearman"))
  stopifnot(all(is.finite(loo_b)), is.finite(sp$estimate))
})[["elapsed"]]
cat(sprintf("T1-02 passed: primary %.3f s, F1 %.3f s, F2 %.3f s\n",
            timings$T1_02_primary, timings$T1_02_F1, timings$T1_02_F2))

# ---------------------------------------------------------------------------
# 6. T1-03: Treatment of extreme RTs (verification steps 1-3, restored, unlabelled cells)
# ---------------------------------------------------------------------------
timings$T1_03 <- system.time({
  vr <- syn$vis_raw[match(an$ID, syn$vis_raw$ID), ]
  # Step 1: collapsed raw means == equal-weighted mean of two beverage means
  stopifnot(max(abs(vr$Alcohol_Absent - (vr$BeerT.Lemo_Abs + vr$WineT.Coke_Abs) / 2)) < 1e-10)
  stopifnot(max(abs(vr$Alcohol_Present - (vr$BeerT.Lemo_Pres + vr$WineT.Coke_Pres) / 2)) < 1e-10)
  stopifnot(max(abs(vr$NonAlcohol_Absent - (vr$CokeT.Wine_Abs + vr$LemoT.Beer_Abs) / 2)) < 1e-10)
  stopifnot(max(abs(vr$NonAlcohol_Present - (vr$CokeT.Wine_Pres + vr$LemoT.Beer_Pres) / 2)) < 1e-10)
  # Step 2 & 3: unnoted rows match on 2-decimal ties-away-from-zero grid; diffs only on noted rows
  unnoted <- an$Notes == ""
  raw_cols <- c("Alcohol_Absent", "Alcohol_Present", "NonAlcohol_Absent", "NonAlcohol_Present")
  an_cols <- c("Alc_Absent", "Alc_Present", "NonAlc_Absent", "NonAlc_Present")
  for (k in 1:4) {
    r2 <- round_half_away(vr[[raw_cols[k]]], 2)
    stopifnot(all(abs(r2[unnoted] - an[[an_cols[k]]][unnoted]) < 1e-10))
    diff_rows <- which(abs(r2 - an[[an_cols[k]]]) >= 1e-10)
    stopifnot(all(!unnoted[diff_rows]))
  }
  # Restored cells
  D_rest <- ((round_half_away(vr$NonAlcohol_Present, 2) - round_half_away(vr$Alcohol_Present, 2)) +
               (round_half_away(vr$NonAlcohol_Absent, 2) - round_half_away(vr$Alcohol_Absent, 2))) / 2
  t03_c1 <- t.test(D_rest)
  m03_c2 <- lm(D_rest ~ an$AUDIT_TOTAL)
  # Unlabelled: registered removal rule (>= 2 RT cells beyond 3 SD)
  z_raw <- sapply(raw_cols, function(c) abs((vr[[c]] - mean(vr[[c]])) / sd(vr[[c]])) > 3)
  rem_idx <- rowSums(z_raw) >= 2L
  if (sum(!rem_idx) >= 3L) {
    t03_rem <- t.test(an$D[!rem_idx])
    m03_rem <- lm(Alcohol_AB_Mdiff ~ AUDIT_TOTAL, data = an[!rem_idx, ])
  }
  # Unlabelled: trial-level medians (from decoded trials)
  med_cells <- dec_trials %>%
    filter(correct) %>%
    group_by(ID, beverage, target, presence) %>%
    summarise(med_rt = median(rt), .groups = "drop") %>%
    group_by(ID, target, presence) %>%
    summarise(cell_rt = mean(med_rt), .groups = "drop") %>%
    pivot_wider(names_from = c(target, presence), values_from = cell_rt)
  D_med <- ((med_cells$`Non-alcoholic_Present` - med_cells$Alcoholic_Present) +
              (med_cells$`Non-alcoholic_Absent` - med_cells$Alcoholic_Absent)) / 2
  t03_med <- t.test(D_med)
  stopifnot(is.finite(t03_c1$estimate), is.finite(coef(m03_c2)[2]), is.finite(t03_med$estimate))
})[["elapsed"]]
cat(sprintf("T1-03 passed in %.3f s\n", timings$T1_03))

# ---------------------------------------------------------------------------
# 7. T1-04: Registered simultaneous regression (C2; separate)
# ---------------------------------------------------------------------------
timings$T1_04 <- system.time({
  acq_ret <- syn$acq_raw[match(an$ID, syn$acq_raw$ID), ]
  dmq_ret <- syn$dmq_raw[match(an$ID, syn$dmq_raw$ID), ]
  acq_items <- as.matrix(acq_ret[, paste0("acq.", 1:12)])
  dmq_items <- as.matrix(dmq_ret[, paste0("dmq.", 1:12)])
  stopifnot(all(acq_items >= 1 & acq_items <= 7), all(dmq_items >= 1 & dmq_items <= 5))
  stopifnot(all(rowSums(acq_items) == an$ACQ_Total), all(rowSums(dmq_items) == an$DMQ_TOTAL))
  d04 <- an %>% mutate(ACQ_mean = rowMeans(acq_items), DMQ_mean = rowMeans(dmq_items))
  m04 <- lm(Alcohol_AB_Mdiff ~ AUDIT_TOTAL + ACQ_mean + DMQ_mean, data = d04)
  v04 <- car::vif(m04)
  ci04 <- confint(m04)["AUDIT_TOTAL", ]
  stopifnot(all(is.finite(ci04)), all(is.finite(v04)))
})[["elapsed"]]
cat(sprintf("T1-04 passed in %.3f s\n", timings$T1_04))

# ---------------------------------------------------------------------------
# 8. T1-05: Reliability of condition RTs and AB index (C3-A & C3-B; core)
#    Run scaled synthetic (500 splits, 100 bootstrap x 50 inner splits) AND verify
#    anchor alpha == psych::alpha, MCSE batching, jackknife, Fisher-z, odd-even, formula.
# ---------------------------------------------------------------------------
run_t1_05 <- function(dec_df, ids, n_splits = 500L, n_boot = 100L, n_inner = 50L,
                      n_batches = 10L) {
  n_p <- length(ids)
  bevs <- c("beer", "cola", "wine", "lemonade")

  # Anchor: 4 condition 99x32 matrices with columns fixed by stimulus identity, incorrect = NA
  conds <- expand.grid(target = c("Alcoholic", "Non-alcoholic"),
                       presence = c("Present", "Absent"),
                       stringsAsFactors = FALSE)
  alpha_explicit <- function(mat) {
    S <- cov(mat, use = "pairwise.complete.obs")
    k <- ncol(mat)
    (k / (k - 1)) * (1 - sum(diag(S)) / sum(S))
  }
  anchor_mats <- vector("list", 4)
  anchor_alphas <- numeric(4)
  for (c_i in 1:4) {
    sub <- dec_df[dec_df$target == conds$target[c_i] & dec_df$presence == conds$presence[c_i], ]
    stims <- sort(unique(sub$display))
    stopifnot(length(stims) == 32L)
    mat <- matrix(NA_real_, nrow = n_p, ncol = 32L)
    r_idx <- match(sub$ID, ids)
    c_idx <- match(sub$display, stims)
    ok <- sub$correct
    mat[cbind(r_idx[ok], c_idx[ok])] <- sub$rt[ok]
    anchor_mats[[c_i]] <- mat
    # Gate: >= 30 participants per item pair, positive item & total variances
    present_ind <- !is.na(mat)
    pair_n <- crossprod(present_ind)
    stopifnot(min(pair_n) >= 30L)
    S <- cov(mat, use = "pairwise.complete.obs")
    stopifnot(all(diag(S) > 0), sum(S) > 0)
    a_exp <- alpha_explicit(mat)
    a_psy <- suppressWarnings(suppressMessages(
      psych::alpha(mat, check.keys = FALSE, warnings = FALSE)$total$raw_alpha
    ))
    stopifnot(abs(a_exp - a_psy) < 1e-10)
    anchor_alphas[c_i] <- a_exp
  }

  # Gate: every participant has >= 2 correct trials in each of the 8 beverage x presence cells
  cell_lists <- vector("list", 8)
  cell_meta <- expand.grid(beverage = bevs, presence = c("Present", "Absent"),
                           stringsAsFactors = FALSE)
  for (g in 1:8) {
    sub <- dec_df[dec_df$beverage == cell_meta$beverage[g] &
                    dec_df$presence == cell_meta$presence[g] & dec_df$correct, ]
    sp <- split(sub$rt, factor(sub$ID, levels = ids))
    stopifnot(all(lengths(sp) >= 2L))
    cell_lists[[g]] <- sp
  }

  # Precompute half-means per participant x split for each of the 8 cells (n_p x n_splits)
  set.seed(20261215)
  halfA <- vector("list", 8)
  halfB <- vector("list", 8)
  for (g in 1:8) {
    mA <- matrix(NA_real_, nrow = n_p, ncol = n_splits)
    mB <- matrix(NA_real_, nrow = n_p, ncol = n_splits)
    sp <- cell_lists[[g]]
    for (i in seq_len(n_p)) {
      v <- sp[[i]]
      nv <- length(v)
      kA_base <- nv %/% 2L
      rem <- nv %% 2L
      for (s in seq_len(n_splits)) {
        kA <- kA_base + if (rem == 1L) sample.int(2L, 1L) - 1L else 0L
        idxA <- sample.int(nv, kA)
        mA[i, s] <- mean(v[idxA])
        mB[i, s] <- mean(v[-idxA])
      }
    }
    halfA[[g]] <- mA
    halfB[[g]] <- mB
  }

  # Combine beverages into 4 Target x Presence cells
  # cell_meta order: 1 beer Pres, 2 cola Pres, 3 wine Pres, 4 lem Pres,
  #                  5 beer Abs,  6 cola Abs,  7 wine Abs,  8 lem Abs
  cA <- list(
    alc_pres    = (halfA[[1]] + halfA[[3]]) / 2,
    alc_abs     = (halfA[[5]] + halfA[[7]]) / 2,
    nonalc_pres = (halfA[[2]] + halfA[[4]]) / 2,
    nonalc_abs  = (halfA[[6]] + halfA[[8]]) / 2
  )
  cB <- list(
    alc_pres    = (halfB[[1]] + halfB[[3]]) / 2,
    alc_abs     = (halfB[[5]] + halfB[[7]]) / 2,
    nonalc_pres = (halfB[[2]] + halfB[[4]]) / 2,
    nonalc_abs  = (halfB[[6]] + halfB[[8]]) / 2
  )

  # Vectorised columnwise Pearson r & Spearman-Brown
  col_sb <- function(X, Y) {
    Xc <- sweep(X, 2L, colMeans(X))
    Yc <- sweep(Y, 2L, colMeans(Y))
    r <- colSums(Xc * Yc) / sqrt(colSums(Xc^2) * colSums(Yc^2))
    2 * r / (1 + r)
  }

  # Columnwise one-pass 3-SD replacement
  col_replace_3sd <- function(M) {
    out <- M
    for (j in seq_len(ncol(M))) out[, j] <- replace_3sd_onepass(M[, j])
    out
  }

  sb_cond <- lapply(names(cA), function(nm) col_sb(cA[[nm]], cB[[nm]]))
  names(sb_cond) <- names(cA)

  abA <- ((col_replace_3sd(cA$nonalc_pres) + col_replace_3sd(cA$nonalc_abs)) -
            (col_replace_3sd(cA$alc_pres) + col_replace_3sd(cA$alc_abs))) / 2
  abB <- ((col_replace_3sd(cB$nonalc_pres) + col_replace_3sd(cB$nonalc_abs)) -
            (col_replace_3sd(cB$alc_pres) + col_replace_3sd(cB$alc_abs))) / 2
  sb_ab <- col_sb(abA, abB)

  # MCSE from batches
  b_size <- n_splits %/% n_batches
  batch_meds <- vapply(seq_len(n_batches), function(b) {
    median(sb_ab[((b - 1L) * b_size + 1L):(b * b_size)])
  }, 0)
  mcse_ab <- sd(batch_meds) / sqrt(n_batches)

  # Participant bootstrap
  set.seed(20261216)
  boot_ab <- numeric(n_boot)
  boot_cond <- matrix(NA_real_, nrow = n_boot, ncol = 4L)
  boot_alpha <- matrix(NA_real_, nrow = n_boot, ncol = 4L)
  for (b in seq_len(n_boot)) {
    p_idx <- sample.int(n_p, n_p, replace = TRUE)
    s_idx <- sample.int(n_splits, n_inner, replace = FALSE)
    # Anchor alphas on same resamples
    for (c_i in 1:4) boot_alpha[b, c_i] <- alpha_explicit(anchor_mats[[c_i]][p_idx, , drop = FALSE])
    # Condition split-half
    for (c_i in 1:4) {
      nm <- names(cA)[c_i]
      boot_cond[b, c_i] <- median(col_sb(cA[[nm]][p_idx, s_idx, drop = FALSE],
                                         cB[[nm]][p_idx, s_idx, drop = FALSE]))
    }
    # AB index with replacement step inside each half
    rA_np <- col_replace_3sd(cA$nonalc_pres[p_idx, s_idx, drop = FALSE])
    rA_na <- col_replace_3sd(cA$nonalc_abs[p_idx, s_idx, drop = FALSE])
    rA_ap <- col_replace_3sd(cA$alc_pres[p_idx, s_idx, drop = FALSE])
    rA_aa <- col_replace_3sd(cA$alc_abs[p_idx, s_idx, drop = FALSE])
    rB_np <- col_replace_3sd(cB$nonalc_pres[p_idx, s_idx, drop = FALSE])
    rB_na <- col_replace_3sd(cB$nonalc_abs[p_idx, s_idx, drop = FALSE])
    rB_ap <- col_replace_3sd(cB$alc_pres[p_idx, s_idx, drop = FALSE])
    rB_aa <- col_replace_3sd(cB$alc_abs[p_idx, s_idx, drop = FALSE])
    boot_ab[b] <- median(col_sb(((rA_np + rA_na) - (rA_ap + rA_aa)) / 2,
                                ((rB_np + rB_na) - (rB_ap + rB_aa)) / 2))
  }
  stopifnot(mean(is.finite(sb_ab)) >= 0.99, mean(is.finite(boot_ab)) >= 0.99)

  # Jackknife SE for anchor alphas
  jk_se <- vapply(1:4, function(c_i) {
    vals <- vapply(seq_len(n_p), function(i) alpha_explicit(anchor_mats[[c_i]][-i, , drop = FALSE]), 0)
    sqrt((n_p - 1) / n_p * sum((vals - mean(vals))^2))
  }, 0)

  # Odd-even split cross-check
  oe_means <- dec_df %>%
    filter(correct) %>%
    mutate(half = ifelse(trial_in_block %% 2L == 1L, "O", "E")) %>%
    group_by(ID, beverage, target, presence, half) %>%
    summarise(m = mean(rt), .groups = "drop") %>%
    group_by(ID, target, presence, half) %>%
    summarise(cm = mean(m), .groups = "drop") %>%
    pivot_wider(names_from = c(target, presence, half), values_from = cm)
  oe_O <- ((oe_means$`Non-alcoholic_Present_O` + oe_means$`Non-alcoholic_Absent_O`) -
             (oe_means$Alcoholic_Present_O + oe_means$Alcoholic_Absent_O)) / 2
  oe_E <- ((oe_means$`Non-alcoholic_Present_E` + oe_means$`Non-alcoholic_Absent_E`) -
             (oe_means$Alcoholic_Present_E + oe_means$Alcoholic_Absent_E)) / 2
  r_oe <- cor(oe_O, oe_E)
  sb_oe <- 2 * r_oe / (1 + r_oe)

  # Classical difference-score formula cross-check
  x_alc <- (an$Alc_Present + an$Alc_Absent) / 2
  y_non <- (an$NonAlc_Present + an$NonAlc_Absent) / 2
  # Mosier composite reliability for Alc and NonAlc
  mosier <- function(v1, v2, c12, r1, r2) {
    (v1 * r1 + v2 * r2 + 2 * c12) / (v1 + v2 + 2 * c12)
  }
  r_alc <- mosier(var(an$Alc_Present), var(an$Alc_Absent),
                  cov(an$Alc_Present, an$Alc_Absent), anchor_alphas[1], anchor_alphas[3])
  r_non <- mosier(var(an$NonAlc_Present), var(an$NonAlc_Absent),
                  cov(an$NonAlc_Present, an$NonAlc_Absent), anchor_alphas[2], anchor_alphas[4])
  r_D <- (var(x_alc) * r_alc + var(y_non) * r_non - 2 * cov(x_alc, y_non)) /
    (var(x_alc) + var(y_non) - 2 * cov(x_alc, y_non))

  list(anchor_alphas = anchor_alphas, ab_med = median(sb_ab),
       ab_ci = quantile(boot_ab, c(0.025, 0.975), type = 7),
       mcse_ab = mcse_ab, jk_se = jk_se, sb_oe = sb_oe, r_D = r_D)
}

timings$T1_05_small <- system.time({
  res05 <- run_t1_05(dec_trials, an$ID, n_splits = 500L, n_boot = 100L, n_inner = 50L, n_batches = 10L)
})[["elapsed"]]
cat(sprintf("T1-05 small (N=40, 500 splits, 100x50 boot) passed in %.3f s (AB med=%.3f, r_D=%.3f)\n",
            timings$T1_05_small, res05$ab_med, res05$r_D))

# ---------------------------------------------------------------------------
# 9. T1-06: Recurring displays LMM (Primary + F1..F4 + unlabelled diagnostics)
# ---------------------------------------------------------------------------
d06 <- dec_trials %>%
  filter(correct) %>%
  mutate(
    target_c = ifelse(target == "Non-alcoholic", 0.5, -0.5),
    presence_c = ifelse(presence == "Absent", 0.5, -0.5),
    id = factor(ID),
    display = factor(display),
    expected_box = factor(expected_box)
  )
stopifnot(nlevels(d06$display) == 128L)
# Check each display is within one beverage and one presence level
d06_chk <- d06 %>% group_by(display) %>%
  summarise(nb = n_distinct(beverage), np = n_distinct(presence), .groups = "drop")
stopifnot(all(d06_chk$nb == 1L & d06_chk$np == 1L))

ctrl06 <- lmerControl(optimizer = "bobyqa", optCtrl = list(maxfun = 2e5))
check_lmm <- function(fit, allow_singular = FALSE) {
  conv_msgs <- fit@optinfo$conv$lme4$messages
  sing <- isSingular(fit, tol = 1e-4)
  s <- summary(fit)$coefficients["target_c", ]
  ci <- s["Estimate"] + c(-1, 1) * qt(0.975, s["df"]) * s["Std. Error"]
  list(est = unname(s["Estimate"]), se = unname(s["Std. Error"]),
       df = unname(s["df"]), ci = unname(ci),
       conv_ok = is.null(conv_msgs), singular = sing,
       pass = is.null(conv_msgs) && (allow_singular || !sing))
}

timings$T1_06_primary <- system.time({
  f06_p <- lmer(rt ~ target_c * presence_c + (1 + target_c * presence_c | id) + (1 | display),
                data = d06, REML = TRUE, control = ctrl06)
  c06_p <- check_lmm(f06_p)
})[["elapsed"]]
timings$T1_06_F1 <- system.time({
  f06_f1 <- lmer(rt ~ target_c * presence_c + (1 + target_c + presence_c | id) + (1 | display),
                 data = d06, REML = TRUE, control = ctrl06)
  c06_f1 <- check_lmm(f06_f1)
})[["elapsed"]]
timings$T1_06_F2 <- system.time({
  f06_f2 <- lmer(rt ~ target_c * presence_c + (1 + target_c + presence_c || id) + (1 | display),
                 data = d06, REML = TRUE, control = ctrl06)
  c06_f2 <- check_lmm(f06_f2)
})[["elapsed"]]
timings$T1_06_F3 <- system.time({
  f06_f3 <- lmer(rt ~ target_c * presence_c + (1 + target_c | id) + (1 | display),
                 data = d06, REML = TRUE, control = ctrl06)
  c06_f3 <- check_lmm(f06_f3)
})[["elapsed"]]
timings$T1_06_F4 <- system.time({
  f06_f4 <- lmer(rt ~ target_c * presence_c + (1 + target_c || id) + (1 | display),
                 data = d06, REML = TRUE, control = ctrl06)
  c06_f4 <- check_lmm(f06_f4, allow_singular = TRUE)
})[["elapsed"]]
timings$T1_06_diag <- system.time({
  # Unlabelled diagnostics: no display intercept, + (1|expected_box), log RT, pair effects
  f06_nodisp <- lmer(rt ~ target_c * presence_c + (1 + target_c * presence_c | id),
                     data = d06, REML = TRUE, control = ctrl06)
  f06_pos <- lmer(rt ~ target_c * presence_c + (1 + target_c * presence_c | id) +
                    (1 | display) + (1 | expected_box),
                  data = d06, REML = TRUE, control = ctrl06)
  f06_log <- lmer(log(rt) ~ target_c * presence_c + (1 + target_c * presence_c | id) + (1 | display),
                  data = d06, REML = TRUE, control = ctrl06)
  # Pair-specific Target effects and Target x Pair with equal weights over orders
  vr <- syn$vis_raw[match(an$ID, syn$vis_raw$ID), ]
  d_pair <- data.frame(
    o = order_df$o,
    pair_bl = ((vr$LemoT.Beer_Pres - vr$BeerT.Lemo_Pres) + (vr$LemoT.Beer_Abs - vr$BeerT.Lemo_Abs)) / 2,
    pair_wc = ((vr$CokeT.Wine_Pres - vr$WineT.Coke_Pres) + (vr$CokeT.Wine_Abs - vr$WineT.Coke_Abs)) / 2
  )
  m_bl <- lm(pair_bl ~ o, data = d_pair)
  m_wc <- lm(pair_wc ~ o, data = d_pair)
  m_diff <- lm((pair_bl - pair_wc) ~ o, data = d_pair)
  stopifnot(all(is.finite(c(coef(m_bl)[1], coef(m_wc)[1], coef(m_diff)[1]))))
})[["elapsed"]]
cat(sprintf("T1-06 passed: primary %.3f s (sing=%s), F1 %.3f s, F2 %.3f s, F3 %.3f s, F4 %.3f s, diag %.3f s\n",
            timings$T1_06_primary, c06_p$singular, timings$T1_06_F1, timings$T1_06_F2,
            timings$T1_06_F3, timings$T1_06_F4, timings$T1_06_diag))
# Verify || actually dropped correlations in F2 and F4
cat("F2 VarCorr groups:", length(VarCorr(f06_f2)), "F4 VarCorr groups:", length(VarCorr(f06_f4)), "\n")

# ---------------------------------------------------------------------------
# 10. T1-07: Proportional AB index (C2; separate)
# ---------------------------------------------------------------------------
timings$T1_07 <- system.time({
  stopifnot(all(an$NonAlc_Stimuli > 0 & is.finite(an$NonAlc_Stimuli)),
            all(an$Alc_Stimuli > 0 & is.finite(an$Alc_Stimuli)))
  d07 <- an %>% mutate(
    AB_log = log(NonAlc_Stimuli) - log(Alc_Stimuli),
    mean_rt_c = ((Alc_Present + Alc_Absent + NonAlc_Present + NonAlc_Absent) / 4) -
      mean((Alc_Present + Alc_Absent + NonAlc_Present + NonAlc_Absent) / 4),
    AB_pres = NonAlc_Present - Alc_Present,
    AB_abs = NonAlc_Absent - Alc_Absent
  )
  m07_a <- lm(scale(Alcohol_AB_Mdiff) ~ scale(AUDIT_TOTAL), data = d07)
  m07_l <- lm(scale(AB_log) ~ scale(AUDIT_TOTAL), data = d07)
  ci07_l <- confint(m07_l)[2, ]
  # Unlabelled diagnostics
  m07_adj <- lm(Alcohol_AB_Mdiff ~ AUDIT_TOTAL + mean_rt_c, data = d07)
  r_spd <- cor.test(d07$AUDIT_TOTAL, d07$mean_rt_c)
  m07_p <- lm(AB_pres ~ AUDIT_TOTAL, data = d07)
  m07_ab <- lm(AB_abs ~ AUDIT_TOTAL, data = d07)
  stopifnot(all(is.finite(ci07_l)), is.finite(r_spd$estimate),
            is.finite(coef(m07_p)[2]), is.finite(coef(m07_ab)[2]))
})[["elapsed"]]
cat(sprintf("T1-07 passed in %.3f s\n", timings$T1_07))

# ---------------------------------------------------------------------------
# 11. T1-08: Accuracy screen (SC5, C1, C2; separate)
# ---------------------------------------------------------------------------
timings$T1_08 <- system.time({
  vr_all <- syn$vis_raw
  au_all <- syn$audit_raw
  acc_cols <- grep("_Acc$", names(vr_all), value = TRUE)
  rt8_cols <- sub("_Acc$", "", acc_cols)
  # Gate: 8 accuracy fractions on 1/16 grid
  acc_mat <- as.matrix(vr_all[, acc_cols])
  stopifnot(all(abs(acc_mat * 16 - round(acc_mat * 16)) < 1e-10))
  n_correct_128 <- rowSums(round(acc_mat * 16))
  has_all8 <- apply(as.matrix(vr_all[, rt8_cols]), 1, function(r) all(is.finite(r)))
  is_incons <- nzchar(au_all$Notes)
  stopifnot(sum(is_incons) == 1L)
  is_drinker <- au_all$AUDIT_TOTAL > 0L

  D_all <- ((vr_all$NonAlcohol_Present - vr_all$Alcohol_Present) +
              (vr_all$NonAlcohol_Absent - vr_all$Alcohol_Absent)) / 2
  d08 <- data.frame(
    ID = vr_all$ID, retained = vr_all$ID %in% an$ID,
    n_correct = n_correct_128, is_drinker = is_drinker,
    is_incons = is_incons, has_all8 = has_all8,
    AUDIT_TOTAL = au_all$AUDIT_TOTAL, D = D_all,
    stringsAsFactors = FALSE
  )
  # Baseline (original retained with raw unmodified scores)
  base_d <- d08[d08$retained, ]
  b_m <- t.test(base_d$D); b_s <- lm(D ~ AUDIT_TOTAL, data = base_d)
  # (a) floor64
  f64_d <- d08[d08$is_drinker & !d08$is_incons & d08$n_correct >= 64L & d08$has_all8, ]
  f64_m <- t.test(f64_d$D); f64_s <- lm(D ~ AUDIT_TOTAL, data = f64_d)
  # (b) nofloor
  nf_elig <- d08[d08$is_drinker & !d08$is_incons, ]
  nf_O <- nf_elig[nf_elig$has_all8, ]
  nf_U <- nf_elig[!nf_elig$has_all8, ]
  nf_m <- t.test(nf_O$D); nf_s <- lm(D ~ AUDIT_TOTAL, data = nf_O)
  # Tipping conditions
  xbar_OU <- mean(nf_elig$AUDIT_TOTAL)
  tip_mean_rhs <- -sum(nf_O$D)
  tip_slope_rhs <- -sum((nf_O$AUDIT_TOTAL - xbar_OU) * nf_O$D)
  # Speed-accuracy diagnostic in retained sample
  vr_ret <- vr_all[vr_all$ID %in% an$ID, ]
  acc_alc <- rowMeans(vr_ret[, c("BeerT.Lemo_Abs_Acc", "BeerT.Lemo_Pres_Acc",
                                 "WineT.Coke_Abs_Acc", "WineT.Coke_Pres_Acc")])
  acc_non <- rowMeans(vr_ret[, c("CokeT.Wine_Abs_Acc", "CokeT.Wine_Pres_Acc",
                                 "LemoT.Beer_Abs_Acc", "LemoT.Beer_Pres_Acc")])
  t_acc <- t.test(acc_alc - acc_non)
  stopifnot(is.finite(f64_m$estimate), is.finite(nf_m$estimate),
            is.finite(tip_mean_rhs), is.finite(tip_slope_rhs), is.finite(t_acc$estimate))
})[["elapsed"]]
cat(sprintf("T1-08 passed in %.3f s\n", timings$T1_08))

# ---------------------------------------------------------------------------
# 12. Full-scale (N_raw=129, N_final=99) timing probes for wall-time projection
# ---------------------------------------------------------------------------
cat("\n=== Full-scale (N_raw=129, N_final=99) timing probes ===\n")
syn_full <- generate_synthetic(n_final = 99L, n_low_acc = 27L, n_nondrink = 2L,
                               n_incons = 1L, write_mats = FALSE, seed = 20261216L)
an99 <- syn_full$analysis_data
tr99 <- syn_full$trials[syn_full$trials$id_wb %in% an99$ID, ]
tr99$ID <- tr99$id_wb

# Time T1-06 at full N=99 (~12,165 correct trials) across Primary + F1..F4 + diagnostics
d06_99 <- tr99 %>%
  filter(correct) %>%
  mutate(target_c = ifelse(target == "Non-alcoholic", 0.5, -0.5),
         presence_c = ifelse(presence == "Absent", 0.5, -0.5),
         id = factor(ID), display = factor(display),
         expected_box = factor(expected_box))

full_timings <- list()
full_timings$T1_06_primary <- system.time(
  lmer(rt ~ target_c * presence_c + (1 + target_c * presence_c | id) + (1 | display),
       data = d06_99, REML = TRUE, control = ctrl06)
)[["elapsed"]]
full_timings$T1_06_F1 <- system.time(
  lmer(rt ~ target_c * presence_c + (1 + target_c + presence_c | id) + (1 | display),
       data = d06_99, REML = TRUE, control = ctrl06)
)[["elapsed"]]
full_timings$T1_06_F2 <- system.time(
  lmer(rt ~ target_c * presence_c + (1 + target_c + presence_c || id) + (1 | display),
       data = d06_99, REML = TRUE, control = ctrl06)
)[["elapsed"]]
full_timings$T1_06_F3 <- system.time(
  lmer(rt ~ target_c * presence_c + (1 + target_c | id) + (1 | display),
       data = d06_99, REML = TRUE, control = ctrl06)
)[["elapsed"]]
full_timings$T1_06_F4 <- system.time(
  lmer(rt ~ target_c * presence_c + (1 + target_c || id) + (1 | display),
       data = d06_99, REML = TRUE, control = ctrl06)
)[["elapsed"]]
full_timings$T1_06_diag <- system.time({
  lmer(rt ~ target_c * presence_c + (1 + target_c * presence_c | id),
       data = d06_99, REML = TRUE, control = ctrl06)
  lmer(rt ~ target_c * presence_c + (1 + target_c * presence_c | id) + (1 | display) + (1 | expected_box),
       data = d06_99, REML = TRUE, control = ctrl06)
  lmer(log(rt) ~ target_c * presence_c + (1 + target_c * presence_c | id) + (1 | display),
       data = d06_99, REML = TRUE, control = ctrl06)
})[["elapsed"]]

# Time T1-05 components at full N=99:
#   (a) 500 splits (scales linearly to 5,000 and 20,000)
#   (b) 100 bootstrap resamples x 200 inner splits (scales linearly to 2,000 x 200)
t05_prep_500 <- system.time({
  # Reuse exact logic on N=99
  ids99 <- an99$ID
  bevs <- c("beer", "cola", "wine", "lemonade")
  cell_meta <- expand.grid(beverage = bevs, presence = c("Present", "Absent"), stringsAsFactors = FALSE)
  cell_lists99 <- lapply(1:8, function(g) {
    sub <- tr99[tr99$beverage == cell_meta$beverage[g] &
                  tr99$presence == cell_meta$presence[g] & tr99$correct, ]
    split(sub$rt, factor(sub$ID, levels = ids99))
  })
  n_sp_probe <- 500L
  set.seed(20261215)
  halfA99 <- vector("list", 8); halfB99 <- vector("list", 8)
  for (g in 1:8) {
    mA <- matrix(NA_real_, 99L, n_sp_probe); mB <- matrix(NA_real_, 99L, n_sp_probe)
    sp <- cell_lists99[[g]]
    for (i in 1:99) {
      v <- sp[[i]]; nv <- length(v); kA_base <- nv %/% 2L; rem <- nv %% 2L
      for (s in seq_len(n_sp_probe)) {
        kA <- kA_base + if (rem == 1L) sample.int(2L, 1L) - 1L else 0L
        idxA <- sample.int(nv, kA)
        mA[i, s] <- mean(v[idxA]); mB[i, s] <- mean(v[-idxA])
      }
    }
    halfA99[[g]] <- mA; halfB99[[g]] <- mB
  }
})[["elapsed"]]

cA99 <- list(
  alc_pres = (halfA99[[1]] + halfA99[[3]]) / 2, alc_abs = (halfA99[[5]] + halfA99[[7]]) / 2,
  nonalc_pres = (halfA99[[2]] + halfA99[[4]]) / 2, nonalc_abs = (halfA99[[6]] + halfA99[[8]]) / 2
)
cB99 <- list(
  alc_pres = (halfB99[[1]] + halfB99[[3]]) / 2, alc_abs = (halfB99[[5]] + halfB99[[7]]) / 2,
  nonalc_pres = (halfB99[[2]] + halfB99[[4]]) / 2, nonalc_abs = (halfB99[[6]] + halfB99[[8]]) / 2
)
# Build anchor mats for N=99
conds <- expand.grid(target = c("Alcoholic", "Non-alcoholic"),
                     presence = c("Present", "Absent"), stringsAsFactors = FALSE)
anchor_mats99 <- lapply(1:4, function(c_i) {
  sub <- tr99[tr99$target == conds$target[c_i] & tr99$presence == conds$presence[c_i], ]
  stims <- sort(unique(sub$display))
  mat <- matrix(NA_real_, 99L, 32L)
  ok <- sub$correct
  mat[cbind(match(sub$ID[ok], ids99), match(sub$display[ok], stims))] <- sub$rt[ok]
  mat
})
alpha_explicit <- function(mat) {
  S <- cov(mat, use = "pairwise.complete.obs")
  (32 / 31) * (1 - sum(diag(S)) / sum(S))
}
col_sb <- function(X, Y) {
  Xc <- sweep(X, 2L, colMeans(X)); Yc <- sweep(Y, 2L, colMeans(Y))
  r <- colSums(Xc * Yc) / sqrt(colSums(Xc^2) * colSums(Yc^2))
  2 * r / (1 + r)
}
col_replace_3sd <- function(M) {
  out <- M
  for (j in seq_len(ncol(M))) out[, j] <- replace_3sd_onepass(M[, j])
  out
}

t05_boot_100x200 <- system.time({
  set.seed(20261216)
  for (b in 1:100) {
    p_idx <- sample.int(99L, 99L, replace = TRUE)
    s_idx <- sample.int(500L, 200L, replace = FALSE)
    for (c_i in 1:4) alpha_explicit(anchor_mats99[[c_i]][p_idx, , drop = FALSE])
    for (c_i in 1:4) {
      nm <- names(cA99)[c_i]
      median(col_sb(cA99[[nm]][p_idx, s_idx], cB99[[nm]][p_idx, s_idx]))
    }
    rA_np <- col_replace_3sd(cA99$nonalc_pres[p_idx, s_idx])
    rA_na <- col_replace_3sd(cA99$nonalc_abs[p_idx, s_idx])
    rA_ap <- col_replace_3sd(cA99$alc_pres[p_idx, s_idx])
    rA_aa <- col_replace_3sd(cA99$alc_abs[p_idx, s_idx])
    rB_np <- col_replace_3sd(cB99$nonalc_pres[p_idx, s_idx])
    rB_na <- col_replace_3sd(cB99$nonalc_abs[p_idx, s_idx])
    rB_ap <- col_replace_3sd(cB99$alc_pres[p_idx, s_idx])
    rB_aa <- col_replace_3sd(cB99$alc_abs[p_idx, s_idx])
    median(col_sb(((rA_np + rA_na) - (rA_ap + rA_aa)) / 2,
                  ((rB_np + rB_na) - (rB_ap + rB_aa)) / 2))
  }
})[["elapsed"]]

full_timings$T1_05_splits_500_probe <- t05_prep_500
full_timings$T1_05_boot_100x200_probe <- t05_boot_100x200

# Time T1-02 at N=99
full_timings$T1_02_primary <- system.time({
  set.seed(20200131)
  lmrob(Alcohol_AB_Mdiff ~ AUDIT_TOTAL, data = an99, setting = "KS2014")
})[["elapsed"]]
full_timings$T1_02_F1 <- system.time({
  set.seed(20200131)
  base_ks <- lmrob.control(setting = "KS2014")
  lmrob(Alcohol_AB_Mdiff ~ AUDIT_TOTAL, data = an99,
        control = lmrob.control("KS2014", max.it = base_ks$max.it * 10L,
                                k.max = base_ks$k.max * 10L,
                                maxit.scale = base_ks$maxit.scale * 10L,
                                nResample = 5000L))
})[["elapsed"]]
full_timings$T1_02_F2 <- system.time({
  set.seed(20200131)
  lmrob(Alcohol_AB_Mdiff ~ AUDIT_TOTAL, data = an99)
})[["elapsed"]]

summary_out <- list(
  small_synthetic_timings_sec = timings,
  full_N99_probe_timings_sec = full_timings,
  projections_sec = list(
    T1_05_5000_splits_plus_2000x200_boot = t05_prep_500 * 10 + t05_boot_100x200 * 20,
    T1_05_20000_splits_if_mcse_exceeded = t05_prep_500 * 40 + t05_boot_100x200 * 20,
    T1_06_no_fallback = full_timings$T1_06_primary + full_timings$T1_06_diag,
    T1_06_all_fallbacks = full_timings$T1_06_primary + full_timings$T1_06_F1 +
      full_timings$T1_06_F2 + full_timings$T1_06_F3 + full_timings$T1_06_F4 +
      full_timings$T1_06_diag
  )
)
write_json(summary_out, file.path(out_dir, "timings.json"), pretty = TRUE, auto_unbox = TRUE)
cat("\n=== Timing summary ===\n")
print(summary_out)
cat("\nALL SYNTHETIC CHECKS, GATES, AND FALLBACKS COMPLETED SUCCESSFULLY.\n")
