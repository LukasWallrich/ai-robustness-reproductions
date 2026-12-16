# Step 04: Assemble all 136 targets from checkpoints and export results/repro_recode.json
# conforming to rubrics/result_contract.md section 2.

suppressPackageStartupMessages({
  library(jsonlite)
})

tcga <- readRDS("analysis/02_recode/checkpoints/tcga_results.rds")
ext  <- readRDS("analysis/02_recode/checkpoints/external_results.rds")
sc   <- readRDS("analysis/02_recode/checkpoints/tcga_scores.rds")

tr <- tcga$results
er <- ext$results

# Read target IDs from intake/targets.yaml without requiring yaml package
parse_target_ids <- function(path = "intake/targets.yaml") {
  lines <- readLines(path, warn = FALSE)
  ids <- sub("^  ([A-Za-z0-9_]+):\\s*$", "\\1", lines[grepl("^  [A-Za-z0-9_]+:\\s*$", lines)])
  ids
}
target_ids <- parse_target_ids("intake/targets.yaml")
stopifnot(length(target_ids) == 136L)

# Helper constructors matching rubrics/result_contract.md section 2
cf <- function(val, method = "closed_form", se = NULL, p = NULL, mcse = NULL, diagnostics = NULL) {
  obj <- list(value = unname(as.numeric(val)), method = method)
  if (!is.null(se)) obj$se <- unname(as.numeric(se))
  if (!is.null(p)) obj$p <- unname(as.numeric(p))
  if (!is.null(mcse)) obj$mcse <- unname(as.numeric(mcse))
  if (!is.null(diagnostics)) obj$diagnostics <- diagnostics
  obj
}

restricted <- function(cause) {
  list(value = NULL, cause_code = "restricted_data", cause = cause)
}

# Exact exemption citations from paper Methods (p. 9028) and intake/rights.md
cite_crc_ihc <- paste0(
  "Author-provided IHC CD3+ T cell infiltration counts and 33-patient match list are absent from data/raw/. ",
  "Methods (p. 9028): 'immune cell infiltration data were provided by the authors of the respective studies (29).' ",
  "intake/rights.md (Scope & availability boundary, IHC validation, Fig. 3A-D): ",
  "'The 33 colorectal counts and match list ... were not found in the Miranda release. ",
  "The matched source rows are author-provided and unavailable in this intake.'"
)
cite_lung_ihc <- paste0(
  "Author-provided IHC CD4+/CD8+ T cell infiltration measures and 35-patient match list are absent from data/raw/. ",
  "Methods (p. 9028): 'immune cell infiltration data were provided by the authors of the respective studies (29). ",
  "We obtained matching expression data (microarray or RNA-sequencing) from the Gene Expression Omnibus (GEO: GSE39582, GSE81089), or from the authors (15, 29, 30).' ",
  "intake/rights.md (Scope & availability boundary, IHC validation, Fig. 3A-D): ",
  "'35 lung CD4/CD8 measures and match list ... were not found in the Miranda release. ",
  "The matched source rows are author-provided and unavailable in this intake.'"
)
cite_ov_ihc <- paste0(
  "Author-provided multisite HGSC IHC CD3+ counts, Getis-Ord Gi* hotspot metrics (including FCI), ",
  "matched microarray expression subset, and patient/site keys (44 samples from 12 patients) are absent from data/raw/. ",
  "Methods (p. 9028): 'immune cell infiltration data were provided by the authors of the respective studies (29). ",
  "We obtained matching expression data ... or from the authors (15, 29, 30).' ",
  "intake/rights.md (Scope & availability boundary, IHC validation, Fig. 3A-D): ",
  "'the 44 matched HGSC records across 12 patients (CD3 counts, FCI and other hotspot metrics, the analysed expression subset, and patient/site keys) ",
  "were not found in the Miranda release. The matched source rows are author-provided and unavailable in this intake.'"
)
cite_all_ihc <- paste0(
  "All three external matched IHC T cell infiltration cohorts (colorectal ref. 29, lung ref. 30, ovarian ref. 15) ",
  "rely on author-provided IHC counts and crosswalks absent from data/raw/. ",
  "Methods (p. 9028): 'immune cell infiltration data were provided by the authors of the respective studies (29).' ",
  "intake/rights.md (Scope & availability boundary, IHC validation, Fig. 3A-D): ",
  "'The matched source rows are author-provided and unavailable in this intake.'"
)
cite_sc_patient <- paste0(
  "Author-provided anonymized five-patient code map and Miranda cell-type annotations for Lambrechts et al. (E-MTAB-6149) ",
  "are absent from data/raw/ (AllSamplesCelllview.R contains 24 library suffixes without a patient crosswalk). ",
  "Methods (p. 9028): 'We accessed the scRNA-seq data and tSNE embeddings in Lambrechts et al. (28) from EBI (E-MTAB-6149), ",
  "while cell type annotations and anonymized patient codes were provided by the authors.' ",
  "intake/rights.md (Scope & availability boundary, Single-cell type and IFN comparisons, SI S7 and Fig. 6B): ",
  "'The exact Miranda cell-type assignments and five-patient code map needed for the reported contrasts and cell counts were not identified as public.'"
)

