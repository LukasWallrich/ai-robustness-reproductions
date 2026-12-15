source(file.path(anchor, "figure3.R"), local = TRUE)

new_export <- function() {
  values <- list()
  list(
    put = function(id, value, ...) {
      stopifnot(is.null(values[[id]]), length(value) == 1L, is.finite(value))
      values[[id]] <<- list(value = unname(value), ...)
    },
    skip = function(id, code, cause) {
      stopifnot(is.null(values[[id]]))
      values[[id]] <<- list(value = NULL, cause_code = code, cause = cause)
    },
    values = function() values
  )
}

glm_diagnostics <- function(model) {
  list(n = nobs(model), rank = model$rank, columns = length(coef(model)),
       iterations = model$iter, converged = model$converged, boundary = model$boundary)
}

export_study1 <- function(scope) with(scope, {
  out <- new_export()
  put <- out$put
  row_flow <- list()
  diagnostics <- list()
  if (exists("merged_test_first_only", inherits = FALSE)) {
    panel <- merged_test_first_only
    people <- panel[!duplicated(panel$Name), ]
    put("s1_n_riskpool", nrow(people))
    put("s1_n_riskpool_male", sum(people$Gender == 0))
    put("s1_n_riskpool_female", sum(people$Gender == 1))
    put("s1_n_opps", nrow(panel))
    put("s1_n_opps_male", sum(panel$Gender == 0))
    put("s1_n_opps_female", sum(panel$Gender == 1))
    csv_rows <- function(name) nrow(readr::read_csv(
      file.path("data", name), show_col_types = FALSE
    ))
    row_flow <- list(
      risk_pool_input = csv_rows("RiskPoolData.csv"),
      candidate_input = nrow(candidate.df),
      risk_pool_after_date_filters = nrow(riskpoolraw.df),
      risk_pool_names_by_state = nrow(riskpool.df),
      expanded_person_years = nrow(riskpoollong.df),
      in_office_person_years = sum(riskpoollong.df$InPool == 1, na.rm = TRUE),
      person_years_with_events = nrow(riskpoollong.df.rem),
      event_rows_before_incumbent_exclusion = nrow(sengov.df.withIncumbents),
      event_rows_after_incumbent_exclusion = nrow(sengov.df),
      event_rows_after_early_bird_lame_duck_exclusion = nrow(sengov.df.main),
      person_years_before_prior_run_exclusion = nrow(merged_test),
      person_years_after_prior_run_exclusion = nrow(panel)
    )
    diagnostics$panel <- list(missing_gender_names_excluded = numberMissingGenderRiskPool,
      year_range = range(panel$Year), prior_run_positive = sum(merged_test$PriorRuns > 0, na.rm = TRUE),
      prior_run_missing = sum(is.na(merged_test$PriorRuns)),
      duplicated_name_state_year = sum(duplicated(panel[c("NameState", "Year")])),
      unique_names = nrow(people), unique_names_by_state = length(unique(panel$NameState)),
      missing_incumbent_totals = sum(is.na(panel$TotalIncumbents)),
      missing_male_age = sum(panel$Gender == 0 & is.na(panel$Age)))
  }
  if (exists("discrete_model_quad", inherits = FALSE)) {
    m <- discrete_model_quad$glm_res
    sm <- summary(discrete_model_quad)
    name_columns <- c(female = "Gender", exp = "TotalYearsServiceNoEBLD",
      fxe = "Gender:TotalYearsServiceNoEBLD", exp2 = "TotalYearsServiceNoEBLD_sq",
      fxe2 = "Gender:TotalYearsServiceNoEBLD_sq")
    for (term in names(name_columns)) {
      line <- sm[name_columns[[term]], ]
      put(paste0("t2_m1_", term, "_b"), line[1], method = "iterative", se = line[2], p = line[4])
      put(paste0("t2_m1_", term, "_se"), line[2])
    }
    put("t2_m1_female_pstar", sm[name_columns[["female"]], 4])
    put("t2_m1_fxe_pstar", sm[name_columns[["fxe"]], 4])
    put("s1_text_fxe_p", sm[name_columns[["fxe"]], 4])
    put("s1_text_fxe2_p", sm[name_columns[["fxe2"]], 4])
    rows_used <- match(rownames(model.frame(m)), rownames(panel))
    stopifnot(!anyNA(rows_used), length(rows_used) == nobs(m))
    put("t2_m1_nobs", nobs(m))
    put("t2_m1_nind", length(unique(panel$Name[rows_used])))
    row_flow$main_model_rows <- nobs(m)
    diagnostics$main_model <- c(glm_diagnostics(m), list(
      cluster = "Name", link = m$family$link,
      model_terms = attr(terms(m), "term.labels"), state_levels = length(m$xlevels[[1]])))
  }
  if (exists("t_values", inherits = FALSE) && all(is.finite(t_values$p_value))) {
    derivative <- function(year, female) {
      tenureeffect + 2 * tenure.sq.effect * year + genderxtenureeffect * female +
        2 * genderxtenure.sq.effect * female * year
    }
    p <- 2 * pt(abs(t_values$T_statistic), n - 1, lower.tail = FALSE)
    diagnostics$derivative <- list(
      positional_terms = names(coef(discrete_model_quad))[c(4, 3, 66, 65)],
      df = n - 1, year = t_values$Tenure, rounded_test_statistic = t_values$T_statistic,
      p = p, notebook_p = t_values$p_value)
    for (year in t_values$Tenure) {
      id <- sprintf("ta1_y%02d_", year)
      put(paste0(id, "fem_deriv"), derivative(year, 1),
          notebook_display = derivative_values$Derivative[year])
      put(paste0(id, "male_deriv"), derivative(year, 0),
          notebook_display = derivative_values$Derivative[year + 20])
      put(paste0(id, "diff_se"), t_values$SEjoint[year])
      if (sprintf("%spstar", id) %in% names(targets)) put(paste0(id, "pstar"), p[year])
    }
    first_nonsig <- t_values$Tenure[which(t_values$p_value >= .05)[1]]
    put("s1_text_deriv_sig_last_year", first_nonsig - 1L)
    put("s1_text_deriv_nonsig_first_year", first_nonsig)
  }
  if (exists("quintile_breaks", inherits = FALSE)) {
    years <- panel$TotalYearsServiceNoEBLD[panel$quintile_exper2 == 3]
    put("s1_fig2_close_exp_lo", min(years))
    put("s1_fig2_close_exp_hi", max(years))
    diagnostics$quintiles <- list(breaks = unname(quintile_breaks),
      sizes = as.integer(base::table(panel$quintile_exper2)),
      model = glm_diagnostics(binary_quintile_model$glm_res))
  }
  if (exists("predictedprobs", inherits = FALSE) && "LowerCI" %in% names(predictedprobs)) {
    women <- predictedprobs[predictedprobs$Female1Male0 == "1", ]
    men <- predictedprobs[predictedprobs$Female1Male0 == "0", ]
    archived <- figure3_summary(women, men)
    for (id in names(archived$target_years)) {
      out$skip(id, "pending",
        "The native Figure 3 Stata margins were not recomputed. The R notebook contains archived, rounded margins used for the plot.")
    }
    diagnostics$figure3 <- c(list(source = "Stata margins literals in original Study 1 Rmd"),
                            archived)
  }
  list(values = out$values(), row_flow = row_flow, diagnostics = diagnostics)
})

