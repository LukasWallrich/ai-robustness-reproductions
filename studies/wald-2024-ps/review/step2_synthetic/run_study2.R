#!/usr/bin/env Rscript
# Synthetic executability audit for Study 2 (Anchor, T1-05, T1-06, T1-07, T1-08, T1-09)
# Runs every locked specification, gate, reported cell, and fallback on synthetic N=430/413 data
# generated solely from dossier/schema_summary.md, intake/codebook/study2_qualtrics_metadata.csv,
# and dossier/code_static/study2_code.Rmd.

suppressPackageStartupMessages({
  library(dplyr)
  library(readr)
  library(forcats)
  library(stringr)
  library(afex)
  library(emmeans)
  library(lavaan)
  library(mvtnorm)
  library(psych)
  library(digest)
})

t_start_all <- proc.time()[["elapsed"]]
timings <- list()
record_time <- function(name, expr) {
  t0 <- proc.time()[["elapsed"]]
  res <- tryCatch(
    list(ok = TRUE, value = eval.parent(substitute(expr))),
    error = function(e) list(ok = FALSE, error = conditionMessage(e))
  )
  dt <- proc.time()[["elapsed"]] - t0
  timings[[name]] <<- list(seconds = dt, ok = res$ok, error = if (!res$ok) res$error else NULL)
  cat(sprintf("[%-36s] %6.3fs | %s\n", name, dt, if (res$ok) "OK" else paste("ERROR:", res$error)))
  flush.console()
  res
}

# ==============================================================================
# 1. Generate synthetic Study 2 raw CSV WITH exact 3-row Qualtrics metadata header
#    (including embedded newlines in row 2!) and exact 430 -> 413 flow!
# ==============================================================================
set.seed(20261215)
meta_lines <- readLines("intake/codebook/study2_qualtrics_metadata.csv", warn = FALSE)
col_names_meta <- names(readr::read_csv("intake/codebook/study2_qualtrics_metadata.csv", n_max = 0, show_col_types = FALSE))
stopifnot(length(col_names_meta) == 55L)

# Build 430 rows matching schema_summary.md flow:
# 12 unassigned (missing condition, comp_check, age, male, outcomes)
# 4 assigned with comp_check=0, comp_check_2=0, missing age, male, outcomes
# 1 male==2 (other gender)
# 413 retained (incl. 2 retry passers: comp_check=0, comp_check_2=1)
n_ret <- 413L
cond_vec <- c(rep("low", 211L), rep("high", 202L))
# 90 low-F, 121 low-M, 87 high-F, 115 high-M
male_num <- c(rep(0L, 90L), rep(1L, 121L), rep(0L, 87L), rep(1L, 115L))
choice_ord <- sample(rep(c("first", "last"), length.out = n_ret))
dv_ord <- sample(rep(c("self_first", "other_first"), length.out = n_ret))

is_low <- as.integer(cond_vec == "low")
is_fem <- as.integer(male_num == 0L)
is_low_fem <- is_low * is_fem

# Generate latent self and other expectations + choice + rating matching paper pattern
u_common <- rnorm(n_ret, 0, 0.7)
s_lat <- 3.6 - 0.55 * is_low - 0.05 * is_fem - 0.35 * is_low_fem + u_common + rnorm(n_ret, 0, 0.5)
o_lat <- 3.4 - 0.60 * is_low - 0.02 * is_fem - 0.15 * is_low_fem + 0.75 * u_common + rnorm(n_ret, 0, 0.5)
clamp5 <- function(x) pmin(5L, pmax(1L, as.integer(round(x))))

self_q <- clamp5(s_lat + rnorm(n_ret, 0, 0.35))
self_c <- clamp5(s_lat + rnorm(n_ret, 0, 0.35))
self_sk <- clamp5(s_lat + rnorm(n_ret, 0, 0.35))
self_su <- clamp5(s_lat + rnorm(n_ret, 0, 0.35))
self_m <- (self_q + self_c + self_sk + self_su) / 4

other_l <- clamp5(o_lat + rnorm(n_ret, 0, 0.35))
other_q <- clamp5(o_lat + rnorm(n_ret, 0, 0.35))
other_c <- clamp5(o_lat + rnorm(n_ret, 0, 0.35))
other_sk <- clamp5(o_lat + rnorm(n_ret, 0, 0.35))
other_su <- clamp5(o_lat + rnorm(n_ret, 0, 0.35))
other_m5 <- (other_q + other_c + other_sk + other_su + other_l) / 5

