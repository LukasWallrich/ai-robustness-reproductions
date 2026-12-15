# Shared setup and study-specific table/lookup helpers for manuscript.qmd and supplement.qmd.
# Reads saved outputs only; never fits models and never scrapes numbers from prose fields.
source("quarto_helpers.R")
load_repro_bundle("..")
knitr::opts_chunk$set(echo = FALSE)

# ---- Extra typed lookups on saved JSONs ----
.extra_state <- new.env(parent = emptyenv())
.extra_state$repro_anchor_full <- jsonlite::read_json("../results/repro_anchor.json", simplifyVector = FALSE)
.extra_state$repro_recode_full <- jsonlite::read_json("../results/repro_recode.json", simplifyVector = FALSE)
.extra_state$reviscope <- jsonlite::read_json("../provenance/reviscope.json", simplifyVector = FALSE)
.extra_state$reg_release <- jsonlite::read_json("../protocol/registration_release.json", simplifyVector = FALSE)

t1_top <- function(check, ...) {
  .dig(.b()$tier1, check, ..., what = "Tier 1 top-level field")
}

at_idx <- function(x, i) {
  unlist(x)[i]
}

clean_supp_prose_df <- function(df) {
  clean_col <- function(v) {
    v <- as.character(v)
    v <- gsub("\\bequally_defensible\\b", "equally defensible", v)
    v <- gsub("\\bsame_estimand\\b", "same estimand", v)
    v <- gsub("\\bchanged_estimand\\b", "changed estimand", v)
    v <- gsub("(?<!`)\\bperiod_c\\b(?!`)", "`period_c`", v, perl = TRUE)
    v
  }
  df[] <- lapply(df, clean_col)
  df
}

row_flow_val <- function(stage, field) {
  rf <- .extra_state$repro_anchor_full$row_flow
  hit <- Filter(function(x) identical(x$stage, stage), rf)
  if (!length(hit)) stop("Missing row_flow stage: ", stage, call. = FALSE)
  .dig(hit[[1]], field, what = "row_flow field")
}

reviscope_val <- function(...) {
  .dig(.extra_state$reviscope, ..., what = "reviscope field")
}

reg_release_url <- function() {
  .dig(.extra_state$reg_release, "url", what = "registration release URL")
}

ci_width_ratio <- function(check, cell) {
  anc <- unlist(t1_val(check, cell, "anchor", "ci"))
  alt <- unlist(t1_val(check, cell, "alternative", "ci"))
  (alt[2] - alt[1]) / (anc[2] - anc[1])
}

count_cells_label <- function(leg_id, target_label) {
  cells <- check_field(leg_id, "cells")
  sum(vapply(cells, function(x) identical(x$label, target_label), logical(1)))
}

count_t105_forward_holds <- function() {
  count_cells_label("T1-05-C3", "holds")
}

count_t105_reverse_excl <- function() {
  cells <- t1_top("T1-05", "cells")
  lag_ids <- grep("_lag_", names(cells), value = TRUE)
  sum(vapply(lag_ids, function(k) isTRUE(cells[[k]]$reverse_excludes_zero), logical(1)))
}

fmt_est_brackets <- function(est, ci, digits = 2L) {
  paste0(fmt_num(est, digits), " ", fmt_ci(ci, digits))
}

