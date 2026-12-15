#!/usr/bin/env Rscript

suppressPackageStartupMessages({
  library(readxl)
  library(dplyr)
  library(lme4)
  library(lmerTest)
  library(MASS)
  library(nlme)
  library(jsonlite)
})

# Parse optional --force flag to bypass checkpoints
args <- commandArgs(trailingOnly = TRUE)
force_recompute <- "--force" %in% args

# Paths (run from study root)
stopifnot(
  file.exists("data/raw/Experiment 1/Raw data.xlsx"),
  file.exists("data/raw/Experiment 2/Raw data.xlsx"),
  file.exists("intake/targets.yaml")
)

ckpt_dir <- file.path("analysis", "02_recode", "checkpoints")
dir.create(ckpt_dir, recursive = TRUE, showWarnings = FALSE)
dir.create("results", recursive = TRUE, showWarnings = FALSE)

MASTER_SEED <- 20260401L
N_BOOT <- 5000L

warnings_log <- character(0)
add_warning <- function(msg) {
  warnings_log <<- c(warnings_log, msg)
  message("[WARN] ", msg)
}

# ---------------------------------------------------------------------------
# 1. Load and standardize raw data
# ---------------------------------------------------------------------------
load_experiment <- function(path, exp_label) {
  raw <- read_excel(path, sheet = "raw data", guess_max = 40000)
  stopifnot(ncol(raw) == 10L)
  names(raw) <- c(
    "id", "rt_s", "no_go_raw", "thought_probe", "arousal", "mood",
    "trial_in_block", "block", "music_present", "presentation_order"
  )

  df <- raw %>%
    mutate(
      id = factor(id),
      is_nogo = !is.na(no_go_raw) & as.logical(no_go_raw),
      is_go = !is_nogo,
      rt_ms = as.numeric(rt_s) * 1000,
      rt_valid_go = is_go & !is.na(rt_ms) & rt_ms >= 100 & rt_ms <= 5000,
      rt_excluded_go = is_go & !is.na(rt_ms) & (rt_ms < 100 | rt_ms > 5000),
      time_on_task = (as.numeric(block) - 1) * 34 + as.numeric(trial_in_block),
      music_present_num = as.integer(as.logical(music_present)),
      music_absent_num = as.integer(!as.logical(music_present)),
      presentation_order_f = factor(as.logical(presentation_order), levels = c(FALSE, TRUE)),
      has_probe = !is.na(thought_probe),
      att_state = factor(
        thought_probe,
        levels = c(2, 1, 3, 4),
        labels = c("task_focus", "mind_wandering", "external_distraction", "mind_blanking")
      ),
      tf_bin = ifelse(has_probe, as.integer(thought_probe == 2), NA_integer_),
      mw_bin = ifelse(has_probe, as.integer(thought_probe == 1), NA_integer_),
      ed_bin = ifelse(has_probe, as.integer(thought_probe == 3), NA_integer_),
      mb_bin = ifelse(has_probe, as.integer(thought_probe == 4), NA_integer_)
    )

  # Structural assertions
  n_ids <- nlevels(df$id)
  stopifnot(nrow(df) == n_ids * 340L)
  stopifnot(all(!is.na(df$mood) == df$has_probe))
  stopifnot(all(!is.na(df$arousal) == df$has_probe))
  stopifnot(all(df$time_on_task >= 1 & df$time_on_task <= 170))

  list(
    label = exp_label,
    all = df,
    probes = df %>% filter(has_probe),
    rt_go = df %>% filter(rt_valid_go),
    n_participants = n_ids,
    n_rows_raw = nrow(df),
    n_go_trials = sum(df$is_go),
    n_nogo_trials = sum(df$is_nogo),
    n_rt_excluded_go = sum(df$rt_excluded_go),
    n_rt_valid_go = sum(df$rt_valid_go),
    n_probes = sum(df$has_probe),
    n_probes_mwtf = sum(df$has_probe & df$thought_probe %in% c(1, 2)),
    n_probes_mwed = sum(df$has_probe & df$thought_probe %in% c(1, 3)),
    n_probes_rt_go = sum(df$has_probe & df$rt_valid_go)
  )
}

e1 <- load_experiment("data/raw/Experiment 1/Raw data.xlsx", "Experiment 1")
e2 <- load_experiment("data/raw/Experiment 2/Raw data.xlsx", "Experiment 2")

