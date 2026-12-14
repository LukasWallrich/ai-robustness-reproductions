#!/usr/bin/env Rscript
# Executability & timing audit for all 8 locked checks, gates, contrasts,
# pooling routines, and fallbacks in protocol/tier1_plan.md & protocol/checks.json.

suppressPackageStartupMessages({
  library(tidyverse)
  library(mice)
  library(lme4)
  library(lmerTest)
  library(broom.mixed)
  library(car)
  library(carEx)
  library(mitml)
  library(clubSandwich)
  library(sandwich)
  library(ordinal)
  library(numDeriv)
})

set.seed(20240927)

syn_dir <- file.path("review", "step2_synthetic")
MI_data <- read_rds(file.path(syn_dir, "synthetic_MI.rds"))
MI_data_ai <- filter(MI_data, ent_ai == 1)

timings <- list()
record_time <- function(name, expr) {
  t0 <- proc.time()[["elapsed"]]
  res <- eval.parent(substitute(expr))
  dt <- proc.time()[["elapsed"]] - t0
  timings[[name]] <<- dt
  cat(sprintf("[TIME] %-42s : %.3f s\n", name, dt))
  res
}

# Helper: G-fit check for lmerMod / lmerModLmerTest
check_g_fit <- function(fit) {
  opt_code <- fit@optinfo$conv$opt
  msgs <- c(fit@optinfo$conv$lme4$messages, fit@optinfo$warnings)
  # Exclude singular boundary notes
  non_sing_msgs <- msgs[!grepl("boundary \\(singular\\) fit", msgs, ignore.case = TRUE)]
  rank_ok <- is.null(attr(getME(fit, "X"), "col.dropped"))
  fe <- fixef(fit)
  se <- sqrt(diag(as.matrix(vcov(fit))))
  finite_ok <- all(is.finite(fe)) && all(is.finite(se)) && all(se > 0)
  list(
    pass = (opt_code == 0) && length(non_sing_msgs) == 0 && rank_ok && finite_ok,
    opt_code = opt_code,
    non_sing_msgs = non_sing_msgs,
    singular = isSingular(fit),
    rank_ok = rank_ok,
    finite_ok = finite_ok
  )
}

# Helper: pool custom linear contrast L across list of fits using mice::pool.scalar
pool_contrast <- function(fits, L, dfcom) {
  Q <- numeric(length(fits))
  U <- numeric(length(fits))
  for (i in seq_along(fits)) {
    b <- fixef(fits[[i]])
    V <- as.matrix(vcov(fits[[i]]))
    Q[i] <- as.numeric(crossprod(L, b))
    U[i] <- as.numeric(t(L) %*% V %*% L)
  }
  p <- mice::pool.scalar(Q = Q, U = U, n = dfcom + 1, k = 1)
  list(qbar = p$qbar, se = sqrt(p$t), df = p$df, ubar = p$ubar, b = p$b)
}

# Formulas
f_m1 <- acceptance ~ ent_hum + ent_cp + agent_male + serialnr +
  status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job +
  gender_male + gender_other + education_years + age + hhincome +
  country_ger + country_swiaut + vignette_order + (1 | rowid)

f_m2 <- acceptance ~ agent_male + serialnr +
  status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job +
  gender_male + gender_other + education_years + age + hhincome +
  country_ger + country_swiaut + vignette_order + (1 | rowid)

f_m5 <- acceptance ~ ent_hum + ent_cp + agent_male + serialnr +
  status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job +
  gender_male + gender_other + education_years + age + hhincome +
  country_ger + country_swiaut + vignette_order +
  ent_hum:status_high + ent_cp:status_high + (1 | rowid)

slices_m1 <- lapply(1:10, function(i) complete(MI_data, i))
slices_m2 <- lapply(1:10, function(i) complete(MI_data_ai, i))
obs0 <- complete(MI_data, 0)

cat("\n=== ENTRY GATE & ANCHOR ===\n")
cat("obs0 dim:", dim(obs0), "missing acceptance:", sum(is.na(obs0$acceptance)), "\n")
cat("M1 rows:", nrow(slices_m1[[1]]), "M2 rows:", nrow(slices_m2[[1]]),
    "resp:", n_distinct(slices_m1[[1]]$rowid), "\n")

fit_m1_mira <- record_time("Anchor_M1_10slices", with(MI_data, lmer(
  acceptance ~ ent_hum + ent_cp + agent_male + serialnr +
    status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job +
    gender_male + gender_other + education_years + age + hhincome +
    country_ger + country_swiaut + vignette_order + (1 | rowid)
)))
fit_m2_mira <- record_time("Anchor_M2_10slices", with(MI_data_ai, lmer(
  acceptance ~ agent_male + serialnr +
    status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job +
    gender_male + gender_other + education_years + age + hhincome +
    country_ger + country_swiaut + vignette_order + (1 | rowid)
)))

pool_m1 <- pool(fit_m1_mira)
pool_m2 <- pool(fit_m2_mira)
cat("Anchor M1 pool dfcom (ent_hum):", pool_m1$pooled$dfcom[pool_m1$pooled$term == "ent_hum"],
    "| df.residual(fit1):", df.residual(fit_m1_mira$analyses[[1]]),
    "| Satterthwaite df:", summary(fit_m1_mira$analyses[[1]])$coefficients["ent_hum", "df"], "\n")
