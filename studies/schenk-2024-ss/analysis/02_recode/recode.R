#!/usr/bin/env Rscript
# Independent recode of Schenk, Müller & Keiser (2024),
# "Social Status and the Moral Acceptance of Artificial Intelligence",
# Sociological Science 11: 989-1016.
#
# Run from study root via analysis/02_recode/run.sh.

suppressPackageStartupMessages({
  library(mice)
  library(lme4)
  library(broom.mixed)
  library(car)
  library(carEx)
  library(jsonlite)
  library(yaml)
})

# ---- Configuration (locked prior to fitting) ----
PRIMARY_SEED <- 20260401L
MC_REPLICATES <- 20L
MC_SEEDS <- seq.int(PRIMARY_SEED, by = 1L, length.out = MC_REPLICATES)
MI_M <- 10L
MI_MAXIT <- 20L

RAW_RDS_PATH <- "data/raw/data_social_status_AI_schenk_mueller_keiser.rds"
TARGETS_YAML_PATH <- "intake/targets.yaml"
CHECKPOINT_DIR <- "analysis/02_recode/checkpoints"
OUT_JSON_PATH <- "results/repro_recode.json"

dir.create(CHECKPOINT_DIR, recursive = TRUE, showWarnings = FALSE)
dir.create(dirname(OUT_JSON_PATH), recursive = TRUE, showWarnings = FALSE)

# ---- Load raw observed data and target manifest ----
raw_df <- readRDS(RAW_RDS_PATH)
targets_yaml <- yaml::read_yaml(TARGETS_YAML_PATH)
expected_target_ids <- names(targets_yaml$values)

# Prepare base data frame for imputation (preserve all 18 raw columns cleanly)
prep_base_data <- function(df) {
  d <- as.data.frame(df)
  d$rowid <- as.integer(d$rowid)
  d$acceptance <- as.numeric(d$acceptance)
  d$entity <- factor(as.character(d$entity), levels = c("E2", "E1", "E3"))
  d$situation <- factor(as.character(d$situation), levels = c("S3", "S1", "S2"))
  d$ant_gender <- factor(as.character(d$ant_gender), levels = c("A3", "A2", "A1"))
  d$status_high <- factor(as.character(d$status_high), levels = c("0", "1"))
  d$outcome_neg <- factor(as.character(d$outcome_neg), levels = c("0", "1"))
  d$transp_yes <- factor(as.character(d$transp_yes), levels = c("0", "1"))
  d$bias_yes <- factor(as.character(d$bias_yes), levels = c("0", "1"))
  d$gender <- factor(as.character(d$gender), levels = c("1", "2", "3"))
  d$country_rec <- factor(as.character(d$country_rec), levels = c("1", "2", "3", "4"))
  d$education_years <- as.numeric(d$education_years)
  d$age <- as.numeric(d$age)
  d$income_ppp <- as.numeric(d$income_ppp)
  d$hh_groesse <- as.numeric(d$hh_groesse)
  d$vignette_order <- as.numeric(d$vignette_order)
  d
}

base_df <- prep_base_data(raw_df)

# Derive analysis columns (passive after imputation)
add_analysis_vars <- function(d) {
  d$hhincome <- d$income_ppp / sqrt(d$hh_groesse)
  reg <- ifelse(as.character(d$country_rec) == "1", "Germany",
         ifelse(as.character(d$country_rec) == "2", "Switzerland_Austria", "Other"))
  d$region <- factor(reg, levels = c("Other", "Germany", "Switzerland_Austria"))
  d
}

