#!/usr/bin/env Rscript
# Synthetic executability audit for Heiserman & Simpson (2023) Tier 1 plan (Step 2C).
# Builds small synthetic worker, manager, and workbook fixtures from dossier/schema_summary.md
# and runs every locked specification, gate, reported cell, and fallback once, plus full-N timing.

suppressPackageStartupMessages({
  library(haven)
  library(readxl)
  library(metafor)
  library(lme4)
  library(glmmTMB)
  library(MASS)
  library(jsonlite)
})

out_dir <- "review/step2_synthetic"
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

cat("=== Runtime & Package Versions ===\n")
pkgs <- c("haven", "readxl", "metafor", "lme4", "glmmTMB", "MASS", "jsonlite")
cat("R:", as.character(getRversion()), "\n")
for (p in pkgs) cat(sprintf("  %-10s %s\n", p, as.character(packageVersion(p))))

# ------------------------------------------------------------------------------
# Helper: generate synthetic worker dataset matching dossier/schema_summary.md
# ------------------------------------------------------------------------------
make_synthetic_workers <- function(study_ns = c(30, 30, 30, 60, 90), seed = 42) {
  set.seed(seed, kind = "Mersenne-Twister", normal.kind = "Inversion", sample.kind = "Rejection")
  rows <- list()
  for (s in 1:5) {
    n <- study_ns[s]
    cond <- rep(1:3, length.out = n)
    sample_flag <- rep(1, n)
    if (s == 2) sample_flag[sample.int(n, max(2, round(0.07 * n)))] <- 0
    if (s == 4) sample_flag[sample.int(n, max(3, round(0.15 * n)))] <- 0
    if (s == 5) sample_flag[sample.int(n, max(6, round(0.14 * n)))] <- 0

    s5_majority <- rep(NA_real_, n)
    s5_cond <- rep(NA_real_, n)
    if (s == 5) {
      s5_majority <- rep(c(0, 1), length.out = n)
      # Mapping: cond 1 -> s5_cond 1/2, cond 3 -> 3/4, cond 2 -> 5/6; even == majority
      base_map <- c(`1` = 1, `3` = 3, `2` = 5)
      s5_cond <- base_map[as.character(cond)] + s5_majority
    }

    # Effort outcomes
    eff_shift <- c(`1` = 0.0, `2` = -0.30, `3` = -0.60)[as.character(cond)]
    tokens <- rep(NA_real_, n)
    numbersearches <- rep(NA_real_, n)
    score <- rep(NA_real_, n)
    percent <- rep(NA_real_, n)
    ln_numbersearches <- rep(NA_real_, n)

    # Bonus expectations & slopes
    s2_t <- matrix(NA_real_, nrow = n, ncol = 6)
    colnames(s2_t) <- paste0("s2_tokens_", c(0, 2, 4, 6, 8, 10))
    s2_tokens_mean <- rep(NA_real_, n)
    s2_performance_slope <- rep(NA_real_, n)

    s35_s <- matrix(NA_real_, nrow = n, ncol = 5)
    colnames(s35_s) <- c("muchlower_score", "lower_score", "same_score", "higher_score", "muchhigher_score")
    bonus_chance <- rep(NA_real_, n)
    performance_slope <- rep(NA_real_, n)
    slope <- rep(NA_real_, n)

    if (s <= 2) {
      if (s == 2) {
        lvl_shift <- c(`1` = 0, `2` = 0.6, `3` = -0.6)[as.character(cond)]
        slp_true <- c(`1` = 0.72, `2` = 0.55, `3` = 0.45)[as.character(cond)] + rnorm(n, 0, 0.15)
        for (k in 1:6) {
          base_val <- 1.2 + (k - 1) * slp_true + lvl_shift + rnorm(n, 0, 0.4)
          s2_t[, k] <- pmin(5, pmax(1, round(base_val)))
        }
        s2_tokens_mean <- rowMeans(s2_t)
        s2_performance_slope <- (s2_t[, 6] - s2_t[, 1]) / 5
        # Make effort positively associated with slope
        tokens <- pmin(10, pmax(0, round(6.5 + 1.8 * eff_shift + 2.0 * (s2_performance_slope - mean(s2_performance_slope)) + rnorm(n, 0, 2.0))))
      } else {
        tokens <- pmin(10, pmax(0, round(6.5 + 2.2 * eff_shift + rnorm(n, 0, 2.2))))
      }
    } else {
      lvl_shift <- c(`1` = 0, `2` = 15, `3` = -14)[as.character(cond)]
      slp_true <- c(`1` = 21, `2` = 15, `3` = 13)[as.character(cond)] + rnorm(n, 0, 4)
      for (k in 1:5) {
        base_val <- 10 + (k - 1) * slp_true + lvl_shift + rnorm(n, 0, 8)
        s35_s[, k] <- pmin(100, pmax(0, round(base_val)))
      }
      # Introduce a couple of missing interior ratings in Study 4/5
      if (s >= 4) s35_s[1, 3] <- NA_real_
      bonus_chance <- rowMeans(s35_s, na.rm = TRUE)
      performance_slope <- ifelse(sample_flag == 1, (s35_s[, 5] - s35_s[, 1]) / 4, NA_real_)
      # Inject one 32.5 out-of-bounds value in Study 5 analytic row
      if (s == 5) {
        idx_oob <- which(sample_flag == 1)[2]
        performance_slope[idx_oob] <- 32.5
      }
      slope <- performance_slope

      slope_c <- ifelse(is.na(performance_slope), 0, performance_slope - mean(performance_slope, na.rm = TRUE))
      lin_pred <- 2.2 + 0.55 * eff_shift + 0.025 * slope_c + rnorm(n, 0, 0.75)
      numbersearches <- pmin(30, pmax(1, round(exp(lin_pred))))
      # Ensure some 0 scores (about 3%)
      acc_prob <- c(`1` = 0.80, `2` = 0.80, `3` = 0.83)[as.character(cond)]
      score <- rbinom(n, size = numbersearches, prob = acc_prob)
      score[which(sample_flag == 1)[1]] <- 0
      percent <- score / numbersearches
      ln_numbersearches <- ifelse(sample_flag == 1, log(numbersearches), NA_real_)
    }

    df_s <- data.frame(
      method_tokens = as.numeric(s <= 2),
      students = as.numeric(s %in% c(1, 3)),
      cond = as.numeric(cond),
      study = as.numeric(s),
      sample = as.numeric(sample_flag),
      s5_cond = as.numeric(s5_cond),
      s5_majority = as.numeric(s5_majority),
      s2_t,
      s2_tokens_mean = s2_tokens_mean,
      s2_performance_slope = s2_performance_slope,
      tokens = tokens,
      s35_s,
      bonus_chance = bonus_chance,
      performance_slope = performance_slope,
      slope = slope,
      score = as.numeric(score),
      percent = percent,
      numbersearches = as.numeric(numbersearches),
      ln_numbersearches = ln_numbersearches,
      stringsAsFactors = FALSE
    )

    # Inject 1 missing cond in Study 1 analytic row (as in schema)
    if (s == 1) {
      extra <- df_s[1, , drop = FALSE]
      extra$cond <- NA_real_
      extra$sample <- 1
      df_s <- rbind(df_s, extra)
    }
    rows[[s]] <- df_s
  }

  df <- do.call(rbind, rows)
  rownames(df) <- NULL

  # Compute within-study standardized variables on sample == 1 & !is.na(cond)
  df$z_effort <- NA_real_
  df$z_ln_effort <- NA_real_
  df$z_performance_slope <- NA_real_
  df$z_slope <- NA_real_

  for (s in 1:5) {
    idx <- which(df$study == s & df$sample == 1 & !is.na(df$cond))
    raw_y <- if (s <= 2) df$tokens[idx] else df$numbersearches[idx]
    ln_y  <- if (s <= 2) df$tokens[idx] else df$ln_numbersearches[idx]
    df$z_effort[idx] <- (raw_y - mean(raw_y)) / sd(raw_y)
    df$z_ln_effort[idx] <- (ln_y - mean(ln_y)) / sd(ln_y)
    if (s == 2) {
      sl <- df$s2_performance_slope[idx]
      df$z_performance_slope[idx] <- (sl - mean(sl, na.rm = TRUE)) / sd(sl, na.rm = TRUE)
    } else if (s >= 3) {
      sl <- df$performance_slope[idx]
      df$z_performance_slope[idx] <- (sl - mean(sl, na.rm = TRUE)) / sd(sl, na.rm = TRUE)
    }
  }
  df$z_slope <- df$z_performance_slope
  # Store float-precision simulation (32-bit float round-trip happens via write_dta or single precision)
  df
}