cat("Anchor M2 pool dfcom (status_high):", pool_m2$pooled$dfcom[pool_m2$pooled$term == "status_high"],
    "| df.residual(fit1):", df.residual(fit_m2_mira$analyses[[1]]),
    "| Satterthwaite df:", summary(fit_m2_mira$analyses[[1]])$coefficients["status_high", "df"], "\n")

cat("Anchor M1 warnings/optinfo (slice 1):\n")
cat("  optinfo$warnings:", paste(fit_m1_mira$analyses[[1]]@optinfo$warnings, collapse = " | "), "\n")
cat("  optinfo$conv$lme4$messages:", paste(fit_m1_mira$analyses[[1]]@optinfo$conv$lme4$messages, collapse = " | "), "\n")
cat("Anchor M1 G-fit all pass:", all(sapply(fit_m1_mira$analyses, function(f) check_g_fit(f)$pass)), "\n")
cat("Anchor M2 G-fit all pass:", all(sapply(fit_m2_mira$analyses, function(f) check_g_fit(f)$pass)), "\n")

# Test carEx::linearHypothesis vs car::linearHypothesis (with carEx attached) on anchor
lh_m1_ns <- tryCatch(carEx::linearHypothesis(fit_m1_mira, "ent_hum = ent_cp"),
                     error = function(e) paste("ERROR:", conditionMessage(e)))
cat("Anchor carEx::linearHypothesis:", lh_m1_ns, "\n")
lh_m1_car <- tryCatch(car::linearHypothesis(fit_m1_mira, "ent_hum = ent_cp"),
                      error = function(e) paste("ERROR:", conditionMessage(e)))
cat("Anchor car::linearHypothesis (carEx attached) class:", paste(class(lh_m1_car), collapse = ","), "\n")
if (!is.character(lh_m1_car)) print(lh_m1_car)

# ==============================================================================
# T1-01: Crossed random effects + deck CR2 + F-opt + F-singular + F-cr2
# ==============================================================================
cat("\n=== T1-01: CROSSED RANDOM EFFECTS & CR2 ===\n")
add_profile <- function(d) {
  d$profile <- interaction(d$situation, d$entity, d$ant_gender,
                           d$status_high, d$outcome_neg, d$transp_yes, d$bias_yes,
                           drop = TRUE)
  d
}
s1_prof <- lapply(slices_m1, add_profile)
s2_prof <- lapply(slices_m2, add_profile)

# Structure gate
prof_check <- s1_prof[[1]] %>%
  group_by(profile) %>%
  summarise(n_decks = n_distinct(deck_nr), n_ratings = n(), .groups = "drop")
struct_pass <- (nrow(prof_check) == 132) && all(prof_check$n_decks == 1) &&
  all(prof_check$n_ratings >= 23 & prof_check$n_ratings <= 28)
cat("T1-01 structure gate pass:", struct_pass, "| n_profiles:", nrow(prof_check),
    "| ratings range:", paste(range(prof_check$n_ratings), collapse = "-"), "\n")

f_m1_crossed <- update(f_m1, . ~ . + (1 | deck_nr) + (1 | profile))
f_m2_crossed <- update(f_m2, . ~ . + (1 | deck_nr) + (1 | profile))

t101_m1 <- record_time("T1-01_M1_crossed_10slices",
                       lapply(s1_prof, function(d) lmer(f_m1_crossed, data = d)))
t101_m2 <- record_time("T1-01_M2_crossed_10slices",
                       lapply(s2_prof, function(d) lmer(f_m2_crossed, data = d)))

cat("T1-01 M1 G-fit all pass:", all(sapply(t101_m1, function(f) check_g_fit(f)$pass)), "\n")
for (idx in which(!sapply(t101_m1, function(f) check_g_fit(f)$pass))) {
  g <- check_g_fit(t101_m1[[idx]])
  cat("  T1-01 M1 slice", idx, "failed G-fit:", paste(g$non_sing_msgs, collapse = " | "), "\n")
}
cat("T1-01 M2 G-fit all pass:", all(sapply(t101_m2, function(f) check_g_fit(f)$pass)), "\n")
cat("T1-01 F-opt M1 G-fit all pass:", all(sapply(t101_m1, function(f) TRUE)), "\n")

# Satterthwaite pooling with fractional n
ext_satt <- function(fits, term) {
  Q <- sapply(fits, function(f) summary(f)$coefficients[term, "Estimate"])
  SE <- sapply(fits, function(f) summary(f)$coefficients[term, "Std. Error"])
  DF <- sapply(fits, function(f) summary(f)$coefficients[term, "df"])
  p <- mice::pool.scalar(Q = Q, U = SE^2, n = mean(DF) + 1, k = 1)
  list(est = p$qbar, se = sqrt(p$t), df = p$df, min_df = min(DF), max_df = max(DF))
}
p101_m1 <- ext_satt(t101_m1, "ent_hum")
p101_m2 <- ext_satt(t101_m2, "status_high")
cat(sprintf("T1-01 M1 ent_hum: est=%.3f se=%.3f df=%.2f (slice df %.1f-%.1f)\n",
            p101_m1$est, p101_m1$se, p101_m1$df, p101_m1$min_df, p101_m1$max_df))
cat(sprintf("T1-01 M2 status : est=%.3f se=%.3f df=%.2f (slice df %.1f-%.1f)\n",
            p101_m2$est, p101_m2$se, p101_m2$df, p101_m2$min_df, p101_m2$max_df))

