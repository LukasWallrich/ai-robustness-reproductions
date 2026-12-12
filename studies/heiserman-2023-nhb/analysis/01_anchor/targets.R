# Target extraction supplements the released commands with explicit counts and
# the composite t test described in SI Table 25.
values <- list()
row <- function(id, value, line = NULL, method = "closed_form", diagnostics = NULL) {
  stopifnot(!id %in% names(values))
  if (length(value) == 1L && is.finite(value)) {
    values[[id]] <<- c(list(value = unname(value), method = method),
                       if (!is.null(line)) list(source_line = line),
                       if (!is.null(diagnostics)) list(diagnostics = diagnostics))
  } else {
    values[[id]] <<- list(value = NULL, cause_code = "pending",
                         cause = "The mapped source command did not return a finite result.")
  }
}

unavailable <- function(id, code, cause) {
  stopifnot(!id %in% names(values))
  values[[id]] <<- list(value = NULL, cause_code = code, cause = cause)
}

at_line <- function(n) commands[[as.character(n)]]
coef_at <- function(n, parameter) at_line(n)$coefficients[[parameter]]
extract <- function(prefix, estimate, fields, line, method = "closed_form", diagnostics = NULL) {
  for (i in seq_along(fields)) {
    key <- if (is.null(names(fields))) fields[i] else names(fields)[i]
    row(paste0(prefix, key), estimate[[fields[i]]], line, method, diagnostics)
  }
}

for (contrast in names(meta)) {
  extract(paste0("p4_meta_", contrast, "_"), meta[[contrast]]$pooled,
          c("d", "p", "ci_lo", "ci_hi"), 15)
}
row("fig2_meta_adv_p", meta$adv_ctrl$pooled$p, 15)
row("fig2_meta_dis_p", meta$dis_ctrl$pooled$p, 15)
row("p5_disc_dis_d_approx", abs(meta$dis_ctrl$pooled$d), 15)
row("p5_disc_adv_d_approx", abs(meta$adv_ctrl$pooled$d), 15)

effort_lines <- c(136, 139, 161, 164, 167)
for (i in 1:5) {
  line <- effort_lines[i]
  row(sprintf("fig2_s%d_adv_p", i), coef_at(line, "factor(cond)2")$p, line)
  row(sprintf("fig2_s%d_dis_p", i), coef_at(line, "factor(cond)3")$p, line)
  row(sprintf("fig2_s%d_n", i), at_line(line)$flow$fitted$n, line)
  row(sprintf("tab1_s%d_n_total", i), sum(workers$study == i, na.rm = TRUE))
  row(sprintf("tab1_s%d_n_analytic", i), at_line(line)$flow$fitted$n, line)
}
worker_analytic_n <- sum(meta$adv_ctrl$inputs$n1 + meta$dis_ctrl$inputs$n1 + meta$adv_ctrl$inputs$n2)
row("p1_n_total_s1_5", nrow(workers))
for (id in c("p2_n_analytic_s1_5", "p4_n_analytic_s1_5", "fig2_meta_n")) row(id, worker_analytic_n, 15)
row("fig1_s2_n", at_line(7)$flow$fitted$n, 7)
row("fig1_s35_n", at_line(8)$flow$fitted$n, 8)

for (study in c("2", "35")) {
  line <- if (study == "2") 10 else 11
  method <- if (study == "2") "closed_form" else "optimizer"
  diagnostics <- at_line(line)$diagnostics
  prefix <- paste0("p3_s", study, "_slope_")
  row(paste0(prefix, "ctrl_mean"), coef_at(line, "(Intercept)")$b, line, method, diagnostics)
  for (j in 2:3) {
    arm <- c("adv", "dis")[j - 1L]
    estimate <- coef_at(line, paste0("factor(cond)", j))
    estimate$df <- if (line == 10) estimate$df else at_line(12)$df
    fields <- c("df", "p", "b", "ci_lo", "ci_hi")
    if (study == "35" && arm == "adv") fields <- c(fields, "se")
    extract(paste0(prefix, arm, "_"), estimate, fields, line, method, diagnostics)
  }
}

