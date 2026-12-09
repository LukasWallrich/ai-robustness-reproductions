#!/usr/bin/env Rscript
# Full-N timing calibration benchmark for Ballinger & Crocker (2020) Step 2C
# Measures exact wall time on this host (4 cores) for one representative fit of each
# major model class at full dataset N, plus F1 (adapt_delta=0.999) and F-BRIDGE (warp3)
# scaling, to project the full locked grid accurately.

suppressPackageStartupMessages({
  library(brms)
  library(rstan)
  library(bridgesampling)
  library(posterior)
})

options(mc.cores = 4)
rstan_options(auto_write = TRUE)
set.seed(20269999)

make_full_s4 <- function(n = 393) {
  x <- rep(c(-0.5, 0.5), length.out = n)
  data.frame(
    Diversity.f = x,
    StatusThreat.f = rep(c(-0.5, -0.5, 0.5, 0.5), length.out = n),
    ZBECUT = as.numeric(scale(0.18 * x + rnorm(n))),
    ZBelong_r = as.numeric(scale(0.21 * x + rnorm(n))),
    ZNegEmot = as.numeric(scale(0.09 * x + rnorm(n))),
    ZGPE_r = as.numeric(scale(0.06 * x + rnorm(n))),
    ZWhites_Included = as.numeric(scale(-0.06 * x + rnorm(n)))
  )
}

make_full_pooled <- function() {
  ns <- c("2" = 199, "3" = 258, "4" = 393, "5" = 183, "6" = 159, "6p" = 63, "7" = 162)
  dfs <- lapply(names(ns), function(st) {
    n <- ns[[st]]
    x <- rep(c(-0.5, 0.5), length.out = n)
    u <- rnorm(1, 0, 0.12)
    data.frame(
      Study = st,
      DiversityCBMC.f = x,
      ZConservatism = as.numeric(scale(rnorm(n))),
      ZBECUT = as.numeric(scale((0.18 + u) * x + rnorm(n))),
      ZBelong_r = as.numeric(scale((0.21 + u) * x + rnorm(n))),
      ZNegEmot = as.numeric(scale(0.09 * x + rnorm(n))),
      ZGPE_r = if (st == "6p") rep(NA_real_, n) else as.numeric(scale(0.06 * x + rnorm(n))),
      ZWhites_Included = if (st %in% c("4", "5", "6", "6p", "7")) as.numeric(scale((-0.06 + u) * x + rnorm(n))) else NA_real_,
      stringsAsFactors = FALSE
    )
  })
  do.call(rbind, dfs)
}

df_s4 <- make_full_s4(393)
df_pool <- make_full_pooled()
df_pool_incl <- subset(df_pool, Study %in% c("4", "5", "6", "6p", "7"))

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

bench <- list()
time_model <- function(name, fit_expr, seed_val, iter_used, do_bridge = TRUE) {
  t0 <- proc.time()[["elapsed"]]
  f <- fit_expr()
  t1 <- proc.time()[["elapsed"]]
  et <- rstan::get_elapsed_time(f$fit)
  samp_s <- max(rowSums(et))
  compile_est <- max(0, (t1 - t0) - samp_s)
  br_norm_s <- NA_real_; br_warp3_s <- NA_real_; rng_n <- NA_real_; rng_w <- NA_real_
  if (do_bridge) {
    set.seed(seed_val)
    bs <- bridgesampling::bridge_sampler(f, method = "normal", repetitions = 10, silent = TRUE)
    t2 <- proc.time()[["elapsed"]]
    set.seed(seed_val)
    bw <- bridgesampling::bridge_sampler(f, method = "warp3", repetitions = 10, silent = TRUE)
    t3 <- proc.time()[["elapsed"]]
    br_norm_s <- t2 - t1
    br_warp3_s <- t3 - t2
    rng_n <- diff(range(bs$logml))
    rng_w <- diff(range(bw$logml))
  }
  scale10k <- 10000 / iter_used
  res <- list(
    iter_used = iter_used,
    total_fit_s = t1 - t0,
    compile_s = compile_est,
    sample_s = samp_s,
    sample_10k_proj_s = samp_s * scale10k,
    bridge_norm10_s = br_norm_s,
    bridge_norm10_10k_proj_s = br_norm_s * scale10k,
    bridge_warp3_10_s = br_warp3_s,
    bridge_warp3_10_10k_proj_s = br_warp3_s * scale10k,
    bridge_norm_rng = rng_n,
    bridge_warp3_rng = rng_w
  )
  bench[[name]] <<- res
  cat(sprintf("%-28s (iter=%5d) | comp=%5.1fs samp=%6.1fs (->10k:%6.1fs) | brN=%5.1fs (->10k:%5.1fs) | brW=%5.1fs (->10k:%5.1fs)\n",
              name, iter_used, compile_est, samp_s, res$sample_10k_proj_s,
              ifelse(is.na(br_norm_s), 0, br_norm_s), ifelse(is.na(br_norm_s), 0, res$bridge_norm10_10k_proj_s),
              ifelse(is.na(br_warp3_s), 0, br_warp3_s), ifelse(is.na(br_warp3_s), 0, res$bridge_warp3_10_10k_proj_s)))
  f
}

