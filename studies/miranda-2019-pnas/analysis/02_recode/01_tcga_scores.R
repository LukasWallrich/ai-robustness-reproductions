# Step 01: Build the 21-cancer TCGA expression cohort, compute ssGSEA stemness,
# ssGSEA Reactome IFN alpha/beta, and xCell rawEnrichmentAnalysis immune signature.
# Uses two-pass per-cancer streaming so peak RAM stays under ~1 GB while producing
# bit-for-bit identical results to a single merged 58,579 x 8,381 matrix
# (since ssGSEA with normalize=FALSE and column-wise ranking are sample-independent,
# and xCell row-min subtraction + z-scoring are computed globally across all 8,381 samples).
# Saves checkpoint: analysis/02_recode/checkpoints/tcga_scores.rds

source("analysis/02_recode/helpers.R")

dir.create("analysis/02_recode/checkpoints", recursive = TRUE, showWarnings = FALSE)
ckpt_path <- "analysis/02_recode/checkpoints/tcga_scores.rds"

message("[01_tcga_scores] Loading Aran et al. consensus purity table...")
aran_raw <- readxl::read_excel(
  "data/raw/tcga/ncomms9971-s2.xlsx",
  sheet = "Supp Data 1",
  skip = 3
)
aran_dt <- data.table::as.data.table(aran_raw[, 1:7])
data.table::setnames(aran_dt, c("sample_id", "cancer_type", "ESTIMATE", "ABSOLUTE", "LUMP", "IHC", "CPE"))
aran_dt[, sample_id := trimws(as.character(sample_id))]
aran_dt[, cancer_type := trimws(as.character(cancer_type))]
aran_dt[, CPE := suppressWarnings(as.numeric(CPE))]
aran_dt <- aran_dt[!is.na(sample_id) & nzchar(sample_id)]
aran_valid <- aran_dt[!is.na(CPE) & !duplicated(sample_id)]
cancers_21 <- sort(unique(aran_valid$cancer_type))
stopifnot(length(cancers_21) == 21L)

gencode_map <- load_gencode_map()
stemness_genes <- load_stemness_genes()
ifn_info <- load_reactome_ifn_genes()
data("xCell.data", package = "xCell", envir = environment())
message(sprintf("[01_tcga_scores] Loaded %d stemness genes and %d Reactome IFN alpha/beta genes (%s: %s).",
                length(stemness_genes), length(ifn_info$symbols), ifn_info$path_id, ifn_info$path_name))

# ---------------------------------------------------------------------------
# Pass 1: Read headers + compute global linear FPKM-UQ row sums across all 21 cancers
# (literal Methods order: select highest-mean transcript across merged cancers,
# then filter primary/SKCM-metastatic, remove duplicate patients, match Aran CPE).
# ---------------------------------------------------------------------------
message("[01_tcga_scores] Pass 1: Computing sample filters and global per-transcript mean FPKM-UQ...")
header_list <- vector("list", length(cancers_21))
ensembl_ids_ref <- NULL
global_row_sum <- NULL
global_n_cols <- 0L

for (i in seq_along(cancers_21)) {
  ct <- cancers_21[[i]]
  fn <- sprintf("data/raw/TCGA-%s.star_fpkm-uq.tsv.gz", ct)
  dt <- data.table::fread(fn, data.table = TRUE)
  eids <- dt[[1L]]
  sids <- names(dt)[-1L]
  if (is.null(ensembl_ids_ref)) {
    ensembl_ids_ref <- eids
    global_row_sum <- numeric(length(eids))
  } else {
    stopifnot(identical(eids, ensembl_ids_ref))
  }
  header_list[[i]] <- data.table::data.table(
    sample_id = sids,
    patient_id = substr(sids, 1L, 12L),
    sample_code = substr(sids, 14L, 15L),
    cancer_type = ct
  )
  mat_log <- as.matrix(dt[, -1L, with = FALSE])
  storage.mode(mat_log) <- "numeric"
  mat_lin <- pmax(2^mat_log - 1, 0)
  global_row_sum <- global_row_sum + rowSums(mat_lin, na.rm = TRUE)
  global_n_cols <- global_n_cols + ncol(mat_lin)
  rm(dt, mat_log, mat_lin)
  gc(FALSE)
}

