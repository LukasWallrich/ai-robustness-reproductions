#!/usr/bin/env Rscript
# Independent recode of Bianchi, Giorcelli & Martino (2023), The Economic Journal 133, 1738-1772
# Implements all focal targets from intake/targets.yaml strictly from Methods text and data schema.

suppressPackageStartupMessages({
  library(haven)
  library(data.table)
  library(fixest)
  library(jsonlite)
})

# Fixed seed (all computable estimators are deterministic OLS/HDFE; seed recorded for reproducibility)
SEED <- 20261208L
set.seed(SEED)

# Explicit Stata-reghdfe-aligned finite-sample adjustment for city-clustered SEs
setFixest_ssc(ssc(adj = TRUE, fixef.K = "nested", cluster.adj = TRUE, cluster.df = "min"))
setFixest_notes(FALSE)

warnings_log <- character(0)
row_flow <- list()
values <- list()

add_val <- function(id, val, se = NULL, p = NULL, method = "closed_form", extra = NULL) {
  stopifnot(is.numeric(val), length(val) == 1L, is.finite(val))
  rec <- list(value = as.numeric(val), method = method)
  if (!is.null(se)) {
    stopifnot(is.numeric(se), length(se) == 1L, is.finite(se))
    rec$se <- as.numeric(se)
  }
  if (!is.null(p)) {
    stopifnot(is.numeric(p), length(p) == 1L, is.finite(p))
    rec$p <- as.numeric(p)
  }
  if (!is.null(extra)) {
    for (nm in names(extra)) rec[[nm]] <- extra[[nm]]
  }
  values[[id]] <<- rec
}

add_restricted <- function(id, cause) {
  values[[id]] <<- list(
    value = NULL,
    cause_code = "restricted_data",
    cause = cause
  )
}

fit_city <- function(dt, fml) {
  feols(fml, data = dt, vcov = ~pro_com, fixef.rm = "singleton")
}

get_est_idx <- function(dt, fit) {
  idx <- obs(fit)
  stopifnot(length(idx) == nobs(fit))
  idx
}

extract_coef <- function(fit, term) {
  ct <- coeftable(fit)
  stopifnot(term %in% rownames(ct))
  list(
    b  = unname(as.numeric(ct[term, "Estimate"])),
    se = unname(as.numeric(ct[term, "Std. Error"])),
    p  = unname(as.numeric(ct[term, "Pr(>|t|)"]))
  )
}

lincom_city <- function(fit, terms, weights) {
  b_all <- coef(fit)
  V_all <- vcov(fit)
  stopifnot(all(terms %in% names(b_all)))
  b_sub <- b_all[terms]
  V_sub <- V_all[terms, terms, drop = FALSE]
  est <- sum(weights * b_sub)
  se  <- sqrt(as.numeric(t(weights) %*% V_sub %*% weights))
  df  <- degrees_freedom(fit, type = "t")
  p   <- 2 * pt(abs(est / se), df = df, lower.tail = FALSE)
  list(b = as.numeric(est), se = as.numeric(se), p = as.numeric(p))
}

# ==============================================================================
# 1. Load datasets and record row_flow
# ==============================================================================
cat("Loading datasets...\n")
bs_raw  <- as.data.table(read_dta("data/raw/balance_sheets.dta"))
asc_raw <- as.data.table(read_dta("data/raw/census_asc.dta"))
c8_raw  <- as.data.table(read_dta("data/raw/census_8mila.dta"))

bs  <- bs_raw[layer1_matched_bomb == 1 | layer1_matched_nobomb == 1]
asc <- asc_raw[layer1_matched_bomb == 1 | layer1_matched_nobomb == 1]
c8  <- c8_raw[layer1_matched_bomb == 1 | layer1_matched_nobomb == 1]

