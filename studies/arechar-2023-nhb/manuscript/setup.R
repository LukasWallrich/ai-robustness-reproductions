# Shared setup and study-specific formatting helpers for manuscript.qmd and supplement.qmd.
# Strict: reads saved JSON/YAML artifacts only and never fits a model or regex-scrapes prose.
source("quarto_helpers.R")
load_repro_bundle("..")
knitr::opts_chunk$set(echo = FALSE)

# ---- Extra typed artifact lookups ----
.load_extra_json <- function(rel_path) {
  path <- file.path("..", rel_path)
  if (!file.exists(path)) stop("Missing input ", path, call. = FALSE)
  jsonlite::read_json(path, simplifyVector = FALSE)
}

.extra <- new.env(parent = emptyenv())
.extra$release <- .load_extra_json("protocol/registration_release.json")
.extra$reviscope <- .load_extra_json("provenance/reviscope.json")

t1_top <- function(check, ...) .dig(.b()$tier1, check, ..., what = "Tier 1 field")

reg_release <- function(field = c("url", "tag", "published_at", "plan_sha256")) {
  .dig(.extra$release, match.arg(field), what = "registration release field")
}

reviscope_counts <- function() {
  findings <- .extra$reviscope$audit$findings
  cls <- vapply(findings, function(x) as.character(x$classification), character(1))
  list(
    engine = .extra$reviscope$engine,
    tool_calls = .extra$reviscope$audit$tool_calls,
    total = length(cls),
    outcome_blind = sum(cls == "outcome_blind"),
    data_aware = sum(cls == "data_aware")
  )
}

# ---- Human-readable display maps ----
.country_map <- c(
  ar = "Argentina", au = "Australia", br = "Brazil", cn = "China",
  eg = "Egypt", es = "Spain", `in` = "India", it = "Italy",
  mx = "Mexico", ng = "Nigeria", pn = "Philippines", ru = "Russia",
  sa = "Saudi Arabia", uk = "United Kingdom", us = "United States", za = "South Africa"
)

country_name <- function(code) {
  out <- unname(.country_map[code])
  if (any(is.na(out))) stop("Unknown country code: ", paste(code[is.na(out)], collapse = ", "), call. = FALSE)
  out
}

.measure_map <- c(
  pref_thinking = "Preference for analytic thinking",
  crt = "Cognitive Reflection Test (CRT)",
  imp_accuracy = "Importance of accuracy",
  evidence_cues = "Evidence over party cues",
  democracy = "Importance of democracy",
  ind_resp = "Individual responsibility"
)

measure_name <- function(key) {
  out <- unname(.measure_map[key])
  if (any(is.na(out))) stop("Unknown measure key: ", paste(key[is.na(out)], collapse = ", "), call. = FALSE)
  out
}

# Format estimate and CI concisely for tables (3 decimals default for regression slopes/ratios/AUCs)
fmt_est_ci_short <- function(est, ci, digits = 3L, preserve_tiny = FALSE) {
  est_num <- .repro_number(est)
  est_digits <- if (isTRUE(preserve_tiny) && est_num != 0 && abs(est_num) < 0.5 * 10^(-digits)) 5L else digits
  paste0(fmt_num(est_num, est_digits), " ", fmt_ci(ci, digits))
}

# Format proportion and CI as percentages (for plain-English Abstract / summaries)
fmt_pct_ci <- function(estimate, ci, digits = 1L, level = 95) {
  ci <- unlist(ci)
  paste0(fmt_pct(estimate, digits), ", ", level, "% CI [",
         fmt_pct(ci[[1L]], digits), ", ", fmt_pct(ci[[2L]], digits), "]")
}

# Exact analytic participant and rating sums per T1-01 cell
t1_01_n_participants <- function(cell) {
  sum(vapply(t1_val("T1-01", cell, "countries"), function(r) as.numeric(r$participants), numeric(1)))
}
t1_01_n_ratings <- function(cell) {
  sum(vapply(t1_val("T1-01", cell, "countries"), function(r) as.numeric(r$ratings), numeric(1)))
}
t1_01_id_n_range <- function() {
  keys <- c("pref_thinking", "crt", "imp_accuracy", "evidence_cues", "democracy", "ind_resp")
  vals <- vapply(keys, t1_01_n_participants, numeric(1))
  c(min = min(vals), max = max(vals))
}
t1_01_id_ratings_range <- function() {
  keys <- c("pref_thinking", "crt", "imp_accuracy", "evidence_cues", "democracy", "ind_resp")
  vals <- vapply(keys, t1_01_n_ratings, numeric(1))
  c(min = min(vals), max = max(vals))
}
t1_05_att_n_range <- function() {
  keys <- c("pref_thinking", "crt", "imp_accuracy", "evidence_cues", "democracy", "ind_resp")
  vals <- vapply(keys, function(k) {
    sum(vapply(t1_val("T1-05", paste0(k, "_attentive_only"), "countries"),
               function(r) as.numeric(r$participants), numeric(1)))
  }, numeric(1))
  c(min = min(vals), max = max(vals))
}

# Incremental SE inflation from adding shared-headline covariance on top of delta-method SEs
t1_01_shared_over_delta_ratio <- function(treat = c("prompt", "tips")) {
  treat <- match.arg(treat)
  se_comb <- as.numeric(t1_val("T1-01", paste0(treat, "_delta_denominator"), "alternative", "se"))
  se_delta <- as.numeric(t1_val("T1-02", paste0(treat, "_delta"), "alternative", "se"))
  se_comb / se_delta
}

# Count T1-02 country intervals excluding zero (delta vs Fieller)
t1_02_excl_zero_count <- function(cell, method = c("delta", "fieller")) {
  method <- match.arg(method)
  cs <- t1_val("T1-02", cell, "countries")
  sum(vapply(cs, function(r) {
    if (method == "delta") {
      (as.numeric(r$R) - 1.959964 * as.numeric(r$delta_se)) > 0
    } else {
      as.numeric(r$fieller_lo) > 0
    }
  }, logical(1)))
}

t1_02_country_lo <- function(cell, cc, method = c("delta", "fieller")) {
  method <- match.arg(method)
  cs <- t1_val("T1-02", cell, "countries")
  hit <- Filter(function(r) identical(r$country, cc), cs)
  if (length(hit) != 1L) stop("Unknown T1-02 country: ", cc, call. = FALSE)
  r <- hit[[1L]]
  if (method == "delta") as.numeric(r$R) - 1.959964 * as.numeric(r$delta_se) else as.numeric(r$fieller_lo)
}

# Concordance anchor_vs_recode breakdown
anchor_vs_recode_counts <- function() {
  vals <- .b()$concordance$values
  labels <- vapply(vals, function(x) as.character(x$anchor_vs_recode$label), character(1))
  reasons <- vapply(vals, function(x) if (is.null(x$anchor_vs_recode$reason)) "" else as.character(x$anchor_vs_recode$reason), character(1))
  list(
    exact = sum(labels == "Exact"),
    material = sum(labels == "Material discrepancy"),
    method_incompat = sum(labels == "Not reproducible" & grepl("inconsistent estimation methods", reasons, fixed = TRUE)),
    unavailable = sum(labels == "Not reproducible" & !grepl("inconsistent estimation methods", reasons, fixed = TRUE))
  )
}

# Lookup flow arm row from T2-03
flow_arm <- function(arm_name, field) {
  rows <- t2_val("T2-03", "flow")
  hit <- Filter(function(r) identical(r$arm, arm_name), rows)
  if (length(hit) != 1L) stop("Unknown flow arm: ", arm_name, call. = FALSE)
  .dig(hit[[1L]], field, what = paste0("T2-03 flow ", arm_name))
}

# Lookup T2-02 threshold entry by required country count (13, 14, or 15)
crowd_thresh_row <- function(required_n, ...) {
  rows <- t2_val("T2-02", "thresholds")
  hit <- Filter(function(r) identical(as.integer(r$required), as.integer(required_n)), rows)
  if (length(hit) != 1L) stop("Unknown T2-02 threshold requirement: ", required_n, call. = FALSE)
  .dig(hit[[1L]], ..., what = paste0("T2-02 threshold ", required_n))
}

# Count T1-03 cell labels for a given leg
t1_03_label_count <- function(leg_id, target_label) {
  cells <- check_field(leg_id, "cells")
  sum(vapply(cells, function(x) identical(x$label, target_label), logical(1)))
}

# Count T1-04 k=15 bootstrap lower bounds exceeding 0.90
t1_04_k15_boot_above <- function(threshold = 0.90) {
  k15 <- t1_top("T1-04", "k15")
  sum(vapply(k15, function(x) as.numeric(x$exact$bootstrap_ci[[1L]]) > threshold, logical(1)))
}

