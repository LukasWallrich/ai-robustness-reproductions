# Saved-result lookups and APA formatting for version 1.0 studies (rubrics/result_contract.md).
# The report reads saved files only and never fits a model. Any missing ID or field stops the render.
.repro_state <- new.env(parent = emptyenv())

load_repro_bundle <- function(study_root = "..") {
  .repro_state$bundle <- NULL
  at <- function(...) file.path(study_root, ...)
  json <- function(path) {
    if (!file.exists(path)) stop("Missing input ", path, call. = FALSE)
    jsonlite::read_json(path, simplifyVector = FALSE)
  }
  records <- function(folder) {
    paths <- list.files(at("results", folder), pattern = "\\.json$", full.names = TRUE)
    rows <- lapply(paths, json)
    ids <- vapply(rows, function(x) if (is.null(x$id)) "" else x$id, character(1))
    if (any(ids != tools::file_path_sans_ext(basename(paths))) || anyDuplicated(ids))
      stop("Result ids in ", folder, " must be unique and equal their file names", call. = FALSE)
    setNames(rows, ids)
  }
  path <- at("intake", "original_values.yaml")
  if (!file.exists(path)) stop("Missing input ", path, call. = FALSE)
  keep <- list(int = identity, `int#oct` = identity, `int#hex` = identity, `float#fix` = identity, `float#exp` = identity)
  bundle <- list(
    study_root = study_root,
    original_values = yaml::read_yaml(path, handlers = keep)$values,
    anchor_full = json(at("results", "repro_anchor.json")),
    recode_full = json(at("results", "repro_recode.json")),
    anchor = json(at("results", "repro_anchor.json"))$values,
    recode = json(at("results", "repro_recode.json"))$values,
    concordance = json(at("results", "concordance.json")),
    verdicts = json(at("results", "verdicts.json")),
    plan = json(at("protocol", "checks.json")),
    state = json(at("state", "pipeline.json")),
    packages = json(at("env", "packages.json")),
    memo_map = if (file.exists(at("protocol", "proposals", "memo_map.json"))) json(at("protocol", "proposals", "memo_map.json")) else NULL,
    reviscope = if (file.exists(at("provenance", "reviscope.json"))) json(at("provenance", "reviscope.json")) else NULL,
    release = if (file.exists(at("protocol", "registration_release.json"))) json(at("protocol", "registration_release.json")) else NULL,
    tier1 = records("tier1"), tier2 = records("tier2"))
  if (!identical(bundle$verdicts$contract, "1.0")) stop("results/verdicts.json is not a version 1.0 ledger", call. = FALSE)
  .repro_state$bundle <- bundle
  invisible(bundle)
}

.b <- function() {
  if (is.null(.repro_state$bundle)) stop("Call load_repro_bundle(study_root) first", call. = FALSE)
  .repro_state$bundle
}

# Walk names through a nested list; never return NULL silently.
.dig <- function(node, ..., what = "value") {
  keys <- list(...)
  for (key in keys) {
    if (!is.list(node) || (is.numeric(key) && (key < 1 || key > length(node))) || is.null(node[[key]]))
      stop("Missing ", what, ": ", paste(unlist(keys), collapse = " > "), call. = FALSE)
    node <- node[[key]]
  }
  node
}

# ---- Lookups ----
orig_val <- function(id, field = "value") {
  out <- .dig(.b()$original_values, id, field, what = "original value")
  if (is.character(out) && grepl("^-[0-9.]", out)) sub("^-", "−", out) else out
}
anchor_val <- function(id, field = "value") .dig(.b()$anchor, id, field, what = "anchor value")
recode_val <- function(id, field = "value") .dig(.b()$recode, id, field, what = "recode value")
anchor_diag <- function(...) .dig(.b()$anchor_full, "diagnostics", ..., what = "anchor diagnostic")
t1_val <- function(check, ...) .dig(.b()$tier1, check, "cells", ..., what = "Tier 1 result")
t1_diag <- function(check, ...) .dig(.b()$tier1, check, "diagnostics", ..., what = "Tier 1 diagnostic")
t1_meta <- function(check, ...) .dig(.b()$tier1, check, ..., what = "Tier 1 field")
t2_val <- function(ticket, ...) .dig(.b()$tier2, ticket, ..., what = "Tier 2 result")
reviscope_val <- function(...) .dig(.b()$reviscope, ..., what = "ReviScope field")
model_for <- function(role) .dig(.b()$state$models, role, "model", what = "model")
release_url <- function() if (!is.null(.b()$release$url)) .b()$release$url else "—"
t1_status <- function(check, cell) t1_val(check, cell, "evidence_status")
claim_ids <- function() names(.b()$verdicts$claims)
claim_field <- function(id, ...) .dig(.b()$verdicts$claims, id, ..., what = "claim field")
check_field <- function(id, ...) .dig(.b()$verdicts$checks, id, ..., what = "check field")
choice_position <- function(id) .dig(.b()$verdicts$choices, id, "position", what = "choice")
verdict_label <- function(id) {
  for (group in c("claims", "checks")) {
    label <- .b()$verdicts[[group]][[id]]$label
    if (!is.null(label)) return(label)
  }
  stop("Missing verdict label for ", id, call. = FALSE)
}
# What the claim withstood. Print it wherever a claim label appears without its table.
verdict_scope <- function(id) claim_field(id, "scope")
lock_info <- function(field = c("tag", "commit", "locked_at", "plan_sha256")) {
  .dig(.b()$verdicts$lock, match.arg(field), what = "lock field")
}
n_checks <- function() length(.b()$plan$checks)
n_tier2 <- function() length(.b()$tier2)
repro_count <- function(label = "computable", pair = "paper_vs_anchor")
  .dig(.b()$concordance$summary, pair, label, what = "concordance count")
