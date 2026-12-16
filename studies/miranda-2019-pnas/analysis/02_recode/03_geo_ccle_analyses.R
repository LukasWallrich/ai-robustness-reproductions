# Step 03: External expression cohorts (GEO GSE39582 CRC, GEO GSE81089 Lung,
# CCLE ERV & IFN, GEO GSE30652 non-neoplastic stem cells IFN).
# Saves checkpoint: analysis/02_recode/checkpoints/external_results.rds

source("analysis/02_recode/helpers.R")

dir.create("analysis/02_recode/checkpoints", recursive = TRUE, showWarnings = FALSE)
ckpt_out <- "analysis/02_recode/checkpoints/external_results.rds"

stemness_genes <- load_stemness_genes()
ifn_info <- load_reactome_ifn_genes()
gencode_map <- load_gencode_map()

results <- list()
diagnostics <- list()
row_flow <- list()

# ---------------------------------------------------------------------------
# 1. Colorectal cancer full microarray cohort (GEO GSE39582, GPL570; n = 585)
# ---------------------------------------------------------------------------
message("[03_geo_ccle] Processing GSE39582 (CRC microarray)...")
gse39 <- parse_geo_series_matrix("data/raw/geo/GSE39582_series_matrix.txt.gz")
gpl570_map <- load_gpl_annot_map("data/raw/GPL570.annot.gz")
crc_syms <- unname(gpl570_map[rownames(gse39$expr)])
crc_expr <- collapse_to_max_mean_symbol(gse39$expr, crc_syms)
message(sprintf("[03_geo_ccle] GSE39582: %d genes x %d samples (stemness overlap %d/%d).",
                nrow(crc_expr), ncol(crc_expr),
                length(intersect(stemness_genes, rownames(crc_expr))), length(stemness_genes)))

crc_ss <- compute_ssgsea_scores(crc_expr, list(stemness = stemness_genes))
crc_xc <- compute_xcell_immune_signature(crc_expr, n_cores = 1L)
crc_stem <- as.numeric(crc_ss$z["stemness", colnames(crc_expr)])
crc_imm  <- as.numeric(crc_xc$immune_signature[colnames(crc_expr)])
crc_ct <- suppressWarnings(cor.test(crc_stem, crc_imm, method = "spearman"))

results$p4_crc_full_n   <- ncol(crc_expr)
results$p4_crc_full_rho <- unname(as.numeric(crc_ct$estimate))
results$p4_crc_full_p   <- as.numeric(crc_ct$p.value)
row_flow[[length(row_flow) + 1L]] <- list(step = "geo_gse39582_crc_microarray", n = ncol(crc_expr),
                                          n_genes = nrow(crc_expr))
diagnostics$crc_gse39582 <- list(
  n = ncol(crc_expr),
  stemness_mapped = length(intersect(stemness_genes, rownames(crc_expr))),
  rho = results$p4_crc_full_rho,
  p = results$p4_crc_full_p
)
rm(gse39, crc_expr, crc_xc, crc_ss)
gc(FALSE)

# ---------------------------------------------------------------------------
# 2. Lung cancer RNA-seq cohort (GEO GSE81089; n = 199 tumor samples)
# ---------------------------------------------------------------------------
message("[03_geo_ccle] Processing GSE81089 (Lung RNA-seq)...")
lung_dt <- data.table::fread("data/raw/geo/GSE81089_FPKM_cufflinks.tsv.gz", data.table = TRUE)
lung_eids <- sub("\\..*$", "", as.character(lung_dt[[1L]]))
lung_cols <- names(lung_dt)[-1L]
# Verify tumor vs non-malignant columns from series_matrix metadata:
# 19 non-malignant samples end in 'N'; 199 tumor samples are the remaining columns
# (197 ending in 'T', plus L608T_2122 and L771T_1 corresponding to L608T and L771T).
tumor_cols <- lung_cols[!grepl("N$", lung_cols)]
stopifnot(length(tumor_cols) == 199L)
lung_mat <- as.matrix(lung_dt[, tumor_cols, with = FALSE])
storage.mode(lung_mat) <- "numeric"
lung_syms <- unname(gencode_map[lung_eids])
lung_expr <- collapse_to_max_mean_symbol(lung_mat, lung_syms)
message(sprintf("[03_geo_ccle] GSE81089: %d genes x %d tumor samples (stemness overlap %d/%d).",
                nrow(lung_expr), ncol(lung_expr),
                length(intersect(stemness_genes, rownames(lung_expr))), length(stemness_genes)))

