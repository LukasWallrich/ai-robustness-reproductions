# Shared helpers for independent recode of Ballinger & Crocker (2020), JPSP
# Uses restored renv library in env/renv/library

suppressPackageStartupMessages({
  library(bridgesampling)
  library(brms)
  library(posterior)
  library(coda)
})

BASE_SEED <- 20260101L
CHECKPOINT_DIR <- "analysis/02_recode/checkpoints"
dir.create(CHECKPOINT_DIR, recursive = TRUE, showWarnings = FALSE)

# Build explicit brms priors matching Methods (Study 2 pp. 27-28; Meta-Analysis p. 74)
make_recode_priors <- function(multivariate = FALSE, has_slopes = TRUE, multilevel = FALSE,
                               resps = c("y1", "y2", "y3", "y4")) {
  if (!multivariate) {
    pr <- c(
      set_prior("normal(0, 1)", class = "Intercept"),
      set_prior("student_t(3, 0, 10)", class = "sigma")
    )
    if (has_slopes) {
      pr <- c(pr, set_prior("normal(0, 1)", class = "b"))
    }
    if (multilevel) {
      pr <- c(pr, set_prior("student_t(3, 0, 10)", class = "sd"))
    }
    return(pr)
  } else {
    pr_list <- lapply(resps, function(r) {
      p <- c(
        set_prior("normal(0, 1)", class = "Intercept", resp = r),
        set_prior("student_t(3, 0, 10)", class = "sigma", resp = r)
      )
      if (has_slopes) {
        p <- c(p, set_prior("normal(0, 1)", class = "b", resp = r))
      }
      if (multilevel) {
        p <- c(p, set_prior("student_t(3, 0, 10)", class = "sd", resp = r))
      }
      p
    })
    pr <- c(do.call(c, pr_list), set_prior("lkj(1)", class = "rescor"))
    return(pr)
  }
}

# Fit or load a brms model with checkpointing and optional compiled template reuse
fit_or_load_brm <- function(name, formula, data, prior, seed,
                            template = NULL,
                            chains = 4L, iter = 10000L, warmup = 5000L,
                            cores = 4L, adapt_delta = 0.85, max_treedepth = 10L) {
  ckpt <- file.path(CHECKPOINT_DIR, paste0(name, ".rds"))
  if (file.exists(ckpt)) {
    message("[checkpoint] Loading ", ckpt)
    return(readRDS(ckpt))
  }
  message("[fit] Fitting ", name, " (N = ", nrow(data), ", seed = ", seed, ")...")
  t0 <- proc.time()[["elapsed"]]
  ctrl <- list(adapt_delta = adapt_delta, max_treedepth = max_treedepth)
  if (!is.null(template)) {
    fit <- update(
      template,
      newdata = data,
      recompile = FALSE,
      chains = chains,
      iter = iter,
      warmup = warmup,
      cores = cores,
      seed = seed,
      control = ctrl,
      save_pars = save_pars(all = TRUE),
      refresh = 0,
      silent = 2
    )
  } else {
    fit <- brm(
      formula = formula,
      data = data,
      family = gaussian(),
      prior = prior,
      chains = chains,
      iter = iter,
      warmup = warmup,
      cores = cores,
      seed = seed,
      control = ctrl,
      save_pars = save_pars(all = TRUE),
      refresh = 0,
      silent = 2
    )
  }
  elapsed <- proc.time()[["elapsed"]] - t0
  message(sprintf("[fit] Done %s in %.1fs", name, elapsed))
  saveRDS(fit, ckpt)
  fit
}

# Compute model-wide MCMC diagnostics
get_fit_diagnostics <- function(fit) {
  draws_arr <- posterior::as_draws_array(fit)
  # Monitor main parameters (exclude lp__, lprior, internal z_ / Lrescor if desired, or check all non-constant)
  pars <- posterior::variables(draws_arr)
  keep <- pars[!grepl("^(lp__|lprior|z_|Lrescor|Intercept)", pars)]
  if (length(keep) == 0) keep <- pars
  sub_arr <- posterior::subset_draws(draws_arr, variable = keep)
  summ <- posterior::summarise_draws(sub_arr, "rhat", "ess_bulk", "ess_tail")
  max_rhat <- max(summ$rhat, na.rm = TRUE)
  min_ess_bulk <- min(summ$ess_bulk, na.rm = TRUE)
  min_ess_tail <- min(summ$ess_tail, na.rm = TRUE)
  np <- brms::nuts_params(fit)
  n_div <- sum(np$Value[np$Parameter == "divergent__"])
  list(
    max_rhat = as.numeric(max_rhat),
    min_ess_bulk = as.numeric(min_ess_bulk),
    min_ess_tail = as.numeric(min_ess_tail),
    divergences = as.integer(n_div),
    converged = is.finite(max_rhat) && max_rhat < 1.01 && n_div == 0L &&
      is.finite(min_ess_bulk) && min_ess_bulk >= 400 &&
      is.finite(min_ess_tail) && min_ess_tail >= 400
  )
}