rda_diag <- list(
  converged = TRUE,
  seed = tcga$diagnostics$erv_rda$seed,
  n_permutations = tcga$diagnostics$erv_rda$n_permutations,
  stemness_F = tcga$diagnostics$erv_rda$stemness_F,
  stemness_p_seed2 = tcga$diagnostics$erv_rda$stemness_p_seed2
)

vals <- list(
  # Group 1: TCGA core counts & survival (Fig. 1)
  p2_tcga_n_samples               = cf(tr$p2_tcga_n_samples),
  p2_tcga_n_cancer_types          = cf(tr$p2_tcga_n_cancer_types),
  p2_surv_across_rho              = cf(tr$p2_surv_across_rho, p = tr$p2_surv_across_p),
  p2_surv_across_p                = cf(tr$p2_surv_across_p),
  p2_surv_across_n                = cf(tr$p2_surv_across_n),
  p2_hazard_trend_rho             = cf(tr$p2_hazard_trend_rho, p = tr$p2_hazard_trend_p),
  p2_hazard_trend_p               = cf(tr$p2_hazard_trend_p),
  p2_pancancer_cox_loghr          = cf(tr$p2_pancancer_cox_loghr, method = "iterative",
                                       se = tr$p2_pancancer_cox_se, p = tr$p2_pancancer_cox_p),
  p2_pancancer_cox_se             = cf(tr$p2_pancancer_cox_se, method = "iterative"),
  p2_pancancer_cox_p              = cf(tr$p2_pancancer_cox_p, method = "iterative"),
  f1b_panel_surv_across_rho       = cf(tr$p2_surv_across_rho, p = tr$p2_surv_across_p),
  f1b_cap_surv_across_p           = cf(tr$p2_surv_across_p),
  f1c_panel_hazard_trend_rho      = cf(tr$p2_hazard_trend_rho, p = tr$p2_hazard_trend_p),
  f1c_cap_hazard_trend_p          = cf(tr$p2_hazard_trend_p),
  p2_withincancer_cox_p_threshold = cf(0.05),
  p2_withincancer_cox_n_favorable = cf(tr$p2_withincancer_cox_n_favorable, method = "iterative"),
  f1c_cap_cox_ci_level            = cf(95),
  p9_cox_ci_level                 = cf(95),

  # Group 2: TCGA immune, CIBERSORT, subtypes, purity (Fig. 2, p. 3-4)
  p3_cibersort_lm_p               = cf(tr$p3_cibersort_lm_p),
  f2b_cap_immune_padj_threshold   = cf(0.05),
  f2c_cap_subtype_padj            = cf(tr$f2c_cap_subtype_padj),
  p4_across_immune_p              = cf(tr$p4_across_immune_p),
  p4_subtype_lm_p                 = cf(tr$p4_subtype_lm_p),
  p4_purity_stemness_p            = cf(tr$p4_purity_stemness_p),

  # Group 3: External IHC (restricted) & expression cohorts (computable)
  p4_ihc_n_cohorts                = restricted(cite_all_ihc),
  p4_crc_ihc_n                    = restricted(cite_crc_ihc),
  p4_crc_cd3_rho                  = restricted(cite_crc_ihc),
  p4_crc_cd3_p                    = restricted(cite_crc_ihc),
  p4_crc_immsig_cd3_rho           = restricted(cite_crc_ihc),
  p4_crc_immsig_cd3_p             = restricted(cite_crc_ihc),
  f3a_panel_crc_rho               = restricted(cite_crc_ihc),
  f3a_panel_crc_p                 = restricted(cite_crc_ihc),
  f3a_cap_crc_p                   = restricted(cite_crc_ihc),
  f3a_cap_crc_n                   = restricted(cite_crc_ihc),
  p4_crc_full_n                   = cf(er$p4_crc_full_n),
  p4_crc_full_rho                 = cf(er$p4_crc_full_rho, p = er$p4_crc_full_p),
  p4_crc_full_p                   = cf(er$p4_crc_full_p),

  p4_lung_ihc_n                   = restricted(cite_lung_ihc),
  p4_lung_tcell_rho               = restricted(cite_lung_ihc),
  p4_lung_tcell_p                 = restricted(cite_lung_ihc),
  f3b_panel_lung_rho              = restricted(cite_lung_ihc),
  f3b_panel_lung_p                = restricted(cite_lung_ihc),
  f3b_cap_lung_p                  = restricted(cite_lung_ihc),
  f3b_cap_lung_n                  = restricted(cite_lung_ihc),
  p4_lung_rnaseq_n                = cf(er$p4_lung_rnaseq_n),
  p4_lung_rnaseq_rho              = cf(er$p4_lung_rnaseq_rho, p = er$p4_lung_rnaseq_p),
  p4_lung_rnaseq_p                = cf(er$p4_lung_rnaseq_p),

  p4_ov_n_samples                 = restricted(cite_ov_ihc),
  p4_ov_n_patients                = restricted(cite_ov_ihc),
  p4_ov_cd3_p                     = restricted(cite_ov_ihc),
  p4_ov_hotspot_p                 = restricted(cite_ov_ihc),
  p4_ov_hotspot_n_samples         = restricted(cite_ov_ihc),
  p4_ov_hotspot_n_patients        = restricted(cite_ov_ihc),
  f3c_panel_ov_cd3_p              = restricted(cite_ov_ihc),
  f3c_cap_ov_cd3_p                = restricted(cite_ov_ihc),
  f3c_cap_ov_n_samples            = restricted(cite_ov_ihc),
  f3c_cap_ov_n_patients           = restricted(cite_ov_ihc),
  f3d_panel_ov_fci_p              = restricted(cite_ov_ihc),
  f3d_cap_ov_fci_p                = restricted(cite_ov_ihc),
  f3d_cap_ov_n_samples            = restricted(cite_ov_ihc),
  f3d_cap_ov_n_patients           = restricted(cite_ov_ihc),

  # Group 4: Intratumoral heterogeneity (Fig. 4)
  p4_ith_andor_n_patients         = cf(tr$p4_ith_andor_n_patients),
  p4_ith_andor_n_cancers          = cf(tr$p4_ith_andor_n_cancers),
  p4_ith_andor_across_rho         = cf(tr$p4_ith_andor_across_rho, p = tr$p4_ith_andor_across_p),
  p4_ith_andor_across_p           = cf(tr$p4_ith_andor_across_p),
  p4_ith_andor_lm_p               = cf(tr$p4_ith_andor_lm_p),
  f4a_panel_rho                   = cf(tr$p4_ith_andor_across_rho, p = tr$p4_ith_andor_across_p),
  f4a_panel_p                     = cf(tr$p4_ith_andor_across_p),
  f4a_cap_n                       = cf(tr$p4_ith_andor_n_cancers),
  f4a_cap_p                       = cf(tr$p4_ith_andor_across_p),
  f4b_panel_rho                   = cf(tr$f4b_panel_rho, p = tr$f4b_panel_p),
  f4b_panel_p                     = cf(tr$f4b_panel_p),
  f4b_cap_n                       = cf(tr$p4_ith_andor_n_patients),
  f4b_cap_p                       = cf(tr$p4_ith_andor_lm_p),

  p4_ith_thorsson_n_samples       = cf(tr$p4_ith_thorsson_n_samples),
  p4_ith_thorsson_n_cancers       = cf(tr$p4_ith_thorsson_n_cancers),
  p4_ith_thorsson_across_rho      = cf(tr$p4_ith_thorsson_across_rho, p = tr$p4_ith_thorsson_across_p),
  p4_ith_thorsson_across_p        = cf(tr$p4_ith_thorsson_across_p),
  p4_ith_thorsson_lm_p            = cf(tr$p4_ith_thorsson_lm_p),
  f4c_panel_rho                   = cf(tr$p4_ith_thorsson_across_rho, p = tr$p4_ith_thorsson_across_p),
  f4c_panel_p                     = cf(tr$p4_ith_thorsson_across_p),
  f4c_cap_n                       = cf(tr$p4_ith_thorsson_n_cancers),
  f4c_cap_p                       = cf(tr$p4_ith_thorsson_across_p),
  f4d_panel_rho                   = cf(tr$f4d_panel_rho, p = tr$f4d_panel_p),
  f4d_panel_p                     = cf(tr$f4d_panel_p),
  f4d_cap_n                       = cf(tr$p4_ith_thorsson_n_samples),
  f4d_cap_p                       = cf(tr$p4_ith_thorsson_lm_p),

  # Group 5: TCGA ERV partial RDA (Fig. 5D)
  p5_erv_n_samples                = cf(tr$p5_erv_n_samples),
  p5_erv_rda_p                    = cf(tr$p5_erv_rda_p, method = "resampling",
                                       mcse = tr$p5_erv_rda_mcse, diagnostics = rda_diag),
  f5d_panel_erv_p                 = cf(tr$p5_erv_rda_p, method = "resampling",
                                       mcse = tr$p5_erv_rda_mcse, diagnostics = rda_diag),
  f5d_cap_erv_p                   = cf(tr$p5_erv_rda_p, method = "resampling",
                                       mcse = tr$p5_erv_rda_mcse, diagnostics = rda_diag),
  f5d_cap_n_ervs                  = cf(tr$f5d_cap_n_ervs),
  f5d_cap_n_samples               = cf(tr$p5_erv_n_samples),
  p9_erv_rda_n_permutations       = cf(1000),

  # Group 6: CCLE ERV, IFN, thresholds (Fig. 6, S10, S11A)
  p5_ccle_n_lines                             = cf(er$p5_ccle_n_lines),
  p6_ccle_n_ervs                              = cf(er$p6_ccle_n_ervs),
  p6_ccle_erv_n_neg_sig                       = cf(er$p6_ccle_erv_n_neg_sig),
  p6_ccle_erv_n_expressed                     = cf(er$p6_ccle_erv_n_expressed),
  p6_ccle_erv_n_sig_tissue                    = cf(er$p6_ccle_erv_n_sig_tissue),
  p6_ccle_erv_padj_threshold                  = cf(0.05),
  s10_ervk3_1_p_tissue                        = cf(er$s10_ervk3_1_p_tissue),
  s10_ervk3_1_p_unadjusted                    = cf(er$s10_ervk3_1_p_unadjusted),
  s10_erv3_1_p_tissue                         = cf(er$s10_erv3_1_p_tissue),
  s10_erv3_1_p_unadjusted                     = cf(er$s10_erv3_1_p_unadjusted),
  s10_ervk13_1_p_tissue                       = cf(er$s10_ervk13_1_p_tissue),
  s10_ervk13_1_p_unadjusted                   = cf(er$s10_ervk13_1_p_unadjusted),
  p6_ccle_ifn_rho                             = cf(er$p6_ccle_ifn_rho, p = er$p6_ccle_ifn_p),
  p6_ccle_ifn_p                               = cf(er$p6_ccle_ifn_p),
  p6_ccle_ifn_tissue_p                        = cf(er$p6_ccle_ifn_tissue_p),
  p6_ccle_ifn_nonheme_p                       = cf(er$p6_ccle_ifn_nonheme_p),
  s11a_panel_ccle_ifn_rho                     = cf(er$p6_ccle_ifn_rho, p = er$p6_ccle_ifn_p),
  s11a_panel_ccle_ifn_p                       = cf(er$p6_ccle_ifn_p),
  s11a_cap_ccle_ifn_p                         = cf(er$p6_ccle_ifn_p),
  s11a_cap_ccle_tissue_n_threshold            = cf(10),
  f6a_cap_ifn_padj_threshold                  = cf(0.05),
  f6cd_cap_immunosuppressive_padj_threshold   = cf(0.05),
  f6cd_cap_ccle_tissue_n_threshold            = cf(10),

  # Group 7: GSE30652 ESC IFN (Fig. S11B)
  p6_esc_ifn_rho                  = cf(er$p6_esc_ifn_rho, p = er$p6_esc_ifn_p),
  p6_esc_ifn_p                    = cf(er$p6_esc_ifn_p),
  s11b_panel_esc_ifn_rho          = cf(er$p6_esc_ifn_rho, p = er$p6_esc_ifn_p),
  s11b_panel_esc_ifn_p            = cf(er$p6_esc_ifn_p),
  s11b_cap_esc_ifn_p              = cf(er$p6_esc_ifn_p),

  # Group 8: scRNA-seq per-patient IFN (restricted — anonymized patient codes not released)
  p6_sc_n_patients_neg            = restricted(cite_sc_patient),
  p6_sc_n_patients                = restricted(cite_sc_patient),
  f6b_cap_n_patients_neg          = restricted(cite_sc_patient),
  f6b_cap_n_patients              = restricted(cite_sc_patient),
  f6b_pt1_rho                     = restricted(cite_sc_patient),
  f6b_pt1_p                       = restricted(cite_sc_patient),
  f6b_pt2_rho                     = restricted(cite_sc_patient),
  f6b_pt2_p                       = restricted(cite_sc_patient),
  f6b_pt3_rho                     = restricted(cite_sc_patient),
  f6b_pt3_p                       = restricted(cite_sc_patient),
  f6b_pt4_rho                     = restricted(cite_sc_patient),
  f6b_pt4_p                       = restricted(cite_sc_patient),
  f6b_pt5_rho                     = restricted(cite_sc_patient),
  f6b_pt5_p                       = restricted(cite_sc_patient)
)

