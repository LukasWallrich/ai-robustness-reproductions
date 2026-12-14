# Shared setup for manuscript.qmd and supplement.qmd. Strict: a missing input stops the render.
source("quarto_helpers.R")
load_repro_bundle("..")
knitr::opts_chunk$set(echo = FALSE)

.study_extra <- new.env(parent = emptyenv())
.load_extra <- function(study_root = "..") {
  read_req <- function(...) {
    p <- file.path(study_root, ...)
    if (!file.exists(p)) stop("Missing input ", p, call. = FALSE)
    jsonlite::read_json(p, simplifyVector = FALSE)
  }
  .study_extra$release <- read_req("protocol", "registration_release.json")
  .study_extra$reviscope <- read_req("provenance", "reviscope.json")
  .study_extra$anchor_full <- read_req("results", "repro_anchor.json")
  .study_extra$recode_full <- read_req("results", "repro_recode.json")
  log_path <- file.path(study_root, "provenance", "log.jsonl")
  if (!file.exists(log_path)) stop("Missing input ", log_path, call. = FALSE)
  log_lines <- readLines(log_path, warn = FALSE)
  log_lines <- log_lines[nzchar(trimws(log_lines))]
  .study_extra$prov_log <- lapply(log_lines, jsonlite::fromJSON, simplifyVector = FALSE)
}
.load_extra("..")

# ---- Strict typed lookups ----
t1_root <- function(check, ...) .dig(.b()$tier1, check, ..., what = "Tier 1 top-level field")
release_info <- function(field) .dig(.study_extra$release, field, what = "registration release")
reviscope_info <- function(...) .dig(.study_extra$reviscope, ..., what = "reviscope audit")
anchor_full <- function(...) .dig(.study_extra$anchor_full, ..., what = "anchor full")
recode_full <- function(...) .dig(.study_extra$recode_full, ..., what = "recode full")

# ---- Bracket-free inline accessors for QMD prose (avoids [[...]] placeholder regex) ----
n_obs_vignettes <- function() anchor_full("row_flow")[[1]]$n_vignettes
n_obs_respondents <- function() anchor_full("row_flow")[[1]]$n_respondents
n_imputations <- function() anchor_full("row_flow")[[2]]$n_imputations
n_human_vignettes <- function() anchor_full("row_flow")[[6]]$n_vignettes_by_imputation[[1]]
n_profiles_m1 <- function() t1_root("T1-01", "structure")[[1]]$M1$count
ratings_per_profile_min <- function() t1_root("T1-01", "structure")[[1]]$M1$ratings[[1]]
ratings_per_profile_max <- function() t1_root("T1-01", "structure")[[1]]$M1$ratings[[2]]
cat_floor_share <- function(group = c("bottom", "top")) {
  group <- match.arg(group)
  as.numeric(t1_root("T1-05", "category_shares")[[1]][[group]][[1]])
}
first_vig_ci_lo <- function() t1_val("T1-04", "first_vignette", "alternative", "ci")[[1]]
model_name_for <- function(role) .dig(.b()$state$models, role, "model", what = "model name")
reviscope_auditor_model <- function() model_name_for("coordinator")

t1_vc_mean <- function(check, cell, component) {
  vcs <- t1_val(check, cell, "variance_components")
  mean(vapply(vcs, function(x) as.numeric(.dig(x, component, what = "variance component")), numeric(1)))
}

t1_vc_range <- function(check, cell, component, digits = 3L) {
  vcs <- t1_val(check, cell, "variance_components")
  vals <- vapply(vcs, function(x) as.numeric(.dig(x, component, what = "variance component")), numeric(1))
  paste0(fmt_num(min(vals), digits), "–", fmt_num(max(vals), digits))
}

t1_df_range <- function(check, cell, sub = "alternative", digits = 1L) {
  rng <- unlist(t1_val(check, cell, sub, "df_range"))
  paste0(fmt_num(rng[[1L]], digits), "–", fmt_num(rng[[2L]], digits))
}

t1_within_person_total <- function(field) {
  rows <- t1_root("T1-06", "within_person_variation")
  sum(vapply(rows, function(x) as.integer(.dig(x, field, what = "within-person count")), integer(1)))
}

t1_within_person_slice_str <- function(field) {
  rows <- t1_root("T1-06", "within_person_variation")
  vals <- vapply(rows, function(x) as.integer(.dig(x, field, what = "within-person count")), integer(1))
  paste0(fmt_int(min(vals)), "–", fmt_int(max(vals)), " per slice (", paste(vals, collapse = ", "), ")")
}

t1_deck_flags_summary <- function() {
  rows <- t1_root("T1-07", "by_deck")
  nz <- Filter(function(x) as.integer(x$either) > 0L, rows)
  n_zero <- length(rows) - length(nz)
  parts <- vapply(nz, function(x) {
    kind <- if (as.integer(x$straightliner) > 0L && as.integer(x$speeder) > 0L) {
      paste0(x$speeder, " speeder, ", x$straightliner, " straightliner")
    } else if (as.integer(x$straightliner) > 0L) {
      paste0(x$straightliner, " straightliner")
    } else {
      paste0(x$speeder, if (as.integer(x$speeder) == 1L) " speeder" else " speeders")
    }
    paste0("deck ", x$deck, " (", kind, ")")
  }, character(1))
  paste0(paste(parts, collapse = "; "), "; ", fmt_int(n_zero), " decks had zero flagged respondents")
}

t1_clmm_max_grad <- function(route_name = c("primary", "laplace")) {
  route_name <- match.arg(route_name)
  rows <- t1_root("T1-05", route_name)
  max(vapply(rows, function(x) as.numeric(.dig(x, "max_gradient", what = "clmm gradient")), numeric(1)))
}

t1_clmm_failed_count <- function(route_name = c("primary", "laplace")) {
  route_name <- match.arg(route_name)
  length(t1_root("T1-05", "diagnostic_only", route_name, "failed_slices"))
}

t1_power_for <- function(n_slopes) {
  rows <- t1_root("T1-02", "power")
  hit <- Filter(function(x) identical(as.integer(x$slopes), as.integer(n_slopes)), rows)
  if (length(hit) != 1L) stop("Missing power row for slopes = ", n_slopes, call. = FALSE)
  as.numeric(hit[[1]]$power)
}

t1_cat_share <- function(level_idx) {
  # Mean across the 10 AI slices of category share (bottom and top combined unweighted or observed)
  # Better: exact AI floor/ceiling shares from T1-05 slice 1 bottom/top
  sh <- t1_root("T1-05", "category_shares")[[1]]
  c(bottom = as.numeric(sh$bottom[[level_idx]]), top = as.numeric(sh$top[[level_idx]]))
}

