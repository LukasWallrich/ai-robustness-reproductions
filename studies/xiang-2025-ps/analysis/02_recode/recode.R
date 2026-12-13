#!/usr/bin/env Rscript
# Independent Methods-based recode for Xiang, Dorst, & Gershman (2025)
# "On the Robustness and Provenance of the Gambler's Fallacy", Psychological Science 36(6), 451-464.
#
# Run from the study root via: bash analysis/02_recode/run.sh

suppressPackageStartupMessages({
  library(nortest)
  library(BayesFactor)
  library(posterior)
  library(jsonlite)
  library(yaml)
})

# ==============================================================================
# Configuration & fixed seeds
# ==============================================================================
MASTER_SEED <- 20250605L
MCMC_CHAINS <- 4L
MCMC_ITER   <- 27000L
MCMC_BURNIN <- 2000L   # 25,000 post-warmup draws per chain = 100,000 total
TIE_MC_REPS <- 100L    # Monte Carlo replications to quantify tie-breaking MCSE
TIE_MC_ITER <- 5000L   # Posterior draws per tie-breaking MC replication
TIE_MC_BURN <- 500L

checkpoint_path <- "analysis/02_recode/checkpoint_results.rds"
output_path     <- "results/repro_recode.json"
dir.create(dirname(checkpoint_path), recursive = TRUE, showWarnings = FALSE)
dir.create(dirname(output_path), recursive = TRUE, showWarnings = FALSE)

warnings_log <- character(0)

# ==============================================================================
# Helper functions
# ==============================================================================

# One-sample Wilcoxon signed-rank test matching base R stats::wilcox.test
# (two-sided, normal approximation with tie correction & continuity correction,
# dropping zeros), returning Z, p, and Rosenthal's r = |Z| / sqrt(N).
wilcox_one_sample <- function(x, mu) {
  n_total <- length(x)
  d <- x - mu
  d_nz <- d[d != 0]
  n_nz <- length(d_nz)
  r <- rank(abs(d_nz))
  v_stat <- sum(r[d_nz > 0])
  nties <- table(r)
  z_num <- v_stat - n_nz * (n_nz + 1) / 4
  sigma <- sqrt(n_nz * (n_nz + 1) * (2 * n_nz + 1) / 24 - sum(nties^3 - nties) / 48)
  cc <- if (z_num == 0) 0 else sign(z_num) * 0.5
  z_stat <- (z_num - cc) / sigma
  p_val <- 2 * pnorm(-abs(z_stat))

  # Cross-check against stats::wilcox.test
  wt <- suppressWarnings(stats::wilcox.test(x, mu = mu, alternative = "two.sided",
                                            exact = FALSE, correct = TRUE))
  if (abs(p_val - wt$p.value) > 1e-12) {
    stop(sprintf("One-sample Wilcoxon p mismatch: manual=%.15g vs wilcox.test=%.15g",
                 p_val, wt$p.value))
  }

  list(
    z = as.numeric(z_stat),
    p = as.numeric(p_val),
    r = as.numeric(abs(z_stat) / sqrt(n_total)),
    v = as.numeric(v_stat),
    n_total = n_total,
    n_nonzero = n_nz
  )
}

# Two-sample Wilcoxon rank-sum test matching base R stats::wilcox.test
# (x vs y: negative Z means x < y), returning Z, p, and r = |Z| / sqrt(n_x + n_y).
wilcox_two_sample <- function(x, y) {
  n_x <- length(x)
  n_y <- length(y)
  n_total <- n_x + n_y
  r <- rank(c(x, y))
  w_stat <- sum(r[seq_len(n_x)]) - n_x * (n_x + 1) / 2
  nties <- table(r)
  z_num <- w_stat - n_x * n_y / 2
  sigma <- sqrt((n_x * n_y / 12) * ((n_total + 1) - sum(nties^3 - nties) / (n_total * (n_total - 1))))
  cc <- if (z_num == 0) 0 else sign(z_num) * 0.5
  z_stat <- (z_num - cc) / sigma
  p_val <- 2 * pnorm(-abs(z_stat))

  # Cross-check against stats::wilcox.test
  wt <- suppressWarnings(stats::wilcox.test(x, y, alternative = "two.sided",
                                            exact = FALSE, correct = TRUE))
  if (abs(p_val - wt$p.value) > 1e-12) {
    stop(sprintf("Two-sample Wilcoxon p mismatch: manual=%.15g vs wilcox.test=%.15g",
                 p_val, wt$p.value))
  }

  list(
    z = as.numeric(z_stat),
    p = as.numeric(p_val),
    r = as.numeric(abs(z_stat) / sqrt(n_total)),
    w = as.numeric(w_stat),
    n_x = n_x,
    n_y = n_y
  )
}

