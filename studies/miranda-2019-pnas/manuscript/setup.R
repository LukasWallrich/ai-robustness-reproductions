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

fmt_q_inline <- function(q) {
  q <- as.numeric(q)
  if (q < .001) "*q* < .001" else paste0("*q* = ", sub("^0", "", fmt_num(q, 3L)))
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

# ---- Main-Text Table 1: Plain-English Overview (zero IDs, zero scoring-engine labels) ----
tbl_plan_overview <- function() {
  # Order grouped by scientific question matching Results subsections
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
      "Add primary-tissue fixed effects to the non-haematopoietic cell-line interferon regression on identical lines.",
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

# ---- Main-Text Table 2: Informative Paired Comparisons (3 rows per blueprint) ----
tbl_key_comparisons <- function() {
  # Row 1: EXPANDS vs PyClone patient-level adjusted slope (T1-03)
  c_slope <- .b()$tier1[["T1-03"]]$cells$andor_adjusted_slope
  n_andor <- fmt_int(c_slope$anchor$n)
  n_andor_sites <- length(.b()$tier1[["T1-03"]]$cells$andor_site_medians$anchor$n)
  n_andor_cancers <- .b()$tier1[["T1-03"]]$cells$andor_site_medians$anchor$n

  r1_ref <- paste0(
    fmt_signed(c_slope$anchor$estimate, 3L), " ", fmt_ci(c_slope$anchor$ci, 3L),
    ", *P* = ", fmt_p_plain(c_slope$anchor$p)
  )
  r1_alt <- paste0(
    fmt_signed(c_slope$alternative$estimate, 3L), " ", fmt_ci(c_slope$alternative$ci, 3L),
    ", *P* = ", fmt_p_plain(c_slope$alternative$p)
  )
  r1_diff <- fmt_signed(c_slope$delta, 3L)

  # Row 2: EXPANDS vs PyClone across-cancer median rank correlation (T1-03)
  c_med <- .b()$tier1[["T1-03"]]$cells$andor_site_medians
  r2_ref <- paste0(fmt_signed(c_med$anchor$estimate, 3L), ", *P* = ", fmt_p_plain(c_med$anchor$p))
  r2_alt <- paste0(fmt_signed(c_med$alternative$estimate, 3L), ", *P* = ", fmt_p_plain(c_med$alternative$p))
  r2_diff <- fmt_signed(c_med$delta, 3L)

  # Row 3: CCLE non-haematopoietic IFN slope before vs after tissue adjustment (T1-06)
  c_ifn <- .b()$tier1[["T1-06"]]$cells$ccle_nonheme_tissue
  n_ccle <- fmt_int(c_ifn$anchor$n)
  n_tissues <- length(c_ifn$tissues)
  r3_ref <- paste0(
    fmt_signed(c_ifn$anchor$estimate, 3L), " ", fmt_ci(c_ifn$anchor$ci, 3L),
    ", *P* ", fmt_p_plain(c_ifn$anchor$p)
  )
  r3_alt <- paste0(
    fmt_signed(c_ifn$alternative$estimate, 3L), " ", fmt_ci(c_ifn$alternative$ci, 3L),
    ", *P* = ", fmt_p_plain(c_ifn$alternative$p)
  )
  r3_diff <- fmt_signed(c_ifn$delta, 3L)

  data.frame(
    `Comparison (matched cohort and unit)` = c(
      paste0("Intratumoural heterogeneity patient slope: EXPANDS vs. PyClone (*n* = ", n_andor, " patients across ", n_andor_cancers, " cancers; clones per stemness SD)"),
      paste0("Intratumoural heterogeneity cancer-median correlation: EXPANDS vs. PyClone (", n_andor_cancers, " cancers from *n* = ", n_andor, " patients; Spearman ρ)"),
      paste0("Cell-line type I interferon slope: unadjusted vs. tissue-adjusted (*n* = ", n_ccle, " non-haematopoietic lines across ", n_tissues, " tissues; IFN SD per stemness SD)")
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

# ---- Supplement Tables (cleaned of snake_case leaks and doubled periods) ----
.clean_text <- function(s) {
  s <- gsub("\\.\\.+", ".", as.character(s))
  trimws(s)
}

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

tbl_supp_sample_flow <- function() {
  # Summarise sample counts directly from saved Tier 1 JSON flow objects
  tcga_flow <- .b()$tier1[["T1-01"]]$common$flow
  tcga_raw <- sum(vapply(tcga_flow, function(r) r$expression, numeric(1)))
  tcga_mat <- sum(vapply(tcga_flow, function(r) r$material, numeric(1)))
  tcga_uniq <- sum(vapply(tcga_flow, function(r) r$unique_material, numeric(1)))
  tcga_elig <- sum(vapply(tcga_flow, function(r) r$eligible, numeric(1)))
  tcga_ihc <- sum(vapply(tcga_flow, function(r) r$ihc, numeric(1)))

  os_n <- .b()$tier1[["T1-04"]]$n_rows
  cox_n <- .b()$tier1[["T1-05"]]$n_rows
  exp_n <- .b()$tier1[["T1-02"]]$n_rows$expands
  paired_n <- .b()$tier1[["T1-03"]]$n_rows
  thor_n <- .b()$tier1[["T1-02"]]$n_rows$thorsson
  erv_n <- .b()$tier1[["T1-07"]]$n_rows
  ccle_gct <- .b()$tier1[["T1-06"]]$inputs$gct
  ccle_elig <- .b()$tier1[["T1-08"]]$n_rows$ccle
  ccle_nonheme <- .b()$tier1[["T1-06"]]$n_rows

  data.frame(
    Cohort = c(
      "TCGA 21 solid cancers (common expression cohort)",
      "TCGA pathology-purity (IHC) matched subset",
      "TCGA overall survival (complete OS)",
      "TCGA within-cancer Cox (complete OS and age)",
      "TCGA × Andor EXPANDS clone counts",
      "TCGA × Andor EXPANDS–PyClone paired overlap",
      "TCGA × Thorsson ITH score",
      "TCGA × Rooney ERV expression matrix",
      "CCLE 18Q1 expression matrix (eligible >10 lines/tissue)",
      "CCLE non-haematopoietic lines (>10 lines/tissue)"
    ),
    `Primary reconstruction n` = vapply(
      c(tcga_elig, tcga_ihc, os_n, cox_n, exp_n, paired_n, thor_n, erv_n, ccle_elig, ccle_nonheme),
      fmt_int, character(1)
    ),
    `Printed / upstream context` = c(
      paste0(fmt_int(tcga_raw), " raw profiles; ", fmt_int(tcga_mat), " eligible material; ", fmt_int(tcga_uniq), " unique participants; printed ", orig_val("p2_tcga_n_samples")),
      paste0(fmt_int(tcga_elig - tcga_ihc), " of ", fmt_int(tcga_elig), " lack Aran IHC purity"),
      paste0(fmt_int(tcga_elig - os_n), " lack complete Liu OS"),
      paste0(fmt_int(os_n - cox_n), " lack finite positive age"),
      paste0("11 cancer types; printed ", orig_val("p4_ith_andor_n_patients"), " patients"),
      "11 cancer types; identical participants across both callers",
      paste0("21 cancer types; printed ", orig_val("p4_ith_thorsson_n_samples"), " samples"),
      paste0("33 of 66 variance-filtered loci; printed ", orig_val("p5_erv_n_samples"), " samples"),
      paste0(fmt_int(ccle_gct), " total GCT lines across 20 eligible tissues"),
      paste0(n_ccle_nonheme_tissues(), " non-haematopoietic tissues after excluding blood/lymphoid")
    ),
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
}

tbl_supp_concordance <- function() {
  df <- tbl_concordance()
  # Wrap raw snake_case target IDs in inline code so HTML table hygiene distinguishes IDs cleanly
  ids <- names(.b()$concordance$values)
  descs <- vapply(.b()$concordance$values, function(x) if (!is.null(x$original$describes)) x$original$describes else "", character(1))
  df$Value <- paste0("`", ids, "`: ", descs)
  df
}

tbl_supp_tier1 <- function() {
  legs <- .b()$verdicts$checks
  fmt_cell_summary <- function(check_id, cell_name, side_name) {
    cobj <- .b()$tier1[[check_id]]$cells[[cell_name]]
    s <- cobj[[side_name]]
    if (check_id == "T1-01") {
      return(paste0(s$discoveries, "/21 BH neg (", s$negative, "/21 neg signs; n = ", fmt_int(s$n), ")"))
    }
    if (check_id == "T1-02") {
      return(paste0(fmt_signed(s$estimate, 4L), " ", fmt_ci(s$ci, 4L), ", P = ", fmt_p_plain(s$p)))
    }
    if (check_id == "T1-03" && cell_name == "andor_site_medians") {
      return(paste0("ρ = ", fmt_signed(s$estimate, 3L), ", P = ", fmt_p_plain(s$p), " (n = ", s$n, " sites)"))
    }
    if (check_id == "T1-03" && cell_name == "andor_adjusted_slope") {
      return(paste0(fmt_signed(s$estimate, 3L), " ", fmt_ci(s$ci, 3L), ", P = ", fmt_p_plain(s$p)))
    }
    if (check_id == "T1-04") {
      if (side_name == "anchor") {
        return(paste0("ρ = ", fmt_num(s$estimate, 3L), ", P = ", fmt_p_plain(s$p)))
      }
      return(paste0("ρ in [", fmt_num(s$lower$estimate, 3L), ", ", fmt_num(s$upper$estimate, 3L), "], upper P = ", fmt_p_plain(s$upper$p)))
    }
    if (check_id == "T1-05") {
      if (cell_name == "adverse_majority") {
        return(paste0(s$adverse, "/21 adverse"))
      }
      return(paste0(s$protective, "/21 protective"))
    }
    if (check_id == "T1-06") {
      return(paste0(fmt_signed(s$estimate, 3L), " ", fmt_ci(s$ci, 3L), ", P ", if (s$p < .001) "< .001" else paste0("= ", fmt_p_plain(s$p))))
    }
    if (check_id == "T1-07") {
      if (side_name == "anchor") {
        return(paste0("pseudo-F = ", fmt_num(s$pseudo_F, 2L), ", P = ", fmt_num(s$p, 4L), " (", s$exceedances, "/", s$permutations, ")"))
      }
      return(paste0(s$negative, "/", s$m, " neg slopes; simultaneous [L, U] = [", s$L, ", ", s$U, "]"))
    }
    if (check_id == "T1-08") {
      if (side_name == "anchor") {
        return(paste0("pooled ρ = ", fmt_signed(s$estimate, 3L), ", q ", if (s$q < .001) "< .001" else paste0("= ", fmt_p_plain(s$q))))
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

tbl_supp_site_results <- function() {
  # Combine T1-01 immune correlations and T1-05 Cox models across all 21 sites
  t1 <- .b()$tier1[["T1-01"]]
  t5 <- .b()$tier1[["T1-05"]]
  sites <- vapply(t5$family, function(x) x$site, character(1))
  do.call(rbind, lapply(sites, function(sc) {
    anc <- Filter(function(x) identical(x$site, sc), t1$cells$ihc_partial$anchor$sites)[[1L]]
    alt <- Filter(function(x) identical(x$site, sc), t1$cells$ihc_partial$alternative$sites)[[1L]]
    cpe <- Filter(function(x) identical(x$site, sc), t1$cpe_comparator$sites)[[1L]]
    cx <- t5$sites[[sc]]
    cf <- Filter(function(x) identical(x$site, sc), t5$family)[[1L]]
    ph_s <- Filter(function(x) identical(x$term, "S"), cx$ph)[[1L]]$p
    ph_g <- Filter(function(x) identical(x$term, "GLOBAL"), cx$ph)[[1L]]$p
    data.frame(
      Cancer = sc,
      `Immune n` = anc$n,
      `Marginal r (q)` = paste0(fmt_num(anc$r, 3L), " (", fmt_p_plain(anc$q), ")"),
      `IHC partial r (q)` = paste0(fmt_num(alt$r, 3L), " (", fmt_p_plain(alt$q), ")"),
      `CPE partial r (q)` = paste0(fmt_num(cpe$r, 3L), " (", fmt_p_plain(cpe$q), ")"),
      `Cox n (events)` = paste0(cx$n, " (", cx$events, ")"),
      `Log HR [95% CI]` = paste0(fmt_num(cx$estimate, 2L), " ", fmt_ci(cx$ci, 2L)),
      `Cox P (BH q)` = paste0(fmt_p_plain(cf$p), " (", fmt_p_plain(cf$q), ")"),
      `PH P (S / Global)` = paste0(fmt_p_plain(ph_s), " / ", fmt_p_plain(ph_g)),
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

tbl_supp_tier2_details <- function() {
  t21 <- .b()$tier2[["T2-01"]]
  t22 <- .b()$tier2[["T2-02"]]
  t23 <- .b()$tier2[["T2-03"]]
  t24 <- .b()$tier2[["T2-04"]]
  data.frame(
    Ticket = c("T2-01", "T2-01", "T2-01", "T2-02", "T2-02", "T2-03", "T2-03", "T2-04"),
    Diagnostic = c(
      "TCGA across-cancer median OS correlation (v36 vs. v22 scores)",
      "TCGA pan-cancer stratified Cox log HR (with vs. without age, v36)",
      "TCGA within-cancer Cox adverse BH discoveries (v36 vs. v22 scores)",
      "Colorectal GSE39582 (all 585 profiles vs. 566 primary tumours)",
      "Lung GSE81089 (197 suffix-matched vs. 199 metadata-matched tumours)",
      "CCLE non-haematopoietic IFN slope (source order vs. mean-sorted rows)",
      "CCLE expressed ERV counts (median RPKM > 0 vs. > 1)",
      "Andor EXPANDS adjusted slope (Fig. 5 workbook n = 943 vs. Fig. 2 n = 945)"
    ),
    `First condition` = c(
      paste0("ρ = ", fmt_num(t21$median_survival$first$estimate, 3L), ", P = ", fmt_p_plain(t21$median_survival$first$p)),
      paste0(fmt_num(t21$locked_scores$pooled$age$estimate, 4L), " ", fmt_ci(t21$locked_scores$pooled$age$ci, 4L)),
      paste0(t21$locked_scores$adverse, "/21 nominal; ", t21$locked_scores$adverse_bh, "/21 BH"),
      paste0("ρ = ", fmt_num(t22$colorectal_all_to_primary$first$estimate, 3L), " ", fmt_ci(t22$colorectal_all_to_primary$first$ci, 3L), ", P = ", fmt_p_plain(t22$colorectal_all_to_primary$first$p)),
      paste0("ρ = ", fmt_num(t22$lung_suffix_to_metadata$first$estimate, 3L), ", P = ", fmt_p_plain(t22$lung_suffix_to_metadata$first$p)),
      paste0(fmt_num(t23$source_order$models$nonheme$estimate, 3L), ", P = ", fmt_p_plain(t23$source_order$models$nonheme$p)),
      paste0(t23$source_order$discovery_counts[[1L]]$expressed, " expressed; ", t23$source_order$discovery_counts[[1L]]$negative, " neg; ", t23$source_order$discovery_counts[[1L]]$retained, " tissue-adj"),
      paste0(fmt_num(t24$figure_five$estimate, 3L), " ", fmt_ci(t24$figure_five$ci, 3L), ", P = ", fmt_p_plain(t24$figure_five$p))
    ),
    `Second condition` = c(
      paste0("ρ = ", fmt_num(t21$median_survival$second$estimate, 3L), ", P = ", fmt_p_plain(t21$median_survival$second$p)),
      paste0(fmt_num(t21$locked_scores$pooled$score_complete$estimate, 4L), " ", fmt_ci(t21$locked_scores$pooled$score_complete$ci, 4L)),
      paste0(t21$recode_scores$adverse, "/21 nominal; ", t21$recode_scores$adverse_bh, "/21 BH"),
      paste0("ρ = ", fmt_num(t22$colorectal_all_to_primary$second$estimate, 3L), " ", fmt_ci(t22$colorectal_all_to_primary$second$ci, 3L), ", P = ", fmt_p_plain(t22$colorectal_all_to_primary$second$p)),
      paste0("ρ = ", fmt_num(t22$lung_suffix_to_metadata$second$estimate, 3L), ", P = ", fmt_p_plain(t22$lung_suffix_to_metadata$second$p)),
      paste0(fmt_num(t23$decreasing_mean$models$nonheme$estimate, 3L), ", P ", fmt_p_plain(t23$decreasing_mean$models$nonheme$p)),
      paste0(t23$source_order$discovery_counts[[2L]]$expressed, " expressed; ", t23$source_order$discovery_counts[[2L]]$negative, " neg; ", t23$source_order$discovery_counts[[2L]]$retained, " tissue-adj"),
      paste0(fmt_num(t24$figure_two$estimate, 3L), " ", fmt_ci(t24$figure_two$ci, 3L), ", P = ", fmt_p_plain(t24$figure_two$p))
    ),
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
}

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
  # Replace snake_case in Role/Effort if any
  df$Role <- paste0("`", df$Role, "`")
  df
}

tbl_supp_packages <- function() {
  df <- tbl_packages()
  df$Package <- paste0("`", df$Package, "`")
  df
}
