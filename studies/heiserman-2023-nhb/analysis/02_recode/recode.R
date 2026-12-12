#!/usr/bin/env Rscript
# Independent Methods-based recode of Heiserman & Simpson (2023), Nature Human Behaviour
# Run from the study root via analysis/02_recode/run.sh

suppressPackageStartupMessages({
  library(haven)
  library(dplyr)
  library(lme4)
  library(jsonlite)
})

SEED <- 20261212L
set.seed(SEED)

warnings_log <- character(0)
record_warning <- function(msg) {
  warnings_log <<- unique(c(warnings_log, as.character(msg)))
}

# Helper to create value entries following rubrics/result_contract.md section 2
make_val <- function(value, method = "closed_form", se = NULL, p = NULL, diagnostics = NULL) {
  if (is.null(value) || length(value) != 1L || !is.finite(as.numeric(value))) {
    stop("Non-finite value encountered in make_val()")
  }
  out <- list(value = unname(as.numeric(value)), method = method)
  if (!is.null(se) && is.finite(as.numeric(se))) out$se <- unname(as.numeric(se))
  if (!is.null(p) && is.finite(as.numeric(p))) out$p <- unname(as.numeric(p))
  if (!is.null(diagnostics)) out$diagnostics <- diagnostics
  out
}

make_null <- function(cause_code, cause) {
  list(value = NULL, cause_code = cause_code, cause = cause)
}

# Helper to inspect lmer convergence diagnostics
lmer_diagnostics <- function(fit, label) {
  optinfo <- fit@optinfo
  conv_msgs <- optinfo$conv$lme4$messages
  opt_code <- optinfo$conv$opt
  is_sing <- isSingular(fit, tol = 1e-4)
  grad_max <- NULL
  if (!is.null(optinfo$derivs$gradient) && !is.null(optinfo$derivs$Hessian)) {
    relgrad <- tryCatch(
      with(optinfo$derivs, max(abs(solve(Hessian, gradient)))),
      error = function(e) max(abs(optinfo$derivs$gradient))
    )
    if (is.finite(relgrad)) grad_max <- unname(as.numeric(relgrad))
  }
  vc <- as.data.frame(VarCorr(fit))
  re_sd <- vc$sdcor[vc$grp == "study"][1]
  res_sd <- vc$sdcor[vc$grp == "Residual"][1]
  se_vals <- sqrt(diag(as.matrix(vcov(fit))))
  converged <- isTRUE(as.integer(opt_code) == 0L) &&
    (is.null(conv_msgs) || length(conv_msgs) == 0L ||
       all(grepl("singular", conv_msgs, ignore.case = TRUE))) &&
    all(is.finite(se_vals))
  if (is_sing) {
    record_warning(sprintf("%s: lme4 singular fit (study random-intercept SD = %.6g).", label, re_sd))
  }
  if (!is.null(conv_msgs) && length(conv_msgs) > 0L) {
    for (m in conv_msgs) record_warning(sprintf("%s: %s", label, m))
  }
  list(
    converged = converged,
    optimizer = optinfo$optimizer,
    opt_code = as.integer(opt_code),
    is_singular = is_sing,
    max_rel_grad = grad_max,
    re_sd_study = unname(as.numeric(re_sd)),
    residual_sd = unname(as.numeric(res_sd)),
    n_obs = as.integer(nobs(fit)),
    n_clusters = as.integer(ngrps(fit)[["study"]])
  )
}

# ==============================================================================
# 1. Load Raw Datasets
# ==============================================================================
workers_raw <- read_dta("data/raw/combined data OSF.dta")
managers_raw <- read_dta("data/raw/manager survey data OSF.dta")

row_flow <- list()
row_flow[[length(row_flow) + 1L]] <- list(
  stage = "workers_raw_file",
  dataset = "data/raw/combined data OSF.dta",
  n_rows = as.integer(nrow(workers_raw)),
  note = "All rows in released worker file (Studies 1-5)"
)

# Identify blank Study 1 row (cond is NA and all participant outcomes are NA)
n_blank_s1 <- sum(workers_raw$study == 1 & is.na(workers_raw$cond))
if (n_blank_s1 > 0L) {
  record_warning(sprintf(
    "Study 1 contains %d blank row(s) with sample==1 but cond==NA and tokens==NA; excluded from valid participant counts and models.",
    n_blank_s1
  ))
}

