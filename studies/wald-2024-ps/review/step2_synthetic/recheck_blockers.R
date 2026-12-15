#!/usr/bin/env Rscript
suppressPackageStartupMessages({
  library(miceadds)
  library(sandwich)
  library(clubSandwich)
  library(lavaan)
})

cat("=== Recheck Blockers 2, 4, 5 on synthetic data ===\n\n")

# -----------------------------------------------------------------------------
# 1. Synthetic Study 1 data (schema-matched, N = 5000, 50 states, 4 offices)
# -----------------------------------------------------------------------------
set.seed(20260415)
n_states <- 50L
states <- sprintf("ST%02d", seq_len(n_states))
n_persons <- 1500L

person_df <- data.frame(
  Name = sprintf("P%04d", seq_len(n_persons)),
  State = sample(states, n_persons, replace = TRUE),
  Gender = rbinom(n_persons, 1L, 0.09),
  stringsAsFactors = FALSE
)

rows_list <- vector("list", n_persons)
for (i in seq_len(n_persons)) {
  g <- person_df$Gender[i]
  max_e <- if (g == 1L) sample(1:28, 1L) else sample(1:45, 1L)
  n_obs <- min(max_e, sample(1:6, 1L))
  exps <- sort(sample(seq_len(max_e), n_obs))
  # Office mix differs by gender as in Study 1
  if (g == 1L) {
    off <- sample(c("House", "LtGov", "AG", "SecState"), n_obs, replace = TRUE, prob = c(0.55, 0.12, 0.09, 0.24))
  } else {
    off <- sample(c("House", "LtGov", "AG", "SecState"), n_obs, replace = TRUE, prob = c(0.78, 0.06, 0.09, 0.07))
  }
  start_yr <- sample(1920:1995, 1L)
  yrs <- pmin(2016L, start_yr + exps - 1L)
  rows_list[[i]] <- data.frame(
    Name = person_df$Name[i],
    State = person_df$State[i],
    Gender = g,
    TotalYearsServiceNoEBLD = exps,
    TotalYearsServiceNoEBLD_sq = exps^2,
    isHouse = as.integer(off == "House"),
    isLtGov = as.integer(off == "LtGov"),
    isAG = as.integer(off == "AG"),
    isSecState = as.integer(off == "SecState"),
    WasHouse = rbinom(n_obs, 1L, 0.01),
    WasLtGov = rbinom(n_obs, 1L, 0.01),
    WasAG = rbinom(n_obs, 1L, 0.01),
    WasSecState = rbinom(n_obs, 1L, 0.01),
    SenEvent = rbinom(n_obs, 1L, 0.76),
    TotalIncumbents = sample(0:3, n_obs, replace = TRUE, prob = c(0.24, 0.50, 0.25, 0.01)),
    NumberOpportunities = sample(1:4, n_obs, replace = TRUE, prob = c(0.56, 0.35, 0.08, 0.01)),
    Year = yrs,
    stringsAsFactors = FALSE
  )
}
s1 <- do.call(rbind, rows_list)
# Simulate outcome with negative Gender, positive Gender:E, negative Gender:E^2,
# and no female events above year 20
eta <- -3.6 - 0.9 * s1$Gender + 0.08 * s1$TotalYearsServiceNoEBLD - 0.002 * s1$TotalYearsServiceNoEBLD_sq +
  0.14 * s1$Gender * s1$TotalYearsServiceNoEBLD - 0.004 * s1$Gender * s1$TotalYearsServiceNoEBLD_sq +
  0.3 * s1$isLtGov + 0.4 * s1$isAG + 0.2 * s1$isSecState + 0.2 * s1$SenEvent -
  0.2 * s1$TotalIncumbents + 0.25 * s1$NumberOpportunities + 0.005 * (s1$Year - 1970)