repro_unavailable <- function(pair = "paper_vs_anchor")
  length(.b()$concordance$summary[[pair]]$unavailable_source_records)
anchor_mode <- function() {
  m <- .b()$concordance$anchor_mode
  if (is.null(m)) "native" else m
}
repro_scope <- function() {
  s <- .b()$verdicts$reproduction_scope
  if (is.null(s)) "full" else s
}
.printed_decimals <- function(orig) {
  if (!is.null(orig$decimals)) return(as.integer(orig$decimals))
  val <- gsub("[^0-9.-]", "", sub("−", "-", as.character(orig$value)))
  if (grepl("\\.", val)) nchar(sub("^[^.]*\\.", "", val)) else 0L
}
repro_exact_printed <- function(pair = "paper_vs_anchor") {
  vals <- .b()$concordance$values
  sum(vapply(vals, function(x) {
    row <- x[[pair]]
    if (is.null(row) || !identical(row$label, "Exact")) return(FALSE)
    if (is.null(row$difference)) return(TRUE)
    d <- .printed_decimals(x$original)
    as.numeric(row$difference) <= 0.5 * 10^(-d) + 1e-12
  }, logical(1)))
}
repro_exact_mcse <- function(pair = "paper_vs_anchor")
  as.integer(repro_count("Exact", pair) - repro_exact_printed(pair))
repro_numerical_exact <- function(pair = "paper_vs_anchor") {
  ns <- .b()$concordance$numerical_summary[[pair]]
  if (!is.null(ns) && !is.null(ns$numerical_exact_tolerance)) return(as.integer(ns$numerical_exact_tolerance))
  as.integer(repro_count("Exact", pair))
}
repro_numerical_printed <- function(pair = "paper_vs_anchor") {
  ns <- .b()$concordance$numerical_summary[[pair]]
  if (!is.null(ns) && !is.null(ns$numerical_exact_printed)) return(as.integer(ns$numerical_exact_printed))
  as.integer(repro_exact_printed(pair))
}
repro_diagnostic_flagged <- function(pair = "paper_vs_anchor") {
  ns <- .b()$concordance$numerical_summary[[pair]]
  if (!is.null(ns) && !is.null(ns$diagnostic_flagged)) return(as.integer(ns$diagnostic_flagged))
  0L
}
repro_diagnostic_flagged_matching <- function(pair = "paper_vs_anchor") {
  ns <- .b()$concordance$numerical_summary[[pair]]
  if (!is.null(ns) && !is.null(ns$diagnostic_flagged_matching_numerical)) return(as.integer(ns$diagnostic_flagged_matching_numerical))
  0L
}

# ---- Formatting ----
.repro_number <- function(value) {
  n <- suppressWarnings(as.numeric(value))
  if (is.logical(value) || length(n) != 1L || !is.finite(n)) stop("Expected one finite number", call. = FALSE)
  n
}

fmt_num <- function(value, digits = 2L) {
  if (length(digits) != 1L || !is.finite(digits) || digits < 0 || digits != trunc(digits))
    stop("digits must be a nonnegative integer", call. = FALSE)
  out <- formatC(.repro_number(value), format = "f", digits = digits, decimal.mark = ".")
  if (as.numeric(out) == 0) sub("^-", "", out) else sub("^-", "−", out)
}

fmt_est_ci <- function(estimate, lo, hi = NULL, digits = 2L, level = 95) {
  if (is.null(hi) && length(lo) == 2L) {
    hi <- lo[[2L]]
    lo <- lo[[1L]]
  }
  if (.repro_number(lo) > .repro_number(hi) || level <= 0 || level >= 100)
    stop("Invalid interval or confidence level", call. = FALSE)
  paste0(fmt_num(estimate, digits), ", ", level, "% CI [", fmt_num(lo, digits), ", ", fmt_num(hi, digits), "]")
}

fmt_p <- function(p) {
  p <- .repro_number(p)
  if (p < 0 || p > 1) stop("p must lie in [0, 1]", call. = FALSE)
  if (p < .001) "< .001" else paste0("= ", sub("^0", "", fmt_num(p, 3L)))
}

fmt_bf <- function(bf10, digits = 2L) {
  if (.repro_number(bf10) < 0) stop("BF10 must be nonnegative", call. = FALSE)
  paste0("BF₁₀ = ", fmt_num(bf10, digits))
}

fmt_int <- function(value) formatC(round(.repro_number(value)), format = "d", big.mark = ",")
fmt_pct <- function(proportion, digits = 1L) paste0(fmt_num(100 * .repro_number(proportion), digits), "%")
fmt_ci <- function(ci, digits = 2L) {
  ci <- unlist(ci)
  if (length(ci) != 2L || .repro_number(ci[[1]]) > .repro_number(ci[[2]])) stop("Expected ordered [lower, upper]", call. = FALSE)
  paste0("[", fmt_num(ci[[1]], digits), ", ", fmt_num(ci[[2]], digits), "]")
}