# Valid recruited participants (non-missing condition assignment)
workers_valid <- workers_raw %>%
  mutate(
    study = as.integer(study),
    sample = as.integer(sample),
    cond_num = as.integer(cond),
    cond_f = factor(cond_num, levels = c(1L, 2L, 3L), labels = c("Control", "Advantage", "Disadvantage"))
  ) %>%
  filter(!is.na(cond_num))

row_flow[[length(row_flow) + 1L]] <- list(
  stage = "workers_valid_recruited",
  dataset = "data/raw/combined data OSF.dta",
  n_rows = as.integer(nrow(workers_valid)),
  note = "Rows with non-missing experimental condition across Studies 1-5"
)

# Analytic sample (sample == 1 & non-missing condition)
workers_analytic <- workers_valid %>%
  filter(sample == 1L)

row_flow[[length(row_flow) + 1L]] <- list(
  stage = "workers_analytic_s1_5",
  dataset = "data/raw/combined data OSF.dta",
  n_rows = as.integer(nrow(workers_analytic)),
  note = "Analytic sample (sample == 1 & !is.na(cond)) across Studies 1-5"
)

row_flow[[length(row_flow) + 1L]] <- list(
  stage = "managers_analytic_s6",
  dataset = "data/raw/manager survey data OSF.dta",
  n_rows = as.integer(nrow(managers_raw)),
  note = "Retained Study 6 managers; screened-out manager records are absent from the public release"
)

# ==============================================================================
# 2. Construct Variables from Raw Fields (Methods, pp. 7-8)
# ==============================================================================
# Verify positivity of numbersearches in Studies 3-5 before log transform
ns_vals <- workers_analytic$numbersearches[workers_analytic$study %in% 3:5]
if (any(is.na(ns_vals)) || any(ns_vals <= 0)) {
  stop("Unexpected missing or non-positive numbersearches in Studies 3-5 analytic sample.")
}

# Compute raw effort (tokens in Studies 1-2; natural log of numbersearches in Studies 3-5)
# and raw effort-reward slope (mean of adjacent rating differences, available pairs)
calc_rowmean_na <- function(mat) {
  m <- rowMeans(mat, na.rm = TRUE)
  m[is.nan(m)] <- NA_real_
  m
}

s2_diffs <- cbind(
  as.numeric(workers_analytic$s2_tokens_2) - as.numeric(workers_analytic$s2_tokens_0),
  as.numeric(workers_analytic$s2_tokens_4) - as.numeric(workers_analytic$s2_tokens_2),
  as.numeric(workers_analytic$s2_tokens_6) - as.numeric(workers_analytic$s2_tokens_4),
  as.numeric(workers_analytic$s2_tokens_8) - as.numeric(workers_analytic$s2_tokens_6),
  as.numeric(workers_analytic$s2_tokens_10) - as.numeric(workers_analytic$s2_tokens_8)
)

s35_diffs <- cbind(
  as.numeric(workers_analytic$lower_score) - as.numeric(workers_analytic$muchlower_score),
  as.numeric(workers_analytic$same_score) - as.numeric(workers_analytic$lower_score),
  as.numeric(workers_analytic$higher_score) - as.numeric(workers_analytic$same_score),
  as.numeric(workers_analytic$muchhigher_score) - as.numeric(workers_analytic$higher_score)
)

workers_analytic <- workers_analytic %>%
  mutate(
    effort_raw = ifelse(study %in% c(1L, 2L), as.numeric(tokens), log(as.numeric(numbersearches))),
    slope_raw = case_when(
      study == 2L ~ calc_rowmean_na(s2_diffs),
      study %in% c(3L, 4L, 5L) ~ calc_rowmean_na(s35_diffs),
      TRUE ~ NA_real_
    )
  )

# Within-study standardization using pooled within-condition SD (Methods p. 8)
workers_analytic <- workers_analytic %>%
  group_by(study) %>%
  mutate(
    sd_pool_effort = summary(lm(effort_raw ~ cond_f))$sigma,
    z_effort = (effort_raw - mean(effort_raw, na.rm = TRUE)) / sd_pool_effort,
    sd_pool_slope = if (first(study) >= 2L) summary(lm(slope_raw ~ cond_f))$sigma else NA_real_,
    z_slope = if (first(study) >= 2L) (slope_raw - mean(slope_raw, na.rm = TRUE)) / sd_pool_slope else NA_real_
  ) %>%
  ungroup()