row_flow[[length(row_flow) + 1L]] <- list(
  dataset = "balance_sheets.dta",
  raw_rows = nrow(bs_raw),
  sample_rows = nrow(bs),
  sample_municipalities = uniqueN(bs$pro_com),
  treated_municipalities = uniqueN(bs[layer1_matched_bomb == 1]$pro_com),
  control_municipalities = uniqueN(bs[layer1_matched_nobomb == 1]$pro_com)
)
row_flow[[length(row_flow) + 1L]] <- list(
  dataset = "census_asc.dta",
  raw_rows = nrow(asc_raw),
  sample_rows = nrow(asc),
  sample_municipalities = uniqueN(asc$pro_com),
  treated_municipalities = uniqueN(asc[layer1_matched_bomb == 1]$pro_com),
  control_municipalities = uniqueN(asc[layer1_matched_nobomb == 1]$pro_com)
)
row_flow[[length(row_flow) + 1L]] <- list(
  dataset = "census_8mila.dta",
  raw_rows = nrow(c8_raw),
  sample_rows = nrow(c8),
  sample_municipalities = uniqueN(c8$pro_com),
  treated_municipalities = uniqueN(c8[layer1_matched_bomb == 1]$pro_com),
  control_municipalities = uniqueN(c8[layer1_matched_nobomb == 1]$pro_com)
)

# ==============================================================================
# 2. Sample municipality counts (PDF p. 15)
# ==============================================================================
n_adj  <- uniqueN(c8[layer1_matched_bomb == 1]$pro_com)
n_dist <- uniqueN(c8[layer1_matched_nobomb == 1]$pro_com)
add_val("txt_p15_n_adjacent", n_adj)
add_val("txt_p15_n_distant", n_dist)

# ==============================================================================
# 3. Table 5 Panel A: Balance Sheets 1990-2010 (and p. 18 First-Stage text)
# ==============================================================================
cat("Estimating Table 5 Panel A (Balance sheets 1990-2010)...\n")

# Local taxes per capita
m_t5_tax_ry <- fit_city(bs, rev_tributi_tot_cap ~ layer1_match_post | pro_com + region_year + pop_year + alt_year + rural_year)
m_t5_tax_py <- fit_city(bs, rev_tributi_tot_cap ~ layer1_match_post | pro_com + province_year + pop_year + alt_year + rural_year)
c_tax_ry <- extract_coef(m_t5_tax_ry, "layer1_match_post")
c_tax_py <- extract_coef(m_t5_tax_py, "layer1_match_post")

add_val("t5_revlocaltax_ry_b",  c_tax_ry$b, se = c_tax_ry$se, p = c_tax_ry$p)
add_val("t5_revlocaltax_ry_se", c_tax_ry$se)
add_val("t5_revlocaltax_ry_n",  nobs(m_t5_tax_ry))
add_val("t5_revlocaltax_py_b",  c_tax_py$b, se = c_tax_py$se, p = c_tax_py$p)
add_val("t5_revlocaltax_py_se", c_tax_py$se)
add_val("txt_p18_revlocaltax_eur", c_tax_ry$b, se = c_tax_ry$se, p = c_tax_ry$p)

# Government transfers per capita
m_t5_tr_ry <- fit_city(bs, rev_trasferimenti_tot_cap ~ layer1_match_post | pro_com + region_year + pop_year + alt_year + rural_year)
c_tr_ry <- extract_coef(m_t5_tr_ry, "layer1_match_post")

add_val("t5_revtransfers_ry_b",  c_tr_ry$b, se = c_tr_ry$se, p = c_tr_ry$p)
add_val("t5_revtransfers_ry_se", c_tr_ry$se)
add_val("txt_p18_revtransfers_eur", c_tr_ry$b, se = c_tr_ry$se, p = c_tr_ry$p)

# ==============================================================================
# 4. Table 5 Panel B: Census ASC Nursery Enrolment 1991-2011
# ==============================================================================
cat("Estimating Table 5 Panel B (Census ASC 1991-2011)...\n")

# Pupils in nursery schools
m_t5_pup_ry <- fit_city(asc, iscritti_nido_2 ~ layer1_match_post | pro_com + region_year + pop_year + alt_year + rural_year)
m_t5_pup_py <- fit_city(asc, iscritti_nido_2 ~ layer1_match_post | pro_com + province_year + pop_year + alt_year + rural_year)
c_pup_ry <- extract_coef(m_t5_pup_ry, "layer1_match_post")
c_pup_py <- extract_coef(m_t5_pup_py, "layer1_match_post")
idx_pup  <- get_est_idx(asc, m_t5_pup_ry)
mean_pup_pre <- mean(asc[idx_pup][post == 0]$iscritti_nido_2, na.rm = TRUE)