# Min/max across T1-01 cells
t1_01_stat_range <- function(cell_keys, field) {
  vals <- vapply(cell_keys, function(k) as.numeric(t1_val("T1-01", k, field)), numeric(1))
  c(min = min(vals), max = max(vals))
}

t1_01_boot_ratio_range <- function(cell_keys) {
  vals <- vapply(cell_keys, function(k) as.numeric(t1_val("T1-01", k, "bootstrap", "ratio")), numeric(1))
  c(min = min(vals), max = max(vals))
}

# Min D_z across all 16 countries in T1-02
t1_02_min_dz <- function() {
  cs <- t1_val("T1-02", "prompt_delta", "countries")
  min(vapply(cs, function(c) as.numeric(c$D_z), numeric(1)))
}

# Min participants across T1-05 attentive-only cells
t1_05_min_n <- function() {
  cells <- .b()$tier1[["T1-05"]]$cells
  att_keys <- names(cells)[grepl("attentive_only$", names(cells))]
  min(vapply(att_keys, function(k) {
    min(vapply(cells[[k]]$countries, function(c) as.numeric(c$participants), numeric(1)))
  }, numeric(1)))
}

# Lookup T1-06 regression term
t1_06_reg <- function(term_name, field) {
  rows <- t1_top("T1-06", "regression")
  hit <- Filter(function(r) identical(r$term, term_name), rows)
  if (length(hit) != 1L) stop("Unknown T1-06 regression term: ", term_name, call. = FALSE)
  .dig(hit[[1L]], field, what = paste0("T1-06 regression ", term_name))
}

# Lookup T1-08 omitted country count
t1_08_omitted_n <- function(cc, field = "disbelief") {
  rows <- t1_top("T1-08", "omitted")
  hit <- Filter(function(r) identical(r$country, cc), rows)
  if (length(hit) != 1L) stop("Unknown T1-08 omitted country: ", cc, call. = FALSE)
  .dig(hit[[1L]], field, what = paste0("T1-08 omitted ", cc))
}

# Safe single-element extractors (avoiding double brackets inside QMD inline R)
ci_lo <- function(ci) as.numeric(unlist(ci)[1L])
ci_hi <- function(ci) as.numeric(unlist(ci)[2L])

t1_01_id_se_min_pct <- function() {
  keys <- c("pref_thinking", "crt", "imp_accuracy", "evidence_cues", "democracy", "ind_resp")
  fmt_pct(t1_01_stat_range(keys, "se_ratio")["min"] - 1, 0L)
}
t1_01_id_se_max_pct <- function() {
  keys <- c("pref_thinking", "crt", "imp_accuracy", "evidence_cues", "democracy", "ind_resp")
  fmt_pct(t1_01_stat_range(keys, "se_ratio")["max"] - 1, 0L)
}
t1_01_id_boot_min <- function() {
  keys <- c("pref_thinking", "crt", "imp_accuracy", "evidence_cues", "democracy", "ind_resp")
  fmt_num(t1_01_boot_ratio_range(keys)["min"], 2L)
}
t1_01_id_boot_max <- function() {
  keys <- c("pref_thinking", "crt", "imp_accuracy", "evidence_cues", "democracy", "ind_resp")
  fmt_num(t1_01_boot_ratio_range(keys)["max"], 2L)
}
t1_01_all_boot_min <- function() {
  keys <- names(.b()$tier1[["T1-01"]]$cells)
  fmt_num(t1_01_boot_ratio_range(keys)["min"], 3L)
}
t1_01_all_boot_max <- function() {
  keys <- names(.b()$tier1[["T1-01"]]$cells)
  fmt_num(t1_01_boot_ratio_range(keys)["max"], 3L)
}

# Diagnostic bound summaries for Supplement C (typed JSON fields only)
fmt_sci <- function(x) formatC(as.numeric(x), format = "e", digits = 2L)

t1_01_max_score_err <- function() {
  cells <- .b()$tier1[["T1-01"]]$cells
  vals <- unlist(lapply(cells, function(c) vapply(c$countries, function(r) as.numeric(r$score_error), numeric(1))))
  fmt_sci(max(vals))
}
t1_01_min_eigen <- function() {
  cells <- .b()$tier1[["T1-01"]]$cells
  vals <- unlist(lapply(cells, function(c) unlist(c$eigenvalues)))
  fmt_sci(min(vals))
}
t1_02_max_grad_diff <- function() {
  cells <- .b()$tier1[["T1-02"]]$cells
  vals <- unlist(lapply(cells, function(c) vapply(c$countries, function(r) abs(as.numeric(r$variance) - as.numeric(r$influence_variance)), numeric(1))))
  fmt_sci(max(vals))
}
t1_02_min_eigen <- function() {
  cells <- .b()$tier1[["T1-02"]]$cells
  vals <- unlist(lapply(cells, function(c) vapply(c$countries, function(r) as.numeric(r$min_eigen), numeric(1))))
  fmt_sci(min(vals))
}
t1_04_max_prob_err <- function() {
  c10 <- vapply(.b()$tier1[["T1-04"]]$cells, function(x) as.numeric(x$exact$probability_error), numeric(1))
  c15 <- vapply(.b()$tier1[["T1-04"]]$k15, function(x) as.numeric(x$exact$probability_error), numeric(1))
  fmt_sci(max(c(c10, c15)))
}
t1_04_max_score_err <- function() {
  fmt_sci(as.numeric(.b()$tier1[["T1-04"]]$max_score_errors[[1L]]))
}
t1_05_retention_range <- function() {
  keys <- c("pref_thinking", "crt", "imp_accuracy", "evidence_cues", "democracy", "ind_resp")
  ratios <- vapply(keys, function(k) {
    c <- t1_val("T1-05", paste0(k, "_attentive_only"))
    as.numeric(c$alternative$estimate) / as.numeric(c$anchor$estimate)
  }, numeric(1))
  c(min = min(ratios), max = max(ratios))
}
t1_05_retention_min_pct <- function() fmt_pct(t1_05_retention_range()["min"], 0L)
t1_05_retention_max_pct <- function() fmt_pct(t1_05_retention_range()["max"], 0L)
n_packages_pinned <- function() fmt_int(length(.b()$packages$packages))

# ---- Main-text tables ----

# Table 1: Compact registered checks table (Methods)
tbl_checks_main <- function() {
  plain <- list(
    `T1-01` = list(
      targets = "6 pooled associations & 2 interventions (C1-A, C2-A/B, C3-A/B)",
      threat = "16 countries rated the same 45 headlines but were pooled as independent.",
      change = "Add shared-headline cross-country covariance (alone and on top of delta SEs)."
    ),
    `T1-02` = list(
      targets = "Prompt & Tips interventions (C3-A, C3-B)",
      threat = "Ratio SEs treat the estimated Sharing baseline as fixed.",
      change = "Use first-order delta-method ratio variances from two-way clustered covariances."
    ),
    `T1-03` = list(
      targets = "Country qualifiers: 5 positive predictors & responsibility (C1-B, C2-C, C2-D)",
      threat = "Country qualifiers rest on point-estimate signs without per-country inference.",
      change = "Evaluate unpooled 95% intervals ('every'/'all') and 99.375% Bonferroni partial-conjunction intervals ('most')."
    ),
    `T1-04` = list(
      targets = "Crowd accuracy at 10 ratings (C4)",
      threat = "Intervals resample crowds on one fixed 45-headline bank, not headlines.",
      change = "Compute exact expected AUC by convolution with DeLong headline-sampling 95% CIs."
    ),
    `T1-05` = list(
      targets = "6 pooled associations (C1-A, C2-A/B)",
      threat = "Pre-task attention failures were retained without adjustment.",
      change = "Restrict to attentive raters or adjust for pre-task attentiveness (independent pooling)."
    ),
    `T1-06` = list(
      targets = "Prompt mechanism correlations (SC2)",
      threat = "Fig. 5b uses ratios sharing the Sharing baseline; Fig. 5c pools veracities.",
      change = "Use raw Prompt effects, split Sharing halves, and partial correlations within veracity."
    ),
    `T1-07` = list(
      targets = "Prompt, Tips & Prompt−Tips contrast (C3-A, C3-B)",
      threat = "Relative effects replaced pre-registered raw interactions and their contrast.",
      change = "Pool raw 0–1 interactions and paired Prompt−Tips contrasts on raw and relative scales (independent)."
    ),
    `T1-08` = list(
      targets = "Belief in God coding (SC3)",
      threat = "Four-category belief item was entered linearly as a z-score.",
      change = "Use category indicators interacted with veracity and compare belief vs. disbelief."
    )
  )
  .rows(.b()$plan$checks, function(x, n) {
    roles <- unique(vapply(x$legs, function(l) if (identical(l$role, "core")) "Core" else "Sensitivity", ""))
    p <- plain[[x$id]]
    list(
      Check = x$id,
      `Target claims` = p$targets,
      `Threat tested` = p$threat,
      `Analytical change` = p$change,
      Role = paste(roles, collapse = " / ")
    )
  }, "No checks registered.")
}