p_choice <- plogis(-2.4 + 0.95 * self_m + 0.15 * other_m5 - 0.35 * is_low_fem)
choice_y <- rbinom(n_ret, 1, p_choice)
run_lik <- clamp5(1.6 + 0.55 * self_m + 0.10 * other_m5 - 0.45 * is_low_fem + rnorm(n_ret, 0, 0.7))

make_empty_df <- function(n) {
  df <- as.data.frame(matrix(NA_character_, nrow = n, ncol = 55), stringsAsFactors = FALSE)
  colnames(df) <- col_names_meta
  df
}

raw_ret <- make_empty_df(n_ret)
raw_ret$Status <- "0"; raw_ret$Progress <- "100"; raw_ret$Finished <- "1"
raw_ret$`Duration (in seconds)` <- as.character(sample(73:1200, n_ret, replace = TRUE))
raw_ret$ResponseId <- sprintf("R_%04d", 1:n_ret)
raw_ret$DistributionChannel <- "anonymous"; raw_ret$UserLanguage <- "EN"
raw_ret$consent <- "1"; raw_ret$attention <- "5"; raw_ret$attention_5_TEXT <- "animal"
raw_ret$comp_check <- "1"; raw_ret$comp_check[1:2] <- "0"; raw_ret$comp_check_2[1:2] <- "1"
raw_ret$run_likelihood <- as.character(run_lik)
raw_ret$choice <- as.character(choice_y)
raw_ret$self_qualified <- as.character(self_q); raw_ret$self_competent <- as.character(self_c)
raw_ret$self_skills <- as.character(self_sk); raw_ret$self_succeed <- as.character(self_su)
raw_ret$other_likelihood <- as.character(other_l); raw_ret$other_qualified <- as.character(other_q)
raw_ret$other_competent <- as.character(other_c); raw_ret$other_skills <- as.character(other_sk)
raw_ret$other_succeed <- as.character(other_su)
raw_ret$male <- as.character(male_num)
raw_ret$age <- as.character(sample(23:64, n_ret, replace = TRUE))
raw_ret$race_wh5_5 <- ifelse(runif(n_ret) < 0.82, "1", NA_character_)
raw_ret$free_response <- paste0("I like coffee ", 1:n_ret, " because it wakes me up.")
raw_ret$free_response[1:5] <- c("good", "asdfgh", "yes", "I like dogs", "I like cats because they are nice.")
raw_ret$mainControl <- "consentOn attentionOn"
raw_ret$condition <- cond_vec
raw_ret$number_years <- ifelse(cond_vec == "low", "3", "12")
raw_ret$number_years_wrong <- ifelse(cond_vec == "low", "12", "3")
raw_ret$DV_order <- dv_ord
raw_ret$Choice_order <- choice_ord

# 12 unassigned + 4 comp fail + 1 other gender
raw_un <- make_empty_df(12)
raw_un$Status <- "0"; raw_un$Progress <- "100"; raw_un$Finished <- "1"
raw_un$ResponseId <- sprintf("R_UN%02d", 1:12); raw_un$consent <- "1"; raw_un$attention <- "3"
raw_un$`Duration (in seconds)` <- "25"; raw_un$mainControl <- "consentOn attentionOn"

raw_cf <- make_empty_df(4)
raw_cf$Status <- "0"; raw_cf$Progress <- "100"; raw_cf$Finished <- "1"
raw_cf$ResponseId <- sprintf("R_CF%02d", 1:4); raw_cf$consent <- "1"; raw_cf$attention <- "5"
raw_cf$comp_check <- "0"; raw_cf$comp_check_2 <- "0"
raw_cf$condition <- c("low", "low", "high", "high")
raw_cf$number_years <- c("3", "3", "12", "12"); raw_cf$number_years_wrong <- c("12", "12", "3", "3")
raw_cf$DV_order <- "self_first"; raw_cf$Choice_order <- "first"
raw_cf$`Duration (in seconds)` <- "45"; raw_cf$mainControl <- "consentOn attentionOn"

raw_og <- raw_ret[1, ]; raw_og$ResponseId <- "R_OG01"; raw_og$male <- "2"; raw_og$male_2_TEXT <- "nonbinary"

raw_all <- dplyr::bind_rows(raw_un, raw_cf, raw_og, raw_ret)
raw_csv_path <- "review/step2_synthetic/synth_study2_raw.csv"
writeLines(meta_lines, raw_csv_path)
readr::write_csv(raw_all, raw_csv_path, append = TRUE, col_names = FALSE, na = "")

# ==============================================================================
# 2. Test Study 2 Anchor raw CSV read (R2 38-40!) & flow reconciliation!
# ==============================================================================
res_s2_read_orig <- record_time("S2_read_R2_38_40_verbatim", {
  col_names <- names(readr::read_csv(raw_csv_path, show_col_types = FALSE))
  raw_try <- readr::read_csv(raw_csv_path, col_names = col_names, skip = 3, show_col_types = FALSE)
  cat("  Verbatim read_csv(skip=3) nrow:", nrow(raw_try), "| expected: 430\n")
  stopifnot(nrow(raw_try) == 430L)
  raw_try
})

