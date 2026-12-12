inference <- function(b, se, df = Inf) {
  critical <- qt(.975, df)
  list(b = unname(b), se = unname(se), df = if (is.finite(df)) df else NULL,
       p = unname(2 * pt(-abs(b / se), df)),
       ci_lo = unname(b - critical * se), ci_hi = unname(b + critical * se))
}

coefficient <- function(m, term, df = m$df) {
  inference(m$b[term], sqrt(m$V[term, term]), df)
}

# Joint observed information for the NB2 mean coefficients and log size.
nb_fit <- function(f, d) {
  m <- MASS::glm.nb(f, data = d, control = glm.control(maxit = 100))
  X <- model.matrix(m)
  y <- model.response(model.frame(m))
  b <- coef(m)
  ll <- function(par) {
    sum(dnbinom(y, size = exp(tail(par, 1)), mu = exp(drop(X %*% head(par, -1))), log = TRUE))
  }
  V <- solve(-numDeriv::hessian(ll, c(b, log(m$theta))))[seq_along(b), seq_along(b), drop = FALSE]
  dimnames(V) <- list(names(b), names(b))
  list(b = b, V = V, df = Inf, ll = as.numeric(logLik(m)), k = length(b) + 1L,
       detail = list(converged = isTRUE(m$converged) && is.null(m$th.warn), size = m$theta))
}

# Gaussian ML, using the fixed-effect block of joint observed information.
# The zero-variance boundary uses the covariance conditional on that boundary.
gaussian_mixed <- function(f, d) {
  m <- lme4::lmer(update(f, . ~ . + (1 | study)), data = d, REML = FALSE)
  b <- lme4::fixef(m)
  X <- lme4::getME(m, "X")
  y <- model.response(model.frame(m))
  residual_var <- sigma(m)^2
  study_var <- as.numeric(lme4::VarCorr(m)$study)
  groups <- split(seq_along(y), d$study, drop = TRUE)
  V <- as.matrix(vcov(m))
  boundary <- lme4::isSingular(m)
  if (!boundary) {
    ll <- function(par) {
      e <- y - drop(X %*% head(par, -2))
      v <- exp(tail(par, 2))
      sum(vapply(groups, function(i) {
        n <- length(i)
        -.5 * ((n - 1) * log(v[1]) + log(v[1] + n * v[2]) +
                 sum((e[i] - mean(e[i]))^2) / v[1] +
                 n * mean(e[i])^2 / (v[1] + n * v[2]))
      }, numeric(1)))
    }
    V[,] <- solve(-numDeriv::hessian(ll, c(b, log(c(residual_var, study_var)))))[
      seq_along(b), seq_along(b), drop = FALSE]
  }
  list(b = b, V = V, df = Inf, ll = as.numeric(logLik(m)), k = length(b) + 2L,
       detail = list(converged = is.null(m@optinfo$conv$lme4$code),
                     boundary = boundary, study_variance = study_var, residual_variance = residual_var))
}

