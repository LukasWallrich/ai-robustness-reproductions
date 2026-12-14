# Synthetic executability verification for all 5 repaired blockers (2C-recheck)
suppressPackageStartupMessages({
  library(mice)
  library(lme4)
  library(lmerTest)
  library(broom.mixed)
  library(clubSandwich)
  library(ordinal)
  library(ucminf)
  library(numDeriv)
  library(car)
  library(carEx)
  library(mitml)
})

source("review/step2_synthetic/generate_synthetic.R")

cat("=== Runtime & package versions ===\n")
cat("R:", R.version.string, "\n")
for (pkg in c("lme4", "lmerTest", "mice", "mitml", "car", "carEx", "clubSandwich", "ordinal", "ucminf", "numDeriv")) {
  cat(sprintf("  %s: %s\n", pkg, as.character(packageVersion(pkg))))
}

gen <- generate_synthetic_mids(20240927)
mi <- gen$mids
obs <- mice::complete(mi, 0)
slices <- lapply(1:10, function(m) mice::complete(mi, m))

cat(sprintf("\nSynthetic dataset checks: N=%d, resp=%d, AI=%d, CP=%d, Hum=%d, obs_NA_acc=%d\n",
            nrow(obs), length(unique(obs$rowid)),
            sum(obs$ent_ai == 1), sum(obs$ent_cp == 1), sum(obs$ent_hum == 1),
            sum(is.na(obs$acceptance))))

f_m1 <- acceptance ~ ent_hum + ent_cp + agent_male + serialnr +
  status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job +
  gender_male + gender_other + education_years + age + hhincome +
  country_ger + country_swiaut + vignette_order + (1 | rowid)

f_m2 <- acceptance ~ agent_male + serialnr +
  status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job +
  gender_male + gender_other + education_years + age + hhincome +
  country_ger + country_swiaut + vignette_order + (1 | rowid)

pool_contrast <- function(fits, L_fn, df_com) {
  Q <- numeric(length(fits))
  U <- numeric(length(fits))
  for (i in seq_along(fits)) {
    b <- lme4::fixef(fits[[i]])
    V <- as.matrix(vcov(fits[[i]]))
    L <- L_fn(names(b))
    Q[i] <- sum(L * b)
    U[i] <- as.numeric(t(L) %*% V %*% L)
  }
  ps <- mice::pool.scalar(Q, U, n = df_com + 1, k = 1)
  se <- sqrt(ps$t)
  ci90 <- ps$qbar + qt(c(0.05, 0.95), df = ps$df) * se
  ci95 <- ps$qbar + qt(c(0.025, 0.975), df = ps$df) * se
  list(est = ps$qbar, se = se, df = ps$df, ci90 = ci90, ci95 = ci95)
}

# ---------------------------------------------------------------------------
# BLOCKER 1 RECHECK: T1-02 (rating-scale 90%/95% CIs, H3 pooled-name contrast)
# ---------------------------------------------------------------------------
cat("\n=== BLOCKER 1: T1-02 ===\n")
t0 <- proc.time()[3]
m1_fits <- lapply(slices, function(d) lmerTest::lmer(f_m1, data = d))
m2_fits <- lapply(slices, function(d) lmerTest::lmer(f_m2, data = d[d$ent_ai == 1, ]))

df_m1 <- df.residual(m1_fits[[1]])
df_m2 <- df.residual(m2_fits[[1]])
sd_obs <- sd(obs$acceptance, na.rm = TRUE)

c_cp <- pool_contrast(m1_fits, function(nm) as.numeric(nm == "ent_cp"), df_m1)
c_male <- pool_contrast(m2_fits, function(nm) as.numeric(nm == "agent_male"), df_m2)
c_h3 <- pool_contrast(m2_fits, function(nm) {
  v <- numeric(length(nm)); v[nm == "agent_male"] <- 0.5; v[nm == "serialnr"] <- -1; v
}, df_m2)
t_b1 <- proc.time()[3] - t0

