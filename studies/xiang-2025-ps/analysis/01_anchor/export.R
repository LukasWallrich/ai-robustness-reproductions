# Source the native scripts in separate R processes with their original working directory.
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 2L)
script <- args[[1L]]
root <- args[[2L]]

warning_log <- local({
  recorded <- list()
  withCallingHandlers(
    source(script, local = .GlobalEnv, print.eval = TRUE),
    warning = function(condition) {
      recorded[[length(recorded) + 1L]] <<- list(
        script = script, message = conditionMessage(condition)
      )
    }
  )
  recorded
})

if (script == "plot_figures.R") {
  saveRDS(warning_log, "../plot_warnings.rds")
  quit(save = "no")
}

# All calculations below describe or extract completed upstream analyses.
values <- list()
diagnostics <- list()
add_value <- function(id, value, ...) {
  stopifnot(is.null(values[[id]]), length(value) == 1L, is.finite(value))
  values[[id]] <<- list(value = unname(value), ...)
}
add_unavailable <- function(id, cause, ...) {
  stopifnot(is.null(values[[id]]))
  values[[id]] <<- list(value = NA_real_, cause_code = "external_record", cause = cause, ...)
}

add_bayes <- function(id, bf, chain, threshold = FALSE) {
  evidence <- BayesFactor::extractBF(bf)
  # BayesFactor integrates these t-test BFs numerically. No MC draws enter the
  # integration itself. The threshold-model inputs are one seeded realisation.
  add_value(paste0(id, "_bf10"), evidence$bf, method = "bayes_factor", mcse = 0,
            diagnostics = list(converged = is.finite(evidence$error),
                               relative_integration_error = evidence$error,
                               conditional_on_threshold_tie_draw = threshold))

  draws <- as.matrix(chain)[, "delta"]
  quantiles <- summary(chain)$quantiles["delta", c("50%", "2.5%", "97.5%")]
  mcse <- posterior::mcse_quantile(draws, probs = c(0.5, 0.025, 0.975))
  rhat <- posterior::rhat(draws)
  bulk <- posterior::ess_bulk(draws)
  tail <- posterior::ess_tail(draws)
  quality <- list(converged = rhat <= 1.01 && min(bulk, tail) >= 400,
                  chains = 1L, draws = length(draws), rhat = rhat,
                  ess_bulk = bulk, ess_tail = tail, divergences = 0L,
                  divergences_applicable = FALSE,
                  conditional_on_threshold_tie_draw = threshold)
  for (i in seq_along(quantiles)) {
    suffix <- c("_delta", "_delta_lo", "_delta_hi")[[i]]
    add_value(paste0(id, suffix), quantiles[[i]], method = "mcmc",
              mcse = unname(mcse[[i]]), diagnostics = quality)
  }
}

add_wilcoxon <- function(id, test, z, r) {
  add_value(paste0(id, "_wsr_z"), z)
  add_value(paste0(id, "_wsr_p"), test$p.value)
  add_value(paste0(id, "_wsr_r"), r)
  diagnostics[[id]] <<- list(
    statistic = unname(test$statistic),
    statistic_name = names(test$statistic),
    method = test$method
  )
}

row_record <- function(id, input, selected, analysed, subjects, stage) {
  list(id = id, input_trials = input, selected_trials = selected,
       analysis_rows = analysed, participants = subjects, stage = stage)
}

row_flow <- list()
cells <- list(e1a = c("prob_50", "probability", "50"),
              e1b = c("point_50", "point", "50"),
              e2a60 = c("prob_60", "probability", "60"),
              e2a40 = c("prob_40", "probability", "40"),
              e2b60 = c("point_60", "point", "60"),
              e2b40 = c("point_40", "point", "40"),
              e3 = c("rh_replication", "probability", "50"))