# Build small synthetic worker & manager datasets and test haven round-trip
workers_small <- make_synthetic_workers(c(30, 30, 30, 60, 90), seed = 2026)
dta_path <- file.path(out_dir, "synthetic_workers.dta")
haven::write_dta(workers_small, dta_path, version = 14)
df <- haven::read_dta(dta_path)
# Convert labelled/numeric to plain numeric as specified ("Read numeric codes with haven")
df <- as.data.frame(lapply(df, function(x) if (inherits(x, "haven_labelled")) as.numeric(x) else x))
cat(sprintf("Synthetic workers round-trip OK: %d rows x %d cols\n", nrow(df), ncol(df)))

# Manager fixture round-trip
set.seed(2026)
mgr_small <- data.frame(
  warmth_cent = rnorm(40, 0.4, 0.8),
  comp_cent = rnorm(40, 1.1, 0.9),
  prefer_cent = rnorm(40, 1.4, 1.0),
  promote_bonus_cent = rnorm(40, 1.7, 1.0),
  hire_cent = rnorm(40, 1.6, 1.0),
  work_outcome_cent = rnorm(40, 1.5, 0.9),
  blue_advantage = rep(c(0, 1), 20)
)
mgr_path <- file.path(out_dir, "synthetic_managers.dta")
haven::write_dta(mgr_small, mgr_path, version = 14)
mgr_rt <- haven::read_dta(mgr_path)
cat(sprintf("Synthetic managers round-trip OK: %d rows x %d cols\n", nrow(mgr_rt), ncol(mgr_rt)))

# ------------------------------------------------------------------------------
# Helper: Goh, Hall & Rosenthal (2016) mini meta-analysis formula translation
# (Fisher's z transformation of r derived from Cohen's d, weighted by N - 3)
# ------------------------------------------------------------------------------
compute_study_stats <- function(dat, focal_arm, ref_arm) {
  out <- vector("list", 5)
  for (s in 1:5) {
    sub <- dat[dat$study == s & !is.na(dat$cond), ]
    y_col <- if (s <= 2) "tokens" else "ln_y"
    y_foc <- sub[[y_col]][sub$cond == focal_arm & !is.na(sub[[y_col]])]
    y_ref <- sub[[y_col]][sub$cond == ref_arm   & !is.na(sub[[y_col]])]
    n1 <- length(y_foc); n2 <- length(y_ref)
    m1 <- mean(y_foc);   m2 <- mean(y_ref)
    sd1 <- sd(y_foc);    sd2 <- sd(y_ref)
    sd_pool <- sqrt(((n1 - 1) * sd1^2 + (n2 - 1) * sd2^2) / (n1 + n2 - 2))
    d <- (m1 - m2) / sd_pool
    # Standard Goh et al. (2016) conversion d -> r -> Fisher z
    r <- d / sqrt(d^2 + ((n1 + n2)^2) / (n1 * n2))
    z <- atanh(r)
    n_tot <- n1 + n2
    w <- n_tot - 3
    v_z <- 1 / w
    v_d <- (n1 + n2) / (n1 * n2) + d^2 / (2 * (n1 + n2))
    out[[s]] <- data.frame(study = s, n1 = n1, n2 = n2, m1 = m1, m2 = m2,
                           sd1 = sd1, sd2 = sd2, d = d, r = r, yi = z,
                           ai = w, vi = v_z, v_d = v_d)
  }
  do.call(rbind, out)
}

z_to_d <- function(z) {
  r <- tanh(z)
  2 * r / sqrt(1 - r^2)
}

anchor_M <- function(dat, focal_arm, ref_arm) {
  st <- compute_study_stats(dat, focal_arm, ref_arm)
  # Gate M3
  gate_m3 <- all(st$n1 >= 2 & st$n2 >= 2 & st$sd1 > 0 & st$sd2 > 0)
  ybar <- sum(st$ai * st$yi) / sum(st$ai)
  V_A <- 1 / sum(st$ai)
  se_A <- sqrt(V_A)
  z_crit <- qnorm(0.975)
  ci_z <- c(ybar - z_crit * se_A, ybar + z_crit * se_A)
  p_A <- 2 * pnorm(-abs(ybar / se_A))
  list(
    studies = st,
    gate_m3 = gate_m3,
    ybar = ybar,
    V_A = V_A,
    d = z_to_d(ybar),
    ci = z_to_d(ci_z),
    p = p_A
  )
}

