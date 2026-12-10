# Shared setup for manuscript.qmd and supplement.qmd. Strict: a missing input stops the render.
source("quarto_helpers.R")
load_repro_bundle("..")
knitr::opts_chunk$set(echo = FALSE)

# Read-only lookup and formatting helpers over saved JSON files (no model fitting).
t1_rep <- function(check, ...) .dig(.b()$tier1, check, "reported", ..., what = "Tier 1 reported")
t1_fit <- function(check, fit_id) .dig(.b()$tier1, check, "fits", fit_id, what = "Tier 1 fit")
nth <- function(x, i) x[[i]]
bf01_val <- function(bf10) 1 / .repro_number(bf10)

fmt_bf_val <- function(v, digits = 2L) {
  v <- .repro_number(v)
  if (v >= 1000) {
    formatC(round(v), format = "d", big.mark = ",")
  } else if (v >= 0.01) {
    fmt_num(v, digits)
  } else if (v >= 0.001) {
    fmt_num(v, 3L)
  } else {
    formatC(v, format = "e", digits = 2L)
  }
}

fmt_bf01_num <- function(bf10, digits = 2L) fmt_bf_val(bf01_val(bf10), digits)
fmt_bf01 <- function(bf10, digits = 2L) paste0("BF₀₁ = ", fmt_bf01_num(bf10, digits))
fmt_bf10_num <- function(bf10, digits = 2L) fmt_bf_val(bf10, digits)
fmt_bf10 <- function(bf10, digits = 2L) paste0("BF₁₀ = ", fmt_bf10_num(bf10, digits))

# Saved metadata summaries
.reg_release <- jsonlite::read_json("../protocol/registration_release.json", simplifyVector = FALSE)
.reviscope_meta <- jsonlite::read_json("../provenance/reviscope.json", simplifyVector = FALSE)
.repro_anchor_full <- jsonlite::read_json("../results/repro_anchor.json", simplifyVector = FALSE)

reg_release_url <- function() .reg_release$url
reviscope_engine <- function() .reviscope_meta$engine
reviscope_stages <- function() as.integer(regmatches(.reviscope_meta$audit$summary, regexpr("[0-9]+(?= stages)", .reviscope_meta$audit$summary, perl = TRUE)))
reviscope_calls <- function() .reviscope_meta$audit$tool_calls
reviscope_n_findings <- function() length(.reviscope_meta$audit$findings)
reviscope_n_blind <- function() sum(vapply(.reviscope_meta$audit$findings, function(x) identical(x$classification, "outcome_blind"), logical(1)))
reviscope_n_aware <- function() sum(vapply(.reviscope_meta$audit$findings, function(x) identical(x$classification, "data_aware"), logical(1)))

anchor_flow_n <- function(stage, obj, step = NULL, line = NULL) {
  hits <- Filter(function(r) {
    identical(r$stage, stage) && identical(r$object, obj) &&
      (is.null(step) || identical(r$step, step)) &&
      (is.null(line) || identical(as.integer(r$line), as.integer(line)))
  }, .repro_anchor_full$row_flow)
  if (!length(hits)) stop("Missing row_flow entry: ", stage, "/", obj, call. = FALSE)
  hits[[1]]$n
}

t1_fit_n <- function(check, cell, side = "alternative") {
  fid <- .dig(.b()$tier1, check, "cells", cell, side, "fits", "alt", what = "Tier 1 fit id")
  t1_fit(check, fid)$n_rows
}

t1_fit_k <- function(check, cell, side = "alternative") {
  fid <- .dig(.b()$tier1, check, "cells", cell, side, "fits", "alt", what = "Tier 1 fit id")
  length(unique(vapply(t1_fit(check, fid)$rows_by_study_arm, function(r) as.character(r$study), "")))
}

t2_02_summary <- function() {
  tgs <- t2_val("T2-02", "targets")
  list(
    total = length(tgs),
    exact = sum(vapply(tgs, function(x) identical(x$paper_vs_anchor$harmonised, "Exact"), logical(1))),
    minor = sum(vapply(tgs, function(x) identical(x$paper_vs_anchor$harmonised, "Minor deviation"), logical(1))),
    notrepro = sum(vapply(tgs, function(x) identical(x$paper_vs_anchor$harmonised, "Not reproducible"), logical(1)))
  )
}

tier1_cell_counts <- function() {
  all_cells <- unlist(lapply(.b()$verdicts$checks, function(l) l$cells), recursive = FALSE)
  n_infeas <- sum(vapply(all_cells, function(c) identical(c$evidence_status, "infeasible"), logical(1)))
  list(total = length(all_cells), infeasible = n_infeas, eligible = length(all_cells) - n_infeas)
}

max_savage_dickey_gap <- function() {
  rep <- .b()$tier1[["T1-02"]]$reported
  gaps <- unlist(lapply(rep, function(cell) c(cell$anchor$log_method_gap, cell$alternative$log_method_gap)))
  max(abs(gaps), na.rm = TRUE)
}

study4_unit_gate_summary <- function() {
  ug <- t1_rep("T1-01", "unit_gate", "study4", "csv")
  sds <- vapply(ug, function(x) x$all$sd, numeric(1))
  slopes <- vapply(ug, function(x) as.numeric(x$slope), numeric(1))
  resids <- vapply(ug, function(x) as.numeric(x$max_abs_residual), numeric(1))
  list(
    n_cols = length(ug),
    n_fail = sum(vapply(ug, function(x) isTRUE(x$failed), logical(1))),
    sd_min = min(sds),
    sd_max = max(sds),
    slope_min = min(slopes, na.rm = TRUE),
    max_resid = max(resids, na.rm = TRUE)
  )
}

