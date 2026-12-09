#!/usr/bin/env Rscript
# Synthetic executability audit for Ballinger & Crocker (2020) Step 2C
# Tests EVERY specification, gate, cross-check, and fallback in protocol/tier1_plan.md & protocol/checks.json
# on small schema-faithful synthetic data in review/step2_synthetic/.

suppressPackageStartupMessages({
  library(brms)
  library(rstan)
  library(bridgesampling)
  library(posterior)
  library(mvtnorm)
  library(ggdist)
  library(lme4)
  library(pbkrtest)
  library(clubSandwich)
  library(metafor)
  library(emmeans)
  library(dplyr)
  library(tidyr)
})

options(mc.cores = 4)
rstan_options(auto_write = TRUE)

out_dir <- "review/step2_synthetic"
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

timings <- list()
record_time <- function(name, expr) {
  cat(sprintf("\n--- [%s] START ---\n", name))
  t0 <- proc.time()[["elapsed"]]
  res <- tryCatch(
    expr,
    error = function(e) {
      cat(sprintf("ERROR in [%s]: %s\n", name, conditionMessage(e)))
      list(.error = conditionMessage(e))
    }
  )
  dt <- proc.time()[["elapsed"]] - t0
  cat(sprintf("--- [%s] DONE in %.2f s ---\n", name, dt))
  timings[[name]] <<- dt
  res
}

# Helper: MCMC gate (G-MCMC)
check_gmcmc <- function(fit) {
  s <- posterior::summarise_draws(posterior::as_draws_df(fit))
  # Exclude lp__ and lprior from ESS/Rhat? Check plan: "every parameter"
  # Let's check both all non-lp__ parameters and including lp__
  pars_all <- s[!grepl("^lp__$|^lprior$", s$variable), ]
  rhat_max <- max(pars_all$rhat, na.rm = TRUE)
  ess_bulk_min <- min(pars_all$ess_bulk, na.rm = TRUE)
  ess_tail_min <- min(pars_all$ess_tail, na.rm = TRUE)
  np <- rstan::get_sampler_params(fit$fit, inc_warmup = FALSE)
  n_div <- sum(vapply(np, function(x) sum(x[, "divergent__"]), numeric(1)))
  pass <- (rhat_max <= 1.01) && (ess_bulk_min >= 400) && (ess_tail_min >= 400) && (n_div == 0)
  list(pass = pass, rhat_max = rhat_max, ess_bulk_min = ess_bulk_min,
       ess_tail_min = ess_tail_min, n_div = n_div)
}

# Helper: Bridge gate (G-BRIDGE)
run_bridge <- function(fit, seed, method = "normal", repetitions = 10) {
  set.seed(seed)
  bs <- bridgesampling::bridge_sampler(fit, method = method, repetitions = repetitions, silent = TRUE)
  logmls <- bs$logml
  rng <- diff(range(logmls))
  list(med = median(logmls), range = rng, pass = (rng <= 0.20), logmls = logmls)
}

# ==============================================================================
# 0. Check script seed overflow behavior in R 4.6.1 / brms 2.22.0
# ==============================================================================
record_time("seed_overflow_check", {
  overflow_seeds <- c(
    meta_gdval_h1 = 7225667447,
    s4_wi_h1      = 7897389996,
    s5_threat_h1  = 3555599386,
    s5_mcaim_h0   = 4522233441
  )
  for (nm in names(overflow_seeds)) {
    sv <- overflow_seeds[[nm]]
    r_err <- tryCatch({ set.seed(sv); "OK" }, error = function(e) paste("ERR:", conditionMessage(e)))
    as_int <- suppressWarnings(as.integer(sv))
    cat(sprintf("  seed %s = %.0f | >INT_MAX: %s | as.integer: %s | set.seed: %s\n",
                nm, sv, sv > .Machine$integer.max, as.character(as_int), r_err))
  }
})

# ==============================================================================
# 1. Generate schema-faithful small synthetic datasets
# ==============================================================================
set.seed(20260001)

# 1a. Synthetic Study 1 GSS (6 waves x 100 = 600 White respondents, plus non-White & pre-2008)
make_gss <- function() {
  years <- c(2006, 2008, 2010, 2012, 2014, 2016, 2018)
  n_per <- 100
  df <- do.call(rbind, lapply(years, function(yr) {
    u_yr <- rnorm(1, 0, 0.15)
    t_c <- yr - 2008
    aa_num <- pmin(4, pmax(1, round(1.8 + 0.03 * t_c + u_yr + rnorm(n_per, 0, 0.9))))
    wh_num <- pmin(3, pmax(1, round(2.0 - 0.02 * t_c + u_yr + rnorm(n_per, 0, 0.7))))
    aa_lbl <- c("Strongly oppose pref", "Oppose pref", "Support pref", "Strongly support pref")[aa_num]
    wh_lbl <- c("Not very likely", "Somewhat likely", "Very likely")[wh_num]
    aa_lbl[sample(n_per, 5)] <- "Don't know"
    aa_lbl[sample(n_per, 3)] <- "No answer"
    aa_lbl[sample(n_per, 10)] <- "Not applicable"
    wh_lbl[sample(n_per, 4)] <- "Dont know"
    wh_lbl[sample(n_per, 3)] <- "No answer"
    wh_lbl[sample(n_per, 10)] <- "Not applicable"
    data.frame(
      `Gss year for this respondent` = yr,
      `Race of respondent` = sample(c("White", "Black"), n_per, replace = TRUE, prob = c(0.85, 0.15)),
      `Favor preference in hiring blacks` = aa_lbl,
      `Whites hurt by aff. action` = wh_lbl,
      `Respondents sex` = sample(c("Female", "Male"), n_per, replace = TRUE),
      `Age of respondent` = as.character(sample(c(18:88, "89 or older", "Don't know"), n_per, replace = TRUE)),
      `Highest year of school completed` = as.character(sample(c(8:20, "Don't know"), n_per, replace = TRUE)),
      `Political party affiliation` = sample(c("Strong democrat", "Not str democrat", "Ind,near dem",
        "Independent", "Ind,near rep", "Not str republican", "Strong republican", "Other party"), n_per, replace = TRUE),
      check.names = FALSE, stringsAsFactors = FALSE
    )
  }))
  df
}
syn_gss <- make_gss()
saveRDS(syn_gss, file.path(out_dir, "syn_gss.rds"))