# Table 2: Pooled individual-difference and intervention estimates across specifications (Results)
tbl_pooled_main <- function() {
  id_keys <- c("pref_thinking", "crt", "imp_accuracy", "evidence_cues", "democracy", "ind_resp")
  id_rows <- lapply(id_keys, function(k) {
    anc <- t1_val("T1-01", k, "anchor")
    sh <- t1_val("T1-01", k, "alternative")
    gls <- t1_val("T1-01", k, "gls_reml")
    att <- t1_val("T1-05", paste0(k, "_attentive_only"), "alternative")
    adj <- t1_val("T1-05", paste0(k, "_attention_adjusted"), "alternative")
    data.frame(
      `Estimand` = paste0(measure_name(k), " (0–1 / SD)"),
      `Original rerun (indep.)` = fmt_est_ci_short(anc$estimate, anc$ci, 3L),
      `Primary correction (shared HL)` = fmt_est_ci_short(sh$estimate, sh$ci, 3L),
      `GLS REML (shared HL)` = fmt_est_ci_short(gls$estimate, gls$ci, 3L),
      `Sample restriction (indep.)` = fmt_est_ci_short(att$estimate, att$ci, 3L),
      `Alt. specification (indep.)` = fmt_est_ci_short(adj$estimate, adj$ci, 3L),
      check.names = FALSE, stringsAsFactors = FALSE
    )
  })
  int_specs <- list(
    list(name = "Accuracy prompt*", t2_cell = "prompt_delta", t1_cell = "prompt_delta_denominator",
         raw_cell = "prompt_raw", t23 = "prompt"),
    list(name = "Digital literacy tips*", t2_cell = "tips_delta", t1_cell = "tips_delta_denominator",
         raw_cell = "tips_raw", t23 = "tips")
  )
  int_rows <- lapply(int_specs, function(sp) {
    anc <- t1_val("T1-02", sp$t2_cell, "anchor")
    comb <- t1_val("T1-01", sp$t1_cell, "alternative")
    gls <- t1_val("T1-01", sp$t1_cell, "gls_reml")
    raw <- t1_val("T1-07", sp$raw_cell, "alternative")
    full_d <- t2_val("T2-03", "effects", sp$t23, "all", "delta")
    comp <- t2_val("T2-03", "effects", sp$t23, "complete", "delta")
    data.frame(
      `Estimand` = sp$name,
      `Original rerun (indep.)` = fmt_est_ci_short(anc$estimate, anc$ci, 3L),
      `Primary correction (shared HL)` = fmt_est_ci_short(comb$estimate, comb$ci, 3L),
      `GLS REML (shared HL)` = fmt_est_ci_short(gls$estimate, gls$ci, 3L),
      `Sample restriction (indep.)` = paste0(
        fmt_est_ci_short(comp$estimate, comp$ci, 3L), "† (full: ",
        fmt_est_ci_short(full_d$estimate, full_d$ci, 3L), ")"
      ),
      `Alt. specification (indep.)` = paste0(fmt_est_ci_short(raw$estimate, raw$ci, 3L), " (raw)‡"),
      check.names = FALSE, stringsAsFactors = FALSE
    )
  })
  do.call(rbind, c(id_rows, int_rows))
}

# Table 3: Compact main-text claim-by-claim summary table (Results)
tbl_claims_summary_main <- function() {
  summaries <- list(
    `C1-A` = list(
      short = "Pooled analytic style & accuracy motivations (+)",
      orig = paste0("4 slopes ", orig_val("p3_crt_b"), "–", orig_val("p4_imp_accuracy_b"), " (p < .001) [P/R]"),
      rev = paste0("All 4 hold under shared-headline SEs (×",
                   fmt_num(t1_01_stat_range(c("pref_thinking", "crt", "imp_accuracy", "evidence_cues"), "se_ratio")[["min"]], 2L),
                   "–", fmt_num(t1_01_stat_range(c("pref_thinking", "crt", "imp_accuracy", "evidence_cues"), "se_ratio")[["max"]], 2L),
                   ") & attention checks; post-task/ceiling limits")
    ),
    `C1-B` = list(
      short = "Analytic style & motivations in every country",
      orig = "64/64 positive signs [R]",
      rev = paste0("2/4 complete (16/16); ", t1_03_label_count("T1-03-C1-B", "holds"), "/64 CIs > 0; ",
                   t1_03_label_count("T1-03-C1-B", "indeterminate"), " wide CIs (>1.5× pooled) cross 0 (AR CRT/cues, ES CRT)")
    ),
    `C2-A` = list(
      short = "Pooled importance of democracy (+)",
      orig = paste0(fmt_est_ci_short(t1_val("T1-01", "democracy", "anchor", "estimate"),
                                     t1_val("T1-01", "democracy", "anchor", "ci"), 3L), " [P/R]"),
      rev = paste0("Shared-HL: ",
                   fmt_est_ci_short(t1_val("T1-01", "democracy", "alternative", "estimate"),
                                    t1_val("T1-01", "democracy", "alternative", "ci"), 3L),
                   "; single post-task item limit")
    ),
    `C2-B` = list(
      short = "Pooled individual responsibility (−)",
      orig = paste0(fmt_est_ci_short(t1_val("T1-01", "ind_resp", "anchor", "estimate"),
                                     t1_val("T1-01", "ind_resp", "anchor", "ci"), 3L), " [P/R]"),
      rev = paste0("Shared-HL: ",
                   fmt_est_ci_short(t1_val("T1-01", "ind_resp", "alternative", "estimate"),
                                    t1_val("T1-01", "ind_resp", "alternative", "ci"), 3L),
                   "; post-task & original U-shape limits")
    ),
    `C2-C` = list(
      short = "Importance of democracy in all countries",
      orig = paste0(t1_top("T1-03", "measures", "democracy", "sign_count"), "/16 positive signs [R]"),
      rev = paste0(t1_03_label_count("T1-03-C2-C", "holds"), "/16 CIs > 0; China crosses 0 narrowly (",
                   fmt_est_ci_short(t1_val("T1-03", "democracy_cn", "alternative", "estimate"),
                                    t1_val("T1-03", "democracy_cn", "alternative", "ci"), 3L), ", ≤1.5× pooled)")
    ),
    `C2-D` = list(
      short = "Individual responsibility in most countries",
      orig = paste0(t1_top("T1-03", "measures", "ind_resp", "sign_count"), "/16 negative signs [R]"),
      rev = paste0("Group partial-conjunction fails ≥9/16 (Bonf. p ",
                   fmt_p(t1_top("T1-03", "measures", "ind_resp", "bonferroni")),
                   "; ", t1_03_label_count("T1-03-C2-D", "holds"), "/16 99.375% CIs < 0; orig. 95% PI crosses 0)")
    ),
    `C3-A` = list(
      short = "Accuracy prompt raises sharing discernment",
      orig = paste0(fmt_est_ci_short(t1_val("T1-02", "prompt_delta", "anchor", "estimate"),
                                     t1_val("T1-02", "prompt_delta", "anchor", "ci"), 3L), " [P/R]"),
      rev = paste0("Combined: ",
                   fmt_est_ci_short(t1_val("T1-01", "prompt_delta_denominator", "alternative", "estimate"),
                                    t1_val("T1-01", "prompt_delta_denominator", "alternative", "ci"), 3L),
                   "; orig. 95% PI crosses 0; attrition limit")
    ),
    `C3-B` = list(
      short = "Digital literacy tips raise sharing discernment",
      orig = paste0(fmt_est_ci_short(t1_val("T1-02", "tips_delta", "anchor", "estimate"),
                                     t1_val("T1-02", "tips_delta", "anchor", "ci"), 3L), " [P/R]"),
      rev = paste0("Combined: ",
                   fmt_est_ci_short(t1_val("T1-01", "tips_delta_denominator", "alternative", "estimate"),
                                    t1_val("T1-01", "tips_delta_denominator", "alternative", "ci"), 3L),
                   "; orig. 95% PI ", fmt_ci(t1_top("T1-03", "measures", "tips", "prediction"), 3L), "; attrition limit")
    ),
    `C4` = list(
      short = "Small crowds separate headlines (AUC > 0.80, k = 10)",
      orig = "16/16 means > 0.80 at k = 10 [P/R]; 13/16 > 0.90 at k = 15 [R, descr.]",
      rev = paste0(t1_03_label_count("T1-04-C4", "holds"), "/16 DeLong CIs > 0.80 (IN, NG, SA cross 0.80); descr. k = 15: ",
                   t1_top("T1-04", "k15_counts", "lower_above"), "/16 DeLong (",
                   t1_04_k15_boot_above(0.90), "/16 boot.) > 0.90")
    )
  )
  do.call(rbind, lapply(claim_ids(), function(id) {
    s <- summaries[[id]]
    data.frame(
      Claim = id,
      `Focal claim` = s$short,
      `Original baseline` = s$orig,
      `Revised finding and open scope` = s$rev,
      `Rating` = claim_field(id, "label"),
      check.names = FALSE, stringsAsFactors = FALSE
    )
  }))
}

