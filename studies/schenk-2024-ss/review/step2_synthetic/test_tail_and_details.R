#!/usr/bin/env Rscript
# Targeted follow-up: inspect lmer warnings, T1-01 F-opt G-fit, T1-05 clmm
# internals (ST1 parameterization, max.grad, nAGQ=1 timing), T1-06, T1-07, T1-08.

suppressPackageStartupMessages({
  library(tidyverse)
  library(mice)
  library(lme4)
  library(lmerTest)
  library(broom.mixed)
  library(car)
  library(carEx)
  library(mitml)
  library(clubSandwich)
  library(sandwich)
  library(ordinal)
  library(numDeriv)
})

set.seed(20240927)
syn_dir <- file.path("review", "step2_synthetic")
MI_data <- read_rds(file.path(syn_dir, "synthetic_MI.rds"))
MI_data_ai <- filter(MI_data, ent_ai == 1)

slices_m1 <- lapply(1:10, function(i) complete(MI_data, i))
slices_m2 <- lapply(1:10, function(i) complete(MI_data_ai, i))
obs0 <- complete(MI_data, 0)

check_g_fit <- function(fit) {
  opt_code <- fit@optinfo$conv$opt
  msgs <- c(fit@optinfo$conv$lme4$messages, fit@optinfo$warnings)
  non_sing_msgs <- msgs[!grepl("boundary \\(singular\\) fit", msgs, ignore.case = TRUE)]
  rank_ok <- is.null(attr(getME(fit, "X"), "col.dropped"))
  fe <- fixef(fit)
  se <- sqrt(diag(as.matrix(vcov(fit))))
  finite_ok <- all(is.finite(fe)) && all(is.finite(se)) && all(se > 0)
  list(pass = (opt_code == 0) && length(non_sing_msgs) == 0 && rank_ok && finite_ok,
       non_sing_msgs = non_sing_msgs, singular = isSingular(fit))
}

pool_contrast <- function(fits, L, dfcom) {
  Q <- sapply(fits, function(f) as.numeric(crossprod(L, fixef(f))))
  U <- sapply(fits, function(f) as.numeric(t(L) %*% as.matrix(vcov(f)) %*% L))
  p <- mice::pool.scalar(Q = Q, U = U, n = dfcom + 1, k = 1)
  list(qbar = p$qbar, se = sqrt(p$t), df = p$df)
}

f_m1 <- acceptance ~ ent_hum + ent_cp + agent_male + serialnr +
  status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job +
  gender_male + gender_other + education_years + age + hhincome +
  country_ger + country_swiaut + vignette_order + (1 | rowid)

f_m2 <- acceptance ~ agent_male + serialnr +
  status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job +
  gender_male + gender_other + education_years + age + hhincome +
  country_ger + country_swiaut + vignette_order + (1 | rowid)

cat("=== 1. CAPTURE EXACT LMER WARNINGS ===\n")
w_list <- character()
fit1 <- withCallingHandlers(
  lmer(f_m1, data = slices_m1[[1]]),
  warning = function(w) { w_list <<- c(w_list, conditionMessage(w)); invokeRestart("muffleWarning") }
)
cat("Warnings on 1 slice of Anchor M1:\n")
for (w in w_list) cat("  -", w, "\n")

cat("\n=== 2. T1-01 F-OPT G-FIT CHECK ===\n")
add_profile <- function(d) {
  d$profile <- interaction(d$situation, d$entity, d$ant_gender,
                           d$status_high, d$outcome_neg, d$transp_yes, d$bias_yes, drop = TRUE)
  d
}
s1_prof <- lapply(slices_m1, add_profile)
ctrl_opt <- lmerControl(optimizer = "bobyqa", optCtrl = list(maxfun = 2e5))
f_m1_cr <- update(f_m1, . ~ . + (1 | deck_nr) + (1 | profile))
t101_fopt <- suppressWarnings(lapply(s1_prof, function(d) lmer(f_m1_cr, data = d, control = ctrl_opt)))
cat("T1-01 F-opt M1 G-fit all pass:", all(sapply(t101_fopt, function(f) check_g_fit(f)$pass)), "\n")

cat("\n=== 3. T1-05 CLMM INTERNALS, AME, JACOBIAN & F-LAPLACE ===\n")
gh <- as.data.frame(lme4::GHrule(21))
prep_clmm <- function(d) {
  d %>% mutate(
    acc_ord = factor(acceptance, levels = 1:7, ordered = TRUE),
    age_c   = age - mean(age),
    edu_c   = education_years - mean(education_years),
    inc_c   = (hhincome - mean(hhincome)) / 1000,
    rowid_f = factor(rowid)
  )
}
f_clmm <- acc_ord ~ agent_male + serialnr + status_high + outcome_neg +
  transp_yes + bias_yes + sit_med + sit_job +
  gender_male + gender_other + edu_c + age_c + inc_c +
  country_ger + country_swiaut + vignette_order + (1 | rowid_f)

