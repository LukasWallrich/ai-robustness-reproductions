# Study-specific strict lookups, tables, and figures for Heiserman & Simpson (2023).
# Reads only saved JSON/YAML outputs; never fits models and never regex-parses prose fields.

.extra_state <- new.env(parent = emptyenv())

.load_extras <- function(study_root = "..") {
  if (!is.null(.extra_state$loaded)) return(.extra_state$loaded)
  at <- function(...) file.path(study_root, ...)
  read_j <- function(p) {
    if (!file.exists(p)) stop("Missing input ", p, call. = FALSE)
    jsonlite::read_json(p, simplifyVector = FALSE)
  }
  .extra_state$loaded <- list(
    anchor_full = read_j(at("results", "repro_anchor.json")),
    recode_full = read_j(at("results", "repro_recode.json")),
    reg_release = read_j(at("protocol", "registration_release.json")),
    lock_receipt = read_j(at("protocol", "lock_receipt.json")),
    reviscope = read_j(at("provenance", "reviscope.json")),
    judgements = read_j(at("review", "judgements.json"))
  )
  .extra_state$loaded
}

t1_root <- function(check, ...) .dig(.b()$tier1, check, ..., what = "Tier 1 root field")
anchor_meta <- function(...) .dig(.load_extras()$anchor_full, ..., what = "anchor metadata")
reg_info <- function(...) .dig(.load_extras()$reg_release, ..., what = "registration release")
rev_info <- function(...) .dig(.load_extras()$reviscope, ..., what = "reviscope metadata")

# Scalar helpers (avoid [[...]] indexing inside inline R in .qmd files)
t1_study_d <- function(cell, study_idx) t1_val("T1-01", cell, "anchor", "by_study")[[study_idx]]$d
t1_ci_bound <- function(check, cell, side, idx) t1_val(check, cell, side, "ci")[[idx]]
t1_study5_weight_pct <- function(cell) {
  bs <- t1_val("T1-01", cell, "anchor", "by_study")
  ws <- vapply(bs, function(x) as.numeric(x$weight), numeric(1))
  100 * ws[[5L]] / sum(ws)
}
t1_pair_n <- function(cell) {
  bs <- t1_val("T1-01", cell, "anchor", "by_study")
  as.integer(sum(vapply(bs, function(x) as.integer(x$n1) + as.integer(x$n2), integer(1))))
}
t1_excl_fisher_p <- function(study_idx) t1_root("T1-03", "exclusions")[[study_idx]]$fisher_p
t1_excl_rate_pct <- function(study_idx, cond_idx) {
  fmt_pct(t1_root("T1-03", "exclusions")[[study_idx]]$arms[[cond_idx]]$exclusion_rate, 1L)
}
t1_pnie_ci <- function(arm) fmt_ci(t1_root("T1-02", "interaction", "effects", arm, "PNIE", "ci"))
t1_step_s35_est <- function(step_idx, contrast) t1_root("T1-05", "steps")[[5L]]$contrasts[[step_idx]]$effects[[contrast]]$estimate
t1_step_s35_ci <- function(step_idx, contrast) fmt_ci(t1_root("T1-05", "steps")[[5L]]$contrasts[[step_idx]]$effects[[contrast]]$ci, 1L)
t1_s35_complete_n <- function() as.integer(t1_root("T1-05", "steps")[[5L]]$n_rows)
t1_out_of_range_mraw <- function() t1_root("T1-05", "out_of_range")[[1L]]$Mraw
t2_03_max_shift <- function() {
  t3 <- .b()$tier2[["T2-03"]]
  diffs <- c(
    abs(t3$after$common$adv$estimate - t3$before$common$adv$estimate),
    abs(t3$after$common$dis$estimate - t3$before$common$dis$estimate),
    abs(t3$after$interaction$adv$estimate - t3$before$interaction$adv$estimate),
    abs(t3$after$interaction$dis$estimate - t3$before$interaction$dis$estimate)
  )
  max(diffs)
}
t1_fieller_ci <- function(arm) {
  b <- t1_root("T1-04", "bootstrap", "shares", arm, "fieller", "boundaries_pct")
  paste0("[", fmt_pct_val(b[[1L]], 1L), ", ", fmt_pct_val(b[[2L]], 1L), "]")
}
t1_t08_ci_width <- function(cell, side) {
  ci <- unlist(t1_val("T1-08", cell, side, "ci"))
  ci[[2L]] - ci[[1L]]
}
t1_accuracy_pct <- function(study_num, cond_num) {
  acc <- t1_root("T1-08", "accuracy")
  hit <- Filter(function(x) x$study == study_num && x$cond == cond_num, acc)[[1L]]
  fmt_pct(hit$percent, 1L)
}
t2_pct_ci <- function(ticket, block) {
  ci <- t2_val(ticket, block, "ci")
  paste0("[", fmt_pct_val(ci[[1L]], 2L), ", ", fmt_pct_val(ci[[2L]], 2L), "]")
}
concordance_method_counts <- function() {
  vals <- .b()$concordance$values
  m <- vapply(vals, function(v) {
    x <- v$reproduced$method
    if (is.null(x)) "unavailable" else as.character(x)
  }, character(1))
  r <- vapply(vals, function(v) {
    x <- v$anchor_vs_recode$reason
    if (is.null(x)) "" else as.character(x)
  }, character(1))
  list(
    closed_form = sum(m == "closed_form"),
    optimizer = sum(m == "optimizer"),
    integer_counts = sum(r == "integer counts require exact agreement"),
    no_se_total = sum(grepl("no SE recorded", r, fixed = TRUE)),
    no_se_within = sum(r == "within tolerance; no SE recorded, absolute floor used"),
    no_se_exceeds = sum(r == "exceeds rerun tolerance; no SE recorded, absolute floor used")
  )
}
anchor_vs_recode_cause_counts <- function() {
  vals <- .b()$concordance$values
  cmap <- .concordance_cause_map()
  keys <- character(0)
  for (v in vals) {
    ar <- v$anchor_vs_recode
    if (identical(ar$label, "Material discrepancy") && !is.null(ar$attribution$cause)) {
      keys <- c(keys, unname(cmap[ar$attribution$cause]))
    }
  }
  cnt <- function(ks) sum(keys %in% ks)
  list(
    total = length(keys),
    meta_crit = cnt(c("K18")),
    sample_def = cnt(c("K8")),
    manager_comp = cnt(c("K22")),
    med_effort_total = cnt(c("K2", "K4", "K5", "K9", "K11", "K14", "K15", "K16", "K24", "K25")),
    rebuilt_only = cnt(c("K2", "K4", "K25")),
    reduced_var = cnt(c("K5")),
    helper_cov = cnt(c("K24")),
    s2_slope = cnt(c("K9")),
    cond_adj_all = cnt(c("K14", "K15", "K16")),
    reml_se = cnt(c("K11"))
  )
}
n_packages_total <- function() length(.b()$packages$packages)
n_targets_total <- function() as.integer(repro_count("computable") + repro_unavailable())
n_tier1_cells <- function() as.integer(nrow(tbl_s_tier1()))
n_s35_analytic <- function() as.integer(t1_root("T1-08", "n_rows"))
typst_version <- function() sub("^typst\\s+", "", as.character(.b()$state$host$tools$typst), ignore.case = TRUE)

# Convenience formatters
fmt_p_inline <- function(p) paste0("*p* ", fmt_p(p))
fmt_p_cell <- function(p) sub("^= ", "", fmt_p(p))
fmt_ci_num <- function(ci, digits = 2L) fmt_ci(ci, digits)
fmt_signed <- function(x, digits = 2L) {
  n <- .repro_number(x)
  s <- fmt_num(n, digits)
  if (n > 0) paste0("+", s) else s
}
fmt_pct_val <- function(x, digits = 1L) paste0(fmt_num(x, digits), "%")

# Protect technical snake_case tokens inside markdown table cells with inline code ticks
.code_snake <- function(s) {
  gsub("\\b([a-z][a-z0-9]*(?:_[a-z0-9]+)+)\\b", "`\\1`", as.character(s), perl = TRUE)
}

# Row-flow helpers
worker_released_total <- function() {
  rf <- anchor_meta("row_flow")
  sum(vapply(rf[1:5], function(x) as.integer(x$released), integer(1)))
}
worker_excluded_total <- function() {
  rf <- anchor_meta("row_flow")
  sum(vapply(rf[1:5], function(x) as.integer(x$flagged_excluded), integer(1)))
}
worker_analytic_total <- function() as.integer(t1_root("T1-01", "n_rows"))
worker_restored_total <- function() as.integer(t1_root("T1-03", "n_restored"))
study_row_flow <- function(study_num, field) {
  rf <- anchor_meta("row_flow")[[study_num]]
  as.integer(rf[[field]])
}
duplicate_total_repeats <- function() {
  sum(vapply(t1_root("T1-01", "duplicate_audit"), function(x) as.integer(x$repeats), integer(1)))
}
duplicate_study_repeats <- function(study_num) {
  as.integer(t1_root("T1-01", "duplicate_audit")[[study_num]]$repeats)
}
reviscope_counts <- function() {
  findings <- rev_info("audit", "findings")
  cls <- vapply(findings, function(x) x$classification, character(1))
  list(
    tool_calls = as.integer(rev_info("audit", "tool_calls")),
    eligible_total = length(cls),
    outcome_blind = sum(cls == "outcome_blind"),
    data_aware = sum(cls == "data_aware"),
    prelock_adopted_pool = length(rev_info("candidates")),
    postlock_routed = length(rev_info("postlock_candidates"))
  )
}