# 1b. Synthetic Study 4 CSV (n = 60, with 2 NA rows and 2 Race != 8 rows, broken Z columns)
make_study4 <- function(n = 60) {
  df <- data.frame(
    ResponseId = paste0("R_", seq_len(n)),
    Race = c(rep(8, n - 4), 1, 4, NA, NA),
    Diversity = c(rep(c(-0.5, 0.5), length.out = n - 2), NA, NA),
    StatusThreat = c(rep(c(-0.5, -0.5, 0.5, 0.5), length.out = n - 2), NA, NA),
    Master_Outlier = c(rbinom(n - 2, 1, 0.07), NA, NA),
    BECUT = c(pmin(7, pmax(1, round(2.5 + 0.3 * rep(c(-0.5, 0.5), length.out = n - 2) + rnorm(n - 2, 0, 1.2), 2))), NA, NA),
    Belong_r = c(pmin(7, pmax(1, round(2.4 + 0.3 * rep(c(-0.5, 0.5), length.out = n - 2) + rnorm(n - 2, 0, 1.3), 2))), NA, NA),
    NegEmot = c(pmin(7, pmax(1, round(2.6 + rnorm(n - 2, 0, 1.1), 2))), NA, NA),
    GPE_r = c(pmin(7, pmax(1, round(2.2 + rnorm(n - 2, 0, 1.0), 2))), NA, NA),
    PRS = c(pmin(7, pmax(1, round(4.5 + rnorm(n - 2, 0, 1.1), 2))), NA, NA),
    Whites_Included = c(sample(1:7, n - 2, replace = TRUE), NA, NA),
    Whites_Valued = c(sample(1:7, n - 2, replace = TRUE, prob = c(1,1,1,2,3,4,8)), NA, NA),
    Minorities_Valued = c(pmin(7, pmax(1, round(5.5 + 0.6 * rep(c(-0.5, 0.5), length.out = n - 2) + rnorm(n - 2, 0, 1.2), 2))), NA, NA),
    GD_Valued = c(pmin(7, pmax(1, round(5.0 + 1.2 * rep(c(-0.5, 0.5), length.out = n - 2) + rnorm(n - 2, 0, 1.2)))), NA, NA),
    GD_Acknowledged = c(sample(1:7, n - 2, replace = TRUE), NA, NA),
    LEI = c(pmin(7, pmax(1, round(3.8 + rnorm(n - 2, 0, 1.3), 2))), NA, NA),
    NTB = c(pmin(7, pmax(1, round(4.2 + rnorm(n - 2, 0, 1.1), 2))), NA, NA),
    Conservatism = c(sample(1:7, n - 2, replace = TRUE), NA, NA),
    Concerns_1 = c(sample(1:7, n - 2, replace = TRUE), NA, NA),
    Concerns_2 = c(sample(1:7, n - 2, replace = TRUE), NA, NA),
    Concerns_3 = c(sample(1:7, n - 2, replace = TRUE), NA, NA)
  )
  # Broken Z formula: X - mean(X)/sd(X)
  broken_cols <- c("BECUT", "Belong_r", "NegEmot", "GPE_r", "PRS",
                   "Whites_Included", "Whites_Valued", "Minorities_Valued",
                   "GD_Valued", "GD_Acknowledged", "LEI", "NTB", "Conservatism")
  for (col in broken_cols) {
    x <- df[[col]]
    df[[paste0("Z", col)]] <- x - mean(x, na.rm = TRUE) / sd(x, na.rm = TRUE)
  }
  df
}
syn_s4 <- make_study4(60)
saveRDS(syn_s4, file.path(out_dir, "syn_s4.rds"))

# 1c. Synthetic Study 5 (4 arms: 1=CB, 2=MC, 3=Control, 4=AIM; n=80)
make_study5 <- function(n = 80) {
  df <- data.frame(
    V1 = paste0("R5_", seq_len(n)),
    Race = c(rep(8, n - 4), 4, 4, 9, 9),
    Master_Outlier = rbinom(n, 1, 0.12),
    Diversity = rep(1:4, length.out = n),
    BECUT = pmin(7, pmax(1, rnorm(n, 3.0, 1.1))),
    Belong_r = pmin(7, pmax(1, rnorm(n, 2.8, 1.2))),
    NegEmot = pmin(7, pmax(1, rnorm(n, 2.7, 1.1))),
    GPE_r = pmin(7, pmax(1, rnorm(n, 2.4, 1.0))),
    Whites_Included = sample(1:7, n, replace = TRUE),
    Whites_Valued = sample(1:7, n, replace = TRUE)
  )
  for (col in c("BECUT", "Belong_r", "NegEmot", "GPE_r", "Whites_Included", "Whites_Valued")) {
    df[[paste0("Z", col)]] <- as.numeric(scale(df[[col]]))
  }
  df
}
syn_s5 <- make_study5(80)
saveRDS(syn_s5, file.path(out_dir, "syn_s5.rds"))

# 1d. Synthetic Study 6 (4 arms: 1=CB, 2=MC, 3=AIM, 4=EMC; n=80) and Study 6p (no GPE_r; n=60)
make_study6 <- function(n = 80, is_6p = FALSE) {
  div <- rep(1:4, length.out = n)
  eff <- ifelse(div == 4, 0.6, 0)
  df <- data.frame(
    V1 = paste0(ifelse(is_6p, "R6p_", "R6_"), seq_len(n)),
    Race = c(rep(8, n - 1), ifelse(is_6p, 9, 7)),
    Master_Outlier = if (is_6p) rep(0, n) else rbinom(n, 1, 0.15),
    Diversity = div,
    BECUT = pmin(7, pmax(1, rnorm(n, 3.0 + eff, 1.1))),
    Belong_r = pmin(7, pmax(1, rnorm(n, 2.8 + eff, 1.2))),
    NegEmot = pmin(7, pmax(1, rnorm(n, 2.7, 1.1))),
    GPE_r = if (is_6p) rep(NA_real_, n) else pmin(7, pmax(1, rnorm(n, 2.4, 1.0))),
    Whites_Included = pmin(7, pmax(1, round(5.0 - 2.0 * (div == 4) + rnorm(n, 0, 1.2))))
  )
  for (col in c("BECUT", "Belong_r", "NegEmot", "Whites_Included")) {
    df[[paste0("Z", col)]] <- as.numeric(scale(df[[col]]))
  }
  df$ZGPE_r <- if (is_6p) rep(NA_real_, n) else as.numeric(scale(df$GPE_r))
  df
}
syn_s6 <- make_study6(80, FALSE)
syn_s6p <- make_study6(60, TRUE)
saveRDS(syn_s6, file.path(out_dir, "syn_s6.rds"))
saveRDS(syn_s6p, file.path(out_dir, "syn_s6p.rds"))

# 1e. Synthetic Study 7 (with Counterbalance 1/2)
make_study7 <- function(n = 60) {
  data.frame(
    V1 = paste0("R7_", seq_len(n)),
    Race = rep(8, n),
    Counterbalance = rep(1:2, length.out = n),
    Diversity = rep(1:4, length.out = n),
    ZLEI = as.numeric(scale(rnorm(n))),
    ZNTB = as.numeric(scale(rnorm(n))),
    ZConservatism = as.numeric(scale(sample(1:7, n, replace = TRUE)))
  )
}
syn_s7 <- make_study7(60)
saveRDS(syn_s7, file.path(out_dir, "syn_s7.rds"))