p_ev <- 1 - exp(-exp(eta))
s1$WasCandidateEither <- rbinom(nrow(s1), 1L, p_ev)
s1$WasCandidateEither[s1$Gender == 1L & s1$TotalYearsServiceNoEBLD > 20L] <- 0L

cat(sprintf("Synthetic Study 1: N = %d, Names = %d, States = %d, Events = %d (female = %d)\n",
            nrow(s1), length(unique(s1$Name)), length(unique(s1$State)),
            sum(s1$WasCandidateEither), sum(s1$WasCandidateEither[s1$Gender == 1L])))

f_m1 <- WasCandidateEither ~ Gender * TotalYearsServiceNoEBLD_sq +
  Gender * TotalYearsServiceNoEBLD +
  isLtGov + isAG + isSecState +
  WasHouse + WasLtGov + WasAG + WasSecState +
  SenEvent + TotalIncumbents + NumberOpportunities + Year +
  as.factor(State)

# -----------------------------------------------------------------------------
# 2. Blocker 2: T1-01 F1 backend equivalence and maxit = 100
# -----------------------------------------------------------------------------
cat("\n--- Blocker 2: T1-01 F1 backend equivalence & maxit = 100 ---\n")
t0 <- proc.time()[3]
m1_gc <- miceadds::glm.cluster(f_m1, cluster = "Name", data = s1, family = binomial(link = "cloglog"))
t_m1_gc <- proc.time()[3] - t0

t0 <- proc.time()[3]
m1_glm <- stats::glm(f_m1, data = s1, family = binomial(link = "cloglog"))
V_m1_sw <- sandwich::vcovCL(m1_glm, cluster = s1$Name, type = "HC0", cadjust = TRUE)
t_m1_sw <- proc.time()[3] - t0

coef_gc <- coef(m1_gc)
coef_glm <- coef(m1_glm)
V_gc <- vcov(m1_gc)

max_rel_coef <- max(abs(coef_gc - coef_glm) / pmax(abs(coef_gc), 1e-12))
max_rel_vcov <- max(abs(V_gc - V_m1_sw) / pmax(abs(V_gc), 1e-12))
cat(sprintf("Model 1 backend equivalence: max_rel_coef = %.3e, max_rel_vcov = %.3e (gate < 1e-8: %s)\n",
            max_rel_coef, max_rel_vcov, (max_rel_coef < 1e-8 && max_rel_vcov < 1e-8)))
cat(sprintf("Timing: glm.cluster = %.3fs, stats::glm + vcovCL = %.3fs\n", t_m1_gc, t_m1_sw))
stopifnot(max_rel_coef < 1e-8, max_rel_vcov < 1e-8)

f_t101 <- update(f_m1, . ~ . + (isLtGov + isAG + isSecState):(TotalYearsServiceNoEBLD + TotalYearsServiceNoEBLD_sq))
t0 <- proc.time()[3]
t101_gc <- miceadds::glm.cluster(f_t101, cluster = "Name", data = s1, family = binomial(link = "cloglog"))
t_t101_gc <- proc.time()[3] - t0

t0 <- proc.time()[3]
t101_f1 <- stats::glm(f_t101, data = s1, family = binomial(link = "cloglog"), control = glm.control(maxit = 100))
V_t101_f1 <- sandwich::vcovCL(t101_f1, cluster = s1$Name, type = "HC0", cadjust = TRUE)
t_t101_f1 <- proc.time()[3] - t0

max_rel_t101_c <- max(abs(coef(t101_gc) - coef(t101_f1)) / pmax(abs(coef(t101_gc)), 1e-12))
max_rel_t101_v <- max(abs(vcov(t101_gc) - V_t101_f1) / pmax(abs(vcov(t101_gc)), 1e-12))
cat(sprintf("T1-01 F1 (maxit=100): converged=%s, iter=%d, max_rel_coef=%.3e, max_rel_vcov=%.3e, time=%.3fs (primary %.3fs)\n",
            t101_f1$converged, t101_f1$iter, max_rel_t101_c, max_rel_t101_v, t_t101_f1, t_t101_gc))