cat(sprintf("T1-02 wall time: %.2f s | obs SD=%.4f (0.10 SD=%.4f)\n", t_b1, sd_obs, 0.10 * sd_obs))
cat(sprintf("  m1_cp_vs_ai:       est=%.4f se=%.4f df=%.1f CI90=[%.4f, %.4f] CI95=[%.4f, %.4f]\n",
            c_cp$est, c_cp$se, c_cp$df, c_cp$ci90[1], c_cp$ci90[2], c_cp$ci95[1], c_cp$ci95[2]))
cat(sprintf("  m2_male_vs_female: est=%.4f se=%.4f df=%.1f CI90=[%.4f, %.4f] CI95=[%.4f, %.4f]\n",
            c_male$est, c_male$se, c_male$df, c_male$ci90[1], c_male$ci90[2], c_male$ci95[1], c_male$ci95[2]))
cat(sprintf("  m2_names_vs_serial:est=%.4f se=%.4f df=%.1f CI90=[%.4f, %.4f] CI95=[%.4f, %.4f]\n",
            c_h3$est, c_h3$se, c_h3$df, c_h3$ci90[1], c_h3$ci90[2], c_h3$ci95[1], c_h3$ci95[2]))
stopifnot(is.finite(c_cp$df), is.finite(c_male$df), is.finite(c_h3$df))

# ---------------------------------------------------------------------------
# BLOCKER 2 RECHECK: T1-03 F-wald via car::linearHypothesis with carEx attached
# ---------------------------------------------------------------------------
cat("\n=== BLOCKER 2: T1-03 F-wald ===\n")
t0 <- proc.time()[3]
mi_rec_long <- mice::complete(mi, action = "long", include = TRUE)
mi_rec_long$status01  <- mi_rec_long$status_high - 1
mi_rec_long$outcome01 <- mi_rec_long$outcome_neg - 1
mi_rec_long$transp01  <- mi_rec_long$transp_yes - 1
mi_rec_long$bias01    <- mi_rec_long$bias_yes - 1
mi_rec <- mice::as.mids(mi_rec_long)

f_t103_full <- acceptance ~ (ent_hum + ent_cp) * (status01 + agent_male + outcome01 + transp01 + bias01 + sit_med + sit_job) +
  serialnr + ent_cp:serialnr + gender_male + gender_other + education_years + age + hhincome +
  country_ger + country_swiaut + vignette_order + (1 | rowid)

f_t103_red <- acceptance ~ (ent_hum + ent_cp) * (agent_male + outcome01 + transp01 + bias01 + sit_med + sit_job) +
  status01 + serialnr + ent_cp:serialnr + gender_male + gender_other + education_years + age + hhincome +
  country_ger + country_swiaut + vignette_order + (1 | rowid)

fit_mira_full <- with(mi_rec, lmerTest::lmer(acceptance ~ (ent_hum + ent_cp) * (status01 + agent_male + outcome01 + transp01 + bias01 + sit_med + sit_job) +
  serialnr + ent_cp:serialnr + gender_male + gender_other + education_years + age + hhincome +
  country_ger + country_swiaut + vignette_order + (1 | rowid)))

fit_mira_red <- with(mi_rec, lmerTest::lmer(acceptance ~ (ent_hum + ent_cp) * (agent_male + outcome01 + transp01 + bias01 + sit_med + sit_job) +
  status01 + serialnr + ent_cp:serialnr + gender_male + gender_other + education_years + age + hhincome +
  country_ger + country_swiaut + vignette_order + (1 | rowid)))

d1_res <- mice::D1(fit_mira_full, fit_mira_red)
lh_res <- car::linearHypothesis(fit_mira_full, c("ent_hum:status01 = 0", "ent_cp:status01 = 0"))
t_b2 <- proc.time()[3] - t0