# ---- Supplement tables & figure ----

# Clean snake_case in plain text fields without losing code identifiers
.clean_label <- function(x) {
  x <- as.character(x)
  x <- gsub("weakened_uncertain", "`weakened_uncertain`", x, fixed = TRUE)
  x <- gsub("weakened_smaller", "`weakened_smaller`", x, fixed = TRUE)
  x <- gsub("does_not_hold", "`does_not_hold`", x, fixed = TRUE)
  x
}

tbl_lock_supp <- function() {
  data.frame(
    Field = c("Git tag", "Git commit", "Locked timestamp (UTC)", "GitHub release URL",
              "Plan SHA-256", "Checks JSON SHA-256"),
    Value = c(
      lock_info("tag"),
      lock_info("commit"),
      lock_info("locked_at"),
      reg_release("url"),
      lock_info("plan_sha256"),
      .dig(.b()$verdicts$lock, "checks_sha256", what = "checks_sha256")
    ),
    check.names = FALSE, stringsAsFactors = FALSE
  )
}

tbl_summary_supp <- function() {
  df <- tbl_summary()
  names(df)[names(df) == "Reproduced"] <- "Printed targets reproduced"
  qual_ids <- c("C1-B", "C2-C", "C2-D")
  int_ids <- c("C3-A", "C3-B")
  df$`Printed targets reproduced` <- ifelse(
    df$Claim %in% qual_ids, paste0(df$`Printed targets reproduced`, "†"),
    ifelse(df$Claim %in% int_ids, paste0(df$`Printed targets reproduced`, "‡"),
           df$`Printed targets reproduced`)
  )
  df
}

tbl_claims_supp <- function() {
  loc_map <- c(
    `C1-A` = "p. 1509 (PDF p. 8; statistics pp. 1504–1505, PDF pp. 3–4)",
    `C1-B` = "pp. 1502, 1504 (PDF pp. 1, 3; Fig. 3 dots p. 1505)",
    `C2-A` = "p. 1502 (PDF p. 1; statistics p. 1505, PDF p. 4)",
    `C2-B` = "p. 1502 (PDF p. 1; statistics p. 1505, PDF p. 4)",
    `C2-C` = "p. 1505 (PDF p. 4; explicit 'all countries'; Fig. 3 dots)",
    `C2-D` = "pp. 1502, 1505 (PDF pp. 1, 4; Fig. 3 dots)",
    `C3-A` = "pp. 1502, 1506 (PDF pp. 1, 5; Fig. 5a p. 1508)",
    `C3-B` = "pp. 1502, 1506 (PDF pp. 1, 5; Fig. 5d p. 1508)",
    `C4`   = "p. 1502 (PDF p. 1, broad claim); p. 1509 (PDF p. 8, Fig. 6 & thresholds 10/80%, 15/90% 'almost all')",
    `SC2`  = "p. 1506 (PDF p. 5; Figs. 5b–c p. 1508)",
    `SC3`  = "p. 1505 (PDF p. 4; repeated p. 1509, PDF p. 8)"
  )
  sec <- lapply(.b()$plan$secondary_claims, function(x)
    list(id = x$id, text = x$text, page = x$page, logic = "Secondary claim; diagnostic only, no formal claim rating"))
  .rows(c(.b()$plan$claims, sec), function(x, n)
    list(Claim = x$id, `Claim summary` = x$text, `Original journal (PDF) location` = unname(loc_map[x$id]),
         `Reproduction formal decision rule` = x$logic), "No claims")
}

tbl_translation_map <- function() {
  data.frame(
    `Original source` = c(
      "Stata do-file (ll. 1–105): data import, recoding, within-country z-scoring, reshape",
      "Stata do-file (ll. 121–180, 226–232): `statsby ... cluster2`",
      "Stata do-file (ll. 134, 227–232): `metan ... random` and `Heterogi`",
      "Stata do-file (ll. 223–233): Fig. 5a/d relative intervention effects",
      "Stata do-file (ll. 353–403): Supplementary Table S7 column 3",
      "`CovidCountryAUC.Rmd` (ll. 20–84) and `bootstrap_fns.R`"
    ),
    `R 4.6.1 implementation` = c(
      "`readr::read_csv`, base R recodes, `tidyr::pivot_longer` (`stata.R`)",
      "Base `lm` with Petersen two-way cluster covariance (`stata.R`)",
      "`metafor::rma.uni(method = 'DL', test = 'z')` plus explicit gamma CI (`stata.R`)",
      "Four-arm country OLS, ratio `B/D`, fixed-denominator SE `SE(B)/D`, `metan` pooling",
      "Matching Fig. 3 linear-with-controls models (active S7 lines run quadratic fits)",
      "Base R batched `sample.int` and rank AUC on `CR.csv` (`crowd.R`)"
    ),
    `Behaviour verified` = c(
      "Lowercase/abbreviated names, alphabetical country order, `pass_Attention1` z-score mask, IEEE binary32 float storage, `(rating - 1)/5` rescaling.",
      "Exact per-dimension Stata finite-sample factors `G/(G-1) * (N-1)/(N-k)` and HC1 intersection subtraction; `statsby` binary32 export; no eigenvalue repair.",
      "DerSimonian–Laird random-effects pooling, normal Wald tests, Cochran Q (15 df), and `Heterogi` gamma 95% CI for I².",
      "Reproduces fixed-denominator ratio construction on fractional scale matching printed values.",
      "Reproduces all 12 Table S7 column 3 targets exactly; quadratic calls translated separately.",
      "Replaces unreleased `CR.dta` with corresponding `CR.csv` fields (unreleased `CR.dta` contents/row order unverifiable); seed 3456 with R 3.6.1 RNG kinds; verified zero RNG-stream diff and < 1e-14 AUC diff against `AUC::auc` on available CSV inputs."
    ),
    check.names = FALSE, stringsAsFactors = FALSE
  )
}

.concordance_cause_keys <- function(causes) {
  if (!length(causes)) return("—")
  txt <- paste(causes, collapse = " ")
  keys <- character(0)
  if (grepl("absolute value of the signed anchor test", txt, fixed = TRUE)) keys <- c(keys, "e")
  if (grepl("literal screener and social-media flags", txt, fixed = TRUE)) keys <- c(keys, "f")
  if (grepl("almost all", txt, fixed = TRUE) || grepl("minimum-size search", txt, fixed = TRUE)) keys <- c(keys, "g")
  if (grepl("gamma to Q-profile", txt, fixed = TRUE)) keys <- c(keys, "d")
  if (grepl("Delta variances and REML", txt, fixed = TRUE) || grepl("delta variance and REML", txt, fixed = TRUE)) {
    keys <- c(keys, "b")
  } else if (grepl("Delta variances alone", txt, fixed = TRUE) || grepl("Changing only the country ratio variances to the delta method", txt, fixed = TRUE)) {
    keys <- c(keys, "c")
  } else if (grepl("Changing only DL to REML", txt, fixed = TRUE)) {
    keys <- c(keys, "a")
  } else if (grepl("Both stored values agree exactly despite the method flag", txt, fixed = TRUE)) {
    keys <- c(keys, "h")
  }
  if (!length(keys)) stop("Unmapped concordance cause: ", txt, call. = FALSE)
  paste0("[", keys, "]", collapse = ", ")
}

tbl_concordance_supp <- function() {
  values <- .b()$concordance$values
  .rows(values, function(x, n) {
    why <- function(pair) {
      if (isTRUE(x[[pair]]$unavailable)) {
        if (identical(x[[pair]]$cause_code, "restricted_data")) "Restricted data" else "Source unavailable"
      } else x[[pair]]$label
    }
    cause <- unique(unlist(lapply(c("paper_vs_anchor", "paper_vs_recode", "anchor_vs_recode"),
                                  function(p) x[[p]]$attribution$cause)))
    list(
      Target = paste0("`", n, "`"),
      Description = if (!is.null(x$original$describes)) x$original$describes else "—",
      Reported = orig_val(n),
      `Translated code` = .cell_value(x$reproduced$value),
      Recode = .cell_value(x$recode$value),
      `vs Translated` = why("paper_vs_anchor"),
      `vs Recode` = why("paper_vs_recode"),
      `Cause key` = .concordance_cause_keys(cause)
    )
  }, "No values")
}

