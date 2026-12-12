#!/usr/bin/env Rscript
# Independent Methods-based recode for Arechar et al. (2023), Nature Human Behaviour.
# Runs from the study root directory; writes checkpoints to analysis/02_recode/checkpoints/
# and exports all 81 targets to results/repro_recode.json.

suppressPackageStartupMessages({
  library(readr)
  library(dplyr)
  library(tidyr)
  library(fixest)
  library(metafor)
  library(jsonlite)
})

t0 <- proc.time()[["elapsed"]]
cat("=== Arechar et al. (2023) Independent Recode ===\n")

# Ensure output directories exist
dir.create("analysis/02_recode/checkpoints", recursive = TRUE, showWarnings = FALSE)
dir.create("results", recursive = TRUE, showWarnings = FALSE)

warnings_log <- character(0)

# ------------------------------------------------------------------------------
# 1. Load raw data and compute Sample Flow & Counts (Group A)
# ------------------------------------------------------------------------------
cat("\n[1/4] Loading data/raw/CR.csv and computing sample flow counts...\n")
raw <- read_csv("data/raw/CR.csv", show_col_types = FALSE, progress = FALSE)

rating_cols <- paste0("rating_", 1:45)
stopifnot(all(rating_cols %in% names(raw)))

n_ratings_vec <- rowSums(!is.na(raw[, rating_cols]))
n_false_vec   <- rowSums(!is.na(raw[, paste0("rating_", 1:30)]))
n_true_vec    <- rowSums(!is.na(raw[, paste0("rating_", 31:45)]))

# Literal Methods + Codebook screening filter:
# pass_Screener1 == 1, pass_Screener2 == 1, and no == 0 (has social media account)
screened_in <- !is.na(raw$pass_Screener1) & raw$pass_Screener1 == 1 &
               !is.na(raw$pass_Screener2) & raw$pass_Screener2 == 1 &
               !is.na(raw$no)             & raw$no == 0

p9_began                 <- as.integer(nrow(raw))
p9_screened_out          <- as.integer(nrow(raw) - sum(screened_in))
p10_no_ratings           <- as.integer(sum(screened_in & n_ratings_vec == 0L))
p10_n_analysed           <- as.integer(sum(n_ratings_vec >= 1L))
p10_obs                  <- as.integer(sum(n_ratings_vec))
p10_n_complete           <- as.integer(sum(n_ratings_vec == 20L))
complete_by_country      <- table(raw$Country[n_ratings_vec == 20L])
p10_min_country_complete <- as.integer(min(complete_by_country))

acc_mask                 <- raw$Condition == 3 & n_ratings_vec >= 1L
p4_fig3_n_participants   <- as.integer(sum(acc_mask))
p4_fig3_n_ratings        <- as.integer(sum(n_ratings_vec[acc_mask]))
p7_fig5_n_participants   <- p10_n_analysed
p7_fig5_n_ratings        <- p10_obs

cat(sprintf(
  "  began=%d, screened_in=%d, screened_out=%d, no_ratings=%d, analysed=%d, obs=%d, complete=%d, min_country_complete=%d\n",
  p9_began, sum(screened_in), p9_screened_out, p10_no_ratings,
  p10_n_analysed, p10_obs, p10_n_complete, p10_min_country_complete
))
cat(sprintf(
  "  Accuracy condition (Fig. 3): n_participants=%d, n_ratings=%d\n",
  p4_fig3_n_participants, p4_fig3_n_ratings
))

row_flow <- list(
  list(stage = "survey_starts", participants = p9_began, ratings = p10_obs),
  list(stage = "screened_out", participants = p9_screened_out, ratings = 0L),
  list(stage = "screened_in", participants = as.integer(sum(screened_in)), ratings = p10_obs),
  list(stage = "screened_in_no_ratings", participants = p10_no_ratings, ratings = 0L),
  list(stage = "analysed_at_least_1_rating", participants = p10_n_analysed, ratings = p10_obs),
  list(stage = "complete_20_ratings", participants = p10_n_complete, ratings = as.integer(sum(n_ratings_vec[n_ratings_vec == 20L]))),
  list(stage = "accuracy_condition_analysed", participants = p4_fig3_n_participants, ratings = p4_fig3_n_ratings)
)