# Build mice method vector and predictor matrix respecting 2-level structure
build_mi_spec <- function(d) {
  mi_cols <- c(
    "rowid", "acceptance", "entity", "situation", "ant_gender",
    "status_high", "outcome_neg", "transp_yes", "bias_yes",
    "vignette_order", "gender", "age", "education_years",
    "income_ppp", "hh_groesse", "country_rec"
  )
  mi_df <- d[, mi_cols, drop = FALSE]

  meth <- make.method(mi_df)
  meth[] <- ""
  meth["acceptance"] <- "pmm"
  meth["income_ppp"] <- "2lonly.pmm"
  meth["education_years"] <- "2lonly.pmm"

  pred <- make.predictorMatrix(mi_df)
  pred[, ] <- 0L

  # Level-1 outcome acceptance predicted by all vignette dimensions + respondent controls
  l1_preds <- c(
    "entity", "situation", "ant_gender", "status_high", "outcome_neg",
    "transp_yes", "bias_yes", "vignette_order",
    "gender", "age", "education_years", "income_ppp", "hh_groesse", "country_rec"
  )
  pred["acceptance", l1_preds] <- 1L

  # Level-2 covariates predicted by cluster ID (-2), respondent covariates, and cluster mean acceptance
  l2_preds <- c("acceptance", "gender", "age", "education_years", "income_ppp", "hh_groesse", "country_rec")
  for (v in c("income_ppp", "education_years")) {
    pred[v, setdiff(l2_preds, v)] <- 1L
    pred[v, "rowid"] <- -2L
  }

  list(data = mi_df, method = meth, predictorMatrix = pred)
}

# Compute Gelman-Rubin R-hat on a matrix of chains (iterations x m) over second half of iterations
compute_rhat <- function(chain_mat) {
  if (is.null(chain_mat) || anyNA(chain_mat)) return(NA_real_)
  n_iter <- nrow(chain_mat)
  m_chains <- ncol(chain_mat)
  half <- floor(n_iter / 2)
  sub <- chain_mat[(half + 1):n_iter, , drop = FALSE]
  n <- nrow(sub)
  if (n < 2 || m_chains < 2) return(NA_real_)
  chain_means <- colMeans(sub)
  chain_vars <- apply(sub, 2, var)
  W <- mean(chain_vars)
  B <- n * var(chain_means)
  if (is.na(W) || W == 0) {
    if (is.na(B) || B == 0) return(1.0)
    return(Inf)
  }
  var_plus <- ((n - 1) / n) * W + (1 / n) * B
  sqrt(var_plus / W)
}

# Check lmer fit convergence & singularity
check_lmer_list <- function(fit_list) {
  n_conv_warn <- 0L
  n_singular <- 0L
  max_grad <- 0.0
  for (fit in fit_list) {
    msgs <- fit@optinfo$conv$lme4$messages
    if (!is.null(msgs) && length(msgs) > 0) n_conv_warn <- n_conv_warn + 1L
    if (lme4::isSingular(fit, tol = 1e-4)) n_singular <- n_singular + 1L
    derivs <- fit@optinfo$derivs
    if (!is.null(derivs) && !is.null(derivs$gradient) && !is.null(derivs$Hessian)) {
      relgrad <- tryCatch(
        max(abs(solve(derivs$Hessian, derivs$gradient))),
        error = function(e) max(abs(derivs$gradient))
      )
      if (is.finite(relgrad) && relgrad > max_grad) max_grad <- relgrad
    }
  }
  list(
    all_converged = (n_conv_warn == 0L),
    n_conv_warnings = n_conv_warn,
    n_singular = n_singular,
    max_rel_gradient = max_grad
  )
}

# Formulas for M1 (All agents) and M2 (AI only)
FORMULA_M1 <- acceptance ~ entity + status_high + ant_gender + outcome_neg +
  transp_yes + bias_yes + situation + gender + education_years + age +
  hhincome + region + vignette_order + (1 | rowid)

FORMULA_M2 <- acceptance ~ status_high + ant_gender + outcome_neg +
  transp_yes + bias_yes + situation + gender + education_years + age +
  hhincome + region + vignette_order + (1 | rowid)