# Multi-chain BayesFactor posterior sampling for standardized effect size delta
sample_bf_delta <- function(bf_obj, seed_base,
                            n_chains = MCMC_CHAINS,
                            n_iter = MCMC_ITER,
                            burnin = MCMC_BURNIN) {
  n_keep <- n_iter - burnin
  draws_mat <- matrix(NA_real_, nrow = n_keep, ncol = n_chains)
  for (ch in seq_len(n_chains)) {
    set.seed(seed_base + ch)
    post <- BayesFactor::posterior(bf_obj, iterations = n_iter, progress = FALSE)
    draws_mat[, ch] <- as.numeric(post[(burnin + 1L):n_iter, "delta"])
  }

  rhat_val     <- as.numeric(posterior::rhat(draws_mat))
  ess_bulk_val <- as.numeric(posterior::ess_bulk(draws_mat))
  ess_tail_val <- as.numeric(posterior::ess_tail(draws_mat))
  converged    <- is.finite(rhat_val) && (rhat_val < 1.01) &&
                  is.finite(ess_bulk_val) && (ess_bulk_val >= 400) &&
                  is.finite(ess_tail_val) && (ess_tail_val >= 400)

  med_val   <- as.numeric(stats::median(draws_mat))
  q_vals    <- as.numeric(stats::quantile(draws_mat, probs = c(0.025, 0.975), names = FALSE))
  mcse_med  <- as.numeric(posterior::mcse_median(draws_mat))
  mcse_lo   <- as.numeric(posterior::mcse_quantile(draws_mat, probs = 0.025))
  mcse_hi   <- as.numeric(posterior::mcse_quantile(draws_mat, probs = 0.975))

  list(
    delta = med_val,
    delta_lo = q_vals[1],
    delta_hi = q_vals[2],
    mcse_delta = mcse_med,
    mcse_delta_lo = mcse_lo,
    mcse_delta_hi = mcse_hi,
    diagnostics = list(
      converged = converged,
      rhat = rhat_val,
      ess_bulk = ess_bulk_val,
      ess_tail = ess_tail_val,
      divergences = 0L,
      n_chains = n_chains,
      n_draws = n_keep * n_chains
    )
  )
}

# One-sample Bayesian t-test (centered at mu so Cauchy prior is on (mean - mu)/sd)
bayes_one_sample <- function(x, mu, seed_base) {
  bf_obj <- BayesFactor::ttestBF(x = x - mu, mu = 0, rscale = "medium")
  bf_df  <- BayesFactor::extractBF(bf_obj)
  bf_val <- as.numeric(bf_df$bf[1])
  bf_err <- as.numeric(bf_df$error[1])

  post_res <- sample_bf_delta(bf_obj, seed_base = seed_base)

  list(
    bf10 = bf_val,
    bf10_rel_error = bf_err,
    bf10_mcse = abs(bf_val) * bf_err,
    bf10_converged = is.finite(bf_val) && is.finite(bf_err) && (bf_err < 0.01),
    post = post_res
  )
}

# Thresholding model: trial-level cutoff at ground_truth, ties broken randomly
# by ground_truth / 100 (matching paper p. 458 representativeness model tie rule).
apply_threshold_model <- function(prob_df, seed) {
  set.seed(seed)
  gt <- prob_df$ground_truth
  rep_val <- prob_df$repetition
  pred <- numeric(length(rep_val))
  pred[rep_val > gt] <- 100
  pred[rep_val < gt] <- 0
  eq_idx <- which(rep_val == gt)
  if (length(eq_idx) > 0L) {
    pred[eq_idx] <- stats::rbinom(length(eq_idx), size = 1L, prob = gt[eq_idx] / 100) * 100
  }
  agg <- stats::aggregate(pred ~ subject, data = data.frame(subject = prob_df$subject, pred = pred),
                          FUN = mean)
  agg <- agg[order(agg$subject), ]
  agg$pred
}