model_contrasts <- function(model, contrast, by) {
  as.data.frame(pairs(emmeans::emmeans(model, contrast, by = by)))
}

export_study2 <- function(scope, error) with(scope, {
  out <- new_export()
  put <- out$put
  if (!exists("gender_data", inherits = FALSE)) {
    return(list(values = out$values(), row_flow = list(), diagnostics = list()))
  }
  data <- gender_data
  raw_counts <- with(raw_data, {
    finished <- Finished == 1 & !is.na(Finished)
    survey <- finished & Status == 0 & !is.na(Status)
    age_present <- survey & !is.na(age)
    list(imported = length(Finished), finished = sum(finished), survey = sum(survey),
         age_present = sum(age_present), gender_eligible = sum(age_present & male != 2, na.rm = TRUE))
  })
  row_flow <- c(raw_counts, list(final = nrow(data)))
  diagnostics <- list(duplicate_response_ids = sum(duplicated(data$ResponseId)),
    conditions = levels(data$condition), genders = levels(data$male),
    dummy_by_cell = unname(split(data$condition_dummy, data$condition_combined) |>
      lapply(unique)), dummy_cell_order = levels(data$condition_combined))
  stopifnot(raw_counts$gender_eligible == nrow(data))
  put("s2_n_final", nrow(data))
  put("s2_pct_female", 100 * mean(data$male == "female"))
  for (condition in c("high", "low")) {
    in_condition <- data$condition == condition
    put(paste0("ta3_n_", condition), sum(in_condition))
    put(paste0("s2c_", condition, "_m"), mean(data$run_likelihood[in_condition]))
    put(paste0("s2c_", condition, "_sd"), sd(data$run_likelihood[in_condition]))
  }
  self_items <- c("self_qualified", "self_competent", "self_skills", "self_succeed")
  other_items <- c("other_qualified", "other_competent", "other_skills", "other_succeed", "other_likelihood")
  put("s2_alpha_self", psych::alpha(as.data.frame(data[self_items]))$total$raw_alpha)
  put("s2_alpha_other", psych::alpha(as.data.frame(data[other_items]))$total$raw_alpha)
  outcomes <- list(s2c = c("run_likelihood", "cts_likely_anova", "likelihood_regression"),
                   s2o = c("other_comp_5", "other_comp_5_anova", "other_5_regression"),
                   s2s = c("self_comp", "self_comp_anova", "self_regression"))
  for (prefix in names(outcomes)) {
    outcome <- outcomes[[prefix]][1]
    y <- data[[outcome]]
    emit <- function(suffix, value, ...) {
      id <- paste(prefix, suffix, sep = "_")
      if (id %in% names(targets)) put(id, value, ...)
    }
    for (condition in c("low", "high")) {
      for (gender in c("female", "male")) {
        cell <- y[data$condition == condition & data$male == gender]
        label <- paste0(condition, toupper(substr(gender, 1, 1)))
        emit(paste0(label, "_m"), mean(cell))
        emit(paste0(label, "_sd"), sd(cell))
      }
    }
    rest <- y[data$condition_dummy == 0]
    focal <- y[data$condition_dummy == 1]
    welch <- t.test(rest, focal, var.equal = FALSE)
    emit("con_lowF_m", mean(focal))
    emit("con_lowF_sd", sd(focal))
    emit("con_rest_m", mean(rest))
    emit("con_rest_sd", sd(rest))
    emit("con_df", welch$parameter)
    emit("con_t", welch$statistic)
    emit("con_p", welch$p.value)
    emit("con_d", effsize::cohen.d(rest, focal, na.rm = TRUE)$estimate)

    model <- get0(outcomes[[prefix]][2], envir = scope, inherits = FALSE)
    if (is.null(model)) next
    anova <- model$anova_table
    row_flow[[paste0(prefix, "_anova")]] <- nobs(model$lm)
    for (effect in c("exp", "gender", "int")) {
      term <- switch(effect, exp = "condition", gender = "male", int = "condition:male")
      line <- anova[term, ]
      emit(paste0(effect, "_df1"), line[["num Df"]])
      emit(paste0(effect, "_df2"), line[["den Df"]])
      emit(paste0(effect, "_f"), line[["F"]])
      emit(paste0(effect, "_p"), line[["Pr(>F)"]])
      emit(paste0(effect, "_eta"), line[["pes"]])
    }

    regression <- get0(outcomes[[prefix]][3], envir = scope, inherits = FALSE)
    contrasts <- list(c("male", "condition"), c("condition", "male"))
    for (variables in contrasts) {
      contrast <- variables[1]
      by <- variables[2]
      tests <- model_contrasts(model, contrast, by)
      sizes <- if (is.null(regression)) NULL else as.data.frame(emmeans::eff_size(
        emmeans::emmeans(regression, contrast, by = by),
        sigma = sigma(regression), edf = df.residual(regression)
      ))
      for (i in seq_len(nrow(tests))) {
        group <- as.character(tests[[by]][i])
        label <- if (by == "condition") paste0(group, "_gdiff") else {
          paste0("exp", toupper(substr(group, 1, 1)))
        }
        emit(paste0(label, "_t"), tests$t.ratio[i])
        emit(paste0(label, "_df"), tests$df[i])
        emit(paste0(label, "_p"), tests$p.value[i])
        if (!is.null(sizes)) {
          j <- match(group, as.character(sizes[[by]]))
          emit(paste0(label, "_d"), sizes$effect.size[j])
        }
      }
    }
  }

  # Same native fits and contrasts as the notebook's anonymous glm calls.
  binary <- glm(factor(choice) ~ condition * male, data = data, family = "binomial")
  binary_focal <- glm(factor(choice) ~ condition_dummy, data = data, family = "binomial")
  models <- list(exp = c("conditionlow", "full"), gender = c("malefemale", "full"),
                 int = c("conditionlow:malefemale", "full"), con = c("condition_dummy", "focal"))
  for (term in names(models)) {
    spec <- models[[term]]
    stats <- coef(summary(if (spec[2] == "full") binary else binary_focal))[spec[1], ]
    id <- paste0("s2b_", term)
    put(paste0(id, "_b"), stats[1], method = "iterative", se = stats[2], p = stats[4])
    put(paste0(id, "_z"), stats[3])
    put(paste0(id, "_p"), stats[4])
  }
  for (condition in c("low", "high")) {
    for (gender in c("female", "male")) {
      label <- paste0(condition, toupper(substr(gender, 1, 1)))
      data_cell <- data[data$condition == condition & data$male == gender, ]
      put(paste0("s2b_", label, "_pct"), 100 * sum(data_cell$choice == 1, na.rm = TRUE) / nrow(data_cell))
    }
  }
  for (variables in list(c("male", "condition"), c("condition", "male"))) {
    by <- variables[2]
    tests <- model_contrasts(binary, variables[1], by)
    for (i in seq_len(nrow(tests))) {
      group <- as.character(tests[[by]][i])
      label <- if (by == "condition") paste0(group, "_gdiff") else {
        paste0("exp", toupper(substr(group, 1, 1)))
      }
      put(paste0("s2b_", label, "_z"), tests$z.ratio[i])
      put(paste0("s2b_", label, "_p"), tests$p.value[i])
    }
  }
  diagnostics$binary <- list(factorial = glm_diagnostics(binary), focal = glm_diagnostics(binary_focal))
  row_flow$binary_models <- nobs(binary)

  if (exists("fit", inherits = FALSE)) {
    med <- mediation_export(fit, out)
    diagnostics$mediation <- med
    row_flow$mediation_model <- lavaan::lavInspect(fit, "nobs")
  }
  list(values = out$values(), row_flow = row_flow, diagnostics = diagnostics)
})