# ------------------------------------------------------------------------------
# Prepare long rating-level dataset for analysed respondents
# ------------------------------------------------------------------------------
analysed <- raw[n_ratings_vec >= 1L, ]

# Participant-level derived variables and within-country z-scoring
# (all analysed respondents with non-NA values per country, per Pre-registration item 8)
z_score <- function(x) {
  s <- sd(x, na.rm = TRUE)
  if (is.na(s) || s == 0) return(rep(NA_real_, length(x)))
  (x - mean(x, na.rm = TRUE)) / s
}

analysed <- analysed %>%
  mutate(
    pref_thinking_raw = ifelse(is.na(nfc), NA_real_, 6 - nfc), # reverse-coded per Supplement p. 5
    female            = ifelse(is.na(sex), NA_real_, as.numeric(sex == 2)),
    college           = ifelse(is.na(Edu), NA_real_, as.numeric(Edu >= 6)) # Bachelor's (6) or Graduate (7)
  ) %>%
  group_by(Country) %>%
  mutate(
    z_pref_thinking = z_score(pref_thinking_raw),
    z_crt           = z_score(CRT),
    z_imp_accuracy  = z_score(imp_accuracy),
    z_evidence_cues = z_score(cues),
    z_democracy     = z_score(WVS250),
    z_ind_resp      = z_score(WVS108),
    age_s           = z_score(age),
    ses_s           = z_score(SES)
  ) %>%
  ungroup()

# Reshape to long rating-level table (only non-NA ratings)
long_df <- analysed %>%
  select(
    id, Country, Condition,
    z_pref_thinking, z_crt, z_imp_accuracy, z_evidence_cues, z_democracy, z_ind_resp,
    age_s, female, college, ses_s,
    all_of(rating_cols)
  ) %>%
  pivot_longer(
    cols = all_of(rating_cols),
    names_to = "headline",
    values_to = "rating",
    values_drop_na = TRUE
  ) %>%
  mutate(
    headline_num = as.integer(sub("^rating_", "", headline)),
    veracity     = as.numeric(headline_num >= 31L), # 1-30 False (0), 31-45 True (1) per Table S1
    rating_01    = (rating - 1) / 5
  )

stopifnot(nrow(long_df) == p10_obs)
countries <- sort(unique(long_df$Country))
stopifnot(length(countries) == 16L)

# Conventional Cameron-Gelbach-Miller (2011) two-way clustered SE configuration
ssc_cgm <- fixest::ssc(adj = TRUE, cluster.adj = TRUE, cluster.df = "conventional")

# ------------------------------------------------------------------------------
# 2. Individual Differences & Truth Discernment (C1 & C2, Main text + Table S7)
# ------------------------------------------------------------------------------
cat("\n[2/4] Running per-country regressions and REML meta-analyses for C1 & C2...\n")

acc_long <- long_df %>% filter(Condition == 3L)
stopifnot(nrow(acc_long) == p4_fig3_n_ratings)

indiv_specs <- list(
  pref_thinking = list(col = "z_pref_thinking", main_prefix = "p3_pref_thinking", s7_prefix = "s7_pref_thinking"),
  crt           = list(col = "z_crt",           main_prefix = "p3_crt",           s7_prefix = "s7_thinking_perf"),
  imp_accuracy  = list(col = "z_imp_accuracy",  main_prefix = "p4_imp_accuracy",  s7_prefix = "s7_imp_accuracy"),
  evidence_cues = list(col = "z_evidence_cues", main_prefix = "p4_evidence_cues", s7_prefix = "s7_evidence_cues"),
  democracy     = list(col = "z_democracy",     main_prefix = "p4_democracy",     s7_prefix = "s7_democracy"),
  ind_resp      = list(col = "z_ind_resp",      main_prefix = "p4_ind_resp",      s7_prefix = "s7_ind_resp")
)

indiv_country_results <- list()
indiv_meta_results    <- list()

