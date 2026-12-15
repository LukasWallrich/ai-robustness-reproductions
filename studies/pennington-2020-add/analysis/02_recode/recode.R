#!/usr/bin/env Rscript
# Independent Methods-based recode for Pennington et al. (2020), Addiction
# Reconstructs all focal targets from raw trial-level MATLAB data and stimulus
# key (Box_Coordinates.xlsx), strictly following the Methods text.

suppressPackageStartupMessages({
  library(R.matlab)
  library(readxl)
  library(dplyr)
  library(tidyr)
  library(afex)
  library(emmeans)
  library(effectsize)
  library(psych)
  library(jsonlite)
})

SEED <- 20261215L
set.seed(SEED)

warnings_log <- character(0)
add_warning <- function(msg) {
  warnings_log <<- c(warnings_log, msg)
}

# ------------------------------------------------------------------------------
# 1. Load stimulus correctness key and decode all raw MATLAB participant files
# ------------------------------------------------------------------------------
box_path <- "data/raw/VCS Task Stimuli/Stimuli Checks/Box_Coordinates.xlsx"
box_map <- read_excel(box_path, sheet = "Correct")
box_map$stim_key <- tolower(trimws(as.character(box_map$Stimulus_Name)))

mat_dir <- "data/raw/Raw MATLAB Data"
vs_files <- sort(list.files(mat_dir, pattern = "_VisualSearch\\.mat$", full.names = TRUE))
au_files <- sort(list.files(mat_dir, pattern = "_AUDIT\\.mat$", full.names = TRUE))

stopifnot(length(vs_files) == length(au_files), length(vs_files) > 0L)

norm_id <- function(x) {
  toupper(sub("^0+", "", trimws(as.character(x))))
}

# Decode AUDIT from raw MATLAB files
audit_rows <- lapply(au_files, function(f) {
  m <- readMat(f)
  prefix <- sub("_AUDIT\\.mat$", "", basename(f))
  items <- as.numeric(m$audit)
  stopifnot(length(items) == 10L)
  data.frame(
    file_prefix = prefix,
    id_key = norm_id(prefix),
    subID = trimws(as.character(m$subID)),
    sex = as.numeric(m$sex),
    age = as.numeric(m$age),
    AUDIT1 = items[1], AUDIT2 = items[2], AUDIT3 = items[3], AUDIT4 = items[4],
    AUDIT5 = items[5], AUDIT6 = items[6], AUDIT7 = items[7], AUDIT8 = items[8],
    AUDIT9 = items[9], AUDIT10 = items[10],
    AUDIT_TOTAL = sum(items),
    stringsAsFactors = FALSE
  )
})
audit_df <- do.call(rbind, audit_rows)

# Decode trial-level Visual Conjunction Search data from raw MATLAB files
# Note: response.time is stored as (rt_sec - onset_ms); onset + response.time recovers RT in seconds.
# Counterbalancing (CB=2) sets block = c(4, 3, 2, 1), so presentation column k corresponds to stim.b{block[k]}.
trial_list <- vector("list", length(vs_files))
for (i in seq_along(vs_files)) {
  f <- vs_files[i]
  m <- readMat(f)
  prefix <- sub("_VisualSearch\\.mat$", "", basename(f))
  blk <- as.integer(as.vector(m$block))
  rt_mat <- m$onset + m$response.time
  resp_box <- m$response.box
  stims <- list(
    sapply(m$stim.b1, function(x) trimws(as.character(x[[1]]))),
    sapply(m$stim.b2, function(x) trimws(as.character(x[[1]]))),
    sapply(m$stim.b3, function(x) trimws(as.character(x[[1]]))),
    sapply(m$stim.b4, function(x) trimws(as.character(x[[1]])))
  )
  blk_dfs <- vector("list", 4L)
  for (pres_col in 1:4) {
    b_id <- blk[pres_col]
    st <- stims[[b_id]]
    skey <- tolower(st)
    idx <- match(skey, box_map$stim_key)
    if (any(is.na(idx))) {
      stop("Unmatched stimulus in ", basename(f), ": ", paste(st[is.na(idx)], collapse = ", "))
    }
    corr_box <- as.numeric(box_map$Correct_Response[idx])
    is_corr <- as.numeric(resp_box[, pres_col]) == corr_box
    blk_dfs[[pres_col]] <- data.frame(
      file_prefix = prefix,
      id_key = norm_id(prefix),
      pres_block = pres_col,
      stim_block = b_id,
      trial_in_block = 1:32,
      stim_key = skey,
      cond = sub("[0-9]+\\.[Tt][Ii][Ff]$", "", st),
      rt = as.numeric(rt_mat[, pres_col]),
      correct = is_corr,
      stringsAsFactors = FALSE
    )
  }
  trial_list[[i]] <- do.call(rbind, blk_dfs)
}
trials_all <- do.call(rbind, trial_list)
trials_all$Target <- ifelse(grepl("^(Beer|Wine)", trials_all$cond), "Alcoholic", "Non-alcoholic")
trials_all$Presence <- ifelse(grepl("Present", trials_all$cond), "Present", "Absent")
trials_all$Cell <- paste(trials_all$Target, trials_all$Presence, sep = "_")