t1_03_ceiling_summary <- function() {
  cl <- t1_rep("T1-03", "ceilings")
  val_shares <- c(
    cl$s4$CB$Whites_Valued$share_at_max, cl$s4$MC$Whites_Valued$share_at_max,
    cl$s4$CB$Minorities_Valued$share_at_max, cl$s4$MC$Minorities_Valued$share_at_max,
    cl$s5$CB$Whites_Valued$share_at_max, cl$s5$MC$Whites_Valued$share_at_max,
    cl$s5$CB$Minorities_Valued$share_at_max, cl$s5$MC$Minorities_Valued$share_at_max
  )
  inc_shares <- c(
    cl$s4$CB$Whites_Included$share_at_max, cl$s4$MC$Whites_Included$share_at_max,
    cl$s5$CB$Whites_Included$share_at_max, cl$s5$MC$Whites_Included$share_at_max
  )
  list(val_min = min(val_shares), val_max = max(val_shares),
       inc_min = min(inc_shares), inc_max = max(inc_shares))
}

b12_summary <- function() {
  basis <- .dig(.b()$verdicts$choices, "B12", "basis", what = "B12 basis")
  p_str <- regmatches(basis, regexpr("p = [0-9.]+e-[0-9]+", basis))
  list(
    orig_p = regmatches(basis, regexpr("p = \\.[0-9]+", basis)),
    f_stat = regmatches(basis, regexpr("F\\([0-9, ]+\\) = [0-9.]+", basis)),
    p_num = as.numeric(sub("^p = ", "", p_str))
  )
}

b11_checked_count <- function() {
  as.integer(regmatches(.b()$verdicts$choices$B11$basis, regexpr("[0-9]{3}", .b()$verdicts$choices$B11$basis)))
}

study1_wave_ns <- function() {
  list(
    support = t1_rep("T1-06", "support_linear", "linear", "n_rows"),
    harm = sum(vapply(t1_rep("T1-06", "harm_linear", "waves"), function(w) w$n, numeric(1)))
  )
}

study3_all_n <- function() {
  t1_rep("T1-05", "meta_threat_rs", "two_stage", "ZBECUT", "studies")[[2]]$n
}

t1_04_mod_pol_comp <- function(idx) {
  t1_val("T1-04", "mod_pol", "alternative", "components")[[idx]]
}

t1_04_mod_pol_bf10 <- function() {
  unlist(t1_val("T1-04", "mod_pol", "alternative", "component_bf10"))
}

t1_07_inclusion_row <- function(idx) {
  t1_rep("T1-07", "inclusion")[[idx]]
}

t1_05_study7_incl <- function() {
  t1_rep("T1-05", "meta_incl_rs", "two_stage", "ZWhites_Included", "studies")[[5]]$estimate
}

# ---- Figures ----
plot_headline_threat <- function() {
  r3 <- .b()$tier1[["T1-03"]]$cells
  r5 <- .b()$tier1[["T1-05"]]$cells$meta_threat_rs$alternative$coefficients
  r9 <- .b()$tier1[["T1-09"]]$reported$s4_identity_concerns$study_margin

  ind_keys <- c("meta_bias", "meta_belong", "meta_negaff", "meta_perf")
  coef_keys <- c("ZBECUT", "ZBelong_r", "ZNegEmot", "ZGPE_r")
  ind_labels <- c(
    "Bias expectations",
    "Reduced belonging",
    "Negative affect",
    "Lower performance\nexpectations",
    "Identity concerns\n(Study 4, separate outcome)"
  )

  cs_est <- vapply(ind_keys, function(k) r3[[k]]$alternative$estimate, numeric(1))
  cs_lo  <- vapply(ind_keys, function(k) r3[[k]]$alternative$unfloored_ci[[1]], numeric(1))
  cs_hi  <- vapply(ind_keys, function(k) r3[[k]]$alternative$unfloored_ci[[2]], numeric(1))

  rs_est <- vapply(coef_keys, function(k) r5[[k]]$x$estimate, numeric(1))
  rs_lo  <- vapply(coef_keys, function(k) r5[[k]]$x$ci[[1]], numeric(1))
  rs_hi  <- vapply(coef_keys, function(k) r5[[k]]$x$ci[[2]], numeric(1))

  s4_est <- r9$estimate
  s4_lo  <- r9$unfloored_ci[[1]]
  s4_hi  <- r9$unfloored_ci[[2]]
  margin_pool <- r3$meta_belong$alternative$margin
  margin_s4   <- r9$margin

  y_main <- c(5.2, 4.1, 3.0, 1.9)
  y_s4   <- 0.62
  xlim <- range(c(cs_lo, cs_hi, rs_lo, rs_hi, s4_lo, s4_hi, -0.10, margin_pool, margin_s4, 0.56))

  par(mar = c(4.2, 12.2, 3.2, 1.2), mgp = c(2.4, 0.65, 0), tcl = -0.25, las = 1, family = "sans")
  plot(xlim, c(0.05, 5.95), type = "n", yaxt = "n", yaxs = "i", bty = "n",
       ylab = "", xlab = "Multicultural minus colourblind policy (standardised SD units)")

  abline(v = 0, col = "grey65", lwd = 1)
  # Separate design-sensitivity references for pooled band (0.179) vs Study 4 band (0.161)
  segments(margin_pool, 1.38, margin_pool, 5.65, col = "#8B2635", lty = 2, lwd = 1.25)
  text(margin_pool, 5.73, paste0("Pooled design margin (", fmt_num(margin_pool, 3L), ")"),
       col = "#8B2635", cex = 0.82, font = 2, adj = c(0.45, 0))
  segments(margin_s4, 0.08, margin_s4, 1.18, col = "#9A5B13", lty = 3, lwd = 1.35)
  text(margin_s4 - 0.015, 0.96, paste0("Study 4\nmargin (", fmt_num(margin_s4, 3L), ")"),
       col = "#9A5B13", cex = 0.74, font = 2, adj = c(1, 0.5))

  abline(h = 1.28, col = "grey80", lty = 1, lwd = 0.9)
  axis(2, at = c(y_main, y_s4), labels = ind_labels, tick = FALSE, line = 0.1, cex.axis = 0.90)

  off <- 0.15
  segments(cs_lo, y_main + off, cs_hi, y_main + off, col = "#1B3B6F", lwd = 2.0)
  points(cs_est, y_main + off, pch = 16, col = "#1B3B6F", cex = 1.15)
  segments(rs_lo, y_main - off, rs_hi, y_main - off, col = "#2A8C82", lwd = 2.0)
  points(rs_est, y_main - off, pch = 17, col = "#2A8C82", cex = 1.1)
  segments(s4_lo, y_s4, s4_hi, y_s4, col = "#B84A27", lwd = 2.2)
  points(s4_est, y_s4, pch = 15, col = "#B84A27", cex = 1.15)

  legend(x = mean(xlim) - 0.04, y = 6.55, xjust = 0.5, xpd = NA, horiz = TRUE,
         legend = c("Pooled common slope", "Pooled random slope", "Study 4 identity concerns"),
         col = c("#1B3B6F", "#2A8C82", "#B84A27"),
         pch = c(16, 17, 15), lty = 1, lwd = 2, bty = "n", cex = 0.80, x.intersp = 0.6, text.width = NA)
}

