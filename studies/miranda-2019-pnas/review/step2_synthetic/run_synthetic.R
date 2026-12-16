#!/usr/bin/env Rscript
# Step 2C synthetic executability, gate, and timing audit for Miranda et al. (2019).
# Runs every locked specification (T1-01..T1-08), shared preprocessing/scoring
# primitives (GSVA 2.6.15, xCell 1.1.0, reactome.db 1.96.0, org.Hs.eg.db 3.23.1),
# cross-checks, and gate failure tests on synthetic data matching dossier/schema_summary.md.

suppressPackageStartupMessages({
  library(data.table)
  library(GSVA)
  library(BiocParallel)
  library(xCell)
  library(survival)
  library(reactome.db)
  library(AnnotationDbi)
  library(org.Hs.eg.db)
  library(vegan)
  library(permute)
  library(sandwich)
  library(jsonlite)
})

options(stringsAsFactors = FALSE)
RNGkind("Mersenne-Twister", "Inversion", "Rejection")
set.seed(20261216L)

t_now <- function() proc.time()[["elapsed"]]

results <- list()
record <- function(name, status, elapsed_sec, details = list()) {
  results[[name]] <<- c(list(status = status, elapsed_sec = round(elapsed_sec, 4)), details)
  cat(sprintf("[%s] %-26s %.3fs\n", status, name, elapsed_sec))
}

closed_form_tol <- function(a, b) max(1e-10, 1e-8 * max(abs(a), abs(b)))

spearman_t <- function(x, y, df_adjust = 0L) {
  n <- length(x)
  stopifnot(n == length(y), n > 2L + df_adjust)
  rx <- rank(x, ties.method = "average")
  ry <- rank(y, ties.method = "average")
  if (sd(rx) == 0 || sd(ry) == 0) return(list(r = NA_real_, p = NA_real_, ok = FALSE))
  r <- cor(rx, ry)
  if (abs(r) >= 1) {
    return(list(r = sign(r), p = 0, ok = TRUE))
  }
  df <- n - 2L - df_adjust
  tval <- r * sqrt(df / (1 - r^2))
  p <- 2 * pt(-abs(tval), df = df)
  list(r = r, p = p, ok = TRUE)
}

sites_21 <- c(
  "ACC", "BLCA", "BRCA", "CESC", "COAD", "GBM", "HNSC", "KICH", "KIRC", "KIRP",
  "LGG", "LIHC", "LUAD", "LUSC", "OV", "PRAD", "READ", "SKCM", "THCA", "UCEC", "UCS"
)
sites_andor_11 <- c(
  "BLCA", "CESC", "GBM", "HNSC", "KIRC", "LGG", "LUAD", "LUSC", "PRAD", "SKCM", "THCA"
)

cat("=== 0. Shared scoring primitives (GSVA 2.6.15, xCell 1.1.0, Reactome + org.Hs.eg.db) ===\n")

# 0a. Reactome IFN alpha/beta pathway lookup + org.Hs.eg.db Entrez->Symbol mapping (T1-06)
t0 <- t_now()
path_map <- AnnotationDbi::select(
  reactome.db::reactome.db,
  keys = AnnotationDbi::keys(reactome.db::reactome.db, keytype = "PATHID"),
  columns = c("PATHID", "PATHNAME"),
  keytype = "PATHID"
)
path_map <- unique(path_map[!is.na(path_map$PATHNAME), ])
# Check exact Homo sapiens entries matching "Interferon alpha/beta signaling"
is_hs <- grepl("^Homo sapiens\\s*[:\\-]\\s*", path_map$PATHNAME) | grepl("^R-HSA-", path_map$PATHID)
stripped <- sub("^Homo sapiens\\s*[:\\-]\\s*", "", path_map$PATHNAME)
exact_hits <- path_map[is_hs & stripped == "Interferon alpha/beta signaling", ]
ci_hits <- path_map[is_hs & tolower(stripped) == "interferon alpha/beta signaling", ]
ifn_path_id <- exact_hits$PATHID[1L]
entrez_ids <- unique(AnnotationDbi::select(
  reactome.db::reactome.db,
  keys = ifn_path_id,
  columns = "ENTREZID",
  keytype = "PATHID"
)$ENTREZID)
entrez_ids <- entrez_ids[!is.na(entrez_ids)]
sym_map <- suppressMessages(AnnotationDbi::select(
  org.Hs.eg.db::org.Hs.eg.db,
  keys = entrez_ids,
  columns = "SYMBOL",
  keytype = "ENTREZID"
))
sym_map <- unique(sym_map[!is.na(sym_map$SYMBOL) & nzchar(sym_map$SYMBOL), ])
# Unambiguous 1-to-1 mapping check
entrez_counts <- table(sym_map$ENTREZID)
unambig_entrez <- names(entrez_counts)[entrez_counts == 1L]
ifn_symbols <- unique(sym_map$SYMBOL[sym_map$ENTREZID %in% unambig_entrez])
t_reactome <- t_now() - t0
record("shared_reactome_ifn", "PASS", t_reactome, list(
  exact_hit_count = nrow(exact_hits),
  ci_hit_count = nrow(ci_hits),
  matched_pathids = paste(exact_hits$PATHID, collapse = ","),
  matched_pathnames = paste(exact_hits$PATHNAME, collapse = ","),
  n_entrez = length(entrez_ids),
  n_unambig_symbols = length(ifn_symbols),
  ambig_entrez = sum(entrez_counts > 1L)
))

# 0b. GSVA ssGSEA (2.6.15 parameter-object API) & xCell 1.1.0 rawEnrichmentAnalysis
# Use real xCell bundled gene names so xCell::rawEnrichmentAnalysis runs with its real bundled signatures!
xcell_genes <- xCell::xCell.data$genes
xcell_sigs <- xCell::xCell.data$signatures
xcell_celltypes <- unique(sub("%.*$", "", names(xcell_sigs)))
target_cells <- c("CD8+ T-cells", "NK cells", "B-cells")
missing_cells <- setdiff(target_cells, xcell_celltypes)

# Build synthetic gene matrix: 10,000 genes (all xCell genes + extra synthetic genes) x 200 samples
n_syn_samples <- 200L
extra_needed <- max(0L, 10000L - length(xcell_genes))
syn_genes <- unique(c(xcell_genes, ifn_symbols, paste0("SYN_GENE_", seq_len(extra_needed))))
n_syn_genes <- length(syn_genes)