# ------------------------------------------------------------------------------
# Helper: Anchor K (KHB linear decomposition in base R lm)
# ------------------------------------------------------------------------------
anchor_K <- function(dat, y_col = "z_ln_effort", m_col = "z_slope") {
  sub <- dat[dat$sample == 1 & !is.na(dat$cond) & !is.na(dat[[y_col]]) & !is.na(dat[[m_col]]), ]
  sub$adv <- as.numeric(sub$cond == 2)
  sub$dis <- as.numeric(sub$cond == 3)
  fit_M <- lm(as.formula(paste(m_col, "~ adv + dis")), data = sub)
  sub$r_M <- residuals(fit_M)
  fit_red <- lm(as.formula(paste(y_col, "~ adv + dis + r_M")), data = sub)
  fit_red_ols <- lm(as.formula(paste(y_col, "~ adv + dis")), data = sub)
  fit_full <- lm(as.formula(paste(y_col, "~ adv + dis +", m_col)), data = sub)

  a_adv <- coef(fit_M)[["adv"]]; a_dis <- coef(fit_M)[["dis"]]
  T_adv <- coef(fit_red)[["adv"]]; T_dis <- coef(fit_red)[["dis"]]
  T_ols_adv <- coef(fit_red_ols)[["adv"]]; T_ols_dis <- coef(fit_red_ols)[["dis"]]
  F_adv <- coef(fit_full)[["adv"]]; F_dis <- coef(fit_full)[["dis"]]
  b <- coef(fit_full)[[m_col]]

  I_adv <- T_adv - F_adv
  I_dis <- T_dis - F_dis

  # Gate K1
  tol_k1 <- function(x, y) max(1e-10, 1e-8 * max(abs(x), abs(y)))
  gate_k1 <- (abs(I_adv - a_adv * b) <= tol_k1(I_adv, a_adv * b)) &&
             (abs(I_dis - a_dis * b) <= tol_k1(I_dis, a_dis * b)) &&
             (abs(T_adv - T_ols_adv) <= tol_k1(T_adv, T_ols_adv)) &&
             (abs(T_dis - T_ols_dis) <= tol_k1(T_dis, T_ols_dis))
  # Gate K2
  gate_k2 <- (fit_M$rank == 3) && (fit_full$rank == 4) && length(unique(sub$cond)) == 3

  vM <- vcov(fit_M)
  vF <- vcov(fit_full)
  se_I_adv <- sqrt(b^2 * vM["adv", "adv"] + a_adv^2 * vF[m_col, m_col])
  se_I_dis <- sqrt(b^2 * vM["dis", "dis"] + a_dis^2 * vF[m_col, m_col])

  zcrit <- qnorm(0.975)
  list(
    n = nrow(sub),
    sub = sub,
    fit_M = fit_M, fit_red = fit_red, fit_full = fit_full,
    a = c(adv = a_adv, dis = a_dis),
    T = c(adv = T_adv, dis = T_dis),
    F = c(adv = F_adv, dis = F_dis),
    b = b,
    I = c(adv = I_adv, dis = I_dis),
    se_I = c(adv = se_I_adv, dis = se_I_dis),
    ci_adv = c(I_adv - zcrit * se_I_adv, I_adv + zcrit * se_I_adv),
    ci_dis = c(I_dis - zcrit * se_I_dis, I_dis + zcrit * se_I_dis),
    pct = c(adv = 100 * I_adv / T_adv, dis = 100 * I_dis / T_dis),
    gate_k1 = gate_k1, gate_k2 = gate_k2
  )
}

# ------------------------------------------------------------------------------
# Helper: Standardisation rule recovery
# ------------------------------------------------------------------------------
recover_standardisation <- function(dat) {
  check_cand <- function(mode) {
    max_err <- 0
    for (s in 1:5) {
      idx <- which(dat$study == s & dat$sample == 1 & !is.na(dat$cond))
      raw_y <- if (s <= 2) dat$tokens[idx] else dat$numbersearches[idx]
      ln_y  <- if (s <= 2) dat$tokens[idx] else dat$ln_numbersearches[idx]
      get_sd <- function(x, g) {
        if (mode == "a") return(sd(x, na.rm = TRUE))
        # Candidate (b): pooled within-arm SD
        keep <- !is.na(x) & !is.na(g)
        x <- x[keep]; g <- g[keep]
        arms <- unique(g)
        ss <- sum(sapply(arms, function(a) { xa <- x[g == a]; sum((xa - mean(xa))^2) }))
        sqrt(ss / (length(x) - length(arms)))
      }
      z1 <- (raw_y - mean(raw_y)) / get_sd(raw_y, dat$cond[idx])
      z2 <- (ln_y  - mean(ln_y))  / get_sd(ln_y,  dat$cond[idx])
      max_err <- max(max_err, max(abs(z1 - dat$z_effort[idx])), max(abs(z2 - dat$z_ln_effort[idx])))
      if (s >= 2) {
        sl <- if (s == 2) dat$s2_performance_slope[idx] else dat$performance_slope[idx]
        z3 <- (sl - mean(sl, na.rm = TRUE)) / get_sd(sl, dat$cond[idx])
        max_err <- max(max_err, max(abs(z3 - dat$z_slope[idx]), na.rm = TRUE))
      }
    }
    max_err
  }
  err_a <- check_cand("a")
  err_b <- check_cand("b")
  chosen <- if (err_a <= 1e-5) "a" else if (err_b <= 1e-5) "b" else "a_rebuilt"
  list(chosen = chosen, err_a = err_a, err_b = err_b)
}

std_by_study <- function(x, study, cond, mode = "a") {
  out <- rep(NA_real_, length(x))
  for (s in unique(study)) {
    idx <- which(study == s & !is.na(x))
    xs <- x[idx]; gs <- cond[idx]
    denom <- if (mode == "b") {
      arms <- unique(gs)
      ss <- sum(sapply(arms, function(a) { xa <- xs[gs == a]; sum((xa - mean(xa))^2) }))
      sqrt(ss / (length(xs) - length(arms)))
    } else {
      sd(xs)
    }
    out[idx] <- (xs - mean(xs)) / denom
  }
  out
}

# ------------------------------------------------------------------------------
# Helper: Stratified bootstrap (exact plan specification)
# ------------------------------------------------------------------------------
stratified_boot <- function(sub, stat_fn, B, seed) {
  set.seed(seed, kind = "Mersenne-Twister", normal.kind = "Inversion", sample.kind = "Rejection")
  # Strata are study x condition in ascending order, rows in release order
  keys <- unique(sub[order(sub$study, sub$cond), c("study", "cond")])
  strata_idx <- lapply(seq_len(nrow(keys)), function(k) {
    which(sub$study == keys$study[k] & sub$cond == keys$cond[k])
  })
  strata_n <- vapply(strata_idx, length, integer(1))

  first_val <- stat_fn(sub)
  p <- length(first_val)
  mat <- matrix(NA_real_, nrow = B, ncol = p)
  colnames(mat) <- names(first_val)
  n_failed <- 0L

  for (b in seq_len(B)) {
    draw_idx <- unlist(lapply(seq_along(strata_idx), function(k) {
      strata_idx[[k]][sample.int(strata_n[k], strata_n[k], replace = TRUE)]
    }), use.names = FALSE)
    val <- tryCatch(stat_fn(sub[draw_idx, , drop = FALSE]), error = function(e) rep(NA_real_, p))
    if (any(!is.finite(val))) {
      n_failed <- n_failed + 1L
    } else {
      mat[b, ] <- val
    }
  }
  list(draws = mat, n_failed = n_failed, n_valid = B - n_failed)
}

