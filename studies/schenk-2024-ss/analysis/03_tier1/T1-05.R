# Expected rating = 1 + sum of the six cumulative exceedance probabilities.
rating_gap <- function(theta, X, rule) {
  eta <- drop(X %*% theta[7:22])
  slope <- theta[6 + match("status_high", colnames(X))]
  low <- eta + (1 - X[, "status_high"]) * slope
  sum(vapply(seq_len(nrow(rule)), function(i) {
    logits <- outer(low + exp(theta[23]) * rule[i, "z"], theta[1:6], "-")
    rule[i, "w"] * mean(rowSums(plogis(logits + slope) - plogis(logits)))
  }, 0.0))
}

ordinal_slice <- function(d, nAGQ, rule) {
  d$rating <- ordered(d$acceptance, levels = 1:7)
  d$age <- d$age - mean(d$age)
  d$education_years <- d$education_years - mean(d$education_years)
  d$hhincome <- (d$hhincome - mean(d$hhincome)) / 1000
  form <- update(models$M2, rating ~ .)
  fit <- ordinal::clmm(form, data = d, link = "logit", threshold = "flexible",
                       nAGQ = nAGQ, Hess = TRUE, control = ordinal::clmm.control(method = "ucminf"))
  info <- summary(fit)$info
  code <- fit$optRes$convergence
  grad <- as.numeric(info$max.grad)
  cond <- as.numeric(info$cond.H)
  V <- vcov(fit)
  increasing <- all(diff(fit$alpha) > 0)
  finite <- all(is.finite(sqrt(diag(V))))
  failures <- c(convergence = !code %in% c(1, 2, 4), gradient = !is.finite(grad) || grad >= 1e-4,
                Hessian = !is.finite(cond) || cond >= 1e6)
  out <- list(code = code, max_gradient = grad, condition = cond, increasing = increasing,
              finite_se = finite, failed = as.list(names(failures)[failures]),
              pass = !any(failures) && increasing && finite)
  # Retain finite estimates for diagnostic reporting even when the gate fails.
  if (finite && increasing) {
    X <- model.matrix(nobars(form), d)[, -1, drop = FALSE]
    theta <- c(fit$alpha, fit$beta, log(as.numeric(fit$ST[[1]])))
    stopifnot(length(theta) == 23, identical(names(fit$beta), colnames(X)),
              identical(names(theta)[1:22], colnames(V)[1:22]), all(dim(V) == 23))
    out$ame <- rating_gap(theta, X, rule)
    J <- numDeriv::jacobian(rating_gap, theta, X = X, rule = rule)
    out$variance <- drop(J %*% V %*% t(J))
    out$latent <- unname(fit$beta["status_high"])
    out$latent_variance <- V["status_high", "status_high"]
  }
  out
}

run_check <- function() {
  rule <- GHrule(21)
  moments <- c(sum(rule[, "w"]), sum(rule[, "w"] * rule[, "z"]^2))
  stopifnot(all(abs(moments - 1) < 1e-8))
  grid <- function(n) {
    message("Fitting ordinal slices with nAGQ = ", n)
    rows <- parallel::mclapply(sets$M2, ordinal_slice, nAGQ = n, rule = rule,
                               mc.cores = 4, mc.set.seed = FALSE)
    stopifnot(all(vapply(rows, function(r) is.list(r) && !is.null(r$pass), TRUE)))
    rows
  }
  primary <- grid(10)
  failed <- unique(unlist(lapply(primary, "[[", "failed")))
  steps <- NULL
  rows <- primary
  if (length(failed)) {
    steps <- c("F-laplace" = paste(failed, collapse = ", "))
    rows <- grid(1)
  }
  n <- nrow(sets$M2[[1]])
  summarise_grid <- function(grid) {
    passed <- vapply(grid, "[[", TRUE, "pass")
    pooled <- function(q, u) {
      if (!all(vapply(grid, function(r) !is.null(r[[q]]), TRUE))) return(NULL)
      pool(vapply(grid, "[[", 0.0, q), vapply(grid, "[[", 0.0, u), n - 23, k = 23)
    }
    list(gate_pass = all(passed), failed_slices = as.list(which(!passed)),
         ame = pooled("ame", "variance"), latent = pooled("latent", "latent_variance"))
  }
  selected <- summarise_grid(rows)
  ame <- reason <- NULL
  if (selected$gate_pass) {
    ame <- selected$ame
  } else {
    reason <- "The ordinal gradient exceeded the locked limit under both quadrature and Laplace estimation."
  }
  shares <- lapply(sets$M2, function(d) {
    tab <- table(d$status_high, factor(d$acceptance, levels = 1:7))
    list(bottom = as.numeric(prop.table(tab, 1)[1, ]), top = as.numeric(prop.table(tab, 1)[2, ]))
  })
  list(n_rows = n, cells = list(m2_status_clmm_ame = cell(status, ame, anchors$M2,
       failed = reason, fallback = steps)), levels = 1:7, category_shares = shares,
       diagnostic_only = list(primary = summarise_grid(primary), laplace = if (length(steps)) selected),
       gradient_limit = 1e-4, condition_limit = 1e6,
       quadrature = list(nodes = nrow(rule), weight_sum = moments[1], variance = moments[2]),
       primary = primary, laplace = if (length(steps)) rows)
}
