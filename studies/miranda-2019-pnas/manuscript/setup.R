# Shared setup for manuscript.qmd and supplement.qmd. Strict: a missing input stops the render.
source("quarto_helpers.R")
load_repro_bundle("..")
knitr::opts_chunk$set(echo = FALSE)

# Load auxiliary JSON records (registration release, ReviScope audit, anchor/recode metadata)
.aux_env <- new.env(parent = emptyenv())
.load_aux <- function(study_root = "..") {
  read_j <- function(...) {
    p <- file.path(study_root, ...)
    if (!file.exists(p)) stop("Missing auxiliary input ", p, call. = FALSE)
    jsonlite::read_json(p, simplifyVector = FALSE)
  }
  .aux_env$release <- read_j("protocol", "registration_release.json")
  .aux_env$reviscope <- read_j("provenance", "reviscope.json")
  .aux_env$anchor_full <- read_j("results", "repro_anchor.json")
  .aux_env$recode_full <- read_j("results", "repro_recode.json")
  .aux_env$lock_receipt <- read_j("protocol", "lock_receipt.json")
}
.load_aux("..")

# ---- Scalar helpers bound directly to typed JSON fields ----
n_targets_total <- function() length(.b()$original_values)
n_tcga_sites <- function() length(.b()$tier1[["T1-01"]]$full$sites)
n_ccle_nonheme_tissues <- function() length(.b()$tier1[["T1-06"]]$cells$ccle_nonheme_tissue$tissues)
n_ccle_all_tissues <- function() length(.b()$tier1[["T1-08"]]$cells$ccle_cd276$alternative$groups)
t106_known_sites <- function() .b()$tier1[["T1-06"]]$inputs$crosswalk[[1L]]$N

t1_top <- function(check, ...) .dig(.b()$tier1, check, ..., what = "Tier 1 top-level field")
anchor_diag <- function(...) .dig(.aux_env$anchor_full$diagnostics, ..., what = "anchor diagnostic")
anchor_flow <- function(stage_name, field) {
  hit <- Filter(function(x) identical(x$stage, stage_name), .aux_env$anchor_full$row_flow)
  if (length(hit) != 1L) stop("Missing anchor row_flow stage ", stage_name, call. = FALSE)
  .dig(hit[[1L]], field, what = paste0("anchor row_flow ", stage_name))
}

anchor_pooled_ph_p <- function(term = "stemness") {
  ph <- anchor_diag("survival", "pooled", "ph")
  hit <- Filter(function(x) identical(x$`_row`, term), ph)
  if (length(hit) != 1L) stop("Missing pooled PH term ", term, call. = FALSE)
  hit[[1L]]$p
}

site_stat <- function(check, branch, site_code, field) {
  sites <- if (identical(branch, "full")) {
    .b()$tier1[[check]]$full$sites
  } else if (identical(branch, "cpe")) {
    .b()$tier1[[check]]$cpe_comparator$sites
  } else {
    .b()$tier1[[check]]$cells$ihc_partial[[branch]]$sites
  }
  hit <- Filter(function(x) identical(x$site, site_code), sites)
  if (length(hit) != 1L) stop("Missing site ", site_code, " in ", check, " ", branch, call. = FALSE)
  hit[[1L]][[field]]
}

cox_site_stat <- function(site_code, field) {
  if (field %in% c("p", "q", "log_hr")) {
    fam <- .b()$tier1[["T1-05"]]$family
    hit <- Filter(function(x) identical(x$site, site_code), fam)
    if (length(hit) != 1L) stop("Missing Cox family site ", site_code, call. = FALSE)
    return(hit[[1L]][[field]])
  }
  .dig(.b()$tier1, "T1-05", "sites", site_code, field, what = "Cox site field")
}

cox_ph_flagged_sites <- function(term = "S", alpha = 0.05) {
  sites <- .b()$tier1[["T1-05"]]$sites
  names(Filter(function(s) {
    hit <- Filter(function(p) identical(p$term, term), s$ph)
    length(hit) == 1L && is.numeric(hit[[1L]]$p) && hit[[1L]]$p < alpha
  }, sites))
}

erv_locus_stat <- function(locus_name, field) {
  loci <- .b()$tier1[["T1-07"]]$cells$erv_negative_breadth$alternative$loci
  hit <- Filter(function(x) identical(x$locus, locus_name), loci)
  if (length(hit) != 1L) stop("Missing ERV locus ", locus_name, call. = FALSE)
  hit[[1L]][[field]]
}

t108_count <- function(cell, field) {
  .dig(.b()$tier1, "T1-08", "cells", cell, "alternative", "counts", what = "T1-08 counts")[[1L]][[field]]
}

n_unreached_os <- function() t1_top("T1-04", "unreached")

n_restricted_by_claim <- function(claim_id) {
  length(claim_field(claim_id, "axis_a", "unavailable_source_records"))
}

pct_change_mag <- function(before, after) {
  100 * (abs(before) - abs(after)) / abs(before)
}

fmt_signed <- function(value, digits = 3L) {
  n <- as.numeric(value)
  s <- fmt_num(n, digits)
  if (n > 0) paste0("+", s) else s
}

fmt_p_inline <- function(p) {
  p <- as.numeric(p)
  if (p < .001) "*P* < .001" else paste0("*P* = ", sub("^0", "", fmt_num(p, 3L)))
}

fmt_p_plain <- function(p) {
  p <- as.numeric(p)
  if (p < .001) "< .001" else sub("^0", "", fmt_num(p, 3L))
}

fmt_p_eq <- function(p) {
  p <- as.numeric(p)
  if (p < .001) "P < .001" else paste0("P = ", sub("^0", "", fmt_num(p, 3L)))
}

fmt_p_eq_md <- function(p) {
  p <- as.numeric(p)
  if (p < .001) "*P* < .001" else paste0("*P* = ", sub("^0", "", fmt_num(p, 3L)))
}

fmt_q_inline <- function(q) {
  q <- as.numeric(q)
  if (q < .001) "*q* < .001" else paste0("*q* = ", sub("^0", "", fmt_num(q, 3L)))
}

fmt_q_eq <- function(q) {
  q <- as.numeric(q)
  if (q < .001) "q < .001" else paste0("q = ", sub("^0", "", fmt_num(q, 3L)))
}

release_url <- function() .aux_env$release$url
reviscope_field <- function(...) .dig(.aux_env$reviscope, ..., what = "reviscope field")

n_reviscope_findings <- function(classification = NULL) {
  f <- .aux_env$reviscope$audit$findings
  if (is.null(classification)) return(length(f))
  sum(vapply(f, function(x) identical(x$classification, classification), logical(1)))
}
n_reviscope_candidates <- function() length(.aux_env$reviscope$candidates)
n_reviscope_postlock <- function() length(.aux_env$reviscope$postlock_candidates)
n_reviscope_excluded <- function() length(.aux_env$reviscope$excluded)

