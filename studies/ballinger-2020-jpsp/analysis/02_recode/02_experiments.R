# Independent recode: Experiments Studies 2, 3, 4, 5, 6
# Targets: s2_n, s3_n, s4_n, s5_n, s6_n, s6_n_mc_exc,
#          t1_*, s2_threat_bf01_text, t2_*, s3_threat_bf01_text,
#          t3_*, s4_threat_bf01_text, s4_incl_bf01_text, s4_gdval_*,
#          t5_*, s5_threat_bf01_text, s5_gdval_*,
#          ts36_*, t8_*, s6_threat_bf01_text, s6_incl_cm_*, s6_incl_exc_*, s6_incl_mc_*

suppressPackageStartupMessages({
  library(haven)
  library(readr)
  library(dplyr)
  library(emmeans)
  library(lsr)
})

source("analysis/02_recode/helpers.R")

vals <- list()
row_flow <- list()
warns <- list()

# Formulas and priors for single-level Bayesian MANOVA and ANOVA
f_mv_null <- brms::bf(mvbind(y1, y2, y3, y4) ~ 1) + brms::set_rescor(TRUE)
f_mv_alt  <- brms::bf(mvbind(y1, y2, y3, y4) ~ 1 + policy) + brms::set_rescor(TRUE)
p_mv_null <- make_recode_priors(multivariate = TRUE, has_slopes = FALSE, multilevel = FALSE)
p_mv_alt  <- make_recode_priors(multivariate = TRUE, has_slopes = TRUE,  multilevel = FALSE)

f_uv_null <- brms::bf(y ~ 1)
f_uv_alt  <- brms::bf(y ~ 1 + policy)
p_uv_null <- make_recode_priors(multivariate = FALSE, has_slopes = FALSE, multilevel = FALSE)
p_uv_alt  <- make_recode_priors(multivariate = FALSE, has_slopes = TRUE,  multilevel = FALSE)

# Helper to extract all 4 identity threat indicators + BF01 from a multivariate pair
extract_mv_threat <- function(fit_null, fit_alt, tbl_prefix, bf_name, seed_bf, text_bf_id = NULL) {
  out <- c(
    extract_par_targets(fit_alt, "b_y1_policy", paste0(tbl_prefix, "_bias")),
    extract_par_targets(fit_alt, "b_y2_policy", paste0(tbl_prefix, "_belong")),
    extract_par_targets(fit_alt, "b_y3_policy", paste0(tbl_prefix, "_negaff")),
    extract_par_targets(fit_alt, "b_y4_policy", paste0(tbl_prefix, "_perf"))
  )
  bf_res <- compute_bf01(fit_null, fit_alt, name = bf_name, seed = seed_bf, repetitions = 5L)
  out[[paste0(tbl_prefix, "_threat_bf01")]] <- bf_res
  if (!is.null(text_bf_id)) {
    out[[text_bf_id]] <- bf_res
  }
  out
}

# Helper to extract univariate outcome + BF01
extract_uv_outcome <- function(fit_null, fit_alt, prefix, bf_name, seed_bf, text_bf_id = NULL) {
  out <- extract_par_targets(fit_alt, "b_policy", prefix)
  bf_res <- compute_bf01(fit_null, fit_alt, name = bf_name, seed = seed_bf, repetitions = 5L)
  out[[paste0(prefix, "_bf01")]] <- bf_res
  if (!is.null(text_bf_id)) {
    out[[text_bf_id]] <- bf_res
  }
  out
}

# ==============================================================================
# STUDY 2 (N = 199, no exclusions)
# ==============================================================================
s2_raw <- read_sav("data/raw/WR+DE Study 2 Data File.sav")
s2 <- s2_raw %>%
  transmute(
    policy = as.numeric(Diversity), # -0.5 = CB, 0.5 = MC
    y1 = zscore(BECUT),
    y2 = zscore(Belong_r),
    y3 = zscore(NegEmot),
    y4 = zscore(GPE_r)
  )
vals$s2_n <- list(value = as.integer(nrow(s2)), method = "closed_form")
row_flow <- c(row_flow, list(
  list(study = "Study 2", stage = "raw_rows", n = as.integer(nrow(s2_raw))),
  list(study = "Study 2", stage = "analyzed", n = as.integer(nrow(s2)))
))