.pretty_cell_name <- function(check_id, cell_name) {
  if (check_id == "T1-01") {
    m <- c(
      pref_thinking = "Preference for analytic thinking",
      crt = "CRT",
      imp_accuracy = "Importance of accuracy",
      evidence_cues = "Evidence over party cues",
      democracy = "Importance of democracy",
      ind_resp = "Individual responsibility",
      prompt_fixed_denominator = "Prompt (fixed denominator)",
      prompt_delta_denominator = "Prompt (delta denominator)",
      tips_fixed_denominator = "Tips (fixed denominator)",
      tips_delta_denominator = "Tips (delta denominator)"
    )
    if (cell_name %in% names(m)) return(unname(m[cell_name]))
  }
  if (check_id == "T1-02") {
    m <- c(prompt_delta = "Prompt (delta ratio SE)", tips_delta = "Tips (delta ratio SE)")
    if (cell_name %in% names(m)) return(unname(m[cell_name]))
  }
  if (check_id == "T1-03") {
    parts <- strsplit(cell_name, "_")[[1L]]
    cc <- parts[length(parts)]
    meas <- paste(parts[-length(parts)], collapse = "_")
    if (meas %in% names(.measure_map) && cc %in% names(.country_map)) {
      return(paste0(measure_name(meas), " — ", country_name(cc)))
    }
  }
  if (check_id == "T1-04") {
    cc <- sub("^k10_", "", cell_name)
    if (cc %in% names(.country_map)) return(paste0("10 ratings (AUC − 0.80) — ", country_name(cc)))
  }
  if (check_id == "T1-05") {
    variant <- if (grepl("_attentive_only$", cell_name)) "attentive only" else "attention adjusted"
    meas <- sub("_(attentive_only|attention_adjusted)$", "", cell_name)
    if (meas %in% names(.measure_map)) return(paste0(measure_name(meas), " (", variant, ")"))
  }
  if (check_id == "T1-06") {
    m <- c(
      fig5b_raw_effect = "Fig. 5b: raw Prompt effect",
      fig5b_split_control = "Fig. 5b: split Sharing control",
      fig5c_within_veracity = "Fig. 5c: partial correlation within veracity"
    )
    if (cell_name %in% names(m)) return(unname(m[cell_name]))
  }
  if (check_id == "T1-07") {
    m <- c(prompt_raw = "Prompt (raw 0–1 interaction)", tips_raw = "Tips (raw 0–1 interaction)")
    if (cell_name %in% names(m)) return(unname(m[cell_name]))
  }
  if (check_id == "T1-08") {
    return("Belief vs. disbelief endpoint contrast (13 countries)")
  }
  .words(cell_name)
}

tbl_tier1_supp <- function() {
  legs <- .b()$verdicts$checks
  do.call(rbind, lapply(names(legs), function(k) {
    leg <- legs[[k]]
    run <- .b()$tier1[[leg$check]]$cells
    do.call(rbind, lapply(names(leg$cells), function(cell) {
      anc <- run[[cell]]$anchor
      alt <- run[[cell]]$alternative
      data.frame(
        Leg = k,
        Comparison = .pretty_cell_name(leg$check, cell),
        `Baseline rerun` = fmt_est_ci_short(anc$estimate, anc$ci, 3L),
        `Registered alternative` = fmt_est_ci_short(alt$estimate, alt$ci, 3L, preserve_tiny = TRUE),
        Route = if (identical(leg$cells[[cell]]$evidence_status, "infeasible")) leg$cells[[cell]]$reason else leg$cells[[cell]]$route,
        Label = .clean_label(leg$cells[[cell]]$label),
        Basis = leg$basis,
        check.names = FALSE, stringsAsFactors = FALSE
      )
    }))
  }))
}

tbl_flow_supp <- function() {
  rows <- t1_top("T1-02", "flow")
  arm_order <- c("Sharing", "Accuracy", "Prompt", "Tips")
  df <- do.call(rbind, lapply(rows, function(r) {
    data.frame(
      Country = country_name(r$country),
      Arm = r$arm,
      `Screened in` = fmt_int(r$screened),
      `Zero ratings` = fmt_int(r$none),
      `Partial (1–19)` = fmt_int(r$partial),
      `Complete (20)` = fmt_int(r$complete),
      `Total ratings` = fmt_int(r$ratings),
      check.names = FALSE, stringsAsFactors = FALSE
    )
  }))
  df <- df[order(df$Country, match(df$Arm, arm_order)), ]
  totals <- do.call(rbind, lapply(arm_order, function(a) {
    r <- Filter(function(x) identical(x$arm, a), t2_val("T2-03", "flow"))[[1L]]
    data.frame(
      Country = "All 16 countries",
      Arm = a,
      `Screened in` = fmt_int(r$screened),
      `Zero ratings` = paste0(fmt_int(r$none), " (", fmt_pct(r$loss_before_first, 2L), ")"),
      `Partial (1–19)` = fmt_int(r$partial),
      `Complete (20)` = paste0(fmt_int(r$complete), " (", fmt_pct(1 - r$loss_before_completion, 2L), ")"),
      `Total ratings` = fmt_int(r$ratings),
      check.names = FALSE, stringsAsFactors = FALSE
    )
  }))
  rbind(totals, df)
}

tbl_crowds_supp <- function() {
  cells <- t1_top("T1-04", "cells")
  k15 <- t1_top("T1-04", "k15")
  codes <- sub("^k10_", "", names(cells))
  ord <- order(vapply(codes, function(cc) as.numeric(cells[[paste0("k10_", cc)]]$exact$estimate), numeric(1)),
               decreasing = TRUE)
  do.call(rbind, lapply(codes[ord], function(cc) {
    c10 <- cells[[paste0("k10_", cc)]]$exact
    c15 <- k15[[cc]]$exact
    data.frame(
      Country = country_name(cc),
      `k = 10 exact AUC` = fmt_num(c10$estimate, 3L),
      `k = 10 strict / tie` = paste0(fmt_num(c10$strict, 3L), " / ", fmt_num(c10$ties, 3L)),
      `k = 10 DeLong 95% CI` = fmt_ci(c10$ci, 3L),
      `k = 10 bootstrap 95% CI` = fmt_ci(c10$bootstrap_ci, 3L),
      `k = 15 exact AUC` = fmt_num(c15$estimate, 3L),
      `k = 15 strict / tie` = paste0(fmt_num(c15$strict, 3L), " / ", fmt_num(c15$ties, 3L)),
      `k = 15 DeLong 95% CI` = fmt_ci(c15$ci, 4L),
      `k = 15 bootstrap 95% CI` = fmt_ci(c15$bootstrap_ci, 4L),
      check.names = FALSE, stringsAsFactors = FALSE
    )
  }))
}

