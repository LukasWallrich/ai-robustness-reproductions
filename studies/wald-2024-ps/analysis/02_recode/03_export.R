#!/usr/bin/env Rscript
# Combine Study 1 and Study 2 recode outputs, validate against intake/targets.yaml,
# and write results/repro_recode.json per rubrics/result_contract.md Section 2.

suppressPackageStartupMessages({
  library(yaml)
  library(jsonlite)
})

dir.create("results", recursive = TRUE, showWarnings = FALSE)

targets_yaml <- yaml::read_yaml("intake/targets.yaml")
target_ids <- names(targets_yaml$values)

res_s1 <- readRDS("analysis/02_recode/checkpoints/study1_results.rds")
res_s2 <- readRDS("analysis/02_recode/checkpoints/study2_results.rds")

all_values <- c(res_s1$values, res_s2$values)

# Check for duplicate keys
if (any(duplicated(names(all_values)))) {
  stop("Duplicate target IDs detected: ", paste(names(all_values)[duplicated(names(all_values))], collapse = ", "))
}

# Verify exact 1-to-1 match with intake/targets.yaml
missing_ids <- setdiff(target_ids, names(all_values))
extra_ids   <- setdiff(names(all_values), target_ids)

if (length(missing_ids) > 0L) {
  stop("Missing targets in recode output: ", paste(missing_ids, collapse = ", "))
}
if (length(extra_ids) > 0L) {
  stop("Extra targets not in intake/targets.yaml: ", paste(extra_ids, collapse = ", "))
}

# Order values to match intake/targets.yaml exactly
ordered_values <- all_values[target_ids]

# Validate every value is finite numeric (no NaN, Inf, NA, or character strings)
for (tid in target_ids) {
  entry <- ordered_values[[tid]]
  v <- entry$value
  if (is.null(v)) {
    if (is.null(entry$cause_code) || is.null(entry$cause)) {
      stop("Null value for ", tid, " missing cause_code or cause")
    }
  } else {
    if (!is.numeric(v) || length(v) != 1L || !is.finite(v)) {
      stop("Non-finite or non-scalar numeric value for target ", tid)
    }
  }
  if (identical(entry$method, "bootstrap")) {
    if (is.null(entry$mcse) || !is.finite(entry$mcse)) {
      stop("Bootstrap target ", tid, " missing finite mcse")
    }
    if (is.null(entry$diagnostics) || !is.logical(entry$diagnostics$converged)) {
      stop("Bootstrap target ", tid, " missing diagnostics$converged")
    }
  }
}

pkgs <- c("sandwich", "lmtest", "car", "emmeans", "effsize", "psych", "lavaan", "readr", "yaml", "jsonlite")
pkg_versions <- setNames(
  lapply(pkgs, function(p) as.character(packageVersion(p))),
  pkgs
)

output_obj <- list(
  values = ordered_values,
  row_flow = c(res_s1$row_flow, res_s2$row_flow),
  warnings = as.list(c(res_s1$warnings, res_s2$warnings)),
  environment = list(
    r_version = as.character(getRversion()),
    platform = R.version$platform,
    seed_study2_mediation = 20260401L,
    packages = pkg_versions
  )
)

json_txt <- jsonlite::toJSON(output_obj, auto_unbox = TRUE, digits = NA, pretty = TRUE, null = "null")
writeLines(json_txt, "results/repro_recode.json")

cat("Validated and exported", length(ordered_values), "targets to results/repro_recode.json\n")
