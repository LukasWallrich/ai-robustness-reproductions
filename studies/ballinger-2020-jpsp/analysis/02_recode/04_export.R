# Assemble and validate results/repro_recode.json against intake/targets.yaml

suppressPackageStartupMessages({
  library(yaml)
  library(jsonlite)
})

source("analysis/02_recode/helpers.R")

targets_yaml <- read_yaml("intake/targets.yaml")$values
target_ids <- names(targets_yaml)

r1 <- readRDS(file.path(CHECKPOINT_DIR, "study1_results.rds"))
r2 <- readRDS(file.path(CHECKPOINT_DIR, "experiments_results.rds"))
r3 <- readRDS(file.path(CHECKPOINT_DIR, "meta_results.rds"))

all_vals <- c(r1$values, r2$values, r3$values)
all_row_flow <- c(r1$row_flow, r2$row_flow, r3$row_flow)
all_warnings <- c(r1$warnings, r2$warnings, r3$warnings)

# Verify exact 1-to-1 match with intake/targets.yaml
missing_ids <- setdiff(target_ids, names(all_vals))
extra_ids   <- setdiff(names(all_vals), target_ids)
if (length(missing_ids) > 0) {
  stop("Missing target IDs: ", paste(missing_ids, collapse = ", "))
}
if (length(extra_ids) > 0) {
  stop("Unexpected extra target IDs: ", paste(extra_ids, collapse = ", "))
}

# Reorder to match intake/targets.yaml exactly and validate finiteness / diagnostics
ordered_vals <- list()
n_non_conv <- 0L
for (id in target_ids) {
  entry <- all_vals[[id]]
  if (is.null(entry$value) || !is.numeric(entry$value) || !is.finite(entry$value)) {
    stop("Invalid or non-finite value for target ", id)
  }
  if (entry$method %in% c("mcmc", "bridge_sampling", "bayes_factor")) {
    if (is.null(entry$mcse) || !is.numeric(entry$mcse) || !is.finite(entry$mcse)) {
      stop("Missing or non-finite mcse for stochastic target ", id)
    }
    if (is.null(entry$diagnostics) || !isTRUE(entry$diagnostics$converged)) {
      n_non_conv <- n_non_conv + 1L
      all_warnings <- c(all_warnings, list(paste0("Non-converged diagnostics on target: ", id)))
    }
  }
  ordered_vals[[id]] <- entry
}

env_info <- list(
  r_version = R.version.string,
  platform = R.version$platform,
  base_seed = BASE_SEED,
  packages = list(
    brms = as.character(packageVersion("brms")),
    rstan = as.character(packageVersion("rstan")),
    bridgesampling = as.character(packageVersion("bridgesampling")),
    posterior = as.character(packageVersion("posterior")),
    coda = as.character(packageVersion("coda")),
    emmeans = as.character(packageVersion("emmeans")),
    lsr = as.character(packageVersion("lsr")),
    haven = as.character(packageVersion("haven")),
    readxl = as.character(packageVersion("readxl")),
    readr = as.character(packageVersion("readr")),
    dplyr = as.character(packageVersion("dplyr"))
  )
)

out_obj <- list(
  values = ordered_vals,
  row_flow = all_row_flow,
  warnings = all_warnings,
  environment = env_info
)

dir.create("results", recursive = TRUE, showWarnings = FALSE)
write_json(out_obj, "results/repro_recode.json", auto_unbox = TRUE, digits = NA, pretty = TRUE, na = "null")
message("[Export] Wrote ", length(ordered_vals), " targets to results/repro_recode.json (non-converged count = ", n_non_conv, ").")
