#!/usr/bin/env Rscript
# Follow-up Study 1 diagnostics:
# 1. Exact miceadds:::lm_cluster_compute_vcov vs sandwich::vcovCL options
# 2. T1-01 primary (exact added term names) and F1 via stats::glm(control=glm.control(maxit=100)) + vcovCL
# 3. T1-03 cell (ii) spline df=4 vs df=3 separation check & cell (iv) evenfe xlev + marginaleffects check
# 4. Full-scale N=25,646 timing for every Study 1 model, covariance, marginaleffects, and LORO

suppressPackageStartupMessages({
  library(dplyr)
  library(miceadds)
  library(sandwich)
  library(clubSandwich)
  library(splines)
  library(marginaleffects)
  library(car)
})

cat("=== miceadds:::lm_cluster_compute_vcov ===\n")
print(body(miceadds:::lm_cluster_compute_vcov))

# Build realistic N=25,646 panel matching schema_summary.md dimensions:
# 25,646 rows, 6,439 Name clusters, 6,445 NameState, 50 States, 97 Years (1920-2016),
# 7% female (~1,787 rows), ~3.1% events (~795 total, ~54 female, 0 female events > 20 yrs),
# men E in 1..60, women E in 1..36, ~93.7% even1odd0 == 1.
set.seed(20261215)
states <- sprintf("State%02d", 1:50)
n_ns <- 6445L
st_vec <- rep(states, length.out = n_ns)
nm_vec <- sprintf("P%05d", seq_len(n_ns))
# 6 cross-state homonyms -> 6,439 distinct Name
nm_vec[(n_ns - 5L):n_ns] <- nm_vec[1:6]
ns_vec <- paste(nm_vec, st_vec)
gen_vec <- rbinom(n_ns, 1, 539 / 6439)
off_vec <- ifelse(gen_vec == 1,
                  sample(c("House", "LtGov", "AG", "SecState"), n_ns, TRUE, c(0.61, 0.10, 0.05, 0.24)),
                  sample(c("House", "LtGov", "AG", "SecState"), n_ns, TRUE, c(0.78, 0.06, 0.09, 0.07)))

# Assign exact 25,646 rows across 6,445 people (~4 rows avg)
n_per <- pmax(1L, as.integer(round(rexp(n_ns, rate = 1 / 3.5))))
# Adjust total to exactly 25,646
diff_n <- 25646L - sum(n_per)
if (diff_n > 0) {
  add_idx <- sample(seq_len(n_ns), diff_n, replace = TRUE)
  for (i in add_idx) n_per[i] <- n_per[i] + 1L
} else if (diff_n < 0) {
  while (diff_n < 0) {
    cand <- which(n_per > 1L)
    pick <- sample(cand, min(length(cand), -diff_n))
    n_per[pick] <- n_per[pick] - 1L
    diff_n <- 25646L - sum(n_per)
  }
}
stopifnot(sum(n_per) == 25646L)

id_rep <- rep(seq_len(n_ns), times = n_per)
# Experience per person: consecutive odd/even increments, capped at 60 (men) / 36 (women)
exps <- unlist(lapply(seq_len(n_ns), function(i) {
  k <- n_per[i]
  max_e <- if (gen_vec[i] == 1) 36L else 60L
  e <- seq(1L, by = 2L, length.out = k)
  if (max(e) > max_e) e <- sort(sample(seq_len(max_e), min(k, max_e), replace = (k > max_e)))
  e
}))
exps[which(gen_vec[id_rep] == 0)[1]] <- 60L
exps[which(gen_vec[id_rep] == 1)[1]] <- 36L

