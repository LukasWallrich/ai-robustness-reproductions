anchor <- "analysis/01_anchor"
work <- file.path(anchor, "checkpoints")
source(file.path(anchor, "models.R"))
source(file.path(anchor, "descriptives.R"))
stage <- commandArgs(trailingOnly = TRUE)[1L]
stopifnot(stage %in% names(groups))
directory <- if (stage == "meta") "Meta-Analysis" else sub("^s", "Study ", stage)
file <- Sys.glob(file.path(work, "runners", directory,
                          paste0("*", directory, " Analysis Script*.R")))
stopifnot(length(file) == 1L)
stage_groups <- groups[[stage]]
model_ids <- unlist(lapply(stage_groups, function(g) fit_name(g, 0:1)))
do_fit <- Sys.getenv("ANCHOR_FIT", "1") == "1"
target_ids <- names(yaml::read_yaml("intake/targets.yaml")$values)
part_path <- file.path(work, paste0(
  "result-", if (do_fit && stage != "s1") "fit-" else "base-", stage, ".rds"))
values <- row_flow <- seeds <- list()
warnings <- if (file.exists(part_path)) readRDS(part_path)$warnings else list()
e <- new.env(parent = globalenv())
set.seed(20261209L + match(stage, names(groups)))
seeds[[paste(stage, "R_start", sep = ".")]] <- 20261209L + match(stage, names(groups))

save_part <- function() {
  tmp <- tempfile(tmpdir = work)
  saveRDS(list(values = values, row_flow = row_flow, warnings = unique(warnings), seeds = seeds), tmp)
  stopifnot(file.rename(tmp, part_path))
  if (do_fit) {
    # Refresh the handoff after each finished model or bridge calculation.
    sys.source(file.path(anchor, "export.R"), envir = new.env(parent = globalenv()))
  }
}

add <- function(id, value, method = "closed_form", ...) {
  stopifnot(id %in% target_ids)
  if (length(value) == 1L && is.finite(value)) {
    values[[id]] <<- list(value = unname(value), method = method, ...)
  }
}

add_stats <- function(prefix, stats) {
  for (key in names(stats)) add(paste0(prefix, "_", key), stats[[key]])
}

record <- function(line, type, condition) {
  msg <- conditionMessage(condition)
  warnings[[length(warnings) + 1L]] <<- list(stage = stage, line = line, type = type, message = msg)
  message(stage, " line ", line, " [", type, "] ", msg)
}

safely <- function(expr, line) {
  tryCatch(withCallingHandlers(expr, warning = function(w) {
    record(line, "warning", w)
    invokeRestart("muffleWarning")
  }), error = function(err) {
    record(line, "error", err)
    NULL
  })
}

add_flow <- function(object, data, line, step = "script data frame") {
  row_flow[[length(row_flow) + 1L]] <<- list(
    stage = stage, step = step, object = object, line = line, n = nrow(data))
}

rhs_name <- function(expr) if (is.call(expr)) as.character(expr[[1]])[1L] else ""

coefficient_terms <- function(g) {
  policy <- if (stage == "meta") "DiversityCBMC.f" else "Diversity.f"
  term <- if (nzchar(g$moderator)) paste(policy, g$moderator, sep = ":") else policy
  if (length(g$outcomes) == 1L) setNames(paste0("b_", term), names(g$outcomes)) else
    setNames(paste("b", g$outcomes, term, sep = "_"), names(g$outcomes))
}

fit_diagnostics <- function(draws, fit) {
  tab <- posterior::summarise_draws(draws, "rhat", "ess_bulk", "ess_tail")
  varying <- tab[is.finite(tab$rhat) & is.finite(tab$ess_bulk) & is.finite(tab$ess_tail), ]
  sampler <- brms::nuts_params(fit)
  divergences <- sum(sampler$Value[sampler$Parameter == "divergent__"])
  list(rhat = max(varying$rhat), ess_bulk = min(varying$ess_bulk),
       ess_tail = min(varying$ess_tail), divergences = divergences,
       converged = nrow(varying) > 0L && max(varying$rhat) <= 1.01 &&
         min(varying$ess_bulk) >= 400 && min(varying$ess_tail) >= 400 && divergences == 0)
}

add_posterior <- function(g, fit, draws, diag, seed) {
  terms <- coefficient_terms(g)
  x <- posterior::as_draws_array(posterior::subset_draws(draws, variable = unname(terms)))
  for (label in names(terms)) {
    id <- paste(g$table, label, sep = "_")
    chains <- x[, , terms[[label]]]
    # The author runner calls summary(brmsfit). Its fixed-effect table uses
    # the posterior mean, SD and equal-tail quantiles.
    stats <- c(b = mean(chains), se = sd(chains),
               setNames(quantile(chains, c(.025, .975)), c("hdi_lo", "hdi_hi")))
    ses <- c(b = posterior::mcse_mean(chains), se = posterior::mcse_sd(chains),
             setNames(posterior::mcse_quantile(chains, probs = c(.025, .975)), c("hdi_lo", "hdi_hi")))
    term_diag <- posterior::summarise_draws(posterior::subset_draws(x, variable = terms[[label]]),
                                          "rhat", "ess_bulk", "ess_tail")
    details <- c(list(converged = diag$converged, divergences = diag$divergences),
                 as.list(term_diag[1L, c("rhat", "ess_bulk", "ess_tail")]))
    for (kind in names(stats)) {
      add(paste0(id, "_", kind), stats[[kind]], "mcmc", mcse = ses[[kind]], diagnostics = details,
          seed = seed, n = nobs(fit))
    }
  }
}