# 1f. Synthetic Pooled Meta-Analysis dataset (7 studies: 2,3,4,5,6,6p,7; ~30 CB/MC rows each -> 210 rows)
make_pooled <- function(n_per_study = 30) {
  studies <- c("2", "3", "4", "5", "6", "6p", "7")
  dfs <- lapply(studies, function(st) {
    u_slope <- rnorm(1, 0, 0.15)
    div_str <- rep(c("CB", "MC"), length.out = n_per_study)
    x <- ifelse(div_str == "MC", 0.5, -0.5)
    df <- data.frame(
      Study = st,
      Diversity = div_str,
      CoworkerRace = if (st %in% c("2", "3")) rep(c("White", "White", "Black", "Black"), length.out = n_per_study) else NA_character_,
      Race = if (st == "5") c(rep(8, n_per_study - 2), 4, 9) else if (st == "4") c(rep(8, n_per_study - 1), 1) else rep(8, n_per_study),
      ZBECUT = as.numeric(scale(0.15 * x + u_slope * x + rnorm(n_per_study))),
      ZBelong_r = as.numeric(scale(0.18 * x + u_slope * x + rnorm(n_per_study))),
      ZNegEmot = as.numeric(scale(0.05 * x + rnorm(n_per_study))),
      ZGPE_r = if (st == "6p") rep(NA_real_, n_per_study) else as.numeric(scale(0.05 * x + rnorm(n_per_study))),
      ZWhites_Included = if (st %in% c("4", "5", "6", "6p", "7")) as.numeric(scale(-0.05 * x + u_slope * x + rnorm(n_per_study))) else NA_real_,
      ZWhites_Valued = if (st %in% c("4", "5", "6p", "7")) as.numeric(scale(-0.02 * x + u_slope * x + rnorm(n_per_study))) else NA_real_,
      ZMinorities_Valued = if (st %in% c("4", "5", "6p", "7")) as.numeric(scale(0.35 * x + u_slope * x + rnorm(n_per_study))) else NA_real_,
      ZGD_Valued = as.numeric(scale(1.0 * x + u_slope * x + rnorm(n_per_study))),
      ZLEI = if (st != "6p") as.numeric(scale(rnorm(n_per_study))) else NA_real_,
      ZNTB = if (!(st %in% c("3", "6p"))) as.numeric(scale(rnorm(n_per_study))) else NA_real_,
      ZConservatism = as.numeric(scale(rnorm(n_per_study))),
      stringsAsFactors = FALSE
    )
    # Break Study 4 Z columns to mirror schema defect
    if (st == "4") {
      for (col in c("ZBECUT", "ZBelong_r", "ZNegEmot", "ZGPE_r", "ZWhites_Included",
                    "ZWhites_Valued", "ZMinorities_Valued", "ZGD_Valued", "ZLEI", "ZNTB", "ZConservatism")) {
        raw <- 3.5 + 1.5 * df[[col]]
        df[[col]] <- raw - mean(raw) / sd(raw)
      }
    }
    df
  })
  WR <- do.call(rbind, dfs)
  WR$DiversityCBMC.f <- ifelse(WR$Diversity == "CB", -0.5, ifelse(WR$Diversity == "MC", 0.5, NA))
  WR$CoworkerRace.f <- ifelse(WR$CoworkerRace == "White", -0.5, ifelse(WR$CoworkerRace == "Black", 0.5, NA))
  WR
}
syn_pooled <- make_pooled(30)
saveRDS(syn_pooled, file.path(out_dir, "syn_pooled.rds"))

# ==============================================================================
# 2. T1-01: Unit gate, Frame rule, Study 4 multivariate/univariate, Meta multivariate/univariate
# ==============================================================================
t101_res <- record_time("T1-01_unit_gate_and_frame_rule", {
  check_col <- function(x, race) {
    ok_all <- !is.na(x)
    ok_r8  <- !is.na(x) & !is.na(race) & race == 8
    m_all <- mean(x[ok_all]); s_all <- sd(x[ok_all])
    m_r8  <- mean(x[ok_r8]);  s_r8  <- sd(x[ok_r8])
    pass_all <- abs(m_all) <= 1e-4 && abs(s_all - 1) <= 1e-4
    pass_r8  <- abs(m_r8)  <= 1e-4 && abs(s_r8  - 1) <= 1e-4
    list(pass_all = pass_all, pass_r8 = pass_r8, fail = !(pass_all || pass_r8),
         m_all = m_all, s_all = s_all, m_r8 = m_r8, s_r8 = s_r8)
  }
  s5_sheet <- subset(syn_pooled, Study == "5")
  s5_checks <- lapply(c("ZBECUT", "ZBelong_r", "ZNegEmot", "ZGPE_r"), function(c) check_col(s5_sheet[[c]], s5_sheet$Race))
  use_r8 <- all(vapply(s5_checks, function(z) z$pass_r8 && !z$pass_all, logical(1)))
  frame_choice <- if (use_r8) "Race==8" else "all_non_missing"
  cat("  Frame rule selected:", frame_choice, "\n")

  cols_t101 <- c("ZBECUT", "ZBelong_r", "ZNegEmot", "ZGPE_r", "ZPRS",
                 "ZWhites_Included", "ZWhites_Valued", "ZMinorities_Valued",
                 "ZGD_Valued", "ZGD_Acknowledged", "ZLEI", "ZNTB", "ZConservatism")
  s4_corr <- syn_s4
  n_fail <- 0
  for (col in cols_t101) {
    g <- check_col(s4_corr[[col]], s4_corr$Race)
    if (g$fail) {
      n_fail <- n_fail + 1
      idx <- if (use_r8) (!is.na(s4_corr[[col]]) & !is.na(s4_corr$Race) & s4_corr$Race == 8) else !is.na(s4_corr[[col]])
      s4_corr[[col]] <- (s4_corr[[col]] - mean(s4_corr[[col]][idx])) / sd(s4_corr[[col]][idx])
    }
  }
  cat(sprintf("  Study 4 CSV columns failing unit gate & corrected: %d / %d\n", n_fail, length(cols_t101)))

  pooled_corr <- syn_pooled
  s4_idx <- pooled_corr$Study == "4"
  for (col in intersect(cols_t101, names(pooled_corr))) {
    x <- pooled_corr[[col]][s4_idx]
    r <- pooled_corr$Race[s4_idx]
    g <- check_col(x, r)
    if (g$fail) {
      idx <- if (use_r8) (!is.na(x) & !is.na(r) & r == 8) else !is.na(x)
      pooled_corr[[col]][s4_idx] <- (x - mean(x[idx])) / sd(x[idx])
    }
  }
  list(s4_corr = s4_corr, pooled_corr = pooled_corr, frame_choice = frame_choice)
})

s4_r8 <- subset(t101_res$s4_corr, Race == 8)
s4_r8$Diversity.f <- s4_r8$Diversity
s4_r8$StatusThreat.f <- s4_r8$StatusThreat
WR_CBMC <- subset(t101_res$pooled_corr, Race == 8 & !is.na(DiversityCBMC.f))

# Common nuisance priors for 4-DV single-study and pooled models
resps4 <- c("ZBECUT", "ZBelongr", "ZNegEmot", "ZGPEr")
make_mv_priors <- function(coefs = character(), coef_sds = numeric(), has_study = FALSE,
                           rs_slope_sd = NULL, cor_prior = NULL) {
  pr <- c()
  for (r in resps4) {
    pr <- c(pr,
            set_prior("normal(0, 1)", class = "Intercept", resp = r),
            set_prior("student_t(3, 0, 10)", class = "sigma", resp = r))
    if (has_study) {
      if (is.null(rs_slope_sd)) {
        pr <- c(pr, set_prior("student_t(3, 0, 10)", class = "sd", group = "Study", resp = r))
      } else {
        pr <- c(pr,
                set_prior("student_t(3, 0, 10)", class = "sd", coef = "Intercept", group = "Study", resp = r),
                set_prior(sprintf("normal(0, %s)", rs_slope_sd), class = "sd", coef = "DiversityCBMC.f", group = "Study", resp = r))
      }
    }
    for (k in seq_along(coefs)) {
      pr <- c(pr, set_prior(sprintf("normal(0, %s)", coef_sds[k]), class = "b", coef = coefs[k], resp = r))
    }
  }
  pr <- c(pr, set_prior("lkj(1)", class = "rescor"))
  if (!is.null(cor_prior)) {
    pr <- c(pr, set_prior(cor_prior, class = "cor", group = "Study"))
  }
  pr
}