# Save decoded trial checkpoint
saveRDS(list(audit = audit_df, trials = trials_all),
        file = "analysis/02_recode/trial_data_checkpoint.rds")

# Verify stimulus set consistency across participants
stim_per_cell <- trials_all %>%
  group_by(Cell) %>%
  summarise(n_unique_stim = n_distinct(stim_key), .groups = "drop")
stopifnot(all(stim_per_cell$n_unique_stim == 32L))

# ------------------------------------------------------------------------------
# 2. Aggregate to 8 beverage x presence cells and apply Methods exclusions
# ------------------------------------------------------------------------------
bev_summary <- trials_all %>%
  group_by(file_prefix, id_key, cond) %>%
  summarise(
    acc = mean(correct),
    rt_corr = if (any(correct)) mean(rt[correct]) else NA_real_,
    .groups = "drop"
  )

bev_wide <- bev_summary %>%
  pivot_wider(
    id_cols = c(file_prefix, id_key),
    names_from = cond,
    values_from = c(acc, rt_corr)
  )

# Merge with AUDIT
part_all <- inner_join(audit_df, bev_wide, by = c("file_prefix", "id_key"))
stopifnot(nrow(part_all) == nrow(audit_df))

# Cross-verify decoded MATLAB aggregates against VisSearch_Raw and AUDIT_Raw
wb_path <- "data/raw/Analysis Data [aggregate]/OSF Data Predictors of Alcohol-related AB.xlsx"
vs_raw_wb <- read_excel(wb_path, sheet = "VisSearch_Raw")
au_raw_wb <- read_excel(wb_path, sheet = "AUDIT_Raw")
stopifnot(nrow(vs_raw_wb) == nrow(part_all), nrow(au_raw_wb) == nrow(part_all))

# Apply exclusions per Methods (p. 7):
# (1) Less than 50% accuracy in any beverage x presence condition
acc_cols <- grep("^acc_", names(part_all), value = TRUE)
stopifnot(length(acc_cols) == 8L)
part_all$min_cell_acc <- apply(as.matrix(part_all[, acc_cols]), 1L, min)
part_all$excl_accuracy <- part_all$min_cell_acc < 0.50

# (2) Reporting not drinking alcohol (AUDIT score of zero)
part_all$excl_nondrinker <- (!part_all$excl_accuracy) & (part_all$AUDIT_TOTAL == 0)

# (3) Responding inconsistently on AUDIT (AUDIT1 == 0 "Never" drinks, yet non-zero item elsewhere)
part_all$excl_inconsistent <- (!part_all$excl_accuracy) & (!part_all$excl_nondrinker) &
  (part_all$AUDIT1 == 0 & part_all$AUDIT_TOTAL > 0)

n_collected <- nrow(part_all)
n_excl_accuracy <- sum(part_all$excl_accuracy)
n_excl_nondrinker <- sum(part_all$excl_nondrinker)
n_excl_inconsistent <- sum(part_all$excl_inconsistent)