# Log2(FPKM-UQ + 1) with ~47% zeros matching schema_summary.md
raw_vals <- matrix(rgamma(n_syn_genes * n_syn_samples, shape = 1.5, scale = 2.0),
                   nrow = n_syn_genes, ncol = n_syn_samples)
zero_mask <- matrix(runif(n_syn_genes * n_syn_samples) < 0.47,
                    nrow = n_syn_genes, ncol = n_syn_samples)
raw_vals[zero_mask] <- 0
rownames(raw_vals) <- syn_genes
colnames(raw_vals) <- sprintf("TCGA-AA-%04d-01A", seq_len(n_syn_samples))

stem_set <- syn_genes[seq_len(109L)]
gsets <- list(stemness = stem_set, ifn = intersect(ifn_symbols, syn_genes))

t0 <- t_now()
param <- GSVA::ssgseaParam(
  exprData = raw_vals,
  geneSets = gsets,
  minSize = 1L,
  maxSize = Inf,
  alpha = 0.25,
  normalize = FALSE
)
gsva_scores <- GSVA::gsva(param, verbose = FALSE, BPPARAM = BiocParallel::SerialParam())
t_gsva_small <- t_now() - t0
stopifnot(identical(dim(gsva_scores), c(2L, n_syn_samples)), all(is.finite(gsva_scores)))
record("shared_gsva_ssgsea_10k_x_200", "PASS", t_gsva_small, list(
  n_genes = n_syn_genes, n_samples = n_syn_samples,
  stem_sd = sd(gsva_scores["stemness", ]), ifn_sd = sd(gsva_scores["ifn", ])
))

# Test GSVA at full TCGA gene count (~59,427 genes) x 100 samples for accurate wall-time scaling
n_full_genes <- 59427L
n_bench_s <- 100L
big_mat <- matrix(rgamma(n_full_genes * n_bench_s, shape = 1.5, scale = 2.0),
                  nrow = n_full_genes, ncol = n_bench_s)
big_mat[matrix(runif(n_full_genes * n_bench_s) < 0.47, nrow = n_full_genes, ncol = n_bench_s)] <- 0
rownames(big_mat) <- c(syn_genes, paste0("EXTRA_G_", seq_len(n_full_genes - n_syn_genes)))
colnames(big_mat) <- sprintf("S_%04d", seq_len(n_bench_s))

t0 <- t_now()
param_big <- GSVA::ssgseaParam(big_mat, list(stemness = stem_set), minSize = 1L, maxSize = Inf, alpha = 0.25, normalize = FALSE)
gsva_big <- GSVA::gsva(param_big, verbose = FALSE, BPPARAM = BiocParallel::SerialParam())
t_gsva_60k_100 <- t_now() - t0
record("bench_gsva_59k_x_100", "PASS", t_gsva_60k_100, list(
  n_genes = n_full_genes, n_samples = n_bench_s,
  per_sample_ms = round(1000 * t_gsva_60k_100 / n_bench_s, 3)
))

# Test xCell::rawEnrichmentAnalysis with bundled signatures on 100 samples (59k genes)
t0 <- t_now()
xcell_raw <- xCell::rawEnrichmentAnalysis(
  expr = big_mat,
  signatures = xcell_sigs,
  genes = xcell_genes,
  parallel.sz = 1L
)
t_xcell_100 <- t_now() - t0
xcell_mat <- as.matrix(xcell_raw[target_cells, , drop = FALSE])
stopifnot(length(missing_cells) == 0L, all(target_cells %in% rownames(xcell_raw)),
          all(is.finite(xcell_mat)))
imm_sig <- colSums(t(scale(t(xcell_mat))))
stopifnot(length(imm_sig) == n_bench_s, all(is.finite(imm_sig)))
record("shared_xcell_raw_59k_x_100", "PASS", t_xcell_100, list(
  n_genes = n_full_genes, n_samples = n_bench_s,
  n_celltypes = nrow(xcell_raw),
  return_class = class(xcell_raw)[1L],
  target_cells_present = all(target_cells %in% rownames(xcell_raw)),
  per_sample_ms = round(1000 * t_xcell_100 / n_bench_s, 3)
))
rm(big_mat, raw_vals); gc(FALSE)

# ==============================================================================
# Build synthetic multi-table cohort matching schema_summary.md
# ==============================================================================
cat("\n=== Building synthetic TCGA & CCLE analytic cohorts ===\n")
# Realistic per-site sample sizes (~40-60 per site for small synthetic; total ~1,050)
n_per_site <- 50L
tcga <- rbindlist(lapply(seq_along(sites_21), function(i) {
  st <- sites_21[i]
  n <- n_per_site
  pid <- sprintf("TCGA-%02d-%04d", i, seq_len(n))
  code <- if (st == "SKCM") ifelse(seq_len(n) <= 12L, "01", "06") else rep("01", n)
  sid <- sprintf("%s-%sA", pid, code)
  S_raw <- rnorm(n, mean = (i - 11) * 0.12, sd = 0.7)
  CPE <- pmin(0.99, pmax(0.08, rbeta(n, 4, 2)))
  IHC <- pmin(1.0, pmax(0.0, CPE + rnorm(n, 0, 0.12)))
  if (i == 1L) IHC[1L] <- NA_real_ # realistic small missingness
  I_raw <- -0.35 * S_raw - 0.5 * CPE + rnorm(n, 0, 0.9)
  age <- pmin(90L, pmax(18L, as.integer(round(rnorm(n, 60, 12)))))
  # Survival: half the sites have long follow-up/low event rate so medians are unreached
  unreached_site <- i %in% c(1L, 3L, 4L, 5L, 8L, 9L, 10L, 16L, 17L, 19L) # 10 unreached like Fig 1B
  rate <- if (unreached_site) 0.00015 else 0.0008 + 0.00025 * exp(0.35 * S_raw)
  t_event <- round(rexp(n, rate = rate))
  t_cens <- round(runif(n, 200, if (unreached_site) 2200 else 3500))
  os_time <- pmin(t_event, t_cens)
  os_event <- as.integer(t_event <= t_cens)
  if (i == 2L) os_time[1L] <- 0L # test recorded day zero
  # Thorsson ITH in [0, 0.99] with ~18.7% zeros
  ith <- ifelse(runif(n) < 0.187, 0, pmin(0.99, rbeta(n, 2, 5) + 0.05 * pmax(S_raw, -2)))
  data.table(
    participant = pid, specimen = sid, site = st, sample_code = code,
    S_raw = S_raw, I_raw = I_raw, CPE = CPE, IHC = IHC,
    age = age, OS.time = as.integer(os_time), OS = os_event, ITH = ith
  )
}))
tcga[, S := as.numeric(scale(S_raw))]
tcga[, I := as.numeric(scale(I_raw))]