d_clmm_1 <- prep_clmm(slices_m2[[1]])

t0 <- proc.time()[["elapsed"]]
clmm_10 <- ordinal::clmm(f_clmm, data = d_clmm_1, link = "logit",
                         threshold = "flexible", nAGQ = 10, Hess = TRUE)
dt_10 <- proc.time()[["elapsed"]] - t0

t0 <- proc.time()[["elapsed"]]
clmm_1 <- ordinal::clmm(f_clmm, data = d_clmm_1, link = "logit",
                        threshold = "flexible", nAGQ = 1, Hess = TRUE)
dt_1 <- proc.time()[["elapsed"]] - t0

cat(sprintf("clmm nAGQ=10 time: %.3f s | nAGQ=1 (Laplace) time: %.3f s\n", dt_10, dt_1))
cat("clmm_10$ST:\n"); print(clmm_10$ST)
cat("clmm_10$optRes$par (tail 3):\n"); print(tail(clmm_10$optRes$par, 3))
cat("log(ST[[1]]):", log(as.numeric(clmm_10$ST[[1]])), "vs last optRes$par:", tail(clmm_10$optRes$par, 1), "\n")
cat("clmm_10$maxGradient:", clmm_10$maxGradient, "| max(abs(gradient)):", max(abs(clmm_10$gradient)), "\n")
cat("clmm_10$condHess:", clmm_10$condHess, "| summary$info:\n")
print(summary(clmm_10)$info)
cat("clmm_1 (Laplace) summary$info:\n")
print(summary(clmm_1)$info)
cat("clmm_1 optRes$convergence:", clmm_1$optRes$convergence, "| message:", clmm_1$optRes$message, "\n")

# Verify whether ST1 in vcov(clmm) is log(sigma_u) by comparing vcov(clmm_10) to solve(clmm_10$Hessian)
V_clmm <- vcov(clmm_10)
V_invH <- solve(clmm_10$Hessian)
cat("max |vcov(clmm) - solve(Hessian)|:", max(abs(V_clmm - V_invH)), "\n")
cat("clmm_10$beta['status_high']:", clmm_10$beta["status_high"],
    "| SE:", sqrt(V_clmm["status_high", "status_high"]), "\n")

# Compute AME & numDeriv::jacobian on both nAGQ=10 and nAGQ=1
X_ai <- model.matrix(~ agent_male + serialnr + status_high + outcome_neg +
                       transp_yes + bias_yes + sit_med + sit_job +
                       gender_male + gender_other + edu_c + age_c + inc_c +
                       country_ger + country_swiaut + vignette_order, data = d_clmm_1)[, -1, drop = FALSE]
X_top <- X_ai; X_top[, "status_high"] <- 2
X_bot <- X_ai; X_bot[, "status_high"] <- 1

ame_fn <- function(theta) {
  alpha <- theta[1:6]
  beta  <- theta[7:22]
  sd_u  <- exp(theta[23]) # ST1 = log(sigma_u) in ordinal::clmm
  eta_top <- as.numeric(X_top %*% beta)
  eta_bot <- as.numeric(X_bot %*% beta)
  calc_ey <- function(eta) {
    ey <- numeric(length(eta))
    for (q in seq_along(gh$z)) {
      u <- sd_u * gh$z[q]
      p_gt <- 0
      for (k in 1:6) p_gt <- p_gt + plogis(eta + u - alpha[k])
      ey <- ey + gh$w[q] * (1 + p_gt)
    }
    mean(ey)
  }
  calc_ey(eta_top) - calc_ey(eta_bot)
}

t0 <- proc.time()[["elapsed"]]
th10 <- c(clmm_10$alpha, clmm_10$beta, log(as.numeric(clmm_10$ST[[1]])))
ame10 <- ame_fn(th10)
J10 <- numDeriv::jacobian(ame_fn, th10)
se10 <- sqrt(as.numeric(J10 %*% V_clmm %*% t(J10)))
dt_jac <- proc.time()[["elapsed"]] - t0