# Run one complete MI + M1 + M2 + post-hoc F-test replicate
run_one_replicate <- function(seed_val, base_df) {
  spec <- build_mi_spec(base_df)
  imp <- mice::mice(
    data = spec$data,
    m = MI_M,
    maxit = MI_MAXIT,
    method = spec$method,
    predictorMatrix = spec$predictorMatrix,
    seed = seed_val,
    printFlag = FALSE
  )

  # MI diagnostics
  n_logged <- if (is.null(imp$loggedEvents)) 0L else nrow(imp$loggedEvents)
  rhat_vals <- list()
  for (v in c("income_ppp", "education_years", "acceptance")) {
    if (!is.null(imp$chainMean) && v %in% dimnames(imp$chainMean)[[1]]) {
      rhat_vals[[paste0(v, "_mean")]] <- compute_rhat(t(imp$chainMean[v, , ]))
    }
    if (!is.null(imp$chainVar) && v %in% dimnames(imp$chainVar)[[1]]) {
      cm <- t(imp$chainVar[v, , ])
      if (!all(is.na(cm))) {
        rhat_vals[[paste0(v, "_var")]] <- compute_rhat(cm)
      }
    }
  }
  finite_rhats <- unlist(rhat_vals)
  finite_rhats <- finite_rhats[is.finite(finite_rhats)]
  max_rhat <- if (length(finite_rhats) > 0) max(finite_rhats) else NA_real_

  # Complete datasets and verify bounds + Level-2 constancy
  comp_list <- vector("list", MI_M)
  max_l2_inc_unique <- 0L
  max_l2_edu_unique <- 0L
  acc_in_bounds <- TRUE
  inc_positive <- TRUE
  edu_in_bounds <- TRUE

  for (i in seq_len(MI_M)) {
    ci <- add_analysis_vars(mice::complete(imp, i))
    comp_list[[i]] <- ci
    u_inc <- max(tapply(ci$income_ppp, ci$rowid, function(x) length(unique(x))))
    u_edu <- max(tapply(ci$education_years, ci$rowid, function(x) length(unique(x))))
    if (u_inc > max_l2_inc_unique) max_l2_inc_unique <- u_inc
    if (u_edu > max_l2_edu_unique) max_l2_edu_unique <- u_edu
    if (any(ci$acceptance < 1 | ci$acceptance > 7 | ci$acceptance != round(ci$acceptance))) {
      acc_in_bounds <- FALSE
    }
    if (any(ci$income_ppp <= 0)) inc_positive <- FALSE
    if (any(ci$education_years < 9 | ci$education_years > 18)) edu_in_bounds <- FALSE
  }

  # Fit M1 (All) across m = 10 imputed datasets
  m1_fits <- lapply(comp_list, function(ci) lme4::lmer(FORMULA_M1, data = ci, REML = TRUE))
  m1_mira <- structure(list(analyses = m1_fits), class = c("mira", "matrix"))
  m1_pool <- mice::pool(m1_mira)
  m1_sum <- summary(m1_pool)
  m1_pooled_tbl <- m1_pool$pooled
  m1_diag <- check_lmer_list(m1_fits)

  # Fit M2 (AI only: entity == "E2") across m = 10 imputed datasets
  m2_fits <- lapply(comp_list, function(ci) {
    lme4::lmer(FORMULA_M2, data = ci[ci$entity == "E2", , drop = FALSE], REML = TRUE)
  })
  m2_mira <- structure(list(analyses = m2_fits), class = c("mira", "matrix"))
  m2_pool <- mice::pool(m2_mira)
  m2_sum <- summary(m2_pool)
  m2_pooled_tbl <- m2_pool$pooled
  m2_diag <- check_lmer_list(m2_fits)

  # Post-hoc equality test in M2: Male gender framing (ant_genderA2) == Functional framing (ant_genderA1)
  lh_m2 <- car::linearHypothesis(m2_mira, "ant_genderA2 = ant_genderA1")
  lh_f <- as.numeric(lh_m2$F[1])
  lh_p <- as.numeric(lh_m2$`Pr(>F)`[1])
  lh_numdf <- as.numeric(lh_m2$`num df`[1])
  lh_dendf <- as.numeric(lh_m2$`den df`[1])
  lh_r <- as.numeric(attr(lh_m2, "r"))
  lh_fmi <- lh_r / (lh_r + 1)

  # Helper to extract a term row from mice::pool summary + pooled diagnostics
  get_term <- function(sum_df, pool_df, term_name) {
    idx_s <- which(as.character(sum_df$term) == term_name)
    idx_p <- which(as.character(pool_df$term) == term_name)
    stopifnot(length(idx_s) == 1L, length(idx_p) == 1L)
    list(
      estimate = as.numeric(sum_df$estimate[idx_s]),
      se = as.numeric(sum_df$std.error[idx_s]),
      statistic = as.numeric(sum_df$statistic[idx_s]),
      df = as.numeric(sum_df$df[idx_s]),
      p = as.numeric(sum_df$p.value[idx_s]),
      fmi = as.numeric(pool_df$fmi[idx_p]),
      riv = as.numeric(pool_df$riv[idx_p])
    )
  }

  m1_human <- get_term(m1_sum, m1_pooled_tbl, "entityE3")
  m1_cp <- get_term(m1_sum, m1_pooled_tbl, "entityE1")
  m1_male <- get_term(m1_sum, m1_pooled_tbl, "ant_genderA2")
  m1_func <- get_term(m1_sum, m1_pooled_tbl, "ant_genderA1")

  m2_orgstatus <- get_term(m2_sum, m2_pooled_tbl, "status_high1")
  m2_male <- get_term(m2_sum, m2_pooled_tbl, "ant_genderA2")
  m2_func <- get_term(m2_sum, m2_pooled_tbl, "ant_genderA1")

  # Collect target vector for MCSE calculation
  targets_num <- c(
    t3_m1_human_b = m1_human$estimate,
    t3_m1_human_se = m1_human$se,
    t3_m1_human_p = m1_human$p,
    txt_p14_human_b = m1_human$estimate,
    t3_m2_orgstatus_b = m2_orgstatus$estimate,
    t3_m2_orgstatus_se = m2_orgstatus$se,
    t3_m2_orgstatus_p = m2_orgstatus$p,
    txt_p17_m2_orgstatus_b = m2_orgstatus$estimate,
    t3_m1_cp_b = m1_cp$estimate,
    t3_m1_cp_se = m1_cp$se,
    t3_m2_male_b = m2_male$estimate,
    t3_m2_male_se = m2_male$se,
    t3_m2_functional_b = m2_func$estimate,
    t3_m2_functional_se = m2_func$se,
    txt_p14_framing_eq_f = lh_f,
    txt_p14_framing_eq_p = lh_p,
    t3_m1_male_b = m1_male$estimate,
    t3_m1_male_se = m1_male$se,
    t3_m1_functional_b = m1_func$estimate,
    t3_m1_functional_se = m1_func$se
  )

  list(
    seed = seed_val,
    targets = targets_num,
    m1_terms = list(human = m1_human, cp = m1_cp, male = m1_male, functional = m1_func),
    m2_terms = list(orgstatus = m2_orgstatus, male = m2_male, functional = m2_func),
    m2_framing_eq = list(F = lh_f, p = lh_p, num_df = lh_numdf, den_df = lh_dendf, riv = lh_r, fmi = lh_fmi),
    m1_full_table = m1_sum,
    m2_full_table = m2_sum,
    diagnostics = list(
      mi_logged_events = n_logged,
      mi_rhats = rhat_vals,
      mi_max_rhat = max_rhat,
      l2_constancy_income_max_unique = max_l2_inc_unique,
      l2_constancy_edu_max_unique = max_l2_edu_unique,
      acc_in_bounds = acc_in_bounds,
      inc_positive = inc_positive,
      edu_in_bounds = edu_in_bounds,
      m1_lmer = m1_diag,
      m2_lmer = m2_diag
    )
  )
}

