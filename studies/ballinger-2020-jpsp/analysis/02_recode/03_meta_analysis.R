# Independent recode: Internal Meta-Analysis (Tables 9 and 10)
# Targets: meta_n_total, meta_k_studies, meta_threat_bf01_text, meta_incl_bf01_text,
#          t9_* (45 targets), t10_* (84 targets)

suppressPackageStartupMessages({
  library(readxl)
  library(dplyr)
})

source("analysis/02_recode/helpers.R")

vals <- list()
row_flow <- list()
warns <- list()

# Load unstandardized pooled workbook across all 7 studies and standardize properly within study
# (Bypassing the Study 4 standardization arithmetic bug present in the pre-standardized workbook)
mau_path <- "data/raw/WR+DE Meta-Analysis Aggregate Data Unstandardized.xlsx"
sheets <- excel_sheets(mau_path)
mau_list <- lapply(sheets, function(sh) {
  d <- read_excel(mau_path, sheet = sh, na = c("", "NA"))
  d$Study <- as.character(d$Study)
  d$Sheet <- sh
  d
})
mau_raw <- bind_rows(mau_list)

warns <- c(warns, list(
  "Meta-analysis standardized workbook inherits Study 4's x - mean/sd bug; recode loads the unstandardized workbook and standardizes each measure within study among eligible White participants (Race == 8)."
))

vals$meta_n_total   <- list(value = as.integer(nrow(mau_raw)), method = "closed_form")
vals$meta_k_studies <- list(value = as.integer(length(sheets)), method = "closed_form")

# Filter to eligible White participants (Race == 8) and standardize within study
# Retain data-quality-check failures (Master_Outlier == 1) per Methods text (N = 1,998 total; n = 1,417 CB/MC)
ma_white <- mau_raw %>%
  filter(Race == 8) %>%
  group_by(Study) %>%
  mutate(
    z_GD_Valued        = zscore(GD_Valued),
    z_Whites_Included  = zscore(Whites_Included),
    z_Whites_Valued    = zscore(Whites_Valued),
    z_Minorities_Valued = zscore(Minorities_Valued),
    z_BECUT            = zscore(BECUT),
    z_Belong_r         = zscore(Belong_r),
    z_NegEmot          = zscore(NegEmot),
    z_GPE_r            = zscore(GPE_r),
    z_LEI              = zscore(LEI),
    z_NTB              = zscore(NTB),
    z_Conservatism     = zscore(Conservatism)
  ) %>%
  ungroup()

ma_cbmc <- ma_white %>%
  filter(Diversity %in% c("CB", "MC")) %>%
  mutate(
    Study = factor(Study),
    policy = ifelse(Diversity == "MC", 0.5, -0.5),
    coworker = case_when(
      CoworkerRace == "White" ~ -0.5,
      CoworkerRace == "Black" ~ 0.5,
      TRUE ~ NA_real_
    )
  )

row_flow <- c(row_flow, list(
  list(study = "Meta-Analysis", stage = "total_pooled_rows", n = as.integer(nrow(mau_raw))),
  list(study = "Meta-Analysis", stage = "eligible_white_all_conditions", n = as.integer(nrow(ma_white))),
  list(study = "Meta-Analysis", stage = "eligible_white_cb_mc", n = as.integer(nrow(ma_cbmc))),
  list(study = "Meta-Analysis", stage = "cb_mc_complete_4dvs_threat", n = as.integer(sum(complete.cases(ma_cbmc[, c("z_BECUT","z_Belong_r","z_NegEmot","z_GPE_r")]))))
))

# ==============================================================================
# TABLE 9: MULTILEVEL BAYESIAN MANOVA (Identity Threat) & ANOVAS (Exclusion/Valuing)
# ==============================================================================

# 1) Multivariate identity threat (participants nested in Study, random intercept)
# Note: Study 6p lacks GPE_r, so complete-case multivariate model uses 6 studies (n = 1,354),
# while per-row N targets record per-variable non-missing White CB/MC counts (1417, 1417, 1417, 1354).
vals$t9_bias_n   <- list(value = as.integer(sum(!is.na(ma_cbmc$z_BECUT))),    method = "closed_form")
vals$t9_belong_n <- list(value = as.integer(sum(!is.na(ma_cbmc$z_Belong_r))), method = "closed_form")
vals$t9_negaff_n <- list(value = as.integer(sum(!is.na(ma_cbmc$z_NegEmot))),  method = "closed_form")
vals$t9_perf_n   <- list(value = as.integer(sum(!is.na(ma_cbmc$z_GPE_r))),    method = "closed_form")

