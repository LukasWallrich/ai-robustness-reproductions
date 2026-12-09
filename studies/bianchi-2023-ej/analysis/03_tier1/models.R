# Count and index estimation samples explicitly. The same row ordering is used for
# every cluster vector and for post-estimation contrasts.
ssc_stata <- ssc(K.fixef = "nonnested", K.adj = TRUE, G.adj = TRUE, t.df = "min")
unadjusted <- ssc(K.adj = FALSE, G.adj = FALSE)
plan <- jsonlite::read_json("protocol/checks.json")
plan_sha <- strsplit(system2("sha256sum", "protocol/checks.json", stdout = TRUE), " ")[[1]][1]
reproduced <- jsonlite::read_json("results/repro_anchor.json")$values
published <- jsonlite::read_json("results/concordance.json")$values
reset <- function() {
    fits_meta <<- samples <<- checked_targets <<- list()
}
reset()
record_sample <- function(d, complete, fitted, singleton) {
    file <- d$source_file[1]
    counts <- copy(sample_counts[[file]])
    for (stage in c("complete", "fitted", "singleton")) {
        rows <- get(stage)
        counts[, (stage) := 0L]
        part <- d[rows, .(n = .N), by = .(sample_arm, year)]
        counts[part, on = .(sample_arm, year), (stage) := i.n]
    }
    # Reuse identical arm/year counts across specifications.
    entry <- list(source = file, by_arm_year = as.data.frame(counts))
    idx <- match(TRUE, vapply(samples, identical, logical(1), entry))
    if (is.na(idx)) {
        idx <- length(samples) + 1L
        samples[[idx]] <<- entry
    }
    idx
}
fit_model <- function(id, d, y, x, fe, poisson = FALSE, offset = NULL) {
    fields <- unique(c(y, x, fe, "pro_com", "lat", "lng", if (!is.null(offset)) all.vars(offset)))
    model_fields <- setdiff(fields, c("lat","lng"))
    complete <- which(complete.cases(d[, ..model_fields]))
    dat <- d[complete, ..fields]
    fml <- as.formula(paste(y, "~", paste(x, collapse = " + "), "|", paste(fe, collapse = " + ")))
    args <- list(fml = fml, data = dat, vcov = ~pro_com, ssc = unadjusted, fixef.tol = 1e-8,
                 nthreads = 1L, data.save = TRUE, notes = FALSE)
    if (poisson) {
        fit <- do.call(fepois, c(args, list(fixef.rm = "perfect_fit", glm.iter = 1000, glm.tol = 1e-8, offset = offset)))
    } else {
        fit <- do.call(feols, c(args, list(fixef.rm = "singletons")))
    }
    rows <- complete[obs(fit)]
    singleton <- setdiff(complete, rows)
    if (poisson && length(singleton)) {
        remaining <- complete
        repeat {
            take <- rep(TRUE, length(remaining))
            for (f in fe) {
                v <- d[[f]][remaining]
                take <- take & (duplicated(v) | duplicated(v, fromLast = TRUE))
            }
            if (all(take)) break
            remaining <- remaining[take]
        }
        singleton <- setdiff(complete, remaining)
    }
    smp <- record_sample(d, complete, rows, singleton)
    df_info <- cluster_dof(d[rows, unique(c(fe, "pro_com")), with = FALSE], fe, "pro_com", length(coef(fit)))
    mat <- vcov(fit, vcov_fix = FALSE) * df_info$multiplier
    result <- list(id = id, b = coef(fit), v = mat, df = df_info$groups-1L, rows = rows, complete = complete,
                   fe = fe, fit = fit, x = x, y = y, n = length(rows), source = d$source_file[1])
    fits_meta[[id]] <<- list(outcome = y, regressors = as.list(x), fixed_effects = as.list(fe),
        estimator = if (poisson) "PPML" else "OLS", sample_index = smp, n = length(rows),
        clusters = df_info$groups, df = result$df, omitted = as.list(setdiff(x,names(result$b))),
        converged = !identical(fit$convStatus, FALSE))
    result
}
# Fit on the same rows and change covariance only. fixest applies inclusion–
# exclusion for the two-way covariance. Reproduce reghdfe's single-way CR1.
recluster <- function(m, d, vars) {
    rows <- d[m$rows, unique(c(m$fe, vars)), with = FALSE]
    stopifnot(!anyNA(rows))
    groups <- lapply(vars, function(v) d[[v]][m$complete])
    if (length(vars) == 1L) {
        df_info <- cluster_dof(rows, m$fe, vars, length(m$b))
        m$v <- vcov(m$fit, cluster = groups, ssc = unadjusted, vcov_fix = FALSE) * df_info$multiplier
    } else {
        m$v <- vcov(m$fit, cluster = groups, ssc = ssc_stata, vcov_fix = FALSE)
    }
    m$df <- min(vapply(rows[, ..vars], uniqueN, integer(1))) - 1L
    m
}
contrast_at <- function(m, terms, weights = rep(1, length(terms)), level = 95) {
    ans <- list(fit = m$id, estimate = NA_real_, se = NA_real_, ci = c(NA_real_, NA_real_),
                ci_level = level, df = m$df)
    if (!all(terms %in% names(m$b))) return(ans)
    b <- sum(m$b[terms] * weights)
    variance <- drop(crossprod(weights, m$v[terms, terms, drop = FALSE] %*% weights))
    se <- if (is.finite(variance) && variance >= 0) sqrt(variance) else NA_real_
    interval <- function(l) b + c(-1,1) * qt((1 + l/100)/2, m$df) * se
    other <- if (level == 95) 90 else 95
    modifyList(ans, list(estimate = b, se = se, ci = interval(level), p = 2*pt(-abs(b/se), m$df),
                         other_ci = interval(other), other_ci_level = other))
}
scale_contrast <- function(z, fun) {
    z$estimate <- fun(z$estimate)
    z$ci <- fun(z$ci)
    z$other_ci <- fun(z$other_ci)
    z$se <- NULL
    z
}
identified <- function(z) is.finite(z$estimate) && all(is.finite(z$ci)) && diff(z$ci) > 0
cell <- function(a, b, ok = TRUE, cause = "nonidentified", reason = "The contrast has no finite positive sampling variance.",
                 route = "primary", primary = NULL, ...) {
    ok <- isTRUE(ok) && identified(a) && identified(b)
    z <- list(evidence_status = if (ok) "eligible" else "infeasible", route = route,
              gate = list(pass = ok, ...), anchor = a, alternative = b)
    if (!ok) { z$cause <- cause; z$reason <- reason }
    if (!is.null(primary)) z$primary_gate <- primary
    z
}
# Table 5, journal p. 1758, column 4. These entries are required by G0
# in the province-year check in addition to the Step 1 reproduction targets.
additional_printed <- c(t5_sharebelow3nursery_py_b=1.376,t5_sharebelow3nursery_py_se=.568,
    t5_sharepopnursery_py_b=.039,t5_sharepopnursery_py_se=.010,
    t5_ihstpupils_py_b=.149,t5_ihstpupils_py_se=.033,t5_revtransfers_py_b=-16.759,t5_revtransfers_py_se=5.966)
