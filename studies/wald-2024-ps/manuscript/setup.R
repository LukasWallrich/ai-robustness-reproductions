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
    change = "Cluster standard errors by state with Satterthwaite degrees of freedom."
  ),
  `T1-03` = list(
    name = "Flexible probability curves",
    threat = "One quadratic spans all tenure though no woman ran past year 20; closure uses at-means bands.",
    change = "Estimate row-averaged probability gaps (years 1–5) and narrowing (years 1–10) under quadratic, spline, years 1–20, and even-year fixed effects."
  ),
  `T1-04` = list(
    name = "Imputed service start dates",
    threat = "Eligibility and service exclude imputed early-bird years in executive offices.",
    change = "Rebuild panel from sources, clear remaining early-bird flags, and refit."
  ),
  `T1-05` = list(
    name = "Blinded free-response screen",
    threat = "Preregistered nonsensical-text filter absent from the released script.",
    change = "Double-code all responses blind to outcomes, exclude nonsensical entries, and rerun."
  ),
  `T1-06` = list(
    name = "Simultaneous two-measure test",
    threat = "Rating and binary choice had equal standing, yet only rating cleared .05.",
    change = "Compute a correlation-calibrated simultaneous 95% CI for both interaction tests."
  ),
  `T1-07` = list(
    name = "Direct pathway contrast",
    threat = "Comparative mediation claim lacked a direct test of the pathway difference.",
    change = "Add the colleagues-minus-self indirect-effect contrast to the mediation model."
  ),
  `T1-08` = list(
    name = "Preregistered factorial mediation",
    threat = "Pooled contrast mixes experience main effects with gender moderation.",
    change = "Estimate the preregistered four-cell factorial moderated-mediation model."
  ),
  `T1-09` = list(
    name = "Question-order separation",
    threat = "Randomised page order pooled expectations-first and choice-first arms.",
    change = "Estimate rating interaction in choice-first arm and mediation in expectations-first arm."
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

# Fixed eight-row comparison table for main-text Results (blueprint_gate.md).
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

  med_pool <- t1_root("T1-07", "anchor", "norm", "indirect1")
  med_fact <- t1_root("T1-08", "factorial", "norm", "imm_self")

  data.frame(
    `Comparison (scale)` = c(
      "Study 1: Early-career gap, state clustering (cloglog)",
      "Study 1: Experience-slope difference, state clustering (cloglog)",
      "Study 1: Yearly probability narrowing, natural spline (pp/yr)",
      "Study 1: Yearly probability narrowing, years 1–20 (pp/yr)",
      "Study 1: Yearly probability narrowing, even-year fixed effects (pp/yr)",
      "Study 1: Early-career probability gap, even-year fixed effects (pp)",
      "Study 2: Likelihood-rating interaction, joint two-measure CI (1–5)",
      "Study 2: Self-expectations pathway, pooled vs. factorial gender difference (pp)"
    ),
    `Reported specification (95% CI)` = c(
      fmt_compact(s1_gap_anc$estimate, s1_gap_anc$ci, 2L),
      fmt_compact(s1_fxe_anc$estimate, s1_fxe_anc$ci, 2L),
      fmt_compact_pp(sl_spl_anc$estimate, sl_spl_anc$ci, 2L),
      fmt_compact_pp(sl_spl_anc$estimate, sl_spl_anc$ci, 2L),
      fmt_compact_pp(sl_spl_anc$estimate, sl_spl_anc$ci, 2L),
      fmt_compact_pp(gap_ev_anc$estimate, gap_ev_anc$ci, 2L),
      fmt_compact(rat_anc$estimate, rat_anc$ci, 3L),
      fmt_compact_pp(med_pool$estimate, med_pool$ci, 1L)
    ),
    `Reanalysis (95% CI)` = c(
      fmt_compact(s1_gap_alt$estimate, s1_gap_alt$ci, 2L),
      fmt_compact(s1_fxe_alt$estimate, s1_fxe_alt$ci, 2L),
      fmt_compact_pp(sl_spl_alt$estimate, sl_spl_alt$ci, 2L),
      fmt_compact_pp(sl_le20_alt$estimate, sl_le20_alt$ci, 2L),
      fmt_compact_pp(sl_ev_alt$estimate, sl_ev_alt$ci, 2L),
      fmt_compact_pp(gap_ev_alt$estimate, gap_ev_alt$ci, 2L),
      fmt_compact(rat_alt$estimate, rat_alt$ci, 3L),
      fmt_compact_pp(med_fact$estimate, med_fact$ci, 1L)
    ),
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
}

# ---- Supplement clean table builders ----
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

tbl_sample_flow <- function() {
  t5_flow <- t1_root("T1-05", "flow")
  by_arm <- t5_flow$by_arm
  n_unassigned <- sum(vapply(by_arm, function(a) as.integer(a$unassigned), integer(1)))
  n_failed <- sum(vapply(by_arm, function(a) as.integer(a$failed), integer(1)))
  n_other <- sum(vapply(by_arm, function(a) as.integer(a$other_gender), integer(1)))
  n_low <- Filter(function(a) identical(a$arm, "low"), by_arm)[[1]]$included
  n_high <- Filter(function(a) identical(a$arm, "high"), by_arm)[[1]]$included
  data.frame(
    Study = c("Study 1", "Study 1", "Study 1", "Study 1", "Study 2", "Study 2", "Study 2", "Study 2", "Study 2"),
    Stage = c(
      "Main analysis panel (1920–2016, four feeder offices)",
      "Truncated female-event window (experience <= 20 years)",
      "Even-year election panel",
      "Current U.S. House members subset (Table S4 decomposition)",
      "Raw Qualtrics export",
      "Excluded before assignment (unassigned)",
      "Excluded after assignment (failed both comprehension tries)",
      "Excluded on gender (non-binary / other gender)",
      "Analysed Study 2 sample (exact ID match with cleaned export)"
    ),
    Count = c(
      paste0(fmt_int(t1_root("T1-01", "n_rows")), " person-years; ", fmt_int(t1_root("T1-01", "anchor_info", "clusters")), " names; ", fmt_int(t1_root("T1-02", "n_states")), " states"),
      paste0(fmt_int(t1_root("T1-03", "models", "le20", "n")), " person-years"),
      paste0(fmt_int(t1_root("T1-03", "models", "evenfe", "n")), " person-years"),
      paste0(fmt_int(t1_root("T1-01", "house_no_race", "n")), " person-years"),
      paste0(fmt_int(t5_flow$total), " responses"),
      paste0(fmt_int(n_unassigned), " responses"),
      paste0(fmt_int(n_failed), " responses"),
      paste0(fmt_int(n_other), " response"),
      paste0(fmt_int(t1_root("T1-05", "n_rows")), " participants (", fmt_int(n_low), " low, ", fmt_int(n_high), " high)")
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

tbl_concordance_clean <- function() {
  values <- .b()$concordance$values
  .rows(values, function(x, n) {
    why <- function(pair) {
      if (isTRUE(x[[pair]]$unavailable)) {
        if (identical(x[[pair]]$cause_code, "restricted_data")) "restricted data" else "source record unavailable"
      } else x[[pair]]$label
    }
    cause <- unique(unlist(lapply(c("paper_vs_anchor", "paper_vs_recode", "anchor_vs_recode"), function(p) x[[p]]$attribution$cause)))
    list(
      `Target ID` = paste0("`", n, "`"),
      `Description` = if (!is.null(x$original$describes)) x$original$describes else "—",
      `Reported` = orig_val(n),
      `Original code` = .cell_value(x$reproduced$value),
      `Recode` = .cell_value(x$recode$value),
      `Vs. original` = why("paper_vs_anchor"),
      `Vs. recode` = why("paper_vs_recode"),
      `Attributed cause` = if (length(cause)) paste(cause, collapse = "; ") else "—"
    )
  }, "No values")
}

tbl_tier1_clean <- function() {
  legs <- .b()$verdicts$checks
  if (!length(legs)) return(data.frame(Entry = "No eligible check was locked."))
  do.call(rbind, lapply(names(legs), function(k) {
    leg <- legs[[k]]
    run <- .b()$tier1[[leg$check]]$cells
    do.call(rbind, lapply(names(leg$cells), function(cell) {
      ev <- if (identical(leg$cells[[cell]]$evidence_status, "infeasible")) leg$cells[[cell]]$reason else leg$cells[[cell]]$route
      data.frame(
        Check = k,
        Comparison = .words(cell),
        `Original analysis rerun` = .estimate(run[[cell]]$anchor),
        `Alternative` = .estimate(run[[cell]]$alternative),
        `Evidence` = ev,
        `Label` = paste0("`", leg$cells[[cell]]$label, "`"),
        `Basis` = leg$basis,
        check.names = FALSE,
        stringsAsFactors = FALSE
      )
    }))
  }))
}

tbl_extra_diagnostics <- function() {
  t1_gy <- t1_root("T1-01", "gender_x_year", "fxe")
  t1_cy <- t1_root("T1-01", "cum_year", "fxe")
  t1_hn <- t1_root("T1-01", "house_no_race", "fxe")
  t1_hr <- t1_root("T1-01", "house_with_race", "fxe")
  t2_sa <- t1_root("T1-02", "reported", "state_anchor_type", "fxe")
  t2_tw <- t1_root("T1-02", "reported", "twoway_namestate_stateyear", "fxe")
  t2_ns <- t1_root("T1-02", "reported", "namestate_only", "fxe")
  t2_jk <- t1_root("T1-02", "reported", "name_cv3_jackknife", "fxe")
  t3_le <- t1_root("T1-03", "models", "le20", "fxe")
  t5_ab <- t1_root("T1-05", "exclude_A_or_B", "decision", "rating")
  t6_ch <- t1_root("T1-06", "int_choice_simul")
  t7_pc <- t1_root("T1-07", "diff_perc")
  t7_4i <- t1_root("T1-07", "diff_4item", "norm", "diff")
  t7_ns <- t1_root("T1-07", "diff_noskills", "norm", "diff")
  t8_sm <- t1_root("T1-08", "factorial", "norm", "self_men")
  t8_sw <- t1_root("T1-08", "factorial", "norm", "self_women")
  t8_ss <- t1_root("T1-08", "single_mediator_self", "norm", "imm")
  t8_so <- t1_root("T1-08", "single_mediator_other", "norm", "imm")
  t9_la <- t1_root("T1-09", "last", "rating")
  t9_3r <- t1_root("T1-09", "threeway_first_minus_last", "rating")
  t9_cf <- t1_root("T1-09", "choice_order", "norm", "self_first")
  t9_cl <- t1_root("T1-09", "choice_order", "norm", "self_last")
  t9_dl <- t1_root("T1-09", "delta_indirect_self_first_minus_last")

  data.frame(
    Check = c(
      "T1-01", "T1-01", "T1-01", "T1-01",
      "T1-02", "T1-02", "T1-02", "T1-02",
      "T1-03", "T1-05", "T1-06",
      "T1-07", "T1-07", "T1-07",
      "T1-08", "T1-08", "T1-08", "T1-08",
      "T1-09", "T1-09", "T1-09", "T1-09", "T1-09"
    ),
    `Supplementary quantity` = c(
      "Slope difference with gender-by-year trend (cloglog)",
      "Slope difference with year-by-experience curves (cloglog)",
      "House-only slope difference without race control (cloglog)",
      "House-only slope difference with race control (cloglog)",
      "Slope difference, asymptotic state clustering (cloglog)",
      "Slope difference, two-way person and state-year clustering (cloglog)",
      "Slope difference, state-qualified person clustering (cloglog)",
      "Slope difference, person jackknife covariance (cloglog)",
      "Link-scale slope difference on years 1–20 (cloglog)",
      paste0("Rating interaction excluding Categories A and B (n = ", fmt_int(t1_root("T1-05", "n_rows") - t1_root("T1-05", "excluded_A_or_B")), ")"),
      "Binary-choice interaction, simultaneous 95% family CI (logit)",
      "Pooled pathway difference, percentile bootstrap (pp)",
      "Pooled pathway difference, 4-item colleague scale (pp)",
      "Pooled pathway difference, skills item removed (pp)",
      "Factorial self-expectations indirect effect, men (pp)",
      "Factorial self-expectations indirect effect, women (pp)",
      "Single-mediator factorial IMM, self-expectations (pp)",
      "Single-mediator factorial IMM, colleagues' expectations (pp)",
      paste0("Rating interaction, expectations-first arm (n = ", fmt_int(t1_root("T1-09", "last", "n")), ")"),
      "Three-way order interaction on rating (first minus last)",
      "Pooled self-expectations indirect effect, choice-first arm (pp)",
      "Pooled self-expectations indirect effect, expectations-first arm (pp)",
      "Difference in self-expectations indirect effect by choice order (pp)"
    ),
    `Estimate (95% CI)` = c(
      fmt_compact(t1_gy$estimate, t1_gy$ci, 3L),
      fmt_compact(t1_cy$estimate, t1_cy$ci, 3L),
      fmt_compact(t1_hn$estimate, t1_hn$ci, 3L),
      fmt_compact(t1_hr$estimate, t1_hr$ci, 3L),
      fmt_compact(t2_sa$estimate, t2_sa$ci, 3L),
      fmt_compact(t2_tw$estimate, t2_tw$ci, 3L),
      fmt_compact(t2_ns$estimate, t2_ns$ci, 3L),
      fmt_compact(t2_jk$estimate, t2_jk$ci, 3L),
      fmt_compact(t3_le$estimate, t3_le$ci, 3L),
      fmt_compact(t5_ab$estimate, t5_ab$ci, 3L),
      fmt_compact(t6_ch$estimate, t6_ch$ci, 3L),
      fmt_compact_pp(t7_pc$estimate, t7_pc$ci, 1L),
      fmt_compact_pp(t7_4i$estimate, t7_4i$ci, 1L),
      fmt_compact_pp(t7_ns$estimate, t7_ns$ci, 1L),
      fmt_compact_pp(t8_sm$estimate, t8_sm$ci, 1L),
      fmt_compact_pp(t8_sw$estimate, t8_sw$ci, 1L),
      fmt_compact_pp(t8_ss$estimate, t8_ss$ci, 1L),
      fmt_compact_pp(t8_so$estimate, t8_so$ci, 1L),
      fmt_compact(t9_la$estimate, t9_la$ci, 3L),
      fmt_compact(t9_3r$estimate, t9_3r$ci, 3L),
      fmt_compact_pp(t9_cf$estimate, t9_cf$ci, 1L),
      fmt_compact_pp(t9_cl$estimate, t9_cl$ci, 1L),
      fmt_compact_pp(t9_dl$estimate, t9_dl$ci, 1L)
    ),
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
}

tbl_considered_clean <- function() {
  df <- tbl_considered()
  df[] <- lapply(df, function(v) gsub("diff_perc", "`diff_perc`", as.character(v), fixed = TRUE))
  df
}

tbl_dissent_clean <- function() {
  df <- tbl_dissent()
  df[] <- lapply(df, function(v) gsub("sub-claim Untested", "sub-claim untested", as.character(v), fixed = TRUE))
  df
}
