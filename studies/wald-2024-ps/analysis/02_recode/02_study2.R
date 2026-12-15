#!/usr/bin/env Rscript
# Independent Methods-only recode: Study 2 (Preregistered Experiment)

suppressPackageStartupMessages({
  library(car)
  library(emmeans)
  library(effsize)
  library(psych)
  library(lavaan)
  library(readr)
})

dir.create("analysis/02_recode/checkpoints", recursive = TRUE, showWarnings = FALSE)

# 1. Load cleaned analytic dataset and inspect raw Qualtrics export for row flow
s2 <- read.csv("data/raw/gender_study2_cleaned_data.csv", stringsAsFactors = FALSE)

raw_headers <- names(readr::read_csv("data/raw/gender_study2_raw_data.csv", n_max = 0, show_col_types = FALSE))
s2_raw <- readr::read_csv("data/raw/gender_study2_raw_data.csv", skip = 3,
                          col_names = raw_headers, show_col_types = FALSE)

# Verifiable raw -> cleaned breakdown
n_raw_total <- nrow(s2_raw)
n_raw_nonbinary <- sum(s2_raw$male == 2 | is.na(s2_raw$male))
n_raw_in_cleaned <- sum(s2$ResponseId %in% s2_raw$ResponseId)

# 2. Variable coding per Methods text (p. 1299-1300)
# Gender: 1 = female, 0 = male
s2$female <- ifelse(s2$male == "female", 1L, ifelse(s2$male == "male", 0L, NA_integer_))
stopifnot(!anyNA(s2$female))

# Factor versions:
# gender_f levels = c("0", "1") -> "0" = male (ref), "1" = female
# cond_f levels = c("high", "low") -> alphabetical ("high" ref in treatment coding)
s2$gender_f <- factor(s2$female, levels = c(0L, 1L), labels = c("male", "female"))
s2$cond_f   <- factor(s2$condition, levels = c("high", "low"))

# Focal contrast dummy: 1 = low-experience women, 0 = other three cells
s2$low_fem_dummy <- as.integer(s2$condition == "low" & s2$female == 1L)
stopifnot(identical(s2$low_fem_dummy, as.integer(s2$condition_dummy)))

# Recompute composites from constituent items (and verify against cleaned columns)
self_items  <- c("self_qualified", "self_competent", "self_skills", "self_succeed")
other_items <- c("other_qualified", "other_competent", "other_skills", "other_succeed", "other_likelihood")

s2$self_composite  <- rowMeans(s2[, self_items])
s2$other_composite <- rowMeans(s2[, other_items])
stopifnot(max(abs(s2$self_composite - s2$self_comp)) < 1e-8)
stopifnot(max(abs(s2$other_composite - s2$other_comp_5)) < 1e-8)

# 3. Sample counts and demographics
s2_n_final    <- nrow(s2)
s2_pct_female <- 100 * mean(s2$female == 1L)
ta3_n_low     <- sum(s2$condition == "low")
ta3_n_high    <- sum(s2$condition == "high")

# 4. Reliabilities (raw Cronbach's alpha)
alpha_other <- unname(psych::alpha(s2[, other_items])$total$raw_alpha)
alpha_self  <- unname(psych::alpha(s2[, self_items])$total$raw_alpha)