f_ml_mv_null <- brms::bf(mvbind(y1, y2, y3, y4) ~ 1 + (1 | Study)) + brms::set_rescor(TRUE)
f_ml_mv_alt  <- brms::bf(mvbind(y1, y2, y3, y4) ~ 1 + policy + (1 | Study)) + brms::set_rescor(TRUE)
p_ml_mv_null <- make_recode_priors(multivariate = TRUE, has_slopes = FALSE, multilevel = TRUE)
p_ml_mv_alt  <- make_recode_priors(multivariate = TRUE, has_slopes = TRUE,  multilevel = TRUE)

df_t9_mv <- ma_cbmc %>%
  transmute(Study = Study, policy = policy, y1 = z_BECUT, y2 = z_Belong_r, y3 = z_NegEmot, y4 = z_GPE_r) %>%
  filter(complete.cases(.)) %>%
  mutate(Study = droplevels(Study))

fit_t9_mv_null <- fit_or_load_brm("t9_threat_null", f_ml_mv_null, df_t9_mv, p_ml_mv_null,
                                  seed = BASE_SEED + 901L, adapt_delta = 0.95)
fit_t9_mv_alt  <- fit_or_load_brm("t9_threat_alt",  f_ml_mv_alt,  df_t9_mv, p_ml_mv_alt,
                                  seed = BASE_SEED + 902L, adapt_delta = 0.95)

vals <- c(
  vals,
  extract_par_targets(fit_t9_mv_alt, "b_y1_policy", "t9_bias"),
  extract_par_targets(fit_t9_mv_alt, "b_y2_policy", "t9_belong"),
  extract_par_targets(fit_t9_mv_alt, "b_y3_policy", "t9_negaff"),
  extract_par_targets(fit_t9_mv_alt, "b_y4_policy", "t9_perf")
)
bf_t9_threat <- compute_bf01(fit_t9_mv_null, fit_t9_mv_alt, "t9_threat", BASE_SEED + 903L, repetitions = 5L)
vals$t9_threat_bf01        <- bf_t9_threat
vals$meta_threat_bf01_text <- bf_t9_threat

# 2) Univariate multilevel models: Group differences valued, Whites included, Whites' diff valued, Minorities' diff valued
f_ml_uv_null <- brms::bf(y ~ 1 + (1 | Study))
f_ml_uv_alt  <- brms::bf(y ~ 1 + policy + (1 | Study))
p_ml_uv_null <- make_recode_priors(multivariate = FALSE, has_slopes = FALSE, multilevel = TRUE)
p_ml_uv_alt  <- make_recode_priors(multivariate = FALSE, has_slopes = TRUE,  multilevel = TRUE)

uv_specs <- list(
  list(col = "z_GD_Valued",         prefix = "t9_gdval", seed_off = 910L, text_bf = NULL),
  list(col = "z_Whites_Included",   prefix = "t9_incl",  seed_off = 920L, text_bf = "meta_incl_bf01_text"),
  list(col = "z_Whites_Valued",     prefix = "t9_wval",  seed_off = 930L, text_bf = NULL),
  list(col = "z_Minorities_Valued", prefix = "t9_mval",  seed_off = 940L, text_bf = NULL)
)

tmpl_ml_uv_null <- NULL
tmpl_ml_uv_alt  <- NULL

for (sp in uv_specs) {
  df_uv <- ma_cbmc %>%
    transmute(Study = Study, policy = policy, y = .data[[sp$col]]) %>%
    filter(complete.cases(.)) %>%
    mutate(Study = droplevels(Study))

  vals[[paste0(sp$prefix, "_n")]] <- list(value = as.integer(nrow(df_uv)), method = "closed_form")

  f0 <- fit_or_load_brm(paste0(sp$prefix, "_null"), f_ml_uv_null, df_uv, p_ml_uv_null,
                        seed = BASE_SEED + sp$seed_off + 1L, template = tmpl_ml_uv_null, adapt_delta = 0.95)
  f1 <- fit_or_load_brm(paste0(sp$prefix, "_alt"),  f_ml_uv_alt,  df_uv, p_ml_uv_alt,
                        seed = BASE_SEED + sp$seed_off + 2L, template = tmpl_ml_uv_alt,  adapt_delta = 0.95)
  if (is.null(tmpl_ml_uv_null)) tmpl_ml_uv_null <- f0
  if (is.null(tmpl_ml_uv_alt))  tmpl_ml_uv_alt  <- f1

  vals <- c(vals, extract_par_targets(f1, "b_policy", sp$prefix))
  bf_uv <- compute_bf01(f0, f1, sp$prefix, BASE_SEED + sp$seed_off + 3L, repetitions = 5L)
  vals[[paste0(sp$prefix, "_bf01")]] <- bf_uv
  if (!is.null(sp$text_bf)) {
    vals[[sp$text_bf]] <- bf_uv
  }
}