# ---- Main-Text Tables ----

.pretty_role <- function(legs, blinding) {
  is_core <- any(vapply(legs, function(l) identical(l$role, "core"), logical(1)))
  est_rel <- unique(vapply(legs, function(l) l$estimand_relation, character(1)))
  role_txt <- if (is_core) {
    "Core"
  } else if ("diagnostic" %in% est_rel) {
    "Sensitivity (diagnostic)"
  } else {
    "Sensitivity (changed estimand)"
  }
  bl_txt <- if (identical(blinding, "prior_informed")) "prior-informed" else "outcome-blind"
  paste0(role_txt, "; ", bl_txt)
}

tbl_main_checks <- function() {
  checks <- .b()$plan$checks
  n_s15 <- fmt_int(worker_analytic_total())
  n_med <- fmt_int(t1_root("T1-02", "n_rows"))
  n_excl <- fmt_int(worker_excluded_total())
  n_rest <- fmt_int(worker_restored_total())
  n_bridge <- fmt_int(t1_root("T1-05", "n_rows"))
  n_s35 <- fmt_int(t1_root("T1-08", "n_rows"))
  short_threat <- c(
    `T1-01` = "Common-effect pooling across five varied studies ignores between-study variance and small-k uncertainty",
    `T1-02` = "Single mediator slope imposed across arms despite control-arm ceiling",
    `T1-03` = "Composite exclusion flag includes post-assignment manipulation and suspicion checks",
    `T1-04` = "Different mechanisms inferred from one significant and one non-significant direct effect plus uncalibrated shares",
    `T1-05` = "Effort–reward slope telescopes to bounded endpoints and omits interior performance increments",
    `T1-06` = "Co-manipulated overall reward level may carry the slope's association with effort",
    `T1-07` = "Post-review log transformation of counts may drive smaller pooled contrasts",
    `T1-08` = "Preregistered correct searches (Studies 4–5) omitted from tables; output contrasts may diverge from attempts"
  )
  short_change <- c(
    `T1-01` = paste0("Truncated Knapp–Hartung variance and t(4) reference on identical workbook study effects and weights (Studies 1–5, n = ", n_s15, ")"),
    `T1-02` = paste0("Add condition × mediator interaction; evaluate total natural indirect effects by delta method (Studies 2–5, n = ", n_med, ")"),
    `T1-03` = paste0("Restore all ", n_excl, " excluded assigned workers with observed outcomes in workbook formulas (Studies 1–5, n = ", n_rest, ")"),
    `T1-04` = paste0("Direct Wald t test of disadvantaged minus advantaged direct effects; Fieller intervals for mediated shares (Studies 2–5, n = ", n_med, ")"),
    `T1-05` = paste0("Replace endpoint slope with interior-range slope on complete rating profiles (Studies 2–5, n = ", n_bridge, ")"),
    `T1-06` = paste0("Add within-study standardised expected reward level alongside slope; compute confounding threshold ρ* (Studies 2–5, n = ", n_med, ")"),
    `T1-07` = paste0("Pool transformation-invariant probability of superiority (A − 0.5) on raw tokens and raw attempts (Studies 1–5, n = ", n_s15, ")"),
    `T1-08` = paste0("Replace standardised raw attempts with standardised correct searches in Studies 3–5 random-intercept model (n = ", n_s35, ")")
  )
  .rows(checks, function(x, n) {
    list(
      Check = x$id,
      Claims = paste(vapply(x$legs, function(l) l$claim, ""), collapse = ", "),
      `Threat tested` = unname(short_threat[x$id]),
      `Analytical change` = unname(short_change[x$id]),
      `Role and blinding` = .pretty_role(x$legs, x$blinding)
    )
  }, "No checks")
}

.fmt_est_ci_only <- function(node, digits = 2L) {
  paste0(fmt_num(node$estimate, digits), " ", fmt_ci(node$ci, digits))
}

.fmt_est_ci_p <- function(node, digits = 2L) {
  est <- fmt_num(node$estimate, digits)
  ci <- fmt_ci(node$ci, digits)
  p <- if (!is.null(node$p)) paste0(", p ", fmt_p(node$p)) else ""
  paste0(est, " ", ci, p)
}