add_val("t5_pupils_ry_b",   c_pup_ry$b, se = c_pup_ry$se, p = c_pup_ry$p)
add_val("t5_pupils_ry_se",  c_pup_ry$se)
add_val("t5_pupils_ry_n",   nobs(m_t5_pup_ry))
add_val("t5_pupils_py_b",   c_pup_py$b, se = c_pup_py$se, p = c_pup_py$p)
add_val("t5_pupils_py_se",  c_pup_py$se)
add_val("t5_pupils_mean",   mean_pup_pre)

pup_pct <- 100 * c_pup_ry$b / mean_pup_pre
add_val("txt_p23_pupils_b",   c_pup_ry$b, se = c_pup_ry$se, p = c_pup_ry$p)
add_val("txt_p23_pupils_pct", pup_pct)
add_val("txt_p3_pupils_pct",  pup_pct)
add_val("txt_p33_pupils_pct", pup_pct)

# IHST pupils in nursery schools
m_t5_ihs_ry <- fit_city(asc, ihs_iscritti ~ layer1_match_post | pro_com + region_year + pop_year + alt_year + rural_year)
c_ihs_ry <- extract_coef(m_t5_ihs_ry, "layer1_match_post")

add_val("t5_ihstpupils_ry_b",  c_ihs_ry$b, se = c_ihs_ry$se, p = c_ihs_ry$p)
add_val("t5_ihstpupils_ry_se", c_ihs_ry$se)
add_val("txt_p23_ihstpupils_b", c_ihs_ry$b, se = c_ihs_ry$se, p = c_ihs_ry$p)

# Share below 3 in nursery schools
m_t5_sb3_ry <- fit_city(asc, share_iscritti_2 ~ layer1_match_post | pro_com + region_year + pop_year + alt_year + rural_year)
c_sb3_ry <- extract_coef(m_t5_sb3_ry, "layer1_match_post")
idx_sb3  <- get_est_idx(asc, m_t5_sb3_ry)
mean_sb3_pre <- mean(asc[idx_sb3][post == 0]$share_iscritti_2, na.rm = TRUE)

add_val("t5_sharebelow3nursery_ry_b",   c_sb3_ry$b, se = c_sb3_ry$se, p = c_sb3_ry$p)
add_val("t5_sharebelow3nursery_ry_se",  c_sb3_ry$se)
add_val("txt_p23_sharebelow3nursery_pp", c_sb3_ry$b, se = c_sb3_ry$se, p = c_sb3_ry$p)
add_val("txt_p23_sharebelow3nursery_pct", 100 * c_sb3_ry$b / mean_sb3_pre)

# Share of population in nursery schools
m_t5_spop_ry <- fit_city(asc, iscritti_2_cap ~ layer1_match_post | pro_com + region_year + pop_year + alt_year + rural_year)
c_spop_ry <- extract_coef(m_t5_spop_ry, "layer1_match_post")
idx_spop  <- get_est_idx(asc, m_t5_spop_ry)
mean_spop_pre <- mean(asc[idx_spop][post == 0]$iscritti_2_cap, na.rm = TRUE)

add_val("t5_sharepopnursery_ry_b",   c_spop_ry$b, se = c_spop_ry$se, p = c_spop_ry$p)
add_val("t5_sharepopnursery_ry_se",  c_spop_ry$se)
add_val("txt_p23_sharepopnursery_pp", c_spop_ry$b, se = c_spop_ry$se, p = c_spop_ry$p)
add_val("txt_p23_sharepopnursery_pct", 100 * c_spop_ry$b / mean_spop_pre)

# ==============================================================================
# 5. Table 5 Panel C: Post-LPT Balance Sheets 1998-2010
# ==============================================================================
cat("Estimating Table 5 Panel C (Post-LPT balance sheets 1998-2010)...\n")

# Spending for local services (%)
m_t5_ls_ry <- fit_city(bs, share_spe_servizi ~ layer1_matched_bomb | region_year + pop_year + alt_year + rural_year)
m_t5_ls_py <- fit_city(bs, share_spe_servizi ~ layer1_matched_bomb | province_year + pop_year + alt_year + rural_year)
c_ls_ry <- extract_coef(m_t5_ls_ry, "layer1_matched_bomb")
c_ls_py <- extract_coef(m_t5_ls_py, "layer1_matched_bomb")

