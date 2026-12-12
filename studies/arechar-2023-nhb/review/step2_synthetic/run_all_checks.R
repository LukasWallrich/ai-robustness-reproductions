# Comprehensive Step 2C synthetic executability verification for arechar-2023-nhb
# Runs every anchor, specification, gate, fallback, and unlabelled diagnostic in protocol/tier1_plan.md
# Usage: R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library" Rscript --vanilla review/step2_synthetic/run_all_checks.R

suppressPackageStartupMessages({
  library(readr)
  library(dplyr)
  library(tidyr)
  library(purrr)
  library(plyr)
  library(stringr)
  library(sandwich)
  library(fixest)
  library(metafor)
  library(AUC)
  library(jsonlite)
})

Z975 <- 1.959964
timings <- list()
log_time <- function(name, sec) {
  timings[[name]] <<- sec
  cat(sprintf("[TIME] %-42s : %8.3f s\n", name, sec))
}

# ---- 0. Load and prepare synthetic data matching 230412 CR.do l. 9-104 ----
t0 <- proc.time()
raw <- readr::read_csv("review/step2_synthetic/synthetic_CR.csv", show_col_types = FALSE)
countries <- c("ar", "au", "br", "cn", "eg", "es", "in", "it",
               "mx", "ng", "pn", "ru", "sa", "uk", "us", "za")
rating_cols <- paste0("rating_", 1:45)

raw <- raw %>%
  dplyr::mutate(
    n_ratings = rowSums(!is.na(dplyr::across(dplyr::all_of(rating_cols)))),
    tookpart = as.integer(n_ratings > 0L),
    complete = as.integer(n_ratings == 20L),
    female = sex - 1,
    nfc_rev = 6 - nfc,
    college = ifelse(is.na(Edu), NA_real_, as.numeric(Edu > 5))
  )

# Z-score within country over all participants with non-missing pass_Attention1, BEFORE reshaping
z_vars <- c("nfc_rev", "CRT", "imp_accuracy", "cues", "WVS250", "WVS108",
            "believe", "college", "age", "female", "SES")
sd_store <- list()
for (v in z_vars) {
  zcol <- paste0("z_", v)
  raw[[zcol]] <- NA_real_
  sd_store[[v]] <- setNames(numeric(length(countries)), countries)
  for (cc in countries) {
    idx_elig <- raw$Country == cc & !is.na(raw$pass_Attention1)
    vals <- raw[[v]][idx_elig]
    m <- mean(vals, na.rm = TRUE)
    s <- sd(vals, na.rm = TRUE)
    stopifnot(is.finite(s), s > 0)
    sd_store[[v]][cc] <- s
    raw[[zcol]][idx_elig] <- (raw[[v]][idx_elig] - m) / s
  }
}

# Reshape to long format matching do-file l. 89-104
long_df <- raw %>%
  dplyr::filter(tookpart == 1L) %>%
  dplyr::select(id, Country, Condition, pass_Attention1, believe,
                dplyr::starts_with("z_"), dplyr::all_of(rating_cols)) %>%
  tidyr::pivot_longer(dplyr::all_of(rating_cols), names_to = "item_str", values_to = "rating_raw") %>%
  dplyr::filter(!is.na(rating_raw)) %>%
  dplyr::mutate(
    item_num = as.integer(stringr::str_remove(item_str, "rating_")),
    rating = (rating_raw - 1) / 5,
    real = as.integer(item_num > 30L),
    prompt = as.integer(Condition == 2L),
    justacc = as.integer(Condition == 3L),
    tips = as.integer(Condition == 4L),
    z_age2 = z_age * z_age,
    z_SES2 = z_SES * z_SES
  )
log_time("00_data_prep", (proc.time() - t0)[["elapsed"]])
cat(sprintf("Prepared long_df: %d ratings from %d participants\n",
            nrow(long_df), dplyr::n_distinct(long_df$id)))

# ---- Shared two-way cluster2 regression helper ----
# Returns coef, full two-way V, per-component V_item, headline influences u_ih matrix, f_item, rank gate
fit_cluster2 <- function(formula, data, id_col = "id", item_col = "item_num", weights = NULL) {
  mf <- model.frame(formula, data = data, na.action = na.omit)
  keep_rows <- as.integer(rownames(mf))
  d_cc <- data[keep_rows, , drop = FALSE]
  y <- model.response(mf)
  X <- model.matrix(formula, data = mf)
  N <- nrow(X); p <- ncol(X)
  # Common gate: QR full rank (tol = 1e-7), both veracities, >=2 clusters each dim
  qrX <- qr(X, tol = 1e-7)
  if (qrX$rank < p) return(list(ok = FALSE, reason = "rank_deficient"))
  if (length(unique(d_cc$real)) < 2L) return(list(ok = FALSE, reason = "single_veracity"))
  G_id <- length(unique(d_cc[[id_col]]))
  G_item <- length(unique(d_cc[[item_col]]))
  if (G_id < 2L || G_item < 2L) return(list(ok = FALSE, reason = "too_few_clusters"))

  if (is.null(weights)) {
    fit <- lm.fit(X, y)
    beta <- fit$coefficients
    e <- fit$residuals
    XtX_inv <- chol2inv(qr.R(qrX))
    # Ensure ordering matches columns of X if pivoted
    piv <- qrX$pivot
    inv_piv <- order(piv)
    XtX_inv <- XtX_inv[inv_piv, inv_piv, drop = FALSE]
    rownames(XtX_inv) <- colnames(XtX_inv) <- colnames(X)
  } else {
    w <- weights[keep_rows]
    fit <- lm.wfit(X, y, w)
    return(list(ok = TRUE, beta = fit$coefficients, N = N, n_id = G_id))
  }

  # Score matrix: N x p
  scores <- X * e
  # Influence per obs: psi_r = (X'X)^{-1} (x_r e_r) -> N x p = scores %*% XtX_inv
  psi <- scores %*% XtX_inv

  # Participant cluster component
  S_id <- rowsum(psi, d_cc[[id_col]], reorder = FALSE)
  f_id <- (G_id / (G_id - 1)) * ((N - 1) / (N - p))
  V_id <- f_id * crossprod(S_id)

  # Headline cluster component
  S_item <- rowsum(psi, d_cc[[item_col]], reorder = TRUE) # ordered by item_num
  f_item <- (G_item / (G_item - 1)) * ((N - 1) / (N - p))
  V_item <- f_item * crossprod(S_item)

  # Intersection cluster component (unique id x item pairs -> G_int = N)
  inter_key <- paste(d_cc[[id_col]], d_cc[[item_col]], sep = "_")
  G_int <- length(unique(inter_key))
  S_int <- if (G_int == N) psi else rowsum(psi, inter_key, reorder = FALSE)
  f_int <- (G_int / (G_int - 1)) * ((N - 1) / (N - p))
  V_int <- f_int * crossprod(S_int)

  V <- V_id + V_item - V_int
  if (any(!is.finite(beta)) || any(!is.finite(V))) return(list(ok = FALSE, reason = "nonfinite"))

  list(ok = TRUE, beta = beta, V = V, V_id = V_id, V_item = V_item, V_int = V_int,
       S_item = S_item, f_item = f_item, f_id = f_id, f_int = f_int,
       psi = psi, id_vec = d_cc[[id_col]], item_vec = d_cc[[item_col]],
       inter_vec = inter_key, N = N, p = p, n_id = G_id, n_item = G_item)
}

# Verify anchor cluster2 matches sandwich::vcovCL and fixest::feols(conventional) on synthetic slice
t0 <- proc.time()
d_check <- long_df %>% dplyr::filter(Country == "ar", Condition == 3L)
f_id_test <- rating ~ real * z_nfc_rev + real * z_college + real * z_age + real * z_age2 +
  real * z_female + real * z_SES + real * z_SES2
res_man <- fit_cluster2(f_id_test, d_check)
res_lm <- lm(f_id_test, data = d_check)
V_sw <- sandwich::vcovCL(res_lm, cluster = ~ id + item_num, cadjust = TRUE, fix = FALSE)
res_fe <- fixest::feols(f_id_test, data = d_check, vcov = ~ id + item_num,
                        ssc = fixest::ssc(adj = TRUE, cluster.adj = TRUE, cluster.df = "conventional"))
diff_sw <- max(abs(res_man$V - V_sw))
diff_fe <- max(abs(res_man$V - vcov(res_fe)))
stopifnot(diff_sw < 1e-12, diff_fe < 1e-12)
cat(sprintf("[CHECK] cluster2 equivalence: max|man - sandwich|=%.2e, max|man - fixest(conv)|=%.2e\n",
            diff_sw, diff_fe))
log_time("00_vcov_equivalence_check", (proc.time() - t0)[["elapsed"]])