# ---- Tables (data frames; print with show_table) ----
show_table <- function(x, align = "l") {
  x[] <- lapply(x, function(v) gsub("[\r\n]+", " ", as.character(v)))
  knitr::kable(x, format = "pipe", row.names = FALSE, align = align)
}
.rows <- function(items, f, empty) {
  if (!length(items)) return(setNames(data.frame(empty), "Entry"))
  do.call(rbind, lapply(seq_along(items), function(i) as.data.frame(f(items[[i]], names(items)[i]), check.names = FALSE, stringsAsFactors = FALSE)))
}
.words <- function(x) gsub("_", " ", x, fixed = TRUE)
.page <- function(x) paste0("p. ", paste(unlist(x), collapse = ", "))

tbl_lock <- function() {
  fields <- c("Tag", "Commit", "Locked (UTC)", "Plan digest", "Checks digest")
  vals <- c(vapply(c("tag", "commit", "locked_at", "plan_sha256"), lock_info, ""),
            .dig(.b()$verdicts$lock, "checks_sha256", what = "lock field"))
  if (!is.null(.b()$release$url)) {
    fields <- c(fields, "GitHub release")
    vals <- c(vals, .b()$release$url)
  }
  data.frame(Field = fields, Value = vals, stringsAsFactors = FALSE)
}

tbl_claims <- function() {
  sec <- lapply(.b()$plan$secondary_claims, function(x)
    list(id = x$id, quote = x$quote, text = x$text, page = x$page, logic = "Secondary claim; diagnostic only, no verdict"))
  .rows(c(.b()$plan$claims, sec), function(x, n)
    list(Claim = x$id, `Verbatim source quote` = paste0("“", x$quote, "”"),
         `Operationalised claim` = x$text, `Location` = .page(x$page), `How its parts combine` = x$logic), "No claims")
}

tbl_checks <- function() .rows(.b()$plan$checks, function(x, n)
  list(Check = x$id, `Claims` = paste(vapply(x$legs, function(l) l$claim, ""), collapse = ", "), `Threat` = x$threat, `Change` = x$change,
       `Standing` = paste(unique(.words(vapply(x$legs, function(l) l$standing, ""))), collapse = "; "),
       `Estimand` = paste(unique(.words(vapply(x$legs, function(l) l$estimand_relation, ""))), collapse = "; "),
       `Blinding` = .words(if (is.null(x$blinding)) "outcome_blind" else x$blinding)),
  "No eligible check was registered.")

.plain_plan_map <- list(
  `T1-01` = list(
    name = "Block order",
    assumption = "Omitting counterbalanced block order does not distort the speed advantage or AUDIT slope.",
    change = "Add block order to both models: weight the two orders equally for the target contrast and include order as a covariate in the AUDIT regression."
  ),
  `T1-02` = list(
    name = "Robust regression",
    assumption = "High-leverage or extreme observations do not drive the linear AUDIT slope.",
    change = "Replace ordinary least squares with MM-type robust regression."
  ),
  `T1-03` = list(
    name = "Outliers and medians",
    assumption = "Replacing extreme participant means and averaging trials do not drive either effect.",
    change = "Restore verified replaced participant means; inspect trial-level medians as a diagnostic."
  ),
  `T1-04` = list(
    name = "Craving and motives adjustment",
    assumption = "The unadjusted AUDIT slope reflects prediction independent of craving and drinking motives.",
    change = "Fit the preregistered simultaneous regression with AUDIT, mean craving, and mean drinking motives."
  ),
  `T1-05` = list(
    name = "Split-half reliability",
    assumption = "Condition reaction-time consistency exceeds 0.79 in every cell and extends to the bias score.",
    change = "Estimate permutation split-half reliability with bootstrap intervals for all four conditions and the bias score."
  ),
  `T1-06` = list(
    name = "Random display effects",
    assumption = "Treating the 128 recurring search displays as fixed does not understate uncertainty.",
    change = "Fit a trial-level multilevel model with random participant slopes and random display intercepts."
  ),
  `T1-07` = list(
    name = "Log-ratio score",
    assumption = "The AUDIT association does not depend on scoring bias in raw seconds.",
    change = "Score bias as the log-ratio of non-alcoholic to alcoholic reaction times and compare standardised slopes."
  ),
  `T1-08` = list(
    name = "Wider sample",
    assumption = "Excluding drinkers below 50% cell accuracy does not alter the speed advantage or AUDIT slope.",
    change = "Refit unreplaced raw scores on all scorable drinkers against the matching raw baseline."
  )
)

tbl_registered_checks <- function() .rows(.b()$plan$checks, function(x, n) {
  roles <- unique(vapply(x$legs, function(l) if (identical(l$role, "core")) "Primary reanalysis" else "Sensitivity analysis", ""))
  spec <- .plain_plan_map[[x$id]]
  if (is.null(spec)) stop("Missing plain display specification for check ", x$id, call. = FALSE)
  list(Reanalysis = spec$name, `Assumption tested` = spec$assumption,
       `Analytical change` = spec$change, Role = paste(roles, collapse = " / "))
}, "No eligible check was registered.")