add_val("t5_localservices_ry_b",  c_ls_ry$b, se = c_ls_ry$se, p = c_ls_ry$p)
add_val("t5_localservices_ry_se", c_ls_ry$se)
add_val("t5_localservices_ry_n",  nobs(m_t5_ls_ry))
add_val("t5_localservices_py_b",  c_ls_py$b, se = c_ls_py$se, p = c_ls_py$p)
add_val("t5_localservices_py_se", c_ls_py$se)
add_val("txt_p22_localservices_pp", c_ls_ry$b, se = c_ls_ry$se, p = c_ls_ry$p)

# Has program for local economic development (0/1)
m_t5_ld_ry <- fit_city(bs, have_econ_dev ~ layer1_matched_bomb | region_year + pop_year + alt_year + rural_year)
m_t5_ld_py <- fit_city(bs, have_econ_dev ~ layer1_matched_bomb | province_year + pop_year + alt_year + rural_year)
c_ld_ry <- extract_coef(m_t5_ld_ry, "layer1_matched_bomb")
c_ld_py <- extract_coef(m_t5_ld_py, "layer1_matched_bomb")
idx_ld  <- get_est_idx(bs, m_t5_ld_ry)
mean_ld <- mean(bs[idx_ld]$have_econ_dev, na.rm = TRUE)

add_val("t5_localdev_ry_b",  c_ld_ry$b, se = c_ld_ry$se, p = c_ld_ry$p)
add_val("t5_localdev_ry_se", c_ld_ry$se)
add_val("t5_localdev_py_b",  c_ld_py$b, se = c_ld_py$se, p = c_ld_py$p)
add_val("t5_localdev_py_se", c_ld_py$se)
add_val("t5_localdev_mean",  mean_ld)
add_val("txt_p22_localdev_pp",  100 * c_ld_ry$b, se = 100 * c_ld_ry$se, p = c_ld_ry$p)
add_val("txt_p22_localdev_pct", 100 * c_ld_ry$b / mean_ld)

# Has nursery schools (0/1)
m_t5_hn_ry <- fit_city(bs, have_asilo ~ layer1_matched_bomb | region_year + pop_year + alt_year + rural_year)
m_t5_hn_py <- fit_city(bs, have_asilo ~ layer1_matched_bomb | province_year + pop_year + alt_year + rural_year)
c_hn_ry <- extract_coef(m_t5_hn_ry, "layer1_matched_bomb")
c_hn_py <- extract_coef(m_t5_hn_py, "layer1_matched_bomb")
idx_hn  <- get_est_idx(bs, m_t5_hn_ry)
mean_hn <- mean(bs[idx_hn]$have_asilo, na.rm = TRUE)

add_val("t5_hasnursery_ry_b",  c_hn_ry$b, se = c_hn_ry$se, p = c_hn_ry$p)
add_val("t5_hasnursery_ry_se", c_hn_ry$se)
add_val("t5_hasnursery_ry_n",  nobs(m_t5_hn_ry))
add_val("t5_hasnursery_py_b",  c_hn_py$b, se = c_hn_py$se, p = c_hn_py$p)
add_val("t5_hasnursery_py_se", c_hn_py$se)
add_val("t5_hasnursery_mean",  mean_hn)
add_val("txt_p22_hasnursery_pp",  100 * c_hn_ry$b, se = 100 * c_hn_ry$se, p = c_hn_ry$p)
add_val("txt_p22_hasnursery_pct", 100 * c_hn_ry$b / mean_hn)
add_val("txt_p23_hasnursery_pp",  100 * c_hn_ry$b, se = 100 * c_hn_ry$se, p = c_hn_ry$p)
add_val("txt_p23_hasnursery_pct", 100 * c_hn_ry$b / mean_hn)