cat(sprintf("T1-03 D1 + F-wald wall time: %.2f s\n", t_b2))
cat("mice::D1 result:\n")
print(d1_res$result)
cat("car::linearHypothesis (with carEx attached) result:\n")
print(lh_res)
stopifnot(is.finite(lh_res[1, "F"]), is.finite(lh_res[1, "Pr(>F)"]))

# ---------------------------------------------------------------------------
# BLOCKER 3 RECHECK: T1-05 ordinal::clmm with ucminf (nAGQ=10 and F-laplace nAGQ=1)
# ---------------------------------------------------------------------------
cat("\n=== BLOCKER 3: T1-05 ordinal::clmm (ucminf) ===\n")
gh <- lme4::GHrule(21)
gh_wsum <- sum(gh[, "w"])
gh_var  <- sum(gh[, "w"] * gh[, "z"]^2)
cat(sprintf("GHrule(21): sum(w)=%.12f, var=%.12f\n", gh_wsum, gh_var))
stopifnot(abs(gh_wsum - 1) < 1e-8, abs(gh_var - 1) < 1e-8)

prep_ai_clmm <- function(d) {
  da <- d[d$ent_ai == 1, ]
  da$acc_ord <- factor(da$acceptance, levels = 1:7, ordered = TRUE)
  da$age_c <- da$age - mean(da$age)
  da$edu_c <- da$education_years - mean(da$education_years)
  da$inc_c <- (da$hhincome - mean(da$hhincome)) / 1000
  da$rowid_f <- factor(da$rowid)
  da
}

f_clmm <- acc_ord ~ agent_male + serialnr + status_high + outcome_neg + transp_yes + bias_yes +
  sit_med + sit_job + gender_male + gender_other + edu_c + age_c + inc_c +
  country_ger + country_swiaut + vignette_order + (1 | rowid_f)

compute_ame <- function(theta, X, gh_z, gh_w, status_col) {
  alpha <- theta[1:6]
  beta  <- theta[7:22]
  sigma <- exp(theta[23])
  eta_base <- as.numeric(X %*% beta)
  b_stat <- beta[status_col]
  # status_high is 1/2 coded in MI; top = 2, bottom = 1
  eta_lo <- eta_base + (1 - X[, status_col]) * b_stat
  eta_hi <- eta_base + (2 - X[, status_col]) * b_stat

  exp_rating <- function(eta) {
    # Integrate E[Y | eta + sigma*z] over z ~ N(0,1)
    # E[Y] = 1 + sum_{k=1}^6 P(Y > k) = 1 + sum_{k=1}^6 plogis(eta + sigma*z - alpha[k])
    out <- numeric(length(eta))
    for (q in seq_along(gh_z)) {
      lin <- outer(eta + sigma * gh_z[q], alpha, "-")
      out <- out + gh_w[q] * (1 + rowSums(plogis(lin)))
    }
    out
  }
  mean(exp_rating(eta_hi) - exp_rating(eta_lo))
}