tbl_secondary_supp <- function() {
  t1 <- .b()$tier1[["T1-01"]]
  t2 <- .b()$tier1[["T1-02"]]
  t3 <- .b()$tier1[["T1-03"]]
  t6 <- .b()$tier1[["T1-06"]]
  t7 <- .b()$tier1[["T1-07"]]
  t8 <- .b()$tier1[["T1-08"]]
  id_n <- t1_01_id_n_range()
  id_r <- t1_01_id_ratings_range()
  att_n <- t1_05_att_n_range()
  rows <- list(
    c("T1-01 (C1/C2)", "Complete-case Accuracy-arm analytic denominators across 6 predictor models",
      paste0(fmt_int(id_n["min"]), "–", fmt_int(id_n["max"]), " participants (", fmt_int(id_r["min"]), "–", fmt_int(id_r["max"]), " ratings; full arm: ",
             orig_val("p4_fig3_n_participants"), " / ", orig_val("p4_fig3_n_ratings"), ")")),
    c("T1-01 (C3)", "Fixed-denominator GLS REML (shared headlines): Prompt / Tips",
      paste0(fmt_est_ci_short(t1$cells$prompt_fixed_denominator$gls_reml$estimate, t1$cells$prompt_fixed_denominator$gls_reml$ci, 3L),
             " / ", fmt_est_ci_short(t1$cells$tips_fixed_denominator$gls_reml$estimate, t1$cells$tips_fixed_denominator$gls_reml$ci, 3L))),
    c("T1-02 (C3-A)", "REML with Hartung–Knapp 95% CI (independent): Prompt original / delta",
      paste0(fmt_est_ci_short(t2$cells$prompt_delta$reml_knha$original$estimate, t2$cells$prompt_delta$reml_knha$original$ci, 3L),
             " / ", fmt_est_ci_short(t2$cells$prompt_delta$reml_knha$delta$estimate, t2$cells$prompt_delta$reml_knha$delta$ci, 3L))),
    c("T1-02 (C3-B)", "REML with Hartung–Knapp 95% CI (independent): Tips original / delta",
      paste0(fmt_est_ci_short(t2$cells$tips_delta$reml_knha$original$estimate, t2$cells$tips_delta$reml_knha$original$ci, 3L),
             " / ", fmt_est_ci_short(t2$cells$tips_delta$reml_knha$delta$estimate, t2$cells$tips_delta$reml_knha$delta$ci, 3L))),
    c("T1-03 (C1/C2)", "Supplementary 95% prediction intervals (original independent DL): 5 positive predictors",
      paste0("Thinking ", fmt_ci(t3$measures$pref_thinking$prediction, 3L),
             "; CRT ", fmt_ci(t3$measures$crt$prediction, 3L),
             "; Accuracy ", fmt_ci(t3$measures$imp_accuracy$prediction, 3L),
             "; Cues ", fmt_ci(t3$measures$evidence_cues$prediction, 3L),
             "; Democracy ", fmt_ci(t3$measures$democracy$prediction, 3L))),
    c("T1-03 (C2/C3)", "Supplementary 95% prediction intervals (original independent DL): Responsibility / Prompt / Tips",
      paste0("Resp. ", fmt_ci(t3$measures$ind_resp$prediction, 3L),
             "; Prompt ", fmt_ci(t3$measures$prompt$prediction, 3L),
             "; Tips ", fmt_ci(t3$measures$tips$prediction, 3L))),
    c("T1-05 (C1/C2)", "Attentive-only analytic participant totals across 6 predictor models (min per country)",
      paste0(fmt_int(att_n["min"]), "–", fmt_int(att_n["max"]), " participants (min country n = ", fmt_int(t1_05_min_n()), ")")),
    c("T1-06 (SC2)", "Fig. 5b: published ratio correlation (r, 16 countries)",
      fmt_est_ci_short(t6$cells$fig5b_raw_effect$anchor$estimate, t6$cells$fig5b_raw_effect$anchor$ci, 3L)),
    c("T1-06 (SC2)", "Fig. 5b: mechanical counterfactual correlation r(b5, κ/b1) under constant raw Prompt effect",
      fmt_est_ci_short(t6$mechanical$estimate, t6$mechanical$ci, 3L)),
    c("T1-06 (SC2)", "Fig. 5b: raw Prompt interaction (b6) vs. accuracy–sharing gap (b5)",
      fmt_est_ci_short(t6$cells$fig5b_raw_effect$alternative$estimate, t6$cells$fig5b_raw_effect$alternative$ci, 3L)),
    c("T1-06 (SC2)", "Fig. 5b: split-control Sharing halves (M = 200 splits)",
      fmt_est_ci_short(t6$cells$fig5b_split_control$alternative$estimate, t6$cells$fig5b_split_control$alternative$ci, 3L)),
    c("T1-06 (SC2)", "Fig. 5b: pre-registered OLS slope on gap (b6 ~ b1 + b5, 13 df)",
      paste0(fmt_est_ci_short(t1_06_reg("gap", "estimate"), c(t1_06_reg("gap", "lo"), t1_06_reg("gap", "hi")), 3L),
             ", p ", fmt_p(t1_06_reg("gap", "p")))),
    c("T1-06 (SC2)", "Fig. 5c: pooled headline correlation (45 headlines; published relative / raw difference)",
      paste0(fmt_est_ci_short(t6$cells$fig5c_within_veracity$anchor$estimate, t6$cells$fig5c_within_veracity$anchor$ci, 3L),
             " / ", fmt_est_ci_short(t6$raw_pooled$estimate, t6$raw_pooled$ci, 3L))),
    c("T1-06 (SC2)", "Fig. 5c: partial correlation within headline veracity (relative / raw)",
      paste0(fmt_est_ci_short(t6$cells$fig5c_within_veracity$alternative$estimate, t6$cells$fig5c_within_veracity$alternative$ci, 3L),
             " / ", fmt_est_ci_short(t6$raw_partial$estimate, t6$raw_partial$ci, 3L))),
    c("T1-06 (SC2)", "Fig. 5c: false headlines only (30 items; relative / raw)",
      paste0(fmt_est_ci_short(t6$within$false$relative$estimate, t6$within$false$relative$ci, 3L),
             " / ", fmt_est_ci_short(t6$within$false$raw$estimate, t6$within$false$raw$ci, 3L))),
    c("T1-06 (SC2)", "Fig. 5c: true headlines only (15 items; relative / raw)",
      paste0(fmt_est_ci_short(t6$within$true$relative$estimate, t6$within$true$relative$ci, 3L),
             " / ", fmt_est_ci_short(t6$within$true$raw$estimate, t6$within$true$raw$ci, 3L))),
    c("T1-07 (C3)", "Pre-registered raw-scale Prompt interaction (b6, 0–1 scale, independent DL)",
      paste0(fmt_est_ci_short(t7$cells$prompt_raw$alternative$estimate, t7$cells$prompt_raw$alternative$ci, 3L),
             ", z = ", fmt_num(t7$cells$prompt_raw$alternative$statistic, 2L), ", p ", fmt_p(t7$cells$prompt_raw$alternative$p))),
    c("T1-07 (C3)", "Pre-registered raw-scale Tips interaction (b7, 0–1 scale, independent DL)",
      paste0(fmt_est_ci_short(t7$cells$tips_raw$alternative$estimate, t7$cells$tips_raw$alternative$ci, 3L),
             ", z = ", fmt_num(t7$cells$tips_raw$alternative$statistic, 2L), ", p ", fmt_p(t7$cells$tips_raw$alternative$p))),
    c("T1-07 (C3)", "Prompt minus Tips paired contrast (raw b6 − b7 / relative R6 − R7; independent DL)",
      paste0(fmt_est_ci_short(t7$prompt_minus_tips$raw$pooled$estimate, t7$prompt_minus_tips$raw$pooled$ci, 3L),
             " (p ", fmt_p(t7$prompt_minus_tips$raw$pooled$p), ", Q = ", fmt_num(t7$prompt_minus_tips$raw$pooled$Q, 2L),
             ", I² = ", fmt_pct(t7$prompt_minus_tips$raw$pooled$I2, 1L), ") / ",
             fmt_est_ci_short(t7$prompt_minus_tips$relative$pooled$estimate, t7$prompt_minus_tips$relative$pooled$ci, 3L),
             " (p ", fmt_p(t7$prompt_minus_tips$relative$pooled$p), ", Q = ", fmt_num(t7$prompt_minus_tips$relative$pooled$Q, 2L),
             ", I² = ", fmt_pct(t7$prompt_minus_tips$relative$pooled$I2, 1L), ")")),
    c("T1-08 (SC3)", "Belief in God: linear per-SD slope (all 16 countries)",
      fmt_est_ci_short(t8$original_per_sd$estimate, t8$original_per_sd$ci, 3L)),
    c("T1-08 (SC3)", "Belief vs. disbelief endpoint contrast (13 passing countries; Fallback F1)",
      paste0("Categorical: ", fmt_est_ci_short(t8$cells$believe_endpoint_contrast$alternative$estimate,
                                               t8$cells$believe_endpoint_contrast$alternative$ci, 3L),
             "; Linear implied: ", fmt_est_ci_short(t8$cells$believe_endpoint_contrast$anchor$estimate,
                                                    t8$cells$believe_endpoint_contrast$anchor$ci, 3L))),
    c("T1-08 (SC3)", "Intermediate belief categories vs. disbelief (13 passing countries)",
      paste0("Unsure: ", fmt_est_ci_short(t8$cells$believe_endpoint_contrast$contrasts$unsure$pooled$estimate,
                                          t8$cells$believe_endpoint_contrast$contrasts$unsure$pooled$ci, 3L),
             "; No stance: ", fmt_est_ci_short(t8$cells$believe_endpoint_contrast$contrasts$no_stance$pooled$estimate,
                                               t8$cells$believe_endpoint_contrast$contrasts$no_stance$pooled$ci, 3L)))
  )
  df <- as.data.frame(do.call(rbind, rows), stringsAsFactors = FALSE)
  names(df) <- c("Check", "Quantity", "Estimate and 95% CI")
  df
}