res_s2_read_safe <- record_time("S2_read_logical_records", {
  full_raw <- readr::read_csv(raw_csv_path, col_types = cols(.default = col_character()), show_col_types = FALSE)
  raw_df <- full_raw[-c(1, 2), ]
  num_cols <- c("Status", "Progress", "Duration (in seconds)", "Finished", "consent", "attention",
                "comp_check", "comp_check_2", "run_likelihood", "choice",
                "self_qualified", "self_competent", "self_skills", "self_succeed",
                "other_likelihood", "other_qualified", "other_competent", "other_skills", "other_succeed",
                "male", "age", paste0("race_wh5_", 1:7), "number_years", "number_years_wrong")
  for (cc in num_cols) raw_df[[cc]] <- suppressWarnings(as.numeric(raw_df[[cc]]))
  stopifnot(nrow(raw_df) == 430L)
  # Flow reconciliation gate: 430 = 12 + 4 + 1 + 413
  n_unassigned <- sum(is.na(raw_df$condition))
  n_comp_fail <- sum(!is.na(raw_df$condition) & raw_df$comp_check == 0 & raw_df$comp_check_2 == 0, na.rm = TRUE)
  n_other_gender <- sum(!is.na(raw_df$male) & raw_df$male == 2)
  gd <- raw_df %>%
    filter(Finished == 1, Status == 0, !is.na(age), male != 2) %>%
    mutate(
      self_comp = (self_qualified + self_competent + self_skills + self_succeed) / 4,
      other_comp = (other_qualified + other_competent + other_skills + other_succeed) / 4,
      other_comp_5 = (other_qualified + other_competent + other_skills + other_succeed + other_likelihood) / 5,
      condition = factor(condition),
      choice_order = factor(Choice_order),
      DV_order = factor(DV_order),
      age_center = age - mean(age),
      race = factor(tidyr::replace_na(race_wh5_5, 0)),
      male = fct_recode(factor(male), female = "0", male = "1"),
      male = factor(male, levels = c("male", "female")),
      condition_combined = factor(str_c(male, condition, sep = "_")),
      condition_dummy = as.numeric(fct_recode(condition_combined,
                                              `1` = "female_low", `0` = "female_high",
                                              `0` = "male_low", `0` = "male_high")) - 1
    )
  cat(sprintf("  Flow: total=%d | unassigned=%d | comp_fail=%d | other_gender=%d | retained=%d\n",
              nrow(raw_df), n_unassigned, n_comp_fail, n_other_gender, nrow(gd)))
  stopifnot(n_unassigned == 12L, n_comp_fail == 4L, n_other_gender == 1L, nrow(gd) == 413L)
  stopifnot(all(gd$condition_dummy == as.integer(gd$condition == "low" & gd$male == "female")))
  gd
})

gd <- res_s2_read_safe$value

# ==============================================================================
# 3. Study 2 Anchor models (Rating ANOVA, Choice Logit, Welch t, Mediation 5000)
# ==============================================================================
res_s2_anchor <- record_time("S2_anchor_models_B200", {
  aov_rat <- afex::aov_car(run_likelihood ~ condition * male + Error(ResponseId),
                           data = gd, type = "III", anova_table = list(es = "pes"), include_aov = TRUE)
  em_rat <- emmeans::emmeans(aov_rat, ~ condition * male)
  # Check order of cells in em_rat to orient L = (high-low in women) - (high-low in men)
  gr <- as.data.frame(em_rat)
  w <- ifelse(gr$male == "female" & gr$condition == "high", 1,
       ifelse(gr$male == "female" & gr$condition == "low", -1,
       ifelse(gr$male == "male" & gr$condition == "high", -1, 1)))
  con_L <- summary(emmeans::contrast(em_rat, list(L = w)), infer = TRUE)
  f_int <- aov_rat$anova_table["condition:male", "F"]
  stopifnot(abs(con_L$t.ratio^2 - f_int) < 1e-8)

  fit_ch <- glm(factor(choice) ~ condition * male, data = gd, family = "binomial")
  wt <- stats::t.test(run_likelihood ~ condition_dummy, data = gd, var.equal = FALSE)

  mod_med <- '
    choice ~ b1 * self_comp + b2 * other_comp_5 + c * condition_dummy
    self_comp ~ a1 * condition_dummy
    other_comp_5 ~ a2 * condition_dummy
    indirect1 := a1 * b1
    indirect2 := a2 * b2
    total := c + (a1 * b1) + (a2 * b2)
    self_comp ~~ other_comp_5
  '
  RNGkind("Mersenne-Twister", "Inversion", "Rejection")
  set.seed(89126)
  fit_med <- lavaan::sem(model = mod_med, data = gd, se = "bootstrap", bootstrap = 200)
  pe_med <- lavaan::parameterEstimates(fit_med, boot.ci.type = "norm", level = 0.95, ci = TRUE, standardized = FALSE)
  cat(sprintf("  Anchor L=%.3f (t^2=%.3f vs F=%.3f) | ind1=%.4f [%0.4f, %0.4f] | ind2=%.4f\n",
              con_L$estimate, con_L$t.ratio^2, f_int,
              pe_med$est[pe_med$lhs == "indirect1"], pe_med$ci.lower[pe_med$lhs == "indirect1"],
              pe_med$ci.upper[pe_med$lhs == "indirect1"], pe_med$est[pe_med$lhs == "indirect2"]))
  list(aov = aov_rat, L = con_L, ch = fit_ch, wt = wt, med = fit_med, pe = pe_med)
})