th1 <- c(clmm_1$alpha, clmm_1$beta, log(as.numeric(clmm_1$ST[[1]])))
ame1 <- ame_fn(th1)
J1 <- numDeriv::jacobian(ame_fn, th1)
se1 <- sqrt(as.numeric(J1 %*% vcov(clmm_1) %*% t(J1)))
cat(sprintf("T1-05 AME (nAGQ=10): %.4f (SE=%.4f) | Jacobian time: %.3f s\n", ame10, se10, dt_jac))
cat(sprintf("T1-05 AME (nAGQ=1) : %.4f (SE=%.4f)\n", ame1, se1))

# Also test clmm with control = clmm.control(method = "ucminf") just to see max.grad behavior!
t0 <- proc.time()[["elapsed"]]
clmm_uc <- ordinal::clmm(f_clmm, data = d_clmm_1, link = "logit",
                         threshold = "flexible", nAGQ = 10, Hess = TRUE,
                         control = ordinal::clmm.control(method = "ucminf"))
dt_uc <- proc.time()[["elapsed"]] - t0
cat(sprintf("clmm nAGQ=10 (ucminf) time: %.3f s | max.grad: %s | cond.H: %s\n",
            dt_uc, summary(clmm_uc)$info$max.grad, summary(clmm_uc)$info$cond.H))

cat("\n=== 4. T1-06: NO RESPONDENT CONTROLS (OBSERVED SLICE) ===\n")
t0 <- proc.time()[["elapsed"]]
d_obs <- obs0 %>% filter(!is.na(acceptance))
d_obs_ai <- d_obs %>% filter(ent_ai == 1)
f1_noc <- lmer(acceptance ~ ent_hum + ent_cp + agent_male + serialnr +
                 status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job +
                 vignette_order + (1 | rowid), data = d_obs)
f2_noc <- lmer(acceptance ~ agent_male + serialnr +
                 status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job +
                 vignette_order + (1 | rowid), data = d_obs_ai)
dt_106 <- proc.time()[["elapsed"]] - t0
cat(sprintf("[TIME] T1-06_M1_M2_observed: %.3f s | M1 n=%d (gate=3467) M2 n=%d | G-fit: %s/%s\n",
            dt_106, nrow(d_obs), nrow(d_obs_ai),
            check_g_fit(f1_noc)$pass, check_g_fit(f2_noc)$pass))
# Also test F-opt on T1-06
t0 <- proc.time()[["elapsed"]]
f1_noc_opt <- lmer(acceptance ~ ent_hum + ent_cp + agent_male + serialnr +
                     status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job +
                     vignette_order + (1 | rowid), data = d_obs, control = ctrl_opt)
f2_noc_opt <- lmer(acceptance ~ agent_male + serialnr +
                     status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job +
                     vignette_order + (1 | rowid), data = d_obs_ai, control = ctrl_opt)
dt_106_opt <- proc.time()[["elapsed"]] - t0
cat(sprintf("[TIME] T1-06_Fopt_M1_M2: %.3f s | G-fit: %s/%s\n",
            dt_106_opt, check_g_fit(f1_noc_opt)$pass, check_g_fit(f2_noc_opt)$pass))
wvar_inc <- sapply(slices_m1, function(d) {
  d %>% group_by(rowid) %>% summarise(v = n_distinct(hhincome) > 1, .groups = "drop") %>% pull(v) %>% sum()
})
wvar_edu <- sapply(slices_m1, function(d) {
  d %>% group_by(rowid) %>% summarise(v = n_distinct(education_years) > 1, .groups = "drop") %>% pull(v) %>% sum()
})
cat("T1-06 within-person varying hhincome/edu per slice:",
    paste(range(wvar_inc), collapse = "-"), "/", paste(range(wvar_edu), collapse = "-"), "\n")

cat("\n=== 5. T1-07: SPEEDERS & STRAIGHTLINERS ===\n")
t0 <- proc.time()[["elapsed"]]
d0 <- add_profile(obs0)
prof_med <- d0 %>% group_by(profile) %>%
  summarise(med_t = median(timer_page_submit, na.rm = TRUE), .groups = "drop")
resp_flags <- d0 %>%
  left_join(prof_med, by = "profile") %>%
  mutate(rel_speed = med_t / timer_page_submit) %>%
  group_by(rowid) %>%
  summarise(
    med_rel_speed = median(rel_speed, na.rm = TRUE),
    speeder = med_rel_speed >= 2.0,
    n_obs_acc = sum(!is.na(acceptance)),
    straightliner_strict6 = (n_obs_acc == 6) && (n_distinct(acceptance, na.rm = TRUE) == 1),
    identical_timer = n_distinct(timer_page_submit) == 1,
    .groups = "drop"
  )
