# Stata reader, varlists, row accounting and reghdfe inference.
load_dta <- function(name) {
    d <- haven::read_dta(file.path("data/raw", paste0(name, ".dta")))
    cat(sprintf("use %s: %d rows, %d columns\n", name, nrow(d), ncol(d)))
    as.data.table(d)
}

flow <- list()
fits <- list()
notes <- character()

record_flow <- function(id, before, after, step) {
    flow[[length(flow) + 1L]] <<- list(id = id, step = step,
                                     before = before, after = after, removed = before - after)
}

record_note <- function(message) {
    notes <<- c(notes, message)
    cat("Note:", message, "\n")
}

keep_rows <- function(d, keep, id, step) {
    out <- d[which(keep)]
    record_flow(id, nrow(d), nrow(out), step)
    out
}

# Stata numeric missing is greater than every nonmissing number.
drop_capital <- function(d, id) {
    keep_rows(d, is.na(d$capoluogo) | d$capoluogo != 1, id, "drop if capoluogo==1")
}

pre_reform <- function(d, id) {
    keep_rows(d, d$year <= 1992, id, "drop if year>1992")
}

keep_matched <- function(d, id, last_year = NULL) {
    d <- keep_rows(d, d$layer1_matched_bomb == 1 | d$layer1_matched_nobomb == 1,
                   id, "layer1_matched_bomb==1 | layer1_matched_nobomb==1")
    if (!is.null(last_year)) {
        d <- keep_rows(d, d$year <= last_year, id, paste("year <=", last_year))
    }
    d
}

# A Stata variable range is positional in the source dataset.
var_range <- function(d, first, last) {
    endpoints <- match(c(first, last), names(d))
    stopifnot(!anyNA(endpoints), endpoints[1L] <= endpoints[2L])
    names(d)[seq.int(endpoints[1L], endpoints[2L])]
}

# Count connected components of the two FE factors (reghdfe mobility groups).
mobility_groups <- function(a, b) {
    edges <- unique(data.table(a = match(a, unique(a)), b = match(b, unique(b))))
    na <- max(edges$a)
    edges[, b := b + na]
    parent <- seq_len(max(edges$b))
    for (k in seq_len(nrow(edges))) {
        i <- edges$a[k]
        j <- edges$b[k]
        while (parent[i] != i) {
            parent[i] <- parent[parent[i]]
            i <- parent[i]
        }
        while (parent[j] != j) {
            parent[j] <- parent[parent[j]]
            j <- parent[j]
        }
        parent[j] <- i
    }
    sum(parent == seq_along(parent))
}

# reghdfe default dof(all), categorical fixed effects and single-way clustering.
cluster_dof <- function(d, absorb, cluster, slopes) {
    levels <- vapply(d[, ..absorb], uniqueN, integer(1))
    nested <- vapply(absorb, function(fe) uniqueN(d, by = unique(c(fe, cluster))) == levels[[fe]],
                     logical(1))
    names(nested) <- absorb
    free <- which(!nested)
    redundant <- ifelse(nested, levels, as.integer(any(nested)))
    if (length(free) > 1L) {
        for (j in seq.int(2L, length(free))) {
            idx <- free[j]
            redundant[idx] <- max(vapply(free[seq_len(j - 1L)], function(i) {
                mobility_groups(d[[absorb[i]]], d[[absorb[idx]]])
            }, integer(1)))
        }
    }
    absorbed <- sum(levels - redundant)
    n <- nrow(d)
    groups <- uniqueN(d[[cluster]])
    stopifnot(groups > 1L, n > slopes + absorbed + any(nested))
    list(df = min(groups - 1L, n - slopes - absorbed), groups = groups,
         slope_df = slopes, absorbed_df = absorbed, nested_intercept = any(nested),
         fe_levels = as.list(levels), fe_redundant = as.list(redundant),
         nested = as.list(nested),
         multiplier = (n - 1) / (n - slopes - absorbed - any(nested)) * groups / (groups - 1))
}