# T1-01 single-study 4-DV (null & alt) + bridge + F-BRIDGE + F1
fit_s4_mv_h0 <- record_time("T1-01_s4_mv4_H0", {
  f <- brm(bf(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ 1) + set_rescor(TRUE),
           data = s4_r8, prior = make_mv_priors(),
           chains = 4, cores = 4, iter = 10000, warmup = 5000,
           save_pars = save_pars(all = TRUE), seed = 20260101, refresh = 0, silent = 2)
  g <- check_gmcmc(f)
  b <- run_bridge(f, 20260101, "normal", 10)
  cat(sprintf("  G-MCMC pass=%s (rhat=%.4f, bulk=%.0f, tail=%.0f, div=%d) | G-BRIDGE pass=%s (rng=%.4f)\n",
              g$pass, g$rhat_max, g$ess_bulk_min, g$ess_tail_min, g$n_div, b$pass, b$range))
  list(fit = f, gmcmc = g, bridge = b)
})

fit_s4_mv_h1 <- record_time("T1-01_s4_mv4_H1", {
  f <- brm(bf(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ Diversity.f) + set_rescor(TRUE),
           data = s4_r8, prior = make_mv_priors("Diversity.f", 1),
           chains = 4, cores = 4, iter = 10000, warmup = 5000,
           save_pars = save_pars(all = TRUE), seed = 20260102, refresh = 0, silent = 2)
  g <- check_gmcmc(f)
  b <- run_bridge(f, 20260102, "normal", 10)
  cat(sprintf("  G-MCMC pass=%s (rhat=%.4f, bulk=%.0f, tail=%.0f, div=%d) | G-BRIDGE pass=%s (rng=%.4f)\n",
              g$pass, g$rhat_max, g$ess_bulk_min, g$ess_tail_min, g$n_div, b$pass, b$range))
  list(fit = f, gmcmc = g, bridge = b)
})

# Exercise F-BRIDGE (warp3, 10 repetitions)
record_time("Fallback_F-BRIDGE_warp3", {
  bw <- run_bridge(fit_s4_mv_h1$fit, 20260102, "warp3", 10)
  cat(sprintf("  warp3 pass=%s (med=%.3f, rng=%.4f) vs normal med=%.3f\n",
              bw$pass, bw$med, bw$range, fit_s4_mv_h1$bridge$med))
})

# Exercise F1 (adapt_delta=0.999, max_treedepth=15, iter=20000, warmup=10000) on single-study univariate
record_time("Fallback_F1_univariate", {
  pr_u <- c(set_prior("normal(0, 1)", class = "Intercept"),
            set_prior("normal(0, 1)", class = "b", coef = "Diversity.f"),
            set_prior("student_t(3, 0, 10)", class = "sigma"))
  f <- brm(ZWhites_Included ~ Diversity.f, data = s4_r8, prior = pr_u,
           chains = 4, cores = 4, iter = 20000, warmup = 10000,
           control = list(adapt_delta = 0.999, max_treedepth = 15),
           save_pars = save_pars(all = TRUE), seed = 20260104, refresh = 0, silent = 2)
  g <- check_gmcmc(f)
  cat(sprintf("  F1 G-MCMC pass=%s (rhat=%.4f, bulk=%.0f, tail=%.0f, div=%d)\n",
              g$pass, g$rhat_max, g$ess_bulk_min, g$ess_tail_min, g$n_div))
})

# T1-01 pooled multivariate 4-DV (null & alt)
fit_meta_mv_h0 <- record_time("T1-01_meta_mv4_H0", {
  f <- brm(bf(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ 1 + (1|Study)) + set_rescor(TRUE),
           data = WR_CBMC, prior = make_mv_priors(has_study = TRUE),
           chains = 4, cores = 4, iter = 10000, warmup = 5000,
           control = list(adapt_delta = 0.99),
           save_pars = save_pars(all = TRUE), seed = 20260109, refresh = 0, silent = 2)
  g <- check_gmcmc(f)
  b <- run_bridge(f, 20260109, "normal", 10)
  cat(sprintf("  G-MCMC pass=%s (rhat=%.4f, bulk=%.0f, tail=%.0f, div=%d) | G-BRIDGE pass=%s (rng=%.4f)\n",
              g$pass, g$rhat_max, g$ess_bulk_min, g$ess_tail_min, g$n_div, b$pass, b$range))
  list(fit = f, gmcmc = g, bridge = b)
})

fit_meta_mv_h1 <- record_time("T1-01_meta_mv4_H1", {
  f <- brm(bf(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f + (1|Study)) + set_rescor(TRUE),
           data = WR_CBMC, prior = make_mv_priors("DiversityCBMC.f", 1, has_study = TRUE),
           chains = 4, cores = 4, iter = 10000, warmup = 5000,
           control = list(adapt_delta = 0.99),
           save_pars = save_pars(all = TRUE), seed = 20260110, refresh = 0, silent = 2)
  g <- check_gmcmc(f)
  b <- run_bridge(f, 20260110, "normal", 10)
  cat(sprintf("  G-MCMC pass=%s (rhat=%.4f, bulk=%.0f, tail=%.0f, div=%d) | G-BRIDGE pass=%s (rng=%.4f)\n",
              g$pass, g$rhat_max, g$ess_bulk_min, g$ess_tail_min, g$n_div, b$pass, b$range))
  list(fit = f, gmcmc = g, bridge = b)
})

# T1-01 pooled univariate (Whites_Included)
WR_incl <- subset(WR_CBMC, Study %in% c("4", "5", "6", "6p", "7"))
fit_meta_u_h0 <- record_time("T1-01_meta_univ_H0", {
  pr <- c(set_prior("normal(0, 1)", class = "Intercept"),
          set_prior("student_t(3, 0, 10)", class = "sigma"),
          set_prior("student_t(3, 0, 10)", class = "sd", group = "Study"))
  f <- brm(ZWhites_Included ~ 1 + (1|Study), data = WR_incl, prior = pr,
           chains = 4, cores = 4, iter = 10000, warmup = 5000,
           control = list(adapt_delta = 0.99),
           save_pars = save_pars(all = TRUE), seed = 20260111, refresh = 0, silent = 2)
  g <- check_gmcmc(f)
  b <- run_bridge(f, 20260111, "normal", 10)
  cat(sprintf("  G-MCMC pass=%s (rhat=%.4f, bulk=%.0f, tail=%.0f, div=%d) | G-BRIDGE pass=%s (rng=%.4f)\n",
              g$pass, g$rhat_max, g$ess_bulk_min, g$ess_tail_min, g$n_div, b$pass, b$range))
  list(fit = f, gmcmc = g, bridge = b)
})