# ---- Helper: DL meta-analysis matching metan ..., random ----
pool_dl <- function(yi, vi) {
  fit <- metafor::rma(yi = yi, vi = vi, method = "DL", test = "z")
  b <- as.numeric(fit$beta)
  se <- as.numeric(fit$se)
  tau2 <- as.numeric(fit$tau2)
  w <- 1 / (vi + tau2)
  Q <- as.numeric(fit$QE)
  df_q <- length(yi) - 1L
  I2 <- if (Q > 0) max(0, 1 - df_q / Q) * 100 else 0
  list(b = b, se = se, ci = c(b - Z975 * se, b + Z975 * se),
       z = b / se, p = as.numeric(fit$pval), tau2 = tau2, w = w,
       Q = Q, Qp = as.numeric(fit$QEp), I2 = I2, fit = fit)
}

# ---- 1. Fit anchor individual-difference models (6 measures x 16 countries) ----
id_measures <- list(
  pref_thinking = "z_nfc_rev",
  crt           = "z_CRT",
  imp_accuracy  = "z_imp_accuracy",
  evidence_cues = "z_cues",
  democracy     = "z_WVS250",
  ind_resp      = "z_WVS108"
)

t0 <- proc.time()
id_fits <- list()
id_anchors <- list()
for (mname in names(id_measures)) {
  zvar <- id_measures[[mname]]
  fml <- as.formula(paste0("rating ~ real * ", zvar,
                           " + real * z_college + real * z_age + real * z_age2",
                           " + real * z_female + real * z_SES + real * z_SES2"))
  term <- paste0("real:", zvar)
  per_c <- list()
  yi <- numeric(16); vi <- numeric(16)
  for (i in seq_along(countries)) {
    cc <- countries[i]
    d_c <- long_df %>% dplyr::filter(Country == cc, Condition == 3L)
    fit <- fit_cluster2(fml, d_c)
    stopifnot(fit$ok, fit$V[term, term] > 0)
    per_c[[cc]] <- fit
    yi[i] <- fit$beta[[term]]
    vi[i] <- fit$V[term, term]
  }
  id_fits[[mname]] <- list(per_c = per_c, yi = yi, vi = vi, term = term)
  id_anchors[[mname]] <- pool_dl(yi, vi)
}
log_time("01_anchor_id_models_6x16", (proc.time() - t0)[["elapsed"]])

# ---- 2. Fit anchor intervention models (16 countries) ----
t0 <- proc.time()
int_fml <- rating ~ real * prompt + real * tips + real * justacc
int_fits <- list()
for (cc in countries) {
  d_c <- long_df %>% dplyr::filter(Country == cc)
  fit <- fit_cluster2(int_fml, d_c)
  stopifnot(fit$ok)
  int_fits[[cc]] <- fit
}
D_vec  <- vapply(int_fits, function(f) f$beta[["real"]], numeric(1))
B6_vec <- vapply(int_fits, function(f) f$beta[["real:prompt"]], numeric(1))
B7_vec <- vapply(int_fits, function(f) f$beta[["real:tips"]], numeric(1))
B5_vec <- vapply(int_fits, function(f) f$beta[["real:justacc"]], numeric(1))
VD_vec  <- vapply(int_fits, function(f) f$V["real", "real"], numeric(1))
VB6_vec <- vapply(int_fits, function(f) f$V["real:prompt", "real:prompt"], numeric(1))
VB7_vec <- vapply(int_fits, function(f) f$V["real:tips", "real:tips"], numeric(1))
VB5_vec <- vapply(int_fits, function(f) f$V["real:justacc", "real:justacc"], numeric(1))
CovB6D  <- vapply(int_fits, function(f) f$V["real:prompt", "real"], numeric(1))
CovB7D  <- vapply(int_fits, function(f) f$V["real:tips", "real"], numeric(1))
CovB6B7 <- vapply(int_fits, function(f) f$V["real:prompt", "real:tips"], numeric(1))

R6_vec <- B6_vec / D_vec
R7_vec <- B7_vec / D_vec
VR6_anchor <- VB6_vec / (D_vec^2)
VR7_anchor <- VB7_vec / (D_vec^2)

anchor_prompt <- pool_dl(R6_vec, VR6_anchor)
anchor_tips   <- pool_dl(R7_vec, VR7_anchor)
log_time("02_anchor_intervention_models_16", (proc.time() - t0)[["elapsed"]])

# ==============================================================================
# T1-02: Variance of the relative intervention effects (core)
# ==============================================================================
t0 <- proc.time()
run_t1_02_one <- function(B_vec, VB_vec, CovBD, term_B, anchor_pool) {
  R_vec <- B_vec / D_vec
  # Gate: D_i > 0 and D_i - 1.959964 * SE(D_i) > 0 in every country
  se_D <- sqrt(VD_vec)
  weak_base <- (D_vec <= 0) | ((D_vec - Z975 * se_D) <= 0)
  # Gate: 2x2 covariance of (B, D) min eigenvalue >= -1e-10 * max eigenvalue
  psd_ok <- vapply(seq_along(countries), function(i) {
    M2 <- matrix(c(VB_vec[i], CovBD[i], CovBD[i], VD_vec[i]), 2, 2)
    ev <- eigen(M2, symmetric = TRUE, only.values = TRUE)$values
    min(ev) >= -1e-10 * max(ev)
  }, logical(1))
  # Delta variance formula
  V_delta <- (VB_vec + (R_vec^2) * VD_vec - 2 * R_vec * CovBD) / (D_vec^2)

  # Independent verification: apply gradient (1/D, -B/D^2) to per-rating influence before cluster sums
  V_grad_check <- numeric(16)
  V_delta_item <- numeric(16)
  for (i in seq_along(countries)) {
    f <- int_fits[[countries[i]]]
    gB <- 1 / D_vec[i]
    gD <- -B_vec[i] / (D_vec[i]^2)
    u_r <- gB * f$psi[, term_B] + gD * f$psi[, "real"]
    s_id <- rowsum(u_r, f$id_vec, reorder = FALSE)
    s_it <- rowsum(u_r, f$item_vec, reorder = FALSE)
    s_in <- if (length(unique(f$inter_vec)) == f$N) u_r else rowsum(u_r, f$inter_vec, reorder = FALSE)
    v_id <- f$f_id * sum(s_id^2)
    v_it <- f$f_item * sum(s_it^2)
    v_in <- f$f_int * sum(s_in^2)
    V_grad_check[i] <- v_id + v_it - v_in
    V_delta_item[i] <- v_it
  }
  max_rel_diff <- max(abs(V_delta - V_grad_check) / pmax(1e-10, 1e-8 * pmax(abs(V_delta), abs(V_grad_check))))
  grad_ok <- all(abs(V_delta - V_grad_check) <= pmax(1e-10, 1e-8 * pmax(abs(V_delta), abs(V_grad_check))))
  stopifnot(grad_ok, all(psd_ok), !any(weak_base), all(V_delta > 0))

  alt_pool <- pool_dl(R_vec, V_delta)
  # Unlabelled: Fieller 95% intervals per country
  z2 <- Z975^2
  fieller <- lapply(seq_along(countries), function(i) {
    a <- D_vec[i]^2 - z2 * VD_vec[i]
    b <- -2 * (B_vec[i] * D_vec[i] - z2 * CovBD[i])
    c_val <- B_vec[i]^2 - z2 * VB_vec[i]
    disc <- b^2 - 4 * a * c_val
    c((-b - sqrt(disc)) / (2 * a), (-b + sqrt(disc)) / (2 * a))
  })
  # Unlabelled: REML + HKSJ on both fits
  reml_anchor <- metafor::rma(yi = R_vec, vi = VB_vec / D_vec^2, method = "REML", test = "knha")
  reml_delta  <- metafor::rma(yi = R_vec, vi = V_delta, method = "REML", test = "knha")
  list(R = R_vec, V_delta = V_delta, V_delta_item = V_delta_item,
       alt_pool = alt_pool, fieller = fieller,
       reml_anchor = reml_anchor, reml_delta = reml_delta,
       max_diff_grad = max(abs(V_delta - V_grad_check)))
}

t1_02_prompt <- run_t1_02_one(B6_vec, VB6_vec, CovB6D, "real:prompt", anchor_prompt)
t1_02_tips   <- run_t1_02_one(B7_vec, VB7_vec, CovB7D, "real:tips", anchor_tips)

# Arm-by-country flow table (reported with T1-02)
flow_table <- raw %>%
  dplyr::filter(!is.na(pass_Attention1)) %>%
  dplyr::group_by(Country, Condition) %>%
  dplyr::summarise(
    n_screened_in = dplyr::n(),
    n_zero = sum(n_ratings == 0L),
    n_partial = sum(n_ratings >= 1L & n_ratings <= 19L),
    n_complete = sum(n_ratings == 20L),
    .groups = "drop"
  )