row_flow <- list(
  list(stage = "exp1_raw_trials", n_rows = e1$n_rows_raw, n_participants = e1$n_participants,
       note = "All trial rows in Experiment 1 Raw data.xlsx (340 trials/participant)"),
  list(stage = "exp1_probes", n_rows = e1$n_probes, n_participants = e1$n_participants,
       note = "Thought-probe rows (30 per condition per participant; aligned with mood and arousal)"),
  list(stage = "exp1_go_trials", n_rows = e1$n_go_trials, n_excluded_rt = e1$n_rt_excluded_go,
       n_retained_rt = e1$n_rt_valid_go,
       note = "Go trials excluding RTs < 100 ms or > 5000 ms"),
  list(stage = "exp1_mediation_subsets", n_mwtf = e1$n_probes_mwtf,
       n_mwed = e1$n_probes_mwed, n_rt_go_probes = e1$n_probes_rt_go,
       note = "Probe-level subsets for PROCESS mediation models"),
  list(stage = "exp2_raw_trials", n_rows = e2$n_rows_raw, n_participants = e2$n_participants,
       note = "All trial rows in Experiment 2 Raw data.xlsx (340 trials/participant)"),
  list(stage = "exp2_probes", n_rows = e2$n_probes, n_participants = e2$n_participants,
       note = "Thought-probe rows (30 per condition per participant; aligned with mood and arousal)"),
  list(stage = "exp2_go_trials", n_rows = e2$n_go_trials, n_excluded_rt = e2$n_rt_excluded_go,
       n_retained_rt = e2$n_rt_valid_go,
       note = "Go trials excluding RTs < 100 ms or > 5000 ms"),
  list(stage = "exp2_mediation_subsets", n_mwtf = e2$n_probes_mwtf,
       n_mwed = e2$n_probes_mwed, n_rt_go_probes = e2$n_probes_rt_go,
       note = "Probe-level subsets for PROCESS mediation models")
)

values <- list()

values[["e1_n_participants"]] <- list(
  value = e1$n_participants,
  method = "closed_form"
)
values[["e2_n_participants"]] <- list(
  value = e2$n_participants,
  method = "closed_form"
)
values[["rt_excluded_points"]] <- list(
  value = e1$n_rt_excluded_go + e2$n_rt_excluded_go,
  method = "closed_form"
)

# ---------------------------------------------------------------------------
# 2. Mixed Models
# ---------------------------------------------------------------------------
mixed_ckpt <- file.path(ckpt_dir, "mixed_models.rds")

fit_binary_glmm <- function(df, outcome_col, tag) {
  dat <- df
  dat$.y <- dat[[outcome_col]]
  dat$tot_z <- as.numeric(scale(dat$time_on_task))

  # Primary pre-committed reading: binomial-logit GLMM via MASS::glmmPQL
  # (produces finite-sample t and df; ID is strictly nested in presentation_order_f)
  pql_res <- tryCatch({
    fit <- suppressMessages(MASS::glmmPQL(
      fixed = .y ~ music_absent_num + tot_z,
      random = ~ 1 | presentation_order_f / id,
      family = binomial(link = "logit"),
      data = dat,
      verbose = FALSE
    ))
    tt <- summary(fit)$tTable
    row <- tt["music_absent_num", ]
    list(
      ok = TRUE,
      engine = "MASS::glmmPQL",
      method = "iterative",
      b = unname(row["Value"]),
      se = unname(row["Std.Error"]),
      df = unname(row["DF"]),
      t = unname(row["t-value"]),
      p = unname(row["p-value"]),
      sigma = fit$sigma,
      n_obs = nrow(dat)
    )
  }, error = function(e) {
    list(ok = FALSE, error = conditionMessage(e))
  })

  if (isTRUE(pql_res$ok) && all(is.finite(c(pql_res$b, pql_res$se, pql_res$df, pql_res$t, pql_res$p)))) {
    return(list(
      b = pql_res$b, se = pql_res$se, df = pql_res$df, t = pql_res$t, p = pql_res$p,
      method = pql_res$method,
      diagnostics = list(
        converged = TRUE,
        engine = pql_res$engine,
        dispersion_sigma = pql_res$sigma,
        n_obs = pql_res$n_obs
      )
    ))
  }

  # Pre-committed fallback if glmmPQL fails to converge with 2-level outer random effect:
  # lme4::glmer (Laplace binomial-logit GLMM) with residual df = n_obs - n_fixef
  add_warning(sprintf("%s: MASS::glmmPQL failed (%s); falling back to lme4::glmer.", tag, pql_res$error))
  fit_glmer <- lme4::glmer(
    .y ~ music_absent_num + tot_z + (1 | id) + (1 | presentation_order_f),
    data = dat,
    family = binomial(link = "logit"),
    control = lme4::glmerControl(optimizer = "bobyqa")
  )
  conv_msgs <- fit_glmer@optinfo$conv$lme4$messages
  converged <- is.null(conv_msgs) || length(conv_msgs) == 0L
  is_sing <- lme4::isSingular(fit_glmer, tol = 1e-4)
  if (is_sing) {
    add_warning(sprintf("%s: lme4::glmer singular fit (2-level presentation_order random intercept).", tag))
  }
  cc <- summary(fit_glmer)$coefficients["music_absent_num", ]
  res_df <- nobs(fit_glmer) - length(lme4::fixef(fit_glmer))
  list(
    b = unname(cc["Estimate"]),
    se = unname(cc["Std. Error"]),
    df = as.numeric(res_df),
    t = unname(cc["z value"]),
    p = unname(cc["Pr(>|z|)"]),
    method = "optimizer",
    diagnostics = list(
      converged = converged,
      singular = is_sing,
      engine = "lme4::glmer",
      df_method = "residual_n_minus_p",
      n_obs = nobs(fit_glmer)
    )
  )
}