# ---- Run or resume R = 20 independent MI replicates with checkpoints ----
rep_results <- vector("list", MC_REPLICATES)
for (r_idx in seq_len(MC_REPLICATES)) {
  s_val <- MC_SEEDS[r_idx]
  ckpt_file <- file.path(CHECKPOINT_DIR, sprintf("mi_rep_%02d_seed_%d.rds", r_idx, s_val))
  if (file.exists(ckpt_file)) {
    rep_results[[r_idx]] <- readRDS(ckpt_file)
  } else {
    message(sprintf("Running MI replicate %d/%d (seed = %d)...", r_idx, MC_REPLICATES, s_val))
    res <- run_one_replicate(s_val, base_df)
    saveRDS(res, ckpt_file)
    rep_results[[r_idx]] <- res
  }
}

primary <- rep_results[[1]]

# Compute Monte Carlo standard error (SD across R = 20 independent m = 10 MI runs)
target_mat <- do.call(rbind, lapply(rep_results, `[[`, "targets"))
mcse_vec <- apply(target_mat, 2, sd)
mc_mean_vec <- colMeans(target_mat)
mc_range_lo <- apply(target_mat, 2, min)
mc_range_hi <- apply(target_mat, 2, max)

# Deterministic counts directly from raw data
n_resp_all <- as.integer(length(unique(base_df$rowid)))
n_vig_all <- as.integer(nrow(base_df))
n_vig_ai <- as.integer(sum(base_df$entity == "E2"))
n_resp_ai <- as.integer(length(unique(base_df$rowid[base_df$entity == "E2"])))