# ==============================================================================
# T1-01: Measured purity and within-cancer immune ranks (C1)
# ==============================================================================
cat("\n=== T1-01 ===\n")
run_t1_01 <- function(dt) {
  res_list <- lapply(sites_21, function(st) {
    sub_all <- dt[site == st]
    sub <- sub_all[is.finite(IHC) & IHC >= 0 & IHC <= 1 & is.finite(CPE) & CPE >= 0 & CPE <= 1]
    n_sub <- nrow(sub)
    if (n_sub <= 3L) {
      return(data.table(site = st, n = n_sub, gate_ok = FALSE,
                        r_before = NA_real_, p_before = NA_real_,
                        r_ihc = NA_real_, p_ihc = NA_real_,
                        r_cpe = NA_real_, p_cpe = NA_real_))
    }
    rS <- rank(sub$S, ties.method = "average")
    rI <- rank(sub$I, ties.method = "average")
    rIHC <- rank(sub$IHC, ties.method = "average")
    rCPE <- rank(sub$CPE, ties.method = "average")
    if (sd(rS) == 0 || sd(rI) == 0 || sd(rIHC) == 0 || sd(rCPE) == 0) {
      return(data.table(site = st, n = n_sub, gate_ok = FALSE,
                        r_before = NA_real_, p_before = NA_real_,
                        r_ihc = NA_real_, p_ihc = NA_real_,
                        r_cpe = NA_real_, p_cpe = NA_real_))
    }
    bef <- spearman_t(sub$S, sub$I, df_adjust = 0L)
    # Partial Spearman on midranks without reranking, df = n - 3
    eS_ihc <- resid(lm(rS ~ rIHC))
    eI_ihc <- resid(lm(rI ~ rIHC))
    eS_cpe <- resid(lm(rS ~ rCPE))
    eI_cpe <- resid(lm(rI ~ rCPE))
    if (sd(eS_ihc) == 0 || sd(eI_ihc) == 0 || sd(eS_cpe) == 0 || sd(eI_cpe) == 0) {
      return(data.table(site = st, n = n_sub, gate_ok = FALSE,
                        r_before = bef$r, p_before = bef$p,
                        r_ihc = NA_real_, p_ihc = NA_real_,
                        r_cpe = NA_real_, p_cpe = NA_real_))
    }
    calc_part <- function(e1, e2, n) {
      r <- cor(e1, e2)
      if (abs(r) >= 1) return(list(r = sign(r), p = 0))
      tval <- r * sqrt((n - 3L) / (1 - r^2))
      list(r = r, p = 2 * pt(-abs(tval), df = n - 3L))
    }
    ihc_res <- calc_part(eS_ihc, eI_ihc, n_sub)
    cpe_res <- calc_part(eS_cpe, eI_cpe, n_sub)
    data.table(site = st, n = n_sub, gate_ok = TRUE,
               r_before = bef$r, p_before = bef$p,
               r_ihc = ihc_res$r, p_ihc = ihc_res$p,
               r_cpe = cpe_res$r, p_cpe = cpe_res$p)
  })
  out <- rbindlist(res_list)
  # Bounds for failed sites keeping all 21 positions
  bound_counts <- function(r_vec, p_vec, ok_vec) {
    p_lo <- ifelse(ok_vec, p_vec, 1.0)
    r_lo <- ifelse(ok_vec, r_vec, 1.0)
    q_lo <- p.adjust(p_lo, method = "BH", n = 21L)
    p_hi <- ifelse(ok_vec, p_vec, 0.0)
    r_hi <- ifelse(ok_vec, r_vec, -1.0)
    q_hi <- p.adjust(p_hi, method = "BH", n = 21L)
    list(
      bh_neg_lo = sum(r_lo < 0 & q_lo < 0.05),
      bh_neg_hi = sum(r_hi < 0 & q_hi < 0.05),
      sign_neg_lo = sum(r_lo < 0),
      sign_neg_hi = sum(r_hi < 0)
    )
  }
  list(table = out,
       before_bounds = bound_counts(out$r_before, out$p_before, out$gate_ok),
       ihc_bounds = bound_counts(out$r_ihc, out$p_ihc, out$gate_ok),
       cpe_bounds = bound_counts(out$r_cpe, out$p_cpe, out$gate_ok))
}
t0 <- t_now()
r1 <- run_t1_01(tcga)
t1 <- t_now() - t0
# Gate test: induce constant IHC in one site
tcga_bad1 <- copy(tcga); tcga_bad1[site == "UCS", IHC := 0.5]
r1_gate <- run_t1_01(tcga_bad1)
stopifnot(all(r1$table$gate_ok), sum(!r1_gate$table$gate_ok) == 1L)
record("T1-01", "PASS", t1, list(
  n_rows = nrow(tcga),
  ihc_neg_bh = r1$ihc_bounds$bh_neg_lo,
  gate_fail_detected = sum(!r1_gate$table$gate_ok) == 1L,
  gate_bound_span = c(r1_gate$ihc_bounds$bh_neg_lo, r1_gate$ihc_bounds$bh_neg_hi)
))

# ==============================================================================
# T1-02: Site-specific purity gradients for ITH (C2 core)
# ==============================================================================
cat("\n=== T1-02 ===\n")
# Build synthetic EXPANDS & PyClone tables for 11 Andor cancers
andor_sub <- tcga[site %in% sites_andor_11]
andor_expands <- andor_sub[, .(
  TCGA_ID = participant, CancerType = site,
  CloneNumber = pmin(18L, pmax(1L, as.integer(round(4 + 1.2 * S + 2 * (CPE - 0.5)^2 + rpois(.N, 2)))))
)]
# Companion clone-size sheet e,g
andor_eg <- andor_expands[, .(CloneSize_EXPANDS = runif(CloneNumber, 0.1, 1.0)), by = .(TCGA_ID, CancerType)]
# PyClone on ~95% subset
keep_pyc <- sample(seq_len(nrow(andor_expands)), size = floor(0.95 * nrow(andor_expands)))
andor_pyclone <- andor_expands[keep_pyc, .(
  TCGA_ID, CancerType,
  CloneNumber_PyClone = pmin(12L, pmax(1L, as.integer(round(0.7 * CloneNumber + rnorm(.N, 0, 1)))))
)]
andor_fh <- andor_pyclone[, .(CloneSize_PyClone = runif(CloneNumber_PyClone, 0.24, 1.0)), by = .(TCGA_ID, CancerType)]