fit_s2_null <- fit_or_load_brm("s2_threat_null", f_mv_null, s2, p_mv_null, seed = BASE_SEED + 201L)
fit_s2_alt  <- fit_or_load_brm("s2_threat_alt",  f_mv_alt,  s2, p_mv_alt,  seed = BASE_SEED + 202L)
vals <- c(vals, extract_mv_threat(fit_s2_null, fit_s2_alt, "t1", "s2_threat", BASE_SEED + 203L, "s2_threat_bf01_text"))

# ==============================================================================
# STUDY 3 (N = 258 raw, 221 after Master_Outlier == 0 exclusions)
# ==============================================================================
s3_raw <- read_sav("data/raw/WR+DE Study 3 Data File.sav")
s3 <- s3_raw %>%
  filter(Master_Outlier == 0) %>%
  transmute(
    policy = as.numeric(Diversity), # -0.5 = CB, 0.5 = MC
    y1 = zscore(BECUT),
    y2 = zscore(Belong_r),
    y3 = zscore(NegEmot),
    y4 = zscore(GPE_r)
  )
vals$s3_n <- list(value = as.integer(nrow(s3)), method = "closed_form")
row_flow <- c(row_flow, list(
  list(study = "Study 3", stage = "raw_rows", n = as.integer(nrow(s3_raw))),
  list(study = "Study 3", stage = "after_quality_exclusions", n = as.integer(nrow(s3)))
))

fit_s3_null <- fit_or_load_brm("s3_threat_null", f_mv_null, s3, p_mv_null, seed = BASE_SEED + 301L, template = fit_s2_null)
fit_s3_alt  <- fit_or_load_brm("s3_threat_alt",  f_mv_alt,  s3, p_mv_alt,  seed = BASE_SEED + 302L, template = fit_s2_alt)
vals <- c(vals, extract_mv_threat(fit_s3_null, fit_s3_alt, "t2", "s3_threat", BASE_SEED + 303L, "s3_threat_bf01_text"))

# ==============================================================================
# STUDY 4 (N = 407 raw, 393 non-Hispanic White: Race == 8 & Ethnicity == 2)
# ==============================================================================
s4_raw <- read_csv("data/raw/WR+DE Study 4 Data (9.9.19)(JTB).csv", show_col_types = FALSE)
s4_clean <- s4_raw %>%
  filter(Race == 8, Ethnicity == 2)

warns <- c(warns, list(
  "Study 4 raw CSV pre-computed Z* columns contain a missing-parentheses standardization error (x - mean/sd); recode standardizes raw composite columns directly."
))

vals$s4_n <- list(value = as.integer(nrow(s4_clean)), method = "closed_form")
row_flow <- c(row_flow, list(
  list(study = "Study 4", stage = "raw_rows", n = as.integer(nrow(s4_raw))),
  list(study = "Study 4", stage = "non_hispanic_white", n = as.integer(nrow(s4_clean)))
))

# Study 4 manipulation check: Welch's ANOVA on raw GD_Valued (Diversity: -0.5 CB, 0.5 MC)
s4_mc_vals <- s4_clean$GD_Valued[s4_clean$Diversity == 0.5]
s4_cb_vals <- s4_clean$GD_Valued[s4_clean$Diversity == -0.5]
s4_welch <- oneway.test(GD_Valued ~ factor(Diversity), data = s4_clean, var.equal = FALSE)
s4_d <- lsr::cohensD(s4_mc_vals, s4_cb_vals, method = "pooled")