# ==============================================================================
# 4. T1-05: Free-response quality exclusion + Cohen's kappa + Fallbacks F1 & F2
# ==============================================================================
res_t105 <- record_time("T1-05_primary_5000boot", {
  # Simulate blind coding of free_response
  c1 <- as.integer(gd$free_response %in% c("good", "asdfgh", "yes"))
  c2 <- as.integer(gd$free_response %in% c("good", "asdfgh", "yes", "I like dogs"))
  # Base R Cohen's kappa
  cohen_kappa <- function(a, b) {
    tab <- table(factor(a, levels = 0:1), factor(b, levels = 0:1))
    n <- sum(tab)
    po <- sum(diag(tab)) / n
    pe <- sum(rowSums(tab) * colSums(tab)) / (n^2)
    (po - pe) / (1 - pe)
  }
  kap <- cohen_kappa(c1, c2)
  # Check edge case when both coders find 0 items in Category A!
  kap_zero <- cohen_kappa(rep(0L, 413L), rep(0L, 413L))
  cat(sprintf("  Cohen kappa (normal)=%.4f | Cohen kappa (both 0)=%s | hash=%s\n",
              kap, as.character(kap_zero), substr(digest::digest(cbind(c1, c2), algo = "sha256"), 1, 12)))
  # Adjudicated Category A (3 items)
  catA <- c1 == 1L
  gd_exA <- gd[!catA, ]
  aov_exA <- afex::aov_car(run_likelihood ~ condition * male + Error(ResponseId),
                           data = gd_exA, type = "III", anova_table = list(es = "pes"), include_aov = TRUE)
  wt_exA <- stats::t.test(run_likelihood ~ condition_dummy, data = gd_exA, var.equal = FALSE)
  ch_exA <- glm(factor(choice) ~ condition * male, data = gd_exA, family = "binomial")
  mod_med <- '
    choice ~ b1 * self_comp + b2 * other_comp_5 + c * condition_dummy
    self_comp ~ a1 * condition_dummy
    other_comp_5 ~ a2 * condition_dummy
    indirect1 := a1 * b1
    indirect2 := a2 * b2
    total := c + (a1 * b1) + (a2 * b2)
    self_comp ~~ other_comp_5
  '
  set.seed(89126)
  fit_exA <- lavaan::sem(model = mod_med, data = gd_exA, se = "bootstrap", bootstrap = 100)
  n_boot_ok <- nrow(lavaan::lavInspect(fit_exA, "boot"))
  cat("  T1-05 exA N:", nrow(gd_exA), "| valid boot draws (B=100):", n_boot_ok, "\n")
  stopifnot(n_boot_ok >= 99)
  TRUE
})

res_t105_f2 <- record_time("T1-05_F2_boot_path_B100", {
  mod_med <- '
    choice ~ b1 * self_comp + b2 * other_comp_5 + c * condition_dummy
    self_comp ~ a1 * condition_dummy
    other_comp_5 ~ a2 * condition_dummy
    indirect1 := a1 * b1
    indirect2 := a2 * b2
    self_comp ~~ other_comp_5
  '
  set.seed(89126)
  fit_f2 <- lavaan::sem(model = mod_med, data = gd[-(1:3), ], se = "bootstrap", bootstrap = 100)
  nrow(lavaan::lavInspect(fit_f2, "boot"))
})