lung_ss <- compute_ssgsea_scores(lung_expr, list(stemness = stemness_genes))
lung_xc <- compute_xcell_immune_signature(lung_expr, n_cores = 1L)
lung_stem <- as.numeric(lung_ss$z["stemness", colnames(lung_expr)])
lung_imm  <- as.numeric(lung_xc$immune_signature[colnames(lung_expr)])
lung_ct <- suppressWarnings(cor.test(lung_stem, lung_imm, method = "spearman"))

results$p4_lung_rnaseq_n   <- ncol(lung_expr)
results$p4_lung_rnaseq_rho <- unname(as.numeric(lung_ct$estimate))
results$p4_lung_rnaseq_p   <- as.numeric(lung_ct$p.value)
row_flow[[length(row_flow) + 1L]] <- list(step = "geo_gse81089_lung_tumor_rnaseq", n = ncol(lung_expr),
                                          n_raw_columns = length(lung_cols), n_genes = nrow(lung_expr))
diagnostics$lung_gse81089 <- list(
  n = ncol(lung_expr),
  stemness_mapped = length(intersect(stemness_genes, rownames(lung_expr))),
  rho = results$p4_lung_rnaseq_rho,
  p = results$p4_lung_rnaseq_p
)
rm(lung_dt, lung_mat, lung_expr, lung_xc, lung_ss)
gc(FALSE)

# ---------------------------------------------------------------------------
# 3. CCLE RNA-seq RPKM (1,048 cell lines): ERVs & Type I IFN
# ---------------------------------------------------------------------------
message("[03_geo_ccle] Processing CCLE DepMap 18Q1 RNA-seq RPKM...")
ccle_dt <- data.table::fread("data/raw/CCLE_DepMap_18Q1_RNAseq_RPKM_20180214.gct.gz",
                             skip = 2L, data.table = TRUE)
ccle_syms <- as.character(ccle_dt[[2L]])
ccle_ids  <- names(ccle_dt)[-(1:2)]
ccle_mat  <- as.matrix(ccle_dt[, -(1:2), with = FALSE])
storage.mode(ccle_mat) <- "numeric"
ccle_expr <- collapse_to_max_mean_symbol(ccle_mat, ccle_syms)
rm(ccle_dt, ccle_mat)
gc(FALSE)

n_ccle_lines <- ncol(ccle_expr)
ccle_tissues <- sub("^[^_]+_", "", ccle_ids)
message(sprintf("[03_geo_ccle] CCLE: %d genes x %d cell lines across %d tissues (stemness %d/%d, IFN %d/%d).",
                nrow(ccle_expr), n_ccle_lines, length(unique(ccle_tissues)),
                length(intersect(stemness_genes, rownames(ccle_expr))), length(stemness_genes),
                length(intersect(ifn_info$symbols, rownames(ccle_expr))), length(ifn_info$symbols)))

ccle_ss <- compute_ssgsea_scores(
  ccle_expr,
  gene_sets = list(stemness = stemness_genes, ifn_alpha_beta = ifn_info$symbols)
)
ccle_meta <- data.table::data.table(
  cell_line = ccle_ids,
  tissue    = ccle_tissues,
  stemness  = as.numeric(ccle_ss$z["stemness", ccle_ids]),
  ifn_score = as.numeric(ccle_ss$z["ifn_alpha_beta", ccle_ids])
)

# 3a. CCLE ERVs (Fig. S10 & p. 6)
erv_gene_names <- sort(rownames(ccle_expr)[grepl("^ERV", rownames(ccle_expr))])
n_ccle_ervs <- length(erv_gene_names)
erv_medians <- apply(ccle_expr[erv_gene_names, , drop = FALSE], 1L, median, na.rm = TRUE)
# Non-negligible expression criterion: median RPKM > 1 (clean >15-fold gap: 3 genes >= 1.78 vs 8 genes <= 0.11)
expressed_ervs <- names(erv_medians)[erv_medians > 1]