tbl_main_results <- function() {
  fmt_pair <- function(est, ci, digits) paste(fmt_num(est, digits), fmt_ci(ci, digits))
  t1 <- .b()$tier1
  a_ord <- t1$`T1-01`$diagnostics$analyses[[1]]
  n_fwd <- fmt_int(a_ord$counts[[1]][["TRUE"]])
  n_rev <- fmt_int(a_ord$counts[[2]][["TRUE"]])
  n_base <- fmt_int(t1$`T1-01`$n_rows)
  n_wide <- fmt_int(t1$`T1-08`$diagnostics$nofloor$fit$n)
  rows <- list(
    list(Specification = "Panel A: Speed advantage (seconds)",
         `Reference (95% CI)` = "", `Reanalysis (95% CI)` = ""),
    list(Specification = paste0("Alcoholic blocks first (diagnostic; n = ", n_fwd, " vs. pooled ", n_base, ")"),
         `Reference (95% CI)` = fmt_pair(t1$`T1-01`$cells$order_adjusted_mean$anchor$estimate, t1$`T1-01`$cells$order_adjusted_mean$anchor$ci, 2L),
         `Reanalysis (95% CI)` = fmt_pair(a_ord$forward$estimate, a_ord$forward$ci, 2L)),
    list(Specification = paste0("Non-alcoholic blocks first (diagnostic; n = ", n_rev, " vs. pooled ", n_base, ")"),
         `Reference (95% CI)` = fmt_pair(t1$`T1-01`$cells$order_adjusted_mean$anchor$estimate, t1$`T1-01`$cells$order_adjusted_mean$anchor$ci, 2L),
         `Reanalysis (95% CI)` = fmt_pair(a_ord$reverse$estimate, a_ord$reverse$ci, 2L)),
    list(Specification = paste0("Random display effects (registered; trial model, n = ", n_base, ")"),
         `Reference (95% CI)` = fmt_pair(t1$`T1-06`$cells$display_random_target$anchor$estimate, t1$`T1-06`$cells$display_random_target$anchor$ci, 2L),
         `Reanalysis (95% CI)` = fmt_pair(t1$`T1-06`$cells$display_random_target$alternative$estimate, t1$`T1-06`$cells$display_random_target$alternative$ci, 2L)),
    list(Specification = paste0("Wider scorable sample, unreplaced (registered; n = ", n_wide, " vs. ", n_base, ")"),
         `Reference (95% CI)` = fmt_pair(t1$`T1-08`$cells$mean_nofloor$anchor$estimate, t1$`T1-08`$cells$mean_nofloor$anchor$ci, 2L),
         `Reanalysis (95% CI)` = fmt_pair(t1$`T1-08`$cells$mean_nofloor$alternative$estimate, t1$`T1-08`$cells$mean_nofloor$alternative$ci, 2L)),
    list(Specification = "Panel B: AUDIT slope (seconds per AUDIT point)",
         `Reference (95% CI)` = "", `Reanalysis (95% CI)` = ""),
    list(Specification = paste0("Adjusted for craving and motives (registered; n = ", n_base, ")"),
         `Reference (95% CI)` = fmt_pair(t1$`T1-04`$cells$registered_partial_slope$anchor$estimate, t1$`T1-04`$cells$registered_partial_slope$anchor$ci, 3L),
         `Reanalysis (95% CI)` = fmt_pair(t1$`T1-04`$cells$registered_partial_slope$alternative$estimate, t1$`T1-04`$cells$registered_partial_slope$alternative$ci, 3L)),
    list(Specification = paste0("Participant trial medians, unreplaced (diagnostic; n = ", n_base, ")"),
         `Reference (95% CI)` = fmt_pair(t1$`T1-08`$cells$slope_nofloor$anchor$estimate, t1$`T1-08`$cells$slope_nofloor$anchor$ci, 3L),
         `Reanalysis (95% CI)` = fmt_pair(t1$`T1-03`$diagnostics$median$slope$estimate, t1$`T1-03`$diagnostics$median$slope$ci, 3L)),
    list(Specification = paste0("Wider scorable sample, unreplaced (registered; n = ", n_wide, " vs. ", n_base, ")"),
         `Reference (95% CI)` = fmt_pair(t1$`T1-08`$cells$slope_nofloor$anchor$estimate, t1$`T1-08`$cells$slope_nofloor$anchor$ci, 3L),
         `Reanalysis (95% CI)` = fmt_pair(t1$`T1-08`$cells$slope_nofloor$alternative$estimate, t1$`T1-08`$cells$slope_nofloor$alternative$ci, 3L))
  )
  do.call(rbind, lapply(rows, function(r) as.data.frame(r, check.names = FALSE, stringsAsFactors = FALSE)))
}

tbl_crosswalk <- function() .rows(.b()$plan$checks, function(x, n) {
  spec <- .plain_plan_map[[x$id]]
  roles <- unique(vapply(x$legs, function(l) if (identical(l$role, "core")) "Core (Primary reanalysis)" else "Separate (Sensitivity analysis)", ""))
  list(`Main-text name` = spec$name, `Check ID` = x$id,
       `Claims` = paste(vapply(x$legs, function(l) l$claim, ""), collapse = ", "),
       `Choice ID` = x$choice,
       `Standing` = paste(unique(.words(vapply(x$legs, function(l) l$standing, ""))), collapse = "; "),
       `Estimand relation` = paste(unique(.words(vapply(x$legs, function(l) l$estimand_relation, ""))), collapse = "; "),
       `Blinding` = .words(if (is.null(x$blinding)) "outcome_blind" else x$blinding),
       `Role` = paste(roles, collapse = "; "))
}, "No checks")

