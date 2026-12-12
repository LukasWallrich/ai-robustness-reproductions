# Stata if expressions select rows before command-specific missing-value removal.
select_rows <- function(d, condition, caller) {
  keep <- eval(condition, d, caller)
  d[which(rep_len(keep, nrow(d))), , drop = FALSE]
}

sample_flow <- function(d) {
  if (!"study" %in% names(d)) return(list(n = nrow(d), by_study = list("6" = nrow(d))))
  list(n = nrow(d), by_study = as.list(table(d$study)),
       by_study_condition = as.data.frame(table(study = d$study, cond = d$cond, useNA = "ifany"),
                                         responseName = "n"))
}

fit <- function(command, formula, d, condition, random_study = FALSE) {
  if (random_study && !command %in% c("mixed", "mepoisson", "menbreg")) {
    stop("Invalid random-effects equation for Stata ", command, " (r(198))")
  }
  selected <- select_rows(d, substitute(condition), parent.frame())
  vars <- unique(c(all.vars(formula), if (random_study) "study"))
  used <- selected[complete.cases(selected[vars]), , drop = FALSE]
  if (!nrow(used)) stop("No observations after listwise deletion (Stata r(2000))")
  m <- fit_stata(command, formula, used)
  m$data <- used
  m$formula <- formula
  m$levels <- lapply(Filter(is.factor, model.frame(formula, used)), levels)
  m$command <- command
  m$flow <- list(selected = sample_flow(selected), fitted = sample_flow(used))
  if (!isTRUE(m$detail$converged)) warning("Numerical convergence was not confirmed")
  m
}

decompose <- function(command, formula, mediator, d, condition) {
  selected <- select_rows(d, substitute(condition), parent.frame())
  used <- selected[complete.cases(selected[c(all.vars(formula), mediator)]), , drop = FALSE]
  if (command == "nbreg") warning("Stata khb labels nbreg experimental")
  decomposition <- khb_fit(command, all.vars(formula)[1], attr(terms(formula), "term.labels"),
                       mediator, used)
  c(decomposition, list(flow = list(selected = sample_flow(selected), fitted = sample_flow(used))))
}

describe <- function(d, vars, condition, by_study) {
  used <- select_rows(d, substitute(condition), parent.frame())
  total <- lapply(used[vars], moments)
  list(total = lapply(total, as.list),
       by_study = if (by_study) lapply(split(used[vars], used$study),
                                     function(x) lapply(lapply(x, moments), as.list)))
}

skew_test <- function(d, variable, condition) {
  used <- select_rows(d, substitute(condition), parent.frame())
  sktest(used[[variable]])
}

one_sample <- function(d, variable) {
  x <- na.omit(d[[variable]])
  n <- length(x)
  c(list(n = n, diagnostics = list(converged = TRUE)), inference(mean(x), sd(x) / sqrt(n), n - 1L))
}

two_sample <- function(d, variable, condition, proportion) {
  used <- select_rows(d, substitute(condition), parent.frame())
  used <- used[complete.cases(used[c(variable, "sample")]), , drop = FALSE]
  two_sample_test(used[[variable]], used$sample, proportion)
}

residual_df <- function(m) {
  require_estimate(m)
  list(df = nrow(m$data) - sum(!is.na(m$b)))
}

information_criteria <- function(m) {
  require_estimate(m)
  list(n = nrow(m$data), log_likelihood = m$ll, k = m$k, aic = -2 * m$ll + 2 * m$k,
       bic = -2 * m$ll + log(nrow(m$data)) * m$k)
}

store_fit <- function(name, m) {
  require_estimate(m)
  stored[[name]] <- m
  list(name = name, n = nrow(m$data))
}

likelihood_ratio <- function(null, main) {
  stopifnot(identical(rownames(null$data), rownames(main$data)))
  df <- main$k - null$k
  statistic <- 2 * (main$ll - null$ll)
  list(statistic = statistic, df = df, p = pchisq(statistic, df, lower.tail = FALSE))
}

prediction_design <- function(m, newdata) {
  model.matrix(delete.response(terms(m$formula)), newdata, xlev = m$levels)[, names(m$b), drop = FALSE]
}

average_prediction <- function(m, d) {
  X <- prediction_design(m, d)
  if (m$command %in% c("poisson", "nbreg", "mepoisson", "menbreg")) {
    variance <- if (is.null(m$detail$study_variance)) 0 else m$detail$study_variance
    mu <- exp(drop(X %*% m$b) + variance / 2)
    gradient <- colMeans(X * mu)
    V <- m$V
    if ("log_study_sd" %in% rownames(m$joint_V)) {
      gradient <- c(gradient, log_study_sd = mean(mu) * variance)
      V <- m$joint_V[names(gradient), names(gradient), drop = FALSE]
    }
    return(list(b = mean(mu), gradient = gradient, V = V))
  }
  gradient <- colMeans(X)
  list(b = sum(gradient * m$b), gradient = gradient, V = m$V)
}

margins_levels <- function(m, variables) {
  require_estimate(m)
  combinations <- c(as.list(variables), if (length(variables) > 1L) list(variables))
  margins <- lapply(combinations, function(v) {
    grid <- expand.grid(lapply(m$data[v], function(x) sort(unique(x))), KEEP.OUT.ATTRS = FALSE)
    margins_at(m, grid)
  })
  setNames(margins, vapply(combinations, paste, collapse = "#", FUN.VALUE = character(1)))
}

margins_at <- function(m, grid) {
  require_estimate(m)
  lapply(seq_len(nrow(grid)), function(i) {
    new <- m$data
    new[names(grid)] <- grid[rep(i, nrow(new)), , drop = FALSE]
    margin <- average_prediction(m, new)
    c(as.list(grid[i, , drop = FALSE]),
      inference(margin$b, sqrt(drop(margin$gradient %*% margin$V %*% margin$gradient)), m$df))
  })
}

pairwise <- function(m) {
  require_estimate(m)
  levels <- sort(unique(m$data$cond))
  combinations <- combn(levels, 2, simplify = FALSE)
  lapply(combinations, function(pair) {
    a <- b <- m$data
    a$cond <- pair[1]
    b$cond <- pair[2]
    # pwcompare without margins compares linear predictions on the model scale.
    contrast <- colMeans(prediction_design(m, b) - prediction_design(m, a))
    estimate <- sum(contrast * m$b)
    se <- sqrt(drop(contrast %*% m$V %*% contrast))
    unadjusted <- inference(estimate, se, m$df)
    n_comparisons <- length(combinations)
    critical <- qt(1 - .025 / n_comparisons, m$df)
    list(group = pair[2], reference = pair[1], unadjusted = unadjusted,
         bonferroni = list(p = min(1, n_comparisons * unadjusted$p),
                          ci_lo = estimate - critical * se, ci_hi = estimate + critical * se))
  })
}

summarize_fit <- function(m) {
  list(coefficients = setNames(lapply(names(m$b), function(term) coefficient(m, term)), names(m$b)),
       flow = m$flow, diagnostics = m$detail, information_criteria = information_criteria(m))
}
