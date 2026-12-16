# Shared helper functions for Miranda et al. (2019) PNAS Methods recode.
# Executed from the study root directory using the locked R library.

suppressPackageStartupMessages({
  library(data.table)
  library(readxl)
  library(GSVA)
  library(xCell)
  library(AnnotationDbi)
  library(org.Hs.eg.db)
  library(reactome.db)
})

# Load Dataset S1A curated 109-gene stemness signature
load_stemness_genes <- function(path = "data/raw/pnas.1818210116.sd01.xlsx") {
  df <- readxl::read_excel(path, sheet = "S1A Curated stemness signature")
  genes <- trimws(as.character(df[[3]]))
  genes <- genes[!is.na(genes) & nzchar(genes)]
  unique(genes)
}

# Load Reactome Interferon alpha/beta signaling gene set (R-HSA-909733) via reactome.db + org.Hs.eg.db
load_reactome_ifn_genes <- function() {
  path_names <- AnnotationDbi::select(
    reactome.db::reactome.db,
    keys = AnnotationDbi::keys(reactome.db::reactome.db, keytype = "PATHID"),
    columns = c("PATHID", "PATHNAME"),
    keytype = "PATHID"
  )
  hit <- path_names[grepl("Homo sapiens: Interferon alpha/beta signaling$", path_names$PATHNAME, ignore.case = TRUE), ]
  if (nrow(hit) != 1L) {
    hit <- path_names[grepl("Interferon alpha/beta signaling", path_names$PATHNAME, ignore.case = TRUE) &
                        grepl("^Homo sapiens", path_names$PATHNAME), ]
  }
  stopifnot(nrow(hit) >= 1L)
  path_id <- hit$PATHID[[1L]]
  entrez <- AnnotationDbi::select(
    reactome.db::reactome.db,
    keys = path_id,
    columns = c("PATHID", "ENTREZID"),
    keytype = "PATHID"
  )$ENTREZID
  entrez <- unique(entrez[!is.na(entrez)])
  syms <- suppressMessages(AnnotationDbi::select(
    org.Hs.eg.db::org.Hs.eg.db,
    keys = entrez,
    columns = "SYMBOL",
    keytype = "ENTREZID"
  ))$SYMBOL
  syms <- unique(syms[!is.na(syms) & nzchar(syms)])
  list(path_id = path_id, path_name = hit$PATHNAME[[1L]], entrez = entrez, symbols = syms)
}

# Build Ensembl base-ID -> HGNC symbol map prioritizing GENCODE v22 (historical TCGA GDC),
# with GENCODE v36 fallback for IDs not present in v22.
load_gencode_map <- function(
    v22_path = "data/raw/tcga/gencode.v22.annotation.gene.probeMap",
    v36_path = "data/raw/gencode.v36.annotation.gtf.gene.probemap"
) {
  v22 <- data.table::fread(v22_path, select = c("id", "gene"), data.table = TRUE)
  v36 <- data.table::fread(v36_path, select = c("id", "gene"), data.table = TRUE)
  v22[, base_id := sub("\\..*$", "", id)]
  v36[, base_id := sub("\\..*$", "", id)]
  v22 <- v22[!is.na(gene) & nzchar(gene) & !duplicated(base_id)]
  v36 <- v36[!is.na(gene) & nzchar(gene) & !duplicated(base_id)]
  extra <- v36[!(base_id %in% v22$base_id)]
  combined <- rbind(v22[, .(base_id, gene)], extra[, .(base_id, gene)])
  setNames(combined$gene, combined$base_id)
}

# Collapse a numeric expression matrix (rows = features, cols = samples) to unique gene symbols
# by retaining the feature (transcript/probe) with highest mean expression across samples.
collapse_to_max_mean_symbol <- function(mat, symbols) {
  keep <- !is.na(symbols) & nzchar(symbols)
  mat <- mat[keep, , drop = FALSE]
  symbols <- symbols[keep]
  rmeans <- rowMeans(mat, na.rm = TRUE)
  # Order by decreasing row mean so first occurrence of each symbol has max mean
  ord <- order(rmeans, decreasing = TRUE)
  mat <- mat[ord, , drop = FALSE]
  symbols <- symbols[ord]
  first_idx <- !duplicated(symbols)
  out <- mat[first_idx, , drop = FALSE]
  rownames(out) <- symbols[first_idx]
  out
}

# Compute ssGSEA without normalization (GSVA 2.x API) and return raw and z-scored vectors
compute_ssgsea_scores <- function(expr_mat, gene_sets) {
  param <- GSVA::ssgseaParam(
    exprData = as.matrix(expr_mat),
    geneSets = gene_sets,
    alpha = 0.25,
    normalize = FALSE
  )
  raw_mat <- GSVA::gsva(param, verbose = FALSE)
  z_mat <- t(apply(raw_mat, 1L, function(x) as.numeric(scale(x))))
  colnames(z_mat) <- colnames(raw_mat)
  rownames(z_mat) <- rownames(raw_mat)
  list(raw = raw_mat, z = z_mat)
}