tbl_sample_flow <- function() {
  labels <- c(
    collected = "Total participants collected",
    low_accuracy_excluded = "Excluded: below 50% accuracy in at least one beverage-by-presence cell",
    zero_audit_excluded_after_accuracy = "Excluded: zero AUDIT score (non-drinkers)",
    inconsistent_audit_excluded_after_previous_rules = "Excluded: inconsistent AUDIT responding",
    retained = "Final retained sample",
    complete_four_rt_cells = "Complete across all four condition RT cells (ANOVA)",
    hierarchical_ols_complete_cases = "Complete across questionnaire and bias variables (OLS)",
    reliability_complete_alc_present = "Complete correct-trial rows: alcoholic target present",
    reliability_complete_alc_absent = "Complete correct-trial rows: alcoholic target absent",
    reliability_complete_nonalc_present = "Complete correct-trial rows: non-alcoholic target present",
    reliability_complete_nonalc_absent = "Complete correct-trial rows: non-alcoholic target absent"
  )
  .rows(.b()$anchor_full$row_flow, function(x, n) {
    lbl <- unname(labels[x$stage])
    if (is.na(lbl)) lbl <- .words(x$stage)
    list(Stage = lbl, `Participants (n)` = fmt_int(x$n))
  }, "No row flow recorded")
}

tbl_repro_summary <- function() {
  pairs <- c(
    paper_vs_anchor = "Reported vs primary Methods recode",
    paper_vs_recode = "Reported vs independent Methods recode",
    anchor_vs_recode = "Primary recode vs independent recode"
  )
  do.call(rbind, lapply(names(pairs), function(p) {
    s <- .b()$concordance$summary[[p]]
    unavail <- length(s$unavailable_source_records)
    data.frame(
      Comparison = unname(pairs[[p]]),
      Computable = fmt_int(s$computable),
      `Exact (printed)` = fmt_int(repro_exact_printed(p)),
      `Exact (total)` = fmt_int(s$Exact),
      `Minor deviation` = fmt_int(s$`Minor deviation`),
      `Material discrepancy` = fmt_int(s$`Material discrepancy`),
      `Not reproducible` = fmt_int(s$`Not reproducible`),
      Unavailable = if (unavail > 0L) paste0(unavail, " (File S2 absent from packet)") else "0",
      check.names = FALSE, stringsAsFactors = FALSE
    )
  }))
}

tbl_reviscope_postlock <- function() {
  triage <- list(
    `PX-01` = c("Stimulus pair confound and pair-specific AUDIT slopes", "Triaged to T2-04 (pair-specific slopes); pair means already in T1-06"),
    `PX-02` = c("Pooled bias score vs target-present detection AUDIT slope", "Covered by T1-07 present and absent slope diagnostics"),
    `PX-03` = c("Block-order counterbalancing sequences and practice/carry-over", "Covered by T1-01 block-order adjustment and by-order estimates"),
    `PX-04` = c("Cross-study attribution of discrepant results to drinking level", "Not testable in single-study data; treated as scope qualification"),
    `PX-05` = c("Trial-layout weighting and outlier replacement stage", "Triaged to T2-04 (equal vs pooled weights) and T2-01; T1-03 verifies replacements"),
    `PX-06` = c("Four-subscale drinking motives vs preregistered composite", "Covered by T1-04 composite model; T2-02 verifies subscale labels"),
    `PX-07` = c("Target-present detection vs pooled main-effect estimate", "Triaged to T2-01 for present-trial contrast and Target × Presence interaction"),
    `PX-08` = c("Cocron reliability superiority comparison against prior tasks", "Triaged to T2-03 on File S2 summaries; comparator microdata absent"),
    `PX-09` = c("AUDIT explained-variance unit (.06%) and Figure 2 discrepancy", "Triaged to T2-02 for scale reconciliation and Figure 2 R² check"),
    `PX-10` = c("Table 3 Step 2–3 incremental R² entries", "Triaged to T2-02 confirming entries match cumulative adjusted R²")
  )
  plc <- .b()$reviscope$postlock_candidates
  .rows(plc, function(finding_key, px_id) {
    tr <- triage[[px_id]]
    list(Candidate = px_id, `External finding` = paste0("`", finding_key, "`"),
         `Blinding status` = "Data-aware (routed post-lock)",
         `Methodological concern` = tr[[1]],
         `Post-lock disposition` = tr[[2]])
  }, "None")
}

.memo_author <- function(tag) {
  if (identical(tag, "prior_knowledge")) return("Prior published critique")
  m <- regexec("^memo_([a-z])$", tag)
  hit <- regmatches(tag, m)[[1]]
  mm <- .b()$memo_map
  if (length(hit) == 2L && is.list(mm) && is.list(mm$memos) && !is.null(mm$memos[[hit[2]]])) {
    alias <- mm$memos[[hit[2]]]$alias
    role_key <- paste0("2A-", alias)
    mod <- .b()$state$models[[role_key]]$model
    if (!is.null(mod)) return(paste0("Memo ", toupper(hit[2]), " (", mod, ", ", alias, ")"))
    return(paste0("Memo ", toupper(hit[2]), " (", alias, ")"))
  }
  .words(tag)
}

tbl_origin <- function() .rows(.b()$plan$checks, function(x, n)
  list(Check = x$id, `Proposed in` = paste(vapply(unlist(x$origin), .memo_author, ""), collapse = "; "),
       `Blinding` = .words(if (is.null(x$blinding)) "outcome_blind" else x$blinding)), "No eligible check was registered.")