fit_cont_lmm <- function(df, formula_obj, coef_name, tag) {
  dat <- df
  dat$tot_z <- as.numeric(scale(dat$time_on_task))
  fit_warns <- character(0)
  fit <- withCallingHandlers(
    lmerTest::lmer(formula_obj, data = dat, REML = TRUE),
    warning = function(w) {
      fit_warns <<- c(fit_warns, conditionMessage(w))
      invokeRestart("muffleWarning")
    }
  )
  opt_ok <- identical(fit@optinfo$conv$opt, 0L) || identical(fit@optinfo$conv$opt, 0)
  raw_msgs <- fit@optinfo$conv$lme4$messages
  non_sing_msgs <- raw_msgs[!grepl("boundary \\(singular\\) fit", raw_msgs)]
  converged <- opt_ok && length(non_sing_msgs) == 0L && length(fit_warns) == 0L
  is_sing <- lme4::isSingular(fit, tol = 1e-4)
  cc <- summary(fit, ddf = "Satterthwaite")$coefficients[coef_name, ]
  list(
    b = unname(cc["Estimate"]),
    se = unname(cc["Std. Error"]),
    df = unname(cc["df"]),
    t = unname(cc["t value"]),
    p = unname(cc["Pr(>|t|)"]),
    method = "optimizer",
    diagnostics = list(
      converged = converged,
      singular = is_sing,
      engine = "lmerTest::lmer",
      reml = TRUE,
      ddf = "Satterthwaite",
      n_obs = nobs(fit)
    )
  )
}

