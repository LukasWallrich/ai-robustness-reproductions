source("analysis/01_anchor/inputs.R")

run_anchor <- function() {
  stopifnot(as.character(getRversion()) == "4.6.1")
  keys <- grep("^  [a-z][a-z0-9_]+:$", readLines("intake/targets.yaml"), value = TRUE)
  targets <- sub(":$", "", trimws(keys))
  stopifnot(length(targets) > 0L, !anyDuplicated(targets))
  values <- setNames(vector("list", length(targets)), targets)
  lib <- c("readxl", "R.matlab", "psych", "cocron", "jsonlite")
  versions <- setNames(vapply(lib, function(x) packageDescription(x, fields = "Version"), character(1)), lib)
  lock <- jsonlite::read_json("env/renv.lock")
  stopifnot(all(versions == vapply(lock$Packages[lib], "[[", character(1), "Version")))
  warnings <- character()
  put <- function(ids, value, method = "closed_form", diagnostics = NULL) {
    stopifnot(all(ids %in% targets), all(vapply(values[ids], is.null, logical(1))),
              length(value) == 1L, is.finite(value))
    row <- list(value = unname(value), method = method)
    if (!is.null(diagnostics)) row$diagnostics <- diagnostics
    values[ids] <<- rep(list(row), length(ids))
  }
  flow <- function(stage, n) list(stage = stage, n = unname(n))
  warn <- function(msg) {
    warnings <<- c(warnings, msg)
    message(msg)
  }
  max_discrepancy <- function(x, y) max(abs(x - y), na.rm = TRUE)

  audit <- read_sheet("AUDIT_Raw")
  vis <- read_sheet("VisSearch_Raw")
  released <- read_sheet("Analysis Data")
  audit_items <- audit[paste0("AUDIT", 1:10)]
  audit_total <- setNames(rowSums(audit_items), audit$ID)
  stopifnot(all(audit_total == audit$AUDIT_TOTAL), setequal(audit$ID, vis$ID))
  box_file <- "data/raw/VCS Task Stimuli/Stimuli Checks/Box_Coordinates.xlsx"
  lookup <- readxl::read_excel(box_file, "Correct")
  boxes <- setNames(lookup$Correct_Response, normal_stim(lookup$Stimulus_Name))
  stopifnot(!anyDuplicated(names(boxes)))
  paths <- Sys.glob(file.path(folder, "*_VisualSearch.mat"))
  message("Decoding ", length(paths), " visual-search trial files.")
  trials <- do.call(rbind, lapply(paths, read_trials, boxes = boxes))
  stopifnot(setequal(trials$id, audit$ID), all(table(trials$id) == 128L),
            all(table(trials$id, trials$picture) == 1L))

  accuracy <- tapply(trials$correct, trials$id, mean)[audit$ID]
  vis_accuracy <- rowMeans(vis[audit$ID, grepl("[.]Acc$", names(vis))])
  stratum_accuracy <- with(trials, tapply(correct, list(id, beverage, presence), mean))
  minimum_accuracy <- apply(stratum_accuracy, 1, min)[audit$ID]
  excluded_accuracy <- minimum_accuracy < 0.5
  excluded_nondrinker <- !excluded_accuracy & audit_total == 0
  inconsistent <- audit_items$AUDIT9 == 4 &
    rowSums(audit_items[-9] != 0) == 0
  excluded_inconsistent <- !excluded_accuracy & !excluded_nondrinker & inconsistent
  ids <- audit$ID[!(excluded_accuracy | excluded_nondrinker | excluded_inconsistent)]
  if (!setequal(ids, released$ID)) warn("Reconstructed and released retained IDs differ.")
  row_flow <- list(
    flow("collected", nrow(audit)),
    flow("low_accuracy_excluded", sum(excluded_accuracy)),
    flow("zero_audit_excluded_after_accuracy", sum(excluded_nondrinker)),
    flow("inconsistent_audit_excluded_after_previous_rules", sum(excluded_inconsistent)),
    flow("retained", length(ids))
  )
  put("txt7_n_collected", nrow(audit))
  put("txt7_n_excl_accuracy", sum(excluded_accuracy))
  put("txt7_n_excl_nondrinker", sum(excluded_nondrinker))
  put("txt7_n_excl_inconsistent", sum(excluded_inconsistent))
  put(c("abs_n_final", "txt7_n_final"), length(ids))
  put(c("abs_audit_m", "txt7_audit_m", "txt15_audit_m"), mean(audit_total[ids]))
  put(c("abs_audit_sd", "txt7_audit_sd"), sd(audit_total[ids]))
  put(c("abs_harmful_pct", "txt7_harmful_pct", "txt15_harmful_pct_bound"),
      100 * mean(audit_total[ids] > 8))

  cell_fields <- c(alc_present = "Alcohol_Present", alc_absent = "Alcohol_Absent",
                   nonalc_present = "Non-Alcohol_Present", nonalc_absent = "Non-Alcohol_Absent")
  cells <- names(cell_fields)
  correct <- trials[trials$correct, ]
  beverage_rt <- with(correct, tapply(rt, list(id, beverage, presence), mean))
  beverage_prefix <- c(beer = "BeerT.Lemo", wine = "WineT.Coke",
                       coke = "CokeT.Wine", lemo = "LemoT.Beer")
  beverage_errors <- lapply(names(beverage_prefix), function(beverage) {
    as.list(setNames(vapply(c("present", "absent"), function(presence) {
      column <- paste(beverage_prefix[[beverage]], tools::toTitleCase(presence), "RT", sep = ".")
      max_discrepancy(beverage_rt[ids, beverage, presence], vis[ids, column])
    }, numeric(1)), c("present", "absent")))
  })
  names(beverage_errors) <- names(beverage_prefix)
  pooled_rt <- with(correct, tapply(rt, list(id, cell), mean))
  rt_untrimmed <- setNames(vis[ids, unname(cell_fields)], cells)
  equal_beverage_error <- setNames(vapply(cells, function(cell) {
    presence <- sub(".*_", "", cell)
    beverages <- if (startsWith(cell, "alc")) c("beer", "wine") else c("coke", "lemo")
    max_discrepancy(rowMeans(beverage_rt[ids, beverages, presence]), rt_untrimmed[[cell]])
  }, numeric(1)), cells)

  bounds <- lapply(rt_untrimmed, function(x) mean(x, na.rm = TRUE) + c(-3, 3) * sd(x, na.rm = TRUE))
  trimmed <- Map(function(x, cutoffs) {
    keep <- x >= cutoffs[1] & x <= cutoffs[2]
    surviving <- range(x[keep], na.rm = TRUE)
    pmin(pmax(x, surviving[1]), surviving[2])
  }, rt_untrimmed, bounds)
  replaced <- as.matrix(rt_untrimmed) != as.matrix(as.data.frame(trimmed))
  put("txt11_n_winsorized", sum(rowSums(replaced, na.rm = TRUE) > 0))
  released_cell_fields <- c("Alc_Present", "Alc_Absent", "NonAlc_Present", "NonAlc_Absent")
  rt <- as.data.frame(trimmed, row.names = ids)
  rt$alc_total <- rowMeans(rt[c("alc_present", "alc_absent")])
  rt$nonalc_total <- rowMeans(rt[c("nonalc_present", "nonalc_absent")])
  rt_n <- sum(complete.cases(rt))
  row_flow <- c(row_flow, list(flow("complete_four_rt_cells", rt_n)))

  for (column in names(rt)) {
    put(paste0("t2_", column, "_m"), mean(rt[[column]], na.rm = TRUE))
    put(paste0("t2_", column, "_sd"), sd(rt[[column]], na.rm = TRUE))
  }
  target_data <- rt[complete.cases(rt), ]
  d <- with(target_data, nonalc_total - alc_total)
  present_d <- with(target_data, nonalc_present - alc_present)
  absent_d <- with(target_data, nonalc_absent - alc_absent)
  presence_d <- with(target_data, (alc_present + nonalc_present - alc_absent - nonalc_absent) / 2)
  target <- t.test(-d)
  target_f <- unname(target$statistic)^2
  target_df <- unname(target$parameter)
  target_p <- pf(target_f, 1, target_df, lower.tail = FALSE)
  put("txt11_target_f_df1", 1)
  put("txt11_target_f_df2", target_df)
  put("txt11_target_f", target_f)
  put(c("abs_target_p", "txt11_target_f_p"), target_p)
  put("txt11_target_pes", target_f / (target_f + target_df))
  put("txt11_alc_m", mean(target_data$alc_total))
  put("txt11_alc_sd", sd(target_data$alc_total))
  put("txt11_nonalc_m", mean(target_data$nonalc_total))
  put("txt11_nonalc_sd", sd(target_data$nonalc_total))
  put("txt11_target_cidiff_lo", target$conf.int[1])
  put("txt11_target_cidiff_hi", target$conf.int[2])
  put("txt11_target_pairwise_p", target$p.value)
  put(c("abs_target_dz", "txt11_target_dz"), mean(d) / sd(d))
  interaction <- t.test(present_d - absent_d)
  presence <- t.test(presence_d)
  put("txt11_interaction_p", interaction$p.value)
  simple_p <- vapply(list(present = present_d, absent = absent_d),
                     function(x) t.test(x)$p.value, numeric(1))
  adjusted_simple_p <- p.adjust(simple_p, method = "bonferroni")
  bias_p <- c(overall = target$p.value, simple_p)
  put("txt11_simple_target_ps", max(adjusted_simple_p))
  put("txt12_onesample_ps", max(bias_p))

  acq <- read_mat_items("ACQ", "alc", 12)
  reverse <- c(3, 8, 11)
  acq[, reverse] <- 8 - acq[, reverse]
  acq_raw <- read_sheet("ACQ_Raw")
  acq_total <- rowSums(acq)
  dmq <- read_sheet("DMQ_Raw")
  motive_items <- list(social = c(1, 6, 8), enhancement = c(4, 5, 10),
                       coping = c(2, 3, 9), conformity = c(7, 11, 12))
  motives <- lapply(motive_items, function(items) rowMeans(dmq[ids, paste0("dmq.", items)]))
  predictors <- data.frame(bias = rt$nonalc_total - rt$alc_total, audit = audit_total[ids],
                           acq = unname(acq_total[ids]), motives, row.names = ids)
  predictors <- predictors[complete.cases(predictors), ]
  row_flow <- c(row_flow, list(flow("hierarchical_ols_complete_cases", nrow(predictors))))
  baseline <- lm(bias ~ 1, data = predictors)
  step1 <- lm(bias ~ audit, data = predictors)
  step2 <- update(step1, . ~ . + acq)
  step3 <- update(step2, . ~ . + social + enhancement + coping + conformity)
  blocks <- lapply(list(anova(baseline, step1), anova(step1, step2), anova(step2, step3)),
                   function(x) list(f_change = x$F[2], p_change = x[["Pr(>F)"]][2]))
  model <- summary(step1)
  f <- model$fstatistic
  r2 <- model$r.squared
  coefficient <- model$coefficients["audit", ]
  beta <- coefficient[1] * sd(predictors$audit) / sd(predictors$bias)
  ci <- confint(step1, "audit")
  step1_p <- pf(f[1], f[2], f[3], lower.tail = FALSE)
  put(c("abs_audit_ab_p", "txt12_audit_p", "t3_s1_p"), step1_p)
  put(c("abs_audit_ab_r2", "txt12_audit_r2"), 100 * r2)
  put(c("txt12_audit_beta", "t3_s1_audit_beta"), beta)
  put("txt12_audit_f_df1", f[2])
  put("txt12_audit_f_df2", f[3])
  put("txt12_audit_f", f[1])
  put(c("t3_s1_delta_r2", "fig2_r2"), r2)
  put("t3_s1_audit_b", coefficient[1])
  put("t3_s1_audit_ci_lo", ci[1])
  put("t3_s1_audit_ci_hi", ci[2])
  put("t3_s1_audit_se", coefficient[2])

  reliability <- setNames(lapply(cells, function(cell) {
    message("Fitting reliability for ", cell, ".")
    z <- trials[trials$id %in% ids & trials$cell == cell, ]
    z$scored_rt <- ifelse(z$correct, z$rt, NA_real_)
    wide <- with(z, tapply(scored_rt, list(id, picture), identity))
    stopifnot(ncol(wide) == 32L)
    complete <- complete.cases(wide)
    s <- cov(wide[complete, , drop = FALSE])
    k <- ncol(s)
    alpha <- k / (k - 1) * (1 - sum(diag(s)) / sum(s))
    fit_output <- capture.output({
      omega_fit <- withCallingHandlers(
        psych::fa(s, nfactors = 1, n.obs = sum(complete), rotate = "none",
                  fm = "minres", covar = TRUE, smooth = FALSE, scores = "none"),
        warning = function(w) {
          warn(paste(cell, conditionMessage(w)))
          invokeRestart("muffleWarning")
        }
      )
    })
    if (length(fit_output)) warn(paste(cell, paste(fit_output, collapse = " ")))
    min_uniqueness <- min(omega_fit$uniquenesses)
    if (min_uniqueness < 0) warn(paste(cell, "omega has a negative residual variance (Heywood case)."))
    covariance_rank <- qr(s)$rank
    if (covariance_rank < k) warn(paste(cell, "complete-case trial covariance is rank deficient."))
    signal <- sum(omega_fit$loadings[, 1])^2
    omega <- signal / (signal + sum(omega_fit$uniquenesses))
    diag <- list(admissible = min_uniqueness >= 0, convergence_code_available = FALSE,
                 n_complete = sum(complete), n_available = nrow(wide), n_items = k,
                 covariance_rank = covariance_rank,
                 min_covariance_eigenvalue = min(eigen(s, symmetric = TRUE, only.values = TRUE)$values),
                 rmsr = omega_fit$rms, minimum_uniqueness = min_uniqueness)
    put(paste0("t1_", cell, "_alpha"), alpha)
    put(paste0("t1_", cell, "_omega"), omega, "optimizer", diag)
    list(alpha = alpha, omega = omega, diagnostics = diag)
  }), cells)
  for (cell in cells) {
    row_flow <- c(row_flow, list(flow(paste0("reliability_complete_", cell),
                                     reliability[[cell]]$diagnostics$n_complete)))
  }
  put("abs_vcs_alpha_bound", min(vapply(reliability, "[[", numeric(1), "alpha")))

  references <- data.frame(
    comparison = c(paste0("Ataya: ", c("1", "2", "3a", "3b", "1a", "1b", "2a", "2b", "4a", "4b")),
                   "Field: 2SD", "Schoenmakers: placebo 2SD", "Schoenmakers: alcohol 2SD"),
    n = c(rep(72, 10), 60, 23, 23),
    items = c(192, 192, 544, 160, 80, 80, 80, 80, 544, 160, 30, 14, 8),
    alpha = c(.03, .00, .00, .09, .63, .00, .53, .00, .98, .67, .54, .57, .42)
  )
  vcs_s2_alpha <- .79
  vcs_s2_n <- 33L
  references$p <- mapply(function(alpha, n) {
    cocron::cocron.two.coefficients(c(vcs_s2_alpha, alpha), c(vcs_s2_n, n))@p.value
  }, references$alpha, references$n)
  references$vcs_higher_significant <- references$alpha < vcs_s2_alpha & references$p < .05
  put("txt11_cocron_pct", 100 * mean(references$vcs_higher_significant))

  for (id in names(values)[vapply(values, is.null, logical(1))]) {
    values[[id]] <- list(value = NULL, cause_code = "pending", cause = "Anchor calculation is unfinished.")
  }
  out <- list(
    anchor_mode = "methods_recode", original_lang = "none", values = values,
    row_flow = row_flow, warnings = as.list(warnings),
    environment = list(runtime = R.version.string, platform = R.version$platform,
                       packages = as.list(versions)),
    seeds = list(stochastic_steps = list()),
    diagnostics = list(
      accuracy_max_released_error = max_discrepancy(accuracy, vis_accuracy),
      accuracy_disagreement_at_cutoff = sum(excluded_accuracy != (apply(vis[audit$ID, grepl("[.]Acc$", names(vis))], 1, min) < .5)),
      retained_ids_match_release = setequal(ids, released$ID),
      retained_mean_accuracy = mean(accuracy[ids]),
      trials = nrow(trials), correct_trials = nrow(correct),
      beverage_rt_max_released_error = beverage_errors,
      released_cell_max_pooled_trial_error = max_discrepancy(pooled_rt[ids, cells], as.matrix(rt_untrimmed)),
      released_cell_max_equal_beverage_error = as.list(equal_beverage_error),
      winsorized_cells = as.list(colSums(replaced, na.rm = TRUE)),
      winsorized_rt_max_released_error = max_discrepancy(as.matrix(rt[cells]), as.matrix(released[ids, released_cell_fields])),
      acq_total_max_released_error = max_discrepancy(acq_total[acq_raw$ID], acq_raw$ACQ_Total),
      dmq_coping_max_error_vs_released_conformity = max_discrepancy(motives$coping, released[ids, "Conformity"]),
      dmq_conformity_max_error_vs_released_coping = max_discrepancy(motives$conformity, released[ids, "Coping"]),
      target_simple_p = as.list(simple_p), target_simple_bonferroni_p = as.list(adjusted_simple_p),
      bias_one_sample_p = as.list(bias_p),
      presence = list(f = unname(presence$statistic^2), p = presence$p.value),
      regression_blocks = Map(function(fit, block) c(list(r2 = summary(fit)$r.squared), block),
                              list(step1 = step1, step2 = step2, step3 = step3), blocks),
      reliability = reliability,
      cocron = list(vcs_alpha = vcs_s2_alpha, vcs_n = vcs_s2_n, comparisons = references)
    )
  )
  dir.create("results", showWarnings = FALSE)
  temporary <- tempfile("repro_anchor_", tmpdir = "results", fileext = ".json")
  on.exit(unlink(temporary))
  jsonlite::write_json(out, temporary, pretty = TRUE, auto_unbox = TRUE, digits = 17, null = "null")
  stopifnot(file.rename(temporary, "results/repro_anchor.json"))
  pending <- sum(vapply(values, function(row) identical(row$cause_code, "pending"), logical(1)))
  message("Exported ", length(values), " targets, including ", pending, " pending.")
  print(do.call(rbind, lapply(row_flow, as.data.frame)), row.names = FALSE)
  stopifnot(pending == 0L)
}

run_anchor()