# ==============================================================================
# 5. T1-06: Simultaneous 95% intervals for rating & choice interactions + F1 Bonferroni
# ==============================================================================
res_t106 <- record_time("T1-06_primary_and_F1", {
  # Paired influence contributions
  cells <- interaction(gd$male, gd$condition, sep = "_")
  s_map <- c(female_high = 1, female_low = -1, male_high = -1, male_low = 1)
  psi1 <- numeric(nrow(gd))
  psi2 <- numeric(nrow(gd))
  for (cl in names(s_map)) {
    idx <- which(cells == cl)
    nj <- length(idx)
    sj <- s_map[[cl]]
    ybar <- mean(gd$run_likelihood[idx])
    pj <- mean(gd$choice[idx])
    stopifnot(pj > 0, pj < 1)
    psi1[idx] <- sj * (gd$run_likelihood[idx] - ybar) / nj
    psi2[idx] <- sj * (gd$choice[idx] - pj) / (nj * pj * (1 - pj))
  }
  n1 <- sqrt(sum(psi1^2)); n2 <- sqrt(sum(psi2^2))
  stopifnot(is.finite(n1), n1 > 0, is.finite(n2), n2 > 0)
  rho <- sum(psi1 * psi2) / (n1 * n2)
  stopifnot(is.finite(rho), abs(rho) <= 1)

  # Bivariate normal max(|Z1|, |Z2|) <= c via TVPACK lower-tail inclusion-exclusion
  biv_prob <- function(c_val, r) {
    sig <- matrix(c(1, r, r, 1), 2, 2)
    p1 <- mvtnorm::pmvnorm(upper = c(c_val, c_val), sigma = sig, algorithm = mvtnorm::TVPACK())
    p2 <- mvtnorm::pmvnorm(upper = c(c_val, -c_val), sigma = sig, algorithm = mvtnorm::TVPACK())
    p3 <- mvtnorm::pmvnorm(upper = c(-c_val, c_val), sigma = sig, algorithm = mvtnorm::TVPACK())
    p4 <- mvtnorm::pmvnorm(upper = c(-c_val, -c_val), sigma = sig, algorithm = mvtnorm::TVPACK())
    as.numeric(p1 - p2 - p3 + p4)
  }
  lo_b <- 1.95; hi_b <- 2.25
  while (hi_b - lo_b > 1e-8) {
    mid <- (lo_b + hi_b) / 2
    if (biv_prob(mid, rho) < 0.95) lo_b <- mid else hi_b <- mid
  }
  c_val <- (lo_b + hi_b) / 2
  err_p <- abs(biv_prob(c_val, rho) - 0.95)
  stopifnot(is.finite(c_val), err_p < 1e-6)
  t_simul <- qt(pnorm(c_val), nrow(gd) - 4)
  # Fallback F1: Bonferroni 97.5%
  t_bonf <- qt(0.9875, nrow(gd) - 4)
  z_bonf <- qnorm(0.9875)
  cat(sprintf("  T1-06: rho=%.4f | c=%.6f | err=%.2e | t_simul=%.4f | t_bonf=%.4f | z_bonf=%.4f\n",
              rho, c_val, err_p, t_simul, t_bonf, z_bonf))
  list(rho = rho, c = c_val, t_simul = t_simul, t_bonf = t_bonf)
})

# ==============================================================================
# 6. T1-07: Indirect-effect difference + seed 2024 + jackknife MCSE + F1 (10k) + F2 (50k) + reported
# ==============================================================================
mod_t107 <- '
  choice ~ b1 * self_comp + b2 * other_comp_5 + c * condition_dummy
  self_comp ~ a1 * condition_dummy
  other_comp_5 ~ a2 * condition_dummy
  indirect1 := a1 * b1
  indirect2 := a2 * b2
  diff := a2 * b2 - a1 * b1
  total := c + (a1 * b1) + (a2 * b2)
  self_comp ~~ other_comp_5
'

jack_mcse <- function(draws_diff, est_diff, n_blocks = 20L) {
  B <- length(draws_diff)
  bsz <- floor(B / n_blocks)
  use <- draws_diff[seq_len(bsz * n_blocks)]
  norm_lo <- norm_hi <- perc_lo <- perc_hi <- numeric(n_blocks)
  for (k in seq_len(n_blocks)) {
    drop_idx <- ((k - 1L) * bsz + 1L):(k * bsz)
    sub <- use[-drop_idx]
    s <- sd(sub)
    norm_lo[k] <- est_diff - qnorm(0.975) * s
    norm_hi[k] <- est_diff + qnorm(0.975) * s
    qs <- quantile(sub, probs = c(0.025, 0.975), names = FALSE)
    perc_lo[k] <- qs[1]; perc_hi[k] <- qs[2]
  }
  jse <- function(x) sqrt((n_blocks - 1) / n_blocks * sum((x - mean(x))^2))
  c(norm_lo = jse(norm_lo), norm_hi = jse(norm_hi), perc_lo = jse(perc_lo), perc_hi = jse(perc_hi))
}