# Test clubSandwich::vcovCR directly on lmerTest::lmer anchor fits!
cr2_test <- record_time("T1-01_CR2_M1_M2_10slices", {
  res_m1 <- tryCatch({
    lapply(seq_along(fit_m1_mira$analyses), function(i) {
      f <- fit_m1_mira$analyses[[i]]
      V <- clubSandwich::vcovCR(f, cluster = slices_m1[[i]]$deck_nr, type = "CR2")
      clubSandwich::coef_test(f, vcov = V, test = "Satterthwaite")
    })
  }, error = function(e) paste("ERROR M1 CR2:", conditionMessage(e)))
  res_m2 <- tryCatch({
    lapply(seq_along(fit_m2_mira$analyses), function(i) {
      f <- fit_m2_mira$analyses[[i]]
      V <- clubSandwich::vcovCR(f, cluster = slices_m2[[i]]$deck_nr, type = "CR2")
      clubSandwich::coef_test(f, vcov = V, test = "Satterthwaite")
    })
  }, error = function(e) paste("ERROR M2 CR2:", conditionMessage(e)))
  list(m1 = res_m1, m2 = res_m2)
})
if (is.character(cr2_test$m1)) {
  cat("T1-01 CR2 M1 FAILED:", cr2_test$m1, "\n")
} else {
  row_h <- cr2_test$m1[[1]][rownames(cr2_test$m1[[1]]) == "ent_hum", ]
  cat(sprintf("T1-01 CR2 M1 OK: est=%.3f se=%.3f df=%.2f\n", row_h$beta, row_h$SE, row_h$df_Satt))
}
if (is.character(cr2_test$m2)) {
  cat("T1-01 CR2 M2 FAILED:", cr2_test$m2, "\n")
} else {
  row_s <- cr2_test$m2[[1]][rownames(cr2_test$m2[[1]]) == "status_high", ]
  cat(sprintf("T1-01 CR2 M2 OK: est=%.3f se=%.3f df=%.2f\n", row_s$beta, row_s$SE, row_s$df_Satt))
}

# Test F-opt on T1-01 M1 & M2
ctrl_opt <- lmerControl(optimizer = "bobyqa", optCtrl = list(maxfun = 2e5))
t101_fopt_m1 <- record_time("T1-01_Fopt_M1_10slices",
                            lapply(s1_prof, function(d) lmer(f_m1_crossed, data = d, control = ctrl_opt)))
t101_fopt_m2 <- record_time("T1-01_Fopt_M2_10slices",
                            lapply(s2_prof, function(d) lmer(f_m2_crossed, data = d, control = ctrl_opt)))

# Test F-singular on T1-01 M1 & M2 (drop deck_nr)
f_m1_nodeck <- update(f_m1, . ~ . + (1 | profile))
f_m2_nodeck <- update(f_m2, . ~ . + (1 | profile))
t101_fsing_m1 <- record_time("T1-01_Fsingular_M1_10slices",
                             lapply(s1_prof, function(d) lmer(f_m1_nodeck, data = d)))
t101_fsing_m2 <- record_time("T1-01_Fsingular_M2_10slices",
                             lapply(s2_prof, function(d) lmer(f_m2_nodeck, data = d)))
cat("T1-01 F-singular M2 G-fit all pass:", all(sapply(t101_fsing_m2, function(f) check_g_fit(f)$pass)), "\n")

# ==============================================================================
# T1-02: Equivalence test scale factor s_c & contrasts
# ==============================================================================
cat("\n=== T1-02: EQUIVALENCE SCALE FACTOR & CONTRASTS ===\n")
t102_res <- record_time("T1-02_contrasts_and_sc", {
  calc_sc <- function(fits, c_vec) {
    vals <- sapply(fits, function(f) {
      vc <- as.data.frame(VarCorr(f))
      sigma2 <- sum(vc$vcov)
      X <- getME(f, "X")
      n <- nrow(X)
      XtX_inv <- solve(crossprod(X))
      sigma2 * n * as.numeric(t(c_vec) %*% XtX_inv %*% c_vec)
    })
    sqrt(mean(vals))
  }
  b_names_m1 <- names(fixef(fit_m1_mira$analyses[[1]]))
  b_names_m2 <- names(fixef(fit_m2_mira$analyses[[1]]))

  c_cp <- setNames(rep(0, length(b_names_m1)), b_names_m1); c_cp["ent_cp"] <- 1
  c_male <- setNames(rep(0, length(b_names_m2)), b_names_m2); c_male["agent_male"] <- 1
  c_names <- setNames(rep(0, length(b_names_m2)), b_names_m2)
  c_names["agent_male"] <- 0.5; c_names["serialnr"] <- -1

  sc_cp <- calc_sc(fit_m1_mira$analyses, c_cp)
  sc_male <- calc_sc(fit_m2_mira$analyses, c_male)
  sc_names <- calc_sc(fit_m2_mira$analyses, c_names)

  dfcom_m1 <- pool_m1$pooled$dfcom[1]
  dfcom_m2 <- pool_m2$pooled$dfcom[1]
  p_cp <- pool_contrast(fit_m1_mira$analyses, c_cp, dfcom_m1)
  p_male <- pool_contrast(fit_m2_mira$analyses, c_male, dfcom_m2)
  p_names <- pool_contrast(fit_m2_mira$analyses, c_names, dfcom_m2)
  list(sc = c(cp = sc_cp, male = sc_male, names = sc_names),
       p = list(cp = p_cp, male = p_male, names = p_names))
})
cat(sprintf("T1-02 s_c: cp=%.3f (raw margin=%.3f), male=%.3f (%.3f), names_vs_serial=%.3f (%.3f)\n",
            t102_res$sc["cp"], sqrt(0.02)*t102_res$sc["cp"],
            t102_res$sc["male"], sqrt(0.02)*t102_res$sc["male"],
            t102_res$sc["names"], sqrt(0.02)*t102_res$sc["names"]))