# Helper for Type III 2x2 ANOVA + emmeans simple effects + Welch focal contrast
analyze_continuous_dv <- function(df, dv_name) {
  y <- df[[dv_name]]

  # Pooled condition descriptives
  m_high  <- mean(y[df$condition == "high"])
  sd_high <- sd(y[df$condition == "high"])
  m_low   <- mean(y[df$condition == "low"])
  sd_low  <- sd(y[df$condition == "low"])

  # Cell descriptives
  m_lowF  <- mean(y[df$condition == "low"  & df$female == 1L])
  sd_lowF <- sd(y[df$condition == "low"  & df$female == 1L])
  m_lowM  <- mean(y[df$condition == "low"  & df$female == 0L])
  sd_lowM <- sd(y[df$condition == "low"  & df$female == 0L])
  m_highF  <- mean(y[df$condition == "high" & df$female == 1L])
  sd_highF <- sd(y[df$condition == "high" & df$female == 1L])
  m_highM  <- mean(y[df$condition == "high" & df$female == 0L])
  sd_highM <- sd(y[df$condition == "high" & df$female == 0L])

  # Two-way ANOVA with Type III SS (sum-to-zero contrasts)
  old_contr <- options(contrasts = c("contr.sum", "contr.poly"))
  on.exit(options(old_contr), add = TRUE)
  fit_lm <- lm(reformulate("cond_f * gender_f", response = dv_name), data = df)
  aov3 <- car::Anova(fit_lm, type = 3)

  ss_resid <- aov3["Residuals", "Sum Sq"]
  df_resid <- aov3["Residuals", "Df"]

  get_aov_row <- function(row_name) {
    ss <- aov3[row_name, "Sum Sq"]
    df1 <- aov3[row_name, "Df"]
    fval <- aov3[row_name, "F value"]
    pval <- aov3[row_name, "Pr(>F)"]
    eta_p2 <- ss / (ss + ss_resid)
    list(df1 = df1, df2 = df_resid, f = fval, p = pval, eta_p2 = eta_p2)
  }

  aov_exp    <- get_aov_row("cond_f")
  aov_gender <- get_aov_row("gender_f")
  aov_int    <- get_aov_row("cond_f:gender_f")

  # Simple effects via emmeans (unadjusted, df = N - 4, Cohen's d using model residual sigma)
  emm_g <- emmeans::emmeans(fit_lm, ~ gender_f | cond_f)
  pairs_g <- as.data.frame(pairs(emm_g, adjust = "none"))
  eff_g   <- as.data.frame(emmeans::eff_size(emm_g, sigma = sigma(fit_lm), edf = df.residual(fit_lm)))
  # pairs_g rows correspond to cond_f = "high" and "low", contrast = "male - female"

  g_low_idx  <- which(pairs_g$cond_f == "low")
  g_high_idx <- which(pairs_g$cond_f == "high")

  low_gdiff <- list(
    df = pairs_g$df[g_low_idx],
    t  = pairs_g$t.ratio[g_low_idx],
    p  = pairs_g$p.value[g_low_idx],
    d  = eff_g$effect.size[which(eff_g$cond_f == "low")]
  )
  high_gdiff <- list(
    df = pairs_g$df[g_high_idx],
    t  = pairs_g$t.ratio[g_high_idx],
    p  = pairs_g$p.value[g_high_idx],
    d  = eff_g$effect.size[which(eff_g$cond_f == "high")]
  )

  emm_c <- emmeans::emmeans(fit_lm, ~ cond_f | gender_f)
  pairs_c <- as.data.frame(pairs(emm_c, adjust = "none"))
  eff_c   <- as.data.frame(emmeans::eff_size(emm_c, sigma = sigma(fit_lm), edf = df.residual(fit_lm)))
  # pairs_c rows correspond to gender_f = "male" and "female", contrast = "high - low"

  c_fem_idx  <- which(pairs_c$gender_f == "female")
  c_male_idx <- which(pairs_c$gender_f == "male")

  expF <- list(
    df = pairs_c$df[c_fem_idx],
    t  = pairs_c$t.ratio[c_fem_idx],
    p  = pairs_c$p.value[c_fem_idx],
    d  = eff_c$effect.size[which(eff_c$gender_f == "female")]
  )
  expM <- list(
    df = pairs_c$df[c_male_idx],
    t  = pairs_c$t.ratio[c_male_idx],
    p  = pairs_c$p.value[c_male_idx],
    d  = eff_c$effect.size[which(eff_c$gender_f == "male")]
  )

  # Focal contrast: low-experience women (1) vs other three cells pooled (0)
  y_lowF <- y[df$low_fem_dummy == 1L]
  y_rest <- y[df$low_fem_dummy == 0L]
  tt_con <- t.test(y_rest, y_lowF, var.equal = FALSE) # group 0 minus group 1
  d_con  <- unname(effsize::cohen.d(y_rest, y_lowF, pooled = TRUE)$estimate)

  con <- list(
    lowF_m  = mean(y_lowF),
    lowF_sd = sd(y_lowF),
    rest_m  = mean(y_rest),
    rest_sd = sd(y_rest),
    df      = unname(tt_con$parameter),
    t       = unname(tt_con$statistic),
    p       = unname(tt_con$p.value),
    d       = d_con
  )

  list(
    high_m = m_high, high_sd = sd_high, low_m = m_low, low_sd = sd_low,
    lowF_m = m_lowF, lowF_sd = sd_lowF, lowM_m = m_lowM, lowM_sd = sd_lowM,
    highF_m = m_highF, highF_sd = sd_highF, highM_m = m_highM, highM_sd = sd_highM,
    aov_exp = aov_exp, aov_gender = aov_gender, aov_int = aov_int,
    low_gdiff = low_gdiff, high_gdiff = high_gdiff, expF = expF, expM = expM,
    con = con
  )
}