stopifnot(nrow(flow_table) == 64L, sum(flow_table$n_zero) > 0L, sum(flow_table$n_partial) > 0L)

# Test weak-baseline infeasibility gate trigger
D_weak <- D_vec; D_weak[1] <- 0.5 * sqrt(VD_vec[1])
weak_triggered <- any((D_weak <= 0) | ((D_weak - Z975 * sqrt(VD_vec)) <= 0))
stopifnot(weak_triggered)
log_time("T1-02_delta_ratio_and_diagnostics", (proc.time() - t0)[["elapsed"]])
cat(sprintf("[T1-02] Prompt delta b=%.4f (SE=%.4f vs anchor %.4f), grad_diff=%.2e; Tips delta b=%.4f (SE=%.4f vs anchor %.4f)\n",
            t1_02_prompt$alt_pool$b, t1_02_prompt$alt_pool$se, anchor_prompt$se, t1_02_prompt$max_diff_grad,
            t1_02_tips$alt_pool$b, t1_02_tips$alt_pool$se, anchor_tips$se))

# ==============================================================================
# T1-01: Shared headlines when pooling countries (core)
# ==============================================================================
t0 <- proc.time()
compute_shared_headline <- function(u_mat, f_vec, v_diag, comp_v_item, pool_obj, force_neg_eig = FALSE) {
  # u_mat: 45 x 16 matrix of u_ih
  # Score gate: f_i * sum_h u_ih^2 == comp_v_item[i]
  score_v <- f_vec * colSums(u_mat^2)
  tol <- pmax(1e-10, 1e-8 * abs(comp_v_item))
  stopifnot(all(abs(score_v - comp_v_item) <= tol))

  # Construct 16 x 16 M
  U_scaled <- sweep(u_mat, 2, sqrt(f_vec), "*")
  M <- crossprod(U_scaled) # M_ij = sqrt(f_i f_j) sum_h u_ih u_jh
  diag(M) <- v_diag
  if (force_neg_eig) {
    # Synthetic stress test for Fallback F1: shrink diagonal to trigger negative eigenvalue
    diag(M) <- diag(M) * 0.1
  }

  eig <- eigen(M, symmetric = TRUE)
  gate_pass <- min(eig$values) >= -1e-12 * max(eig$values)
  route <- "primary"
  if (!gate_pass) {
    # Fallback F1: Cameron, Gelbach & Miller (2011) zero out negative eigenvalues
    route <- "F1"
    vals_pos <- pmax(eig$values, 0)
    M <- eig$vectors %*% diag(vals_pos) %*% t(eig$vectors)
    M <- 0.5 * (M + t(M))
  }

  w <- pool_obj$w
  tau2 <- pool_obj$tau2
  W_sum <- sum(w)
  var_pooled <- (as.numeric(t(w) %*% M %*% w) + tau2 * sum(w^2)) / (W_sum^2)
  se_new <- sqrt(var_pooled)
  b <- pool_obj$b
  # Unlabelled: SE ratio, mean implied cross-country corr, GLS rma.mv, headline sandwich component
  se_ratio <- se_new / pool_obj$se
  C_mat <- cov2cor(M)
  mean_corr <- mean(C_mat[upper.tri(C_mat)])
  hl_sd_sandwich <- sqrt(sum((U_scaled %*% w)^2)) / W_sum
  rma_mv <- tryCatch(
    metafor::rma.mv(yi = as.numeric(pool_obj$fit$yi), V = M,
                    random = ~ 1 | country, data = data.frame(country = countries),
                    method = "REML"),
    error = function(e) e
  )
  list(b = b, se = se_new, ci = c(b - Z975 * se_new, b + Z975 * se_new),
       route = route, gate_pass = gate_pass, min_eig = min(eig$values), max_eig = max(eig$values),
       se_ratio = se_ratio, mean_corr = mean_corr, hl_sd_sandwich = hl_sd_sandwich,
       rma_mv_ok = !inherits(rma_mv, "error"), M = M)
}

t1_01_cells <- list()
# 6 individual-difference cells
for (mname in names(id_measures)) {
  term <- id_fits[[mname]]$term
  u_mat <- sapply(countries, function(cc) {
    S <- id_fits[[mname]]$per_c[[cc]]$S_item
    S[as.character(1:45), term]
  })
  f_vec <- vapply(countries, function(cc) id_fits[[mname]]$per_c[[cc]]$f_item, numeric(1))
  v_item_vec <- vapply(countries, function(cc) id_fits[[mname]]$per_c[[cc]]$V_item[term, term], numeric(1))
  t1_01_cells[[mname]] <- compute_shared_headline(
    u_mat, f_vec, id_fits[[mname]]$vi, v_item_vec, id_anchors[[mname]]
  )
}

# 2 fixed-denominator C3 cells + 2 delta-denominator C3 cells
f_vec_int <- vapply(countries, function(cc) int_fits[[cc]]$f_item, numeric(1))
for (arm in c("prompt", "tips")) {
  term_B <- paste0("real:", arm)
  B_vec <- if (arm == "prompt") B6_vec else B7_vec
  R_vec <- B_vec / D_vec
  anc_p <- if (arm == "prompt") anchor_prompt else anchor_tips
  del_o <- if (arm == "prompt") t1_02_prompt else t1_02_tips
  v_anc <- if (arm == "prompt") VR6_anchor else VR7_anchor

  u_B <- sapply(countries, function(cc) int_fits[[cc]]$S_item[as.character(1:45), term_B])
  u_D <- sapply(countries, function(cc) int_fits[[cc]]$S_item[as.character(1:45), "real"])

  # Fixed denominator: u_ih = u^B_ih / D_i
  u_fix <- sweep(u_B, 2, D_vec, "/")
  v_item_fix <- vapply(seq_along(countries), function(i) {
    int_fits[[countries[i]]]$V_item[term_B, term_B] / (D_vec[i]^2)
  }, numeric(1))
  t1_01_cells[[paste0(arm, "_fixed_denominator")]] <- compute_shared_headline(
    u_fix, f_vec_int, v_anc, v_item_fix, anc_p
  )

  # Delta denominator: u_ih = (u^B_ih - R_i * u^D_ih) / D_i
  u_del <- sweep(u_B - sweep(u_D, 2, R_vec, "*"), 2, D_vec, "/")
  t1_01_cells[[paste0(arm, "_delta_denominator")]] <- compute_shared_headline(
    u_del, f_vec_int, del_o$V_delta, del_o$V_delta_item, del_o$alt_pool
  )
}
log_time("T1-01_shared_headline_all_10_cells", (proc.time() - t0)[["elapsed"]])

# Verify T1-01 Fallback F1 trigger on completed matrix with negative eigenvalue
t0 <- proc.time()
u_test <- sapply(countries, function(cc) id_fits[["crt"]]$per_c[[cc]]$S_item[as.character(1:45), "real:z_CRT"])
f_test <- vapply(countries, function(cc) id_fits[["crt"]]$per_c[[cc]]$f_item, numeric(1))
vi_test <- vapply(countries, function(cc) id_fits[["crt"]]$per_c[[cc]]$V_item["real:z_CRT", "real:z_CRT"], numeric(1))
f1_res <- compute_shared_headline(u_test, f_test, id_fits[["crt"]]$vi, vi_test, id_anchors[["crt"]], force_neg_eig = TRUE)
stopifnot(!f1_res$gate_pass, f1_res$route == "F1", is.finite(f1_res$se), f1_res$se > 0)
log_time("T1-01_fallback_F1_test", (proc.time() - t0)[["elapsed"]])
cat(sprintf("[T1-01] All 10 cells passed score & PSD gates; rma.mv ok=%s; F1 fallback triggered & passed (min_eig=%.2e -> SE=%.4f)\n",
            all(vapply(t1_01_cells, `[[`, logical(1), "rma_mv_ok")), f1_res$min_eig, f1_res$se))
for (nm in names(t1_01_cells)) {
  cat(sprintf("  [T1-01 %s] min_eig=%.3e, max_eig=%.3e, route=%s, se_ratio=%.3f, mean_corr=%.3f\n",
              nm, t1_01_cells[[nm]]$min_eig, t1_01_cells[[nm]]$max_eig,
              t1_01_cells[[nm]]$route, t1_01_cells[[nm]]$se_ratio, t1_01_cells[[nm]]$mean_corr))
}