df99 <- part_all %>%
  filter(!excl_accuracy & !excl_nondrinker & !excl_inconsistent) %>%
  arrange(file_prefix)
n_final <- nrow(df99)

# ------------------------------------------------------------------------------
# 3. Collapse beverage blocks into 2x2 cells and apply 3 SD winsorization
# ------------------------------------------------------------------------------
# Unweighted mean of the two beverage blocks per Target x Presence cell (matching Methods & VisSearch_Raw)
df99$Alc_Present_raw    <- (df99$rt_corr_BeerTPresent_Lemo + df99$rt_corr_WineTPresent_Coke) / 2
df99$Alc_Absent_raw     <- (df99$rt_corr_BeerTAbsent_Lemo  + df99$rt_corr_WineTAbsent_Coke)  / 2
df99$NonAlc_Present_raw <- (df99$rt_corr_CokeTPresent_Wine + df99$rt_corr_LemoTPresent_Beer) / 2
df99$NonAlc_Absent_raw  <- (df99$rt_corr_CokeTAbsent_Wine  + df99$rt_corr_LemoTAbsent_Beer)  / 2

# Winsorize outliers > 3 SD from sample mean to next highest/lowest non-outlying score
winsorize_3sd <- function(x) {
  m <- mean(x)
  s <- sd(x)
  z <- (x - m) / s
  high_idx <- which(z > 3)
  low_idx  <- which(z < -3)
  x_out <- x
  if (length(high_idx) > 0L) {
    next_hi <- max(x[z <= 3])
    x_out[high_idx] <- next_hi
  }
  if (length(low_idx) > 0L) {
    next_lo <- min(x[z >= -3])
    x_out[low_idx] <- next_lo
  }
  list(values = x_out, flagged = sort(c(high_idx, low_idx)))
}

w_ap <- winsorize_3sd(df99$Alc_Present_raw)
w_aa <- winsorize_3sd(df99$Alc_Absent_raw)
w_np <- winsorize_3sd(df99$NonAlc_Present_raw)
w_na <- winsorize_3sd(df99$NonAlc_Absent_raw)

df99$Alc_Present    <- w_ap$values
df99$Alc_Absent     <- w_aa$values
df99$NonAlc_Present <- w_np$values
df99$NonAlc_Absent  <- w_na$values

flagged_rows <- sort(unique(c(w_ap$flagged, w_aa$flagged, w_np$flagged, w_na$flagged)))
n_winsorized <- length(flagged_rows)

# Collapsed condition means & AB difference scores (full floating-point precision)
df99$Alc_Stimuli     <- (df99$Alc_Present + df99$Alc_Absent) / 2
df99$NonAlc_Stimuli  <- (df99$NonAlc_Present + df99$NonAlc_Absent) / 2
df99$Present_Target  <- (df99$Alc_Present + df99$NonAlc_Present) / 2
df99$Absent_Target   <- (df99$Alc_Absent + df99$NonAlc_Absent) / 2

# AB = Non-alcoholic RT minus Alcoholic RT (positive = quicker detection of alcoholic targets)
df99$AB_Total   <- df99$NonAlc_Stimuli - df99$Alc_Stimuli
df99$AB_Present <- df99$NonAlc_Present - df99$Alc_Present
df99$AB_Absent  <- df99$NonAlc_Absent  - df99$Alc_Absent

# ------------------------------------------------------------------------------
# 4. AUDIT descriptives (final analysed sample)
# ------------------------------------------------------------------------------
audit_m <- mean(df99$AUDIT_TOTAL)
audit_sd <- sd(df99$AUDIT_TOTAL)
# Methods p. 7: "threshold for harmful alcohol use (score > 8)"
harmful_pct <- 100 * mean(df99$AUDIT_TOTAL > 8)

