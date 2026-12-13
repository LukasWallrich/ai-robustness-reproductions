# Study-specific display and formatting helpers for xiang-2025-ps.
# Reads saved JSON/YAML files only; never fits models or parses numbers from prose.

read_study_json <- function(...) {
  path <- file.path("..", ...)
  if (!file.exists(path)) stop("Missing input ", path, call. = FALSE)
  jsonlite::read_json(path, simplifyVector = FALSE)
}

t1_raw <- function(check, ...) {
  node <- read_study_json("results", "tier1", paste0(check, ".json"))
  for (k in c(...)) {
    if (is.numeric(k)) node <- node[[as.integer(k)]] else node <- node[[k]]
    if (is.null(node)) stop("Missing Tier 1 field: ", paste(c(check, ...), collapse = " > "), call. = FALSE)
  }
  node
}

t2_raw <- function(ticket, ...) {
  node <- read_study_json("results", "tier2", paste0(ticket, ".json"))
  for (k in c(...)) {
    if (is.numeric(k)) node <- node[[as.integer(k)]] else node <- node[[k]]
    if (is.null(node)) stop("Missing Tier 2 field: ", paste(c(ticket, ...), collapse = " > "), call. = FALSE)
  }
  node
}

fmt_bf10 <- function(bf10, digits = 2L) {
  x <- as.numeric(bf10)
  if (x >= 1e5) {
    ex <- floor(log10(x))
    man <- x / 10^ex
    sup <- chartr("0123456789-", "⁰¹²³⁴⁵⁶⁷⁸⁹⁻", as.character(ex))
    paste0("BF₁₀ = ", fmt_num(man, 2L), " × 10", sup)
  } else if (x >= 100) {
    paste0("BF₁₀ = ", formatC(round(x, 1L), format = "f", digits = 1L, big.mark = ","))
  } else {
    paste0("BF₁₀ = ", fmt_num(x, digits))
  }
}

fmt_bf01 <- function(bf10, digits = 2L) {
  x <- 1 / as.numeric(bf10)
  if (x >= 100) {
    paste0("BF₀₁ = ", formatC(round(x, 1L), format = "f", digits = 1L, big.mark = ","))
  } else {
    paste0("BF₀₁ = ", fmt_num(x, digits))
  }
}

fmt_bf_any <- function(x, digits = 2L) {
  x <- as.numeric(x)
  if (x >= 1e5) {
    ex <- floor(log10(x))
    man <- x / 10^ex
    sup <- chartr("0123456789-", "⁰¹²³⁴⁵⁶⁷⁸⁹⁻", as.character(ex))
    paste0(fmt_num(man, 2L), " × 10", sup)
  } else if (x >= 100) {
    formatC(round(x, 1L), format = "f", digits = 1L, big.mark = ",")
  } else {
    fmt_num(x, digits)
  }
}

fmt_sci <- function(x, digits = 2L) {
  x <- as.numeric(x)
  if (x == 0) return("0")
  if (abs(x) >= 1e-3 && abs(x) < 1e5) return(fmt_num(x, digits))
  ex <- floor(log10(abs(x)))
  man <- x / 10^ex
  sup <- chartr("0123456789-", "⁰¹²³⁴⁵⁶⁷⁸⁹⁻", as.character(ex))
  paste0(fmt_num(man, digits), " × 10", sup)
}

neg_ci <- function(ci) c(-as.numeric(ci[[2L]]), -as.numeric(ci[[1L]]))
ci_lo <- function(ci) as.numeric(ci[[1L]])
ci_hi <- function(ci) as.numeric(ci[[2L]])

fmt_est_cri <- function(estimate, lo, hi = NULL, digits = 2L, level = 95) {
  if (is.null(hi) && length(lo) == 2L) {
    hi <- lo[[2L]]
    lo <- lo[[1L]]
  }
  if (.repro_number(lo) > .repro_number(hi) || level <= 0 || level >= 100)
    stop("Invalid interval or credible level", call. = FALSE)
  paste0(fmt_num(estimate, digits), ", ", level, "% CrI [", fmt_num(lo, digits), ", ", fmt_num(hi, digits), "]")
}