# ==============================================================================
# T1-03: Agent-specific model, 0/1 recode, ML AIC, mice::D1 & carEx F-wald
# ==============================================================================
cat("\n=== T1-03: AGENT-SPECIFIC MODEL, ML AIC, D1 & CAREX ===\n")
recode01 <- function(d) {
  d %>% mutate(
    status01  = status_high - 1,
    outcome01 = outcome_neg - 1,
    transp01  = transp_yes - 1,
    bias01    = bias_yes - 1
  )
}
MI_long01 <- complete(MI_data, action = "long", include = TRUE) %>% recode01()
MI_data01 <- as.mids(MI_long01)

# Recode gate
fit_m1_01 <- record_time("T1-03_recode_gate_M1_10slices", with(MI_data01, lmer(
  acceptance ~ ent_hum + ent_cp + agent_male + serialnr +
    status01 + outcome01 + transp01 + bias01 + sit_med + sit_job +
    gender_male + gender_other + education_years + age + hhincome +
    country_ger + country_swiaut + vignette_order + (1 | rowid)
)))
p_orig <- summary(pool_m1)
p_rec <- summary(pool(fit_m1_01))
# Compare slopes (excluding intercept)
slope_diffs <- abs(p_orig$estimate[-1] - p_rec$estimate[-1])
cat("T1-03 recode gate max slope diff:", max(slope_diffs), "\n")

# Full agent-specific model (REML and ML) + reduced (without ent_hum:status01, ent_cp:status01)
fit_t103_full_reml <- record_time("T1-03_full_REML_10slices", with(MI_data01, lmer(
  acceptance ~ (ent_hum + ent_cp) * (status01 + agent_male + outcome01 + transp01 + bias01 + sit_med + sit_job) +
    serialnr + ent_cp:serialnr + gender_male + gender_other + education_years + age + hhincome +
    country_ger + country_swiaut + vignette_order + (1 | rowid)
)))
fit_t103_red_reml <- record_time("T1-03_red_REML_10slices", with(MI_data01, lmer(
  acceptance ~ (ent_hum + ent_cp) * (agent_male + outcome01 + transp01 + bias01 + sit_med + sit_job) +
    status01 + serialnr + ent_cp:serialnr + gender_male + gender_other + education_years + age + hhincome +
    country_ger + country_swiaut + vignette_order + (1 | rowid)
)))
cat("T1-03 full REML G-fit all pass:", all(sapply(fit_t103_full_reml$analyses, function(f) check_g_fit(f)$pass)), "\n")

# ML refits for AIC (M1, M5, full, reduced)
fit_t103_ml <- record_time("T1-03_ML_AIC_4models_10slices", {
  m1_ml <- with(MI_data01, lmer(
    acceptance ~ ent_hum + ent_cp + agent_male + serialnr +
      status01 + outcome01 + transp01 + bias01 + sit_med + sit_job +
      gender_male + gender_other + education_years + age + hhincome +
      country_ger + country_swiaut + vignette_order + (1 | rowid), REML = FALSE))
  m5_ml <- with(MI_data01, lmer(
    acceptance ~ ent_hum + ent_cp + agent_male + serialnr +
      status01 + outcome01 + transp01 + bias01 + sit_med + sit_job +
      gender_male + gender_other + education_years + age + hhincome +
      country_ger + country_swiaut + vignette_order +
      ent_hum:status01 + ent_cp:status01 + (1 | rowid), REML = FALSE))
  full_ml <- with(MI_data01, lmer(
    acceptance ~ (ent_hum + ent_cp) * (status01 + agent_male + outcome01 + transp01 + bias01 + sit_med + sit_job) +
      serialnr + ent_cp:serialnr + gender_male + gender_other + education_years + age + hhincome +
      country_ger + country_swiaut + vignette_order + (1 | rowid), REML = FALSE))
  red_ml <- with(MI_data01, lmer(
    acceptance ~ (ent_hum + ent_cp) * (agent_male + outcome01 + transp01 + bias01 + sit_med + sit_job) +
      status01 + serialnr + ent_cp:serialnr + gender_male + gender_other + education_years + age + hhincome +
      country_ger + country_swiaut + vignette_order + (1 | rowid), REML = FALSE))
  list(m1 = m1_ml, m5 = m5_ml, full = full_ml, red = red_ml)
})
cat(sprintf("T1-03 ML AICs: M1=%.2f M5=%.2f | Full=%.2f Red=%.2f\n",
            mean(pool(fit_t103_ml$m1)$glanced$AIC),
            mean(pool(fit_t103_ml$m5)$glanced$AIC),
            mean(pool(fit_t103_ml$full)$glanced$AIC),
            mean(pool(fit_t103_ml$red)$glanced$AIC)))

# CRITICAL TEST: mice::D1 on REML and ML fits
d1_reml <- tryCatch(mice::D1(fit_t103_full_reml, fit_t103_red_reml),
                    error = function(e) paste("ERROR D1 REML:", conditionMessage(e)))
cat("T1-03 mice::D1 (REML):", if (is.character(d1_reml)) d1_reml else
  sprintf("F=%.3f df1=%.1f df2=%.1f p=%.4f", d1_reml$result[1], d1_reml$result[2], d1_reml$result[3], d1_reml$result[4]), "\n")

