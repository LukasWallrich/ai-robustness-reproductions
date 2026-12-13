#!/usr/bin/env Rscript
# Executability audit for xiang-2025-ps Tier 1 plan (Step 2C).
# Runs every specification, gate, cross-check, and fallback once on synthetic data,
# records wall times, and gathers host scaling benchmarks for full-grid projection.

suppressPackageStartupMessages({
  library(tidyverse)
  library(nortest)
  library(BayesFactor)
  library(brms)
  library(rstan)
  library(posterior)
  library(clubSandwich)
  library(jsonlite)
})

options(mc.cores = 1L) # default single-core unless parallel specified (plan leaves brms cores at default)

syn_dir <- "review/step2_synthetic"
timings <- list()
log_time <- function(label, expr) {
  t0 <- proc.time()[["elapsed"]]
  res <- force(expr)
  dt <- proc.time()[["elapsed"]] - t0
  timings[[label]] <<- dt
  cat(sprintf("[TIME] %-42s : %7.3f s\n", label, dt))
  res
}

iid_s  <- read.csv(file.path(syn_dir, "IID_dat_small.csv"), stringsAsFactors = FALSE)
exp3_s <- read.csv(file.path(syn_dir, "RH_replication_dat_small.csv"), stringsAsFactors = FALSE)
rh_s   <- read.csv(file.path(syn_dir, "RH2023_study2A_small.csv"), stringsAsFactors = FALSE, colClasses = c(sequence = "character"))

iid_f  <- read.csv(file.path(syn_dir, "IID_dat_full.csv"), stringsAsFactors = FALSE)
exp3_f <- read.csv(file.path(syn_dir, "RH_replication_dat_full.csv"), stringsAsFactors = FALSE)
rh_f   <- read.csv(file.path(syn_dir, "RH2023_study2A_full.csv"), stringsAsFactors = FALSE, colClasses = c(sequence = "character"))

cat("=== 0. Integrity Gates (Common Specification) ===\n")
check_integrity <- function(iid, exp3, expected_n) {
  for (ex in c("Exp1a", "Exp1b", "Exp2a", "Exp2b")) {
    d <- iid %>% filter(experiment == ex)
    stopifnot(length(unique(d$subject)) == expected_n)
    stopifnot(all(table(d$subject) == 18L))
    if (ex %in% c("Exp1b", "Exp2b")) stopifnot(all(d$repetition %in% c(0L, 100L)))
  }
  stopifnot(length(unique(exp3$subject)) == expected_n)
  stopifnot(all(table(exp3$subject) == 18L))
  # Check streak vs sequence & Exp2 majority colour constancy
  clean_bits <- function(s) as.integer(strsplit(gsub("\\[|\\]|,|\\s", "", s), "")[[1]])
  for (df in list(iid, exp3)) {
    calc <- vapply(df$sequence, function(s) {
      b <- clean_bits(s)
      k <- 1L; for (j in 2:length(b)) if (b[j] == b[j - 1L]) k <- k + 1L else k <- 1L
      k
    }, integer(1))
    stopifnot(all(calc == df$streak))
  }
  for (ex in c("Exp2a", "Exp2b")) {
    d <- iid %>% filter(experiment == ex) %>%
      mutate(last_bit = as.integer(substr(gsub("\\[|\\]|,|\\s", "", sequence), 8, 8)),
             maj_color = ifelse(ground_truth == 60L, last_bit, 1L - last_bit))
    n_maj <- d %>% group_by(subject) %>% summarise(u = n_distinct(maj_color), .groups = "drop")
    stopifnot(all(n_maj$u == 1L))
  }
  TRUE
}
log_time("integrity_gates_small", check_integrity(iid_s, exp3_s, 30L))
log_time("integrity_gates_full",  check_integrity(iid_f, exp3_f, 150L))

# ==============================================================================
cat("\n=== 1. T1-01: Sampling Family & Thresholding ===\n")

# Gate 1: Backend exact verbatim decision_rule check (1e5 draws, set.seed(1))
log_time("T1-01_gate1_decision_rule_1e5", {
  decision_rule <- function(x, k) {
    count_continue <- 0
    count_discontinue <- 0
    while (TRUE) {
      if (rbinom(n = 1, size = 1, prob = x) == 1) {
        count_continue <- count_continue + 1
      } else {
        count_discontinue <- count_discontinue + 1
      }
      if (abs(count_continue - count_discontinue) >= k) break
    }
    return(as.double(count_continue > count_discontinue) * 100)
  }
  pi_k <- function(x, k) {
    if (is.infinite(k)) return(ifelse(x > 0.5, 1, ifelse(x < 0.5, 0, 0.5)))
    ifelse(x == 0, 0, ifelse(x == 1, 1, (x^k) / (x^k + (1 - x)^k)))
  }
  set.seed(1)
  max_err <- 0
  for (k_val in c(1, 2, 5)) {
    for (x_val in c(0.3, 0.5, 0.6)) {
      sim <- mean(replicate(1e5, decision_rule(x_val, k_val))) / 100
      exact <- pi_k(x_val, k_val)
      err <- abs(sim - exact)
      max_err <- max(max_err, err)
      cat(sprintf("  Gate1 k=%d x=%.1f: sim=%.5f exact=%.5f diff=%.5f (%s)\n",
                  k_val, x_val, sim, exact, err, ifelse(err <= 0.005, "PASS", "FAIL")))
    }
  }
  cat(sprintf("  Gate1 max_err = %.5f\n", max_err))
})