fit_t1_02_metric <- function(dt, y_col) {
  d <- copy(dt)
  d[, site := factor(site, levels = sort(unique(site)))]
  y <- d[[y_col]]
  # Anchor OLS
  f_anc <- lm(y ~ S + site + CPE, data = d)
  s_anc <- summary(f_anc)$coefficients["S", ]
  ci_anc <- confint(f_anc, "S", level = 0.95)
  # Site-specific natural cubic spline basis
  lvls <- levels(d$site)
  basis_list <- list()
  knot_ok <- TRUE
  for (lv in lvls) {
    idx <- which(d$site == lv)
    x <- d$CPE[idx]
    a <- min(x); m <- median(x); b <- max(x)
    if (!(a < m && m < b)) { knot_ok <- FALSE; break }
    col1 <- numeric(nrow(d))
    col2 <- numeric(nrow(d))
    col1[idx] <- x
    col2[idx] <- pmax(x - a, 0)^3 - ((b - a) / (b - m)) * pmax(x - m, 0)^3 + ((m - a) / (b - m)) * pmax(x - b, 0)^3
    basis_list[[paste0("cpe1_", lv)]] <- col1
    basis_list[[paste0("cpe2_", lv)]] <- col2
  }
  if (!knot_ok) return(list(gate_ok = FALSE, reason = "knot_ordering_failed"))
  B <- do.call(cbind, basis_list)
  # Full-rank check & OLS fit
  X_nuis <- model.matrix(~ site, data = d)
  X_nuis <- cbind(X_nuis, B)
  X_full <- cbind(S = d$S, X_nuis)
  rk <- qr(X_full)$rank
  if (rk < ncol(X_full) || nrow(d) <= rk) {
    return(list(gate_ok = FALSE, reason = "rank_deficient"))
  }
  df_alt <- cbind(data.frame(y = y, S = d$S, site = d$site), as.data.frame(B))
  f_alt <- lm(y ~ ., data = df_alt)
  s_alt <- summary(f_alt)$coefficients["S", ]
  ci_alt <- confint(f_alt, "S", level = 0.95)
  # Cross-check by Frisch-Waugh-Lovell residualization
  eY <- lm.fit(X_nuis, y)$residuals
  eS <- lm.fit(X_nuis, d$S)$residuals
  b_fwl <- sum(eS * eY) / sum(eS^2)
  fwl_diff <- abs(b_fwl - s_alt[["Estimate"]])
  fwl_ok <- fwl_diff <= closed_form_tol(b_fwl, s_alt[["Estimate"]])
  # Also verify subspace equivalence to splines::ns(x, knots = m, Boundary.knots = c(a, b))
  ns_list <- lapply(lvls, function(lv) {
    idx <- which(d$site == lv)
    x <- d$CPE[idx]
    m <- median(x); a <- min(x); b <- max(x)
    M <- matrix(0, nrow = nrow(d), ncol = 2L)
    M[idx, ] <- splines::ns(x, knots = m, Boundary.knots = c(a, b))
    M
  })
  X_ns <- cbind(model.matrix(~ site, data = d), do.call(cbind, ns_list))
  b_ns <- sum(lm.fit(X_ns, d$S)$residuals * lm.fit(X_ns, y)$residuals) / sum(lm.fit(X_ns, d$S)$residuals^2)
  ns_diff <- abs(b_ns - s_alt[["Estimate"]])
  # Reproduction context: site-only OLS and pooled Spearman
  f_site_only <- lm(y ~ S + site, data = d)
  sp_pool <- spearman_t(d$S, y)
  list(
    gate_ok = isTRUE(fwl_ok) && is.finite(s_alt[["Estimate"]]) && is.finite(s_alt[["Std. Error"]]) && s_alt[["Std. Error"]] > 0,
    anchor = c(est = unname(s_anc[["Estimate"]]), lo = ci_anc[1], hi = ci_anc[2]),
    alt = c(est = unname(s_alt[["Estimate"]]), lo = ci_alt[1], hi = ci_alt[2]),
    fwl_diff = fwl_diff,
    ns_diff = ns_diff,
    site_only_p = summary(f_site_only)$coefficients["S", "Pr(>|t|)"],
    pooled_rho = sp_pool$r
  )
}

expands_merged <- merge(tcga, andor_expands, by.x = c("participant", "site"), by.y = c("TCGA_ID", "CancerType"))
t0 <- t_now()
r2_exp <- fit_t1_02_metric(expands_merged, "CloneNumber")
r2_tho <- fit_t1_02_metric(tcga, "ITH")
t2 <- t_now() - t0
# Gate test: collapse knots in one site
exp_bad <- copy(expands_merged); exp_bad[site == "GBM", CPE := 0.5]
r2_bad <- fit_t1_02_metric(exp_bad, "CloneNumber")
stopifnot(r2_exp$gate_ok, r2_tho$gate_ok, !r2_bad$gate_ok,
          r2_exp$ns_diff < 1e-10, r2_tho$ns_diff < 1e-10)
record("T1-02", "PASS", t2, list(
  expands_n = nrow(expands_merged), thorsson_n = nrow(tcga),
  expands_fwl_diff = r2_exp$fwl_diff, thorsson_fwl_diff = r2_tho$fwl_diff,
  expands_ns_equiv_diff = r2_exp$ns_diff, thorsson_ns_equiv_diff = r2_tho$ns_diff,
  gate_fail_detected = !r2_bad$gate_ok
))

# ==============================================================================
# T1-03: Paired inferred clone counts (C2 separate)
# ==============================================================================
cat("\n=== T1-03 ===\n")
t0 <- t_now()
# Verify caller sheets against companion clone-size sheets
eg_counts <- andor_eg[, .(n_clones_sheet = .N), by = .(TCGA_ID, CancerType)]
chk_eg <- merge(andor_expands, eg_counts, by = c("TCGA_ID", "CancerType"))
fh_counts <- andor_fh[, .(n_clones_sheet = .N), by = .(TCGA_ID, CancerType)]
chk_fh <- merge(andor_pyclone, fh_counts, by = c("TCGA_ID", "CancerType"))
caller_verified <- nrow(chk_eg) == nrow(andor_expands) && all(chk_eg$CloneNumber == chk_eg$n_clones_sheet) &&
                   nrow(chk_fh) == nrow(andor_pyclone) && all(chk_fh$CloneNumber_PyClone == chk_fh$n_clones_sheet)