# Study 6 centered variables (-3 to +3, recoded from 1-7 by subtracting 4)
managers <- managers_raw %>%
  mutate(
    warmth_c = calc_rowmean_na(cbind(
      as.numeric(warm), as.numeric(trustworthy), as.numeric(friendly),
      as.numeric(honest), as.numeric(likeable), as.numeric(sincere)
    )) - 4,
    comp_c = calc_rowmean_na(cbind(
      as.numeric(competent), as.numeric(intelligent), as.numeric(skilled),
      as.numeric(efficient), as.numeric(assertive), as.numeric(confident)
    )) - 4,
    hire_c = as.numeric(hire) - 4,
    workwith_c = as.numeric(prefer) - 4,
    promote_c = as.numeric(promote_bonus) - 4,
    workoutcomes_c = calc_rowmean_na(cbind(workwith_c, hire_c, promote_c))
  )

values <- list()

# ==============================================================================
# 3. Sample Size Targets
# ==============================================================================
study_counts_total <- sapply(1:5, function(s) sum(workers_valid$study == s))
study_counts_analytic <- sapply(1:5, function(s) sum(workers_analytic$study == s))

values$p1_n_total_s1_5 <- make_val(sum(study_counts_total))
values$p2_n_analytic_s1_5 <- make_val(sum(study_counts_analytic))
values$p4_n_analytic_s1_5 <- make_val(sum(study_counts_analytic))

for (s in 1:5) {
  values[[sprintf("tab1_s%d_n_total", s)]] <- make_val(study_counts_total[s])
  values[[sprintf("tab1_s%d_n_analytic", s)]] <- make_val(study_counts_analytic[s])
  values[[sprintf("fig2_s%d_n", s)]] <- make_val(study_counts_analytic[s])
}
values$fig2_meta_n <- make_val(sum(study_counts_analytic))

# Study 6 counts: total recruited unavailable (screened-out records omitted from OSF)
s6_unavail_cause <- paste0(
  "Screened-out Study 6 manager records are omitted from the released OSF dataset ",
  "(data/raw/manager survey data OSF.dta contains only the 107 retained analytic participants; see intake/rights.md)."
)
values$tab1_s6_n_total <- make_null("source_unavailable", s6_unavail_cause)
values$p1_n_managers <- make_null("source_unavailable", s6_unavail_cause)
values$p8_s6_n_total <- make_null("source_unavailable", s6_unavail_cause)

values$tab1_s6_n_analytic <- make_val(nrow(managers))
values$p8_s6_n_analytic <- make_val(nrow(managers))
values$fig4_n <- make_val(nrow(managers))

# Fig. 1 counts: analytic participants with >= 1 bonus expectation item
s2_fig1_n <- workers_analytic %>%
  filter(study == 2L) %>%
  filter(!is.na(s2_tokens_0) | !is.na(s2_tokens_2) | !is.na(s2_tokens_4) |
           !is.na(s2_tokens_6) | !is.na(s2_tokens_8) | !is.na(s2_tokens_10)) %>%
  nrow()
s35_fig1_n <- workers_analytic %>%
  filter(study %in% 3:5) %>%
  filter(!is.na(muchlower_score) | !is.na(lower_score) | !is.na(same_score) |
           !is.na(higher_score) | !is.na(muchhigher_score)) %>%
  nrow()
values$fig1_s2_n <- make_val(s2_fig1_n)
values$fig1_s35_n <- make_val(s35_fig1_n)

# ==============================================================================
# 4. Per-Study OLS of Work Effort (Fig. 2, Claim C1)
# ==============================================================================
for (s in 1:5) {
  ds <- workers_analytic %>% filter(study == s)
  fit_s <- lm(z_effort ~ cond_f, data = ds)
  cs <- summary(fit_s)$coefficients
  values[[sprintf("fig2_s%d_adv_p", s)]] <- make_val(cs["cond_fAdvantage", "Pr(>|t|)"])
  values[[sprintf("fig2_s%d_dis_p", s)]] <- make_val(cs["cond_fDisadvantage", "Pr(>|t|)"])
}