tbl_scorecard <- function() {
  choices <- .b()$verdicts$choices
  .rows(.b()$verdicts$claims, function(x, n) {
    own <- Filter(function(ch) n %in% unlist(ch$claims), choices)
    a <- x$axis_a
    n_unavail <- length(a$unavailable_source_records)
    if (identical(as.integer(a$computable), 0L) && n_unavail > 0L) {
      repro <- paste0("Not computable from released records (", n_unavail, " restricted/unavailable)")
    } else {
      repro <- paste0(a$Exact, " of ", a$computable, " exact")
      if (n_unavail) repro <- paste0(repro, "; ", n_unavail, " not computable from released records")
    }
    list(Claim = n, `What was claimed` = x$text, `Reported values reproduced` = repro,
         `Original choices` = if (length(own)) paste(vapply(names(own), function(k) paste0(k, ": ", own[[k]]$position), ""), collapse = "; ") else "None contested",
         `Verdict` = x$label, `What was tested` = x$scope)
  }, "No claims")
}

tbl_summary <- function() {
  .rows(.b()$verdicts$claims, function(x, n) {
    a <- x$axis_a
    n_unavail <- length(a$unavailable_source_records)
    if (identical(as.integer(a$computable), 0L) && n_unavail > 0L) {
      repro <- paste0("Unavailable (", n_unavail, ")")
    } else {
      repro <- paste0(a$Exact, " / ", a$computable)
      if (n_unavail) repro <- paste0(repro, " (+", n_unavail, " unavailable)")
    }
    list(Claim = n, `Original claim` = x$text, `Reproduced` = repro,
         `Verdict` = x$label, `What was tested` = x$scope)
  }, "No claims")
}

.choice_alt <- function(choice_id, x) {
  if (!is.null(x$alternative) && nzchar(as.character(x$alternative))) return(as.character(x$alternative))
  linked <- Filter(function(ch) identical(ch$choice, choice_id), .b()$plan$checks)
  if (length(linked)) return(paste(unique(vapply(linked, function(ch) ch$change, "")), collapse = "; "))
  "—"
}

tbl_choices <- function() .rows(.b()$verdicts$choices, function(x, n)
  list(Choice = n, `Original choice` = x$statement, `Alternative` = .choice_alt(n, x),
       `Claims` = paste(unlist(x$claims), collapse = ", "),
       `Position before results` = x$provisional_position, `Final position` = x$position, `Basis` = x$basis), "No contested choices")

.cell_value <- function(value) {
  if (is.null(value)) return("—")
  if (is.character(value)) return(value)
  if (is.integer(value) && length(value) == 1L && !is.na(value)) return(as.character(value))
  if (is.numeric(value) && is.finite(value)) return(if (value == 0 || abs(value) >= .001) fmt_num(value, 3L) else format(value, digits = 3, scientific = TRUE))
  "—"
}
tbl_concordance <- function() {
  values <- .b()$concordance$values
  mode <- anchor_mode()
  col_anchor <- if (identical(mode, "methods_recode")) "Primary recode" else if (identical(mode, "translated")) "Translated code" else "Original code"
  col_vs_anchor <- if (identical(mode, "methods_recode")) "Reported vs primary recode" else if (identical(mode, "translated")) "Reported vs translated code" else "Reported vs original code"
  col_recode <- if (identical(mode, "methods_recode")) "Independent recode" else "Recode"
  col_vs_recode <- if (identical(mode, "methods_recode")) "Reported vs independent recode" else "Reported vs recode"
  .rows(values, function(x, n) {
    why <- function(pair) {
      if (isTRUE(x[[pair]]$unavailable)) {
        if (identical(x[[pair]]$cause_code, "restricted_data")) "restricted data" else "source record unavailable"
      } else x[[pair]]$label
    }
    cause <- unique(unlist(lapply(c("paper_vs_anchor", "paper_vs_recode", "anchor_vs_recode"), function(p) x[[p]]$attribution$cause)))
    row <- list(Value = paste0("`", n, "`", if (!is.null(x$original$describes)) paste0(": ", x$original$describes) else ""), Reported = orig_val(n))
    if (n %in% c("abs_audit_ab_r2", "txt12_audit_r2")) {
      row[[col_anchor]] <- paste0(.cell_value(x$reproduced$value), "% (= ", .cell_value(x$reproduced$value / 100), " prop.)")
      row[[col_recode]] <- paste0(.cell_value(x$recode$value), " prop. (= ", .cell_value(100 * x$recode$value), "%)")
      row[[col_vs_anchor]] <- why("paper_vs_anchor")
      row[[col_vs_recode]] <- paste0(why("paper_vs_recode"), " (numerical only; bare digits vs. %)")
    } else {
      row[[col_anchor]] <- .cell_value(x$reproduced$value)
      row[[col_recode]] <- .cell_value(x$recode$value)
      row[[col_vs_anchor]] <- why("paper_vs_anchor")
      row[[col_vs_recode]] <- why("paper_vs_recode")
    }
    row[["Attributed cause"]] <- if (length(cause)) paste(cause, collapse = "; ") else "—"
    row
  }, "No values")
}