# 5. Continuous DVs: run_likelihood, other_composite (5-item), self_composite (4-item)
res_c <- analyze_continuous_dv(s2, "run_likelihood")
res_o <- analyze_continuous_dv(s2, "other_composite")
res_s <- analyze_continuous_dv(s2, "self_composite")

# 6. Binary DV: choice (logistic regression with R default treatment coding)
options(contrasts = c("contr.treatment", "contr.poly"))
fit_bin <- glm(choice ~ cond_f * gender_f, data = s2, family = binomial(link = "logit"))
stopifnot(isTRUE(fit_bin$converged))
sm_bin <- summary(fit_bin)$coefficients

b_exp    <- sm_bin["cond_flow", ]
b_gender <- sm_bin["gender_ffemale", ]
b_int    <- sm_bin["cond_flow:gender_ffemale", ]

# Cell percentages (0-100 scale)
s2b_lowF_pct  <- 100 * mean(s2$choice[s2$condition == "low"  & s2$female == 1L])
s2b_lowM_pct  <- 100 * mean(s2$choice[s2$condition == "low"  & s2$female == 0L])
s2b_highF_pct <- 100 * mean(s2$choice[s2$condition == "high" & s2$female == 1L])
s2b_highM_pct <- 100 * mean(s2$choice[s2$condition == "high" & s2$female == 0L])

# Binary simple effects via emmeans on link (log-odds) scale
emm_bg <- as.data.frame(pairs(emmeans::emmeans(fit_bin, ~ gender_f | cond_f), adjust = "none"))
emm_bc <- as.data.frame(pairs(emmeans::emmeans(fit_bin, ~ cond_f | gender_f), adjust = "none"))

bg_low_idx  <- which(emm_bg$cond_f == "low")
bg_high_idx <- which(emm_bg$cond_f == "high")
bc_fem_idx  <- which(emm_bc$gender_f == "female")
bc_male_idx <- which(emm_bc$gender_f == "male")

# Binary focal contrast: logistic regression on low_fem_dummy (1 = low-exp women, 0 = rest)
fit_bin_con <- glm(choice ~ low_fem_dummy, data = s2, family = binomial(link = "logit"))
stopifnot(isTRUE(fit_bin_con$converged))
sm_bin_con <- summary(fit_bin_con)$coefficients["low_fem_dummy", ]

# 7. Simultaneous mediation model in lavaan with 5,000 bootstraps (fixed seed)
med_seed <- 20260401L
n_boot <- 5000L

med_model <- '
  self_composite ~ a1 * low_fem_dummy
  other_composite ~ a2 * low_fem_dummy
  choice ~ c * low_fem_dummy + b1 * self_composite + b2 * other_composite
  self_composite ~~ other_composite
  ind_self := a1 * b1
  ind_other := a2 * b2
'

warnings_s2 <- character()
set.seed(med_seed)
fit_med <- withCallingHandlers(
  lavaan::sem(med_model, data = s2, se = "bootstrap", bootstrap = n_boot),
  warning = function(w) {
    warnings_s2 <<- c(warnings_s2, paste0("Study 2 lavaan: ", conditionMessage(w)))
    invokeRestart("muffleWarning")
  }
)

med_converged <- lavaan::lavInspect(fit_med, "converged")
boot_mat <- lavaan::lavInspect(fit_med, "boot")
n_boot_converged <- nrow(boot_mat)
n_boot_failed <- as.integer(n_boot - n_boot_converged)

# Save bootstrap checkpoint
saveRDS(
  list(
    seed = med_seed,
    n_boot = n_boot,
    fit = fit_med,
    boot_mat = boot_mat,
    converged = med_converged,
    n_boot_converged = n_boot_converged,
    n_boot_failed = n_boot_failed
  ),
  "analysis/02_recode/checkpoints/study2_mediation_boot.rds"
)

pe <- lavaan::parameterEstimates(fit_med, ci = TRUE, level = 0.95, boot.ci.type = "perc")
row_self  <- pe[pe$label == "ind_self", ]
row_other <- pe[pe$label == "ind_other", ]