# Check convergence gates for primary run
mi_converged <- (
  primary$diagnostics$mi_logged_events == 0L &&
  primary$diagnostics$l2_constancy_income_max_unique == 1L &&
  primary$diagnostics$l2_constancy_edu_max_unique == 1L &&
  isTRUE(primary$diagnostics$acc_in_bounds) &&
  isTRUE(primary$diagnostics$inc_positive) &&
  isTRUE(primary$diagnostics$edu_in_bounds) &&
  (is.na(primary$diagnostics$mi_max_rhat) || primary$diagnostics$mi_max_rhat <= 1.1)
)
m1_converged <- mi_converged && isTRUE(primary$diagnostics$m1_lmer$all_converged) &&
                (primary$diagnostics$m1_lmer$n_singular == 0L)
m2_converged <- mi_converged && isTRUE(primary$diagnostics$m2_lmer$all_converged) &&
                (primary$diagnostics$m2_lmer$n_singular == 0L)

# Helper constructors for values entries
make_count_entry <- function(val) {
  list(value = as.integer(val), method = "closed_form")
}

make_model_entry <- function(target_id, val, model_label, converged, lmer_diag,
                             fmi, riv, extra = list()) {
  diag_obj <- list(
    converged = isTRUE(converged),
    model = model_label,
    primary_seed = PRIMARY_SEED,
    imputations = MI_M,
    mi_maxit = MI_MAXIT,
    mi_max_rhat = as.numeric(primary$diagnostics$mi_max_rhat),
    mi_logged_events = as.integer(primary$diagnostics$mi_logged_events),
    lmer_converged_all = isTRUE(lmer_diag$all_converged),
    lmer_singular_count = as.integer(lmer_diag$n_singular),
    lmer_max_rel_gradient = as.numeric(lmer_diag$max_rel_gradient),
    fmi = as.numeric(fmi),
    riv = as.numeric(riv),
    mc_replicates = MC_REPLICATES,
    mc_mean = as.numeric(mc_mean_vec[target_id]),
    mc_min = as.numeric(mc_range_lo[target_id]),
    mc_max = as.numeric(mc_range_hi[target_id])
  )
  out <- list(
    value = as.numeric(val),
    method = "iterative",
    mcse = as.numeric(mcse_vec[target_id]),
    diagnostics = diag_obj
  )
  for (nm in names(extra)) {
    out[[nm]] <- extra[[nm]]
  }
  out
}