# ------------------------------------------------------------------------------
# Run all checks + time them
# ------------------------------------------------------------------------------
run_all_checks <- function(dat, label = "small", run_full_boot = TRUE) {
  cat(sprintf("\n================ RUN: %s (N = %d) ================\n", label, nrow(dat)))
  timings <- list()

  # Prepare recomputed log attempts and check Gate M2
  dat$ln_y <- ifelse(dat$study >= 3, log(dat$numbersearches), NA_real_)
  an35 <- dat$sample == 1 & dat$study >= 3 & !is.na(dat$cond)
  gate_m2 <- max(abs(dat$ln_y[an35] - dat$ln_numbersearches[an35])) <= 1e-5

  # Study 5 mapping audit & duplicate group audit
  s5 <- dat[dat$study == 5 & !is.na(dat$s5_cond), ]
  expected_cond <- ifelse(s5$s5_cond %in% 1:2, 1, ifelse(s5$s5_cond %in% 3:4, 3, 2))
  expected_maj  <- as.numeric(s5$s5_cond %% 2 == 0)
  s5_conflicts  <- sum(s5$cond != expected_cond | s5$s5_majority != expected_maj, na.rm = TRUE)
  dup_by_study  <- tapply(seq_len(nrow(dat)), dat$study, function(ii) sum(duplicated(dat[ii, ])))
  std_rec <- recover_standardisation(dat)
  cat(sprintf("Anchor audit: M2=%s, S5 conflicts=%d, std_rule=%s (err_a=%.2e, err_b=%.2e)\n",
              gate_m2, s5_conflicts, std_rec$chosen, std_rec$err_a, std_rec$err_b))

  # ---- T1-01 ----
  t0 <- proc.time()[["elapsed"]]
  an <- dat[dat$sample == 1 & !is.na(dat$cond), ]
  contrasts_M <- list(dis_ctrl = c(3, 1), adv_ctrl = c(2, 1), dis_adv = c(3, 2))
  t1_01_res <- list()
  metafor_adhoc_status <- NULL
  for (cname in names(contrasts_M)) {
    arms <- contrasts_M[[cname]]
    anc <- anchor_M(an, arms[1], arms[2])
    st <- anc$studies
    k <- nrow(st)
    # Closed-form KH truncated
    V_emp <- sum(st$ai * (st$yi - anc$ybar)^2) / ((k - 1) * sum(st$ai))
    V_KH <- max(anc$V_A, V_emp)
    se_KH <- sqrt(V_KH)
    tcrit <- qt(0.975, df = k - 1)
    ci_KH_z <- c(anc$ybar - tcrit * se_KH, anc$ybar + tcrit * se_KH)
    p_KH <- 2 * pt(-abs(anc$ybar / se_KH), df = k - 1)

    # Test metafor::rma.uni(..., method = "EE", test = "adhoc")!
    adhoc_try <- tryCatch({
      fit_ad <- metafor::rma.uni(yi = st$yi, vi = st$vi, method = "EE", test = "adhoc")
      list(ok = TRUE, se = as.numeric(fit_ad$se), ci = c(fit_ad$ci.lb, fit_ad$ci.ub),
           diff_se = abs(as.numeric(fit_ad$se) - se_KH))
    }, error = function(e) list(ok = FALSE, msg = conditionMessage(e)))
    metafor_adhoc_status <- adhoc_try

    # Also test metafor::rma.uni with test = "knha" on method = "EE" and method = "REML"
    fit_ee_z <- metafor::rma.uni(yi = st$yi, vi = st$vi, method = "EE", test = "z")
    fit_reml_knha <- metafor::rma.uni(yi = st$yi, vi = st$vi, method = "REML", test = "knha")
    pred_reml <- predict(fit_reml_knha)
    # Untruncated KH
    se_KH_untrunc <- sqrt(V_emp)
    # Studies 3-5 descriptive
    st35 <- st[st$study >= 3, ]
    ybar35 <- sum(st35$ai * st35$yi) / sum(st35$ai)

    t1_01_res[[cname]] <- list(
      anchor = list(estimate = anc$d, ci = anc$ci),
      alternative = list(estimate = anc$d, ci = z_to_d(ci_KH_z), ci_level = 95),
      se_KH = se_KH, se_KH_untrunc = se_KH_untrunc,
      reml_tau2 = fit_reml_knha$tau2, reml_I2 = fit_reml_knha$I2,
      reml_QE = fit_reml_knha$QE, pred_pi = c(pred_reml$pi.lb, pred_reml$pi.ub),
      ee_z_b = as.numeric(fit_ee_z$b), s35_d = z_to_d(ybar35)
    )
  }
  timings$T1_01 <- proc.time()[["elapsed"]] - t0
  cat(sprintf("T1-01 elapsed: %.4fs | metafor test='adhoc' ok=%s %s\n",
              timings$T1_01, metafor_adhoc_status$ok,
              if (!metafor_adhoc_status$ok) paste0("ERR: ", metafor_adhoc_status$msg) else sprintf("diff_se=%.2e", metafor_adhoc_status$diff_se)))

  # ---- T1-02 ----
  t0 <- proc.time()[["elapsed"]]
  ancK <- anchor_K(dat)
  subK <- ancK$sub
  fit_int <- lm(z_ln_effort ~ adv + dis + z_slope + adv:z_slope + dis:z_slope, data = subK)
  cf <- coef(fit_int)
  V_int <- vcov(fit_int)
  vM <- vcov(ancK$fit_M)
  alpha0 <- coef(ancK$fit_M)[["(Intercept)"]]

  t1_02_cells <- list()
  for (arm in c("adv", "dis")) {
    a_t <- ancK$a[[arm]]
    b_ctrl <- cf[["z_slope"]]
    th_t <- cf[[paste0(arm, ":z_slope")]]
    gam_t <- cf[[arm]]
    TNIE <- a_t * (b_ctrl + th_t)
    PNIE <- a_t * b_ctrl
    PDE <- gam_t + th_t * alpha0
    TE <- PDE + TNIE
    gate_te <- abs(TE - ancK$T[[arm]]) < 1e-8
    var_b_th <- V_int["z_slope", "z_slope"] + V_int[paste0(arm, ":z_slope"), paste0(arm, ":z_slope")] +
                2 * V_int["z_slope", paste0(arm, ":z_slope")]
    se_TNIE <- sqrt((b_ctrl + th_t)^2 * vM[arm, arm] + a_t^2 * var_b_th)
    zcrit <- qnorm(0.975)
    t1_02_cells[[paste0(arm, "_tnie")]] <- list(
      gate_te = gate_te, TNIE = TNIE, PNIE = PNIE, mean_nie = 0.5 * (TNIE + PNIE),
      se_TNIE = se_TNIE,
      anchor = list(estimate = ancK$I[[arm]], ci = ancK[[paste0("ci_", arm)]]),
      alternative = list(estimate = TNIE, ci = c(TNIE - zcrit * se_TNIE, TNIE + zcrit * se_TNIE), ci_level = 95)
    )
  }
  # 2-df F test of cond:M
  f_int <- anova(ancK$fit_full, fit_int)
  # Studies 3-5 alone
  subK35 <- subK[subK$study >= 3, ]
  fit_int35 <- lm(z_ln_effort ~ adv + dis + z_slope + adv:z_slope + dis:z_slope, data = subK35)
  # Positive mediator variance in each arm
  arm_m_vars <- tapply(subK$z_slope, subK$cond, var)
  # Stratified bootstrap B = 5000, seed 20261212
  B_t102 <- if (run_full_boot) 5000L else 200L
  boot_fn_t102 <- function(d) {
    m_fit <- lm.fit(cbind(1, d$adv, d$dis), d$z_slope)
    if (m_fit$rank < 3) return(c(adv = NA_real_, dis = NA_real_))
    X_y <- cbind(1, d$adv, d$dis, d$z_slope, d$adv * d$z_slope, d$dis * d$z_slope)
    y_fit <- lm.fit(X_y, d$z_ln_effort)
    if (y_fit$rank < 6) return(c(adv = NA_real_, dis = NA_real_))
    a_adv <- unname(m_fit$coefficients[2]); a_dis <- unname(m_fit$coefficients[3])
    b0 <- unname(y_fit$coefficients[4]); th_a <- unname(y_fit$coefficients[5]); th_d <- unname(y_fit$coefficients[6])
    c(adv = a_adv * (b0 + th_a), dis = a_dis * (b0 + th_d))
  }
  b_t102 <- stratified_boot(subK, boot_fn_t102, B = B_t102, seed = 20261212)
  ci_boot_adv <- quantile(b_t102$draws[, "adv"], c(0.025, 0.975), type = 7, na.rm = TRUE)
  ci_boot_dis <- quantile(b_t102$draws[, "dis"], c(0.025, 0.975), type = 7, na.rm = TRUE)
  timings$T1_02 <- proc.time()[["elapsed"]] - t0
  cat(sprintf("T1-02 elapsed: %.4fs (B=%d, failed=%d) | K1=%s K2=%s TE_id=%s min_arm_var=%.3f F_p=%.3f\n",
              timings$T1_02, B_t102, b_t102$n_failed, ancK$gate_k1, ancK$gate_k2,
              t1_02_cells$adv_tnie$gate_te && t1_02_cells$dis_tnie$gate_te,
              min(arm_m_vars), f_int$`Pr(>F)`[2]))

  # ---- T1-03 ----
  t0 <- proc.time()[["elapsed"]]
  all_assigned <- dat[!is.na(dat$cond) & ((dat$study <= 2 & !is.na(dat$tokens)) | (dat$study >= 3 & !is.na(dat$numbersearches))), ]
  t1_03_res <- list()
  for (cname in names(contrasts_M)) {
    arms <- contrasts_M[[cname]]
    anc_r <- anchor_M(an, arms[1], arms[2])
    alt_r <- anchor_M(all_assigned, arms[1], arms[2])
    t1_03_res[[cname]] <- list(
      anchor = list(estimate = anc_r$d, ci = anc_r$ci),
      alternative = list(estimate = alt_r$d, ci = alt_r$ci, ci_level = 95),
      gate_m3 = anc_r$gate_m3 && alt_r$gate_m3
    )
  }
  # Fisher exact tests per study (for studies with exclusions) & SC3 rank order
  fisher_ps <- sapply(c(2, 4, 5), function(s) {
    sub_s <- dat[dat$study == s & !is.na(dat$cond), ]
    fisher.test(table(sub_s$sample, sub_s$cond))$p.value
  })
  sc3_order <- function(dset) {
    all(sapply(1:5, function(s) {
      sub_s <- dset[dset$study == s & !is.na(dset$cond), ]
      y <- if (s <= 2) sub_s$tokens else sub_s$ln_y
      ms <- tapply(y, sub_s$cond, mean, na.rm = TRUE)
      ms["1"] > ms["2"] && ms["2"] > ms["3"]
    }))
  }
  timings$T1_03 <- proc.time()[["elapsed"]] - t0
  cat(sprintf("T1-03 elapsed: %.4fs | M3_both=%s SC3(ret=%s, all=%s)\n",
              timings$T1_03, all(sapply(t1_03_res, `[[`, "gate_m3")),
              sc3_order(an), sc3_order(all_assigned)))

  # ---- T1-04 ----
  t0 <- proc.time()[["elapsed"]]
  vF <- vcov(ancK$fit_full)
  delta_dir <- ancK$F[["dis"]] - ancK$F[["adv"]]
  se_delta_dir <- sqrt(vF["dis", "dis"] + vF["adv", "adv"] - 2 * vF["dis", "adv"])
  df_full <- ancK$fit_full$df.residual
  ci_dir_t <- delta_dir + c(-1, 1) * qt(0.975, df = df_full) * se_delta_dir
  ci_dir_z <- delta_dir + c(-1, 1) * qnorm(0.975) * se_delta_dir
  # Reported: Delta_indirect = (a_dis - a_adv) * b
  vM <- vcov(ancK$fit_M)
  a_diff <- ancK$a[["dis"]] - ancK$a[["adv"]]
  var_a_diff <- vM["dis", "dis"] + vM["adv", "adv"] - 2 * vM["dis", "adv"]
  delta_ind <- a_diff * ancK$b
  se_delta_ind <- sqrt(ancK$b^2 * var_a_diff + a_diff^2 * vF["z_slope", "z_slope"])

  B_t104 <- if (run_full_boot) 20000L else 500L
  boot_fn_t104 <- function(d) {
    Xm <- cbind(1, d$adv, d$dis)
    m_fit <- lm.fit(Xm, d$z_slope)
    if (m_fit$rank < 3) return(rep(NA_real_, 11))
    Xf <- cbind(1, d$adv, d$dis, d$z_slope)
    f_fit <- lm.fit(Xf, d$z_ln_effort)
    if (f_fit$rank < 4) return(rep(NA_real_, 11))
    a_a <- unname(m_fit$coefficients[2]); a_d <- unname(m_fit$coefficients[3])
    F_a <- unname(f_fit$coefficients[2]); F_d <- unname(f_fit$coefficients[3]); b_m <- unname(f_fit$coefficients[4])
    I_a <- a_a * b_m; I_d <- a_d * b_m
    T_a <- F_a + I_a; T_d <- F_d + I_d
    pct_diff <- if (T_a != 0 && T_d != 0) 100 * (I_a / T_a - I_d / T_d) else NA_real_
    c(I_adv = I_a, I_dis = I_d, T_adv = T_a, T_dis = T_d,
      F_adv = F_a, F_dis = F_d, a_adv = a_a, a_dis = a_d, b = b_m,
      pct_diff = pct_diff, T_adv_ge0 = as.numeric(T_a >= 0))
  }
  b_t104 <- stratified_boot(subK, boot_fn_t104, B = B_t104, seed = 20261213)
  # Fieller set solver
  fieller_set <- function(I0, T0, VI, VT, CIT, z = 1.959964) {
    z2 <- z^2
    A <- T0^2 - z2 * VT
    B <- -2 * (I0 * T0 - z2 * CIT)
    C <- I0^2 - z2 * VI
    disc <- B^2 - 4 * A * C
    if (A > 0 && disc >= 0) {
      roots <- sort((-B + c(-1, 1) * sqrt(disc)) / (2 * A))
      list(type = "bounded", interval = 100 * roots)
    } else if (A < 0 && disc >= 0) {
      roots <- sort((-B + c(-1, 1) * sqrt(disc)) / (2 * A))
      list(type = "disconnected", excluded = 100 * roots)
    } else if (A <= 0 && disc < 0) {
      list(type = "unbounded_all_reals")
    } else {
      list(type = "empty")
    }
  }
  ok_draws <- b_t104$draws[complete.cases(b_t104$draws), , drop = FALSE]
  f_adv <- fieller_set(ancK$I[["adv"]], ancK$T[["adv"]],
                       var(ok_draws[, "I_adv"]), var(ok_draws[, "T_adv"]),
                       cov(ok_draws[, "I_adv"], ok_draws[, "T_adv"]))
  f_dis <- fieller_set(ancK$I[["dis"]], ancK$T[["dis"]],
                       var(ok_draws[, "I_dis"]), var(ok_draws[, "T_dis"]),
                       cov(ok_draws[, "I_dis"], ok_draws[, "T_dis"]))
  timings$T1_04 <- proc.time()[["elapsed"]] - t0
  cat(sprintf("T1-04 elapsed: %.4fs (B=%d, valid=%d) | Fieller adv=%s dis=%s\n",
              timings$T1_04, B_t104, b_t104$n_valid, f_adv$type, f_dis$type))

  # ---- T1-05 ----
  t0 <- proc.time()[["elapsed"]]
  # Accounting & Bridge
  s2_items <- paste0("s2_tokens_", c(0, 2, 4, 6, 8, 10))
  s35_items <- c("muchlower_score", "lower_score", "same_score", "higher_score", "muchhigher_score")
  complete_prof <- ifelse(
    subK$study == 2,
    complete.cases(subK[, s2_items]),
    complete.cases(subK[, s35_items])
  )
  bridge <- subK[complete_prof, , drop = FALSE]
  bridge$raw_full <- ifelse(bridge$study == 2,
                            (bridge$s2_tokens_10 - bridge$s2_tokens_0) / 5,
                            (bridge$muchhigher_score - bridge$muchlower_score) / 4)
  bridge$raw_int  <- ifelse(bridge$study == 2,
                            (bridge$s2_tokens_8 - bridge$s2_tokens_2) / 3,
                            (bridge$higher_score - bridge$lower_score) / 2)
  mode_std <- if (std_rec$chosen == "b") "b" else "a"
  bridge$z_full <- std_by_study(bridge$raw_full, bridge$study, bridge$cond, mode = mode_std)
  bridge$z_int  <- std_by_study(bridge$raw_int,  bridge$study, bridge$cond, mode = mode_std)

  ancK_bridge_full <- anchor_K(bridge, y_col = "z_ln_effort", m_col = "z_full")
  ancK_bridge_int  <- anchor_K(bridge, y_col = "z_ln_effort", m_col = "z_int")
  ancK_bridge_ship <- anchor_K(bridge, y_col = "z_ln_effort", m_col = "z_slope")
  # Adjacent increment contrasts (X-03, X-10)
  b35 <- bridge[bridge$study >= 3, ]
  inc_mat <- cbind(
    d1 = b35$lower_score - b35$muchlower_score,
    d2 = b35$same_score - b35$lower_score,
    d3 = b35$higher_score - b35$same_score,
    d4 = b35$muchhigher_score - b35$higher_score
  )
  inc_fits <- lapply(1:4, function(j) coef(lm(inc_mat[, j] ~ factor(b35$cond))))
  # Accounting regression of z_slope on raw slope within study
  acct_max_res <- max(sapply(2:5, function(s) {
    bs <- bridge[bridge$study == s, ]
    rcol <- if (s == 2) bs$s2_performance_slope else bs$performance_slope
    max(abs(residuals(lm(bs$z_slope ~ rcol))))
  }))
  timings$T1_05 <- proc.time()[["elapsed"]] - t0
  cat(sprintf("T1-05 elapsed: %.4fs | bridge n=%d, K1_full=%s K1_int=%s acct_max_res=%.2e\n",
              timings$T1_05, nrow(bridge), ancK_bridge_full$gate_k1, ancK_bridge_int$gate_k1, acct_max_res))

  # ---- T1-06 ----
  t0 <- proc.time()[["elapsed"]]
  subK$raw_level <- ifelse(subK$study == 2, subK$s2_tokens_mean, subK$bonus_chance)
  sub6 <- subK[!is.na(subK$raw_level), , drop = FALSE]
  sub6$z_level <- std_by_study(sub6$raw_level, sub6$study, sub6$cond, mode = mode_std)
  ancK6 <- anchor_K(sub6)
  fit_M6 <- lm(z_slope ~ adv + dis, data = sub6)
  fit_L6 <- lm(z_level ~ adv + dis, data = sub6)
  fit_Y6 <- lm(z_ln_effort ~ adv + dis + z_slope + z_level, data = sub6)
  vM6 <- vcov(fit_M6); vL6 <- vcov(fit_L6); vY6 <- vcov(fit_Y6)
  b1 <- coef(fit_Y6)[["z_slope"]]; b2 <- coef(fit_Y6)[["z_level"]]
  gate_id6 <- all(sapply(c("adv", "dis"), function(arm) {
    lhs <- ancK6$T[[arm]]
    rhs <- coef(fit_Y6)[[arm]] + coef(fit_M6)[[arm]] * b1 + coef(fit_L6)[[arm]] * b2
    abs(lhs - rhs) < 1e-8
  }))
  r_overall <- cor(sub6$z_slope, sub6$z_level)
  r_arms <- tapply(seq_len(nrow(sub6)), sub6$cond, function(ii) cor(sub6$z_slope[ii], sub6$z_level[ii]))
  gate_collin <- max(abs(c(r_overall, r_arms))) < 0.95
  # rho* (Imai, Keele & Yamamoto 2010 linear sensitivity)
  e_M <- residuals(ancK6$fit_M)
  e_Y_cond <- residuals(lm(z_ln_effort ~ adv + dis, data = sub6))
  rho_star <- cor(e_M, e_Y_cond) # Under linear model, rho* = b * sd(e_M) / sd(e_Y_cond) = cor(e_M, e_Y_cond)

  B_t106 <- if (run_full_boot) 5000L else 200L
  boot_fn_t106 <- function(d) {
    Xm <- cbind(1, d$adv, d$dis)
    fM <- lm.fit(Xm, d$z_slope); fL <- lm.fit(Xm, d$z_level)
    fY <- lm.fit(cbind(1, d$adv, d$dis, d$z_slope, d$z_level), d$z_ln_effort)
    if (fM$rank < 3 || fL$rank < 3 || fY$rank < 5) return(rep(NA_real_, 4))
    c(adv_m = unname(fM$coefficients[2] * fY$coefficients[4]),
      dis_m = unname(fM$coefficients[3] * fY$coefficients[4]),
      adv_l = unname(fL$coefficients[2] * fY$coefficients[5]),
      dis_l = unname(fL$coefficients[3] * fY$coefficients[5]))
  }
  b_t106 <- stratified_boot(sub6, boot_fn_t106, B = B_t106, seed = 20261214)
  timings$T1_06 <- proc.time()[["elapsed"]] - t0
  cat(sprintf("T1-06 elapsed: %.4fs (B=%d, failed=%d) | id=%s collin_ok=%s (max|r|=%.3f) rho*=%.3f\n",
              timings$T1_06, B_t106, b_t106$n_failed, gate_id6, gate_collin, max(abs(c(r_overall, r_arms))), rho_star))

  # ---- T1-07 ----
  t0 <- proc.time()[["elapsed"]]
  prob_sup <- function(y_ref, y_foc) {
    n_ref <- length(y_ref); n_foc <- length(y_foc)
    # Placement values via midranks
    V10 <- vapply(y_ref, function(x) mean((x > y_foc) + 0.5 * (x == y_foc)), numeric(1))
    V01 <- vapply(y_foc, function(y) mean((y_ref > y) + 0.5 * (y_ref == y)), numeric(1))
    A <- mean(V10)
    S10 <- var(V10) # n - 1 divisor
    S01 <- var(V01)
    vA <- S10 / n_ref + S01 / n_foc
    list(A = A, vA = vA, n_ref = n_ref, n_foc = n_foc)
  }
  t1_07_res <- list()
  for (cname in names(contrasts_M)) {
    arms <- contrasts_M[[cname]]
    anc_r <- anchor_M(an, arms[1], arms[2])
    st_ps <- lapply(1:5, function(s) {
      sub_s <- an[an$study == s, ]
      ycol <- if (s <= 2) "tokens" else "numbersearches"
      prob_sup(sub_s[[ycol]][sub_s$cond == arms[2]], sub_s[[ycol]][sub_s$cond == arms[1]])
    })
    As <- sapply(st_ps, `[[`, "A")
    vAs <- sapply(st_ps, `[[`, "vA")
    gate_vA <- all(is.finite(vAs) & vAs > 0)
    wA <- 1 / vAs
    A_pool <- sum(wA * As) / sum(wA)
    V_A_pool <- 1 / sum(wA)
    se_A_pool <- sqrt(V_A_pool)
    ci_A <- (A_pool - 0.5) + c(-1, 1) * qnorm(0.975) * se_A_pool
    # Mapped anchor (note decreasing transform -> reverse endpoints!)
    anc_mapped_est <- pnorm(-anc_r$d / sqrt(2)) - 0.5
    anc_mapped_ci  <- sort(pnorm(-anc_r$ci / sqrt(2)) - 0.5)
    # Reported KH t4 & d-equivalent
    V_KH_A <- max(V_A_pool, sum(wA * (As - A_pool)^2) / (4 * sum(wA)))
    d_eq <- sqrt(2) * qnorm(A_pool)
    t1_07_res[[cname]] <- list(
      gate_vA = gate_vA,
      anchor = list(estimate = anc_mapped_est, ci = anc_mapped_ci),
      alternative = list(estimate = A_pool - 0.5, ci = ci_A, ci_level = 95),
      se_KH_A = sqrt(V_KH_A), d_eq = d_eq
    )
  }
  timings$T1_07 <- proc.time()[["elapsed"]] - t0
  cat(sprintf("T1-07 elapsed: %.4fs | vA_ok=%s\n", timings$T1_07, all(sapply(t1_07_res, `[[`, "gate_vA"))))

  # ---- T1-08 (primary lme4 + fallback F1 glmmTMB + reported glm.nb) ----
  t0 <- proc.time()[["elapsed"]]
  s35 <- an[an$study >= 3, , drop = FALSE]
  s35$cond_f <- factor(s35$cond, levels = c(1, 2, 3))
  s35$study_f <- factor(s35$study)
  s35$z_score <- std_by_study(s35$score, s35$study, s35$cond, mode = mode_std)

  fit_lmer_with_check <- function(formula, data) {
    warns <- character(0)
    fit <- withCallingHandlers(
      lme4::lmer(formula, data = data, REML = FALSE),
      warning = function(w) { warns <<- c(warns, conditionMessage(w)); invokeRestart("muffleWarning") }
    )
    conv_msgs <- fit@optinfo$conv$lme4$messages
    # Filter out boundary (singular) message per plan gate
    non_sing_warns <- warns[!grepl("singular", warns, ignore.case = TRUE)]
    non_sing_msgs  <- conv_msgs[!grepl("singular", conv_msgs, ignore.case = TRUE)]
    list(fit = fit, singular = lme4::isSingular(fit),
         conv_ok = (length(non_sing_warns) == 0 && length(non_sing_msgs) == 0),
         warns = warns, conv_msgs = conv_msgs)
  }
  lme_anc <- fit_lmer_with_check(z_effort ~ cond_f + (1 | study_f), s35)
  lme_alt <- fit_lmer_with_check(z_score  ~ cond_f + (1 | study_f), s35)

  extract_lme_contrasts <- function(fit) {
    fe <- lme4::fixef(fit)
    V <- as.matrix(vcov(fit))
    zcrit <- qnorm(0.975)
    c_dis_ctrl <- c(0, 0, 1)
    c_adv_ctrl <- c(0, 1, 0)
    c_dis_adv  <- c(0, -1, 1)
    get_c <- function(cc) {
      est <- sum(cc * fe)
      se <- sqrt(as.numeric(t(cc) %*% V %*% cc))
      list(estimate = est, ci = c(est - zcrit * se, est + zcrit * se), ci_level = 95)
    }
    list(dis_ctrl = get_c(c_dis_ctrl), adv_ctrl = get_c(c_adv_ctrl), dis_adv = get_c(c_dis_adv))
  }
  t1_08_anc_c <- extract_lme_contrasts(lme_anc$fit)
  t1_08_alt_c <- extract_lme_contrasts(lme_alt$fit)

  # Reported cells: unstandardised pair & MASS::glm.nb pair & per-study OLS & mean percent
  lme_raw_att <- fit_lmer_with_check(numbersearches ~ cond_f + (1 | study_f), s35)
  lme_raw_sco <- fit_lmer_with_check(score ~ cond_f + (1 | study_f), s35)
  nb_att <- MASS::glm.nb(numbersearches ~ cond_f + study_f, data = s35)
  nb_sco <- MASS::glm.nb(score ~ cond_f + study_f, data = s35)
  per_study_ols <- lapply(3:5, function(s) coef(lm(z_score ~ cond_f, data = s35[s35$study == s, ])))
  mean_pct <- with(s35, tapply(percent, list(study, cond), mean))
  timings$T1_08_primary <- proc.time()[["elapsed"]] - t0

  # TEST FALLBACK F1: glmmTMB::glmmTMB(z ~ cond + (1 | study), REML = FALSE)
  t0_fb <- proc.time()[["elapsed"]]
  fit_tmb_with_check <- function(formula, data) {
    warns <- character(0)
    fit <- withCallingHandlers(
      glmmTMB::glmmTMB(formula, data = data, REML = FALSE),
      warning = function(w) { warns <<- c(warns, conditionMessage(w)); invokeRestart("muffleWarning") }
    )
    fe <- glmmTMB::fixef(fit)$cond
    V <- as.matrix(vcov(fit)$cond)
    list(fit = fit, pdHess = fit$sdr$pdHess, conv = fit$fit$convergence,
         warns = warns, fe = fe, V = V, finite_V = all(is.finite(V)))
  }
  tmb_anc <- fit_tmb_with_check(z_effort ~ cond_f + (1 | study_f), s35)
  tmb_alt <- fit_tmb_with_check(z_score  ~ cond_f + (1 | study_f), s35)
  timings$T1_08_fallback <- proc.time()[["elapsed"]] - t0_fb

  max_fe_diff <- max(abs(lme4::fixef(lme_anc$fit) - tmb_anc$fe),
                     abs(lme4::fixef(lme_alt$fit) - tmb_alt$fe))
  max_se_diff <- max(abs(sqrt(diag(as.matrix(vcov(lme_anc$fit)))) - sqrt(diag(tmb_anc$V))),
                     abs(sqrt(diag(as.matrix(vcov(lme_alt$fit)))) - sqrt(diag(tmb_alt$V))))

  cat(sprintf("T1-08 primary elapsed: %.4fs | lmer conv_ok=(%s,%s) singular=(%s,%s)\n",
              timings$T1_08_primary, lme_anc$conv_ok, lme_alt$conv_ok, lme_anc$singular, lme_alt$singular))
  cat(sprintf("T1-08 fallback F1 (glmmTMB) elapsed: %.4fs | conv=(%d,%d) pdHess=(%s,%s) finite_V=(%s,%s) max_fe_diff=%.2e max_se_diff=%.2e\n",
              timings$T1_08_fallback, tmb_anc$conv, tmb_alt$conv,
              tmb_anc$pdHess, tmb_alt$pdHess, tmb_anc$finite_V, tmb_alt$finite_V,
              max_fe_diff, max_se_diff))
  if (length(tmb_anc$warns) > 0) cat("  tmb_anc warns:", paste(tmb_anc$warns, collapse = "; "), "\n")
  if (length(tmb_alt$warns) > 0) cat("  tmb_alt warns:", paste(tmb_alt$warns, collapse = "; "), "\n")

  # Export synthetic Tier 1 JSON files on small run to verify end-to-end claim_rules.py evaluation
  if (label == "small") {
    sha <- trimws(system2("sha256sum", "protocol/checks.json", stdout = TRUE))
    sha <- strsplit(sha, "\\s+")[[1]][1]
    mk_cell <- function(anc, alt, route = "primary") {
      list(evidence_status = "eligible", route = route, gate = list(pass = TRUE),
           anchor = anc, alternative = alt)
    }
    write_res <- function(id, seed, n_rows, cells) {
      obj <- list(id = id, execution_status = "complete", checks_sha256 = sha,
                  seed = seed, n_rows = n_rows, cells = cells)
      write_json(obj, file.path(out_dir, paste0(id, ".json")), auto_unbox = TRUE, pretty = TRUE, digits = 10)
    }
    write_res("T1-01", NULL, nrow(an), lapply(t1_01_res, function(x) mk_cell(x$anchor, x$alternative)))
    write_res("T1-02", 20261212, ancK$n, lapply(t1_02_cells, function(x) mk_cell(x$anchor, x$alternative)))
    write_res("T1-03", NULL, nrow(all_assigned), lapply(t1_03_res, function(x) mk_cell(x$anchor, x$alternative)))
    write_res("T1-04", 20261213, ancK$n, list(
      direct_difference = mk_cell(list(estimate = delta_dir, ci = ci_dir_z),
                                  list(estimate = delta_dir, ci = ci_dir_t, ci_level = 95))
    ))
    write_res("T1-05", NULL, nrow(bridge), list(
      adv_interior = mk_cell(list(estimate = ancK_bridge_full$I[["adv"]], ci = ancK_bridge_full$ci_adv),
                             list(estimate = ancK_bridge_int$I[["adv"]],  ci = ancK_bridge_int$ci_adv, ci_level = 95)),
      dis_interior = mk_cell(list(estimate = ancK_bridge_full$I[["dis"]], ci = ancK_bridge_full$ci_dis),
                             list(estimate = ancK_bridge_int$I[["dis"]],  ci = ancK_bridge_int$ci_dis, ci_level = 95))
    ))
    zcrit <- qnorm(0.975)
    se_s_adv <- sqrt(b1^2 * vM6["adv", "adv"] + coef(fit_M6)[["adv"]]^2 * vY6["z_slope", "z_slope"])
    se_s_dis <- sqrt(b1^2 * vM6["dis", "dis"] + coef(fit_M6)[["dis"]]^2 * vY6["z_slope", "z_slope"])
    est_s_adv <- coef(fit_M6)[["adv"]] * b1
    est_s_dis <- coef(fit_M6)[["dis"]] * b1
    write_res("T1-06", 20261214, nrow(sub6), list(
      adv_slope_given_level = mk_cell(list(estimate = ancK6$I[["adv"]], ci = ancK6$ci_adv),
                                      list(estimate = est_s_adv, ci = est_s_adv + c(-1, 1) * zcrit * se_s_adv, ci_level = 95)),
      dis_slope_given_level = mk_cell(list(estimate = ancK6$I[["dis"]], ci = ancK6$ci_dis),
                                      list(estimate = est_s_dis, ci = est_s_dis + c(-1, 1) * zcrit * se_s_dis, ci_level = 95))
    ))
    write_res("T1-07", NULL, nrow(an), lapply(t1_07_res, function(x) mk_cell(x$anchor, x$alternative)))
    write_res("T1-08", NULL, nrow(s35), list(
      dis_ctrl = mk_cell(t1_08_anc_c$dis_ctrl, t1_08_alt_c$dis_ctrl),
      adv_ctrl = mk_cell(t1_08_anc_c$adv_ctrl, t1_08_alt_c$adv_ctrl),
      dis_adv  = mk_cell(t1_08_anc_c$dis_adv,  t1_08_alt_c$dis_adv)
    ))
  }

  invisible(timings)
}