mediation_export <- function(fit, out) {
  estimates <- lavaan::parameterEstimates(fit, boot.ci.type = "norm", level = .95,
                                          ci = TRUE, standardized = FALSE)
  draws <- lavaan::lavInspect(fit, "boot")
  used <- draws[complete.cases(draws), , drop = FALSE]
  requested <- fit@Options$bootstrap
  failed <- length(attr(draws, "error.idx"))
  nonadmissible <- length(attr(draws, "nonadmissible"))
  diag <- list(converged = lavaan::lavInspect(fit, "converged") && failed == 0L &&
                 nonadmissible == 0L && nrow(used) == requested,
               fit_converged = lavaan::lavInspect(fit, "converged"),
               requested = requested, finite_draws = nrow(used),
               failed = failed, nonadmissible = nonadmissible,
               internal_seed = attr(draws, "seed"), estimator = fit@Options$estimator)
  out$put("s2m_nboot", requested)

  # Estimate Monte Carlo error from disjoint batches of the original bootstrap.
  # The normal CI is centered at twice the fit estimate minus the path product
  # evaluated at the mean bootstrap coefficients, as in lavaan.
  batches <- 20L
  batch_id <- cut(seq_len(nrow(used)), breaks = batches, labels = FALSE)
  for (i in 1:2) {
    name <- c("self", "other")[i]
    estimate <- estimates[estimates$op == ":=" & estimates$lhs == paste0("indirect", i), ]
    effects <- used[, c(paste0("a", i), paste0("b", i)), drop = FALSE]
    se_scale <- estimate$se / sd(effects[, 1] * effects[, 2])
    batch_values <- vapply(split(seq_len(nrow(effects)), batch_id), function(index) {
      sample <- effects[index, , drop = FALSE]
      se <- se_scale * sd(sample[, 1] * sample[, 2])
      center <- 2 * estimate$est - prod(colMeans(sample))
      z <- estimate$est / se
      c(ci_lo = center + qnorm(.025) * se, ci_hi = center + qnorm(.975) * se,
        z = z, p = 2 * pnorm(-abs(z)))
    }, numeric(4))
    mcse <- apply(batch_values, 1, sd) / sqrt(batches)
    result <- c(b = estimate$est, ci_lo = estimate$ci.lower, ci_hi = estimate$ci.upper,
                z = estimate$z, p = estimate$pvalue)
    mcse <- c(b = 0, mcse)
    for (stat in names(result)) {
      out$put(paste("s2m", name, stat, sep = "_"), result[[stat]], method = "bootstrap",
              se = estimate$se, mcse = mcse[[stat]], diagnostics = diag)
    }
  }
  c(diag, list(mcse_batches = batches, interval = "lavaan normal bootstrap, .95"))
}