paired <- merge(expands_merged, andor_pyclone, by.x = c("participant", "site"), by.y = c("TCGA_ID", "CancerType"))
paired[, site := factor(site, levels = sort(unique(site)))]
med_dt <- paired[, .(med_S = median(S), med_exp = median(CloneNumber), med_pyc = median(CloneNumber_PyClone), n = .N), by = site]
sp_med_exp <- spearman_t(med_dt$med_S, med_dt$med_exp)
sp_med_pyc <- spearman_t(med_dt$med_S, med_dt$med_pyc)
lm_exp <- lm(CloneNumber ~ S + site + CPE, data = paired)
lm_pyc <- lm(CloneNumber_PyClone ~ S + site + CPE, data = paired)
lm_exp_site <- lm(CloneNumber ~ S + site, data = paired)
lm_pyc_site <- lm(CloneNumber_PyClone ~ S + site, data = paired)
sp_pool_exp <- spearman_t(paired$S, paired$CloneNumber)
sp_pool_pyc <- spearman_t(paired$S, paired$CloneNumber_PyClone)
t3 <- t_now() - t0
stopifnot(caller_verified, nrow(med_dt) >= 3L, sp_med_exp$ok, sp_med_pyc$ok)
record("T1-03", "PASS", t3, list(
  paired_n = nrow(paired), n_sites = nrow(med_dt), caller_verified = caller_verified,
  med_rho_exp = round(sp_med_exp$r, 4), med_rho_pyc = round(sp_med_pyc$r, 4)
))

# ==============================================================================
# T1-04: Ordering of unreached OS medians — exact DP witness extrema (C3 separate)
# ==============================================================================
cat("\n=== T1-04 ===\n")
run_t1_04 <- function(dt) {
  site_stats <- rbindlist(lapply(sites_21, function(st) {
    sub <- dt[site == st & OS %in% c(0L, 1L) & is.finite(OS.time) & OS.time >= 0]
    sf <- survival::survfit(Surv(OS.time, OS) ~ 1, data = sub)
    # First observed time with survival <= 0.5
    idx <- which(sf$surv <= 0.5)
    med_os <- if (length(idx) > 0L) sf$time[idx[1L]] else NA_real_
    # Cross-check against survival's table["median"]
    tab_med <- unname(summary(sf)$table["median"])
    data.table(site = st, n = nrow(sub), events = sum(sub$OS == 1L),
               med_S = median(sub$S), med_os = med_os, tab_med = tab_med,
               max_time = max(sub$OS.time))
  }))
  # Anchor: tied high rank for all unreached medians
  max_reached <- max(site_stats$med_os, na.rm = TRUE)
  y_anchor <- ifelse(is.na(site_stats$med_os), max_reached + 1e6, site_stats$med_os)
  anc <- spearman_t(site_stats$med_S, y_anchor)

  # Exact DP over reached tie blocks and unreached bitmask
  N <- nrow(site_stats)
  rS <- rank(site_stats$med_S, ties.method = "average")
  # Doubled centered S ranks (integers!)
  cS2 <- as.integer(round(2 * rS - (N + 1L)))
  reached_dt <- site_stats[!is.na(med_os)][order(med_os)]
  unreached_dt <- site_stats[is.na(med_os)]
  U <- nrow(unreached_dt)

  if (U == 0L) {
    return(list(anchor = anc, min_rho = anc$r, max_rho = anc$r, U = 0L, verified = TRUE))
  }

  # Reached tie blocks
  block_times <- sort(unique(reached_dt$med_os))
  B <- length(block_times)
  blocks <- lapply(block_times, function(bt) which(site_stats$med_os == bt))
  block_sizes <- vapply(blocks, length, integer(1L))
  block_cS2_sum <- vapply(blocks, function(idx) sum(cS2[idx]), integer(1L))
  # Prefix sum of sizes of reached blocks
  block_cum <- c(0L, cumsum(block_sizes))

  unreached_idx <- which(is.na(site_stats$med_os))
  unreached_cS2 <- cS2[unreached_idx]
  # For each unreached site u, min reached block prefix b_req[u] required before placing u:
  # u may be placed after every reached block with time <= max_time[u]
  b_req <- vapply(unreached_idx, function(ii) {
    sum(block_times <= site_stats$max_time[ii])
  }, integer(1L))

  n_masks <- bitwShiftL(1L, U)
  popcnt <- integer(n_masks)
  for (m in seq_len(n_masks - 1L)) {
    popcnt[m + 1L] <- popcnt[bitwAnd(m, m - 1L) + 1L] + 1L
  }

  # DP tables: (B + 1) x n_masks
  dp_min <- matrix(Inf, nrow = B + 1L, ncol = n_masks)
  dp_max <- matrix(-Inf, nrow = B + 1L, ncol = n_masks)
  par_min <- matrix(0L, nrow = B + 1L, ncol = n_masks) # >0: reached block, <0: -u
  par_max <- matrix(0L, nrow = B + 1L, ncol = n_masks)

  dp_min[1L, 1L] <- 0
  dp_max[1L, 1L] <- 0

  # Iterate over total placed items (by b and mask)
  for (b in 0:B) {
    b_row <- b + 1L
    placed_r <- block_cum[b_row]
    for (mask in 0:(n_masks - 1L)) {
      m_col <- mask + 1L
      vmin <- dp_min[b_row, m_col]
      if (!is.finite(vmin)) next
      vmax <- dp_max[b_row, m_col]
      pos <- placed_r + popcnt[m_col] # 0-indexed count already placed

      # Option 1: append next reached block b + 1
      if (b < B) {
        k <- block_sizes[b + 1L]
        # Midrank of positions (pos+1)..(pos+k) is pos + (k + 1)/2
        # Doubled centered midrank: 2*pos + k + 1 - (N + 1) = 2*pos + k - N
        cY2 <- 2L * pos + k - N
        delta <- block_cS2_sum[b + 1L] * cY2
        nv_min <- vmin + delta
        nv_max <- vmax + delta
        if (nv_min < dp_min[b_row + 1L, m_col]) {
          dp_min[b_row + 1L, m_col] <- nv_min
          par_min[b_row + 1L, m_col] <- b + 1L
        }
        if (nv_max > dp_max[b_row + 1L, m_col]) {
          dp_max[b_row + 1L, m_col] <- nv_max
          par_max[b_row + 1L, m_col] <- b + 1L
        }
      }

      # Option 2: append an unused unreached site u with b >= b_req[u]
      cY2_u <- 2L * pos + 1L - N # single item at rank pos + 1
      for (u in seq_len(U)) {
        bit <- bitwShiftL(1L, u - 1L)
        if (bitwAnd(mask, bit) == 0L && b >= b_req[u]) {
          nmask_col <- bitwOr(mask, bit) + 1L
          delta <- unreached_cS2[u] * cY2_u
          nv_min <- vmin + delta
          nv_max <- vmax + delta
          if (nv_min < dp_min[b_row, nmask_col]) {
            dp_min[b_row, nmask_col] <- nv_min
            par_min[b_row, nmask_col] <- -u
          }
          if (nv_max > dp_max[b_row, nmask_col]) {
            dp_max[b_row, nmask_col] <- nv_max
            par_max[b_row, nmask_col] <- -u
          }
        }
      }
    }
  }

  backtrack <- function(par_mat) {
    b <- B; mask <- n_masks - 1L
    ranks_out <- numeric(N)
    while (b > 0L || mask > 0L) {
      act <- par_mat[b + 1L, mask + 1L]
      stopifnot(act != 0L)
      if (act > 0L) {
        idx <- blocks[[act]]
        k <- length(idx)
        pos_end <- block_cum[b + 1L] + popcnt[mask + 1L]
        pos_start <- pos_end - k + 1L
        ranks_out[idx] <- (pos_start + pos_end) / 2
        b <- b - 1L
      } else {
        u <- -act
        pos_end <- block_cum[b + 1L] + popcnt[mask + 1L]
        ranks_out[unreached_idx[u]] <- pos_end
        mask <- bitwXor(mask, bitwShiftL(1L, u - 1L))
      }
    }
    ranks_out
  }

  rk_min <- backtrack(par_min)
  rk_max <- backtrack(par_max)
  # Verify constraints & recompute Spearman directly
  verify_witness <- function(rk) {
    # Reached ties preserved & strictly ordered
    for (j in seq_len(B)) {
      if (length(unique(rk[blocks[[j]]])) != 1L) return(FALSE)
      if (j > 1L && rk[blocks[[j]][1L]] <= rk[blocks[[j - 1L]][1L]]) return(FALSE)
    }
    # Each unreached site strictly after all reached blocks <= its max_time
    for (u in seq_len(U)) {
      ru <- rk[unreached_idx[u]]
      if (b_req[u] > 0L && ru <= rk[blocks[[b_req[u]]][1L]]) return(FALSE)
    }
    TRUE
  }
  stopifnot(verify_witness(rk_min), verify_witness(rk_max))
  w_min <- spearman_t(site_stats$med_S, rk_min)
  w_max <- spearman_t(site_stats$med_S, rk_max)
  # Check objective match
  denom <- sqrt(sum((2 * rS - (N + 1L))^2) * sum((2 * rk_min - (N + 1L))^2))
  stopifnot(abs(dp_min[B + 1L, n_masks] / denom - w_min$r) < 1e-12,
            abs(dp_max[B + 1L, n_masks] / denom - w_max$r) < 1e-12)
  list(anchor = anc, min_rho = w_min$r, max_rho = w_max$r,
       min_p = w_min$p, max_p = w_max$p, U = U, B = B, verified = TRUE)
}

