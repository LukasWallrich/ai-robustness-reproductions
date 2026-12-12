#!/usr/bin/env Rscript
# Edge-case verification of gates, fallbacks, metafor test='adhoc', and glmmTMB singular behavior.
suppressPackageStartupMessages({
  library(metafor)
  library(lme4)
  library(glmmTMB)
  library(MASS)
  library(readxl)
})

cat("=== 1. metafor::rma.uni(method='EE', test='adhoc') vs closed-form V_KH ===\n")
# Case A: Q/(k-1) > 1 (heterogeneous)
yi_het <- c(-0.90, -0.80, -0.35, -0.55, -0.30)
vi_het <- c(0.04, 0.04, 0.06, 0.015, 0.008)
fit_het <- suppressWarnings(metafor::rma.uni(yi = yi_het, vi = vi_het, method = "EE", test = "adhoc"))
a_het <- 1 / vi_het
ybar_het <- sum(a_het * yi_het) / sum(a_het)
V_A_het <- 1 / sum(a_het)
V_emp_het <- sum(a_het * (yi_het - ybar_het)^2) / (4 * sum(a_het))
V_KH_het <- max(V_A_het, V_emp_het)
cat(sprintf("Heterogeneous (Q/4=%.4f): closed_se=%.8f, metafor_se=%.8f, diff_se=%.2e, diff_ci=%.2e\n",
            V_emp_het / V_A_het, sqrt(V_KH_het), as.numeric(fit_het$se),
            abs(sqrt(V_KH_het) - as.numeric(fit_het$se)),
            max(abs(c(ybar_het - qt(0.975, 4) * sqrt(V_KH_het), ybar_het + qt(0.975, 4) * sqrt(V_KH_het)) - c(fit_het$ci.lb, fit_het$ci.ub)))))

# Case B: Q/(k-1) < 1 (homogeneous / underdispersed — truncation must kick in!)
yi_hom <- c(-0.25, -0.24, -0.26, -0.25, -0.24)
vi_hom <- c(0.04, 0.04, 0.06, 0.015, 0.008)
fit_hom_adhoc <- suppressWarnings(metafor::rma.uni(yi = yi_hom, vi = vi_hom, method = "EE", test = "adhoc"))
fit_hom_knha  <- suppressWarnings(metafor::rma.uni(yi = yi_hom, vi = vi_hom, method = "EE", test = "knha"))
a_hom <- 1 / vi_hom
ybar_hom <- sum(a_hom * yi_hom) / sum(a_hom)
V_A_hom <- 1 / sum(a_hom)
V_emp_hom <- sum(a_hom * (yi_hom - ybar_hom)^2) / (4 * sum(a_hom))
V_KH_hom <- max(V_A_hom, V_emp_hom)
cat(sprintf("Homogeneous (Q/4=%.4f): closed_se=%.8f, metafor_adhoc_se=%.8f, metafor_knha_se=%.8f, diff_adhoc=%.2e, diff_knha=%.2e\n",
            V_emp_hom / V_A_hom, sqrt(V_KH_hom),
            as.numeric(fit_hom_adhoc$se), as.numeric(fit_hom_knha$se),
            abs(sqrt(V_KH_hom) - as.numeric(fit_hom_adhoc$se)),
            abs(sqrt(V_KH_hom) - as.numeric(fit_hom_knha$se))))

# Also check if metafor's test="adhoc" uses truncation or something else in metafor 5.0-1!
cat("metafor fit_hom_adhoc$test =", fit_hom_adhoc$test, "| fit_hom_adhoc$ddf =", fit_hom_adhoc$ddf, "\n")
cat("metafor fit_het$test =", fit_het$test, "| fit_het$ddf =", fit_het$ddf, "\n")

cat("\n=== 2. T1-08: lme4::lmer vs glmmTMB::glmmTMB on within-study standardised (singular) data ===\n")
set.seed(123)
n_vec <- c(68, 258, 518)
s35 <- do.call(rbind, lapply(1:3, function(i) {
  n <- n_vec[i]
  cond <- factor(rep(1:3, length.out = n))
  y_raw <- 10 + c(0, -1.2, -2.5)[as.integer(cond)] + rnorm(n, 0, 7)
  z <- (y_raw - mean(y_raw)) / sd(y_raw)
  data.frame(study = factor(i + 2), cond = cond, z = z, y_raw = y_raw)
}))