run_clmm_check <- function(da, nAGQ_val, label) {
  t0 <- proc.time()[3]
  fit <- ordinal::clmm(
    f_clmm, data = da, link = "logit", threshold = "flexible",
    nAGQ = nAGQ_val, Hess = TRUE,
    control = ordinal::clmm.control(method = "ucminf")
  )
  t_fit <- proc.time()[3] - t0

  info <- summary(fit)$info
  conv <- fit$optRes$convergence
  mg   <- as.numeric(info$max.grad)
  ch   <- as.numeric(info$cond.H)
  V    <- vcov(fit)
  se_all <- sqrt(diag(V))
  inc_thr <- all(diff(fit$alpha) > 0)

  # Parameter vector matching vcov(fit): 6 alpha, 16 beta, 1 log(ST1)
  theta <- c(fit$alpha, fit$beta, log(as.numeric(fit$ST[[1]])))
  stopifnot(length(theta) == 23L, all(dim(V) == c(23L, 23L)))

  X <- model.matrix(delete.response(terms(f_clmm[-3])), data = da)[, -1, drop = FALSE]
  # Note: drop intercept and (1|rowid_f) term cleanly
  X <- model.matrix(~ agent_male + serialnr + status_high + outcome_neg + transp_yes + bias_yes +
                      sit_med + sit_job + gender_male + gender_other + edu_c + age_c + inc_c +
                      country_ger + country_swiaut + vignette_order, data = da)[, -1, drop = FALSE]
  stopifnot(identical(colnames(X), names(fit$beta)))
  status_col <- which(colnames(X) == "status_high")

  t1 <- proc.time()[3]
  ame <- compute_ame(theta, X, gh[, "z"], gh[, "w"], status_col)
  J <- numDeriv::jacobian(compute_ame, theta, X = X, gh_z = gh[, "z"], gh_w = gh[, "w"], status_col = status_col)
  ame_se <- sqrt(as.numeric(J %*% V %*% t(J)))
  t_jac <- proc.time()[3] - t1

  gate_pass <- (conv %in% c(1, 2, 4)) && is.finite(mg) && (mg < 1e-4) &&
               is.finite(ch) && (ch < 1e6) && inc_thr && all(is.finite(se_all))

  cat(sprintf("  %s (nAGQ=%d): fit=%.2fs jac=%.2fs | conv=%d max.grad=%s (num=%.3e) cond.H=%s (num=%.3e) | AME=%.4f (SE=%.4f) | gate=%s\n",
              label, nAGQ_val, t_fit, t_jac, conv, info$max.grad, mg, info$cond.H, ch, ame, ame_se, gate_pass))
  list(ame = ame, se = ame_se, gate_pass = gate_pass, fit_s = t_fit, jac_s = t_jac, n = nrow(da))
}

clmm_s1 <- run_clmm_check(prep_ai_clmm(slices[[1]]), 10L, "Primary slice 1")
clmm_s2 <- run_clmm_check(prep_ai_clmm(slices[[2]]), 10L, "Primary slice 2")
clmm_fb <- run_clmm_check(prep_ai_clmm(slices[[1]]), 1L,  "F-laplace slice 1")

ps_clmm <- mice::pool.scalar(
  Q = c(clmm_s1$ame, clmm_s2$ame),
  U = c(clmm_s1$se^2, clmm_s2$se^2),
  n = clmm_s1$n, k = 23L
)
cat(sprintf("  pool.scalar(k=23) check (2 slices): est=%.4f se=%.4f df=%.1f\n",
            ps_clmm$qbar, sqrt(ps_clmm$t), ps_clmm$df))
stopifnot(clmm_s1$gate_pass, clmm_s2$gate_pass, clmm_fb$gate_pass, is.finite(ps_clmm$df))

# ---------------------------------------------------------------------------
# BLOCKER 4 RECHECK: Completed-fit gates & fallbacks in T1-01, T1-04, T1-07
# ---------------------------------------------------------------------------
cat("\n=== BLOCKER 4: T1-01 completed-fit gates & fallbacks ===\n")
t0 <- proc.time()[3]
d1 <- slices[[1]]
d1$profile <- factor(paste(d1$situation, d1$entity, d1$ant_gender, d1$status_high,
                           d1$outcome_neg, d1$transp_yes, d1$bias_yes, sep = "_"))
f_m1_cr <- update(f_m1, . ~ . + (1 | deck_nr) + (1 | profile))
f_m2_cr <- update(f_m2, . ~ . + (1 | deck_nr) + (1 | profile))
fit_m1_cr <- lmerTest::lmer(f_m1_cr, data = d1)
fit_m2_cr <- lmerTest::lmer(f_m2_cr, data = d1[d1$ent_ai == 1, ])

# Inspect profile factor levels in fitted M1 and M2
cat(sprintf("  M1 crossed fit@flist$profile nlevels = %d, ratings range = [%d, %d]\n",
            nlevels(fit_m1_cr@flist$profile),
            min(table(fit_m1_cr@flist$profile)), max(table(fit_m1_cr@flist$profile))))