t0 <- t_now()
r4 <- run_t1_04(tcga)
t4 <- t_now() - t0
# Edge-case check: U = 0 (all reached)
tcga_all_reached <- copy(tcga)
tcga_all_reached[, OS := 1L]
r4_u0 <- run_t1_04(tcga_all_reached)
stopifnot(r4_u0$U == 0L, abs(r4_u0$min_rho - r4_u0$anchor$r) < 1e-12, abs(r4_u0$max_rho - r4_u0$anchor$r) < 1e-12)
record("T1-04", "PASS", t4, list(
  U_unreached = r4$U, B_reached_blocks = r4$B,
  anchor_rho = round(r4$anchor$r, 4),
  bounds = round(c(r4$min_rho, r4$max_rho), 4),
  u0_ok = (r4_u0$U == 0L),
  verified = r4$verified
))

# ==============================================================================
# T1-05: Multiplicity of survival discoveries (C3 core)
# ==============================================================================
cat("\n=== T1-05 ===\n")
run_t1_05 <- function(dt) {
  rows <- lapply(sites_21, function(st) {
    sub <- dt[site == st & OS %in% c(0L, 1L) & is.finite(OS.time) & OS.time >= 0 & is.finite(age) & age > 0 & is.finite(CPE)]
    if (sum(sub$OS == 1L) == 0L) return(data.table(site = st, gate_ok = FALSE, loghr = NA_real_, se = NA_real_, p = NA_real_, zph_p = NA_real_))
    warn_msgs <- character(0)
    fit <- withCallingHandlers(
      survival::coxph(Surv(OS.time, OS) ~ S + age + CPE, data = sub, ties = "efron", control = survival::coxph.control(iter.max = 20L)),
      warning = function(w) { warn_msgs <<- c(warn_msgs, conditionMessage(w)); invokeRestart("muffleWarning") }
    )
    cf <- summary(fit)$coefficients["S", ]
    bad_warn <- any(grepl("infinite|singular|converg", warn_msgs, ignore.case = TRUE))
    ok <- !bad_warn && is.finite(cf[["coef"]]) && is.finite(cf[["se(coef)"]]) && cf[["se(coef)"]] > 0
    zph_p <- tryCatch(survival::cox.zph(fit, transform = "km")$table["S", "p"], error = function(e) NA_real_)
    data.table(site = st, gate_ok = ok, loghr = cf[["coef"]], se = cf[["se(coef)"]], p = cf[["Pr(>|z|)"]], zph_p = zph_p)
  })
  tab <- rbindlist(rows)
  if (!all(tab$gate_ok)) return(list(gate_ok = FALSE, table = tab))
  tab[, q := p.adjust(p, method = "BH")]
  list(
    gate_ok = TRUE,
    raw_pos = sum(tab$loghr > 0 & tab$p < 0.05),
    raw_neg = sum(tab$loghr < 0 & tab$p < 0.05),
    bh_pos = sum(tab$loghr > 0 & tab$q < 0.05),
    bh_neg = sum(tab$loghr < 0 & tab$q < 0.05),
    table = tab
  )
}
t0 <- t_now()
r5 <- run_t1_05(tcga)
t5 <- t_now() - t0
# Gate test: induce separation (0 events)
tcga_bad5 <- copy(tcga); tcga_bad5[site == "KICH", OS := 0L]
r5_bad <- run_t1_05(tcga_bad5)
stopifnot(r5$gate_ok, !r5_bad$gate_ok)
record("T1-05", "PASS", t5, list(
  raw_pos = r5$raw_pos, bh_pos = r5$bh_pos, bh_neg = r5$bh_neg,
  gate_fail_detected = !r5_bad$gate_ok
))

