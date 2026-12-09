# Study-specific read-only result accessors, tables, and figure builders for bianchi-2023-ej.
# Reads exclusively from the bundle already loaded by setup.R and saved JSON files.

t1_rep <- function(check, ...) .dig(.b()$tier1, check, "reported", ..., what = "Tier 1 reported value")
t1_fit <- function(check, ...) .dig(.b()$tier1, check, "fits", ..., what = "Tier 1 fit metadata")
t1_est <- function(check, cell, side = "alternative") t1_val(check, cell, side, "estimate")
t1_ci <- function(check, cell, side = "alternative") t1_val(check, cell, side, "ci")
t1_lvl <- function(check, cell, side = "alternative") t1_val(check, cell, side, "ci_level")
t1_est_ci <- function(check, cell, side = "alternative", digits = 2L) {
  fmt_est_ci(t1_est(check, cell, side), t1_ci(check, cell, side), digits = digits, level = t1_lvl(check, cell, side))
}
t1_est_ci_short <- function(check, cell, side = "alternative", digits = 2L) {
  paste0(fmt_num(t1_est(check, cell, side), digits), " ", fmt_ci(t1_ci(check, cell, side), digits))
}
t1_ci_width <- function(check, cell, side = "alternative") {
  ci <- t1_ci(check, cell, side)
  as.numeric(ci[[2L]]) - as.numeric(ci[[1L]])
}
t1_ci_lo <- function(check, cell, side = "alternative") as.numeric(t1_ci(check, cell, side)[[1L]])
t1_ci_hi <- function(check, cell, side = "alternative") as.numeric(t1_ci(check, cell, side)[[2L]])
t2_res <- function(ticket, ...) .dig(.b()$tier2, ticket, "results", ..., what = "Tier 2 result")

# Format an identifier integer without thousands separators (e.g., municipality code 61077).
fmt_id <- function(value) formatC(round(.repro_number(value)), format = "d", big.mark = "")

# Flip a per-additional-term slope to per-fewer-term orientation (positive = higher political competition).
fmt_flipped_est_ci <- function(node, digits = 2L, level = 95) {
  est <- -as.numeric(node$estimate)
  ci <- c(-as.numeric(node$ci[[2L]]), -as.numeric(node$ci[[1L]]))
  fmt_est_ci(est, ci, digits = digits, level = level)
}

count_cause <- function(code, pair = "paper_vs_anchor") {
  sum(vapply(.b()$concordance$values, function(x) identical(x[[pair]]$cause_code, code), logical(1)))
}

t1_imp_sum <- function(cell, field) {
  rows <- t1_rep("T1-02", cell, "impossible")
  sum(vapply(rows, function(r) as.integer(r[[field]]), integer(1)))
}

t1_merge_loss_range <- function() {
  cells <- c("has_nursery", "nursery_spend", "public_nursery")
  vals <- vapply(cells, function(c) as.numeric(t1_val("T1-02", c, "gate", "merge_loss_share")), numeric(1))
  list(min = min(vals), max = max(vals))
}

t1_nursery_rows <- function(have_val, pos_val) {
  rows <- t1_rep("T1-02", "nursery_agreement")
  sum(vapply(rows, function(r) {
    ok_h <- if (is.null(have_val)) is.null(r$have_asilo) else identical(as.integer(r$have_asilo), as.integer(have_val))
    ok_p <- if (is.null(pos_val)) is.null(r$positive_count) else identical(as.integer(r$positive_count), as.integer(pos_val))
    if (ok_h && ok_p) as.integer(r$rows) else 0L
  }, integer(1)))
}

t1_nursery_total_rows <- function() {
  rows <- t1_rep("T1-02", "nursery_agreement")
  sum(vapply(rows, function(r) as.integer(r$rows), integer(1)))
}

t1_nursery_known_presence_rows <- function() {
  t1_nursery_rows(0L, 0L) + t1_nursery_rows(0L, 1L) + t1_nursery_rows(0L, NULL) +
    t1_nursery_rows(1L, 0L) + t1_nursery_rows(1L, 1L) + t1_nursery_rows(1L, NULL)
}

t1_nursery_missing_count_total <- function() {
  t1_nursery_rows(0L, NULL) + t1_nursery_rows(1L, NULL) + t1_nursery_rows(NULL, NULL)
}

t1_nursery_discordant_share <- function() {
  num <- t1_nursery_rows(1L, 0L)
  den <- t1_nursery_rows(1L, 0L) + t1_nursery_rows(1L, 1L)
  num / den
}

t1_support_counts <- function() {
  rows <- t1_rep("T1-09", "lf_support")
  tot <- sum(vapply(rows, function(r) as.integer(r$municipalities), integer(1)))
  ge2_ctrl <- sum(vapply(rows, function(r) if (r$sample_arm == "control" && r$mean_term >= 2) as.integer(r$municipalities) else 0L, integer(1)))
  ge2_trt <- sum(vapply(rows, function(r) if (r$sample_arm == "treated" && r$mean_term >= 2) as.integer(r$municipalities) else 0L, integer(1)))
  list(total = tot, ge2_total = ge2_ctrl + ge2_trt, ge2_control = ge2_ctrl, ge2_treated = ge2_trt)
}

seed_stats <- function(series = "pupils") {
  s <- t1_rep("T1-01", series, "seed")
  sd_list <- s$size_distribution
  fit_meta <- t1_fit("T1-01", paste0(series, "/anchor"))
  munis <- as.integer(fit_meta$clusters)
  rows <- as.integer(fit_meta$n)
  max_rows <- max(vapply(sd_list, function(r) as.integer(r$size), integer(1)))
  mean_m <- munis / s$groups
  out <- list(
    groups = as.integer(s$groups),
    municipalities = munis,
    rows = rows,
    mean_munis = mean_m,
    max_rows = max_rows
  )
  if (identical(series, "pupils")) {
    sing <- sum(vapply(sd_list, function(r) if (as.integer(r$size) == 3L) as.integer(r$groups) else 0L, integer(1)))
    out$singletons <- sing
    out$singleton_share <- sing / s$groups
    out$max_munis <- max_rows / 3
  }
  out
}

