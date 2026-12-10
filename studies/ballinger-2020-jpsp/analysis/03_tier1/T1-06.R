source("analysis/03_tier1/io.R")
d <- gss_data()
rules <- list(support_linear=c("AA_Attitudes_z",1),harm_linear=c("AA_WhitesHurt_z",-1))
term_summary <- function(co,se,df,sign=1) {
  co <- as.numeric(co)*sign
  se <- as.numeric(se)
  list(estimate=co,se=se,df=df,p=2*pt(-abs(co/se),df),
       ci=co+c(-1,1)*qt(.975,df)*se,ci_level=95)
}
mixed <- function(f,frame) {
  form <- update(f,.~.+(1|wave))
  fit <- lme4::lmer(form,frame,REML=TRUE)
  warn <- function(fit) {
    msgs <- fit@optinfo$conv$lme4$messages
    c(msgs[!grepl("boundary \\(singular\\) fit",msgs)],if(any(fit@optinfo$conv$opt!=0)) "optimizer convergence code")
  }
  if (length(warn(fit))) fit <- update(fit,control=lme4::lmerControl(optimizer="bobyqa"))
  if (length(warn(fit))) return(list(pass=FALSE,warning=warn(fit)))
  # For a Gaussian random intercept the REML likelihood, its derivatives,
  # and GLS for beta depend on within-wave residual sums and group totals.
  # Use pbkrtest's registered covariance adjustment and df directly.
  V <- pbkrtest::vcovAdj(fit)
  b <- lme4::fixef(fit)
  tab <- lapply(seq_along(b),function(i) {
    L <- matrix(as.numeric(seq_along(b)==i),1)
    df <- pbkrtest::Lb_ddf(L,as.matrix(vcov(fit)),V)
    term_summary(b[i],sqrt(V[i,i]),df)
  })
  list(pass=TRUE,singular=lme4::isSingular(fit),terms=setNames(tab,names(b)),
       wave_variance=unname(lme4::VarCorr(fit)$wave[1]),n_rows=nobs(fit))
}
cells <- extras <- list()
for (id in names(rules)) {
  y <- rules[[id]][1]
  sign <- as.numeric(rules[[id]][2])
  frame <- d[!is.na(d[[y]]),]
  frame$y <- frame[[y]]
  frame$wave <- factor(frame$Year)
  ols <- lm(y~Year_c,frame)
  a <- term_summary(coef(ols)[2],summary(ols)$coefficients[2,2],df.residual(ols),sign)
  m <- mixed(y~Year_c,frame)
  waves <- lapply(split(frame$y,frame$Year),function(z) list(mean=mean(z),n=length(z),sd=sd(z)))
  w <- t.test(frame$y[frame$Year==2018],frame$y[frame$Year==2008])
  aux <- list(waves=waves,endpoint_difference=list(estimate=unname(w$estimate[1]-w$estimate[2]),
              ci=as.numeric(w$conf.int),ci_level=95),linear=m)
  if (m$pass) {
    alt <- m$terms$Year_c
    alt$estimate <- sign*alt$estimate
    alt$ci <- sort(sign*alt$ci)
    cell <- list(route="primary")
  } else {
    wave <- aggregate(y~Year_c,frame,mean)
    f <- lm(y~Year_c,wave)
    alt <- term_summary(coef(f)[2],summary(f)$coefficients[2,2],df.residual(f),sign)
    cell <- list(route="F1",primary_gate=list(fit_completed=TRUE,pass=FALSE,
                observed="The optimiser warning persisted after the bobyqa refit."))
  }
  cr <- clubSandwich::coef_test(ols,vcov="CR2",cluster=frame$wave,test="Satterthwaite")
  aux$cr2 <- term_summary(cr$beta[2],cr$SE[2],cr$df_Satt[2],sign)
  aux$quadratic <- mixed(y~Year_c+YearSq_c,frame)
  adj <- if(id=="support_linear") y~Year_c+YearSq_c+R_Sex+R_Age_z+R_Education_z+R_Conservative_z else
    y~Year_c+R_Sex+R_Age_z+R_Education_z+R_Conservative_z
  aux$adjusted <- mixed(adj,frame)
  extras[[id]] <- aux
  cells[[id]] <- c(cell,list(evidence_status="eligible",gate=list(pass=TRUE),anchor=a,alternative=alt))
}
write_run("T1-06","complete",cells,n_rows=nrow(d),reported=extras)