# ==============================================================================
# 5. Mini Meta-Analysis of Cohen's d (Goh, Hall & Rosenthal 2016; Claims C1 & C2)
# ==============================================================================
# Fixed-effects inverse-variance weighted Cohen's d across Studies 1-5:
#   d_j = (M1 - M2) / s_pooled_pair, where s_pooled_pair = sqrt(((n1-1)s1^2 + (n2-1)s2^2)/(n1+n2-2))
#   v_j = (n1 + n2)/(n1 * n2) + d_j^2 / (2 * (n1 + n2))
#   w_j = 1 / v_j; d_meta = sum(w_j * d_j) / sum(w_j); SE = sqrt(1 / sum(w_j))
run_goh_mini_meta <- function(df, grp1, grp2) {
  d_vec <- numeric(5)
  v_vec <- numeric(5)
  for (s in 1:5) {
    ds <- df %>% filter(study == s)
    y1 <- ds$effort_raw[ds$cond_f == grp1]
    y2 <- ds$effort_raw[ds$cond_f == grp2]
    n1 <- length(y1)
    n2 <- length(y2)
    s_pool <- sqrt(((n1 - 1) * var(y1) + (n2 - 1) * var(y2)) / (n1 + n2 - 2))
    d_j <- (mean(y1) - mean(y2)) / s_pool
    v_j <- (n1 + n2) / (n1 * n2) + (d_j^2) / (2 * (n1 + n2))
    d_vec[s] <- d_j
    v_vec[s] <- v_j
  }
  w <- 1 / v_vec
  d_meta <- sum(w * d_vec) / sum(w)
  se_meta <- sqrt(1 / sum(w))
  z_val <- d_meta / se_meta
  p_val <- 2 * pnorm(-abs(z_val))
  z_crit <- qnorm(0.975)
  list(
    d = d_meta,
    se = se_meta,
    z = z_val,
    p = p_val,
    ci_lo = d_meta - z_crit * se_meta,
    ci_hi = d_meta + z_crit * se_meta,
    study_d = d_vec,
    study_v = v_vec
  )
}

meta_dis_ctrl <- run_goh_mini_meta(workers_analytic, "Disadvantage", "Control")
meta_adv_ctrl <- run_goh_mini_meta(workers_analytic, "Advantage", "Control")
meta_dis_adv  <- run_goh_mini_meta(workers_analytic, "Disadvantage", "Advantage")

values$p4_meta_dis_ctrl_p     <- make_val(meta_dis_ctrl$p)
values$p4_meta_dis_ctrl_d     <- make_val(meta_dis_ctrl$d, se = meta_dis_ctrl$se, p = meta_dis_ctrl$p)
values$p4_meta_dis_ctrl_ci_lo <- make_val(meta_dis_ctrl$ci_lo)
values$p4_meta_dis_ctrl_ci_hi <- make_val(meta_dis_ctrl$ci_hi)

values$p4_meta_adv_ctrl_p     <- make_val(meta_adv_ctrl$p)
values$p4_meta_adv_ctrl_d     <- make_val(meta_adv_ctrl$d, se = meta_adv_ctrl$se, p = meta_adv_ctrl$p)
values$p4_meta_adv_ctrl_ci_lo <- make_val(meta_adv_ctrl$ci_lo)
values$p4_meta_adv_ctrl_ci_hi <- make_val(meta_adv_ctrl$ci_hi)

values$fig2_meta_adv_p <- make_val(meta_adv_ctrl$p)
values$fig2_meta_dis_p <- make_val(meta_dis_ctrl$p)

values$p4_meta_dis_adv_p     <- make_val(meta_dis_adv$p)
values$p4_meta_dis_adv_d     <- make_val(meta_dis_adv$d, se = meta_dis_adv$se, p = meta_dis_adv$p)
values$p4_meta_dis_adv_ci_lo <- make_val(meta_dis_adv$ci_lo)
values$p4_meta_dis_adv_ci_hi <- make_val(meta_dis_adv$ci_hi)

values$p5_disc_dis_d_approx <- make_val(abs(meta_dis_ctrl$d))
values$p5_disc_adv_d_approx <- make_val(abs(meta_adv_ctrl$d))

# ==============================================================================
# 6. Effort-Reward Slope on Condition (Claim C3 First Stage)
# ==============================================================================
# Study 2: OLS of unstandardized effort-reward slope on condition
d_s2_slope <- workers_analytic %>% filter(study == 2L, !is.na(slope_raw))
row_flow[[length(row_flow) + 1L]] <- list(
  stage = "s2_slope_ols",
  dataset = "data/raw/combined data OSF.dta",
  n_rows = as.integer(nrow(d_s2_slope)),
  note = "Study 2 analytic sample with non-missing effort-reward slope"
)
fit_s2_slope <- lm(slope_raw ~ cond_f, data = d_s2_slope)
cs_s2_slope <- summary(fit_s2_slope)$coefficients
ci_s2_slope <- confint(fit_s2_slope)
df_s2_slope <- df.residual(fit_s2_slope)

values$p3_s2_slope_ctrl_mean <- make_val(cs_s2_slope["(Intercept)", "Estimate"],
                                         se = cs_s2_slope["(Intercept)", "Std. Error"])