for (i in seq_along(exprs <- parse(file, keep.source = TRUE))) {
  x <- exprs[[i]]
  line <- as.integer(attr(exprs, "srcref")[[i]])[1L]
  is_assignment <- rhs_name(x) %in% c("<-", "=")
  name <- if (is_assignment && is.symbol(x[[2L]])) as.character(x[[2L]]) else ""
  is_fit <- is_assignment && rhs_name(x[[3L]]) == "brm"
  if (is_fit) {
    if (!name %in% model_ids) next
    call <- x[[3L]]
    model_data <- safely(eval(call$data, e), line)
    if (is.data.frame(model_data)) {
      add_flow(name, model_data, line, "data supplied to brm")
      if (stage == "meta" && endsWith(name, "_H1_Model")) {
        candidates <- Filter(function(g) fit_name(g, 1) == name, stage_groups)
        stopifnot(length(candidates) == 1L)
        g <- candidates[[1L]]
        formula <- call[[2L]]
        responses <- all.vars(formula[[2L]])
        predictors <- all.vars(formula[[3L]])
        stopifnot(length(responses) == length(g$outcomes))
        # Tables 9 and 10 give N for each outcome. The joint model N is recorded below.
        for (j in seq_along(responses)) {
          n <- sum(complete.cases(model_data[c(responses[j], predictors)]))
          add(paste(g$table, names(g$outcomes)[j], "n", sep = "_"), n)
        }
      }
    }
    seeds[[paste(stage, name, sep = ".")]] <- call$seed
    if (!do_fit) next
    fit_seed <- 20261209L + 10000L * match(stage, names(groups)) + line
    seeds[[paste(stage, name, "R_start", sep = ".")]] <- fit_seed
    set.seed(fit_seed)
    target_fit <- file.path(work, paste0(stage, "-", name, ".rds"))
    save_part()
    message("Fitting ", stage, " ", name, " (source line ", line, ")")
    fit <- safely({
      if (file.exists(target_fit)) readRDS(target_fit) else {
        result <- eval(call, e)
        tmp <- tempfile(tmpdir = work)
        saveRDS(result, tmp)
        stopifnot(file.rename(tmp, target_fit))
        result
      }
    }, line)
    if (!inherits(fit, "brmsfit")) {
      if (exists(name, e, inherits = FALSE)) rm(list = name, envir = e)
      next
    }
    assign(name, fit, envir = e)
    seeds[[paste(stage, name, "actual", sep = ".")]] <-
      as.integer(vapply(fit$fit@stan_args, function(a) as.numeric(a$seed), 0))
    row_flow[[length(row_flow) + 1L]] <- list(stage = stage, step = "complete cases in brm",
                                             object = name, line = line, n = nobs(fit))
    if (endsWith(name, "_H1_Model")) {
      g <- Filter(function(g) fit_name(g, 1) == name, stage_groups)[[1L]]
      safely({
        draws <- posterior::as_draws_array(fit)
        add_posterior(g, fit, draws, fit_diagnostics(draws, fit), call$seed)
      }, line)
    }
    save_part()
    next
  }
  if (rhs_name(x) == "bayes_factor") {
    if (!do_fit) next
    matches <- Filter(function(g) identical(as.character(x[[2L]]), fit_name(g, 0)) &&
                                    identical(as.character(x[[3L]]), fit_name(g, 1)), stage_groups)
    if (!length(matches)) next
    g <- matches[[1L]]
    safely({
      fits <- lapply(fit_name(g, 0:1), get, envir = e, inherits = FALSE)
      seed <- 20261209L + 100L * match(stage, names(groups)) + line
      set.seed(seed)
      # Same two default bridge calls as brms::bayes_factor, retaining
      # the bridge objects to obtain their numerical error estimates.
      bridges <- lapply(fits, brms::bridge_sampler)
      bf <- bridgesampling::bf(bridges[[1L]], bridges[[2L]])$bf
      errors <- vapply(bridges, function(b) bridgesampling::error_measures(b)$cv, 0)
      checks <- lapply(fits, function(fit) fit_diagnostics(posterior::as_draws_array(fit), fit))
      diagnostics <- list(converged = all(vapply(checks, `[[`, FALSE, "converged")),
                          null = checks[[1L]], alternative = checks[[2L]],
                          bridge_cv = unname(errors))
      for (id in bf_ids(g)) add(id, bf, "bridge_sampling", mcse = bf * sqrt(sum(errors^2)),
                                diagnostics = diagnostics, seed = seed)
      seeds[[paste(stage, g$model, "bridge", sep = ".")]] <- seed
    }, line)
    for (model in intersect(fit_name(g, 0:1), ls(e))) rm(list = model, envir = e)
    save_part()
    next
  }
  # Retain original data transformations, tests and prior declarations.
  # Ancillary post-fit expressions cannot contribute to any registered target.
  calls <- all.names(x)
  if (any(grepl("_Model", calls, fixed = TRUE)) || rhs_name(x) %in%
      c("save.image", "write.csv", "pdf", "png", "dev.off")) next
  if (stage == "meta" && line > 1570L) break
  safely({
    output <- withVisible(eval(x, e))
    if (output$visible) print(output$value)
    if (nzchar(name) && is.data.frame(output$value) &&
        rhs_name(x[[3L]]) %in% c("subset", "read_excel", "read_spss", "read.csv", "rbind")) {
      add_flow(name, output$value, line)
    }
  }, line)
}
safely(add_deterministic(), NA_integer_)
save_part()