fmt_sci <- function(x, digits = 2L) {
  x <- .repro_number(x)
  e <- floor(log10(abs(x)))
  m <- x / 10^e
  sup <- chartr("-0123456789", "−⁰¹²³⁴⁵⁶⁷⁸⁹", as.character(e))
  paste0(fmt_num(m, digits), " × 10", sup)
}

fmt_p_val <- function(p) {
  p <- .repro_number(p)
  if (p < 0.001) "< .001" else sub("^0", "", fmt_num(p, 3L))
}

.check_role_plain <- function(check_id) {
  chk <- Filter(function(x) identical(x$id, check_id), .b()$plan$checks)
  if (length(chk) != 1L) stop("Unknown check ID ", check_id, call. = FALSE)
  roles <- unique(vapply(chk[[1]]$legs, function(l) {
    if (identical(l$role, "core")) "Primary reanalysis" else "Sensitivity"
  }, character(1)))
  paste(roles, collapse = " / ")
}

# ---- Main-Text Table 1: Plain-English Overview of Planned Reanalyses ----
tbl_main_checks <- function() {
  spec <- list(
    list(
      id = "T1-01",
      name = "Shared vignette texts and decks",
      assumption = "Ratings of the same text and deck are independent",
      change = "Add crossed profile and deck random intercepts; report deck-clustered errors"
    ),
    list(
      id = "T1-06",
      name = "Respondent controls removed",
      assumption = "Row-wise imputed controls do not distort contrasts",
      change = "Drop all seven respondent controls and fit once on observed ratings"
    ),
    list(
      id = "T1-05",
      name = "Ordinal model",
      assumption = "Linear model holds despite floor and ceiling clustering",
      change = "Fit an ordinal cumulative-link model for AI vignettes mapped to rating points"
    ),
    list(
      id = "T1-02",
      name = "Intervals for claimed absences",
      assumption = "Non-significance and omnibus power establish no difference",
      change = "Report pooled intervals for program vs AI, male vs female name, and names vs serial"
    ),
    list(
      id = "T1-03",
      name = "Effects varying by agent",
      assumption = "Performance and ranking slopes are equal across agents",
      change = "Interact every vignette factor with agent; refit AIC comparisons by maximum likelihood"
    ),
    list(
      id = "T1-04",
      name = "First vignette only",
      assumption = "Side-by-side ratings across six vignettes do not drive the human gap",
      change = "Restrict models to each respondent's first vignette and first vignette per block"
    ),
    list(
      id = "T1-07",
      name = "Careless respondents excluded",
      assumption = "Speeding or straightlining does not dilute contrasts",
      change = "Exclude flagged speeders and straightliners across all six of their rows"
    ),
    list(
      id = "T1-08",
      name = "Joint tests of effect ordering",
      assumption = "Point-estimate orderings reflect reliable effect differences",
      change = "Test each claimed ordering as a signed linear contrast with joint covariance"
    )
  )
  do.call(rbind, lapply(spec, function(s) {
    data.frame(
      Reanalysis = s$name,
      `Assumption tested` = s$assumption,
      `Analytical change` = s$change,
      Role = .check_role_plain(s$id),
      check.names = FALSE,
      stringsAsFactors = FALSE
    )
  }))
}

# ---- Main-Text Table 2: Key Reanalysis Comparisons (No Figure Duplicates) ----
tbl_main_results <- function() {
  row_from <- function(label, spec, node) {
    data.frame(
      Contrast = label,
      Model = spec,
      Estimate = fmt_num(node$estimate, 2L),
      `95% CI` = fmt_ci(node$ci, 2L),
      p = fmt_p_val(node$p),
      check.names = FALSE,
      stringsAsFactors = FALSE
    )
  }
  rbind(
    row_from("Simple program minus AI (all vignettes)", "Respondent-only", t1_val("T1-02", "m1_cp_vs_ai", "anchor")),
    row_from("Simple program minus AI (all vignettes)", "Shared texts and decks", t1_val("T1-02", "m1_cp_vs_ai", "crossed")),
    row_from("Male minus female name (AI vignettes)", "Respondent-only", t1_val("T1-02", "m2_male_vs_female", "anchor")),
    row_from("Male minus female name (AI vignettes)", "Shared texts and decks", t1_val("T1-02", "m2_male_vs_female", "crossed")),
    row_from("Human names minus serial number (AI vignettes)", "Respondent-only", t1_val("T1-02", "m2_names_vs_serial", "anchor")),
    row_from("Human names minus serial number (AI vignettes)", "Shared texts and decks", t1_val("T1-02", "m2_names_vs_serial", "crossed")),
    row_from("Named human minus unsupervised AI", "First vignette OLS (deck-clustered CR2)", t1_val("T1-04", "first_vignette", "alternative")),
    row_from("Human advantage minus outcome penalty", "Respondent-only (all vignettes)", t1_val("T1-08", "human_minus_outcome", "alternative")),
    row_from("Human advantage minus bias penalty", "Respondent-only (all vignettes)", t1_val("T1-08", "human_minus_bias", "alternative")),
    row_from("Human advantage minus twice transparency", "Respondent-only (all vignettes)", t1_val("T1-08", "human_minus_twice_transparency", "alternative")),
    row_from("Transparency minus ranking (smallest AI gap)", "Respondent-only (AI vignettes)", t1_val("T1-08", "transparency_minus_rank_ai", "alternative")),
    row_from("Combined performance minus combined status", "Respondent-only (all vignettes)", t1_val("T1-08", "performance_sum_minus_status_sum", "alternative"))
  )
}

# ---- Supplement Tables (Zero snake_case in non-code cells) ----
.code_snake <- function(x) {
  # Wrap snake_case identifiers in backticks so HTML renders them as <code>
  gsub("(?<![A-Za-z0-9_`])([a-z][a-z0-9]*(?:_[a-z0-9]+)+)(?![A-Za-z0-9_`])", "`\\1`", x, perl = TRUE)
}

tbl_lock_full <- function() {
  df <- tbl_lock()
  rbind(
    df,
    data.frame(
      Field = c("Checks digest", "GitHub release URL"),
      Value = c(
        .dig(.b()$verdicts$lock, "checks_sha256", what = "checks digest"),
        release_info("url")
      ),
      stringsAsFactors = FALSE
    )
  )
}