# 1. Single-study 1-DV (n = 393, full 10k)
time_model("single_1dv_n393", function() {
  pr <- c(set_prior("normal(0, 1)", class = "Intercept"),
          set_prior("normal(0, 1)", class = "b", coef = "Diversity.f"),
          set_prior("student_t(3, 0, 10)", class = "sigma"))
  brm(ZWhites_Included ~ Diversity.f, data = df_s4, prior = pr,
      chains = 4, cores = 4, iter = 10000, warmup = 5000,
      save_pars = save_pars(all = TRUE), seed = 9901, refresh = 0, silent = 2)
}, 9901, 10000)

# 2. Single-study 4-DV (n = 393, full 10k)
f_s4_mv <- time_model("single_4dv_n393", function() {
  brm(brms::bf(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ Diversity.f) + set_rescor(TRUE),
      data = df_s4, prior = make_mv_priors("Diversity.f", 1),
      chains = 4, cores = 4, iter = 10000, warmup = 5000,
      save_pars = save_pars(all = TRUE), seed = 9902, refresh = 0, silent = 2)
}, 9902, 10000)

# 2b. Single-study 4-DV F1 (adapt_delta=0.999, max_treedepth=15, iter=20000, via update)
time_model("single_4dv_n393_F1", function() {
  update(f_s4_mv, iter = 20000, warmup = 10000,
         control = list(adapt_delta = 0.999, max_treedepth = 15),
         recompile = FALSE, chains = 4, cores = 4, seed = 9902, refresh = 0, silent = 2)
}, 9902, 20000, do_bridge = TRUE)

# 3. Pooled 1-DV random intercept (n ~ 960, adapt_delta = 0.99, full 10k)
f_p1 <- time_model("pooled_1dv_ri_n960", function() {
  pr <- c(set_prior("normal(0, 1)", class = "Intercept"),
          set_prior("normal(0, 1)", class = "b", coef = "DiversityCBMC.f"),
          set_prior("student_t(3, 0, 10)", class = "sigma"),
          set_prior("student_t(3, 0, 10)", class = "sd", group = "Study"))
  brm(ZWhites_Included ~ DiversityCBMC.f + (1|Study), data = df_pool_incl, prior = pr,
      chains = 4, cores = 4, iter = 10000, warmup = 5000,
      control = list(adapt_delta = 0.99),
      save_pars = save_pars(all = TRUE), seed = 9903, refresh = 0, silent = 2)
}, 9903, 10000)

# 3b. Pooled 1-DV at iter = 2000 (verify linearity of scaling)
time_model("pooled_1dv_ri_n960_2k", function() {
  update(f_p1, iter = 2000, warmup = 1000, recompile = FALSE,
         chains = 4, cores = 4, seed = 9903, refresh = 0, silent = 2)
}, 9903, 2000)

# 4. Pooled 4-DV random intercept (N = 1354 complete, adapt_delta = 0.99, iter = 2000 -> scale x5)
f_p4 <- time_model("pooled_4dv_ri_n1354_2k", function() {
  brm(brms::bf(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f + (1|Study)) + set_rescor(TRUE),
      data = df_pool, prior = make_mv_priors("DiversityCBMC.f", 1, has_study = TRUE),
      chains = 4, cores = 4, iter = 2000, warmup = 1000,
      control = list(adapt_delta = 0.99),
      save_pars = save_pars(all = TRUE), seed = 9904, refresh = 0, silent = 2)
}, 9904, 2000)

# 4b. Pooled 4-DV random intercept F1 (adapt_delta=0.999, max_treedepth=15, iter=2000 -> scale x10 for 20k)
time_model("pooled_4dv_ri_n1354_F1_2k", function() {
  update(f_p4, iter = 2000, warmup = 1000,
         control = list(adapt_delta = 0.999, max_treedepth = 15),
         recompile = FALSE, chains = 4, cores = 4, seed = 9904, refresh = 0, silent = 2)
}, 9904, 2000, do_bridge = FALSE)

# 5. Pooled 4-DV moderation (N = 1354 complete, adapt_delta = 0.99, iter = 2000 -> scale x5)
time_model("pooled_4dv_mod_n1354_2k", function() {
  brm(brms::bf(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f * ZConservatism + (1|Study)) + set_rescor(TRUE),
      data = df_pool, prior = make_mv_priors(c("DiversityCBMC.f", "ZConservatism", "DiversityCBMC.f:ZConservatism"), c(1, 1, 1), has_study = TRUE),
      chains = 4, cores = 4, iter = 2000, warmup = 1000,
      control = list(adapt_delta = 0.99),
      save_pars = save_pars(all = TRUE), seed = 9905, refresh = 0, silent = 2)
}, 9905, 2000)

# 6. Pooled 4-DV random slope (N = 1354 complete, adapt_delta = 0.99, iter = 2000 -> scale x5)
time_model("pooled_4dv_rs_n1354_2k", function() {
  brm(brms::bf(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f + (1 + DiversityCBMC.f | Study)) + set_rescor(TRUE),
      data = df_pool, prior = make_mv_priors("DiversityCBMC.f", 1, has_study = TRUE, rs_slope_sd = 0.5, cor_prior = "lkj(2)"),
      chains = 4, cores = 4, iter = 2000, warmup = 1000,
      control = list(adapt_delta = 0.99),
      save_pars = save_pars(all = TRUE), seed = 9906, refresh = 0, silent = 2)
}, 9906, 2000)

writeLines(jsonlite::toJSON(bench, auto_unbox = TRUE, pretty = TRUE),
           "review/step2_synthetic/timings_full_n.json")
cat("\nDONE benchmark_full_n.R\n")
