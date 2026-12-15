# Shared setup for manuscript.qmd and supplement.qmd. Strict: a missing input stops the render.
source("quarto_helpers.R")
load_repro_bundle("..")
knitr::opts_chunk$set(echo = FALSE)

# Study-specific strict lookups (read saved JSON only; never regex-parse prose fields).
.extra_json <- new.env(parent = emptyenv())
.load_extra <- function(name, rel_path) {
  if (is.null(.extra_json[[name]])) {
    full <- file.path("..", rel_path)
    if (!file.exists(full)) stop("Missing input ", full, call. = FALSE)
    .extra_json[[name]] <- jsonlite::read_json(full, simplifyVector = FALSE)
  }
  .extra_json[[name]]
}

t1_root <- function(check, ...) .dig(.b()$tier1, check, ..., what = "Tier 1 top-level field")
t1_yearly_gap <- function(model, year) t1_root("T1-03", "models", model, "yearly_gap")[[as.integer(year)]]$estimate
t2_group_n <- function(idx) t2_val("T2-01", "groups")[[as.integer(idx)]]$n
reviscope_val <- function(...) .dig(.load_extra("reviscope", "provenance/reviscope.json"), ..., what = "reviscope field")
release_val <- function(...) .dig(.load_extra("release", "protocol/registration_release.json"), ..., what = "release field")

fmt_pp <- function(value, digits = 1L) fmt_num(100 * .repro_number(value), digits)
fmt_ci_pp <- function(ci, digits = 1L) {
  ci <- unlist(ci)
  fmt_ci(100 * c(.repro_number(ci[[1L]]), .repro_number(ci[[2L]])), digits)
}
fmt_est_ci_pp <- function(estimate, ci, digits = 1L, level = 95) {
  ci <- unlist(ci)
  fmt_est_ci(100 * .repro_number(estimate), 100 * .repro_number(ci[[1L]]), 100 * .repro_number(ci[[2L]]), digits = digits, level = level)
}
fmt_compact <- function(estimate, ci, digits = 2L) paste0(fmt_num(estimate, digits), " ", fmt_ci(ci, digits))
fmt_compact_pp <- function(estimate, ci, digits = 1L) paste0(fmt_pp(estimate, digits), " ", fmt_ci_pp(ci, digits))

# Plain display wording for Table 1, keyed strictly to registered checks in protocol/checks.json.
.plain_check_meta <- list(
  `T1-01` = list(
    name = "Office-specific experience curves",
    threat = "One curve pooled across four offices with different gender shares.",
    change = "Add office-by-experience and office-by-experience-squared terms."
  ),
  `T1-02` = list(
    name = "State-level clustering",
    threat = "Errors clustered only by person despite shared state races and trends.",
    change = "Cluster standard errors by state with a small-sample correction."
  ),
  `T1-03` = list(
    name = "Flexible probability curves",
    threat = "One quadratic spans all tenure although no woman ran after year 20; closure read from overlapping intervals.",
    change = "Estimate the probability gap (years 1–5) and its narrowing (years 1–10) under the quadratic, a spline, years 1–20, and even-year fixed effects."
  ),
  `T1-04` = list(
    name = "Imputed service start dates",
    threat = "Eligibility and service exclude years flagged as preceding imputed start dates.",
    change = "Rebuild the panel from source tables, retain the flagged years, and refit."
  ),
  `T1-05` = list(
    name = "Blinded free-response screen",
    threat = "Preregistered exclusion of nonsensical free-text answers absent from the released script.",
    change = "Double-code all responses blind to outcomes, exclude nonsensical entries, and rerun."
  ),
  `T1-06` = list(
    name = "Simultaneous two-measure test",
    threat = "Rating and binary choice had equal standing, yet only rating cleared .05.",
    change = "Compute a simultaneous 95% interval for both interaction tests, allowing for their correlation."
  ),
  `T1-07` = list(
    name = "Direct pathway contrast",
    threat = "Comparative mediation claim lacked a direct test of the pathway difference.",
    change = "Add the colleagues-minus-self indirect-effect contrast to the mediation model."
  ),
  `T1-08` = list(
    name = "Preregistered factorial mediation",
    threat = "Pooled comparison mixes a general experience effect with a gender difference.",
    change = "Estimate the preregistered factorial model with gender as moderator."
  ),
  `T1-09` = list(
    name = "Question-order separation",
    threat = "Analyses pooled participants who rated expectations before or after choosing.",
    change = "Estimate the interaction among those who chose first and the mediation among those who rated expectations first."
  )
)

tbl_main_checks <- function() {
  checks <- .b()$plan$checks
  .rows(checks, function(x, n) {
    meta <- .plain_check_meta[[x$id]]
    if (is.null(meta)) stop("Missing plain metadata for check ", x$id, call. = FALSE)
    roles <- unique(vapply(x$legs, function(l) if (identical(l$role, "core")) "Primary reanalysis" else "Sensitivity analysis", ""))
    role_txt <- paste(roles, collapse = " / ")
    if (identical(x$blinding, "prior_informed")) {
      role_txt <- paste0(role_txt, " (informed by prior reanalysis)")
    }
    list(
      `Reanalysis` = meta$name,
      `Assumption or threat tested` = meta$threat,
      `Analytical change` = meta$change,
      `Role` = role_txt
    )
  }, "No registered reanalyses.")
}