values$p3_s2_slope_adv_df    <- make_val(df_s2_slope)
values$p3_s2_slope_adv_p     <- make_val(cs_s2_slope["cond_fAdvantage", "Pr(>|t|)"])
values$p3_s2_slope_adv_b     <- make_val(cs_s2_slope["cond_fAdvantage", "Estimate"],
                                         se = cs_s2_slope["cond_fAdvantage", "Std. Error"],
                                         p = cs_s2_slope["cond_fAdvantage", "Pr(>|t|)"])
values$p3_s2_slope_adv_ci_lo <- make_val(ci_s2_slope["cond_fAdvantage", 1])
values$p3_s2_slope_adv_ci_hi <- make_val(ci_s2_slope["cond_fAdvantage", 2])

values$p3_s2_slope_dis_df    <- make_val(df_s2_slope)
values$p3_s2_slope_dis_p     <- make_val(cs_s2_slope["cond_fDisadvantage", "Pr(>|t|)"])
values$p3_s2_slope_dis_b     <- make_val(cs_s2_slope["cond_fDisadvantage", "Estimate"],
                                         se = cs_s2_slope["cond_fDisadvantage", "Std. Error"],
                                         p = cs_s2_slope["cond_fDisadvantage", "Pr(>|t|)"])
values$p3_s2_slope_dis_ci_lo <- make_val(ci_s2_slope["cond_fDisadvantage", 1])
values$p3_s2_slope_dis_ci_hi <- make_val(ci_s2_slope["cond_fDisadvantage", 2])

# Studies 3-5 pooled: REML linear mixed model with study random intercept
d_s35_slope <- workers_analytic %>% filter(study %in% 3:5, !is.na(slope_raw))
row_flow[[length(row_flow) + 1L]] <- list(
  stage = "s35_slope_mixed",
  dataset = "data/raw/combined data OSF.dta",
  n_rows = as.integer(nrow(d_s35_slope)),
  note = "Studies 3-5 analytic sample with non-missing effort-reward slope (1 Study 5 case has NA slope)"
)
fit_s35_slope <- lmer(slope_raw ~ cond_f + (1 | study), data = d_s35_slope, REML = TRUE)
diag_s35_slope <- lmer_diagnostics(fit_s35_slope, "s35_slope_mixed")
cs_s35_slope <- summary(fit_s35_slope)$coefficients
df_s35_slope <- nrow(d_s35_slope) - nrow(cs_s35_slope) # residual fixed-effect df = N - p
t_crit_s35_slope <- qt(0.975, df = df_s35_slope)

b_s35_ctrl <- cs_s35_slope["(Intercept)", "Estimate"]
se_s35_ctrl <- cs_s35_slope["(Intercept)", "Std. Error"]

b_s35_adv <- cs_s35_slope["cond_fAdvantage", "Estimate"]
se_s35_adv <- cs_s35_slope["cond_fAdvantage", "Std. Error"]
p_s35_adv <- 2 * pt(-abs(b_s35_adv / se_s35_adv), df = df_s35_slope)

b_s35_dis <- cs_s35_slope["cond_fDisadvantage", "Estimate"]
se_s35_dis <- cs_s35_slope["cond_fDisadvantage", "Std. Error"]
p_s35_dis <- 2 * pt(-abs(b_s35_dis / se_s35_dis), df = df_s35_slope)

values$p3_s35_slope_ctrl_mean <- make_val(b_s35_ctrl, method = "optimizer", se = se_s35_ctrl, diagnostics = diag_s35_slope)
values$p3_s35_slope_adv_df    <- make_val(df_s35_slope, method = "optimizer", diagnostics = diag_s35_slope)
values$p3_s35_slope_adv_p     <- make_val(p_s35_adv, method = "optimizer", diagnostics = diag_s35_slope)
values$p3_s35_slope_adv_b     <- make_val(b_s35_adv, method = "optimizer", se = se_s35_adv, p = p_s35_adv, diagnostics = diag_s35_slope)
values$p3_s35_slope_adv_ci_lo <- make_val(b_s35_adv - t_crit_s35_slope * se_s35_adv, method = "optimizer", diagnostics = diag_s35_slope)
values$p3_s35_slope_adv_ci_hi <- make_val(b_s35_adv + t_crit_s35_slope * se_s35_adv, method = "optimizer", diagnostics = diag_s35_slope)
values$p3_s35_slope_adv_se    <- make_val(se_s35_adv, method = "optimizer", diagnostics = diag_s35_slope)

