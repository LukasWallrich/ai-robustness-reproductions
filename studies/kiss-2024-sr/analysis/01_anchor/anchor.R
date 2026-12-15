main <- function() {
    lock <- jsonlite::fromJSON("env/renv.lock")
    packages <- c("jsonlite", "readxl", "lme4", "lmerTest")
    versions <- setNames(vapply(packages, function(package) {
        version <- packageDescription(package, fields = "Version")
        stopifnot(identical(version, lock$Packages[[package]]$Version))
        version
    }, character(1)), packages)
    stopifnot(identical(as.character(getRversion()), lock$R$Version))

    # The target contract uses two-space indentation for keys under values.
    lines <- grep("^  [A-Za-z0-9_]+:$", readLines("intake/targets.yaml"), value = TRUE)
    ids <- sub("^  (.*):$", "\\1", lines)
    stopifnot(length(ids) > 0L, !anyDuplicated(ids))
    pending <- list(value = NULL, cause_code = "pending", cause = "Anchor analysis not implemented.")
    values <- setNames(rep(list(pending), length(ids)), ids)
    row_flow <- list()
    diagnostics <- list()
    warnings <- list()
    seeds <- list()
    rng <- c("Mersenne-Twister", "Inversion", "Rejection")
    draws <- 5000L

    put <- function(id, result) {
        stopifnot(id %in% ids, identical(values[[id]], pending))
        values[[id]] <<- result
    }

    record_warning <- function(model, messages) {
        for (message in unique(trimws(messages))) {
            warnings[[length(warnings) + 1L]] <<- list(model = model, message = message)
            cat(model, "-", message, "\n")
        }
    }

    fit_mixed <- function(id, formula, data, coefficient) {
        messages <- character()
        fit <- withCallingHandlers(
            lmerTest::lmer(formula, data = data, REML = TRUE, na.action = na.omit),
            message = function(condition) {
                messages <<- c(messages, conditionMessage(condition))
                invokeRestart("muffleMessage")
            },
            warning = function(condition) {
                messages <<- c(messages, conditionMessage(condition))
                invokeRestart("muffleWarning")
            }
        )
        table <- coef(summary(fit, ddf = "Satterthwaite"))
        stats <- setNames(table[coefficient, ], c("b", "se", "df", "t", "p"))
        optimizer <- fit@optinfo
        singular <- lme4::isSingular(fit)
        codes <- c(optimizer$conv$opt, optimizer$conv$lme4$code)
        model_frame <- model.frame(fit)
        row_flow[[id]] <<- list(input_rows = nrow(data), fitted_rows = nobs(fit),
                               omitted_rows = nrow(data) - nobs(fit),
                               participants = length(unique(model_frame$subject)))
        re <- lme4::VarCorr(fit)
        diagnostics[[id]] <<- list(
            converged = all(is.finite(stats)) && all(codes == 0),
            singular = singular, fixed_effect_rank = ncol(lme4::getME(fit, "X")),
            optimizer = optimizer$optimizer, optimizer_status = optimizer$conv$opt,
            convergence_code = optimizer$conv$lme4$code,
            random_intercept_sd = as.list(vapply(re, function(term) {
                as.numeric(attr(term, "stddev"))
            }, numeric(1))),
            residual_sd = sigma(fit)
        )
        record_warning(id, c(messages, optimizer$warnings, optimizer$conv$lme4$messages))
        cat(id, "- fit", nobs(fit), "rows\n")
        for (stat in names(stats)) {
            entry <- if (is.finite(stats[[stat]])) {
                list(value = stats[[stat]], method = "optimizer",
                     se = if (stat == "b") stats[["se"]] else NULL,
                     diagnostics = diagnostics[[id]])
            } else {
                list(value = NULL, cause_code = "failed_diagnostics",
                     cause = "Mixed model returned a non-finite coefficient statistic.")
            }
            put(paste(id, stat, sep = "_"), entry)
        }
    }

    load_trials <- function(experiment) {
        path <- sprintf("data/raw/Experiment %d/Raw data.xlsx", experiment)
        d <- readxl::read_excel(path, sheet = "raw data",
                               col_types = c("numeric", "numeric", "logical",
                                             rep("numeric", 5L), "logical", "logical"))
        expected <- c("id", "reaction time", if (experiment == 1L) "no-go trial" else "no_go",
                      if (experiment == 1L) "thought probe" else "thought_response",
                      "arousal", "mood", "trial number", "block number",
                      "music-present", "presentation order")
        stopifnot(identical(tolower(names(d)), expected))
        names(d) <- c("subject", "rt", "no_go", "state", "arousal", "mood", "trial",
                      "block", "music", "sequence")
        d <- as.data.frame(d)
        stopifnot(all(complete.cases(d[c("subject", "trial", "block", "music", "sequence")])),
                  all(d$trial %in% 1:34), all(d$block %in% 1:5),
                  all(is.na(d$state) | d$state %in% 1:4),
                  all(is.na(d$mood) | d$mood %in% 1:5),
                  all(is.na(d$arousal) | d$arousal %in% 1:5),
                  all(is.na(d$no_go) | d$no_go))
        d$subject <- factor(d$subject)
        d$sequence <- factor(d$sequence)
        d$trial_index <- 34 * (d$block - 1) + d$trial
        stopifnot(!anyDuplicated(d[c("subject", "music", "trial_index")]))
        d$trial_centered <- d$trial_index - 85.5
        d$music_absent <- as.integer(!d$music)
        d$rt <- d$rt * 1000
        d$no_go <- !is.na(d$no_go)
        d
    }

    path_product <- function(y, x, mediators, binary) {
        design <- cbind(1, x)
        product <- 1
        for (i in seq_len(ncol(mediators))) {
            fit <- lm.fit(design, mediators[, i])
            product <- product * tail(fit$coefficients, 1L)
            design <- cbind(design, mediators[, i])
        }
        if (binary) {
            # Separation and other fit warnings invalidate a resample.
            outcome <- tryCatch(
                glm.fit(design, y, family = binomial()),
                warning = function(condition) NULL
            )
            if (is.null(outcome) || !outcome$converged || outcome$boundary) return(NA_real_)
        } else {
            outcome <- lm.fit(design, y)
        }
        product * tail(outcome$coefficients, 1L)
    }

    fit_mediation <- function(id, trials, outcome, mediator_names, seed) {
        binary <- outcome != "rt"
        if (binary) {
            other_state <- c(mwtf = 2L, mwed = 3L)[[outcome]]
            eligible <- trials[trials$state %in% c(1L, other_state), ]
            y <- as.integer(eligible$state == other_state)
        } else {
            eligible <- trials
            y <- eligible$rt
        }
        x <- as.integer(eligible$music)
        mediators <- as.matrix(eligible[mediator_names])
        keep <- complete.cases(y, x, mediators)
        x <- x[keep]
        y <- y[keep]
        mediators <- mediators[keep, , drop = FALSE]
        n <- length(y)
        row_flow[[id]] <<- list(
            input_rows = nrow(trials), eligible_rows = nrow(eligible),
            fitted_rows = n, omitted_incomplete_rows = sum(!keep),
            participants = length(unique(eligible$subject[keep])),
            music_present_rows = sum(x), music_absent_rows = n - sum(x),
            outcome_events = if (binary) sum(y) else NULL
        )
        seeds[[id]] <<- seed
        set.seed(seed, kind = rng[1L], normal.kind = rng[2L], sample.kind = rng[3L])

        estimate <- path_product(y, x, mediators, binary)
        boot <- rep(NA_real_, draws)
        valid <- 0L
        failed <- 0L
        while (is.finite(estimate) && valid < draws && failed < draws) {
            ii <- sample.int(n, n, replace = TRUE)
            result <- path_product(y[ii], x[ii], mediators[ii, , drop = FALSE], binary)
            if (is.finite(result)) {
                valid <- valid + 1L
                boot[valid] <- result
            } else {
                failed <- failed + 1L
            }
        }

        converged <- valid == draws
        diagnostics[[id]] <<- list(
            converged = converged, full_sample_fit_valid = is.finite(estimate),
            bootstrap_requested = draws, bootstrap_valid = valid,
            bootstrap_failed = failed, bootstrap_attempted = valid + failed,
            seed = seed, ci_level = 0.95,
            bootstrap_sd = if (converged) sd(boot) else NULL
        )
        if (failed > 0L) record_warning(id, sprintf("%d invalid bootstrap resamples.", failed))
        if (!converged) record_warning(id, "Could not obtain the requested number of valid bootstrap resamples.")
        cat(id, "- fit", n, "rows and", valid, "valid resamples\n")

        probs <- c(0.025, 0.975)
        ci <- if (converged) quantile(boot, probs, type = 7, names = FALSE) else rep(NA_real_, 2L)
        prob_se <- sqrt(probs * (1 - probs) / draws)
        limit_mcse <- if (converged) {
            (quantile(boot, probs + prob_se, type = 7, names = FALSE) -
                quantile(boot, probs - prob_se, type = 7, names = FALSE)) / 2
        } else {
            rep(NA_real_, 2L)
        }
        target_values <- setNames(c(estimate, ci), c("ie", "ci_lo", "ci_hi"))
        mcse <- c(0, limit_mcse)
        for (i in seq_along(target_values)) {
            entry <- if (is.finite(target_values[i])) {
                list(value = unname(target_values[i]), method = "bootstrap",
                     mcse = mcse[i], diagnostics = diagnostics[[id]])
            } else {
                list(value = NULL, cause_code = "failed_diagnostics",
                     cause = "The path fit or percentile bootstrap did not return a finite result.",
                     diagnostics = diagnostics[[id]])
            }
            put(paste(id, names(target_values)[i], sep = "_"), entry)
        }
    }

    rt_excluded <- 0L
    for (experiment in 1:2) {
        prefix <- paste0("e", experiment)
        trials <- load_trials(experiment)
        probes <- trials[!is.na(trials$state), ]
        go <- trials[!trials$no_go, ]
        rt_valid <- !is.na(go$rt) & go$rt >= 100 & go$rt <= 5000
        rt <- go[rt_valid, ]
        below <- sum(go$rt < 100, na.rm = TRUE)
        above <- sum(go$rt > 5000, na.rm = TRUE)
        rt_excluded <- rt_excluded + below + above
        conditions <- table(trials$subject, trials$music)
        participants <- sum(rowSums(conditions > 0) == 2L)
        row_flow[[prefix]] <- list(
            raw_rows = nrow(trials), raw_participants = nlevels(trials$subject),
            participants_with_both_conditions = participants,
            probe_rows = nrow(probes), non_probe_rows = nrow(trials) - nrow(probes),
            go_rows = nrow(go), no_go_rows = sum(trials$no_go),
            go_missing_rt = sum(is.na(go$rt)), go_rt_below_100_ms = below,
            go_rt_above_5000_ms = above, go_retained_rt = nrow(rt),
            no_go_rt_below_100_ms = sum(trials$no_go & trials$rt < 100, na.rm = TRUE),
            no_go_rt_above_5000_ms = sum(trials$no_go & trials$rt > 5000, na.rm = TRUE)
        )
        put(paste0(prefix, "_n_participants"), list(value = participants, method = "closed_form"))

        state_codes <- c(mw = 1L, tf = 2L, ed = 3L)
        music_formula <- response ~ music_absent + trial_centered + (1 | subject) + (1 | sequence)
        for (state in names(state_codes)) {
            probes$response <- as.integer(probes$state == state_codes[[state]])
            fit_mixed(paste(prefix, state, "music", sep = "_"), music_formula, probes, "music_absent")
        }
        rt$response <- rt$rt
        fit_mixed(paste0(prefix, "_rt_music"), music_formula, rt, "music_absent")
        for (rating in c("mood", "arousal")) {
            probes$response <- probes[[rating]]
            fit_mixed(paste(prefix, rating, "music", sep = "_"), music_formula, probes, "music_absent")
        }
        probes$state_factor <- factor(probes$state, levels = c(2L, 1L, 3L, 4L),
                                      labels = c("tf", "mw", "ed", "mb"))
        fit_mixed(paste0(prefix, "_arousal_tf_vs_ed"),
                  arousal ~ state_factor + (1 | subject), probes, "state_factored")

        paths <- list(med_mood = "mood", med_arousal = "arousal",
                      ser_ma = c("mood", "arousal"), ser_am = c("arousal", "mood"))
        for (path in names(paths)) {
            for (outcome in c("mwtf", "mwed", "rt")) {
                id <- paste(prefix, path, outcome, sep = "_")
                if (!paste0(id, "_ie") %in% ids) next
                seed <- 20260400L + 100L * experiment + 10L * match(path, names(paths)) +
                    match(outcome, c("mwtf", "mwed", "rt"))
                fit_mediation(id, if (outcome == "rt") rt else probes, outcome, paths[[path]], seed)
            }
        }
    }
    put("rt_excluded_points", list(value = rt_excluded, method = "closed_form"))

    result <- list(
        anchor_mode = "methods_recode", original_lang = "none",
        values = values, warnings = unname(warnings),
        row_flow = unname(Map(function(stage, counts) c(list(stage = stage), counts),
                              names(row_flow), row_flow)),
        diagnostics = diagnostics, seeds = seeds,
        environment = list(r_version = as.character(getRversion()), platform = R.version$platform,
                           packages = as.list(versions), rng = rng,
                           blas = unname(extSoftVersion()["BLAS"]))
    )
    path <- tempfile("repro_anchor-", tmpdir = "results", fileext = ".json")
    on.exit(unlink(path), add = TRUE)
    jsonlite::write_json(result, path, auto_unbox = TRUE, digits = 17, null = "null", pretty = TRUE)
    stopifnot(file.rename(path, "results/repro_anchor.json"))
    unfinished <- ids[vapply(values, identical, logical(1), pending)]
    if (length(unfinished)) stop("Pending targets: ", paste(unfinished, collapse = ", "))
    cat("Exported", length(values), "targets to results/repro_anchor.json\n")
}

main()