# ==============================================================================
# T1-06: Tissue adjustment among non-haematopoietic CCLE lines (C4 core)
# ==============================================================================
cat("\n=== T1-06 ===\n")
tissues_ccle <- c(
  "HAEMATOPOIETIC_AND_LYMPHOID_TISSUE", "LUNG", "BREAST", "SKIN", "CENTRAL_NERVOUS_SYSTEM",
  "LARGE_INTESTINE", "OVARY", "STOMACH", "PANCREAS", "LIVER", "KIDNEY", "FIBROBLAST",
  "ENDOMETRIUM", "URINARY_TRACT", "UPPER_AERODIGESTIVE_TRACT", "OESOPHAGUS", "BONE",
  "SOFT_TISSUE", "AUTONOMIC_GANGLIA", "THYROID", "RARE_TISSUE_SMALL"
)
# ~1,048 lines across 21 tissues (one with <=10 lines to exercise the >10 filter)
ccle_counts <- c(170L, 180L, 60L, 55L, 65L, 55L, 50L, 40L, 45L, 30L, 35L, 30L, 30L, 30L, 35L, 28L, 30L, 25L, 20L, 25L, 8L)
ccle <- rbindlist(lapply(seq_along(tissues_ccle), function(i) {
  n <- ccle_counts[i]
  tis <- tissues_ccle[i]
  S_raw <- rnorm(n, mean = if (tis == "HAEMATOPOIETIC_AND_LYMPHOID_TISSUE") -1.5 else rnorm(1, 0, 0.5), sd = 0.8)
  F_raw <- (if (tis == "HAEMATOPOIETIC_AND_LYMPHOID_TISSUE") 1.8 else rnorm(1, 0, 0.4)) - 0.18 * S_raw + rnorm(n, 0, 0.9)
  data.table(CCLE_ID = sprintf("LINE_%02d_%03d_%s", i, seq_len(n), tis),
             Site_Primary = tis, S_raw = S_raw, F_raw = F_raw)
}))
ccle[, S := as.numeric(scale(S_raw))]
ccle[, F := as.numeric(scale(F_raw))]

t0 <- t_now()
# Normalize Site_Primary uppercase + underscores
ccle[, tissue_norm := gsub("[^A-Z0-9]+", "_", toupper(trimws(Site_Primary)))]
tis_tab <- ccle[is.finite(S) & is.finite(F) & nzchar(tissue_norm), .N, by = tissue_norm]
elig_tis <- tis_tab[N > 10L]$tissue_norm
ccle_elig <- ccle[tissue_norm %in% elig_tis]
# Context models
sp_all <- spearman_t(ccle_elig$S, ccle_elig$F)
ccle_elig[, tissue_f := factor(tissue_norm, levels = sort(unique(tissue_norm)))]
lm_all_tis <- lm(F ~ S + tissue_f, data = ccle_elig)
# Non-haematopoietic matched models
heme_lvl <- "HAEMATOPOIETIC_AND_LYMPHOID_TISSUE"
stopifnot(heme_lvl %in% elig_tis)
ccle_nh <- ccle_elig[tissue_norm != heme_lvl]
ccle_nh[, tissue_f := factor(tissue_norm, levels = sort(unique(tissue_norm)))]
stopifnot(nlevels(ccle_nh$tissue_f) >= 2L)
lm_nh_anc <- lm(F ~ S, data = ccle_nh)
lm_nh_alt <- lm(F ~ S + tissue_f, data = ccle_nh)
ci_nh_anc <- confint(lm_nh_anc, "S", level = 0.95)
ci_nh_alt <- confint(lm_nh_alt, "S", level = 0.95)
t6 <- t_now() - t0
record("T1-06", "PASS", t6, list(
  n_elig = nrow(ccle_elig), n_nonheme = nrow(ccle_nh),
  n_nonheme_tissues = nlevels(ccle_nh$tissue_f),
  anchor_slope = round(coef(lm_nh_anc)[["S"]], 4),
  alt_slope = round(coef(lm_nh_alt)[["S"]], 4),
  anchor_ci = round(as.numeric(ci_nh_anc), 4),
  alt_ci = round(as.numeric(ci_nh_alt), 4)
))