drop_union <- resp_flags$rowid[resp_flags$speeder | resp_flags$straightliner_strict6]
drop_speed <- resp_flags$rowid[resp_flags$speeder]
drop_str   <- resp_flags$rowid[resp_flags$straightliner_strict6]
m1_u <- suppressWarnings(lapply(slices_m1, function(d) lmer(f_m1, data = d %>% filter(!(rowid %in% drop_union)))))
m2_u <- suppressWarnings(lapply(slices_m2, function(d) lmer(f_m2, data = d %>% filter(!(rowid %in% drop_union)))))
dt_107_u <- proc.time()[["elapsed"]] - t0

t0 <- proc.time()[["elapsed"]]
m1_sp <- suppressWarnings(lapply(slices_m1, function(d) lmer(f_m1, data = d %>% filter(!(rowid %in% drop_speed)))))
m2_sp <- suppressWarnings(lapply(slices_m2, function(d) lmer(f_m2, data = d %>% filter(!(rowid %in% drop_speed)))))
m1_st <- suppressWarnings(lapply(slices_m1, function(d) lmer(f_m1, data = d %>% filter(!(rowid %in% drop_str)))))
m2_st <- suppressWarnings(lapply(slices_m2, function(d) lmer(f_m2, data = d %>% filter(!(rowid %in% drop_str)))))
dt_107_sep <- proc.time()[["elapsed"]] - t0
cat(sprintf("[TIME] T1-07_union: %.3f s | T1-07_speed_and_straight_only: %.3f s\n", dt_107_u, dt_107_sep))
cat(sprintf("T1-07 flags: timer_ident=%.1f%% speed=%d straight=%d union=%d | G-fit union: %s/%s\n",
            100 * mean(resp_flags$identical_timer), length(drop_speed), length(drop_str), length(drop_union),
            all(sapply(m1_u, function(f) check_g_fit(f)$pass)),
            all(sapply(m2_u, function(f) check_g_fit(f)$pass))))

cat("\n=== 6. T1-08: ORDERING CONTRASTS ===\n")
t0 <- proc.time()[["elapsed"]]
fit_m1_mira <- suppressWarnings(with(MI_data, lmer(
  acceptance ~ ent_hum + ent_cp + agent_male + serialnr +
    status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job +
    gender_male + gender_other + education_years + age + hhincome +
    country_ger + country_swiaut + vignette_order + (1 | rowid)
)))
fit_m2_mira <- suppressWarnings(with(MI_data_ai, lmer(
  acceptance ~ agent_male + serialnr +
    status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job +
    gender_male + gender_other + education_years + age + hhincome +
    country_ger + country_swiaut + vignette_order + (1 | rowid)
)))
pool_m1 <- pool(fit_m1_mira)
pool_m2 <- pool(fit_m2_mira)
bn1 <- names(fixef(fit_m1_mira$analyses[[1]]))
bn2 <- names(fixef(fit_m2_mira$analyses[[1]]))
mk <- function(bn, vals) {
  v <- setNames(rep(0, length(bn)), bn)
  for (nm in names(vals)) v[nm] <- vals[[nm]]
  v
}
df1 <- pool_m1$pooled$dfcom[1]
df2 <- pool_m2$pooled$dfcom[1]
t108 <- list(
  sc4_ho  = pool_contrast(fit_m1_mira$analyses, mk(bn1, list(ent_hum = 1, outcome_neg = 1)), df1),
  sc4_hb  = pool_contrast(fit_m1_mira$analyses, mk(bn1, list(ent_hum = 1, bias_yes = 1)), df1),
  sc4_h2t = pool_contrast(fit_m1_mira$analyses, mk(bn1, list(ent_hum = 1, transp_yes = -2)), df1),
  sc5_or  = pool_contrast(fit_m2_mira$analyses, mk(bn2, list(outcome_neg = -1, status_high = -1)), df2),
  sc5_br  = pool_contrast(fit_m2_mira$analyses, mk(bn2, list(bias_yes = -1, status_high = -1)), df2),
  sc5_tr  = pool_contrast(fit_m2_mira$analyses, mk(bn2, list(transp_yes = 1, status_high = -1)), df2),
  sc6_sum = pool_contrast(fit_m1_mira$analyses, mk(bn1, list(outcome_neg = -1, bias_yes = -1,
                                                             transp_yes = 1, ent_hum = -1, status_high = -1)), df1)
)
dt_108 <- proc.time()[["elapsed"]] - t0
cat(sprintf("[TIME] T1-08_anchor_and_7_contrasts: %.3f s\n", dt_108))
for (nm in names(t108)) {
  x <- t108[[nm]]
  cat(sprintf("  %-10s: est=%+.3f se=%.3f df=%.1f\n", nm, x$qbar, x$se, x$df))
}