fit_lme <- lme4::lmer(z ~ cond + (1 | study), data = s35, REML = FALSE)
cat("lme4 singular:", lme4::isSingular(fit_lme), "| VarCorr:", as.numeric(VarCorr(fit_lme)$study), "\n")
tmb_warns <- character(0)
fit_tmb <- withCallingHandlers(
  glmmTMB::glmmTMB(z ~ cond + (1 | study), data = s35, REML = FALSE),
  warning = function(w) { tmb_warns <<- c(tmb_warns, conditionMessage(w)); invokeRestart("muffleWarning") }
)
cat("glmmTMB conv:", fit_tmb$fit$convergence, "| pdHess:", fit_tmb$sdr$pdHess,
    "| warns:", if (length(tmb_warns)) paste(tmb_warns, collapse = "; ") else "none", "\n")
cat("glmmTMB fixef:", paste(round(glmmTMB::fixef(fit_tmb)$cond, 6), collapse = ", "), "\n")
cat("lme4    fixef:", paste(round(lme4::fixef(fit_lme), 6), collapse = ", "), "\n")
cat("max |fixef diff|:", max(abs(glmmTMB::fixef(fit_tmb)$cond - lme4::fixef(fit_lme))), "\n")
V_lme <- as.matrix(vcov(fit_lme))
V_tmb <- as.matrix(vcov(fit_tmb)$cond)
cat("glmmTMB vcov finite:", all(is.finite(V_tmb)), "| max |se diff|:",
    max(abs(sqrt(diag(V_tmb)) - sqrt(diag(V_lme)))), "\n")
print(summary(fit_tmb)$coefficients$cond)

cat("\n=== 3. T1-08: non-singular unstandardised data (study variance > 0) ===\n")
s35$y_shift <- s35$y_raw + c(4, 0, -1)[as.integer(s35$study)]
fit_lme_ns <- lme4::lmer(y_shift ~ cond + (1 | study), data = s35, REML = FALSE)
tmb_warns_ns <- character(0)
fit_tmb_ns <- withCallingHandlers(
  glmmTMB::glmmTMB(y_shift ~ cond + (1 | study), data = s35, REML = FALSE),
  warning = function(w) { tmb_warns_ns <<- c(tmb_warns_ns, conditionMessage(w)); invokeRestart("muffleWarning") }
)
cat("non-singular lme4 singular:", lme4::isSingular(fit_lme_ns),
    "| glmmTMB pdHess:", fit_tmb_ns$sdr$pdHess,
    "| warns:", if (length(tmb_warns_ns)) paste(tmb_warns_ns, collapse = "; ") else "none",
    "| max |fe diff|:", max(abs(glmmTMB::fixef(fit_tmb_ns)$cond - lme4::fixef(fit_lme_ns))),
    "| max |se diff|:", max(abs(sqrt(diag(as.matrix(vcov(fit_tmb_ns)$cond))) - sqrt(diag(as.matrix(vcov(fit_lme_ns)))))), "\n")

cat("\n=== 4. T1-06 collinearity gate failure test ===\n")
x1 <- rnorm(100)
x2 <- 0.98 * x1 + 0.1 * rnorm(100)
cat("High collinearity |r| =", abs(cor(x1, x2)), "-> gate (<0.95) pass:", abs(cor(x1, x2)) < 0.95, "\n")

cat("\n=== 5. T1-04 Fieller edge cases ===\n")
fieller_set <- function(I0, T0, VI, VT, CIT, z = 1.959964) {
  z2 <- z^2
  A <- T0^2 - z2 * VT
  B <- -2 * (I0 * T0 - z2 * CIT)
  C <- I0^2 - z2 * VI
  disc <- B^2 - 4 * A * C
  if (abs(A) < 1e-12) {
    if (abs(B) < 1e-12) return(if (C <= 0) list(type = "unbounded_all_reals") else list(type = "empty"))
    root <- -C / B
    return(if (B > 0) list(type = "half_line_le", bound = 100 * root) else list(type = "half_line_ge", bound = 100 * root))
  }
  if (A > 0 && disc >= 0) {
    roots <- sort((-B + c(-1, 1) * sqrt(disc)) / (2 * A))
    list(type = "bounded", interval = 100 * roots)
  } else if (A < 0 && disc >= 0) {
    roots <- sort((-B + c(-1, 1) * sqrt(disc)) / (2 * A))
    list(type = "disconnected", excluded = 100 * roots)
  } else if (A < 0 && disc < 0) {
    list(type = "unbounded_all_reals")
  } else {
    list(type = "empty")
  }
}
cat("Bounded:     ", fieller_set(-0.19, -0.45, 0.04^2, 0.08^2, 0.001)$type, "\n")
cat("Disconnected:", fieller_set(-0.15, -0.10, 0.03^2, 0.08^2, 0.0005)$type, "\n")
cat("Unbounded:   ", fieller_set(-0.02, -0.02, 0.05^2, 0.08^2, 0.0005)$type, "\n")