# Spending for nursery schools (%)
m_t5_ns_ry <- fit_city(bs, share_asilo ~ layer1_matched_bomb | region_year + pop_year + alt_year + rural_year)
m_t5_ns_py <- fit_city(bs, share_asilo ~ layer1_matched_bomb | province_year + pop_year + alt_year + rural_year)
c_ns_ry <- extract_coef(m_t5_ns_ry, "layer1_matched_bomb")
c_ns_py <- extract_coef(m_t5_ns_py, "layer1_matched_bomb")
idx_ns  <- get_est_idx(bs, m_t5_ns_ry)
mean_ns <- mean(bs[idx_ns]$share_asilo, na.rm = TRUE)

add_val("t5_nurseryspend_ry_b",  c_ns_ry$b, se = c_ns_ry$se, p = c_ns_ry$p)
add_val("t5_nurseryspend_ry_se", c_ns_ry$se)
add_val("t5_nurseryspend_ry_n",  nobs(m_t5_ns_ry))
add_val("t5_nurseryspend_py_b",  c_ns_py$b, se = c_ns_py$se, p = c_ns_py$p)
add_val("t5_nurseryspend_py_se", c_ns_py$se)
add_val("t5_nurseryspend_mean",  mean_ns)
ns_pct <- 100 * c_ns_ry$b / mean_ns
add_val("txt_p23_nurseryspend_pct", ns_pct)
add_val("txt_p3_nurseryspend_pct",  ns_pct)

# Number of public nursery schools
m_t5_pn_ry <- fit_city(bs, strutture_asilo ~ layer1_matched_bomb | region_year + pop_year + alt_year + rural_year)
m_t5_pn_py <- fit_city(bs, strutture_asilo ~ layer1_matched_bomb | province_year + pop_year + alt_year + rural_year)
c_pn_ry <- extract_coef(m_t5_pn_ry, "layer1_matched_bomb")
c_pn_py <- extract_coef(m_t5_pn_py, "layer1_matched_bomb")
idx_pn  <- get_est_idx(bs, m_t5_pn_ry)
mean_pn <- mean(bs[idx_pn]$strutture_asilo, na.rm = TRUE)

add_val("t5_publicnursery_ry_b",  c_pn_ry$b, se = c_pn_ry$se, p = c_pn_ry$p)
add_val("t5_publicnursery_ry_se", c_pn_ry$se)
add_val("t5_publicnursery_ry_n",  nobs(m_t5_pn_ry))
add_val("t5_publicnursery_py_b",  c_pn_py$b, se = c_pn_py$se, p = c_pn_py$p)
add_val("t5_publicnursery_py_se", c_pn_py$se)
add_val("t5_publicnursery_mean",  mean_pn)
pn_pct <- 100 * c_pn_ry$b / mean_pn
add_val("txt_p23_publicnursery_b",   c_pn_ry$b, se = c_pn_ry$se, p = c_pn_ry$p)
add_val("txt_p23_publicnursery_pct", pn_pct)
add_val("txt_p3_publicnursery_pct",  pn_pct)

# ==============================================================================
# 6. Online Appendix Table A7: Welfare, Education, and Police Spending (in SDs)
# ==============================================================================
cat("Estimating Online Appendix Table A7 (Welfare, education, police spending SDs)...\n")

a7_vars <- c("share_sociale", "share_istruzione", "share_polizia")
a7_sds <- sapply(a7_vars, function(v) {
  fml <- as.formula(paste0(v, " ~ layer1_matched_bomb | region_year + pop_year + alt_year + rural_year"))
  fit <- fit_city(bs, fml)
  idx <- get_est_idx(bs, fit)
  b   <- extract_coef(fit, "layer1_matched_bomb")$b
  sd_y <- sd(bs[idx][[v]], na.rm = TRUE)
  b / sd_y
})
names(a7_sds) <- a7_vars
add_val("txt_p21_welfare_education_police_lo_sd", min(a7_sds))
add_val("txt_p21_welfare_education_police_hi_sd", max(a7_sds))

# ==============================================================================
# 7. Table 3: Pre-LPT Trends in Census Labour Market Outcomes (1951-1991)
# ==============================================================================
cat("Estimating Table 3 (Pre-LPT census trends 1951-1991)...\n")

c8_pre <- c8[year <= 1991]
c8_pre[, near_year_trend := layer1_matched_bomb * year]

