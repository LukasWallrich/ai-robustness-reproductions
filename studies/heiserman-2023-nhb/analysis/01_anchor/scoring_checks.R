# Check the published scoring descriptions against the shipped fields.
# All model fits continue to use the released scores.
score_agreement <- function(shipped, computed) {
  difference <- abs(shipped - computed)
  list(comparable = sum(!is.na(difference)), missingness_disagreements = sum(xor(is.na(shipped), is.na(computed))),
       disagreements_above_1e_5 = sum(difference > 1e-5, na.rm = TRUE),
       max_abs_difference = max(difference, na.rm = TRUE))
}
adjacent_mean <- function(d, fields) {
  x <- as.matrix(d[fields])
  rowMeans(x[, -1, drop = FALSE] - x[, -ncol(x), drop = FALSE], na.rm = TRUE)
}
s2 <- subset(workers, sample == 1 & study == 2)
s35 <- subset(workers, sample == 1 & study %in% 3:5)
s5 <- subset(workers, sample == 1 & study == 5)
slope_checks <- list(
  study2 = score_agreement(s2$s2_performance_slope, adjacent_mean(s2, paste0("s2_tokens_", seq(0, 10, 2)))),
  studies3_to_5 = score_agreement(
    s35$performance_slope, adjacent_mean(s35, paste0(c("muchlower", "lower", "same", "higher", "muchhigher"), "_score"))),
  log_attempts = score_agreement(s35$ln_numbersearches, log(s35$numbersearches))
)
standardization_checks <- lapply(1:5, function(i) {
  d <- subset(workers, sample == 1 & study == i & !is.na(cond))
  raw <- if (i <= 2) d$tokens else d$ln_numbersearches
  pooled_sd <- sigma(lm(raw ~ factor(cond), data = d))
  list(study = i, all_arm_sample_sd = score_agreement(d$z_ln_effort, (raw - mean(raw)) / sd(raw)),
       pooled_within_arm_sd = score_agreement(d$z_ln_effort, (raw - mean(raw)) / pooled_sd))
})
warmth_items <- c("warm", "trustworthy", "friendly", "honest", "likeable", "sincere")
competence_items <- c("competent", "intelligent", "skilled", "efficient", "assertive", "confident")
manager_checks <- with(managers, list(
  warmth = score_agreement(warmth_cent, rowMeans(managers[warmth_items], na.rm = TRUE) - 4),
  competence = score_agreement(comp_cent, rowMeans(managers[competence_items], na.rm = TRUE) - 4),
  work_with = score_agreement(prefer_cent, prefer - 4),
  promote = score_agreement(promote_bonus_cent, promote_bonus - 4),
  hire = score_agreement(hire_cent, hire - 4),
  work_outcomes = score_agreement(work_outcome_cent, (prefer_cent + promote_bonus_cent + hire_cent) / 3)
))
condition_checks <- list(
  study5_condition_mismatches = sum(s5$cond != c(1, 1, 3, 3, 2, 2)[s5$s5_cond], na.rm = TRUE),
  study5_majority_mismatches = sum(s5$s5_majority != as.integer(s5$s5_cond %% 2 == 0), na.rm = TRUE),
  study5_missing_mapping_fields = sum(!complete.cases(s5[c("cond", "s5_cond", "s5_majority")])))
scoring_checks <- list(slopes_and_log = slope_checks, effort_standardization = standardization_checks,
                       manager_scores = manager_checks, condition_codes = condition_checks)