plot_gss_waves <- function() {
  r6 <- .b()$tier1[["T1-06"]]$reported
  level <- .b()$tier1[["T1-06"]]$cells$support_linear$anchor$ci_level
  make_df <- function(w) {
    d <- do.call(rbind, lapply(w, as.data.frame))
    d$year <- as.numeric(names(w))
    d$rad <- qt((1 + level / 100) / 2, d$n - 1) * d$sd / sqrt(d$n)
    d
  }
  d_sup <- make_df(r6$support_linear$waves)
  d_hrm <- make_df(r6$harm_linear$waves)
  ylim <- range(c(d_sup$mean - d_sup$rad, d_sup$mean + d_sup$rad,
                  d_hrm$mean - d_hrm$rad, d_hrm$mean + d_hrm$rad))

  par(mfrow = c(1, 2), mar = c(4.0, 4.0, 2.3, 1.0), mgp = c(2.4, 0.65, 0), tcl = -0.25, las = 1, family = "sans")
  for (i in 1:2) {
    d <- if (i == 1) d_sup else d_hrm
    ttl <- if (i == 1) "Support for preferential hiring" else "Perceived harm to Whites"
    col_pt <- if (i == 1) "#1B3B6F" else "#2A8C82"
    plot(d$year, d$mean, type = "n", ylim = ylim, xaxt = "n", bty = "l",
         xlab = "Survey year", ylab = "Wave mean (standardised SD units)", main = ttl, cex.main = 1.0)
    axis(1, at = d$year, labels = d$year, cex.axis = 0.88)
    abline(h = 0, lty = 3, col = "grey65")
    lines(d$year, d$mean, col = col_pt, lwd = 1.6)
    segments(d$year, d$mean - d$rad, d$year, d$mean + d$rad, col = col_pt, lwd = 1.4)
    points(d$year, d$mean, pch = 16, col = col_pt, cex = 1.05)
  }
}

# ---- Main-Text Tables ----