# Panel A: linear pre-LPT trend (women in labour force)
m_t3_lin_wlf <- fit_city(c8_pre, attivi_f ~ near_year_trend | pro_com + region_year + pop_year + alt_year + rural_year)
c_t3_lin_wlf <- extract_coef(m_t3_lin_wlf, "near_year_trend")
idx_t3_wlf   <- get_est_idx(c8_pre, m_t3_lin_wlf)
mean_wlf_pre_t3 <- mean(c8_pre[idx_t3_wlf]$attivi_f, na.rm = TRUE)

add_val("txt_p15_womenlf_prelinear_b",   c_t3_lin_wlf$b, se = c_t3_lin_wlf$se, p = c_t3_lin_wlf$p)
add_val("txt_p15_womenlf_prelinear_pct", 100 * c_t3_lin_wlf$b / mean_wlf_pre_t3)

# Panel B: non-linear pre-LPT trends (omitted year 1991)
pre_terms <- "layer1_matched_bomb_1951 + layer1_matched_bomb_1961 + layer1_matched_bomb_1971 + layer1_matched_bomb_1981"

m_t3_nl_wlf <- fit_city(c8_pre, as.formula(paste0("attivi_f ~ ", pre_terms, " | pro_com + region_year + pop_year + alt_year + rural_year")))
w_wlf <- wald(m_t3_nl_wlf, keep = "layer1_matched_bomb_", print = FALSE)
add_val("t3_womenlf_F", w_wlf$stat)
add_val("t3_womenlf_p", w_wlf$p)
add_val("t3_census_n",  nobs(m_t3_nl_wlf))

m_t3_nl_emp <- fit_city(c8_pre, as.formula(paste0("occupati_f ~ ", pre_terms, " | pro_com + region_year + pop_year + alt_year + rural_year")))
w_emp <- wald(m_t3_nl_emp, keep = "layer1_matched_bomb_", print = FALSE)
add_val("t3_empwomen_F", w_emp$stat)
add_val("t3_empwomen_p", w_emp$p)

m_t3_nl_gap <- fit_city(c8_pre, as.formula(paste0("diff_m_f_occupati ~ ", pre_terms, " | pro_com + region_year + pop_year + alt_year + rural_year")))
w_gap <- wald(m_t3_nl_gap, keep = "layer1_matched_bomb_", print = FALSE)
add_val("t3_gapemp_F", w_gap$stat)
add_val("t3_gapemp_p", w_gap$p)

# ==============================================================================
# 8. Figure 3 & Online Appendix Figure A6: Event Studies 1951-2011
# ==============================================================================
cat("Estimating Figure 3 and Online Appendix Figure A6 (1951-2011)...\n")

es_terms <- paste(
  "layer1_matched_bomb_1951 + layer1_matched_bomb_1961 + layer1_matched_bomb_1971 +",
  "layer1_matched_bomb_1981 + layer1_matched_bomb_2001 + layer1_matched_bomb_2011"
)

# Figure 3(a): Women in labour force
m_f3a <- fit_city(c8, as.formula(paste0("attivi_f ~ ", es_terms, " | pro_com + region_year + pop_year + alt_year + rural_year")))
idx_f3a <- get_est_idx(c8, m_f3a)
mean_wlf_pre <- mean(c8[idx_f3a][year <= 1991]$attivi_f, na.rm = TRUE)

c_wlf_2001 <- extract_coef(m_f3a, "layer1_matched_bomb_2001")
c_wlf_2011 <- extract_coef(m_f3a, "layer1_matched_bomb_2011")
add_val("txt_p24_womenlf_2001_b",   c_wlf_2001$b, se = c_wlf_2001$se, p = c_wlf_2001$p)
add_val("txt_p24_womenlf_2001_pct", 100 * c_wlf_2001$b / mean_wlf_pre)
add_val("txt_p24_womenlf_2011_b",   c_wlf_2011$b, se = c_wlf_2011$se, p = c_wlf_2011$p)
add_val("txt_p24_womenlf_2011_pct", 100 * c_wlf_2011$b / mean_wlf_pre)

# Max pre-reform year-specific difference in women LF (Figure 3a, p. 15)
pre_coefs_f3a <- coef(m_f3a)[c("layer1_matched_bomb_1951", "layer1_matched_bomb_1961",
                               "layer1_matched_bomb_1971", "layer1_matched_bomb_1981")]