# Compute xCell raw enrichment scores and sum z-scored CD8+ T-cells, NK cells, and B-cells
compute_xcell_immune_signature <- function(expr_mat, n_cores = 1L) {
  data("xCell.data", package = "xCell", envir = environment())
  raw_scores <- xCell::rawEnrichmentAnalysis(
    expr = as.matrix(expr_mat),
    signatures = xCell.data$signatures,
    genes = xCell.data$genes,
    parallel.sz = n_cores
  )
  # aggregate() inside xCell::rawEnrichmentAnalysis may mangle hyphenated barcodes via make.names()
  stopifnot(ncol(raw_scores) == ncol(expr_mat))
  colnames(raw_scores) <- colnames(expr_mat)
  req <- c("CD8+ T-cells", "NK cells", "B-cells")
  missing_ct <- setdiff(req, rownames(raw_scores))
  if (length(missing_ct) > 0L) {
    stop("Missing expected xCell cell types: ", paste(missing_ct, collapse = ", "))
  }
  cd8_z <- as.numeric(scale(as.numeric(raw_scores["CD8+ T-cells", ])))
  nk_z  <- as.numeric(scale(as.numeric(raw_scores["NK cells", ])))
  b_z   <- as.numeric(scale(as.numeric(raw_scores["B-cells", ])))
  immune_sig <- cd8_z + nk_z + b_z
  names(immune_sig) <- colnames(raw_scores)
  list(
    raw = raw_scores,
    cd8_z = setNames(cd8_z, colnames(raw_scores)),
    nk_z = setNames(nk_z, colnames(raw_scores)),
    b_z = setNames(b_z, colnames(raw_scores)),
    immune_signature = immune_sig
  )
}

# Parse a GEO GPL .annot.gz file into probe -> unambiguous HGNC gene symbol map
load_gpl_annot_map <- function(path) {
  con <- gzfile(path, "rt")
  on.exit(close(con), add = TRUE)
  lines <- readLines(con, warn = FALSE)
  beg <- which(grepl("^!platform_table_begin", lines))[1L]
  end <- which(grepl("^!platform_table_end", lines))[1L]
  tbl_lines <- lines[(beg + 1L):(end - 1L)]
  dt <- data.table::fread(text = paste(tbl_lines, collapse = "\n"), sep = "\t",
                          quote = "", fill = TRUE, data.table = TRUE)
  sym <- trimws(as.character(dt[["Gene symbol"]]))
  id  <- trimws(as.character(dt[["ID"]]))
  # Retain unambiguous single-gene probes (exclude empty and multi-gene '///' annotations)
  keep <- !is.na(sym) & nzchar(sym) & !grepl("///", sym, fixed = TRUE)
  setNames(sym[keep], id[keep])
}

# Spearman correlation test guarding against AS 89 exact-algorithm underflow to 0
# when n < 1290 with no ties (falls back to asymptotic t-approximation used by R when ties exist or n >= 1290).
spearman_test_safe <- function(x, y) {
  ct <- suppressWarnings(stats::cor.test(x, y, method = "spearman"))
  p_val <- as.numeric(ct$p.value)
  if (is.finite(p_val) && p_val == 0) {
    ct_asym <- suppressWarnings(stats::cor.test(x, y, method = "spearman", exact = FALSE))
    p_val <- as.numeric(ct_asym$p.value)
  }
  list(rho = unname(as.numeric(ct$estimate)), p = p_val)
}

# Parse a GEO series_matrix.txt.gz expression table and key sample metadata lines
parse_geo_series_matrix <- function(path) {
  con <- gzfile(path, "rt")
  on.exit(close(con), add = TRUE)
  lines <- readLines(con, warn = FALSE)
  beg <- which(grepl("^!series_matrix_table_begin", lines))[1L]
  end <- which(grepl("^!series_matrix_table_end", lines))[1L]
  meta_lines <- lines[seq_len(beg - 1L)]
  tbl_lines <- lines[(beg + 1L):(end - 1L)]
  dt <- data.table::fread(text = paste(tbl_lines, collapse = "\n"), sep = "\t", data.table = TRUE)
  probe_ids <- gsub('^"|"$', "", as.character(dt[[1L]]))
  sample_ids <- gsub('^"|"$', "", names(dt)[-1L])
  mat <- as.matrix(dt[, -1L, with = FALSE])
  storage.mode(mat) <- "numeric"
  rownames(mat) <- probe_ids
  colnames(mat) <- sample_ids
  list(expr = mat, meta_lines = meta_lines)
}