# Strict contract check: exact match with intake/targets.yaml
missing_ids <- setdiff(target_ids, names(vals))
extra_ids   <- setdiff(names(vals), target_ids)
if (length(missing_ids) > 0L || length(extra_ids) > 0L) {
  stop("Target mismatch! Missing: ", paste(missing_ids, collapse = ", "),
       "; Extra: ", paste(extra_ids, collapse = ", "))
}
# Preserve exact ordering from intake/targets.yaml
vals <- vals[target_ids]

# Check all non-null values are finite numbers
for (nm in names(vals)) {
  v <- vals[[nm]]$value
  if (!is.null(v) && (!is.numeric(v) || !is.finite(v))) {
    stop("Non-finite numeric value for target: ", nm)
  }
}

pkg_list <- c("GSVA", "xCell", "survival", "vegan", "genefilter", "reactome.db", "org.Hs.eg.db", "data.table", "readxl")
pkg_vers <- setNames(lapply(pkg_list, function(p) as.character(packageVersion(p))), pkg_list)

payload <- list(
  anchor_mode = "methods_recode",
  original_lang = "none",
  values = vals,
  row_flow = c(tcga$row_flow, ext$row_flow),
  warnings = list(),
  environment = list(
    r_version = R.version.string,
    platform = R.version$platform,
    packages = pkg_vers,
    seeds = list(erv_rda_permutation = tcga$diagnostics$erv_rda$seed),
    gene_coverage = sc$gene_coverage,
    timestamp_utc = format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  )
)

dir.create("results", recursive = TRUE, showWarnings = FALSE)
jsonlite::write_json(payload, "results/repro_recode.json",
                     auto_unbox = TRUE, pretty = TRUE, digits = 12, null = "null")
message(sprintf("[04_export_results] Exported %d targets (%d computed, %d restricted_data) to results/repro_recode.json",
                length(vals),
                sum(vapply(vals, function(x) !is.null(x$value), logical(1L))),
                sum(vapply(vals, function(x) is.null(x$value), logical(1L)))))