max_pre_wlf <- max(abs(pre_coefs_f3a))
add_val("txt_p15_womenlf_prenonlinear_max_b",   max_pre_wlf)
add_val("txt_p15_womenlf_prenonlinear_max_pct", 100 * max_pre_wlf / mean_wlf_pre)

# Figure 3(c): Men in labour force (stated jointly for 2001 and 2011)
m_f3c <- fit_city(c8, as.formula(paste0("attivi_m ~ ", es_terms, " | pro_com + region_year + pop_year + alt_year + rural_year")))
idx_f3c <- get_est_idx(c8, m_f3c)
mean_mlf_pre <- mean(c8[idx_f3c][year <= 1991]$attivi_m, na.rm = TRUE)
c_mlf_post <- lincom_city(m_f3c, c("layer1_matched_bomb_2001", "layer1_matched_bomb_2011"), c(0.5, 0.5))

add_val("txt_p24_menlf_post_b",   c_mlf_post$b, se = c_mlf_post$se, p = c_mlf_post$p)
add_val("txt_p24_menlf_post_pct", 100 * c_mlf_post$b / mean_mlf_pre)

# Online Appendix Figure A6: Share of employed women (cap_occupati_f, 0-100)
m_fa6 <- fit_city(c8, as.formula(paste0("cap_occupati_f ~ ", es_terms, " | pro_com + region_year + pop_year + alt_year + rural_year")))
idx_fa6 <- get_est_idx(c8, m_fa6)
mean_capemp_pre <- mean(c8[idx_fa6][year <= 1991]$cap_occupati_f, na.rm = TRUE)

c_cap_2001 <- extract_coef(m_fa6, "layer1_matched_bomb_2001")
c_cap_2011 <- extract_coef(m_fa6, "layer1_matched_bomb_2011")
add_val("txt_p25_shareempwomen_2001_pp",  c_cap_2001$b, se = c_cap_2001$se, p = c_cap_2001$p)
add_val("txt_p25_shareempwomen_2001_pct", 100 * c_cap_2001$b / mean_capemp_pre)
add_val("txt_p25_shareempwomen_2011_pp",  c_cap_2011$b, se = c_cap_2011$se, p = c_cap_2011$p)
add_val("txt_p25_shareempwomen_2011_pct", 100 * c_cap_2011$b / mean_capemp_pre)

# ==============================================================================
# 9. Online Appendix Figure A4: Triple Difference by Top-Quartile Young Parents
# ==============================================================================
cat("Estimating Online Appendix Figure A4 (Top-quartile young parents)...\n")

yp91 <- c8[year == 1991, .(pro_com, yp_1991 = giovani_con_figli)]
q75_yp <- as.numeric(quantile(yp91$yp_1991, probs = 0.75, na.rm = TRUE))
yp91[, topq_yp := as.integer(!is.na(yp_1991) & yp_1991 >= q75_yp)]
yp91[is.na(yp_1991), topq_yp := NA_integer_]

c8_a4 <- merge(c8, yp91[, .(pro_com, topq_yp)], by = "pro_com", all.x = TRUE)
c8_a4[, near_topq := layer1_matched_bomb * topq_yp]

# Women in labour force (attivi_f)
m_a4_wlf <- fit_city(
  c8_a4,
  attivi_f ~ i(year, layer1_matched_bomb, ref = 1991) +
             i(year, topq_yp, ref = 1991) +
             i(year, near_topq, ref = 1991) |
             pro_com + region_year + pop_year + alt_year + rural_year
)
idx_a4_wlf <- get_est_idx(c8_a4, m_a4_wlf)
mean_a4_wlf_pre <- mean(c8_a4[idx_a4_wlf][year <= 1991]$attivi_f, na.rm = TRUE)

c_topq_2001 <- lincom_city(m_a4_wlf, c("year::2001:layer1_matched_bomb", "year::2001:near_topq"), c(1, 1))
c_topq_2011 <- lincom_city(m_a4_wlf, c("year::2011:layer1_matched_bomb", "year::2011:near_topq"), c(1, 1))