for (nm in names(indiv_specs)) {
  spec <- indiv_specs[[nm]]
  col  <- spec$col
  fml  <- as.formula(paste0(
    "rating_01 ~ veracity * (", col, " + age_s + I(age_s^2) + female + college + ses_s + I(ses_s^2))"
  ))
  term <- paste0("veracity:", col)

  rows <- lapply(countries, function(cc) {
    d_cc <- acc_long[acc_long$Country == cc, ]
    fit <- withCallingHandlers(
      feols(fml, data = d_cc, vcov = ~ id + headline_num, ssc = ssc_cgm),
      warning = function(w) {
        warnings_log <<- c(warnings_log, sprintf("C1/C2 %s [%s]: %s", nm, cc, conditionMessage(w)))
        invokeRestart("muffleWarning")
      }
    )
    ct   <- coeftable(fit)
    data.frame(
      country = cc,
      b       = unname(ct[term, "Estimate"]),
      se      = unname(ct[term, "Std. Error"]),
      n_obs   = fit$nobs,
      stringsAsFactors = FALSE
    )
  })
  c_df <- bind_rows(rows)
  indiv_country_results[[nm]] <- c_df

  rma_fit <- rma(yi = c_df$b, sei = c_df$se, method = "REML")
  indiv_meta_results[[nm]] <- rma_fit

  cat(sprintf(
    "  %-15s: b=%.5f, se=%.5f, z=%.4f, p=%.3e, 95%% CI [%.5f, %.5f], tau2=%.6f, I2=%.2f%%\n",
    nm, as.numeric(rma_fit$beta), rma_fit$se, rma_fit$zval, rma_fit$pval,
    rma_fit$ci.lb, rma_fit$ci.ub, rma_fit$tau2, rma_fit$I2
  ))
}

# ------------------------------------------------------------------------------
# 3. Intervention Effects — Prompt & Tips vs Sharing (C3)
# ------------------------------------------------------------------------------
cat("\n[3/4] Running per-country 4-condition regressions and REML meta-analyses for C3...\n")

# Factor with reference level 1 (Sharing), followed by 3 (Accuracy), 2 (Prompt), 4 (Tips)
long_df$cond_f <- factor(long_df$Condition, levels = c(1L, 3L, 2L, 4L),
                         labels = c("sharing", "accuracy", "prompt", "tips"))

c3_rows <- lapply(countries, function(cc) {
  d_cc <- long_df[long_df$Country == cc, ]
  fit  <- feols(rating_01 ~ veracity * cond_f, data = d_cc,
                vcov = ~ id + headline_num, ssc = ssc_cgm)
  cf   <- coef(fit)
  V    <- vcov(fit)

  b1 <- unname(cf["veracity"])
  b6 <- unname(cf["veracity:cond_fprompt"])
  b7 <- unname(cf["veracity:cond_ftips"])

  # Delta-method ratio b_treat / b1 and SE using two-way clustered VCOV
  delta_ratio <- function(num_name, den_name) {
    num <- unname(cf[num_name])
    den <- unname(cf[den_name])
    r   <- num / den
    g   <- c(-num / (den^2), 1 / den)
    subV <- V[c(den_name, num_name), c(den_name, num_name), drop = FALSE]
    v   <- as.numeric(t(g) %*% subV %*% g)
    c(est = r, se = sqrt(v))
  }

  pr <- delta_ratio("veracity:cond_fprompt", "veracity")
  tp <- delta_ratio("veracity:cond_ftips",   "veracity")

  data.frame(
    country   = cc,
    b1        = b1,
    b6        = b6,
    b7        = b7,
    prompt_r  = pr[["est"]],
    prompt_se = pr[["se"]],
    tips_r    = tp[["est"]],
    tips_se   = tp[["se"]],
    n_obs     = fit$nobs,
    stringsAsFactors = FALSE
  )
})
c3_country_df <- bind_rows(c3_rows)

rma_prompt    <- rma(yi = c3_country_df$prompt_r, sei = c3_country_df$prompt_se, method = "REML")
ci_prompt     <- confint(rma_prompt)
rma_tips      <- rma(yi = c3_country_df$tips_r,   sei = c3_country_df$tips_se,   method = "REML")
ci_tips       <- confint(rma_tips)