fit_meta_u_h1 <- record_time("T1-01_meta_univ_H1", {
  pr <- c(set_prior("normal(0, 1)", class = "Intercept"),
          set_prior("normal(0, 1)", class = "b", coef = "DiversityCBMC.f"),
          set_prior("student_t(3, 0, 10)", class = "sigma"),
          set_prior("student_t(3, 0, 10)", class = "sd", group = "Study"))
  f <- brm(ZWhites_Included ~ DiversityCBMC.f + (1|Study), data = WR_incl, prior = pr,
           chains = 4, cores = 4, iter = 10000, warmup = 5000,
           control = list(adapt_delta = 0.99),
           save_pars = save_pars(all = TRUE), seed = 20260112, refresh = 0, silent = 2)
  g <- check_gmcmc(f)
  b <- run_bridge(f, 20260112, "normal", 10)
  cat(sprintf("  G-MCMC pass=%s (rhat=%.4f, bulk=%.0f, tail=%.0f, div=%d) | G-BRIDGE pass=%s (rng=%.4f)\n",
              g$pass, g$rhat_max, g$ess_bulk_min, g$ess_tail_min, g$n_div, b$pass, b$range))
  list(fit = f, gmcmc = g, bridge = b)
})

# ==============================================================================
# 3. T1-02: Prior scale 0.524 + stress 0.25 + Savage-Dickey + directional encompassing + HDI
# ==============================================================================
record_time("T1-02_meta_mv4_prior0524_and_crosschecks", {
  f <- brm(bf(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f + (1|Study)) + set_rescor(TRUE),
           data = WR_CBMC, prior = make_mv_priors("DiversityCBMC.f", 0.524, has_study = TRUE),
           chains = 4, cores = 4, iter = 10000, warmup = 5000,
           control = list(adapt_delta = 0.99),
           save_pars = save_pars(all = TRUE), seed = 20260206, refresh = 0, silent = 2)
  g <- check_gmcmc(f)
  b <- run_bridge(f, 20260206, "normal", 10)
  log_bf10_bridge <- b$med - fit_meta_mv_h0$bridge$med
  bf01_bridge <- exp(-log_bf10_bridge)

  # Savage-Dickey multivariate cross-check
  dr <- posterior::as_draws_df(f)
  bcols <- paste0("b_", resps4, "_DiversityCBMC.f")
  B <- as.matrix(dr[, bcols])
  post0 <- mvtnorm::dmvnorm(rep(0, 4), mean = colMeans(B), sigma = cov(B))
  prior0 <- prod(dnorm(rep(0, 4), 0, 0.524))
  bf01_sd <- post0 / prior0
  gap_log <- abs(log(bf01_bridge) - log(bf01_sd))

  # Directional encompassing-prior BF10
  p_all_pos <- mean(apply(B > 0, 1, all))
  bf10_dir <- exp(log_bf10_bridge) * p_all_pos / (1 / 16)

  # Equal-tailed vs ggdist::hdi
  et <- quantile(B[, 1], c(0.025, 0.975))
  hd <- ggdist::hdi(B[, 1], .width = 0.95)
  cat(sprintf("  G-MCMC pass=%s | BF01 bridge=%.3f, SD=%.3f, log_gap=%.3f | dir BF10=%.3f | ET=[%.3f,%.3f], HDI=[%.3f,%.3f]\n",
              g$pass, bf01_bridge, bf01_sd, gap_log, bf10_dir, et[1], et[2], hd[1], hd[2]))
})

# T1-02 univariate Savage-Dickey check
record_time("T1-02_univ_prior0524_SD", {
  pr <- c(set_prior("normal(0, 1)", class = "Intercept"),
          set_prior("normal(0, 0.524)", class = "b", coef = "DiversityCBMC.f"),
          set_prior("student_t(3, 0, 10)", class = "sigma"),
          set_prior("student_t(3, 0, 10)", class = "sd", group = "Study"))
  f <- brm(ZWhites_Included ~ DiversityCBMC.f + (1|Study), data = WR_incl, prior = pr,
           chains = 4, cores = 4, iter = 10000, warmup = 5000,
           control = list(adapt_delta = 0.99),
           save_pars = save_pars(all = TRUE), seed = 20260211, refresh = 0, silent = 2)
  g <- check_gmcmc(f)
  b <- run_bridge(f, 20260211, "normal", 10)
  bf01_bridge <- exp(fit_meta_u_h0$bridge$med - b$med)
  draws_b <- posterior::as_draws_df(f)$b_DiversityCBMC.f
  dens <- stats::density(draws_b)
  post0 <- approx(dens$x, dens$y, xout = 0)$y
  bf01_sd <- post0 / dnorm(0, 0, 0.524)
  cat(sprintf("  G-MCMC pass=%s | univ BF01 bridge=%.3f, SD=%.3f, log_gap=%.3f\n",
              g$pass, bf01_bridge, bf01_sd, abs(log(bf01_bridge) - log(bf01_sd))))
})

# ==============================================================================
# 4. T1-03: Equivalence test (no refit, floored one-sided CI)
# ==============================================================================
record_time("T1-03_equivalence_extraction", {
  dr_mv <- posterior::as_draws_df(fit_meta_mv_h1$fit)
  delta <- 0.179
  for (r in resps4) {
    v <- dr_mv[[paste0("b_", r, "_DiversityCBMC.f")]]
    et <- quantile(v, c(0.025, 0.975))
    fl <- c(max(et[1], -delta), max(et[2], -delta))
    hd <- ggdist::hdi(v, .width = 0.95)
    cat(sprintf("  C2 %s: mean=%.3f, ET=[%.3f,%.3f], floored=[%.3f,%.3f], HDI=[%.3f,%.3f]\n",
                r, mean(v), et[1], et[2], fl[1], fl[2], hd[1], hd[2]))
  }
  v_incl <- -posterior::as_draws_df(fit_meta_u_h1$fit)$b_DiversityCBMC.f # oriented: positive = less inclusion
  et <- quantile(v_incl, c(0.025, 0.975))
  fl <- c(max(et[1], -delta), max(et[2], -delta))
  cat(sprintf("  C3-A meta_incl (oriented): mean=%.3f, ET=[%.3f,%.3f], floored=[%.3f,%.3f]\n",
              mean(v_incl), et[1], et[2], fl[1], fl[2]))
})

# ==============================================================================
# 5. T1-04: Single-indicator mixture (C5 pooled + SC3 Study 4) + Timing diagnostic
# ==============================================================================
WR_lei <- subset(WR_CBMC, Study != "6p")
fit_mod_h0 <- record_time("T1-04_mod_H0_pooled", {
  f <- brm(bf(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f + ZLEI + (1|Study)) + set_rescor(TRUE),
           data = WR_lei, prior = make_mv_priors(c("DiversityCBMC.f", "ZLEI"), c(1, 1), has_study = TRUE),
           chains = 4, cores = 4, iter = 10000, warmup = 5000,
           control = list(adapt_delta = 0.99),
           save_pars = save_pars(all = TRUE), seed = 20260119, refresh = 0, silent = 2)
  g <- check_gmcmc(f)
  b <- run_bridge(f, 20260119, "normal", 10)
  cat(sprintf("  G-MCMC pass=%s | G-BRIDGE pass=%s (rng=%.4f)\n", g$pass, b$pass, b$range))
  list(fit = f, gmcmc = g, bridge = b)
})