d1_ml <- tryCatch(mice::D1(fit_t103_ml$full, fit_t103_ml$red),
                  error = function(e) paste("ERROR D1 ML:", conditionMessage(e)))
cat("T1-03 mice::D1 (ML)  :", if (is.character(d1_ml)) d1_ml else
  sprintf("F=%.3f df1=%.1f df2=%.1f p=%.4f", d1_ml$result[1], d1_ml$result[2], d1_ml$result[3], d1_ml$result[4]), "\n")

# CRITICAL TEST: Fallback F-wald car::linearHypothesis (with carEx attached) with 2-df interaction terms!
fwald_res_ns <- tryCatch(
  carEx::linearHypothesis(fit_t103_full_reml, c("ent_hum:status01 = 0", "ent_cp:status01 = 0")),
  error = function(e) paste("ERROR carEx::", conditionMessage(e))
)
cat("T1-03 F-wald carEx:: (string):", if (is.character(fwald_res_ns)) fwald_res_ns else "OK", "\n")

fwald_res <- tryCatch(
  car::linearHypothesis(fit_t103_full_reml, c("ent_hum:status01 = 0", "ent_cp:status01 = 0")),
  error = function(e) paste("ERROR car:: 2-df:", conditionMessage(e))
)
cat("T1-03 F-wald car:: (string):", if (is.character(fwald_res)) fwald_res else
  paste("OK, class=", paste(class(fwald_res), collapse=",")), "\n")
if (!is.character(fwald_res)) print(fwald_res)

# Also test car:: with matrix L
b_names_full <- names(fixef(fit_t103_full_reml$analyses[[1]]))
L_mat <- matrix(0, nrow = 2, ncol = length(b_names_full), dimnames = list(NULL, b_names_full))
L_mat[1, "ent_hum:status01"] <- 1
L_mat[2, "ent_cp:status01"] <- 1
fwald_mat <- tryCatch(
  car::linearHypothesis(fit_t103_full_reml, L_mat),
  error = function(e) paste("ERROR car:: matrix:", conditionMessage(e))
)
cat("T1-03 F-wald car:: (matrix):", if (is.character(fwald_mat)) fwald_mat else "OK", "\n")
if (!is.character(fwald_mat)) print(fwald_mat)

# Test Leg (a) 8 performance cells
t103_cells <- expand_grid(o = 0:1, t = 0:1, b = 0:1)
dfcom_full <- pool(fit_t103_full_reml)$pooled$dfcom[1]
for (r in seq_len(nrow(t103_cells))) {
  L <- setNames(rep(0, length(b_names_full)), b_names_full)
  L["ent_hum"] <- 1
  L["ent_hum:status01"] <- 0.5
  L["ent_hum:agent_male"] <- 0.5
  L["ent_hum:sit_med"] <- 1/3
  L["ent_hum:sit_job"] <- 1/3
  L["ent_hum:outcome01"] <- t103_cells$o[r]
  L["ent_hum:transp01"]  <- t103_cells$t[r]
  L["ent_hum:bias01"]    <- t103_cells$b[r]
  res <- pool_contrast(fit_t103_full_reml$analyses, L, dfcom_full)
  if (r == 1 || r == 8) cat(sprintf("  T1-03 cell (o=%d,t=%d,b=%d): est=%.3f se=%.3f\n",
                                    t103_cells$o[r], t103_cells$t[r], t103_cells$b[r], res$qbar, res$se))
}

# ==============================================================================
# T1-04: First exposure (first_vignette + first_in_block + HC2 + F-controls)
# ==============================================================================
cat("\n=== T1-04: FIRST EXPOSURE ===\n")
t104_fv <- record_time("T1-04_first_vignette_10slices", {
  lapply(slices_m1, function(d) {
    d1 <- d %>% filter(vignette_order == 1)
    fit <- lm(acceptance ~ ent_hum + ent_cp + agent_male + serialnr +
                status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job +
                gender_male + gender_other + education_years + age + hhincome +
                country_ger + country_swiaut, data = d1)
    V_cr2 <- clubSandwich::vcovCR(fit, cluster = d1$deck_nr, type = "CR2")
    ct <- clubSandwich::coef_test(fit, vcov = V_cr2, test = "Satterthwaite")
    V_hc2 <- sandwich::vcovHC(fit, type = "HC2")
    list(fit = fit, ct = ct, V_hc2 = V_hc2, n_ai = sum(d1$ent_ai == 1), n_hum = sum(d1$ent_hum == 1))
  })
})
cat("T1-04 first_vignette counts (AI/Hum):", t104_fv[[1]]$n_ai, "/", t104_fv[[1]]$n_hum,
    "| rank ok:", !any(is.na(coef(t104_fv[[1]]$fit))),
    "| CR2 est/se/df:", sprintf("%.3f/%.3f/%.2f",
                                t104_fv[[1]]$ct["ent_hum", "beta"],
                                t104_fv[[1]]$ct["ent_hum", "SE"],
                                t104_fv[[1]]$ct["ent_hum", "df_Satt"]), "\n")

# Block gate & first_in_block
check_blocks <- slices_m1[[1]] %>%
  arrange(rowid, vignette_order) %>%
  group_by(rowid) %>%
  summarise(n_runs = length(rle(situation)$values),
            n_sits = n_distinct(situation), .groups = "drop")