tbl_main_results <- function() {
  t1 <- .b()$tier1
  mk <- function(spec_lbl, contrast, n_txt, unit_txt, l_est, l_p, r_est, r_p) {
    data.frame(
      `Check & comparison (Left vs. Right)` = spec_lbl,
      Contrast = contrast,
      `n` = n_txt,
      Scale = unit_txt,
      `Left est. [95% CI]` = l_est,
      `Left p` = l_p,
      `Right est. [95% CI]` = r_est,
      `Right p` = r_p,
      check.names = FALSE, stringsAsFactors = FALSE
    )
  }
  n_s15 <- fmt_int(t1[["T1-01"]]$n_rows)
  n_pair <- function(cell) paste0(n_s15, " (", fmt_int(t1_pair_n(cell)), ")")
  n_t03 <- paste0(n_s15, " / ", fmt_int(t1[["T1-03"]]$n_restored))
  n_s35 <- fmt_int(t1[["T1-08"]]$n_rows)
  n_med <- fmt_int(t1[["T1-02"]]$n_rows)
  n_br  <- fmt_int(t1[["T1-05"]]$n_rows)
  rows <- list(
    mk("T1-01 (Effort, S1–5): Workbook z vs. KH t(4)", "Disadvantaged − control",
       n_pair("dis_ctrl"), "Cohen's d",
       .fmt_est_ci_only(t1[["T1-01"]]$cells$dis_ctrl$anchor), fmt_p_cell(t1[["T1-01"]]$cells$dis_ctrl$anchor$p),
       .fmt_est_ci_only(t1[["T1-01"]]$cells$dis_ctrl$alternative), fmt_p_cell(t1[["T1-01"]]$cells$dis_ctrl$alternative$p)),
    mk("", "Advantaged − control",
       n_pair("adv_ctrl"), "Cohen's d",
       .fmt_est_ci_only(t1[["T1-01"]]$cells$adv_ctrl$anchor), fmt_p_cell(t1[["T1-01"]]$cells$adv_ctrl$anchor$p),
       .fmt_est_ci_only(t1[["T1-01"]]$cells$adv_ctrl$alternative), fmt_p_cell(t1[["T1-01"]]$cells$adv_ctrl$alternative$p)),
    mk("", "Disadvantaged − advantaged",
       n_pair("dis_adv"), "Cohen's d",
       .fmt_est_ci_only(t1[["T1-01"]]$cells$dis_adv$anchor), fmt_p_cell(t1[["T1-01"]]$cells$dis_adv$anchor$p),
       .fmt_est_ci_only(t1[["T1-01"]]$cells$dis_adv$alternative), fmt_p_cell(t1[["T1-01"]]$cells$dis_adv$alternative$p)),
    mk("T1-03 (Effort, S1–5): Analytic vs. restored exclusions", "Disadvantaged − control",
       n_t03, "Cohen's d",
       .fmt_est_ci_only(t1[["T1-03"]]$cells$dis_ctrl$anchor), fmt_p_cell(t1[["T1-03"]]$cells$dis_ctrl$anchor$p),
       .fmt_est_ci_only(t1[["T1-03"]]$cells$dis_ctrl$alternative), fmt_p_cell(t1[["T1-03"]]$cells$dis_ctrl$alternative$p)),
    mk("", "Advantaged − control",
       n_t03, "Cohen's d",
       .fmt_est_ci_only(t1[["T1-03"]]$cells$adv_ctrl$anchor), fmt_p_cell(t1[["T1-03"]]$cells$adv_ctrl$anchor$p),
       .fmt_est_ci_only(t1[["T1-03"]]$cells$adv_ctrl$alternative), fmt_p_cell(t1[["T1-03"]]$cells$adv_ctrl$alternative$p)),
    mk("", "Disadvantaged − advantaged",
       n_t03, "Cohen's d",
       .fmt_est_ci_only(t1[["T1-03"]]$cells$dis_adv$anchor), fmt_p_cell(t1[["T1-03"]]$cells$dis_adv$anchor$p),
       .fmt_est_ci_only(t1[["T1-03"]]$cells$dis_adv$alternative), fmt_p_cell(t1[["T1-03"]]$cells$dis_adv$alternative$p)),
    mk("T1-07 (Effort, S1–5): Mapped d (no p) vs. rank A", "Control > disadvantaged",
       n_pair("dis_ctrl"), "Prob. A (null .50)",
       paste0(fmt_num(t1[["T1-07"]]$cells$dis_ctrl$anchor$estimate + 0.5, 2L), " ",
              fmt_ci(unlist(t1[["T1-07"]]$cells$dis_ctrl$anchor$ci) + 0.5, 2L)), "—",
       paste0(fmt_num(t1[["T1-07"]]$cells$dis_ctrl$reported$A, 2L), " ",
              fmt_ci(t1[["T1-07"]]$cells$dis_ctrl$reported$A_ci, 2L)),
       fmt_p_cell(t1[["T1-07"]]$cells$dis_ctrl$alternative$p)),
    mk("", "Control > advantaged",
       n_pair("adv_ctrl"), "Prob. A (null .50)",
       paste0(fmt_num(t1[["T1-07"]]$cells$adv_ctrl$anchor$estimate + 0.5, 2L), " ",
              fmt_ci(unlist(t1[["T1-07"]]$cells$adv_ctrl$anchor$ci) + 0.5, 2L)), "—",
       paste0(fmt_num(t1[["T1-07"]]$cells$adv_ctrl$reported$A, 2L), " ",
              fmt_ci(t1[["T1-07"]]$cells$adv_ctrl$reported$A_ci, 2L)),
       fmt_p_cell(t1[["T1-07"]]$cells$adv_ctrl$alternative$p)),
    mk("", "Advantaged > disadvantaged",
       n_pair("dis_adv"), "Prob. A (null .50)",
       paste0(fmt_num(t1[["T1-07"]]$cells$dis_adv$anchor$estimate + 0.5, 2L), " ",
              fmt_ci(unlist(t1[["T1-07"]]$cells$dis_adv$anchor$ci) + 0.5, 2L)), "—",
       paste0(fmt_num(t1[["T1-07"]]$cells$dis_adv$reported$A, 2L), " ",
              fmt_ci(t1[["T1-07"]]$cells$dis_adv$reported$A_ci, 2L)),
       fmt_p_cell(t1[["T1-07"]]$cells$dis_adv$alternative$p)),
    mk("T1-08 (Output, S3–5): Untransformed attempts vs. correct†", "Disadvantaged − control",
       n_s35, "Within-study SD",
       .fmt_est_ci_only(t1[["T1-08"]]$cells$dis_ctrl$anchor), fmt_p_cell(t1[["T1-08"]]$cells$dis_ctrl$anchor$p),
       .fmt_est_ci_only(t1[["T1-08"]]$cells$dis_ctrl$alternative), fmt_p_cell(t1[["T1-08"]]$cells$dis_ctrl$alternative$p)),
    mk("", "Advantaged − control",
       n_s35, "Within-study SD",
       .fmt_est_ci_only(t1[["T1-08"]]$cells$adv_ctrl$anchor), fmt_p_cell(t1[["T1-08"]]$cells$adv_ctrl$anchor$p),
       .fmt_est_ci_only(t1[["T1-08"]]$cells$adv_ctrl$alternative), fmt_p_cell(t1[["T1-08"]]$cells$adv_ctrl$alternative$p)),
    mk("", "Disadvantaged − advantaged",
       n_s35, "Within-study SD",
       .fmt_est_ci_only(t1[["T1-08"]]$cells$dis_adv$anchor), fmt_p_cell(t1[["T1-08"]]$cells$dis_adv$anchor$p),
       .fmt_est_ci_only(t1[["T1-08"]]$cells$dis_adv$alternative), fmt_p_cell(t1[["T1-08"]]$cells$dis_adv$alternative$p)),
    mk("T1-02 (Mediation, S2–5): Common vs. arm-specific slope", "Disadvantaged vs. control (TNIE)",
       n_med, "Std. effort SD",
       .fmt_est_ci_only(t1[["T1-02"]]$cells$dis_tnie$anchor), fmt_p_cell(t1[["T1-02"]]$cells$dis_tnie$anchor$p),
       .fmt_est_ci_only(t1[["T1-02"]]$cells$dis_tnie$alternative), fmt_p_cell(t1[["T1-02"]]$cells$dis_tnie$alternative$p)),
    mk("", "Advantaged vs. control (TNIE)",
       n_med, "Std. effort SD",
       .fmt_est_ci_only(t1[["T1-02"]]$cells$adv_tnie$anchor), fmt_p_cell(t1[["T1-02"]]$cells$adv_tnie$anchor$p),
       .fmt_est_ci_only(t1[["T1-02"]]$cells$adv_tnie$alternative), fmt_p_cell(t1[["T1-02"]]$cells$adv_tnie$alternative$p)),
    mk("T1-04 (Mediation, S2–5): Same OLS, normal z vs. Wald t(935)", "Disadvantaged − advantaged direct",
       n_med, "Std. effort SD",
       .fmt_est_ci_only(t1[["T1-04"]]$cells$direct_difference$anchor), fmt_p_cell(t1[["T1-04"]]$cells$direct_difference$anchor$p),
       .fmt_est_ci_only(t1[["T1-04"]]$cells$direct_difference$alternative), fmt_p_cell(t1[["T1-04"]]$cells$direct_difference$alternative$p)),
    mk("T1-05 (Mediation, S2–5): Endpoint vs. interior slope†", "Disadvantaged vs. control indirect",
       n_br, "Std. effort SD",
       .fmt_est_ci_only(t1[["T1-05"]]$cells$dis_interior$anchor), fmt_p_cell(t1[["T1-05"]]$cells$dis_interior$anchor$p),
       .fmt_est_ci_only(t1[["T1-05"]]$cells$dis_interior$alternative), fmt_p_cell(t1[["T1-05"]]$cells$dis_interior$alternative$p)),
    mk("", "Advantaged vs. control indirect",
       n_br, "Std. effort SD",
       .fmt_est_ci_only(t1[["T1-05"]]$cells$adv_interior$anchor), fmt_p_cell(t1[["T1-05"]]$cells$adv_interior$anchor$p),
       .fmt_est_ci_only(t1[["T1-05"]]$cells$adv_interior$alternative), fmt_p_cell(t1[["T1-05"]]$cells$adv_interior$alternative$p)),
    mk("T1-06 (Mediation, S2–5): Slope alone vs. + reward level†", "Disadvantaged vs. control indirect",
       n_med, "Std. effort SD",
       .fmt_est_ci_only(t1[["T1-06"]]$cells$dis_slope_given_level$anchor), fmt_p_cell(t1[["T1-06"]]$cells$dis_slope_given_level$anchor$p),
       .fmt_est_ci_only(t1[["T1-06"]]$cells$dis_slope_given_level$alternative), fmt_p_cell(t1[["T1-06"]]$cells$dis_slope_given_level$alternative$p)),
    mk("", "Advantaged vs. control indirect",
       n_med, "Std. effort SD",
       .fmt_est_ci_only(t1[["T1-06"]]$cells$adv_slope_given_level$anchor), fmt_p_cell(t1[["T1-06"]]$cells$adv_slope_given_level$anchor$p),
       .fmt_est_ci_only(t1[["T1-06"]]$cells$adv_slope_given_level$alternative), fmt_p_cell(t1[["T1-06"]]$cells$adv_slope_given_level$alternative$p))
  )
  do.call(rbind, rows)
}

tbl_main_managers <- function() {
  mk <- function(outcome, comp, b, lo, hi, df, p) {
    data.frame(
      Outcome = outcome,
      `Scale composition` = comp,
      `Mean [95% CI]` = paste0(fmt_num(b), " ", fmt_ci(c(lo, hi))),
      df = fmt_int(df),
      p = fmt_p_cell(p),
      check.names = FALSE, stringsAsFactors = FALSE
    )
  }
  do.call(rbind, list(
    mk("Warmth", "6-item mean (−3 to +3)",
       anchor_val("p5_s6_warmth_b"), anchor_val("p5_s6_warmth_ci_lo"), anchor_val("p5_s6_warmth_ci_hi"),
       anchor_val("p5_s6_warmth_df"), anchor_val("p5_s6_warmth_p")),
    mk("Competence", "6-item mean (−3 to +3)",
       anchor_val("p5_s6_competence_b"), anchor_val("p5_s6_competence_ci_lo"), anchor_val("p5_s6_competence_ci_hi"),
       anchor_val("p5_s6_competence_df"), anchor_val("p5_s6_competence_p")),
    mk("Prefer to work with", "Single item (−3 to +3)",
       anchor_val("p5_s6_workwith_b"), anchor_val("p5_s6_workwith_ci_lo"), anchor_val("p5_s6_workwith_ci_hi"),
       anchor_val("p5_s6_workwith_df"), anchor_val("p5_s6_workwith_p")),
    mk("Prefer to hire", "Single item (−3 to +3)",
       anchor_val("p5_s6_hire_b"), anchor_val("p5_s6_hire_ci_lo"), anchor_val("p5_s6_hire_ci_hi"),
       anchor_val("p5_s6_hire_df"), anchor_val("p5_s6_hire_p")),
    mk("Promote or award bonus", "Single item (−3 to +3)",
       anchor_val("p5_s6_promote_b"), anchor_val("p5_s6_promote_ci_lo"), anchor_val("p5_s6_promote_ci_hi"),
       anchor_val("p5_s6_promote_df"), anchor_val("p5_s6_promote_p")),
    mk("Work-outcomes composite (SI Table 25)", "Mean of 3 preference items (−3 to +3)",
       anchor_val("stab25_workoutcomes_mean"),
       anchor_meta("diagnostics", "manager_composite", "ci_lo"),
       anchor_meta("diagnostics", "manager_composite", "ci_hi"),
       anchor_meta("diagnostics", "manager_composite", "df"),
       anchor_val("fig4_workoutcomes_p"))
  ))
}

# ---- Per-Study Visual Display (Figure 2) ----