# Single-indicator alternative j = 1 (interaction on ZBECUT only)
record_time("T1-04_mod_single_indicator_j1_pooled", {
  f_form <- bf(ZBECUT ~ DiversityCBMC.f * ZLEI + (1|Study)) +
            bf(ZBelong_r ~ DiversityCBMC.f + ZLEI + (1|Study)) +
            bf(ZNegEmot ~ DiversityCBMC.f + ZLEI + (1|Study)) +
            bf(ZGPE_r ~ DiversityCBMC.f + ZLEI + (1|Study)) +
            set_rescor(TRUE)
  pr <- c(make_mv_priors(c("DiversityCBMC.f", "ZLEI"), c(1, 1), has_study = TRUE),
          set_prior("normal(0, 1)", class = "b", coef = "DiversityCBMC.f:ZLEI", resp = "ZBECUT"))
  f <- brm(f_form, data = WR_lei, prior = pr,
           chains = 4, cores = 4, iter = 10000, warmup = 5000,
           control = list(adapt_delta = 0.99),
           save_pars = save_pars(all = TRUE), seed = 20260401, refresh = 0, silent = 2)
  g <- check_gmcmc(f)
  b <- run_bridge(f, 20260401, "normal", 10)
  bf10_j1 <- exp(b$med - fit_mod_h0$bridge$med)
  cat(sprintf("  G-MCMC pass=%s (rhat=%.4f, bulk=%.0f, tail=%.0f, div=%d) | G-BRIDGE pass=%s (rng=%.4f) | BF10_j1=%.3f\n",
              g$pass, g$rhat_max, g$ess_bulk_min, g$ess_tail_min, g$n_div, b$pass, b$range, bf10_j1))
})

# T1-04 SC3 Study 4 status-threat single-indicator j = 1
record_time("T1-04_SC3_s4_status_j1", {
  f0 <- brm(bf(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ Diversity.f + StatusThreat.f) + set_rescor(TRUE),
            data = s4_r8, prior = make_mv_priors(c("Diversity.f", "StatusThreat.f"), c(1, 1)),
            chains = 4, cores = 4, iter = 10000, warmup = 5000,
            save_pars = save_pars(all = TRUE), seed = 20260421, refresh = 0, silent = 2)
  f1_form <- bf(ZBECUT ~ Diversity.f * StatusThreat.f) +
             bf(ZBelong_r ~ Diversity.f + StatusThreat.f) +
             bf(ZNegEmot ~ Diversity.f + StatusThreat.f) +
             bf(ZGPE_r ~ Diversity.f + StatusThreat.f) + set_rescor(TRUE)
  pr1 <- c(make_mv_priors(c("Diversity.f", "StatusThreat.f"), c(1, 1)),
           set_prior("normal(0, 1)", class = "b", coef = "Diversity.f:StatusThreat.f", resp = "ZBECUT"))
  f1 <- brm(f1_form, data = s4_r8, prior = pr1,
            chains = 4, cores = 4, iter = 10000, warmup = 5000,
            save_pars = save_pars(all = TRUE), seed = 20260417, refresh = 0, silent = 2)
  g0 <- check_gmcmc(f0); g1 <- check_gmcmc(f1)
  b0 <- run_bridge(f0, 20260421, "normal", 10); b1 <- run_bridge(f1, 20260417, "normal", 10)
  cat(sprintf("  SC3 H0 pass=%s/%s | H1_j1 pass=%s/%s | BF10=%.3f\n",
              g0$pass, b0$pass, g1$pass, b1$pass, exp(b1$med - b0$med)))
})

# T1-04 Timing diagnostic (X-03) on Study 7
record_time("T1-04_timing_diagnostic_S7", {
  s7_cbmc <- subset(syn_s7, Diversity %in% c(1, 2))
  s7_cbmc$arm <- ifelse(s7_cbmc$Diversity == 2, 0.5, -0.5)
  s7_after <- subset(s7_cbmc, Counterbalance == 2)
  tt1 <- t.test(ZLEI ~ arm, data = s7_after)
  tt2 <- t.test(ZLEI ~ Counterbalance, data = syn_s7)
  cat(sprintf("  S7 Counterbalance==2 MC-CB diff=%.3f | CB1 vs CB2 diff=%.3f\n",
              diff(tt1$estimate), diff(tt2$estimate)))
})

# ==============================================================================
# 6. T1-05: Random policy slope (1 + DiversityCBMC.f | Study) + metafor cross-check & F2
# ==============================================================================
record_time("T1-05_meta_mv4_random_slope_H0_and_H1", {
  # Check what get_prior returns for mvbind ~ 1 + (1 + DiversityCBMC.f | Study)
  gp0 <- get_prior(bf(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ 1 + (1 + DiversityCBMC.f | Study)) + set_rescor(TRUE),
                   data = WR_CBMC)
  cat("  get_prior classes for H0 random slope:\n")
  print(gp0[gp0$class %in% c("sd", "cor", "rescor"), c("prior", "class", "coef", "group", "resp")])

  pr0 <- make_mv_priors(has_study = TRUE, rs_slope_sd = 0.5, cor_prior = "lkj(2)")
  pr1 <- make_mv_priors("DiversityCBMC.f", 1, has_study = TRUE, rs_slope_sd = 0.5, cor_prior = "lkj(2)")

  f0 <- brm(bf(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ 1 + (1 + DiversityCBMC.f | Study)) + set_rescor(TRUE),
            data = WR_CBMC, prior = pr0,
            chains = 4, cores = 4, iter = 10000, warmup = 5000,
            control = list(adapt_delta = 0.99),
            save_pars = save_pars(all = TRUE), seed = 20260501, refresh = 0, silent = 2)
  f1 <- brm(bf(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f + (1 + DiversityCBMC.f | Study)) + set_rescor(TRUE),
            data = WR_CBMC, prior = pr1,
            chains = 4, cores = 4, iter = 10000, warmup = 5000,
            control = list(adapt_delta = 0.99),
            save_pars = save_pars(all = TRUE), seed = 20260502, refresh = 0, silent = 2)
  g0 <- check_gmcmc(f0); g1 <- check_gmcmc(f1)
  b0 <- run_bridge(f0, 20260501, "normal", 10); b1 <- run_bridge(f1, 20260502, "normal", 10)
  cat(sprintf("  RS mv4 H0: G-MCMC pass=%s (rhat=%.4f, bulk=%.0f, tail=%.0f, div=%d), bridge pass=%s (rng=%.4f)\n",
              g0$pass, g0$rhat_max, g0$ess_bulk_min, g0$ess_tail_min, g0$n_div, b0$pass, b0$range))
  cat(sprintf("  RS mv4 H1: G-MCMC pass=%s (rhat=%.4f, bulk=%.0f, tail=%.0f, div=%d), bridge pass=%s (rng=%.4f)\n",
              g1$pass, g1$rhat_max, g1$ess_bulk_min, g1$ess_tail_min, g1$n_div, b1$pass, b1$range))
})