# Compute exact Monte Carlo Standard Errors (MCSE) from the bootstrap replicates
boot_self  <- boot_mat[, "a1"] * boot_mat[, "b1"]
boot_other <- boot_mat[, "a2"] * boot_mat[, "b2"]

compute_boot_mcse <- function(draws, est) {
  B <- length(draws)
  # Quantile MCSE via Gaussian kernel density at sample quantiles (0.025, 0.975)
  q_lo <- unname(quantile(draws, probs = 0.025, type = 7))
  q_hi <- unname(quantile(draws, probs = 0.975, type = 7))
  kde <- stats::density(draws)
  f_lo <- stats::approx(kde$x, kde$y, xout = q_lo)$y
  f_hi <- stats::approx(kde$x, kde$y, xout = q_hi)$y
  mcse_ci_lo <- sqrt(0.025 * 0.975 / (B * f_lo^2))
  mcse_ci_hi <- sqrt(0.975 * 0.025 / (B * f_hi^2))

  # Leave-one-out jackknife over the B bootstrap draws for se_boot, z, and p
  S1 <- sum(draws)
  S2 <- sum(draws^2)
  m_loo <- (S1 - draws) / (B - 1)
  v_loo <- ((S2 - draws^2) - (B - 1) * m_loo^2) / (B - 2)
  se_loo <- sqrt(pmax(v_loo, .Machine$double.eps))
  z_loo <- est / se_loo
  p_loo <- 2 * pnorm(-abs(z_loo))

  jk_se <- function(v) sqrt(((B - 1) / B) * sum((v - mean(v))^2))
  list(
    se_boot = sd(draws),
    q_lo = q_lo,
    q_hi = q_hi,
    mcse_se = jk_se(se_loo),
    mcse_ci_lo = mcse_ci_lo,
    mcse_ci_hi = mcse_ci_hi,
    mcse_z = jk_se(z_loo),
    mcse_p = jk_se(p_loo)
  )
}

mcse_self  <- compute_boot_mcse(boot_self,  row_self$est)
mcse_other <- compute_boot_mcse(boot_other, row_other$est)

med_diag <- list(
  converged = isTRUE(med_converged) && (n_boot_failed == 0L),
  seed = med_seed,
  n_boot_requested = n_boot,
  n_boot_converged = n_boot_converged,
  n_boot_failed = n_boot_failed,
  boot_ci_type = "perc"
)

# 8. Assemble Study 2 target entries
mk_entry <- function(val, method = "closed_form", extra = list()) {
  c(list(value = unname(val), method = method), extra)
}