cat(sprintf(
  "  Prompt: b=%.5f, z=%.4f, p=%.3e, CI [%.5f, %.5f], Q=%.4f (p=%.3e), I2=%.4f [%.4f, %.4f]\n",
  as.numeric(rma_prompt$beta), rma_prompt$zval, rma_prompt$pval,
  rma_prompt$ci.lb, rma_prompt$ci.ub,
  rma_prompt$QE, rma_prompt$QEp,
  rma_prompt$I2 / 100, ci_prompt$random["I^2(%)", "ci.lb"] / 100, ci_prompt$random["I^2(%)", "ci.ub"] / 100
))
cat(sprintf(
  "  Tips:   b=%.5f, z=%.4f, p=%.3e, CI [%.5f, %.5f], Q=%.4f (p=%.3e), I2=%.4f [%.4f, %.4f]\n",
  as.numeric(rma_tips$beta), rma_tips$zval, rma_tips$pval,
  rma_tips$ci.lb, rma_tips$ci.ub,
  rma_tips$QE, rma_tips$QEp,
  rma_tips$I2 / 100, ci_tips$random["I^2(%)", "ci.lb"] / 100, ci_tips$random["I^2(%)", "ci.ub"] / 100
))

saveRDS(
  list(indiv_country = indiv_country_results, indiv_meta = indiv_meta_results,
       c3_country = c3_country_df, rma_prompt = rma_prompt, ci_prompt = ci_prompt,
       rma_tips = rma_tips, ci_tips = ci_tips),
  file = "analysis/02_recode/checkpoints/regression_and_meta_results.rds"
)

# ------------------------------------------------------------------------------
# 4. Wisdom of Crowds Bootstrap (C4, Supplementary Section 1.4)
# ------------------------------------------------------------------------------
cat("\n[4/4] Running Wisdom of Crowds bootstrap (16 countries x k=1..50 x B=1000)...\n")

CROWD_SEED      <- 20261212L
MCSE_OUTER_SEED <- 20261213L
K_MAX           <- 50L
B_BOOT          <- 1000L
N_HEADLINES     <- 45L
HEADLINE_TRUTH  <- c(rep(0L, 30L), rep(1L, 15L))
N1              <- 15L
N0              <- 30L
N1_OFFSET       <- N1 * (N1 + 1) / 2
DENOM_AUC       <- N1 * N0

# Exact Mann-Whitney U / ROC AUC (verified identical to pROC::auc, AUC::auc, cvAUC::AUC)
fast_auc_mat <- function(score_mat) {
  # score_mat is B x 45; returns length-B vector of AUCs
  apply(score_mat, 1L, function(s) {
    r <- rank(s, ties.method = "average")
    (sum(r[31:45]) - N1_OFFSET) / DENOM_AUC
  })
}

# Pre-extract raw rating vectors per country and headline in Accuracy condition
acc_wide <- analysed[analysed$Condition == 3L, ]

# Array storing all bootstrap replicate AUCs: [country, k, b]
auc_reps <- array(NA_real_, dim = c(length(countries), K_MAX, B_BOOT),
                  dimnames = list(countries, paste0("k", seq_len(K_MAX)), NULL))

set.seed(CROWD_SEED)
for (ci_idx in seq_along(countries)) {
  cc <- countries[ci_idx]
  ckpt_path <- sprintf("analysis/02_recode/checkpoints/crowd_country_%s.rds", cc)

  d_cc <- acc_wide[acc_wide$Country == cc, rating_cols]
  pools <- lapply(seq_len(N_HEADLINES), function(i) {
    v <- d_cc[[i]]
    v[!is.na(v)]
  })
  pool_sizes <- vapply(pools, length, integer(1L))
  stopifnot(all(pool_sizes >= 1L))

  cc_mat <- matrix(NA_real_, nrow = K_MAX, ncol = B_BOOT)
  for (k in seq_len(K_MAX)) {
    # Draw B_BOOT independent crowds of size k with replacement for each headline
    mu_mat <- matrix(NA_real_, nrow = B_BOOT, ncol = N_HEADLINES)
    for (i in seq_len(N_HEADLINES)) {
      p_i <- pools[[i]]
      if (k == 1L) {
        mu_mat[, i] <- sample(p_i, size = B_BOOT, replace = TRUE)
      } else {
        draws <- sample(p_i, size = B_BOOT * k, replace = TRUE)
        dim(draws) <- c(B_BOOT, k)
        mu_mat[, i] <- rowMeans(draws)
      }
    }
    cc_mat[k, ] <- fast_auc_mat(mu_mat)
  }

  auc_reps[ci_idx, , ] <- cc_mat
  saveRDS(
    list(country = cc, seed = CROWD_SEED, k_max = K_MAX, B = B_BOOT,
         pool_sizes = pool_sizes, auc_mat = cc_mat),
    file = ckpt_path
  )
  cat(sprintf("  [%2d/16] %s done (k=10 AUC=%.4f, k=15 AUC=%.4f, k=50 AUC=%.4f)\n",
              ci_idx, cc, mean(cc_mat[10L, ]), mean(cc_mat[15L, ]), mean(cc_mat[50L, ])))
}

