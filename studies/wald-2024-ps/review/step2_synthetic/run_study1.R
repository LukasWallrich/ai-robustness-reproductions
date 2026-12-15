#!/usr/bin/env Rscript
# Synthetic executability audit for Study 1 (Anchor, T1-01, T1-02, T1-03, T1-04)
# Runs every locked specification, gate, reported cell, and fallback on small synthetic data
# generated solely from dossier/schema_summary.md and dossier/code_static/study1_code.Rmd.

suppressPackageStartupMessages({
  library(dplyr)
  library(readr)
  library(stringr)
  library(plyr)
  library(miceadds)
  library(sandwich)
  library(clubSandwich)
  library(splines)
  library(marginaleffects)
  library(car)
  library(psych)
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
  res
}

# ==============================================================================
# 0. Inspect pinned package internals (miceadds::glm.cluster, sandwich::vcovCL)
# ==============================================================================
cat("=== Package internals ===\n")
cat("miceadds::glm.cluster body:\n")
print(body(miceadds::glm.cluster))
cat("sandwich::vcovCL formals:\n")
print(formals(sandwich::vcovCL))

# ==============================================================================
# 1. Generate synthetic Study 1 cleaned panel matching schema_summary.md
#    N = 2500 (approx 1/10 of 25,646), 50 states, ~620 Name clusters with 2 homonyms
# ==============================================================================
set.seed(20261215)
states <- sprintf("State%02d", 1:50)
n_people <- 620
n_homonyms <- 2
people_state <- rep(states, length.out = n_people)
people_name <- sprintf("Person%04d", 1:n_people)
# Introduce 2 cross-state homonyms (same Name, different State -> NameState > Name)
people_name[n_people - 1] <- people_name[1]
people_name[n_people] <- people_name[2]
people_namestate <- paste(people_name, people_state)
people_gender <- rbinom(n_people, 1, 0.12) # slightly higher than 7% so synthetic has plenty of female events
people_office <- sample(c("House", "LtGov", "AG", "SecState"), n_people, replace = TRUE,
                        prob = c(0.65, 0.11, 0.11, 0.13))
people_start_yr <- sample(1920:2005, n_people, replace = TRUE)
# Men reach up to 60 yrs, women up to 36 yrs
people_len <- ifelse(people_gender == 1,
                     sample(1:18, n_people, replace = TRUE),
                     sample(1:25, n_people, replace = TRUE))
# Guarantee max male = 60 and max female = 36 in synthetic data
people_len[which(people_gender == 0)[1]] <- 60
people_len[which(people_gender == 1)[1]] <- 36

rows_list <- vector("list", n_people)
for (i in seq_len(n_people)) {
  L <- people_len[i]
  # Sample ~4-5 election opportunities per person (keep full span for max-tenure reps)
  if (i == which(people_gender == 0)[1]) {
    exps <- sort(unique(c(1:10, seq(12, 60, by = 4), 60)))
  } else if (i == which(people_gender == 1)[1]) {
    exps <- sort(unique(c(1:10, seq(12, 36, by = 4), 36)))
  } else {
    n_obs <- min(L, sample(1:8, 1))
    exps <- sort(sample(1:L, n_obs))
  }
  yrs <- pmin(2016L, people_start_yr[i] + exps - 1L)
  # Ensure unique Year per person
  keep <- !duplicated(yrs)
  exps <- exps[keep]
  yrs <- yrs[keep]
  off <- people_office[i]
  rows_list[[i]] <- data.frame(
    Name = people_name[i],
    State = people_state[i],
    NameState = people_namestate[i],
    Gender = people_gender[i],
    isMinority = ifelse(off == "House", rbinom(length(exps), 1, 0.08), 0L),
    Year = yrs,
    isHouse = as.integer(off == "House"),
    isLtGov = as.integer(off == "LtGov"),
    isAG = as.integer(off == "AG"),
    isSecState = as.integer(off == "SecState"),
    WasHouse = as.integer(off != "House" & runif(length(exps)) < 0.05),
    WasLtGov = as.integer(off != "LtGov" & runif(length(exps)) < 0.05),
    WasAG = as.integer(off != "AG" & runif(length(exps)) < 0.05),
    WasSecState = as.integer(off != "SecState" & runif(length(exps)) < 0.05),
    TotalYearsServiceNoEBLD = exps,
    TotalYearsServiceNoEBLD_sq = exps^2,
    even1odd0 = as.integer(yrs %% 2 == 0),
    SenEvent = rbinom(length(exps), 1, 0.75),
    TotalIncumbents = sample(0:3, length(exps), replace = TRUE, prob = c(0.24, 0.50, 0.25, 0.01)),
    NumberOpportunities = sample(1:4, length(exps), replace = TRUE, prob = c(0.56, 0.40, 0.038, 0.002)),
    PriorRuns = 0L,
    stringsAsFactors = FALSE
  )
}
d1 <- dplyr::bind_rows(rows_list)
# Force ~93% even years like schema
odd_idx <- which(d1$even1odd0 == 0)
if (length(odd_idx) > 0.1 * nrow(d1)) {
  flip_idx <- sample(odd_idx, round(0.8 * length(odd_idx)))
  # adjust year to even if not duplicating NameState+Year
  for (idx in flip_idx) {
    cand_yr <- if (d1$Year[idx] < 2016) d1$Year[idx] + 1L else d1$Year[idx] - 1L
    if (!any(d1$NameState == d1$NameState[idx] & d1$Year == cand_yr)) {
      d1$Year[idx] <- cand_yr
      d1$even1odd0[idx] <- 1L
    }
  }
}

# Generate realistic cloglog outcome with female early gap & positive F*E slope
state_eff <- setNames(rnorm(50, 0, 0.3), states)
eta <- -2.8 - 1.2 * d1$Gender + 0.04 * d1$TotalYearsServiceNoEBLD - 0.0015 * d1$TotalYearsServiceNoEBLD_sq +
  0.22 * d1$Gender * d1$TotalYearsServiceNoEBLD - 0.009 * d1$Gender * d1$TotalYearsServiceNoEBLD_sq +
  0.3 * d1$isLtGov + 0.2 * d1$isAG + 0.1 * d1$isSecState +
  0.2 * d1$SenEvent - 0.3 * d1$TotalIncumbents + 0.2 * d1$NumberOpportunities +
  0.005 * (d1$Year - 1970) + state_eff[d1$State]
p_run <- 1 - exp(-exp(eta))
d1$WasCandidateEither <- rbinom(nrow(d1), 1, p_run)
# Ensure no woman runs after year 20 (matching paper p. 6)
d1$WasCandidateEither[d1$Gender == 1 & d1$TotalYearsServiceNoEBLD > 20] <- 0L
# Ensure every state has at least one event so synthetic data tests non-separated state FEs
for (st in states) {
  st_rows <- which(d1$State == st)
  if (sum(d1$WasCandidateEither[st_rows]) == 0) {
    d1$WasCandidateEither[st_rows[1]] <- 1L
  }
}

cat(sprintf("\nSynthetic Study 1 panel: N=%d, Name=%d, NameState=%d, States=%d, Events=%d (Female events=%d)\n",
            nrow(d1), length(unique(d1$Name)), length(unique(d1$NameState)),
            length(unique(d1$State)), sum(d1$WasCandidateEither),
            sum(d1$WasCandidateEither[d1$Gender == 1])))

# ==============================================================================
# 2. Study 1 Anchor (Model 1)
# ==============================================================================
f_anchor <- WasCandidateEither ~ Gender * TotalYearsServiceNoEBLD_sq +
  Gender * TotalYearsServiceNoEBLD +
  isLtGov + isAG + isSecState +
  WasHouse + WasLtGov + WasAG + WasSecState + SenEvent +
  TotalIncumbents + NumberOpportunities + Year + as.factor(State)

res_anchor <- record_time("S1_anchor_glm_cluster", {
  m <- miceadds::glm.cluster(f_anchor, cluster = "Name", data = d1,
                             family = binomial(link = "cloglog"))
  cn <- names(coef(m))
  cat("  Total coefs:", length(cn), "| pos 65:", cn[65], "| pos 66:", cn[66], "\n")
  cat("  Converged:", m$glm_res$converged, "| iters:", m$glm_res$iter, "\n")
  f_hat <- coef(m)["Gender"]
  g_hat <- coef(m)["Gender:TotalYearsServiceNoEBLD"]
  h_hat <- coef(m)["Gender:TotalYearsServiceNoEBLD_sq"]
  V <- vcov(m)
  se_g <- sqrt(V["Gender:TotalYearsServiceNoEBLD", "Gender:TotalYearsServiceNoEBLD"])
  se_h <- sqrt(V["Gender:TotalYearsServiceNoEBLD_sq", "Gender:TotalYearsServiceNoEBLD_sq"])
  cov_gh <- V["Gender:TotalYearsServiceNoEBLD", "Gender:TotalYearsServiceNoEBLD_sq"]
  derivs <- sapply(1:20, function(e) {
    est <- g_hat + 2 * e * h_hat
    se <- sqrt(se_g^2 + (2 * e)^2 * se_h^2 + 4 * e * cov_gh)
    tcrit <- qt(0.975, nrow(d1) - 1)
    c(est = unname(est), lo = unname(est - tcrit * se), hi = unname(est + tcrit * se))
  })
  list(m = m, f = f_hat, g = g_hat, h = h_hat, y1_gap = -(f_hat + g_hat + h_hat), derivs = derivs)
})

# ==============================================================================
# 3. T1-01: Office-specific experience curves + reported cells + Fallback F1
# ==============================================================================
f_t101 <- update(f_anchor, . ~ . + (isLtGov + isAG + isSecState):(TotalYearsServiceNoEBLD + TotalYearsServiceNoEBLD_sq))

res_t101 <- record_time("T1-01_primary", {
  stopifnot(all(d1$isHouse + d1$isLtGov + d1$isAG + d1$isSecState == 1L))
  m <- miceadds::glm.cluster(f_t101, cluster = "Name", data = d1,
                             family = binomial(link = "cloglog"))
  b <- coef(m)
  V <- vcov(m)
  focal <- c("Gender", "Gender:TotalYearsServiceNoEBLD", "Gender:TotalYearsServiceNoEBLD_sq")
  added <- grep("^(isLtGov|isAG|isSecState):TotalYearsServiceNoEBLD", names(b), value = TRUE)
  stopifnot(m$glm_res$converged, length(added) == 6L,
            all(!is.na(b[c(focal, added)])),
            all(abs(b[focal]) < 15),
            all(sqrt(diag(V)[focal]) < 10),
            all(eigen(V[focal, focal], symmetric = TRUE)$values > 0))
  m
})

# Test Fallback F1: maxit = 100 in miceadds::glm.cluster!
res_t101_f1_direct <- record_time("T1-01_F1_maxit_arg", {
  miceadds::glm.cluster(f_t101, cluster = "Name", data = d1,
                        family = binomial(link = "cloglog"), maxit = 100)
})
res_t101_f1_ctrl <- record_time("T1-01_F1_control_arg", {
  miceadds::glm.cluster(f_t101, cluster = "Name", data = d1,
                        family = binomial(link = "cloglog"),
                        control = glm.control(maxit = 100))
})

# Test deliberate non-convergence trigger (maxit = 1)
res_t101_nonconv <- record_time("T1-01_trigger_nonconv", {
  m1 <- suppressWarnings(miceadds::glm.cluster(f_t101, cluster = "Name", data = d1,
                                               family = binomial(link = "cloglog"),
                                               control = glm.control(maxit = 1)))
  cat("  maxit=1 converged flag:", m1$glm_res$converged, "\n")
  m1
})

# Reported cells of T1-01
d1$Year_c <- d1$Year - mean(d1$Year)
res_t101_rep <- record_time("T1-01_reported_cells", {
  f_cum <- update(f_t101, . ~ . - Year + Year_c + Year_c:(TotalYearsServiceNoEBLD + TotalYearsServiceNoEBLD_sq))
  m_cum <- miceadds::glm.cluster(f_cum, cluster = "Name", data = d1, family = binomial(link = "cloglog"))
  f_gxy <- update(f_anchor, . ~ . - Year + Year_c + Gender:Year_c)
  m_gxy <- miceadds::glm.cluster(f_gxy, cluster = "Name", data = d1, family = binomial(link = "cloglog"))
  d_house <- d1[d1$isHouse == 1, ]
  f_h_norace <- WasCandidateEither ~ Gender * TotalYearsServiceNoEBLD_sq + Gender * TotalYearsServiceNoEBLD +
    WasLtGov + WasAG + WasSecState + SenEvent + TotalIncumbents + NumberOpportunities + Year + as.factor(State)
  m_hnr <- miceadds::glm.cluster(f_h_norace, cluster = "Name", data = d_house, family = binomial(link = "cloglog"))
  m_hwr <- miceadds::glm.cluster(update(f_h_norace, . ~ . + isMinority), cluster = "Name", data = d_house,
                                 family = binomial(link = "cloglog"))
  list(cum = m_cum$glm_res$converged, gxy = m_gxy$glm_res$converged,
       hnr = m_hnr$glm_res$converged, hwr = m_hwr$glm_res$converged)
})

# ==============================================================================
# 4. T1-02: Dependence beyond person (State CR2 + Satterthwaite, Fallback F1 CR1, reported cells)
# ==============================================================================
fit_glm <- glm(f_anchor, data = d1, family = binomial(link = "cloglog"))
stopifnot(max(abs(coef(fit_glm) - coef(res_anchor$value$m))) < 1e-10)

res_t102_cr2 <- record_time("T1-02_primary_State_CR2", {
  V_cr2 <- clubSandwich::vcovCR(fit_glm, cluster = d1$State, type = "CR2")
  ct <- clubSandwich::coef_test(fit_glm, vcov = V_cr2, test = "Satterthwaite")
  ci <- clubSandwich::conf_int(fit_glm, vcov = V_cr2, test = "Satterthwaite")
  focal <- c("Gender", "Gender:TotalYearsServiceNoEBLD")
  v_focal <- diag(V_cr2)[focal]
  cat("  CR2 focal SEs:", paste(round(sqrt(v_focal), 4), collapse = ", "), "\n")
  cat("  Satterthwaite df:", paste(round(ct[focal, "df_Satt"], 2), collapse = ", "), "\n")
  stopifnot(all(is.finite(v_focal) & v_focal > 0))
  list(V = V_cr2, ct = ct, ci = ci)
})

res_t102_f1 <- record_time("T1-02_F1_State_CR1_t49", {
  V_cr1 <- clubSandwich::vcovCR(fit_glm, cluster = d1$State, type = "CR1")
  focal <- c("Gender", "Gender:TotalYearsServiceNoEBLD")
  se_cr1 <- sqrt(diag(V_cr1)[focal])
  t49 <- qt(0.975, 49)
  ci_cr1 <- cbind(coef(fit_glm)[focal] - t49 * se_cr1, coef(fit_glm)[focal] + t49 * se_cr1)
  cat("  CR1 focal SEs:", paste(round(se_cr1, 4), collapse = ", "), "\n")
  list(V = V_cr1, ci = ci_cr1)
})

d1$StateYear <- paste(d1$State, d1$Year, sep = "_")
res_t102_rep <- record_time("T1-02_reported_covs", {
  m_st <- miceadds::glm.cluster(f_anchor, cluster = "State", data = d1, family = binomial(link = "cloglog"))
  V_2w <- sandwich::vcovCL(fit_glm, cluster = ~ NameState + StateYear)
  V_ns <- sandwich::vcovCL(fit_glm, cluster = ~ NameState)
  V_hc3 <- sandwich::vcovCL(fit_glm, cluster = ~ Name, type = "HC3")
  # Check TA1 diff SEs under each
  check_ta1 <- function(V) {
    v1 <- V["Gender:TotalYearsServiceNoEBLD", "Gender:TotalYearsServiceNoEBLD"]
    v2 <- V["Gender:TotalYearsServiceNoEBLD_sq", "Gender:TotalYearsServiceNoEBLD_sq"]
    c12 <- V["Gender:TotalYearsServiceNoEBLD", "Gender:TotalYearsServiceNoEBLD_sq"]
    sapply(1:20, function(e) sqrt(v1 + (2 * e)^2 * v2 + 4 * e * c12))
  }
  list(st = check_ta1(vcov(m_st))[1], tw = check_ta1(V_2w)[1],
       ns = check_ta1(V_ns)[1], hc3 = check_ta1(V_hc3)[1])
})

# Leave-one-runner-out (sample 5 female runners on synthetic)
fem_runners <- unique(d1$Name[d1$Gender == 1 & d1$WasCandidateEither == 1])
res_t102_loro <- record_time("T1-02_LORO_5_runners", {
  runners_sub <- head(fem_runners, 5)
  out <- sapply(runners_sub, function(nm) {
    m_sub <- miceadds::glm.cluster(f_anchor, cluster = "Name", data = d1[d1$Name != nm, ],
                                   family = binomial(link = "cloglog"))
    c(g = unname(coef(m_sub)["Gender:TotalYearsServiceNoEBLD"]),
      se = unname(sqrt(vcov(m_sub)["Gender:TotalYearsServiceNoEBLD", "Gender:TotalYearsServiceNoEBLD"])))
  })
  cat("  Total synthetic female runners:", length(fem_runners), "| ran:", length(runners_sub), "\n")
  out
})

# ==============================================================================
# 5. T1-03: Probability-scale AME, Spline (df=4 + F1 df=3), E<=20, Even+FE
# ==============================================================================
# Analytic cloglog AME + delta method helper
cloglog_ame_GS <- function(fit, V, dat, grid_e = 1:10, atmeans = FALSE) {
  # Construct counterfactual data for each (Gender, e)
  tt <- delete.response(terms(fit))
  b <- coef(fit)
  ok <- !is.na(b)
  b_ok <- b[ok]
  V_ok <- V[ok, ok, drop = FALSE]
  if (atmeans) {
    # Build model matrix at sample means of all non-focal columns (Stata atmeans)
    X_obs <- model.matrix(tt, data = dat)
    x_bar <- colMeans(X_obs)
    # Replace focal columns for each (g, e)
    # To work cleanly with any formula, evaluate via a 1-row mean template for numeric/dummy
    # Here we average model matrix rows where non-focal cols are set to their column means
    # Actually: build counterfactual rows by modifying Gender and E, E_sq on dat, or on X_obs
    # For Model 1: Gender, E, E^2, Gender:E, Gender:E^2 are the only columns depending on (Gender, E)
    get_P_grad <- function(g_val, e_val) {
      x <- x_bar
      x["Gender"] <- g_val
      x["TotalYearsServiceNoEBLD"] <- e_val
      x["TotalYearsServiceNoEBLD_sq"] <- e_val^2
      x["Gender:TotalYearsServiceNoEBLD"] <- g_val * e_val
      x["Gender:TotalYearsServiceNoEBLD_sq"] <- g_val * e_val^2
      x_ok <- x[ok]
      eta <- sum(x_ok * b_ok)
      p <- 1 - exp(-exp(eta))
      dp_deta <- exp(eta - exp(eta))
      list(p = p, grad = dp_deta * x_ok)
    }
  } else {
    get_P_grad <- function(g_val, e_val) {
      nd <- dat
      nd$Gender <- g_val
      nd$TotalYearsServiceNoEBLD <- e_val
      nd$TotalYearsServiceNoEBLD_sq <- e_val^2
      X <- model.matrix(tt, data = nd)[, ok, drop = FALSE]
      eta <- as.vector(X %*% b_ok)
      p <- 1 - exp(-exp(eta))
      dp_deta <- exp(eta - exp(eta))
      grad <- as.vector(crossprod(dp_deta, X)) / nrow(X)
      list(p = mean(p), grad = grad)
    }
  }
  # Gap G: avg over e=1..5 of P(M, e) - P(F, e)
  g_p <- 0; g_grad <- rep(0, length(b_ok))
  for (e in 1:5) {
    pm <- get_P_grad(0, e); pf <- get_P_grad(1, e)
    g_p <- g_p + (pm$p - pf$p) / 5
    g_grad <- g_grad + (pm$grad - pf$grad) / 5
  }
  g_se <- sqrt(as.numeric(crossprod(g_grad, V_ok %*% g_grad)))
  # Slope S: (1/9) * [(P(F,10) - P(M,10)) - (P(F,1) - P(M,1))]
  pf10 <- get_P_grad(1, 10); pm10 <- get_P_grad(0, 10)
  pf1 <- get_P_grad(1, 1); pm1 <- get_P_grad(0, 1)
  s_p <- ((pf10$p - pm10$p) - (pf1$p - pm1$p)) / 9
  s_grad <- ((pf10$grad - pm10$grad) - (pf1$grad - pm1$grad)) / 9
  s_se <- sqrt(as.numeric(crossprod(s_grad, V_ok %*% s_grad)))
  list(G = c(est = g_p, se = g_se), S = c(est = s_p, se = s_se))
}

V_stata <- sandwich::vcovCL(fit_glm, cluster = ~ Name, type = "HC0", cadjust = TRUE)

res_t103_i <- record_time("T1-03_cell_i_M1_atmeans_vs_AME", {
  atmeans_res <- cloglog_ame_GS(fit_glm, V_stata, d1, atmeans = TRUE)
  ame_res <- cloglog_ame_GS(fit_glm, V_stata, d1, atmeans = FALSE)
  # Cross-check with marginaleffects::avg_predictions on e=1 (Male and Female)
  nd_m1 <- d1; nd_m1$Gender <- 0; nd_m1$TotalYearsServiceNoEBLD <- 1; nd_m1$TotalYearsServiceNoEBLD_sq <- 1
  nd_f1 <- d1; nd_f1$Gender <- 1; nd_f1$TotalYearsServiceNoEBLD <- 1; nd_f1$TotalYearsServiceNoEBLD_sq <- 1
  me_m1 <- marginaleffects::avg_predictions(fit_glm, newdata = nd_m1, vcov = V_stata)
  me_f1 <- marginaleffects::avg_predictions(fit_glm, newdata = nd_f1, vcov = V_stata)
  # Compare gap at e=1: analytic vs marginaleffects
  tt <- delete.response(terms(fit_glm))
  Xm <- model.matrix(tt, nd_m1); Xf <- model.matrix(tt, nd_f1)
  b <- coef(fit_glm)
  etam <- as.vector(Xm %*% b); etaf <- as.vector(Xf %*% b)
  pm <- mean(1 - exp(-exp(etam))); pf <- mean(1 - exp(-exp(etaf)))
  gm <- as.vector(crossprod(exp(etam - exp(etam)), Xm)) / nrow(Xm)
  gf <- as.vector(crossprod(exp(etaf - exp(etaf)), Xf)) / nrow(Xf)
  se_m <- sqrt(as.numeric(crossprod(gm, V_stata %*% gm)))
  se_f <- sqrt(as.numeric(crossprod(gf, V_stata %*% gf)))
  rel_diff_est <- max(abs(pm - me_m1$estimate) / abs(pm), abs(pf - me_f1$estimate) / abs(pf))
  rel_diff_se <- max(abs(se_m - me_m1$std.error) / se_m, abs(se_f - me_f1$std.error) / se_f)
  cat(sprintf("  marginaleffects cross-check rel diff: est=%.2e, se=%.2e\n", rel_diff_est, rel_diff_se))
  stopifnot(rel_diff_est < 1e-6, rel_diff_se < 1e-6)
  list(atmeans = atmeans_res, ame = ame_res)
})

# Cell (ii): Natural spline df=4 + joint Wald test + Fallback F1 df=3
f_spline4 <- WasCandidateEither ~ Gender * splines::ns(TotalYearsServiceNoEBLD, df = 4) +
  isLtGov + isAG + isSecState + WasHouse + WasLtGov + WasAG + WasSecState +
  SenEvent + TotalIncumbents + NumberOpportunities + Year + as.factor(State)

res_t103_ii <- record_time("T1-03_cell_ii_spline_df4", {
  fit_sp4 <- glm(f_spline4, data = d1, family = binomial(link = "cloglog"))
  V_sp4 <- sandwich::vcovCL(fit_sp4, cluster = ~ Name, type = "HC0", cadjust = TRUE)
  sp_terms <- grep("ns\\(", names(coef(fit_sp4)), value = TRUE)
  stopifnot(fit_sp4$converged, all(!is.na(coef(fit_sp4)[sp_terms])),
            all(sqrt(diag(V_sp4)[sp_terms]) < 10))
  out <- cloglog_ame_GS(fit_sp4, V_sp4, d1, atmeans = FALSE)
  # Joint Wald test of Gender:ns(...) terms
  int_terms <- grep("^Gender:splines::ns", names(coef(fit_sp4)), value = TRUE)
  lh <- car::linearHypothesis(fit_sp4, int_terms, vcov. = V_sp4, test = "Chisq")
  cat("  Spline df=4 int terms:", length(int_terms), "| Wald p:", round(lh$`Pr(>Chisq)`[2], 4), "\n")
  out
})

f_spline3 <- WasCandidateEither ~ Gender * splines::ns(TotalYearsServiceNoEBLD, df = 3) +
  isLtGov + isAG + isSecState + WasHouse + WasLtGov + WasAG + WasSecState +
  SenEvent + TotalIncumbents + NumberOpportunities + Year + as.factor(State)

res_t103_f1 <- record_time("T1-03_F1_spline_df3", {
  fit_sp3 <- glm(f_spline3, data = d1, family = binomial(link = "cloglog"))
  V_sp3 <- sandwich::vcovCL(fit_sp3, cluster = ~ Name, type = "HC0", cadjust = TRUE)
  cloglog_ame_GS(fit_sp3, V_sp3, d1, atmeans = FALSE)
})

# Cell (iii): E <= 20
res_t103_iii <- record_time("T1-03_cell_iii_E_le20", {
  d_le20 <- d1[d1$TotalYearsServiceNoEBLD <= 20, ]
  fit_le20 <- glm(f_anchor, data = d_le20, family = binomial(link = "cloglog"))
  V_le20 <- sandwich::vcovCL(fit_le20, cluster = ~ Name, type = "HC0", cadjust = TRUE)
  cloglog_ame_GS(fit_le20, V_le20, d_le20, atmeans = FALSE)
})

# Cell (iv): even1odd0 == 1, as.factor(Year), as.factor(pmin(E, 21)), keep Gender + Gender:E + Gender:E^2
f_evenfe <- WasCandidateEither ~ Gender + Gender:TotalYearsServiceNoEBLD +
  Gender:TotalYearsServiceNoEBLD_sq + as.factor(pmin(TotalYearsServiceNoEBLD, 21)) +
  isLtGov + isAG + isSecState + WasHouse + WasLtGov + WasAG + WasSecState +
  SenEvent + TotalIncumbents + NumberOpportunities + as.factor(Year) + as.factor(State)

res_t103_iv <- record_time("T1-03_cell_iv_evenfe", {
  d_even <- d1[d1$even1odd0 == 1, ]
  fit_ev <- glm(f_evenfe, data = d_even, family = binomial(link = "cloglog"))
  V_ev <- sandwich::vcovCL(fit_ev, cluster = ~ Name, type = "HC0", cadjust = TRUE)
  focal <- c("Gender", "Gender:TotalYearsServiceNoEBLD", "Gender:TotalYearsServiceNoEBLD_sq")
  cat("  evenfe converged:", fit_ev$converged, "| iters:", fit_ev$iter,
      "| focal SEs:", paste(round(sqrt(diag(V_ev)[focal]), 4), collapse = ", "), "\n")
  out <- cloglog_ame_GS(fit_ev, V_ev, d_even, atmeans = FALSE)
  # Cross-check marginaleffects on evenfe at e=1!
  nd_f1 <- d_even; nd_f1$Gender <- 1; nd_f1$TotalYearsServiceNoEBLD <- 1; nd_f1$TotalYearsServiceNoEBLD_sq <- 1
  me_f1 <- marginaleffects::avg_predictions(fit_ev, newdata = nd_f1, vcov = V_ev)
  cat("  evenfe marginaleffects est(F, e=1):", round(me_f1$estimate, 5), "se:", round(me_f1$std.error, 5), "\n")
  out
})

# ==============================================================================
# 6. T1-04: Synthetic raw rebuild (R1 39-940) + EarlyBird=0 recode + X-03 clock_all_service
# ==============================================================================
res_t104 <- record_time("T1-04_raw_rebuild_and_eb0", {
  # Create miniature source tables matching schema_summary.md
  rolenames <- data.frame(
    LtGov = c("LtGov", rep("", 3)),
    House = c("House", rep("", 3)),
    SecState = c("Secretary of State", rep("", 3)),
    AttorneyGeneral = c("Attorney General", rep("", 3)),
    MultipleOfficesAndEBorLD = c("HouseSecretary of State EarlyBird", "LtGovAttorney General LameDuck",
                                 "Secretary of StateLtGov EarlyBird", "Attorney GeneralHouse"),
    stringsAsFactors = FALSE
  )
  # 40 officeholders across 6 states, years 1990-2004, with EarlyBird, LameDuck, 1-yr EB exception
  rp_raw <- data.frame(
    NameOfficeState = sprintf("P%02d_%s_%s", 1:40, rep(c("House", "LtGov", "Attorney General", "Secretary of State"), 10),
                              rep(states[1:6], length.out = 40)),
    State = rep(states[1:6], length.out = 40),
    OriginalName = sprintf("Person %02d", 1:40),
    Start = rep(c(1990L, 1992L, 1994L, 1996L), 10),
    End = rep(c(1996L, 1998L, 2000L, 2002L), 10),
    Office = rep(c("House", "LtGov", "Attorney General", "Secretary of State"), 10),
    Name = sprintf("Person %02d", 1:40),
    isBlack = 0L, isHispanic = 0L, isAsian = 0L, isMinority = 0L,
    LameDuck = rep(c(0L, 1L, 0L, 1L), 10),
    Gender = as.character(rep(c(0L, 1L, 0L, 1L), 10)),
    BirthYear = rep("#N/A", 40),
    EarlyBird = rep(c(0L, 1L, 1L, 0L), 10),
    stringsAsFactors = FALSE
  )
  # Add 1 Error in Gender and 1 1-year EarlyBird term (End == Start)
  rp_raw$Gender[40] <- "Error"
  rp_raw$Start[38] <- 1998L; rp_raw$End[38] <- 1998L; rp_raw$EarlyBird[38] <- 1L; rp_raw$LameDuck[38] <- 0L

  # CandidateData for years 1990-2002 (even years)
  cand_rows <- list()
  rid <- 1L
  for (st in states[1:6]) {
    for (yr in seq(1990L, 2002L, by = 2L)) {
      cand_rows[[length(cand_rows) + 1]] <- data.frame(
        RaceID = rid, State = st, Office = "Senate Class I", Gov1Sen0 = 0L, Year = yr,
        Type = "General Election", Election1Appointment2 = 1L, Party = "D",
        Candidate = if (yr == 1994 && st == states[2]) "Person 02" else paste0("Other_", rid),
        Female1Male0 = 0L, isBlack = 0L, isHispanic = 0L, isAsian = 0L, isMinority = 0L,
        Won = 1L, Incumbent = 0L, RunningAgainstIncumbent = 0L, PresidentialYear = as.integer(yr %% 4 == 0),
        NumberCompetitiveCandidates = 2L, PercentageVotes = 0.55,
        stringsAsFactors = FALSE
      )
      rid <- rid + 1L
    }
  }
  cand_df <- dplyr::bind_rows(cand_rows)
  polls_df <- data.frame(Year = 1990:2002, Opinion = seq(80, 92, length.out = 13))

  # Rebuild helper reproducing R1 54-940 logic (restricted to years 1990:2002 for speed here)
  rebuild_panel <- function(rp_in, zero_eb = FALSE) {
    rp <- rp_in
    rp$Name <- str_replace_all(rp$Name, "\n\n", "")
    rp$CandOneState <- paste(rp$Name, rp$State)
    rp$Start <- as.numeric(rp$Start); rp$End <- as.numeric(rp$End)
    rp$BirthYear <- suppressWarnings(as.numeric(rp$BirthYear))
    rp$EarlyBird <- as.numeric(rp$EarlyBird)
    rp$LameDuck[is.na(rp$LameDuck)] <- 0
    # Expand wide->long directly (mathematically identical to R1 82-409)
    yrs_all <- 1990:2002
    long_list <- lapply(seq_len(nrow(rp)), function(a) {
      yy <- rp$Start[a]:rp$End[a]
      offs <- rep(rp$Office[a], length(yy))
      if (rp$LameDuck[a] == 1) offs[length(offs)] <- paste(rp$Office[a], "LameDuck")
      if (length(yy) > 1 && rp$EarlyBird[a] == 1) offs[1] <- paste(rp$Office[a], "EarlyBird")
      data.frame(CandOneState = rp$CandOneState[a], NameNorm = gsub("[[:punct:] ]", "", str_trim(rp$Name[a])),
                 State = rp$State[a], Gender = rp$Gender[a], isMinority = rp$isMinority[a],
                 BirthYear = rp$BirthYear[a], Year = yy, InOffice = offs, stringsAsFactors = FALSE)
    })
    rl <- dplyr::bind_rows(long_list)
    rl$NameNormState <- paste(rl$NameNorm, rl$State)
    rl$StateNoSpace <- gsub(" ", "", rl$State)
    rl$EarlyBird <- as.numeric(regexpr("EarlyBird", rl$InOffice) > 0)
    rl$LameDuck <- as.numeric(regexpr("LameDuck", rl$InOffice) > 0)
    rl$InOffice <- trimws(gsub("EarlyBird|LameDuck", "", rl$InOffice))
    rl$isLtGov <- as.numeric(rl$InOffice %in% rolenames$LtGov[nchar(rolenames$LtGov) > 0])
    rl$isHouse <- as.numeric(rl$InOffice %in% rolenames$House[nchar(rolenames$House) > 0])
    rl$isSecState <- as.numeric(rl$InOffice %in% rolenames$SecState[nchar(rolenames$SecState) > 0])
    rl$isAG <- as.numeric(rl$InOffice %in% rolenames$AttorneyGeneral[nchar(rolenames$AttorneyGeneral) > 0])
    rl$office <- ifelse(rl$isAG == 1, "AttorneyGeneral",
                 ifelse(rl$isHouse == 1, "House",
                 ifelse(rl$isSecState == 1, "SecretaryOfState", "LieutenantGovernor")))
    # OnlyYearEBorLD (R1 468-498)
    for (x in seq_len(nrow(rl))) {
      eb_only <- (rl$EarlyBird[x] == 1) && !any(rl$NameNormState == rl$NameNormState[x] & rl$Year == rl$Year[x] + 1 & rl$office == rl$office[x])
      ld_only <- (rl$LameDuck[x] == 1) && !any(rl$NameNormState == rl$NameNormState[x] & rl$Year == rl$Year[x] - 1 & rl$office == rl$office[x])
      if (eb_only || ld_only) { rl$EarlyBird[x] <- 0; rl$LameDuck[x] <- 0 }
    }
    # T1-04 recode: set remaining EarlyBird flags to zero after R1 498
    if (zero_eb) rl$EarlyBird <- 0
    # Compute service clocks (R1 527-537)
    rl$TotalYearsService <- vapply(seq_len(nrow(rl)), function(x) {
      length(unique(rl$Year[rl$NameNormState == rl$NameNormState[x] & rl$Year <= rl$Year[x]]))
    }, integer(1))
    rl$TotalYearsServiceNoEBLD <- vapply(seq_len(nrow(rl)), function(x) {
      length(unique(rl$Year[rl$NameNormState == rl$NameNormState[x] & rl$Year <= rl$Year[x] &
                            rl$LameDuck == 0 & rl$EarlyBird == 0]))
    }, integer(1))
    # Merge with candidate events
    cand_df$StateNoSpace <- gsub(" ", "", cand_df$State)
    cand_df$CandidateNorm <- gsub("[[:punct:] ]", "", cand_df$Candidate)
    rl$HasEvent <- vapply(seq_len(nrow(rl)), function(x) {
      any(cand_df$Year == rl$Year[x] & cand_df$StateNoSpace == rl$StateNoSpace[x])
    }, logical(1))
    rl <- rl[rl$HasEvent, ]
    rl$Gender <- suppressWarnings(as.numeric(rl$Gender))
    rl <- rl[!is.na(rl$Gender), ]
    rl$WasCandidateEither <- vapply(seq_len(nrow(rl)), function(x) {
      as.integer(any(cand_df$Year == rl$Year[x] & cand_df$StateNoSpace == rl$StateNoSpace[x] &
                     cand_df$CandidateNorm == rl$NameNorm[x]))
    }, integer(1))
    rl$PriorRuns <- vapply(seq_len(nrow(rl)), function(x) {
      as.integer(any(cand_df$Year < rl$Year[x] & cand_df$StateNoSpace == rl$StateNoSpace[x] &
                     cand_df$CandidateNorm == rl$NameNorm[x]))
    }, integer(1))
    rl <- rl[rl$LameDuck == 0 & rl$EarlyBird == 0 & rl$PriorRuns == 0, ]
    rl$TotalYearsServiceNoEBLD_sq <- rl$TotalYearsServiceNoEBLD^2
    rl$TotalYearsService_sq <- rl$TotalYearsService^2
    rl
  }

  p_orig <- rebuild_panel(rp_raw, zero_eb = FALSE)
  p_eb0 <- rebuild_panel(rp_raw, zero_eb = TRUE)
  # Check T1-04 gates: unique keys, unchanged outcomes on common keys, no lost anchor keys, non-decreasing service
  k_orig <- paste(p_orig$NameNormState, p_orig$Year)
  k_eb0 <- paste(p_eb0$NameNormState, p_eb0$Year)
  stopifnot(!anyDuplicated(k_orig), !anyDuplicated(k_eb0), all(k_orig %in% k_eb0))
  m_common <- merge(p_orig, p_eb0, by = c("NameNormState", "Year"), suffixes = c("_orig", "_eb0"))
  stopifnot(all(m_common$WasCandidateEither_orig == m_common$WasCandidateEither_eb0),
            all(m_common$TotalYearsServiceNoEBLD_eb0 >= m_common$TotalYearsServiceNoEBLD_orig))
  # Verify X-03 clock_all_service exists on anchor keys
  stopifnot(all(p_orig$TotalYearsService >= p_orig$TotalYearsServiceNoEBLD))
  cat(sprintf("  T1-04 rebuild: orig rows=%d, eb0 rows=%d (+%d restored), service shifted=%d\n",
              nrow(p_orig), nrow(p_eb0), nrow(p_eb0) - nrow(p_orig),
              sum(m_common$TotalYearsServiceNoEBLD_eb0 > m_common$TotalYearsServiceNoEBLD_orig)))
  # Fit clock_all_service on d1 (synthetic TotalYearsService = E + rbinom(0.1))
  d1$TotalYearsService <- d1$TotalYearsServiceNoEBLD + rbinom(nrow(d1), 1, 0.1)
  d1$TotalYearsService_sq <- d1$TotalYearsService^2
  f_x03 <- WasCandidateEither ~ Gender * TotalYearsService_sq + Gender * TotalYearsService +
    isLtGov + isAG + isSecState + WasHouse + WasLtGov + WasAG + WasSecState +
    SenEvent + TotalIncumbents + NumberOpportunities + Year + as.factor(State)
  m_x03 <- miceadds::glm.cluster(f_x03, cluster = "Name", data = d1, family = binomial(link = "cloglog"))
  stopifnot(m_x03$glm_res$converged)
  TRUE
})

# ==============================================================================
# 7. Scale-test timing: fit anchor on N=25,646 synthetic rows to anchor projections!
# ==============================================================================
res_scale <- record_time("SCALE_N25646_anchor_and_CR2", {
  # Replicate d1 ~10x with unique Name clusters (6,439 clusters, 25,646 rows)
  reps <- ceiling(25646 / nrow(d1))
  d_full <- dplyr::bind_rows(lapply(seq_len(reps), function(k) {
    tmp <- d1
    tmp$Name <- paste0(tmp$Name, "_r", k)
    tmp$NameState <- paste(tmp$Name, tmp$State)
    tmp
  }))[1:25646, ]
  t_m1 <- system.time(m_full <- miceadds::glm.cluster(f_anchor, cluster = "Name", data = d_full,
                                                      family = binomial(link = "cloglog")))[["elapsed"]]
  t_t101 <- system.time(m_t101_full <- miceadds::glm.cluster(f_t101, cluster = "Name", data = d_full,
                                                             family = binomial(link = "cloglog")))[["elapsed"]]
  t_cr2 <- tryCatch(
    system.time(clubSandwich::vcovCR(m_full$glm_res, cluster = d_full$State, type = "CR2"))[["elapsed"]],
    error = function(e) NA_real_
  )
  t_cr1 <- system.time(clubSandwich::vcovCR(m_full$glm_res, cluster = d_full$State, type = "CR1"))[["elapsed"]]
  t_hc3 <- system.time(sandwich::vcovCL(m_full$glm_res, cluster = ~ Name, type = "HC3"))[["elapsed"]]
  t_2w <- system.time(sandwich::vcovCL(m_full$glm_res, cluster = ~ NameState + StateYear))[["elapsed"]]
  t_ev <- system.time(glm(f_evenfe, data = d_full[d_full$even1odd0 == 1, ], family = binomial(link = "cloglog")))[["elapsed"]]
  cat(sprintf("  Full N=25,646 timings: anchor=%.2fs | T1-01=%.2fs | CR2=%.2fs | CR1=%.2fs | HC3=%.2fs | 2way=%.2fs | evenfe=%.2fs\n",
              t_m1, t_t101, t_cr2, t_cr1, t_hc3, t_2w, t_ev))
  c(anchor = t_m1, t101 = t_t101, cr2 = t_cr2, cr1 = t_cr1, hc3 = t_hc3, twoway = t_2w, evenfe = t_ev)
})

cat(sprintf("\nTotal Study 1 synthetic audit wall time: %.2fs\n", proc.time()[["elapsed"]] - t_start_all))
saveRDS(timings, "review/step2_synthetic/study1_timings.rds")