# T1-01 small synthetic run (M = 50 replicates for small synthetic + Gate 2, 3, 4, Tie-lottery, F1)
run_t1_01 <- function(iid, M_primary = 50L, M_tie = 50L, M_f1 = 100L) {
  pi_k <- function(x, k) {
    if (is.infinite(k)) return(ifelse(x > 0.5, 1, ifelse(x < 0.5, 0, 0.5)))
    ifelse(x == 0, 0, ifelse(x == 1, 1, (x^k) / (x^k + (1 - x)^k)))
  }
  obs50 <- iid %>% filter(response == "point", ground_truth == 50) %>%
    group_by(subject, ground_truth) %>% summarise(repetition = mean(repetition), .groups = "drop")
  obs60 <- iid %>% filter(response == "point", ground_truth == 60) %>%
    group_by(subject, ground_truth) %>% summarise(repetition = mean(repetition), .groups = "drop")
  obs40 <- iid %>% filter(response == "point", ground_truth == 40) %>%
    group_by(subject, ground_truth) %>% summarise(repetition = mean(repetition), .groups = "drop")

  prob_df <- iid %>% filter(response == "probability")
  n_prob <- nrow(prob_df)
  x_vec <- prob_df$repetition / 100
  gt_vec <- prob_df$ground_truth
  subj_gt <- interaction(prob_df$subject, prob_df$ground_truth, drop = TRUE)
  # Precompute group indices for fast aggregation identical to group_by(subject, ground_truth)
  grp_50 <- prob_df$ground_truth == 50
  grp_60 <- prob_df$ground_truth == 60
  grp_40 <- prob_df$ground_truth == 40
  s50 <- factor(prob_df$subject[grp_50])
  s60 <- factor(prob_df$subject[grp_60])
  s40 <- factor(prob_df$subject[grp_40])

  ks <- c(1, 2, 5, 10, 20, Inf)
  res <- list()
  for (j in seq_along(ks)) {
    k_val <- ks[j]
    p_vec <- pi_k(x_vec, k_val)
    # Integrated expectation
    ie50 <- tapply(100 * p_vec[grp_50], s50, mean)
    ie60 <- tapply(100 * p_vec[grp_60], s60, mean)
    ie40 <- tapply(100 * p_vec[grp_40], s40, mean)
    bf_ie50 <- extractBF(ttestBF(obs50$repetition, as.numeric(ie50)))$bf
    bf_ie60 <- extractBF(ttestBF(obs60$repetition, as.numeric(ie60)))$bf
    bf_ie40 <- extractBF(ttestBF(obs40$repetition, as.numeric(ie40)))$bf

    bf50 <- numeric(M_primary); bf60 <- numeric(M_primary); bf40 <- numeric(M_primary)
    m50 <- numeric(M_primary); m60 <- numeric(M_primary); m40 <- numeric(M_primary)
    for (m in seq_len(M_primary)) {
      set.seed(100000L * j + m)
      sim_y <- rbinom(n_prob, 1L, p_vec) * 100
      v50 <- as.numeric(tapply(sim_y[grp_50], s50, mean))
      v60 <- as.numeric(tapply(sim_y[grp_60], s60, mean))
      v40 <- as.numeric(tapply(sim_y[grp_40], s40, mean))
      m50[m] <- mean(v50); m60[m] <- mean(v60); m40[m] <- mean(v40)
      bf50[m] <- extractBF(ttestBF(obs50$repetition, v50))$bf
      bf60[m] <- extractBF(ttestBF(obs60$repetition, v60))$bf
      bf40[m] <- extractBF(ttestBF(obs40$repetition, v40))$bf
    }
    # Gate 2: Simulation cross-check (3 MCSE)
    g2_50 <- abs(mean(m50) - mean(ie50)) <= 3 * sd(m50) / sqrt(M_primary) + 1e-12
    g2_60 <- abs(mean(m60) - mean(ie60)) <= 3 * sd(m60) / sqrt(M_primary) + 1e-12
    g2_40 <- abs(mean(m40) - mean(ie40)) <= 3 * sd(m40) / sqrt(M_primary) + 1e-12
    # Gate 3: 2,000 paired bootstrap resamples
    set.seed(3)
    idx_mat <- matrix(sample.int(M_primary, M_primary * 2000L, replace = TRUE), nrow = M_primary)
    b1 <- apply(idx_mat, 2, function(ii) median(bf50[ii]))
    b2 <- apply(idx_mat, 2, function(ii) max(median(bf60[ii]), median(bf40[ii])))
    ci1 <- quantile(b1, c(0.025, 0.975))
    ci2 <- quantile(b2, c(0.025, 0.975))
    # Gate 4: finite positive
    g4 <- all(is.finite(c(bf50, bf60, bf40)) & c(bf50, bf60, bf40) > 0)
    res[[j]] <- list(k = k_val, g2 = c(g2_50, g2_60, g2_40), g4 = g4,
                     med1 = median(bf50), ci1 = ci1,
                     med2 = max(median(bf60), median(bf40)), ci2 = ci2,
                     bf_ie = c(bf_ie50, bf_ie60, bf_ie40))
  }
  # Tie-lottery diagnostic
  tie_bf50 <- numeric(M_tie); tie_bf60 <- numeric(M_tie); tie_bf40 <- numeric(M_tie)
  is_tie <- prob_df$repetition == prob_df$ground_truth
  base_thr <- ifelse(prob_df$repetition < prob_df$ground_truth, 0,
                     ifelse(prob_df$repetition > prob_df$ground_truth, 100, NA_real_))
  tie_idx <- which(is_tie)
  for (m in seq_len(M_tie)) {
    set.seed(700000L + m)
    y <- base_thr
    if (length(tie_idx) > 0L) {
      y[tie_idx] <- rbinom(length(tie_idx), 1L, prob_df$ground_truth[tie_idx] / 100) * 100
    }
    tie_bf50[m] <- extractBF(ttestBF(obs50$repetition, as.numeric(tapply(y[grp_50], s50, mean))))$bf
    tie_bf60[m] <- extractBF(ttestBF(obs60$repetition, as.numeric(tapply(y[grp_60], s60, mean))))$bf
    tie_bf40[m] <- extractBF(ttestBF(obs40$repetition, as.numeric(tapply(y[grp_40], s40, mean))))$bf
  }
  # Fallback F1 test: simulate triggering F1 for j = 1 on M_f1 replicates
  f1_bf50 <- numeric(M_f1)
  p1 <- pi_k(x_vec, ks[1])
  for (m in seq_len(M_f1)) {
    set.seed(100000L * 1L + m)
    sim_y <- rbinom(n_prob, 1L, p1) * 100
    f1_bf50[m] <- extractBF(ttestBF(obs50$repetition, as.numeric(tapply(sim_y[grp_50], s50, mean))))$bf
  }
  list(grid = res, tie_share = mean(is_tie), f1_med = median(f1_bf50))
}