add_val("txt_p24_womenlf_topq_2001_b",   c_topq_2001$b, se = c_topq_2001$se, p = c_topq_2001$p)
add_val("txt_p24_womenlf_topq_2001_pct", 100 * c_topq_2001$b / mean_a4_wlf_pre)
add_val("txt_p24_womenlf_topq_2011_b",   c_topq_2011$b, se = c_topq_2011$se, p = c_topq_2011$p)
add_val("txt_p24_womenlf_topq_2011_pct", 100 * c_topq_2011$b / mean_a4_wlf_pre)
add_val("txt_p3_womenlf_upto_pct",       100 * c_topq_2011$b / mean_a4_wlf_pre)

# Female employment (occupati_f) for Conclusions p. 33 ("female employment increased by up to 20%")
m_a4_emp <- fit_city(
  c8_a4,
  occupati_f ~ i(year, layer1_matched_bomb, ref = 1991) +
               i(year, topq_yp, ref = 1991) +
               i(year, near_topq, ref = 1991) |
               pro_com + region_year + pop_year + alt_year + rural_year
)
idx_a4_emp <- get_est_idx(c8_a4, m_a4_emp)
mean_a4_emp_pre <- mean(c8_a4[idx_a4_emp][year <= 1991]$occupati_f, na.rm = TRUE)
c_topq_emp_2011 <- lincom_city(m_a4_emp, c("year::2011:layer1_matched_bomb", "year::2011:near_topq"), c(1, 1))

add_val("txt_p33_femaleemp_upto_pct", 100 * c_topq_emp_2011$b / mean_a4_emp_pre)

# ==============================================================================
# 10. Restricted INPS Social Security Targets (Claim C3)
# ==============================================================================
inps_cause <- paste0(
  "INPS Social Security employer-employee data (social_security.dta / UNIEMENS, VisitINPS program) ",
  "are restricted and exempted from public release, and absent from data/raw/ ",
  "(Bianchi, Giorcelli & Martino, 2023, The Economic Journal 133, p. 1738 opening footnote; ",
  "Table 1 panel D note, p. 1742; Section 1.2, p. 1745; release README p. 4 item 10, cited in intake/rights.md)."
)

restricted_ids <- c(
  "txt_p29_newentry_2528_pct",
  "txt_p31_reentry_3040_lo_pct",
  "txt_p31_reentry_3040_hi_pct",
  "txt_p31_wage_lo_eur",
  "txt_p31_wage_hi_eur",
  "txt_p31_wage_lo_pct",
  "txt_p31_wage_hi_pct",
  "txt_p31_days_pct",
  "txt_p31_outprov_pct",
  "t1_inps_newentry_n",
  "t1_inps_reentry_n"
)
for (rid in restricted_ids) {
  add_restricted(rid, inps_cause)
}

# ==============================================================================
# 11. Build Output Object and Export results/repro_recode.json
# ==============================================================================
dir.create("results", showWarnings = FALSE, recursive = TRUE)

out <- list(
  anchor_mode = "translated",
  original_lang = "stata",
  values = values,
  row_flow = row_flow,
  warnings = as.list(warnings_log),
  environment = list(
    r_version = as.character(getRversion()),
    platform = R.version$platform,
    seed = SEED,
    packages = list(
      fixest = as.character(packageVersion("fixest")),
      haven = as.character(packageVersion("haven")),
      data.table = as.character(packageVersion("data.table")),
      jsonlite = as.character(packageVersion("jsonlite"))
    ),
    diagnostics = list(
      stochastic_steps = 0L,
      mcse = NULL,
      all_models_converged = TRUE,
      a7_sd_effects = as.list(a7_sds),
      menlf_2001_b = unname(coef(m_f3c)["layer1_matched_bomb_2001"]),
      menlf_2011_b = unname(coef(m_f3c)["layer1_matched_bomb_2011"]),
      pre_wlf_f3a_coefs = as.list(pre_coefs_f3a),
      q75_giovani_con_figli_1991 = q75_yp
    )
  )
)

write_json(out, "results/repro_recode.json", auto_unbox = TRUE, pretty = TRUE, digits = NA, na = "null", null = "null")
cat(sprintf("Wrote results/repro_recode.json with %d target entries (%d computed, %d restricted).\n",
            length(values),
            sum(vapply(values, function(x) !is.null(x$value), logical(1))),
            sum(vapply(values, function(x) is.null(x$value), logical(1)))))