.estimate <- function(side) {
  if (is.null(side)) return("—")
  if (!is.null(side$bf10)) return(fmt_bf(side$bf10))
  if (is.null(side$estimate)) return("—")
  if (!is.null(side$coefficient) && !is.null(side$coefficient_ci)) {
    return(paste0(fmt_num(side$coefficient, 3L), " ", fmt_ci(side$coefficient_ci, 3L),
                  " (centred: ", fmt_num(side$estimate, 3L), " ", fmt_ci(side$ci, 3L), ")"))
  }
  d <- if (abs(as.numeric(side$estimate)) < 0.05) 3L else 2L
  paste(fmt_num(side$estimate, d), fmt_ci(side$ci, d))
}
tbl_tier1 <- function() {
  legs <- .b()$verdicts$checks
  if (!length(legs)) return(data.frame(Entry = "No eligible check was locked."))
  col_anchor <- "Within-check baseline"
  do.call(rbind, lapply(names(legs), function(k) {
    leg <- legs[[k]]
    run <- .b()$tier1[[leg$check]]$cells
    do.call(rbind, lapply(names(leg$cells), function(cell) {
      base_txt <- .estimate(run[[cell]]$anchor)
      if (identical(leg$check, "T1-05") && identical(cell, "ab_index")) {
        base_txt <- paste0(base_txt, " [weakest condition α]")
      }
      df <- data.frame(
        Check = k, Comparison = .words(cell),
        `_anchor` = base_txt,
        `Alternative` = .estimate(run[[cell]]$alternative),
        `Evidence` = if (identical(leg$cells[[cell]]$evidence_status, "infeasible")) leg$cells[[cell]]$reason else leg$cells[[cell]]$route,
        `Label` = paste0("`", leg$cells[[cell]]$label, "`"), `Basis` = leg$basis, check.names = FALSE, stringsAsFactors = FALSE)
      names(df)[3] <- col_anchor
      df
    }))
  }))
}

tbl_t105_diagnostics <- function() {
  d <- .b()$tier1$`T1-05`$diagnostics
  specs <- list(
    list(key = "rt_alc_present", jk = "alc_present", label = "Alcoholic target present"),
    list(key = "rt_alc_absent", jk = "alc_absent", label = "Alcoholic target absent"),
    list(key = "rt_nonalc_present", jk = "nonalc_present", label = "Non-alcoholic target present"),
    list(key = "rt_nonalc_absent", jk = "nonalc_absent", label = "Non-alcoholic target absent"),
    list(key = "ab_index", jk = NULL, label = "Attentional-bias difference (replaced)"),
    list(key = "ab_unreplaced", jk = NULL, label = "Attentional-bias difference (unreplaced)"),
    list(key = "ab_present", jk = NULL, label = "Target-present difference"),
    list(key = "ab_absent", jk = NULL, label = "Target-absent difference")
  )
  do.call(rbind, lapply(specs, function(s) {
    sh <- d$split_half[[s$key]]
    jk_txt <- if (!is.null(s$jk)) {
      jk <- d$jackknife[[s$jk]]
      paste0(fmt_num(jk$se, 3L), " (", fmt_num(jk$range[[1]], 3L), "–", fmt_num(jk$range[[2]], 3L), ")")
    } else "—"
    data.frame(
      Measure = s$label,
      `Split-half (95% bootstrap CI)` = paste(fmt_num(sh$coefficient, 3L), fmt_ci(sh$bootstrap_ci, 3L)),
      `Split range (2.5th–97.5th pct)` = fmt_ci(sh$split_range, 3L),
      `Fisher-z corrected 95% CI` = fmt_ci(sh$fisher_corrected_ci, 3L),
      `Odd–even split` = fmt_num(d$odd_even[[s$key]], 3L),
      `Pairwise α jackknife SE (range)` = jk_txt,
      check.names = FALSE, stringsAsFactors = FALSE
    )
  }))
}

tbl_tier2 <- function() .rows(.b()$tier2, function(x, n)
  list(Ticket = n, `Trigger` = x$trigger, `Question` = x$question, `Status` = .words(x$status), `Finding` = x$finding),
  "No retrospective diagnostic was opened.")
tbl_decision_rules <- function() {
  data.frame(
    Level = c(
      "Cell (directional)", "Cell (directional)", "Cell (directional)", "Cell (directional)", "Cell (directional)",
      "Leg aggregation",
      "Overall rating", "Overall rating", "Overall rating", "Overall rating", "Overall rating", "Overall rating"
    ),
    Category = c(
      "`holds`", "`weakened_smaller`", "`weakened_uncertain`", "`indeterminate`", "`does_not_hold`",
      "`cell_logic: all`",
      "Untested", "Not supported", "Fragile", "Indeterminate", "Qualified", "Robust"
    ),
    Condition = c(
      "Lower interval bound > 0 and point estimate >= margin delta.",
      "Lower interval bound > 0 and point estimate < margin delta.",
      "Interval includes 0, upper bound >= margin delta, and width <= 1.5 x anchor width.",
      "Interval includes 0, upper bound >= margin delta, and width > 1.5 x anchor width.",
      "Upper interval bound < 0, or interval includes 0 with upper bound < margin delta.",
      "Each leg takes the weakest label among its registered cells.",
      "No core leg, or every core leg is infeasible.",
      "At least one core correction leg fails (`does_not_hold`).",
      "At least one equally defensible core leg fails (`does_not_hold`).",
      "A core correction leg is `indeterminate`, or every core leg is `indeterminate`.",
      "Any core leg other than `holds`, or at least one unresolved threat.",
      "Every core leg `holds` and zero unresolved threats remain."
    ),
    check.names = FALSE, stringsAsFactors = FALSE
  )
}