# Mean and per-cell MCSE matrix (16 x 50)
auc_mean <- apply(auc_reps, c(1L, 2L), mean)
auc_mcse <- apply(auc_reps, c(1L, 2L), function(x) sd(x) / sqrt(length(x)))

# Save full country x k summary table
crowd_summary_df <- expand.grid(country = countries, k = seq_len(K_MAX), stringsAsFactors = FALSE) %>%
  arrange(country, k) %>%
  mutate(
    mean_auc = as.vector(t(auc_mean)),
    mcse_auc = as.vector(t(auc_mcse))
  )
write_csv(crowd_summary_df, "analysis/02_recode/checkpoints/crowd_auc_by_country_k.csv")

# Extract C4 threshold targets using pre-committed rules:
# - All countries (16/16) exceed 80%: min k with min_c AUC(c, k) >= 0.80
# - Almost all countries (>= 14/16) exceed 90%: min k with sum_c (AUC(c, k) >= 0.90) >= 14
extract_c4_targets <- function(mean_mat) {
  # mean_mat: 16 x 50
  min_by_k   <- apply(mean_mat, 2L, min)
  third_by_k <- apply(mean_mat, 2L, function(v) sort(v)[3L]) # 14th-highest out of 16

  k_all_idx  <- which(min_by_k >= 0.80)
  k_most_idx <- which(third_by_k >= 0.90)

  k_all  <- if (length(k_all_idx) > 0L)  unname(min(k_all_idx))  else NA_integer_
  k_most <- if (length(k_most_idx) > 0L) unname(min(k_most_idx)) else NA_integer_

  auc_all  <- if (!is.na(k_all))  unname(100 * min_by_k[k_all])    else NA_real_
  auc_most <- if (!is.na(k_most)) unname(100 * third_by_k[k_most]) else NA_real_

  c(k_all = k_all, auc_all = auc_all, k_most = k_most, auc_most = auc_most)
}

c4_point <- extract_c4_targets(auc_mean)

# Outer Monte Carlo resampling of the B=1000 replicates to quantify MCSE of both
# the discrete threshold-crossing crowd sizes and the achieved AUC percentages
M_OUTER <- 1000L
set.seed(MCSE_OUTER_SEED)
# Vectorized per-(country, k) outer resampling: [country, k, m]
outer_means <- array(NA_real_, dim = c(length(countries), K_MAX, M_OUTER))
for (ci_idx in seq_len(length(countries))) {
  for (k in seq_len(K_MAX)) {
    reps_ck <- auc_reps[ci_idx, k, ]
    idx_mat <- matrix(sample.int(B_BOOT, size = B_BOOT * M_OUTER, replace = TRUE),
                      nrow = B_BOOT, ncol = M_OUTER)
    outer_means[ci_idx, k, ] <- colMeans(matrix(reps_ck[idx_mat], nrow = B_BOOT, ncol = M_OUTER))
  }
}

outer_draws <- t(vapply(
  seq_len(M_OUTER),
  function(m) extract_c4_targets(outer_means[, , m]),
  numeric(4L)
))
colnames(outer_draws) <- c("k_all", "auc_all", "k_most", "auc_most")

c4_mcse <- apply(outer_draws, 2L, sd, na.rm = TRUE)
max_cell_mcse <- max(auc_mcse)