start_yr <- sample(seq(1920L, 2008L, by = 2L), n_ns, replace = TRUE)
yrs <- pmin(2016L, start_yr[id_rep] + exps - 1L)
# Make ~6.3% odd years
odd_pick <- sample(seq_len(25646L), round(0.063 * 25646L))
yrs[odd_pick] <- ifelse(yrs[odd_pick] %% 2 == 0, pmax(1920L, yrs[odd_pick] - 1L), yrs[odd_pick])
# Ensure ~93.7% even
even_flag <- as.integer(yrs %% 2 == 0)

off_rep <- off_vec[id_rep]
d_full <- data.frame(
  Name = nm_vec[id_rep],
  State = st_vec[id_rep],
  NameState = ns_vec[id_rep],
  Gender = gen_vec[id_rep],
  isMinority = ifelse(off_rep == "House", rbinom(25646L, 1, 0.056), 0L),
  Year = yrs,
  isHouse = as.integer(off_rep == "House"),
  isLtGov = as.integer(off_rep == "LtGov"),
  isAG = as.integer(off_rep == "AG"),
  isSecState = as.integer(off_rep == "SecState"),
  WasHouse = as.integer(off_rep != "House" & runif(25646L) < 0.012),
  WasLtGov = as.integer(off_rep != "LtGov" & runif(25646L) < 0.006),
  WasAG = as.integer(off_rep != "AG" & runif(25646L) < 0.005),
  WasSecState = as.integer(off_rep != "SecState" & runif(25646L) < 0.009),
  TotalYearsServiceNoEBLD = exps,
  TotalYearsServiceNoEBLD_sq = exps^2,
  even1odd0 = even_flag,
  SenEvent = rbinom(25646L, 1, 0.763),
  TotalIncumbents = sample(0:3, 25646L, TRUE, c(0.237, 0.50, 0.257, 0.006)),
  NumberOpportunities = sample(1:4, 25646L, TRUE, c(0.559, 0.40, 0.039, 0.002)),
  stringsAsFactors = FALSE
)
d_full$StateYear <- paste(d_full$State, d_full$Year, sep = "_")
d_full$Year_c <- d_full$Year - mean(d_full$Year)

# Generate realistic outcomes (~3.1% overall, ~54 female events, 0 female events > 20 yrs)
st_eff <- setNames(rnorm(50, 0, 0.35), states)
eta <- -4.4 - 1.48 * d_full$Gender + 0.17 * d_full$TotalYearsServiceNoEBLD - 0.008 * d_full$TotalYearsServiceNoEBLD_sq +
  0.26 * d_full$Gender * d_full$TotalYearsServiceNoEBLD - 0.01 * d_full$Gender * d_full$TotalYearsServiceNoEBLD_sq +
  1.49 * d_full$isLtGov + 0.82 * d_full$isAG - 0.12 * d_full$isSecState +
  0.06 * d_full$SenEvent - 0.77 * d_full$TotalIncumbents + 0.88 * d_full$NumberOpportunities +
  0.01 * (d_full$Year - 1970) + st_eff[d_full$State]
p_y <- 1 - exp(-exp(eta))
d_full$WasCandidateEither <- rbinom(25646L, 1, p_y)
d_full$WasCandidateEither[d_full$Gender == 1 & d_full$TotalYearsServiceNoEBLD > 20] <- 0L

cat(sprintf("\nFull-scale synthetic panel: N=%d, Name=%d, NameState=%d, Events=%d, FemaleEvents=%d, FemaleStatesWithEvents=%d\n",
            nrow(d_full), length(unique(d_full$Name)), length(unique(d_full$NameState)),
            sum(d_full$WasCandidateEither), sum(d_full$WasCandidateEither[d_full$Gender == 1]),
            length(unique(d_full$State[d_full$Gender == 1 & d_full$WasCandidateEither == 1]))))

f_anchor <- WasCandidateEither ~ Gender * TotalYearsServiceNoEBLD_sq +
  Gender * TotalYearsServiceNoEBLD +
  isLtGov + isAG + isSecState +
  WasHouse + WasLtGov + WasAG + WasSecState + SenEvent +
  TotalIncumbents + NumberOpportunities + Year + as.factor(State)