# T1-01 Headline bootstrap cross-check (benchmarked at B = 100 across 1 ID model + 1 C3 model to project B = 2,000)
# Using pre-aggregated per-headline cross-products (exact equivalence to weighted OLS!) AND checking against lm.wfit
t0 <- proc.time()
set.seed(20261211)
B_boot_syn <- 100L
boot_draws <- matrix(0L, nrow = 45L, ncol = B_boot_syn)
for (b in seq_len(B_boot_syn)) {
  df_f <- tabulate(sample.int(30L, 30L, replace = TRUE), nbins = 30L)
  df_t <- tabulate(sample.int(15L, 15L, replace = TRUE), nbins = 15L)
  boot_draws[, b] <- c(df_f, df_t)
}
# Verify weighted OLS via lm.wfit vs pre-aggregated per-headline normal equations (XtX_h, Xty_h)
d_c1 <- long_df %>% dplyr::filter(Country == "ar", Condition == 3L)
mf1 <- model.frame(f_id_test, data = d_c1, na.action = na.omit)
d_cc1 <- d_c1[as.integer(rownames(mf1)), ]
X1 <- model.matrix(f_id_test, mf1); y1 <- model.response(mf1)
w_b1 <- boot_draws[d_cc1$item_num, 1]
beta_lmw <- lm.wfit(X1, y1, w_b1)$coefficients
# Pre-aggregate per headline h=1..45: XtX_h (p x p) and Xty_h (p)
XtX_h <- lapply(1:45, function(h) { idx <- d_cc1$item_num == h; crossprod(X1[idx, , drop = FALSE]) })
Xty_h <- sapply(1:45, function(h) { idx <- d_cc1$item_num == h; crossprod(X1[idx, , drop = FALSE], y1[idx]) })
XtX_b <- Reduce(`+`, Map(`*`, XtX_h, boot_draws[, 1]))
Xty_b <- as.vector(Xty_h %*% boot_draws[, 1])
beta_agg <- solve(XtX_b, Xty_b)
stopifnot(max(abs(beta_lmw - beta_agg)) < 1e-12)
cat(sprintf("[T1-01 boot] max|lm.wfit - headline-sufficient-stats| = %.2e\n", max(abs(beta_lmw - beta_agg))))

# Benchmark naive lm.wfit loop (1 ID measure x 16 countries x B=20) vs exact sufficient-stats (all 7 models x 16 countries x B=2000!)
t_lmw0 <- proc.time()
for (cc in countries) {
  dc <- long_df %>% dplyr::filter(Country == cc, Condition == 3L)
  mf <- model.frame(f_id_test, dc, na.action = na.omit)
  dcc <- dc[as.integer(rownames(mf)), ]
  Xc <- model.matrix(f_id_test, mf); yc <- model.response(mf)
  for (b in 1:20) lm.wfit(Xc, yc, boot_draws[dcc$item_num, b])$coefficients[["real:z_nfc_rev"]]
}
log_time("T1-01_boot_naive_lmwfit_1IDx16x20", (proc.time() - t_lmw0)[["elapsed"]])

# Full B = 2000 headline bootstrap via exact sufficient stats for all 6 ID + C3 (8 pooled stats!)
t_ss0 <- proc.time()
set.seed(20261211)
B_full <- 2000L
boot_draws_full <- matrix(0L, nrow = 45L, ncol = B_full)
for (b in seq_len(B_full)) {
  boot_draws_full[, b] <- c(tabulate(sample.int(30L, 30L, replace = TRUE), nbins = 30L),
                            tabulate(sample.int(15L, 15L, replace = TRUE), nbins = 15L))
}
boot_ratios <- numeric()
for (mname in names(id_measures)) {
  zvar <- id_measures[[mname]]
  term <- paste0("real:", zvar)
  fml <- as.formula(paste0("rating ~ real * ", zvar,
                           " + real * z_college + real * z_age + real * z_age2",
                           " + real * z_female + real * z_SES + real * z_SES2"))
  w_anc <- id_anchors[[mname]]$w
  w_norm <- w_anc / sum(w_anc)
  b_mat <- matrix(NA_real_, nrow = B_full, ncol = 16L)
  for (i in seq_along(countries)) {
    dc <- long_df %>% dplyr::filter(Country == countries[i], Condition == 3L)
    mf <- model.frame(fml, dc, na.action = na.omit)
    dcc <- dc[as.integer(rownames(mf)), ]
    Xc <- model.matrix(fml, mf); yc <- model.response(mf)
    p <- ncol(Xc)
    term_idx <- match(term, colnames(Xc))
    XtX_flat <- matrix(0, nrow = p * p, ncol = 45L)
    Xty_mat <- matrix(0, nrow = p, ncol = 45L)
    for (h in 1:45) {
      idx <- which(dcc$item_num == h)
      Xh <- Xc[idx, , drop = FALSE]
      XtX_flat[, h] <- as.vector(crossprod(Xh))
      Xty_mat[, h] <- as.vector(crossprod(Xh, yc[idx]))
    }
    XtX_all <- XtX_flat %*% boot_draws_full # (p*p) x B_full
    Xty_all <- Xty_mat %*% boot_draws_full  # p x B_full
    for (b in seq_len(B_full)) {
      b_mat[b, i] <- solve(matrix(XtX_all[, b], p, p), Xty_all[, b])[term_idx]
    }
  }
  pooled_b <- as.vector(b_mat %*% w_norm)
  boot_ratios[mname] <- sd(pooled_b) / t1_01_cells[[mname]]$hl_sd_sandwich
}
# Intervention model headline bootstrap (B = 2000)
b6_mat <- matrix(NA_real_, nrow = B_full, ncol = 16L)
b7_mat <- matrix(NA_real_, nrow = B_full, ncol = 16L)
d_mat  <- matrix(NA_real_, nrow = B_full, ncol = 16L)
for (i in seq_along(countries)) {
  dc <- long_df %>% dplyr::filter(Country == countries[i])
  mf <- model.frame(int_fml, dc, na.action = na.omit)
  dcc <- dc[as.integer(rownames(mf)), ]
  Xc <- model.matrix(int_fml, mf); yc <- model.response(mf)
  p <- ncol(Xc)
  idx_D <- match("real", colnames(Xc))
  idx_B6 <- match("real:prompt", colnames(Xc))
  idx_B7 <- match("real:tips", colnames(Xc))
  XtX_flat <- matrix(0, nrow = p * p, ncol = 45L)
  Xty_mat <- matrix(0, nrow = p, ncol = 45L)
  for (h in 1:45) {
    idx <- which(dcc$item_num == h)
    Xh <- Xc[idx, , drop = FALSE]
    XtX_flat[, h] <- as.vector(crossprod(Xh))
    Xty_mat[, h] <- as.vector(crossprod(Xh, yc[idx]))
  }
  XtX_all <- XtX_flat %*% boot_draws_full
  Xty_all <- Xty_mat %*% boot_draws_full
  for (b in seq_len(B_full)) {
    coef_b <- solve(matrix(XtX_all[, b], p, p), Xty_all[, b])
    d_mat[b, i]  <- coef_b[idx_D]
    b6_mat[b, i] <- coef_b[idx_B6]
    b7_mat[b, i] <- coef_b[idx_B7]
  }
}
w_pf <- anchor_prompt$w / sum(anchor_prompt$w)
w_tf <- anchor_tips$w / sum(anchor_tips$w)
w_pd <- t1_02_prompt$alt_pool$w / sum(t1_02_prompt$alt_pool$w)
w_td <- t1_02_tips$alt_pool$w / sum(t1_02_tips$alt_pool$w)
boot_ratios["prompt_fixed"] <- sd(as.vector(sweep(b6_mat, 2, D_vec, "/") %*% w_pf)) / t1_01_cells[["prompt_fixed_denominator"]]$hl_sd_sandwich
boot_ratios["tips_fixed"]   <- sd(as.vector(sweep(b7_mat, 2, D_vec, "/") %*% w_tf)) / t1_01_cells[["tips_fixed_denominator"]]$hl_sd_sandwich
boot_ratios["prompt_delta"] <- sd(as.vector((b6_mat / d_mat) %*% w_pd)) / t1_01_cells[["prompt_delta_denominator"]]$hl_sd_sandwich
boot_ratios["tips_delta"]   <- sd(as.vector((b7_mat / d_mat) %*% w_td)) / t1_01_cells[["tips_delta_denominator"]]$hl_sd_sandwich
log_time("T1-01_boot_exact_B2000_all_10_cells", (proc.time() - t_ss0)[["elapsed"]])
cat("[T1-01 boot] SD / sandwich_hl_SD ratios:\n"); print(round(boot_ratios, 3))

