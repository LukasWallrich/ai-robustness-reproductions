anchor <- "analysis/01_anchor"
targets <- yaml::read_yaml("intake/targets.yaml")$values
values <- lapply(targets, function(target) list(value = NA_real_, cause_code = "pending",
               cause = "The registered source expression or analysis has not completed."))
result <- list(anchor_mode = "native", original_lang = "r", values = values,
               row_flow = list(), warnings = list(), environment = list(
                 R = as.character(getRversion()), platform = R.version$platform,
                 packages = as.list(vapply(c("brms", "rstan", "StanHeaders", "bridgesampling",
                   "posterior", "lme4", "haven", "readxl", "emmeans", "psych", "effsize"),
                   function(x) as.character(packageVersion(x)), ""))),
               seeds = list(bridge_base = 20261209L))
# A deterministic checkpoint can refresh counts or descriptives while fits are running.
for (file in sort(Sys.glob(file.path(anchor, "checkpoints", "result-*.rds")), decreasing = TRUE)) {
  part <- readRDS(file)
  stopifnot(all(names(part$values) %in% names(targets)))
  result$values[names(part$values)] <- part$values
  for (key in c("row_flow", "warnings")) {
    result[[key]] <- c(result[[key]], part[[key]])
  }
  result$seeds[names(part$seeds)] <- part$seeds
}
result$row_flow <- unique(result$row_flow)
result$warnings <- unique(result$warnings)
output <- "results/repro_anchor.json"
tmp <- tempfile(tmpdir = dirname(output))
jsonlite::write_json(result, tmp, auto_unbox = TRUE, pretty = TRUE, digits = I(17), na = "null")
stopifnot(file.rename(tmp, output))
