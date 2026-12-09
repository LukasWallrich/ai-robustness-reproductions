#!/usr/bin/env Rscript
# Multivariate executability audit + full-N timing calibration for Ballinger & Crocker (2020) Step 2C
# Exercises every multivariate specification, gate, cross-check, and fallback in protocol/tier1_plan.md.

suppressPackageStartupMessages({
  library(brms)
  library(rstan)
  library(bridgesampling)
  library(posterior)
  library(mvtnorm)
  library(ggdist)
  library(dplyr)
})

options(mc.cores = 4)
rstan_options(auto_write = TRUE)

out_dir <- "review/step2_synthetic"
syn_s4 <- readRDS(file.path(out_dir, "syn_s4.rds"))
syn_s6 <- readRDS(file.path(out_dir, "syn_s6.rds"))
syn_s6p <- readRDS(file.path(out_dir, "syn_s6p.rds"))
syn_pooled <- readRDS(file.path(out_dir, "syn_pooled.rds"))

# Re-standardise Study 4 columns (matching T1-01 unit gate)
cols_t101 <- c("ZBECUT", "ZBelong_r", "ZNegEmot", "ZGPE_r", "ZPRS",
               "ZWhites_Included", "ZWhites_Valued", "ZMinorities_Valued",
               "ZGD_Valued", "ZGD_Acknowledged", "ZLEI", "ZNTB", "ZConservatism")
for (col in cols_t101) {
  syn_s4[[col]] <- (syn_s4[[col]] - mean(syn_s4[[col]], na.rm = TRUE)) / sd(syn_s4[[col]], na.rm = TRUE)
}
s4_idx <- syn_pooled$Study == "4"
for (col in intersect(cols_t101, names(syn_pooled))) {
  x <- syn_pooled[[col]][s4_idx]
  syn_pooled[[col]][s4_idx] <- (x - mean(x, na.rm = TRUE)) / sd(x, na.rm = TRUE)
}

s4_r8 <- subset(syn_s4, Race == 8)
s4_r8$Diversity.f <- s4_r8$Diversity
s4_r8$StatusThreat.f <- s4_r8$StatusThreat
WR_CBMC <- subset(syn_pooled, Race == 8 & !is.na(DiversityCBMC.f))
WR_lei <- subset(WR_CBMC, Study != "6p")

# Fixed Study 7 synthetic data (proper crossed Counterbalance x Diversity)
set.seed(20260007)
syn_s7 <- expand.grid(Counterbalance = 1:2, Diversity = 1:4, rep = 1:8)
syn_s7$Race <- 8
syn_s7$ZLEI <- as.numeric(scale(rnorm(nrow(syn_s7))))
syn_s7$ZNTB <- as.numeric(scale(rnorm(nrow(syn_s7))))
syn_s7$ZConservatism <- as.numeric(scale(sample(1:7, nrow(syn_s7), replace = TRUE)))
saveRDS(syn_s7, file.path(out_dir, "syn_s7.rds"))

resps4 <- c("ZBECUT", "ZBelongr", "ZNegEmot", "ZGPEr")
combine_priors <- function(plist) {
  out <- plist[[1]]
  if (length(plist) > 1) {
    for (i in 2:length(plist)) out <- out + plist[[i]]
  }
  out
}

make_mv_priors <- function(coefs = character(), coef_sds = numeric(), has_study = FALSE,
                           rs_slope_sd = NULL, cor_prior = NULL) {
  plist <- list()
  for (r in resps4) {
    plist[[length(plist) + 1]] <- set_prior("normal(0, 1)", class = "Intercept", resp = r)
    plist[[length(plist) + 1]] <- set_prior("student_t(3, 0, 10)", class = "sigma", resp = r)
    if (has_study) {
      if (is.null(rs_slope_sd)) {
        plist[[length(plist) + 1]] <- set_prior("student_t(3, 0, 10)", class = "sd", group = "Study", resp = r)
      } else {
        plist[[length(plist) + 1]] <- set_prior("student_t(3, 0, 10)", class = "sd", coef = "Intercept", group = "Study", resp = r)
        plist[[length(plist) + 1]] <- set_prior(sprintf("normal(0, %s)", rs_slope_sd), class = "sd", coef = "DiversityCBMC.f", group = "Study", resp = r)
      }
    }
    for (k in seq_along(coefs)) {
      plist[[length(plist) + 1]] <- set_prior(sprintf("normal(0, %s)", coef_sds[k]), class = "b", coef = coefs[k], resp = r)
    }
  }
  plist[[length(plist) + 1]] <- set_prior("lkj(1)", class = "rescor")
  if (!is.null(cor_prior)) {
    plist[[length(plist) + 1]] <- set_prior(cor_prior, class = "cor", group = "Study")
  }
  combine_priors(plist)
}