t1_emp_diff <- function(yr) {
  rows <- t1_rep("T1-07", "employment")
  hit <- Filter(function(r) identical(as.integer(r$year), as.integer(yr)), rows)[[1]]
  hit$effects$difference
}

t1_yp_seed_diff <- function(yr) {
  rows <- t1_rep("T1-01", "young_parents")
  hit <- Filter(function(r) identical(as.integer(r$year), as.integer(yr)), rows)[[1]]
  hit$seed$difference
}

t1_width_ratio <- function(check, cell) {
  a <- t1_ci(check, cell, "anchor")
  b <- t1_ci(check, cell, "alternative")
  (b[[2]] - b[[1]]) / (a[[2]] - a[[1]])
}

t1_pre_mean <- function(which = c("pooled", "top")) {
  which <- match.arg(which)
  t1_rep("T1-07", "pre_means")[[1]][[which]]
}

t1_prop_ci <- function(idx) {
  t1_rep("T1-06", "pupils", "proportional", "ci")[[idx]]
}

t1_repaired_muni <- function() {
  t1_rep("T1-02", "nursery_spend", "repaired", "affected")[[1]]$pro_com
}

t1_missing_yp_total <- function() {
  sum(vapply(t1_rep("T1-07", "missing_municipalities"), function(r) as.integer(r$municipalities), integer(1)))
}

t1_min_slope_p <- function() {
  min(t1_rep("T1-08", "lf", "slope", "p"),
      t1_rep("T1-08", "emp", "slope", "p"),
      t1_rep("T1-08", "gap_emp", "slope", "p"))
}

t1_removed_sum <- function(field) {
  rows <- t1_rep("T1-06", field)
  sum(vapply(rows, function(r) as.integer(r$rows), integer(1)))
}

t1_removed_arm <- function(field, arm) {
  rows <- t1_rep("T1-06", field)
  hit <- Filter(function(r) identical(r$sample_arm, arm), rows)
  if (!length(hit)) 0L else as.integer(hit[[1L]]$rows)
}

rev_counts <- function() {
  rev_json <- jsonlite::read_json("../provenance/reviscope.json", simplifyVector = FALSE)
  f <- rev_json$audit$findings
  cls <- vapply(f, function(x) x$classification, character(1))
  list(
    tool_calls = as.integer(rev_json$audit$tool_calls),
    eligible = length(f),
    outcome_blind = sum(cls == "outcome_blind"),
    prior_informed = sum(cls == "prior_informed"),
    data_aware = sum(cls == "data_aware"),
    ambiguous = sum(cls == "ambiguous"),
    x_pre = length(rev_json$candidates),
    px_post = length(rev_json$postlock_candidates),
    attempts = as.integer(rev_json$attempts),
    status = rev_json$status,
    engine = rev_json$engine,
    verdict = rev_json$audit$verdict
  )
}

n_labelled_cells <- function() {
  sum(vapply(.b()$verdicts$checks, function(x) length(x$cells), integer(1)))
}

# ---- Main-text tables ----