if (!force_recompute && file.exists(mixed_ckpt)) {
  message("Loading mixed models from checkpoint: ", mixed_ckpt)
  mixed_results <- readRDS(mixed_ckpt)
} else {
  message("Fitting mixed models...")
  mixed_results <- list(
    e1_tf_music = fit_binary_glmm(e1$probes, "tf_bin", "e1_tf_music"),
    e1_mw_music = fit_binary_glmm(e1$probes, "mw_bin", "e1_mw_music"),
    e1_ed_music = fit_binary_glmm(e1$probes, "ed_bin", "e1_ed_music"),
    e2_tf_music = fit_binary_glmm(e2$probes, "tf_bin", "e2_tf_music"),
    e2_mw_music = fit_binary_glmm(e2$probes, "mw_bin", "e2_mw_music"),
    e2_ed_music = fit_binary_glmm(e2$probes, "ed_bin", "e2_ed_music"),

    e1_rt_music = fit_cont_lmm(
      e1$rt_go,
      rt_ms ~ music_absent_num + tot_z + (1 | id) + (1 | presentation_order_f),
      "music_absent_num", "e1_rt_music"
    ),
    e2_rt_music = fit_cont_lmm(
      e2$rt_go,
      rt_ms ~ music_absent_num + tot_z + (1 | id) + (1 | presentation_order_f),
      "music_absent_num", "e2_rt_music"
    ),

    e1_mood_music = fit_cont_lmm(
      e1$probes,
      mood ~ music_absent_num + tot_z + (1 | id) + (1 | presentation_order_f),
      "music_absent_num", "e1_mood_music"
    ),
    e2_mood_music = fit_cont_lmm(
      e2$probes,
      mood ~ music_absent_num + tot_z + (1 | id) + (1 | presentation_order_f),
      "music_absent_num", "e2_mood_music"
    ),

    e1_arousal_music = fit_cont_lmm(
      e1$probes,
      arousal ~ music_absent_num + tot_z + (1 | id) + (1 | presentation_order_f),
      "music_absent_num", "e1_arousal_music"
    ),
    e2_arousal_music = fit_cont_lmm(
      e2$probes,
      arousal ~ music_absent_num + tot_z + (1 | id) + (1 | presentation_order_f),
      "music_absent_num", "e2_arousal_music"
    ),

    e1_arousal_tf_vs_ed = fit_cont_lmm(
      e1$probes,
      arousal ~ att_state + (1 | id),
      "att_stateexternal_distraction", "e1_arousal_tf_vs_ed"
    ),
    e2_arousal_tf_vs_ed = fit_cont_lmm(
      e2$probes,
      arousal ~ att_state + (1 | id),
      "att_stateexternal_distraction", "e2_arousal_tf_vs_ed"
    )
  )
  saveRDS(mixed_results, mixed_ckpt)
}

  for (nm in names(mixed_results)) {
    r <- mixed_results[[nm]]
    if (isFALSE(r$diagnostics$converged)) {
      add_warning(sprintf("%s: model convergence diagnostic flagged.", nm))
    }
    if (isTRUE(r$diagnostics$singular)) {
      add_warning(sprintf("%s: singular fit (boundary variance on 2-level presentation_order random intercept).", nm))
    }
  }
  for (prefix in names(mixed_results)) {
  r <- mixed_results[[prefix]]
  values[[paste0(prefix, "_df")]] <- list(value = r$df, method = r$method, diagnostics = r$diagnostics)
  values[[paste0(prefix, "_t")]]  <- list(value = r$t,  method = r$method, diagnostics = r$diagnostics)
  values[[paste0(prefix, "_p")]]  <- list(value = r$p,  method = r$method, diagnostics = r$diagnostics)
  values[[paste0(prefix, "_b")]]  <- list(value = r$b,  method = r$method, se = r$se, p = r$p, diagnostics = r$diagnostics)
  values[[paste0(prefix, "_se")]] <- list(value = r$se, method = r$method, diagnostics = r$diagnostics)
}

# ---------------------------------------------------------------------------
# 3. PROCESS v4.0 Mediation Models (Simple Model 4 & Serial Model 6)
# ---------------------------------------------------------------------------
fast_ols_slope <- function(X_mat, y) {
  fit <- lm.fit(X_mat, y)
  fit$coefficients
}

fast_logit_coef <- function(X_mat, y) {
  fit <- suppressWarnings(glm.fit(
    x = X_mat, y = y, family = binomial(link = "logit"),
    control = glm.control(epsilon = 1e-8, maxit = 50)
  ))
  if (!isTRUE(fit$converged) || any(!is.finite(fit$coefficients))) {
    return(rep(NA_real_, ncol(X_mat)))
  }
  fit$coefficients
}

quantile_mcse <- function(draws, prob) {
  q <- unname(quantile(draws, probs = prob, type = 7, names = FALSE))
  dens <- density(draws, n = 4096L)
  f_hat <- approx(dens$x, dens$y, xout = q, rule = 2)$y
  if (!is.finite(f_hat) || f_hat <= 1e-12) {
    # Fallback normal approximation
    s <- sd(draws)
    f_hat <- dnorm(q, mean = mean(draws), sd = s)
  }
  sqrt(prob * (1 - prob)) / (sqrt(length(draws)) * f_hat)
}