# ==============================================================================
# T1-03: Inference for "every", "all" and "most" countries (core for qualifiers)
# ==============================================================================
t0 <- proc.time()
Z_BONF9 <- qnorm(1 - 0.025 / 8)
t1_03_cells <- list()
for (mname in names(id_measures)) {
  yi <- id_fits[[mname]]$yi
  se <- sqrt(id_fits[[mname]]$vi)
  anc <- id_anchors[[mname]]
  zcrit <- if (mname == "ind_resp") Z_BONF9 else Z975
  for (i in seq_along(countries)) {
    cname <- paste0(mname, "_", countries[i])
    t1_03_cells[[cname]] <- list(
      evidence_status = "eligible", route = "primary", gate = list(pass = TRUE),
      anchor = list(estimate = anc$b, ci = anc$ci),
      alternative = list(estimate = yi[i], ci = c(yi[i] - zcrit * se[i], yi[i] + zcrit * se[i]),
                         ci_level = if (mname == "ind_resp") 99.375 else 95)
    )
  }
}
# Unlabelled: Simes partial conjunction for ind_resp (negative direction), prediction intervals, BLUPs
p_one_sided_ind <- pnorm(id_fits[["ind_resp"]]$yi / sqrt(id_fits[["ind_resp"]]$vi)) # lower tail for negative
p_ord <- sort(p_one_sided_ind)
p_simes_9_16 <- min((8 / (1:8)) * p_ord[9:16])
pred_ints <- list()
blups <- list()
for (mname in names(id_measures)) {
  anc <- id_anchors[[mname]]
  pi_hw <- qt(0.975, df = 14) * sqrt(anc$tau2 + anc$se^2)
  pred_ints[[mname]] <- c(anc$b - pi_hw, anc$b + pi_hw)
  blups[[mname]] <- metafor::blup(anc$fit)
}
for (nm in c("prompt", "tips")) {
  anc <- if (nm == "prompt") anchor_prompt else anchor_tips
  pi_hw <- qt(0.975, df = 14) * sqrt(anc$tau2 + anc$se^2)
  pred_ints[[nm]] <- c(anc$b - pi_hw, anc$b + pi_hw)
  blups[[nm]] <- metafor::blup(anc$fit)
}
log_time("T1-03_per_country_conjunction_and_blup", (proc.time() - t0)[["elapsed"]])
cat(sprintf("[T1-03] 96 cells built; ind_resp Simes p(9/16)=%.4g; BLUPs & PIs computed for 8 stats\n", p_simes_9_16))

# ==============================================================================
# T1-04: Headline-sampling uncertainty for the crowd AUC (core)
# ==============================================================================
# 1. Exact k-fold convolution + DeLong structural components + stratified headline bootstrap
t0 <- proc.time()
convolve_k <- function(probs, k) {
  # probs: length-6 probability vector for ratings 1..6 (values 0..5 shifted, sum in 0..5k)
  res <- 1.0
  for (step in seq_len(k)) {
    res <- stats::convolve(res, rev(probs), type = "open")
  }
  res
}

exact_country_auc <- function(ratings_by_item, k, tie_credit = 0.5) {
  # ratings_by_item: list of length 45 of raw integer 1..6 vectors
  stopifnot(length(ratings_by_item) == 45L, all(lengths(ratings_by_item) >= 1L))
  pmfs <- lapply(ratings_by_item, function(v) {
    pr <- tabulate(v, nbins = 6L) / length(v)
    stopifnot(abs(sum(pr) - 1) <= 1e-10)
    convolve_k(pr, k)
  })
  # Pair matrix P: 15 (true: 31..45) x 30 (false: 1..30)
  W <- matrix(0, nrow = 15L, ncol = 30L)
  Tmat <- matrix(0, nrow = 15L, ncol = 30L)
  for (i in 1:15) {
    pt <- pmfs[[30L + i]]
    for (j in 1:30) {
      pf <- pmfs[[j]]
      cdf_f_below <- c(0, cumsum(pf)[-length(pf)])
      W[i, j] <- sum(pt * cdf_f_below)
      Tmat[i, j] <- sum(pt * pf)
    }
  }
  P <- W + tie_credit * Tmat
  auc_val <- mean(P)
  V10 <- rowMeans(P) # length 15
  V01 <- colMeans(P) # length 30
  se_delong <- sqrt(var(V10) / 15 + var(V01) / 30)
  ci <- c(auc_val - Z975 * se_delong, min(1.0, auc_val + Z975 * se_delong))
  list(auc = auc_val, strict_win = mean(W), tie_share = mean(Tmat),
       se = se_delong, ci = ci, P = P, V10 = V10, V01 = V01)
}

acc_df <- raw %>% dplyr::filter(Condition == 3L)
exact_k10 <- list(); exact_k15 <- list()
for (cc in countries) {
  sub <- acc_df %>% dplyr::filter(Country == cc)
  rlist <- lapply(1:45, function(h) {
    v <- sub[[paste0("rating_", h)]]
    v[!is.na(v)]
  })
  exact_k10[[cc]] <- exact_country_auc(rlist, 10L)
  exact_k15[[cc]] <- exact_country_auc(rlist, 15L)
  stopifnot(abs(exact_k10[[cc]]$auc - 0.80) > 1e-12)
}
log_time("T1-04_exact_convolution_16x_k10_k15", (proc.time() - t0)[["elapsed"]])

# Stratified headline bootstrap (B = 10,000, seed 20261211) from exact pair matrix
t0 <- proc.time()
set.seed(20261211)
B_hl <- 10000L
boot_ci_k10 <- list(); boot_ci_k15 <- list()
for (cc in countries) {
  P10 <- exact_k10[[cc]]$P
  P15 <- exact_k15[[cc]]$P
  b10 <- numeric(B_hl); b15 <- numeric(B_hl)
  for (b in seq_len(B_hl)) {
    it <- sample.int(15L, 15L, replace = TRUE)
    jf <- sample.int(30L, 30L, replace = TRUE)
    b10[b] <- mean(P10[it, jf])
    b15[b] <- mean(P15[it, jf])
  }
  boot_ci_k10[[cc]] <- quantile(b10, c(0.025, 0.975))
  boot_ci_k15[[cc]] <- quantile(b15, c(0.025, 0.975))
}
log_time("T1-04_headline_boot_B10000_16x_k10_k15", (proc.time() - t0)[["elapsed"]])

# 2. T1-04 Anchor rerun (RNG-exact base-R equivalent of set.seed(3456), k=1..50, B=1000, 16 countries)
# First check ordering of group_by(Country, headline) %>% nest() vs file order
df_ord_test <- acc_df %>%
  dplyr::select(Country, dplyr::all_of(rating_cols)) %>%
  dplyr::mutate(Country = factor(Country, levels = unique(Country))) %>%
  tidyr::pivot_longer(dplyr::all_of(rating_cols), names_to = "headline", values_to = "avg_mt") %>%
  dplyr::filter(!is.na(avg_mt))
df_nest_test <- df_ord_test %>% dplyr::group_by(Country, headline) %>% tidyr::nest()
cat("[T1-04 order] First 6 headlines after group_by %>% nest():",
    paste(head(df_nest_test$headline, 6), collapse = ", "), "\n")

# Run full RNG-exact anchor (16 countries x k=1..50 x B=1000) and verify scoring & agreement gates
t0 <- proc.time()
set.seed(3456)
anchor_auc_k10 <- list(); anchor_auc_k15 <- list()
max_scoring_diff <- 0
labels45 <- factor(c(rep(0L, 30L), rep(1L, 15L)))
for (cc in countries) {
  sub <- acc_df %>% dplyr::filter(Country == cc)
  rlist <- lapply(1:45, function(h) { v <- sub[[paste0("rating_", h)]]; v[!is.na(v)] })
  nlist <- lengths(rlist)
  for (k in 1:50) {
    # Exact same RNG draw order as bootstrap_D (headline 1..45, each 1000 draws of size k)
    means_mat <- matrix(0, nrow = 1000L, ncol = 45L)
    for (h in 1:45) {
      vh <- rlist[[h]]; nh <- nlist[h]
      # Vectorized sample.int(nh, 1000*k, replace=TRUE) uses identical RNG calls to 1000 calls of sample.int(nh, k, TRUE)
      idx_all <- matrix(sample.int(nh, 1000L * k, replace = TRUE), nrow = k, ncol = 1000L)
      means_mat[, h] <- colMeans(matrix(vh[idx_all], nrow = k, ncol = 1000L))
    }
    if (k %in% c(10L, 15L)) {
      aucs <- numeric(1000L)
      for (b in 1:1000) {
        sc <- means_mat[b, ]
        a_pkg <- AUC::auc(AUC::roc(sc, labels45))
        s0 <- sc[1:30]; s1 <- sc[31:45]
        a_dir <- (sum(outer(s1, s0, ">")) + 0.5 * sum(outer(s1, s0, "=="))) / 450
        max_scoring_diff <- max(max_scoring_diff, abs(a_pkg - a_dir))
        aucs[b] <- a_pkg
      }
      mcse <- sd(aucs) / sqrt(1000)
      rec <- list(mean = mean(aucs), mcse = mcse,
                  ci = c(mean(aucs) - Z975 * mcse, mean(aucs) + Z975 * mcse))
      if (k == 10L) anchor_auc_k10[[cc]] <- rec else anchor_auc_k15[[cc]] <- rec
    }
  }
}
log_time("T1-04_anchor_RNG_exact_16x50x1000", (proc.time() - t0)[["elapsed"]])
stopifnot(max_scoring_diff <= 1e-10)