.clean_text <- function(s) {
  s <- gsub("\\.\\.+", ".", as.character(s))
  trimws(s)
}

.code_snake <- function(s) {
  gsub("([a-z][a-z0-9]*(?:_[a-z0-9]+)+)", "`\\1`", as.character(s), perl = TRUE)
}

.pretty_tissue <- function(s) {
  out <- tolower(gsub("_", " ", as.character(s), fixed = TRUE))
  paste0(toupper(substr(out, 1L, 1L)), substring(out, 2L))
}

# Helper for Section B Fig. 4 caption note (E10)
t102_fit_str <- function(cell, slot = c("anchor", "site_only", "pooled"), digits = 3L) {
  slot <- match.arg(slot)
  cobj <- .b()$tier1[["T1-02"]]$cells[[cell]]
  if (identical(slot, "anchor")) {
    s <- cobj$anchor
    return(paste0(fmt_signed(s$estimate, digits), " ", fmt_ci(s$ci, digits), ", ", fmt_p_inline(s$p)))
  }
  if (identical(slot, "site_only")) {
    s <- cobj$context$site_only
    return(paste0(fmt_signed(s$estimate, digits), " ", fmt_ci(s$ci, digits), ", ", fmt_p_inline(s$p)))
  }
  s <- cobj$context$pooled
  paste0("*ρ* = ", fmt_signed(s$estimate, 3L), ", ", fmt_p_inline(s$p))
}