# Printed Bayes-factor inequalities (e.g. "BF10 > 1,000") shown with the subscript used elsewhere.
orig_bf <- function(id) sub("BF10", "BF₁₀", orig_val(id), fixed = TRUE)

# Keep "BF = x", "p = x" and "a × 10^b" on one line inside narrow table cells.
nb_stats <- function(x) {
  x <- gsub("(BF[₀₁]+|p) ([=<>≤≥]) ", "\\1\u00a0\\2\u00a0", x)
  gsub(" × ", "\u00a0×\u00a0", x, fixed = TRUE)
}

clean_snake <- function(x) {
  x <- as.character(x)
  x <- gsub("does_not_hold", "does not hold", x, fixed = TRUE)
  x <- gsub("weakened_smaller", "weakened (smaller)", x, fixed = TRUE)
  x <- gsub("weakened_uncertain", "weakened (uncertain)", x, fixed = TRUE)
  x <- gsub("not_confirmed", "not confirmed", x, fixed = TRUE)
  x <- gsub("failed_diagnostics", "failed diagnostics", x, fixed = TRUE)
  x <- gsub("_", " ", x, fixed = TRUE)
  x
}

n_t101_eligible <- function() {
  cells <- t1_raw("T1-01", "cells")
  sum(vapply(cells, function(c0) identical(c0$evidence_status, "eligible"), logical(1)))
}

t101_backend_max_err <- function() {
  max(vapply(t1_raw("T1-01", "backend"), function(r) abs(r$simulated - r$exact), numeric(1)))
}

t101_backend_n <- function() length(t1_raw("T1-01", "backend"))

t101_tie_range_fmt <- function(cond, digits = 2L) {
  r <- t1_raw("T1-01", "tie_lottery", cond, "range95")
  paste0("[", fmt_bf_any(r[[1L]], digits), ", ", fmt_bf_any(r[[2L]], digits), "]")
}

t107_anchor_streak_hi <- function() {
  t1_val("T1-07", "two_lines", "anchor", "coefficients", "streak", "ci")[[2L]]
}

t107_sens_coef <- function(idx, term, field) {
  t1_val("T1-07", "two_lines", "sensitivity")[[as.integer(idx)]]$coefficients[[term]][[field]]
}

t203_streak8 <- function(field) {
  t2_val("T2-03", "exposure")[[8L]][[field]]
}

t203_total_trials <- function() {
  sum(vapply(t2_val("T2-03", "exposure"), function(x) as.integer(x$trials), integer(1)))
}