# Build all 27 target values
vals <- list(
  # C1: human vs AI (M1)
  t3_m1_human_b = make_model_entry(
    "t3_m1_human_b", primary$m1_terms$human$estimate, "M1", m1_converged,
    primary$diagnostics$m1_lmer, primary$m1_terms$human$fmi, primary$m1_terms$human$riv,
    extra = list(se = primary$m1_terms$human$se, p = primary$m1_terms$human$p)
  ),
  t3_m1_human_se = make_model_entry(
    "t3_m1_human_se", primary$m1_terms$human$se, "M1", m1_converged,
    primary$diagnostics$m1_lmer, primary$m1_terms$human$fmi, primary$m1_terms$human$riv
  ),
  t3_m1_human_p = make_model_entry(
    "t3_m1_human_p", primary$m1_terms$human$p, "M1", m1_converged,
    primary$diagnostics$m1_lmer, primary$m1_terms$human$fmi, primary$m1_terms$human$riv
  ),
  txt_p14_human_b = make_model_entry(
    "txt_p14_human_b", primary$m1_terms$human$estimate, "M1", m1_converged,
    primary$diagnostics$m1_lmer, primary$m1_terms$human$fmi, primary$m1_terms$human$riv,
    extra = list(se = primary$m1_terms$human$se, p = primary$m1_terms$human$p)
  ),
  t3_m1_n_vignettes = make_count_entry(n_vig_all),
  t3_m1_n_resp = make_count_entry(n_resp_all),
  abs_n_participants = make_count_entry(n_resp_all),
  txt_p12_n_participants = make_count_entry(n_resp_all),
  txt_p12_n_judgments = make_count_entry(n_vig_all),

  # C2: organizational status within AI (M2)
  t3_m2_orgstatus_b = make_model_entry(
    "t3_m2_orgstatus_b", primary$m2_terms$orgstatus$estimate, "M2", m2_converged,
    primary$diagnostics$m2_lmer, primary$m2_terms$orgstatus$fmi, primary$m2_terms$orgstatus$riv,
    extra = list(se = primary$m2_terms$orgstatus$se, p = primary$m2_terms$orgstatus$p)
  ),
  t3_m2_orgstatus_se = make_model_entry(
    "t3_m2_orgstatus_se", primary$m2_terms$orgstatus$se, "M2", m2_converged,
    primary$diagnostics$m2_lmer, primary$m2_terms$orgstatus$fmi, primary$m2_terms$orgstatus$riv
  ),
  t3_m2_orgstatus_p = make_model_entry(
    "t3_m2_orgstatus_p", primary$m2_terms$orgstatus$p, "M2", m2_converged,
    primary$diagnostics$m2_lmer, primary$m2_terms$orgstatus$fmi, primary$m2_terms$orgstatus$riv
  ),
  txt_p17_m2_orgstatus_b = make_model_entry(
    "txt_p17_m2_orgstatus_b", primary$m2_terms$orgstatus$estimate, "M2", m2_converged,
    primary$diagnostics$m2_lmer, primary$m2_terms$orgstatus$fmi, primary$m2_terms$orgstatus$riv,
    extra = list(se = primary$m2_terms$orgstatus$se, p = primary$m2_terms$orgstatus$p)
  ),
  t3_m2_n_vignettes = make_count_entry(n_vig_ai),
  t3_m2_n_resp = make_count_entry(n_resp_ai),

  # C3: computer program vs AI (M1)
  t3_m1_cp_b = make_model_entry(
    "t3_m1_cp_b", primary$m1_terms$cp$estimate, "M1", m1_converged,
    primary$diagnostics$m1_lmer, primary$m1_terms$cp$fmi, primary$m1_terms$cp$riv,
    extra = list(se = primary$m1_terms$cp$se, p = primary$m1_terms$cp$p)
  ),
  t3_m1_cp_se = make_model_entry(
    "t3_m1_cp_se", primary$m1_terms$cp$se, "M1", m1_converged,
    primary$diagnostics$m1_lmer, primary$m1_terms$cp$fmi, primary$m1_terms$cp$riv
  ),

  # C4: anthropomorphic and gender framing (M2 and M1)
  t3_m2_male_b = make_model_entry(
    "t3_m2_male_b", primary$m2_terms$male$estimate, "M2", m2_converged,
    primary$diagnostics$m2_lmer, primary$m2_terms$male$fmi, primary$m2_terms$male$riv,
    extra = list(se = primary$m2_terms$male$se, p = primary$m2_terms$male$p)
  ),
  t3_m2_male_se = make_model_entry(
    "t3_m2_male_se", primary$m2_terms$male$se, "M2", m2_converged,
    primary$diagnostics$m2_lmer, primary$m2_terms$male$fmi, primary$m2_terms$male$riv
  ),
  t3_m2_functional_b = make_model_entry(
    "t3_m2_functional_b", primary$m2_terms$functional$estimate, "M2", m2_converged,
    primary$diagnostics$m2_lmer, primary$m2_terms$functional$fmi, primary$m2_terms$functional$riv,
    extra = list(se = primary$m2_terms$functional$se, p = primary$m2_terms$functional$p)
  ),
  t3_m2_functional_se = make_model_entry(
    "t3_m2_functional_se", primary$m2_terms$functional$se, "M2", m2_converged,
    primary$diagnostics$m2_lmer, primary$m2_terms$functional$fmi, primary$m2_terms$functional$riv
  ),
  txt_p14_framing_eq_f = make_model_entry(
    "txt_p14_framing_eq_f", primary$m2_framing_eq$F, "M2", m2_converged,
    primary$diagnostics$m2_lmer, primary$m2_framing_eq$fmi, primary$m2_framing_eq$riv,
    extra = list(num_df = primary$m2_framing_eq$num_df, den_df = primary$m2_framing_eq$den_df, p = primary$m2_framing_eq$p)
  ),
  txt_p14_framing_eq_p = make_model_entry(
    "txt_p14_framing_eq_p", primary$m2_framing_eq$p, "M2", m2_converged,
    primary$diagnostics$m2_lmer, primary$m2_framing_eq$fmi, primary$m2_framing_eq$riv
  ),
  t3_m1_male_b = make_model_entry(
    "t3_m1_male_b", primary$m1_terms$male$estimate, "M1", m1_converged,
    primary$diagnostics$m1_lmer, primary$m1_terms$male$fmi, primary$m1_terms$male$riv,
    extra = list(se = primary$m1_terms$male$se, p = primary$m1_terms$male$p)
  ),
  t3_m1_male_se = make_model_entry(
    "t3_m1_male_se", primary$m1_terms$male$se, "M1", m1_converged,
    primary$diagnostics$m1_lmer, primary$m1_terms$male$fmi, primary$m1_terms$male$riv
  ),
  t3_m1_functional_b = make_model_entry(
    "t3_m1_functional_b", primary$m1_terms$functional$estimate, "M1", m1_converged,
    primary$diagnostics$m1_lmer, primary$m1_terms$functional$fmi, primary$m1_terms$functional$riv,
    extra = list(se = primary$m1_terms$functional$se, p = primary$m1_terms$functional$p)
  ),
  t3_m1_functional_se = make_model_entry(
    "t3_m1_functional_se", primary$m1_terms$functional$se, "M1", m1_converged,
    primary$diagnostics$m1_lmer, primary$m1_terms$functional$fmi, primary$m1_terms$functional$riv
  )
)