run_simple_mediation <- function(x, m, y, y_type, n_boot, seed, tag) {
  ckpt_file <- file.path(ckpt_dir, paste0("med_", tag, ".rds"))
  if (!force_recompute && file.exists(ckpt_file)) {
    message("Loading mediation checkpoint: ", tag)
    return(readRDS(ckpt_file))
  }
  message(sprintf("Running simple mediation [%s] (n=%d, y_type=%s, B=%d, seed=%d)...",
                  tag, length(x), y_type, n_boot, seed))

  n <- length(x)
  ones <- rep(1, n)

  eval_once <- function(xi, mi, yi) {
    # M ~ 1 + X
    a <- fast_ols_slope(cbind(ones, xi), mi)[2L]
    # Y ~ 1 + X + M
    Xm <- cbind(ones, xi, mi)
    b <- if (y_type == "binary") {
      fast_logit_coef(Xm, yi)[3L]
    } else {
      fast_ols_slope(Xm, yi)[3L]
    }
    a * b
  }

  ie_orig <- unname(eval_once(x, m, y))

  set.seed(seed)
  boot_vals <- numeric(n_boot)
  for (b_idx in seq_len(n_boot)) {
    idx <- sample.int(n, n, replace = TRUE)
    boot_vals[b_idx] <- eval_once(x[idx], m[idx], y[idx])
  }

  n_failed <- sum(!is.finite(boot_vals))
  valid_draws <- boot_vals[is.finite(boot_vals)]
  ci_lo <- unname(quantile(valid_draws, probs = 0.025, type = 7, names = FALSE))
  ci_hi <- unname(quantile(valid_draws, probs = 0.975, type = 7, names = FALSE))
  boot_se <- sd(valid_draws)

  res <- list(
    tag = tag,
    model = "PROCESS_Model_4",
    n_obs = n,
    y_type = y_type,
    ie = ie_orig,
    boot_mean = mean(valid_draws),
    boot_se = boot_se,
    ci_lo = ci_lo,
    ci_hi = ci_hi,
    mcse_ie = boot_se / sqrt(length(valid_draws)),
    mcse_ci_lo = quantile_mcse(valid_draws, 0.025),
    mcse_ci_hi = quantile_mcse(valid_draws, 0.975),
    diagnostics = list(
      converged = (n_failed == 0L),
      n_boot = n_boot,
      n_valid = length(valid_draws),
      n_failed = n_failed,
      seed = seed,
      ci_type = "percentile",
      n_obs = n
    )
  )
  saveRDS(res, ckpt_file)
  res
}

run_serial_mediation <- function(x, m1, m2, y, y_type, n_boot, seed, tag) {
  ckpt_file <- file.path(ckpt_dir, paste0("med_", tag, ".rds"))
  if (!force_recompute && file.exists(ckpt_file)) {
    message("Loading mediation checkpoint: ", tag)
    return(readRDS(ckpt_file))
  }
  message(sprintf("Running serial mediation [%s] (n=%d, y_type=%s, B=%d, seed=%d)...",
                  tag, length(x), y_type, n_boot, seed))

  n <- length(x)
  ones <- rep(1, n)

  eval_once <- function(xi, m1i, m2i, yi) {
    # M1 ~ 1 + X
    a1 <- fast_ols_slope(cbind(ones, xi), m1i)[2L]
    # M2 ~ 1 + X + M1
    d21 <- fast_ols_slope(cbind(ones, xi, m1i), m2i)[3L]
    # Y ~ 1 + X + M1 + M2
    Xm <- cbind(ones, xi, m1i, m2i)
    b2 <- if (y_type == "binary") {
      fast_logit_coef(Xm, yi)[4L]
    } else {
      fast_ols_slope(Xm, yi)[4L]
    }
    a1 * d21 * b2
  }

  ie_orig <- unname(eval_once(x, m1, m2, y))

  set.seed(seed)
  boot_vals <- numeric(n_boot)
  for (b_idx in seq_len(n_boot)) {
    idx <- sample.int(n, n, replace = TRUE)
    boot_vals[b_idx] <- eval_once(x[idx], m1[idx], m2[idx], y[idx])
  }

  n_failed <- sum(!is.finite(boot_vals))
  valid_draws <- boot_vals[is.finite(boot_vals)]
  ci_lo <- unname(quantile(valid_draws, probs = 0.025, type = 7, names = FALSE))
  ci_hi <- unname(quantile(valid_draws, probs = 0.975, type = 7, names = FALSE))
  boot_se <- sd(valid_draws)

  res <- list(
    tag = tag,
    model = "PROCESS_Model_6",
    n_obs = n,
    y_type = y_type,
    ie = ie_orig,
    boot_mean = mean(valid_draws),
    boot_se = boot_se,
    ci_lo = ci_lo,
    ci_hi = ci_hi,
    mcse_ie = boot_se / sqrt(length(valid_draws)),
    mcse_ci_lo = quantile_mcse(valid_draws, 0.025),
    mcse_ci_hi = quantile_mcse(valid_draws, 0.975),
    diagnostics = list(
      converged = (n_failed == 0L),
      n_boot = n_boot,
      n_valid = length(valid_draws),
      n_failed = n_failed,
      seed = seed,
      ci_type = "percentile",
      n_obs = n
    )
  )
  saveRDS(res, ckpt_file)
  res
}