vals$s4_gdval_mc_mean <- list(value = mean(s4_mc_vals, na.rm = TRUE), method = "closed_form")
vals$s4_gdval_mc_sd   <- list(value = sd(s4_mc_vals, na.rm = TRUE),   method = "closed_form")
vals$s4_gdval_cb_mean <- list(value = mean(s4_cb_vals, na.rm = TRUE), method = "closed_form")
vals$s4_gdval_cb_sd   <- list(value = sd(s4_cb_vals, na.rm = TRUE),   method = "closed_form")
vals$s4_gdval_df1     <- list(value = unname(s4_welch$parameter[1]),  method = "closed_form")
vals$s4_gdval_df2     <- list(value = unname(s4_welch$parameter[2]),  method = "closed_form")
vals$s4_gdval_f       <- list(value = unname(s4_welch$statistic),     method = "closed_form")
vals$s4_gdval_p       <- list(value = unname(s4_welch$p.value),       method = "closed_form")
vals$s4_gdval_d       <- list(value = as.numeric(s4_d),               method = "closed_form")

# Study 4 Bayesian models (standardized directly from raw composites on N = 393)
s4_mv <- s4_clean %>%
  transmute(
    policy = as.numeric(Diversity),
    y1 = zscore(BECUT),
    y2 = zscore(Belong_r),
    y3 = zscore(NegEmot),
    y4 = zscore(GPE_r)
  )
fit_s4_null <- fit_or_load_brm("s4_threat_null", f_mv_null, s4_mv, p_mv_null, seed = BASE_SEED + 401L, template = fit_s2_null)
fit_s4_alt  <- fit_or_load_brm("s4_threat_alt",  f_mv_alt,  s4_mv, p_mv_alt,  seed = BASE_SEED + 402L, template = fit_s2_alt)
vals <- c(vals, extract_mv_threat(fit_s4_null, fit_s4_alt, "t3", "s4_threat", BASE_SEED + 403L, "s4_threat_bf01_text"))

# Study 4 univariate outcomes: Whites included, Whites' differences valued, Minorities' differences valued
s4_incl <- s4_clean %>% transmute(policy = as.numeric(Diversity), y = zscore(Whites_Included))
fit_s4_incl_null <- fit_or_load_brm("s4_incl_null", f_uv_null, s4_incl, p_uv_null, seed = BASE_SEED + 411L)
fit_s4_incl_alt  <- fit_or_load_brm("s4_incl_alt",  f_uv_alt,  s4_incl, p_uv_alt,  seed = BASE_SEED + 412L)
vals <- c(vals, extract_uv_outcome(fit_s4_incl_null, fit_s4_incl_alt, "t3_incl", "s4_incl", BASE_SEED + 413L, "s4_incl_bf01_text"))

s4_wval <- s4_clean %>% transmute(policy = as.numeric(Diversity), y = zscore(Whites_Valued))
fit_s4_wval_null <- fit_or_load_brm("s4_wval_null", f_uv_null, s4_wval, p_uv_null, seed = BASE_SEED + 421L, template = fit_s4_incl_null)
fit_s4_wval_alt  <- fit_or_load_brm("s4_wval_alt",  f_uv_alt,  s4_wval, p_uv_alt,  seed = BASE_SEED + 422L, template = fit_s4_incl_alt)
vals <- c(vals, extract_uv_outcome(fit_s4_wval_null, fit_s4_wval_alt, "t3_wval", "s4_wval", BASE_SEED + 423L))

s4_mval <- s4_clean %>% transmute(policy = as.numeric(Diversity), y = zscore(Minorities_Valued))
fit_s4_mval_null <- fit_or_load_brm("s4_mval_null", f_uv_null, s4_mval, p_uv_null, seed = BASE_SEED + 431L, template = fit_s4_incl_null)
fit_s4_mval_alt  <- fit_or_load_brm("s4_mval_alt",  f_uv_alt,  s4_mval, p_uv_alt,  seed = BASE_SEED + 432L, template = fit_s4_incl_alt)
vals <- c(vals, extract_uv_outcome(fit_s4_mval_null, fit_s4_mval_alt, "t3_mval", "s4_mval", BASE_SEED + 433L))