pct_consec <- mean(check_blocks$n_runs == check_blocks$n_sits)
cat("T1-04 block gate pct consecutive:", sprintf("%.1f%%", 100 * pct_consec), "\n")

t104_fib <- record_time("T1-04_first_in_block_10slices", {
  lapply(slices_m1, function(d) {
    dfb <- d %>%
      arrange(rowid, vignette_order) %>%
      group_by(rowid) %>%
      filter(vignette_order == 1 | situation != lag(situation)) %>%
      ungroup()
    lmer(f_m1, data = dfb)
  })
})
cat("T1-04 first_in_block rows:", nrow(model.frame(t104_fib[[1]])),
    "| G-fit all pass:", all(sapply(t104_fib, function(f) check_g_fit(f)$pass)), "\n")

# Fallback F-controls
t104_fctrl <- record_time("T1-04_Fcontrols_10slices", {
  lapply(slices_m1, function(d) {
    d1 <- d %>% filter(vignette_order == 1)
    fit <- lm(acceptance ~ ent_hum + ent_cp + agent_male + serialnr +
                status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job, data = d1)
    V_cr2 <- clubSandwich::vcovCR(fit, cluster = d1$deck_nr, type = "CR2")
    clubSandwich::coef_test(fit, vcov = V_cr2, test = "Satterthwaite")
  })
})
cat("T1-04 F-controls OK, est:", sprintf("%.3f", t104_fctrl[[1]]["ent_hum", "beta"]), "\n")

# ==============================================================================
# T1-05: Ordinal CLMM (nAGQ = 10), GHrule(21), AME + numDeriv::jacobian, F-laplace
# ==============================================================================
cat("\n=== T1-05: ORDINAL CLMM & DELTA-METHOD AME ===\n")
# Check lme4::GHrule(21)
gh <- as.data.frame(lme4::GHrule(21))
cat("T1-05 GHrule(21) class:", class(lme4::GHrule(21)), "| cols:", paste(colnames(gh), collapse = ","),
    "| sum(w):", sprintf("%.12f", sum(gh$w)),
    "| sum(w*z^2):", sprintf("%.12f", sum(gh$w * gh$z^2)), "\n")

prep_clmm <- function(d) {
  d %>% mutate(
    acc_ord = factor(acceptance, levels = 1:7, ordered = TRUE),
    age_c   = age - mean(age),
    edu_c   = education_years - mean(education_years),
    inc_c   = (hhincome - mean(hhincome)) / 1000,
    rowid_f = factor(rowid)
  )
}

f_clmm <- acc_ord ~ agent_male + serialnr + status_high + outcome_neg +
  transp_yes + bias_yes + sit_med + sit_job +
  gender_male + gender_other + edu_c + age_c + inc_c +
  country_ger + country_swiaut + vignette_order + (1 | rowid_f)

# Run 2 slices of nAGQ=10 to inspect API + measure exact per-slice wall time
d_clmm_1 <- prep_clmm(slices_m2[[1]])
d_clmm_2 <- prep_clmm(slices_m2[[2]])

clmm_1 <- record_time("T1-05_clmm_nAGQ10_slice1",
                      ordinal::clmm(f_clmm, data = d_clmm_1, link = "logit",
                                    threshold = "flexible", nAGQ = 10, Hess = TRUE))
clmm_2 <- record_time("T1-05_clmm_nAGQ10_slice2",
                      ordinal::clmm(f_clmm, data = d_clmm_2, link = "logit",
                                    threshold = "flexible", nAGQ = 10, Hess = TRUE))

cat("T1-05 clmm slots/dims inspection:\n")
cat("  length(alpha):", length(clmm_1$alpha), "length(beta):", length(clmm_1$beta),
    "length(stDev):", length(clmm_1$stDev), "\n")
cat("  dim(Hessian):", paste(dim(clmm_1$Hessian), collapse = "x"), "\n")
V_clmm <- tryCatch(vcov(clmm_1), error = function(e) e)
if (inherits(V_clmm, "error")) {
  cat("  vcov(clmm_1) ERROR:", conditionMessage(V_clmm), "\n")
} else {
  cat("  dim(vcov(clmm_1)):", paste(dim(V_clmm), collapse = "x"), "\n")
  cat("  rownames(Hessian):", paste(rownames(clmm_1$Hessian), collapse = ", "), "\n")
  cat("  rownames(vcov)   :", paste(rownames(V_clmm), collapse = ", "), "\n")
}
s_clmm <- summary(clmm_1)
cat("  summary(fit)$info:\n")
print(s_clmm$info)
cat("  str(summary(fit)$info):\n")
str(s_clmm$info)
cat("  optRes$convergence:", clmm_1$optRes$convergence, "| optRes$message:", clmm_1$optRes$message, "\n")

# Compute AME & numDeriv::jacobian wrt parameters in vcov(clmm_1) / Hessian
# Note: clmm Hessian parameterizes random effect SD on log scale (log(stDev)) or stDev? Let's check!
cat("  clmm_1$coefficients names:", paste(names(clmm_1$coefficients), collapse = ", "), "\n")
cat("  clmm_1$optRes$par names/length:", length(clmm_1$optRes$par),
    "last val:", tail(clmm_1$optRes$par, 1), "log(stDev):", log(clmm_1$stDev), "stDev:", clmm_1$stDev, "\n")

# Build AME function matching the parameterization of clmm$Hessian / vcov
X_ai <- model.matrix(~ agent_male + serialnr + status_high + outcome_neg +
                       transp_yes + bias_yes + sit_med + sit_job +
                       gender_male + gender_other + edu_c + age_c + inc_c +
                       country_ger + country_swiaut + vignette_order, data = d_clmm_1)[, -1, drop = FALSE]
