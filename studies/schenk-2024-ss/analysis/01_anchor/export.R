# Evaluate the deposited R script unchanged and collect objects as they are created.
local({
  args <- commandArgs(trailingOnly = TRUE)
  lock <- jsonlite::read_json(args[[3]])
  stopifnot(as.character(getRversion()) == lock$R$Version)
  expected <- names(yaml::read_yaml(args[[2]])$values)
  code <- parse(file = args[[1]], keep.source = TRUE)
  source_refs <- attr(code, "srcref")
  warnings_seen <- list()
  capture <- list()
  checkpoints <- c(
    `29` = "df_AI_mi", `74` = "MI_data", `157` = "MI_data",
    `195` = "results_ci",
    `202` = "hyptest.maleserial", `215` = "results_ci", `217` = "hyptest.maleserial"
  )
  # fit is overwritten at each subsequent model.
  fit_lines <- c(188L, 208L, 222L, 236L, 247L, 262L,
                 293L, 303L, 312L, 321L, 331L, 341L, 350L, 359L)
  fits <- list()

  for (i in seq_along(code)) {
    line <- source_refs[[i]][[1]]
    withCallingHandlers({
      result <- withVisible(eval(code[[i]], envir = .GlobalEnv))
      if (result$visible) print(result$value)
    },
      warning = function(w) {
        warnings_seen[[length(warnings_seen) + 1L]] <<- list(
          source_line = line, message = conditionMessage(w)
        )
      }
    )
    key <- as.character(line)
    if (key %in% names(checkpoints)) {
      capture[[key]] <- get(checkpoints[[key]], envir = .GlobalEnv, inherits = FALSE)
    }
    if (line %in% fit_lines) fits[[key]] <- get("fit", envir = .GlobalEnv, inherits = FALSE)
  }
  stopifnot(identical(names(capture), names(checkpoints)),
            identical(names(fits), as.character(fit_lines)))

  observed <- capture[["29"]]
  imputed <- capture[["74"]]
  model_data <- capture[["157"]]
  m1 <- capture[["195"]]
  m2 <- capture[["215"]]
  framing <- capture[["217"]]

  fit_diagnostics <- function(fit) {
    do.call(rbind, lapply(seq_along(fit$analyses), function(i) {
      model <- fit$analyses[[i]]
      opt <- model@optinfo
      data.frame(
        imputation = i,
        n_vignettes = nobs(model),
        n_respondents = as.integer(lme4::ngrps(model)[["rowid"]]),
        converged = isTRUE(opt$conv$opt == 0) && is.null(opt$conv$lme4$code),
        optimizer = opt$optimizer,
        optimizer_code = opt$conv$opt,
        singular = lme4::isSingular(model),
        columns_dropped = length(attr(lme4::getME(model, "X"), "col.dropped")),
        messages = I(list(as.list(opt$conv$lme4$messages)))
      )
    }))
  }
  fit_checks <- lapply(fits, fit_diagnostics)
  fit_summary <- function(line) {
    check <- fit_checks[[line]]
    list(converged = all(check$converged), n_imputations = nrow(check),
         singular_fits = sum(check$singular), rank_deficient_fits = sum(check$columns_dropped > 0))
  }
  held_out <- function(fit, summarize) {
    lapply(seq_along(fit$analyses), function(i) {
      reduced <- fit
      reduced$analyses <- reduced$analyses[-i]
      summarize(reduced)
    })
  }
  jackknife_mcse <- function(estimates) {
    sqrt((length(estimates) - 1) * mean((estimates - mean(estimates))^2))
  }
  m1_loo <- held_out(fits[["188"]], function(fit) summary(mice::pool(fit)))
  m2_loo <- held_out(fits[["208"]], function(fit) summary(mice::pool(fit)))
  framing_loo <- held_out(fits[["208"]], function(fit) {
    car::linearHypothesis(fit, "agent_male = serialnr")
  })
  coef_row <- function(line, term, field) {
    is_m1 <- line == "188"
    pooled <- if (is_m1) m1 else m2
    loo <- if (is_m1) m1_loo else m2_loo
    row <- pooled[match(term, pooled$term), ]
    stopifnot(nrow(row) == 1L, is.finite(row[[field]]))
    mcse <- jackknife_mcse(vapply(loo, function(s) s[[field]][match(term, s$term)], 0.0))
    list(value = row[[field]], method = "optimizer", mcse = mcse,
         se = row$std.error, p = row$p.value, df = row$df,
         diagnostics = fit_summary(line))
  }
  f_row <- function(field) {
    list(value = framing[[field]], method = "optimizer",
         mcse = jackknife_mcse(vapply(framing_loo, `[[`, 0.0, field)),
         p = framing[["Pr(>F)"]], df_num = framing[["num df"]],
         df_den = framing[["den df"]], diagnostics = fit_summary("208"))
  }
  count <- function(n) list(value = n, method = "closed_form")
  invariant_count <- function(line, field) {
    n <- unique(fit_checks[[line]][[field]])
    stopifnot(length(n) == 1L)
    count(n)
  }
  human <- function(field) coef_row("188", "ent_hum", field)
  org <- function(field) coef_row("208", "status_high", field)
  values <- list(
    t3_m1_human_b = human("estimate"),
    t3_m1_human_se = human("std.error"),
    t3_m1_human_p = human("p.value"),
    txt_p14_human_b = human("estimate"),
    t3_m1_n_vignettes = invariant_count("188", "n_vignettes"),
    t3_m1_n_resp = invariant_count("188", "n_respondents"),
    abs_n_participants = count(length(unique(observed$rowid))),
    txt_p12_n_participants = count(length(unique(observed$rowid))),
    txt_p12_n_judgments = count(nrow(observed)),
    t3_m2_orgstatus_b = org("estimate"),
    t3_m2_orgstatus_se = org("std.error"),
    t3_m2_orgstatus_p = org("p.value"),
    txt_p17_m2_orgstatus_b = org("estimate"),
    t3_m2_n_vignettes = invariant_count("208", "n_vignettes"),
    t3_m2_n_resp = invariant_count("208", "n_respondents"),
    t3_m1_cp_b = coef_row("188", "ent_cp", "estimate"),
    t3_m1_cp_se = coef_row("188", "ent_cp", "std.error"),
    t3_m2_male_b = coef_row("208", "agent_male", "estimate"),
    t3_m2_male_se = coef_row("208", "agent_male", "std.error"),
    t3_m2_functional_b = coef_row("208", "serialnr", "estimate"),
    t3_m2_functional_se = coef_row("208", "serialnr", "std.error"),
    txt_p14_framing_eq_f = f_row("F"),
    txt_p14_framing_eq_p = f_row("Pr(>F)"),
    t3_m1_male_b = coef_row("188", "agent_male", "estimate"),
    t3_m1_male_se = coef_row("188", "agent_male", "std.error"),
    t3_m1_functional_b = coef_row("188", "serialnr", "estimate"),
    t3_m1_functional_se = coef_row("188", "serialnr", "std.error")
  )
  stopifnot(setequal(names(values), expected))
  row_flow <- list(
    list(stage = "Observed release", n_vignettes = nrow(observed),
         n_respondents = length(unique(observed$rowid))),
    list(stage = "Each completed and recoded imputation",
         n_vignettes = nrow(model_data$data),
         n_respondents = length(unique(model_data$data$rowid)), n_imputations = model_data$m)
  )
  for (line in names(fits)[1:6]) {
    check <- fit_checks[[line]]
    row_flow[[length(row_flow) + 1L]] <- list(
      stage = paste0("Model M", match(line, names(fits))),
      original_source_line = as.integer(line),
      n_vignettes_by_imputation = as.list(check$n_vignettes),
      n_respondents_by_imputation = as.list(check$n_respondents)
    )
  }
  trace_ranges <- function(x) {
    lapply(setNames(names(observed)[colSums(is.na(observed)) > 0],
                    names(observed)[colSums(is.na(observed)) > 0]), function(variable) {
      trace <- x[variable, , ]
      data.frame(iteration = seq_len(nrow(trace)), min = apply(trace, 1, min),
                 max = apply(trace, 1, max))
    })
  }

  package_names <- sort(intersect(loadedNamespaces(), names(lock$Packages)))
  versions <- setNames(lapply(package_names, function(pkg) packageDescription(pkg, fields = "Version")),
                       package_names)
  for (pkg in package_names) stopifnot(versions[[pkg]] == lock$Packages[[pkg]]$Version)
  result <- list(
    anchor_mode = "native",
    original_lang = "r",
    values = values[expected],
    row_flow = row_flow,
    warnings = warnings_seen,
    diagnostics = list(
      fit_by_source_line = fit_checks,
      imputation = list(
        n_imputations = imputed$m,
        iterations = imputed$iteration,
        observed_missing_by_variable = as.list(colSums(is.na(observed))),
        events = imputed$loggedEvents,
        chain_mean_range = trace_ranges(imputed$chainMean),
        chain_sd_range = trace_ranges(sqrt(imputed$chainVar))
      ),
      mcse_method = "Delete-one-imputation jackknife of the original pooled statistic, conditional on the ten completed datasets",
      m1_framing_contrast = as.list(capture[["202"]])
    ),
    seeds = list(mice = 20L, rng_kind = as.list(RNGkind())),
    environment = list(r_version = as.character(getRversion()), platform = R.version$platform,
                       loaded_locked_packages = versions,
                       blas = unname(extSoftVersion()[["BLAS"]]), lapack = La_version())
  )
  # 17 significant digits preserve round-trip precision for R doubles.
  jsonlite::write_json(result, "repro_anchor.json", digits = I(17), auto_unbox = TRUE,
                       pretty = TRUE, na = "null", null = "null")
})