# Seven-point adaptive Gauss–Hermite ML for the one-dimensional study
# intercept. The posterior mode and curvature centre/scale each group's rule.
count_mixed <- function(f, d, negative_binomial) {
  X <- model.matrix(f, d)
  y <- d[[all.vars(f)[1]]]
  groups <- split(seq_along(y), d$study, drop = TRUE)
  p <- ncol(X)
  init <- if (negative_binomial) nb_fit(f, d) else {
    list(b = coef(glm(f, data = d, family = poisson())))
  }
  quadrature <- lme4::GHrule(7L)
  ll <- function(par) {
    eta <- drop(X %*% par[seq_len(p)])
    variance <- exp(2 * par[p + 1L])
    size <- if (negative_binomial) exp(par[p + 2L]) else Inf
    sum(vapply(groups, function(i) {
      joint <- function(u) {
        mu <- exp(eta[i] + u)
        log_y <- if (negative_binomial) dnbinom(y[i], size = size, mu = mu, log = TRUE) else {
          dpois(y[i], lambda = mu, log = TRUE)
        }
        sum(log_y) + dnorm(u, sd = sqrt(variance), log = TRUE)
      }
      score <- function(u) {
        mu <- exp(eta[i] + u)
        weight <- if (negative_binomial) size / (size + mu) else 1
        sum((y[i] - mu) * weight) - u / variance
      }
      mode <- uniroot(score, c(-15, 15), tol = 1e-12)$root
      mu <- exp(eta[i] + mode)
      curvature <- if (negative_binomial) sum(mu * (size + y[i]) * size / (size + mu)^2) else sum(mu)
      scale <- 1 / sqrt(curvature + 1 / variance)
      log_terms <- log(quadrature[, "w"]) + quadrature[, "z"]^2 / 2 +
        vapply(mode + scale * quadrature[, "z"], joint, numeric(1))
      largest <- max(log_terms)
      largest + log(sum(exp(log_terms - largest))) + log(scale) + log(2 * pi) / 2
    }, numeric(1)))
  }
  start <- c(init$b, log(.2), if (negative_binomial) log(init$detail$size))
  lower <- c(rep(-Inf, p), log(1e-6), if (negative_binomial) log(1e-4))
  upper <- c(rep(Inf, p), log(10), if (negative_binomial) log(1e4))
  opt <- nlminb(start, function(par) -ll(par), lower = lower, upper = upper,
                control = list(rel.tol = 1e-12, eval.max = 600L, iter.max = 300L))
  initial_status <- list(code = opt$convergence, message = opt$message)
  optimizer <- "nlminb"
  if (opt$convergence != 0) {
    # Reoptimize the identical quadrature likelihood from the stalled solution.
    retry <- optim(opt$par, function(par) -ll(par), method = "L-BFGS-B", lower = lower, upper = upper,
                   control = list(factr = 100, pgtol = 1e-6, maxit = 300L))
    if (retry$value <= opt$objective + 1e-8 && retry$convergence == 0) {
      opt <- list(par = retry$par, objective = retry$value, convergence = retry$convergence,
                  message = retry$message)
      optimizer <- "L-BFGS-B"
    }
  }
  par <- opt$par
  b <- setNames(par[seq_len(p)], colnames(X))
  boundary <- par[p + 1L] <= log(1e-5)
  vcov_idx <- if (boundary) setdiff(seq_along(par), p + 1L) else seq_along(par)
  info <- -numDeriv::hessian(function(v) {
    trial <- par
    trial[vcov_idx] <- v
    ll(trial)
  }, par[vcov_idx])
  information_eigenvalues <- eigen(info, symmetric = TRUE, only.values = TRUE)$values
  score <- numDeriv::grad(ll, par)[vcov_idx]
  V_joint <- solve(info)
  dimnames(V_joint) <- rep(list(c(names(b), if (!boundary) "log_study_sd",
                                  if (negative_binomial) "log_size")), 2L)
  list(b = b, V = V_joint[names(b), names(b), drop = FALSE], joint_V = V_joint,
       df = Inf, ll = -opt$objective, k = length(par),
       detail = list(converged = opt$convergence == 0 && min(information_eigenvalues) > 0 &&
                       max(abs(score)) < 1e-3, optimizer = optimizer, first_attempt = initial_status,
                     optimizer_code = opt$convergence, max_abs_score = max(abs(score)),
                     information_min_eigenvalue = min(information_eigenvalues),
                     optimizer_message = opt$message, boundary = boundary,
                     study_variance = exp(2 * par[p + 1L]),
                     size = if (negative_binomial) exp(tail(par, 1))))
}

fit_stata <- function(command, f, d) {
  if (command == "mixed") return(gaussian_mixed(f, d))
  if (command %in% c("mepoisson", "menbreg")) return(count_mixed(f, d, command == "menbreg"))
  if (command == "nbreg") return(nb_fit(f, d))
  m <- if (command == "reg") lm(f, data = d) else glm(f, data = d, family = poisson())
  list(b = coef(m), V = vcov(m), df = if (command == "reg") df.residual(m) else Inf,
       ll = as.numeric(logLik(m)), k = as.integer(attr(logLik(m), "df")),
       detail = list(converged = if (command == "poisson") m$converged else TRUE,
                     rank = m$rank))
}