plot_per_study_effort <- function() {
  t1 <- .b()$tier1[["T1-01"]]$cells
  panels <- list(
    list(key = "dis_ctrl", title = "A   Disadvantaged − control"),
    list(key = "adv_ctrl", title = "B   Advantaged − control"),
    list(key = "dis_adv",  title = "C   Disadvantaged − advantaged")
  )
  study_labels <- c(
    "Study 1 (tokens, students)",
    "Study 2 (tokens, Mechanical Turk)",
    "Study 3 (log searches, students)",
    "Study 4 (log searches, Mechanical Turk)",
    "Study 5 (log searches, Mechanical Turk)"
  )
  dark <- "#17232C"
  mid <- "#375A7F"
  grey <- "#545D64"
  light <- "#DFE3E5"
  fmt <- function(x) sub("-", "−", sprintf("%.2f", x))

  par(mar = c(0.2, 0.2, 0.2, 0.2), family = "sans", xaxs = "i", yaxs = "i")
  plot.new()
  plot.window(xlim = c(0, 100), ylim = c(0, 100))

  tops <- c(98, 65, 32)
  for (p_idx in seq_along(panels)) {
    p <- panels[[p_idx]]
    cell <- t1[[p$key]]
    top <- tops[p_idx]
    by_s <- cell$anchor$by_study
    weights <- vapply(by_s, function(x) x$weight, numeric(1))
    w_pct <- 100 * weights / sum(weights)

    text(1, top, p$title, font = 2, adj = 0, cex = 0.96, col = dark)
    text(76.5, top, "Wt", font = 2, adj = 1, cex = 0.84, col = grey)
    text(99, top, "d [95% CI]", font = 2, adj = 1, cex = 0.84, col = dark)
    segments(1, top - 2.0, 99, top - 2.0, col = "#BBC1C6")

    yy <- top - 4.8 - 3.3 * (0:6)
    ticks <- c(-1.5, -1.0, -0.5, 0.0, 0.5)
    axis_x <- function(x) 39 + 30 * (x - min(ticks)) / diff(range(ticks))

    for (tk in ticks) {
      segments(axis_x(tk), top - 2.5, axis_x(tk), min(yy) - 1.6,
               col = if (tk == 0) grey else light, lty = if (tk == 0) 2 else 1)
      if (p_idx == 3) {
        text(axis_x(tk), min(yy) - 3.3, if (tk == 0) "0" else fmt(tk), cex = 0.80, col = grey)
      }
    }

    for (i in 1:5) {
      d_i <- by_s[[i]]$d
      se_i <- by_s[[i]]$se
      lo_i <- d_i - 1.96 * se_i
      hi_i <- d_i + 1.96 * se_i
      col_i <- if (i <= 2) mid else grey
      text(1, yy[i], study_labels[i], adj = 0, cex = 0.78, col = dark)
      segments(axis_x(lo_i), yy[i], axis_x(hi_i), yy[i], lwd = 1.2, col = col_i)
      points(axis_x(d_i), yy[i], pch = if (i <= 2) 21 else 19, col = col_i, bg = "white",
             cex = 0.65 + 0.55 * (w_pct[i] / max(w_pct)), lwd = 1.2)
      text(76.5, yy[i], sprintf("%.1f%%", w_pct[i]), adj = 1, cex = 0.76, col = grey)
      text(99, yy[i], sprintf("%s [%s, %s]", fmt(d_i), fmt(lo_i), fmt(hi_i)), adj = 1, cex = 0.76, col = col_i)
    }

    segments(1, yy[5] - 1.65, 99, yy[5] - 1.65, col = "#D0D6DA", lty = 3)
    anc <- cell$anchor
    text(1, yy[6], "Pooled (workbook common-effect z)", adj = 0, cex = 0.78, col = grey, font = 3)
    segments(axis_x(anc$ci[[1]]), yy[6], axis_x(anc$ci[[2]]), yy[6], lwd = 1.5, col = grey)
    points(axis_x(anc$estimate), yy[6], pch = 23, col = grey, bg = "white", cex = 0.92, lwd = 1.3)
    text(76.5, yy[6], "100.0%", adj = 1, cex = 0.76, col = grey)
    text(99, yy[6], sprintf("%s [%s, %s]", fmt(anc$estimate), fmt(anc$ci[[1]]), fmt(anc$ci[[2]])),
         adj = 1, cex = 0.76, col = grey)

    alt <- cell$alternative
    text(1, yy[7], "Pooled (truncated Knapp–Hartung t(4))", adj = 0, cex = 0.78, col = dark, font = 2)
    segments(axis_x(alt$ci[[1]]), yy[7], axis_x(alt$ci[[2]]), yy[7], lwd = 2.0, col = dark)
    points(axis_x(alt$estimate), yy[7], pch = 18, col = dark, cex = 1.12)
    text(76.5, yy[7], "100.0%", adj = 1, cex = 0.76, col = dark, font = 2)
    text(99, yy[7], sprintf("%s [%s, %s]", fmt(alt$estimate), fmt(alt$ci[[1]]), fmt(alt$ci[[2]])),
         adj = 1, cex = 0.76, col = dark, font = 2)
  }
  text(50.5, 1.0, "Standardised mean difference (Cohen’s d; negative = lower effort in first-named arm)",
       adj = 0.5, cex = 0.81, col = grey)
}

# ---- Supplement Tables ----

.clean_words <- function(x) {
  x <- gsub("_", " ", as.character(x), fixed = TRUE)
  paste0(toupper(substr(x, 1, 1)), substr(x, 2, nchar(x)))
}

tbl_s_lock <- function() {
  rel <- .load_extras()$reg_release
  data.frame(
    Field = c("Registration tag", "Git commit", "Locked (UTC)", "GitHub release URL", "Plan SHA-256", "Checks SHA-256"),
    Value = c(
      lock_info("tag"),
      lock_info("commit"),
      lock_info("locked_at"),
      rel$url,
      lock_info("plan_sha256"),
      .b()$verdicts$lock$checks_sha256
    ),
    stringsAsFactors = FALSE
  )
}

tbl_s_hierarchy <- function() {
  data.frame(
    Priority = 1:6,
    `Condition (first match applies to core legs)` = c(
      "No eligible core leg, or every core leg infeasible",
      "At least one correction core leg classified as `does_not_hold`",
      "At least one equally defensible core leg classified as `does_not_hold`",
      "A correction core leg is `indeterminate`, or every core leg is `indeterminate`",
      "Any core leg other than `holds`, or any unresolved threat recorded",
      "Every core leg `holds` and no unresolved threats remain"
    ),
    `Claim label` = c("Untested", "Not supported", "Fragile", "Indeterminate", "Qualified", "Robust"),
    check.names = FALSE, stringsAsFactors = FALSE
  )
}

summary_scope_key <- function(k) unname(.summary_scope_keys()[k])

.summary_scope_keys <- function() {
  c(
    a = "Exclusion reasons are unreleased: the single sample flag cannot separate screening failures that precede assignment from manipulation-check and suspicion failures that follow it, so neither the analytic sample nor the all-rows sample is the randomised sample",
    b = "79 rows repeat another row in full and no participant key is released, so repeat participation cannot be told apart from coincident sparse records",
    c = "Effect size was judged against a fraction of this sample's own estimate, which is descriptive."
  )
}

tbl_s_summary <- function() {
  keys <- .summary_scope_keys()
  key_scope <- function(s) {
    s <- gsub(keys[["a"]], "Shared threat [a]", s, fixed = TRUE)
    s <- gsub(keys[["b"]], "Shared threat [b]", s, fixed = TRUE)
    s <- gsub(keys[["c"]], "Benchmark note [c].", s, fixed = TRUE)
    .code_snake(s)
  }
  .rows(.b()$verdicts$claims, function(x, n) {
    a <- x$axis_a
    n_unavail <- length(a$unavailable_source_records)
    repro <- paste0(a$Exact, " / ", a$computable, " exact")
    if (a$`Minor deviation` > 0) repro <- paste0(repro, ", ", a$`Minor deviation`, " minor")
    if (a$`Material discrepancy` > 0) repro <- paste0(repro, ", ", a$`Material discrepancy`, " material")
    if (n_unavail > 0) repro <- paste0(repro, " (+", n_unavail, " unavailable)")
    list(
      Claim = n,
      `Original claim` = x$text,
      Availability = .clean_words(x$availability),
      `Reproduced (translated code)` = repro,
      `Formal rating` = x$label,
      `Scope and unresolved threats` = key_scope(x$scope)
    )
  }, "No claims")
}

tbl_s_claims <- function() {
  j_page <- function(p) {
    p_int <- as.integer(p)
    paste0("p. ", p_int + 1889L, " (PDF p. ", p_int, ")")
  }
  .rows(.b()$plan$claims, function(x, n) {
    list(
      Claim = x$id,
      `Plain-language claim` = x$text,
      `Published location` = j_page(x$page),
      Availability = .clean_words(x$availability),
      `Combination logic` = x$logic
    )
  }, "No claims")
}

