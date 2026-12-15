#!/usr/bin/env Rscript
# Independent Methods-only recode: Study 1 (Field Political Data, 1920-2016)

suppressPackageStartupMessages({
  library(sandwich)
  library(lmtest)
})

dir.create("analysis/02_recode/checkpoints", recursive = TRUE, showWarnings = FALSE)

# 1. Load analysis panel and raw files for row flow
s1 <- read.csv("data/raw/gender_study1_cleaned_data.csv", stringsAsFactors = FALSE)
rp_raw <- read.csv("data/raw/RiskPoolData.csv", stringsAsFactors = FALSE)
cand_raw <- read.csv("data/raw/CandidateData.csv", stringsAsFactors = FALSE)

s1$State <- factor(s1$State)

# 2. Sample sizes (unique individuals by Name, per Paper Note 11 and codebook)
ind_df <- unique(s1[, c("Name", "Gender")])
stopifnot(nrow(ind_df) == length(unique(s1$Name)))

n_riskpool <- nrow(ind_df)
n_riskpool_male <- sum(ind_df$Gender == 0)
n_riskpool_female <- sum(ind_df$Gender == 1)

n_opps <- nrow(s1)
n_opps_male <- sum(s1$Gender == 0)
n_opps_female <- sum(s1$Gender == 1)

# 3. Main model (Table 2, Model 1): Complementary log-log GLM with full controls and State FEs
m1_formula <- WasCandidateEither ~
  Gender +
  TotalYearsServiceNoEBLD +
  TotalYearsServiceNoEBLD_sq +
  Gender:TotalYearsServiceNoEBLD +
  Gender:TotalYearsServiceNoEBLD_sq +
  isLtGov + isAG + isSecState +
  WasHouse + WasLtGov + WasAG + WasSecState +
  Year + SenEvent + TotalIncumbents + NumberOpportunities +
  State

warnings_s1 <- character()
m1_fit <- withCallingHandlers(
  glm(m1_formula, data = s1, family = binomial(link = "cloglog")),
  warning = function(w) {
    warnings_s1 <<- c(warnings_s1, paste0("Study 1 glm: ", conditionMessage(w)))
    invokeRestart("muffleWarning")
  }
)

if (!isTRUE(m1_fit$converged)) {
  stop("Study 1 Model 1 cloglog GLM did not converge.")
}

# Individual-clustered covariance matrix (cluster = Name; sandwich::vcovCL default HC0 + cadjust=TRUE)
V_cl <- sandwich::vcovCL(m1_fit, cluster = ~ Name, type = "HC0", cadjust = TRUE)
ct <- lmtest::coeftest(m1_fit, vcov. = V_cl)

get_coef_row <- function(term) {
  list(
    b = unname(ct[term, "Estimate"]),
    se = unname(ct[term, "Std. Error"]),
    z = unname(ct[term, "z value"]),
    p = unname(ct[term, "Pr(>|z|)"])
  )
}

c_female <- get_coef_row("Gender")
c_exp    <- get_coef_row("TotalYearsServiceNoEBLD")
c_fxe    <- get_coef_row("Gender:TotalYearsServiceNoEBLD")
c_exp2   <- get_coef_row("TotalYearsServiceNoEBLD_sq")
c_fxe2   <- get_coef_row("Gender:TotalYearsServiceNoEBLD_sq")

# 4. Table A1: Experience derivatives on linear-predictor scale (years 1..20)
b_exp  <- c_exp$b
b_exp2 <- c_exp2$b
b_fxe  <- c_fxe$b
b_fxe2 <- c_fxe2$b

v_fxe  <- V_cl["Gender:TotalYearsServiceNoEBLD", "Gender:TotalYearsServiceNoEBLD"]
v_fxe2 <- V_cl["Gender:TotalYearsServiceNoEBLD_sq", "Gender:TotalYearsServiceNoEBLD_sq"]
cov_f  <- V_cl["Gender:TotalYearsServiceNoEBLD", "Gender:TotalYearsServiceNoEBLD_sq"]