# ==============================================================================
# TABLE 10: MULTILEVEL MULTIVARIATE MODERATION MODELS (Claim C5)
# Main effects: mvbind(y1, y2, y3, y4) ~ 1 + policy + mod + (1 | Study)
# Interaction:  mvbind(y1, y2, y3, y4) ~ 1 + policy + mod + policy:mod + (1 | Study)
# ==============================================================================
f_mod_main <- brms::bf(mvbind(y1, y2, y3, y4) ~ 1 + policy + mod + (1 | Study)) + brms::set_rescor(TRUE)
f_mod_int  <- brms::bf(mvbind(y1, y2, y3, y4) ~ 1 + policy + mod + policy:mod + (1 | Study)) + brms::set_rescor(TRUE)
p_mod_main <- make_recode_priors(multivariate = TRUE, has_slopes = TRUE, multilevel = TRUE)
p_mod_int  <- make_recode_priors(multivariate = TRUE, has_slopes = TRUE, multilevel = TRUE)

mod_specs <- list(
  list(col = "z_LEI",          prefix = "t10_ethid", seed_off = 1010L),
  list(col = "z_NTB",          prefix = "t10_ntb",   seed_off = 1020L),
  list(col = "z_Conservatism", prefix = "t10_pol",   seed_off = 1030L),
  list(col = "coworker",       prefix = "t10_cow",   seed_off = 1040L)
)

tmpl_mod_main <- NULL
tmpl_mod_int  <- NULL

for (ms in mod_specs) {
  # Per-DV non-missing counts with non-missing moderator
  has_mod <- !is.na(ma_cbmc[[ms$col]])
  vals[[paste0(ms$prefix, "_bias_n")]]   <- list(value = as.integer(sum(has_mod & !is.na(ma_cbmc$z_BECUT))),    method = "closed_form")
  vals[[paste0(ms$prefix, "_belong_n")]] <- list(value = as.integer(sum(has_mod & !is.na(ma_cbmc$z_Belong_r))), method = "closed_form")
  vals[[paste0(ms$prefix, "_negaff_n")]] <- list(value = as.integer(sum(has_mod & !is.na(ma_cbmc$z_NegEmot))),  method = "closed_form")
  vals[[paste0(ms$prefix, "_perf_n")]]   <- list(value = as.integer(sum(has_mod & !is.na(ma_cbmc$z_GPE_r))),    method = "closed_form")

  df_mod <- ma_cbmc %>%
    transmute(
      Study = Study,
      policy = policy,
      mod = .data[[ms$col]],
      y1 = z_BECUT, y2 = z_Belong_r, y3 = z_NegEmot, y4 = z_GPE_r
    ) %>%
    filter(complete.cases(.)) %>%
    mutate(Study = droplevels(Study))

  row_flow <- c(row_flow, list(
    list(study = "Meta-Analysis", stage = paste0(ms$prefix, "_complete_4dvs"), n = as.integer(nrow(df_mod)))
  ))

  f_main <- fit_or_load_brm(paste0(ms$prefix, "_main"), f_mod_main, df_mod, p_mod_main,
                            seed = BASE_SEED + ms$seed_off + 1L, template = tmpl_mod_main, adapt_delta = 0.95)
  f_int  <- fit_or_load_brm(paste0(ms$prefix, "_int"),  f_mod_int,  df_mod, p_mod_int,
                            seed = BASE_SEED + ms$seed_off + 2L, template = tmpl_mod_int,  adapt_delta = 0.95)
  if (is.null(tmpl_mod_main)) tmpl_mod_main <- f_main
  if (is.null(tmpl_mod_int))  tmpl_mod_int  <- f_int

  vals <- c(
    vals,
    extract_par_targets(f_int, "b_y1_policy:mod", paste0(ms$prefix, "_bias")),
    extract_par_targets(f_int, "b_y2_policy:mod", paste0(ms$prefix, "_belong")),
    extract_par_targets(f_int, "b_y3_policy:mod", paste0(ms$prefix, "_negaff")),
    extract_par_targets(f_int, "b_y4_policy:mod", paste0(ms$prefix, "_perf"))
  )
  bf_mod <- compute_bf01(f_main, f_int, ms$prefix, BASE_SEED + ms$seed_off + 3L, repetitions = 5L)
  vals[[paste0(ms$prefix, "_bf01")]] <- bf_mod
}

res <- list(values = vals, row_flow = row_flow, warnings = warns)
saveRDS(res, file.path(CHECKPOINT_DIR, "meta_results.rds"))
message("[Meta-Analysis] Saved ", length(vals), " targets.")
