mixed <- function(z,d,backend="lmer") {
  cond <- factor(d$cond)
  study <- factor(d$study)
  warnings <- character()
  fit <- withCallingHandlers(
    if (backend=="lmer") lme4::lmer(z~cond+(1|study),REML=FALSE) else
      glmmTMB::glmmTMB(z~cond+(1|study),REML=FALSE),
    warning=function(w) {
      warnings <<- c(warnings,conditionMessage(w))
      invokeRestart("muffleWarning")
    })
  if (backend=="lmer") {
    V <- as.matrix(vcov(fit))
    b <- lme4::fixef(fit)
    variance <- unname(lme4::VarCorr(fit)$study[1,1])
    singular <- lme4::isSingular(fit)
    conv <- fit@optinfo$conv
    msgs <- c(warnings,conv$lme4$messages)
    ok <- conv$opt==0 && !any(!grepl("boundary \\(singular\\)",msgs))
  } else {
    V <- as.matrix(vcov(fit)$cond)
    b <- glmmTMB::fixef(fit)$cond
    variance <- unname(glmmTMB::VarCorr(fit)$cond$study[1,1])
    singular <- sqrt(variance)/sigma(fit)<1e-4
    ok <- fit$fit$convergence==0 && fit$sdr$pdHess && !length(warnings)
  }
  list(backend=backend,converged=ok,singular=singular,study_variance=variance,
       warning_count=length(warnings),full_rank=length(b)==3,effects=contrasts_m(b,V))
}
output_check <- function(a,std) {
  d <- subset(a,study>=3)
  stopifnot(all(complete.cases(d[c("numbersearches","score","percent","z_effort")])))
  z <- if (std$rebuilt_both) standardise(d$numbersearches,d,std$rule) else d$z_effort
  score <- standardise(d$score,d,std$rule)
  fit <- function(method) list(attempts=mixed(z,d,method),correct=mixed(score,d,method))
  success <- function(pair) all(vapply(pair,function(x) x$converged,logical(1)))
  primary <- fit("lmer")
  fallback <- !success(primary)
  pair <- if (fallback) fit("glmmTMB") else primary
  gates <- list(converged=success(pair),full_rank=pair$attempts$full_rank && pair$correct$full_rank)
  cells <- by_name(names(pairs_m),function(j) {
    out <- cell(pair$attempts$effects[[j]],pair$correct$effects[[j]],gates,"failed_diagnostics")
    if (fallback) {
      out$route <- "F1"
      out$primary_gate <- list(fit_completed=TRUE,pass=FALSE,observed="lmer convergence failure")
    }
    out
  })
  nb <- function(y) {
    cond <- factor(d$cond)
    study <- d$study
    m <- MASS::glm.nb(y~cond+factor(study))
    list(theta=m$theta,converged=m$converged,effects=contrasts_m(coef(m),vcov(m)))
  }
  list(n_rows=nrow(d),row_flow=flow(d),cells=cells,primary=primary,
       fallback=if (fallback) pair else NULL,shipped_attempts=mixed(d$z_effort,d),
       raw=list(attempts=mixed(d$numbersearches,d),correct=mixed(d$score,d)),
       negative_binomial=list(attempts=nb(d$numbersearches),correct=nb(d$score)),
       per_study=lapply(3:5,function(s) {
         i <- d$study==s
         list(study=s,correct=ols(score[i],d$cond[i]))
       }),accuracy=aggregate(percent~study+cond,d,mean))
}