prep_med_subsets <- function(exp_obj) {
  pr <- exp_obj$probes
  mwtf <- pr %>% filter(thought_probe %in% c(1, 2)) %>% mutate(y = as.integer(thought_probe == 2))
  mwed <- pr %>% filter(thought_probe %in% c(1, 3)) %>% mutate(y = as.integer(thought_probe == 3))
  rt   <- pr %>% filter(rt_valid_go) %>% mutate(y = rt_ms)
  list(mwtf = mwtf, mwed = mwed, rt = rt)
}

e1_med_data <- prep_med_subsets(e1)
e2_med_data <- prep_med_subsets(e2)

med_specs <- list(
  # Simple mediation: mood
  list(tag = "e1_med_mood_mwtf",    kind = "simple", dat = e1_med_data$mwtf, m1 = "mood",    m2 = NULL,      y_type = "binary"),
  list(tag = "e1_med_mood_mwed",    kind = "simple", dat = e1_med_data$mwed, m1 = "mood",    m2 = NULL,      y_type = "binary"),
  list(tag = "e1_med_mood_rt",      kind = "simple", dat = e1_med_data$rt,   m1 = "mood",    m2 = NULL,      y_type = "continuous"),
  list(tag = "e2_med_mood_mwtf",    kind = "simple", dat = e2_med_data$mwtf, m1 = "mood",    m2 = NULL,      y_type = "binary"),
  list(tag = "e2_med_mood_mwed",    kind = "simple", dat = e2_med_data$mwed, m1 = "mood",    m2 = NULL,      y_type = "binary"),
  list(tag = "e2_med_mood_rt",      kind = "simple", dat = e2_med_data$rt,   m1 = "mood",    m2 = NULL,      y_type = "continuous"),

  # Simple mediation: arousal
  list(tag = "e1_med_arousal_mwtf", kind = "simple", dat = e1_med_data$mwtf, m1 = "arousal", m2 = NULL,      y_type = "binary"),
  list(tag = "e1_med_arousal_mwed", kind = "simple", dat = e1_med_data$mwed, m1 = "arousal", m2 = NULL,      y_type = "binary"),
  list(tag = "e1_med_arousal_rt",   kind = "simple", dat = e1_med_data$rt,   m1 = "arousal", m2 = NULL,      y_type = "continuous"),
  list(tag = "e2_med_arousal_mwtf", kind = "simple", dat = e2_med_data$mwtf, m1 = "arousal", m2 = NULL,      y_type = "binary"),
  list(tag = "e2_med_arousal_mwed", kind = "simple", dat = e2_med_data$mwed, m1 = "arousal", m2 = NULL,      y_type = "binary"),
  list(tag = "e2_med_arousal_rt",   kind = "simple", dat = e2_med_data$rt,   m1 = "arousal", m2 = NULL,      y_type = "continuous"),

  # Serial mediation
  list(tag = "e1_ser_ma_mwtf",      kind = "serial", dat = e1_med_data$mwtf, m1 = "mood",    m2 = "arousal", y_type = "binary"),
  list(tag = "e1_ser_am_mwtf",      kind = "serial", dat = e1_med_data$mwtf, m1 = "arousal", m2 = "mood",    y_type = "binary"),
  list(tag = "e2_ser_ma_mwtf",      kind = "serial", dat = e2_med_data$mwtf, m1 = "mood",    m2 = "arousal", y_type = "binary"),
  list(tag = "e1_ser_ma_mwed",      kind = "serial", dat = e1_med_data$mwed, m1 = "mood",    m2 = "arousal", y_type = "binary"),
  list(tag = "e2_ser_ma_mwed",      kind = "serial", dat = e2_med_data$mwed, m1 = "mood",    m2 = "arousal", y_type = "binary"),
  list(tag = "e1_ser_ma_rt",        kind = "serial", dat = e1_med_data$rt,   m1 = "mood",    m2 = "arousal", y_type = "continuous"),
  list(tag = "e2_ser_ma_rt",        kind = "serial", dat = e2_med_data$rt,   m1 = "mood",    m2 = "arousal", y_type = "continuous")
)