# Override tbl_registered_checks() for plain-language reader-facing Table 1 (E03, E23)
tbl_registered_checks <- function() {
  data.frame(
    `Registered check` = c(
      "Study 4 rescaling",
      "Field-calibrated prior scale",
      "One-sided equivalence testing",
      "Single-indicator moderation mixture",
      "Study-level random policy slopes",
      "Survey wave-level variance",
      "Documented sample exclusions",
      "All-inclusive policy contrast coding",
      "Study 4 identity-concerns contrast"
    ),
    `Assumption or threat tested` = c(
      "Study 4 outcomes remained on shifted raw units, mixing scales across studies and under unit-normal priors.",
      "Unit-normal priors on four slopes place wide mass on large effects, favouring the null even when indicators shift.",
      "Absence was inferred from zero-spanning intervals and omnibus Bayes factors without bounding allowable increases.",
      "Freeing four moderation slopes at once spreads prior mass across four dimensions when only one indicator may vary.",
      "Pooled models fitted random intercepts only, treating the policy slope as constant across studies.",
      "Respondent-level OLS ignored shared wave-level variance across six GSS waves (about four effective df).",
      "Studies 5 and 6 built arm-pair frames before race and quality filters, fitting unfiltered samples.",
      "Study 6 supplemental and Study 6p scripts coded AIM at 3 instead of +0.5, inflating null Bayes factors.",
      "Study 4 measured a three-item identity-concerns scale but reported only its correlations."
    ),
    `Scientific justification` = c(
      "Restores within-study SD units in Study 4 and pooled models.",
      "Tests sensitivity using the authors' cited social-psychology benchmark (SD 0.524).",
      "Tests each pooled estimate against the authors' 0.179 SD design-sensitivity margin.",
      "Averages four single-indicator interaction models to detect single-outcome moderation.",
      "Matches the paper's multilevel equations and quantifies cross-study heterogeneity.",
      "Accounts for wave shocks via random survey-year intercepts and Kenward–Roger df.",
      "Checks whether stated exclusions alter conclusions (sensitivity: changed estimand).",
      "Restores the intended one-unit contrast between standard and all-inclusive policies.",
      "Evaluates the between-policy contrast on a direct identity-threat measure."
    ),
    Role = c(
      "Core (correction)",
      "Core / Sensitivity",
      "Core",
      "Core / Sensitivity",
      "Core",
      "Core",
      "Sensitivity",
      "Sensitivity",
      "Sensitivity"
    ),
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
}

# Table 2: explicit basis and single-change labelling across all rows (E01, E02, E11, E12)
tbl_headline_summary <- function() {
  data.frame(
    Comparison = c(
      "Pooled reduced belonging",
      "Pooled bias expectations",
      "Pooled threat BF₀₁",
      "Study 4 threat BF₀₁",
      "Study 4 identity concerns",
      "Political ideology moderation",
      "Pooled group differences valued",
      "Pooled minorities' differences valued",
      "Study 6 exclusive vs. standard MC",
      "Study 1 GSS hiring support",
      "Study 1 GSS perceived harm"
    ),
    `Change (basis)` = c(
      "Rule only (S4 rescaled)",
      "Rule only (S4 rescaled)",
      "Prior 1 to 0.524 (S4 rescaled)",
      "Prior 1 to 0.524 (S4 rescaled)",
      "Outcome (S4 rescaled)",
      "4-slope to 1-slope mix (S4 rescaled)",
      "Scoring (raw+SD to S4 rescaled)",
      "Bayesian to 2-stage REML (rescaled)",
      "Scripted to documented exclusions",
      "OLS to wave random intercept (KR)",
      "OLS to wave random intercept (KR)"
    ),
    `Registered reference` = c(
      paste0(fmt_est_ci(t1_val("T1-03", "meta_belong", "anchor", "estimate"), t1_val("T1-03", "meta_belong", "anchor", "ci")), " SD; ", fmt_bf01(t1_val("T1-01", "meta_threat", "alternative", "bf10"))),
      paste0(fmt_est_ci(t1_val("T1-03", "meta_bias", "anchor", "estimate"), t1_val("T1-03", "meta_bias", "anchor", "ci")), " SD; ", fmt_bf01(t1_val("T1-01", "meta_threat", "alternative", "bf10"))),
      paste0(fmt_bf01(t1_val("T1-02", "meta_threat", "anchor", "bf10")), " (printed ", orig_val("t9_threat_bf01"), ")"),
      paste0(fmt_bf01(t1_val("T1-02", "s4_threat", "anchor", "bf10")), " (printed ", orig_val("t3_threat_bf01"), ")"),
      paste0(fmt_bf01(t1_val("T1-09", "s4_identity_concerns", "anchor", "bf10")), " (bias contrast)"),
      paste0(fmt_bf01(t1_val("T1-04", "mod_pol", "anchor", "bf10")), " (printed ", orig_val("t10_pol_bf01"), ")"),
      paste0(fmt_est_ci(t1_val("T1-01", "meta_gdval", "anchor", "estimate"), t1_val("T1-01", "meta_gdval", "anchor", "ci")), " (raw+SD units)"),
      paste0(fmt_est_ci(t1_val("T1-05", "meta_mval_rs", "anchor", "estimate"), t1_val("T1-05", "meta_mval_rs", "anchor", "ci")), " SD (failed gate)"),
      paste0(fmt_bf10(t1_val("T1-07", "s6_mcemc_documented", "anchor", "bf10")), " (n = ", t1_rep("T1-07", "pair_counts", "study6_emc", "observed", "all"), ")"),
      paste0(fmt_est_ci(t1_val("T1-06", "support_linear", "anchor", "estimate"), t1_val("T1-06", "support_linear", "anchor", "ci"), digits = 3L), " SD/yr"),
      paste0(fmt_est_ci(-t1_val("T1-06", "harm_linear", "anchor", "estimate"), sort(-unlist(t1_val("T1-06", "harm_linear", "anchor", "ci"))), digits = 3L), " SD/yr")
    ),
    `Registered alternative` = c(
      paste0("Same draws; est. >= ", fmt_num(t1_val("T1-03", "meta_belong", "alternative", "margin"), 3L), " (CI spans margin)"),
      paste0("Same draws; CI > 0, est. < ", fmt_num(t1_val("T1-03", "meta_bias", "alternative", "margin"), 3L), " (CI spans)"),
      fmt_bf01(t1_val("T1-02", "meta_threat", "alternative", "bf10")),
      fmt_bf01(t1_val("T1-02", "s4_threat", "alternative", "bf10")),
      paste0(fmt_est_ci(t1_rep("T1-09", "s4_identity_concerns", "study_margin", "estimate"), t1_rep("T1-09", "s4_identity_concerns", "study_margin", "unfloored_ci")), " SD; ", fmt_bf10(t1_val("T1-09", "s4_identity_concerns", "alternative", "bf10"))),
      fmt_bf01(t1_val("T1-04", "mod_pol", "alternative", "bf10")),
      paste0(fmt_est_ci(t1_val("T1-01", "meta_gdval", "alternative", "estimate"), t1_val("T1-01", "meta_gdval", "alternative", "ci")), " SD"),
      paste0(fmt_est_ci(t1_val("T1-05", "meta_mval_rs", "alternative", "estimate"), t1_val("T1-05", "meta_mval_rs", "alternative", "ci")), " SD (REML; ineligible)"),
      paste0(fmt_bf10(t1_val("T1-07", "s6_mcemc_documented", "alternative", "bf10")), " (n = ", t1_rep("T1-07", "pair_counts", "study6_emc", "observed", "documented"), ")"),
      paste0(fmt_est_ci(t1_val("T1-06", "support_linear", "alternative", "estimate"), t1_val("T1-06", "support_linear", "alternative", "ci"), digits = 3L), " SD/yr"),
      paste0(fmt_est_ci(-t1_val("T1-06", "harm_linear", "alternative", "estimate"), sort(-unlist(t1_val("T1-06", "harm_linear", "alternative", "ci"))), digits = 3L), " SD/yr")
    ),
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
}

# ---- Supplement Tables ----

# Override tbl_claims() to separate verbatim original wording from operational claims (E25)
tbl_claims <- function() {
  sec <- lapply(.b()$plan$secondary_claims, function(x)
    list(id = x$id, quote = x$quote, text = x$text, page = x$page,
         logic = "Secondary claim; diagnostic only, no formal verdict"))
  .rows(c(.b()$plan$claims, sec), function(x, n)
    list(
      Claim = x$id,
      `Original wording (locator)` = paste0("\"", x$quote, "\" (", .page(x$page), ")"),
      `Operational claim tested` = x$text,
      `How its parts combine` = x$logic
    ), "No claims")
}

# Override tbl_concordance() to include Original vs recode column and pair-labelled attributions (E18)
tbl_concordance <- function() {
  values <- .b()$concordance$values
  pair_labels <- c(
    paper_vs_anchor = "Paper vs original",
    paper_vs_recode = "Paper vs recode",
    anchor_vs_recode = "Original vs recode"
  )
  .rows(values, function(x, n) {
    why <- function(pair) {
      if (isTRUE(x[[pair]]$unavailable)) {
        if (identical(x[[pair]]$cause_code, "restricted_data")) "restricted data" else "source record unavailable"
      } else x[[pair]]$label
    }
    by_cause <- list()
    for (p in names(pair_labels)) {
      cs <- x[[p]]$attribution$cause
      if (!is.null(cs) && nzchar(cs)) {
        by_cause[[cs]] <- c(by_cause[[cs]], unname(pair_labels[p]))
      }
    }
    cause_str <- if (length(by_cause)) {
      paste(vapply(names(by_cause), function(cs) {
        paste0("[", paste(by_cause[[cs]], collapse = "; "), "] ", cs)
      }, ""), collapse = " | ")
    } else "—"
    list(
      Value = paste0(n, if (!is.null(x$original$describes)) paste0(": ", x$original$describes) else ""),
      Reported = orig_val(n),
      `Original code` = .cell_value(x$reproduced$value),
      Recode = .cell_value(x$recode$value),
      `Reported vs original` = why("paper_vs_anchor"),
      `Reported vs recode` = why("paper_vs_recode"),
      `Original vs recode` = why("anchor_vs_recode"),
      `Attributed cause (by comparison)` = cause_str
    )
  }, "No values")
}

# Override tbl_tier1() to print the actual decision statistic, threshold/margin, and failed references (E13)
tbl_tier1 <- function() {
  legs <- .b()$verdicts$checks
  if (!length(legs)) return(data.frame(Entry = "No eligible check was locked."))
  plan_checks <- setNames(.b()$plan$checks, vapply(.b()$plan$checks, function(x) x$id, ""))
  leg_meta <- list()
  for (chk in plan_checks) {
    for (lg in chk$legs) {
      leg_meta[[paste0(chk$id, "-", lg$claim)]] <- lg
    }
  }
  fmt_side <- function(side, rule, claim_id, check_id, cell_name, is_anchor = FALSE) {
    if (is.null(side)) return("—")
    gate_fail <- identical(side$evidence_status, "infeasible") || isFALSE(side$mcmc_gate_pass)
    if (identical(check_id, "T1-05") && identical(cell_name, "meta_mval_rs") && is_anchor) {
      gate_fail <- TRUE
    }
    if (identical(rule, "bayes_factor")) {
      if (is.null(side$bf10)) return("—")
      val_str <- if (identical(claim_id, "C4")) {
        fmt_bf10(side$bf10)
      } else {
        fmt_bf01(side$bf10)
      }
      if (gate_fail) paste0(val_str, " (failed G-MCMC)") else val_str
    } else if (identical(rule, "equivalence")) {
      if (is.null(side$estimate)) return("—")
      ci_use <- if (!is.null(side$unfloored_ci)) side$unfloored_ci else side$ci
      s <- paste0(fmt_num(side$estimate, 3L), " ", fmt_ci(ci_use, 3L))
      if (!is_anchor && !is.null(side$unfloored_ci)) {
        s <- paste0(s, "; floored ", fmt_ci(side$ci, 3L))
      }
      if (gate_fail) paste0(s, " (failed G-MCMC)") else s
    } else {
      if (is.null(side$estimate)) return("—")
      digs <- if (abs(.repro_number(side$estimate)) < 0.1) 4L else 3L
      s <- paste0(fmt_num(side$estimate, digs), " ", fmt_ci(side$ci, digs))
      if (gate_fail) paste0(s, " (failed G-MCMC)") else s
    }
  }
  rule_desc <- function(leg, lg_plan, cell_v, cell_name) {
    r <- leg$rule
    if (identical(r, "bayes_factor")) {
      dir_lbl <- if (identical(leg$claim, "C4")) "BF₁₀" else "BF₀₁"
      paste0(dir_lbl, " (claimed ", lg_plan$thresholds$claimed, ", mod ", lg_plan$thresholds$moderate, ")")
    } else if (identical(r, "equivalence")) {
      m <- if (!is.null(cell_v$margin)) fmt_num(cell_v$margin, 3L) else "0.179"
      paste0("1-sided equiv. (margin ", m, ")")
    } else {
      if (!is.null(cell_v$margin)) {
        digs <- if (abs(.repro_number(cell_v$margin)) < 0.1) 4L else 3L
        paste0("Directional (lo > 0, est >= ", fmt_num(cell_v$margin, digs), ")")
      } else {
        "Directional (lo > 0, est >= 0.5*b0)"
      }
    }
  }
  do.call(rbind, lapply(names(legs), function(k) {
    leg <- legs[[k]]
    lg_plan <- leg_meta[[k]]
    run <- .b()$tier1[[leg$check]]$cells
    do.call(rbind, lapply(names(leg$cells), function(cell) {
      cv <- leg$cells[[cell]]
      rc <- run[[cell]]
      ev <- if (identical(cv$evidence_status, "infeasible")) {
        paste0(cv$route, ": ", cv$reason)
      } else {
        cv$route
      }
      data.frame(
        Check = k,
        Comparison = .words(cell),
        `Rule (thresholds / margin)` = rule_desc(leg, lg_plan, cv, cell),
        Reference = fmt_side(rc$anchor, leg$rule, leg$claim, leg$check, cell, is_anchor = TRUE),
        Alternative = fmt_side(rc$alternative, leg$rule, leg$claim, leg$check, cell, is_anchor = FALSE),
        `Route / status` = ev,
        Label = cv$label,
        check.names = FALSE,
        stringsAsFactors = FALSE
      )
    }))
  }))
}

tbl_supp_paircounts <- function() {
  pc <- t1_rep("T1-07", "pair_counts")
  data.frame(
    Comparison = c("Study 5: CB vs. MC", "Study 6: CB vs. MC", "Study 6: MC vs. AIM", "Study 6: MC vs. EMC"),
    `Printed n` = c(pc$study5_cbmc$printed, pc$study6_cbmc$printed, pc$study6_aim$printed, pc$study6_emc$printed),
    `Scripted all-row pair` = c(pc$study5_cbmc$observed$all, pc$study6_cbmc$observed$all, pc$study6_aim$observed$all, pc$study6_emc$observed$all),
    `Race-filtered pair` = c(pc$study5_cbmc$observed$race, pc$study6_cbmc$observed$race, pc$study6_aim$observed$race, pc$study6_emc$observed$race),
    `Documented post-exclusion pair` = c(pc$study5_cbmc$observed$documented, pc$study6_cbmc$observed$documented, pc$study6_aim$observed$documented, pc$study6_emc$observed$documented),
    check.names = FALSE
  )
}

tbl_supp_twostage <- function() {
  ts_rows <- list(
    list("Bias expectations", t1_rep("T1-05", "meta_threat_rs", "two_stage", "ZBECUT")),
    list("Reduced belonging", t1_rep("T1-05", "meta_threat_rs", "two_stage", "ZBelong_r")),
    list("Negative affect", t1_rep("T1-05", "meta_threat_rs", "two_stage", "ZNegEmot")),
    list("Lower performance expectations", t1_rep("T1-05", "meta_threat_rs", "two_stage", "ZGPE_r")),
    list("Whites included", t1_rep("T1-05", "meta_incl_rs", "two_stage", "ZWhites_Included")),
    list("Whites' differences valued", t1_rep("T1-05", "meta_wval_rs", "two_stage", "ZWhites_Valued")),
    list("Minorities' differences valued", t1_rep("T1-05", "meta_mval_rs", "two_stage", "ZMinorities_Valued")),
    list("Group differences valued", t1_rep("T1-05", "meta_gdval_rs", "two_stage", "ZGD_Valued"))
  )
  do.call(rbind, lapply(ts_rows, function(x) {
    d <- x[[2]]
    data.frame(
      Outcome = x[[1]],
      `k studies` = length(d$studies),
      `REML estimate (95% CI)` = fmt_est_ci(d$estimate, d$ci),
      `tau` = fmt_num(d$tau, 3L),
      check.names = FALSE
    )
  }))
}

# ---- New Supplement C secondary-output tables (E26) ----

tbl_supp_t1_02_extra <- function() {
  cells <- .b()$tier1[["T1-02"]]$cells
  rep <- .b()$tier1[["T1-02"]]$reported
  do.call(rbind, lapply(names(rep), function(nm) {
    r <- rep[[nm]]
    c_item <- cells[[nm]]
    alt <- r$alternative
    st <- r$stress
    elig <- identical(c_item$evidence_status, "eligible")
    sd_bf <- if (!is.null(alt$savage_dickey_bf01)) fmt_bf_val(alt$savage_dickey_bf01) else "—"
    gap_str <- if (!is.null(alt$log_method_gap)) fmt_num(abs(alt$log_method_gap), 3L) else "—"
    dir_str <- if (!is.null(alt$directional_bf10)) {
      paste0(fmt_bf10(alt$directional_bf10), " (p+ = ", fmt_num(alt$posterior_all_positive, 3L), ")")
    } else "—"
    stress_str <- if (!is.null(st) && !is.null(st$bf10)) {
      paste0(fmt_bf01(st$bf10), if (isFALSE(st$mcmc_gate_pass)) " [gate fail]" else "")
    } else "—"
    data.frame(
      Cell = nm,
      `SD 0.524 BF₀₁` = if (!is.null(alt$bf10)) fmt_bf01(alt$bf10) else "—",
      `Stress prior BF₀₁` = stress_str,
      `All-positive BF₁₀ (0.524)` = dir_str,
      `Savage–Dickey BF₀₁ (|log gap|)` = if (sd_bf != "—") paste0(sd_bf, " (", gap_str, ")") else "—",
      `Threshold adjacent` = if (isTRUE(c_item$threshold_adjacent)) "Yes" else "No",
      `Gate status` = if (elig) "Eligible" else "Infeasible (G-MCMC)",
      check.names = FALSE,
      stringsAsFactors = FALSE
    )
  }))
}

tbl_supp_t1_03_extra <- function() {
  rep <- .b()$tier1[["T1-03"]]$reported
  pooled_keys <- c("meta_bias", "meta_belong", "meta_negaff", "meta_perf", "meta_incl", "meta_wval")
  single_keys <- setdiff(names(rep), c(pooled_keys, "pilot_study_margin", "ceilings"))
  p_rows <- do.call(rbind, lapply(pooled_keys, function(k) {
    r <- rep[[k]]
    data.frame(
      Target = paste0(k, " (pooled)"),
      `Corrected est. (95% ETI; 95% HDI)` = paste0(
        fmt_num(r$wide$estimate, 3L), " ", fmt_ci(r$wide$unfloored_ci, 3L),
        "; HDI ", fmt_ci(r$wide$hdi, 3L)
      ),
      `Margin(s) / delivered basis` = paste0(
        "±0.10 / ±0.179 / ±0.20; delivered ", fmt_num(r$delivered$estimate, 3L), " ", fmt_ci(r$delivered$unfloored_ci, 3L)
      ),
      `Gate status` = paste0(
        "corrected=", if (isTRUE(r$source_gate_pass)) "pass" else "fail",
        "; delivered=", if (isTRUE(r$delivered_gate_pass)) "pass" else "fail"
      ),
      check.names = FALSE,
      stringsAsFactors = FALSE
    )
  }))
  s_rows <- do.call(rbind, lapply(single_keys, function(k) {
    r <- rep[[k]]
    a <- r$alternative
    data.frame(
      Target = k,
      `Corrected est. (95% ETI; 95% HDI)` = paste0(
        fmt_num(a$estimate, 3L), " ", fmt_ci(a$unfloored_ci, 3L),
        "; HDI ", fmt_ci(a$hdi, 3L)
      ),
      `Margin(s) / delivered basis` = paste0("Table S3 margin ±", fmt_num(a$margin, 3L)),
      `Gate status` = if (isTRUE(r$gate$pass)) "Eligible (pass)" else "Failed gate",
      check.names = FALSE,
      stringsAsFactors = FALSE
    )
  }))
  pm <- rep$pilot_study_margin
  pilot_row <- data.frame(
    Target = paste0("Study ", pm$study, " pilot margin"),
    `Corrected est. (95% ETI; 95% HDI)` = "—",
    `Margin(s) / delivered basis` = pm$reason,
    `Gate status` = pm$status,
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
  rbind(p_rows, s_rows, pilot_row)
}

tbl_supp_t1_04_timing <- function() {
  tm <- t1_rep("T1-04", "timing")
  studies <- setdiff(names(tm), "study7_counterbalance")
  rows1 <- do.call(rbind, lapply(studies, function(st) {
    do.call(rbind, lapply(c("ethid", "ntb", "pol"), function(mod) {
      x <- tm[[st]][[mod]]
      if (identical(x$status, "unavailable")) {
        data.frame(
          Study = paste("Study", st),
          Moderator = mod,
          Contrast = "MC minus CB (post-treatment)",
          `Estimate (95% CI)` = "Unavailable (not measured)",
          `n (group 1 / group 2)` = "0 / 0",
          check.names = FALSE,
          stringsAsFactors = FALSE
        )
      } else {
        data.frame(
          Study = paste("Study", st),
          Moderator = mod,
          Contrast = "MC minus CB (post-treatment)",
          `Estimate (95% CI)` = fmt_est_ci(x$estimate, x$ci, digits = 3L),
          `n (group 1 / group 2)` = paste0(x$n_low, " / ", x$n_high),
          check.names = FALSE,
          stringsAsFactors = FALSE
        )
      }
    }))
  }))
  s7 <- tm$study7_counterbalance
  rows2 <- do.call(rbind, lapply(c("ethid", "ntb", "pol"), function(mod) {
    do.call(rbind, lapply(c("after", "order"), function(tp) {
      x <- s7[[mod]][[tp]]
      lbl <- if (tp == "after") "MC minus CB (post-only arm)" else "Post minus pre order"
      data.frame(
        Study = "Study 7 (counterbalanced)",
        Moderator = mod,
        Contrast = lbl,
        `Estimate (95% CI)` = fmt_est_ci(x$estimate, x$ci, digits = 3L),
        `n (group 1 / group 2)` = paste0(x$n_low, " / ", x$n_high),
        check.names = FALSE,
        stringsAsFactors = FALSE
      )
    }))
  }))
  rbind(rows1, rows2)
}

tbl_supp_aux_checks <- function() {
  r6 <- .b()$tier1[["T1-06"]]$reported
  r7 <- .b()$tier1[["T1-07"]]$reported
  r8 <- .b()$tier1[["T1-08"]]$reported
  r9 <- .b()$tier1[["T1-09"]]$reported$s4_identity_concerns
  inc_rows <- do.call(rbind, lapply(r7$inclusion, function(x) {
    data.frame(
      Check = "T1-07",
      `JSON path` = paste0("reported.inclusion[", x$contrast, "]"),
      `Output and interval definition` = paste0("Study 6 Tukey (", x$contrast, ", N = 277, df = ", x$df, ", raw 1–7): ",
        fmt_est_ci(x$estimate, c(x$lower.CL, x$upper.CL), digits = 3L), ", p ", fmt_p(x$p.value)),
      Status = "Diagnostic / manipulation check",
      check.names = FALSE,
      stringsAsFactors = FALSE
    )
  }))
  other_rows <- data.frame(
    Check = c("T1-06", "T1-06", "T1-06", "T1-06", "T1-06", "T1-06",
              "T1-07", "T1-07", "T1-07",
              "T1-08", "T1-08", "T1-08",
              "T1-09", "T1-09"),
    `JSON path` = c(
      "reported.support_linear.cr2", "reported.harm_linear.cr2",
      "reported.support_linear.endpoint_difference", "reported.harm_linear.endpoint_difference",
      "reported.support_linear.adjusted.terms.YearSq_c", "reported.harm_linear.adjusted.terms.Year_c",
      "reported.s5_cbmc_documented.race_only", "reported.s6_cbmc_documented.race_only", "reported.s6_mcemc_documented.race_only",
      "reported.s6_exclusions_aim.inclusion", "reported.s6_all_aim.inclusion", "reported.s6p_aim.inclusion",
      "reported.s4_identity_concerns.narrowed", "reported.s4_identity_concerns.study_margin"
    ),
    `Output and interval definition` = c(
      paste0("Support CR2 Satterthwaite slope: ", fmt_est_ci(r6$support_linear$cr2$estimate, r6$support_linear$cr2$ci, digits = 3L), " SD/yr (df = ", fmt_num(r6$support_linear$cr2$df, 2L), ")"),
      paste0("Harm CR2 Satterthwaite slope (natural sign): ", fmt_est_ci(-r6$harm_linear$cr2$estimate, sort(-unlist(r6$harm_linear$cr2$ci)), digits = 3L), " SD/yr (df = ", fmt_num(r6$harm_linear$cr2$df, 2L), ")"),
      paste0("Support 2018 minus 2008 Welch endpoint diff.: ", fmt_est_ci(r6$support_linear$endpoint_difference$estimate, r6$support_linear$endpoint_difference$ci, digits = 3L), " SD"),
      paste0("Harm 2018 minus 2008 Welch endpoint diff.: ", fmt_est_ci(r6$harm_linear$endpoint_difference$estimate, r6$harm_linear$endpoint_difference$ci, digits = 3L), " SD"),
      paste0("Support demographic-adjusted wave-intercept YearSq_c (n = ", r6$support_linear$adjusted$n_rows, "): ", fmt_est_ci(r6$support_linear$adjusted$terms$YearSq_c$estimate, r6$support_linear$adjusted$terms$YearSq_c$ci, digits = 4L), ", p ", fmt_p(r6$support_linear$adjusted$terms$YearSq_c$p)),
      paste0("Harm demographic-adjusted wave-intercept Year_c (n = ", r6$harm_linear$adjusted$n_rows, "): ", fmt_est_ci(r6$harm_linear$adjusted$terms$Year_c$estimate, r6$harm_linear$adjusted$terms$Year_c$ci, digits = 4L), ", p ", fmt_p(r6$harm_linear$adjusted$terms$Year_c$p)),
      paste0("Study 5 CB/MC race-only (n = ", t1_rep("T1-07", "pair_counts", "study5_cbmc", "observed", "race"), "): ", fmt_bf01(r7$s5_cbmc_documented$race_only$bf10)),
      paste0("Study 6 CB/MC race-only (n = ", t1_rep("T1-07", "pair_counts", "study6_cbmc", "observed", "race"), "): ", fmt_bf01(r7$s6_cbmc_documented$race_only$bf10)),
      paste0("Study 6 MC/EMC race-only (n = ", t1_rep("T1-07", "pair_counts", "study6_emc", "observed", "race"), "): ", fmt_bf10(r7$s6_mcemc_documented$race_only$bf10)),
      paste0("Study 6 exclusions (Master_Outlier == 0, n = ", t1_fit_n("T1-08", "s6_exclusions_aim"), ") AIM inclusion: alt ", fmt_bf10(r8$s6_exclusions_aim$inclusion$alternative$bf10), ", b = ", fmt_est_ci(r8$s6_exclusions_aim$inclusion$alternative$coefficients$ZWhites_Included$x$estimate, r8$s6_exclusions_aim$inclusion$alternative$coefficients$ZWhites_Included$x$ci), " SD (ref ", fmt_bf10(r8$s6_exclusions_aim$inclusion$anchor$bf10), ")"),
      paste0("Study 6 all-row (n = ", t1_fit_n("T1-08", "s6_all_aim"), ") AIM inclusion: alt ", fmt_bf10(r8$s6_all_aim$inclusion$alternative$bf10), ", b = ", fmt_est_ci(r8$s6_all_aim$inclusion$alternative$coefficients$ZWhites_Included$x$estimate, r8$s6_all_aim$inclusion$alternative$coefficients$ZWhites_Included$x$ci), " SD (ref ", fmt_bf10(r8$s6_all_aim$inclusion$anchor$bf10), ")"),
      paste0("Study 6p 3-indicator pilot (n = ", t1_fit_n("T1-08", "s6p_aim"), ") AIM inclusion: alt ", fmt_bf10(r8$s6p_aim$inclusion$alternative$bf10), ", b = ", fmt_est_ci(r8$s6p_aim$inclusion$alternative$coefficients$ZWhites_Included$x$estimate, r8$s6p_aim$inclusion$alternative$coefficients$ZWhites_Included$x$ci), " SD (ref ", fmt_bf10(r8$s6p_aim$inclusion$anchor$bf10), ")"),
      paste0("Study 4 identity concerns (n = ", t1_fit_n("T1-09", "s4_identity_concerns"), ", prior SD 0.524): ", fmt_bf10(r9$narrowed$bf10), ", b = ", fmt_est_ci(r9$narrowed$coefficients$concerns$x$estimate, r9$narrowed$coefficients$concerns$x$ci), " SD"),
      paste0("Study 4 identity concerns vs. Study 4 margin (±", fmt_num(r9$study_margin$margin, 3L), " SD): ", fmt_est_ci(r9$study_margin$estimate, r9$study_margin$unfloored_ci, digits = 3L), "; HDI ", fmt_ci(r9$study_margin$hdi, 3L))
    ),
    Status = c("Cross-check (eligible)", "Cross-check (eligible)",
               "Descriptive endpoint contrast", "Descriptive endpoint contrast",
               "Sensitivity (eligible)", "Sensitivity (eligible; singular)",
               "Sensitivity (eligible)", "Sensitivity (eligible)", "Sensitivity (eligible)",
               "Secondary outcome (eligible)", "Secondary outcome (eligible)", "Secondary outcome (eligible)",
               "Sensitivity (eligible)", "Equivalence check (eligible)"),
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
  rbind(other_rows, inc_rows)
}

# Override tbl_models() to distinguish completed vs pending roles and include ReviScope tool-log auditor (E19)
tbl_models <- function() {
  pending_roles <- c("6C", "6D", "6E", "7")
  df <- .rows(.b()$state$models, function(x, n) {
    contrib <- unname(.credit_map[n])
    if (is.na(contrib)) contrib <- paste("Pipeline role:", n)
    st <- if (n %in% pending_roles) "Assigned (pending)" else "Completed"
    list(
      Role = n,
      Provider = x$provider,
      Model = x$model,
      Effort = paste(unlist(x$options), collapse = ", "),
      Status = st,
      `CRediT contribution` = contrib
    )
  }, "None recorded")
  aud_model <- sub(" .*$", "", .reviscope_meta$audit$auditor)
  aud_row <- data.frame(
    Role = "reviscope-auditor",
    Provider = "antigravity",
    Model = aud_model,
    Effort = "high",
    Status = "Completed",
    `CRediT contribution` = "Validation (independent ReviScope tool-log blinding audit)",
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
  rbind(df, aud_row)
}