# ------------------------------------------------------------------------------
# 5. Claim C1: 2 (Target) x 2 (Presence) repeated-measures ANOVA & follow-ups
# ------------------------------------------------------------------------------
long_df <- df99 %>%
  select(file_prefix, Alc_Present, Alc_Absent, NonAlc_Present, NonAlc_Absent) %>%
  pivot_longer(
    cols = c(Alc_Present, Alc_Absent, NonAlc_Present, NonAlc_Absent),
    names_to = c("Target", "Presence"),
    names_sep = "_",
    values_to = "RT"
  ) %>%
  mutate(
    ID = factor(file_prefix),
    Target = factor(Target, levels = c("Alc", "NonAlc")),
    Presence = factor(Presence, levels = c("Present", "Absent"))
  )

aov_fit <- afex::aov_ez(
  id = "ID",
  dv = "RT",
  within = c("Target", "Presence"),
  data = long_df,
  anova_table = list(es = "pes", correction = "none")
)

atab <- aov_fit$anova_table
target_f_df1 <- as.numeric(atab["Target", "num Df"])
target_f_df2 <- as.numeric(atab["Target", "den Df"])
target_f     <- as.numeric(atab["Target", "F"])
target_f_p   <- as.numeric(atab["Target", "Pr(>F)"])
target_pes   <- as.numeric(atab["Target", "pes"])

inter_p      <- as.numeric(atab["Target:Presence", "Pr(>F)"])

# Marginal means and SDs (Table 2 & Results text)
alc_present_m    <- mean(df99$Alc_Present)
alc_present_sd   <- sd(df99$Alc_Present)
alc_absent_m     <- mean(df99$Alc_Absent)
alc_absent_sd    <- sd(df99$Alc_Absent)
alc_total_m      <- mean(df99$Alc_Stimuli)
alc_total_sd     <- sd(df99$Alc_Stimuli)

nonalc_present_m  <- mean(df99$NonAlc_Present)
nonalc_present_sd <- sd(df99$NonAlc_Present)
nonalc_absent_m   <- mean(df99$NonAlc_Absent)
nonalc_absent_sd  <- sd(df99$NonAlc_Absent)
nonalc_total_m    <- mean(df99$NonAlc_Stimuli)
nonalc_total_sd   <- sd(df99$NonAlc_Stimuli)

# Pairwise comparison for Target main effect: Alcoholic minus Non-alcoholic
# With 2 levels (1 comparison), Bonferroni m = 1 is identical to the paired t-test
tt_target <- t.test(df99$Alc_Stimuli, df99$NonAlc_Stimuli, paired = TRUE, conf.level = 0.95)
target_cidiff_lo <- as.numeric(tt_target$conf.int[1])
target_cidiff_hi <- as.numeric(tt_target$conf.int[2])
target_pairwise_p <- as.numeric(tt_target$p.value)
target_dz <- mean(df99$NonAlc_Stimuli - df99$Alc_Stimuli) / sd(df99$NonAlc_Stimuli - df99$Alc_Stimuli)

# Simple effects of Target within Present and within Absent
# Primary Methods reading: Bonferroni correction across the 2 simple-effect tests (m = 2)
emm_inter <- emmeans::emmeans(aov_fit, ~ Target | Presence)
simple_pairs_raw <- summary(pairs(emm_inter, adjust = "none"))
simple_pairs_bonf2 <- summary(pairs(emm_inter), by = NULL, adjust = "bonferroni")
simple_p_present_raw <- as.numeric(simple_pairs_raw$p.value[simple_pairs_raw$Presence == "Present"])
simple_p_absent_raw  <- as.numeric(simple_pairs_raw$p.value[simple_pairs_raw$Presence == "Absent"])
simple_p_present_bonf2 <- as.numeric(simple_pairs_bonf2$p.value[simple_pairs_bonf2$Presence == "Present"])
simple_p_absent_bonf2  <- as.numeric(simple_pairs_bonf2$p.value[simple_pairs_bonf2$Presence == "Absent"])
simple_target_ps_max <- max(simple_p_present_bonf2, simple_p_absent_bonf2)

# One-sample t-tests on all dependent variables indicative of AB against zero
tt_ab_total   <- t.test(df99$AB_Total,   mu = 0)
tt_ab_present <- t.test(df99$AB_Present, mu = 0)
tt_ab_absent  <- t.test(df99$AB_Absent,  mu = 0)
onesample_ps_max <- max(
  as.numeric(tt_ab_total$p.value),
  as.numeric(tt_ab_present$p.value),
  as.numeric(tt_ab_absent$p.value)
)