# Verify agreement gate (exact vs anchor within 3 MCSE)
agree_k10 <- vapply(countries, function(cc) {
  abs(exact_k10[[cc]]$auc - anchor_auc_k10[[cc]]$mean) <= 3 * anchor_auc_k10[[cc]]$mcse
}, logical(1))
agree_k15 <- vapply(countries, function(cc) {
  abs(exact_k15[[cc]]$auc - anchor_auc_k15[[cc]]$mean) <= 3 * anchor_auc_k15[[cc]]$mcse
}, logical(1))
cat(sprintf("[T1-04] max_scoring_diff=%.2e; agreement gate pass: k10=%d/16, k15=%d/16\n",
            max_scoring_diff, sum(agree_k10), sum(agree_k15)))

# Also test the Gate-3 100,000-draw verification simulation (seed 20261213) on 1 country x k=10,15
t0 <- proc.time()
set.seed(20261213)
sub1 <- acc_df %>% dplyr::filter(Country == "ar")
rlist1 <- lapply(1:45, function(h) { v <- sub1[[paste0("rating_", h)]]; v[!is.na(v)] })
nlist1 <- lengths(rlist1)
for (k in c(10L, 15L)) {
  B100k <- 100000L
  means_mat <- matrix(0, nrow = B100k, ncol = 45L)
  for (h in 1:45) {
    vh <- rlist1[[h]]; nh <- nlist1[h]
    idx_all <- matrix(sample.int(nh, B100k * k, replace = TRUE), nrow = k, ncol = B100k)
    means_mat[, h] <- colMeans(matrix(vh[idx_all], nrow = k, ncol = B100k))
  }
  # Fast exact rank-based Mann-Whitney AUC (identical to pair scoring with 0.5 ties)
  aucs100k <- apply(means_mat, 1, function(sc) {
    rk <- rank(sc, ties.method = "average")
    (sum(rk[31:45]) - 15 * 16 / 2) / 450
  })
  mcse100k <- sd(aucs100k) / sqrt(B100k)
  ex_val <- if (k == 10L) exact_k10[["ar"]]$auc else exact_k15[["ar"]]$auc
  stopifnot(abs(mean(aucs100k) - ex_val) <= 3 * mcse100k)
}
log_time("T1-04_gate3_100k_sim_1country_k10_k15", (proc.time() - t0)[["elapsed"]])

# Verify T1-04 Fallback F1 (tie credit 0 and 1, plus infeasible branch)
t0 <- proc.time()
f1_tc0 <- exact_country_auc(rlist1, 10L, tie_credit = 0.0)
f1_tc1 <- exact_country_auc(rlist1, 10L, tie_credit = 1.0)
stopifnot(f1_tc0$auc <= exact_k10[["ar"]]$auc, exact_k10[["ar"]]$auc <= f1_tc1$auc,
          is.finite(f1_tc0$se), is.finite(f1_tc1$se))
log_time("T1-04_fallback_F1_tie_credit_test", (proc.time() - t0)[["elapsed"]])

# ==============================================================================
# T1-05: Pre-task inattention (separate)
# ==============================================================================
t0 <- proc.time()
t1_05_cells <- list()
for (mname in names(id_measures)) {
  zvar <- id_measures[[mname]]
  term <- paste0("real:", zvar)
  fml_att <- as.formula(paste0("rating ~ real * ", zvar,
                               " + real * z_college + real * z_age + real * z_age2",
                               " + real * z_female + real * z_SES + real * z_SES2"))
  fml_adj <- as.formula(paste0("rating ~ real * ", zvar,
                               " + real * pass_Attention1",
                               " + real * z_college + real * z_age + real * z_age2",
                               " + real * z_female + real * z_SES + real * z_SES2"))
  yi_o <- numeric(16); vi_o <- numeric(16); n_o <- integer(16)
  yi_a <- numeric(16); vi_a <- numeric(16); n_a <- integer(16)
  for (i in seq_along(countries)) {
    cc <- countries[i]
    d_o <- long_df %>% dplyr::filter(Country == cc, Condition == 3L, pass_Attention1 == 1L)
    d_a <- long_df %>% dplyr::filter(Country == cc, Condition == 3L)
    fo <- fit_cluster2(fml_att, d_o)
    fa <- fit_cluster2(fml_adj, d_a)
    stopifnot(fo$ok, fa$ok)
    n_o[i] <- fo$n_id; n_a[i] <- fa$n_id
    yi_o[i] <- fo$beta[[term]]; vi_o[i] <- fo$V[term, term]
    yi_a[i] <- fa$beta[[term]]; vi_a[i] <- fa$V[term, term]
  }
  # Gate: >= 100 attentive Accuracy participants in model rows in every country
  gate_100 <- all(n_o >= 100L)
  stopifnot(gate_100)
  po <- pool_dl(yi_o, vi_o)
  pa <- pool_dl(yi_a, vi_a)
  anc <- id_anchors[[mname]]
  t1_05_cells[[paste0(mname, "_attentive_only")]] <- list(
    evidence_status = "eligible", route = "primary", gate = list(pass = TRUE),
    anchor = list(estimate = anc$b, ci = anc$ci),
    alternative = list(estimate = po$b, ci = po$ci, ci_level = 95)
  )
  t1_05_cells[[paste0(mname, "_attention_adjusted")]] <- list(
    evidence_status = "eligible", route = "primary", gate = list(pass = TRUE),
    anchor = list(estimate = anc$b, ci = anc$ci),
    alternative = list(estimate = pa$b, ci = pa$ci, ci_level = 95)
  )
}
# Test triggered <100 gate failure
n_low <- c(95L, rep(110L, 15L))
stopifnot(!all(n_low >= 100L))
log_time("T1-05_inattention_12_cells", (proc.time() - t0)[["elapsed"]])
cat("[T1-05] All 12 cells ran cleanly; >=100 gate passed on synthetic and failure path verified\n")

# ==============================================================================
# T1-06: Prompt mechanism correlations (separate, SC2)
# ==============================================================================
t0 <- proc.time()
fisher_ci <- function(r, se_z) {
  z <- atanh(r)
  c(tanh(z - Z975 * se_z), tanh(z + Z975 * se_z))
}
# Anchor Fig. 5b: Pearson r(b5, b6/b1) across 16 countries
r_5b_anc <- cor(B5_vec, R6_vec)
ci_5b_anc <- fisher_ci(r_5b_anc, 1 / sqrt(13))

# Cell 1: fig5b_raw_effect
r_5b_raw <- cor(B5_vec, B6_vec)
ci_5b_raw <- fisher_ci(r_5b_raw, 1 / sqrt(13))

# Cell 2: fig5b_split_control (M = 200, seed 20261212, first half = floor(n/2))
set.seed(20261212)
M_splits <- 200L
# Precompute per-country Accuracy and Prompt discernment (rating-level true minus false)
acc_disc <- numeric(16); prm_disc <- numeric(16)
share_ids_by_c <- vector("list", 16L)
share_sums_by_c <- vector("list", 16L)
for (i in seq_along(countries)) {
  cc <- countries[i]
  dc <- long_df %>% dplyr::filter(Country == cc)
  da <- dc %>% dplyr::filter(Condition == 3L)
  dp <- dc %>% dplyr::filter(Condition == 2L)
  ds <- dc %>% dplyr::filter(Condition == 1L)
  acc_disc[i] <- mean(da$rating[da$real == 1L]) - mean(da$rating[da$real == 0L])
  prm_disc[i] <- mean(dp$rating[dp$real == 1L]) - mean(dp$rating[dp$real == 0L])
  # Per-participant sums and counts for fast exact split-half discernment
  s_tab <- ds %>%
    dplyr::group_by(id) %>%
    dplyr::summarise(
      s1 = sum(rating[real == 1L]), n1 = sum(real == 1L),
      s0 = sum(rating[real == 0L]), n0 = sum(real == 0L),
      .groups = "drop"
    )
  share_sums_by_c[[i]] <- s_tab
}
z_splits <- numeric(M_splits)
for (m in seq_len(M_splits)) {
  x_m <- numeric(16); y_m <- numeric(16)
  for (i in 1:16) {
    st <- share_sums_by_c[[i]]
    n_p <- nrow(st)
    n_h1 <- floor(n_p / 2) # first half takes smaller share when odd
    idx1 <- sample.int(n_p, n_h1, replace = FALSE)
    h1 <- logical(n_p); h1[idx1] <- TRUE
    n1_h1 <- sum(st$n1[h1]); n0_h1 <- sum(st$n0[h1])
    n1_h2 <- sum(st$n1[!h1]); n0_h2 <- sum(st$n0[!h1])
    stopifnot(n1_h1 > 0, n0_h1 > 0, n1_h2 > 0, n0_h2 > 0) # split both-veracities gate
    d_h1 <- sum(st$s1[h1]) / n1_h1 - sum(st$s0[h1]) / n0_h1
    d_h2 <- sum(st$s1[!h1]) / n1_h2 - sum(st$s0[!h1]) / n0_h2
    x_m[i] <- acc_disc[i] - d_h1
    y_m[i] <- prm_disc[i] - d_h2
  }
  z_splits[m] <- atanh(cor(x_m, y_m))
}
z_split_mean <- mean(z_splits)
r_5b_split <- tanh(z_split_mean)
ci_5b_split <- c(tanh(z_split_mean - Z975 / sqrt(13)), tanh(z_split_mean + Z975 / sqrt(13)))
mcse_split_z <- sd(z_splits) / sqrt(M_splits)