# 1. Compare miceadds::glm.cluster vs sandwich::vcovCL options!
t_m1 <- system.time(m1 <- miceadds::glm.cluster(f_anchor, cluster = "Name", data = d_full, family = binomial("cloglog")))[["elapsed"]]
t_glm <- system.time(g1 <- glm(f_anchor, data = d_full, family = binomial("cloglog")))[["elapsed"]]
V_ma <- vcov(m1)
V_hc0_c <- sandwich::vcovCL(g1, cluster = ~ Name, type = "HC0", cadjust = TRUE)
V_hc1_c <- sandwich::vcovCL(g1, cluster = ~ Name, type = "HC1", cadjust = TRUE)
cat(sprintf("miceadds vs vcovCL(HC0, cadjust=T) max abs diff: %.3e\n", max(abs(V_ma - V_hc0_c))))
cat(sprintf("miceadds vs vcovCL(HC1, cadjust=T) max abs diff: %.3e\n", max(abs(V_ma - V_hc1_c))))
cat(sprintf("Timing: glm.cluster=%.2fs | stats::glm=%.2fs\n", t_m1, t_glm))

# 2. T1-01 primary + F1 (using stats::glm + control + vcovCL matching miceadds)
f_t101 <- update(f_anchor, . ~ . + (isLtGov + isAG + isSecState):(TotalYearsServiceNoEBLD + TotalYearsServiceNoEBLD_sq))
t_t101 <- system.time(m101 <- miceadds::glm.cluster(f_t101, cluster = "Name", data = d_full, family = binomial("cloglog")))[["elapsed"]]
added_terms <- grep("(isLtGov|isAG|isSecState):TotalYearsServiceNoEBLD|TotalYearsServiceNoEBLD.*:(isLtGov|isAG|isSecState)",
                    names(coef(m101)), value = TRUE)
cat("T1-01 added term names (count=", length(added_terms), "):", paste(added_terms, collapse = ", "), "\n")
t_t101_f1 <- system.time({
  g101_f1 <- glm(f_t101, data = d_full, family = binomial("cloglog"), control = glm.control(maxit = 100))
  V101_f1 <- sandwich::vcovCL(g101_f1, cluster = ~ Name, type = "HC1", cadjust = TRUE)
})[["elapsed"]]
cat(sprintf("T1-01 full N=25,646: primary=%.2fs | F1(glm+vcovCL maxit=100)=%.2fs\n", t_t101, t_t101_f1))

# 3. T1-02 full N=25,646: CR2 + Satterthwaite + CR1 + State anchor + 2-way + NameState + HC3
t_cr2 <- system.time({
  V_cr2 <- clubSandwich::vcovCR(g1, cluster = d_full$State, type = "CR2")
  ct_cr2 <- clubSandwich::coef_test(g1, vcov = V_cr2, test = "Satterthwaite")
  ci_cr2 <- clubSandwich::conf_int(g1, vcov = V_cr2, test = "Satterthwaite")
})[["elapsed"]]
focal <- c("Gender", "Gender:TotalYearsServiceNoEBLD")
cat("T1-02 full N=25,646 CR2+Satt time:", round(t_cr2, 2), "s\n")
print(ct_cr2[focal, ])
t_cr1 <- system.time(V_cr1 <- clubSandwich::vcovCR(g1, cluster = d_full$State, type = "CR1"))[["elapsed"]]
t_st <- system.time(V_st <- sandwich::vcovCL(g1, cluster = ~ State, type = "HC1"))[["elapsed"]]
t_2w <- system.time(V_2w <- sandwich::vcovCL(g1, cluster = ~ NameState + StateYear))[["elapsed"]]
t_ns <- system.time(V_ns <- sandwich::vcovCL(g1, cluster = ~ NameState))[["elapsed"]]
t_hc3 <- system.time(V_hc3 <- sandwich::vcovCL(g1, cluster = ~ Name, type = "HC3"))[["elapsed"]]
cat(sprintf("T1-02 cov times (N=25,646): CR2+Satt=%.2fs | CR1=%.2fs | State=%.2fs | 2way=%.2fs | NameState=%.2fs | HC3=%.2fs\n",
            t_cr2, t_cr1, t_st, t_2w, t_ns, t_hc3))