tbl_s_checks <- function() {
  .rows(.b()$plan$checks, function(x, n) {
    list(
      Check = x$id,
      Claims = paste(vapply(x$legs, function(l) l$claim, ""), collapse = ", "),
      `Threat tested` = .code_snake(x$threat),
      `Single declared change` = .code_snake(x$change),
      Standing = paste(unique(vapply(x$legs, function(l) .clean_words(l$standing), "")), collapse = "; "),
      `Estimand relation` = paste(unique(vapply(x$legs, function(l) .clean_words(l$estimand_relation), "")), collapse = "; "),
      Role = paste(unique(vapply(x$legs, function(l) .clean_words(l$role), "")), collapse = "; "),
      Blinding = .clean_words(if (is.null(x$blinding)) "outcome_blind" else x$blinding)
    )
  }, "No checks")
}

tbl_s_choices <- function() {
  .rows(.b()$verdicts$choices, function(x, n) {
    list(
      Choice = n,
      `Original choice` = .code_snake(x$statement),
      `Articulated alternative` = .code_snake(.choice_alt(n, x)),
      Claims = paste(unlist(x$claims), collapse = ", "),
      `Pre-result position` = x$provisional_position,
      `Final position` = x$position,
      `Methodological basis` = .code_snake(x$basis)
    )
  }, "No choices")
}

tbl_s_mapping <- function() {
  data.frame(
    `Original Stata 14.2 / Excel operation` = c(
      "Released `.dta` files, `if` filters, factor `i.` and `##`",
      "`reg y i.cond`",
      "`mixed y i.cond ‖ study:` and `estat df, method(residual)`",
      "`poisson`, `nbreg`, `mepoisson`, `menbreg`",
      "`khb reg z_ln_effort i.cond ‖ z_slope, disentangle`",
      "`margins` and `pwcompare, mcompare(bonferroni)`",
      "`ttest` (one-sample and Welch) and `prtest`",
      "Publisher Excel workbook (`tokens and ln_numbersearches`)",
      "Preserved author-code errors and omissions"
    ),
    `Pinned R 4.6.1 translation (analysis/01_anchor/)` = c(
      "`haven::read_dta()` preserving Stata widened floats, missing-sorts-high semantics on `study >=` filters, and control = 1 factor reference",
      "`stats::lm()` unweighted OLS with classical covariance and residual-df t inference",
      "`lme4::lmer(REML = FALSE)` Gaussian ML; joint observed Hessian via `numDeriv::hessian` (conditional boundary covariance when study variance = 0); normal z reference; residual df = N − rank",
      "`stats::glm(poisson)` and `MASS::glm.nb()` with observed Hessian; base R 7-point adaptive Gauss–Hermite quadrature (`lme4::GHrule` + `nlminb` / L-BFGS-B retry) for mixed count models",
      "Three complete-case equations; helper residual variance divided by N (matching Stata `sureg` default); first-order product variance; normal z reference (verified against public `khb` source)",
      "Counterfactual design averages with covariance propagation; Bonferroni linear-predictor contrasts preserved in logs while Figure 2 p-values come from unadjusted OLS contrasts",
      "Base R one-sample t test, unequal-variance Welch t test, and pooled two-sample proportion z test",
      "XML formula graph verified against cached cells (max error = 0, tolerance 1e-6); pooled two-group SD, Cohen's d, inverse-variance weights, literal 1.96 CI bounds, two-sided normal p",
      "Retained failing lines 232 & 241 (invalid `‖ study:` on `poisson`/`nbreg`), empty-sample `sktest` lines 303–304; added SI Table 25 work-outcomes composite t test omitted from do-file"
    ),
    check.names = FALSE, stringsAsFactors = FALSE
  )
}

.concordance_cause_map <- function() {
  vals <- .b()$concordance$values
  causes <- character(0)
  for (v in vals) {
    for (p in c("paper_vs_anchor", "paper_vs_recode", "anchor_vs_recode")) {
      cs <- v[[p]]$attribution$cause
      if (!is.null(cs) && nzchar(cs)) causes <- c(causes, cs)
    }
  }
  uniq <- unique(causes)
  setNames(paste0("K", seq_along(uniq)), uniq)
}

tbl_s_causes <- function() {
  cmap <- .concordance_cause_map()
  data.frame(
    Key = unname(cmap),
    `Attributed or unresolved cause` = .code_snake(names(cmap)),
    check.names = FALSE, stringsAsFactors = FALSE
  )
}

tbl_s_concordance <- function() {
  vals <- .b()$concordance$values
  cmap <- .concordance_cause_map()
  .rows(vals, function(x, n) {
    why <- function(pair) {
      if (isTRUE(x[[pair]]$unavailable)) "Source record unavailable" else x[[pair]]$label
    }
    short_pair <- function(pair) {
      if (isTRUE(x[[pair]]$unavailable)) "Unavailable"
      else if (identical(x[[pair]]$label, "Material discrepancy")) "Material"
      else if (identical(x[[pair]]$label, "Minor deviation")) "Minor"
      else x[[pair]]$label
    }
    cs <- unique(unlist(lapply(c("paper_vs_anchor", "paper_vs_recode", "anchor_vs_recode"),
                               function(p) x[[p]]$attribution$cause)))
    keys <- if (length(cs)) paste(unname(cmap[cs]), collapse = ", ") else "—"
    list(
      `Target ID` = paste0("`", n, "`"),
      Claim = x$original$claim,
      Printed = orig_val(n),
      Translated = .cell_value(x$reproduced$value),
      Recode = .cell_value(x$recode$value),
      `Vs. translated` = why("paper_vs_anchor"),
      `Vs. recode` = why("paper_vs_recode"),
      `Trans. vs. recode` = short_pair("anchor_vs_recode"),
      `Cause key` = keys
    )
  }, "No values")
}

.pretty_cell_name <- function(cell, check = NULL) {
  if (identical(check, "T1-07")) {
    m7 <- c(
      dis_ctrl = "Control > disadvantaged (A − 0.5)",
      adv_ctrl = "Control > advantaged (A − 0.5)",
      dis_adv = "Advantaged > disadvantaged (A − 0.5)"
    )
    if (cell %in% names(m7)) return(unname(m7[cell]))
  }
  m <- c(
    dis_ctrl = "Disadvantaged − control",
    adv_ctrl = "Advantaged − control",
    dis_adv = "Disadvantaged − advantaged",
    adv_tnie = "Advantaged vs. control (TNIE)",
    dis_tnie = "Disadvantaged vs. control (TNIE)",
    direct_difference = "Disadvantaged − advantaged direct",
    adv_interior = "Advantaged vs. control interior indirect",
    dis_interior = "Disadvantaged vs. control interior indirect",
    adv_slope_given_level = "Advantaged vs. control slope | level",
    dis_slope_given_level = "Disadvantaged vs. control slope | level"
  )
  if (cell %in% names(m)) unname(m[cell]) else .clean_words(cell)
}

.tier1_scale_label <- function(check) {
  m <- c(
    `T1-01` = "Cohen's d",
    `T1-02` = "Std. effort SD",
    `T1-03` = "Cohen's d",
    `T1-04` = "Std. effort SD",
    `T1-05` = "Std. effort SD (rebuilt)",
    `T1-06` = "Std. effort SD (rebuilt)",
    `T1-07` = "A − 0.5 (raw rank)",
    `T1-08` = "Within-study SD (rebuilt)"
  )
  unname(m[check])
}

tbl_s_tier1 <- function() {
  legs <- .b()$verdicts$checks
  do.call(rbind, lapply(names(legs), function(k) {
    leg <- legs[[k]]
    run <- .b()$tier1[[leg$check]]$cells
    do.call(rbind, lapply(names(leg$cells), function(cell) {
      cinfo <- leg$cells[[cell]]
      anc <- run[[cell]]$anchor
      alt <- run[[cell]]$alternative
      data.frame(
        Leg = k,
        Role = .clean_words(leg$role),
        Comparison = .pretty_cell_name(cell, leg$check),
        Scale = .tier1_scale_label(leg$check),
        `Rerun baseline [95% CI]` = paste(fmt_num(anc$estimate, 3L), fmt_ci(anc$ci, 3L)),
        `Alternative [95% CI]` = paste(fmt_num(alt$estimate, 3L), fmt_ci(alt$ci, 3L)),
        `Benchmark delta` = fmt_num(cinfo$margin, 3L),
        Route = .clean_words(cinfo$route),
        `Cell label` = paste0("`", cinfo$label, "`"),
        `Leg label` = paste0("`", leg$label, "`"),
        check.names = FALSE, stringsAsFactors = FALSE
      )
    }))
  }))
}

tbl_s_exclusions <- function() {
  ex <- t1_root("T1-03", "exclusions")
  arm_names <- c("Control", "Advantaged", "Disadvantaged")
  rows <- list()
  for (s in ex) {
    for (a in s$arms) {
      ex_mean <- if (is.null(a$mean_excluded) || is.na(a$mean_excluded)) "—" else fmt_num(a$mean_excluded, 2L)
      arm_chg <- if (is.null(a$change) || is.na(a$change)) "—" else fmt_signed(a$change, 3L)
      rows[[length(rows) + 1L]] <- data.frame(
        Study = paste("Study", s$study),
        Condition = arm_names[a$cond],
        `N assigned` = fmt_int(a$assigned),
        Analytic = fmt_int(a$used_before),
        Excluded = fmt_int(a$excluded),
        `Exclusion rate` = fmt_pct(a$exclusion_rate, 1L),
        `Fisher p` = if (a$cond == 1L) sub("^= ", "", fmt_p(s$fisher_p)) else "—",
        `Retained mean` = fmt_num(a$mean_retained, 2L),
        `Excluded mean` = ex_mean,
        `Restored mean` = fmt_num(a$mean_after, 2L),
        `Arm shift` = arm_chg,
        `Strict order (before / after)` = if (a$cond == 1L) paste(ifelse(s$strict_before, "Yes", "No"), "/", ifelse(s$strict_after, "Yes", "No")) else "—",
        check.names = FALSE, stringsAsFactors = FALSE
      )
    }
  }
  do.call(rbind, rows)
}