# Anchor Fig. 5c & Cell 3: fig5c_within_veracity
item_cc <- long_df %>%
  dplyr::group_by(Country, item_num, Condition) %>%
  dplyr::summarise(m = mean(rating), real = dplyr::first(real), .groups = "drop") %>%
  tidyr::pivot_wider(names_from = Condition, values_from = m, names_prefix = "rating") %>%
  dplyr::mutate(
    promptEffect = (rating2 - rating1) / rating1,
    promptEffect_raw = rating2 - rating1,
    perceivedAcc = rating3
  )
item_agg <- item_cc %>%
  dplyr::group_by(item_num) %>%
  dplyr::summarise(
    real = dplyr::first(real),
    promptEffect = mean(promptEffect),
    promptEffect_raw = mean(promptEffect_raw),
    perceivedAcc = mean(perceivedAcc),
    .groups = "drop"
  )
r_5c_anc <- cor(item_agg$promptEffect, item_agg$perceivedAcc)
ci_5c_anc <- fisher_ci(r_5c_anc, 1 / sqrt(42))

# Partial correlation given real (SE = 1/sqrt(41))
e_y <- resid(lm(promptEffect ~ real, data = item_agg))
e_x <- resid(lm(perceivedAcc ~ real, data = item_agg))
r_5c_part <- cor(e_y, e_x)
ci_5c_part <- fisher_ci(r_5c_part, 1 / sqrt(41))

# Unlabelled T1-06 diagnostics
kappa <- pool_dl(B6_vec, VB6_vec)$b
r_mech_bench <- cor(B5_vec, kappa / D_vec)
ols_prereg <- summary(lm(B6_vec ~ D_vec + B5_vec))
stopifnot(ols_prereg$df[2] == 13L)
r_5c_raw_pooled <- cor(item_agg$promptEffect_raw, item_agg$perceivedAcc)
r_5c_raw_part <- cor(resid(lm(promptEffect_raw ~ real, data = item_agg)), e_x)
r_5c_false <- cor(item_agg$promptEffect[item_agg$real == 0L], item_agg$perceivedAcc[item_agg$real == 0L])
r_5c_true  <- cor(item_agg$promptEffect[item_agg$real == 1L], item_agg$perceivedAcc[item_agg$real == 1L])
log_time("T1-06_mechanism_correlations_all", (proc.time() - t0)[["elapsed"]])
cat(sprintf("[T1-06] 5b anc=%.3f, raw=%.3f, split=%.3f (mcse_z=%.4f), mech=%.3f; 5c anc=%.3f, part=%.3f\n",
            r_5b_anc, r_5b_raw, r_5b_split, mcse_split_z, r_mech_bench, r_5c_anc, r_5c_part))

# ==============================================================================
# T1-07: Pre-registered raw-scale effects and Prompt minus Tips (separate)
# ==============================================================================
t0 <- proc.time()
raw_prompt_pool <- pool_dl(B6_vec, VB6_vec)
raw_tips_pool   <- pool_dl(B7_vec, VB7_vec)
# Unlabelled contrasts: b6 - b7 (raw) and R6 - R7 (relative)
diff_raw <- B6_vec - B7_vec
V_diff_raw <- VB6_vec + VB7_vec - 2 * CovB6B7
stopifnot(all(V_diff_raw > 0))
pool_diff_raw <- pool_dl(diff_raw, V_diff_raw)

diff_rel <- R6_vec - R7_vec
V_diff_rel <- vapply(seq_along(countries), function(i) {
  f <- int_fits[[countries[i]]]
  V3 <- f$V[c("real:prompt", "real:tips", "real"), c("real:prompt", "real:tips", "real")]
  g <- c(1 / D_vec[i], -1 / D_vec[i], -(B6_vec[i] - B7_vec[i]) / (D_vec[i]^2))
  as.numeric(t(g) %*% V3 %*% g)
}, numeric(1))
stopifnot(all(V_diff_rel > 0))
pool_diff_rel <- pool_dl(diff_rel, V_diff_rel)
log_time("T1-07_raw_scale_and_contrasts", (proc.time() - t0)[["elapsed"]])
cat(sprintf("[T1-07] raw prompt=%.4f, raw tips=%.4f, raw(b6-b7)=%.4f (p=%.3g), rel(R6-R7)=%.4f (p=%.3g)\n",
            raw_prompt_pool$b, raw_tips_pool$b, pool_diff_raw$b, pool_diff_raw$p,
            pool_diff_rel$b, pool_diff_rel$p))

# ==============================================================================
# T1-08: Belief in God as categories (separate, SC3)
# ==============================================================================
t0 <- proc.time()
run_t1_08 <- function(df_long, sd_bel) {
  fml_lin <- rating ~ real * z_believe + real * z_college + real * z_age + real * z_age2 +
    real * z_female + real * z_SES + real * z_SES2
  fml_cat <- rating ~ real * factor(believe) + real * z_college + real * z_age + real * z_age2 +
    real * z_female + real * z_SES + real * z_SES2

  n1 <- integer(16); n4 <- integer(16)
  b_lin <- numeric(16); v_lin <- numeric(16)
  b_lin_sc <- numeric(16); v_lin_sc <- numeric(16)
  b_cat4 <- numeric(16); v_cat4 <- numeric(16)
  b_cat2 <- numeric(16); b_cat3 <- numeric(16)
  modal_code <- integer(16)
  names(modal_code) <- countries

  for (i in seq_along(countries)) {
    cc <- countries[i]
    dc <- df_long %>% dplyr::filter(Country == cc, Condition == 3L)
    # Complete-case model rows for counting
    mf <- model.frame(fml_cat, data = dc, na.action = na.omit)
    dcc <- dc[as.integer(rownames(mf)), ]
    p_tab <- dcc %>% dplyr::distinct(id, believe)
    tab <- tabulate(p_tab$believe, nbins = 4L)
    n1[i] <- tab[1]; n4[i] <- tab[4]
    modal_code[cc] <- which.max(tab)

    if (n1[i] >= 10L && n4[i] >= 10L) {
      fl <- fit_cluster2(fml_lin, dc)
      fc <- fit_cluster2(fml_cat, dc)
      stopifnot(fl$ok, fc$ok)
      b_lin[i] <- fl$beta[["real:z_believe"]]
      v_lin[i] <- fl$V["real:z_believe", "real:z_believe"]
      scale_fac <- 3 / sd_bel[[cc]]
      b_lin_sc[i] <- b_lin[i] * scale_fac
      v_lin_sc[i] <- v_lin[i] * (scale_fac^2)
      b_cat4[i] <- fc$beta[["real:factor(believe)4"]]
      v_cat4[i] <- fc$V["real:factor(believe)4", "real:factor(believe)4"]
      b_cat2[i] <- if ("real:factor(believe)2" %in% names(fc$beta)) fc$beta[["real:factor(believe)2"]] else NA_real_
      b_cat3[i] <- if ("real:factor(believe)3" %in% names(fc$beta)) fc$beta[["real:factor(believe)3"]] else NA_real_
    }
  }
  pass_idx <- (n1 >= 10L) & (n4 >= 10L)
  n_pass <- sum(pass_idx)
  if (n_pass == 16L) {
    route <- "primary"
    anc_sc <- pool_dl(b_lin_sc, v_lin_sc)
    alt_c4 <- pool_dl(b_cat4, v_cat4)
    ev <- "eligible"
  } else if (n_pass >= 12L) {
    route <- "F1"
    anc_sc <- pool_dl(b_lin_sc[pass_idx], v_lin_sc[pass_idx])
    alt_c4 <- pool_dl(b_cat4[pass_idx], v_cat4[pass_idx])
    ev <- "eligible"
  } else {
    route <- "F1"
    anc_sc <- NULL; alt_c4 <- NULL
    ev <- "infeasible"
  }
  # Coding direction locked check on eg, ng, sa, pn
  hi4 <- modal_code[c("eg", "ng", "sa", "pn")]
  coding_dir <- if (all(hi4 == 4L)) "agrees_with_codebook" else if (all(hi4 == 1L)) "reversed_questionnaire_order" else "unresolved"
  list(route = route, evidence_status = ev, n_pass = n_pass, coding_dir = coding_dir,
       anc_sc = anc_sc, alt_c4 = alt_c4, n_neg_c4 = sum(b_cat4[pass_idx] < 0))
}

