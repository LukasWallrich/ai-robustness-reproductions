# G-fit is checked on every completed fit. Interruptions and execution errors
# propagate, leaving the pending record in place.
fit_gate <- function(f) {
  X <- getME(f, "X")
  conv <- f@optinfo$conv
  bad <- !grepl("boundary \\(singular\\) fit", conv$lme4$messages)
  full <- !length(attr(X, "col.dropped")) && qr(X)$rank == ncol(X)
  finite <- all(is.finite(c(fixef(f), sqrt(diag(vcov(f))))))
  list(pass = isTRUE(conv$opt == 0) && !any(bad) && full && finite,
       optimizer_code = conv$opt, convergence_issues = sum(bad), full_rank = full,
       finite = finite, singular = isSingular(f), n_rows = nobs(f))
}

mixed <- function(formula, data, reml = TRUE, bobyqa = FALSE) {
  fit <- function(use_bobyqa) {
    ctrl <- if (use_bobyqa) lmerControl(optimizer = "bobyqa", optCtrl = list(maxfun = 2e5)) else lmerControl()
    fits <- lapply(data, function(d) lmerTest::lmer(formula, data = d, REML = reml, control = ctrl))
    checks <- lapply(fits, fit_gate)
    list(fits = fits, pass = all(vapply(checks, "[[", TRUE, "pass")), diagnostics = list(slices = checks))
  }
  a <- fit(bobyqa)
  if (!a$pass && !bobyqa) {
    initial <- a$diagnostics$slices
    a <- fit(TRUE)
    a$diagnostics$primary <- initial
    problems <- unique(unlist(lapply(initial, function(g) {
      c(if (g$optimizer_code != 0) "optimiser code",
        if (g$convergence_issues > 0) "convergence message",
        if (!g$full_rank) "rank deficiency", if (!g$finite) "nonfinite estimate or standard error")
    })))
    a$fallback <- c("F-opt" = paste("G-fit failed on", paste(problems, collapse = " and ")))
  }
  a
}

cell <- function(anchor, alternative, ..., failed = NULL, cause = "failed_diagnostics",
                 fallback = NULL, gate = list()) {
  fits <- list(...)
  if (any(vapply(fits, function(f) !f$pass, TRUE))) failed <- "G-fit failed after the optimiser refit"
  steps <- c(do.call(c, lapply(fits, function(f) f$fallback)), fallback)
  ok <- is.null(failed)
  out <- list(evidence_status = if (ok) "eligible" else "infeasible",
              route = if (length(steps)) tail(names(steps), 1) else "primary",
              gate = c(list(pass = ok), gate), anchor = anchor, alternative = alternative)
  if (length(steps)) out$primary_gate <- list(fit_completed = TRUE, pass = FALSE,
      observed = paste(unique(unname(steps)), collapse = ", "))
  if (!ok) {
    out$cause <- cause
    out$reason <- failed
  }
  out
}

interval <- function(q, se, df, family = 1) {
  tail_p <- .025 / family
  q + qt(c(tail_p, 1 - tail_p), df) * se
}
estimate <- function(q, se, df) {
  list(estimate = unname(q), se = unname(se), df = df, ci = interval(q, se, df),
       ci_level = 95, ci90 = q + qt(c(.05, .95), df) * se,
       p = unname(2 * pt(-abs(q / se), df)))
}
pool <- function(q, u, df, k = 1) {
  if (length(q) == 1) return(estimate(q, sqrt(u), df))
  ps <- mice::pool.scalar(q, u, n = mean(df) + k, k = k)
  z <- estimate(ps$qbar, sqrt(ps$t), ps$df)
  z$df_complete <- mean(df)
  if (length(df) > 1) z$df_range <- range(df)
  z
}
contrast <- function(a, weights, satt = FALSE) {
  if (!a$pass) return(NULL)
  values <- vapply(a$fits, function(f) {
    b <- fixef(f)
    L <- setNames(numeric(length(b)), names(b))
    stopifnot(all(names(weights) %in% names(b)))
    L[names(weights)] <- weights
    df <- if (satt) lmerTest::contest1D(f, L)$df else df.residual(f)
    c(sum(L * b), as.numeric(L %*% as.matrix(vcov(f)) %*% L), df)
  }, numeric(3))
  pool(values[1, ], values[2, ], values[3, ])
}
bonf <- function(x, family) {
  x$bonferroni_ci <- interval(x$estimate, x$se, x$df, family)
  x$family_size <- family
  x
}
benchmark <- function(z) {
  if (is.null(z)) return(NULL)
  z$point_margin <- .20
  z$sd_margin <- .10 * sd(obs$acceptance, na.rm = TRUE)
  z$inside_points <- all(abs(z$ci90) < z$point_margin)
  z$inside_sd <- all(abs(z$ci90) < z$sd_margin)
  z
}
absence <- function(pair, satt = FALSE) {
  list(m1_cp_vs_ai = benchmark(contrast(pair$M1, c(ent_cp = 1), satt)),
       m2_male_vs_female = benchmark(contrast(pair$M2, c(agent_male = 1), satt)),
       m2_names_vs_serial = benchmark(contrast(pair$M2, c(agent_male = .5, serialnr = -1), satt)))
}
cr2 <- function(a, data, term) {
  tab <- do.call(rbind, Map(function(f, d) {
    V <- clubSandwich::vcovCR(f, cluster = d$deck_nr, type = "CR2")
    ct <- clubSandwich::coef_test(f, vcov = V, test = "Satterthwaite", coefs = term)
    data.frame(estimate = ct$beta, se = ct$SE, df = ct$df_Satt)
  }, a$fits, data))
  z <- pool(tab$estimate, tab$se^2, tab$df)
  z$slices <- tab
  z
}