tbl_s_mediation_diag <- function() {
  t2 <- .b()$tier1[["T1-02"]]
  t4 <- .b()$tier1[["T1-04"]]
  t5 <- .b()$tier1[["T1-05"]]
  t6 <- .b()$tier1[["T1-06"]]
  s35 <- t5$steps[[5]]$contrasts
  n_med <- paste0("S2–5 (n = ", fmt_int(t2$n_rows), ")")
  n_s35 <- paste0("S3–5 (n = ", fmt_int(t2$real_effort$K$n_rows), ")")
  n_br  <- paste0("S2–5 complete (n = ", fmt_int(t5$n_rows), ")")
  n_st  <- paste0("S3–5 complete (n = ", fmt_int(t5$steps[[5]]$n_rows), ")")
  mk <- function(check, sample_txt, metric, est, ci, p_txt) {
    data.frame(
      Check = check,
      Sample = sample_txt,
      `Diagnostic quantity` = metric,
      Estimate = est,
      `95% interval` = ci,
      `Inference / note` = p_txt,
      check.names = FALSE, stringsAsFactors = FALSE
    )
  }
  do.call(rbind, list(
    mk("T1-02", n_med, "Interaction 2-df F test (condition × slope)", fmt_num(t2$interaction$test$F, 3L), "—",
       paste0("OLS F(", t2$interaction$test$df, ", ", t2$interaction$test$residual_df, "); p ", fmt_p(t2$interaction$test$p))),
    mk("T1-02", n_med, paste0("Advantaged vs. control TNIE (bootstrap, B = ", fmt_int(t2$bootstrap$requested), ")"),
       fmt_num(t2$interaction$effects$adv$TNIE$estimate, 3L),
       fmt_ci(t2$bootstrap$statistics$tnie_adv$ci, 3L),
       paste0("Stratified percentile (SD units); ", fmt_int(t2$bootstrap$failed), " failed")),
    mk("T1-02", n_med, paste0("Disadvantaged vs. control TNIE (bootstrap, B = ", fmt_int(t2$bootstrap$requested), ")"),
       fmt_num(t2$interaction$effects$dis$TNIE$estimate, 3L),
       fmt_ci(t2$bootstrap$statistics$tnie_dis$ci, 3L),
       paste0("Stratified percentile (SD units); ", fmt_int(t2$bootstrap$failed), " failed")),
    mk("T1-02", n_med, "Advantaged vs. control PNIE (control-arm slope)", fmt_num(t2$interaction$effects$adv$PNIE$estimate, 3L),
       fmt_ci(t2$interaction$effects$adv$PNIE$ci, 3L),
       paste0("Delta normal (SD units); p ", fmt_p(t2$interaction$effects$adv$PNIE$p))),
    mk("T1-02", n_med, "Advantaged vs. control mean natural indirect effect", fmt_num(t2$interaction$effects$adv$mean_indirect$estimate, 3L),
       fmt_ci(t2$interaction$effects$adv$mean_indirect$ci, 3L), "Delta normal; average of PNIE and TNIE"),
    mk("T1-02", n_med, "Disadvantaged vs. control PNIE (control-arm slope)", fmt_num(t2$interaction$effects$dis$PNIE$estimate, 3L),
       fmt_ci(t2$interaction$effects$dis$PNIE$ci, 3L),
       paste0("Delta normal (SD units); p ", fmt_p(t2$interaction$effects$dis$PNIE$p))),
    mk("T1-02", n_med, "Disadvantaged vs. control mean natural indirect effect", fmt_num(t2$interaction$effects$dis$mean_indirect$estimate, 3L),
       fmt_ci(t2$interaction$effects$dis$mean_indirect$ci, 3L), "Delta normal; average of PNIE and TNIE"),
    mk("T1-02", n_s35, "Real-effort subset advantaged vs. control TNIE",
       fmt_num(t2$real_effort$interaction$effects$adv$TNIE$estimate, 3L),
       fmt_ci(t2$real_effort$interaction$effects$adv$TNIE$ci, 3L),
       paste0("Delta normal (log-attempt SD); p ", fmt_p(t2$real_effort$interaction$effects$adv$TNIE$p))),
    mk("T1-02", n_s35, "Real-effort subset disadvantaged vs. control TNIE",
       fmt_num(t2$real_effort$interaction$effects$dis$TNIE$estimate, 3L),
       fmt_ci(t2$real_effort$interaction$effects$dis$TNIE$ci, 3L),
       paste0("Delta normal (log-attempt SD); p ", fmt_p(t2$real_effort$interaction$effects$dis$TNIE$p))),
    mk("T1-04", n_med, "Indirect-effect difference (dis − adv)", fmt_num(t4$indirect_difference$estimate, 3L),
       fmt_ci(t4$indirect_difference$ci, 3L), paste0("Delta normal (SD units); p ", fmt_p(t4$indirect_difference$p))),
    mk("T1-04", n_med, paste0("Advantaged mediated share (Fieller set, B = ", fmt_int(t4$bootstrap$requested), ")"),
       fmt_pct_val(t4$K$estimates$adv$percent, 1L),
       paste0("[", fmt_pct_val(t4$bootstrap$shares$adv$fieller$boundaries_pct[[1]], 1L), ", ",
              fmt_pct_val(t4$bootstrap$shares$adv$fieller$boundaries_pct[[2]], 1L), "]"),
       "Joint-bootstrap Fieller; bounded, overlaps 50%"),
    mk("T1-04", n_med, paste0("Disadvantaged mediated share (Fieller set, B = ", fmt_int(t4$bootstrap$requested), ")"),
       fmt_pct_val(t4$K$estimates$dis$percent, 1L),
       paste0("[", fmt_pct_val(t4$bootstrap$shares$dis$fieller$boundaries_pct[[1]], 1L), ", ",
              fmt_pct_val(t4$bootstrap$shares$dis$fieller$boundaries_pct[[2]], 1L), "]"),
       "Joint-bootstrap Fieller; bounded, overlaps 50%"),
    mk("T1-04", n_med, "Difference in mediated shares (dis − adv, pp)",
       fmt_num(t4$bootstrap$dis_minus_adv_percentage_points$estimate, 1L),
       fmt_ci(t4$bootstrap$dis_minus_adv_percentage_points$ci, 1L),
       paste0("Percentile; non-negative adv total draws: ", fmt_pct(t4$bootstrap$nonnegative_T_adv, 2L), " (<= 2.5%)")),
    mk("T1-05", n_med, "Shipped-score indirect, all rows: adv / dis vs. control",
       paste(fmt_num(t5$shipped_all$estimates$adv$I$estimate, 3L), "/", fmt_num(t5$shipped_all$estimates$dis$I$estimate, 3L)),
       paste(fmt_ci(t5$shipped_all$estimates$adv$I$ci, 3L), "/", fmt_ci(t5$shipped_all$estimates$dis$I$ci, 3L)),
       "Delta normal (SD units); Anchor K reference"),
    mk("T1-05", n_br, "Shipped-score indirect, complete bridge: adv / dis vs. control",
       paste(fmt_num(t5$shipped_bridge$estimates$adv$I$estimate, 3L), "/", fmt_num(t5$shipped_bridge$estimates$dis$I$estimate, 3L)),
       paste(fmt_ci(t5$shipped_bridge$estimates$adv$I$ci, 3L), "/", fmt_ci(t5$shipped_bridge$estimates$dis$I$ci, 3L)),
       "Delta normal (SD units); close to all-rows fit"),
    mk("T1-05", n_st, "Step 1 increment vs. control (much lower → lower): adv / dis",
       paste(fmt_signed(s35[[1]]$effects$adv_ctrl$estimate, 2L), "/", fmt_signed(s35[[1]]$effects$dis_ctrl$estimate, 2L)),
       paste(fmt_ci(s35[[1]]$effects$adv_ctrl$ci, 2L), "/", fmt_ci(s35[[1]]$effects$dis_ctrl$ci, 2L)),
       "OLS t (pp difference vs. control; endpoint)"),
    mk("T1-05", n_st, "Step 2 increment vs. control (lower → same): adv / dis",
       paste(fmt_signed(s35[[2]]$effects$adv_ctrl$estimate, 2L), "/", fmt_signed(s35[[2]]$effects$dis_ctrl$estimate, 2L)),
       paste(fmt_ci(s35[[2]]$effects$adv_ctrl$ci, 2L), "/", fmt_ci(s35[[2]]$effects$dis_ctrl$ci, 2L)),
       "OLS t (pp difference vs. control; interior)"),
    mk("T1-05", n_st, "Step 3 increment vs. control (same → higher): adv / dis",
       paste(fmt_signed(s35[[3]]$effects$adv_ctrl$estimate, 2L), "/", fmt_signed(s35[[3]]$effects$dis_ctrl$estimate, 2L)),
       paste(fmt_ci(s35[[3]]$effects$adv_ctrl$ci, 2L), "/", fmt_ci(s35[[3]]$effects$dis_ctrl$ci, 2L)),
       "OLS t (pp difference vs. control; interior)"),
    mk("T1-05", n_st, "Step 4 increment vs. control (higher → much higher): adv / dis",
       paste(fmt_signed(s35[[4]]$effects$adv_ctrl$estimate, 2L), "/", fmt_signed(s35[[4]]$effects$dis_ctrl$estimate, 2L)),
       paste(fmt_ci(s35[[4]]$effects$adv_ctrl$ci, 2L), "/", fmt_ci(s35[[4]]$effects$dis_ctrl$ci, 2L)),
       "OLS t (pp difference vs. control; endpoint)"),
    mk("T1-06", n_med, "Shipped-score single-mediator reference: adv / dis vs. control",
       paste(fmt_num(t6$shipped$estimates$adv$I$estimate, 3L), "/", fmt_num(t6$shipped$estimates$dis$I$estimate, 3L)),
       paste(fmt_ci(t6$shipped$estimates$adv$I$ci, 3L), "/", fmt_ci(t6$shipped$estimates$dis$I$ci, 3L)),
       "Delta normal (shipped z-fields)"),
    mk("T1-06", n_med, "Reward-level indirect effect (rebuilt): adv / dis vs. control",
       paste(fmt_signed(t6$effects$adv$level$estimate, 3L), "/", fmt_signed(t6$effects$dis$level$estimate, 3L)),
       paste(fmt_ci(t6$effects$adv$level$ci, 3L), "/", fmt_ci(t6$effects$dis$level$ci, 3L)),
       paste0("Delta normal (SD units); p ", fmt_p(t6$effects$adv$level$p), " / ", fmt_p(t6$effects$dis$level$p))),
    mk("T1-06", n_med, paste0("Slope indirect (bootstrap, B = ", fmt_int(t6$bootstrap$requested), "): adv / dis"),
       paste(fmt_num(t6$cells$adv_slope_given_level$alternative$estimate, 3L), "/", fmt_num(t6$cells$dis_slope_given_level$alternative$estimate, 3L)),
       paste(fmt_ci(t6$bootstrap$statistics$slope_adv$ci, 3L), "/", fmt_ci(t6$bootstrap$statistics$slope_dis$ci, 3L)),
       paste0("Stratified percentile (rebuilt SD); ", fmt_int(t6$bootstrap$failed), " failed")),
    mk("T1-06", n_med, paste0("Level indirect (bootstrap, B = ", fmt_int(t6$bootstrap$requested), "): adv / dis"),
       paste(fmt_signed(t6$effects$adv$level$estimate, 3L), "/", fmt_signed(t6$effects$dis$level$estimate, 3L)),
       paste(fmt_ci(t6$bootstrap$statistics$level_adv$ci, 3L), "/", fmt_ci(t6$bootstrap$statistics$level_dis$ci, 3L)),
       paste0("Stratified percentile (rebuilt SD); ", fmt_int(t6$bootstrap$failed), " failed")),
    mk("T1-06", n_med, "Mediator correlation r(slope, level) [rebuilt]", fmt_num(t6$correlations$overall, 3L), "—",
       paste0("Within-arm r: ", fmt_num(t6$correlations$ctrl, 2L), " (ctrl), ", fmt_num(t6$correlations$adv, 2L), " (adv), ", fmt_num(t6$correlations$dis, 2L), " (dis); all |r| < 0.95")),
    mk("T1-06", n_med, "Confounding threshold ρ* (linear ACME = 0)", fmt_num(t6$rho_star, 3L), "—",
       "Rebuilt-anchor residual correlation (descriptive only)")
  ))
}