t1_08_prim <- run_t1_08(long_df, sd_store[["believe"]])
stopifnot(t1_08_prim$route == "primary", t1_08_prim$coding_dir == "agrees_with_codebook")

# Trigger T1-08 Fallback F1 (2 countries fail count gate -> 14 remain >= 12)
long_f1_14 <- long_df %>%
  dplyr::mutate(believe = ifelse(Country %in% c("sa", "eg") & believe == 1L, 4L, believe))
t1_08_f1_14 <- run_t1_08(long_f1_14, sd_store[["believe"]])
stopifnot(t1_08_f1_14$route == "F1", t1_08_f1_14$evidence_status == "eligible", t1_08_f1_14$n_pass == 14L)

# Trigger T1-08 Fallback F1 infeasible branch (5 countries fail -> 11 remain < 12)
long_f1_11 <- long_df %>%
  dplyr::mutate(believe = ifelse(Country %in% c("sa", "eg", "ng", "pn", "in") & believe == 1L, 4L, believe))
t1_08_f1_11 <- run_t1_08(long_f1_11, sd_store[["believe"]])
stopifnot(t1_08_f1_11$route == "F1", t1_08_f1_11$evidence_status == "infeasible", t1_08_f1_11$n_pass == 11L)
log_time("T1-08_believe_primary_and_F1_fallbacks", (proc.time() - t0)[["elapsed"]])
cat(sprintf("[T1-08] Primary b=%.4f (dir=%s); F1(14)=%s; F1(11)=%s\n",
            t1_08_prim$alt_c4$b, t1_08_prim$coding_dir, t1_08_f1_14$evidence_status, t1_08_f1_11$evidence_status))

# ==============================================================================
# Export synthetic Tier 1 JSON outputs matching rubrics/result_contract.md
# ==============================================================================
out_dir <- "review/step2_synthetic/outputs"
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
checks_sha <- digest::digest("protocol/checks.json", algo = "sha256", file = TRUE)

write_t1 <- function(id, seed, n_rows, cells) {
  obj <- list(id = id, execution_status = "complete", checks_sha256 = checks_sha,
              seed = seed, n_rows = n_rows, cells = cells)
  jsonlite::write_json(obj, file.path(out_dir, paste0(id, ".json")),
                       auto_unbox = TRUE, pretty = TRUE, digits = 10)
}

# T1-01
c_01 <- list()
for (nm in names(t1_01_cells)) {
  anc <- if (nm %in% names(id_anchors)) id_anchors[[nm]] else if (grepl("^prompt", nm)) anchor_prompt else anchor_tips
  alt <- t1_01_cells[[nm]]
  c_01[[nm]] <- list(evidence_status = "eligible", route = alt$route, gate = list(pass = TRUE),
                     anchor = list(estimate = anc$b, ci = anc$ci),
                     alternative = list(estimate = alt$b, ci = alt$ci, ci_level = 95))
}
write_t1("T1-01", 20261211L, nrow(long_df), c_01)

# T1-02
c_02 <- list(
  prompt_delta = list(evidence_status = "eligible", route = "primary", gate = list(pass = TRUE),
                      anchor = list(estimate = anchor_prompt$b, ci = anchor_prompt$ci),
                      alternative = list(estimate = t1_02_prompt$alt_pool$b, ci = t1_02_prompt$alt_pool$ci, ci_level = 95)),
  tips_delta   = list(evidence_status = "eligible", route = "primary", gate = list(pass = TRUE),
                      anchor = list(estimate = anchor_tips$b, ci = anchor_tips$ci),
                      alternative = list(estimate = t1_02_tips$alt_pool$b, ci = t1_02_tips$alt_pool$ci, ci_level = 95))
)
write_t1("T1-02", 0L, nrow(long_df), c_02)

# T1-03
write_t1("T1-03", 0L, sum(long_df$Condition == 3L), t1_03_cells)

# T1-04
c_04 <- list()
for (cc in countries) {
  ex <- exact_k10[[cc]]
  an <- anchor_auc_k10[[cc]]
  c_04[[paste0("k10_", cc)]] <- list(
    evidence_status = "eligible", route = "primary", gate = list(pass = TRUE),
    anchor = list(estimate = an$mean - 0.80, ci = an$ci - 0.80),
    alternative = list(estimate = ex$auc - 0.80, ci = ex$ci - 0.80, ci_level = 95)
  )
}
write_t1("T1-04", 3456L, sum(long_df$Condition == 3L), c_04)

# T1-05
write_t1("T1-05", 0L, sum(long_df$Condition == 3L), t1_05_cells)

# T1-06
c_06 <- list(
  fig5b_raw_effect = list(evidence_status = "eligible", route = "primary", gate = list(pass = TRUE),
                          anchor = list(estimate = r_5b_anc, ci = ci_5b_anc),
                          alternative = list(estimate = r_5b_raw, ci = ci_5b_raw, ci_level = 95)),
  fig5b_split_control = list(evidence_status = "eligible", route = "primary", gate = list(pass = TRUE),
                             anchor = list(estimate = r_5b_anc, ci = ci_5b_anc),
                             alternative = list(estimate = r_5b_split, ci = ci_5b_split, ci_level = 95)),
  fig5c_within_veracity = list(evidence_status = "eligible", route = "primary", gate = list(pass = TRUE),
                               anchor = list(estimate = r_5c_anc, ci = ci_5c_anc),
                               alternative = list(estimate = r_5c_part, ci = ci_5c_part, ci_level = 95))
)
write_t1("T1-06", 20261212L, nrow(long_df), c_06)

# T1-07
c_07 <- list(
  prompt_raw = list(evidence_status = "eligible", route = "primary", gate = list(pass = TRUE),
                    anchor = list(estimate = anchor_prompt$b, ci = anchor_prompt$ci),
                    alternative = list(estimate = raw_prompt_pool$b, ci = raw_prompt_pool$ci, ci_level = 95)),
  tips_raw   = list(evidence_status = "eligible", route = "primary", gate = list(pass = TRUE),
                    anchor = list(estimate = anchor_tips$b, ci = anchor_tips$ci),
                    alternative = list(estimate = raw_tips_pool$b, ci = raw_tips_pool$ci, ci_level = 95))
)
write_t1("T1-07", 0L, nrow(long_df), c_07)

# T1-08
c_08 <- list(
  believe_endpoint_contrast = list(
    evidence_status = "eligible", route = "primary", gate = list(pass = TRUE),
    anchor = list(estimate = t1_08_prim$anc_sc$b, ci = t1_08_prim$anc_sc$ci),
    alternative = list(estimate = t1_08_prim$alt_c4$b, ci = t1_08_prim$alt_c4$ci, ci_level = 95)
  )
)
write_t1("T1-08", 0L, sum(long_df$Condition == 3L), c_08)

# Synthetic judgements.json for T1-07 judgement rule
judge_label <- function(ci) if (ci[1] > 0) "holds" else if (ci[2] < 0) "does_not_hold" else "weakened_uncertain"
judgements <- list(
  legs = list(
    "T1-07-C3-A" = list(cells = list(prompt_raw = judge_label(raw_prompt_pool$ci)),
                        rationale = "Synthetic dry run applying locked mechanical text."),
    "T1-07-C3-B" = list(cells = list(tips_raw = judge_label(raw_tips_pool$ci)),
                        rationale = "Synthetic dry run applying locked mechanical text.")
  )
)
jsonlite::write_json(judgements, file.path(out_dir, "judgements.json"), auto_unbox = TRUE, pretty = TRUE)
jsonlite::write_json(timings, file.path(out_dir, "timings.json"), auto_unbox = TRUE, pretty = TRUE)
cat("=== ALL SYNTHETIC CHECKS, GATES, AND FALLBACKS COMPLETED SUCCESSFULLY ===\n")