build_tbl_plan_main <- function() {
  data.frame(
    Reanalysis = c(
      "Sampling settings",
      "Informed prior",
      "Colour averaging†",
      "Bayesian Exp. 3 contrast",
      "Streak matching",
      "Sample median†",
      "Two-lines test†",
      "Longer streaks†"
    ),
    `Assumption tested` = c(
      "Choice mapping tested at one true-rate cutoff and one tie draw",
      "Absence read from an unreported default Cauchy prior",
      "Separate 60% and 40% tests isolate reversal bias from colour preference",
      "Exp. 3 vs. 1a judged from a Wilcoxon p value alone",
      "Exp. 3 vs. 1a gap reflects response change, not streak-length mix",
      "Signed-rank test describes the literal median under skew",
      "Positive quadratic term establishes a U-shaped curve in Exp. 1b",
      "All-trial average captures responses to runs despite length-1 trials"
    ),
    `Analytical change` = c(
      "Test six stopping thresholds, including the 50% limit, over 1,000 draws",
      "Use a replication prior from Rao and Hastie's bingo data",
      "Average each participant's two colour deviations so preference cancels",
      "Apply the authors' default Bayesian two-sample t test",
      "Reweight Exp. 3 to Exp. 1a's streak 1–7 mix; check identical sequences",
      "Compute sample median and distribution-free 95% interval",
      "Fit a Bayesian two-lines model at the quadratic's vertex",
      "Restrict to streaks of two or more"
    ),
    Role = c(
      "Primary", "Primary", "Primary", "Primary",
      "Sensitivity", "Sensitivity", "Sensitivity", "Sensitivity"
    ),
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
}

build_tbl_results_main <- function() {
  out <- data.frame(
    Comparison = c(
      "Exp. 2a judgements (60/40)",
      "Exp. 2b choices (60/40)",
      "Exp. 1a judgements (50/50)",
      "Exp. 3 vs. 1a contrast",
      "Exp. 3 vs. 1a rank shift",
      "Exp. 3 central location"
    ),
    Measure = c(
      "Mean dev. (pp); BF",
      "Mean dev. (pp); BF",
      "Evidence for absence",
      "Test evidence",
      "Exp. 3 − 1a (pp, 95% CI)",
      "Dev. from 50% (pp, 95% CI)"
    ),
    `Original analysis` = c(
      paste0(
        "40%: ", fmt_num(t1_val("T1-03", "exp2a_common", "anchor", "mean")),
        " (", fmt_bf01(t1_val("T1-03", "exp2a_common", "anchor", "bf10")), "); ",
        "60%: ", fmt_num(t1_val("T1-03", "exp2a_common", "anchor60", "mean")),
        " (", fmt_bf10(t1_val("T1-03", "exp2a_common", "anchor60", "bf10")), ")"
      ),
      paste0(
        "40%: ", fmt_num(t1_val("T1-03", "exp2b_common", "anchor", "mean")),
        " (", orig_bf("e2b40_bf10"), "); ",
        "60%: ", fmt_num(t1_val("T1-03", "exp2b_common", "anchor60", "mean")),
        " (", fmt_bf01(t1_val("T1-03", "exp2b_common", "anchor60", "bf10")), ")"
      ),
      paste0("Default prior: ", fmt_bf01(t1_val("T1-02", "exp1a", "anchor", "bf10"))),
      paste0("Wilcoxon p = ", orig_val("e3vs1a_wsr_p"), " (no BF)"),
      paste0(
        "Unadjusted (18 trials)ᵃ: ",
        fmt_num(-t1_val("T1-05", "reweighted", "anchor", "estimate")), " ",
        fmt_ci(neg_ci(t1_val("T1-05", "reweighted", "anchor", "ci")))
      ),
      paste0(
        "Pseudomedianᵃ: ",
        fmt_num(-t1_val("T1-06", "exp3_median", "anchor", "estimate")), " ",
        fmt_ci(neg_ci(t1_val("T1-06", "exp3_median", "anchor", "ci")))
      )
    ),
    Reanalysis = c(
      paste0(
        "Colour-averaged: ", fmt_num(t1_val("T1-03", "exp2a_common", "alternative", "mean")),
        " (", fmt_bf10(t1_val("T1-03", "exp2a_common", "alternative", "bf10")), ")"
      ),
      paste0(
        "Colour-averaged: ", fmt_num(t1_val("T1-03", "exp2b_common", "alternative", "mean")),
        " (", fmt_bf10(t1_val("T1-03", "exp2b_common", "alternative", "bf10")), ")"
      ),
      paste0("Informed prior: ", fmt_bf01(t1_val("T1-02", "exp1a", "alternative", "bf10"))),
      paste0(
        "Bayesian t test: ", fmt_bf10(t1_val("T1-04", "exp3_vs_exp1a", "alternative", "bf10")),
        " (Welch p ", fmt_p(t1_val("T1-04", "exp3_vs_exp1a", "alternative", "welch", "p")), ")"
      ),
      paste0(
        "Streak-matched (1–7): ",
        fmt_num(-t1_val("T1-05", "reweighted", "alternative", "estimate")), " ",
        fmt_ci(neg_ci(t1_val("T1-05", "reweighted", "alternative", "ci")))
      ),
      paste0(
        "Sample median: ",
        fmt_num(-t1_val("T1-06", "exp3_median", "alternative", "estimate")), " ",
        fmt_ci(neg_ci(t1_val("T1-06", "exp3_median", "alternative", "ci")))
      )
    ),
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
  out[] <- lapply(out, nb_stats)
  out
}

# ---- Supplement helpers ----
supp_meta <- function() {
  reg <- read_study_json("protocol", "registration_release.json")
  rev <- read_study_json("provenance", "reviscope.json")
  conc <- read_study_json("results", "concordance.json")
  verd <- read_study_json("results", "verdicts.json")
  plan <- read_study_json("protocol", "checks.json")
  st <- read_study_json("state", "pipeline.json")
  pkgs <- read_study_json("env", "packages.json")$packages
  rc <- table(vapply(rev$audit$findings, function(f) f$classification, character(1)))
  list(
    reg_url = reg$url,
    checks_sha256 = verd$lock$checks_sha256,
    n_targets = length(conc$values),
    n_packages = length(pkgs),
    host_system = st$host$system,
    host_cores = st$host$cores,
    host_ram = st$host$ram_gib,
    quarto_ver = st$host$tools$quarto,
    typst_ver = sub("^typst ", "", st$host$tools$typst),
    rev_engine = rev$engine,
    rev_reviewer = st$models[["reviscope-reviewer"]]$model,
    rev_verifier = st$models[["reviscope-verifier"]]$model,
    rev_tool_calls = rev$audit$tool_calls,
    rev_total = length(rev$audit$findings),
    rev_data_aware = as.integer(rc[["data_aware"]]),
    rev_ambiguous = as.integer(rc[["ambiguous"]]),
    rev_prelock = length(rev$candidates),
    rev_postlock = length(rev$postlock_candidates),
    rev_beyond = length(rev$audit$findings) - length(rev$candidates) - length(rev$postlock_candidates),
    concordance = conc,
    plan = plan
  )
}

build_tbl_lock_supp <- function(m) {
  data.frame(
    Field = c("Git tag", "Commit", "Locked (UTC)", "Plan SHA-256", "Checks SHA-256", "GitHub release URL"),
    Value = c(
      lock_info("tag"), lock_info("commit"), lock_info("locked_at"),
      lock_info("plan_sha256"), m$checks_sha256, m$reg_url
    ),
    stringsAsFactors = FALSE
  )
}

build_tbl_crosswalk_supp <- function(m) {
  plain_names <- c(
    `T1-01` = "Sampling settings",
    `T1-02` = "Informed prior",
    `T1-03` = "Colour averaging†",
    `T1-04` = "Bayesian Exp. 3 contrast",
    `T1-05` = "Streak matching",
    `T1-06` = "Sample median†",
    `T1-07` = "Two-lines test†",
    `T1-08` = "Longer streaks†"
  )
  do.call(rbind, lapply(m$plan$checks, function(x) {
    roles <- unique(vapply(x$legs, function(l) if (identical(l$role, "core")) "Primary" else "Sensitivity", character(1)))
    rules <- unique(vapply(x$legs, function(l) {
      r <- l$rule
      if (identical(r$type, "bayes_factor")) {
        paste0("Bayes factor (", r$claim, "; claimed ", r$claimed, ", moderate ", r$moderate, ")")
      } else if (identical(r$type, "directional")) {
        paste0("Directional (0.5× anchor benchmark; ", r$direction, ")")
      } else {
        "Locked judgement (opposite-signed 95% CrIs at vertex knot)"
      }
    }, character(1)))
    data.frame(
      `Main-text name` = unname(plain_names[x$id]),
      `Check ID` = x$id,
      `Choice ID` = x$choice,
      Claims = paste(vapply(x$legs, function(l) l$claim, character(1)), collapse = ", "),
      `Main-text role` = paste(roles, collapse = " / "),
      Standing = paste(unique(clean_snake(vapply(x$legs, function(l) l$standing, character(1)))), collapse = "; "),
      `Estimand relation` = paste(unique(clean_snake(vapply(x$legs, function(l) l$estimand_relation, character(1)))), collapse = "; "),
      Blinding = clean_snake(x$blinding),
      `Decision rule and thresholds` = paste(rules, collapse = "; "),
      check.names = FALSE,
      stringsAsFactors = FALSE
    )
  }))
}

build_tbl_claims_supp <- function() {
  plan <- .b()$plan
  sec <- lapply(plan$secondary_claims, function(x)
    list(id = x$id, quote = x$quote, page = x$page, logic = "Secondary claim; diagnostic only, no verdict"))
  .rows(c(plan$claims, sec), function(x, n)
    list(
      Claim = x$id,
      `Verbatim claim passage` = paste0("\u201c", x$quote, "\u201d"),
      Location = .page(x$page),
      `How its parts combine` = x$logic
    ), "No claims")
}

build_tbl_sample_supp <- function() {
  data.frame(
    Dataset = c(
      "Experiment 1a (50/50 judgements)",
      "Experiment 1b (50/50 choices)",
      "Experiment 2a (60/40 judgements)",
      "Experiment 2b (60/40 choices)",
      "Experiment 3 (Rao–Hastie judgements)",
      "Rao & Hastie (2023) Study 2A bingo50"
    ),
    `Recruited (logged)` = c(
      "Unavailable", "Unavailable", "Unavailable", "Unavailable", "Unavailable", "External deposit"
    ),
    `Completed N` = c(
      orig_val("n_e1_results"), orig_val("n_e1_results"),
      orig_val("n_per_exp_intro_p3"), orig_val("n_per_exp_intro_p3"),
      orig_val("n_per_exp_intro_p3"),
      fmt_int(t1_val("T1-02", "exp1a", "alternative", "prior", "n"))
    ),
    `Trials per N` = rep("18", 6),
    `Total trials` = c("2,700", "2,700", "2,700", "2,700", "2,700", "1,008"),
    `Missing fields (released)` = rep("0", 6),
    `Unreleased source records` = c(
      "Recruitment and response-quality logs; raw trial responses",
      "Recruitment and response-quality logs; raw trial responses",
      "Recruitment and response-quality logs; raw trial responses",
      "Recruitment and response-quality logs; raw trial responses",
      "Recruitment and response-quality logs; raw trial responses",
      "Unknown-rate conditions (not used in focal claims)"
    ),
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
}

build_tbl_conc_summary_supp <- function(m) {
  pair_labels <- c(
    paper_vs_anchor = "Paper vs. original code",
    paper_vs_recode = "Paper vs. recode",
    anchor_vs_recode = "Original code vs. recode"
  )
  do.call(rbind, lapply(names(pair_labels), function(p) {
    s <- m$concordance$summary[[p]]
    ns <- m$concordance$numerical_summary[[p]]
    data.frame(
      Comparison = unname(pair_labels[p]),
      Computable = s$computable,
      `Exact (printed)` = ns$numerical_exact_printed,
      `Exact (within tolerance)` = s$Exact,
      `Minor deviation` = s$`Minor deviation`,
      `Material discrepancy` = s$`Material discrepancy`,
      `Diagnostic flags` = ns$diagnostic_flagged,
      `Unavailable records` = length(s$unavailable_source_records),
      check.names = FALSE,
      stringsAsFactors = FALSE
    )
  }))
}

build_tbl_concordance_supp <- function() {
  df <- tbl_concordance()
  df$Value <- gsub("_", "-", df$Value, fixed = TRUE)
  df[["Attributed cause"]] <- gsub(".; ", ". ", df[["Attributed cause"]], fixed = TRUE)
  df
}

build_tbl_tier1_supp <- function() {
  legs <- .b()$verdicts$checks
  fmt_s10_orig <- function(check_id, cell_name, cobj) {
    anc <- cobj$anchor
    if (identical(check_id, "T1-04")) {
      return(paste0("Wilcoxon p ", fmt_p(anc$p), " (SBB bound: BF₁₀ ≤ ", fmt_num(anc$bf10), ")"))
    }
    if (identical(check_id, "T1-02") && identical(cell_name, "exp2a_40")) {
      return(paste0("40% cell: ", fmt_bf10(anc$bf10)))
    }
    if (identical(check_id, "T1-03")) {
      return(paste0("40% cell: ", fmt_bf10(anc$bf10), "; 60% cell: ", fmt_bf10(cobj$anchor60$bf10)))
    }
    if (identical(check_id, "T1-07")) {
      q <- anc$coefficients$IstreakE2
      return(paste0("Quadratic b = ", fmt_num(q$estimate), " ", fmt_ci(q$ci), " (95% CrI)"))
    }
    if (identical(check_id, "T1-08") && !is.null(anc$common)) {
      return(paste0(
        "All-trial common G (n = ", anc$common$n, "): ", fmt_bf10(anc$common$bf10),
        "; orig. 40% cell: ", fmt_bf10(anc$bf10)
      ))
    }
    if (identical(check_id, "T1-08")) {
      return(paste0("All trials: ", fmt_bf10(anc$bf10)))
    }
    if (!is.null(anc$bf10)) return(fmt_bf10(anc$bf10))
    if (!is.null(anc$estimate)) return(paste0(fmt_num(anc$estimate), " ", fmt_ci(anc$ci), " pp"))
    "—"
  }
  fmt_s10_alt <- function(check_id, cell_name, cobj) {
    alt <- cobj$alternative
    if (identical(check_id, "T1-07")) {
      xl <- alt$coefficients$xlow
      xh <- alt$coefficients$xhigh
      return(paste0(
        "Lower ", fmt_num(xl$estimate), " ", fmt_ci(xl$ci),
        "; upper ", fmt_num(xh$estimate), " ", fmt_ci(xh$ci), " (95% CrI)"
      ))
    }
    if (identical(check_id, "T1-03")) {
      return(paste0("Common G: ", fmt_bf10(alt$bf10)))
    }
    if (identical(check_id, "T1-08") && !is.null(cobj$anchor$common)) {
      return(paste0("Common G (n = ", alt$n, ", see Table S12): ", fmt_bf10(alt$bf10)))
    }
    if (!is.null(alt$bf10)) return(fmt_bf10(alt$bf10))
    if (!is.null(alt$estimate)) return(paste0(fmt_num(alt$estimate), " ", fmt_ci(alt$ci), " pp"))
    "—"
  }
  do.call(rbind, lapply(names(legs), function(k) {
    leg <- legs[[k]]
    run <- .b()$tier1[[leg$check]]$cells
    do.call(rbind, lapply(names(leg$cells), function(cell) {
      cobj <- run[[cell]]
      data.frame(
        Check = k,
        Comparison = .words(cell),
        `Original comparator` = fmt_s10_orig(leg$check, cell, cobj),
        Alternative = fmt_s10_alt(leg$check, cell, cobj),
        Evidence = if (identical(leg$cells[[cell]]$evidence_status, "infeasible")) leg$cells[[cell]]$reason else leg$cells[[cell]]$route,
        Label = clean_snake(leg$cells[[cell]]$label),
        Basis = leg$basis,
        check.names = FALSE,
        stringsAsFactors = FALSE
      )
    }))
  }))
}

build_tbl_t101_cond_supp <- function() {
  cells_01 <- t1_raw("T1-01", "cells")
  cond_map <- c(thr1 = "Exp. 1 (50%)", thr2_60 = "Exp. 2 (60%)", thr2_40 = "Exp. 2 (40%)")
  rows_01 <- list()
  for (cname in names(cells_01)) {
    k_lab <- sub("^.*_k", "", cname)
    if (identical(k_lab, "inf")) k_lab <- "∞ (50%)"
    conds <- cells_01[[cname]]$alternative$conditions
    for (cond in names(conds)) {
      co <- conds[[cond]]
      rows_01[[length(rows_01) + 1L]] <- data.frame(
        Condition = unname(cond_map[cond]),
        k = k_lab,
        `Observed (%)` = fmt_num(co$observed),
        `Simulated (%)` = fmt_num(co$model),
        `Obs − Mod (pp)` = fmt_num(co$observed_minus_model),
        `Median BF10` = fmt_bf_any(co$bf10),
        `Integrated (%)` = fmt_num(co$integrated_mean),
        `Integrated BF10` = fmt_bf_any(co$integrated_bf10),
        `Sim error / MCSE` = fmt_num(co$error / co$mcse),
        `Gate 2` = if (isTRUE(co$agreement)) "Pass" else "Fail",
        check.names = FALSE,
        stringsAsFactors = FALSE
      )
    }
  }
  do.call(rbind, rows_01)
}

build_tbl_t108_supp <- function() {
  cells_08 <- t1_raw("T1-08", "cells")
  exp_names_08 <- c(
    exp1a_streak2plus = "Exp. 1a (50/50 judgements)",
    exp1b_streak2plus = "Exp. 1b (50/50 choices)",
    exp2a_streak2plus = "Exp. 2a (60/40 judgements, G)",
    exp2b_streak2plus = "Exp. 2b (60/40 choices, G)",
    exp3_streak2plus = "Exp. 3 (Rao–Hastie judgements)"
  )
  do.call(rbind, lapply(names(exp_names_08), function(k) {
    c0 <- cells_08[[k]]
    data.frame(
      Experiment = unname(exp_names_08[k]),
      `Streak ≥ 2 N (dropped)` = paste0(c0$alternative$n, " (", c0$dropped, ")"),
      `Streak ≥ 2 trials` = fmt_int(c0$selected_trials),
      `Mean dev. (pp)` = fmt_num(c0$alternative$mean),
      `Wilcoxon p` = sub("^= ", "", fmt_p(c0$alternative$wilcoxon$p)),
      `Default BF10` = fmt_bf_any(c0$alternative$bf10),
      `Delta (95% CrI)` = paste0(fmt_num(c0$alternative$delta), " ", fmt_ci(c0$alternative$delta_ci)),
      `All-trial FE slope (pp/step, 95% CI)` = paste0(
        fmt_num(c0$trial_slope$estimate), " ", fmt_ci(c0$trial_slope$ci), ", p ", fmt_p(c0$trial_slope$p)
      ),
      check.names = FALSE,
      stringsAsFactors = FALSE
    )
  }))
}

build_tbl_tier2_supp <- function() {
  df <- tbl_tier2()
  df$Status <- clean_snake(df$Status)
  df
}

build_tbl_t203_supp <- function() {
  do.call(rbind, lapply(t2_val("T2-03", "exposure"), function(x) {
    data.frame(
      `Terminal streak length` = x$streak,
      `Minority-colour trials` = x$trials,
      `Unique participants` = x$participants,
      check.names = FALSE,
      stringsAsFactors = FALSE
    )
  }))
}

build_tbl_px_supp <- function() {
  data.frame(
    Candidate = paste0("PX-", sprintf("%02d", 1:10)),
    `Blinding status` = c("data-aware", "ambiguous", "ambiguous", "ambiguous", "ambiguous", "data-aware", "ambiguous", "ambiguous", "ambiguous", "ambiguous"),
    Topic = c(
      "Format difference does not identify decision-stage origin",
      "All-trial averages can mask streak-specific bias",
      "Separate one-sample tests do not estimate format-by-generator interaction",
      "Experiment 2b 40%-cell test confounds probability matching with fallacy",
      "Abstract's categorical absence wording omits Experiment 2a 60% result",
      "Ground-truth cutoff differs from 50% infinite-sample limit in Experiment 2",
      "Cohort comparability and worker independence across MTurk collections",
      "Experiment 3 vs. 1a mixes stimulus composition, prefixes, and learning",
      "Wilcoxon signed-rank tests interpreted as statements about medians",
      "Eight-ball minority runs too rare to drive Experiment 2b 40% deficit"
    ),
    `Post-lock disposition` = c(
      "Already addressed by T1-01 and unresolved threats on C3",
      "Already covered by T1-08 streak restriction and within-colour slopes",
      "Opened retrospective diagnostic T2-02",
      "Already covered by T1-03 colour-preference decomposition",
      "Already documented in claim intake and anchor results",
      "Already covered by T1-01 50% limit and tie-lottery replicates",
      "Untestable without unreleased recruitment logs and worker IDs",
      "Already covered by T1-05 reweighting, exact sequences, and trial order",
      "Already covered by T1-06 order-statistic median intervals",
      "Opened retrospective diagnostic T2-03"
    ),
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
}

build_tbl_considered_supp <- function() {
  df <- tbl_considered()
  names(df)[names(df) == "Reason not run"] <- "Pre-registration decision reason"
  post_status <- rep("Not run", nrow(df))
  post_status[grepl("^A2:", df$Proposal)] <- "Tested retrospectively as T2-03 (Section D)"
  post_status[grepl("^External candidates$", df$Proposal)] <- "10 triaged post-lock (Table S15); 2 run (T2-02, T2-03)"
  df$`Post-lock status` <- post_status
  df
}

build_tbl_models_supp <- function() {
  df <- tbl_models()
  st <- .b()$state$stages
  rev <- read_study_json("provenance", "reviscope.json")
  stage_done <- function(s) identical(st[[s]]$status, "completed")
  role_status <- function(r) {
    if (identical(r, "coordinator")) return("Active across stages")
    if (grepl("^reviscope-", r)) return(if (identical(rev$status, "complete")) "Completed" else "Scheduled")
    if (grepl("^1", r)) return(if (stage_done("S1")) "Completed" else "Scheduled")
    if (grepl("^2", r)) return(if (stage_done("S2")) "Completed" else "Scheduled")
    if (grepl("^3", r)) return(if (stage_done("S3")) "Completed" else "Scheduled")
    if (grepl("^4", r)) return(if (stage_done("S4")) "Completed" else "Scheduled")
    if (grepl("^5", r)) return(if (stage_done("S5")) "Completed" else "Scheduled")
    if (identical(r, "6A")) return(if (file.exists("../review/editorial/round1_review.md")) "Completed" else "Scheduled")
    if (identical(r, "6B")) return(if (file.exists("../review/editorial/round1_disposition.md")) "Completed" else "In progress")
    if (identical(r, "6C")) return(if (file.exists("../review/editorial/editorial_polish.md")) "Completed" else "Scheduled")
    if (identical(r, "6D")) return(if (file.exists("../review/editorial/final_gate.md")) "Completed" else "Scheduled")
    if (identical(r, "6E")) return(if (stage_done("S6")) "Completed" else "Scheduled")
    if (identical(r, "7")) return(if (stage_done("S7")) "Completed" else "Scheduled")
    "Scheduled"
  }
  df$Status <- vapply(df$Role, role_status, character(1))
  df[, c("Role", "Provider", "Model", "Effort", "Status", "CRediT contribution")]
}

build_tbl_dissent_supp <- function() {
  df <- tbl_dissent()
  df$Resolution <- gsub("C2-B would then read Untested", "C2-B would then have no core check (untested)", df$Resolution, fixed = TRUE)
  df
}

build_tbl_packages_supp <- function() {
  pkgs <- tbl_packages()
  n_pkg <- nrow(pkgs)
  n_rows <- ceiling(n_pkg / 3L)
  pad <- n_rows * 3L - n_pkg
  if (pad > 0L) {
    pkgs <- rbind(pkgs, data.frame(Package = rep("", pad), Version = rep("", pad), stringsAsFactors = FALSE))
  }
  data.frame(
    `Package ` = pkgs$Package[1:n_rows],
    `Version ` = pkgs$Version[1:n_rows],
    `Package  ` = pkgs$Package[(n_rows + 1L):(2L * n_rows)],
    `Version  ` = pkgs$Version[(n_rows + 1L):(2L * n_rows)],
    `Package   ` = pkgs$Package[(2L * n_rows + 1L):(3L * n_rows)],
    `Version   ` = pkgs$Version[(2L * n_rows + 1L):(3L * n_rows)],
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
}