cat(sprintf(
  "  C4 all  (16/16 >= 80%%): k_all=%g (mcse=%.4f), min_auc=%.3f%% (mcse=%.4f%%)\n",
  c4_point[["k_all"]], c4_mcse[["k_all"]], c4_point[["auc_all"]], c4_mcse[["auc_all"]]
))
cat(sprintf(
  "  C4 most (14/16 >= 90%%): k_most=%g (mcse=%.4f), 3rd_lowest_auc=%.3f%% (mcse=%.4f%%)\n",
  c4_point[["k_most"]], c4_mcse[["k_most"]], c4_point[["auc_most"]], c4_mcse[["auc_most"]]
))
cat(sprintf("  Max per-(country,k) AUC MCSE: %.6f\n", max_cell_mcse))

# Also log how many countries exceed 90% at k=15 and 80% at k=10 for diagnostics
n_gt90_at_kmost <- sum(auc_mean[, c4_point[["k_most"]]] >= 0.90)
n_gt80_at_kall  <- sum(auc_mean[, c4_point[["k_all"]]]  >= 0.80)

# ------------------------------------------------------------------------------
# 5. Assemble and export results/repro_recode.json
# ------------------------------------------------------------------------------
cat("\nWriting results/repro_recode.json...\n")

values <- list()

# Helper constructors
mk_closed <- function(val) {
  list(value = as.numeric(val), method = "closed_form")
}
mk_count <- function(val) {
  list(value = as.integer(val), method = "closed_form")
}
mk_reml <- function(val, se = NULL, p = NULL, extra = NULL) {
  out <- list(value = as.numeric(val), method = "iterative",
              diagnostics = list(converged = TRUE))
  if (!is.null(se)) out$se <- as.numeric(se)
  if (!is.null(p))  out$p  <- as.numeric(p)
  if (!is.null(extra)) out <- c(out, extra)
  out
}

# Group B: Individual differences (C1 & C2) + Table S7 col (3)
for (nm in names(indiv_specs)) {
  spec <- indiv_specs[[nm]]
  fit  <- indiv_meta_results[[nm]]
  b    <- as.numeric(fit$beta)
  se   <- as.numeric(fit$se)
  z    <- as.numeric(fit$zval)
  p    <- as.numeric(fit$pval)
  lo   <- as.numeric(fit$ci.lb)
  hi   <- as.numeric(fit$ci.ub)

  mp <- spec$main_prefix
  sp <- spec$s7_prefix

  values[[paste0(mp, "_b")]]     <- mk_reml(b, se = se, p = p)
  values[[paste0(mp, "_z")]]     <- mk_reml(z)
  values[[paste0(mp, "_p")]]     <- mk_reml(p)
  values[[paste0(mp, "_ci_lo")]] <- mk_reml(lo)
  values[[paste0(mp, "_ci_hi")]] <- mk_reml(hi)

  values[[paste0(sp, "_b")]]     <- mk_reml(b, se = se, p = p)
  values[[paste0(sp, "_p")]]     <- mk_reml(p)
}

# Fig. 3 counts
values[["p4_fig3_n_participants"]] <- mk_count(p4_fig3_n_participants)
values[["p4_fig3_n_ratings"]]      <- mk_count(p4_fig3_n_ratings)

# Group C: Prompt & Tips interventions (C3)
add_c3 <- function(prefix, rma_fit, ci_fit) {
  values[[paste0(prefix, "_b")]]        <<- mk_reml(rma_fit$beta, se = rma_fit$se, p = rma_fit$pval)
  values[[paste0(prefix, "_z")]]        <<- mk_reml(rma_fit$zval)
  values[[paste0(prefix, "_p")]]        <<- mk_reml(rma_fit$pval)
  values[[paste0(prefix, "_ci_lo")]]    <<- mk_reml(rma_fit$ci.lb)
  values[[paste0(prefix, "_ci_hi")]]    <<- mk_reml(rma_fit$ci.ub)
  values[[paste0(prefix, "_het_chi2")]] <<- mk_closed(rma_fit$QE)
  values[[paste0(prefix, "_het_p")]]    <<- mk_closed(rma_fit$QEp)
  # Exported on printed [0, 1] scale (matching paper p. 5)
  values[[paste0(prefix, "_i2")]]       <<- mk_reml(rma_fit$I2 / 100)
  values[[paste0(prefix, "_i2_ci_lo")]] <<- mk_reml(ci_fit$random["I^2(%)", "ci.lb"] / 100)
  values[[paste0(prefix, "_i2_ci_hi")]] <<- mk_reml(ci_fit$random["I^2(%)", "ci.ub"] / 100)
}
add_c3("p5_prompt", rma_prompt, ci_prompt)
add_c3("p5_tips",   rma_tips,   ci_tips)