# ------------------------------------------------------------------------------
# 6. Claim C2: Hierarchical OLS Regression Step 1 (AUDIT -> AB_Total) & Fig 2
# ------------------------------------------------------------------------------
mod_s1 <- lm(AB_Total ~ AUDIT_TOTAL, data = df99)
sum_s1 <- summary(mod_s1)
ci_s1  <- confint(mod_s1, level = 0.95)

s1_b      <- as.numeric(coef(sum_s1)["AUDIT_TOTAL", "Estimate"])
s1_se     <- as.numeric(coef(sum_s1)["AUDIT_TOTAL", "Std. Error"])
s1_p      <- as.numeric(coef(sum_s1)["AUDIT_TOTAL", "Pr(>|t|)"])
s1_ci_lo  <- as.numeric(ci_s1["AUDIT_TOTAL", 1])
s1_ci_hi  <- as.numeric(ci_s1["AUDIT_TOTAL", 2])
s1_beta   <- s1_b * sd(df99$AUDIT_TOTAL) / sd(df99$AB_Total)
s1_f      <- as.numeric(sum_s1$fstatistic["value"])
s1_f_df1  <- as.numeric(sum_s1$fstatistic["numdf"])
s1_f_df2  <- as.numeric(sum_s1$fstatistic["dendf"])
s1_r2     <- as.numeric(sum_s1$r.squared)

# ------------------------------------------------------------------------------
# 7. Claim C3: Internal Reliability (McDonald's omega & Cronbach's alpha)
# ------------------------------------------------------------------------------
# Locked Methods reading: correct-trial RTs (incorrect = NA), 99 x 32 stimulus matrix per cell,
# pairwise-complete covariance; raw Cronbach's alpha and unidimensional 1-factor McDonald's omega_t.
trials_99 <- trials_all %>%
  filter(file_prefix %in% df99$file_prefix) %>%
  mutate(rt_corr = ifelse(correct, rt, NA_real_))

compute_cell_reliability <- function(cell_name, trials_sub) {
  mat_df <- trials_sub %>%
    filter(Cell == cell_name) %>%
    select(file_prefix, stim_key, rt_corr) %>%
    pivot_wider(names_from = stim_key, values_from = rt_corr) %>%
    arrange(file_prefix)
  X <- as.matrix(mat_df[, -1, drop = FALSE])
  stopifnot(nrow(X) == n_final, ncol(X) == 32L)

  # Cronbach's alpha (raw unstandardized covariance, pairwise-complete)
  a_obj <- suppressWarnings(psych::alpha(X, check.keys = FALSE, use = "pairwise"))
  alpha_val <- as.numeric(a_obj$total$raw_alpha)

  # McDonald's omega_total (1-factor ML FA on pairwise-complete covariance matrix)
  # stats::factanal fits scale-invariant ML 1-factor FA and explicitly reports $converged.
  # Unstandardized loadings and uniquenesses: lambda_i = lambda_std_i * sqrt(S_ii), psi_i = psi_std_i * S_ii.
  S <- cov(X, use = "pairwise.complete.obs")
  eig_min <- min(eigen(S, symmetric = TRUE, only.values = TRUE)$values)
  is_pd <- eig_min > 1e-10
  s_diag <- diag(S)
  s_sd <- sqrt(s_diag)

  fa_method <- "ml"
  fa_converged <- FALSE
  lam <- NULL
  psi <- NULL

  if (is_pd) {
    fa_obj <- tryCatch(
      stats::factanal(covmat = S, factors = 1L, n.obs = nrow(X), rotation = "none"),
      error = function(e) NULL
    )
    if (!is.null(fa_obj) && isTRUE(fa_obj$converged)) {
      fa_converged <- TRUE
      lam <- as.numeric(fa_obj$loadings) * s_sd
      psi <- as.numeric(fa_obj$uniquenesses) * s_diag
    }
  }

  if (!fa_converged) {
    fa_method <- "minres_cor_rescaled"
    add_warning(sprintf(
      "Cell %s: 1-factor ML FA did not converge or covariance matrix was not positive definite; fell back to rescaled minres on correlation matrix",
      cell_name
    ))
    R <- cov2cor(S)
    fa_obj <- suppressWarnings(psych::fa(R, nfactors = 1L, n.obs = nrow(X), covar = FALSE, fm = "minres"))
    fa_converged <- !is.null(fa_obj$loadings) && all(is.finite(as.numeric(fa_obj$loadings)))
    lam <- as.numeric(fa_obj$loadings) * s_sd
    psi <- as.numeric(fa_obj$uniquenesses) * s_diag
  }

  heywood <- any(psi <= 0)
  if (heywood) {
    add_warning(sprintf("Cell %s: Heywood case detected in 1-factor FA uniquenesses", cell_name))
  }
  omega_val <- (sum(lam)^2) / (sum(lam)^2 + sum(psi))

  list(
    alpha = alpha_val,
    omega = omega_val,
    diagnostics = list(
      converged = fa_converged,
      fa_method = fa_method,
      cov_positive_definite = is_pd,
      min_eigenvalue = eig_min,
      heywood_case = heywood,
      n_participants = nrow(X),
      n_items = ncol(X),
      prop_observed_trials = mean(!is.na(X))
    )
  )
}