t101_s <- log_time("T1-01_small_M50_tie50_F1_100", run_t1_01(iid_s, M_primary = 50L, M_tie = 50L, M_f1 = 100L))
cat("  T1-01 small Gate2 passes:", sum(unlist(lapply(t101_s$grid, `[[`, "g2"))), "/ 18; Gate4 all pass:",
    all(vapply(t101_s$grid, `[[`, logical(1), "g4")), "\n")
# Full-N per-replicate timing benchmark (100 replicates for 1 mapping = 300 ttestBF calls at N=150)
log_time("T1-01_fullN_bench_100rep_1k_3conds", {
  obs50 <- (iid_f %>% filter(response == "point", ground_truth == 50) %>% group_by(subject) %>% summarise(r = mean(repetition)))$r
  obs60 <- (iid_f %>% filter(response == "point", ground_truth == 60) %>% group_by(subject) %>% summarise(r = mean(repetition)))$r
  obs40 <- (iid_f %>% filter(response == "point", ground_truth == 40) %>% group_by(subject) %>% summarise(r = mean(repetition)))$r
  prob_df <- iid_f %>% filter(response == "probability")
  p_vec <- prob_df$repetition / 100
  g50 <- prob_df$ground_truth == 50; g60 <- prob_df$ground_truth == 60; g40 <- prob_df$ground_truth == 40
  s50 <- factor(prob_df$subject[g50]); s60 <- factor(prob_df$subject[g60]); s40 <- factor(prob_df$subject[g40])
  for (m in 1:100) {
    set.seed(100000L + m)
    sim_y <- rbinom(nrow(prob_df), 1L, p_vec) * 100
    extractBF(ttestBF(obs50, as.numeric(tapply(sim_y[g50], s50, mean))))$bf
    extractBF(ttestBF(obs60, as.numeric(tapply(sim_y[g60], s60, mean))))$bf
    extractBF(ttestBF(obs40, as.numeric(tapply(sim_y[g40], s40, mean))))$bf
  }
})

# ==============================================================================
cat("\n=== 2. T1-02: Replication Bayes Factor ===\n")
run_t1_02 <- function(iid, rh, label_prefix) {
  rh_subj <- rh %>% filter(generator == "bingo") %>%
    group_by(participant_id) %>% summarise(d = mean(prediction_recode) - 50, .groups = "drop")
  n_o <- nrow(rh_subj)
  t_o <- mean(rh_subj$d) / (sd(rh_subj$d) / sqrt(n_o))
  stopifnot(t_o < 0) # Gate 1

  eval_rep_bf <- function(d_vec, step_val) {
    n_r <- length(d_vec)
    t_r <- mean(d_vec) / (sd(d_vec) / sqrt(n_r))
    grid <- seq(-3, 3, by = step_val)
    post_unnorm <- dt(t_o, df = n_o - 1, ncp = grid * sqrt(n_o))
    # Gate 3: endpoint density < 1e-8 of max
    end_ratio <- max(post_unnorm[1], post_unnorm[length(post_unnorm)]) / max(post_unnorm)
    post_norm <- post_unnorm / (sum(post_unnorm) * step_val)
    lik_r <- dt(t_r, df = n_r - 1, ncp = grid * sqrt(n_r))
    bf_grid <- (sum(lik_r * post_norm) * step_val) / dt(t_r, df = n_r - 1)
    # stats::integrate cross-check
    norm_int <- integrate(function(del) dt(t_o, df = n_o - 1, ncp = del * sqrt(n_o)),
                          lower = -3, upper = 3, rel.tol = 1e-10)$value
    num_int <- integrate(function(del) dt(t_r, df = n_r - 1, ncp = del * sqrt(n_r)) *
                           dt(t_o, df = n_o - 1, ncp = del * sqrt(n_o)) / norm_int,
                         lower = -3, upper = 3, rel.tol = 1e-10)$value
    bf_int <- num_int / dt(t_r, df = n_r - 1)
    rel_diff <- abs(bf_grid - bf_int) / bf_int
    # Anchor & one-sided default-scale diagnostic
    bf_anch <- extractBF(ttestBF(d_vec, mu = 0, rscale = "medium"))$bf
    bf_1s <- extractBF(ttestBF(d_vec, mu = 0, rscale = "medium", nullInterval = c(-Inf, 0))[1])$bf
    list(bf_grid = bf_grid, bf_int = bf_int, rel_diff = rel_diff,
         end_ratio = end_ratio, bf_anch = bf_anch, bf_1s = bf_1s)
  }

  d1a <- (iid %>% filter(experiment == "Exp1a") %>% group_by(subject) %>% summarise(d = mean(repetition) - 50))$d
  d2a40 <- (iid %>% filter(experiment == "Exp2a", ground_truth == 40) %>% group_by(subject) %>% summarise(d = mean(repetition) - 40))$d
  d2a60 <- (iid %>% filter(experiment == "Exp2a", ground_truth == 60) %>% group_by(subject) %>% summarise(d = mean(repetition) - 60))$d

  r1a_prim <- eval_rep_bf(d1a, 1e-4)
  r2a40_prim <- eval_rep_bf(d2a40, 1e-4)
  r2a60_prim <- eval_rep_bf(d2a60, 1e-4)
  # Fallback F1: step = 1e-5
  r1a_f1 <- eval_rep_bf(d1a, 1e-5)
  cat(sprintf("  %s: t_o=%.3f | Exp1a rel_diff=%.2e end_ratio=%.2e | Exp2a40 rel_diff=%.2e | F1 rel_diff=%.2e\n",
              label_prefix, t_o, r1a_prim$rel_diff, r1a_prim$end_ratio, r2a40_prim$rel_diff, r1a_f1$rel_diff))
  list(r1a_prim, r2a40_prim, r2a60_prim, r1a_f1)
}
log_time("T1-02_small_primary_and_F1", run_t1_02(iid_s, rh_s, "small"))
log_time("T1-02_full_primary_and_F1",  run_t1_02(iid_f, rh_f, "full"))