# Verify exact match with targets.yaml IDs
missing_ids <- setdiff(expected_target_ids, names(vals))
extra_ids <- setdiff(names(vals), expected_target_ids)
if (length(missing_ids) > 0 || length(extra_ids) > 0) {
  stop("Target ID mismatch! Missing: ", paste(missing_ids, collapse = ", "),
       " Extra: ", paste(extra_ids, collapse = ", "))
}
# Preserve exact ordering from intake/targets.yaml
vals <- vals[expected_target_ids]

warnings_list <- list()
if (!m1_converged) warnings_list <- c(warnings_list, list("M1 convergence check failed"))
if (!m2_converged) warnings_list <- c(warnings_list, list("M2 convergence check failed"))

row_flow <- list(
  list(step = "load_raw_rds", n_rows = n_vig_all, n_respondents = n_resp_all),
  list(step = "missingness_raw",
       na_acceptance_rows = as.integer(sum(is.na(base_df$acceptance))),
       na_education_rows = as.integer(sum(is.na(base_df$education_years))),
       na_income_rows = as.integer(sum(is.na(base_df$income_ppp)))),
  list(step = "multiple_imputation_full", m = MI_M, maxit = MI_MAXIT,
       n_rows_per_imp = n_vig_all, n_respondents_per_imp = n_resp_all),
  list(step = "model_m1_all_agents", n_rows = n_vig_all, n_respondents = n_resp_all),
  list(step = "model_m2_ai_only", n_rows = n_vig_ai, n_respondents = n_resp_ai)
)