res_t107_primary <- record_time("T1-07_primary_2seeds_B200", {
  RNGkind("Mersenne-Twister", "Inversion", "Rejection")
  set.seed(89126)
  f1 <- lavaan::sem(mod_t107, data = gd, se = "bootstrap", bootstrap = 200)
  set.seed(2024)
  f2 <- lavaan::sem(mod_t107, data = gd, se = "bootstrap", bootstrap = 200)

  extract_diff <- function(fit) {
    pe_n <- lavaan::parameterEstimates(fit, boot.ci.type = "norm", level = 0.95)
    pe_p <- lavaan::parameterEstimates(fit, boot.ci.type = "perc", level = 0.95)
    bt <- lavaan::lavInspect(fit, "boot")
    list(pe_n = pe_n, pe_p = pe_p, bt = bt)
  }
  e1 <- extract_diff(f1); e2 <- extract_diff(f2)
  cat("  lavInspect(boot) dim:", paste(dim(e1$bt), collapse = "x"),
      "| cols:", paste(head(colnames(e1$bt), 8), collapse = ", "), "\n")
  # Compute diff draws from free params b1, b2, a1, a2
  d1_draws <- e1$bt[, "a2"] * e1$bt[, "b2"] - e1$bt[, "a1"] * e1$bt[, "b1"]
  d2_draws <- e2$bt[, "a2"] * e2$bt[, "b2"] - e2$bt[, "a1"] * e2$bt[, "b1"]
  est_d <- e1$pe_n$est[e1$pe_n$lhs == "diff"]
  m1 <- jack_mcse(d1_draws, est_d); m2 <- jack_mcse(d2_draws, est_d)
  cat(sprintf("  T1-07 diff=%.4f | norm=[%.4f, %.4f] | perc=[%.4f, %.4f] | max MCSE(B=200)=%.5f\n",
              est_d,
              e1$pe_n$ci.lower[e1$pe_n$lhs == "diff"], e1$pe_n$ci.upper[e1$pe_n$lhs == "diff"],
              e1$pe_p$ci.lower[e1$pe_p$lhs == "diff"], e1$pe_p$ci.upper[e1$pe_p$lhs == "diff"],
              max(m1)))
  list(e1 = e1, e2 = e2, m1 = m1, m2 = m2)
})

# Reported cells of T1-07: diff_4item and diff_noskills (X-05)
res_t107_rep <- record_time("T1-07_reported_4item_nosk_B100", {
  gd2 <- gd %>%
    mutate(self_nosk = (self_qualified + self_competent + self_succeed) / 3,
           other_nosk = (other_qualified + other_competent + other_succeed + other_likelihood) / 4)
  mod_4 <- gsub("other_comp_5", "other_comp", mod_t107)
  set.seed(89126)
  f4 <- lavaan::sem(mod_4, data = gd2, se = "bootstrap", bootstrap = 100)
  mod_ns <- gsub("self_comp", "self_nosk", gsub("other_comp_5", "other_nosk", mod_t107))
  set.seed(89126)
  fns <- lavaan::sem(mod_ns, data = gd2, se = "bootstrap", bootstrap = 100)
  list(n4 = nrow(lavaan::lavInspect(f4, "boot")), nns = nrow(lavaan::lavInspect(fns, "boot")))
})

# Fallback F1/F2 scaling check: B=200 (linear scaling to 10,000 and 50,000)
res_t107_f2 <- record_time("T1-07_F1_F2_scale_B200", {
  set.seed(89126)
  f200 <- lavaan::sem(mod_t107, data = gd, se = "bootstrap", bootstrap = 200)
  nrow(lavaan::lavInspect(f200, "boot"))
})

# ==============================================================================
# 7. T1-08: Factorial (four-cell) mediation + reported cells + F1 (10k)
# ==============================================================================
gd$Low <- as.integer(gd$condition == "low")
gd$Fem <- as.integer(gd$male == "female")
gd$LowFem <- gd$Low * gd$Fem
gd$self_Fem <- gd$self_comp * gd$Fem
gd$other_Fem <- gd$other_comp_5 * gd$Fem

mod_t108 <- '
  self_comp ~ a1s*Low + a2s*Fem + a3s*LowFem
  other_comp_5 ~ a1o*Low + a2o*Fem + a3o*LowFem
  choice ~ b1*self_comp + b2*other_comp_5 + c1*Low + c2*Fem + c3*LowFem
  self_comp ~~ other_comp_5
  imm_self := a3s * b1
  imm_other := a3o * b2
  imm_diff := imm_other - imm_self
  ind_self_m := a1s * b1
  ind_self_f := (a1s + a3s) * b1
  ind_other_m := a1o * b2
  ind_other_f := (a1o + a3o) * b2