df_clusters <- n_riskpool - 1L

deriv_rows <- data.frame(
  year = 1:20,
  fem_deriv = NA_real_,
  male_deriv = NA_real_,
  diff = NA_real_,
  diff_se = NA_real_,
  t_stat = NA_real_,
  p_val = NA_real_
)

for (e in 1:20) {
  male_d <- b_exp + 2 * b_exp2 * e
  fem_d  <- (b_exp + b_fxe) + 2 * (b_exp2 + b_fxe2) * e
  diff_d <- b_fxe + 2 * b_fxe2 * e
  var_d  <- v_fxe + 4 * (e^2) * v_fxe2 + 4 * e * cov_f
  se_d   <- sqrt(var_d)
  t_d    <- diff_d / se_d
  p_d    <- 2 * pt(-abs(t_d), df = df_clusters)

  deriv_rows$fem_deriv[e]  <- fem_d
  deriv_rows$male_deriv[e] <- male_d
  deriv_rows$diff[e]       <- diff_d
  deriv_rows$diff_se[e]    <- se_d
  deriv_rows$t_stat[e]     <- t_d
  deriv_rows$p_val[e]      <- p_d
}

# Table A1 significance cutoff years (alpha = 0.05, two-sided)
sig_flags <- (deriv_rows$p_val < 0.05) & (deriv_rows$diff > 0)
if (all(!sig_flags)) {
  deriv_sig_last_year <- 0L
  deriv_nonsig_first_year <- 1L
} else {
  first_nonsig_idx <- which(!sig_flags)[1]
  if (is.na(first_nonsig_idx)) {
    deriv_sig_last_year <- 20L
    deriv_nonsig_first_year <- NA_integer_
  } else {
    deriv_sig_last_year <- as.integer(first_nonsig_idx - 1L)
    deriv_nonsig_first_year <- as.integer(first_nonsig_idx)
  }
}

# 5. Figure 2: Unadjusted quintile gap closure (using pre-coded quintile_exper2)
q_rates <- aggregate(WasCandidateEither ~ quintile_exper2 + Gender, data = s1, FUN = mean)
q_wide <- reshape(q_rates, idvar = "quintile_exper2", timevar = "Gender", direction = "wide")
names(q_wide) <- c("quintile", "rate_male", "rate_female")
q_wide <- q_wide[order(q_wide$quintile), ]
q_close <- q_wide$quintile[which(q_wide$rate_female >= q_wide$rate_male)[1]]
fig2_close_exp_lo <- as.integer(min(s1$TotalYearsServiceNoEBLD[s1$quintile_exper2 == q_close]))
fig2_close_exp_hi <- as.integer(max(s1$TotalYearsServiceNoEBLD[s1$quintile_exper2 == q_close]))

# 6. Figure 3: Adjusted predicted probabilities at sample means of all controls (years 1..20)
X <- model.matrix(m1_fit)
beta <- coef(m1_fit)
x_bar <- colMeans(X)

pred_at_mean <- function(gender_val, exp_val) {
  x <- x_bar
  x["Gender"] <- gender_val
  x["TotalYearsServiceNoEBLD"] <- exp_val
  x["TotalYearsServiceNoEBLD_sq"] <- exp_val^2
  x["Gender:TotalYearsServiceNoEBLD"] <- gender_val * exp_val
  x["Gender:TotalYearsServiceNoEBLD_sq"] <- gender_val * (exp_val^2)
  eta <- sum(x * beta)
  var_eta <- as.numeric(crossprod(x, V_cl %*% x))
  se_eta <- sqrt(var_eta)
  p_hat <- 1 - exp(-exp(eta))
  dp_deta <- exp(eta - exp(eta))
  se_p <- abs(dp_deta) * se_eta
  zcrit <- qnorm(0.975)
  c(p = p_hat, se = se_p, ci_lo = p_hat - zcrit * se_p, ci_hi = p_hat + zcrit * se_p, eta = eta)
}