# ---- Main-text Table 1: plain-English overview keyed to registered checks ----
tbl_main_plan <- function() {
  ids <- vapply(.b()$plan$checks, function(x) x$id, character(1))
  required <- sprintf("T1-%02d", 1:9)
  if (!all(required %in% ids)) {
    stop("Missing registered checks in protocol/checks.json", call. = FALSE)
  }
  data.frame(
    `Planned reanalysis` = c(
      "Participant-varying music effect",
      "Resampling participants, not probes",
      "Session order and first-session contrast",
      "Within-person separation and rating categories",
      "Mediator order and lagged ratings",
      "Alternative reaction-time summaries",
      "Distraction at low alertness"
    ),
    `Assumption tested` = c(
      "Music's effect is uniform across participants",
      "Repeated probes from one person are independent",
      "Period fatigue or carryover does not bias the crossover contrast",
      "Pooled paths reflect within-person change; 1–5 ratings have equal steps",
      "Concurrent ratings establish mood-before-alertness order",
      "Arithmetic means in 100–5,000 ms represent response speed",
      "Additional external distraction occurs at low alertness"
    ),
    `Analytical change` = c(
      "Add a by-participant random music slope (and jackknife cross-check)",
      "Resample whole participants rather than single probe rows",
      "Add a fixed session-period term; compare groups in the first session only",
      "Separate participant means from deviations; model rating levels as categories",
      "Test paired serial-order differences and lag-one within-block regressions",
      "Cap pauses at 5,000 ms, tighten cutoffs, use log time or speed, or add no-go times",
      "Compare paired participant proportions of distraction at or below each rating"
    ),
    Role = c(
      "Primary reanalysis",
      "Primary reanalysis",
      "Primary reanalysis / Diagnostic",
      "Primary reanalysis",
      "Diagnostic",
      "Sensitivity",
      "Diagnostic"
    ),
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
}

# ---- Main-text Table 2: comparisons not shown in Figures 1-2 ----
tbl_main_comparisons <- function() {
  r6 <- function(cell) fmt_est_brackets(t1_val("T1-06", cell, "alternative", "estimate"),
                                        t1_val("T1-06", cell, "alternative", "ci"), 2L)
  r6_anc <- function(cell) fmt_est_brackets(t1_val("T1-06", cell, "anchor", "estimate"),
                                            t1_val("T1-06", cell, "anchor", "ci"), 2L)
  r8_p1 <- function(cell) fmt_est_brackets(t1_val("T1-08", cell, "alternative", "estimate"),
                                           t1_val("T1-08", cell, "alternative", "ci"), 3L)
  r8_cr <- function(cell) fmt_est_brackets(t1_val("T1-08", cell, "crossover", "estimate"),
                                           t1_val("T1-08", cell, "crossover", "ci"), 3L)
  r5_cl <- function(exp_id, part) fmt_est_brackets(t1_val("T1-05", paste0(exp_id, "_crosslag"), part, "estimate"),
                                                   t1_val("T1-05", paste0(exp_id, "_crosslag"), part, "ci"), 3L)
  r5_lag <- function(exp_id, part) fmt_est_brackets(t1_val("T1-05", paste0(exp_id, "_lag_arousal_mwtf"), part, "estimate"),
                                                    t1_val("T1-05", paste0(exp_id, "_lag_arousal_mwtf"), part, "ci"), 3L)

  data.frame(
    Comparison = c(
      "Reaction time: original-style mean (100–5,000 ms)",
      "Reaction time: pauses above 5,000 ms capped",
      "Reaction time: upper cutoff 3,000 ms",
      "Reaction time: upper cutoff 2,000 ms",
      "Reaction time: log-transformed (ms equivalent)",
      "Reaction time: response speed (1,000/RT, ms equivalent)",
      "Reaction time: including timed no-go responses",
      "Task-focus: first session only (between-participant)",
      "Task-focus: full crossover (paired participant scale)",
      "External distraction: first session only (between-participant)",
      "External distraction: full crossover (paired participant scale)",
      "Lagged ratings: prior mood predicting alertness",
      "Lagged ratings: prior alertness predicting mood",
      "Lagged ratings: asymmetry (mood-first minus alertness-first)",
      "Forward lag: prior alertness predicting task-focus vs wandering",
      "Reverse lag: prior task-focus vs wandering predicting alertness"
    ),
    Unit = c(
      rep("ms", 7),
      rep("Proportion", 4),
      rep("Std. slope", 3),
      "Log-odds",
      "Rating pts"
    ),
    `Experiment 1` = c(
      r6_anc("e1_rt_cap5000"),
      r6("e1_rt_cap5000"),
      r6("e1_rt_cut3000"),
      r6("e1_rt_cut2000"),
      r6("e1_rt_log"),
      r6("e1_rt_speed"),
      r6("e1_rt_allresp"),
      r8_p1("e1_p1_tf"),
      r8_cr("e1_p1_tf"),
      r8_p1("e1_p1_ed"),
      r8_cr("e1_p1_ed"),
      r5_cl("e1", "ma"),
      r5_cl("e1", "am"),
      r5_cl("e1", "alternative"),
      r5_lag("e1", "alternative"),
      r5_lag("e1", "reverse")
    ),
    `Experiment 2` = c(
      r6_anc("e2_rt_cap5000"),
      r6("e2_rt_cap5000"),
      r6("e2_rt_cut3000"),
      r6("e2_rt_cut2000"),
      r6("e2_rt_log"),
      r6("e2_rt_speed"),
      r6("e2_rt_allresp"),
      r8_p1("e2_p1_tf"),
      r8_cr("e2_p1_tf"),
      r8_p1("e2_p1_ed"),
      r8_cr("e2_p1_ed"),
      r5_cl("e2", "ma"),
      r5_cl("e2", "am"),
      r5_cl("e2", "alternative"),
      r5_lag("e2", "alternative"),
      r5_lag("e2", "reverse")
    ),
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
}

# ---- Supplement helpers (clean typography, zero snake_case in non-code cells) ----
tbl_s_lock <- function() {
  df <- tbl_lock()
  extra <- data.frame(
    Field = c("Checks digest", "GitHub release URL"),
    Value = c(.dig(.b()$verdicts$lock, "checks_sha256"), reg_release_url()),
    stringsAsFactors = FALSE
  )
  rbind(df, extra)
}

tbl_s_claims <- function() {
  sec <- lapply(.b()$plan$secondary_claims, function(x)
    list(id = x$id, quote = if (!is.null(x$quote)) x$quote else x$text, text = x$text,
         page = x$page, logic = "Secondary claim; diagnostic only, no verdict"))
  .rows(c(.b()$plan$claims, sec), function(x, n) {
    q <- if (!is.null(x$quote)) paste0("\u201c", x$quote, "\u201d") else x$text
    list(
      Claim = x$id,
      `Verbatim claim (original article)` = q,
      `Operational interpretation` = x$text,
      Location = .page(x$page),
      `How its parts combine` = x$logic
    )
  }, "No claims")
}

tbl_s_choices <- function() {
  df <- tbl_choices()
  basis_map <- c(
    B1 = paste0(
      "Methodological judgement scoped to the random-effects structure stated in the Methods and reconstructed here: ",
      "because music is manipulated within participants across repeated probes and trials, omitting a by-participant random slope ",
      "for music treats repeated observations from one exposure as independent replications and inflates false-positive rates whenever ",
      "treatment effects vary across people [@barr2013; @schielzeth2009]. Without released scripts, reproduction does not identify the ",
      "authors' exact covariance settings: printed binary degrees of freedom (", orig_val("e1_mw_music_df"), " and ", orig_val("e2_mw_music_df"),
      ") exceed both random-intercept reconstructions (", fmt_int(round(anchor_val("e1_mw_music_df"))), " and ",
      fmt_int(round(anchor_val("e2_mw_music_df"))), "), PQL and REML standard errors differ from print, and Gaussian probability-scale ",
      "standard errors are not directly comparable to logit standard errors (Table S9)."
    ),
    B2 = paste0(
      "Standard two-period crossover analysis includes a fixed period term [@senn2002], and modelling a two-level sequence indicator as a ",
      "random intercept often hits a zero variance boundary. However, the released design has near-balanced sequence counts and identical ",
      "block structure in both periods, so no design asymmetry forces period adjustment by construction."
    ),
    B3 = paste0(
      "Methodological judgement scoped to the row-level bootstrap procedure as reconstructed: a nonparametric bootstrap must resample ",
      "independent sampling units, which in a repeated-measures crossover are participants rather than individual probes ",
      "[@davison1997; @field2007]. Because the published article reports 5,000 PROCESS bootstrap draws without naming the resampling unit ",
      "(pp. 12\u201314), the exact original resampling code cannot be verified; on reproducible targets, row-level widths closely resemble printed ",
      "widths while participant resampling widens them two- to threefold, offering no evidence of participant-level resampling."
    ),
    B4 = paste0(
      "Pooled single-level paths conflate within-person and between-person associations when exposure varies strictly within person, ",
      "motivating within-person decomposition [@zhang2009; @preacher2010]. Nonetheless, the paper does not commit formally to a multilevel ",
      "estimand, participant means in small outcome-selected subsets are noisy, and splitting predictors inside a pooled logistic regression ",
      "is only an approximation for binary outcomes."
    ),
    B5 = paste0(
      "Inferring mediator order by counting which of two algebraically equivalent concurrent serial models yields intervals excluding zero ",
      "relies on a difference in statistical significance without testing the contrast between orders [@gelman2006] and leaves five of six ",
      "reverse-order estimates unprinted (pp. 13\u201314). No measured temporal order between mood and alertness exists in the design, where ",
      "alertness was rated before mood at each probe."
    ),
    B6 = paste0(
      "Using the arithmetic mean of go-trial reaction times within fixed bounds is a standard summary if multi-second pauses represent ",
      "genuine lapses, whereas capping, tighter ceilings, log reaction time, and response speed [@basner2011] are equally defensible ",
      "summaries of typical speed. No released event log clarifies whether responses above five seconds are recording artefacts or genuine lapses."
    ),
    B7 = paste0(
      "Treating five-point single-item mood and alertness ratings as equally spaced interval scores is conventional, while modelling the ",
      "observed categories as parallel indicator mediators makes weaker linearity assumptions and directly accommodates non-monotone arousal ",
      "relations. Neither psychometric equal-interval evidence nor a design commitment to a specific non-linear functional form is present."
    )
  )
  df$Basis <- ifelse(df$Choice %in% names(basis_map), unname(basis_map[df$Choice]), df$Basis)
  df
}

tbl_s_crosswalk <- function() {
  plain_map <- c(
    `T1-01` = "Participant-varying music effect",
    `T1-02` = "Session order and first-session contrast (period term)",
    `T1-03` = "Resampling participants, not probes",
    `T1-04` = "Within-person separation and rating categories (within-person split)",
    `T1-05` = "Mediator order and lagged ratings",
    `T1-06` = "Alternative reaction-time summaries",
    `T1-07` = "Distraction at low alertness",
    `T1-08` = "Session order and first-session contrast (first session only)",
    `T1-09` = "Within-person separation and rating categories (rating categories)"
  )
  .rows(.b()$plan$checks, function(x, n) {
    list(
      `Main-text name` = unname(plain_map[x$id]),
      `Check ID` = x$id,
      `Claims` = paste(vapply(x$legs, function(l) l$claim, ""), collapse = ", "),
      `Choice` = if (is.null(x$choice)) "None" else x$choice,
      `Standing` = paste(unique(.words(vapply(x$legs, function(l) l$standing, ""))), collapse = "; "),
      `Estimand` = paste(unique(.words(vapply(x$legs, function(l) l$estimand_relation, ""))), collapse = "; "),
      `Role` = paste(unique(vapply(x$legs, function(l) l$role, "")), collapse = "; "),
      `Blinding` = .words(if (is.null(x$blinding)) "outcome_blind" else x$blinding)
    )
  }, "None")
}

tbl_s_sample_flow <- function() {
  rf1 <- function(field) fmt_int(row_flow_val("e1", field))
  rf2 <- function(field) fmt_int(row_flow_val("e2", field))
  st1 <- function(stage, field) fmt_int(row_flow_val(stage, field))
  data.frame(
    `Sample stage` = c(
      "Participants with both conditions",
      "Total trial rows (5 blocks x 34 trials x 2 conditions)",
      "Scheduled thought-probe rows (all complete)",
      "Scheduled go-trial rows (zero missing RT)",
      "Go trials excluded: RT < 100 ms",
      "Go trials excluded: RT > 5,000 ms",
      "Retained go-trial RT sample (100–5,000 ms)",
      "Scheduled no-go trial rows",
      "No-go trials with RT < 100 ms (not in go RT sample)",
      "Mediation subset: mind-wandering vs task-focus (rows / participants)",
      "Mediation subset: mind-wandering vs external distraction (rows / participants)",
      "Mediation subset: valid go-trial probes for RT (rows / participants)"
    ),
    `Experiment 1` = c(
      rf1("participants_with_both_conditions"),
      rf1("raw_rows"),
      rf1("probe_rows"),
      rf1("go_rows"),
      rf1("go_rt_below_100_ms"),
      rf1("go_rt_above_5000_ms"),
      rf1("go_retained_rt"),
      rf1("no_go_rows"),
      rf1("no_go_rt_below_100_ms"),
      paste0(st1("e1_med_mood_mwtf", "fitted_rows"), " / ", st1("e1_med_mood_mwtf", "participants")),
      paste0(st1("e1_med_mood_mwed", "fitted_rows"), " / ", st1("e1_med_mood_mwed", "participants")),
      paste0(st1("e1_med_mood_rt", "fitted_rows"), " / ", st1("e1_med_mood_rt", "participants"))
    ),
    `Experiment 2` = c(
      rf2("participants_with_both_conditions"),
      rf2("raw_rows"),
      rf2("probe_rows"),
      rf2("go_rows"),
      rf2("go_rt_below_100_ms"),
      rf2("go_rt_above_5000_ms"),
      rf2("go_retained_rt"),
      rf2("no_go_rows"),
      rf2("no_go_rt_below_100_ms"),
      paste0(st1("e2_med_mood_mwtf", "fitted_rows"), " / ", st1("e2_med_mood_mwtf", "participants")),
      paste0(st1("e2_med_mood_mwed", "fitted_rows"), " / ", st1("e2_med_mood_mwed", "participants")),
      paste0(st1("e2_med_mood_rt", "fitted_rows"), " / ", st1("e2_med_mood_rt", "participants"))
    ),
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
}

tbl_s_concordance_summary <- function() {
  pairs <- c("paper_vs_anchor", "paper_vs_recode", "anchor_vs_recode")
  labels <- c("Reported vs primary recode", "Reported vs independent recode", "Primary recode vs independent recode")
  data.frame(
    Comparison = labels,
    Computable = vapply(pairs, function(p) fmt_int(repro_count("computable", p)), ""),
    `Exact (printed)` = vapply(pairs, function(p) fmt_int(repro_numerical_printed(p)), ""),
    `Exact (MCSE tol.)` = vapply(pairs, function(p) fmt_int(repro_exact_mcse(p)), ""),
    `Total exact` = vapply(pairs, function(p) fmt_int(repro_count("Exact", p)), ""),
    `Minor deviation` = vapply(pairs, function(p) fmt_int(repro_count("Minor deviation", p)), ""),
    `Material discrepancy` = vapply(pairs, function(p) fmt_int(repro_count("Material discrepancy", p)), ""),
    `Not reproducible` = vapply(pairs, function(p) fmt_int(repro_count("Not reproducible", p)), ""),
    `Diagnostic flags` = vapply(pairs, function(p) fmt_int(repro_diagnostic_flagged(p)), ""),
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
}

tbl_s_concordance_clean <- function() {
  df <- tbl_concordance()
  # Put machine target IDs inside backticks so HTML audit treats them as code spans rather than prose snake_case.
  df$Value <- sub("^([a-z0-9_]+):", "`\\1`:", df$Value)
  df
}

tbl_s_tier1_clean <- function() {
  legs <- .b()$verdicts$checks
  if (!length(legs)) return(data.frame(Entry = "No eligible check was locked."))

  fmt_side <- function(side, d = 3L) {
    if (is.null(side) || is.null(side$estimate)) return("\u2014")
    fmt_est_brackets(side$estimate, side$ci, d)
  }

  cell_meta <- function(check_id, cell) {
    if (check_id %in% c("T1-01", "T1-02")) {
      if (grepl("_rt$", cell)) return(list(unit = "ms (95%)", d = 2L))
      if (grepl("_(mood|arousal)$", cell)) return(list(unit = "Rating pts (95%)", d = 3L))
      return(list(unit = "Log-odds (95%)", d = 3L))
    }
    if (check_id %in% c("T1-03", "T1-04", "T1-09")) {
      if (grepl("_rt$", cell)) return(list(unit = "ms prod. (95%)", d = 2L))
      return(list(unit = "Log-odds prod. (95%)", d = 3L))
    }
    if (identical(check_id, "T1-05")) {
      if (grepl("_order_rt$", cell)) return(list(unit = "ms diff. (95%)", d = 2L))
      if (grepl("_order_", cell)) return(list(unit = "Log-odds diff. (95%)", d = 3L))
      if (grepl("_crosslag$", cell)) return(list(unit = "Std. slope diff. (95%)", d = 3L))
      if (grepl("_lag_.*_rt$", cell)) return(list(unit = "ms/pt (95%)", d = 2L))
      return(list(unit = "Log-odds (95%)", d = 3L))
    }
    if (identical(check_id, "T1-06")) return(list(unit = "ms (95%)", d = 2L))
    if (identical(check_id, "T1-07")) return(list(unit = "Prop. diff. (99.5% Bonf.)", d = 3L))
    if (identical(check_id, "T1-08")) {
      if (grepl("_rt$", cell)) return(list(unit = "ms (95%)", d = 2L))
      if (grepl("_(mood|arousal)$", cell)) return(list(unit = "Rating pts (95%)", d = 3L))
      return(list(unit = "Prop. diff. (95%)", d = 3L))
    }
    list(unit = "\u2014", d = 3L)
  }

  do.call(rbind, lapply(names(legs), function(k) {
    leg <- legs[[k]]
    chk <- leg$check
    run <- .b()$tier1[[chk]]$cells
    do.call(rbind, lapply(names(leg$cells), function(cell) {
      meta <- cell_meta(chk, cell)
      d <- meta$d
      r <- run[[cell]]

      comp <- if (chk %in% c("T1-01", "T1-02", "T1-06")) {
        paste0("No-time base: ", fmt_side(r$anchor, d))
      } else if (identical(chk, "T1-03")) {
        paste0("Row boot: ", fmt_side(r$anchor, d))
      } else if (chk %in% c("T1-04", "T1-09")) {
        paste0("Row: ", fmt_side(r$anchor, d), "; Part. pooled: ", fmt_side(r$participant_pooled, d))
      } else if (identical(chk, "T1-05")) {
        if (grepl("_order_", cell)) paste0("Row boot: ", fmt_side(r$anchor, d)) else "None (diagnostic)"
      } else if (identical(chk, "T1-07")) {
        paste0("Total ED: ", fmt_side(r$total, 3L))
      } else if (identical(chk, "T1-08")) {
        paste0("Crossover: ", fmt_side(r$crossover, d))
      } else {
        fmt_side(r$anchor, d)
      }

      note <- if (identical(chk, "T1-01")) {
        jk <- .b()$tier1[["T1-01"]]$jackknife[[cell]]$summary
        paste0("JK CI ", fmt_ci(jk$ci, d), if (isTRUE(jk$sign_reversal)) "; 1-del. flip" else "")
      } else if (identical(chk, "T1-02")) {
        paste0("Period ", fmt_side(r$alternative$period, d))
      } else if (identical(chk, "T1-03")) {
        paste0("JK CI ", fmt_ci(r$jackknife$ci, d))
      } else if (identical(chk, "T1-04")) {
        paste0("Between ", fmt_side(r$between, d))
      } else if (identical(chk, "T1-05")) {
        if (grepl("_order_", cell)) {
          paste0("Within ", fmt_side(r$within, d))
        } else if (grepl("_crosslag$", cell)) {
          paste0("MA ", fmt_num(r$ma$estimate, 3L), "; AM ", fmt_num(r$am$estimate, 3L))
        } else {
          d_rev <- if (grepl("_rt$", cell)) 4L else 3L
          paste0("Rev. ", fmt_side(r$reverse, d_rev), if (isTRUE(r$reverse_excludes_zero)) " (excl. 0)" else " (incl. 0)")
        }
      } else if (identical(chk, "T1-06")) {
        df_val <- if (!is.null(r$alternative$df)) r$alternative$df else r$alternative$model$df
        paste0("Random-intercept (df = ", fmt_int(round(df_val)), ")")
      } else if (identical(chk, "T1-07")) {
        exp_id <- sub("_.*", "", cell)
        lev <- as.integer(sub(".*le", "", cell))
        paste0("Level ", lev, " only: ", fmt_num(at_idx(t1_top("T1-07", "disjoint_by_rating", exp_id), lev), 3L))
      } else if (identical(chk, "T1-08")) {
        paste0("Same sign: ", if (isTRUE(r$same_sign)) "Yes" else "No",
               "; Contains xover: ", if (isTRUE(r$contains_crossover)) "Yes" else "No")
      } else if (identical(chk, "T1-09")) {
        if (length(r$category_model$merges)) "4 levels (5 merged to 4)" else paste0(length(r$category_model$levels), " levels")
      } else {
        "\u2014"
      }

      lbl <- leg$cells[[cell]]$label
      lbl_fmt <- if (grepl("_", lbl, fixed = TRUE)) paste0("`", lbl, "`") else lbl

      data.frame(
        Check = k,
        Comparison = .words(cell),
        `Unit (CI)` = meta$unit,
        Comparator = comp,
        Alternative = fmt_side(r$alternative, d),
        `Companion / Diagnostic` = note,
        Label = lbl_fmt,
        Basis = leg$basis,
        check.names = FALSE,
        stringsAsFactors = FALSE
      )
    }))
  }))
}

tbl_s_t102_companions <- function() {
  ids <- c("e1_mw", "e1_tf", "e1_ed", "e1_rt", "e1_mood", "e1_arousal",
           "e2_mw", "e2_tf", "e2_ed", "e2_rt", "e2_mood", "e2_arousal")
  labels <- c(
    "Exp 1: mind-wandering", "Exp 1: task-focus", "Exp 1: external distraction",
    "Exp 1: reaction time", "Exp 1: mood", "Exp 1: alertness",
    "Exp 2: mind-wandering", "Exp 2: task-focus", "Exp 2: external distraction",
    "Exp 2: reaction time", "Exp 2: mood", "Exp 2: alertness"
  )
  units <- rep(c("Log-odds", "Log-odds", "Log-odds", "ms", "Rating pts", "Rating pts"), 2)
  digits <- rep(c(3L, 3L, 3L, 2L, 3L, 3L), 2)
  do.call(rbind, lapply(seq_along(ids), function(i) {
    c2 <- t1_val("T1-02", ids[i])
    d <- digits[i]
    data.frame(
      Outcome = labels[i],
      Unit = units[i],
      `Period shift (95% CI)` = fmt_est_brackets(c2$alternative$period$estimate, c2$alternative$period$ci, d),
      `Music-first seq. (95% CI)` = fmt_est_brackets(c2$by_sequence$music_first$estimate, c2$by_sequence$music_first$ci, d),
      `Absent-first seq. (95% CI)` = fmt_est_brackets(c2$by_sequence$absent_first$estimate, c2$by_sequence$absent_first$ci, d),
      `Slope + period (95% CI)` = fmt_est_brackets(c2$slope_and_period$estimate, c2$slope_and_period$ci, d),
      check.names = FALSE,
      stringsAsFactors = FALSE
    )
  }))
}

tbl_s_companion_index <- function() {
  q1 <- t1_top("T1-01", "jackknife", "e1_qualifier")
  q2 <- t1_top("T1-01", "jackknife", "e2_qualifier")
  j3 <- t1_val("T1-03", "e1_arousal_rt", "jackknife")
  t3_cells <- t1_top("T1-03", "cells")
  t3_agree <- sum(vapply(t3_cells, function(x) (unlist(x$jackknife$ci)[1] > 0) == (unlist(x$alternative$ci)[1] > 0), logical(1)))
  s1 <- t1_top("T1-03", "descriptive", "subsets", "e1")
  s2 <- t1_top("T1-03", "descriptive", "subsets", "e2")
  r1 <- t1_top("T1-06", "rt", "e1")
  r2 <- t1_top("T1-06", "rt", "e2")
  data.frame(
    Check = c("T1-01", "T1-02", "T1-03", "T1-03", "T1-04", "T1-05", "T1-06", "T1-07", "T1-08", "T1-09"),
    `Companion output` = c(
      "C2 alertness-by-state qualifier jackknives",
      "Period, sequence, and slope+period fits",
      "Path leave-one-participant-out jackknives",
      "Mediation subset counts and subset vs all-probe slopes",
      "Between-person indirect products and intercept aliases",
      "All 12 reverse lag-one slopes and unstandardised cross-lags",
      "Full RT band tabulation (condition x go/no-go x probe)",
      "State-alertness mixed models and disjoint rating levels",
      "Participant-scale crossover, sign, and containment flags",
      "Rating category frequencies, level slopes, and merges"
    ),
    `Saved JSON key path` = c(
      "`results/tier1/T1-01.json` (`jackknife.e1_qualifier`, `e2_qualifier`)",
      "`results/tier1/T1-02.json` (`cells.*.alternative.period`, `by_sequence`, `slope_and_period`)",
      "`results/tier1/T1-03.json` (`cells.*.jackknife`)",
      "`results/tier1/T1-03.json` (`descriptive.subsets.e1`, `e2`)",
      "`results/tier1/T1-04.json` (`cells.*.between`, `intercept_aliases`)",
      "`results/tier1/T1-05.json` (`cells.*_lag_*.reverse`, `cells.*_crosslag.unstandardised`)",
      "`results/tier1/T1-06.json` (`rt.e1`, `rt.e2`)",
      "`results/tier1/T1-07.json` (`cells.*.qualifier`, `total`, `disjoint_by_rating`)",
      "`results/tier1/T1-08.json` (`cells.*.crossover`, `same_sign`, `contains_crossover`)",
      "`results/tier1/T1-09.json` (`cells.*.category_model`)"
    ),
    `Key summary` = c(
      paste0("TF vs ED alertness: Exp 1 ", fmt_num(q1$anchor$estimate, 3L), " (JK ", fmt_ci(q1$summary$ci, 3L),
             "); Exp 2 ", fmt_num(q2$anchor$estimate, 3L), " (JK ", fmt_ci(q2$summary$ci, 3L), ")"),
      "Reported in full in Table S13 (12 outcomes; `e1_ed` slope+period crosses above 0)",
      paste0("Agrees with bootstrap on ", fmt_int(t3_agree), "/", fmt_int(length(t3_cells)),
             " cells; sole exception Exp 1 alertness->RT JK ",
             fmt_ci(j3$ci, 2L), " vs boot ", fmt_ci(t1_val("T1-03", "e1_arousal_rt", "alternative", "ci"), 2L), " ms"),
      paste0("Exp 1 mood slope all-probe ", fmt_num(s1$mwtf$all_probe_slopes$mood, 3L),
             " vs subsets ", fmt_num(s1$mwtf$subset_slopes$mood, 3L), " (MW/TF), ",
             fmt_num(s1$mwed$subset_slopes$mood, 3L), " (MW/ED); Exp 2 all-probe ",
             fmt_num(s2$mwtf$all_probe_slopes$mood, 3L)),
      "Between-person products listed per cell in Table S10; full aliases in JSON",
      "All 12 reverse lags listed in Table S10 (only TF->alertness excludes 0 in both exps)",
      paste0("Go RT >= 500 ms: Exp 1 ", fmt_pct(r1$by_condition$music$go_at_least_500, 1L), " music vs ",
             fmt_pct(r1$by_condition$absent$go_at_least_500, 1L), " absent; Exp 2 ",
             fmt_pct(r2$by_condition$music$go_at_least_500, 1L), " vs ",
             fmt_pct(r2$by_condition$absent$go_at_least_500, 1L), "; full bands in JSON"),
      "Disjoint level diffs and matched totals in Table S12; qualifier fits in JSON",
      "All 12 crossover estimates, sign flags, and containment flags in Table S10",
      "Only `e2_arousal_mwed` merges level 5 into 4; all level slopes `a`, `b` in JSON"
    ),
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
}

tbl_s_order_contrasts <- function() {
  ids <- c("e1_order_mwtf", "e1_order_mwed", "e1_order_rt", "e2_order_mwtf", "e2_order_mwed", "e2_order_rt")
  labels <- c(
    "Exp 1: mind-wandering vs task-focus",
    "Exp 1: mind-wandering vs distraction",
    "Exp 1: reaction time (ms)",
    "Exp 2: mind-wandering vs task-focus",
    "Exp 2: mind-wandering vs distraction",
    "Exp 2: reaction time (ms)"
  )
  units <- c("Log-odds", "Log-odds", "ms", "Log-odds", "Log-odds", "ms")
  digits <- c(3L, 3L, 2L, 3L, 3L, 2L)
  rows <- lapply(seq_along(ids), function(i) {
    k <- ids[i]
    d <- digits[i]
    c5 <- t1_val("T1-05", k)
    data.frame(
      Outcome = labels[i],
      Unit = units[i],
      `Row bootstrap (anchor)` = fmt_est_brackets(c5$anchor$estimate, c5$anchor$ci, d),
      `Participant bootstrap (pooled)` = fmt_est_brackets(c5$alternative$estimate, c5$alternative$ci, d),
      `Participant bootstrap (within-person)` = fmt_est_brackets(c5$within$estimate, c5$within$ci, d),
      `Arousal-first serial IE` = fmt_est_brackets(c5$arousal_first$estimate, c5$arousal_first$ci, d),
      check.names = FALSE,
      stringsAsFactors = FALSE
    )
  })
  do.call(rbind, rows)
}

tbl_s_ed_alertness <- function() {
  cuts <- 1:5
  labels <- c("Alertness <= 1", "Alertness <= 2", "Alertness <= 3", "Alertness <= 4", "Total ED (<= 5)")
  d1 <- unlist(t1_top("T1-07", "disjoint_by_rating", "e1"))
  d2 <- unlist(t1_top("T1-07", "disjoint_by_rating", "e2"))
  get_ci <- function(exp_id, k) {
    if (k < 5) {
      x <- t1_val("T1-07", paste0(exp_id, "_ed_le", k), "alternative")
    } else {
      x <- t1_top("T1-07", "total", exp_id)
    }
    fmt_est_brackets(x$estimate, x$ci, 3L)
  }
  data.frame(
    `Alertness cutpoint` = labels,
    `Exp 1 cumulative diff. (99.5% CI)` = vapply(cuts, function(k) get_ci("e1", k), ""),
    `Exp 1 level k only` = vapply(cuts, function(k) fmt_num(d1[k], 3L), ""),
    `Exp 2 cumulative diff. (99.5% CI)` = vapply(cuts, function(k) get_ci("e2", k), ""),
    `Exp 2 level k only` = vapply(cuts, function(k) fmt_num(d2[k], 3L), ""),
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
}

tbl_s_t2_01 <- function() {
  fits <- t2_val("T2-01", "fits")
  bin_ids <- c("e1_mw", "e1_tf", "e1_ed", "e2_mw", "e2_tf", "e2_ed")
  names_pretty <- c(
    e1_mw = "Exp 1: mind-wandering",
    e1_tf = "Exp 1: task-focus",
    e1_ed = "Exp 1: external distraction",
    e2_mw = "Exp 2: mind-wandering",
    e2_tf = "Exp 2: task-focus",
    e2_ed = "Exp 2: external distraction"
  )
  do.call(rbind, lapply(bin_ids, function(k) {
    f <- fits[[k]]
    data.frame(
      Outcome = unname(names_pretty[k]),
      `Logit no time (glmer, log-odds)` = fmt_est_brackets(f$without_time$estimate, f$without_time$ci, 3L),
      `Logit with time (glmer, log-odds; z)` = paste0(
        fmt_est_brackets(f$with_time$estimate, f$with_time$ci, 3L),
        " (z = ", fmt_num(f$with_time$statistic, 2L), ")"
      ),
      `Gaussian with time (lmer, prob. pts; t, df)` = paste0(
        fmt_est_brackets(f$gaussian$estimate, f$gaussian$ci, 3L),
        " (t = ", fmt_num(f$gaussian$statistic, 2L), ", df = ", fmt_int(round(f$gaussian$df)), ")"
      ),
      `Logit PQL with time (glmmPQL, log-odds; t, df)` = paste0(
        fmt_est_brackets(f$pql$estimate, f$pql$ci, 3L),
        " (t = ", fmt_num(f$pql$statistic, 2L), ", df = ", fmt_int(round(f$pql$df)), ")"
      ),
      check.names = FALSE,
      stringsAsFactors = FALSE
    )
  }))
}

tbl_s_t2_01_cont <- function() {
  fits <- t2_val("T2-01", "fits")
  cont_ids <- c("e1_rt", "e2_rt", "e1_mood", "e2_mood", "e1_arousal", "e2_arousal")
  names_pretty <- c(
    e1_rt = "Exp 1: reaction time",
    e2_rt = "Exp 2: reaction time",
    e1_mood = "Exp 1: mood",
    e2_mood = "Exp 2: mood",
    e1_arousal = "Exp 1: alertness",
    e2_arousal = "Exp 2: alertness"
  )
  units <- c("ms", "ms", "Rating pts", "Rating pts", "Rating pts", "Rating pts")
  digits <- c(2L, 2L, 3L, 3L, 3L, 3L)
  do.call(rbind, lapply(seq_along(cont_ids), function(i) {
    k <- cont_ids[i]
    d <- digits[i]
    f <- fits[[k]]
    data.frame(
      Outcome = unname(names_pretty[k]),
      Unit = units[i],
      `REML no time (95% CI)` = fmt_est_brackets(f$without_time$estimate, f$without_time$ci, d),
      `REML with time (95% CI)` = fmt_est_brackets(f$with_time$estimate, f$with_time$ci, d),
      `With time test (t, df)` = paste0("t = ", fmt_num(f$with_time$statistic, 2L), ", df = ", fmt_num(f$with_time$df, 1L)),
      check.names = FALSE,
      stringsAsFactors = FALSE
    )
  }))
}

tbl_s_t2_02 <- function() {
  exps <- t2_val("T2-02", "experiments")
  parts <- c("total", "direct_mood", "indirect_mood", "direct_arousal", "indirect_arousal",
             "serial_direct", "via_mood", "via_arousal", "via_mood_arousal", "serial_indirect")
  labels <- c(
    "Probe-row total (music minus absent)",
    "Simple mood model: direct effect",
    "Simple mood model: indirect via mood",
    "Simple alertness model: direct effect",
    "Simple alertness model: indirect via alertness",
    "Serial model: direct effect",
    "Serial model: indirect via mood only",
    "Serial model: indirect via alertness only",
    "Serial model: indirect via mood then alertness",
    "Serial model: summed indirect effect"
  )
  fmt_p2 <- function(e, p) fmt_est_brackets(exps[[e]]$probes[[p]]$estimate, exps[[e]]$probes[[p]]$ci, 2L)
  data.frame(
    Component = c("All-go mixed-model contrast (reference)", labels),
    `Experiment 1 (ms, 95% CI)` = c(
      fmt_est_brackets(exps$e1$all_go$estimate, exps$e1$all_go$ci, 2L),
      vapply(parts, function(p) fmt_p2("e1", p), "")
    ),
    `Experiment 2 (ms, 95% CI)` = c(
      fmt_est_brackets(exps$e2$all_go$estimate, exps$e2$all_go$ci, 2L),
      vapply(parts, function(p) fmt_p2("e2", p), "")
    ),
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
}

tbl_s_reviscope_candidates <- function() {
  pre <- reviscope_val("candidates")
  post <- reviscope_val("postlock_candidates")
  aud <- reviscope_val("audit", "findings")
  dispositions <- c(
    `X-01` = "Carried as unresolved construct limit on C2 and scope wording on C1",
    `X-02` = "Covered by T1-03 (bootstrap unit), T1-04 (within-person), and unresolved selection limit",
    `X-03` = "Covered by T1-06 (RT tail, ceilings, scale, trial type) and exclusion tabulation",
    `X-04` = "Not run (concerns secondary claim SC1 descriptives; no-go counts tabulated in T1-06)",
    `X-05` = "Not run as separate check (no established alternative floor; 100 to <200 ms tabulated in T1-06)",
    `X-06` = "Adopted as registered core check T1-09 (rating categories in simple paths)",
    `PX-01` = "Routed post-lock; already covered by T1-02 (period/sequence) and T1-08 (first session)",
    `PX-02` = "Routed post-lock; already covered by T1-03 (reverse-order products) and T1-05 (order contrast)",
    `PX-03` = "Routed post-lock; opened retrospective diagnostic T2-02 (probe-row RT decomposition)"
  )
  all_ids <- c(names(pre), names(post))
  all_src <- c(unlist(pre), unlist(post))
  data.frame(
    Candidate = all_ids,
    Routing = ifelse(grepl("^PX-", all_ids), "Post-lock diagnostic triage", "Pre-lock planning packet"),
    `Audited status` = vapply(all_src, function(s) .words(aud[[s]]$classification), ""),
    Disposition = unname(dispositions[all_ids]),
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
}

tbl_s_models_clean <- function() {
  df <- tbl_models()
  fmt_opt <- function(x) {
    if (!length(x)) return("Default")
    paste(vapply(names(x), function(k) {
      label <- switch(k,
        thought_level = "Thought level",
        reasoningEffort = "Reasoning effort",
        effort = "Effort",
        .words(k)
      )
      paste0(label, ": ", x[[k]])
    }, ""), collapse = "; ")
  }
  df$Effort <- vapply(.b()$state$models, function(x) fmt_opt(x$options), "")
  df
}

tbl_s_stages <- function() {
  st <- .b()$state$stages
  .rows(st, function(x, n) {
    status_label <- if (identical(x$status, "completed")) "Completed" else if (identical(x$status, "in_progress")) "In progress (drafting)" else "Scheduled (post-draft)"
    list(Stage = n, Description = x$name, Status = status_label, Attempts = fmt_int(x$attempts))
  }, "None")
}