med_results <- list()
for (i in seq_along(med_specs)) {
  sp <- med_specs[[i]]
  seed_i <- MASTER_SEED + i
  if (sp$kind == "simple") {
    r <- run_simple_mediation(
      x = sp$dat$music_present_num,
      m = sp$dat[[sp$m1]],
      y = sp$dat$y,
      y_type = sp$y_type,
      n_boot = N_BOOT,
      seed = seed_i,
      tag = sp$tag
    )
  } else {
    r <- run_serial_mediation(
      x = sp$dat$music_present_num,
      m1 = sp$dat[[sp$m1]],
      m2 = sp$dat[[sp$m2]],
      y = sp$dat$y,
      y_type = sp$y_type,
      n_boot = N_BOOT,
      seed = seed_i,
      tag = sp$tag
    )
  }
  if (!isTRUE(r$diagnostics$converged)) {
    add_warning(sprintf("%s: %d failed bootstrap replicates out of %d", sp$tag, r$diagnostics$n_failed, N_BOOT))
  }
  med_results[[sp$tag]] <- r

  values[[paste0(sp$tag, "_ie")]] <- list(
    value = r$ie,
    method = "bootstrap",
    se = r$boot_se,
    mcse = r$mcse_ie,
    diagnostics = r$diagnostics
  )
  values[[paste0(sp$tag, "_ci_lo")]] <- list(
    value = r$ci_lo,
    method = "bootstrap",
    mcse = r$mcse_ci_lo,
    diagnostics = r$diagnostics
  )
  values[[paste0(sp$tag, "_ci_hi")]] <- list(
    value = r$ci_hi,
    method = "bootstrap",
    mcse = r$mcse_ci_hi,
    diagnostics = r$diagnostics
  )
}

# ---------------------------------------------------------------------------
# 4. Validate target coverage against intake/targets.yaml and export JSON
# ---------------------------------------------------------------------------
yaml_lines <- readLines("intake/targets.yaml", warn = FALSE)
target_ids <- sub("^  ([a-zA-Z0-9_]+):$", "\\1",
                  grep("^  [a-zA-Z0-9_]+:$", yaml_lines, value = TRUE))

missing_ids <- setdiff(target_ids, names(values))
extra_ids <- setdiff(names(values), target_ids)
if (length(missing_ids) > 0L || length(extra_ids) > 0L) {
  stop(sprintf("Target mismatch! Missing: [%s]; Extra: [%s]",
               paste(missing_ids, collapse = ", "),
               paste(extra_ids, collapse = ", ")))
}

# Preserve exact target order from intake/targets.yaml
values <- values[target_ids]

# Verify every value is finite numeric
for (tid in target_ids) {
  v <- values[[tid]]$value
  if (is.null(v) || !is.numeric(v) || length(v) != 1L || !is.finite(v)) {
    stop(sprintf("Invalid value for target %s", tid))
  }
}

output <- list(
  values = values,
  row_flow = row_flow,
  warnings = as.list(warnings_log),
  environment = list(
    r_version = as.character(getRversion()),
    platform = R.version$platform,
    master_seed = MASTER_SEED,
    n_boot = N_BOOT,
    packages = list(
      readxl = as.character(packageVersion("readxl")),
      dplyr = as.character(packageVersion("dplyr")),
      lme4 = as.character(packageVersion("lme4")),
      lmerTest = as.character(packageVersion("lmerTest")),
      MASS = as.character(packageVersion("MASS")),
      nlme = as.character(packageVersion("nlme")),
      jsonlite = as.character(packageVersion("jsonlite"))
    )
  )
)

json_text <- jsonlite::toJSON(output, auto_unbox = TRUE, digits = 10, pretty = TRUE, null = "null")
writeLines(json_text, "results/repro_recode.json")
message(sprintf("Exported %d targets to results/repro_recode.json", length(values)))