# ==============================================================================
cat("\n=== 3. T1-03: Experiment 2 Common Component G ===\n")
run_t1_03 <- function(iid, label_prefix) {
  out <- list()
  for (ex in c("Exp2a", "Exp2b")) {
    d <- iid %>% filter(experiment == ex)
    a_df <- d %>% filter(ground_truth == 60) %>% group_by(subject) %>% summarise(m60 = mean(repetition), a = mean(repetition) - 60, .groups = "drop")
    b_df <- d %>% filter(ground_truth == 40) %>% group_by(subject) %>% summarise(m40 = mean(repetition), b = mean(repetition) - 40, .groups = "drop")
    j_df <- inner_join(a_df, b_df, by = "subject") %>% mutate(G = (a + b) / 2, S = (a - b) / 2)
    # Gate 1
    stopifnot(abs(mean(j_df$m60) - mean(a_df$m60)) < 1e-10)
    stopifnot(abs(mean(j_df$m40) - mean(b_df$m40)) < 1e-10)
    # Pipeline on G and S
    lt_G <- lillie.test(j_df$G)
    wt_G <- wilcox.test(j_df$G, mu = 0, alternative = "two.sided", conf.int = TRUE)
    bf_G <- ttestBF(j_df$G, mu = 0, rscale = "medium")
    set.seed(246); post_G <- posterior(bf_G, iterations = 10000)
    bf_S <- ttestBF(j_df$S, mu = 0, rscale = "medium")
    # Fallback F1 test: force moderate opposite-direction positive vector (t ~ +4, BF10 >= 3)
    G_pos <- j_df$G - mean(j_df$G) + 4 * sd(j_df$G) / sqrt(nrow(j_df))
    bf_2s_pos <- extractBF(ttestBF(G_pos, mu = 0, rscale = "medium"))$bf
    bf_1s_pos <- extractBF(ttestBF(G_pos, mu = 0, rscale = "medium", nullInterval = c(-Inf, 0))[1])$bf
    stopifnot(bf_2s_pos >= 3, bf_1s_pos < 1/3)
    # Trial-level CR2 cross-check
    d_tr <- d %>% mutate(Y_maj = ifelse(ground_truth == 60, repetition, 100 - repetition),
                         is60 = as.integer(ground_truth == 60))
    fit_fe <- lm(Y_maj ~ is60 + factor(subject), data = d_tr)
    ct <- clubSandwich::coef_test(fit_fe, vcov = "CR2", cluster = d_tr$subject, test = "Satterthwaite", coefs = "is60")
    ci <- clubSandwich::conf_int(fit_fe, vcov = "CR2", cluster = d_tr$subject, test = "Satterthwaite", coefs = "is60")
    cat(sprintf("  %s %s: meanG=%.3f, trialFE/2=%.3f (SE=%.3f, df=%.1f) | F1 check: 2s_pos=%.1f -> 1s_neg=%.4f\n",
                label_prefix, ex, mean(j_df$G), ct$beta / 2, ct$SE / 2, ct$df_Satt, bf_2s_pos, bf_1s_pos))
    out[[ex]] <- list(meanG = mean(j_df$G), fe_half = ct$beta / 2, ci_half = c(ci$CI_L / 2, ci$CI_U / 2))
  }
  out
}
log_time("T1-03_small_primary_F1_CR2", run_t1_03(iid_s, "small"))
log_time("T1-03_full_primary_F1_CR2",  run_t1_03(iid_f, "full"))