tbl_s_meta_rank_secondary <- function() {
  t1 <- .b()$tier1[["T1-01"]]$cells
  t7 <- .b()$tier1[["T1-07"]]$cells
  mk <- function(check, spec, dis_c, adv_c, dis_a, note_txt) {
    data.frame(
      Check = check,
      Specification = spec,
      `Disadvantaged vs. control` = dis_c,
      `Advantaged vs. control` = adv_c,
      `Disadvantaged vs. advantaged` = dis_a,
      Note = note_txt,
      check.names = FALSE, stringsAsFactors = FALSE
    )
  }
  fmt_reml <- function(x) {
    paste0(fmt_num(x$estimate, 2L), " ", fmt_ci(x$ci, 2L),
           "; τ²=", fmt_num(x$tau2, 3L), ", I²=", fmt_pct_val(x$I2, 1L),
           ", PI ", fmt_ci(x$prediction_interval, 2L))
  }
  fmt_a <- function(x) paste0(fmt_num(x$estimate, 3L), " ", fmt_ci(x$ci, 3L), ", p ", fmt_p(x$p_against_half))
  do.call(rbind, list(
    mk("T1-01", "Inverse-variance EE (z, metafor)",
       .fmt_est_ci_p(t1$dis_ctrl$reported$EE),
       .fmt_est_ci_p(t1$adv_ctrl$reported$EE),
       .fmt_est_ci_p(t1$dis_adv$reported$EE),
       "Cohen's d; matches workbook weighting"),
    mk("T1-01", "Untruncated Knapp–Hartung (t4)",
       .fmt_est_ci_p(t1$dis_ctrl$reported$untruncated),
       .fmt_est_ci_p(t1$adv_ctrl$reported$untruncated),
       .fmt_est_ci_p(t1$dis_adv$reported$untruncated),
       paste0("Cohen's d; Q = ", fmt_num(t1$dis_ctrl$reported$Q), " / ",
              fmt_num(t1$adv_ctrl$reported$Q), " / ", fmt_num(t1$dis_adv$reported$Q))),
    mk("T1-01", "REML random effects (knha, t4)",
       fmt_reml(t1$dis_ctrl$reported$REML),
       fmt_reml(t1$adv_ctrl$reported$REML),
       fmt_reml(t1$dis_adv$reported$REML),
       "Cohen's d with 95% prediction interval (PI)"),
    mk("T1-01", paste0("Studies 3–5 real-effort subset (z, n = ", fmt_int(n_s35_analytic()), ")"),
       .fmt_est_ci_p(t1$dis_ctrl$reported$real_effort),
       .fmt_est_ci_p(t1$adv_ctrl$reported$real_effort),
       .fmt_est_ci_p(t1$dis_adv$reported$real_effort),
       "Cohen's d on log searches alone"),
    mk("T1-07", "Rank superiority A, truncated KH (t4)",
       fmt_a(t7$dis_ctrl$reported$A_kh),
       fmt_a(t7$adv_ctrl$reported$A_kh),
       fmt_a(t7$dis_adv$reported$A_kh),
       "A > 0.50 favours reference arm (ctrl / ctrl / adv)"),
    mk("T1-07", "Normal d-equivalent (√2 Φ⁻¹(A))",
       fmt_num(t7$dis_ctrl$reported$d_equivalent_reference_minus_focal, 3L),
       fmt_num(t7$adv_ctrl$reported$d_equivalent_reference_minus_focal, 3L),
       fmt_num(t7$dis_adv$reported$d_equivalent_reference_minus_focal, 3L),
       "Reference minus focal (positive = ref higher)")
  ))
}

tbl_s_output <- function() {
  t8 <- .b()$tier1[["T1-08"]]
  mk <- function(model_lbl, outcome, dis_c, adv_c, dis_a) {
    data.frame(
      Model = model_lbl,
      Outcome = outcome,
      `Disadvantaged − control` = .fmt_est_ci_p(dis_c),
      `Advantaged − control` = .fmt_est_ci_p(adv_c),
      `Disadvantaged − advantaged` = .fmt_est_ci_p(dis_a),
      check.names = FALSE, stringsAsFactors = FALSE
    )
  }
  do.call(rbind, list(
    mk("Mixed ML (within-study SD, shipped)", "Total attempts",
       t8$shipped_attempts$effects$dis_ctrl, t8$shipped_attempts$effects$adv_ctrl, t8$shipped_attempts$effects$dis_adv),
    mk("Mixed ML (within-study SD, rebuilt)", "Total attempts",
       t8$primary$attempts$effects$dis_ctrl, t8$primary$attempts$effects$adv_ctrl, t8$primary$attempts$effects$dis_adv),
    mk("Mixed ML (within-study SD, rebuilt)", "Correct searches",
       t8$primary$correct$effects$dis_ctrl, t8$primary$correct$effects$adv_ctrl, t8$primary$correct$effects$dis_adv),
    mk("Mixed ML (unstandardised count)", "Total attempts",
       t8$raw$attempts$effects$dis_ctrl, t8$raw$attempts$effects$adv_ctrl, t8$raw$attempts$effects$dis_adv),
    mk("Mixed ML (unstandardised count)", "Correct searches",
       t8$raw$correct$effects$dis_ctrl, t8$raw$correct$effects$adv_ctrl, t8$raw$correct$effects$dis_adv),
    mk("Negative binomial (study FE, log link)", "Total attempts",
       t8$negative_binomial$attempts$effects$dis_ctrl, t8$negative_binomial$attempts$effects$adv_ctrl, t8$negative_binomial$attempts$effects$dis_adv),
    mk("Negative binomial (study FE, log link)", "Correct searches",
       t8$negative_binomial$correct$effects$dis_ctrl, t8$negative_binomial$correct$effects$adv_ctrl, t8$negative_binomial$correct$effects$dis_adv),
    mk(paste0("Study 3 OLS (within-study SD, n = ", fmt_int(study_row_flow(3, "figure_2")), ")"), "Correct searches",
       t8$per_study[[1]]$correct$dis_ctrl, t8$per_study[[1]]$correct$adv_ctrl, t8$per_study[[1]]$correct$dis_adv),
    mk(paste0("Study 4 OLS (within-study SD, n = ", fmt_int(study_row_flow(4, "figure_2")), ")"), "Correct searches",
       t8$per_study[[2]]$correct$dis_ctrl, t8$per_study[[2]]$correct$adv_ctrl, t8$per_study[[2]]$correct$dis_adv),
    mk(paste0("Study 5 OLS (within-study SD, n = ", fmt_int(study_row_flow(5, "figure_2")), ")"), "Correct searches",
       t8$per_study[[3]]$correct$dis_ctrl, t8$per_study[[3]]$correct$adv_ctrl, t8$per_study[[3]]$correct$dis_adv)
  ))
}