erv_fit_rows <- lapply(expressed_ervs, function(g) {
  y <- log2(as.numeric(ccle_expr[g, ccle_meta$cell_line]) + 1)
  fit_unadj  <- lm(y ~ stemness, data = ccle_meta)
  fit_tissue <- lm(y ~ stemness + tissue, data = ccle_meta)
  su <- summary(fit_unadj)$coefficients["stemness", ]
  st <- summary(fit_tissue)$coefficients["stemness", ]
  data.table::data.table(
    gene = g,
    median_rpkm = unname(erv_medians[g]),
    coef_unadj = as.numeric(su["Estimate"]),
    se_unadj   = as.numeric(su["Std. Error"]),
    p_unadj    = as.numeric(su["Pr(>|t|)"]),
    coef_tissue = as.numeric(st["Estimate"]),
    se_tissue   = as.numeric(st["Std. Error"]),
    p_tissue    = as.numeric(st["Pr(>|t|)"])
  )
})
erv_fits <- data.table::rbindlist(erv_fit_rows)
erv_fits[, padj_unadj  := p.adjust(p_unadj, method = "BH")]
erv_fits[, padj_tissue := p.adjust(p_tissue, method = "BH")]

results$p5_ccle_n_lines         <- n_ccle_lines
results$p6_ccle_n_ervs          <- n_ccle_ervs
results$p6_ccle_erv_n_expressed <- nrow(erv_fits)
results$p6_ccle_erv_n_neg_sig   <- sum(erv_fits$coef_unadj < 0 & erv_fits$padj_unadj < 0.05)
results$p6_ccle_erv_n_sig_tissue <- sum(erv_fits$coef_tissue < 0 & erv_fits$padj_tissue < 0.05)

get_erv_p <- function(g, col) {
  val <- erv_fits[gene == g, get(col)]
  if (length(val) == 1L) as.numeric(val) else NA_real_
}
results$s10_ervk3_1_p_tissue      <- get_erv_p("ERVK3-1", "p_tissue")
results$s10_ervk3_1_p_unadjusted  <- get_erv_p("ERVK3-1", "p_unadj")
results$s10_erv3_1_p_tissue       <- get_erv_p("ERV3-1", "p_tissue")
results$s10_erv3_1_p_unadjusted   <- get_erv_p("ERV3-1", "p_unadj")
results$s10_ervk13_1_p_tissue     <- get_erv_p("ERVK13-1", "p_tissue")
results$s10_ervk13_1_p_unadjusted <- get_erv_p("ERVK13-1", "p_unadj")

# 3b. CCLE IFN alpha/beta (Fig. S11A & p. 6)
# Caption S11A: "Only tissues represented by more than 10 independent cells lines were included in analysis."
tissue_counts <- ccle_meta[, .N, by = tissue]
tissues_gt10 <- tissue_counts[N > 10L, tissue]
ccle_ifn_dt <- ccle_meta[tissue %in% tissues_gt10]
ccle_ifn_ct <- spearman_test_safe(ccle_ifn_dt$stemness, ccle_ifn_dt$ifn_score)
ccle_ifn_lm_tiss <- lm(ifn_score ~ stemness + tissue, data = ccle_ifn_dt)
ccle_ifn_lm_nonh <- lm(ifn_score ~ stemness + tissue,
                       data = ccle_ifn_dt[tissue != "HAEMATOPOIETIC_AND_LYMPHOID_TISSUE"])
ccle_ifn_lm_nonh_unadj <- lm(ifn_score ~ stemness,
                             data = ccle_ifn_dt[tissue != "HAEMATOPOIETIC_AND_LYMPHOID_TISSUE"])

results$p6_ccle_ifn_rho       <- ccle_ifn_ct$rho
results$p6_ccle_ifn_p         <- ccle_ifn_ct$p
results$p6_ccle_ifn_tissue_p  <- as.numeric(summary(ccle_ifn_lm_tiss)$coefficients["stemness", "Pr(>|t|)"])
results$p6_ccle_ifn_nonheme_p <- as.numeric(summary(ccle_ifn_lm_nonh)$coefficients["stemness", "Pr(>|t|)"])