# ==============================================================================
cat("\n=== 4. T1-04: Exp 3 vs Exp 1a Bayesian Two-Sample t Test ===\n")
run_t1_04 <- function(iid, exp3, label_prefix) {
  m1a <- (iid %>% filter(experiment == "Exp1a") %>% group_by(subject) %>% summarise(r = mean(repetition)))$r
  m3  <- (exp3 %>% group_by(subject) %>% summarise(r = mean(repetition)))$r
  wt <- wilcox.test(m3, m1a, alternative = "two.sided")
  bf_obj <- ttestBF(x = m3, y = m1a, paired = FALSE, rscale = "medium")
  bf_df <- extractBF(bf_obj)
  stopifnot(is.finite(bf_df$bf), bf_df$error <= 0.01) # Gate 1
  set.seed(246); post <- posterior(bf_obj, iterations = 10000)
  wt_welch <- t.test(m3, m1a, var.equal = FALSE)
  # Verify two-sample nullInterval = c(-Inf, 0)[1] orientation (moderate t ~ +-4)
  s_pool <- sqrt((var(m3) + var(m1a)) / 2)
  se_2s <- s_pool * sqrt(1 / length(m3) + 1 / length(m1a))
  m3_low  <- m3 - mean(m3) + mean(m1a) - 4 * se_2s
  m3_high <- m3 - mean(m3) + mean(m1a) + 4 * se_2s
  bf_gf <- extractBF(ttestBF(x = m3_low, y = m1a, paired = FALSE, rscale = "medium", nullInterval = c(-Inf, 0))[1])$bf
  bf_opp_2s <- extractBF(ttestBF(x = m3_high, y = m1a, paired = FALSE, rscale = "medium"))$bf
  bf_opp_1s <- extractBF(ttestBF(x = m3_high, y = m1a, paired = FALSE, rscale = "medium", nullInterval = c(-Inf, 0))[1])$bf
  cat(sprintf("  %s: bf10=%.3f (err=%.2e) | Sign check: m3<<m1a -> 1s_neg=%.2f; m3>>m1a -> 2s=%.2f, 1s_neg=%.4f\n",
              label_prefix, bf_df$bf, bf_df$error, bf_gf, bf_opp_2s, bf_opp_1s))
  stopifnot(bf_gf > 10, bf_opp_2s > 10, bf_opp_1s < 0.2)
}
log_time("T1-04_small_primary_and_F1", run_t1_04(iid_s, exp3_s, "small"))
log_time("T1-04_full_primary_and_F1",  run_t1_04(iid_f, exp3_f, "full"))

# ==============================================================================
cat("\n=== 5. T1-05: Exp 3 vs Exp 1a Reweighted by Streak Mix ===\n")
run_t1_05 <- function(iid, exp3, B_boot = 200L, label_prefix = "small") {
  d1a <- iid %>% filter(experiment == "Exp1a")
  d3  <- exp3
  # Gate: designed allocation (12,1,1,1,1,1,1) for every Exp 3 participant
  alloc <- d3 %>% count(subject, streak) %>% tidyr::pivot_wider(names_from = streak, values_from = n, values_fill = 0L)
  stopifnot(all(alloc$`1` == 12L), all(alloc$`2` == 1L), all(alloc$`3` == 1L),
            all(alloc$`4` == 1L), all(alloc$`5` == 1L), all(alloc$`6` == 1L), all(alloc$`7` == 1L))
  m1a_all <- (d1a %>% group_by(subject) %>% summarise(r = mean(repetition)))$r
  m3_all  <- (d3  %>% group_by(subject) %>% summarise(r = mean(repetition)))$r
  wt_orig <- wilcox.test(m3_all, m1a_all, alternative = "two.sided")
  wt_anch <- wilcox.test(m1a_all, m3_all, alternative = "two.sided", conf.int = TRUE)
  stopifnot(abs(wt_orig$p.value - wt_anch$p.value) < 1e-12)

  # Reweight Exp 3 to Exp 1a streak <= 7 weights
  d1a_le7 <- d1a %>% filter(streak <= 7L)
  w_s <- as.numeric(table(factor(d1a_le7$streak, levels = 1:7)))
  w_s <- w_s / sum(w_s)
  # Matrix of Exp 3 participant x streak means
  s3_mat <- d3 %>% group_by(subject, streak) %>% summarise(r = mean(repetition), .groups = "drop") %>%
    tidyr::pivot_wider(names_from = streak, values_from = r) %>% select(`1`, `2`, `3`, `4`, `5`, `6`, `7`) %>% as.matrix()
  m3_rew <- as.numeric(s3_mat %*% w_s)
  m1a_le7 <- (d1a_le7 %>% group_by(subject) %>% summarise(r = mean(repetition)))$r
  wt_alt <- wilcox.test(m1a_le7, m3_rew, alternative = "two.sided", conf.int = TRUE)

  # Precompute per-participant streak counts & sums for Exp 1a to benchmark fast bootstrap
  c1a_mat <- d1a_le7 %>% count(subject, streak) %>%
    tidyr::pivot_wider(names_from = streak, values_from = n, values_fill = 0L)
  for (col in as.character(1:7)) if (!(col %in% names(c1a_mat))) c1a_mat[[col]] <- 0L
  c1a_mat <- as.matrix(c1a_mat[, as.character(1:7)])
  n1 <- length(m1a_all); n3 <- length(m3_all)

  set.seed(505)
  diffs <- numeric(B_boot)
  for (b in seq_len(B_boot)) {
    i1 <- sample.int(n1, n1, replace = TRUE)
    i3 <- sample.int(n3, n3, replace = TRUE)
    wb <- colSums(c1a_mat[i1, , drop = FALSE]); wb <- wb / sum(wb)
    rew_b <- as.numeric(s3_mat[i3, , drop = FALSE] %*% wb)
    est_alt <- unname(wilcox.test(m1a_le7[i1], rew_b, conf.int = TRUE)$estimate)
    est_anc <- unname(wilcox.test(m1a_all[i1], m3_all[i3], conf.int = TRUE)$estimate)
    diffs[b] <- est_alt - 0.5 * est_anc
  }
  stopifnot(all(is.finite(diffs)))

  # Trial-level diagnostics: streak + M, exact sequences, trial order
  clean_m <- function(df) {
    df %>% mutate(
      seq_clean = gsub("\\[|\\]|,|\\s", "", sequence),
      last1 = substr(seq_clean, 8, 8) == "1",
      n_red = vapply(strsplit(seq_clean, ""), function(v) sum(as.integer(v)), integer(1)),
      M = ifelse(last1, n_red, 8L - n_red),
      exp3 = as.integer(experiment == "Exp3"),
      cluster_id = paste(experiment, subject, sep = "_"),
      trial_c = trial - 9.5
    )
  }
  comb <- bind_rows(clean_m(d1a_le7), clean_m(d3))
  stopifnot(n_distinct(comb$cluster_id) == n1 + n3)
  fit_tr <- lm(repetition ~ exp3 + factor(streak) + I(M - 4), data = comb)
  ct_tr <- clubSandwich::coef_test(fit_tr, vcov = "CR2", cluster = comb$cluster_id, test = "Satterthwaite", coefs = "exp3")
  fit_ord <- lm(repetition ~ exp3 + factor(streak) + I(M - 4) + trial_c + exp3:trial_c, data = comb)
  ct_ord <- clubSandwich::coef_test(fit_ord, vcov = "CR2", cluster = comb$cluster_id, test = "Satterthwaite", coefs = c("exp3", "exp3:trial_c"))
  # Exact sequences diagnostic
  rh_seqs <- unique(comb$seq_clean[comb$exp3 == 1L])
  sub_ex <- comb %>% filter(seq_clean %in% rh_seqs)
  n_ov_subj <- n_distinct(sub_ex$subject[sub_ex$exp3 == 0L])
  n_ov_seq  <- n_distinct(sub_ex$seq_clean[sub_ex$exp3 == 0L])
  if (n_ov_subj >= 80L && n_ov_seq >= 35L) {
    fit_seq <- lm(repetition ~ exp3 + factor(seq_clean), data = sub_ex)
    ct_seq <- clubSandwich::coef_test(fit_seq, vcov = "CR2", cluster = sub_ex$cluster_id, test = "Satterthwaite", coefs = "exp3")
    seq_msg <- sprintf("RAN (beta=%.3f, SE=%.3f)", ct_seq$beta, ct_seq$SE)
  } else {
    seq_msg <- sprintf("SKIPPED (overlap subj=%d, seq=%d)", n_ov_subj, n_ov_seq)
  }
  cat(sprintf("  %s (B=%d): anc=%.3f alt=%.3f | boot_ci=[%.3f, %.3f] | tr_beta=%.3f | exact_seq: %s\n",
              label_prefix, B_boot, wt_anch$estimate, wt_alt$estimate,
              quantile(diffs, 0.025), quantile(diffs, 0.975), ct_tr$beta, seq_msg))
}
log_time("T1-05_small_B200_and_CR2", run_t1_05(iid_s, exp3_s, B_boot = 200L, label_prefix = "small"))
log_time("T1-05_full_B200_and_CR2",  run_t1_05(iid_f, exp3_f, B_boot = 200L, label_prefix = "full"))