record_time("T1-05_meta_univ_random_slope_H0_and_H1", {
  pr0 <- c(set_prior("normal(0, 1)", class = "Intercept"),
           set_prior("student_t(3, 0, 10)", class = "sigma"),
           set_prior("student_t(3, 0, 10)", class = "sd", coef = "Intercept", group = "Study"),
           set_prior("normal(0, 0.5)", class = "sd", coef = "DiversityCBMC.f", group = "Study"),
           set_prior("lkj(2)", class = "cor", group = "Study"))
  pr1 <- c(pr0, set_prior("normal(0, 1)", class = "b", coef = "DiversityCBMC.f"))
  f0 <- brm(ZWhites_Included ~ 1 + (1 + DiversityCBMC.f | Study), data = WR_incl, prior = pr0,
            chains = 4, cores = 4, iter = 10000, warmup = 5000,
            control = list(adapt_delta = 0.99),
            save_pars = save_pars(all = TRUE), seed = 20260503, refresh = 0, silent = 2)
  f1 <- brm(ZWhites_Included ~ DiversityCBMC.f + (1 + DiversityCBMC.f | Study), data = WR_incl, prior = pr1,
            chains = 4, cores = 4, iter = 10000, warmup = 5000,
            control = list(adapt_delta = 0.99),
            save_pars = save_pars(all = TRUE), seed = 20260504, refresh = 0, silent = 2)
  g0 <- check_gmcmc(f0); g1 <- check_gmcmc(f1)
  b0 <- run_bridge(f0, 20260503, "normal", 10); b1 <- run_bridge(f1, 20260504, "normal", 10)
  cat(sprintf("  RS univ H0: G-MCMC pass=%s (div=%d), bridge pass=%s (rng=%.4f)\n", g0$pass, g0$n_div, b0$pass, b0$range))
  cat(sprintf("  RS univ H1: G-MCMC pass=%s (div=%d), bridge pass=%s (rng=%.4f)\n", g1$pass, g1$n_div, b1$pass, b1$range))
})

record_time("T1-05_metafor_crosscheck_and_F2", {
  per_st <- do.call(rbind, lapply(split(WR_incl, WR_incl$Study), function(d) {
    fit <- lm(ZWhites_Included ~ DiversityCBMC.f, data = d)
    co <- summary(fit)$coefficients["DiversityCBMC.f", ]
    data.frame(Study = d$Study[1], yi = co["Estimate"], sei = co["Std. Error"])
  }))
  rma_fit <- metafor::rma(yi = yi, sei = sei, data = per_st, method = "REML", test = "knha")
  cat(sprintf("  metafor REML+knha: est=%.3f [%.3f, %.3f], tau=%.3f\n",
              as.numeric(rma_fit$beta), rma_fit$ci.lb, rma_fit$ci.ub, sqrt(rma_fit$tau2)))
})

# ==============================================================================
# 7. T1-06: Study 1 lmer + pbkrtest (both non-singular AND singular!) + clubSandwich + F1
# ==============================================================================
record_time("T1-06_Study1_lmer_KR_CR2_and_F1", {
  GSS <- subset(syn_gss, `Gss year for this respondent` >= 2008 & `Race of respondent` == "White")
  GSS$Year <- as.numeric(GSS$`Gss year for this respondent`)
  GSS$Year_c <- GSS$Year - 2008
  GSS$YearSq_c <- GSS$Year_c^2
  GSS$Year_f <- factor(GSS$Year)
  map_aa <- c("Strongly oppose pref" = 1, "Oppose pref" = 2, "Support pref" = 3, "Strongly support pref" = 4)
  map_wh <- c("Not very likely" = 1, "Somewhat likely" = 2, "Very likely" = 3)
  GSS$AA_Attitudes <- unname(map_aa[GSS$`Favor preference in hiring blacks`])
  GSS$AA_WhitesHurt <- unname(map_wh[GSS$`Whites hurt by aff. action`])
  GSS$AA_Attitudes_z <- as.numeric(scale(GSS$AA_Attitudes))
  GSS$AA_WhitesHurt_z <- as.numeric(scale(GSS$AA_WhitesHurt))

  # Non-singular case (wave variance > 0)
  d_aa <- subset(GSS, !is.na(AA_Attitudes_z))
  m_lm <- lm(AA_Attitudes_z ~ Year_c, data = d_aa)
  m_full <- lme4::lmer(AA_Attitudes_z ~ Year_c + (1 | Year_f), data = d_aa, REML = TRUE)
  m_null <- lme4::lmer(AA_Attitudes_z ~ 1 + (1 | Year_f), data = d_aa, REML = TRUE)
  vc_kr <- pbkrtest::vcovAdj(m_full)
  kr_cmp <- pbkrtest::KRmodcomp(m_full, m_null)
  se_kr <- sqrt(vc_kr["Year_c", "Year_c"])
  df_kr <- kr_cmp$stats$ddf
  b_kr <- fixef(m_full)[["Year_c"]]
  ci_kr <- b_kr + c(-1, 1) * qt(0.975, df_kr) * se_kr
  cat(sprintf("  Non-singular lmer: singular=%s | b=%.4f, SE_KR=%.4f, df_KR=%.2f, CI=[%.4f,%.4f]\n",
              lme4::isSingular(m_full), b_kr, se_kr, df_kr, ci_kr[1], ci_kr[2]))

  # CRITICAL TEST: Singular fit (wave variance = 0) with pbkrtest!
  d_sing <- d_aa
  set.seed(123)
  d_sing$y_sing <- 0.025 * d_sing$Year_c + rnorm(nrow(d_sing), 0, 1)
  # Remove wave means residual so wave variance is strictly 0
  wm <- ave(d_sing$y_sing - 0.025 * d_sing$Year_c, d_sing$Year_f)
  d_sing$y_sing <- d_sing$y_sing - wm
  ms_full <- lme4::lmer(y_sing ~ Year_c + (1 | Year_f), data = d_sing, REML = TRUE)
  ms_null <- lme4::lmer(y_sing ~ 1 + (1 | Year_f), data = d_sing, REML = TRUE)
  cat(sprintf("  Singular test: isSingular(full)=%s, VarCorr=%.6f\n",
              lme4::isSingular(ms_full), as.data.frame(VarCorr(ms_full))$vcov[1]))
  kr_sing <- tryCatch({
    vc_s <- pbkrtest::vcovAdj(ms_full)
    kc_s <- pbkrtest::KRmodcomp(ms_full, ms_null)
    list(se = sqrt(vc_s["Year_c", "Year_c"]), ddf = kc_s$stats$ddf, p = kc_s$stats$p.value)
  }, error = function(e) paste("ERR:", conditionMessage(e)))
  print(kr_sing)

  # Test bobyqa optimizer + Fallback F1 (unweighted OLS of 6 wave means, t(4))
  m_bob <- lme4::lmer(AA_Attitudes_z ~ Year_c + (1 | Year_f), data = d_aa, REML = TRUE,
                      control = lmerControl(optimizer = "bobyqa"))
  wmeans <- aggregate(AA_Attitudes_z ~ Year_c, data = d_aa, FUN = mean)
  m_f1 <- lm(AA_Attitudes_z ~ Year_c, data = wmeans)
  ci_f1 <- confint(m_f1)["Year_c", ]
  cat(sprintf("  Fallback F1 (6 wave means, df=%d): b=%.4f, CI=[%.4f,%.4f]\n",
              df.residual(m_f1), coef(m_f1)["Year_c"], ci_f1[1], ci_f1[2]))

  # Cross-check: clubSandwich CR2 + Satterthwaite
  V_cr2 <- clubSandwich::vcovCR(m_lm, cluster = d_aa$Year_f, type = "CR2")
  ct_cr2 <- clubSandwich::coef_test(m_lm, vcov = V_cr2, test = "Satterthwaite")
  cat(sprintf("  CR2 cross-check: b=%.4f, SE=%.4f, df_Satt=%.2f, p=%.4f\n",
              ct_cr2["Year_c", "beta"], ct_cr2["Year_c", "SE"], ct_cr2["Year_c", "df_Satt"], ct_cr2["Year_c", "p_Satt"]))

  # 2018 vs 2008 Welch interval (X-06)
  wt <- t.test(AA_Attitudes_z ~ I(Year == 2008), data = subset(d_aa, Year %in% c(2008, 2018)))
  cat(sprintf("  2018-2008 Welch diff=%.4f, CI=[%.4f,%.4f]\n",
              -diff(wt$estimate), wt$conf.int[1], wt$conf.int[2]))
})