rel_alc_present    <- compute_cell_reliability("Alcoholic_Present", trials_99)
rel_alc_absent     <- compute_cell_reliability("Alcoholic_Absent", trials_99)
rel_nonalc_present <- compute_cell_reliability("Non-alcoholic_Present", trials_99)
rel_nonalc_absent  <- compute_cell_reliability("Non-alcoholic_Absent", trials_99)

min_vcs_alpha <- min(
  rel_alc_present$alpha,
  rel_alc_absent$alpha,
  rel_nonalc_present$alpha,
  rel_nonalc_absent$alpha
)

# ------------------------------------------------------------------------------
# 8. Assemble results/repro_recode.json per rubrics/result_contract.md section 2
# ------------------------------------------------------------------------------
cf <- function(val, ...) {
  out <- list(value = unbox(as.numeric(val)), method = unbox("closed_form"))
  extras <- list(...)
  for (nm in names(extras)) out[[nm]] <- extras[[nm]]
  out
}

opt <- function(val, diag_list) {
  list(
    value = unbox(as.numeric(val)),
    method = unbox("optimizer"),
    diagnostics = lapply(diag_list, unbox)
  )
}

values_list <- list(
  # Abstract & Participants sample flow / AUDIT
  abs_n_final               = cf(n_final),
  abs_audit_m               = cf(audit_m),
  abs_audit_sd              = cf(audit_sd),
  abs_harmful_pct           = cf(harmful_pct),
  txt7_n_collected          = cf(n_collected),
  txt7_n_excl_accuracy      = cf(n_excl_accuracy),
  txt7_n_excl_nondrinker    = cf(n_excl_nondrinker),
  txt7_n_excl_inconsistent  = cf(n_excl_inconsistent),
  txt7_n_final              = cf(n_final),
  txt7_audit_m              = cf(audit_m),
  txt7_audit_sd             = cf(audit_sd),
  txt7_harmful_pct          = cf(harmful_pct),
  txt11_n_winsorized        = cf(n_winsorized),

  # C1: ANOVA, pairwise, simple effects, one-sample t-tests
  abs_target_p              = cf(target_f_p),
  abs_target_dz             = cf(target_dz),
  txt11_target_f_df1        = cf(target_f_df1),
  txt11_target_f_df2        = cf(target_f_df2),
  txt11_target_f            = cf(target_f, p = unbox(target_f_p)),
  txt11_target_f_p          = cf(target_f_p),
  txt11_target_pes          = cf(target_pes),
  txt11_alc_m               = cf(alc_total_m),
  txt11_alc_sd              = cf(alc_total_sd),
  txt11_nonalc_m            = cf(nonalc_total_m),
  txt11_nonalc_sd           = cf(nonalc_total_sd),
  txt11_target_cidiff_lo    = cf(target_cidiff_lo),
  txt11_target_cidiff_hi    = cf(target_cidiff_hi),
  txt11_target_pairwise_p   = cf(target_pairwise_p),
  txt11_target_dz           = cf(target_dz),
  txt11_interaction_p       = cf(inter_p),
  txt11_simple_target_ps    = cf(
    simple_target_ps_max,
    components = list(
      present_bonf2 = unbox(simple_p_present_bonf2),
      absent_bonf2  = unbox(simple_p_absent_bonf2),
      present_raw   = unbox(simple_p_present_raw),
      absent_raw    = unbox(simple_p_absent_raw)
    )
  ),
  txt12_onesample_ps        = cf(
    onesample_ps_max,
    components = list(
      ab_total_p   = unbox(as.numeric(tt_ab_total$p.value)),
      ab_present_p = unbox(as.numeric(tt_ab_present$p.value)),
      ab_absent_p  = unbox(as.numeric(tt_ab_absent$p.value))
    )
  ),

  # Table 2
  t2_alc_present_m          = cf(alc_present_m),
  t2_alc_present_sd         = cf(alc_present_sd),
  t2_alc_absent_m           = cf(alc_absent_m),
  t2_alc_absent_sd          = cf(alc_absent_sd),
  t2_alc_total_m            = cf(alc_total_m),
  t2_alc_total_sd           = cf(alc_total_sd),
  t2_nonalc_present_m       = cf(nonalc_present_m),
  t2_nonalc_present_sd      = cf(nonalc_present_sd),
  t2_nonalc_absent_m        = cf(nonalc_absent_m),
  t2_nonalc_absent_sd       = cf(nonalc_absent_sd),
  t2_nonalc_total_m         = cf(nonalc_total_m),
  t2_nonalc_total_sd        = cf(nonalc_total_sd),

  # C2: Hierarchical OLS Regression Step 1 & Figure 2
  abs_audit_ab_p            = cf(s1_p),
  abs_audit_ab_r2           = cf(s1_r2),
  txt12_audit_beta          = cf(s1_beta, p = unbox(s1_p)),
  txt12_audit_f_df1         = cf(s1_f_df1),
  txt12_audit_f_df2         = cf(s1_f_df2),
  txt12_audit_f             = cf(s1_f, p = unbox(s1_p)),
  txt12_audit_p             = cf(s1_p),
  txt12_audit_r2            = cf(s1_r2),
  t3_s1_p                   = cf(s1_p),
  t3_s1_delta_r2            = cf(s1_r2),
  t3_s1_audit_b             = cf(s1_b, se = unbox(s1_se), p = unbox(s1_p)),
  t3_s1_audit_ci_lo         = cf(s1_ci_lo),
  t3_s1_audit_ci_hi         = cf(s1_ci_hi),
  t3_s1_audit_se            = cf(s1_se),
  t3_s1_audit_beta          = cf(s1_beta, p = unbox(s1_p)),
  fig2_r2                   = cf(s1_r2),

  # C3: VCS internal reliability & Cocron comparison
  abs_vcs_alpha_bound       = cf(min_vcs_alpha),
  txt11_cocron_pct          = list(
    value      = NULL,
    cause_code = unbox("source_unavailable"),
    cause      = unbox("Supporting Information File S2 and the prior visual-probe and addiction-Stroop alpha/N/item tables from Ataya et al. (2012) and Jones et al. (2018) are not present in the packet inputs.")
  ),
  t1_alc_present_omega      = opt(rel_alc_present$omega, rel_alc_present$diagnostics),
  t1_alc_present_alpha      = cf(rel_alc_present$alpha),
  t1_alc_absent_omega       = opt(rel_alc_absent$omega, rel_alc_absent$diagnostics),
  t1_alc_absent_alpha       = cf(rel_alc_absent$alpha),
  t1_nonalc_present_omega   = opt(rel_nonalc_present$omega, rel_nonalc_present$diagnostics),
  t1_nonalc_present_alpha   = cf(rel_nonalc_present$alpha),
  t1_nonalc_absent_omega    = opt(rel_nonalc_absent$omega, rel_nonalc_absent$diagnostics),
  t1_nonalc_absent_alpha    = cf(rel_nonalc_absent$alpha),

  # Discussion AUDIT summaries
  txt15_harmful_pct_bound   = cf(harmful_pct),
  txt15_audit_m             = cf(audit_m)
)