tbl_tier2_supp <- function() {
  t1 <- .b()$tier2[["T2-01"]]
  t2 <- .b()$tier2[["T2-02"]]
  t3 <- .b()$tier2[["T2-03"]]
  p_od <- t1$interventions$prompt$original_se$DL
  p_or <- t1$interventions$prompt$original_se$REML
  p_dd <- t1$interventions$prompt$delta_se$DL
  p_dr <- t1$interventions$prompt$delta_se$REML
  t_od <- t1$interventions$tips$original_se$DL
  t_or <- t1$interventions$tips$original_se$REML
  t_dd <- t1$interventions$tips$delta_se$DL
  t_dr <- t1$interventions$tips$delta_se$REML
  r13 <- crowd_thresh_row(13, "first")
  r14 <- crowd_thresh_row(14, "first")
  r15 <- crowd_thresh_row(15, "first")
  g14 <- crowd_thresh_row(14, "published_grid")
  g15 <- crowd_thresh_row(15, "published_grid")
  data.frame(
    Ticket = c("T2-01", "T2-02", "T2-03"),
    Status = c(t1$status, t2$status, t3$status),
    Trigger = c(t1$trigger, t2$trigger, t3$trigger),
    `Key typed results (summary of full saved JSON tables)` = c(
      paste0("Original-vs-recode diagnostic (distinct from Tier 1): |z| of translated individual-responsibility z = ",
             fmt_num(t1$responsibility$signed, 3L), " matches printed ", fmt_num(t1$responsibility$printed, 3L),
             " at printed precision (recode z = ", fmt_num(recode_val("p4_ind_resp_z"), 3L), "). ",
             "Crossed Prompt (DL/REML): fixed SE ", fmt_est_ci_short(p_od$estimate, p_od$ci, 3L), " / ",
             fmt_est_ci_short(p_or$estimate, p_or$ci, 3L), " (I² gamma ", fmt_ci(p_od$gamma, 3L),
             " vs. Q-profile ", fmt_ci(p_od$q_profile, 3L), "); delta SE ",
             fmt_est_ci_short(p_dd$estimate, p_dd$ci, 3L), " / ", fmt_est_ci_short(p_dr$estimate, p_dr$ci, 3L),
             " (I² = ", fmt_num(p_dr$I2, 3L), ", gamma ", fmt_ci(p_dr$gamma, 3L),
             " vs. Q-profile ", fmt_ci(p_dr$q_profile, 3L), ", matching recode). ",
             "Crossed Tips (DL/REML): fixed SE ", fmt_est_ci_short(t_od$estimate, t_od$ci, 3L), " / ",
             fmt_est_ci_short(t_or$estimate, t_or$ci, 3L), "; delta SE ",
             fmt_est_ci_short(t_dd$estimate, t_dd$ci, 3L), " / ", fmt_est_ci_short(t_dr$estimate, t_dr$ci, 3L),
             " (I² = 0, gamma ", fmt_ci(t_dr$gamma, 3L), " vs. Q-profile ", fmt_ci(t_dr$q_profile, 3L), "). ",
             "All six individual-difference REML refits on translated country inputs match recode at printed precision."),
      paste0("Screening bridge: literal codebook flags shift ", fmt_int(t2$screening$literal_only),
             " zero-rating rows (0 reverse shifts) from screened-out (", fmt_int(t2$screening$anchor$screened_out),
             " vs. ", fmt_int(t2$screening$recode$screened_out), ") to no-ratings (", fmt_int(t2$screening$anchor$no_rating),
             " vs. ", fmt_int(t2$screening$recode$no_rating), ") with identical ", fmt_int(t2$screening$anchor$raters),
             " raters. First observed crossings > 0.90 on translated 1,000-draw grid (conditional MC 95% CIs): 13/16 at k = ",
             fmt_int(r13$k), " (", country_name(r13$country), " ", fmt_num(r13$estimate, 4L), " ", fmt_ci(r13$conditional_mc_ci, 4L),
             "); 14/16 at k = ", fmt_int(r14$k), " (", country_name(r14$country), " ", fmt_num(r14$estimate, 4L), " ",
             fmt_ci(r14$conditional_mc_ci, 4L), "; at k = 15: ", fmt_num(g14$estimate, 4L), " ", fmt_ci(g14$conditional_mc_ci, 4L),
             "); 15/16 at k = ", fmt_int(r15$k), " (", country_name(r15$country), " ", fmt_num(r15$estimate, 4L), " ",
             fmt_ci(r15$conditional_mc_ci, 4L), "; at k = 15: ", fmt_num(g15$estimate, 4L), " ", fmt_ci(g15$conditional_mc_ci, 4L), ")."),
      paste0("Pre-rating loss: Prompt ", fmt_pct(flow_arm("Prompt", "loss_before_first"), 2L), ", Tips ",
             fmt_pct(flow_arm("Tips", "loss_before_first"), 2L), ", Accuracy ",
             fmt_pct(flow_arm("Accuracy", "loss_before_first"), 2L), ", Sharing ",
             fmt_pct(flow_arm("Sharing", "loss_before_first"), 2L), ". Independent DL full-sample vs. complete 20-rating pairs — ",
             "Prompt fixed SE: ", fmt_est_ci_short(t3$effects$prompt$all$fixed$estimate, t3$effects$prompt$all$fixed$ci, 3L),
             " vs. ", fmt_est_ci_short(t3$effects$prompt$complete$fixed$estimate, t3$effects$prompt$complete$fixed$ci, 3L),
             "; Prompt delta SE: ", fmt_est_ci_short(t3$effects$prompt$all$delta$estimate, t3$effects$prompt$all$delta$ci, 3L),
             " vs. ", fmt_est_ci_short(t3$effects$prompt$complete$delta$estimate, t3$effects$prompt$complete$delta$ci, 3L),
             "; Tips fixed SE: ", fmt_est_ci_short(t3$effects$tips$all$fixed$estimate, t3$effects$tips$all$fixed$ci, 3L),
             " vs. ", fmt_est_ci_short(t3$effects$tips$complete$fixed$estimate, t3$effects$tips$complete$fixed$ci, 3L),
             "; Tips delta SE: ", fmt_est_ci_short(t3$effects$tips$all$delta$estimate, t3$effects$tips$all$delta$ci, 3L),
             " vs. ", fmt_est_ci_short(t3$effects$tips$complete$delta$estimate, t3$effects$tips$complete$delta$ci, 3L), ".")
    ),
    check.names = FALSE, stringsAsFactors = FALSE
  )
}

tbl_postlock_triage <- function() {
  data.frame(
    Candidate = paste0("PX-", sprintf("%02d", 1:10)),
    Topic = c(
      "Between-arm accuracy–sharing gap vs. within-person overlap",
      "Prompt attention mechanism vs. scrutiny or reporting threshold",
      "Shared Sharing arm in Fig. 5b cross-country correlation",
      "Country-level moderator models and residual country slopes",
      "Convenience-sample transport to national populations",
      "Post-task measurement of intervention moderators",
      "Vaccination intention association vs. causal exposure transport",
      "Incomplete rating sets and differential loss across arms",
      "Late-question sample flow and per-model regression denominators",
      "Outcome-specific standardisation in Fig. 4 accuracy–sharing gap"
    ),
    `Post-lock disposition` = c(
      "Not run: separate arms preclude identifying within-person joint responses; carried as design limit.",
      "Not run: T1-06 tests raw and within-veracity associations; separating mechanisms needs a process measure.",
      "Already covered: T1-06 tests raw Prompt effects and split Sharing-control halves.",
      "Not run: R code for exploratory Supplementary Tables S6B–C is not released.",
      "Not run: national education targets are missing for five countries; carried as design limit.",
      "Not run: post-task items cannot identify pretreatment strata; carried as design limit.",
      "Not run: vaccination intentions are outside focal claims and lack randomised misinformation exposure.",
      "Opened as retrospective ticket T2-03 (complete-responder refit) alongside T1-02 arm-by-country flow table.",
      "Already recorded: T1-01 logs per-model participant/rating counts; item-level CRT answers are unreleased.",
      "Documented: translation notes outcome-specific standardisation; T1-06 reports raw per-country gaps."
    ),
    check.names = FALSE, stringsAsFactors = FALSE
  )
}

tbl_considered_supp <- function() {
  base_df <- tbl_considered()
  extra <- data.frame(
    Proposal = c(
      "X-02: deployment operating accuracy, prevalence, and threshold error rates for crowds (registered plan §e)",
      "X-03: intervention persistence, trial-number decay, and transfer to actual sharing (registered plan §e)",
      "X-06: separating attention from deliberation or response norms in Prompt (registered plan §e)"
    ),
    `Reason not run` = c(
      "Partly covered by T1-04 (headline-sampling uncertainty for comparable headlines); new deployment streams, prevalence, and threshold false-flagging rates cannot be tested in these data and are carried as limits.",
      "Untestable design limit: headline presentation order is absent from the public release and sharing outcomes are immediate hypothetical survey ratings.",
      "Untestable design limit: no process measure separates attention from deliberation or demand; T1-06 addresses only the correlational mechanism diagnostics."
    ),
    check.names = FALSE, stringsAsFactors = FALSE
  )
  rbind(base_df, extra)
}