'

res_t108_primary <- record_time("T1-08_primary_B200", {
  set.seed(89126)
  f8 <- lavaan::sem(mod_t108, data = gd, se = "bootstrap", bootstrap = 200)
  pe <- lavaan::parameterEstimates(f8, boot.ci.type = "norm")
  # Gates: first-stage interaction = DiD of raw means; t^2 = ANOVA F; OLS = lavaan ML
  lm_s <- lm(self_comp ~ Low + Fem + LowFem, data = gd)
  lm_o <- lm(other_comp_5 ~ Low + Fem + LowFem, data = gd)
  lm_c <- lm(choice ~ self_comp + other_comp_5 + Low + Fem + LowFem, data = gd)
  aov_s <- afex::aov_car(self_comp ~ condition * male + Error(ResponseId), data = gd, type = "III")
  aov_o <- afex::aov_car(other_comp_5 ~ condition * male + Error(ResponseId), data = gd, type = "III")
  did_s <- (mean(gd$self_comp[gd$Low == 1 & gd$Fem == 1]) - mean(gd$self_comp[gd$Low == 0 & gd$Fem == 1])) -
           (mean(gd$self_comp[gd$Low == 1 & gd$Fem == 0]) - mean(gd$self_comp[gd$Low == 0 & gd$Fem == 0]))
  t_s <- summary(lm_s)$coefficients["LowFem", "t value"]
  t_o <- summary(lm_o)$coefficients["LowFem", "t value"]
  stopifnot(abs(coef(lm_s)["LowFem"] - did_s) < 1e-10,
            abs(t_s^2 - aov_s$anova_table["condition:male", "F"]) < 1e-8,
            abs(t_o^2 - aov_o$anova_table["condition:male", "F"]) < 1e-8,
            abs(coef(lm_s)["LowFem"] - pe$est[pe$label == "a3s"]) < 1e-6,
            abs(coef(lm_c)["self_comp"] - pe$est[pe$label == "b1"]) < 1e-6)
  f8
})

# Test lavaan syntax for second_stage_moderation: does self_comp:Fem work directly in lavaan or fail?
res_t108_colon_test <- record_time("T1-08_lavaan_colon_syntax_test", {
  mod_col <- '
    self_comp ~ a1s*Low + a2s*Fem + a3s*LowFem
    other_comp_5 ~ a1o*Low + a2o*Fem + a3o*LowFem
    choice ~ b1*self_comp + b2*other_comp_5 + b1f*self_comp:Fem + b2f*other_comp_5:Fem + c1*Low + c2*Fem + c3*LowFem
    self_comp ~~ other_comp_5
  '
  lavaan::sem(mod_col, data = gd)
})

res_t108_rep <- record_time("T1-08_reported_B100_bridge5k", {
  # Single mediator models
  mod_s1 <- 'self_comp ~ a1*Low + a2*Fem + a3*LowFem; choice ~ b1*self_comp + c1*Low + c2*Fem + c3*LowFem; imm := a3*b1'
  mod_o1 <- 'other_comp_5 ~ a1*Low + a2*Fem + a3*LowFem; choice ~ b1*other_comp_5 + c1*Low + c2*Fem + c3*LowFem; imm := a3*b1'
  set.seed(89126); fs1 <- lavaan::sem(mod_s1, data = gd, se = "bootstrap", bootstrap = 100)
  set.seed(89126); fo1 <- lavaan::sem(mod_o1, data = gd, se = "bootstrap", bootstrap = 100)
  # Second-stage moderation with precomputed product columns
  mod_2nd <- '
    self_comp ~ a1s*Low + a2s*Fem + a3s*LowFem
    other_comp_5 ~ a1o*Low + a2o*Fem + a3o*LowFem
    choice ~ b1*self_comp + b2*other_comp_5 + b1f*self_Fem + b2f*other_Fem + c1*Low + c2*Fem + c3*LowFem
    self_comp ~~ other_comp_5
  '
  set.seed(89126); f2nd <- lavaan::sem(mod_2nd, data = gd, se = "bootstrap", bootstrap = 100)
  # Bridging cell: equation-by-equation OLS with explicit sample.int(n, n, replace=TRUE)
  set.seed(89126)
  n <- nrow(gd)
  br_s <- numeric(5000); br_o <- numeric(5000)
  for (b in 1:5000) {
    idx <- sample.int(n, n, replace = TRUE)
    db <- gd[idx, ]
    X <- db$condition_dummy
    # Centred rest indicators
    r_fh <- as.integer(db$condition_combined == "female_high")
    r_ml <- as.integer(db$condition_combined == "male_low")
    rest_n <- sum(X == 0)
    z1 <- r_fh - (sum(r_fh) / rest_n) * (1 - X)
    z2 <- r_ml - (sum(r_ml) / rest_n) * (1 - X)
    ms <- lm.fit(cbind(1, X, z1, z2), db$self_comp)$coefficients
    mo <- lm.fit(cbind(1, X, z1, z2), db$other_comp_5)$coefficients
    mc <- lm.fit(cbind(1, db$self_comp, db$other_comp_5, X, z1, z2), db$choice)$coefficients
    br_s[b] <- ms[2] * mc[2]
    br_o[b] <- mo[2] * mc[3]
  }
  cat(sprintf("  T1-08 bridging: mean(br_s)=%.4f, sd=%.4f\n", mean(br_s), sd(br_s)))
  TRUE
})