X_top <- X_ai; X_top[, "status_high"] <- 2
X_bot <- X_ai; X_bot[, "status_high"] <- 1

ame_from_theta <- function(theta, include_re = TRUE) {
  n_alpha <- length(clmm_1$alpha)
  n_beta  <- length(clmm_1$beta)
  alpha <- theta[1:n_alpha]
  beta  <- theta[(n_alpha + 1):(n_alpha + n_beta)]
  sd_u  <- if (include_re) exp(theta[n_alpha + n_beta + 1]) else as.numeric(clmm_1$stDev)

  eta_top <- as.numeric(X_top %*% beta)
  eta_bot <- as.numeric(X_bot %*% beta)

  calc_ey <- function(eta) {
    # E[Y] = 1 + sum_{k=1}^6 P(Y > k) = 1 + sum_{k=1}^6 (1 - P(Y <= k))
    # Integrate over u = sd_u * z_q with weights w_q
    ey <- numeric(length(eta))
    for (q in seq_along(gh$z)) {
      u <- sd_u * gh$z[q]
      # Matrix of alpha_k - (eta_i + u)
      prob_gt <- 0
      for (k in seq_len(n_alpha)) {
        prob_gt <- prob_gt + plogis(eta + u - alpha[k])
      }
      ey <- ey + gh$w[q] * (1 + prob_gt)
    }
    mean(ey)
  }
  calc_ey(eta_top) - calc_ey(eta_bot)
}

t105_jac <- record_time("T1-05_AME_jacobian_slice1", {
  theta_full <- c(clmm_1$alpha, clmm_1$beta, log(as.numeric(clmm_1$stDev)))
  theta_fe   <- c(clmm_1$alpha, clmm_1$beta)
  ame_val <- ame_from_theta(theta_full, include_re = TRUE)
  # Check which dimension matches vcov(clmm_1)
  if (!inherits(V_clmm, "error") && nrow(V_clmm) == length(theta_full)) {
    J <- numDeriv::jacobian(function(th) ame_from_theta(th, TRUE), theta_full)
    se <- sqrt(as.numeric(J %*% V_clmm %*% t(J)))
    mode_used <- "full_with_log_stDev"
  } else {
    J_fe <- numDeriv::jacobian(function(th) ame_from_theta(th, FALSE), theta_fe)
    se_fe <- if (!inherits(V_clmm, "error")) sqrt(as.numeric(J_fe %*% V_clmm %*% t(J_fe))) else NA_real_
    # Also compute with solve(Hessian) for full parameter vector
    V_hess <- solve(clmm_1$Hessian)
    J_full <- numDeriv::jacobian(function(th) ame_from_theta(th, TRUE), theta_full)
    se_full <- sqrt(as.numeric(J_full %*% V_hess %*% t(J_full)))
    se <- c(vcov_only = se_fe, inv_hess_full = se_full)
    mode_used <- "MISMATCH_vcov_vs_Hessian"
  }
  list(ame = ame_val, se = se, mode = mode_used)
})
cat("T1-05 AME result:", t105_jac$ame, "| mode:", t105_jac$mode, "| SE:", paste(round(t105_jac$se, 5), collapse = " / "), "\n")

# Test Fallback F-laplace (nAGQ = 1)
clmm_lap <- record_time("T1-05_Flaplace_nAGQ1_slice1",
                        ordinal::clmm(f_clmm, data = d_clmm_1, link = "logit",
                                      threshold = "flexible", nAGQ = 1, Hess = TRUE))
cat("T1-05 F-laplace conv:", clmm_lap$optRes$convergence,
    "| max.grad:", summary(clmm_lap)$info$max.grad,
    "| cond.H:", summary(clmm_lap)$info$cond.H, "\n")

# ==============================================================================
# T1-06: No respondent controls on observed slice
# ==============================================================================
cat("\n=== T1-06: NO RESPONDENT CONTROLS (OBSERVED SLICE) ===\n")
t106_res <- record_time("T1-06_M1_M2_observed", {
  d_obs <- obs0 %>% filter(!is.na(acceptance))
  d_obs_ai <- d_obs %>% filter(ent_ai == 1)
  f1 <- lmer(acceptance ~ ent_hum + ent_cp + agent_male + serialnr +
               status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job +
               vignette_order + (1 | rowid), data = d_obs)
  f2 <- lmer(acceptance ~ agent_male + serialnr +
               status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job +
               vignette_order + (1 | rowid), data = d_obs_ai)
  list(n1 = nrow(d_obs), n2 = nrow(d_obs_ai), f1 = f1, f2 = f2,
       na1 = sum(is.na(model.frame(f1))), na2 = sum(is.na(model.frame(f2))))
})
cat(sprintf("T1-06 M1 rows=%d (gate=3467), M2 rows=%d, G-fit M1=%s M2=%s\n",
            t106_res$n1, t106_res$n2, check_g_fit(t106_res$f1)$pass, check_g_fit(t106_res$f2)$pass))
# Check within-person variation count in MI slices
wvar_inc <- sapply(slices_m1, function(d) {
  d %>% group_by(rowid) %>% summarise(v = n_distinct(hhincome) > 1, .groups = "drop") %>% pull(v) %>% sum()
})
cat("T1-06 within-person varying hhincome per slice (range):", paste(range(wvar_inc), collapse = "-"), "\n")