# 4. T1-03 full N=25,646: spline df=4 (check SEs!), spline df=3, E<=20, evenfe (+ marginaleffects check!)
f_sp4 <- WasCandidateEither ~ Gender * splines::ns(TotalYearsServiceNoEBLD, df = 4) +
  isLtGov + isAG + isSecState + WasHouse + WasLtGov + WasAG + WasSecState +
  SenEvent + TotalIncumbents + NumberOpportunities + Year + as.factor(State)
t_sp4 <- system.time({
  g_sp4 <- glm(f_sp4, data = d_full, family = binomial("cloglog"))
  V_sp4 <- sandwich::vcovCL(g_sp4, cluster = ~ Name, type = "HC0", cadjust = TRUE)
})[["elapsed"]]
sp_terms4 <- grep("ns\\(", names(coef(g_sp4)), value = TRUE)
cat("T1-03 spline df=4 converged:", g_sp4$converged, "| time:", round(t_sp4, 2), "s\n")
cat("  spline df=4 SEs:\n")
print(round(sqrt(diag(V_sp4)[sp_terms4]), 4))

f_sp3 <- WasCandidateEither ~ Gender * splines::ns(TotalYearsServiceNoEBLD, df = 3) +
  isLtGov + isAG + isSecState + WasHouse + WasLtGov + WasAG + WasSecState +
  SenEvent + TotalIncumbents + NumberOpportunities + Year + as.factor(State)
t_sp3 <- system.time({
  g_sp3 <- glm(f_sp3, data = d_full, family = binomial("cloglog"))
  V_sp3 <- sandwich::vcovCL(g_sp3, cluster = ~ Name, type = "HC0", cadjust = TRUE)
})[["elapsed"]]
sp_terms3 <- grep("ns\\(", names(coef(g_sp3)), value = TRUE)
cat("T1-03 F1 spline df=3 converged:", g_sp3$converged, "| time:", round(t_sp3, 2), "s | max spline SE:", round(max(sqrt(diag(V_sp3)[sp_terms3])), 4), "\n")

# T1-03 cell (iv) evenfe: test as.factor(pmin(...)) in formula vs precomputed factor with marginaleffects!
d_even <- d_full[d_full$even1odd0 == 1, ]
f_evenfe_inline <- WasCandidateEither ~ Gender + Gender:TotalYearsServiceNoEBLD +
  Gender:TotalYearsServiceNoEBLD_sq + as.factor(pmin(TotalYearsServiceNoEBLD, 21)) +
  isLtGov + isAG + isSecState + WasHouse + WasLtGov + WasAG + WasSecState +
  SenEvent + TotalIncumbents + NumberOpportunities + as.factor(Year) + as.factor(State)
t_ev <- system.time({
  g_ev <- glm(f_evenfe_inline, data = d_even, family = binomial("cloglog"))
  V_ev <- sandwich::vcovCL(g_ev, cluster = ~ Name, type = "HC0", cadjust = TRUE)
})[["elapsed"]]
cat("T1-03 evenfe converged:", g_ev$converged, "| iters:", g_ev$iter, "| time:", round(t_ev, 2), "s\n")