cat(sprintf("  M2 crossed fit@flist$profile nlevels = %d, ratings range = [%d, %d]\n",
            nlevels(fit_m2_cr@flist$profile),
            min(table(fit_m2_cr@flist$profile)), max(table(fit_m2_cr@flist$profile))))

# F-singular: drop (1 | deck_nr)
fit_m1_sing <- lmerTest::lmer(update(f_m1, . ~ . + (1 | profile)), data = d1)
s1_tab <- summary(fit_m1_sing)$coefficients
cat(sprintf("  T1-01 F-singular M1 ent_hum: est=%.4f se=%.4f df=%.1f\n",
            s1_tab["ent_hum", "Estimate"], s1_tab["ent_hum", "Std. Error"], s1_tab["ent_hum", "df"]))

# F-cr2: CR2 on anchor fit
cr2_v <- clubSandwich::vcovCR(m1_fits[[1]], cluster = d1$deck_nr, type = "CR2")
cr2_ct <- clubSandwich::coef_test(m1_fits[[1]], vcov = cr2_v, test = "Satterthwaite", coefs = "ent_hum")
cat(sprintf("  T1-01 F-cr2 M1 ent_hum: est=%.4f se=%.4f df=%.2f\n",
            cr2_ct$beta, cr2_ct$SE, cr2_ct$df_Satt))
cat(sprintf("  T1-01 synthetic check wall time: %.2f s\n", proc.time()[3] - t0))

cat("\n=== BLOCKER 4: T1-04 completed-fit rank gate & F-controls ===\n")
t0 <- proc.time()[3]
d1_pos1 <- d1[d1$vignette_order == 1, ]
f_pos1 <- acceptance ~ ent_hum + ent_cp + agent_male + serialnr +
  status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job +
  gender_male + gender_other + education_years + age + hhincome +
  country_ger + country_swiaut
fit_pos1 <- lm(f_pos1, data = d1_pos1)
rank_ok <- (fit_pos1$rank == ncol(model.matrix(fit_pos1))) && !any(is.na(coef(fit_pos1)))
cat(sprintf("  Normal pos-1 lm: rank=%d/%d, rank_ok=%s\n",
            fit_pos1$rank, ncol(model.matrix(fit_pos1)), rank_ok))

# Force rank deficiency (e.g., gender_other all 0 at pos 1)
d1_pos1_rd <- d1_pos1
d1_pos1_rd$gender_other <- 0
fit_pos1_rd <- lm(f_pos1, data = d1_pos1_rd)
rank_ok_rd <- (fit_pos1_rd$rank == ncol(model.matrix(fit_pos1_rd))) && !any(is.na(coef(fit_pos1_rd)))
cat(sprintf("  Rank-deficient pos-1 lm completed: rank=%d/%d, any_NA_coef=%s, rank_ok=%s\n",
            fit_pos1_rd$rank, ncol(model.matrix(fit_pos1_rd)), any(is.na(coef(fit_pos1_rd))), rank_ok_rd))
stopifnot(!rank_ok_rd)

# Trigger F-controls (drop 7 respondent controls) and compute CR2
f_pos1_noc <- acceptance ~ ent_hum + ent_cp + agent_male + serialnr +
  status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job
fit_pos1_fb <- lm(f_pos1_noc, data = d1_pos1_rd)
rank_ok_fb <- (fit_pos1_fb$rank == ncol(model.matrix(fit_pos1_fb))) && !any(is.na(coef(fit_pos1_fb)))
cr2_pos1 <- clubSandwich::vcovCR(fit_pos1_fb, cluster = d1_pos1_rd$deck_nr, type = "CR2")
ct_pos1  <- clubSandwich::coef_test(fit_pos1_fb, vcov = cr2_pos1, test = "Satterthwaite", coefs = "ent_hum")
cat(sprintf("  F-controls refit: rank_ok=%s | ent_hum est=%.4f se=%.4f df=%.2f (%.2f s)\n",
            rank_ok_fb, ct_pos1$beta, ct_pos1$SE, ct_pos1$df_Satt, proc.time()[3] - t0))