s2_values <- list(
  # Sample & Table A3
  s2_n_final    = mk_entry(s2_n_final, "closed_form"),
  s2_pct_female = mk_entry(s2_pct_female, "closed_form"),
  ta3_n_low     = mk_entry(ta3_n_low, "closed_form"),
  ta3_n_high    = mk_entry(ta3_n_high, "closed_form"),

  # Continuous DV: run_likelihood
  s2c_high_m        = mk_entry(res_c$high_m),
  s2c_high_sd       = mk_entry(res_c$high_sd),
  s2c_low_m         = mk_entry(res_c$low_m),
  s2c_low_sd        = mk_entry(res_c$low_sd),
  s2c_exp_f         = mk_entry(res_c$aov_exp$f),
  s2c_exp_p         = mk_entry(res_c$aov_exp$p),
  s2c_exp_eta       = mk_entry(res_c$aov_exp$eta_p2),
  s2c_gender_f      = mk_entry(res_c$aov_gender$f),
  s2c_gender_p      = mk_entry(res_c$aov_gender$p),
  s2c_gender_eta    = mk_entry(res_c$aov_gender$eta_p2),
  s2c_int_df1       = mk_entry(res_c$aov_int$df1),
  s2c_int_df2       = mk_entry(res_c$aov_int$df2),
  s2c_int_f         = mk_entry(res_c$aov_int$f),
  s2c_int_p         = mk_entry(res_c$aov_int$p),
  s2c_int_eta       = mk_entry(res_c$aov_int$eta_p2),
  s2c_lowF_m        = mk_entry(res_c$lowF_m),
  s2c_lowF_sd       = mk_entry(res_c$lowF_sd),
  s2c_lowM_m        = mk_entry(res_c$lowM_m),
  s2c_lowM_sd       = mk_entry(res_c$lowM_sd),
  s2c_low_gdiff_df  = mk_entry(res_c$low_gdiff$df),
  s2c_low_gdiff_t   = mk_entry(res_c$low_gdiff$t),
  s2c_low_gdiff_p   = mk_entry(res_c$low_gdiff$p),
  s2c_low_gdiff_d   = mk_entry(res_c$low_gdiff$d),
  s2c_highF_m       = mk_entry(res_c$highF_m),
  s2c_highF_sd      = mk_entry(res_c$highF_sd),
  s2c_highM_m       = mk_entry(res_c$highM_m),
  s2c_highM_sd      = mk_entry(res_c$highM_sd),
  s2c_high_gdiff_df = mk_entry(res_c$high_gdiff$df),
  s2c_high_gdiff_t  = mk_entry(res_c$high_gdiff$t),
  s2c_high_gdiff_p  = mk_entry(res_c$high_gdiff$p),
  s2c_high_gdiff_d  = mk_entry(res_c$high_gdiff$d),
  s2c_expF_df       = mk_entry(res_c$expF$df),
  s2c_expF_t        = mk_entry(res_c$expF$t),
  s2c_expF_p        = mk_entry(res_c$expF$p),
  s2c_expF_d        = mk_entry(res_c$expF$d),
  s2c_expM_df       = mk_entry(res_c$expM$df),
  s2c_expM_t        = mk_entry(res_c$expM$t),
  s2c_expM_p        = mk_entry(res_c$expM$p),
  s2c_expM_d        = mk_entry(res_c$expM$d),
  s2c_con_lowF_m    = mk_entry(res_c$con$lowF_m),
  s2c_con_lowF_sd   = mk_entry(res_c$con$lowF_sd),
  s2c_con_rest_m    = mk_entry(res_c$con$rest_m),
  s2c_con_rest_sd   = mk_entry(res_c$con$rest_sd),
  s2c_con_df        = mk_entry(res_c$con$df),
  s2c_con_t         = mk_entry(res_c$con$t),
  s2c_con_p         = mk_entry(res_c$con$p),
  s2c_con_d         = mk_entry(res_c$con$d),

  # Binary DV: choice
  s2b_exp_b        = mk_entry(b_exp["Estimate"], "iterative", list(se = unname(b_exp["Std. Error"]), p = unname(b_exp["Pr(>|z|)"]))),
  s2b_exp_z        = mk_entry(b_exp["z value"], "iterative"),
  s2b_exp_p        = mk_entry(b_exp["Pr(>|z|)"], "iterative"),
  s2b_gender_b     = mk_entry(b_gender["Estimate"], "iterative", list(se = unname(b_gender["Std. Error"]), p = unname(b_gender["Pr(>|z|)"]))),
  s2b_gender_z     = mk_entry(b_gender["z value"], "iterative"),
  s2b_gender_p     = mk_entry(b_gender["Pr(>|z|)"], "iterative"),
  s2b_int_b        = mk_entry(b_int["Estimate"], "iterative", list(se = unname(b_int["Std. Error"]), p = unname(b_int["Pr(>|z|)"]))),
  s2b_int_z        = mk_entry(b_int["z value"], "iterative"),
  s2b_int_p        = mk_entry(b_int["Pr(>|z|)"], "iterative"),
  s2b_lowF_pct     = mk_entry(s2b_lowF_pct, "closed_form"),
  s2b_lowM_pct     = mk_entry(s2b_lowM_pct, "closed_form"),
  s2b_low_gdiff_z  = mk_entry(emm_bg$z.ratio[bg_low_idx], "iterative"),
  s2b_low_gdiff_p  = mk_entry(emm_bg$p.value[bg_low_idx], "iterative"),
  s2b_highF_pct    = mk_entry(s2b_highF_pct, "closed_form"),
  s2b_highM_pct    = mk_entry(s2b_highM_pct, "closed_form"),
  s2b_high_gdiff_z = mk_entry(emm_bg$z.ratio[bg_high_idx], "iterative"),
  s2b_high_gdiff_p = mk_entry(emm_bg$p.value[bg_high_idx], "iterative"),
  s2b_expF_z       = mk_entry(emm_bc$z.ratio[bc_fem_idx], "iterative"),
  s2b_expF_p       = mk_entry(emm_bc$p.value[bc_fem_idx], "iterative"),
  s2b_expM_z       = mk_entry(emm_bc$z.ratio[bc_male_idx], "iterative"),
  s2b_expM_p       = mk_entry(emm_bc$p.value[bc_male_idx], "iterative"),
  s2b_con_b        = mk_entry(sm_bin_con["Estimate"], "iterative", list(se = unname(sm_bin_con["Std. Error"]), p = unname(sm_bin_con["Pr(>|z|)"]))),
  s2b_con_z        = mk_entry(sm_bin_con["z value"], "iterative"),
  s2b_con_p        = mk_entry(sm_bin_con["Pr(>|z|)"], "iterative"),

  # Reliabilities
  s2_alpha_other = mk_entry(alpha_other, "closed_form"),
  s2_alpha_self  = mk_entry(alpha_self, "closed_form"),

  # Others'-expectations composite (5 items)
  s2o_exp_f         = mk_entry(res_o$aov_exp$f),
  s2o_exp_p         = mk_entry(res_o$aov_exp$p),
  s2o_exp_eta       = mk_entry(res_o$aov_exp$eta_p2),
  s2o_gender_f      = mk_entry(res_o$aov_gender$f),
  s2o_gender_p      = mk_entry(res_o$aov_gender$p),
  s2o_int_df1       = mk_entry(res_o$aov_int$df1),
  s2o_int_df2       = mk_entry(res_o$aov_int$df2),
  s2o_int_f         = mk_entry(res_o$aov_int$f),
  s2o_int_p         = mk_entry(res_o$aov_int$p),
  s2o_int_eta       = mk_entry(res_o$aov_int$eta_p2),
  s2o_low_gdiff_df  = mk_entry(res_o$low_gdiff$df),
  s2o_low_gdiff_t   = mk_entry(res_o$low_gdiff$t),
  s2o_low_gdiff_p   = mk_entry(res_o$low_gdiff$p),
  s2o_low_gdiff_d   = mk_entry(res_o$low_gdiff$d),
  s2o_high_gdiff_df = mk_entry(res_o$high_gdiff$df),
  s2o_high_gdiff_t  = mk_entry(res_o$high_gdiff$t),
  s2o_high_gdiff_p  = mk_entry(res_o$high_gdiff$p),
  s2o_high_gdiff_d  = mk_entry(res_o$high_gdiff$d),
  s2o_con_lowF_m    = mk_entry(res_o$con$lowF_m),
  s2o_con_lowF_sd   = mk_entry(res_o$con$lowF_sd),
  s2o_con_rest_m    = mk_entry(res_o$con$rest_m),
  s2o_con_rest_sd   = mk_entry(res_o$con$rest_sd),
  s2o_con_df        = mk_entry(res_o$con$df),
  s2o_con_t         = mk_entry(res_o$con$t),
  s2o_con_p         = mk_entry(res_o$con$p),
  s2o_con_d         = mk_entry(res_o$con$d),

  # Self-expectations composite (4 items)
  s2s_exp_f         = mk_entry(res_s$aov_exp$f),
  s2s_exp_p         = mk_entry(res_s$aov_exp$p),
  s2s_exp_eta       = mk_entry(res_s$aov_exp$eta_p2),
  s2s_gender_f      = mk_entry(res_s$aov_gender$f),
  s2s_gender_p      = mk_entry(res_s$aov_gender$p),
  s2s_int_df1       = mk_entry(res_s$aov_int$df1),
  s2s_int_df2       = mk_entry(res_s$aov_int$df2),
  s2s_int_f         = mk_entry(res_s$aov_int$f),
  s2s_int_p         = mk_entry(res_s$aov_int$p),
  s2s_int_eta       = mk_entry(res_s$aov_int$eta_p2),
  s2s_lowF_m        = mk_entry(res_s$lowF_m),
  s2s_lowF_sd       = mk_entry(res_s$lowF_sd),
  s2s_lowM_m        = mk_entry(res_s$lowM_m),
  s2s_lowM_sd       = mk_entry(res_s$lowM_sd),
  s2s_low_gdiff_df  = mk_entry(res_s$low_gdiff$df),
  s2s_low_gdiff_t   = mk_entry(res_s$low_gdiff$t),
  s2s_low_gdiff_p   = mk_entry(res_s$low_gdiff$p),
  s2s_low_gdiff_d   = mk_entry(res_s$low_gdiff$d),
  s2s_highF_m       = mk_entry(res_s$highF_m),
  s2s_highF_sd      = mk_entry(res_s$highF_sd),
  s2s_highM_m       = mk_entry(res_s$highM_m),
  s2s_highM_sd      = mk_entry(res_s$highM_sd),
  s2s_high_gdiff_df = mk_entry(res_s$high_gdiff$df),
  s2s_high_gdiff_t  = mk_entry(res_s$high_gdiff$t),
  s2s_high_gdiff_p  = mk_entry(res_s$high_gdiff$p),
  s2s_high_gdiff_d  = mk_entry(res_s$high_gdiff$d),
  s2s_con_lowF_m    = mk_entry(res_s$con$lowF_m),
  s2s_con_lowF_sd   = mk_entry(res_s$con$lowF_sd),
  s2s_con_rest_m    = mk_entry(res_s$con$rest_m),
  s2s_con_rest_sd   = mk_entry(res_s$con$rest_sd),
  s2s_con_df        = mk_entry(res_s$con$df),
  s2s_con_t         = mk_entry(res_s$con$t),
  s2s_con_p         = mk_entry(res_s$con$p),
  s2s_con_d         = mk_entry(res_s$con$d),

  # Simultaneous mediation (lavaan ML + 5,000 bootstraps)
  s2m_nboot        = mk_entry(n_boot, "closed_form"),
  s2m_self_b       = mk_entry(row_self$est, "iterative", list(se = row_self$se, p = row_self$pvalue)),
  s2m_self_ci_lo   = mk_entry(row_self$ci.lower, "bootstrap", list(mcse = mcse_self$mcse_ci_lo, diagnostics = med_diag)),
  s2m_self_ci_hi   = mk_entry(row_self$ci.upper, "bootstrap", list(mcse = mcse_self$mcse_ci_hi, diagnostics = med_diag)),
  s2m_self_z       = mk_entry(row_self$z, "bootstrap", list(mcse = mcse_self$mcse_z, diagnostics = med_diag)),
  s2m_self_p       = mk_entry(row_self$pvalue, "bootstrap", list(mcse = mcse_self$mcse_p, diagnostics = med_diag)),
  s2m_other_b      = mk_entry(row_other$est, "iterative", list(se = row_other$se, p = row_other$pvalue)),
  s2m_other_ci_lo  = mk_entry(row_other$ci.lower, "bootstrap", list(mcse = mcse_other$mcse_ci_lo, diagnostics = med_diag)),
  s2m_other_ci_hi  = mk_entry(row_other$ci.upper, "bootstrap", list(mcse = mcse_other$mcse_ci_hi, diagnostics = med_diag)),
  s2m_other_z      = mk_entry(row_other$z, "bootstrap", list(mcse = mcse_other$mcse_z, diagnostics = med_diag)),
  s2m_other_p      = mk_entry(row_other$pvalue, "bootstrap", list(mcse = mcse_other$mcse_p, diagnostics = med_diag))
)