tbl_crosswalk <- function() {
  names_map <- c(
    `T1-01` = "Shared vignette texts and decks",
    `T1-02` = "Intervals for claimed absences",
    `T1-03` = "Effects varying by agent",
    `T1-04` = "First vignette only",
    `T1-05` = "Ordinal model",
    `T1-06` = "Respondent controls removed",
    `T1-07` = "Careless respondents excluded",
    `T1-08` = "Joint tests of effect ordering"
  )
  .rows(.b()$plan$checks, function(x, n) {
    claims <- paste(vapply(x$legs, function(l) l$claim, ""), collapse = ", ")
    roles <- paste(unique(vapply(x$legs, function(l) {
      if (identical(l$role, "core")) "Primary reanalysis (core)" else "Sensitivity (separate)"
    }, "")), collapse = "; ")
    standing <- paste(unique(.words(vapply(x$legs, function(l) l$standing, ""))), collapse = "; ")
    estimand <- paste(unique(.words(vapply(x$legs, function(l) l$estimand_relation, ""))), collapse = "; ")
    blinding <- .words(if (is.null(x$blinding)) "outcome_blind" else x$blinding)
    list(
      `Main-text name` = unname(names_map[x$id]),
      `Check ID` = x$id,
      `Claims` = claims,
      `Main-text role (formal role)` = roles,
      `Standing` = standing,
      `Estimand relation` = estimand,
      `Blinding` = blinding
    )
  }, "No checks")
}

tbl_claims_verbatim <- function() {
  sec <- lapply(.b()$plan$secondary_claims, function(x)
    list(id = x$id, quote = x$quote, text = x$text, page = x$page, logic = "Secondary claim; diagnostic only, no verdict"))
  .rows(c(.b()$plan$claims, sec), function(x, n)
    list(
      Claim = x$id,
      `Verbatim quotation` = paste0("\u201c", x$quote, "\u201d"),
      `PDF page` = .page(x$page),
      `Registered interpretation` = x$text,
      `Combination logic` = x$logic
    ), "No claims")
}

tbl_checks_clean <- function() {
  df <- tbl_checks()
  df$Change <- vapply(df$Change, .code_snake, character(1))
  df$Threat <- vapply(df$Threat, .code_snake, character(1))
  df
}

tbl_choices_clean <- function() {
  plan_alts <- setNames(
    vapply(.b()$plan$choices, function(x) as.character(x$alternative), character(1)),
    vapply(.b()$plan$choices, function(x) as.character(x$id), character(1))
  )
  df <- tbl_choices()
  matched <- unname(plan_alts[df$Choice])
  df$Alternative <- ifelse(!is.na(matched) & nzchar(matched), matched, df$Alternative)
  df$Alternative <- vapply(df$Alternative, .code_snake, character(1))
  df$`Original choice` <- vapply(df$`Original choice`, .code_snake, character(1))
  df$Basis <- vapply(df$Basis, .code_snake, character(1))
  df
}