# ---- Main-Text Table 1: Plain-English Overview (zero IDs, zero scoring-engine labels) ----
tbl_plan_overview <- function() {
  data.frame(
    Question = c(
      "Immune infiltration",
      "Overall survival",
      "Overall survival",
      "Intratumoural heterogeneity",
      "Intratumoural heterogeneity",
      "Proposed immune mechanisms",
      "Proposed immune mechanisms",
      "Proposed immune mechanisms"
    ),
    `Planned reanalysis` = c(
      "Pathology-purity adjustment",
      "Within-cancer survival multiplicity",
      "Unreached median survival ordering",
      "Flexible purity gradients",
      "Alternative clone-count caller",
      "Signed retrovirus slopes",
      "Tissue-adjusted cell-line interferon",
      "Within-group immunosuppressive genes"
    ),
    `Analytical change` = c(
      "Partial out pathology tumour-purity ranks within each cancer on matched patients (consensus purity as comparator).",
      "Apply Benjamini–Hochberg false-discovery adjustment across the 21 per-cancer Cox models.",
      "Compute exact minimum and maximum across-cancer rank correlations over all follow-up-feasible orderings of unreached medians.",
      "Replace the shared linear purity term with cancer-specific natural cubic purity splines in both heterogeneity models.",
      "Substitute PyClone for EXPANDS clone counts on identical matched patients at cancer-median and patient levels.",
      "Replace the unsigned multivariate permutation test with locus-specific signed slopes and simultaneous confidence bounds.",
      "Add primary-tissue fixed effects to the non-haematopoietic cell-line interferon pathway regression on identical lines.",
      "Compute rank correlations separately within each cell-line tissue and TCGA cancer type rather than pooling groups."
    ),
    Role = c(
      "Sensitivity analysis",
      "Primary reanalysis",
      "Sensitivity analysis",
      "Primary reanalysis",
      "Sensitivity analysis",
      "Directional correction",
      "Primary reanalysis",
      "Sensitivity analysis"
    ),
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
}

# ---- Main-Text Table 2: Informative Paired Comparisons ----
tbl_key_comparisons <- function() {
  c_slope <- .b()$tier1[["T1-03"]]$cells$andor_adjusted_slope
  n_andor <- fmt_int(c_slope$anchor$n)
  n_andor_cancers <- .b()$tier1[["T1-03"]]$cells$andor_site_medians$anchor$n

  r1_ref <- paste0(
    fmt_signed(c_slope$anchor$estimate, 3L), " ", fmt_ci(c_slope$anchor$ci, 3L),
    ", ", fmt_p_eq_md(c_slope$anchor$p)
  )
  r1_alt <- paste0(
    fmt_signed(c_slope$alternative$estimate, 3L), " ", fmt_ci(c_slope$alternative$ci, 3L),
    ", ", fmt_p_eq_md(c_slope$alternative$p)
  )
  r1_diff <- fmt_signed(c_slope$delta, 3L)

  c_med <- .b()$tier1[["T1-03"]]$cells$andor_site_medians
  r2_ref <- paste0(fmt_signed(c_med$anchor$estimate, 3L), ", ", fmt_p_eq_md(c_med$anchor$p))
  r2_alt <- paste0(fmt_signed(c_med$alternative$estimate, 3L), ", ", fmt_p_eq_md(c_med$alternative$p))
  r2_diff <- fmt_signed(c_med$delta, 3L)

  c_ifn <- .b()$tier1[["T1-06"]]$cells$ccle_nonheme_tissue
  n_ccle <- fmt_int(c_ifn$anchor$n)
  n_tissues <- length(c_ifn$tissues)
  r3_ref <- paste0(
    fmt_signed(c_ifn$anchor$estimate, 3L), " ", fmt_ci(c_ifn$anchor$ci, 3L),
    ", ", fmt_p_eq_md(c_ifn$anchor$p)
  )
  r3_alt <- paste0(
    fmt_signed(c_ifn$alternative$estimate, 3L), " ", fmt_ci(c_ifn$alternative$ci, 3L),
    ", ", fmt_p_eq_md(c_ifn$alternative$p)
  )
  r3_diff <- fmt_signed(c_ifn$delta, 3L)

  data.frame(
    `Comparison (matched cohort and unit)` = c(
      paste0("Intratumoural heterogeneity patient slope: EXPANDS vs. PyClone (*n* = ", n_andor, " patients across ", n_andor_cancers, " cancers; clones per stemness SD)"),
      paste0("Intratumoural heterogeneity cancer-median correlation: EXPANDS vs. PyClone (", n_andor_cancers, " cancers from *n* = ", n_andor, " patients; Spearman ρ)"),
      paste0("Cell-line type I interferon pathway-score slope: unadjusted vs. tissue-adjusted (*n* = ", n_ccle, " non-haematopoietic lines across ", n_tissues, " tissues; pathway-score SD per stemness SD)")
    ),
    `Reference model` = c(
      paste0("EXPANDS: ", r1_ref),
      paste0("EXPANDS: ", r2_ref),
      paste0("Unadjusted: ", r3_ref)
    ),
    `Alternative model` = c(
      paste0("PyClone: ", r1_alt),
      paste0("PyClone: ", r2_alt),
      paste0("Tissue-adjusted: ", r3_alt)
    ),
    `Shift (alt. − ref.)` = c(r1_diff, r2_diff, r3_diff),
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
}

# ---- Supplement Section A Tables ----
tbl_supp_lock <- function() {
  df <- tbl_lock()
  extra <- data.frame(
    Field = c("Checks digest", "GitHub release", "Amendments"),
    Value = c(
      .dig(.b()$verdicts$lock, "checks_sha256", what = "checks digest"),
      release_url(),
      "None"
    ),
    stringsAsFactors = FALSE
  )
  rbind(df, extra)
}

tbl_supp_crosswalk <- function() {
  plain_names <- c(
    `T1-01` = "Pathology-purity adjustment",
    `T1-02` = "Flexible purity gradients",
    `T1-03` = "Alternative clone-count caller",
    `T1-04` = "Unreached median survival ordering",
    `T1-05` = "Within-cancer survival multiplicity",
    `T1-06` = "Tissue-adjusted cell-line interferon",
    `T1-07` = "Signed retrovirus slopes",
    `T1-08` = "Within-group immunosuppressive genes"
  )
  .rows(.b()$plan$checks, function(x, n) {
    leg <- x$legs[[1L]]
    role_plain <- if (identical(leg$role, "core")) "Primary reanalysis (core)" else if (identical(leg$standing, "correction")) "Directional correction (separate)" else "Sensitivity analysis (separate)"
    list(
      `Main-text plain name` = unname(plain_names[x$id]),
      `Check ID` = x$id,
      `Claim` = leg$claim,
      `Choice` = x$choice,
      `Standing` = .words(leg$standing),
      `Estimand relation` = .words(leg$estimand_relation),
      `Role` = role_plain,
      `Blinding` = .words(if (is.null(x$blinding)) "outcome_blind" else x$blinding)
    )
  }, "None")
}

tbl_supp_summary <- function() {
  df <- tbl_summary()
  df[["What was tested"]] <- vapply(df[["What was tested"]], .clean_text, character(1))
  df
}

# E08: verbatim source excerpt from checks.json$quote alongside source page and operational summary/logic
tbl_supp_claims <- function() {
  .rows(.b()$plan$claims, function(x, n) {
    pg <- as.integer(x$page)
    list(
      Claim = x$id,
      `Verbatim source excerpt` = paste0("“", .clean_text(x$quote), "”"),
      `Source page` = paste0("p. ", pg + 9019L, " (PDF p. ", pg, ")"),
      `Operational summary and combination logic` = paste0(.clean_text(x$text), " ", .clean_text(x$logic))
    )
  }, "No claims")
}

# E14: include exact locked decision predicates directly in Table S5
tbl_supp_checks <- function() {
  .rows(.b()$plan$checks, function(x, n) {
    leg <- x$legs[[1L]]
    rule <- leg$rule
    pred <- if (identical(rule$type, "directional")) {
      paste0(
        "Executable directional (", rule$direction, "): `holds` if 95% CI wholly on claimed side and |b| >= 0.5x matched anchor |b0| (descriptive benchmark); `weakened_smaller` if wholly on claimed side and |b| < 0.5x |b0|; `weakened_uncertain` if CI includes 0, reaches benchmark, and width <= 1.5x w0; `indeterminate` if wider; `does_not_hold` if opposite or excludes benchmark."
      )
    } else {
      .code_snake(.clean_text(rule$text))
    }
    list(
      Check = x$id,
      `Claim` = leg$claim,
      `Threat` = .clean_text(x$threat),
      `Change` = .clean_text(x$change),
      `Standing / Estimand` = paste0(.words(leg$standing), "; ", .words(leg$estimand_relation)),
      `Locked decision rule` = pred
    )
  }, "No eligible check was registered.")
}

# ---- Supplement Section B Tables ----
tbl_supp_concordance_summary <- function() {
  pairs <- c(
    paper_vs_anchor = "Reported vs. primary reconstruction",
    paper_vs_recode = "Reported vs. independent recode",
    anchor_vs_recode = "Primary vs. independent recode"
  )
  do.call(rbind, lapply(names(pairs), function(p) {
    s <- .b()$concordance$summary[[p]]
    ns <- .b()$concordance$numerical_summary[[p]]
    data.frame(
      Comparison = unname(pairs[p]),
      Computable = s$computable,
      `Exact (printed)` = repro_exact_printed(p),
      `Exact (tolerance)` = s$Exact,
      `Minor deviation` = s$`Minor deviation`,
      `Material discrepancy` = s$`Material discrepancy`,
      `Not reproducible` = s$`Not reproducible`,
      `Diagnostic flagged` = if (!is.null(ns)) ns$diagnostic_flagged else 0L,
      `Restricted / unavailable` = length(s$unavailable_source_records),
      check.names = FALSE,
      stringsAsFactors = FALSE
    )
  }))
}

# E09: distinguish primary reconstruction (3A), independent recode (3B), and registered Tier 1 checks
tbl_supp_sample_flow <- function() {
  tcga_flow <- .b()$tier1[["T1-01"]]$common$flow
  sum_f <- function(field) sum(vapply(tcga_flow, function(r) r[[field]], numeric(1)))
  tcga_raw <- sum_f("expression")
  tcga_mat <- sum_f("material")
  tcga_uniq <- sum_f("unique_material")
  tcga_unm <- sum_f("unmatched")
  tcga_inv <- sum_f("invalid_cpe")
  tcga_elig <- sum_f("eligible")
  tcga_ihc <- sum_f("ihc")
  tcga_excl_mat <- tcga_raw - tcga_mat

  os_n <- .b()$tier1[["T1-04"]]$n_rows
  cox_n <- .b()$tier1[["T1-05"]]$n_rows
  andor_3a <- anchor_val("p4_ith_andor_n_patients")
  exp_n <- .b()$tier1[["T1-02"]]$n_rows$expands
  paired_n <- .b()$tier1[["T1-03"]]$n_rows
  thor_n <- .b()$tier1[["T1-02"]]$n_rows$thorsson
  erv_n <- .b()$tier1[["T1-07"]]$n_rows

  erv_prov <- .b()$tier1[["T1-07"]]$flow$provenance
  erv_tcga_src <- Filter(function(x) identical(x$Provenance, "TCGA"), erv_prov)[[1L]]$N
  erv_gtex_src <- Filter(function(x) identical(x$Provenance, "GTEx"), erv_prov)[[1L]]$N

  ccle_gct <- .b()$tier1[["T1-06"]]$inputs$gct
  ccle_3a_elig <- anchor_flow("ccle", "tissue_eligible")
  ccle_3a_nonheme <- anchor_flow("ccle", "nonhematopoietic")
  ccle_known <- t106_known_sites()
  ccle_miss <- .b()$tier1[["T1-06"]]$inputs$crosswalk[[2L]]$N
  ccle_unm <- .b()$tier1[["T1-06"]]$inputs$crosswalk[[3L]]$N
  ccle_t1_elig <- .b()$tier1[["T1-08"]]$n_rows$ccle
  ccle_t1_nonheme <- .b()$tier1[["T1-06"]]$n_rows

  crc_3a <- anchor_val("p4_crc_full_n")
  crc_3b <- recode_val("p4_crc_full_n")
  lung_3a <- anchor_val("p4_lung_rnaseq_n")
  lung_3b <- recode_val("p4_lung_rnaseq_n")
  lung_dep <- anchor_flow("lung_expression", "deposited")
  gse30652_n <- anchor_flow("gse30652", "matched_scores")

  data.frame(
    `Cohort / assay join` = c(
      "TCGA 21 solid cancers (common expression cohort)",
      "TCGA pathology-purity (IHC) matched subset",
      "TCGA overall survival (complete OS)",
      "TCGA within-cancer Cox (complete OS and age)",
      "TCGA x Andor EXPANDS (Fig. 5 workbook)",
      "TCGA x Andor EXPANDS (Fig. 2 workbook)",
      "TCGA x Andor EXPANDS-PyClone paired overlap",
      "TCGA x Thorsson ITH score",
      "TCGA x Rooney ERV expression matrix",
      "CCLE 18Q1 IFN (column-derived tissue labels)",
      "CCLE 18Q1 non-haematopoietic IFN (column labels)",
      "CCLE 18Q1 eligible lines (annotation-file join)",
      "CCLE 18Q1 non-haematopoietic IFN (annotation join)",
      "Colorectal GSE39582 expression cohort",
      "Lung GSE81089 expression cohort",
      "Non-neoplastic GSE30652 cohort"
    ),
    `Analysis source` = c(
      "3A, 3B, Tier 1 common",
      "Registered check T1-01",
      "Registered check T1-04",
      "3A, 3B, T1-05",
      "Primary reconstruction (3A)",
      "Independent recode (3B), T1-02",
      "Registered check T1-03",
      "3A, 3B, T1-02",
      "3A, 3B, T1-07",
      "Primary reconstruction (3A)",
      "Primary reconstruction (3A)",
      "Registered checks T1-06, T1-08",
      "Registered check T1-06",
      "3A (primary) / 3B (all) / T2-02",
      "3A (suffix) / 3B (metadata) / T2-02",
      "3A, 3B"
    ),
    `Analytic n` = c(
      fmt_int(tcga_elig),
      fmt_int(tcga_ihc),
      fmt_int(os_n),
      fmt_int(cox_n),
      fmt_int(andor_3a),
      fmt_int(exp_n),
      fmt_int(paired_n),
      fmt_int(thor_n),
      fmt_int(erv_n),
      fmt_int(ccle_3a_elig),
      fmt_int(ccle_3a_nonheme),
      fmt_int(ccle_t1_elig),
      fmt_int(ccle_t1_nonheme),
      paste0(fmt_int(crc_3a), " / ", fmt_int(crc_3b)),
      paste0(fmt_int(lung_3a), " / ", fmt_int(lung_3b)),
      fmt_int(gse30652_n)
    ),
    `Upstream counts, exclusions, and printed context` = c(
      paste0(fmt_int(tcga_raw), " raw profiles; ", fmt_int(tcga_excl_mat), " non-primary/non-SKCM-metastatic excluded; ", fmt_int(tcga_mat - tcga_uniq), " multiplet-participant profiles removed; ", fmt_int(tcga_unm), " unmatched and ", fmt_int(tcga_inv), " invalid CPE excluded (printed ", orig_val("p2_tcga_n_samples"), ")"),
      paste0(fmt_int(tcga_elig - tcga_ihc), " of ", fmt_int(tcga_elig), " lack Aran IHC purity"),
      paste0(fmt_int(tcga_elig - os_n), " lack complete Liu OS"),
      paste0(fmt_int(os_n - cox_n), " lack finite positive age"),
      paste0("11 sites; 2 fewer than Fig. 2 workbook (printed ", orig_val("p4_ith_andor_n_patients"), ")"),
      paste0("11 sites; identical counts on 943 overlap (printed ", orig_val("p4_ith_andor_n_patients"), ")"),
      paste0("11 sites; ", fmt_int(exp_n - paired_n), " EXPANDS-only participants lack PyClone counts"),
      paste0("21 sites; ", fmt_int(tcga_elig - thor_n), " lack valid Thorsson ITH (printed ", orig_val("p4_ith_thorsson_n_samples"), ")"),
      paste0("18 sites (0 in ACC, KICH, UCS); from ", fmt_int(erv_tcga_src), " TCGA + ", fmt_int(erv_gtex_src), " GTEx source rows (printed ", orig_val("p5_erv_n_samples"), ")"),
      paste0("From ", fmt_int(ccle_gct), " GCT lines; 20 tissues >10 lines via column suffixes (printed ", orig_val("p5_ccle_n_lines"), " total lines)"),
      paste0("Excludes 178 blood/lymphoid lines from ", fmt_int(ccle_3a_elig), " eligible lines"),
      paste0("From ", fmt_int(ccle_gct), " GCT lines: ", fmt_int(ccle_known), " known primary sites (", fmt_int(ccle_miss), " missing site, ", fmt_int(ccle_unm), " unmatched), ", fmt_int(ccle_known - ccle_t1_elig), " in 4 tissues <=10 lines excluded"),
      paste0("Excludes ", fmt_int(ccle_t1_elig - ccle_t1_nonheme), " blood/lymphoid lines across 19 solid-lineage tissues"),
      paste0(fmt_int(crc_3b), " deposited (19 non-tumour mucosa excluded in 3A; printed ", orig_val("p4_crc_full_n"), ")"),
      paste0(fmt_int(lung_dep), " deposited (17 non-tumour; 2 suffixed tumour IDs added in 3B; printed ", orig_val("p4_lung_rnaseq_n"), ")"),
      "All deposited normal pluripotent and somatic profiles matched"
    ),
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
}

# E09: site and specimen-class flow table across all TCGA assays
tbl_supp_site_flow <- function() {
  t1 <- .b()$tier1[["T1-01"]]$common$flow
  t4 <- .b()$tier1[["T1-04"]]$flow$expression
  t5 <- .b()$tier1[["T1-05"]]$flow$age
  t2e <- .b()$tier1[["T1-02"]]$expands$expression
  t3p <- .b()$tier1[["T1-03"]]$pairing
  t2t <- .b()$tier1[["T1-02"]]$thorsson$expression
  t7 <- .b()$tier1[["T1-07"]]$flow$expression

  # Eligible site x type rows (21 code 01 + SKCM code 06 = 22 rows)
  keys <- Filter(function(r) r$eligible > 0, t1)
  keys <- keys[order(vapply(keys, function(r) paste0(r$site, "-", r$type), character(1)))]

  lookup <- function(lst, site, type, field, default = 0L) {
    hit <- Filter(function(x) identical(x$site, site) && identical(x$type, type), lst)
    if (!length(hit)) return(default)
    hit[[1L]][[field]]
  }

  rows <- do.call(rbind, lapply(keys, function(r) {
    sc <- r$site
    tp <- r$type
    data.frame(
      `Site (code)` = paste0(sc, " (", tp, ")"),
      `Raw` = r$expression,
      `Unique` = r$unique_material,
      `Eligible` = r$eligible,
      `IHC` = r$ihc,
      `OS` = lookup(t4, sc, tp, "retained"),
      `Cox` = lookup(t5, sc, tp, "complete"),
      `EXPANDS` = lookup(t2e, sc, tp, "retained"),
      `Paired ITH` = lookup(t3p, sc, tp, "paired"),
      `Thorsson` = lookup(t2t, sc, tp, "retained"),
      `ERV` = lookup(t7, sc, tp, "matched"),
      check.names = FALSE,
      stringsAsFactors = FALSE
    )
  }))

  # Append summary row for excluded specimen classes (codes 02, 05, 06 non-SKCM, 07, 11)
  excl <- Filter(function(r) r$eligible == 0, t1)
  excl_raw <- sum(vapply(excl, function(r) r$expression, numeric(1)))
  tot <- data.frame(
    `Site (code)` = c("Excluded classes (02/05/06-non-SKCM/07/11)", "Total eligible"),
    `Raw` = c(excl_raw, sum(rows$Raw)),
    `Unique` = c(0L, sum(rows$Unique)),
    `Eligible` = c(0L, sum(rows$Eligible)),
    `IHC` = c(0L, sum(rows$IHC)),
    `OS` = c(0L, sum(rows$OS)),
    `Cox` = c(0L, sum(rows$Cox)),
    `EXPANDS` = c(0L, sum(rows$EXPANDS)),
    `Paired ITH` = c(0L, sum(rows$`Paired ITH`)),
    `Thorsson` = c(0L, sum(rows$Thorsson)),
    `ERV` = c(0L, sum(rows$ERV)),
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
  rbind(rows, tot)
}

tbl_supp_concordance <- function() {
  df <- tbl_concordance()
  ids <- names(.b()$concordance$values)
  descs <- vapply(.b()$concordance$values, function(x) if (!is.null(x$original$describes)) x$original$describes else "", character(1))
  df$Value <- paste0("`", ids, "`: ", descs)
  df
}

# ---- Supplement Section C Tables ----
# E19: fix P = < .001 using fmt_p_eq()
tbl_supp_tier1 <- function() {
  legs <- .b()$verdicts$checks
  fmt_cell_summary <- function(check_id, cell_name, side_name) {
    cobj <- .b()$tier1[[check_id]]$cells[[cell_name]]
    s <- cobj[[side_name]]
    if (check_id == "T1-01") {
      return(paste0(s$discoveries, "/21 BH neg (", s$negative, "/21 neg signs; n = ", fmt_int(s$n), ")"))
    }
    if (check_id == "T1-02") {
      return(paste0(fmt_signed(s$estimate, 4L), " ", fmt_ci(s$ci, 4L), ", ", fmt_p_eq(s$p)))
    }
    if (check_id == "T1-03" && cell_name == "andor_site_medians") {
      return(paste0("ρ = ", fmt_signed(s$estimate, 3L), ", ", fmt_p_eq(s$p), " (n = ", s$n, " sites)"))
    }
    if (check_id == "T1-03" && cell_name == "andor_adjusted_slope") {
      return(paste0(fmt_signed(s$estimate, 3L), " ", fmt_ci(s$ci, 3L), ", ", fmt_p_eq(s$p)))
    }
    if (check_id == "T1-04") {
      if (side_name == "anchor") {
        return(paste0("ρ = ", fmt_num(s$estimate, 3L), ", ", fmt_p_eq(s$p)))
      }
      return(paste0("ρ in [", fmt_num(s$lower$estimate, 3L), ", ", fmt_num(s$upper$estimate, 3L), "], upper ", fmt_p_eq(s$upper$p)))
    }
    if (check_id == "T1-05") {
      if (cell_name == "adverse_majority") {
        return(paste0(s$adverse, "/21 adverse"))
      }
      return(paste0(s$protective, "/21 protective"))
    }
    if (check_id == "T1-06") {
      return(paste0(fmt_signed(s$estimate, 3L), " ", fmt_ci(s$ci, 3L), ", ", fmt_p_eq(s$p)))
    }
    if (check_id == "T1-07") {
      if (side_name == "anchor") {
        return(paste0("pseudo-F = ", fmt_num(s$pseudo_F, 2L), ", P = ", fmt_num(s$p, 4L), " (", s$exceedances, "/", s$permutations, ", 95% CI ", fmt_ci(s$exceedance_ci, 4L), ")"))
      }
      return(paste0(s$negative, "/", s$m, " neg slopes; simultaneous [L, U] = [", s$L, ", ", s$U, "]"))
    }
    if (check_id == "T1-08") {
      if (side_name == "anchor") {
        return(paste0("pooled ρ = ", fmt_signed(s$estimate, 3L), ", ", fmt_q_eq(s$q)))
      }
      cnt <- s$counts[[1L]]
      return(paste0(cnt$positive, " pos / ", cnt$negative, " neg (", cnt$positive_bh, " pos BH, ", cnt$negative_bh, " neg BH)"))
    }
    .estimate(s)
  }

  do.call(rbind, lapply(names(legs), function(k) {
    leg <- legs[[k]]
    do.call(rbind, lapply(names(leg$cells), function(cell) {
      data.frame(
        Check = k,
        Comparison = .words(cell),
        `Primary recode reference` = fmt_cell_summary(leg$check, cell, "anchor"),
        `Alternative` = fmt_cell_summary(leg$check, cell, "alternative"),
        `Route` = leg$cells[[cell]]$route,
        `Label` = paste0("`", leg$cells[[cell]]$label, "`"),
        `Basis` = leg$basis,
        check.names = FALSE,
        stringsAsFactors = FALSE
      )
    }))
  }))
}

# E15: include T1-01 full-to-matched shifts and paired IHC/CPE differences alongside T1-05 Cox fits
tbl_supp_site_results <- function() {
  t1 <- .b()$tier1[["T1-01"]]
  t5 <- .b()$tier1[["T1-05"]]
  sites <- vapply(t5$family, function(x) x$site, character(1))
  do.call(rbind, lapply(sites, function(sc) {
    ful <- Filter(function(x) identical(x$site, sc), t1$full$sites)[[1L]]
    anc <- Filter(function(x) identical(x$site, sc), t1$cells$ihc_partial$anchor$sites)[[1L]]
    alt <- Filter(function(x) identical(x$site, sc), t1$cells$ihc_partial$alternative$sites)[[1L]]
    cpe <- Filter(function(x) identical(x$site, sc), t1$cpe_comparator$sites)[[1L]]
    dlt <- Filter(function(x) identical(x$site, sc), t1$cells$ihc_partial$delta)[[1L]]
    cx <- t5$sites[[sc]]
    cf <- Filter(function(x) identical(x$site, sc), t5$family)[[1L]]
    ph_s <- Filter(function(x) identical(x$term, "S"), cx$ph)[[1L]]$p
    ph_g <- Filter(function(x) identical(x$term, "GLOBAL"), cx$ph)[[1L]]$p
    data.frame(
      Cancer = sc,
      `Full / IHC n` = paste0(ful$n, " / ", anc$n),
      `Matched r (q)` = paste0(fmt_num(anc$r, 3L), " (", fmt_p_plain(anc$q), ")"),
      `IHC partial r (q)` = paste0(fmt_num(alt$r, 3L), " (", fmt_p_plain(alt$q), ")"),
      `CPE partial r (q)` = paste0(fmt_num(cpe$r, 3L), " (", fmt_p_plain(cpe$q), ")"),
      `Δr (full→IHC / IHC / CPE)` = paste0(fmt_signed(dlt$full_to_matched, 3L), " / ", fmt_signed(dlt$ihc, 3L), " / ", fmt_signed(dlt$cpe, 3L)),
      `Cox n (events)` = paste0(cx$n, " (", cx$events, ")"),
      `Log HR [95% CI]` = paste0(fmt_num(cx$estimate, 2L), " ", fmt_ci(cx$ci, 2L)),
      `Cox P (BH q)` = paste0(fmt_p_plain(cf$p), " (", fmt_p_plain(cf$q), ")"),
      `PH P (S / Global)` = paste0(fmt_p_plain(ph_s), " / ", fmt_p_plain(ph_g)),
      check.names = FALSE,
      stringsAsFactors = FALSE
    )
  }))
}

# E15: T1-02 / T1-03 site medians and membership across all 21 TCGA sites
tbl_supp_ith_sites <- function() {
  t2 <- .b()$tier1[["T1-02"]]$cells
  t3 <- .b()$tier1[["T1-03"]]
  th_med <- t2$thorsson_slope$context$medians
  ex_full <- t3$full$medians
  ex_pair <- t3$paired_expands$medians
  py_pair <- t3$paired_pyclone$medians

  sites <- vapply(th_med, function(x) x$site, character(1))
  find_s <- function(lst, sc) {
    hit <- Filter(function(x) identical(x$site, sc), lst)
    if (length(hit) == 1L) hit[[1L]] else NULL
  }

  do.call(rbind, lapply(sites, function(sc) {
    th <- find_s(th_med, sc)
    ef <- find_s(ex_full, sc)
    ep <- find_s(ex_pair, sc)
    pp <- find_s(py_pair, sc)
    data.frame(
      Cancer = sc,
      `Thorsson n` = th$n,
      `Thorsson med S / ITH` = paste0(fmt_signed(th$median_S, 3L), " / ", fmt_num(th$median_Y, 3L)),
      `Full EXPANDS n (med)` = if (is.null(ef)) "—" else paste0(ef$n, " (", fmt_num(ef$median_Y, 1L), ")"),
      `Paired n` = if (is.null(ep)) "—" else as.character(ep$n),
      `Paired med S` = if (is.null(ep)) "—" else fmt_signed(ep$median_S, 3L),
      `Paired EXPANDS / PyClone med` = if (is.null(ep)) "—" else paste0(fmt_num(ep$median_Y, 1L), " / ", fmt_num(pp$median_Y, 1L)),
      check.names = FALSE,
      stringsAsFactors = FALSE
    )
  }))
}

# E15: T1-04 Kaplan-Meier curves and exact min/max witness orderings
tbl_supp_os_witnesses <- function() {
  t4 <- .b()$tier1[["T1-04"]]
  curves <- t4$curves
  lo_ord <- t4$cells$median_order_bounds$alternative$lower$order
  hi_ord <- t4$cells$median_order_bounds$alternative$upper$order
  rank_of <- function(ord, sc) Filter(function(x) identical(x$site, sc), ord)[[1L]]$rank

  # Order by tied_high rank then site
  curves <- curves[order(vapply(curves, function(x) x$tied_high, numeric(1)), vapply(curves, function(x) x$site, character(1)))]
  do.call(rbind, lapply(curves, function(c) {
    med_str <- if (is.null(c$med)) paste0("Unreached (last ", fmt_int(c$last), " d)") else paste0(fmt_int(c$med), " d")
    data.frame(
      Cancer = c$site,
      `n (events)` = paste0(fmt_int(c$n), " (", fmt_int(c$events), ")"),
      `Median S (OS cohort)` = fmt_signed(c$S, 3L),
      `KM median OS` = med_str,
      `Tied-high rank` = fmt_num(c$tied_high, 1L),
      `Min-ρ witness rank` = rank_of(lo_ord, c$site),
      `Max-ρ witness rank` = rank_of(hi_ord, c$site),
      check.names = FALSE,
      stringsAsFactors = FALSE
    )
  }))
}

# E15: T1-07 all 33 variance-filtered ERV locus slopes and simultaneous HC3 Bonferroni intervals
tbl_supp_erv_loci <- function() {
  loci <- .b()$tier1[["T1-07"]]$cells$erv_negative_breadth$alternative$loci
  loci <- loci[order(vapply(loci, function(x) x$estimate, numeric(1)))]
  do.call(rbind, lapply(loci, function(x) {
    bound_status <- if (x$upper < 0) "Upper < 0" else if (x$lower > 0) "Lower > 0" else "Includes 0"
    data.frame(
      Locus = x$locus,
      `Slope (log2 RPM+1 / SD)` = fmt_signed(x$estimate, 3L),
      `HC3 SE` = fmt_num(x$se, 4L),
      `Simultaneous 95% CI` = fmt_ci(c(x$lower, x$upper), 3L),
      `Bound` = bound_status,
      check.names = FALSE,
      stringsAsFactors = FALSE
    )
  }))
}

tbl_supp_t108_profiles <- function() {
  cells <- .b()$tier1[["T1-08"]]$cells
  labels <- c(
    ccle_cd276 = "CCLE: CD276", ccle_pvr = "CCLE: PVR", ccle_tgfb1 = "CCLE: TGFB1",
    tcga_cd276 = "TCGA: CD276", tcga_pvr = "TCGA: PVR", tcga_tgfb1 = "TCGA: TGFB1"
  )
  do.call(rbind, lapply(names(labels), function(k) {
    cobj <- cells[[k]]
    cnt <- cobj$alternative$counts[[1L]]
    data.frame(
      `Dataset and gene` = unname(labels[k]),
      `n (groups)` = paste0(fmt_int(cobj$anchor$n), " (", length(cobj$alternative$groups), ")"),
      `Pooled ρ` = fmt_signed(cobj$anchor$estimate, 3L),
      `Positive groups` = cnt$positive,
      `Negative groups` = cnt$negative,
      `Positive BH` = cnt$positive_bh,
      `Negative BH` = cnt$negative_bh,
      `Untestable` = cobj$alternative$untestable,
      check.names = FALSE,
      stringsAsFactors = FALSE
    )
  }))
}

# E15: T1-08 all 123 group estimates (60 CCLE + 63 TCGA) with P, q, and delta (within-group minus pooled)
.tbl_supp_t108_groups <- function(prefix, pretty_site = FALSE) {
  cells <- .b()$tier1[["T1-08"]]$cells
  g_cd <- cells[[paste0(prefix, "_cd276")]]$alternative$groups
  g_pv <- cells[[paste0(prefix, "_pvr")]]$alternative$groups
  g_tg <- cells[[paste0(prefix, "_tgfb1")]]$alternative$groups

  fmt_grp <- function(x) {
    paste0(fmt_signed(x$estimate, 2L), " (", fmt_p_plain(x$p), "; ", fmt_p_plain(x$q), "; Δ", fmt_signed(x$delta, 2L), ")")
  }

  do.call(rbind, lapply(seq_along(g_cd), function(i) {
    lbl <- if (pretty_site) .pretty_tissue(g_cd[[i]]$site) else g_cd[[i]]$site
    data.frame(
      Group = lbl,
      `n` = g_cd[[i]]$n,
      `CD276: ρ (P; q; Δρ)` = fmt_grp(g_cd[[i]]),
      `PVR: ρ (P; q; Δρ)` = fmt_grp(g_pv[[i]]),
      `TGFB1: ρ (P; q; Δρ)` = fmt_grp(g_tg[[i]]),
      check.names = FALSE,
      stringsAsFactors = FALSE
    )
  }))
}

tbl_supp_t108_ccle <- function() .tbl_supp_t108_groups("ccle", pretty_site = TRUE)
tbl_supp_t108_tcga <- function() .tbl_supp_t108_groups("tcga", pretty_site = FALSE)

# ---- Supplement Section D Table (E16) ----
tbl_supp_tier2_details <- function() {
  t21 <- .b()$tier2[["T2-01"]]
  t22 <- .b()$tier2[["T2-02"]]
  t23 <- .b()$tier2[["T2-03"]]
  t24 <- .b()$tier2[["T2-04"]]
  data.frame(
    Ticket = c("T2-01", "T2-01", "T2-01", "T2-01", "T2-02", "T2-02", "T2-03", "T2-03", "T2-04", "T2-04"),
    `Diagnostic comparison (cohort and model)` = c(
      "TCGA across-cancer median OS ρ (n = 21 sites; v36 vs. v22 scores)",
      "TCGA across-cancer median immune ρ (n = 21 sites; v36 vs. v22 scores)",
      "TCGA pan-cancer stratified Cox log HR (n = 8,314; with vs. without age, v36 vs. v22)",
      "TCGA within-cancer Cox adverse discoveries (n = 8,314; v36 vs. v22 scores)",
      "Colorectal GSE39582 Spearman ρ (frozen scores: all 585 vs. 566 primary tumours)",
      "Lung GSE81089 Spearman ρ (frozen scores: 197 suffix vs. 199 metadata tumours)",
      "CCLE non-haematopoietic IFN tissue-adjusted slope (n = 840 column labels; source vs. mean-sorted rows)",
      "CCLE expressed ERV counts (n = 1,048 lines; median RPKM > 0 vs. > 1)",
      "Andor EXPANDS adjusted slope (fixed v36 scores; Fig. 5 n = 943 vs. Fig. 2 n = 945)",
      "Andor EXPANDS adjusted slope (Fig. 2 n = 945; v36 vs. v22 scores)"
    ),
    `First condition` = c(
      paste0("ρ = ", fmt_num(t21$median_survival$first$estimate, 3L), " ", fmt_ci(t21$median_survival$first$ci, 3L), ", ", fmt_p_eq(t21$median_survival$first$p)),
      paste0("ρ = ", fmt_signed(t21$immune$first$estimate, 3L), " ", fmt_ci(t21$immune$first$ci, 3L), ", ", fmt_p_eq(t21$immune$first$p)),
      paste0(fmt_num(t21$locked_scores$pooled$age$estimate, 4L), " ", fmt_ci(t21$locked_scores$pooled$age$ci, 4L), " (age); ", fmt_num(t21$locked_scores$pooled$score_complete$estimate, 4L), " (no age)"),
      paste0(t21$locked_scores$adverse, "/21 nominal; ", t21$locked_scores$adverse_bh, "/21 BH"),
      paste0("ρ = ", fmt_num(t22$colorectal_all_to_primary$first$estimate, 3L), " ", fmt_ci(t22$colorectal_all_to_primary$first$ci, 3L), ", ", fmt_p_eq(t22$colorectal_all_to_primary$first$p)),
      paste0("ρ = ", fmt_num(t22$lung_suffix_to_metadata$first$estimate, 3L), " ", fmt_ci(t22$lung_suffix_to_metadata$first$ci, 3L), ", ", fmt_p_eq(t22$lung_suffix_to_metadata$first$p)),
      paste0(fmt_signed(t23$source_order$models$nonheme$estimate, 3L), " ", fmt_ci(t23$source_order$models$nonheme$ci, 3L), ", ", fmt_p_eq(t23$source_order$models$nonheme$p)),
      paste0(t23$source_order$discovery_counts[[1L]]$expressed, " expressed; ", t23$source_order$discovery_counts[[1L]]$negative, " neg; ", t23$source_order$discovery_counts[[1L]]$retained, " tissue-adj"),
      paste0(fmt_signed(t24$figure_five$estimate, 3L), " ", fmt_ci(t24$figure_five$ci, 3L), ", ", fmt_p_eq(t24$figure_five$p)),
      paste0(fmt_signed(t24$figure_two$estimate, 3L), " ", fmt_ci(t24$figure_two$ci, 3L), ", ", fmt_p_eq(t24$figure_two$p))
    ),
    `Second condition` = c(
      paste0("ρ = ", fmt_num(t21$median_survival$second$estimate, 3L), " ", fmt_ci(t21$median_survival$second$ci, 3L), ", ", fmt_p_eq(t21$median_survival$second$p)),
      paste0("ρ = ", fmt_signed(t21$immune$second$estimate, 3L), " ", fmt_ci(t21$immune$second$ci, 3L), ", ", fmt_p_eq(t21$immune$second$p)),
      paste0(fmt_num(t21$recode_scores$pooled$age$estimate, 4L), " ", fmt_ci(t21$recode_scores$pooled$age$ci, 4L), " (age); ", fmt_num(t21$recode_scores$pooled$score_complete$estimate, 4L), " (no age)"),
      paste0(t21$recode_scores$adverse, "/21 nominal; ", t21$recode_scores$adverse_bh, "/21 BH"),
      paste0("ρ = ", fmt_num(t22$colorectal_all_to_primary$second$estimate, 3L), " ", fmt_ci(t22$colorectal_all_to_primary$second$ci, 3L), ", ", fmt_p_eq(t22$colorectal_all_to_primary$second$p)),
      paste0("ρ = ", fmt_num(t22$lung_suffix_to_metadata$second$estimate, 3L), " ", fmt_ci(t22$lung_suffix_to_metadata$second$ci, 3L), ", ", fmt_p_eq(t22$lung_suffix_to_metadata$second$p)),
      paste0(fmt_signed(t23$decreasing_mean$models$nonheme$estimate, 3L), " ", fmt_ci(t23$decreasing_mean$models$nonheme$ci, 3L), ", ", fmt_p_eq(t23$decreasing_mean$models$nonheme$p)),
      paste0(t23$source_order$discovery_counts[[2L]]$expressed, " expressed; ", t23$source_order$discovery_counts[[2L]]$negative, " neg; ", t23$source_order$discovery_counts[[2L]]$retained, " tissue-adj"),
      paste0(fmt_signed(t24$figure_two$estimate, 3L), " ", fmt_ci(t24$figure_two$ci, 3L), ", ", fmt_p_eq(t24$figure_two$p)),
      paste0(fmt_signed(t24$figure_two_recode_scores$estimate, 3L), " ", fmt_ci(t24$figure_two_recode_scores$ci, 3L), ", ", fmt_p_eq(t24$figure_two_recode_scores$p))
    ),
    `Paired shift [95% CI]` = c(
      paste0("Δρ = ", fmt_signed(t21$median_survival$delta$estimate, 3L), " ", fmt_ci(t21$median_survival$delta$ci, 3L), " (jackknife)"),
      paste0("Δρ = ", fmt_signed(t21$immune$delta$estimate, 3L), " ", fmt_ci(t21$immune$delta$ci, 3L), " (jackknife)"),
      paste0("Δ = ", fmt_signed(t21$score_changes$age$estimate, 4L), " ", fmt_ci(t21$score_changes$age$ci, 4L), " (sandwich, age)"),
      "Identical counts (0 shift)",
      paste0("Δρ = ", fmt_signed(t22$colorectal_all_to_primary$delta$estimate, 3L), " ", fmt_ci(t22$colorectal_all_to_primary$delta$ci, 3L), " (jackknife)"),
      paste0("Δρ = ", fmt_signed(t22$lung_suffix_to_metadata$delta$estimate, 3L), " ", fmt_ci(t22$lung_suffix_to_metadata$delta$ci, 3L), " (jackknife)"),
      paste0("Δ = ", fmt_signed(t23$changes$nonheme$estimate, 3L), " ", fmt_ci(t23$changes$nonheme$ci, 3L), " (sandwich)"),
      "Cutoff shifts discovery count only",
      paste0("Δ = ", fmt_signed(t24$source_change$estimate, 3L), " ", fmt_ci(t24$source_change$ci, 3L), " (sandwich)"),
      paste0("Δ = ", fmt_signed(t24$score_change$estimate, 3L), " ", fmt_ci(t24$score_change$ci, 3L), " (sandwich)")
    ),
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
}

# ---- Supplement Section F Tables (E17) ----
tbl_supp_runtime <- function() {
  st <- .b()$state
  data.frame(
    Component = c("Operating system", "CPU cores / RAM", "R version", "Quarto / Typst", "Python / uv", "Anchor mode"),
    Value = c(
      paste0("`", st$host$system, "`"),
      paste0(st$host$cores, " cores / ", st$host$ram_gib, " GiB"),
      st$host$tools$R,
      paste0("Quarto ", st$host$tools$quarto, " / ", st$host$tools$typst),
      paste0("Python ", st$host$tools$python, " / ", st$host$tools$uv),
      "Methods-based dual reconstruction (no original scripts released)"
    ),
    stringsAsFactors = FALSE
  )
}

tbl_supp_models <- function() {
  df <- tbl_models()
  stages <- .b()$state$stages
  raw_roles <- df$Role
  stage_status <- vapply(raw_roles, function(r) {
    if (identical(r, "coordinator")) return("Active (S1–S6)")
    if (grepl("^reviscope-", r)) return("Completed (partial review)")
    if (grepl("^1", r)) return(if (identical(stages$S1$status, "completed")) "Completed" else stages$S1$status)
    if (grepl("^2", r)) return(if (identical(stages$S2$status, "completed")) "Completed" else stages$S2$status)
    if (grepl("^3", r)) return(if (identical(stages$S3$status, "completed")) "Completed" else stages$S3$status)
    if (grepl("^4", r)) return(if (identical(stages$S4$status, "completed")) "Completed" else stages$S4$status)
    if (grepl("^5", r)) return(if (identical(stages$S5$status, "completed")) "Completed" else stages$S5$status)
    if (identical(r, "6A")) return("Completed")
    if (identical(r, "6B")) return("Completed (current revision)")
    if (r %in% c("6C", "6D", "6E")) return("Planned (subsequent S6 stage)")
    if (identical(r, "7")) return("Planned (subsequent S7 replay)")
    "Planned"
  }, character(1))
  df$Role <- paste0("`", raw_roles, "`")
  df$`Stage status` <- stage_status
  df
}

tbl_supp_packages <- function() {
  df <- tbl_packages()
  df$Package <- paste0("`", df$Package, "`")
  df
}