# 1) Small synthetic run (full locked bootstrap counts so even small run exercises exact B)
timings_small <- run_all_checks(df, label = "small", run_full_boot = TRUE)

# 2) Full-N synthetic benchmark (exact study Ns from schema: 101+1, 103, 68, 306, 605 = 1184)
workers_full <- make_synthetic_workers(c(101, 103, 68, 306, 605), seed = 2027)
timings_full <- run_all_checks(workers_full, label = "full_N_projection", run_full_boot = TRUE)

cat("\n=== Timing Summary (seconds) ===\n")
for (nm in names(timings_small)) {
  cat(sprintf("  %-16s small=%.4fs  full_N=%.4fs\n", nm, timings_small[[nm]], timings_full[[nm]]))
}
tot_small_nofb <- sum(unlist(timings_small[names(timings_small) != "T1_08_fallback"]))
tot_full_nofb  <- sum(unlist(timings_full[names(timings_full) != "T1_08_fallback"]))
tot_full_allfb <- sum(unlist(timings_full))
cat(sprintf("Total small (no fallback):  %.4fs\n", tot_small_nofb))
cat(sprintf("Total full-N (no fallback): %.4fs\n", tot_full_nofb))
cat(sprintf("Total full-N (with F1):     %.4fs\n", tot_full_allfb))