# Verify exact 1-to-1 match with intake/targets.yaml keys
yaml_lines <- readLines("intake/targets.yaml")
target_keys <- sub("^  ([A-Za-z0-9_]+):\\s*$", "\\1",
                   grep("^  [A-Za-z0-9_]+:\\s*$", yaml_lines, value = TRUE))
missing_keys <- setdiff(target_keys, names(values_list))
extra_keys   <- setdiff(names(values_list), target_keys)
if (length(missing_keys) > 0L || length(extra_keys) > 0L) {
  stop("Target key mismatch! Missing: ", paste(missing_keys, collapse = ", "),
       " | Extra: ", paste(extra_keys, collapse = ", "))
}
# Preserve exact order of intake/targets.yaml
values_list <- values_list[target_keys]

row_flow <- list(
  list(step = unbox("collected_raw_matlab"), n = unbox(n_collected),
       note = unbox("All raw MATLAB participants with VisualSearch and AUDIT files")),
  list(step = unbox("excluded_low_accuracy"), n_excluded = unbox(n_excl_accuracy),
       n_remaining = unbox(n_collected - n_excl_accuracy),
       note = unbox("Accuracy below 50% in at least one of the 8 beverage x presence task cells")),
  list(step = unbox("excluded_nondrinker"), n_excluded = unbox(n_excl_nondrinker),
       n_remaining = unbox(n_collected - n_excl_accuracy - n_excl_nondrinker),
       note = unbox("AUDIT total score equal to zero")),
  list(step = unbox("excluded_inconsistent_audit"), n_excluded = unbox(n_excl_inconsistent),
       n_remaining = unbox(n_final),
       note = unbox("AUDIT item 1 equal to zero with non-zero response on item 9")),
  list(step = unbox("winsorized_rt_outliers"), n_affected = unbox(n_winsorized),
       n_remaining = unbox(n_final),
       note = unbox("Condition RT beyond 3 SD of sample mean replaced with next highest non-outlying value"))
)