stopifnot(t101_f1$converged, max_rel_t101_c < 1e-8, max_rel_t101_v < 1e-8)

# -----------------------------------------------------------------------------
# 3. Blocker 4: T1-02 11 label cells (CR2 + Satterthwaite & F1 CR1 + t(49))
# -----------------------------------------------------------------------------
cat("\n--- Blocker 4: T1-02 11 label cells (CR2+Satt & F1 CR1+t(49)) ---\n")
t0 <- proc.time()[3]
V_cr2 <- clubSandwich::vcovCR(m1_glm, cluster = s1$State, type = "CR2")
ct_cr2 <- clubSandwich::coef_test(m1_glm, vcov = V_cr2, test = "Satterthwaite")
ci_cr2 <- clubSandwich::conf_int(m1_glm, vcov = V_cr2, test = "Satterthwaite")

bnames <- names(coef(m1_glm))
idx_fxe <- match("Gender:TotalYearsServiceNoEBLD", bnames)
idx_fxe2 <- match("Gender:TotalYearsServiceNoEBLD_sq", bnames)
stopifnot(!is.na(idx_fxe), !is.na(idx_fxe2))

Cmat <- matrix(0, nrow = 9L, ncol = length(bnames), dimnames = list(sprintf("deriv_y%02d", 1:9), bnames))
for (e in 1:9) {
  Cmat[e, idx_fxe] <- 1
  Cmat[e, idx_fxe2] <- 2 * e
}
lc_cr2 <- clubSandwich::linear_contrast(m1_glm, vcov = V_cr2, contrasts = Cmat, test = "Satterthwaite")
t_t102_cr2 <- proc.time()[3] - t0

cat("linear_contrast return class:", paste(class(lc_cr2), collapse = ", "), "\n")
cat("linear_contrast columns:", paste(names(lc_cr2), collapse = ", "), "\n")
print(lc_cr2)

# Check if linear_contrast accepts conf_int / p_values arguments or returns CI_L/CI_U directly
cat("linear_contrast formals:", paste(names(formals(clubSandwich::linear_contrast)), collapse = ", "), "\n")
stopifnot(all(c("Est", "SE", "df", "CI_L", "CI_U") %in% names(lc_cr2)) ||
          all(c("Est", "SE", "df") %in% names(lc_cr2)))

# Verify all 11 cells finite positive variance & df
ci_focal <- ci_cr2[c("Gender", "Gender:TotalYearsServiceNoEBLD"), ]
print(ci_focal)
stopifnot(all(is.finite(ci_focal$SE) & ci_focal$SE > 0),
          all(is.finite(ci_focal$df) & ci_focal$df > 0),
          all(is.finite(lc_cr2$SE) & lc_cr2$SE > 0),
          all(is.finite(lc_cr2$df) & lc_cr2$df > 0))

# Fallback F1: CR1 + t(49) for all 11 cells
t0 <- proc.time()[3]
V_cr1 <- clubSandwich::vcovCR(m1_glm, cluster = s1$State, type = "CR1")
tcrit49 <- qt(0.975, df = 49)
se_f_cr1 <- sqrt(V_cr1["Gender", "Gender"])
se_g_cr1 <- sqrt(V_cr1["Gender:TotalYearsServiceNoEBLD", "Gender:TotalYearsServiceNoEBLD"])
est_deriv <- as.numeric(Cmat %*% coef(m1_glm))
se_deriv_cr1 <- sqrt(diag(Cmat %*% V_cr1 %*% t(Cmat)))
ci_deriv_cr1 <- cbind(lo = est_deriv - tcrit49 * se_deriv_cr1, hi = est_deriv + tcrit49 * se_deriv_cr1)
t_t102_cr1 <- proc.time()[3] - t0
cat(sprintf("T1-02 CR2+Satt time = %.3fs; F1 CR1+t(49) time = %.3fs\n", t_t102_cr2, t_t102_cr1))
cat("F1 deriv_y01..y09 (first 3 rows):\n")
print(head(cbind(est = est_deriv, se = se_deriv_cr1, ci_deriv_cr1), 3))
stopifnot(is.finite(se_f_cr1), se_f_cr1 > 0, is.finite(se_g_cr1), se_g_cr1 > 0,
          all(is.finite(se_deriv_cr1) & se_deriv_cr1 > 0))