khb_fit <- function(command, response, terms, mediator, d) {
  helper <- lm(reformulate(terms, mediator), data = d)
  d$mediator_residual <- residuals(helper)
  full <- fit_stata(command, reformulate(c(terms, mediator), response), d)
  reduced <- fit_stata(command, reformulate(c(terms, "mediator_residual"), response), d)
  # sureg without dfk divides the helper residual sum of squares by N.
  a <- coef(helper)[-1]
  Va <- vcov(helper)[names(a), names(a), drop = FALSE] * df.residual(helper) / nrow(d)
  mediator_b <- full$b[mediator]
  # KHB's coefficientwise delta covariance uses the helper coefficient's
  # variance and the full mediator coefficient's variance, with zero cross block.
  diff_se <- sqrt(a^2 * full$V[mediator, mediator] + mediator_b^2 * diag(Va))
  contrasts <- lapply(names(a), function(term) {
    diff <- reduced$b[term] - full$b[term]
    component <- a[term] * mediator_b
    list(reduced = coefficient(reduced, term, Inf), full = coefficient(full, term, Inf),
         diff = inference(diff, diff_se[term]), component = unname(component),
         pct_diff = unname(100 * component / diff),
         pct_reduced = unname(100 * component / reduced$b[term]))
  })
  naive <- if (command == "reg") lm(reformulate(terms, response), data = d)
  list(estimates = setNames(contrasts, names(a)),
       diagnostics = list(converged = full$detail$converged && reduced$detail$converged,
                          helper_rank = helper$rank, helper_vce_divisor = nrow(d),
                          full = full$detail, reduced = reduced$detail,
                          total_vs_ols_max_abs_difference = if (!is.null(naive)) {
                            max(abs(reduced$b[names(a)] - coef(naive)[names(a)]))
                          },
                          difference_vs_product_max_abs_difference = max(vapply(
                            contrasts, function(x) abs(x$diff$b - x$component), numeric(1)))))
}

moments <- function(x) {
  x <- x[!is.na(x)]
  n <- length(x)
  if (!n) return(c(n = 0, mean = NA, sd = NA, skewness = NA, kurtosis = NA))
  dev <- x - mean(x)
  m2 <- mean(dev^2)
  c(n = n, mean = mean(x), sd = sd(x),
    skewness = mean(dev^3) / m2^1.5, kurtosis = mean(dev^4) / m2^2)
}

sktest <- function(x) {
  s <- moments(x)
  n <- s[["n"]]
  if (n < 8L || !is.finite(s[["skewness"]])) stop("sktest requires at least eight nonmissing observations with variation")
  Y <- s[["skewness"]] * sqrt((n + 1) * (n + 3) / (6 * (n - 2)))
  beta2 <- 3 * (n^2 + 27 * n - 70) * (n + 1) * (n + 3) / ((n - 2) * (n + 5) * (n + 7) * (n + 9))
  W2 <- sqrt(2 * (beta2 - 1)) - 1
  Z1 <- asinh(Y / sqrt(2 / (W2 - 1))) / sqrt(log(W2) / 2)
  X <- (s[["kurtosis"]] - 3 * (n - 1) / (n + 1)) /
    sqrt(24 * n * (n - 2) * (n - 3) / ((n + 1)^2 * (n + 3) * (n + 5)))
  root_beta1 <- 6 * (n^2 - 5 * n + 2) / ((n + 7) * (n + 9)) *
    sqrt(6 * (n + 3) * (n + 5) / (n * (n - 2) * (n - 3)))
  A <- 6 + 8 / root_beta1 * (2 / root_beta1 + sqrt(1 + 4 / root_beta1^2))
  denom <- 1 + X * sqrt(2 / (A - 4))
  Z2 <- (1 - 2 / (9 * A) - sign(denom) * ((1 - 2 / A) / abs(denom))^(1 / 3)) /
    sqrt(2 / (9 * A))
  Zc <- -qnorm(-(Z1^2 + Z2^2) / 2, log.p = TRUE)
  Zt <- .55 * n^.2 - .21
  a1 <- (-5 + 3.46 * log(n)) * n^-1.37
  b1 <- 1 + (.854 - .148 * log(n)) * n^-.55
  shift <- 2.13 / (1 - 2.37 * log(n))
  Z <- if (Zc < -1) Zc else if (Zc < Zt) a1 + b1 * Zc else a1 - shift * Zt + (b1 + shift) * Zc
  p_log <- pnorm(Z, lower.tail = FALSE, log.p = TRUE)
  list(n = n, p_skew = 2 * pnorm(-abs(Z1)), p_kurt = 2 * pnorm(-abs(Z2)),
       chi2 = -2 * p_log, p = exp(p_log))
}

two_sample_test <- function(x, group, proportion) {
  samples <- split(x, group, drop = TRUE)
  stopifnot(length(samples) == 2L)
  n <- lengths(samples)
  means <- vapply(samples, mean, numeric(1))
  if (proportion) {
    stopifnot(all(x %in% c(0, 1)))
    pooled <- sum(means * n) / sum(n)
    z <- diff(rev(means)) / sqrt(pooled * (1 - pooled) * sum(1 / n))
    return(list(n = n, proportions = means, z = unname(z), p = unname(2 * pnorm(-abs(z)))))
  }
  v <- vapply(samples, var, numeric(1)) / n
  df <- sum(v)^2 / sum(v^2 / (n + 1)) - 2
  c(list(n = n, means = means), inference(means[1] - means[2], sqrt(sum(v)), df))
}