env_info <- list(
  r_version = as.character(getRversion()),
  platform = R.version$platform,
  packages = list(
    mice = as.character(packageVersion("mice")),
    lme4 = as.character(packageVersion("lme4")),
    broom_mixed = as.character(packageVersion("broom.mixed")),
    car = as.character(packageVersion("car")),
    carEx = as.character(packageVersion("carEx")),
    jsonlite = as.character(packageVersion("jsonlite")),
    yaml = as.character(packageVersion("yaml"))
  ),
  primary_seed = PRIMARY_SEED,
  mc_replicates = MC_REPLICATES,
  mc_seed_first = min(MC_SEEDS),
  mc_seed_last = max(MC_SEEDS),
  mi_m = MI_M,
  mi_maxit = MI_MAXIT
)

out_obj <- list(
  original_lang = "r",
  values = vals,
  row_flow = row_flow,
  warnings = warnings_list,
  environment = env_info
)

jsonlite::write_json(out_obj, OUT_JSON_PATH, auto_unbox = TRUE, digits = NA, pretty = TRUE)

# Save full diagnostic summary for reporting in RECODE_NOTES.md
diag_summary <- list(
  primary_diagnostics = primary$diagnostics,
  m1_full_table = primary$m1_full_table,
  m2_full_table = primary$m2_full_table,
  m2_framing_eq = primary$m2_framing_eq,
  mcse = as.list(mcse_vec),
  mc_mean = as.list(mc_mean_vec),
  mc_min = as.list(mc_range_lo),
  mc_max = as.list(mc_range_hi),
  m1_converged = m1_converged,
  m2_converged = m2_converged
)
saveRDS(diag_summary, file.path(CHECKPOINT_DIR, "summary_diagnostics.rds"))

cat("\n=== RECODE COMPLETE ===\n")
cat("Output written to:", OUT_JSON_PATH, "\n")
cat("Targets exported:", length(vals), "\n")
cat("MI max R-hat:", primary$diagnostics$mi_max_rhat, "\n")
cat("MI loggedEvents:", primary$diagnostics$mi_logged_events, "\n")
cat("L2 constancy (max unique per resp): income =",
    primary$diagnostics$l2_constancy_income_max_unique,
    ", education =", primary$diagnostics$l2_constancy_edu_max_unique, "\n")
cat("M1 lmer converged all:", primary$diagnostics$m1_lmer$all_converged,
    "| singular:", primary$diagnostics$m1_lmer$n_singular,
    "| max_rel_grad:", primary$diagnostics$m1_lmer$max_rel_gradient, "\n")
cat("M2 lmer converged all:", primary$diagnostics$m2_lmer$all_converged,
    "| singular:", primary$diagnostics$m2_lmer$n_singular,
    "| max_rel_grad:", primary$diagnostics$m2_lmer$max_rel_gradient, "\n")
cat("\nTarget summary (primary seed =", PRIMARY_SEED, ", MCSE over R =", MC_REPLICATES, "):\n")
for (tid in names(primary$targets)) {
  cat(sprintf("  %-24s = % .6f  (MCSE = %.6f, range = [% .6f, % .6f])\n",
              tid, primary$targets[tid], mcse_vec[tid], mc_range_lo[tid], mc_range_hi[tid]))
}
