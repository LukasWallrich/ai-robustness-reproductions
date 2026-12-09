# Independent recode: Study 1 (GSS 2008-2018)
# Targets: s1_n_*, s1_aa_*, s1_zs_* (37 targets, Claim C1)

suppressPackageStartupMessages({
  library(readxl)
  library(dplyr)
})

source("analysis/02_recode/helpers.R")

gss_raw <- suppressWarnings(
  read_excel("data/raw/GSS Raw Data (8.22.19)(JTB).xls", sheet = "Data")
)

# Filter to 2008-2018 waves and Race == White
# Note: GSS workbook provides 3-category Race (White/Black/Other) without a separate Hispanic-origin field.
gss <- gss_raw %>%
  rename(
    year = `Gss year for this respondent`,
    discaff_raw = `Whites hurt by aff. action`,
    affrmact_raw = `Favor preference in hiring blacks`,
    partyid_raw = `Political party affiliation`,
    race = `Race of respondent`,
    sex_raw = `Respondents sex`,
    educ_raw = `Highest year of school completed`,
    age_raw = `Age of respondent`
  ) %>%
  filter(!is.na(year), year >= 2008, race == "White")

# Recode variables per Study 1 Methods (pp. 14-16)
gss <- gss %>%
  mutate(
    year_0 = as.numeric(year) - 2008,
    # AFFRMACT: 1 = Strongly Oppose, 2 = Oppose, 3 = Support, 4 = Strongly Support
    affrmact = case_when(
      affrmact_raw == "Strongly oppose pref" ~ 1,
      affrmact_raw == "Oppose pref" ~ 2,
      affrmact_raw == "Support pref" ~ 3,
      affrmact_raw == "Strongly support pref" ~ 4,
      TRUE ~ NA_real_
    ),
    # DISCAFF: 1 = Not very likely, 2 = Somewhat likely, 3 = Very likely
    discaff = case_when(
      discaff_raw == "Not very likely" ~ 1,
      discaff_raw == "Somewhat likely" ~ 2,
      discaff_raw == "Very likely" ~ 3,
      TRUE ~ NA_real_
    ),
    # SEX: binary, not standardized
    sex = ifelse(sex_raw == "Female", 1, ifelse(sex_raw == "Male", 0, NA_real_)),
    # AGE: continuous, top-coded "89 or older" -> 89
    age = case_when(
      age_raw == "89 or older" ~ 89,
      age_raw %in% c("No answer", "Don't know", "Not applicable") ~ NA_real_,
      TRUE ~ suppressWarnings(as.numeric(age_raw))
    ),
    # EDUC: continuous years of schooling
    educ = case_when(
      educ_raw %in% c("No answer", "Don't know", "Not applicable") ~ NA_real_,
      TRUE ~ suppressWarnings(as.numeric(educ_raw))
    ),
    # PARTYID: 1 = Strong Democrat .. 7 = Strong Republican ("Other party", DK, NA -> NA)
    partyid = case_when(
      partyid_raw == "Strong democrat" ~ 1,
      partyid_raw == "Not str democrat" ~ 2,
      partyid_raw == "Ind,near dem" ~ 3,
      partyid_raw == "Independent" ~ 4,
      partyid_raw == "Ind,near rep" ~ 5,
      partyid_raw == "Not str republican" ~ 6,
      partyid_raw == "Strong republican" ~ 7,
      TRUE ~ NA_real_
    )
  ) %>%
  mutate(
    z_affrmact = zscore(affrmact),
    z_discaff = zscore(discaff),
    z_age = zscore(age),
    z_educ = zscore(educ),
    z_partyid = zscore(partyid)
  )

# Helper to extract OLS term stats
extract_lm_term <- function(fit, term, prefix) {
  sm <- summary(fit)$coefficients
  ci <- confint(fit, level = 0.95)
  out <- list()
  out[[paste0(prefix, "_b")]] <- list(value = unname(sm[term, "Estimate"]), method = "closed_form")
  out[[paste0(prefix, "_se")]] <- list(value = unname(sm[term, "Std. Error"]), method = "closed_form")
  out[[paste0(prefix, "_p")]] <- list(value = unname(sm[term, "Pr(>|t|)"]), method = "closed_form")
  out[[paste0(prefix, "_ci_lo")]] <- list(value = unname(ci[term, 1]), method = "closed_form")
  out[[paste0(prefix, "_ci_hi")]] <- list(value = unname(ci[term, 2]), method = "closed_form")
  out
}

# Fit Study 1 OLS models
m_aa_lin <- lm(z_affrmact ~ year_0, data = gss)
m_aa_quad <- lm(z_affrmact ~ year_0 + I(year_0^2), data = gss)
m_aa_quad_ctrl <- lm(z_affrmact ~ year_0 + I(year_0^2) + sex + z_age + z_educ + z_partyid, data = gss)

m_zs_lin <- lm(z_discaff ~ year_0, data = gss)
m_zs_quad <- lm(z_discaff ~ year_0 + I(year_0^2), data = gss)
m_zs_lin_ctrl <- lm(z_discaff ~ year_0 + sex + z_age + z_educ + z_partyid, data = gss)

# Collect counts and model estimates
yr_counts <- table(gss$year)
vals <- list(
  s1_n_total = list(value = as.integer(nrow(gss)), method = "closed_form"),
  s1_n_2008 = list(value = as.integer(yr_counts[["2008"]]), method = "closed_form"),
  s1_n_2010 = list(value = as.integer(yr_counts[["2010"]]), method = "closed_form"),
  s1_n_2012 = list(value = as.integer(yr_counts[["2012"]]), method = "closed_form"),
  s1_n_2014 = list(value = as.integer(yr_counts[["2014"]]), method = "closed_form"),
  s1_n_2016 = list(value = as.integer(yr_counts[["2016"]]), method = "closed_form"),
  s1_n_2018 = list(value = as.integer(yr_counts[["2018"]]), method = "closed_form")
)

vals <- c(
  vals,
  extract_lm_term(m_aa_lin, "year_0", "s1_aa_lin"),
  extract_lm_term(m_aa_quad, "I(year_0^2)", "s1_aa_quad"),
  extract_lm_term(m_aa_quad_ctrl, "I(year_0^2)", "s1_aa_quad_ctrl"),
  extract_lm_term(m_zs_lin, "year_0", "s1_zs_lin"),
  extract_lm_term(m_zs_quad, "I(year_0^2)", "s1_zs_quad"),
  extract_lm_term(m_zs_lin_ctrl, "year_0", "s1_zs_lin_ctrl")
)

row_flow <- list(
  list(study = "Study 1", stage = "raw_gss_rows", n = as.integer(nrow(gss_raw))),
  list(study = "Study 1", stage = "year_ge_2008_white", n = as.integer(nrow(gss))),
  list(study = "Study 1", stage = "affrmact_valid", n = as.integer(sum(!is.na(gss$affrmact)))),
  list(study = "Study 1", stage = "affrmact_ctrl_complete", n = as.integer(nobs(m_aa_quad_ctrl))),
  list(study = "Study 1", stage = "discaff_valid", n = as.integer(sum(!is.na(gss$discaff)))),
  list(study = "Study 1", stage = "discaff_ctrl_complete", n = as.integer(nobs(m_zs_lin_ctrl)))
)

res <- list(
  values = vals,
  row_flow = row_flow,
  warnings = list("Study 1 GSS extract lacks a separate Hispanic-origin field; filtered by Race == 'White' and year >= 2008.")
)

saveRDS(res, file.path(CHECKPOINT_DIR, "study1_results.rds"))
message("[Study 1] Saved ", length(vals), " targets.")