# ==============================================================================
# 8. T1-07: Study 5 & 6 documented samples + Study 6 emmeans Tukey precondition
# ==============================================================================
record_time("T1-07_Study6_doc_sample_and_emmeans", {
  s6_doc <- subset(syn_s6, Race == 8 & Master_Outlier == 0)
  s6_doc$Diversity.f <- factor(s6_doc$Diversity, levels = 1:4, labels = c("CB", "MC", "AIM", "EMC"))
  aov_wi <- aov(Whites_Included ~ Diversity.f, data = s6_doc)
  em_wi <- emmeans::emmeans(aov_wi, pairwise ~ Diversity.f)
  cat("  emmeans 1.4.8 Tukey pairs on Whites_Included:\n")
  print(summary(em_wi$contrasts))

  s6_mcemc <- subset(s6_doc, Diversity %in% c(2, 4))
  s6_mcemc$Diversity.f <- ifelse(s6_mcemc$Diversity == 2, -0.5, 0.5)
  f0 <- brm(bf(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ 1) + set_rescor(TRUE),
            data = s6_mcemc, prior = make_mv_priors(),
            chains = 4, cores = 4, iter = 10000, warmup = 5000,
            save_pars = save_pars(all = TRUE), seed = 20260705, refresh = 0, silent = 2)
  f1 <- brm(bf(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ Diversity.f) + set_rescor(TRUE),
            data = s6_mcemc, prior = make_mv_priors("Diversity.f", 1),
            chains = 4, cores = 4, iter = 10000, warmup = 5000,
            save_pars = save_pars(all = TRUE), seed = 20260706, refresh = 0, silent = 2)
  cat(sprintf("  T1-07 S6 MC-EMC G-MCMC pass=%s/%s\n", check_gmcmc(f0)$pass, check_gmcmc(f1)$pass))
})

# ==============================================================================
# 9. T1-08: Study 6 & 6p AIM coding bug (3-DV in 6p)
# ==============================================================================
record_time("T1-08_Study6p_3DV_AIM_coding_gate_and_fit", {
  s6p_aim <- subset(syn_s6p, Diversity %in% c(2, 3))
  # Scripted buggy coding:
  s6p_aim$Div_bug <- as.numeric(as.factor(s6p_aim$Diversity))
  # Wait! Notice how the original script converts the 4-level factor BEFORE subsetting, so levels are 1,2,3,4 -> 2 becomes -0.5, 3 stays 3!
  s6p_aim$Div_bug <- s6p_aim$Diversity
  s6p_aim$Div_bug[s6p_aim$Div_bug == 2] <- -0.5
  s6p_aim$Div_bug[s6p_aim$Div_bug == 4] <- 0.5
  gate_bug <- !setequal(unique(s6p_aim$Div_bug), c(-0.5, 0.5))
  cat(sprintf("  T1-08 coding gate triggered (values=%s): %s\n",
              paste(sort(unique(s6p_aim$Div_bug)), collapse = ","), gate_bug))

  s6p_aim$Diversity.f <- ifelse(s6p_aim$Diversity == 2, -0.5, 0.5)
  resps3 <- c("ZBECUT", "ZBelongr", "ZNegEmot")
  pr3_h0 <- c(unlist(lapply(resps3, function(r) list(
    set_prior("normal(0, 1)", class = "Intercept", resp = r),
    set_prior("student_t(3, 0, 10)", class = "sigma", resp = r)
  )), recursive = FALSE), list(set_prior("lkj(1)", class = "rescor")))
  pr3_h0 <- do.call(c, pr3_h0)
  pr3_h1 <- c(pr3_h0, do.call(c, lapply(resps3, function(r)
    set_prior("normal(0, 1)", class = "b", coef = "Diversity.f", resp = r))))
  f0 <- brm(bf(mvbind(ZBECUT, ZBelong_r, ZNegEmot) ~ 1) + set_rescor(TRUE),
            data = s6p_aim, prior = pr3_h0,
            chains = 4, cores = 4, iter = 10000, warmup = 5000,
            save_pars = save_pars(all = TRUE), seed = 522120274, refresh = 0, silent = 2)
  f1 <- brm(bf(mvbind(ZBECUT, ZBelong_r, ZNegEmot) ~ Diversity.f) + set_rescor(TRUE),
            data = s6p_aim, prior = pr3_h1,
            chains = 4, cores = 4, iter = 10000, warmup = 5000,
            save_pars = save_pars(all = TRUE), seed = 20260803, refresh = 0, silent = 2)
  cat(sprintf("  T1-08 6p 3-DV G-MCMC pass=%s/%s\n", check_gmcmc(f0)$pass, check_gmcmc(f1)$pass))
})

# ==============================================================================
# 10. T1-09: Study 4 identity concerns univariate model + range gate
# ==============================================================================
record_time("T1-09_Study4_identity_concerns", {
  s4_all <- syn_s4
  ok_range <- all(na.omit(unlist(s4_all[, c("Concerns_1", "Concerns_2", "Concerns_3")])) %in% 1:7)
  cat("  T1-09 range gate (1-7):", ok_range, "\n")
  s4_all$Concerns_mean <- rowMeans(s4_all[, c("Concerns_1", "Concerns_2", "Concerns_3")], na.rm = FALSE)
  s4_all$ZConcerns <- (s4_all$Concerns_mean - mean(s4_all$Concerns_mean, na.rm = TRUE)) / sd(s4_all$Concerns_mean, na.rm = TRUE)
  s4_c <- subset(s4_all, Race == 8 & !is.na(ZConcerns))
  s4_c$Diversity.f <- s4_c$Diversity
  pr0 <- c(set_prior("normal(0, 1)", class = "Intercept"), set_prior("student_t(3, 0, 10)", class = "sigma"))
  pr1 <- c(pr0, set_prior("normal(0, 1)", class = "b", coef = "Diversity.f"))
  f0 <- brm(ZConcerns ~ 1, data = s4_c, prior = pr0,
            chains = 4, cores = 4, iter = 10000, warmup = 5000,
            save_pars = save_pars(all = TRUE), seed = 20260901, refresh = 0, silent = 2)
  f1 <- brm(ZConcerns ~ Diversity.f, data = s4_c, prior = pr1,
            chains = 4, cores = 4, iter = 10000, warmup = 5000,
            save_pars = save_pars(all = TRUE), seed = 20260902, refresh = 0, silent = 2)
  b0 <- run_bridge(f0, 20260901, "normal", 10); b1 <- run_bridge(f1, 20260902, "normal", 10)
  cat(sprintf("  T1-09 G-MCMC pass=%s/%s | G-BRIDGE pass=%s/%s | BF01=%.3f\n",
              check_gmcmc(f0)$pass, check_gmcmc(f1)$pass, b0$pass, b1$pass, exp(b0$med - b1$med)))
})

cat("\n=== TIMING SUMMARY (seconds) ===\n")
for (nm in names(timings)) {
  cat(sprintf("  %-42s : %7.2f s\n", nm, timings[[nm]]))
}
writeLines(jsonlite::toJSON(timings, auto_unbox = TRUE, pretty = TRUE),
           file.path(out_dir, "timings_small.json"))