stopifnot(rank_ok_fb, is.finite(ct_pos1$SE), ct_pos1$df_Satt > 2)

cat("\n=== BLOCKER 4 & 1: T1-07 flags, straightliner NA handling, timer gate & F-straightline ===\n")
t0 <- proc.time()[3]
compute_t107_flags <- function(obs_df) {
  obs_df$profile <- paste(obs_df$situation, obs_df$entity, obs_df$ant_gender, obs_df$status_high,
                          obs_df$outcome_neg, obs_df$transp_yes, obs_df$bias_yes, sep = "_")
  prof_med <- tapply(obs_df$timer_page_submit, obs_df$profile, median)
  obs_df$rel_speed <- prof_med[obs_df$profile] / obs_df$timer_page_submit
  resp_ids <- sort(unique(obs_df$rowid))
  speeder <- sapply(resp_ids, function(r) median(obs_df$rel_speed[obs_df$rowid == r]) >= 2.0)
  straight <- sapply(resp_ids, function(r) {
    y <- obs_df$acceptance[obs_df$rowid == r]
    sum(!is.na(y)) == 6L && length(unique(y)) == 1L
  })
  ident_timer <- sapply(resp_ids, function(r) {
    tm <- obs_df$timer_page_submit[obs_df$rowid == r]
    length(unique(tm)) == 1L
  })
  list(
    resp_ids = resp_ids,
    speeder_ids = resp_ids[speeder],
    straight_ids = resp_ids[straight],
    union_ids = resp_ids[speeder | straight],
    frac_ident_timer = mean(ident_timer)
  )
}

fl <- compute_t107_flags(obs)
cat(sprintf("  Normal obs flags: speeders=%d, straightliners=%d, union=%d, frac_ident_timer=%.3f\n",
            length(fl$speeder_ids), length(fl$straight_ids), length(fl$union_ids), fl$frac_ident_timer))
cat(sprintf("  Miss-rating resp %d flagged as straightliner? %s (expected FALSE)\n",
            gen$miss_acc_resp, gen$miss_acc_resp %in% fl$straight_ids))
stopifnot(!(gen$miss_acc_resp %in% fl$straight_ids))

# Test failing timer gate: 100% of respondents have constant intro-page timer across 6 rows
obs_const_timer <- obs
resp_const_t <- rlnorm(578, 3.9, 0.75)
obs_const_timer$timer_page_submit <- resp_const_t[obs_const_timer$rowid]
fl_bad <- compute_t107_flags(obs_const_timer)
# Union-exclusion primary fit still completes
d1_union_bad <- d1[!(d1$rowid %in% fl_bad$union_ids), ]
fit_union_bad <- lmerTest::lmer(f_m2, data = d1_union_bad[d1_union_bad$ent_ai == 1, ])
# Timer gate fails on completed fit (>= 0.90) -> F-straightline runs
d1_str_only <- d1[!(d1$rowid %in% fl_bad$straight_ids), ]
fit_str_only <- lmerTest::lmer(f_m2, data = d1_str_only[d1_str_only$ent_ai == 1, ])
cat(sprintf("  Constant-timer test: frac_ident_timer=%.3f (>=0.90 fails timer gate), union_fit_rows=%d (completed), F-straightline_rows=%d (%.2f s)\n",
            fl_bad$frac_ident_timer, nrow(model.frame(fit_union_bad)), nrow(model.frame(fit_str_only)), proc.time()[3] - t0))
stopifnot(fl_bad$frac_ident_timer >= 0.90, is.finite(lme4::fixef(fit_union_bad)["status_high"]),
          is.finite(lme4::fixef(fit_str_only)["status_high"]))

cat("\nALL SYNTHETIC RECHECK TESTS PASSED.\n")