reghdfe <- function(id, d, y, x, absorb, cluster = "pro_com", pre_end = 1992) {
    stopifnot(is.null(fits[[id]]))
    # Repeated identifiers in absorb() have one column space.
    absorb <- unique(absorb)
    fields <- unique(c(y, x, absorb, cluster))
    complete <- keep_rows(d, complete.cases(d[, ..fields]), id, "complete model variables")
    fml <- as.formula(paste(y, "~", paste(x, collapse = " + "), "|", paste(absorb, collapse = " + ")))
    fit <- withCallingHandlers(
        fixest::feols(fml, complete, vcov = reformulate(cluster), fixef.rm = "singleton",
                     fixef.tol = 1e-10, fixef.iter = 100000L, nthreads = 1L,
                     ssc = fixest::ssc(K.adj = FALSE, G.adj = FALSE), notes = FALSE),
        warning = function(w) record_note(paste(id, conditionMessage(w)))
    )
    sample <- complete[fixest::obs(fit)]
    record_flow(id, nrow(complete), nrow(sample), "iterative absorbed singleton removal")
    b <- coef(fit)
    omitted <- setdiff(x, names(b))
    if (length(omitted)) {
        record_note(paste(id, "collinear terms:", paste(omitted, collapse = ", ")))
    }
    dof <- cluster_dof(sample, absorb, cluster, length(b))
    v <- vcov(fit, vcov_fix = FALSE) * dof$multiplier
    se <- sqrt(diag(v))
    statistic <- b / se
    pre <- sample$year <= pre_end
    pre_y <- sample[[y]][which(pre)]
    fits[[id]] <<- list(outcome = y, regressors = x, fixed_effects = absorb, cluster = cluster,
                      n = nobs(fit), weight = "none", dof = dof,
                      convergence = list(converged = is.null(fit$convStatus) || isTRUE(fit$convStatus),
                                         iterations = unname(fit$iterations)),
                      omitted = omitted, r2 = as.numeric(fixest::r2(fit, "r2")),
                      summary = list(mean = mean(sample[[y]]), sd = sd(sample[[y]]),
                                     pre_n = length(pre_y), pre_mean = if (length(pre_y)) mean(pre_y),
                                     pre_sd = if (length(pre_y) > 1L) sd(pre_y)),
                      coefficients = lapply(names(b), function(term) {
                          list(term = term, b = b[[term]], se = se[[term]],
                               p = 2 * pt(-abs(statistic[[term]]), dof$df))
                      }))
    cat(sprintf("%s: N=%d, G=%d, absorbed df=%d, CR1=%.10g\n",
                id, nobs(fit), dof$groups, dof$absorbed_df, dof$multiplier))
    list(b = b, v = v, se = se, df = dof$df, n = nobs(fit), summary = fits[[id]]$summary)
}

testparm <- function(fit, terms) {
    terms <- intersect(terms, names(fit$b))
    q <- length(terms)
    b <- fit$b[terms]
    f <- as.numeric(crossprod(b, solve(fit$v[terms, terms, drop = FALSE], b))) / q
    list(f = f, p = pf(f, q, fit$df, lower.tail = FALSE), df_num = q, df_den = fit$df)
}

contrast <- function(fit, terms, level, zero_as_missing = FALSE) {
    b <- sum(fit$b[terms])
    se <- sqrt(sum(fit$v[terms, terms, drop = FALSE]))
    distance <- qt((1 + level) / 2, fit$df) * se
    numbers <- c(b = b, se = se, ci_lo = b - distance, ci_hi = b + distance)
    if (zero_as_missing) numbers[numbers == 0] <- NA_real_
    as.list(numbers)
}

# Stata xtile ... if year==1991, n(k), then by municipality: egen min().
top_tiles <- function(d, var, k, threshold) {
    r <- d$year == 1991 & !is.na(d[[var]])
    cutoffs <- unname(quantile(d[[var]][which(r)], seq_len(k - 1L) / k, type = 2))
    codes <- rep(NA_integer_, nrow(d))
    codes[which(r)] <- findInterval(d[[var]][which(r)], cutoffs, left.open = TRUE) + 1L
    by_city <- data.table(pro_com = d$pro_com, code = codes)[
        !is.na(code), .(code = min(code)), by = pro_com]
    municipality_code <- by_city$code[match(d$pro_com, by_city$pro_com)]
    list(top = as.integer(!is.na(municipality_code) & municipality_code > threshold),
         cutoffs = cutoffs)
}