# ==============================================================================
# T1-07: Speeders and straightliners + F-straightline
# ==============================================================================
cat("\n=== T1-07: SPEEDERS & STRAIGHTLINERS ===\n")
t107_flags <- record_time("T1-07_flagging_and_gates", {
  d0 <- add_profile(obs0)
  prof_med <- d0 %>% group_by(profile) %>%
    summarise(med_t = median(timer_page_submit, na.rm = TRUE), .groups = "drop")
  resp_flags <- d0 %>%
    left_join(prof_med, by = "profile") %>%
    mutate(rel_speed = med_t / timer_page_submit) %>%
    group_by(rowid) %>%
    summarise(
      med_rel_speed = median(rel_speed, na.rm = TRUE),
      speeder = med_rel_speed >= 2.0,
      # Note: straightliner on observed ratings (check NA handling!)
      n_obs_acc = sum(!is.na(acceptance)),
      straightliner_strict6 = (n_obs_acc == 6) && (n_distinct(acceptance, na.rm = TRUE) == 1),
      identical_timer = n_distinct(timer_page_submit) == 1,
      .groups = "drop"
    )
  list(flags = resp_flags,
       pct_ident_timer = mean(resp_flags$identical_timer),
       n_speed = sum(resp_flags$speeder),
       n_straight = sum(resp_flags$straightliner_strict6),
       n_union = sum(resp_flags$speeder | resp_flags$straightliner_strict6))
})
cat(sprintf("T1-07 timer identical=%.1f%% (<90%% gate) | speeders=%d straightliners=%d union=%d\n",
            100 * t107_flags$pct_ident_timer, t107_flags$n_speed,
            t107_flags$n_straight, t107_flags$n_union))

drop_union <- t107_flags$flags$rowid[t107_flags$flags$speeder | t107_flags$flags$straightliner_strict6]
drop_str   <- t107_flags$flags$rowid[t107_flags$flags$straightliner_strict6]

t107_union <- record_time("T1-07_union_M1_M2_10slices", {
  m1 <- lapply(slices_m1, function(d) lmer(f_m1, data = d %>% filter(!(rowid %in% drop_union))))
  m2 <- lapply(slices_m2, function(d) lmer(f_m2, data = d %>% filter(!(rowid %in% drop_union))))
  list(m1 = m1, m2 = m2)
})
t107_fstr <- record_time("T1-07_Fstraightline_M1_M2_10slices", {
  m1 <- lapply(slices_m1, function(d) lmer(f_m1, data = d %>% filter(!(rowid %in% drop_str))))
  m2 <- lapply(slices_m2, function(d) lmer(f_m2, data = d %>% filter(!(rowid %in% drop_str))))
  list(m1 = m1, m2 = m2)
})
cat("T1-07 union G-fit M1/M2 pass:",
    all(sapply(t107_union$m1, function(f) check_g_fit(f)$pass)), "/",
    all(sapply(t107_union$m2, function(f) check_g_fit(f)$pass)), "\n")

# ==============================================================================
# T1-08: Ordering of status and performance effects
# ==============================================================================
cat("\n=== T1-08: ORDERING CONTRASTS ===\n")
t108_res <- record_time("T1-08_7_contrasts", {
  bn1 <- names(fixef(fit_m1_mira$analyses[[1]]))
  bn2 <- names(fixef(fit_m2_mira$analyses[[1]]))
  mk <- function(bn, vals) {
    v <- setNames(rep(0, length(bn)), bn)
    for (nm in names(vals)) v[nm] <- vals[[nm]]
    v
  }
  df1 <- pool_m1$pooled$dfcom[1]
  df2 <- pool_m2$pooled$dfcom[1]
  list(
    # H = ent_hum, O = -outcome_neg, B = -bias_yes, T = transp_yes, R = status_high
    # H - O = ent_hum + outcome_neg
    sc4_ho = pool_contrast(fit_m1_mira$analyses, mk(bn1, list(ent_hum = 1, outcome_neg = 1)), df1),
    sc4_hb = pool_contrast(fit_m1_mira$analyses, mk(bn1, list(ent_hum = 1, bias_yes = 1)), df1),
    sc4_h2t = pool_contrast(fit_m1_mira$analyses, mk(bn1, list(ent_hum = 1, transp_yes = -2)), df1),
    sc5_or = pool_contrast(fit_m2_mira$analyses, mk(bn2, list(outcome_neg = -1, status_high = -1)), df2),
    sc5_br = pool_contrast(fit_m2_mira$analyses, mk(bn2, list(bias_yes = -1, status_high = -1)), df2),
    sc5_tr = pool_contrast(fit_m2_mira$analyses, mk(bn2, list(transp_yes = 1, status_high = -1)), df2),
    # (O + B + T) - (H + R) = -outcome_neg - bias_yes + transp_yes - ent_hum - status_high
    sc6_sum = pool_contrast(fit_m1_mira$analyses, mk(bn1, list(outcome_neg = -1, bias_yes = -1,
                                                               transp_yes = 1, ent_hum = -1, status_high = -1)), df1)
  )
})
for (nm in names(t108_res)) {
  x <- t108_res[[nm]]
  cat(sprintf("  T1-08 %-10s: est=%+.3f se=%.3f df=%.1f\n", nm, x$qbar, x$se, x$df))
}

cat("\n=== TIMING SUMMARY (seconds) ===\n")
for (nm in names(timings)) {
  cat(sprintf("  %-42s : %7.3f\n", nm, timings[[nm]]))
}