values$p3_s35_slope_dis_df    <- make_val(df_s35_slope, method = "optimizer", diagnostics = diag_s35_slope)
values$p3_s35_slope_dis_p     <- make_val(p_s35_dis, method = "optimizer", diagnostics = diag_s35_slope)
values$p3_s35_slope_dis_b     <- make_val(b_s35_dis, method = "optimizer", se = se_s35_dis, p = p_s35_dis, diagnostics = diag_s35_slope)
values$p3_s35_slope_dis_ci_lo <- make_val(b_s35_dis - t_crit_s35_slope * se_s35_dis, method = "optimizer", diagnostics = diag_s35_slope)
values$p3_s35_slope_dis_ci_hi <- make_val(b_s35_dis + t_crit_s35_slope * se_s35_dis, method = "optimizer", diagnostics = diag_s35_slope)

# ==============================================================================
# 7. Mediation Analysis (Claim C3: Slope -> Effort & KHB Decomposition)
# ==============================================================================
# 7a. Slope -> Effort path controlling for condition (full mediation model)
# Study 2 (tokens, OLS)
fit_med_s2 <- lm(z_effort ~ cond_f + z_slope, data = d_s2_slope)
cs_med_s2 <- summary(fit_med_s2)$coefficients
ci_med_s2 <- confint(fit_med_s2)
df_med_s2 <- df.residual(fit_med_s2)

values$p4_med_s2_slope_df    <- make_val(df_med_s2)
values$p4_med_s2_slope_p     <- make_val(cs_med_s2["z_slope", "Pr(>|t|)"])
values$p4_med_s2_slope_beta  <- make_val(cs_med_s2["z_slope", "Estimate"],
                                         se = cs_med_s2["z_slope", "Std. Error"],
                                         p = cs_med_s2["z_slope", "Pr(>|t|)"])
values$p4_med_s2_slope_ci_lo <- make_val(ci_med_s2["z_slope", 1])
values$p4_med_s2_slope_ci_hi <- make_val(ci_med_s2["z_slope", 2])

# Studies 3-5 pooled (log number searches, REML mixed model with study random intercept)
fit_med_s35 <- lmer(z_effort ~ cond_f + z_slope + (1 | study), data = d_s35_slope, REML = TRUE)
diag_med_s35 <- lmer_diagnostics(fit_med_s35, "s35_med_slope_mixed")
cs_med_s35 <- summary(fit_med_s35)$coefficients
df_med_s35 <- nrow(d_s35_slope) - nrow(cs_med_s35)
t_crit_med_s35 <- qt(0.975, df = df_med_s35)

b_med_s35 <- cs_med_s35["z_slope", "Estimate"]
se_med_s35 <- cs_med_s35["z_slope", "Std. Error"]
p_med_s35 <- 2 * pt(-abs(b_med_s35 / se_med_s35), df = df_med_s35)

values$p4_med_s35_slope_df    <- make_val(df_med_s35, method = "optimizer", diagnostics = diag_med_s35)
values$p4_med_s35_slope_p     <- make_val(p_med_s35, method = "optimizer", diagnostics = diag_med_s35)
values$p4_med_s35_slope_beta  <- make_val(b_med_s35, method = "optimizer", se = se_med_s35, p = p_med_s35, diagnostics = diag_med_s35)
values$p4_med_s35_slope_ci_lo <- make_val(b_med_s35 - t_crit_med_s35 * se_med_s35, method = "optimizer", diagnostics = diag_med_s35)
values$p4_med_s35_slope_ci_hi <- make_val(b_med_s35 + t_crit_med_s35 * se_med_s35, method = "optimizer", diagnostics = diag_med_s35)

# 7b. KHB OLS Mediation Decomposition (Studies 2-5 pooled, SI Table 15 & Fig. 3)
d_med_s25 <- workers_analytic %>%
  filter(study %in% 2:5, !is.na(z_effort), !is.na(z_slope), !is.na(cond_f))

row_flow[[length(row_flow) + 1L]] <- list(
  stage = "s25_khb_mediation",
  dataset = "data/raw/combined data OSF.dta",
  n_rows = as.integer(nrow(d_med_s25)),
  note = "Studies 2-5 complete cases on (cond, effort, effort-reward slope) for KHB OLS mediation"
)

# Auxiliary model: Z (mediator) on X (condition)
fit_khb_aux <- lm(z_slope ~ cond_f, data = d_med_s25)
d_med_s25$z_slope_resid <- resid(fit_khb_aux)

# Reduced model (total effect): Y on X (note: coefficients identical to Y ~ X + z_slope_resid)
fit_khb_red <- lm(z_effort ~ cond_f, data = d_med_s25)
# Full model (direct effect): Y on X + Z
fit_khb_full <- lm(z_effort ~ cond_f + z_slope, data = d_med_s25)