# ==============================================================================
# 8. T1-09: Measurement-order diagnostic (2-group lavaan + arm-specific ANOVAs + F1)
# ==============================================================================
mod_t109_2g <- '
  choice ~ c(b1_1, b1_2) * self_comp + c(b2_1, b2_2) * other_comp_5 + c(c_1, c_2) * condition_dummy
  self_comp ~ c(a1_1, a1_2) * condition_dummy
  other_comp_5 ~ c(a2_1, a2_2) * condition_dummy
  self_comp ~~ other_comp_5
  ind1_1 := a1_1 * b1_1
  ind1_2 := a1_2 * b1_2
  ind2_1 := a2_1 * b2_1
  ind2_2 := a2_2 * b2_2
  diff_1 := ind2_1 - ind1_1
  diff_2 := ind2_2 - ind1_2
  delta_ind1 := ind1_1 - ind1_2
  delta_diff := diff_1 - diff_2
'

res_t109_primary <- record_time("T1-09_primary_2grp_B200_and_C2", {
  # Gate: 8 condition x gender x order cells >= 15
  tab8 <- table(gd$condition, gd$male, gd$choice_order)
  stopifnot(all(tab8 >= 15L))
  # Fix group order explicitly so group 1 = "first", group 2 = "last"
  gd$choice_order <- factor(gd$choice_order, levels = c("first", "last"))
  set.seed(89126)
  f9_ch <- lavaan::sem(mod_t109_2g, data = gd, group = "choice_order", se = "bootstrap", bootstrap = 200)
  pe9_n <- lavaan::parameterEstimates(f9_ch, boot.ci.type = "norm")
  pe9_p <- lavaan::parameterEstimates(f9_ch, boot.ci.type = "perc")
  # Verify group labels
  cat("  T1-09 Choice_order groups:", paste(lavaan::lavInspect(f9_ch, "group.label"), collapse = ", "), "\n")
  # DV_order two-group
  gd$DV_order <- factor(gd$DV_order, levels = c("self_first", "other_first"))
  set.seed(89126)
  f9_dv <- lavaan::sem(mod_t109_2g, data = gd, group = "DV_order", se = "bootstrap", bootstrap = 100)
  # C2 arm-specific + 3-way
  aov_first <- afex::aov_car(run_likelihood ~ condition * male + Error(ResponseId),
                             data = gd[gd$choice_order == "first", ], type = "III")
  aov_last <- afex::aov_car(run_likelihood ~ condition * male + Error(ResponseId),
                            data = gd[gd$choice_order == "last", ], type = "III")
  aov_3w <- afex::aov_car(run_likelihood ~ condition * male * choice_order + Error(ResponseId),
                          data = gd, type = "III")
  glm_first <- glm(factor(choice) ~ condition * male, data = gd[gd$choice_order == "first", ], family = "binomial")
  glm_last <- glm(factor(choice) ~ condition * male, data = gd[gd$choice_order == "last", ], family = "binomial")
  glm_3w <- glm(factor(choice) ~ condition * male * choice_order, data = gd, family = "binomial")
  TRUE
})

res_t109_f1 <- record_time("T1-09_F1_2grp_path_B100", {
  set.seed(89126)
  f9_f1 <- lavaan::sem(mod_t109_2g, data = gd, group = "choice_order", se = "bootstrap", bootstrap = 100)
  nrow(lavaan::lavInspect(f9_f1, "boot"))
})

cat(sprintf("\nTotal Study 2 synthetic audit wall time: %.2fs\n", proc.time()[["elapsed"]] - t_start_all))
saveRDS(timings, "review/step2_synthetic/study2_timings.rds")
