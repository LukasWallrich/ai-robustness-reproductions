suppressPackageStartupMessages(library(lmerTest))
rows <- function(d,y) d[if(y=="rt") d$valid else d$probe,]
mm_sign <- function(y) if(y %in% c("mw","rt")) 1 else -1
mixed <- function(d,y,model="anchor",logit=y %in% binary,s=mm_sign(y)) {
  qualifier <- y=="qualifier"
  d$y <- d[[if(qualifier) "arousal" else y]]
  term <- if(qualifier) "group3" else "absent"
  period <- model %in% c("period","both")
  fixed <- if(qualifier) "group" else if(period) "absent + period_c" else if(model=="time") "absent + time" else "absent"
  random <- if(model %in% c("slope","both")) "(1 + absent | ID)" else if(model=="F1")
    "(1 | ID) + (0 + absent_c | ID)" else "(1 | ID)"
  if(!qualifier && model!="sequence") random <- paste(random,"+ (1 | order)")
  f <- as.formula(paste("y ~",fixed,"+",random))
  attempts <- list()
  for(opt in c("bobyqa","nloptwrap","Nelder_Mead")) {
    ctrl <- switch(opt,bobyqa=list(maxfun=2e5),nloptwrap=list(),Nelder_Mead=list(maxfun=5e5))
    warned <- FALSE
    fit <- withCallingHandlers(suppressMessages(if(logit)
      lme4::glmer(f,data=d,family=binomial(),nAGQ=1,control=glmerControl(optimizer=opt,optCtrl=ctrl))
      else lmerTest::lmer(f,data=d,REML=TRUE,control=lmerControl(optimizer=opt,optCtrl=ctrl))),
      warning=function(w) {
        if(!grepl("boundary (singular) fit",conditionMessage(w),fixed=TRUE)) warned <<- TRUE
        invokeRestart("muffleWarning")
      })
    co <- coef(summary(fit))
    conv <- fit@optinfo$conv
    msg <- conv$lme4$messages
    pass <- conv$opt==0 && !warned && !any(!grepl("boundary (singular) fit",msg,fixed=TRUE)) &&
      all(is.finite(co[,1:2])) && all(co[,2]>0) && (logit || all(is.finite(co[,3]) & co[,3]>0))
    attempts[[opt]] <- list(pass=pass,code=conv$opt,warning=warned,convergence_messages=length(msg))
    if(pass) break
  }
  extract <- function(k,sign) {
    se <- unname(co[k,2])
    df <- if(!logit) unname(co[k,3])
    b <- unname(co[k,1])
    ci <- b+c(-1,1)*se*if(logit) 1.96 else qt(.975,df)
    c(effect(b,ci,sign),list(se=se,df=df,statistic=sign*b/se,p=unname(co[k,ncol(co)])))
  }
  c(if(pass) extract(term,s), list(pass=pass, n=nrow(d),participants=length(unique(d$id)),optimizer=opt,
    attempts=attempts,singular=isSingular(fit),variance=as.data.frame(VarCorr(fit)),
    period=if(period && pass) extract("period_c",1)))
}
deletion <- function(d,y,i) {
  fit <- mixed(d[d$person!=i,],y)
  list(b=if(fit$pass) fit$estimate else NA_real_,optimizer=fit$optimizer,singular=fit$singular,
       variance=fit$variance$vcov)
}