s2_row_flow <- list(
  list(study = "Study 2", stage = "raw_qualtrics_responses", n_rows = n_raw_total,
       note = "Rows in data/raw/gender_study2_raw_data.csv after 3 Qualtrics metadata rows"),
  list(study = "Study 2", stage = "raw_nonbinary_or_missing_gender", n_rows = n_raw_nonbinary,
       note = "Raw rows with non-binary or missing gender (male == 2 or NA)"),
  list(study = "Study 2", stage = "analytic_cleaned_sample", n_rows = s2_n_final,
       n_low = ta3_n_low, n_high = ta3_n_high,
       n_overlap_with_raw_by_ResponseId = n_raw_in_cleaned,
       note = "Released cleaned analytic sample data/raw/gender_study2_cleaned_data.csv (all 413 ResponseIds match raw export; IP duplicate and free-text screens are non-verifiable due to redaction)")
)

res_s2 <- list(
  values = s2_values,
  row_flow = s2_row_flow,
  warnings = warnings_s2,
  diagnostics = list(
    mediation = med_diag,
    mcse_self = mcse_self,
    mcse_other = mcse_other,
    lavaan_pe = pe
  )
)

saveRDS(res_s2, "analysis/02_recode/checkpoints/study2_results.rds")
cat("Study 2 complete:", length(s2_values), "targets saved to checkpoints/study2_results.rds\n")