rh_raw <- read.csv("../Data/RH_replication_dat.csv", stringsAsFactors = TRUE)
for (id in names(cells)) {
  cell <- cells[[id]]
  key <- cell[[1L]]
  normality <- get(paste0(key, "_normality_test"))
  add_value(paste0(id, "_lillie_d"), normality$statistic)
  add_value(paste0(id, "_lillie_p"), normality$p.value)
  add_wilcoxon(id, get(paste0(key, "_rank_sum_test")),
               get(paste0(key, "_Z")), get(paste0(key, "_r")))
  add_bayes(id, get(paste0(key, "_bf")), get(paste0(key, "_chains")))

  if (id == "e3") {
    input <- rh_raw
    selected <- rh_raw
    aggregated <- rh_replication
  } else {
    input <- dat
    selected <- dat[dat$response == cell[[2L]] & dat$ground_truth == cell[[3L]], ]
    aggregated <- get(paste0("dat_", key))
  }
  flow <- row_record(id, nrow(input), nrow(selected), nrow(aggregated),
                     length(unique(aggregated$subject)), "mean by subject and ground_truth")
  flow$missing_aggregated_repetition <- sum(is.na(aggregated$repetition))
  flow$at_signed_rank_null <- sum(aggregated$repetition == as.numeric(cell[[3L]]), na.rm = TRUE)
  row_flow[[length(row_flow) + 1L]] <- flow
}

add_value("e2a60_mean", prob_60_mean)
add_value("e2a60_median", prob_60_median)
add_value("e2a40_mean", prob_40_mean)
add_value("e2a40_median", prob_40_median)

threshold_cells <- c(thr1 = 50, thr2_60 = 60, thr2_40 = 40)
for (id in names(threshold_cells)) {
  gt <- threshold_cells[[id]]
  key <- paste0("thresholding_ground_truth_", gt)
  add_bayes(id, get(paste0(key, "_bf")), get(paste0(key, "_chains")), threshold = TRUE)
  model_trials <- dat[dat$response == "probability" & dat$ground_truth == gt, ]
  model_groups <- thresholding_prediction[thresholding_prediction$ground_truth == gt, ]
  observed_groups <- get(paste0("dat_point_", gt))
  flow <- row_record(id, nrow(dat), nrow(model_trials), nrow(model_groups),
                     length(unique(model_groups$subject)), "threshold trial predictions averaged by subject and ground_truth")
  flow$observed_point_participants <- nrow(observed_groups)
  flow$ties_randomised <- sum(model_trials$repetition == model_trials$ground_truth)
  row_flow[[length(row_flow) + 1L]] <- flow
}

add_wilcoxon("e3vs1a", RHsequence_IID_two_sample_wilcox, RHsequence_IID_Z, RHsequence_IID_r)
diagnostics$e3vs1a$group_participants <- list(e3 = nrow(rh_replication), e1a = nrow(dat_prob_50))
# The upstream script rounds only in its display string.
add_value("e3_pct_below40", length(which(rh_replication$repetition < 40)) /
            length(rh_replication$repetition) * 100)

all_trials <- rbind(dat, rh_raw)
counts <- table(unique(all_trials[c("experiment", "subject")])$experiment)
common_count <- function(experiments) {
  n <- unname(counts[experiments])
  stopifnot(length(unique(n)) == 1L)
  n[[1L]]
}
add_value("n_total_abstract", sum(counts))
add_value("n_e1_intro", sum(counts[c("Exp1a", "Exp1b")]))
add_value("n_e2_intro", sum(counts[c("Exp2a", "Exp2b")]))
add_value("n_per_exp_intro_p3", common_count(c("Exp1a", "Exp1b")))
add_value("n_e1_results", common_count(c("Exp1a", "Exp1b")))

recruitment_cause <- paste(
  "The release contains completed trial records.",
  "The recruitment and enrolment records needed to verify the recruited count are unavailable (intake/rights.md)."
)
add_unavailable("n_e1_method", recruitment_cause,
                participants_in_release = as.list(counts[c("Exp1a", "Exp1b")]))
add_unavailable("n_e2_method", recruitment_cause,
                participants_in_release = as.list(counts[c("Exp2a", "Exp2b")]))
add_unavailable("n_e3_method", recruitment_cause,
                participants_in_release = as.list(counts["Exp3"]))