fig3_df <- data.frame(
  year = 1:20,
  p_fem = NA_real_, ci_lo_fem = NA_real_, ci_hi_fem = NA_real_,
  p_male = NA_real_, ci_lo_male = NA_real_, ci_hi_male = NA_real_,
  ci_disjoint_fem_lower = NA
)

for (e in 1:20) {
  pf <- pred_at_mean(1, e)
  pm <- pred_at_mean(0, e)
  fig3_df$p_fem[e] <- pf["p"]
  fig3_df$ci_lo_fem[e] <- pf["ci_lo"]
  fig3_df$ci_hi_fem[e] <- pf["ci_hi"]
  fig3_df$p_male[e] <- pm["p"]
  fig3_df$ci_lo_male[e] <- pm["ci_lo"]
  fig3_df$ci_hi_male[e] <- pm["ci_hi"]
  fig3_df$ci_disjoint_fem_lower[e] <- (pf["ci_hi"] < pm["ci_lo"])
}

first_overlap_idx <- which(!fig3_df$ci_disjoint_fem_lower)[1]
fig3_gap_last_year <- as.integer(first_overlap_idx - 1L)
fig3_ci_overlap_first_year <- as.integer(first_overlap_idx)

# Continuous crossover point E* where eta_female(E) == eta_male(E)
# i.e., b_female + b_fxe * E + b_fxe2 * E^2 = 0
eta_diff_fn <- function(e) c_female$b + b_fxe * e + b_fxe2 * (e^2)
# Find the first sign change from negative to positive in [1, 20]
grid_e <- seq(1, 20, by = 0.1)
grid_v <- eta_diff_fn(grid_e)
cross_idx <- which(grid_v[-length(grid_v)] < 0 & grid_v[-1] >= 0)[1]
cross_root <- uniroot(eta_diff_fn, interval = c(grid_e[cross_idx], grid_e[cross_idx + 1]))$root
fig3_close_exp_lo <- as.integer(floor(cross_root))
fig3_close_exp_hi <- as.integer(ceiling(cross_root))
recap_substantive_gap_exp_cutoff <- as.integer(ceiling(cross_root))

# 7. Assemble Study 1 target entries
mk_entry <- function(val, method = "closed_form", extra = list()) {
  out <- c(list(value = unname(val), method = method), extra)
  out
}

s1_values <- list(
  s1_n_riskpool        = mk_entry(n_riskpool, "closed_form"),
  s1_n_riskpool_male   = mk_entry(n_riskpool_male, "closed_form"),
  s1_n_riskpool_female = mk_entry(n_riskpool_female, "closed_form"),
  s1_n_opps            = mk_entry(n_opps, "closed_form"),
  s1_n_opps_male       = mk_entry(n_opps_male, "closed_form"),
  s1_n_opps_female     = mk_entry(n_opps_female, "closed_form"),

  t2_m1_female_b     = mk_entry(c_female$b, "iterative", list(se = c_female$se, p = c_female$p)),
  t2_m1_female_se    = mk_entry(c_female$se, "iterative"),
  t2_m1_female_pstar = mk_entry(c_female$p, "iterative"),

  t2_m1_exp_b        = mk_entry(c_exp$b, "iterative", list(se = c_exp$se, p = c_exp$p)),
  t2_m1_exp_se       = mk_entry(c_exp$se, "iterative"),

  t2_m1_fxe_b        = mk_entry(c_fxe$b, "iterative", list(se = c_fxe$se, p = c_fxe$p)),
  t2_m1_fxe_se       = mk_entry(c_fxe$se, "iterative"),
  t2_m1_fxe_pstar    = mk_entry(c_fxe$p, "iterative"),

  t2_m1_exp2_b       = mk_entry(c_exp2$b, "iterative", list(se = c_exp2$se, p = c_exp2$p)),
  t2_m1_exp2_se      = mk_entry(c_exp2$se, "iterative"),

  t2_m1_fxe2_b       = mk_entry(c_fxe2$b, "iterative", list(se = c_fxe2$se, p = c_fxe2$p)),
  t2_m1_fxe2_se      = mk_entry(c_fxe2$se, "iterative"),

  t2_m1_nobs         = mk_entry(nobs(m1_fit), "closed_form"),
  t2_m1_nind         = mk_entry(n_riskpool, "closed_form"),

  s1_text_fxe2_p     = mk_entry(c_fxe2$p, "iterative"),
  s1_text_fxe_p      = mk_entry(c_fxe$p, "iterative"),

  s1_fig2_close_exp_lo               = mk_entry(fig2_close_exp_lo, "closed_form"),
  s1_fig2_close_exp_hi               = mk_entry(fig2_close_exp_hi, "closed_form"),
  s1_fig3_caption_gap_last_year      = mk_entry(fig3_gap_last_year, "iterative"),
  s1_fig3_text_gap_last_year         = mk_entry(fig3_gap_last_year, "iterative"),
  s1_fig3_ci_overlap_first_year      = mk_entry(fig3_ci_overlap_first_year, "iterative"),
  s1_fig3_close_exp_lo               = mk_entry(fig3_close_exp_lo, "iterative"),
  s1_fig3_close_exp_hi               = mk_entry(fig3_close_exp_hi, "iterative"),
  s1_text_deriv_sig_last_year        = mk_entry(deriv_sig_last_year, "iterative"),
  s1_text_deriv_nonsig_first_year    = mk_entry(deriv_nonsig_first_year, "iterative"),
  s1_recap_substantive_gap_exp_cutoff = mk_entry(recap_substantive_gap_exp_cutoff, "iterative"),
  s1_recap_nonsig_first_year         = mk_entry(fig3_ci_overlap_first_year, "iterative")
)