# ==============================================================================
# T1-07: Direction of multivariate TCGA ERV association (C4 separate correction)
# ==============================================================================
cat("\n=== T1-07 ===\n")
run_t1_07 <- function(n_obs, M_loci = 66L, n_perm = 1000L) {
  d <- tcga[sample(.N, n_obs, replace = (n_obs > .N))]
  d[, site := factor(site, levels = sort(unique(site)))]
  # Skewed nonnegative RPM for M=66 loci
  rpm <- sapply(seq_len(M_loci), function(j) {
    scale_j <- exp(runif(1, -1, 3))
    val <- rlnorm(n_obs, meanlog = -0.15 * d$S + 0.05 * d$I, sdlog = 0.8) * scale_j
    val[runif(n_obs) < 0.15] <- 0
    val
  })
  colnames(rpm) <- sprintf("ERV_%02d", seq_len(M_loci))
  # Type-7 raw RPM IQRs, strictly above median IQR
  iqrs <- apply(rpm, 2L, stats::IQR, type = 7L)
  med_iqr <- stats::median(iqrs)
  keep <- which(iqrs > med_iqr)
  m_sel <- length(keep)
  stopifnot(m_sel >= 1L)
  Y <- log2(rpm[, keep, drop = FALSE] + 1)

  # Triplot RDA + equivalent single constrained term marginal RDA
  rda_tri <- vegan::rda(Y ~ S + I + Condition(site), data = d, scale = FALSE)
  rda_marg <- vegan::rda(Y ~ S + Condition(site + I), data = d, scale = FALSE)

  # Saved 1,000-permutation matrix with locked RNGkind and seed 181821
  RNGkind("Mersenne-Twister", "Inversion", "Rejection")
  set.seed(181821L)
  perm_mat <- permute::shuffleSet(n = nrow(d), nset = n_perm)
  stopifnot(identical(dim(perm_mat), c(as.integer(n_perm), nrow(d))))

  an_marg <- vegan::anova.cca(rda_marg, model = "reduced", permutations = perm_mat)
  # Check equivalence with triplot by = "margin" on small run
  tri_check_diff <- NA_real_
  if (n_obs <= 600L) {
    an_tri <- vegan::anova.cca(rda_tri, by = "margin", model = "reduced", permutations = perm_mat)
    tri_check_diff <- abs(an_tri$F[1L] - an_marg$F[1L])
  }
  f_obs <- an_marg$F[1L]
  p_rda <- an_marg$`Pr(>F)`[1L]
  exceed <- round(p_rda * (n_perm + 1L) - 1L)
  q_mc <- (exceed + 0.5) / (n_perm + 1L)
  mcse <- sqrt(n_perm * q_mc * (1 - q_mc)) / (n_perm + 1L)

  # Per-locus OLS with HC3 Bonferroni intervals for full prefilter family M
  z_crit <- qnorm(1 - 0.05 / (2 * M_loci))
  X_nuis <- model.matrix(~ site + I, data = d)
  eS <- lm.fit(X_nuis, d$S)$residuals
  eS_ss <- sum(eS^2)
  max_fwl_diff <- 0
  lo_vec <- numeric(m_sel); hi_vec <- numeric(m_sel); est_vec <- numeric(m_sel)
  for (j in seq_len(m_sel)) {
    yj <- Y[, j]
    fit_j <- lm(yj ~ site + I + S, data = d)
    b_j <- coef(fit_j)[["S"]]
    eY <- lm.fit(X_nuis, yj)$residuals
    b_fwl <- sum(eS * eY) / eS_ss
    max_fwl_diff <- max(max_fwl_diff, abs(b_j - b_fwl))
    stopifnot(abs(b_j - b_fwl) <= closed_form_tol(b_j, b_fwl))
    h_vals <- hatvalues(fit_j)
    stopifnot(all(h_vals < 1))
    vc <- sandwich::vcovHC(fit_j, type = "HC3")
    se_j <- sqrt(vc["S", "S"])
    stopifnot(is.finite(se_j) && se_j > 0)
    est_vec[j] <- b_j
    lo_vec[j] <- b_j - z_crit * se_j
    hi_vec[j] <- b_j + z_crit * se_j
  }
  L_cnt <- sum(hi_vec < 0)
  U_cnt <- sum(lo_vec < 0)
  list(n = n_obs, M = M_loci, m = m_sel, f_obs = f_obs, p_rda = p_rda, mcse = mcse,
       tri_F_diff = tri_check_diff, max_fwl_diff = max_fwl_diff, L = L_cnt, U = U_cnt,
       neg_pts = sum(est_vec < 0))
}

t0 <- t_now()
r7_small <- run_t1_07(n_obs = 500L, M_loci = 66L, n_perm = 1000L)
t7_small <- t_now() - t0
record("T1-07_small_n500", "PASS", t7_small, r7_small)

# Direct full-scale benchmark for T1-07 (n = 4,252, 66 loci -> 33 selected, 1,000 perms)
t0 <- t_now()
r7_full <- run_t1_07(n_obs = 4252L, M_loci = 66L, n_perm = 1000L)
t7_full <- t_now() - t0
record("T1-07_full_n4252", "PASS", t7_full, r7_full)

# ==============================================================================
# T1-08: Pooled and within-group expression of CD276, PVR and TGFB1 (C4 separate)
# ==============================================================================
cat("\n=== T1-08 ===\n")
genes_shared <- c("CD276", "PVR", "TGFB1", "PTGS2", "IDO1", "CD274", "CSF1R", "VEGFA",
                  "FASLG", "IL10", "ADORA2A", "VTCN1", "TNFRSF14", "TNFSF10", "CEACAM1", "EBAG9")
genes_ccle_17 <- c(genes_shared, "BTLA")
genes_tcga_17 <- c(genes_shared, "CLEC4G")

run_t1_08_dataset <- function(dt, group_col, genes_17) {
  # Simulate log-scale expression for the 17 heatmap genes
  expr_mat <- sapply(genes_17, function(g) {
    slope <- if (g %in% c("CD276", "PVR", "TGFB1")) 0.25 else rnorm(1, 0, 0.15)
    pmax(0, 4 + slope * dt$S + rnorm(nrow(dt), 0, 1.0))
  })
  groups <- sort(unique(dt[[group_col]]))
  n_groups <- length(groups)
  # Family size: 17 genes x (n_groups + 1 overall)
  fam_size <- length(genes_17) * (n_groups + 1L)
  rows <- list()
  idx <- 1L
  for (g in genes_17) {
    y_all <- expr_mat[, g]
    sp0 <- spearman_t(dt$S, y_all)
    rows[[idx]] <- data.table(gene = g, group = "OVERALL", n = nrow(dt), r = sp0$r, p = sp0$p); idx <- idx + 1L
    for (gr in groups) {
      ii <- which(dt[[group_col]] == gr)
      spg <- spearman_t(dt$S[ii], y_all[ii])
      rows[[idx]] <- data.table(gene = g, group = gr, n = length(ii), r = spg$r, p = spg$p); idx <- idx + 1L
    }
  }
  out <- rbindlist(rows)
  stopifnot(nrow(out) == fam_size)
  # Explicit n = fam_size retains untestable NA positions in BH family!
  out[, q := p.adjust(p, method = "BH", n = fam_size)]
  out
}

t0 <- t_now()
r8_ccle <- run_t1_08_dataset(ccle_elig, "tissue_norm", genes_ccle_17)
r8_tcga <- run_t1_08_dataset(tcga, "site", genes_tcga_17)
t8 <- t_now() - t0
record("T1-08", "PASS", t8, list(
  ccle_family_size = nrow(r8_ccle),
  tcga_family_size = nrow(r8_tcga),
  focal_genes_ok = all(is.finite(r8_ccle[gene %in% c("CD276", "PVR", "TGFB1")]$q)) &&
                   all(is.finite(r8_tcga[gene %in% c("CD276", "PVR", "TGFB1")]$q))
))

# Write JSON summary
out_path <- "review/step2_synthetic/synthetic_results.json"
jsonlite::write_json(results, out_path, auto_unbox = TRUE, pretty = TRUE)
cat("\nAll synthetic checks completed. Summary written to", out_path, "\n")