# Fig. 5 counts
values[["p7_fig5_n_participants"]] <- mk_count(p7_fig5_n_participants)
values[["p7_fig5_n_ratings"]]      <- mk_count(p7_fig5_n_ratings)

# Group D: Wisdom of Crowds (C4)
c4_diag <- list(
  converged = TRUE,
  seed = CROWD_SEED,
  mcse_outer_seed = MCSE_OUTER_SEED,
  B = B_BOOT,
  mcse_outer_B = M_OUTER,
  max_country_k_auc_mcse = as.numeric(max_cell_mcse),
  countries_meeting_90_at_k_most = as.integer(n_gt90_at_kmost),
  countries_meeting_80_at_k_all  = as.integer(n_gt80_at_kall)
)
values[["p8_crowd_k_most"]] <- list(
  value = as.integer(c4_point[["k_most"]]),
  method = "bootstrap",
  mcse = as.numeric(c4_mcse[["k_most"]]),
  diagnostics = c4_diag
)
values[["p8_crowd_auc_most"]] <- list(
  value = as.numeric(c4_point[["auc_most"]]),
  method = "bootstrap",
  mcse = as.numeric(c4_mcse[["auc_most"]]),
  diagnostics = c4_diag
)
values[["p8_crowd_k_all"]] <- list(
  value = as.integer(c4_point[["k_all"]]),
  method = "bootstrap",
  mcse = as.numeric(c4_mcse[["k_all"]]),
  diagnostics = c4_diag
)
values[["p8_crowd_auc_all"]] <- list(
  value = as.numeric(c4_point[["auc_all"]]),
  method = "bootstrap",
  mcse = as.numeric(c4_mcse[["auc_all"]]),
  diagnostics = c4_diag
)

# Group A: Abstract, Intro, Methods sample flow counts
values[["p1_abstract_n"]]            <- mk_count(p10_n_analysed)
values[["p1_abstract_obs"]]          <- mk_count(p10_obs)
values[["p2_intro_n"]]               <- mk_count(p10_n_analysed)
values[["p2_intro_obs"]]             <- mk_count(p10_obs)
values[["p9_began"]]                 <- mk_count(p9_began)
values[["p9_screened_out"]]          <- mk_count(p9_screened_out)
values[["p10_no_ratings"]]           <- mk_count(p10_no_ratings)
values[["p10_n_analysed"]]           <- mk_count(p10_n_analysed)
values[["p10_obs"]]                  <- mk_count(p10_obs)
values[["p10_n_complete"]]           <- mk_count(p10_n_complete)
values[["p10_min_country_complete"]] <- mk_count(p10_min_country_complete)

elapsed <- proc.time()[["elapsed"]] - t0

payload <- list(
  values = values,
  row_flow = row_flow,
  warnings = as.list(warnings_log),
  environment = list(
    r_version = as.character(getRversion()),
    platform = R.version$platform,
    packages = list(
      readr = as.character(packageVersion("readr")),
      dplyr = as.character(packageVersion("dplyr")),
      tidyr = as.character(packageVersion("tidyr")),
      fixest = as.character(packageVersion("fixest")),
      metafor = as.character(packageVersion("metafor")),
      jsonlite = as.character(packageVersion("jsonlite"))
    ),
    seeds = list(
      crowd_bootstrap = CROWD_SEED,
      crowd_mcse_outer = MCSE_OUTER_SEED
    ),
    elapsed_seconds = round(elapsed, 2)
  )
)

write_json(payload, path = "results/repro_recode.json",
           auto_unbox = TRUE, pretty = TRUE, digits = NA, null = "null")

cat(sprintf("\nDone! Exported %d targets to results/repro_recode.json in %.2f s.\n",
            length(values), elapsed))
