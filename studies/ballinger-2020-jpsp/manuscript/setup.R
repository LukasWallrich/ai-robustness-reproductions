# Shared setup for manuscript.qmd and supplement.qmd. Strict: a missing input stops the render.
source("quarto_helpers.R")
load_repro_bundle("..")
knitr::opts_chunk$set(echo = FALSE)

# Read-only lookup and formatting helpers over saved JSON files (no model fitting).
t1_rep <- function(check, ...) .dig(.b()$tier1, check, "reported", ..., what = "Tier 1 reported")
nth <- function(x, i) x[[i]]
bf01_val <- function(bf10) 1 / .repro_number(bf10)
fmt_bf01_num <- function(bf10, digits = 2L) {
  v <- bf01_val(bf10)
  if (v >= 1000) formatC(round(v), format = "d", big.mark = ",") else fmt_num(v, digits)
}
fmt_bf01 <- function(bf10, digits = 2L) paste0("BF₀₁ = ", fmt_bf01_num(bf10, digits))
fmt_bf10 <- function(bf10, digits = 2L) paste0("BF₁₀ = ", fmt_num(bf10, digits))

# Saved metadata summaries
.reg_release <- jsonlite::read_json("../protocol/registration_release.json", simplifyVector = FALSE)
.reviscope_meta <- jsonlite::read_json("../provenance/reviscope.json", simplifyVector = FALSE)