cs_aux  <- summary(fit_khb_aux)$coefficients
cs_red  <- summary(fit_khb_red)$coefficients
cs_full <- summary(fit_khb_full)$coefficients

khb_contrast <- function(term_name) {
  b_red  <- cs_red[term_name, "Estimate"]
  se_red <- cs_red[term_name, "Std. Error"]
  p_red  <- 2 * pnorm(-abs(b_red / se_red))

  b_full  <- cs_full[term_name, "Estimate"]
  se_full <- cs_full[term_name, "Std. Error"]
  p_full  <- 2 * pnorm(-abs(b_full / se_full))

  # Indirect effect (Difference = Reduced - Full = gamma * theta_k)
  gamma    <- cs_full["z_slope", "Estimate"]
  se_gamma <- cs_full["z_slope", "Std. Error"]
  theta    <- cs_aux[term_name, "Estimate"]
  se_theta <- cs_aux[term_name, "Std. Error"]

  b_diff  <- b_red - b_full
  # Sobel / KHB delta-method SE for linear OLS mediation
  se_diff <- sqrt((gamma^2) * (se_theta^2) + (theta^2) * (se_gamma^2))
  p_diff  <- 2 * pnorm(-abs(b_diff / se_diff))
  pct_med <- 100 * (b_diff / b_red)

  list(
    b_red = b_red, se_red = se_red, p_red = p_red,
    b_full = b_full, se_full = se_full, p_full = p_full,
    b_diff = b_diff, se_diff = se_diff, p_diff = p_diff,
    pct_med = pct_med
  )
}

khb_adv <- khb_contrast("cond_fAdvantage")
khb_dis <- khb_contrast("cond_fDisadvantage")

values$p4_med_adv_pct <- make_val(khb_adv$pct_med)
values$p4_med_dis_pct <- make_val(khb_dis$pct_med)

values$fig3_adv_reduced_p <- make_val(khb_adv$p_red)
values$fig3_adv_full_p    <- make_val(khb_adv$p_full)
values$fig3_dis_reduced_p <- make_val(khb_dis$p_red)
values$fig3_dis_full_p    <- make_val(khb_dis$p_full)
values$fig3_n             <- make_val(nrow(d_med_s25))

values$stab15_log_adv_reduced_b  <- make_val(khb_adv$b_red, se = khb_adv$se_red, p = khb_adv$p_red)
values$stab15_log_adv_reduced_se <- make_val(khb_adv$se_red)
values$stab15_log_adv_full_b     <- make_val(khb_adv$b_full, se = khb_adv$se_full, p = khb_adv$p_full)
values$stab15_log_adv_full_se    <- make_val(khb_adv$se_full)
values$stab15_log_adv_diff_b     <- make_val(khb_adv$b_diff, se = khb_adv$se_diff, p = khb_adv$p_diff)
values$stab15_log_adv_diff_se    <- make_val(khb_adv$se_diff)
values$stab15_log_adv_diff_p     <- make_val(khb_adv$p_diff)

values$stab15_log_dis_reduced_b  <- make_val(khb_dis$b_red, se = khb_dis$se_red, p = khb_dis$p_red)
values$stab15_log_dis_reduced_se <- make_val(khb_dis$se_red)
values$stab15_log_dis_full_b     <- make_val(khb_dis$b_full, se = khb_dis$se_full, p = khb_dis$p_full)
values$stab15_log_dis_full_se    <- make_val(khb_dis$se_full)
values$stab15_log_dis_diff_b     <- make_val(khb_dis$b_diff, se = khb_dis$se_diff, p = khb_dis$p_diff)
values$stab15_log_dis_diff_se    <- make_val(khb_dis$se_diff)
values$stab15_log_dis_diff_p     <- make_val(khb_dis$p_diff)

# ==============================================================================
# 8. Study 6 Manager Survey (Claim C4) & Study 4 Stimulus Percentage
# ==============================================================================
run_s6_ttest <- function(x) {
  x <- x[!is.na(x)]
  tt <- t.test(x, mu = 0, alternative = "two.sided")
  list(
    n = length(x),
    df = unname(tt$parameter),
    mean = unname(tt$estimate),
    se = sd(x) / sqrt(length(x)),
    p = unname(tt$p.value),
    ci_lo = unname(tt$conf.int[1]),
    ci_hi = unname(tt$conf.int[2])
  )
}