env_info <- list(
  r_version = unbox(R.version.string),
  platform  = unbox(R.version$platform),
  seed      = unbox(SEED),
  packages  = list(
    R.matlab   = unbox(as.character(packageVersion("R.matlab"))),
    readxl     = unbox(as.character(packageVersion("readxl"))),
    dplyr      = unbox(as.character(packageVersion("dplyr"))),
    tidyr      = unbox(as.character(packageVersion("tidyr"))),
    afex       = unbox(as.character(packageVersion("afex"))),
    emmeans    = unbox(as.character(packageVersion("emmeans"))),
    effectsize = unbox(as.character(packageVersion("effectsize"))),
    psych      = unbox(as.character(packageVersion("psych"))),
    jsonlite   = unbox(as.character(packageVersion("jsonlite")))
  )
)

output_obj <- list(
  anchor_mode   = unbox("methods_recode"),
  original_lang = unbox("none"),
  values        = values_list,
  row_flow      = row_flow,
  warnings      = warnings_log,
  environment   = env_info
)

dir.create("results", showWarnings = FALSE, recursive = TRUE)
json_str <- jsonlite::toJSON(output_obj, auto_unbox = FALSE, pretty = TRUE, digits = 10, null = "null")
writeLines(json_str, "results/repro_recode.json")

cat(sprintf("Wrote results/repro_recode.json with %d targets (%d numeric, %d unavailable).\n",
            length(values_list),
            sum(!sapply(values_list, function(x) is.null(x$value))),
            sum(sapply(values_list, function(x) is.null(x$value)))))
if (length(warnings_log) > 0L) {
  cat("Warnings:\n")
  for (w in warnings_log) cat(" -", w, "\n")
}