# ==============================================================================
# STUDY 5 (N = 365 raw, 357 White, 327 after Master_Outlier == 0 exclusions)
# Diversity: 1 = CB, 2 = MC, 3 = Control, 4 = AIM
# ==============================================================================
s5_raw <- read_sav("data/raw/WR+DE Study 5 Data File.sav")
s5_clean <- s5_raw %>%
  filter(Race == 8, Master_Outlier == 0) %>%
  mutate(
    Diversity_f = factor(as.integer(Diversity), levels = 1:4, labels = c("CB", "MC", "Control", "AIM")),
    z_BECUT = zscore(BECUT),
    z_Belong_r = zscore(Belong_r),
    z_NegEmot = zscore(NegEmot),
    z_GPE_r = zscore(GPE_r),
    z_Whites_Included = zscore(Whites_Included),
    z_Whites_Valued = zscore(Whites_Valued),
    z_Minorities_Valued = zscore(Minorities_Valued)
  )

vals$s5_n <- list(value = as.integer(nrow(s5_clean)), method = "closed_form")
row_flow <- c(row_flow, list(
  list(study = "Study 5", stage = "raw_rows", n = as.integer(nrow(s5_raw))),
  list(study = "Study 5", stage = "white_and_quality_clean", n = as.integer(nrow(s5_clean))),
  list(study = "Study 5", stage = "cb_vs_mc_subset", n = as.integer(sum(s5_clean$Diversity_f %in% c("CB", "MC"))))
))

# Study 5 manipulation check: 4-group ANOVA + Tukey HSD pairwise comparison (CB - MC)
s5_aov <- aov(as.numeric(GD_Valued) ~ Diversity_f, data = s5_clean)
s5_emm <- summary(pairs(emmeans::emmeans(s5_aov, ~ Diversity_f), adjust = "tukey"))
s5_pair <- s5_emm[s5_emm$contrast == "CB - MC", ]
s5_mc_vals <- as.numeric(s5_clean$GD_Valued[s5_clean$Diversity_f == "MC"])
s5_cb_vals <- as.numeric(s5_clean$GD_Valued[s5_clean$Diversity_f == "CB"])
s5_d <- lsr::cohensD(s5_mc_vals, s5_cb_vals, method = "pooled")

vals$s5_gdval_mc_mean <- list(value = mean(s5_mc_vals, na.rm = TRUE), method = "closed_form")
vals$s5_gdval_mc_sd   <- list(value = sd(s5_mc_vals, na.rm = TRUE),   method = "closed_form")
vals$s5_gdval_cb_mean <- list(value = mean(s5_cb_vals, na.rm = TRUE), method = "closed_form")
vals$s5_gdval_cb_sd   <- list(value = sd(s5_cb_vals, na.rm = TRUE),   method = "closed_form")
vals$s5_gdval_df      <- list(value = as.numeric(s5_pair$df),         method = "closed_form")
vals$s5_gdval_t       <- list(value = as.numeric(s5_pair$t.ratio),    method = "closed_form")
vals$s5_gdval_p       <- list(value = as.numeric(s5_pair$p.value),    method = "closed_form")
vals$s5_gdval_d       <- list(value = as.numeric(s5_d),               method = "closed_form")

# Study 5 CB vs MC Bayesian models (outcomes standardized within clean Study 5 sample N = 327)
s5_cbmc <- s5_clean %>%
  filter(Diversity_f %in% c("CB", "MC")) %>%
  mutate(policy = ifelse(Diversity_f == "MC", 0.5, -0.5))

s5_mv <- s5_cbmc %>% transmute(policy = policy, y1 = z_BECUT, y2 = z_Belong_r, y3 = z_NegEmot, y4 = z_GPE_r)
fit_s5_null <- fit_or_load_brm("s5_threat_null", f_mv_null, s5_mv, p_mv_null, seed = BASE_SEED + 501L, template = fit_s2_null)
fit_s5_alt  <- fit_or_load_brm("s5_threat_alt",  f_mv_alt,  s5_mv, p_mv_alt,  seed = BASE_SEED + 502L, template = fit_s2_alt)
vals <- c(vals, extract_mv_threat(fit_s5_null, fit_s5_alt, "t5", "s5_threat", BASE_SEED + 503L, "s5_threat_bf01_text"))