for (e in 1:20) {
  ys <- sprintf("%02d", e)
  s1_values[[paste0("ta1_y", ys, "_fem_deriv")]]  <- mk_entry(deriv_rows$fem_deriv[e], "iterative")
  s1_values[[paste0("ta1_y", ys, "_male_deriv")]] <- mk_entry(deriv_rows$male_deriv[e], "iterative")
  s1_values[[paste0("ta1_y", ys, "_diff_se")]]    <- mk_entry(deriv_rows$diff_se[e], "iterative", list(p = deriv_rows$p_val[e]))
  if (e <= 9) {
    s1_values[[paste0("ta1_y", ys, "_pstar")]] <- mk_entry(deriv_rows$p_val[e], "iterative")
  }
}

s1_row_flow <- list(
  list(study = "Study 1", stage = "raw_risk_pool_records", n_rows = nrow(rp_raw),
       note = "Rows in data/raw/RiskPoolData.csv (term-level officeholder records)"),
  list(study = "Study 1", stage = "raw_candidate_records", n_rows = nrow(cand_raw),
       note = "Rows in data/raw/CandidateData.csv (Senate/Governor election candidates)"),
  list(study = "Study 1", stage = "analytic_panel_person_years", n_rows = nrow(s1),
       n_individuals = n_riskpool, n_male_individuals = n_riskpool_male,
       n_female_individuals = n_riskpool_female,
       note = "Released person-year analysis panel data/raw/gender_study1_cleaned_data.csv (first runs, non-EB/LD)"),
  list(study = "Study 1", stage = "model1_complete_cases", n_rows = nobs(m1_fit),
       n_individuals = n_riskpool,
       note = "Model 1 complementary log-log estimation sample (0 rows dropped for missingness)")
)

res_s1 <- list(
  values = s1_values,
  row_flow = s1_row_flow,
  warnings = warnings_s1,
  diagnostics = list(
    glm_converged = m1_fit$converged,
    glm_iter = m1_fit$iter,
    deriv_table = deriv_rows,
    quintile_rates = q_wide,
    fig3_predictions = fig3_df,
    fig3_crossover_exact = cross_root
  )
)

saveRDS(res_s1, "analysis/02_recode/checkpoints/study1_results.rds")
cat("Study 1 complete:", length(s1_values), "targets saved to checkpoints/study1_results.rds\n")