check_gmcmc <- function(fit) {
  s <- posterior::summarise_draws(posterior::as_draws_df(fit))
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

run_bridge <- function(fit, seed, method = "normal", repetitions = 10) {
  t0 <- proc.time()[["elapsed"]]
  set.seed(seed)
  bs <- bridgesampling::bridge_sampler(fit, method = method, repetitions = repetitions, silent = TRUE)
  dt <- proc.time()[["elapsed"]] - t0
  logmls <- bs$logml
  rng <- diff(range(logmls))
  list(med = median(logmls), range = rng, pass = (rng <= 0.20), sec = dt)
}

timings <- list()
record <- function(name, expr) {
  cat(sprintf("\n--- [%s] START ---\n", name))
  t0 <- proc.time()[["elapsed"]]
  res <- tryCatch(expr, error = function(e) {
    cat(sprintf("ERROR in [%s]: %s\n", name, conditionMessage(e)))
    list(.error = conditionMessage(e))
  })
  dt <- proc.time()[["elapsed"]] - t0
  cat(sprintf("--- [%s] DONE in %.2f s ---\n", name, dt))
  timings[[name]] <<- dt
  res
}

# 1. T1-01 Single-study 4-DV H0 & H1 + F-BRIDGE warp3
fit_s4_h0 <- record("T1-01_s4_mv4_H0", {
  f <- brm(brms::bf(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ 1) + set_rescor(TRUE),
           data = s4_r8, prior = make_mv_priors(),
           chains = 4, cores = 4, iter = 10000, warmup = 5000,
           save_pars = save_pars(all = TRUE), seed = 20260101, refresh = 0, silent = 2)
  et <- max(rowSums(rstan::get_elapsed_time(f$fit)))
  g <- check_gmcmc(f)
  b <- run_bridge(f, 20260101, "normal", 10)
  cat(sprintf("  samp=%.1fs | G-MCMC pass=%s (rhat=%.4f, bulk=%.0f, tail=%.0f, div=%d) | br_norm=%.1fs pass=%s (rng=%.4f)\n",
              et, g$pass, g$rhat_max, g$ess_bulk_min, g$ess_tail_min, g$n_div, b$sec, b$pass, b$range))
  list(fit = f, gmcmc = g, bridge = b, samp_s = et)
})

fit_s4_h1 <- record("T1-01_s4_mv4_H1", {
  f <- brm(brms::bf(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ Diversity.f) + set_rescor(TRUE),
           data = s4_r8, prior = make_mv_priors("Diversity.f", 1),
           chains = 4, cores = 4, iter = 10000, warmup = 5000,
           save_pars = save_pars(all = TRUE), seed = 20260102, refresh = 0, silent = 2)
  et <- max(rowSums(rstan::get_elapsed_time(f$fit)))
  g <- check_gmcmc(f)
  b <- run_bridge(f, 20260102, "normal", 10)
  bw <- run_bridge(f, 20260102, "warp3", 10)
  cat(sprintf("  samp=%.1fs | G-MCMC pass=%s (div=%d) | br_norm=%.1fs (rng=%.4f) | F-BRIDGE warp3=%.1fs (rng=%.4f)\n",
              et, g$pass, g$n_div, b$sec, b$range, bw$sec, bw$range))
  list(fit = f, gmcmc = g, bridge = b, warp3 = bw, samp_s = et)
})

# 2. T1-01 Pooled 4-DV H0 & H1 + T1-02 (0.524 via update!) + T1-03 equivalence
fit_meta_h0 <- record("T1-01_meta_mv4_H0", {
  f <- brm(brms::bf(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ 1 + (1|Study)) + set_rescor(TRUE),
           data = WR_CBMC, prior = make_mv_priors(has_study = TRUE),
           chains = 4, cores = 4, iter = 10000, warmup = 5000,
           control = list(adapt_delta = 0.99),
           save_pars = save_pars(all = TRUE), seed = 20260109, refresh = 0, silent = 2)
  et <- max(rowSums(rstan::get_elapsed_time(f$fit)))
  g <- check_gmcmc(f)
  b <- run_bridge(f, 20260109, "normal", 10)
  cat(sprintf("  samp=%.1fs | G-MCMC pass=%s (rhat=%.4f, bulk=%.0f, tail=%.0f, div=%d) | br_norm=%.1fs pass=%s (rng=%.4f)\n",
              et, g$pass, g$rhat_max, g$ess_bulk_min, g$ess_tail_min, g$n_div, b$sec, b$pass, b$range))
  list(fit = f, gmcmc = g, bridge = b, samp_s = et)
})

fit_meta_h1 <- record("T1-01_meta_mv4_H1", {
  f <- brm(brms::bf(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f + (1|Study)) + set_rescor(TRUE),
           data = WR_CBMC, prior = make_mv_priors("DiversityCBMC.f", 1, has_study = TRUE),
           chains = 4, cores = 4, iter = 10000, warmup = 5000,
           control = list(adapt_delta = 0.99),
           save_pars = save_pars(all = TRUE), seed = 20260110, refresh = 0, silent = 2)
  et <- max(rowSums(rstan::get_elapsed_time(f$fit)))
  g <- check_gmcmc(f)
  b <- run_bridge(f, 20260110, "normal", 10)
  cat(sprintf("  samp=%.1fs | G-MCMC pass=%s (rhat=%.4f, bulk=%.0f, tail=%.0f, div=%d) | br_norm=%.1fs pass=%s (rng=%.4f)\n",
              et, g$pass, g$rhat_max, g$ess_bulk_min, g$ess_tail_min, g$n_div, b$sec, b$pass, b$range))
  list(fit = f, gmcmc = g, bridge = b, samp_s = et)
})

record("T1-02_meta_mv4_prior0524_and_crosschecks", {
  # Note: changing prior changes Stan code so compile is triggered unless prior is passed as data; brm compiles fresh
  f <- brm(brms::bf(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f + (1|Study)) + set_rescor(TRUE),
           data = WR_CBMC, prior = make_mv_priors("DiversityCBMC.f", 0.524, has_study = TRUE),
           chains = 4, cores = 4, iter = 10000, warmup = 5000,
           control = list(adapt_delta = 0.99),
           save_pars = save_pars(all = TRUE), seed = 20260206, refresh = 0, silent = 2)
  et <- max(rowSums(rstan::get_elapsed_time(f$fit)))
  g <- check_gmcmc(f)
  b <- run_bridge(f, 20260206, "normal", 10)
  log_bf10_bridge <- b$med - fit_meta_h0$bridge$med
  bf01_bridge <- exp(-log_bf10_bridge)
  dr <- posterior::as_draws_df(f)
  bcols <- paste0("b_", resps4, "_DiversityCBMC.f")
  B <- as.matrix(dr[, bcols])
  post0 <- mvtnorm::dmvnorm(rep(0, 4), mean = colMeans(B), sigma = cov(B))
  prior0 <- prod(dnorm(rep(0, 4), 0, 0.524))
  bf01_sd <- post0 / prior0
  p_all_pos <- mean(apply(B > 0, 1, all))
  bf10_dir <- exp(log_bf10_bridge) * p_all_pos / (1 / 16)
  et_ci <- quantile(B[, 1], c(0.025, 0.975))
  hd_ci <- ggdist::hdi(B[, 1], .width = 0.95)
  cat(sprintf("  samp=%.1fs | G-MCMC pass=%s (div=%d) | BF01 bridge=%.2f, SD=%.2f, log_gap=%.3f | dir BF10=%.3f | ET=[%.3f,%.3f] HDI=[%.3f,%.3f]\n",
              et, g$pass, g$n_div, bf01_bridge, bf01_sd, abs(log(bf01_bridge) - log(bf01_sd)),
              bf10_dir, et_ci[1], et_ci[2], hd_ci[1], hd_ci[2]))
})

record("T1-03_equivalence_extraction", {
  dr <- posterior::as_draws_df(fit_meta_h1$fit)
  delta <- 0.179
  for (r in resps4) {
    v <- dr[[paste0("b_", r, "_DiversityCBMC.f")]]
    et <- quantile(v, c(0.025, 0.975))
    fl <- c(max(et[1], -delta), max(et[2], -delta))
    hd <- ggdist::hdi(v, .width = 0.95)
    cat(sprintf("  C2 %s: mean=%.3f, ET=[%.3f,%.3f], floored=[%.3f,%.3f], HDI=[%.3f,%.3f]\n",
                r, mean(v), et[1], et[2], fl[1], fl[2], hd[1], hd[2]))
  }
})

# 3. T1-04 Single-indicator mixture (pooled C5 + Study 4 SC3 + timing diagnostic)
fit_mod_h0 <- record("T1-04_mod_H0_pooled", {
  f <- brm(brms::bf(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f + ZLEI + (1|Study)) + set_rescor(TRUE),
           data = WR_lei, prior = make_mv_priors(c("DiversityCBMC.f", "ZLEI"), c(1, 1), has_study = TRUE),
           chains = 4, cores = 4, iter = 10000, warmup = 5000,
           control = list(adapt_delta = 0.99),
           save_pars = save_pars(all = TRUE), seed = 20260119, refresh = 0, silent = 2)
  et <- max(rowSums(rstan::get_elapsed_time(f$fit)))
  g <- check_gmcmc(f)
  b <- run_bridge(f, 20260119, "normal", 10)
  cat(sprintf("  samp=%.1fs | G-MCMC pass=%s (div=%d) | br_norm=%.1fs pass=%s (rng=%.4f)\n",
              et, g$pass, g$n_div, b$sec, b$pass, b$range))
  list(fit = f, gmcmc = g, bridge = b, samp_s = et)
})

record("T1-04_mod_single_indicator_j1_pooled", {
  f_form <- brms::bf(ZBECUT ~ DiversityCBMC.f * ZLEI + (1|Study)) +
            brms::bf(ZBelong_r ~ DiversityCBMC.f + ZLEI + (1|Study)) +
            brms::bf(ZNegEmot ~ DiversityCBMC.f + ZLEI + (1|Study)) +
            brms::bf(ZGPE_r ~ DiversityCBMC.f + ZLEI + (1|Study)) +
            set_rescor(TRUE)
  pr <- make_mv_priors(c("DiversityCBMC.f", "ZLEI"), c(1, 1), has_study = TRUE) +
        set_prior("normal(0, 1)", class = "b", coef = "DiversityCBMC.f:ZLEI", resp = "ZBECUT")
  f <- brm(f_form, data = WR_lei, prior = pr,
           chains = 4, cores = 4, iter = 10000, warmup = 5000,
           control = list(adapt_delta = 0.99),
           save_pars = save_pars(all = TRUE), seed = 20260401, refresh = 0, silent = 2)
  et <- max(rowSums(rstan::get_elapsed_time(f$fit)))
  g <- check_gmcmc(f)
  b <- run_bridge(f, 20260401, "normal", 10)
  bf10_j1 <- exp(b$med - fit_mod_h0$bridge$med)
  cat(sprintf("  samp=%.1fs | G-MCMC pass=%s (rhat=%.4f, bulk=%.0f, tail=%.0f, div=%d) | br_norm=%.1fs pass=%s (rng=%.4f) | BF10_j1=%.3f\n",
              et, g$pass, g$rhat_max, g$ess_bulk_min, g$ess_tail_min, g$n_div, b$sec, b$pass, b$range, bf10_j1))
})

record("T1-04_SC3_s4_status_j1", {
  f0 <- brm(brms::bf(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ Diversity.f + StatusThreat.f) + set_rescor(TRUE),
            data = s4_r8, prior = make_mv_priors(c("Diversity.f", "StatusThreat.f"), c(1, 1)),
            chains = 4, cores = 4, iter = 10000, warmup = 5000,
            save_pars = save_pars(all = TRUE), seed = 20260421, refresh = 0, silent = 2)
  f1_form <- brms::bf(ZBECUT ~ Diversity.f * StatusThreat.f) +
             brms::bf(ZBelong_r ~ Diversity.f + StatusThreat.f) +
             brms::bf(ZNegEmot ~ Diversity.f + StatusThreat.f) +
             brms::bf(ZGPE_r ~ Diversity.f + StatusThreat.f) + set_rescor(TRUE)
  pr1 <- make_mv_priors(c("Diversity.f", "StatusThreat.f"), c(1, 1)) +
         set_prior("normal(0, 1)", class = "b", coef = "Diversity.f:StatusThreat.f", resp = "ZBECUT")
  f1 <- brm(f1_form, data = s4_r8, prior = pr1,
            chains = 4, cores = 4, iter = 10000, warmup = 5000,
            save_pars = save_pars(all = TRUE), seed = 20260417, refresh = 0, silent = 2)
  g0 <- check_gmcmc(f0); g1 <- check_gmcmc(f1)
  b0 <- run_bridge(f0, 20260421, "normal", 10); b1 <- run_bridge(f1, 20260417, "normal", 10)
  cat(sprintf("  SC3 H0 pass=%s/%s | H1_j1 pass=%s/%s | BF10=%.3f\n",
              g0$pass, b0$pass, g1$pass, b1$pass, exp(b1$med - b0$med)))
})

record("T1-04_timing_diagnostic_S7", {
  s7_cbmc <- subset(syn_s7, Diversity %in% c(1, 2))
  s7_cbmc$arm <- ifelse(s7_cbmc$Diversity == 2, 0.5, -0.5)
  s7_after <- subset(s7_cbmc, Counterbalance == 2)
  tt1 <- t.test(ZLEI ~ arm, data = s7_after)
  tt2 <- t.test(ZLEI ~ Counterbalance, data = syn_s7)
  cat(sprintf("  S7 Counterbalance==2 MC-CB diff=%.3f [%.3f,%.3f] | CB1 vs CB2 diff=%.3f [%.3f,%.3f]\n",
              diff(tt1$estimate), tt1$conf.int[1], tt1$conf.int[2],
              diff(tt2$estimate), tt2$conf.int[1], tt2$conf.int[2]))
})

# 4. T1-05 Random policy slope 4-DV H0 and H1 (CRITICAL EXECUTABILITY CHECK!)
record("T1-05_meta_mv4_random_slope_H0_and_H1", {
  gp0 <- get_prior(brms::bf(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ 1 + (1 + DiversityCBMC.f | Study)) + set_rescor(TRUE),
                   data = WR_CBMC)
  cat("  get_prior for mv4 H0 random slope (sd & cor rows):\n")
  print(gp0[gp0$class %in% c("sd", "cor") & gp0$resp != "", c("prior", "class", "coef", "group", "resp")])

  # IMPORTANT: Check if set_prior("lkj(2)", class = "cor", group = "Study") works for multivariate random slopes!
  pr0 <- make_mv_priors(has_study = TRUE, rs_slope_sd = 0.5, cor_prior = "lkj(2)")
  pr1 <- make_mv_priors("DiversityCBMC.f", 1, has_study = TRUE, rs_slope_sd = 0.5, cor_prior = "lkj(2)")

  f0 <- brm(brms::bf(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ 1 + (1 + DiversityCBMC.f | Study)) + set_rescor(TRUE),
            data = WR_CBMC, prior = pr0,
            chains = 4, cores = 4, iter = 10000, warmup = 5000,
            control = list(adapt_delta = 0.99),
            save_pars = save_pars(all = TRUE), seed = 20260501, refresh = 0, silent = 2)
  f1 <- brm(brms::bf(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f + (1 + DiversityCBMC.f | Study)) + set_rescor(TRUE),
            data = WR_CBMC, prior = pr1,
            chains = 4, cores = 4, iter = 10000, warmup = 5000,
            control = list(adapt_delta = 0.99),
            save_pars = save_pars(all = TRUE), seed = 20260502, refresh = 0, silent = 2)
  et0 <- max(rowSums(rstan::get_elapsed_time(f0$fit)))
  et1 <- max(rowSums(rstan::get_elapsed_time(f1$fit)))
  g0 <- check_gmcmc(f0); g1 <- check_gmcmc(f1)
  b0 <- run_bridge(f0, 20260501, "normal", 10); b1 <- run_bridge(f1, 20260502, "normal", 10)
  cat(sprintf("  RS mv4 H0: samp=%.1fs | G-MCMC pass=%s (rhat=%.4f, bulk=%.0f, tail=%.0f, div=%d) | br=%.1fs pass=%s (rng=%.4f)\n",
              et0, g0$pass, g0$rhat_max, g0$ess_bulk_min, g0$ess_tail_min, g0$n_div, b0$sec, b0$pass, b0$range))
  cat(sprintf("  RS mv4 H1: samp=%.1fs | G-MCMC pass=%s (rhat=%.4f, bulk=%.0f, tail=%.0f, div=%d) | br=%.1fs pass=%s (rng=%.4f)\n",
              et1, g1$pass, g1$rhat_max, g1$ess_bulk_min, g1$ess_tail_min, g1$n_div, b1$sec, b1$pass, b1$range))
})

# 5. T1-07 S6 documented sample 4-DV (reuse compiled fit_s4_h0/h1 via update() to also measure update speed!)
record("T1-07_Study6_doc_4DV_via_update", {
  s6_doc <- subset(syn_s6, Race == 8 & Master_Outlier == 0 & Diversity %in% c(2, 4))
  s6_doc$Diversity.f <- ifelse(s6_doc$Diversity == 2, -0.5, 0.5)
  f0 <- update(fit_s4_h0$fit, newdata = s6_doc, recompile = FALSE, seed = 20260705, cores = 4, refresh = 0, silent = 2)
  f1 <- update(fit_s4_h1$fit, newdata = s6_doc, recompile = FALSE, seed = 20260706, cores = 4, refresh = 0, silent = 2)
  cat(sprintf("  T1-07 S6 update (no recompile) G-MCMC pass=%s/%s | samp=%.1fs / %.1fs\n",
              check_gmcmc(f0)$pass, check_gmcmc(f1)$pass,
              max(rowSums(rstan::get_elapsed_time(f0$fit))),
              max(rowSums(rstan::get_elapsed_time(f1$fit)))))
})

# 6. T1-08 Study 6p 3-DV AIM coding
record("T1-08_Study6p_3DV_AIM", {
  s6p_aim <- subset(syn_s6p, Diversity %in% c(2, 3))
  s6p_aim$Diversity.f <- ifelse(s6p_aim$Diversity == 2, -0.5, 0.5)
  resps3 <- c("ZBECUT", "ZBelongr", "ZNegEmot")
  pr3_h0 <- combine_priors(c(
    lapply(resps3, function(r) set_prior("normal(0, 1)", class = "Intercept", resp = r)),
    lapply(resps3, function(r) set_prior("student_t(3, 0, 10)", class = "sigma", resp = r)),
    list(set_prior("lkj(1)", class = "rescor"))
  ))
  pr3_h1 <- pr3_h0 + combine_priors(lapply(resps3, function(r)
    set_prior("normal(0, 1)", class = "b", coef = "Diversity.f", resp = r)))
  f0 <- brm(brms::bf(mvbind(ZBECUT, ZBelong_r, ZNegEmot) ~ 1) + set_rescor(TRUE),
            data = s6p_aim, prior = pr3_h0,
            chains = 4, cores = 4, iter = 10000, warmup = 5000,
            save_pars = save_pars(all = TRUE), seed = 522120274, refresh = 0, silent = 2)
  f1 <- brm(brms::bf(mvbind(ZBECUT, ZBelong_r, ZNegEmot) ~ Diversity.f) + set_rescor(TRUE),
            data = s6p_aim, prior = pr3_h1,
            chains = 4, cores = 4, iter = 10000, warmup = 5000,
            save_pars = save_pars(all = TRUE), seed = 20260803, refresh = 0, silent = 2)
  b0 <- run_bridge(f0, 522120274, "normal", 10); b1 <- run_bridge(f1, 20260803, "normal", 10)
  cat(sprintf("  T1-08 6p 3-DV G-MCMC pass=%s/%s | br pass=%s/%s\n",
              check_gmcmc(f0)$pass, check_gmcmc(f1)$pass, b0$pass, b1$pass))
})

cat("\n=== MV TIMING SUMMARY (seconds) ===\n")
for (nm in names(timings)) {
  cat(sprintf("  %-42s : %7.2f s\n", nm, timings[[nm]]))
}
writeLines(jsonlite::toJSON(timings, auto_unbox = TRUE, pretty = TRUE),
           file.path(out_dir, "timings_mv.json"))