tbl_dissent_supp <- function() {
  df <- tbl_dissent()
  df[] <- lapply(df, function(col) {
    col <- gsub("weakened_uncertain", "weakened (uncertain)", as.character(col), fixed = TRUE)
    col <- gsub("indeterminate", "unresolved", col, fixed = TRUE)
    col
  })
  df
}

tbl_models_supp <- function() {
  stages <- .b()$state$stages
  role_stage <- c(
    coordinator = "S6", `1A` = "S1", `1B` = "S1",
    `2A-design` = "S2", `2A-data` = "S2", `2A-inference` = "S2", `2B` = "S2", `2C` = "S2",
    `reviscope-reviewer` = "S2", `reviscope-verifier` = "S2",
    `3A` = "S3", `3B` = "S3", `4A` = "S4", `4B` = "S4",
    `5` = "S5", `6A` = "S6", `6B` = "S6", `6C` = "S6", `6D` = "S6", `6E` = "S6", `6F` = "S6",
    `7` = "S7"
  )
  status_label <- function(r) {
    if (identical(r, "reviscope-reviewer")) return("Partial review (some stages incomplete; Section E)")
    if (identical(r, "reviscope-verifier")) return("Partial review (5 stages breached OSF blocklist; Section E)")
    st_key <- unname(role_stage[r])
    if (is.na(st_key) || is.null(stages[[st_key]])) return("Scheduled")
    st <- stages[[st_key]]$status
    if (identical(st, "completed")) return("Completed")
    if (identical(st_key, "S6") && identical(st, "in_progress")) {
      if (r %in% c("6A", "6B")) return("Completed")
      if (r %in% c("coordinator", "6C")) return("In progress (Stage 6C)")
      return("Scheduled (Step 6)")
    }
    if (identical(st, "in_progress")) return("In progress")
    "Scheduled (upcoming)"
  }
  .rows(.b()$state$models, function(x, n) {
    contrib <- unname(.credit_map[n])
    if (is.na(contrib)) contrib <- paste("Pipeline role:", n)
    list(
      Role = n,
      Provider = x$provider,
      Model = x$model,
      Effort = paste(unlist(x$options), collapse = ", "),
      `Stage status` = status_label(n),
      `CRediT contribution` = contrib
    )
  }, "None recorded")
}

tbl_packages_core <- function() {
  pkg_list <- .b()$packages$packages
  ver_of <- function(names_vec) {
    vapply(names_vec, function(nm) {
      hit <- Filter(function(p) identical(p$name, nm), pkg_list)
      if (length(hit) >= 1L) paste0("`", nm, "` (", hit[[1L]]$version, ")") else paste0("`", nm, "`")
    }, character(1))
  }
  data.frame(
    `Analytical task` = c(
      "Data import and reshaping",
      "Two-way clustered OLS and variance estimation",
      "Random-effects and multivariate meta-analysis",
      "Crowd bootstrap and ROC AUC validation",
      "Visualisation and machine-readable exports",
      "Complete lockfile"
    ),
    `Pinned R 4.6.1 packages (versions)` = c(
      paste(ver_of(c("readr", "haven", "dplyr", "tidyr", "purrr")), collapse = ", "),
      paste(ver_of(c("fixest", "sandwich", "clubSandwich")), collapse = ", "),
      paste(ver_of(c("metafor", "lme4", "ordinal")), collapse = ", "),
      paste(ver_of(c("AUC", "pROC", "cvAUC", "plyr", "foreach", "doParallel")), collapse = ", "),
      paste(ver_of(c("ggplot2", "jsonlite")), collapse = ", "),
      paste0("All ", length(pkg_list), " pinned analysis packages are recorded in `env/renv.lock` and `env/packages.json`; report rendering uses an isolated library in `env/render/renv.lock`.")
    ),
    check.names = FALSE, stringsAsFactors = FALSE
  )
}

# Figure S1: Per-country Prompt and Tips relative intervention effects (Supplement C)
plot_interventions_by_country <- function() {
  t2_prompt <- t1_val("T1-02", "prompt_delta")
  t2_tips <- t1_val("T1-02", "tips_delta")
  t1_prompt <- t1_val("T1-01", "prompt_delta_denominator", "alternative")
  t1_tips <- t1_val("T1-01", "tips_delta_denominator", "alternative")

  extract_df <- function(cell_obj, pooled_comb) {
    cs <- cell_obj$countries
    df <- do.call(rbind, lapply(cs, function(r) {
      se_d <- as.numeric(r$delta_se)
      est <- as.numeric(r$R)
      data.frame(
        code = r$country,
        country = country_name(r$country),
        est = est,
        lo = est - 1.959964 * se_d,
        hi = est + 1.959964 * se_d,
        flo = as.numeric(r$fieller_lo),
        fhi = as.numeric(r$fieller_hi),
        stringsAsFactors = FALSE
      )
    }))
    df <- df[order(df$country), ]
    pooled <- data.frame(
      code = "pooled", country = "Pooled (combined)",
      est = as.numeric(pooled_comb$estimate),
      lo = as.numeric(pooled_comb$ci[[1L]]),
      hi = as.numeric(pooled_comb$ci[[2L]]),
      flo = NA_real_, fhi = NA_real_,
      stringsAsFactors = FALSE
    )
    rbind(pooled, df)
  }

  p_df <- extract_df(t2_prompt, t1_prompt)
  t_df <- extract_df(t2_tips, t1_tips)
  panels <- list(`Accuracy prompt\n(relative to Sharing)` = p_df,
                 `Digital literacy tips\n(relative to Sharing)` = t_df)

  ink <- "#181818"
  grey <- "#5b5b5b"
  fieller_col <- "#8c8c8c"
  labels <- p_df$country
  n <- length(labels)
  y <- n:1

  op <- par(no.readonly = TRUE)
  on.exit(par(op), add = TRUE)
  par(family = "sans", fg = ink, col = ink, col.axis = grey, xaxs = "i", yaxs = "i",
      lend = 1, mar = c(4.3, 9.2, 3.3, 0.8), mgp = c(1.7, 0.35, 0), tcl = 0)
  plot.new()
  plot.window(xlim = c(0, 2), ylim = c(0.45, n + 0.55))
  for (i in seq(2, n, 2)) rect(-0.04, y[i] - 0.5, 2.04, y[i] + 0.5, col = "#f3f3f3", border = NA, xpd = NA)
  text(-0.045, y, labels, adj = 1, xpd = NA, cex = 0.88, font = c(2, rep(1, n - 1)))
  segments(-0.04, n - 0.5, 2, n - 0.5, col = "#aaaaaa", lwd = 0.8, xpd = NA)

  xlims <- list(c(-0.35, 1.15), c(-0.35, 1.15))
  ticks <- c(-0.2, 0, 0.2, 0.4, 0.6, 0.8, 1.0)
  for (i in seq_along(panels)) {
    df <- panels[[i]]
    bnds <- xlims[[i]]
    xpos <- function(v) i - 1 + 0.06 + 0.88 * (v - bnds[1]) / diff(bnds)
    for (tk in ticks) if (tk != 0) segments(xpos(tk), 0.5, xpos(tk), n + 0.5, col = "#dddddd", lwd = 0.65)
    abline(v = xpos(0), lty = "33", lwd = 1.05, col = grey)
    # Fieller outer intervals (thin grey) for country rows
    has_f <- is.finite(df$flo) & is.finite(df$fhi)
    segments(xpos(df$flo[has_f]), y[has_f],
             xpos(df$fhi[has_f]), y[has_f],
             lwd = 0.9, lty = "22", col = fieller_col)
    crossing <- df$lo <= 0 & df$hi >= 0
    segments(xpos(df$lo), y, xpos(df$hi), y,
             lwd = 1.5, col = ifelse(crossing, grey, ink))
    shape <- c(23, rep(21, n - 1))
    points(xpos(df$est), y, pch = shape, cex = ifelse(shape == 23, 1.1, 0.85), lwd = 1.2,
           bg = ifelse(crossing, "white", ink), col = ink)
    text(i - 0.5, n + 1.4, names(panels)[i], font = 2, cex = 0.95, xpd = NA)
    text(xpos(ticks), -0.15, formatC(ticks, format = "f", digits = 1), cex = 0.82, col = grey, xpd = NA)
    if (i == 1) abline(v = 1, col = "white", lwd = 4)
  }
  mtext("Relative change in sharing discernment (proportion of Sharing baseline)", side = 1, line = 1.7, cex = 0.92)
  mtext("Solid: delta-method 95% CIs; dashed: Fieller 95% CIs. Open circles: delta-method CI includes zero.",
        side = 1, line = 2.95, cex = 0.78, col = grey)
}