# ==============================================================================
cat("\n=== 6. T1-06: Order-Statistic Median Intervals ===\n")
run_t1_06 <- function(iid, exp3, B_boot = 200L, label_prefix = "small") {
  cells <- list(
    exp1b = list(M = (iid %>% filter(experiment == "Exp1b") %>% group_by(subject) %>% summarise(r = mean(repetition)))$r, g = 50),
    exp2b40 = list(M = (iid %>% filter(experiment == "Exp2b", ground_truth == 40) %>% group_by(subject) %>% summarise(r = mean(repetition)))$r, g = 40),
    exp3 = list(M = (exp3 %>% group_by(subject) %>% summarise(r = mean(repetition)))$r, g = 50)
  )
  for (nm in names(cells)) {
    M <- cells[[nm]]$M; g <- cells[[nm]]$g; n <- length(M)
    wt_orig <- wilcox.test(M, mu = g, alternative = "two.sided")
    wt_anch <- wilcox.test(M, mu = g, alternative = "two.sided", conf.int = TRUE)
    stopifnot(abs(wt_orig$p.value - wt_anch$p.value) < 1e-12, all(is.finite(wt_anch$conf.int)))
    # Check orientation equivalence
    wt_orient <- wilcox.test(g - M, mu = 0, alternative = "two.sided", conf.int = TRUE)
    stopifnot(abs((g - wt_anch$estimate) - wt_orient$estimate) < 1e-3)
    # Order-statistic interval
    ks <- which(pbinom(seq_len(n) - 1L, n, 0.5) <= 0.025)
    stopifnot(length(ks) >= 1L)
    k <- max(ks)
    M_ord <- sort(M)
    ci_med <- c(g - M_ord[n + 1L - k], g - M_ord[k])
    cov_exact <- 1 - 2 * pbinom(k - 1L, n, 0.5)
    stopifnot(cov_exact >= 0.95)
    # Bootstrap for benchmark_difference_ci
    set.seed(606)
    diffs <- numeric(B_boot)
    for (b in seq_len(B_boot)) {
      Mb <- M[sample.int(n, n, replace = TRUE)]
      pm_dev <- g - unname(wilcox.test(Mb, mu = g, conf.int = TRUE)$estimate)
      med_dev <- g - median(Mb)
      diffs[b] <- med_dev - 0.5 * pm_dev
    }
    stopifnot(all(is.finite(diffs)))
    cat(sprintf("  %s %s (n=%d, k=%d, cov=%.4f, B=%d): med_dev=%.2f [%.2f, %.2f] | boot_ci=[%.2f, %.2f]\n",
                label_prefix, nm, n, k, cov_exact, B_boot, g - median(M), ci_med[1], ci_med[2],
                quantile(diffs, 0.025), quantile(diffs, 0.975)))
  }
}
log_time("T1-06_small_3cells_B200", run_t1_06(iid_s, exp3_s, B_boot = 200L, label_prefix = "small"))
log_time("T1-06_full_3cells_B200",  run_t1_06(iid_f, exp3_f, B_boot = 200L, label_prefix = "full"))