for (study in c("2", "35")) {
  line <- if (study == "2") 17 else 18
  estimate <- coef_at(line, "z_performance_slope")
  if (line == 18) estimate$df <- at_line(19)$df
  extract(paste0("p4_med_s", study, "_slope_"), estimate,
          c(df = "df", p = "p", beta = "b", ci_lo = "ci_lo", ci_hi = "ci_hi"),
          line, if (line == 17) "closed_form" else "optimizer", at_line(line)$diagnostics)
}
for (j in 2:3) {
  arm <- c("adv", "dis")[j - 1L]
  estimate <- at_line(271)$estimates[[paste0("factor(cond)", j)]]
  row(paste0("p4_med_", arm, "_pct"), estimate$pct_reduced, 271)
  for (model in c("reduced", "full", "diff")) {
    extract(paste0("stab15_log_", arm, "_", model, "_"), estimate[[model]],
            if (model == "diff") c("b", "se", "p") else c("b", "se"), 271)
    if (model != "diff") row(paste0("fig3_", arm, "_", model, "_p"), estimate[[model]]$p, 271)
  }
}
row("fig3_n", at_line(271)$flow$fitted$n, 271)

manager_lines <- c(warmth = 31, competence = 32, workwith = 33, promote = 34, hire = 35)
for (item in names(manager_lines)) {
  line <- manager_lines[[item]]
  extract(paste0("p5_s6_", item, "_"), at_line(line), c("df", "p", "b", "ci_lo", "ci_hi"), line)
}
row("fig4_warmth_p", at_line(31)$p, 31)
row("fig4_competence_p", at_line(32)$p, 32)
manager_composite <- one_sample(managers, "work_outcome_cent")
row("fig4_workoutcomes_p", manager_composite$p)
row("stab25_workoutcomes_mean", manager_composite$b)
row("stab25_workoutcomes_se", manager_composite$se)
for (id in c("tab1_s6_n_analytic", "p8_s6_n_analytic", "fig4_n")) row(id, nrow(managers))
for (id in c("tab1_s6_n_total", "p8_s6_n_total", "p1_n_managers")) {
  unavailable(id, "external_record",
              "The Study 6 release contains retained managers only. The recruitment and exclusion record is absent (intake/rights.md, Scope & availability boundary).")
}
# Reconstruct the stated basis of the stimulus from the Study 4 analytic
# raw-attempt regression. The fielded stimulus text is a separate record.
s4 <- at_line(201)
s4_adv <- s4$coefficients[["(Intercept)"]]$b + s4$coefficients[["factor(cond)2"]]$b
s4_dis <- s4$coefficients[["(Intercept)"]]$b + s4$coefficients[["factor(cond)3"]]$b
stimulus <- 100 * (s4_adv / s4_dis - 1)
for (id in c("p5_s6_stim_pct", "p8_s6_stim_pct")) row(id, stimulus, 201)

row_flow <- lapply(1:5, function(study_id) {
  d <- workers[which(workers$study == study_id), , drop = FALSE]
  eligible <- which(d$sample == 1)
  list(study = study_id, released = nrow(d), flagged_analytic = length(eligible),
       flagged_excluded = sum(d$sample == 0, na.rm = TRUE),
       missing_condition_among_flagged = sum(is.na(d$cond[eligible])),
       figure_2 = at_line(effort_lines[study_id])$flow$fitted$n)
})
row_flow[[6]] <- list(study = 6, released = nrow(managers), analytic = nrow(managers),
                      recruited = NULL, cause_code = "external_record")

target_file <- readLines("intake/targets.yaml")
target_ids <- sub("^  ([[:alnum:]_]+):.*$", "\\1", grep("^  [[:alnum:]_]+:$", target_file, value = TRUE))
stopifnot(!anyDuplicated(target_ids), setequal(target_ids, names(values)))

source(file.path(anchor_dir, "scoring_checks.R"))

result <- list(
  anchor_mode = "translated", original_lang = "stata", values = values[target_ids],
  row_flow = row_flow, warnings = warnings_seen, seeds = list(used = FALSE),
  environment = list(R = engine, packages = versions, platform = R.version$platform,
                     blas = unname(extSoftVersion()[["BLAS"]]), lapack = La_version()),
  diagnostics = list(workbook_cache_max_abs_difference = cache_error,
                     stimulus_study4_raw_attempt_means = list(adv = s4_adv, dis = s4_dis,
                                                              relative_percent = stimulus),
                     manager_composite = manager_composite, scoring = scoring_checks),
  workbook = workbook, meta_from_workers = meta, command_results = commands
)
dir.create("results", showWarnings = FALSE)
# digits = 17 round-trips binary64 values as JSON numbers.
jsonlite::write_json(result, "results/repro_anchor.json", auto_unbox = TRUE, pretty = TRUE,
                     digits = 17, null = "null", na = "null", dataframe = "rows")
cat("Exported", length(values), "targets to results/repro_anchor.json\n")