# Two-sample Bayesian t-test for observed point predictions vs thresholding model,
# including Monte Carlo uncertainty over the stochastic tie-breaking step.
bayes_threshold_comparison <- function(obs_point_vec, prob_df, seed_primary, seed_mc_base) {
  model_vec <- apply_threshold_model(prob_df, seed = seed_primary)
  bf_obj <- BayesFactor::ttestBF(x = obs_point_vec, y = model_vec, rscale = "medium")
  bf_df  <- BayesFactor::extractBF(bf_obj)
  bf_val <- as.numeric(bf_df$bf[1])
  bf_err <- as.numeric(bf_df$error[1])
  post_res <- sample_bf_delta(bf_obj, seed_base = seed_primary + 100L)

  # Quantify across-seed Monte Carlo variability from stochastic tie-breaking
  mc_bf <- numeric(TIE_MC_REPS)
  mc_delta <- numeric(TIE_MC_REPS)
  mc_lo <- numeric(TIE_MC_REPS)
  mc_hi <- numeric(TIE_MC_REPS)
  for (i in seq_len(TIE_MC_REPS)) {
    m_i <- apply_threshold_model(prob_df, seed = seed_mc_base + i)
    bf_i <- BayesFactor::ttestBF(x = obs_point_vec, y = m_i, rscale = "medium")
    mc_bf[i] <- as.numeric(BayesFactor::extractBF(bf_i)$bf[1])
    set.seed(seed_mc_base + 10000L + i)
    p_i <- BayesFactor::posterior(bf_i, iterations = TIE_MC_ITER, progress = FALSE)
    d_i <- as.numeric(p_i[(TIE_MC_BURN + 1L):TIE_MC_ITER, "delta"])
    mc_delta[i] <- stats::median(d_i)
    qs <- stats::quantile(d_i, probs = c(0.025, 0.975), names = FALSE)
    mc_lo[i] <- qs[1]
    mc_hi[i] <- qs[2]
  }

  tie_sd_bf    <- stats::sd(mc_bf)
  tie_sd_delta <- stats::sd(mc_delta)
  tie_sd_lo    <- stats::sd(mc_lo)
  tie_sd_hi    <- stats::sd(mc_hi)

  bf_quad_err  <- abs(bf_val) * bf_err
  bf_mcse_tot  <- sqrt(bf_quad_err^2 + tie_sd_bf^2)

  list(
    bf10 = bf_val,
    bf10_mcse = bf_mcse_tot,
    bf10_diagnostics = list(
      converged = is.finite(bf_val) && is.finite(bf_err) && (bf_err < 0.01),
      rel_error = bf_err,
      tie_mc_sd = tie_sd_bf,
      tie_mc_reps = TIE_MC_REPS
    ),
    delta = post_res$delta,
    delta_lo = post_res$delta_lo,
    delta_hi = post_res$delta_hi,
    mcse_delta = sqrt(post_res$mcse_delta^2 + tie_sd_delta^2),
    mcse_delta_lo = sqrt(post_res$mcse_delta_lo^2 + tie_sd_lo^2),
    mcse_delta_hi = sqrt(post_res$mcse_delta_hi^2 + tie_sd_hi^2),
    diagnostics = c(
      post_res$diagnostics,
      list(
        mcse_mcmc_delta = post_res$mcse_delta,
        mcse_tie_delta = tie_sd_delta,
        mcse_tie_delta_lo = tie_sd_lo,
        mcse_tie_delta_hi = tie_sd_hi,
        tie_mc_reps = TIE_MC_REPS
      )
    )
  )
}

make_closed <- function(val) {
  list(value = as.numeric(val), method = "closed_form")
}

make_bf <- function(val, mcse, diag) {
  list(value = as.numeric(val), method = "bayes_factor",
       mcse = as.numeric(mcse), diagnostics = diag)
}

make_mcmc <- function(val, mcse, diag) {
  list(value = as.numeric(val), method = "mcmc",
       mcse = as.numeric(mcse), diagnostics = diag)
}

# ==============================================================================
# 1. Load data & compute participant-level P(repeat)
# ==============================================================================
iid <- utils::read.csv("data/raw/IID_dat.csv", stringsAsFactors = FALSE)
rh  <- utils::read.csv("data/raw/RH_replication_dat.csv", stringsAsFactors = FALSE)