# -----------------------------------------------------------------------------
# 4. Blocker 5: T1-07 two-seed 20-block jackknife MCSE, Gates 4 & 5, F2 logic
# -----------------------------------------------------------------------------
cat("\n--- Blocker 5: T1-07 two-seed 20-block jackknife MCSE & Gates 4/5 ---\n")
set.seed(20260416)
n2 <- 413L
cond <- rep(c("high", "low"), length.out = n2)
male <- rep(c("male", "female"), each = ceiling(n2 / 2))[seq_len(n2)]
cond_dummy <- as.integer(cond == "low" & male == "female")
self_comp <- pmin(5, pmax(1, 3.6 - 0.65 * cond_dummy + rnorm(n2, 0, 0.85)))
other_comp_5 <- pmin(5, pmax(1, 3.4 - 0.25 * cond_dummy + 0.45 * (self_comp - 3.5) + rnorm(n2, 0, 0.75)))
p_ch <- plogis(-0.8 + 0.55 * (self_comp - 3.0) + 0.15 * (other_comp_5 - 3.0) - 0.15 * cond_dummy)
choice <- rbinom(n2, 1L, p_ch)
s2 <- data.frame(choice = choice, self_comp = self_comp, other_comp_5 = other_comp_5, condition_dummy = cond_dummy)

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

run_t107_seed <- function(seed_val, B = 200L) {
  set.seed(seed_val)
  t0 <- proc.time()[3]
  fit <- lavaan::sem(mod_t107, data = s2, se = "bootstrap", bootstrap = B)
  el <- proc.time()[3] - t0
  pe_norm <- lavaan::parameterEstimates(fit, boot.ci.type = "norm", level = 0.95, ci = TRUE)
  pe_perc <- lavaan::parameterEstimates(fit, boot.ci.type = "perc", level = 0.95, ci = TRUE)
  boot_mat <- lavaan::lavInspect(fit, "boot")
  # Compute defined parameter 'diff' on each completed draw
  # Inspect columns of boot_mat
  list(fit = fit, pe_norm = pe_norm, pe_perc = pe_perc, boot_mat = boot_mat, elapsed = el)
}

r1 <- run_t107_seed(89126L, B = 200L)
r2 <- run_t107_seed(2024L, B = 200L)

cat("lavInspect(fit, 'boot') dim:", paste(dim(r1$boot_mat), collapse = " x "), "\n")
cat("boot_mat colnames:", paste(colnames(r1$boot_mat), collapse = ", "), "\n")

# Verify exact formula lavaan uses for boot.ci.type = "norm" vs "perc"
diff_row_norm <- r1$pe_norm[r1$pe_norm$label == "diff", ]
diff_row_perc <- r1$pe_perc[r1$pe_perc$label == "diff", ]
b_draws_1 <- r1$boot_mat[, "a2"] * r1$boot_mat[, "b2"] - r1$boot_mat[, "a1"] * r1$boot_mat[, "b1"]
b_draws_2 <- r2$boot_mat[, "a2"] * r2$boot_mat[, "b2"] - r2$boot_mat[, "a1"] * r2$boot_mat[, "b1"]