tt_warmth <- run_s6_ttest(managers$warmth_c)
tt_comp   <- run_s6_ttest(managers$comp_c)
tt_hire   <- run_s6_ttest(managers$hire_c)
tt_work   <- run_s6_ttest(managers$workwith_c)
tt_prom   <- run_s6_ttest(managers$promote_c)
tt_wo     <- run_s6_ttest(managers$workoutcomes_c)

export_s6_block <- function(prefix, res) {
  values[[paste0(prefix, "_df")]]    <<- make_val(res$df)
  values[[paste0(prefix, "_p")]]     <<- make_val(res$p)
  values[[paste0(prefix, "_b")]]     <<- make_val(res$mean, se = res$se, p = res$p)
  values[[paste0(prefix, "_ci_lo")]] <<- make_val(res$ci_lo)
  values[[paste0(prefix, "_ci_hi")]] <<- make_val(res$ci_hi)
}

export_s6_block("p5_s6_warmth", tt_warmth)
export_s6_block("p5_s6_competence", tt_comp)
export_s6_block("p5_s6_hire", tt_hire)
export_s6_block("p5_s6_workwith", tt_work)
export_s6_block("p5_s6_promote", tt_prom)

values$fig4_warmth_p            <- make_val(tt_warmth$p)
values$fig4_competence_p        <- make_val(tt_comp$p)
values$fig4_workoutcomes_p      <- make_val(tt_wo$p)
values$stab25_workoutcomes_mean <- make_val(tt_wo$mean, se = tt_wo$se, p = tt_wo$p)
values$stab25_workoutcomes_se   <- make_val(tt_wo$se)

# Study 6 stimulus percentage from Study 4 advantaged vs disadvantaged raw numbersearches:
# 100 * (mean_adv - mean_dis) / mean_dis ("advantaged put in X% more work than disadvantaged")
d_s4 <- workers_analytic %>% filter(study == 4L)
mean_s4_adv <- mean(d_s4$numbersearches[d_s4$cond_f == "Advantage"], na.rm = TRUE)
mean_s4_dis <- mean(d_s4$numbersearches[d_s4$cond_f == "Disadvantage"], na.rm = TRUE)
s4_stim_pct <- 100 * (mean_s4_adv - mean_s4_dis) / mean_s4_dis

values$p5_s6_stim_pct <- make_val(s4_stim_pct)
values$p8_s6_stim_pct <- make_val(s4_stim_pct)

# ==============================================================================
# 9. Validate Completeness Against intake/targets.yaml and Export JSON
# ==============================================================================
targets_lines <- readLines("intake/targets.yaml", warn = FALSE)
target_matches <- regmatches(targets_lines, regexec("^  ([a-zA-Z0-9_]+):\\s*$", targets_lines))
expected_ids <- vapply(target_matches, function(m) if (length(m) >= 2L) m[2] else NA_character_, character(1))
expected_ids <- expected_ids[!is.na(expected_ids)]

missing_ids <- setdiff(expected_ids, names(values))
extra_ids   <- setdiff(names(values), expected_ids)
if (length(missing_ids) > 0L || length(extra_ids) > 0L) {
  stop(sprintf(
    "Target mismatch! Missing (%d): %s | Extra (%d): %s",
    length(missing_ids), paste(missing_ids, collapse = ", "),
    length(extra_ids), paste(extra_ids, collapse = ", ")
  ))
}

# Reorder values to match intake/targets.yaml order
values <- values[expected_ids]

output <- list(
  values = values,
  row_flow = row_flow,
  warnings = as.list(warnings_log),
  environment = list(
    r_version = as.character(getRversion()),
    platform = R.version$platform,
    seed = SEED,
    packages = list(
      haven = as.character(packageVersion("haven")),
      dplyr = as.character(packageVersion("dplyr")),
      lme4 = as.character(packageVersion("lme4")),
      jsonlite = as.character(packageVersion("jsonlite"))
    )
  )
)

dir.create("results", showWarnings = FALSE, recursive = TRUE)
write_json(
  output,
  path = "results/repro_recode.json",
  auto_unbox = TRUE,
  null = "null",
  na = "null",
  digits = NA,
  pretty = TRUE
)

cat(sprintf("Wrote results/repro_recode.json with %d targets (%d computable, %d unavailable).\n",
            length(values),
            sum(vapply(values, function(x) !is.null(x$value), logical(1))),
            sum(vapply(values, function(x) is.null(x$value), logical(1)))))
if (length(warnings_log) > 0L) {
  cat("Warnings recorded:\n")
  for (w in warnings_log) cat(" -", w, "\n")
}
