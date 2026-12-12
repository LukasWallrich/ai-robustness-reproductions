# Study-root entry points source this file. Keep the order in the released file.
read_data <- function(path = "data/raw/combined data OSF.dta") {
  d <- as.data.frame(haven::read_dta(path))
  d[] <- lapply(d, function(x) if (is.numeric(x)) as.numeric(x) else x)
  d
}
write_result <- function(x, path) {
  jsonlite::write_json(x, path, digits = 17, auto_unbox = TRUE,
                       pretty = TRUE, null = "null", na = "null")
}
by_name <- function(ids, f) setNames(lapply(ids, f), ids)
arms <- c("adv", "dis")
pairs_m <- list(dis_ctrl = c(3,1), adv_ctrl = c(2,1), dis_adv = c(3,2))
flow <- function(d) {
  out <- aggregate(list(n = rep(1L, nrow(d))), d[c("study","cond")], sum)
  out[order(out$study, out$cond), ]
}
wald <- function(b, se, df = Inf, critical = qt(.975,df)) {
  b <- unname(b)
  se <- unname(se)
  list(estimate = b, se = se, ci = b + c(-1,1)*critical*se, ci_level = 95,
       statistic = b/se, reference = if (is.finite(df)) "t" else "normal",
       df = if (is.finite(df)) df else NULL, p = 2*pt(-abs(b/se), df))
}
linear <- function(b, V, L, df = Inf) {
  wald(sum(b*L), sqrt(drop(L %*% V %*% L)), df)
}
contrasts_m <- function(b, V, df = Inf) {
  by_name(names(pairs_m), function(id) {
    pair <- pairs_m[[id]]
    L <- numeric(length(b))
    L[pair[1]] <- 1
    if (pair[2] != 1) L[pair[2]] <- -1
    linear(b, V, L, df)
  })
}
ols <- function(y, cond) {
  fit <- lm(y ~ factor(cond))
  stopifnot(fit$rank == 3L)
  contrasts_m(coef(fit), vcov(fit), df.residual(fit))
}
cell <- function(anchor, alternative, gates, cause = "nonidentified") {
  finite <- function(x) length(x$estimate) == 1 && length(x$ci) == 2 &&
    all(is.finite(c(x$estimate,x$ci)))
  gates$finite <- finite(anchor) && finite(alternative)
  passed <- all(unlist(gates))
  out <- list(evidence_status = if (passed) "eligible" else "infeasible",
              route = "primary", gate = c(list(pass = passed),gates),
              anchor = anchor, alternative = alternative)
  if (!passed) {
    out$cause <- cause
    out$reason <- paste("Failed", paste(names(gates)[!unlist(gates)], collapse = ", "))
  }
  out
}
agreement <- function(x,y,tol = 1e-5) {
  delta <- abs(x-y)
  list(compared = sum(!is.na(delta)), missing_mismatch = sum(xor(is.na(x),is.na(y))),
       max_error = if (any(is.finite(delta))) max(delta,na.rm = TRUE) else NULL,
       above_tolerance = sum(delta > tol,na.rm = TRUE))
}
standardise <- function(x,d,rule) {
  out <- rep(NA_real_,length(x))
  for (s in unique(d$study)) {
    i <- which(d$study == s & is.finite(x))
    if (!length(i)) next
    den <- if (rule == "a") sd(x[i]) else sigma(lm(x[i] ~ factor(d$cond[i])))
    out[i] <- (x[i]-mean(x[i]))/den
  }
  out
}
prepare <- function(d) {
  d$row_id <- seq_len(nrow(d))
  d$raw <- with(d, ifelse(study <= 2,tokens,numbersearches))
  d$logged <- with(d, ifelse(study <= 2,tokens,log(numbersearches)))
  d$Mraw <- with(d, ifelse(study == 2,s2_performance_slope,performance_slope))
  d$level <- with(d, ifelse(study == 2,s2_tokens_mean,bonus_chance))
  d$K <- with(d, sample == 1 & cond %in% 1:3 & is.finite(z_ln_effort) & is.finite(z_slope))
  d$Y <- d$z_ln_effort
  d$M <- d$z_slope
  d
}
recover <- function(a) {
  raw <- list(z_effort=a$raw,z_ln_effort=a$logged,z_slope=a$Mraw)
  tests <- by_name(c("a","b"), function(rule) {
    by_name(names(raw), function(k) agreement(a[[k]], standardise(raw[[k]],a,rule)))
  })
  match <- vapply(tests,function(t) all(vapply(t,function(q)
    q$above_tolerance == 0 && q$missing_mismatch == 0, logical(1))),logical(1))
  rule <- if (any(match)) names(match)[which(match)[1]] else "a"
  list(rule = rule, rebuilt_both = !any(match), tests = tests)
}
rescore <- function(a, std) {
  if (std$rebuilt_both) {
    a$Y <- standardise(a$logged,a,std$rule)
    a$M <- standardise(a$Mraw,a,std$rule)
  }
  a$L <- standardise(a$level,a,std$rule)
  a
}