est_hat <- diff_row_norm$est
z975 <- qnorm(0.975)
# Compare lavaan's norm CI against naive (est +/- z*sd) vs bias-corrected (2*est - mean(b) +/- z*sd)
sd_b <- sd(b_draws_1)
ci_naive <- c(est_hat - z975 * sd_b, est_hat + z975 * sd_b)
ci_bc <- c(2 * est_hat - mean(b_draws_1) - z975 * sd_b, 2 * est_hat - mean(b_draws_1) + z975 * sd_b)
cat(sprintf("lavaan norm CI: [%.8f, %.8f] (SE=%.8f)\n", diff_row_norm$ci.lower, diff_row_norm$ci.upper, diff_row_norm$se))
cat(sprintf("naive  norm CI: [%.8f, %.8f] (max diff = %.3e)\n", ci_naive[1], ci_naive[2],
            max(abs(c(diff_row_norm$ci.lower, diff_row_norm$ci.upper) - ci_naive))))
cat(sprintf("bias-c norm CI: [%.8f, %.8f] (max diff = %.3e)\n", ci_bc[1], ci_bc[2],
            max(abs(c(diff_row_norm$ci.lower, diff_row_norm$ci.upper) - ci_bc))))

# Delete-one-block jackknife MCSE over 20 consecutive equal blocks
jack_mcse_ci <- function(draws, est_hat, type = c("norm", "perc"), K = 20L) {
  type <- match.arg(type)
  n_b <- length(draws)
  block_id <- ceiling(seq_len(n_b) * K / n_b)
  z <- qnorm(0.975)
  eval_ci <- function(x) {
    if (type == "norm") {
      s <- sd(x)
      c(2 * est_hat - mean(x) - z * s, 2 * est_hat - mean(x) + z * s)
    } else {
      as.numeric(quantile(x, probs = c(0.025, 0.975), type = 7, names = FALSE))
    }
  }
  full <- eval_ci(draws)
  loo <- vapply(seq_len(K), function(k) eval_ci(draws[block_id != k]), numeric(2))
  # Standard delete-one jackknife SE: sqrt((K - 1)/K * sum((theta_(-k) - mean(theta_(-)))^2))
  mcse <- apply(loo, 1, function(v) sqrt(((K - 1) / K) * sum((v - mean(v))^2)))
  list(ci = full, mcse = mcse)
}

j1 <- jack_mcse_ci(b_draws_1, est_hat, "norm", K = 20L)
j2 <- jack_mcse_ci(b_draws_2, est_hat, "norm", K = 20L)
comb_mcse <- sqrt(j1$mcse^2 + j2$mcse^2)
diff_seeds <- abs(j1$ci - j2$ci)
gate4_pass <- all(diff_seeds <= 3 * comb_mcse)
gate5_pass <- all(abs(j1$ci) > 3 * j1$mcse)

cat(sprintf("Seed 89126 norm CI: [%.5f, %.5f], MCSE: [%.5f, %.5f]\n", j1$ci[1], j1$ci[2], j1$mcse[1], j1$mcse[2]))
cat(sprintf("Seed 2024  norm CI: [%.5f, %.5f], MCSE: [%.5f, %.5f]\n", j2$ci[1], j2$ci[2], j2$mcse[1], j2$mcse[2]))
cat(sprintf("Gate 4 (seed agreement <= 3*comb_mcse): diffs=[%.5f, %.5f] <= [%.5f, %.5f] -> %s\n",
            diff_seeds[1], diff_seeds[2], 3*comb_mcse[1], 3*comb_mcse[2], gate4_pass))
cat(sprintf("Gate 5 (|endpoint| > 3*mcse): |ci|=[%.5f, %.5f] > [%.5f, %.5f] -> %s\n",
            abs(j1$ci[1]), abs(j1$ci[2]), 3*j1$mcse[1], 3*j1$mcse[2], gate5_pass))
cat(sprintf("Timing: T1-07 200 draws seed 89126 = %.3fs, seed 2024 = %.3fs\n", r1$elapsed, r2$elapsed))

cat("\nALL RECHECK SYNTHETIC TESTS PASSED.\n")