for (experiment_id in names(counts)) {
  trials <- all_trials[all_trials$experiment == experiment_id, ]
  trials_per_subject <- table(trials$subject)
  flow <- row_record(experiment_id, nrow(trials), nrow(trials), nrow(trials),
                     unname(counts[[experiment_id]]), "released trial rows before condition filtering")
  flow$min_trials_per_participant <- min(trials_per_subject)
  flow$max_trials_per_participant <- max(trials_per_subject)
  flow$duplicate_trial_keys <- sum(duplicated(trials[c("subject", "trial")]))
  row_flow[[length(row_flow) + 1L]] <- flow
}

rh_source <- read.csv("../Data/RH2023_study2A.csv", stringsAsFactors = TRUE)
row_flow[[length(row_flow) + 1L]] <- row_record(
  "rh2023_bingo", nrow(rh_source), nrow(rh_2023_dat), nrow(rh_2023_dat),
  length(unique(rh_2023_dat$subject)), "bingo trial rows for the upstream Lilliefors test"
)
diagnostics$rh2023_bingo <- list(d = unname(rh_2023_normality_test$statistic),
                                p = rh_2023_normality_test$p.value)

model_diagnostics <- function(model) {
  draws <- posterior::as_draws_array(model)
  draws_summary <- posterior::summarise_draws(draws, "rhat", "ess_bulk", "ess_tail")
  sampler <- brms::nuts_params(model)
  model_nuts <- split(sampler$Value, sampler$Parameter)
  divergences <- sum(model_nuts$divergent__)
  max_rhat <- max(draws_summary$rhat, na.rm = TRUE)
  min_bulk <- min(draws_summary$ess_bulk, na.rm = TRUE)
  min_tail <- min(draws_summary$ess_tail, na.rm = TRUE)
  list(chains = posterior::nchains(draws), draws = posterior::ndraws(draws),
       max_rhat = max_rhat, min_ess_bulk = min_bulk, min_ess_tail = min_tail,
       divergences = divergences, max_treedepth_observed = max(model_nuts$treedepth__),
       converged = max_rhat <= 1.01 && min(min_bulk, min_tail) >= 400 && divergences == 0,
       parameters = as.data.frame(draws_summary))
}
models <- list(exp1_mdl = exp1_mdl, exp3_mdl = exp3_mdl)
diagnostics$mixed_models <- lapply(models, model_diagnostics)
for (id in names(models)) {
  model_data <- models[[id]]$data
  selected <- if (id == "exp1_mdl") dat[dat$response == "point" & dat$ground_truth == 50, ] else rh_raw
  row_flow[[length(row_flow) + 1L]] <- row_record(
    id, if (id == "exp1_mdl") nrow(dat) else nrow(rh_raw), nrow(selected),
    nrow(model_data), length(unique(model_data$subject)), "mean by subject and streak"
  )
}

targets <- names(yaml::read_yaml(file.path(root, "intake/targets.yaml"))$values)
stopifnot(setequal(names(values), targets))

lock <- jsonlite::fromJSON(file.path(root, "env/renv.lock"))
locked_packages <- vapply(lock$Packages, function(package) package$Version, character(1))
installed <- utils::installed.packages()
stopifnot(identical(as.character(getRversion()), lock$R$Version),
          all(names(locked_packages) %in% rownames(installed)),
          identical(unname(installed[names(locked_packages), "Version"]), unname(locked_packages)))

output <- list(
  anchor_mode = "native",
  original_lang = "r",
  values = values[targets],
  row_flow = row_flow,
  warnings = c(warning_log, readRDS("../plot_warnings.rds")),
  diagnostics = diagnostics,
  seeds = list(statistical_analysis = 246L, threshold_ties = "Inherited from the statistical analysis stream",
               exp1_mdl = 1L, exp3_mdl = 1L, plot_figures = 246L, plot_supplement_reset = 246L),
  environment = list(r = as.character(getRversion()), platform = R.version$platform,
                     lockfile = "env/renv.lock", packages = as.list(locked_packages),
                     backend = "rstan", rng_kind = unname(RNGkind()))
)
destination <- file.path(root, "results/repro_anchor.json")
temporary <- tempfile(".repro_anchor_", tmpdir = dirname(destination))
jsonlite::write_json(output, temporary, auto_unbox = TRUE, pretty = TRUE, digits = 17, na = "null")
stopifnot(file.rename(temporary, destination))