# ==============================================================================
cat("\n=== 7. T1-07: Two-Lines Test of Exp 1b U-Shape (brms + CR2) ===\n")
d1b_s_tr <- iid_s %>% filter(experiment == "Exp1b")
d1b_s_agg <- d1b_s_tr %>% group_by(subject, streak) %>% summarise(repetition = mean(repetition), .groups = "drop")

# 7a. Anchor brm on small synthetic data
fit_anch <- log_time("T1-07_small_anchor_brm_iter4000", {
  brm(formula = repetition ~ 1 + I(streak^2) + streak + (1 + I(streak^2) + streak | subject),
      data = d1b_s_agg, iter = 4000, seed = 1, silent = 2, refresh = 0)
})
fe <- fixef(fit_anch)
b_lin <- fe["streak", "Estimate"]
b_quad <- fe["IstreakE2", "Estimate"]
xc <- if (b_quad > 0) min(7L, max(2L, as.integer(floor((-b_lin / (2 * b_quad)) + 0.5)))) else 5L
cat(sprintf("  Anchor fixef: b_lin=%.3f, b_quad=%.3f -> locked x_c=%d\n", b_lin, b_quad, xc))
# Use x_c = 5 if synthetic vertex fell at 2 so we test typical interior breakpoint AND separately test x_c = 2 collinearity!
xc_test <- if (xc < 3L) 5L else xc

make_twolines_df <- function(df, cut) {
  df %>% mutate(
    xlow  = (streak - cut) * as.numeric(streak < cut),
    xhigh = (streak - cut) * as.numeric(streak >= cut),
    high  = as.numeric(streak >= cut)
  )
}

# Check x_c = 2 rank deficiency explicitly!
df_xc2 <- make_twolines_df(d1b_s_tr, 2L)
lm_xc2 <- lm(repetition ~ 1 + xlow + xhigh + high, data = df_xc2)
cat("  [CHECK] x_c = 2 OLS coefs (collinearity probe):", paste(names(coef(lm_xc2)), round(coef(lm_xc2), 3), sep = "=", collapse = ", "), "\n")

# 7b. Alternative brm primary (iter = 4000)
d1b_tl <- make_twolines_df(d1b_s_agg, xc_test)
fit_tl <- log_time("T1-07_small_twolines_brm_iter4000", {
  brm(formula = repetition ~ 1 + xlow + xhigh + high + (1 + xlow + xhigh | subject),
      data = d1b_tl, iter = 4000, seed = 1, silent = 2, refresh = 0)
})
check_brm_gates <- function(fit, name) {
  s <- posterior::summarise_draws(posterior::as_draws_array(fit))
  max_rhat <- max(s$rhat, na.rm = TRUE)
  min_eb <- min(s$ess_bulk, na.rm = TRUE)
  min_et <- min(s$ess_tail, na.rm = TRUE)
  divs <- sum(rstan::get_num_divergent(fit$fit))
  cat(sprintf("  %s gates: max_rhat=%.4f, min_ess_bulk=%.0f, min_ess_tail=%.0f, divs=%d\n",
              name, max_rhat, min_eb, min_et, divs))
  list(max_rhat = max_rhat, min_eb = min_eb, min_et = min_et, divs = divs)
}
check_brm_gates(fit_anch, "anchor")
check_brm_gates(fit_tl, "twolines_primary")

# 7c. Sensitivity x_c - 1 and x_c + 1 (reusing compiled model via update())
log_time("T1-07_small_twolines_xc_minus1_update", {
  fit_m1 <- update(fit_tl, newdata = make_twolines_df(d1b_s_agg, xc_test - 1L), iter = 4000, seed = 1, silent = 2, refresh = 0)
  check_brm_gates(fit_m1, "twolines_xc-1")
})
log_time("T1-07_small_twolines_xc_plus1_update", {
  fit_p1 <- update(fit_tl, newdata = make_twolines_df(d1b_s_agg, xc_test + 1L), iter = 4000, seed = 1, silent = 2, refresh = 0)
  check_brm_gates(fit_p1, "twolines_xc+1")
})

# 7d. Fallback F1: adapt_delta = 0.99, iter = 8000, seed = 1 (reusing compiled model)
log_time("T1-07_small_twolines_F1_iter8000_ad99", {
  fit_f1 <- update(fit_tl, iter = 8000, control = list(adapt_delta = 0.99), seed = 1, silent = 2, refresh = 0)
  check_brm_gates(fit_f1, "twolines_F1")
})

# 7e. Trial-level OLS with CR2 by subject (full N = 150)
log_time("T1-07_full_trial_CR2", {
  d1b_f_tl <- make_twolines_df(iid_f %>% filter(experiment == "Exp1b"), xc_test)
  lm_tl <- lm(repetition ~ 1 + xlow + xhigh + high, data = d1b_f_tl)
  ct_tl <- clubSandwich::coef_test(lm_tl, vcov = "CR2", cluster = d1b_f_tl$subject, test = "Satterthwaite")
  print(ct_tl)
})