# Also record full-1048 CCLE IFN correlation as diagnostic
ccle_ifn_all_ct <- spearman_test_safe(ccle_meta$stemness, ccle_meta$ifn_score)
row_flow[[length(row_flow) + 1L]] <- list(step = "ccle_all_lines", n = n_ccle_lines,
                                          n_tissues = length(unique(ccle_tissues)))
row_flow[[length(row_flow) + 1L]] <- list(step = "ccle_tissues_gt10_ifn", n = nrow(ccle_ifn_dt),
                                          n_tissues = length(tissues_gt10))
diagnostics$ccle <- list(
  erv_medians = erv_medians,
  erv_fits = erv_fits,
  ifn_gt10 = list(n = nrow(ccle_ifn_dt), n_tissues = length(tissues_gt10),
                  rho = results$p6_ccle_ifn_rho, p = results$p6_ccle_ifn_p,
                  tissue_lm_coef = as.numeric(summary(ccle_ifn_lm_tiss)$coefficients["stemness", "Estimate"]),
                  tissue_lm_p = results$p6_ccle_ifn_tissue_p,
                  nonheme_tissue_lm_n = stats::nobs(ccle_ifn_lm_nonh),
                  nonheme_tissue_lm_coef = as.numeric(summary(ccle_ifn_lm_nonh)$coefficients["stemness", "Estimate"]),
                  nonheme_tissue_lm_p = results$p6_ccle_ifn_nonheme_p,
                  nonheme_unadj_lm_p = as.numeric(summary(ccle_ifn_lm_nonh_unadj)$coefficients["stemness", "Pr(>|t|)"])),
  ifn_all_1048 = list(n = nrow(ccle_meta), rho = ccle_ifn_all_ct$rho,
                      p = ccle_ifn_all_ct$p)
)
rm(ccle_expr, ccle_ss)
gc(FALSE)

# ---------------------------------------------------------------------------
# 4. Non-neoplastic stem cell dataset (GEO GSE30652, GPL6947; Fig. S11B & p. 6)
# ---------------------------------------------------------------------------
message("[03_geo_ccle] Processing GSE30652 (Non-neoplastic stem cells)...")
gse30 <- parse_geo_series_matrix("data/raw/geo/GSE30652_series_matrix.txt.gz")
gpl6947_map <- load_gpl_annot_map("data/raw/GPL6947.annot.gz")
esc_syms <- unname(gpl6947_map[rownames(gse30$expr)])
esc_expr <- collapse_to_max_mean_symbol(gse30$expr, esc_syms)
message(sprintf("[03_geo_ccle] GSE30652: %d genes x %d samples (stemness %d/%d, IFN %d/%d).",
                nrow(esc_expr), ncol(esc_expr),
                length(intersect(stemness_genes, rownames(esc_expr))), length(stemness_genes),
                length(intersect(ifn_info$symbols, rownames(esc_expr))), length(ifn_info$symbols)))

esc_ss <- compute_ssgsea_scores(
  esc_expr,
  gene_sets = list(stemness = stemness_genes, ifn_alpha_beta = ifn_info$symbols)
)
esc_stem <- as.numeric(esc_ss$z["stemness", colnames(esc_expr)])
esc_ifn  <- as.numeric(esc_ss$z["ifn_alpha_beta", colnames(esc_expr)])
esc_ct <- spearman_test_safe(esc_stem, esc_ifn)

results$p6_esc_ifn_rho <- esc_ct$rho
results$p6_esc_ifn_p   <- esc_ct$p
row_flow[[length(row_flow) + 1L]] <- list(step = "geo_gse30652_stem_cells", n = ncol(esc_expr),
                                          n_genes = nrow(esc_expr))
diagnostics$gse30652 <- list(
  n = ncol(esc_expr),
  stemness_mapped = length(intersect(stemness_genes, rownames(esc_expr))),
  ifn_mapped = length(intersect(ifn_info$symbols, rownames(esc_expr))),
  rho = results$p6_esc_ifn_rho,
  p = results$p6_esc_ifn_p
)

out <- list(
  results = results,
  diagnostics = diagnostics,
  row_flow = row_flow
)
saveRDS(out, ckpt_out)
message("[03_geo_ccle] Saved checkpoint to ", ckpt_out)