stopifnot(
  nrow(iid) == 10800L,
  nrow(rh) == 2700L,
  all(!is.na(iid$repetition)),
  all(!is.na(rh$repetition))
)

agg_cell <- function(df, exp_label, gt_val) {
  sub <- df[df$experiment == exp_label & df$ground_truth == gt_val, ]
  res <- stats::aggregate(repetition ~ subject, data = sub, FUN = mean)
  res <- res[order(res$subject), ]
  res$repetition
}

p_e1a   <- agg_cell(iid, "Exp1a", 50)
p_e1b   <- agg_cell(iid, "Exp1b", 50)
p_e2a60 <- agg_cell(iid, "Exp2a", 60)
p_e2a40 <- agg_cell(iid, "Exp2a", 40)
p_e2b60 <- agg_cell(iid, "Exp2b", 60)
p_e2b40 <- agg_cell(iid, "Exp2b", 40)
p_e3    <- agg_cell(rh,  "Exp3",  50)

n_e1a <- length(unique(iid$subject[iid$experiment == "Exp1a"]))
n_e1b <- length(unique(iid$subject[iid$experiment == "Exp1b"]))
n_e2a <- length(unique(iid$subject[iid$experiment == "Exp2a"]))
n_e2b <- length(unique(iid$subject[iid$experiment == "Exp2b"]))
n_e3  <- length(unique(rh$subject[rh$experiment == "Exp3"]))

stopifnot(n_e1a == 150L, n_e1b == 150L, n_e2a == 150L, n_e2b == 150L, n_e3 == 150L)
stopifnot(length(p_e2a60) == 150L, length(p_e2a40) == 150L,
          length(p_e2b60) == 150L, length(p_e2b40) == 150L)

row_flow <- list(
  list(stage = "load_iid_raw", dataset = "data/raw/IID_dat.csv",
       rows = nrow(iid), participants = n_e1a + n_e1b + n_e2a + n_e2b, excluded = 0L),
  list(stage = "load_rh_raw", dataset = "data/raw/RH_replication_dat.csv",
       rows = nrow(rh), participants = n_e3, excluded = 0L),
  list(stage = "participant_agg_e1a", experiment = "Exp1a", ground_truth = 50L,
       trials = sum(iid$experiment == "Exp1a"), participants = length(p_e1a)),
  list(stage = "participant_agg_e1b", experiment = "Exp1b", ground_truth = 50L,
       trials = sum(iid$experiment == "Exp1b"), participants = length(p_e1b)),
  list(stage = "participant_agg_e2a_60", experiment = "Exp2a", ground_truth = 60L,
       trials = sum(iid$experiment == "Exp2a" & iid$ground_truth == 60L), participants = length(p_e2a60)),
  list(stage = "participant_agg_e2a_40", experiment = "Exp2a", ground_truth = 40L,
       trials = sum(iid$experiment == "Exp2a" & iid$ground_truth == 40L), participants = length(p_e2a40)),
  list(stage = "participant_agg_e2b_60", experiment = "Exp2b", ground_truth = 60L,
       trials = sum(iid$experiment == "Exp2b" & iid$ground_truth == 60L), participants = length(p_e2b60)),
  list(stage = "participant_agg_e2b_40", experiment = "Exp2b", ground_truth = 40L,
       trials = sum(iid$experiment == "Exp2b" & iid$ground_truth == 40L), participants = length(p_e2b40)),
  list(stage = "participant_agg_e3", experiment = "Exp3", ground_truth = 50L,
       trials = nrow(rh), participants = length(p_e3))
)

values <- list()

# ==============================================================================
# 2. Sample sizes & descriptive summaries
# ==============================================================================
values$n_total_abstract   <- make_closed(n_e1a + n_e1b + n_e2a + n_e2b + n_e3)
values$n_e1_intro         <- make_closed(n_e1a + n_e1b)
values$n_e2_intro         <- make_closed(n_e2a + n_e2b)
values$n_per_exp_intro_p3 <- make_closed(n_e1a)
values$n_e1_method        <- make_closed(n_e1a)
values$n_e1_results       <- make_closed(n_e1a)
values$n_e2_method        <- make_closed(n_e2a)
values$n_e3_method        <- make_closed(n_e3)