# ==============================================================================
cat("\n=== 8. T1-08: Gambler's Fallacy Conditional on Streak >= 2 ===\n")
run_t1_08 <- function(iid, exp3, label_prefix) {
  # 8a. Streak >= 2 tests across all 5 experiments
  for (ex in c("Exp1a", "Exp1b", "Exp2a", "Exp2b", "Exp3")) {
    d <- if (ex == "Exp3") exp3 else iid %>% filter(experiment == ex)
    d2 <- d %>% filter(streak >= 2L)
    if (ex %in% c("Exp2a", "Exp2b")) {
      a <- d2 %>% filter(ground_truth == 60) %>% group_by(subject) %>% summarise(a = mean(repetition) - 60, .groups = "drop")
      b <- d2 %>% filter(ground_truth == 40) %>% group_by(subject) %>% summarise(b = mean(repetition) - 40, .groups = "drop")
      j <- inner_join(a, b, by = "subject") %>% mutate(val = (a + b) / 2)
      drop_rate <- 1 - nrow(j) / n_distinct(d$subject)
      vec <- j$val
    } else {
      j <- d2 %>% group_by(subject) %>% summarise(val = mean(repetition) - 50, .groups = "drop")
      drop_rate <- 1 - nrow(j) / n_distinct(d$subject)
      vec <- j$val
    }
    bf <- extractBF(ttestBF(vec, mu = 0, rscale = "medium"))$bf
    # Fallback F1 test on moderately positive vector (t ~ +4)
    vec_pos <- vec - mean(vec) + 4 * sd(vec) / sqrt(length(vec))
    bf_f1 <- extractBF(ttestBF(vec_pos, mu = 0, rscale = "medium", nullInterval = c(-Inf, 0))[1])$bf
    stopifnot(bf_f1 < 1/3)
    # 8b. Linear streak slope diagnostic: lm(I(repetition - ground_truth) ~ streak + factor(subject x terminal colour)), CR2 by subject
    d_lin <- d %>% mutate(
      term_col = substr(gsub("\\[|\\]|,|\\s", "", sequence), 8, 8),
      fe_grp = factor(interaction(subject, term_col, drop = TRUE))
    )
    fit_s <- lm(I(repetition - ground_truth) ~ streak + fe_grp, data = d_lin)
    ct_s <- tryCatch(
      clubSandwich::coef_test(fit_s, vcov = "CR2", cluster = d_lin$subject, test = "Satterthwaite", coefs = "streak"),
      error = function(e) paste("ERROR:", conditionMessage(e))
    )
    if (is.character(ct_s)) {
      cat(sprintf("  %s %s: drop=%.1f%% bf=%.3f | CR2_300FE -> %s\n", label_prefix, ex, 100 * drop_rate, bf, ct_s))
    } else {
      cat(sprintf("  %s %s: drop=%.1f%% bf=%.3f f1_pos=%.4f | CR2_slope=%.3f (SE=%.3f, df=%.1f)\n",
                  label_prefix, ex, 100 * drop_rate, bf, bf_f1, ct_s$beta, ct_s$SE, ct_s$df_Satt))
    }
  }
}
log_time("T1-08_small_all5_F1_CR2", run_t1_08(iid_s, exp3_s, "small"))
log_time("T1-08_full_all5_F1_CR2",  run_t1_08(iid_f, exp3_f, "full"))

# Edge-case probe: T1-08 CR2 when a participant has a singleton (subject x terminal colour) cell!
cat("\n=== 9. Edge-case probe: T1-08 CR2 with a singleton (subject x terminal colour) cell ===\n")
d_sing <- iid_s %>% filter(experiment == "Exp2a") %>% mutate(
  term_col = substr(gsub("\\[|\\]|,|\\s", "", sequence), 8, 8)
)
# Force subject 1 to have 17 rows with term_col="1" and 1 row with term_col="0"
s1_rows <- which(d_sing$subject == d_sing$subject[1])
d_sing$term_col[s1_rows] <- c("0", rep("1", 17))
d_sing$fe_grp <- factor(interaction(d_sing$subject, d_sing$term_col, drop = TRUE))
fit_sing <- lm(I(repetition - ground_truth) ~ streak + fe_grp, data = d_sing)
res_sing <- tryCatch(
  withCallingHandlers(
    clubSandwich::coef_test(fit_sing, vcov = "CR2", cluster = d_sing$subject, test = "Satterthwaite", coefs = "streak"),
    warning = function(w) { cat("  [WARNING]", conditionMessage(w), "\n"); invokeRestart("muffleWarning") }
  ),
  error = function(e) paste("ERROR:", conditionMessage(e))
)
print(res_sing)

# Also benchmark full-N brms anchor (150 subjects) sampling time once for accurate host projection!
cat("\n=== 10. Full-N (N=150) brms timing benchmark (anchor + two-lines primary) ===\n")
d1b_f_agg <- iid_f %>% filter(experiment == "Exp1b") %>%
  group_by(subject, streak) %>% summarise(repetition = mean(repetition), .groups = "drop")
fit_anch_f <- log_time("T1-07_fullN_anchor_brm_iter4000_update", {
  update(fit_anch, newdata = d1b_f_agg, iter = 4000, seed = 1, silent = 2, refresh = 0)
})
check_brm_gates(fit_anch_f, "fullN_anchor")
fit_tl_f <- log_time("T1-07_fullN_twolines_brm_iter4000_update", {
  update(fit_tl, newdata = make_twolines_df(d1b_f_agg, 5L), iter = 4000, seed = 1, silent = 2, refresh = 0)
})
check_brm_gates(fit_tl_f, "fullN_twolines_primary")

# Save timings JSON
write_json(timings, file.path(syn_dir, "timings.json"), auto_unbox = TRUE, pretty = TRUE)
cat("\n=== ALL SYNTHETIC EXECUTABILITY CHECKS COMPLETED ===\n")