tbl_s_accuracy <- function() {
  acc <- t1_root("T1-08", "accuracy")
  get_acc <- function(st, co) {
    hit <- Filter(function(x) x$study == st && x$cond == co, acc)[[1]]
    fmt_pct(hit$percent, 1L)
  }
  data.frame(
    Study = c(
      paste0("Study 3 (students, n = ", fmt_int(study_row_flow(3, "figure_2")), ")"),
      paste0("Study 4 (Mechanical Turk, n = ", fmt_int(study_row_flow(4, "figure_2")), ")"),
      paste0("Study 5 (Mechanical Turk, n = ", fmt_int(study_row_flow(5, "figure_2")), ")")
    ),
    Control = c(get_acc(3, 1), get_acc(4, 1), get_acc(5, 1)),
    Advantaged = c(get_acc(3, 2), get_acc(4, 2), get_acc(5, 2)),
    Disadvantaged = c(get_acc(3, 3), get_acc(4, 3), get_acc(5, 3)),
    check.names = FALSE, stringsAsFactors = FALSE
  )
}

tbl_s_tier2 <- function() {
  t2 <- .b()$tier2
  status_map <- c(
    `T2-01` = "Resolved (retrospective)",
    `T2-02` = "Partially unresolved (retrospective)",
    `T2-03` = "No material shift (retrospective)"
  )
  .rows(t2, function(x, n) {
    st <- if (n %in% names(status_map)) unname(status_map[n]) else paste0(.clean_words(x$status), " (retrospective)")
    list(
      Ticket = n,
      Trigger = x$trigger,
      Question = x$question,
      Outcome = st,
      `Retrospective finding` = x$finding
    )
  }, "None")
}

tbl_s_postlock <- function() {
  arith <- fmt_pct_val(t2_val("T2-02", "arithmetic_pct", "estimate"), 2L)
  geom <- fmt_pct_val(t2_val("T2-02", "geometric_pct", "estimate"), 2L)
  stim <- orig_val("p5_s6_stim_pct")
  fig3n <- orig_val("fig3_n")
  s35df <- orig_val("p4_med_s35_slope_df")
  data.frame(
    Candidate = paste0("PX-", sprintf("%02d", 1:10)),
    Topic = c(
      "Condition-specific exclusion denominators and timing",
      paste0("Incompatible mediation N (", fig3n, ") and slope df (", s35df, ")"),
      paste0("Unidentified Study 4 calculation for ", stim, " Study 6 stimulus"),
      "Claim that Study 6 managers lacked prior discriminatory attitudes",
      "Claim that Study 6 demonstrated a self-fulfilling prophecy",
      "Observational mediation causal attribution and unmeasured stress",
      "Study 4 SI Table 9a Poisson vs. NB2 standard errors and p-values",
      "Incompatible descriptions of random effects and standardisation in mediation",
      "Omission of preregistered correct-search counts",
      "Cross-scale AIC/BIC ranking without documented common-scale adjustment"
    ),
    `Post-lock disposition` = c(
      "Observable worker flow covered in T1-03; pre-assignment logs and excluded managers unavailable",
      "Estimation samples and residual df reconciled in T2-01 and translated rerun",
      paste0("Tested retrospectively in T2-02 (neither arithmetic ", arith, " nor geometric ", geom, " recovers ", stim, ")"),
      "Untestable from released data; logged as unresolved threat on C4",
      "Untestable from released data; logged as unresolved threat on C4",
      "Untestable from released data; residual sensitivity ρ* reported in T1-06",
      "Tested retrospectively in T2-02 (SEs match opposite columns while Wald p-values match own)",
      "Model conventions and scoring reconciled in T2-01",
      "Tested in registered check T1-08 (outcome-blind from paper and SI)",
      "Recorded under choice B7; transformation invariance tested in T1-07"
    ),
    check.names = FALSE, stringsAsFactors = FALSE
  )
}

tbl_s_origin <- function() {
  .rows(.b()$plan$checks, function(x, n) {
    list(
      Check = x$id,
      `Proposed in` = paste(vapply(unlist(x$origin), .memo_author, ""), collapse = "; "),
      `Blinding status` = .clean_words(if (is.null(x$blinding)) "outcome_blind" else x$blinding)
    )
  }, "No checks")
}

tbl_s_considered_clean <- function() {
  .rows(.b()$plan$considered_not_run, function(x, n) {
    list(Proposal = .code_snake(x$proposal), `Reason not run` = .code_snake(x$reason))
  }, "None")
}

tbl_s_dissent_clean <- function() {
  .rows(.b()$plan$dissent, function(x, n) {
    if (is.list(x)) list(Disagreement = .code_snake(x$point), Resolution = .code_snake(x$resolution))
    else list(Disagreement = .code_snake(x), Resolution = "")
  }, "None recorded")
}

tbl_s_models_status <- function() {
  models <- .b()$state$models
  stages <- .b()$state$stages
  role_order <- c(
    "coordinator", "1A", "1B", "2A-design", "2A-data", "2A-inference",
    "reviscope-reviewer", "reviscope-verifier", "2B", "2C",
    "3A", "3B", "4A", "4B", "5", "6A", "6B", "6C", "6D", "6E", "6F", "7"
  )
  ordered_names <- c(intersect(role_order, names(models)), setdiff(names(models), role_order))
  models <- models[ordered_names]
  role_stage <- c(
    coordinator = "S6", `1A` = "S1", `1B` = "S1",
    `2A-design` = "S2", `2A-data` = "S2", `2A-inference` = "S2", `2B` = "S2", `2C` = "S2",
    `reviscope-reviewer` = "S2", `reviscope-verifier` = "S2",
    `3A` = "S3", `3B` = "S3", `4A` = "S4", `4B` = "S4", `5` = "S5",
    `6A` = "S6", `6B` = "S6", `6C` = "S6", `6D` = "S6", `6E` = "S6", `6F` = "S6", `7` = "S7"
  )
  s6_artifacts <- c(
    `6A` = "../review/editorial/stage1_editorial.md",
    `6B` = "../review/editorial/round1_review.md",
    `6C` = "../review/editorial/round1_disposition.md",
    `6D` = "../review/editorial/round2_editorial.md",
    `6E` = "../review/editorial/round2_disposition.md",
    `6F` = "../review/editorial/final_gate.md"
  )
  pretty_status <- function(role) {
    if (identical(role, "coordinator")) return("Active (orchestration)")
    if (identical(role, "7")) return(if (file.exists("../review/final_audit.md")) "Completed" else "Scheduled (downstream)")
    st_key <- unname(role_stage[role])
    if (is.na(st_key)) return("Completed")
    st <- stages[[st_key]]$status
    if (identical(st, "completed")) return("Completed")
    if (identical(st_key, "S6") && identical(st, "in_progress")) {
      art <- unname(s6_artifacts[role])
      if (!is.na(art) && file.exists(art)) return("Completed")
      if (identical(role, "6A")) return("Active (current substage)")
      return("Scheduled (downstream)")
    }
    if (identical(st, "in_progress")) "Active (current stage)" else "Scheduled (downstream)"
  }
  .rows(models, function(x, n) {
    contrib <- unname(.credit_map[n])
    if (is.na(contrib)) contrib <- paste("Pipeline role:", n)
    eff <- paste(unlist(x$options), collapse = ", ")
    list(
      Role = n,
      Provider = x$provider,
      Model = x$model,
      Effort = eff,
      `Stage status` = pretty_status(n),
      `CRediT contribution` = contrib
    )
  }, "None recorded")
}

tbl_s_packages_core <- function() {
  pkgs <- .b()$packages$packages
  keep <- c("haven", "readxl", "metafor", "lme4", "glmmTMB", "MASS", "numDeriv", "jsonlite", "dplyr", "knitr", "yaml")
  rows <- lapply(keep, function(k) {
    hit <- Filter(function(x) identical(x$name, k), pkgs)
    ver <- if (length(hit)) hit[[1]]$version else as.character(utils::packageVersion(k))
    data.frame(Package = k, Version = ver, stringsAsFactors = FALSE)
  })
  do.call(rbind, rows)
}