all_samples <- data.table::rbindlist(header_list)
n_raw_total <- nrow(all_samples)
stopifnot(global_n_cols == n_raw_total)
global_row_mean <- global_row_sum / global_n_cols

# Sample filters per Methods p. 9028
prim_samples <- all_samples[sample_code == "01" | (cancer_type == "SKCM" & sample_code %in% c("06", "07"))]
n_after_type <- nrow(prim_samples)

pat_counts <- prim_samples[, .N, by = patient_id]
dup_pats <- pat_counts[N > 1L, patient_id]
nodup_samples <- prim_samples[!(patient_id %in% dup_pats)]
n_after_nodup <- nrow(nodup_samples)

merged_meta <- merge(
  nodup_samples,
  aran_valid[, .(sample_id, aran_cancer = cancer_type, purity = CPE)],
  by = "sample_id", all = FALSE, sort = FALSE
)
merged_meta <- merged_meta[order(cancer_type, sample_id)]
n_final <- nrow(merged_meta)
n_cancers_final <- length(unique(merged_meta$cancer_type))

message(sprintf("[01_tcga_scores] Sample flow: raw=%d -> primary(+SKCM met)=%d -> drop dup patients(%d pats)=%d -> Aran CPE=%d (%d cancers)",
                n_raw_total, n_after_type, length(dup_pats), n_after_nodup, n_final, n_cancers_final))

# Select highest-mean-expression transcript per HGNC gene symbol (GENCODE v22, v36 fallback)
base_ids <- sub("\\..*$", "", ensembl_ids_ref)
gene_syms <- unname(gencode_map[base_ids])
valid_gene <- !is.na(gene_syms) & nzchar(gene_syms)
ord <- order(global_row_mean, decreasing = TRUE)
ord <- ord[valid_gene[ord]]
sym_ord <- gene_syms[ord]
keep_row_idx <- ord[!duplicated(sym_ord)]
keep_syms <- gene_syms[keep_row_idx]

stem_overlap <- intersect(stemness_genes, keep_syms)
ifn_overlap  <- intersect(ifn_info$symbols, keep_syms)
xcell_shared <- intersect(keep_syms, xCell.data$genes)
xcell_row_idx <- match(xcell_shared, keep_syms)
stopifnot(length(xcell_shared) >= 5000L)

message(sprintf("[01_tcga_scores] Collapsed %d Ensembl IDs to %d unique symbols (stemness %d/%d, IFN %d/%d, xCell %d/%d).",
                length(ensembl_ids_ref), length(keep_syms),
                length(stem_overlap), length(stemness_genes),
                length(ifn_overlap), length(ifn_info$symbols),
                length(xcell_shared), length(xCell.data$genes)))

# ---------------------------------------------------------------------------
# Pass 2: Stream each cancer block, compute sample-independent ssGSEA (normalize=FALSE)
# for stemness + IFN and for xCell's 489 signatures, then apply exact global
# row-min subtraction, cell-type aggregation, and pan-TCGA z-scoring.
# ---------------------------------------------------------------------------
message("[01_tcga_scores] Pass 2: Streaming ssGSEA & xCell rawEnrichment per cancer block...")
ssgsea_blocks <- vector("list", length(cancers_21))
xcell_sig_blocks <- vector("list", length(cancers_21))
names(ssgsea_blocks) <- cancers_21
names(xcell_sig_blocks) <- cancers_21

gene_sets_main <- list(stemness = stemness_genes, ifn_alpha_beta = ifn_info$symbols)