tbl_registered_checks_main <- function() {
  data.frame(
    `Check` = c(
      "Assignment-group clustering",
      "1991 census size controls",
      "Province-by-year fixed effects",
      "Matched-pair-by-year fixed effects",
      "Baseline-by-year enrolment trends",
      "Poisson count model",
      "Direct young-parent interaction",
      "Linear pre-trend continuation",
      "In-support political-competition slope"
    ),
    `Claims` = c(
      "Nursery; Labour",
      "Nursery (1998–2010)",
      "Nursery; Labour",
      "Nursery; Labour",
      "Nursery (1991–2011)",
      "Nursery; Labour",
      "Young-parent subgroup",
      "Labour",
      "Political competition"
    ),
    `Threat tested` = c(
      "Dependence among neighbours sharing a target or matched town",
      "Post-reform administrative size controls with impossible values",
      "Province-level shocks correlated with target adjacency",
      "Comparing trends across rather than within matched pairs",
      "Omitted 1991 population, altitude, and rural trends",
      "Additive linear parallel trends for skewed count outcomes",
      "Inferring subgroup differences from separate significance",
      "Assuming an exact zero differential trend after 1991",
      "Out-of-range conditional plots (0 vs 3 mayoral terms)"
    ),
    `Role` = c(
      "Main correction (Chavez, 2026)",
      "Main correction",
      "Main alternative",
      "Main alternative",
      "Separate sensitivity (Chavez, 2026)",
      "Main alternative",
      "Main correction",
      "Main alternative",
      "Main alternative"
    ),
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
}

# Transparent overview across all 11 multi-check focal outcomes (5 aggregate labour + 6 nursery).
# Every row follows one uniform rule: full-sample original rerun, count of main checks whose
# interval excludes zero, and full point-estimate range across all main checks applied to it.
tbl_headline_summary <- function() {
  specs <- list(
    list(claim = "C2-A", cell = "lf_2001",        label = "Female labour force, 2001 (women)",           d = 2L),
    list(claim = "C2-A", cell = "lf_2011",        label = "Female labour force, 2011 (women)",           d = 2L),
    list(claim = "C2-A", cell = "emp_2001",       label = "Employed women, 2001 (women)",                d = 2L),
    list(claim = "C2-A", cell = "emp_2011",       label = "Employed women, 2011 (women)",                d = 2L),
    list(claim = "C2-A", cell = "gap_emp_post",   label = "Employment gap narrowing (women)",            d = 2L),
    list(claim = "C1",   cell = "pupils",         label = "Nursery pupils (children)",                   d = 2L),
    list(claim = "C1",   cell = "share_below3",   label = "Under-three nursery share (pp)",              d = 2L),
    list(claim = "C1",   cell = "share_pop",      label = "Population nursery share (pp)",               d = 3L),
    list(claim = "C1",   cell = "has_nursery",    label = "Has nursery school (0–1 indicator)",          d = 3L),
    list(claim = "C1",   cell = "nursery_spend",  label = "Nursery spending share (pp)",                 d = 3L),
    list(claim = "C1",   cell = "public_nursery", label = "Public nursery schools (count)",              d = 3L)
  )
  ver <- .b()$verdicts
  rows <- lapply(specs, function(sp) {
    core_legs <- unlist(ver$claims[[sp$claim]]$core_checks)
    ests <- numeric(0)
    n_pos <- 0L
    n_tot <- 0L
    for (leg_id in core_legs) {
      leg <- ver$checks[[leg_id]]
      if (sp$cell %in% names(leg$cells)) {
        n_tot <- n_tot + 1L
        alt <- t1_val(leg$check, sp$cell, "alternative")
        ests <- c(ests, as.numeric(alt$estimate))
        if (as.numeric(alt$ci[[1L]]) > 0) n_pos <- n_pos + 1L
      }
    }
    rng_str <- paste0(fmt_num(min(ests), sp$d), " to ", fmt_num(max(ests), sp$d))
    data.frame(
      `Outcome (unit)` = sp$label,
      `Original rerun (CI)` = t1_est_ci_short("T1-01", sp$cell, "anchor", sp$d),
      `Main checks with CI > 0` = paste0(n_pos, " of ", n_tot),
      `Range across main checks` = rng_str,
      check.names = FALSE,
      stringsAsFactors = FALSE
    )
  })
  do.call(rbind, rows)
}

# ---- Supplement tables ----

tbl_claims_ledger <- function() {
  data.frame(
    `Claim` = c("C1", "C2-A", "C2-B", "C3", "C4"),
    `Verbatim source passages (journal pages)` = c(
      "Abstract (p. 1738): \"Decentralisation expanded municipal services, such as nursery schools, especially in areas with greater political competition.\" Results §3.1 (p. 1760): \"We now show that target-adjacent municipalities disproportionately expanded their provision of public nursery schools after the LPT. ... In target-adjacent municipalities, enrolment in nursery schools increased by 2.5 children or 24% from the pre-LPT mean (Table 5, panel B).\" Conclusions (p. 1770): \"subsidised nursery schools ... experienced a 24% enrolment increase.\"",
      "Abstract (p. 1738): \"Decentralisation increased female labour supply—probably through expanded availability of nursery schools—thereby reducing the gender gap in employment.\" Results §3.2 (p. 1761): \"female labour-force participation increased by 15 individuals (3.4%) in 2001 and by 23 individuals (5.1%) in 2011. ... We find the same results if we measure only women's employment ... The main consequence was a reduction in the pre-existing gender gap in labour-force participation (Figure 3(e)) and employment (Figure 3(f)).\" (Nursery mechanism offered as probable inference.)",
      "Introduction (p. 1740): \"In these locations, women's labour-force participation increased by up to 20%.\" Results §3.2 (p. 1761): top-quartile young-parent municipalities gained 58 women (12.9%) in 2001 and 88 (19.6%) in 2011, while participation \"did not significantly increase\" elsewhere (Online Appendix Figure A4). Conclusions (p. 1770): \"female employment increased by up to 20%.\"",
      "Introduction (p. 1740): \"labour supply increased the most among women under 35. Second, the data suggest that fiscal decentralisation lowered the reservation wage of younger women.\" Results §3.6 (pp. 1766, 1768): observed new entry peaked at ages 25–28 (+13%) and median wages fell by €315–€648 (−2.2% to −4.6%) under age 35 (Figure 5); \"Overall, these results suggest that fiscal decentralisation decreased the reservation wage of younger women\" (inferred from realised entry and wages). Conclusions (p. 1770): repeats 25–35 entry and lower reservation wage.",
      "Abstract (p. 1738): \"especially in areas with greater political competition.\" Results §3.5 (p. 1765): \"target-adjacent locations with closer political races show a lower probability of fiscal infractions, a larger share of spending on welfare programs and more pupils attending nursery schools (Online Appendix Table A10). These differences ... translated into a larger effect on women's labour-force participation and employment (Online Appendix Figure A9).\" Qualified as \"only suggestive\" (p. 1765, fn. 42; p. 1770)."
    ),
    `Availability & combination logic` = c(
      "Open. All six nursery outcomes positive: pupils, under-3 share, population share (original Table 5 panel B); has nursery, spending share, public schools (panel C).",
      "Open. Female labour force and employment positive in 2001 and 2011, and average post-reform male-minus-female employment gap negative (multiplied by −1).",
      "Open. Top-quartile minus non-top-quartile interaction positive in 2001 and 2011 and at least half the top-quartile effect.",
      "Restricted (INPS social_security.dta exempted; p. 1738). Pattern of age-specific entry, re-entry, and wage triple interactions (Untested).",
      "Open (labour component in original Online Appendix Figure A9; service component in unavailable Table A10 reported without label). Labour interaction positive per fewer mayoral term in 2001 and 2011."
    ),
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
}

tbl_choices_complete <- function() {
  df <- tbl_choices()
  idx <- which(df$Choice == "B7")
  if (length(idx) == 1L) {
    df$Alternative[idx] <- "Poisson PML log coefficient (shared count fit with B6, addressing proportional scaling rather than level equivalence)"
  }
  df$Alternative <- .wrap_id(df$Alternative)
  df
}

tbl_checks_wrapped <- function() {
  df <- tbl_checks()
  df$Change <- .wrap_id(df$Change)
  df
}

# British-spelling normalisation for author-written concordance descriptions and cause texts (S16).
.to_uk <- function(x) {
  x <- gsub("\\blocal-development-program\\b", "local-development-programme", x, perl = TRUE)
  x <- gsub("\\bprogram\\b", "programme", x, perl = TRUE)
  x <- gsub("\\bprograms\\b", "programmes", x, perl = TRUE)
  x <- gsub("\\bstandardized\\b", "standardised", x, perl = TRUE)
  x <- gsub("\\bin percent\\b", "in per cent", x, perl = TRUE)
  x
}

# Insert zero-width spaces after underscores in display identifiers so Typst wraps cleanly without overflow (S15).
.wrap_id <- function(id) gsub("_", "_\u200B", id, fixed = TRUE)

.cause_catalog <- function() {
  data.frame(
    Key = paste0("K", 1:15),
    `Attributed cause` = c(
      "Restricted INPS social-security records exempted from public deposit.",
      "Clean-room recode replaces original Table 5 panel C linear administrative and geographic controls with absorbed baseline-by-year trends, changing coefficients, fitted samples, and sample means.",
      "Clean-room recode adds altitude, rural, and population-by-year trends to original Table 5 panel B census models, changing coefficients, fitted samples, and sample means.",
      "Finite-sample degrees-of-freedom convention differs between period Stata reghdfe nested adjustment (translated code) and default fixest non-nested adjustment (recode).",
      "Joint-test finite-sample covariance scaling varies with absorbed-degree convention and equivalent fixed-effect specification supplied to fixest.",
      "Reference-mean sample differs between translated code (pre-only linear-model or full-sample mean) and recode (pre-reform observations of the full event-study sample).",
      "Young-parent quartile coding differs between author code and recode (reference population, quantile tie rule, missing-value coding, and reference mean).",
      "Unresolved published standard error: the authors' deposited Stata workbook agrees with the translated regression at workbook precision.",
      "Unresolved extra distant control municipality in print: both released map and census files contain 1,057 distant municipalities.",
      "Unresolved prose employment-rate summary: both implementations recover the same event coefficient, but neither tested reference mean reproduces the printed percentage-point change.",
      "Unresolved prose fiscal average: the pooled post-reform coefficient rounds to the printed value, whereas the equal-year average of event coefficients differs.",
      "Unresolved prose spending range: neither specification reproduces the printed standardised-coefficient endpoint (switching controls reproduces the translation-vs-recode gap).",
      "Unresolved prose pre-reform maximum: restricting the fit to pre-reform years recovers the printed percentage, whereas the full-period event series differs.",
      "Rounding the subgroup headcount before dividing by the pooled pre-reform mean recovers the printed percentage (undocumented rounding order).",
      "Conclusion reports female employment ('up to 20%') whereas the deposited subgroup script models labour-force participation; the recode fits an employment model literally."
    ),
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
}

.map_causes_to_keys <- function(cause_vec) {
  if (!length(cause_vec)) return("—")
  txt <- paste(cause_vec, collapse = " || ")
  keys <- character(0)
  if (grepl("restricted INPS", txt, ignore.case = TRUE)) keys <- c(keys, "K1")
  if (grepl("replaces the linear administrative and geographic controls", txt, fixed = TRUE)) keys <- c(keys, "K2")
  if (grepl("adds altitude, rural status and population bin by year|adds baseline characteristics interacted with year", txt)) keys <- c(keys, "K3")
  if (grepl("fixed-effect degree count|period reghdfe absorbed-degree count|different finite-sample adjustment", txt)) keys <- c(keys, "K4")
  if (grepl("same cluster denominator degrees of freedom", txt, fixed = TRUE)) keys <- c(keys, "K5")
  if (grepl("pre-only table estimation sample|pre-only linear-model sample mean|full-sample mean or by the pre-period mean", txt)) keys <- c(keys, "K6")
  if (grepl("quartile reference population", txt, fixed = TRUE)) keys <- c(keys, "K7")
  if (grepl("Unresolved journal standard error", txt, fixed = TRUE)) keys <- c(keys, "K8")
  if (grepl("extra municipality in the article", txt, fixed = TRUE)) keys <- c(keys, "K9")
  if (grepl("Unresolved printed employment-rate summary", txt, fixed = TRUE)) keys <- c(keys, "K10")
  if (grepl("equal-year average of post-reform event coefficients", txt, fixed = TRUE)) keys <- c(keys, "K11")
  if (grepl("three spending coefficients are divided by the respective fitted outcome standard deviations|standardized by the fitted outcome standard deviations", txt)) keys <- c(keys, "K12")
  if (grepl("pre-reform maximum", txt, fixed = TRUE)) keys <- c(keys, "K13")
  if (grepl("Rounding the subgroup headcount|original rounded subgroup counts", txt)) keys <- c(keys, "K14")
  if (grepl("conclusion names employment|Unresolved printed employment percentage", txt)) keys <- c(keys, "K15")
  if (!length(keys)) stop("Unmapped concordance cause: ", txt, call. = FALSE)
  paste(unique(keys), collapse = ", ")
}

tbl_concordance_causes <- function() .cause_catalog()

.short_status <- function(row) {
  if (isTRUE(row$unavailable)) {
    if (identical(row$cause_code, "restricted_data")) return("Restricted")
    return("No script")
  }
  lab <- row$label
  if (identical(lab, "Minor deviation")) return("Minor dev.")
  if (identical(lab, "Material discrepancy")) return("Material")
  lab
}

tbl_concordance_compact <- function() {
  values <- .b()$concordance$values
  .rows(values, function(x, n) {
    desc <- if (!is.null(x$original$describes)) .to_uk(x$original$describes) else n
    desc <- sub("^text:\\s*", "Text: ", desc)
    cause <- unique(unlist(lapply(c("paper_vs_anchor", "paper_vs_recode", "anchor_vs_recode"), function(p) x[[p]]$attribution$cause)))
    list(
      `Target description (ID)` = paste0(desc, " (", .wrap_id(n), ")"),
      `Paper` = orig_val(n),
      `Trans.` = .cell_value(x$reproduced$value),
      `Recode` = .cell_value(x$recode$value),
      `vs Trans.` = .short_status(x$paper_vs_anchor),
      `vs Recode` = .short_status(x$paper_vs_recode),
      `Cause` = .map_causes_to_keys(cause)
    )
  }, "No values")
}

.cell_digits <- function(cell) {
  if (cell %in% c("share_pop", "has_nursery", "nursery_spend", "public_nursery")) 4L else 2L
}

tbl_tier1_detailed <- function() {
  legs <- .b()$verdicts$checks
  do.call(rbind, lapply(names(legs), function(k) {
    leg <- legs[[k]]
    run <- .b()$tier1[[leg$check]]
    oil <- run$reported$other_interval_levels
    leg_tag <- if (identical(leg$role, "separate")) paste0(leg$label, " (sep.)") else leg$label
    do.call(rbind, lapply(names(leg$cells), function(cell) {
      d <- .cell_digits(cell)
      c_run <- run$cells[[cell]]
      c_ver <- leg$cells[[cell]]
      anc <- c_run$anchor
      alt <- c_run$alternative
      lvl <- as.integer(alt$ci_level)
      comp_lvl <- as.integer(oil[[cell]]$alternative$ci_level)
      comp_str <- paste0(
        comp_lvl, "%: ",
        fmt_ci(oil[[cell]]$anchor$ci, d), "; ",
        fmt_ci(oil[[cell]]$alternative$ci, d)
      )
      w0 <- as.numeric(anc$ci[[2L]]) - as.numeric(anc$ci[[1L]])
      w1 <- as.numeric(alt$ci[[2L]]) - as.numeric(alt$ci[[1L]])
      w_ratio <- if (is.finite(w0) && w0 > 0) fmt_num(w1 / w0, 2L) else "—"
      data.frame(
        `Leg` = k,
        `Cell` = .words(cell),
        `Lvl` = paste0(lvl, "%"),
        `Original rerun` = paste(fmt_num(anc$estimate, d), fmt_ci(anc$ci, d)),
        `Alternative` = paste(fmt_num(alt$estimate, d), fmt_ci(alt$ci, d)),
        `Companion CI` = comp_str,
        `δ` = fmt_num(c_ver$margin, d),
        `w₁/w₀` = w_ratio,
        `Cell label` = c_ver$label,
        `Leg label` = leg_tag,
        check.names = FALSE,
        stringsAsFactors = FALSE
      )
    }))
  }))
}

tbl_tier1_secondary <- function() {
  fmt_pair <- function(obj, d = 2L) {
    paste0(
      fmt_num(obj$estimate, d), " (", obj$ci_level, "% ", fmt_ci(obj$ci, d),
      "; ", obj$other_ci_level, "% ", fmt_ci(obj$other_ci, d), ")"
    )
  }
  rows <- list()
  add_row <- function(check, panel, outcome, val, note) {
    rows[[length(rows) + 1L]] <<- data.frame(
      Check = check, Group = panel, Quantity = outcome,
      `Estimate (primary CI; companion CI)` = val, Notes = note,
      check.names = FALSE, stringsAsFactors = FALSE
    )
  }

  # T1-01 alternative variance estimators (LF 2001 & 2011)
  t01_lf <- t1_rep("T1-01", "lf")
  var_specs <- list(
    list(k = "pro_com_bombed_layer_match", lab = "Matched-pair cluster (314 pairs)"),
    list(k = "cod_pro", lab = "Province cluster"),
    list(k = "cod_pro_and_pro_com_bombed_layer_match", lab = "Two-way province x pair"),
    list(k = "conley_50", lab = "Conley 50 km (region-year fit)"),
    list(k = "conley_100", lab = "Conley 100 km (region-year fit)"),
    list(k = "conley_250", lab = "Conley 250 km (region-year fit)"),
    list(k = "conley_1000", lab = "Conley 1,000 km (region-year fit)")
  )
  for (vs in var_specs) {
    node <- t01_lf[[vs$k]]
    if (!is.null(node$contrasts)) node <- node$contrasts
    add_row("T1-01", "Alt. inference (LF 2001)", vs$lab, fmt_pair(node$lf_2001), "Original region-year fit")
    add_row("T1-01", "Alt. inference (LF 2011)", vs$lab, fmt_pair(node$lf_2011), "Original region-year fit")
  }
  add_row("T1-01", "First stage (assignment group)", "Local tax rev. per capita (€)", fmt_pair(t1_rep("T1-01", "tax", "alternative", "tax")), paste0(fmt_int(t1_rep("T1-01", "tax", "seed", "groups")), " assignment groups"))
  add_row("T1-01", "First stage (assignment group)", "Central transfers per capita (€)", fmt_pair(t1_rep("T1-01", "transfers", "alternative", "transfers")), paste0(fmt_int(t1_rep("T1-01", "transfers", "seed", "groups")), " assignment groups"))
  add_row("T1-01", "Rate outcome (orig. Fig. A6)", "Employed women share, 2001 (pp)", fmt_pair(t1_rep("T1-01", "cap_occupati_f", "seed", "cap_occupati_f_2001")), "Assignment-group clustered (593 groups)")
  add_row("T1-01", "Rate outcome (orig. Fig. A6)", "Employed women share, 2011 (pp)", fmt_pair(t1_rep("T1-01", "cap_occupati_f", "seed", "cap_occupati_f_2011")), "Assignment-group clustered (593 groups)")

  # Separate gap years (natural male-minus-female sign, so negative = narrower gap)
  add_row("Original", "Separate gap years", "Male minus female emp., 2001", fmt_pair(t1_rep("T1-01", "gap_emp", "anchor", "gap_emp_2001")), "Natural sign (negative = narrower)")
  add_row("Original", "Separate gap years", "Male minus female emp., 2011", fmt_pair(t1_rep("T1-01", "gap_emp", "anchor", "gap_emp_2011")), "Natural sign (negative = narrower)")
  add_row("T1-01", "Separate gap years", "Assignment-group gap, 2001", fmt_pair(t1_rep("T1-01", "gap_emp", "alternative", "gap_emp_2001")), "Natural sign")
  add_row("T1-01", "Separate gap years", "Assignment-group gap, 2011", fmt_pair(t1_rep("T1-01", "gap_emp", "alternative", "gap_emp_2011")), "Natural sign")
  add_row("T1-03", "Separate gap years", "Province-year gap, 2001", fmt_pair(t1_rep("T1-03", "gap_emp", "alternative", "gap_emp_2001")), "Natural sign")
  add_row("T1-03", "Separate gap years", "Province-year gap, 2011", fmt_pair(t1_rep("T1-03", "gap_emp", "alternative", "gap_emp_2011")), "Natural sign")
  add_row("T1-04", "Separate gap years", "Pair-year gap, 2001", fmt_pair(t1_rep("T1-04", "gap_emp", "alternative", "gap_emp_2001")), "Natural sign")
  add_row("T1-04", "Separate gap years", "Pair-year gap, 2011", fmt_pair(t1_rep("T1-04", "gap_emp", "alternative", "gap_emp_2011")), "Natural sign")
  add_row("T1-08", "Separate gap years", "Trend-continued gap, 2001", fmt_pair(t1_rep("T1-08", "gap_emp", "gap_emp_2001")), "Natural sign")
  add_row("T1-08", "Separate gap years", "Trend-continued gap, 2011", fmt_pair(t1_rep("T1-08", "gap_emp", "gap_emp_2011")), "Natural sign")

  # T1-06 Poisson scaling inputs and linear top-1% trimming
  for (pcell in c("pupils", "public_nursery", "lf_2001", "lf_2011", "emp_2001", "emp_2011")) {
    node <- t1_rep("T1-06", pcell)
    d_m <- if (pcell == "public_nursery") 4L else 2L
    prop_pct <- paste0(fmt_pct(node$proportional$estimate, 1L), " [", fmt_pct(node$proportional$ci[[1L]], 1L), ", ", fmt_pct(node$proportional$ci[[2L]], 1L), "]")
    add_row(
      "T1-06", "Poisson scaling",
      paste0(.words(pcell), " (log b; 100[e^b−1])"),
      paste0(fmt_num(node$log_effect$estimate, 3L), " ", fmt_ci(node$log_effect$ci, 3L), "; ", prop_pct),
      paste0("Treated anchor mean = ", fmt_num(node$treated_anchor_mean, d_m))
    )
  }
  add_row("T1-06", "Top-1% linear trim", "Female labour force, 2001 / 2011", paste0(fmt_num(t1_rep("T1-06", "lf_leverage", "alternative", "lf_2001", "estimate")), " ", fmt_ci(t1_rep("T1-06", "lf_leverage", "alternative", "lf_2001", "ci")), "; ", fmt_num(t1_rep("T1-06", "lf_leverage", "alternative", "lf_2011", "estimate")), " ", fmt_ci(t1_rep("T1-06", "lf_leverage", "alternative", "lf_2011", "ci"))), "Linear levels only (90% CI)")
  add_row("T1-06", "Top-1% linear trim", "Employed women, 2001 / 2011", paste0(fmt_num(t1_rep("T1-06", "emp_leverage", "alternative", "emp_2001", "estimate")), " ", fmt_ci(t1_rep("T1-06", "emp_leverage", "alternative", "emp_2001", "ci")), "; ", fmt_num(t1_rep("T1-06", "emp_leverage", "alternative", "emp_2011", "estimate")), " ", fmt_ci(t1_rep("T1-06", "emp_leverage", "alternative", "emp_2011", "ci"))), "Linear levels only (90% CI)")
  add_row("T1-06", "Top-1% linear trim", "Employment gap narrowing", fmt_pair(t1_rep("T1-06", "gap_emp_leverage", "alternative", "gap_emp_post")), "Linear levels only")

  # T1-09 original 0/3-term and in-support 1/2-term conditional effects
  for (mcell in c("lf_2001", "lf_2011", "emp_2001", "emp_2011")) {
    m <- t1_rep("T1-09", mcell, "municipality")
    add_row("T1-09", "Conditional effects", paste0(.words(mcell), ": 0 vs 3 terms (orig.)"),
            paste0("0 terms: ", fmt_num(m$at_zero$estimate), " ", fmt_ci(m$at_zero$ci), "; 3 terms: ", fmt_num(m$at_three$estimate), " ", fmt_ci(m$at_three$ci)),
            "Out of support (90% CI)")
    add_row("T1-09", "Conditional effects", paste0(.words(mcell), ": 1 vs 2 terms (in-support)"),
            paste0("1 term: ", fmt_num(m$at_one$estimate), " ", fmt_ci(m$at_one$ci), "; 2 terms: ", fmt_num(m$at_two$estimate), " ", fmt_ci(m$at_two$ci)),
            "In support (90% CI)")
  }
  do.call(rbind, rows)
}

tbl_models_status <- function() {
  df <- tbl_models()
  stages <- .b()$state$stages
  role_status <- function(r) {
    if (r %in% c("1A", "1B")) return(if (identical(stages$S1$status, "completed")) "Completed" else stages$S1$status)
    if (r %in% c("2A-design", "2A-data", "2A-inference", "2B", "2C", "reviscope-reviewer", "reviscope-verifier")) {
      return(if (identical(stages$S2$status, "completed")) "Completed" else stages$S2$status)
    }
    if (r %in% c("3A", "3B")) return(if (identical(stages$S3$status, "completed")) "Completed" else stages$S3$status)
    if (r %in% c("4A", "4B")) return(if (identical(stages$S4$status, "completed")) "Completed" else stages$S4$status)
    if (r == "5") return(if (identical(stages$S5$status, "completed")) "Completed" else stages$S5$status)
    if (r %in% c("6A", "6B", "6C")) return("Completed")
    if (r == "6D") return("Completed (current revision)")
    if (r %in% c("6E", "7")) return("Scheduled pre-release check")
    if (r == "coordinator") return("Active across stages")
    "Configured"
  }
  df$`Stage status` <- vapply(df$Role, role_status, character(1))
  df
}

# ---- Figures ----

.draw_boxed_label <- function(x, y, label, cex = 0.72, col = "grey45") {
  w <- strwidth(label, cex = cex, font = 3)
  h <- strheight(label, cex = cex, font = 3)
  pad_x <- 0.14 * w
  pad_y <- 0.55 * h
  rect(x - 0.5 * w - pad_x, y - 0.5 * h - pad_y,
       x + 0.5 * w + pad_x, y + 0.5 * h + pad_y,
       col = "white", border = NA)
  text(x, y, label, cex = cex, col = col, font = 3)
}

draw_fig_labour <- function() {
  specs <- list(
    list(label = "Original specification",              check = "T1-01", side = "anchor",      is_orig = TRUE),
    list(label = "Assignment-group clustering",         check = "T1-01", side = "alternative", is_orig = FALSE),
    list(label = "Province-by-year fixed effects",      check = "T1-03", side = "alternative", is_orig = FALSE),
    list(label = "Matched-pair-by-year fixed effects",  check = "T1-04", side = "alternative", is_orig = FALSE),
    list(label = "Poisson count model",                 check = "T1-06", side = "alternative", is_orig = FALSE),
    list(label = "Linear pre-trend continuation",       check = "T1-08", side = "alternative", is_orig = FALSE)
  )
  panel_defs <- list(
    list(title = "Labour force (2001)",    cell = "lf_2001"),
    list(title = "Labour force (2011)",    cell = "lf_2011"),
    list(title = "Employed women (2001)",  cell = "emp_2001"),
    list(title = "Employed women (2011)",  cell = "emp_2011"),
    list(title = "Employment gap",         cell = "gap_emp_post")
  )
  get_row <- function(sp, cell) {
    if (sp$check == "T1-06" && cell == "gap_emp_post") return(c(est = NA_real_, lo = NA_real_, hi = NA_real_))
    c(est = t1_est(sp$check, cell, sp$side),
      lo  = t1_ci(sp$check, cell, sp$side)[[1]],
      hi  = t1_ci(sp$check, cell, sp$side)[[2]])
  }
  col_orig  <- "#1B4F72"
  col_hold  <- "#1F618D"
  col_cross <- "#B03A2E"
  y_pos <- rev(seq_along(specs))
  labels <- vapply(specs, `[[`, "", "label")

  par(oma = c(2.4, 0.2, 0.3, 0.4), family = "sans")
  layout(matrix(c(1, 2, 3, 4, 5, 6, 7, 8), nrow = 2, byrow = TRUE), widths = c(1.48, 1, 1, 1))

  draw_labels <- function() {
    par(mar = c(2.3, 0.1, 1.9, 0.25))
    plot.new()
    plot.window(xlim = c(0, 1), ylim = c(0.45, length(specs) + 0.55))
    text(0.98, y_pos, labels, adj = 1, cex = 0.76)
  }

  draw_panel <- function(pdef) {
    mat <- t(vapply(specs, get_row, numeric(3), cell = pdef$cell))
    half_orig <- 0.5 * mat[1, "est"]
    xlim <- range(c(mat[, c("lo", "hi")], 0), na.rm = TRUE)
    pad <- 0.08 * diff(xlim)
    xlim <- c(xlim[1] - pad, xlim[2] + pad)
    ticks <- pretty(xlim, n = 4)
    par(mar = c(2.3, 0.70, 1.9, 0.70))
    plot.new()
    plot.window(xlim = xlim, ylim = c(0.45, length(specs) + 0.55))
    abline(v = ticks, col = "grey92", lwd = 0.7)
    abline(v = half_orig, col = "#D4AC0D", lty = 3, lwd = 1.15)
    abline(v = 0, col = "grey35", lty = 2, lwd = 1.0)
    for (i in seq_along(specs)) {
      if (is.na(mat[i, "est"])) {
        .draw_boxed_label(0.5 * sum(xlim), y_pos[i], "Linear only", cex = 0.70, col = "grey45")
        next
      }
      crosses <- mat[i, "lo"] <= 0
      col_i <- if (specs[[i]]$is_orig) col_orig else if (crosses) col_cross else col_hold
      pch_i <- if (specs[[i]]$is_orig) 21 else if (crosses) 17 else 19
      segments(mat[i, "lo"], y_pos[i], mat[i, "hi"], y_pos[i], lwd = 2.0, col = col_i)
      points(mat[i, "est"], y_pos[i], pch = pch_i, bg = "white", col = col_i, cex = 0.95, lwd = 1.3)
    }
    axis(1, at = ticks, cex.axis = 0.74, tck = -0.022, mgp = c(1.2, 0.35, 0), lwd = 0, lwd.ticks = 0.7)
    box(col = "grey80", lwd = 0.7)
    mtext(pdef$title, side = 3, line = 0.4, cex = 0.72, font = 2)
  }

  draw_labels()
  draw_panel(panel_defs[[1]])
  draw_panel(panel_defs[[2]])
  draw_panel(panel_defs[[3]])
  draw_labels()
  draw_panel(panel_defs[[4]])
  draw_panel(panel_defs[[5]])

  par(mar = c(2.3, 0.4, 1.9, 0.2))
  plot.new()
  plot.window(c(0, 1), c(0, 1))
  legend("left",
         legend = c("Original specification", "Main check: 90% CI > 0", "Main check: 90% CI includes 0",
                    "Zero (no effect)", "Half original estimate"),
         pch = c(21, 19, 17, NA, NA),
         pt.bg = c("white", col_hold, col_cross, NA, NA),
         col = c(col_orig, col_hold, col_cross, "grey35", "#D4AC0D"),
         lty = c(1, 1, 1, 2, 3),
         lwd = c(1.8, 1.8, 1.8, 1.0, 1.2),
         bty = "n", cex = 0.74, y.intersp = 1.28)

  mtext("Estimated change in women per municipality (90% confidence intervals)", side = 1, outer = TRUE, line = 0.9, cex = 0.86, font = 2)
}

draw_fig_nursery <- function() {
  n_specs <- list(
    list(label = "Original specification",              check = "T1-01", side = "anchor",      kind = "orig"),
    list(label = "Assignment-group clustering",         check = "T1-01", side = "alternative", kind = "core"),
    list(label = "1991 census size controls",           check = "T1-02", side = "alternative", kind = "core"),
    list(label = "Province-by-year fixed effects",      check = "T1-03", side = "alternative", kind = "core"),
    list(label = "Matched-pair-by-year fixed effects",  check = "T1-04", side = "alternative", kind = "core"),
    list(label = "Poisson count model",                 check = "T1-06", side = "alternative", kind = "core"),
    list(label = "Baseline-by-year enrolment trends",   check = "T1-05", side = "alternative", kind = "sep")
  )
  n_panels <- list(
    list(title = "Nursery pupils (children)", cell = "pupils"),
    list(title = "Under-three share (pp)",    cell = "share_below3"),
    list(title = "Population share (pp)",     cell = "share_pop"),
    list(title = "Has nursery school (0–1)",  cell = "has_nursery"),
    list(title = "Nursery spending (pp)",     cell = "nursery_spend"),
    list(title = "Public nurseries (count)",  cell = "public_nursery")
  )
  get_nrow <- function(sp, cell) {
    cells_avail <- names(.b()$tier1[[sp$check]]$cells)
    if (!(cell %in% cells_avail)) return(c(est = NA_real_, lo = NA_real_, hi = NA_real_))
    c(est = t1_est(sp$check, cell, sp$side),
      lo  = t1_ci(sp$check, cell, sp$side)[[1]],
      hi  = t1_ci(sp$check, cell, sp$side)[[2]])
  }
  col_orig  <- "#1B4F72"
  col_hold  <- "#1F618D"
  col_cross <- "#B03A2E"
  col_sep   <- "#7D3C98"
  y_n <- rev(seq_along(n_specs))
  labels <- vapply(n_specs, `[[`, "", "label")

  # Layout: row 1 = top row header, row 2 = enrolment panels, row 3 = bottom row header,
  # row 4 = provision panels, row 5 = legend bar
  par(oma = c(0.4, 0.2, 0.2, 0.4), family = "sans")
  lmat <- matrix(c(
    1, 1, 1, 1,
    2, 3, 4, 5,
    6, 6, 6, 6,
    7, 8, 9, 10,
    11, 11, 11, 11
  ), nrow = 5, byrow = TRUE)
  layout(lmat, widths = c(1.50, 1, 1, 1), heights = c(0.16, 1.0, 0.16, 1.0, 0.32))

  draw_row_banner <- function(txt) {
    par(mar = c(0, 0.2, 0.1, 0.2))
    plot.new()
    plot.window(c(0, 1), c(0, 1))
    text(0.35, 0.40, txt, adj = 0, cex = 0.84, font = 2, col = "grey25")
  }

  draw_labels <- function() {
    par(mar = c(2.0, 0.1, 1.6, 0.25))
    plot.new()
    plot.window(xlim = c(0, 1), ylim = c(0.45, length(n_specs) + 0.55))
    text(0.98, y_n, labels, adj = 1, cex = 0.76)
  }

  draw_panel <- function(pdef) {
    mat <- t(vapply(n_specs, get_nrow, numeric(3), cell = pdef$cell))
    half_orig <- 0.5 * mat[1, "est"]
    xlim <- range(c(mat[, c("lo", "hi")], 0), na.rm = TRUE)
    pad <- 0.08 * diff(xlim)
    xlim <- c(xlim[1] - pad, xlim[2] + pad)
    ticks <- pretty(xlim, n = 4)
    par(mar = c(2.0, 0.55, 1.6, 0.55))
    plot.new()
    plot.window(xlim = xlim, ylim = c(0.45, length(n_specs) + 0.55))
    abline(v = ticks, col = "grey92", lwd = 0.7)
    abline(h = 1.5, col = "grey75", lty = 3, lwd = 0.8)
    abline(v = half_orig, col = "#D4AC0D", lty = 3, lwd = 1.15)
    abline(v = 0, col = "grey35", lty = 2, lwd = 1.0)
    for (i in seq_along(n_specs)) {
      if (is.na(mat[i, "est"])) {
        .draw_boxed_label(0.5 * sum(xlim), y_n[i], "Not applicable", cex = 0.68, col = "grey45")
        next
      }
      crosses <- mat[i, "lo"] <= 0
      col_i <- if (n_specs[[i]]$kind == "orig") col_orig else if (n_specs[[i]]$kind == "sep") col_sep else if (crosses) col_cross else col_hold
      pch_i <- if (n_specs[[i]]$kind == "orig") 21 else if (n_specs[[i]]$kind == "sep") 15 else if (crosses) 17 else 19
      segments(mat[i, "lo"], y_n[i], mat[i, "hi"], y_n[i], lwd = 2.0, col = col_i)
      points(mat[i, "est"], y_n[i], pch = pch_i, bg = "white", col = col_i, cex = 0.92, lwd = 1.3)
    }
    axis(1, at = ticks, cex.axis = 0.74, tck = -0.022, mgp = c(1.1, 0.32, 0), lwd = 0, lwd.ticks = 0.7)
    box(col = "grey80", lwd = 0.7)
    mtext(pdef$title, side = 3, line = 0.35, cex = 0.76, font = 2)
  }

  draw_row_banner("A. Enrolment changes (difference-in-differences, 1991–2011)")
  draw_labels()
  draw_panel(n_panels[[1]])
  draw_panel(n_panels[[2]])
  draw_panel(n_panels[[3]])

  draw_row_banner("B. Provision differences (post-only cross-section, 1998–2010)")
  draw_labels()
  draw_panel(n_panels[[4]])
  draw_panel(n_panels[[5]])
  draw_panel(n_panels[[6]])

  # Bottom legend strip
  par(mar = c(0.1, 0.2, 0.2, 0.2))
  plot.new()
  plot.window(c(0, 1), c(0, 1))
  legend("center",
         legend = c("Original specification", "Main check: 95% CI > 0", "Main check: CI includes 0",
                    "Separate sensitivity check", "Zero (no effect)", "Half original estimate"),
         pch = c(21, 19, 17, 15, NA, NA),
         pt.bg = c("white", col_hold, col_cross, col_sep, NA, NA),
         col = c(col_orig, col_hold, col_cross, col_sep, "grey35", "#D4AC0D"),
         lty = c(1, 1, 1, 1, 2, 3),
         lwd = c(1.8, 1.8, 1.8, 1.8, 1.0, 1.2),
         ncol = 3, bty = "n", cex = 0.73, text.width = 0.27, x.intersp = 0.75, y.intersp = 1.38)
}
