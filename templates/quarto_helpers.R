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
    original_values = yaml::read_yaml(path, handlers = keep)$values,
    anchor = json(at("results", "repro_anchor.json"))$values,
    recode = json(at("results", "repro_recode.json"))$values,
    concordance = json(at("results", "concordance.json")),
    verdicts = json(at("results", "verdicts.json")),
    plan = json(at("protocol", "checks.json")),
    state = json(at("state", "pipeline.json")),
    packages = json(at("env", "packages.json")),
    memo_map = if (file.exists(at("protocol", "proposals", "memo_map.json"))) json(at("protocol", "proposals", "memo_map.json")) else NULL,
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
  for (key in c(...)) {
    if (!is.list(node) || is.null(node[[key]])) stop("Missing ", what, ": ", paste(c(...), collapse = " > "), call. = FALSE)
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
t1_val <- function(check, ...) .dig(.b()$tier1, check, "cells", ..., what = "Tier 1 result")
t2_val <- function(ticket, ...) .dig(.b()$tier2, ticket, ..., what = "Tier 2 result")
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

tbl_lock <- function() data.frame(Field = c("Tag", "Commit", "Locked (UTC)", "Plan digest"),
  Value = vapply(c("tag", "commit", "locked_at", "plan_sha256"), lock_info, ""))

tbl_claims <- function() {
  sec <- lapply(.b()$plan$secondary_claims, function(x)
    list(id = x$id, text = x$text, page = x$page, logic = "Secondary claim; diagnostic only, no verdict"))
  .rows(c(.b()$plan$claims, sec), function(x, n)
    list(Claim = x$id, `What was claimed` = x$text, `Location` = .page(x$page), `How its parts combine` = x$logic), "No claims")
}

tbl_checks <- function() .rows(.b()$plan$checks, function(x, n)
  list(Check = x$id, `Claims` = paste(vapply(x$legs, function(l) l$claim, ""), collapse = ", "), `Threat` = x$threat, `Change` = x$change,
       `Standing` = paste(unique(.words(vapply(x$legs, function(l) l$standing, ""))), collapse = "; "),
       `Estimand` = paste(unique(.words(vapply(x$legs, function(l) l$estimand_relation, ""))), collapse = "; "),
       `Blinding` = .words(if (is.null(x$blinding)) "outcome_blind" else x$blinding)),
  "No eligible check was registered.")

tbl_registered_checks <- function() .rows(.b()$plan$checks, function(x, n) {
  roles <- unique(vapply(x$legs, function(l) if (identical(l$role, "core")) "Primary reanalysis" else "Sensitivity", ""))
  list(`Assumption or threat tested` = x$threat, `Analytical change` = x$change,
       `Role` = paste(roles, collapse = " / "))
}, "No eligible check was registered.")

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
    row <- list(Value = paste0(n, if (!is.null(x$original$describes)) paste0(": ", x$original$describes) else ""), Reported = orig_val(n))
    row[[col_anchor]] <- .cell_value(x$reproduced$value)
    row[[col_recode]] <- .cell_value(x$recode$value)
    row[[col_vs_anchor]] <- why("paper_vs_anchor")
    row[[col_vs_recode]] <- why("paper_vs_recode")
    row[["Attributed cause"]] <- if (length(cause)) paste(cause, collapse = "; ") else "—"
    row
  }, "No values")
}

.estimate <- function(side) {
  if (is.null(side)) return("—")
  if (!is.null(side$bf10)) return(fmt_bf(side$bf10))
  if (is.null(side$estimate)) return("—")
  paste(fmt_num(side$estimate), fmt_ci(side$ci))
}
tbl_tier1 <- function() {
  legs <- .b()$verdicts$checks
  if (!length(legs)) return(data.frame(Entry = "No eligible check was locked."))
  col_anchor <- if (identical(anchor_mode(), "methods_recode")) "Primary recode anchor" else "Original analysis rerun"
  do.call(rbind, lapply(names(legs), function(k) {
    leg <- legs[[k]]
    run <- .b()$tier1[[leg$check]]$cells
    do.call(rbind, lapply(names(leg$cells), function(cell) {
      df <- data.frame(
        Check = k, Comparison = .words(cell),
        `_anchor` = .estimate(run[[cell]]$anchor),
        `Alternative` = .estimate(run[[cell]]$alternative),
        `Evidence` = if (identical(leg$cells[[cell]]$evidence_status, "infeasible")) leg$cells[[cell]]$reason else leg$cells[[cell]]$route,
        `Label` = leg$cells[[cell]]$label, `Basis` = leg$basis, check.names = FALSE, stringsAsFactors = FALSE)
      names(df)[3] <- col_anchor
      df
    }))
  }))
}

tbl_tier2 <- function() .rows(.b()$tier2, function(x, n)
  list(Ticket = n, `Trigger` = x$trigger, `Question` = x$question, `Status` = x$status, `Finding` = x$finding),
  "No retrospective diagnostic was opened.")
tbl_considered <- function() .rows(.b()$plan$considered_not_run, function(x, n)
  list(Proposal = x$proposal, `Reason not run` = x$reason), "None")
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
tbl_models <- function() .rows(.b()$state$models, function(x, n) {
  list(Role = n, Provider = x$provider, Model = x$model, Effort = paste(unlist(x$options), collapse = ", "),
       `CRediT contribution` = .credit_for_role(n))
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