# Extract posterior mean, SD, 95% HDI, MCSEs, and parameter diagnostics for a single coefficient
extract_par_targets <- function(fit, par_name, prefix) {
  draws_arr <- posterior::as_draws_array(fit, variable = par_name)
  draws_vec <- as.numeric(draws_arr)
  est_mean <- mean(draws_vec)
  est_sd <- sd(draws_vec)
  hdi <- coda::HPDinterval(coda::as.mcmc(draws_vec), prob = 0.95)
  hdi_lo <- as.numeric(hdi[1, "lower"])
  hdi_hi <- as.numeric(hdi[1, "upper"])

  mcse_b <- as.numeric(posterior::mcse_mean(draws_arr))
  mcse_se <- as.numeric(posterior::mcse_sd(draws_arr))
  mcse_lo <- as.numeric(posterior::mcse_quantile(draws_arr, probs = 0.025))
  mcse_hi <- as.numeric(posterior::mcse_quantile(draws_arr, probs = 0.975))

  rhat_val <- as.numeric(posterior::rhat(draws_arr))
  ess_b <- as.numeric(posterior::ess_bulk(draws_arr))
  ess_t <- as.numeric(posterior::ess_tail(draws_arr))
  np <- brms::nuts_params(fit)
  n_div <- as.integer(sum(np$Value[np$Parameter == "divergent__"]))
  conv <- is.finite(rhat_val) && rhat_val < 1.01 && n_div == 0L &&
    is.finite(ess_b) && ess_b >= 400 && is.finite(ess_t) && ess_t >= 400

  diag_obj <- list(
    converged = conv,
    rhat = rhat_val,
    ess_bulk = ess_b,
    ess_tail = ess_t,
    divergences = n_div
  )

  out <- list()
  out[[paste0(prefix, "_b")]] <- list(
    value = est_mean, method = "mcmc", mcse = mcse_b, diagnostics = diag_obj
  )
  out[[paste0(prefix, "_se")]] <- list(
    value = est_sd, method = "mcmc", mcse = mcse_se, diagnostics = diag_obj
  )
  out[[paste0(prefix, "_hdi_lo")]] <- list(
    value = hdi_lo, method = "mcmc", mcse = mcse_lo, diagnostics = diag_obj
  )
  out[[paste0(prefix, "_hdi_hi")]] <- list(
    value = hdi_hi, method = "mcmc", mcse = mcse_hi, diagnostics = diag_obj
  )
  out
}

# Compute BF01 (null / alternative) via bridge sampling with repetitions and checkpointing
compute_bf01 <- function(fit_null, fit_alt, name, seed, repetitions = 5L) {
  ckpt <- file.path(CHECKPOINT_DIR, paste0("bf_", name, ".rds"))
  if (file.exists(ckpt)) {
    message("[checkpoint] Loading ", ckpt)
    return(readRDS(ckpt))
  }
  message("[bf] Bridge sampling ", name, " (reps = ", repetitions, ", seed = ", seed, ")...")
  t0 <- proc.time()[["elapsed"]]
  set.seed(seed)
  bs_null <- bridgesampling::bridge_sampler(fit_null, repetitions = repetitions, silent = TRUE)
  set.seed(seed + 10000L)
  bs_alt <- bridgesampling::bridge_sampler(fit_alt, repetitions = repetitions, silent = TRUE)

  logml_null <- bs_null$logml
  logml_alt <- bs_alt$logml
  log_bf01_reps <- logml_null - logml_alt
  log_bf01_mean <- mean(log_bf01_reps)
  log_bf01_mcse <- sd(log_bf01_reps) / sqrt(length(log_bf01_reps))
  bf01_val <- exp(log_bf01_mean)
  bf01_mcse <- bf01_val * log_bf01_mcse

  diag_null <- get_fit_diagnostics(fit_null)
  diag_alt <- get_fit_diagnostics(fit_alt)
  max_rhat <- max(diag_null$max_rhat, diag_alt$max_rhat)
  min_ess_b <- min(diag_null$min_ess_bulk, diag_alt$min_ess_bulk)
  min_ess_t <- min(diag_null$min_ess_tail, diag_alt$min_ess_tail)
  tot_div <- as.integer(diag_null$divergences + diag_alt$divergences)
  bs_ok <- all(is.finite(logml_null)) && all(is.finite(logml_alt)) &&
    is.finite(bf01_val) && is.finite(log_bf01_mcse)
  conv <- diag_null$converged && diag_alt$converged && bs_ok

  res <- list(
    value = bf01_val,
    method = "bridge_sampling",
    mcse = bf01_mcse,
    diagnostics = list(
      converged = conv,
      rhat = max_rhat,
      ess_bulk = min_ess_b,
      ess_tail = min_ess_t,
      divergences = tot_div,
      log_bf01 = log_bf01_mean,
      log_bf01_mcse = log_bf01_mcse,
      repetitions = as.integer(repetitions)
    )
  )
  elapsed <- proc.time()[["elapsed"]] - t0
  message(sprintf("[bf] Done %s in %.1fs: BF01 = %.4g (log_bf01_mcse = %.4g)",
                  name, elapsed, bf01_val, log_bf01_mcse))
  saveRDS(res, ckpt)
  res
}

# Standardize a numeric vector safely
zscore <- function(x) {
  x <- as.numeric(x)
  (x - mean(x, na.rm = TRUE)) / sd(x, na.rm = TRUE)
}