for (ct in cancers_21) {
  keep_cols <- merged_meta[cancer_type == ct, sample_id]
  fn <- sprintf("data/raw/TCGA-%s.star_fpkm-uq.tsv.gz", ct)
  dt <- data.table::fread(fn, select = c("Ensembl_ID", keep_cols), data.table = TRUE)
  mat_log <- as.matrix(dt[keep_row_idx, -1L, with = FALSE])
  storage.mode(mat_log) <- "numeric"
  mat_lin <- pmax(2^mat_log - 1, 0)
  rownames(mat_lin) <- keep_syms
  colnames(mat_lin) <- keep_cols
  rm(dt, mat_log)

  # 1) Main ssGSEA (stemness + Reactome IFN alpha/beta) without normalization
  p_main <- GSVA::ssgseaParam(exprData = mat_lin, geneSets = gene_sets_main, alpha = 0.25, normalize = FALSE)
  ssgsea_blocks[[ct]] <- GSVA::gsva(p_main, verbose = FALSE)

  # 2) Exact xCell::rawEnrichmentAnalysis per-sample steps (subset to xCell genes, column rank, ssGSEA normalize=FALSE)
  xmat <- mat_lin[xcell_row_idx, , drop = FALSE]
  rownames(xmat) <- xcell_shared
  xmat <- apply(xmat, 2L, rank)
  p_xc <- GSVA::ssgseaParam(exprData = xmat, geneSets = xCell.data$signatures, normalize = FALSE)
  xcell_sig_blocks[[ct]] <- GSVA::gsva(p_xc, verbose = FALSE)

  message(sprintf("  [%s] n=%d done", ct, length(keep_cols)))
  rm(mat_lin, xmat)
  gc(FALSE)
}

# Combine score blocks and verify column alignment with merged_meta
ssgsea_raw <- do.call(cbind, ssgsea_blocks)
stopifnot(identical(colnames(ssgsea_raw), merged_meta$sample_id))

merged_meta[, stemness_raw := as.numeric(ssgsea_raw["stemness", ])]
merged_meta[, stemness     := as.numeric(scale(stemness_raw))]
merged_meta[, ifn_raw      := as.numeric(ssgsea_raw["ifn_alpha_beta", ])]
merged_meta[, ifn_score    := as.numeric(scale(ifn_raw))]

# Exact global xCell::rawEnrichmentAnalysis post-steps: subtract global row min, average by cell type
xc_scores <- do.call(cbind, xcell_sig_blocks)
stopifnot(identical(colnames(xc_scores), merged_meta$sample_id))
xc_scores <- xc_scores - apply(xc_scores, 1L, min)
cell_types <- unlist(strsplit(rownames(xc_scores), "%"))
cell_types <- cell_types[seq(1L, length(cell_types), 3L)]
# Fast exact equivalent of aggregate(xc_scores ~ cell_types, FUN = mean) preserving exact colnames
ct_unique <- sort(unique(cell_types))
xcell_raw <- do.call(rbind, lapply(ct_unique, function(ct_name) {
  colMeans(xc_scores[cell_types == ct_name, , drop = FALSE])
}))
rownames(xcell_raw) <- ct_unique
colnames(xcell_raw) <- merged_meta$sample_id

req <- c("CD8+ T-cells", "NK cells", "B-cells")
stopifnot(all(req %in% rownames(xcell_raw)))
merged_meta[, xcell_cd8_z := as.numeric(scale(xcell_raw["CD8+ T-cells", ]))]
merged_meta[, xcell_nk_z  := as.numeric(scale(xcell_raw["NK cells", ]))]
merged_meta[, xcell_b_z   := as.numeric(scale(xcell_raw["B-cells", ]))]
merged_meta[, immune_signature := xcell_cd8_z + xcell_nk_z + xcell_b_z]

row_flow <- list(
  list(step = "tcga_raw_21_cancers", n = n_raw_total),
  list(step = "tcga_primary_plus_skcm_met", n = n_after_type),
  list(step = "tcga_remove_duplicate_patients", n = n_after_nodup, dropped_patients = length(dup_pats)),
  list(step = "tcga_match_aran_consensus_purity", n = n_final, n_cancers = n_cancers_final)
)

out <- list(
  meta = merged_meta,
  xcell_raw = xcell_raw,
  gene_coverage = list(
    n_ensembl = length(ensembl_ids_ref),
    n_symbols = length(keep_syms),
    stemness_mapped = length(stem_overlap),
    stemness_total = length(stemness_genes),
    ifn_mapped = length(ifn_overlap),
    ifn_total = length(ifn_info$symbols),
    ifn_path_id = ifn_info$path_id,
    ifn_path_name = ifn_info$path_name,
    xcell_genes_mapped = length(xcell_shared),
    xcell_genes_total = length(xCell.data$genes)
  ),
  row_flow = row_flow
)

saveRDS(out, ckpt_path)
message("[01_tcga_scores] Saved checkpoint to ", ckpt_path)