values$e2a60_mean    <- make_closed(mean(p_e2a60))
values$e2a60_median  <- make_closed(stats::median(p_e2a60))
values$e2a40_mean    <- make_closed(mean(p_e2a40))
values$e2a40_median  <- make_closed(stats::median(p_e2a40))
values$e3_pct_below40 <- make_closed(100 * mean(p_e3 < 40))

# ==============================================================================
# 3. Deterministic normality (Lilliefors) & Wilcoxon tests
# ==============================================================================
one_sample_specs <- list(
  list(prefix = "e1a",   x = p_e1a,   mu = 50, seed = MASTER_SEED + 1000L),
  list(prefix = "e2a60", x = p_e2a60, mu = 60, seed = MASTER_SEED + 2000L),
  list(prefix = "e2a40", x = p_e2a40, mu = 40, seed = MASTER_SEED + 3000L),
  list(prefix = "e1b",   x = p_e1b,   mu = 50, seed = MASTER_SEED + 4000L),
  list(prefix = "e2b60", x = p_e2b60, mu = 60, seed = MASTER_SEED + 5000L),
  list(prefix = "e2b40", x = p_e2b40, mu = 40, seed = MASTER_SEED + 6000L),
  list(prefix = "e3",    x = p_e3,    mu = 50, seed = MASTER_SEED + 7000L)
)

for (sp in one_sample_specs) {
  lt <- nortest::lillie.test(sp$x)
  ws <- wilcox_one_sample(sp$x, mu = sp$mu)

  values[[paste0(sp$prefix, "_lillie_d")]] <- make_closed(lt$statistic)
  values[[paste0(sp$prefix, "_lillie_p")]] <- make_closed(lt$p.value)
  values[[paste0(sp$prefix, "_wsr_z")]]    <- make_closed(ws$z)
  values[[paste0(sp$prefix, "_wsr_p")]]    <- make_closed(ws$p)
  values[[paste0(sp$prefix, "_wsr_r")]]    <- make_closed(ws$r)
}

ws_e3vs1a <- wilcox_two_sample(p_e3, p_e1a)
values$e3vs1a_wsr_z <- make_closed(ws_e3vs1a$z)
values$e3vs1a_wsr_p <- make_closed(ws_e3vs1a$p)
values$e3vs1a_wsr_r <- make_closed(ws_e3vs1a$r)

saveRDS(list(stage = "after_deterministic", values = values), checkpoint_path)
cat("Checkpoint saved: deterministic tests complete.\n")

# ==============================================================================
# 4. One-sample Bayesian t-tests
# ==============================================================================
for (sp in one_sample_specs) {
  bt <- bayes_one_sample(sp$x, mu = sp$mu, seed_base = sp$seed)
  values[[paste0(sp$prefix, "_bf10")]] <- make_bf(
    val = bt$bf10,
    mcse = bt$bf10_mcse,
    diag = list(converged = bt$bf10_converged, rel_error = bt$bf10_rel_error)
  )
  values[[paste0(sp$prefix, "_delta")]] <- make_mcmc(
    val = bt$post$delta,
    mcse = bt$post$mcse_delta,
    diag = bt$post$diagnostics
  )
  values[[paste0(sp$prefix, "_delta_lo")]] <- make_mcmc(
    val = bt$post$delta_lo,
    mcse = bt$post$mcse_delta_lo,
    diag = bt$post$diagnostics
  )
  values[[paste0(sp$prefix, "_delta_hi")]] <- make_mcmc(
    val = bt$post$delta_hi,
    mcse = bt$post$mcse_delta_hi,
    diag = bt$post$diagnostics
  )
  if (!isTRUE(bt$post$diagnostics$converged)) {
    warnings_log <- c(warnings_log, sprintf("MCMC diagnostics flagged for %s", sp$prefix))
  }
}

saveRDS(list(stage = "after_one_sample_bayes", values = values), checkpoint_path)
cat("Checkpoint saved: one-sample Bayesian t-tests complete.\n")