# Seven-row comparison table for main-text Results: every row compares one quantity under the
# original model (our rerun) and under a reanalysis. The pooled-versus-factorial mediation
# comparison is reported in prose and Figure 1 because its two sides are different quantities.
tbl_main_results <- function() {
  s1_gap_anc <- t1_val("T1-02", "female_gap_state_cr2", "anchor")
  s1_gap_alt <- t1_val("T1-02", "female_gap_state_cr2", "alternative")
  s1_fxe_anc <- t1_val("T1-02", "fxe_state_cr2", "anchor")
  s1_fxe_alt <- t1_val("T1-02", "fxe_state_cr2", "alternative")

  sl_spl_anc <- t1_val("T1-03", "slope_spline", "anchor")
  sl_spl_alt <- t1_val("T1-03", "slope_spline", "alternative")
  sl_le20_alt <- t1_val("T1-03", "slope_le20", "alternative")
  sl_ev_alt <- t1_val("T1-03", "slope_evenfe", "alternative")

  gap_ev_anc <- t1_val("T1-03", "gap_evenfe", "anchor")
  gap_ev_alt <- t1_val("T1-03", "gap_evenfe", "alternative")

  rat_anc <- t1_val("T1-06", "int_rating_simul", "anchor")
  rat_alt <- t1_val("T1-06", "int_rating_simul", "alternative")

  data.frame(
    `Quantity and reanalysis (scale)` = c(
      "Study 1: Gender coefficient at 0 years, state clustering (model scale)",
      "Study 1: Interaction coefficient at 0 years, state clustering (model scale)",
      "Study 1: Yearly narrowing of probability gap, spline (pp/year)",
      "Study 1: Yearly narrowing of probability gap, years 1–20 model (pp/year)",
      "Study 1: Yearly narrowing of probability gap, even-year model (pp/year)",
      "Study 1: Early probability gap, even-year model (pp)",
      "Study 2: Rating interaction, simultaneous interval (1–5 scale)"
    ),
    `Original model, rerun (95% CI)` = c(
      fmt_compact(s1_gap_anc$estimate, s1_gap_anc$ci, 2L),
      fmt_compact(s1_fxe_anc$estimate, s1_fxe_anc$ci, 2L),
      fmt_compact_pp(sl_spl_anc$estimate, sl_spl_anc$ci, 2L),
      fmt_compact_pp(sl_spl_anc$estimate, sl_spl_anc$ci, 2L),
      fmt_compact_pp(sl_spl_anc$estimate, sl_spl_anc$ci, 2L),
      fmt_compact_pp(gap_ev_anc$estimate, gap_ev_anc$ci, 2L),
      fmt_compact(rat_anc$estimate, rat_anc$ci, 3L)
    ),
    `Reanalysis (95% CI)` = c(
      fmt_compact(s1_gap_alt$estimate, s1_gap_alt$ci, 2L),
      fmt_compact(s1_fxe_alt$estimate, s1_fxe_alt$ci, 2L),
      fmt_compact_pp(sl_spl_alt$estimate, sl_spl_alt$ci, 2L),
      fmt_compact_pp(sl_le20_alt$estimate, sl_le20_alt$ci, 2L),
      fmt_compact_pp(sl_ev_alt$estimate, sl_ev_alt$ci, 2L),
      fmt_compact_pp(gap_ev_alt$estimate, gap_ev_alt$ci, 2L),
      fmt_compact(rat_alt$estimate, rat_alt$ci, 3L)
    ),
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
}

# ---- Supplement Section A clean table builders ----
tbl_lock_supp <- function() {
  df <- tbl_lock()
  extra <- data.frame(
    Field = c("GitHub release URL", "Release published (UTC)"),
    Value = c(release_val("url"), release_val("published_at")),
    stringsAsFactors = FALSE
  )
  rbind(df, extra)
}

tbl_crosswalk <- function() {
  .rows(.b()$plan$checks, function(x, n) {
    meta <- .plain_check_meta[[x$id]]
    list(
      `Main-text name` = meta$name,
      `Check ID` = x$id,
      `Claims` = paste(vapply(x$legs, function(l) l$claim, ""), collapse = ", "),
      `Role` = paste(unique(vapply(x$legs, function(l) l$role, "")), collapse = "; "),
      `Standing` = paste(unique(.words(vapply(x$legs, function(l) l$standing, ""))), collapse = "; "),
      `Estimand relation` = paste(unique(.words(vapply(x$legs, function(l) l$estimand_relation, ""))), collapse = "; "),
      `Blinding` = .words(if (is.null(x$blinding)) "outcome_blind" else x$blinding)
    )
  }, "None")
}

# E17: restore verbatim extracts with journal + PDF locators alongside scorecard paraphrases.
tbl_claims_supp <- function() {
  .rows(.b()$plan$claims, function(x, n) {
    pdf_p <- as.integer(x$page)
    j_p <- pdf_p + 1286L
    list(
      Claim = x$id,
      `Verbatim extract` = paste0("\"", x$quote, "\" (p. ", j_p, "; PDF p. ", pdf_p, ")"),
      `Scorecard summary` = x$text,
      `How its parts combine` = x$logic
    )
  }, "No claims")
}

# E17: resolve registered alternatives directly from protocol/checks.json$choices (fixes B4 and B11).
tbl_choices_supp <- function() {
  plan_alts <- setNames(
    vapply(.b()$plan$choices, function(ch) if (!is.null(ch$alternative)) as.character(ch$alternative) else "—", ""),
    vapply(.b()$plan$choices, function(ch) ch$id, "")
  )
  .rows(.b()$verdicts$choices, function(x, n) {
    alt <- if (n %in% names(plan_alts)) unname(plan_alts[[n]]) else .choice_alt(n, x)
    list(
      Choice = n,
      `Original choice` = x$statement,
      `Registered alternative` = alt,
      `Claims` = paste(unlist(x$claims), collapse = ", "),
      `Position before results` = x$provisional_position,
      `Final position` = x$position,
      `Basis` = x$basis
    )
  }, "No contested choices")
}

# ---- Supplement Section B clean table builders ----
# E16: complete arm-specific losses and sub-samples without inferring why unassigned left.
tbl_sample_flow <- function() {
  t5_flow <- t1_root("T1-05", "flow")
  by_arm <- t5_flow$by_arm
  arm_get <- function(arm_name, field) {
    as.integer(Filter(function(a) identical(a$arm, arm_name), by_arm)[[1]][[field]])
  }
  n_unassigned <- arm_get("unassigned", "unassigned")
  n_failed_high <- arm_get("high", "failed")
  n_other_low <- arm_get("low", "other_gender")
  n_low <- arm_get("low", "included")
  n_high <- arm_get("high", "included")
  n_t4_restored <- sum(vapply(t1_root("T1-04", "changes"), function(r) as.integer(r$restored), integer(1)))

  data.frame(
    Study = c(
      "Study 1", "Study 1", "Study 1", "Study 1", "Study 1",
      "Study 2", "Study 2", "Study 2", "Study 2", "Study 2", "Study 2", "Study 2"
    ),
    Stage = c(
      "Main analysis panel (1920–2016, four feeder offices)",
      "Truncated female-event window (experience <= 20 years)",
      "Even-year election panel",
      "Current U.S. House members subset (Table S4 decomposition)",
      "Diagnostic rebuilt panel (T1-04 early-bird flags cleared; failed exact-key gate)",
      "Raw Qualtrics export",
      "Unassigned (no condition recorded)",
      "High-experience arm: failed both comprehension tries",
      "Low-experience arm: non-binary / other gender",
      "Analysed Study 2 sample (exact ID match with cleaned export)",
      "Broader free-response screen (T1-05 excluding Categories A and B)",
      "Question-order arms (T1-09 choice order)"
    ),
    Count = c(
      paste0(fmt_int(t1_root("T1-01", "n_rows")), " person-years; ", fmt_int(t1_root("T1-01", "anchor_info", "clusters")), " names; ", fmt_int(t1_root("T1-02", "n_states")), " states"),
      paste0(fmt_int(t1_root("T1-03", "models", "le20", "n")), " person-years"),
      paste0(fmt_int(t1_root("T1-03", "models", "evenfe", "n")), " person-years"),
      paste0(fmt_int(t1_root("T1-01", "house_no_race", "n")), " person-years"),
      paste0(fmt_int(t1_root("T1-04", "eb0", "n")), " person-years (", fmt_int(n_t4_restored), " restored opportunities)"),
      paste0(fmt_int(t5_flow$total), " responses"),
      paste0(fmt_int(n_unassigned), " responses"),
      paste0(fmt_int(n_failed_high), " responses"),
      paste0(fmt_int(n_other_low), " response"),
      paste0(fmt_int(t1_root("T1-05", "n_rows")), " participants (", fmt_int(n_low), " low, ", fmt_int(n_high), " high)"),
      paste0(fmt_int(t1_root("T1-05", "exclude_A_or_B", "decision", "n")), " participants (", fmt_int(t1_root("T1-05", "excluded_A")), " Cat. A, ", fmt_int(t1_root("T1-05", "excluded_A_or_B")), " Cat. B excluded)"),
      paste0(fmt_int(t1_root("T1-09", "first", "n")), " choice-first, ", fmt_int(t1_root("T1-09", "last", "n")), " expectations-first")
    ),
    stringsAsFactors = FALSE
  )
}

tbl_translation_map <- function() {
  data.frame(
    `Stata line` = c("1", "3", "4", "6", "8", "9"),
    `Released Stata command` = c(
      "`use gender_study1_cleaned_data.dta`",
      "`encode (Name), gen (id)`",
      "`encode State, gen (Stateid)`",
      "`cloglog ..., cluster (id)`",
      "`margins, at(TotalYearsServiceNoEBLD=(1(1)22) Gender=(0 1)) atmeans`",
      "`marginsplot`"
    ),
    `R translation in analysis/01_anchor/figure3.R` = c(
      "`haven::read_dta()` on the released Stata dataset",
      "Radix-sorted integer cluster IDs sharing a name across rows",
      "Radix-sorted state factor with Alabama as reference level",
      "`stats::glm(..., family = binomial(\"cloglog\"))` with `sandwich::vcovCL(type = \"HC0\", cadjust = TRUE)`",
      "Response-scale predictions at estimation-sample covariate means with analytic delta-method 95% normal CIs",
      "Summary extraction across years 1–20 for the seven Figure 3 targets"
    ),
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
}

# E18: show all three comparisons, mark MCSE-toleranced paper matches, and tie causes to their comparison + T2 ticket.
tbl_concordance_clean <- function() {
  values <- .b()$concordance$values
  .rows(values, function(x, n) {
    d <- .printed_decimals(x$original)
    why <- function(pair, mark_mcse = FALSE) {
      row <- x[[pair]]
      if (isTRUE(row$unavailable)) {
        if (identical(row$cause_code, "restricted_data")) "restricted data" else "source record unavailable"
      } else if (mark_mcse && identical(row$label, "Exact") && !is.null(row$difference) &&
                 as.numeric(row$difference) > 0.5 * 10^(-d) + 1e-12) {
        "Exact (MCSE)"
      } else {
        row$label
      }
    }
    cause_parts <- character(0)
    paper_cause <- unique(unlist(lapply(c("paper_vs_anchor", "paper_vs_recode"), function(p) x[[p]]$attribution$cause)))
    if (length(paper_cause)) {
      ev <- x$paper_vs_anchor$attribution$evidence
      tag <- if (!is.null(ev) && grepl("T2-01", ev)) "Vs. paper (T2-01)" else "Vs. paper"
      cause_parts <- c(cause_parts, paste0("[", tag, "] ", paste(paper_cause, collapse = "; ")))
    }
    run_cause <- x$anchor_vs_recode$attribution$cause
    if (!is.null(run_cause) && nzchar(run_cause)) {
      ev <- x$anchor_vs_recode$attribution$evidence
      tag <- if (!is.null(ev) && grepl("T2-02", ev)) "Orig. vs. recode (T2-02)" else "Orig. vs. recode"
      cause_parts <- c(cause_parts, paste0("[", tag, "] ", run_cause))
    }
    list(
      # Zero-width spaces after underscores let long identifiers wrap inside their column.
      `Target ID` = paste0("`", gsub("_", "_\u200b", n, fixed = TRUE), "`"),
      `Description` = if (!is.null(x$original$describes)) x$original$describes else "—",
      `Reported` = orig_val(n),
      `Original code` = .cell_value(x$reproduced$value),
      `Recode` = .cell_value(x$recode$value),
      `Vs. original` = why("paper_vs_anchor", mark_mcse = TRUE),
      `Vs. recode` = why("paper_vs_recode", mark_mcse = TRUE),
      `Orig. vs. recode` = why("anchor_vs_recode", mark_mcse = FALSE),
      `Attributed cause` = if (length(cause_parts)) paste(cause_parts, collapse = " ") else "—"
    )
  }, "No values")
}

# ---- Supplement Section C clean table builders ----
# E12, E13, E15: labelled units, zero-crossing precision, separated scoring benchmarks, unmistakable T1-04 diagnostics.
tbl_tier1_clean <- function() {
  legs <- .b()$verdicts$checks
  if (!length(legs)) return(data.frame(Entry = "No eligible check was locked."))

  cell_spec <- function(check_id, cell) {
    if (check_id %in% c("T1-01", "T1-02", "T1-04")) return(list(unit = "cloglog", scale = 1, digits = 3L))
    if (identical(check_id, "T1-03")) {
      if (grepl("^gap_", cell)) return(list(unit = "pp", scale = 100, digits = 2L))
      return(list(unit = "pp/yr", scale = 100, digits = 3L))
    }
    if (identical(check_id, "T1-05")) {
      if (grepl("rating", cell)) return(list(unit = "1–5 rating", scale = 1, digits = 3L))
      return(list(unit = "pp", scale = 100, digits = 1L))
    }
    if (identical(check_id, "T1-06")) return(list(unit = "1–5 rating", scale = 1, digits = 3L))
    if (check_id %in% c("T1-07", "T1-08")) return(list(unit = "pp", scale = 100, digits = 1L))
    if (identical(check_id, "T1-09")) {
      if (grepl("rating", cell)) return(list(unit = "1–5 rating", scale = 1, digits = 3L))
      return(list(unit = "pp", scale = 100, digits = 1L))
    }
    list(unit = "", scale = 1, digits = 3L)
  }

  fmt_side <- function(side, spec) {
    if (is.null(side) || is.null(side$estimate)) return("—")
    est <- spec$scale * .repro_number(side$estimate)
    ci <- spec$scale * c(.repro_number(side$ci[[1L]]), .repro_number(side$ci[[2L]]))
    paste0(fmt_num(est, spec$digits), " ", fmt_ci(ci, spec$digits))
  }

  fmt_ref <- function(check_id, cell, side, spec) {
    if (is.null(side) || is.null(side$estimate)) return("—")
    est <- spec$scale * .repro_number(side$estimate)
    ci <- spec$scale * c(.repro_number(side$ci[[1L]]), .repro_number(side$ci[[2L]]))
    w0 <- ci[2L] - ci[1L]
    if (!is.null(side$width_source)) {
      prefix <- if (identical(check_id, "T1-08")) "Pooled diff " else "Rerun diff "
      return(paste0(prefix, fmt_num(est, spec$digits), "; ref w0 = ", fmt_num(w0, spec$digits), " (−self)"))
    }
    if (identical(check_id, "T1-08")) {
      return(paste0("Pooled −self: ", fmt_num(est, spec$digits), " ", fmt_ci(ci, spec$digits)))
    }
    fmt_side(side, spec)
  }

  do.call(rbind, lapply(names(legs), function(k) {
    leg <- legs[[k]]
    run <- .b()$tier1[[leg$check]]$cells
    do.call(rbind, lapply(names(leg$cells), function(cell) {
      spec <- cell_spec(leg$check, cell)
      infeas <- identical(leg$cells[[cell]]$evidence_status, "infeasible")
      ev <- if (infeas) paste0("Infeasible: ", leg$cells[[cell]]$reason) else leg$cells[[cell]]$route
      alt_txt <- fmt_side(run[[cell]]$alternative, spec)
      if (infeas) alt_txt <- paste0("Diagnostic fit (failed gate): ", alt_txt)
      data.frame(
        Check = k,
        `Comparison (unit)` = paste0(.words(cell), " (", spec$unit, ")"),
        `Scoring reference (95% CI or width)` = fmt_ref(leg$check, cell, run[[cell]]$anchor, spec),
        `Alternative (95% CI)` = alt_txt,
        `Evidence` = ev,
        `Label` = paste0("`", leg$cells[[cell]]$label, "`"),
        `Basis` = leg$basis,
        check.names = FALSE,
        stringsAsFactors = FALSE
      )
    }))
  }))
}

# E15, E22: comprehensive scalar supplementary cells & diagnostics across T1-01 to T1-09.
tbl_extra_diagnostics <- function() {
  t1_y1a <- t1_root("T1-01", "anchor", "year1_gap")
  t1_y1o <- t1_root("T1-01", "office_curves", "year1_gap")
  t1_gy <- t1_root("T1-01", "gender_x_year", "fxe")
  t1_cy <- t1_root("T1-01", "cum_year", "fxe")
  t1_hn <- t1_root("T1-01", "house_no_race", "fxe")
  t1_hr <- t1_root("T1-01", "house_with_race", "fxe")

  t2_sa_g <- t1_root("T1-02", "reported", "state_anchor_type", "female_gap")
  t2_sa <- t1_root("T1-02", "reported", "state_anchor_type", "fxe")
  t2_tw_g <- t1_root("T1-02", "reported", "twoway_namestate_stateyear", "female_gap")
  t2_tw <- t1_root("T1-02", "reported", "twoway_namestate_stateyear", "fxe")
  t2_ns_g <- t1_root("T1-02", "reported", "namestate_only", "female_gap")
  t2_ns <- t1_root("T1-02", "reported", "namestate_only", "fxe")
  t2_jk_g <- t1_root("T1-02", "reported", "name_cv3_jackknife", "female_gap")
  t2_jk <- t1_root("T1-02", "reported", "name_cv3_jackknife", "fxe")

  t3_le_g <- t1_root("T1-03", "models", "le20", "female_gap")
  t3_le <- t1_root("T1-03", "models", "le20", "fxe")
  t3_ev_g <- t1_root("T1-03", "models", "evenfe", "female_gap")
  t3_ev <- t1_root("T1-03", "models", "evenfe", "fxe")

  t4_eb_y1 <- t1_root("T1-04", "eb0", "year1_gap")
  t4_cl_g <- t1_root("T1-04", "clock_all_service", "female_gap")
  t4_cl_f <- t1_root("T1-04", "clock_all_service", "fxe")
  t4_cl_y1 <- t1_root("T1-04", "clock_all_service", "year1_gap")

  t5_exA_ch <- t1_root("T1-05", "exclude_A", "decision", "choice")
  t5_exA_cc <- t1_root("T1-05", "exclude_A", "decision", "choice_contrast")
  t5_ab <- t1_root("T1-05", "exclude_A_or_B", "decision", "rating")
  t5_ab_rc <- t1_root("T1-05", "exclude_A_or_B", "decision", "rating_contrast")
  t5_ab_ch <- t1_root("T1-05", "exclude_A_or_B", "decision", "choice")
  t5_ab_cc <- t1_root("T1-05", "exclude_A_or_B", "decision", "choice_contrast")
  t5_ab_m1 <- t1_root("T1-05", "exclude_A_or_B", "mediation", "norm", "indirect1")

  t6_ch <- t1_root("T1-06", "int_choice_simul")

  t7_s1n <- t1_root("T1-07", "anchor", "norm", "indirect1")
  t7_s2n <- t1_root("T1-07", "anchor", "norm", "indirect2")
  t7_s1p <- t1_root("T1-07", "anchor", "perc", "indirect1")
  t7_s2p <- t1_root("T1-07", "anchor", "perc", "indirect2")
  t7_pc <- t1_root("T1-07", "diff_perc")
  t7_4i <- t1_root("T1-07", "diff_4item", "norm", "diff")
  t7_ns <- t1_root("T1-07", "diff_noskills", "norm", "diff")
  t7_ns_s <- t1_root("T1-07", "negative_self_noskills")

  t8_sm <- t1_root("T1-08", "factorial", "norm", "self_men")
  t8_sw <- t1_root("T1-08", "factorial", "norm", "self_women")
  t8_om <- t1_root("T1-08", "factorial", "norm", "other_men")
  t8_ow <- t1_root("T1-08", "factorial", "norm", "other_women")
  t8_io <- t1_root("T1-08", "factorial", "norm", "imm_other")
  t8_ss <- t1_root("T1-08", "single_mediator_self", "norm", "imm")
  t8_ssm <- t1_root("T1-08", "single_mediator_self", "norm", "men")
  t8_ssw <- t1_root("T1-08", "single_mediator_self", "norm", "women")
  t8_so <- t1_root("T1-08", "single_mediator_other", "norm", "imm")
  t8_som <- t1_root("T1-08", "single_mediator_other", "norm", "men")
  t8_sow <- t1_root("T1-08", "single_mediator_other", "norm", "women")
  t8_br_s <- t1_root("T1-08", "bridging_contrast_times_within_cell_slope", "perc", "self")
  t8_br_o <- t1_root("T1-08", "bridging_contrast_times_within_cell_slope", "perc", "other")
  t8_br_d <- t1_root("T1-08", "bridging_contrast_times_within_cell_slope", "perc", "diff")

  t9_la <- t1_root("T1-09", "last", "rating")
  t9_3r <- t1_root("T1-09", "threeway_first_minus_last", "rating")
  t9_ch_f <- t1_root("T1-09", "first", "choice")
  t9_ch_l <- t1_root("T1-09", "last", "choice")
  t9_3c <- t1_root("T1-09", "threeway_first_minus_last", "choice")
  t9_cf <- t1_root("T1-09", "choice_order", "norm", "self_first")
  t9_cl <- t1_root("T1-09", "choice_order", "norm", "self_last")
  t9_of <- t1_root("T1-09", "choice_order", "norm", "other_first")
  t9_ol <- t1_root("T1-09", "choice_order", "norm", "other_last")
  t9_dl <- t1_root("T1-09", "delta_indirect_self_first_minus_last")
  t9_dv_f <- t1_root("T1-09", "DV_order", "norm", "diff_first")
  t9_dv_l <- t1_root("T1-09", "DV_order", "norm", "diff_last")
  t9_dv_d <- t1_root("T1-09", "DV_order", "norm", "delta_diff")

  n_ab <- fmt_int(t1_root("T1-05", "exclude_A_or_B", "decision", "n"))
  n_f <- fmt_int(t1_root("T1-09", "first", "n"))
  n_l <- fmt_int(t1_root("T1-09", "last", "n"))

  data.frame(
    Check = c(
      rep("T1-01", 6),
      rep("T1-02", 8),
      rep("T1-03", 4),
      rep("T1-04", 4),
      rep("T1-05", 8),
      "T1-06",
      rep("T1-07", 8),
      rep("T1-08", 14),
      rep("T1-09", 13)
    ),
    `Supplementary quantity` = c(
      "Observed year-1 gender gap, original model (cloglog, men minus women)",
      "Observed year-1 gender gap, office-specific curves (cloglog, men minus women)",
      "Linear interaction with gender-by-year trend (cloglog)",
      "Linear interaction with year-by-experience curves (cloglog)",
      "House-only linear interaction without race control (cloglog)",
      "House-only linear interaction with race control (cloglog)",
      "Zero-service gender coefficient, asymptotic state clustering (cloglog)",
      "Linear interaction, asymptotic state clustering (cloglog)",
      "Zero-service gender coefficient, two-way person and state-year clustering (cloglog)",
      "Linear interaction, two-way person and state-year clustering (cloglog)",
      "Zero-service gender coefficient, state-qualified person clustering (cloglog)",
      "Linear interaction, state-qualified person clustering (cloglog)",
      "Zero-service gender coefficient, person jackknife covariance (cloglog)",
      "Linear interaction, person jackknife covariance (cloglog)",
      "Link-scale zero-service gender coefficient on years 1–20 (cloglog)",
      paste0("Link-scale linear interaction on years 1–20 (cloglog, p ", fmt_p(t3_le$p), ")"),
      "Link-scale zero-service gender coefficient, even-year FE (cloglog)",
      paste0("Link-scale linear interaction, even-year FE (cloglog, p ", fmt_p(t3_ev$p), ")"),
      "Diagnostic only (failed gate): year-1 gap with early-bird flags cleared (cloglog)",
      "Diagnostic only (failed gate): zero-service gender coeff., all-service clock (cloglog)",
      "Diagnostic only (failed gate): linear interaction, all-service clock (cloglog)",
      "Diagnostic only (failed gate): year-1 gap, all-service clock (cloglog)",
      "Blinded free-response coding Cohen's kappa for Category A",
      "Binary-choice interaction excluding Category A (identical to anchor, logit)",
      "Binary-choice focal contrast excluding Category A (identical to anchor, logit)",
      paste0("Rating interaction excluding Categories A and B (n = ", n_ab, ", 1–5)"),
      paste0("Rating focal contrast excluding Categories A and B (n = ", n_ab, ", 1–5)"),
      paste0("Binary-choice interaction excluding Categories A and B (n = ", n_ab, ", logit)"),
      paste0("Binary-choice focal contrast excluding Categories A and B (n = ", n_ab, ", logit)"),
      paste0("Pooled self-expectations indirect path excluding Categories A and B (n = ", n_ab, ", pp)"),
      "Binary-choice interaction, simultaneous 95% family CI (logit, 96.9% individual)",
      "Pooled self-expectations indirect effect, normal bootstrap (pp)",
      "Pooled colleagues'-expectations indirect effect, normal bootstrap (pp)",
      "Pooled self-expectations indirect effect, percentile bootstrap (pp)",
      "Pooled colleagues'-expectations indirect effect, percentile bootstrap (pp)",
      "Pooled pathway difference (others minus self), percentile bootstrap (pp)",
      "Pooled pathway difference, 4-item colleague scale excluding vote item (pp)",
      "Pooled pathway difference, parallel skills item removed from both composites (pp)",
      "Pooled sign-reversed self indirect path, parallel skills item removed from both (pp)",
      "Factorial self-expectations indirect effect, men (normal bootstrap, pp)",
      "Factorial self-expectations indirect effect, women (normal bootstrap, pp)",
      "Factorial colleagues'-expectations indirect effect, men (normal bootstrap, pp)",
      "Factorial colleagues'-expectations indirect effect, women (normal bootstrap, pp)",
      "Factorial colleagues'-expectations IMM (normal bootstrap, pp)",
      "Single-mediator factorial IMM, self-expectations (normal bootstrap, pp)",
      "Single-mediator self-expectations indirect effect, men (normal bootstrap, pp)",
      "Single-mediator self-expectations indirect effect, women (normal bootstrap, pp)",
      "Single-mediator factorial IMM, colleagues' expectations (normal bootstrap, pp)",
      "Single-mediator colleagues'-expectations indirect effect, men (normal bootstrap, pp)",
      "Single-mediator colleagues'-expectations indirect effect, women (normal bootstrap, pp)",
      "Within-cell-slope bridging: pooled self-expectations pathway (percentile, pp)",
      "Within-cell-slope bridging: pooled colleagues'-expectations pathway (percentile, pp)",
      "Within-cell-slope bridging: pathway difference, others minus self (percentile, pp)",
      paste0("Rating interaction, expectations-first arm (n = ", n_l, ", 1–5)"),
      "Three-way choice-order interaction on rating (choice-first minus expectations-first)",
      paste0("Binary-choice interaction, choice-first arm (n = ", n_f, ", logit)"),
      paste0("Binary-choice interaction, expectations-first arm (n = ", n_l, ", logit)"),
      "Three-way choice-order interaction on binary choice (logit)",
      "Pooled self-expectations indirect effect, choice-first arm (normal bootstrap, pp)",
      "Pooled self-expectations indirect effect, expectations-first arm (normal bootstrap, pp)",
      "Pooled colleagues'-expectations indirect effect, choice-first arm (normal, pp)",
      "Pooled colleagues'-expectations indirect effect, expectations-first arm (normal, pp)",
      "Difference in self indirect effect by choice order (first minus last, percentile, pp)",
      "Pathway difference (others minus self), self-items-first order (normal, pp)",
      "Pathway difference (others minus self), colleagues-items-first order (normal, pp)",
      "Between-arm difference in pathway contrast by expectation order (normal, pp)"
    ),
    `Estimate (95% CI)` = c(
      fmt_compact(t1_y1a$estimate, t1_y1a$ci, 3L),
      fmt_compact(t1_y1o$estimate, t1_y1o$ci, 3L),
      fmt_compact(t1_gy$estimate, t1_gy$ci, 3L),
      fmt_compact(t1_cy$estimate, t1_cy$ci, 3L),
      fmt_compact(t1_hn$estimate, t1_hn$ci, 3L),
      fmt_compact(t1_hr$estimate, t1_hr$ci, 3L),
      fmt_compact(t2_sa_g$estimate, t2_sa_g$ci, 3L),
      fmt_compact(t2_sa$estimate, t2_sa$ci, 3L),
      fmt_compact(t2_tw_g$estimate, t2_tw_g$ci, 3L),
      fmt_compact(t2_tw$estimate, t2_tw$ci, 3L),
      fmt_compact(t2_ns_g$estimate, t2_ns_g$ci, 3L),
      fmt_compact(t2_ns$estimate, t2_ns$ci, 3L),
      fmt_compact(t2_jk_g$estimate, t2_jk_g$ci, 3L),
      fmt_compact(t2_jk$estimate, t2_jk$ci, 3L),
      fmt_compact(t3_le_g$estimate, t3_le_g$ci, 3L),
      fmt_compact(t3_le$estimate, t3_le$ci, 3L),
      fmt_compact(t3_ev_g$estimate, t3_ev_g$ci, 3L),
      fmt_compact(t3_ev$estimate, t3_ev$ci, 3L),
      fmt_compact(t4_eb_y1$estimate, t4_eb_y1$ci, 3L),
      fmt_compact(t4_cl_g$estimate, t4_cl_g$ci, 3L),
      fmt_compact(t4_cl_f$estimate, t4_cl_f$ci, 3L),
      fmt_compact(t4_cl_y1$estimate, t4_cl_y1$ci, 3L),
      "Undefined (0 Cat. A in both coders; 100% agreement)",
      fmt_compact(t5_exA_ch$estimate, t5_exA_ch$ci, 3L),
      fmt_compact(t5_exA_cc$estimate, t5_exA_cc$ci, 3L),
      fmt_compact(t5_ab$estimate, t5_ab$ci, 3L),
      fmt_compact(t5_ab_rc$estimate, t5_ab_rc$ci, 3L),
      fmt_compact(t5_ab_ch$estimate, t5_ab_ch$ci, 3L),
      fmt_compact(t5_ab_cc$estimate, t5_ab_cc$ci, 3L),
      fmt_compact_pp(t5_ab_m1$estimate, t5_ab_m1$ci, 1L),
      fmt_compact(t6_ch$estimate, t6_ch$ci, 3L),
      fmt_compact_pp(t7_s1n$estimate, t7_s1n$ci, 1L),
      fmt_compact_pp(t7_s2n$estimate, t7_s2n$ci, 1L),
      fmt_compact_pp(t7_s1p$estimate, t7_s1p$ci, 1L),
      fmt_compact_pp(t7_s2p$estimate, t7_s2p$ci, 1L),
      fmt_compact_pp(t7_pc$estimate, t7_pc$ci, 1L),
      fmt_compact_pp(t7_4i$estimate, t7_4i$ci, 1L),
      fmt_compact_pp(t7_ns$estimate, t7_ns$ci, 1L),
      fmt_compact_pp(t7_ns_s$estimate, t7_ns_s$ci, 1L),
      fmt_compact_pp(t8_sm$estimate, t8_sm$ci, 1L),
      fmt_compact_pp(t8_sw$estimate, t8_sw$ci, 1L),
      fmt_compact_pp(t8_om$estimate, t8_om$ci, 1L),
      fmt_compact_pp(t8_ow$estimate, t8_ow$ci, 1L),
      fmt_compact_pp(t8_io$estimate, t8_io$ci, 1L),
      fmt_compact_pp(t8_ss$estimate, t8_ss$ci, 1L),
      fmt_compact_pp(t8_ssm$estimate, t8_ssm$ci, 1L),
      fmt_compact_pp(t8_ssw$estimate, t8_ssw$ci, 1L),
      fmt_compact_pp(t8_so$estimate, t8_so$ci, 1L),
      fmt_compact_pp(t8_som$estimate, t8_som$ci, 1L),
      fmt_compact_pp(t8_sow$estimate, t8_sow$ci, 1L),
      fmt_compact_pp(t8_br_s$estimate, t8_br_s$ci, 1L),
      fmt_compact_pp(t8_br_o$estimate, t8_br_o$ci, 1L),
      fmt_compact_pp(t8_br_d$estimate, t8_br_d$ci, 1L),
      fmt_compact(t9_la$estimate, t9_la$ci, 3L),
      fmt_compact(t9_3r$estimate, t9_3r$ci, 3L),
      fmt_compact(t9_ch_f$estimate, t9_ch_f$ci, 3L),
      fmt_compact(t9_ch_l$estimate, t9_ch_l$ci, 3L),
      fmt_compact(t9_3c$estimate, t9_3c$ci, 3L),
      fmt_compact_pp(t9_cf$estimate, t9_cf$ci, 1L),
      fmt_compact_pp(t9_cl$estimate, t9_cl$ci, 1L),
      fmt_compact_pp(t9_of$estimate, t9_of$ci, 1L),
      fmt_compact_pp(t9_ol$estimate, t9_ol$ci, 1L),
      fmt_compact_pp(t9_dl$estimate, t9_dl$ci, 1L),
      fmt_compact_pp(t9_dv_f$estimate, t9_dv_f$ci, 1L),
      fmt_compact_pp(t9_dv_l$estimate, t9_dv_l$ci, 1L),
      fmt_compact_pp(t9_dv_d$estimate, t9_dv_d$ci, 1L)
    ),
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
}

# E15: T1-01 office support + T1-04 diagnostic movements by office and gender.
tbl_s1_office_support <- function() {
  sup <- t1_root("T1-01", "support_by_office_gender")
  chg <- t1_root("T1-04", "changes")
  offices <- c("House", "LtGov", "AG", "SecState")
  office_lbl <- c(House = "U.S. House", LtGov = "Lt. Governor", AG = "Attorney General", SecState = "Secretary of State")
  find_sup <- function(off, g, per) Filter(function(r) identical(r$office, off) && identical(as.integer(r$Gender), g) && identical(r$period, per), sup)[[1]]
  find_chg <- function(off, g) Filter(function(r) identical(r$office, off) && identical(as.integer(r$Gender), g), chg)[[1]]

  rows <- list()
  for (g in c(0L, 1L)) {
    glbl <- if (g == 0L) "Men" else "Women"
    for (off in offices) {
      e <- find_sup(off, g, "early")
      l <- find_sup(off, g, "later")
      c4 <- find_chg(off, g)
      rows[[length(rows) + 1L]] <- list(
        Gender = glbl,
        Office = unname(office_lbl[[off]]),
        `Years 1–9 (opps / names / events)` = paste0(fmt_int(e$opportunities), " / ", fmt_int(e$names), " / ", fmt_int(e$events)),
        `Years 10+ (opps / names / events)` = paste0(fmt_int(l$opportunities), " / ", fmt_int(l$names), " / ", fmt_int(l$events)),
        `T1-04 restored opps (events)` = paste0(fmt_int(c4$restored), " (", fmt_int(c4$events), ")"),
        `T1-04 shifted rows (events)` = paste0(fmt_int(c4$shifted_rows), " (", fmt_int(c4$shifted_events), ")"),
        `T1-04 moves across yr 1 / 5 / 9` = paste0(fmt_int(c4$across_1), " / ", fmt_int(c4$across_5), " / ", fmt_int(c4$across_9))
      )
    }
  }
  do.call(rbind, lapply(rows, as.data.frame, check.names = FALSE, stringsAsFactors = FALSE))
}

# E15: T1-02 contrast-specific Satterthwaite df and Table A1 derivative SEs across covariances.
tbl_s1_cov_df <- function() {
  st <- t1_root("T1-02", "state")
  ta1 <- t1_root("T1-02", "ta1_diff_se_by_covariance")
  rep2 <- t1_root("T1-02", "reported")
  anc2 <- t1_root("T1-02", "anchor")

  make_row <- function(label, est, df_val, ses) {
    data.frame(
      Contrast = label,
      Estimate = fmt_num(est, 3L),
      `CR2 Satterthwaite df` = fmt_num(df_val, 2L),
      `Anchor SE` = fmt_num(ses[1], 3L),
      `State CR2 SE` = fmt_num(ses[2], 3L),
      `State asymp. SE` = fmt_num(ses[3], 3L),
      `Two-way SE` = fmt_num(ses[4], 3L),
      `Name-State SE` = fmt_num(ses[5], 3L),
      `Jackknife SE` = fmt_num(ses[6], 3L),
      check.names = FALSE,
      stringsAsFactors = FALSE
    )
  }

  out <- list(
    make_row("Gender coeff. at 0 yrs (−Female)", st$female_gap$estimate, st$female_gap$df,
             c(anc2$female_gap$se, st$female_gap$se, rep2$state_anchor_type$female_gap$se,
               rep2$twoway_namestate_stateyear$female_gap$se, rep2$namestate_only$female_gap$se, rep2$name_cv3_jackknife$female_gap$se)),
    make_row("Linear interaction at 0 yrs (F×E)", st$fxe$estimate, st$fxe$df,
             c(anc2$fxe$se, st$fxe$se, rep2$state_anchor_type$fxe$se,
               rep2$twoway_namestate_stateyear$fxe$se, rep2$namestate_only$fxe$se, rep2$name_cv3_jackknife$fxe$se))
  )
  for (yr in 1:9) {
    key <- sprintf("deriv_y%02d", yr)
    out[[length(out) + 1L]] <- make_row(
      paste0("Slope diff., year ", yr),
      st[[key]]$estimate,
      st[[key]]$df,
      c(ta1$anchor[[yr]], ta1$state[[yr]], ta1$state_anchor_type[[yr]],
        ta1$twoway_namestate_stateyear[[yr]], ta1$namestate_only[[yr]], ta1$name_cv3_jackknife[[yr]])
    )
  }
  do.call(rbind, out)
}

# E15: T1-03 yearly probability gaps (yrs 1–20) and T1-01 later slope differences (yrs 10–20).
tbl_s1_yearly_gaps <- function() {
  g_at <- t1_root("T1-03", "atmeans", "yearly_gap")
  g_m1 <- t1_root("T1-03", "models", "m1_ame", "yearly_gap")
  g_sp <- t1_root("T1-03", "models", "spline", "yearly_gap")
  g_20 <- t1_root("T1-03", "models", "le20", "yearly_gap")
  g_ev <- t1_root("T1-03", "models", "evenfe", "yearly_gap")
  d_anc <- t1_root("T1-01", "anchor")
  d_off <- t1_root("T1-01", "office_curves")

  do.call(rbind, lapply(1:20, function(yr) {
    k <- sprintf("deriv_y%02d", yr)
    data.frame(
      Year = as.character(yr),
      `At-means gap (pp)` = fmt_compact_pp(g_at[[yr]]$estimate, g_at[[yr]]$ci, 2L),
      `Row-avg. quad. gap (pp)` = fmt_compact_pp(g_m1[[yr]]$estimate, g_m1[[yr]]$ci, 2L),
      `Natural spline gap (pp)` = fmt_compact_pp(g_sp[[yr]]$estimate, g_sp[[yr]]$ci, 2L),
      `Years 1–20 gap (pp)` = fmt_compact_pp(g_20[[yr]]$estimate, g_20[[yr]]$ci, 2L),
      `Even-year FE gap (pp)` = fmt_compact_pp(g_ev[[yr]]$estimate, g_ev[[yr]]$ci, 2L),
      `T1-01 anchor slope (cloglog)` = if (yr >= 10L) fmt_compact(d_anc[[k]]$estimate, d_anc[[k]]$ci, 3L) else "See Fig. 2",
      `T1-01 office slope (cloglog)` = if (yr >= 10L) fmt_compact(d_off[[k]]$estimate, d_off[[k]]$ci, 3L) else "See Fig. 2",
      check.names = FALSE,
      stringsAsFactors = FALSE
    )
  }))
}

# E15: T1-05 blinded coding counts by cell + T1-09 condition × gender × choice-order cell counts.
tbl_s2_cell_counts <- function() {
  c5 <- t1_root("T1-05", "counts_by_cell")
  c9 <- t1_root("T1-09", "cell_counts")
  get5 <- function(cond, gen, cat) Filter(function(r) identical(r$condition, cond) && identical(r$gender, gen) && identical(r$category, cat), c5)[[1]]$Freq
  get9 <- function(cond, gen, ord) Filter(function(r) identical(r$condition, cond) && identical(r$male, gen) && identical(r$choice_order, ord), c9)[[1]]$Freq

  combos <- list(
    c("low", "female", "Low (3 yrs)", "Women"),
    c("low", "male", "Low (3 yrs)", "Men"),
    c("high", "female", "High (12 yrs)", "Women"),
    c("high", "male", "High (12 yrs)", "Men")
  )
  do.call(rbind, lapply(combos, function(x) {
    a <- get5(x[1], x[2], "A")
    b <- get5(x[1], x[2], "B")
    c_val <- get5(x[1], x[2], "C")
    f_ord <- get9(x[1], x[2], "first")
    l_ord <- get9(x[1], x[2], "last")
    data.frame(
      `Tenure condition` = x[3],
      Gender = x[4],
      `Total n` = fmt_int(a + b + c_val),
      `T1-05 Cat. A` = fmt_int(a),
      `T1-05 Cat. B` = fmt_int(b),
      `T1-05 Cat. C` = fmt_int(c_val),
      `T1-09 Choice first` = fmt_int(f_ord),
      `T1-09 Expectations first` = fmt_int(l_ord),
      check.names = FALSE,
      stringsAsFactors = FALSE
    )
  }))
}

# E15: compact operational specifications covering transformations, interval types, gates, and fallback triggers.
tbl_ops_specs <- function() {
  c_val <- fmt_num(t1_root("T1-06", "critical"), 4L)
  t_val <- fmt_num(qt(pnorm(t1_root("T1-06", "critical")), 409), 4L)
  data.frame(
    Check = c("T1-01", "T1-02", "T1-03", "T1-04", "T1-05", "T1-06", "T1-07", "T1-08", "T1-09"),
    `Exact transformation and estimand` = c(
      "Model 1 + (LtGov, AG, SecState) × (E, E²); −f, g, and g + 2e·h for e = 1–9.",
      "Unchanged Model 1 fit; state-clustered CR2 covariance on −f, g, and g + 2e·h (e = 1–9).",
      "Probability gap G = mean(men − women, e = 1–5) and narrowing S = (year-1 gap − year-10 gap)/9 across at-means, row-averaged quadratic, natural spline, E <= 20, and even-year FE.",
      "Rebuild from 4 source tables, set remaining early-bird flags to 0, recompute service, refit Model 1 (−f, g).",
      "Double-code 413 free responses blind to outcomes (Cat. A nonsensical, B no reason, C compliant); drop Cat. A and refit Study 2.",
      "Paired-influence correlation ρ between rating L and logit interaction; solve Pr(max(|Z1|, |Z2|) <= c) = .95 via mvtnorm TVPACK.",
      "Add pathway difference (a2·b2 − a1·b1, others minus self) to unchanged lavaan mediation on binary choice (linear probability).",
      "Four-cell factorial mediation (low tenure, female, and interaction) with common second-stage slopes; self and difference moderated-mediation indices.",
      "Split Study 2 by randomised choice order (2-group lavaan mediation; within-arm ANOVA/logit) and expectation-item order."
    ),
    `Interval family` = c(
      "95% Name-clustered normal Wald (−f, g) and t(25,645) (derivs).",
      "95% state CR2 Satterthwaite t intervals (50 state clusters).",
      "95% Name-clustered analytic delta-method normal CIs (cross-checked via marginaleffects).",
      "95% Name-clustered normal Wald (−f, g).",
      "95% t(N − 4) rating, Welch t contrast, normal bootstrap (5,000 draws, seed 89126).",
      paste0("95% simultaneous family CI (c = ", c_val, " logit; t(409) = ", t_val, " rating)."),
      "95% normal bootstrap primary (5,000 draws, seed 89126; seed 2024 replicate); percentile reported.",
      "95% normal and percentile bootstrap (5,000 draws, seed 89126); bridging uses percentile.",
      "95% t(n − 4) rating and normal/percentile bootstrap (5,000 draws, seed 89126)."
    ),
    `Selection gates and fallback triggers` = c(
      "Converged, 1 office/row, |b| < 15, SE < 10, PD cov. F1 (maxit = 100 GLM) if non-converged at 25 iters (unused).",
      "Exact point match (<= 1e−10), finite positive CR2 var & df. F1 (CR1, t(49)) on CR2 error (unused).",
      "Converged, SE < 10, delta/marginaleffects rel. diff <= 1e−6. F1 (ns df = 3) triggered when df = 4 tail SE > 10.",
      "Exact key & field match with released 25,646-row panel. No fallback; key failure -> infeasible.",
      "Pre-analysis coding hashes; holds by identity if 0 Cat. A. F1 (adjudicator) if kappa < .70; F2 (10,000 draws) if >1% fail (unused).",
      "Converged, t² = F, valid ρ, prob. error < 1e−6. F1 (Bonferroni 97.5%) on solver error (unused).",
      "Converged, self < 0, <=1% failed draws, seed agreement & 3-MCSE resolution. F1 (10k) / F2 (50k) unused.",
      "Converged, a3 = DiD, t² = F, OLS match, <=1% failed draws. F1 (10,000 draws) unused.",
      "Each of 8 cells >= 15 rows, converged, <=1% failed draws. F1 (10,000 draws) unused."
    ),
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
}

# ---- Supplement Section E clean table builders ----
# E19, E21: preserve pre-registration rationales as planning judgements and add accuracy notes.
tbl_considered_clean <- function() {
  df <- tbl_considered()
  df[] <- lapply(df, function(v) gsub("diff_perc", "`diff_perc`", as.character(v), fixed = TRUE))
  idx_ord <- grep("^Ordinal model for the rating", df$Proposal)
  if (length(idx_ord) == 1L) {
    df[["Reason not run"]][idx_ord] <- paste0(
      "Pre-registration planning judgement: \"", df[["Reason not run"]][idx_ord], "\" ",
      "(Note: men's observed rating change was positive and uncertain, p. 1300; a non-significant simple effect cannot establish zero or rule out scale dependence under every monotone recoding, and no ordinal model was tested.)"
    )
  }
  idx_med <- grep("^Mediation on the likelihood rating", df$Proposal)
  if (length(idx_med) == 1L) {
    df[["Reason not run"]][idx_med] <- paste0(
      "Pre-registration planning judgement: \"", df[["Reason not run"]][idx_med], "\" ",
      "(Note: AsPredicted #89126 names \"choice to run\" without expressly excluding the rating; the binary outcome reflects Wald et al., 2024, p. 1301 and this reproduction plan's reading.)"
    )
  }
  names(df)[2] <- "Pre-registration rationale (with post-hoc clarifications)"
  df
}

tbl_dissent_clean <- function() {
  df <- tbl_dissent()
  df[] <- lapply(df, function(v) gsub("sub-claim Untested", "sub-claim untested", as.character(v), fixed = TRUE))
  df
}

# ---- Supplement Section F clean table builders ----
# E20: distinguish recorded completion from planned subsequent roles and include T1-05 blinded coders.
.planned_roles_6b <- c("6D", "6E", "7")

tbl_models_supp <- function() {
  df <- tbl_models()
  df$Status <- ifelse(df$Role %in% .planned_roles_6b, "Planned (subsequent stage)", "Completed")
  coders <- data.frame(
    Role = c("T1-05 coder 1", "T1-05 coder 2"),
    Provider = c("codex", "claudeAgent"),
    Model = c("gpt-6.3-astra", "claude-opus-5-5"),
    Effort = c("blinded free-text instance", "blinded free-text instance"),
    `CRediT contribution` = c(
      "Data curation, Investigation (blinded Study 2 free-response coding)",
      "Data curation, Investigation (blinded Study 2 free-response coding)"
    ),
    Status = c("Completed", "Completed"),
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
  rbind(df, coders)
}

tbl_credit_supp <- function() {
  df <- tbl_models_supp()
  models_u <- unique(df$Model)
  .rows(setNames(as.list(models_u), models_u), function(m, n) {
    sub_df <- df[df$Model == m, , drop = FALSE]
    done <- sub_df[sub_df$Status == "Completed", , drop = FALSE]
    plan <- sub_df[sub_df$Status != "Completed", , drop = FALSE]
    done_txt <- if (nrow(done)) paste(paste0(done[["CRediT contribution"]], " [", done$Role, "]"), collapse = "; ") else "—"
    plan_txt <- if (nrow(plan)) paste(paste0(plan[["CRediT contribution"]], " [", plan$Role, "]"), collapse = "; ") else "—"
    list(
      Model = m,
      `Completed CRediT contributions` = done_txt,
      `Planned subsequent roles` = plan_txt
    )
  }, "None recorded")
}