s5_incl <- s5_cbmc %>% transmute(policy = policy, y = z_Whites_Included)
fit_s5_incl_null <- fit_or_load_brm("s5_incl_null", f_uv_null, s5_incl, p_uv_null, seed = BASE_SEED + 511L, template = fit_s4_incl_null)
fit_s5_incl_alt  <- fit_or_load_brm("s5_incl_alt",  f_uv_alt,  s5_incl, p_uv_alt,  seed = BASE_SEED + 512L, template = fit_s4_incl_alt)
vals <- c(vals, extract_uv_outcome(fit_s5_incl_null, fit_s5_incl_alt, "t5_incl", "s5_incl", BASE_SEED + 513L))

s5_wval <- s5_cbmc %>% transmute(policy = policy, y = z_Whites_Valued)
fit_s5_wval_null <- fit_or_load_brm("s5_wval_null", f_uv_null, s5_wval, p_uv_null, seed = BASE_SEED + 521L, template = fit_s4_incl_null)
fit_s5_wval_alt  <- fit_or_load_brm("s5_wval_alt",  f_uv_alt,  s5_wval, p_uv_alt,  seed = BASE_SEED + 522L, template = fit_s4_incl_alt)
vals <- c(vals, extract_uv_outcome(fit_s5_wval_null, fit_s5_wval_alt, "t5_wval", "s5_wval", BASE_SEED + 523L))

s5_mval <- s5_cbmc %>% transmute(policy = policy, y = z_Minorities_Valued)
fit_s5_mval_null <- fit_or_load_brm("s5_mval_null", f_uv_null, s5_mval, p_uv_null, seed = BASE_SEED + 531L, template = fit_s4_incl_null)
fit_s5_mval_alt  <- fit_or_load_brm("s5_mval_alt",  f_uv_alt,  s5_mval, p_uv_alt,  seed = BASE_SEED + 532L, template = fit_s4_incl_alt)
vals <- c(vals, extract_uv_outcome(fit_s5_mval_null, fit_s5_mval_alt, "t5_mval", "s5_mval", BASE_SEED + 533L))

# ==============================================================================
# STUDY 6 (N = 324 raw, 277 after Master_Outlier == 0 exclusions)
# Diversity: 1 = CB, 2 = MC, 3 = AIM, 4 = EMC
# ==============================================================================
s6_raw <- read_sav("data/raw/WR+DE Study 6 Data File.sav")
s6_clean <- s6_raw %>%
  filter(Master_Outlier == 0) %>%
  mutate(
    Diversity_f = factor(as.integer(Diversity), levels = 1:4, labels = c("CB", "MC", "AIM", "EMC")),
    z_BECUT = zscore(BECUT),
    z_Belong_r = zscore(Belong_r),
    z_NegEmot = zscore(IA),
    z_GPE_r = zscore(GPE_r)
  )

vals$s6_n <- list(value = as.integer(nrow(s6_clean)), method = "closed_form")
# Page 67 Statistical Validity section reports MC + EMC combined count prior to quality exclusions
vals$s6_n_mc_exc <- list(value = as.integer(sum(as.integer(s6_raw$Diversity) %in% c(2L, 4L))), method = "closed_form")
row_flow <- c(row_flow, list(
  list(study = "Study 6", stage = "raw_rows", n = as.integer(nrow(s6_raw))),
  list(study = "Study 6", stage = "raw_mc_and_emc", n = as.integer(sum(as.integer(s6_raw$Diversity) %in% c(2L, 4L)))),
  list(study = "Study 6", stage = "after_quality_exclusions", n = as.integer(nrow(s6_clean))),
  list(study = "Study 6", stage = "clean_cb_vs_mc", n = as.integer(sum(s6_clean$Diversity_f %in% c("CB", "MC")))),
  list(study = "Study 6", stage = "clean_mc_vs_emc", n = as.integer(sum(s6_clean$Diversity_f %in% c("MC", "EMC"))))
))

# Study 6 Whites Included manipulation check: 4-group ANOVA + Tukey HSD
s6_aov <- aov(as.numeric(Whites_Included) ~ Diversity_f, data = s6_clean)
s6_emm <- summary(pairs(emmeans::emmeans(s6_aov, ~ Diversity_f), adjust = "tukey"))
s6_pair_cm  <- s6_emm[s6_emm$contrast == "CB - MC", ]
s6_pair_exc <- s6_emm[s6_emm$contrast == "MC - EMC", ]

