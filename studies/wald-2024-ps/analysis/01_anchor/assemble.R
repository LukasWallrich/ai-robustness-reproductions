parts <- lapply(c("Study 1", "Study 2"), function(study) {
  path <- file.path(work, study, "result.rds")
  if (file.exists(path)) readRDS(path) else list(error = "Notebook or exporter terminated before saving.")
})
values <- c(parts[[1]]$values, parts[[2]]$values)
stopifnot(!anyDuplicated(names(values)), all(names(values) %in% names(targets)))
for (id in setdiff(names(targets), names(values))) {
  part <- if (grepl("^(s2|ta3)", id)) 2L else 1L
  cause <- parts[[part]]$error
  if (is.null(cause)) cause <- "Native anchor extraction is unfinished for this target."
  values[[id]] <- list(value = NULL, cause_code = "pending", cause = cause)
}
source(file.path(anchor, "figure3.R"), local = TRUE)
stata_figure3 <- translated_figure3 <- NULL
if (identical(Sys.getenv("WALD_FIGURE3_MODE"), "r")) {
  translated_figure3 <- translate_figure3(file.path(root, "data/raw/gender_study1_cleaned_data.dta"),
                                         file.path(work, "figure3.pdf"))
  figure3 <- translated_figure3$summary
  figure3_source <- "R translation of study1_marginsplot_stata_code.do"
  stata_status <- "Stata executable unavailable. Figure 3 completed via the R translation."
} else {
  statalog <- readLines(file.path(anchor, "stata_run.log"), warn = FALSE)
  stata_failed <- !length(statalog) || any(grepl("^r\\([0-9]+\\);", trimws(statalog)))
  stata_figure3 <- if (!stata_failed) read_stata_margins(statalog) else NULL
  figure3 <- stata_figure3
  figure3_source <- "Native Stata margins log"
  stata_status <- if (is.null(stata_figure3)) {
    "pending: original margins table could not be extracted from stata_run.log"
  } else {
    "completed: see stata_run.log"
  }
}
if (!is.null(figure3)) {
  for (id in names(figure3$target_years)) {
    year <- figure3$target_years[[id]]
    values[[id]] <- if (is.finite(year)) {
      list(value = year, source = figure3_source)
    } else {
      list(value = NULL, cause_code = "nonidentified",
           cause = "No interval-overlap or point-estimate crossover boundary on the plotted grid.")
    }
  }
}
warnings <- c(parts[[1]]$warnings, parts[[2]]$warnings,
  "Figure 3 uses interval overlap as the paper's graphical criterion, without a direct contrast test.",
  if (startsWith(stata_status, "pending")) stata_status)
result <- list(
  anchor_mode = "native", original_lang = "r",
  values = values[names(targets)],
  row_flow = list(study1 = parts[[1]]$row_flow, study2 = parts[[2]]$row_flow),
  warnings = as.list(unique(warnings)),
  diagnostics = list(study1 = parts[[1]]$diagnostics, study2 = parts[[2]]$diagnostics,
    notebook_errors = list(study1 = parts[[1]]$error, study2 = parts[[2]]$error),
    figure3_stata = stata_status, figure3_native_output = stata_figure3,
    figure3_translated_output = translated_figure3),
  seeds = list(study2 = parts[[2]]$seed, rng_kind = parts[[2]]$rng),
  environment = list(runtime = R.version.string, platform = R.version$platform,
    package_versions = list(study1 = parts[[1]]$packages, study2 = parts[[2]]$packages))
)
destination <- file.path(root, "results/repro_anchor.json")
temporary <- tempfile(".anchor-", dirname(destination))
jsonlite::write_json(result, temporary, auto_unbox = TRUE, digits = 17, pretty = TRUE, null = "null")
stopifnot(file.rename(temporary, destination))
n_pending <- sum(vapply(values, function(row) identical(row$cause_code, "pending"), logical(1)))
cat(length(values) - n_pending, "of", length(values), "target rows exported;", n_pending, "pending.\n")
