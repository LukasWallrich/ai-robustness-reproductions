# Change one convention at each step. All comparisons use fixed rows.
recode_scores <- function(a) {
  a$rebuilt <- NA_real_
  for (s in 2:5) {
    i <- which(a$study==s)
    a$rebuilt[i] <- rowMeans(increments(as.matrix(a[i,rating_fields(s)])),na.rm=TRUE)
  }
  a$Yr <- standardise(a$logged,a,"b")
  a$Mr <- standardise(a$rebuilt,a,"b")
  stopifnot(identical(a$K,is.finite(a$Yr) & is.finite(a$Mr)))
  a
}
path_steps <- function(d,mixed) {
  fit <- function(adjust=FALSE,change_y=FALSE,change_m=FALSE,reml=FALSE,t_ref=FALSE) {
    y <- if (change_y) d$Yr else d$Y
    m <- if (change_m) d$Mr else d$M
    cond <- factor(d$cond)
    study <- d$study
    if (mixed) {
      mod <- lme4::lmer(if (adjust) y~cond+m+(1|study) else y~m+(1|study),REML=reml)
      b <- lme4::fixef(mod)
    } else {
      mod <- lm(if (adjust) y~cond+m else y~m)
      b <- coef(mod)
    }
    df <- nrow(d)-length(b)
    c(list(n=nrow(d),residual_df=df),
      wald(b["m"],sqrt(vcov(mod)["m","m"]),if (!mixed || t_ref) df else Inf))
  }
  out <- list(shipped=fit(),adjust=fit(TRUE),rebuild_Y=fit(TRUE,TRUE),
              rebuild_M=fit(TRUE,TRUE,TRUE))
  if (mixed) {
    out$REML <- fit(TRUE,TRUE,TRUE,TRUE)
    out$t_reference <- fit(TRUE,TRUE,TRUE,TRUE,TRUE)
  }
  out
}
first_stage <- function(d,mixed) {
  fit <- function(rebuild=FALSE,reml=FALSE,t_ref=FALSE) {
    y <- if (rebuild) d$rebuilt else d$Mraw
    cond <- factor(d$cond)
    study <- d$study
    if (mixed) {
      mod <- lme4::lmer(y~cond+(1|study),REML=reml)
      b <- lme4::fixef(mod)
    } else {
      mod <- lm(y~cond)
      b <- coef(mod)
    }
    V <- as.matrix(vcov(mod))
    df <- if (!mixed || t_ref) nrow(d)-3 else Inf
    list(n=nrow(d),control=wald(b[1],sqrt(V[1,1]),df),effects=contrasts_m(b,V,df))
  }
  out <- list(shipped=fit(),rebuilt=fit(TRUE))
  if (mixed) {
    out$REML <- fit(TRUE,TRUE)
    out$t_reference <- fit(TRUE,TRUE,TRUE)
  }
  out
}
decomposition <- function(d,change_y=FALSE,change_m=FALSE,ols_helper=FALSE,omit_resid=FALSE) {
  if (change_y) d$Y <- d$Yr
  if (change_m) d$M <- d$Mr
  k <- khb(d)
  red <- if (omit_resid) k$total else k$red
  scale <- if (ols_helper) 1 else df.residual(k$m)/nrow(d)
  by_name(arms,function(j) {
    i <- match(j,arms)+1
    T <- term(red,i)
    F <- term(k$full,i)
    a <- coef(k$m)[i]
    b <- coef(k$full)[4]
    se <- sqrt(b^2*vcov(k$m)[i,i]*scale+a^2*vcov(k$full)[4,4])
    I <- wald(T$estimate-F$estimate,se)
    list(T=T,F=F,I=I,percent=100*I$estimate/T$estimate)
  })
}
conventions <- function(a) {
  a <- recode_scores(a)
  d <- subset(a,K)
  s2 <- subset(d,study==2)
  s35 <- subset(d,study>=3)
  managers <- read_data("data/raw/manager survey data OSF.dta")
  scores <- function(field,items) {
    rebuilt <- rowMeans(managers[items],na.rm=TRUE)-4
    test <- function(y) wald(mean(y),sd(y)/sqrt(length(y)),length(y)-1)
    list(shipped=test(managers[[field]]),rebuilt=test(rebuilt))
  }
  meta <- rebuild_meta(a)
  steps <- list(shipped=decomposition(d),rebuild_Y=decomposition(d,TRUE),
    rebuild_M=decomposition(d,TRUE,TRUE),ols_helper=decomposition(d,TRUE,TRUE,TRUE),
    omit_residual=decomposition(d,TRUE,TRUE,TRUE,TRUE))
  list(id="T2-01",status="confirmed",
    trigger="Concordance flags differences between the translated estimates and the independent recode.",
    question="Which changes in scoring, specification and inference account for the rerun differences?",
    finding="The recode adjusts the slope association for condition and changes standardisation and variance conventions in the decomposition.",
    n_rows=nrow(d),row_flow=flow(d),searches_before_mediator_deletion=sum(a$study>=3),
    mediation=steps,
    slope_association=list(tokens=path_steps(s2,FALSE),searches=path_steps(s35,TRUE)),
    first_stage=list(tokens=first_stage(s2,FALSE),searches=first_stage(s35,TRUE)),
    effort=lapply(3:5,function(s) {
      g <- subset(a,study==s)
      list(study=s,shipped=ols(g$Y,g$cond),rebuilt=ols(g$Yr,g$cond))
    }),
    managers=list(warmth=scores("warmth_cent",c("warm","trustworthy","friendly","honest","likeable","sincere")),
      competence=scores("comp_cent",c("competent","intelligent","skilled","efficient","assertive","confident"))),
    meta=lapply(meta,function(m) {
      p <- m$pooled
      list(workbook=wald(p$d,p$se,critical=1.96),quantile=wald(p$d,p$se))
    }))
}