# Test analytic delta method WITH xlev = g_ev$xlevels AND marginaleffects on inline as.factor(pmin(...))!
nd_f1 <- d_even; nd_f1$Gender <- 1; nd_f1$TotalYearsServiceNoEBLD <- 1; nd_f1$TotalYearsServiceNoEBLD_sq <- 1
mm_ok <- tryCatch({
  X1 <- model.matrix(delete.response(terms(g_ev)), data = nd_f1, xlev = g_ev$xlevels)
  paste("OK dim=", paste(dim(X1), collapse = "x"))
}, error = function(e) paste("ERROR:", conditionMessage(e)))
cat("  model.matrix(xlev=g_ev$xlevels) on inline as.factor(pmin(...)):", mm_ok, "\n")

me_inline <- tryCatch({
  t_me <- system.time(r <- marginaleffects::avg_predictions(g_ev, newdata = nd_f1, vcov = V_ev))[["elapsed"]]
  sprintf("OK (%.2fs) est=%.5f se=%.5f", t_me, r$estimate, r$std.error)
}, error = function(e) paste("ERROR:", conditionMessage(e)))
cat("  marginaleffects on inline as.factor(pmin(...)):", me_inline, "\n")

# Test pre-computed factor column exp_fe = factor(pmin(E, 21))
d_even$exp_fe <- factor(pmin(d_even$TotalYearsServiceNoEBLD, 21))
f_evenfe_col <- WasCandidateEither ~ Gender + Gender:TotalYearsServiceNoEBLD +
  Gender:TotalYearsServiceNoEBLD_sq + exp_fe +
  isLtGov + isAG + isSecState + WasHouse + WasLtGov + WasAG + WasSecState +
  SenEvent + TotalIncumbents + NumberOpportunities + as.factor(Year) + as.factor(State)
g_ev2 <- glm(f_evenfe_col, data = d_even, family = binomial("cloglog"))
V_ev2 <- sandwich::vcovCL(g_ev2, cluster = ~ Name, type = "HC0", cadjust = TRUE)
nd_f1b <- d_even; nd_f1b$Gender <- 1; nd_f1b$TotalYearsServiceNoEBLD <- 1
nd_f1b$TotalYearsServiceNoEBLD_sq <- 1; nd_f1b$exp_fe <- factor(1, levels = levels(d_even$exp_fe))
me_col <- tryCatch({
  t_me2 <- system.time(r <- marginaleffects::avg_predictions(g_ev2, newdata = nd_f1b, vcov = V_ev2))[["elapsed"]]
  sprintf("OK (%.2fs) est=%.5f se=%.5f", t_me2, r$estimate, r$std.error)
}, error = function(e) paste("ERROR:", conditionMessage(e)))
cat("  marginaleffects on precomputed factor exp_fe:", me_col, "\n")

# Time full 20-year AME grid (years 1..20 x 2 genders = 40 counterfactual evaluations) on N=25,646!
t_ame40 <- system.time({
  tt <- delete.response(terms(g1))
  b <- coef(g1)
  for (e in 1:20) {
    for (gv in 0:1) {
      nd <- d_full; nd$Gender <- gv; nd$TotalYearsServiceNoEBLD <- e; nd$TotalYearsServiceNoEBLD_sq <- e^2
      X <- model.matrix(tt, data = nd)
      eta_c <- as.vector(X %*% b)
      grad <- as.vector(crossprod(exp(eta_c - exp(eta_c)), X)) / nrow(X)
      se_c <- sqrt(as.numeric(crossprod(grad, V_hc0_c %*% grad)))
    }
  }
})[["elapsed"]]
t_me_single <- system.time({
  nd_m1 <- d_full; nd_m1$Gender <- 0; nd_m1$TotalYearsServiceNoEBLD <- 1; nd_m1$TotalYearsServiceNoEBLD_sq <- 1
  marginaleffects::avg_predictions(g1, newdata = nd_m1, vcov = V_hc0_c)
})[["elapsed"]]
cat(sprintf("T1-03 AME timings (N=25,646): 40 analytic grid evals=%.2fs | 1 marginaleffects avg_predictions=%.2fs\n",
            t_ame40, t_me_single))