tbl_sample_flow <- function() {
  af <- .study_extra$anchor_full$row_flow
  rf <- .study_extra$recode_full$row_flow
  miss <- rf[[2]]
  n_resp <- af[[1]]$n_respondents
  n_vig_per <- af[[1]]$n_vignettes / n_resp
  n_edu_resp <- miss$na_education_rows / n_vig_per
  n_inc_resp <- miss$na_income_rows / n_vig_per
  n_slices <- af[[2]]$n_imputations
  n_groups <- n_resp * n_slices
  n_edu_var <- t1_within_person_total("education_years")
  n_inc_var <- t1_within_person_total("income_ppp")
  n_sp <- t1_root("T1-07", "counts", "speeder", "excluded")
  n_st <- t1_root("T1-07", "counts", "straightliner", "excluded")
  n_ex <- t1_root("T1-07", "counts", "either", "excluded")
  n_ai_p <- t1_root("T1-01", "profiles", "ai")
  n_cp_p <- t1_root("T1-01", "profiles", "program")
  n_hu_p <- t1_root("T1-01", "profiles", "human")
  n_tot_p <- t1_root("T1-01", "structure")[[1]]$M1$count
  deck_min <- t1_root("T1-01", "structure")[[1]]$M1$ratings[[1]]
  deck_max <- t1_root("T1-01", "structure")[[1]]$M1$ratings[[2]]
  data.frame(
    Stage = c(
      "Methods text printed total (p. 1000)",
      "Released observed panel (CSV and RDS)",
      "Observed rows with missing acceptability rating",
      paste0("Observed rows with missing respondent schooling (", fmt_int(n_edu_resp), " respondents)"),
      paste0("Observed rows with missing respondent household income (", fmt_int(n_inc_resp), " respondents)"),
      paste0("Deposited multiple-imputation slices (", fmt_int(n_slices), " slices, each)"),
      "Model M1 (all agents, pooled)",
      "Model M2 (AI vignettes only)",
      "Model M3 (simple computer program vignettes only)",
      "Model M4 (human vignettes only)",
      "No-controls observed-data check: M1 / M2",
      "First-exposure subsets: first vignette / first in block",
      paste0("Screened sample (excluding ", fmt_int(n_sp), " speeders and ", fmt_int(n_st), " straightliner): M1 / M2")
    ),
    `Vignette rows` = c(
      orig_val("txt_p12_n_judgments"),
      fmt_int(af[[1]]$n_vignettes),
      fmt_int(miss$na_acceptance_rows),
      fmt_int(miss$na_education_rows),
      fmt_int(miss$na_income_rows),
      fmt_int(af[[2]]$n_vignettes),
      fmt_int(af[[3]]$n_vignettes_by_imputation[[1]]),
      fmt_int(af[[4]]$n_vignettes_by_imputation[[1]]),
      fmt_int(af[[5]]$n_vignettes_by_imputation[[1]]),
      fmt_int(af[[6]]$n_vignettes_by_imputation[[1]]),
      paste0(fmt_int(t1_root("T1-06", "n_rows")), " / ", fmt_int(t1_root("T1-06", "ai_rows"))),
      paste0(fmt_int(t1_root("T1-04", "first_vignette", "n_rows")), " / ", fmt_int(t1_root("T1-04", "first_in_block", "n_rows"))),
      paste0(fmt_int(t1_root("T1-07", "n_rows")), " / ", fmt_int(t1_root("T1-07", "ai_rows")))
    ),
    Respondents = c(
      orig_val("txt_p12_n_participants"),
      fmt_int(n_resp),
      fmt_int(miss$na_acceptance_rows),
      fmt_int(n_edu_resp),
      fmt_int(n_inc_resp),
      fmt_int(af[[2]]$n_respondents),
      fmt_int(af[[3]]$n_respondents_by_imputation[[1]]),
      fmt_int(af[[4]]$n_respondents_by_imputation[[1]]),
      fmt_int(af[[5]]$n_respondents_by_imputation[[1]]),
      fmt_int(af[[6]]$n_respondents_by_imputation[[1]]),
      fmt_int(n_resp),
      fmt_int(n_resp),
      fmt_int(n_resp - n_ex)
    ),
    Notes = c(
      "Unresolved discrepancy against released data and Table 3; no separate source record exists",
      paste0(fmt_int(n_resp), " respondents across 22 decks (", fmt_int(deck_min), "–", fmt_int(deck_max), " per deck) and ", fmt_int(n_tot_p), " unique profiles"),
      "Imputed in M1–M5; dropped in observed-data no-controls check",
      paste0("Imputed row-wise in deposited slices (varies within ", fmt_int(n_edu_var), " of ", fmt_int(n_groups), " respondent–slice groups)"),
      paste0("Imputed row-wise in deposited slices (varies within ", fmt_int(n_inc_var), " of ", fmt_int(n_groups), " respondent–slice groups)"),
      "Ten completed slices stored in deposited imputation object; zero missing cells",
      paste0(fmt_int(n_ai_p), " AI, ", fmt_int(n_cp_p), " simple-program, and ", fmt_int(n_hu_p), " human profiles"),
      paste0(fmt_int(n_ai_p), " AI profiles; all ", fmt_int(n_resp), " respondents rated at least one AI vignette"),
      paste0(fmt_int(n_cp_p), " simple-program profiles"),
      paste0(fmt_int(n_hu_p), " human profiles (no serial-number framing)"),
      "Observed slice only after dropping the single missing rating",
      paste0("Position 1 OLS (", fmt_int(t1_root("T1-04", "first_vignette", "ai_rows")), " AI, ", fmt_int(t1_root("T1-04", "first_vignette", "human_rows")), " human rows); block-entry mixed model (", fmt_int(t1_root("T1-04", "first_in_block", "ai_rows")), " AI rows)"),
      paste0(fmt_int(n_ex), " respondents removed across all six of their rows (", fmt_int(n_ex * n_vig_per), " rows dropped)")
    ),
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
}

tbl_repro_summary <- function() {
  pairs <- c(
    paper_vs_anchor = "Reported vs. original R code",
    paper_vs_recode = "Reported vs. independent recode",
    anchor_vs_recode = "Original R code vs. independent recode"
  )
  do.call(rbind, lapply(names(pairs), function(p) {
    s <- .b()$concordance$summary[[p]]
    ns <- .b()$concordance$numerical_summary[[p]]
    data.frame(
      Comparison = unname(pairs[p]),
      Computable = fmt_int(s$computable),
      `Exact (printed)` = fmt_int(ns$numerical_exact_printed),
      `Exact (within tolerance)` = fmt_int(ns$numerical_exact_tolerance),
      `Minor deviation` = fmt_int(s[["Minor deviation"]]),
      `Material discrepancy` = fmt_int(s[["Material discrepancy"]]),
      `Not reproducible` = fmt_int(s[["Not reproducible"]]),
      `Diagnostic flagged` = fmt_int(ns$diagnostic_flagged),
      check.names = FALSE,
      stringsAsFactors = FALSE
    )
  }))
}

tbl_concordance_clean <- function() {
  values <- .b()$concordance$values
  .rows(values, function(x, n) {
    why <- function(pair) {
      if (isTRUE(x[[pair]]$unavailable)) "unavailable" else x[[pair]]$label
    }
    cause <- unique(unlist(lapply(c("paper_vs_anchor", "paper_vs_recode", "anchor_vs_recode"), function(p) x[[p]]$attribution$cause)))
    list(
      `Target ID` = paste0("`", n, "`"),
      Description = if (!is.null(x$original$describes)) x$original$describes else "—",
      Reported = orig_val(n),
      `Original code` = .cell_value(x$reproduced$value),
      Recode = .cell_value(x$recode$value),
      `vs. original` = why("paper_vs_anchor"),
      `vs. recode` = why("paper_vs_recode"),
      `Attributed cause` = if (length(cause)) .code_snake(paste(cause, collapse = "; ")) else "—"
    )
  }, "No values")
}

tbl_tier1_clean <- function() {
  df <- tbl_tier1()
  df$Label <- vapply(df$Label, function(v) if (grepl("_", v, fixed = TRUE)) paste0("`", v, "`") else v, character(1))
  df$Evidence <- vapply(df$Evidence, .code_snake, character(1))
  df
}

.fmt_bench <- function(node) {
  in_pt <- isTRUE(node$inside_points)
  in_sd <- isTRUE(node$inside_sd)
  if (in_pt && in_sd) {
    "within ±0.20 and ±0.10 SD"
  } else if (!in_pt && !in_sd) {
    "extends past ±0.20 and ±0.10 SD"
  } else if (in_pt) {
    "within ±0.20; extends past ±0.10 SD"
  } else {
    "extends past ±0.20; within ±0.10 SD"
  }
}

.fmt_df_rng <- function(node, digits = 1L) {
  if (is.null(node$df_range)) return("")
  rng <- unlist(node$df_range)
  paste0(" (per-slice df ", fmt_num(rng[[1L]], digits), "–", fmt_num(rng[[2L]], digits), ")")
}

tbl_aux_results <- function() {
  row_ci <- function(check, item, node, extra = "—") {
    data.frame(
      Check = check,
      `Auxiliary comparison` = item,
      `Estimate [95% CI]` = paste(fmt_num(node$estimate, 2L), fmt_ci(node$ci, 2L)),
      p = fmt_p_val(node$p),
      `Additional detail` = extra,
      check.names = FALSE,
      stringsAsFactors = FALSE
    )
  }
  t1_m1_cr2 <- t1_val("T1-01", "m1_human_crossed", "deck_cr2")
  t1_m2_cr2 <- t1_val("T1-01", "m2_status_crossed", "deck_cr2")
  t1_m1_sat <- t1_val("T1-01", "m1_human_crossed", "anchor_satterthwaite")
  t1_m2_sat <- t1_val("T1-01", "m2_status_crossed", "anchor_satterthwaite")

  t2_cp <- t1_val("T1-02", "m1_cp_vs_ai", "alternative")
  t2_cp_x <- t1_val("T1-02", "m1_cp_vs_ai", "crossed")
  t2_mf <- t1_val("T1-02", "m2_male_vs_female", "alternative")
  t2_mf_x <- t1_val("T1-02", "m2_male_vs_female", "crossed")
  t2_ns <- t1_val("T1-02", "m2_names_vs_serial", "alternative")
  t2_ns_x <- t1_val("T1-02", "m2_names_vs_serial", "crossed")
  t2_m1_mf <- t1_root("T1-02", "additional", "M1", "male_vs_female")
  t2_m1_ns <- t1_root("T1-02", "additional", "M1", "names_vs_serial")
  t2_m1_sf <- t1_root("T1-02", "additional", "M1", "serial_vs_female")
  t2_m1_ms <- t1_root("T1-02", "additional", "M1", "male_vs_serial")
  t2_m2_sf <- t1_root("T1-02", "additional", "M2", "serial_vs_female")
  t2_m2_ms <- t1_root("T1-02", "additional", "M2", "male_vs_serial")

  t3_cells <- c(
    pos_transp_unbiased = "positive, transparent, unbiased",
    pos_transp_biased = "positive, transparent, biased",
    pos_opaque_unbiased = "positive, opaque, unbiased",
    pos_opaque_biased = "positive, opaque, biased",
    neg_transp_unbiased = "negative, transparent, unbiased",
    neg_transp_biased = "negative, transparent, biased",
    neg_opaque_unbiased = "negative, opaque, unbiased",
    neg_opaque_biased = "negative, opaque, biased"
  )
  t3_avg <- t1_root("T1-03", "average_human_minus_ai")
  t3_ai <- t1_val("T1-03", "status_slope_by_agent", "alternative", "slopes", "ai")
  t3_cp <- t1_val("T1-03", "status_slope_by_agent", "alternative", "slopes", "program")
  t3_hu <- t1_val("T1-03", "status_slope_by_agent", "alternative", "slopes", "human")
  t3_d_ha <- t1_val("T1-03", "status_slope_by_agent", "alternative", "slopes", "human_minus_ai")
  t3_d_pa <- t1_val("T1-03", "status_slope_by_agent", "alternative", "slopes", "program_minus_ai")
  t3_d_hp <- t1_val("T1-03", "status_slope_by_agent", "alternative", "slopes", "human_minus_program")
  t3_m5o_h <- t1_root("T1-03", "M5_original", "human")
  t3_m5o_p <- t1_root("T1-03", "M5_original", "program")
  t3_m5r_h <- t1_root("T1-03", "M5_recoded", "human")
  t3_m5r_p <- t1_root("T1-03", "M5_recoded", "program")

  t4_hc2 <- t1_root("T1-04", "first_vignette", "human_hc2")
  t4_cp1 <- t1_root("T1-04", "first_vignette", "program")
  t4_cpb <- t1_root("T1-04", "first_in_block", "program")
  t4_ai1 <- t1_root("T1-04", "first_vignette", "ai_status")
  t4_aib <- t1_root("T1-04", "first_in_block", "ai_status")

  t6_cp <- t1_root("T1-06", "absence", "m1_cp_vs_ai")
  t6_mf <- t1_root("T1-06", "absence", "m2_male_vs_female")
  t6_ns <- t1_root("T1-06", "absence", "m2_names_vs_serial")

  t7_specs <- list(
    list(cell = "m2_status_screened", label = "AI ranking", absence = FALSE),
    list(cell = "m1_cp_vs_ai_screened", label = "Simple program minus AI (M1)", absence = TRUE),
    list(cell = "m2_male_vs_female_screened", label = "Male minus female name (M2)", absence = TRUE),
    list(cell = "m2_names_vs_serial_screened", label = "Pooled names minus serial (M2)", absence = TRUE)
  )

  t8_m1_c <- t1_root("T1-08", "components", "M1")
  t8_m2_c <- t1_root("T1-08", "components", "M2")
  t8_ho <- t1_val("T1-08", "human_minus_outcome", "alternative")
  t8_hb <- t1_val("T1-08", "human_minus_bias", "alternative")
  t8_ht <- t1_val("T1-08", "human_minus_twice_transparency", "alternative")
  t8_or <- t1_val("T1-08", "outcome_minus_rank_ai", "alternative")
  t8_br <- t1_val("T1-08", "bias_minus_rank_ai", "alternative")
  t8_tr <- t1_val("T1-08", "transparency_minus_rank_ai", "alternative")
  t8_ps <- t1_root("T1-08", "performance_sum")
  t8_ss <- t1_root("T1-08", "status_sum")

  t3_bonf_rows <- do.call(rbind, lapply(names(t3_cells), function(k) {
    nd <- t1_val("T1-03", k, "alternative")
    note <- paste0("8-cell Bonferroni 95% CI ", fmt_ci(nd$bonferroni_ci, 2L))
    if (identical(k, "neg_opaque_biased")) note <- paste0(note, " (lowest adjusted lower bound)")
    row_ci("T1-03", paste0("Human minus AI (Bonferroni): ", unname(t3_cells[k])), nd, note)
  }))
  t3_hp_rows <- do.call(rbind, lapply(names(t3_cells), function(k) {
    nd <- t1_val("T1-03", k, "human_minus_program")
    row_ci("T1-03", paste0("Human minus program: ", unname(t3_cells[k])), nd, "Agent-specific model cell contrast")
  }))
  t7_rows <- do.call(rbind, lapply(t7_specs, function(sp) {
    alt <- t1_val("T1-07", sp$cell, "alternative")
    spd <- t1_val("T1-07", sp$cell, "speeder_only")
    str <- t1_val("T1-07", sp$cell, "straightliner_only")
    mk_det <- function(nd, who, rows_txt) {
      if (sp$absence) {
        paste0("90% CI ", fmt_ci(nd$ci90, 2L), "; ", .fmt_bench(nd), "; ", who, ", ", rows_txt)
      } else {
        paste0("90% CI ", fmt_ci(nd$ci90, 2L), "; ", who, ", ", rows_txt)
      }
    }
    rbind(
      row_ci("T1-07", paste0(sp$label, " (union screen, 90% CI)"), alt,
             mk_det(alt, paste0(fmt_int(t1_root("T1-07", "counts", "either", "excluded")), " excluded"),
                    paste0("n = ", fmt_int(if (grepl("M1", sp$label, fixed = TRUE)) t1_root("T1-07", "counts", "either", "n_rows") else t1_root("T1-07", "counts", "either", "ai_rows"))))),
      row_ci("T1-07", paste0(sp$label, " (speeders only excluded)"), spd,
             mk_det(spd, paste0(fmt_int(t1_root("T1-07", "counts", "speeder", "excluded")), " speeders"),
                    paste0("n = ", fmt_int(if (grepl("M1", sp$label, fixed = TRUE)) t1_root("T1-07", "counts", "speeder", "n_rows") else t1_root("T1-07", "counts", "speeder", "ai_rows"))))),
      row_ci("T1-07", paste0(sp$label, " (straightliner only excluded)"), str,
             mk_det(str, paste0(fmt_int(t1_root("T1-07", "counts", "straightliner", "excluded")), " straightliner"),
                    paste0("n = ", fmt_int(if (grepl("M1", sp$label, fixed = TRUE)) t1_root("T1-07", "counts", "straightliner", "n_rows") else t1_root("T1-07", "counts", "straightliner", "ai_rows")))))
    )
  }))

  rbind(
    row_ci("T1-01", "Human minus AI (deck-clustered CR2)", t1_m1_cr2, paste0("Pooled df = ", fmt_num(t1_m1_cr2$df, 1L), .fmt_df_rng(t1_m1_cr2))),
    row_ci("T1-01", "AI ranking (deck-clustered CR2)", t1_m2_cr2, paste0("Pooled df = ", fmt_num(t1_m2_cr2$df, 1L), .fmt_df_rng(t1_m2_cr2))),
    row_ci("T1-01", "Human minus AI (anchor, Satterthwaite df)", t1_m1_sat, paste0("Pooled df = ", fmt_num(t1_m1_sat$df, 1L), .fmt_df_rng(t1_m1_sat))),
    row_ci("T1-01", "AI ranking (anchor, Satterthwaite df)", t1_m2_sat, paste0("Pooled df = ", fmt_num(t1_m2_sat$df, 1L), .fmt_df_rng(t1_m2_sat))),
    row_ci("T1-02", "Simple program minus AI (M1, respondent-only)", t2_cp, paste0("90% CI ", fmt_ci(t2_cp$ci90, 2L), "; ", .fmt_bench(t2_cp))),
    row_ci("T1-02", "Simple program minus AI (M1, crossed texts)", t2_cp_x, paste0("90% CI ", fmt_ci(t2_cp_x$ci90, 2L), "; ", .fmt_bench(t2_cp_x), "; df = ", fmt_num(t2_cp_x$df, 1L), .fmt_df_rng(t2_cp_x))),
    row_ci("T1-02", "Male minus female name (M2, respondent-only)", t2_mf, paste0("90% CI ", fmt_ci(t2_mf$ci90, 2L), "; ", .fmt_bench(t2_mf))),
    row_ci("T1-02", "Male minus female name (M2, crossed texts)", t2_mf_x, paste0("90% CI ", fmt_ci(t2_mf_x$ci90, 2L), "; ", .fmt_bench(t2_mf_x), "; df = ", fmt_num(t2_mf_x$df, 1L), .fmt_df_rng(t2_mf_x))),
    row_ci("T1-02", "Pooled names minus serial (M2, respondent-only)", t2_ns, paste0("90% CI ", fmt_ci(t2_ns$ci90, 2L), "; ", .fmt_bench(t2_ns))),
    row_ci("T1-02", "Pooled names minus serial (M2, crossed texts)", t2_ns_x, paste0("90% CI ", fmt_ci(t2_ns_x$ci90, 2L), "; ", .fmt_bench(t2_ns_x), "; df = ", fmt_num(t2_ns_x$df, 1L), .fmt_df_rng(t2_ns_x))),
    row_ci("T1-02", "Male minus female name (M1 pooled)", t2_m1_mf, paste0("90% CI ", fmt_ci(t2_m1_mf$ci90, 2L), "; ", .fmt_bench(t2_m1_mf))),
    row_ci("T1-02", "Pooled names minus serial (M1 pooled)", t2_m1_ns, paste0("90% CI ", fmt_ci(t2_m1_ns$ci90, 2L), "; ", .fmt_bench(t2_m1_ns))),
    row_ci("T1-02", "Serial number minus female name (M1 pooled)", t2_m1_sf, paste0("90% CI ", fmt_ci(t2_m1_sf$ci90, 2L), "; ", .fmt_bench(t2_m1_sf))),
    row_ci("T1-02", "Male name minus serial number (M1 pooled)", t2_m1_ms, paste0("90% CI ", fmt_ci(t2_m1_ms$ci90, 2L), "; ", .fmt_bench(t2_m1_ms))),
    row_ci("T1-02", "Serial number minus female name (M2 printed)", t2_m2_sf, paste0("90% CI ", fmt_ci(t2_m2_sf$ci90, 2L), "; ", .fmt_bench(t2_m2_sf))),
    row_ci("T1-02", "Male name minus serial number (M2 printed)", t2_m2_ms, paste0("90% CI ", fmt_ci(t2_m2_ms$ci90, 2L), "; ", .fmt_bench(t2_m2_ms))),
    row_ci("T1-03", "Average human minus AI across eight cells", t3_avg, "Equal weight over all 8 performance combinations"),
    t3_bonf_rows,
    t3_hp_rows,
    row_ci("T1-03", "Ranking slope in agent-specific model: AI", t3_ai, paste0("Joint Wald F(2, ", fmt_num(t1_val("T1-03", "status_slope_by_agent", "alternative", "wald", "df2"), 1L), ") = ", fmt_num(t1_val("T1-03", "status_slope_by_agent", "alternative", "wald", "F"), 2L), ", p ", fmt_p(t1_val("T1-03", "status_slope_by_agent", "alternative", "wald", "p")))),
    row_ci("T1-03", "Ranking slope in agent-specific model: program", t3_cp, paste0("ML AIC M5 minus M1 = +", fmt_num(t1_val("T1-03", "status_slope_by_agent", "alternative", "ml_aic", "M1_vs_M5", "full_minus_reduced"), 2L), "; full minus reduced = +", fmt_num(t1_val("T1-03", "status_slope_by_agent", "alternative", "ml_aic", "agent_specific", "full_minus_reduced"), 2L))),
    row_ci("T1-03", "Ranking slope in agent-specific model: human", t3_hu, paste0("REML AIC printed gap (+", fmt_num(t1_val("T1-03", "status_slope_by_agent", "anchor", "reml_aic", "full_minus_reduced"), 2L), ") invalid across fixed effects")),
    row_ci("T1-03", "Ranking slope difference: human minus AI", t3_d_ha, "Interaction term in agent-specific model"),
    row_ci("T1-03", "Ranking slope difference: program minus AI", t3_d_pa, "Interaction term in agent-specific model"),
    row_ci("T1-03", "Ranking slope difference: human minus program", t3_d_hp, "Linear contrast of agent-specific ranking slopes"),
    row_ci("T1-03", "M5 original (1/2 coding): human main term", t3_m5o_h, "Evaluated at zero under 1/2 status coding (Table 3 M6: All)"),
    row_ci("T1-03", "M5 original (1/2 coding): program main term", t3_m5o_p, "Evaluated at zero under 1/2 status coding (Table 3 M6: All)"),
    row_ci("T1-03", "M5 recoded (0/1 coding): human main term", t3_m5r_h, "Evaluated at bottom ranking (0/1 status coding)"),
    row_ci("T1-03", "M5 recoded (0/1 coding): program main term", t3_m5r_p, "Evaluated at bottom ranking (0/1 status coding)"),
    row_ci("T1-04", "First vignette human minus AI (OLS, HC2 errors)", t4_hc2, paste0("n = ", fmt_int(t1_root("T1-04", "first_vignette", "n_rows")))),
    row_ci("T1-04", "First vignette simple program minus AI (CR2)", t4_cp1, paste0("n = ", fmt_int(t1_root("T1-04", "first_vignette", "n_rows")), ", pooled df = ", fmt_num(t4_cp1$df, 1L))),
    row_ci("T1-04", "First in situation block simple program minus AI", t4_cpb, paste0("n = ", fmt_int(t1_root("T1-04", "first_in_block", "n_rows")))),
    row_ci("T1-04", "First vignette AI ranking (OLS, CR2 errors)", t4_ai1, paste0("n = ", fmt_int(t1_root("T1-04", "first_vignette", "ai_rows")), " AI rows")),
    row_ci("T1-04", "First in situation block AI ranking", t4_aib, paste0("n = ", fmt_int(t1_root("T1-04", "first_in_block", "ai_rows")), " AI rows")),
    row_ci("T1-06", "Simple program minus AI (no respondent controls)", t6_cp, paste0("90% CI ", fmt_ci(t6_cp$ci90, 2L), "; ", .fmt_bench(t6_cp), "; observed n = ", fmt_int(t1_root("T1-06", "n_rows")))),
    row_ci("T1-06", "Male minus female name (M2, no controls)", t6_mf, paste0("90% CI ", fmt_ci(t6_mf$ci90, 2L), "; ", .fmt_bench(t6_mf), "; observed n = ", fmt_int(t1_root("T1-06", "ai_rows")))),
    row_ci("T1-06", "Pooled names minus serial (M2, no controls)", t6_ns, paste0("90% CI ", fmt_ci(t6_ns$ci90, 2L), "; ", .fmt_bench(t6_ns), "; observed n = ", fmt_int(t1_root("T1-06", "ai_rows")))),
    t7_rows,
    row_ci("T1-08", "M1 component: human minus AI (H)", t8_m1_c$ent_hum, "Signed component entering SC4 and SC6"),
    row_ci("T1-08", "M1 component: organisational ranking (R)", t8_m1_c$status_high, "Signed component entering SC6"),
    row_ci("T1-08", "M1 component: negative outcome (−O)", t8_m1_c$outcome_neg, "Negative sign flipped for O in SC4 and SC6"),
    row_ci("T1-08", "M1 component: bias (−B)", t8_m1_c$bias_yes, "Negative sign flipped for B in SC4 and SC6"),
    row_ci("T1-08", "M1 component: transparency (T)", t8_m1_c$transp_yes, "Signed component entering SC4 and SC6"),
    row_ci("T1-08", "M2 component: AI organisational ranking (R)", t8_m2_c$status_high, "Signed component entering SC5"),
    row_ci("T1-08", "M2 component: AI negative outcome (−O)", t8_m2_c$outcome_neg, "Negative sign flipped for O in SC5"),
    row_ci("T1-08", "M2 component: AI bias (−B)", t8_m2_c$bias_yes, "Negative sign flipped for B in SC5"),
    row_ci("T1-08", "M2 component: AI transparency (T)", t8_m2_c$transp_yes, "Signed component entering SC5"),
    row_ci("T1-08", "SC4 Bonferroni: human minus outcome (H − O)", t8_ho, paste0("3-gap Bonferroni 95% CI ", fmt_ci(t8_ho$bonferroni_ci, 2L))),
    row_ci("T1-08", "SC4 Bonferroni: human minus bias (H − B)", t8_hb, paste0("3-gap Bonferroni 95% CI ", fmt_ci(t8_hb$bonferroni_ci, 2L))),
    row_ci("T1-08", "SC4 Bonferroni: human minus twice transparency (H − 2T)", t8_ht, paste0("3-gap Bonferroni 95% CI ", fmt_ci(t8_ht$bonferroni_ci, 2L))),
    row_ci("T1-08", "SC5 Bonferroni: AI outcome minus ranking (O − R)", t8_or, paste0("3-gap Bonferroni 95% CI ", fmt_ci(t8_or$bonferroni_ci, 2L))),
    row_ci("T1-08", "SC5 Bonferroni: AI bias minus ranking (B − R)", t8_br, paste0("3-gap Bonferroni 95% CI ", fmt_ci(t8_br$bonferroni_ci, 2L))),
    row_ci("T1-08", "SC5 Bonferroni: AI transparency minus ranking (T − R)", t8_tr, paste0("3-gap Bonferroni 95% CI ", fmt_ci(t8_tr$bonferroni_ci, 2L))),
    row_ci("T1-08", "Combined performance sum (O + B + T)", t8_ps, "M1 pooled linear combination"),
    row_ci("T1-08", "Combined status sum (H + R)", t8_ss, "M1 pooled linear combination")
  )
}

tbl_t105_diagnostic <- function() {
  row_diag <- function(item, node, status_note) {
    data.frame(
      `Diagnostic quantity (T1-05, ineligible)` = item,
      `Estimate [95% CI]` = paste(fmt_num(node$estimate, 2L), fmt_ci(node$ci, 2L)),
      p = fmt_p_val(node$p),
      `Diagnostic status` = status_note,
      check.names = FALSE,
      stringsAsFactors = FALSE
    )
  }
  t5_agq <- t1_root("T1-05", "diagnostic_only", "primary", "ame")
  t5_lap <- t1_root("T1-05", "diagnostic_only", "laplace", "ame")
  t5_lat <- t1_root("T1-05", "diagnostic_only", "primary", "latent")
  rbind(
    row_diag("Ordinal AME on 1–7 rating scale (nAGQ = 10)", t5_agq,
             paste0("Ineligible: ", fmt_int(t1_clmm_failed_count("primary")), " of 10 slices exceeded 10⁻⁴ limit (max gradient ", fmt_sci(t1_clmm_max_grad("primary")), ")")),
    row_diag("Ordinal AME on 1–7 rating scale (Laplace, nAGQ = 1)", t5_lap,
             paste0("Ineligible: ", fmt_int(t1_clmm_failed_count("laplace")), " of 10 slices exceeded 10⁻⁴ limit (max gradient ", fmt_sci(t1_clmm_max_grad("laplace")), ")")),
    row_diag("Ordinal latent log-odds slope (nAGQ = 10)", t5_lat,
             "Latent logit scale; ineligible due to same quadrature gradient failure")
  )
}

tbl_t105_shares <- function() {
  sh_list <- t1_root("T1-05", "category_shares")
  mean_grp <- function(grp) {
    vapply(1:7, function(k) mean(vapply(sh_list, function(s) as.numeric(s[[grp]][[k]]), numeric(1))), numeric(1))
  }
  bot <- mean_grp("bottom")
  top <- mean_grp("top")
  data.frame(
    `Acceptability rating` = as.character(1:7),
    `Bottom-ranked AI (%)` = vapply(bot, fmt_pct, character(1), digits = 1L),
    `Top-ranked AI (%)` = vapply(top, fmt_pct, character(1), digits = 1L),
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
}

tbl_t2_detail <- function() {
  nat_t <- t2_val("T2-01", "native_inputs", "terms")
  rec_t <- t2_val("T2-01", "recode_inputs", "terms")
  nat_ms <- t2_val("T2-01", "native_inputs", "male_minus_serial")
  rec_ms <- t2_val("T2-01", "recode_inputs", "male_minus_serial")
  nat_raw <- t2_val("T2-01", "native_inputs", "targets")
  rec_raw <- t2_val("T2-01", "recode_inputs", "targets")
  fmt_term <- function(node) paste0(fmt_num(node$estimate, 4L), " ", fmt_ci(node$ci, 3L))
  data.frame(
    Target = c(
      "M1 human minus AI coefficient",
      "M1 simple program minus AI coefficient",
      "M1 male minus female name coefficient",
      "M1 serial number minus female name coefficient",
      "M2 AI organisational ranking coefficient",
      "M2 male minus female name coefficient",
      "M2 serial number minus female name coefficient",
      "M2 male name minus serial number contrast",
      "M2 male versus serial framing equality F-statistic",
      "M2 male versus serial framing equality p-value"
    ),
    Reported = c(
      orig_val("t3_m1_human_b"),
      orig_val("t3_m1_cp_b"),
      orig_val("t3_m1_male_b"),
      orig_val("t3_m1_functional_b"),
      orig_val("t3_m2_orgstatus_b"),
      orig_val("t3_m2_male_b"),
      orig_val("t3_m2_functional_b"),
      "—",
      orig_val("txt_p14_framing_eq_f"),
      orig_val("txt_p14_framing_eq_p")
    ),
    `Recode with native imputations [95% CI]` = c(
      fmt_term(nat_t$t3_m1_human),
      fmt_term(nat_t$t3_m1_cp),
      fmt_term(nat_t$t3_m1_male),
      fmt_term(nat_t$t3_m1_functional),
      fmt_term(nat_t$t3_m2_orgstatus),
      fmt_term(nat_t$t3_m2_male),
      fmt_term(nat_t$t3_m2_functional),
      fmt_term(nat_ms),
      fmt_num(nat_raw$txt_p14_framing_eq_f, 4L),
      fmt_num(nat_raw$txt_p14_framing_eq_p, 4L)
    ),
    `Recode with fresh imputations [95% CI]` = c(
      fmt_term(rec_t$t3_m1_human),
      fmt_term(rec_t$t3_m1_cp),
      fmt_term(rec_t$t3_m1_male),
      fmt_term(rec_t$t3_m1_functional),
      fmt_term(rec_t$t3_m2_orgstatus),
      fmt_term(rec_t$t3_m2_male),
      fmt_term(rec_t$t3_m2_functional),
      fmt_term(rec_ms),
      fmt_num(rec_raw$txt_p14_framing_eq_f, 4L),
      fmt_num(rec_raw$txt_p14_framing_eq_p, 4L)
    ),
    check.names = FALSE,
    stringsAsFactors = FALSE
  )
}

tbl_models_status <- function() {
  stages <- .b()$state$stages
  log_events <- .study_extra$prov_log
  role_stage <- function(role) {
    if (identical(role, "coordinator")) return("S1–S7")
    if (grepl("^reviscope-", role)) return("S2")
    m <- regmatches(role, regexpr("^[0-9]+", role))
    if (length(m) == 1L && nzchar(m)) paste0("S", m) else "—"
  }
  role_status <- function(role) {
    st <- role_stage(role)
    if (identical(role, "coordinator")) {
      done <- names(Filter(function(s) identical(s$status, "completed"), stages))
      act <- names(Filter(function(s) identical(s$status, "in_progress"), stages))
      return(paste0("Active (", paste(done, collapse = ", "), " completed",
                    if (length(act)) paste0("; ", paste(act, collapse = ", "), " in progress") else "", ")"))
    }
    if (grepl("^reviscope-", role)) {
      return(paste0("Completed (", reviscope_info("status"), ")"))
    }
    if (!is.null(stages[[st]]) && identical(stages[[st]]$status, "completed")) {
      return("Completed")
    }
    hits <- Filter(function(e) !is.null(e$role) && (identical(e$role, role) || startsWith(e$role, paste0(role, "-"))), log_events)
    if (!length(hits)) return("Scheduled (not yet executed)")
    decs <- vapply(hits, function(e) if (is.null(e$decision)) "" else as.character(e$decision), character(1))
    if (any(grepl("^completed\\b|blinding_audit=pass|LOCK: PASS", decs, ignore.case = TRUE))) {
      return("Completed")
    }
    "In progress at rendering"
  }
  .rows(.b()$state$models, function(x, n) {
    contrib <- unname(.credit_map[n])
    if (is.na(contrib)) contrib <- paste("Pipeline role:", n)
    list(
      Role = n,
      Stage = role_stage(n),
      Status = role_status(n),
      Provider = x$provider,
      Model = x$model,
      Effort = paste(unlist(x$options), collapse = ", "),
      `CRediT contribution` = contrib
    )
  }, "None recorded")
}

tbl_external_candidates <- function() {
  cands <- reviscope_info("candidates")
  findings <- reviscope_info("audit", "findings")
  dispositions <- c(
    `X-01` = "Untestable design limit (carried in C4 unresolved threats)",
    `X-02` = "Testable ordering covered by T1-08; range dependence carried as scope limit",
    `X-03` = "Untestable design limit (carried as scope limit)",
    `X-04` = "Covered by T1-04 (first vignette and first-in-block contrasts)",
    `X-05` = "Untestable design limit (carried in C3 unresolved threats)",
    `X-06` = "Untestable design limit (carried as scope limit)",
    `X-07` = "Not adopted as check; supported agent-by-framing contrasts reported in T1-03",
    `X-08` = "Covered by T1-02; omnibus power figures verified and reported",
    `X-09` = "Untestable design limit (carried in C1 unresolved threats)",
    `X-10` = "Recorded as scope note for T1-03 and T1-08; no focal claim rests on bias slope"
  )
  topics <- c(
    `X-01` = "Perceived gender/human-likeness of single name cues and Figure 1 pronoun mismatch",
    `X-02` = "Range-dependence of status versus performance importance comparisons",
    `X-03` = "Hypothetical ratings do not measure downstream standards or resource accumulation",
    `X-04` = "Order and same-situation carryover beyond linear vignette-position terms",
    `X-05` = "Similar ratings do not prove equal status value or shared category for AI vs. program",
    `X-06` = "Single deployment-acceptability item does not measure agent moral standing",
    `X-07` = "Cross-agent framing consistency asserted without interaction tests",
    `X-08` = "Generic regression power statement does not establish single-contrast sensitivity",
    `X-09` = "Supervision clause bundled with artificial agents; supervised AI untested",
    `X-10` = "Situation-specific operationalisation of bias across vignettes"
  )
  do.call(rbind, lapply(names(cands), function(id) {
    fkey <- cands[[id]]
    cls <- .words(findings[[fkey]]$classification)
    data.frame(
      ID = id,
      Topic = unname(topics[id]),
      `Blinding status` = cls,
      Disposition = unname(dispositions[id]),
      check.names = FALSE,
      stringsAsFactors = FALSE
    )
  }))
}

tbl_tier2_clean <- function() {
  df <- tbl_tier2()
  df$Trigger <- vapply(df$Trigger, .code_snake, character(1))
  df$Finding <- vapply(df$Finding, .code_snake, character(1))
  df
}

tbl_origin_clean <- function() {
  df <- tbl_origin()
  df$Blinding <- vapply(df$Blinding, .code_snake, character(1))
  df
}