s6_exc_vals <- as.numeric(s6_clean$Whites_Included[s6_clean$Diversity_f == "EMC"])
s6_mc_vals  <- as.numeric(s6_clean$Whites_Included[s6_clean$Diversity_f == "MC"])
s6_exc_d    <- lsr::cohensD(s6_mc_vals, s6_exc_vals, method = "pooled")

vals$s6_incl_cm_df    <- list(value = as.numeric(s6_pair_cm$df),         method = "closed_form")
vals$s6_incl_cm_t     <- list(value = as.numeric(s6_pair_cm$t.ratio),    method = "closed_form")
vals$s6_incl_cm_p     <- list(value = as.numeric(s6_pair_cm$p.value),    method = "closed_form")
vals$s6_incl_exc_mean <- list(value = mean(s6_exc_vals, na.rm = TRUE),   method = "closed_form")
vals$s6_incl_exc_sd   <- list(value = sd(s6_exc_vals, na.rm = TRUE),     method = "closed_form")
vals$s6_incl_mc_mean  <- list(value = mean(s6_mc_vals, na.rm = TRUE),    method = "closed_form")
vals$s6_incl_mc_sd    <- list(value = sd(s6_mc_vals, na.rm = TRUE),      method = "closed_form")
vals$s6_incl_exc_df   <- list(value = as.numeric(s6_pair_exc$df),        method = "closed_form")
vals$s6_incl_exc_t    <- list(value = as.numeric(s6_pair_exc$t.ratio),   method = "closed_form")
vals$s6_incl_exc_p    <- list(value = as.numeric(s6_pair_exc$p.value),   method = "closed_form")
vals$s6_incl_exc_d    <- list(value = as.numeric(s6_exc_d),              method = "closed_form")

# Study 6 Table S36: Colorblind (-0.5) vs Multicultural (+0.5)
s6_cbmc <- s6_clean %>%
  filter(Diversity_f %in% c("CB", "MC")) %>%
  transmute(
    policy = ifelse(Diversity_f == "MC", 0.5, -0.5),
    y1 = z_BECUT, y2 = z_Belong_r, y3 = z_NegEmot, y4 = z_GPE_r
  )
fit_s6_cbmc_null <- fit_or_load_brm("s6_cbmc_threat_null", f_mv_null, s6_cbmc, p_mv_null, seed = BASE_SEED + 601L, template = fit_s2_null)
fit_s6_cbmc_alt  <- fit_or_load_brm("s6_cbmc_threat_alt",  f_mv_alt,  s6_cbmc, p_mv_alt,  seed = BASE_SEED + 602L, template = fit_s2_alt)
vals <- c(vals, extract_mv_threat(fit_s6_cbmc_null, fit_s6_cbmc_alt, "ts36", "s6_cbmc_threat", BASE_SEED + 603L))

# Study 6 Table 8: Multicultural (-0.5) vs Exclusive Multicultural (+0.5)
s6_mcemc <- s6_clean %>%
  filter(Diversity_f %in% c("MC", "EMC")) %>%
  transmute(
    policy = ifelse(Diversity_f == "EMC", 0.5, -0.5),
    y1 = z_BECUT, y2 = z_Belong_r, y3 = z_NegEmot, y4 = z_GPE_r
  )
fit_s6_mcemc_null <- fit_or_load_brm("s6_mcemc_threat_null", f_mv_null, s6_mcemc, p_mv_null, seed = BASE_SEED + 611L, template = fit_s2_null)
fit_s6_mcemc_alt  <- fit_or_load_brm("s6_mcemc_threat_alt",  f_mv_alt,  s6_mcemc, p_mv_alt,  seed = BASE_SEED + 612L, template = fit_s2_alt)
vals <- c(vals, extract_mv_threat(fit_s6_mcemc_null, fit_s6_mcemc_alt, "t8", "s6_mcemc_threat", BASE_SEED + 613L, "s6_threat_bf01_text"))

res <- list(values = vals, row_flow = row_flow, warnings = warns)
saveRDS(res, file.path(CHECKPOINT_DIR, "experiments_results.rds"))
message("[Experiments 2-6] Saved ", length(vals), " targets.")