audit_target <- function(key, value) {
    orig <- published[[key]]$original
    if (is.null(orig) && key %in% names(additional_printed)) {
        orig <- list(value=additional_printed[[key]],decimals=3L)
    }
    if (is.null(orig)) return(invisible(NULL))
    stated <- as.numeric(sub("%","",orig$value, fixed = TRUE))
    tol <- 0.5 * 10^(-as.numeric(orig$decimals))
    z <- list(target = key, printed = stated, rerun = value, half_printed_unit = tol,
              exact = abs(value-stated) <= tol, step3_anchor = reproduced[[key]]$value)
    checked_targets[[key]] <<- z
    invisible(z)
}
table_ids <- c(tax="revlocaltax", transfers="revtransfers", pupils="pupils", ihst="ihstpupils",
    share_below3="sharebelow3nursery", share_pop="sharepopnursery", has_nursery="hasnursery",
    nursery_spend="nurseryspend", public_nursery="publicnursery", local_services="localservices", local_dev="localdev")
audit_base <- function(m, p, key, geo = "ry") {
    if (p == "L") {
        if (key == "lf" && geo == "ry") for (i in 5:6) audit_target(paste0("txt_p24_womenlf_",years[i],"_b"), m$b[[events[i]]])
    } else {
        z <- contrast_at(m, terms_x(p)[1])
        prefix <- paste("t5", table_ids[[key]], geo, sep="_")
        audit_target(paste0(prefix,"_b"), z$estimate)
        audit_target(paste0(prefix,"_se"), z$se)
    }
}
estimates <- function(m, p, key) {
    if (p != "L") return(setNames(list(contrast_at(m, terms_x(p)[1])), key))
    z <- setNames(lapply(seq_along(years), function(i) contrast_at(m, events[i], level=90)), paste(key,years,sep="_"))
    if (key == "gap_emp") z$gap_emp_post <- contrast_at(m, events[5:6], c(-.5,-.5),90)
    z
}
pretest <- function(m) {
    if (!all(events[1:4] %in% names(m$b))) return(list(status = "nonidentified"))
    testparm(m, events[1:4])
}
save_json <- function(z, path) {
    temp <- tempfile(tmpdir = dirname(path))
    on.exit(unlink(temp))
    jsonlite::write_json(z, temp, digits = NA, na = "null", null = "null", auto_unbox = TRUE, pretty = TRUE)
    stopifnot(file.rename(temp, path))
}