# ==============================================================================
# 5. Thresholding model comparisons (two-sample Bayesian t-tests)
# ==============================================================================
thr_specs <- list(
  list(
    prefix = "thr1",
    obs = p_e1b,
    prob_df = iid[iid$experiment == "Exp1a" & iid$ground_truth == 50, ],
    seed_primary = MASTER_SEED + 8000L,
    seed_mc_base = MASTER_SEED + 80000L
  ),
  list(
    prefix = "thr2_60",
    obs = p_e2b60,
    prob_df = iid[iid$experiment == "Exp2a" & iid$ground_truth == 60, ],
    seed_primary = MASTER_SEED + 9000L,
    seed_mc_base = MASTER_SEED + 90000L
  ),
  list(
    prefix = "thr2_40",
    obs = p_e2b40,
    prob_df = iid[iid$experiment == "Exp2a" & iid$ground_truth == 40, ],
    seed_primary = MASTER_SEED + 10000L,
    seed_mc_base = MASTER_SEED + 100000L
  )
)

for (ts in thr_specs) {
  tr <- bayes_threshold_comparison(
    obs_point_vec = ts$obs,
    prob_df = ts$prob_df,
    seed_primary = ts$seed_primary,
    seed_mc_base = ts$seed_mc_base
  )
  values[[paste0(ts$prefix, "_bf10")]] <- make_bf(
    val = tr$bf10,
    mcse = tr$bf10_mcse,
    diag = tr$bf10_diagnostics
  )
  values[[paste0(ts$prefix, "_delta")]] <- make_mcmc(
    val = tr$delta,
    mcse = tr$mcse_delta,
    diag = tr$diagnostics
  )
  values[[paste0(ts$prefix, "_delta_lo")]] <- make_mcmc(
    val = tr$delta_lo,
    mcse = tr$mcse_delta_lo,
    diag = tr$diagnostics
  )
  values[[paste0(ts$prefix, "_delta_hi")]] <- make_mcmc(
    val = tr$delta_hi,
    mcse = tr$mcse_delta_hi,
    diag = tr$diagnostics
  )
  if (!isTRUE(tr$diagnostics$converged)) {
    warnings_log <- c(warnings_log, sprintf("MCMC diagnostics flagged for %s", ts$prefix))
  }
}

saveRDS(list(stage = "complete", values = values), checkpoint_path)
cat("Checkpoint saved: thresholding comparisons complete.\n")

# ==============================================================================
# 6. Validate completeness against intake/targets.yaml and export JSON
# ==============================================================================
targets_yaml <- yaml::read_yaml("intake/targets.yaml")
expected_ids <- names(targets_yaml$values)
actual_ids   <- names(values)

missing_ids <- setdiff(expected_ids, actual_ids)
extra_ids   <- setdiff(actual_ids, expected_ids)
if (length(missing_ids) > 0L || length(extra_ids) > 0L) {
  stop(sprintf("Target ID mismatch! Missing: [%s]; Extra: [%s]",
               paste(missing_ids, collapse = ", "),
               paste(extra_ids, collapse = ", ")))
}

# Preserve exact target ordering from intake/targets.yaml
values_ordered <- values[expected_ids]

# Verify every value is finite numeric
for (tid in expected_ids) {
  v <- values_ordered[[tid]]$value
  if (!is.numeric(v) || length(v) != 1L || !is.finite(v)) {
    stop(sprintf("Non-finite or invalid value for target %s", tid))
  }
}

env_info <- list(
  r_version = R.version.string,
  platform = R.version$platform,
  master_seed = MASTER_SEED,
  mcmc_chains = MCMC_CHAINS,
  mcmc_iter_per_chain = MCMC_ITER,
  mcmc_burnin_per_chain = MCMC_BURNIN,
  tie_mc_reps = TIE_MC_REPS,
  packages = list(
    nortest = as.character(utils::packageVersion("nortest")),
    BayesFactor = as.character(utils::packageVersion("BayesFactor")),
    posterior = as.character(utils::packageVersion("posterior")),
    jsonlite = as.character(utils::packageVersion("jsonlite")),
    yaml = as.character(utils::packageVersion("yaml"))
  )
)

out_obj <- list(
  values = values_ordered,
  row_flow = row_flow,
  warnings = as.list(warnings_log),
  environment = env_info
)

jsonlite::write_json(out_obj, path = output_path, auto_unbox = TRUE, pretty = TRUE, digits = 10)
cat(sprintf("Wrote %d targets to %s\n", length(values_ordered), output_path))