reg_release_url <- function() .reg_release$url
reviscope_engine <- function() .reviscope_meta$engine
reviscope_stages <- function() as.integer(regmatches(.reviscope_meta$audit$summary, regexpr("[0-9]+(?= stages)", .reviscope_meta$audit$summary, perl = TRUE)))
reviscope_calls <- function() .reviscope_meta$audit$tool_calls
reviscope_n_findings <- function() length(.reviscope_meta$audit$findings)
reviscope_n_blind <- function() sum(vapply(.reviscope_meta$audit$findings, function(x) identical(x$classification, "outcome_blind"), logical(1)))
reviscope_n_aware <- function() sum(vapply(.reviscope_meta$audit$findings, function(x) identical(x$classification, "data_aware"), logical(1)))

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
  list(
    n_cols = length(ug),
    n_fail = sum(vapply(ug, function(x) isTRUE(x$failed), logical(1))),
    sd_min = min(sds),
    sd_max = max(sds),
    slope_min = min(slopes, na.rm = TRUE)
  )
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
    "Identity concerns\n(Study 4, unreported)"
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
  margin <- r3$meta_belong$alternative$margin

  y_main <- c(5.2, 4.1, 3.0, 1.9)
  y_s4   <- 0.65
  xlim <- range(c(cs_lo, cs_hi, rs_lo, rs_hi, s4_lo, s4_hi, -0.10, margin, 0.56))

  par(mar = c(4.2, 11.4, 3.2, 1.2), mgp = c(2.4, 0.65, 0), tcl = -0.25, las = 1, family = "sans")
  plot(xlim, c(0.05, 5.95), type = "n", yaxt = "n", yaxs = "i", bty = "n",
       ylab = "", xlab = "Multicultural minus colourblind policy (standardised SD units)")

  abline(v = 0, col = "grey65", lwd = 1)
  segments(margin, 0.05, margin, 5.65, col = "#8B2635", lty = 2, lwd = 1.25)
  text(margin, 5.75, paste0("Authors' harm margin (", fmt_num(margin, 3L), ")"),
       col = "#8B2635", cex = 0.85, font = 2, adj = c(0.5, 0))
  abline(h = 1.28, col = "grey85", lty = 3, lwd = 1)
  axis(2, at = c(y_main, y_s4), labels = ind_labels, tick = FALSE, line = 0.1, cex.axis = 0.92)

  off <- 0.15
  segments(cs_lo, y_main + off, cs_hi, y_main + off, col = "#1B3B6F", lwd = 2.0)
  points(cs_est, y_main + off, pch = 16, col = "#1B3B6F", cex = 1.15)
  segments(rs_lo, y_main - off, rs_hi, y_main - off, col = "#2A8C82", lwd = 2.0)
  points(rs_est, y_main - off, pch = 17, col = "#2A8C82", cex = 1.1)
  segments(s4_lo, y_s4, s4_hi, y_s4, col = "#B84A27", lwd = 2.2)
  points(s4_est, y_s4, pch = 15, col = "#B84A27", cex = 1.15)

  legend(x = mean(xlim) - 0.08, y = 6.55, xjust = 0.5, xpd = NA, horiz = TRUE,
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

tbl_headline_summary <- function() {
  data.frame(
    Comparison = c(
      "Pooled reduced belonging (vs. 0.179 SD margin)",
      "Pooled bias expectations (vs. 0.179 SD margin)",
      "Pooled threat BF₀₁ (prior SD 1 vs. 0.524)",
      "Study 4 threat BF₀₁ (prior SD 1 vs. 0.524)",
      "Study 4 unreported identity concerns",
      "Political ideology moderation BF₀₁ (4-DV vs. 1-DV mix)",
      "Pooled group differences valued (Study 4 rescaled)",
      "Pooled minorities' differences valued (2-stage REML)",
      "Study 6 exclusive vs. standard MC threat",
      "Study 1 GSS hiring support (wave random intercept)",
      "Study 1 GSS perceived harm (wave random intercept)"
    ),
    `Original-code rerun` = c(
      paste0(fmt_est_ci(t1_rep("T1-03", "meta_belong", "delivered", "estimate"), t1_rep("T1-03", "meta_belong", "delivered", "unfloored_ci")), " SD"),
      paste0(fmt_est_ci(t1_rep("T1-03", "meta_bias", "delivered", "estimate"), t1_rep("T1-03", "meta_bias", "delivered", "unfloored_ci")), " SD"),
      fmt_bf01(t1_val("T1-02", "meta_threat", "anchor", "bf10")),
      fmt_bf01(t1_val("T1-02", "s4_threat", "anchor", "bf10")),
      paste0(fmt_bf01(t1_val("T1-09", "s4_identity_concerns", "anchor", "bf10")), " (bias anchor)"),
      fmt_bf01(t1_val("T1-04", "mod_pol", "anchor", "bf10")),
      paste0(fmt_est_ci(t1_val("T1-01", "meta_gdval", "anchor", "estimate"), t1_val("T1-01", "meta_gdval", "anchor", "ci")), " SD"),
      paste0(fmt_est_ci(t1_val("T1-01", "meta_mval", "anchor", "estimate"), t1_val("T1-01", "meta_mval", "anchor", "ci")), " SD (divergent)"),
      paste0(fmt_bf10(t1_val("T1-07", "s6_mcemc_documented", "anchor", "bf10")), " (n = ", t1_rep("T1-07", "pair_counts", "study6_emc", "observed", "all"), ")"),
      paste0(fmt_est_ci(t1_val("T1-06", "support_linear", "anchor", "estimate"), t1_val("T1-06", "support_linear", "anchor", "ci"), digits = 3L), " SD/yr"),
      paste0(fmt_est_ci(-t1_val("T1-06", "harm_linear", "anchor", "estimate"), sort(-unlist(t1_val("T1-06", "harm_linear", "anchor", "ci"))), digits = 3L), " SD/yr")
    ),
    `Registered alternative` = c(
      paste0(fmt_est_ci(t1_val("T1-03", "meta_belong", "alternative", "estimate"), t1_val("T1-03", "meta_belong", "alternative", "unfloored_ci")), " SD (above margin)"),
      paste0(fmt_est_ci(t1_val("T1-03", "meta_bias", "alternative", "estimate"), t1_val("T1-03", "meta_bias", "alternative", "unfloored_ci")), " SD (above zero)"),
      fmt_bf01(t1_val("T1-02", "meta_threat", "alternative", "bf10")),
      fmt_bf01(t1_val("T1-02", "s4_threat", "alternative", "bf10")),
      paste0(fmt_est_ci(t1_rep("T1-09", "s4_identity_concerns", "study_margin", "estimate"), t1_rep("T1-09", "s4_identity_concerns", "study_margin", "unfloored_ci")), " SD, ", fmt_bf01(t1_val("T1-09", "s4_identity_concerns", "alternative", "bf10"))),
      fmt_bf01(t1_val("T1-04", "mod_pol", "alternative", "bf10")),
      paste0(fmt_est_ci(t1_val("T1-01", "meta_gdval", "alternative", "estimate"), t1_val("T1-01", "meta_gdval", "alternative", "ci")), " SD"),
      paste0(fmt_est_ci(t1_val("T1-05", "meta_mval_rs", "alternative", "estimate"), t1_val("T1-05", "meta_mval_rs", "alternative", "ci")), " SD (REML)"),
      paste0(fmt_bf10(t1_val("T1-07", "s6_mcemc_documented", "alternative", "bf10")), " (n = ", t1_rep("T1-07", "pair_counts", "study6_emc", "observed", "documented"), ")"),
      paste0(fmt_est_ci(t1_val("T1-06", "support_linear", "alternative", "estimate"), t1_val("T1-06", "support_linear", "alternative", "ci"), digits = 3L), " SD/yr"),
      paste0(fmt_est_ci(-t1_val("T1-06", "harm_linear", "alternative", "estimate"), sort(-unlist(t1_val("T1-06", "harm_linear", "alternative", "ci"))), digits = 3L), " SD/yr")
    ),
    check.names = FALSE
  )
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