tbl_considered <- function() .rows(.b()$plan$considered_not_run, function(x, n) {
  reason <- gsub("\\bT1-05\\b", "the split-half reliability check", x$reason)
  list(Proposal = x$proposal, `Reason not run` = reason)
}, "None")
tbl_dissent <- function() .rows(.b()$plan$dissent, function(x, n)
  if (is.list(x)) list(Disagreement = x$point, Resolution = x$resolution) else list(Disagreement = x, Resolution = ""), "None recorded")
.credit_for_role <- function(role) {
  if (identical(role, "3A")) {
    mode <- anchor_mode()
    if (identical(mode, "methods_recode")) return("Formal analysis (primary Methods-based recode)")
    if (identical(mode, "translated")) return("Formal analysis (translated original-code rerun)")
  }
  contrib <- unname(.credit_map[role])
  if (is.na(contrib)) paste("Pipeline role:", role) else contrib
}
.stage_status_for_role <- function(role) {
  root <- .b()$study_root
  stages <- .b()$state$stages
  has_file <- function(...) file.exists(file.path(root, ...))
  if (identical(role, "coordinator")) return("Active across stages")
  if (grepl("^1", role)) return(if (identical(stages$S1$status, "completed")) "Completed" else "In progress")
  if (grepl("^2", role) || grepl("^reviscope-", role)) return(if (identical(stages$S2$status, "completed")) "Completed" else "In progress")
  if (grepl("^3", role)) return(if (identical(stages$S3$status, "completed")) "Completed" else "In progress")
  if (grepl("^4", role)) return(if (identical(stages$S4$status, "completed")) "Completed" else "In progress")
  if (grepl("^5", role)) return(if (identical(stages$S5$status, "completed")) "Completed" else "In progress")
  if (identical(role, "6A")) return(if (identical(stages$S6$status, "completed") || has_file("review", "editorial", "round1_review.md")) "Completed" else "Scheduled (not yet executed)")
  if (identical(role, "6B")) return(if (identical(stages$S6$status, "completed") || has_file("review", "editorial", "editorial_polish.md")) "Completed" else "Current revision at rendering")
  if (identical(role, "6C")) return(if (identical(stages$S6$status, "completed") || has_file("review", "editorial", "editorial_polish.md")) "Completed" else "Scheduled (not yet executed)")
  if (identical(role, "6D")) return(if (identical(stages$S6$status, "completed") || has_file("review", "editorial", "final_gate.md")) "Completed" else "Scheduled (not yet executed)")
  if (identical(role, "6E")) return(if (identical(stages$S6$status, "completed") || has_file("results", "MANIFEST.sha256")) "Completed" else "Scheduled (not yet executed)")
  if (identical(role, "7")) return(if (identical(stages$S7$status, "completed")) "Completed" else "Scheduled (not yet executed)")
  "Scheduled (not yet executed)"
}
tbl_models <- function() .rows(.b()$state$models, function(x, n) {
  list(Role = n, Provider = x$provider, Model = x$model, Effort = paste(unlist(x$options), collapse = ", "),
       `CRediT contribution` = .credit_for_role(n), `Status at rendering` = .stage_status_for_role(n))
}, "None recorded")

.credit_map <- c(
  coordinator = "Project administration, Supervision",
  `1A` = "Data curation, Software (environment)",
  `1B` = "Conceptualization (claims and targets)",
  `2A-design` = "Methodology (design and theory threats)",
  `2A-data` = "Methodology (data-processing threats)",
  `2A-inference` = "Methodology (inference threats)",
  `2B` = "Methodology (plan synthesis and registration)",
  `2C` = "Validation (pre-registration audit)",
  `3A` = "Formal analysis (original-code rerun)",
  `3B` = "Software, Validation (independent recode)",
  `4A` = "Formal analysis, Software, Visualization",
  `4B` = "Validation (independent analysis audit)",
  `5` = "Writing – original draft",
  `5A` = "Writing – original draft (pre-draft blueprint)",
  `5B` = "Writing – review & editing (blueprint gate)",
  `5C` = "Writing – original draft",
  `6A` = "Writing – review & editing (accuracy & spine audit)",
  `6B` = "Writing – review & editing (accuracy revision & Claims Ledger)",
  `6C` = "Writing – review & editing (direct subtractive editorial polish)",
  `6D` = "Validation (diff-scoped accuracy & Claims-Ledger gate)",
  `6E` = "Data curation (release packaging)",
  `6F` = "Validation (legacy final gate)",
  `7` = "Validation (cold clean-room replay)",
  `reviscope-reviewer` = "Methodology (independent paper-only review)",
  `reviscope-verifier` = "Validation (external review verification)"
)

tbl_credit <- function() {
  models <- .b()$state$models
  if (!length(models)) return(data.frame(Entry = "None recorded"))
  by_model <- list()
  for (role in names(models)) {
    m <- models[[role]]$model
    contrib <- .credit_for_role(role)
    by_model[[m]] <- unique(c(by_model[[m]], paste0(contrib, " [", role, "]")))
  }
  .rows(by_model, function(contribs, name) list(Model = name, `CRediT contributions (pipeline roles)` = paste(contribs, collapse = "; ")), "None recorded")
}
tbl_packages <- function() {
  p <- .b()$packages
  if (!is.null(p$packages)) p <- p$packages
  .rows(p, function(x, n) if (is.list(x)) list(Package = x$name, Version = x$version) else list(Package = n, Version = x), "Base runtime only")
}
