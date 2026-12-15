write_result <- function(value,path) {
  dir.create(dirname(path),recursive=TRUE,showWarnings=FALSE)
  tmp <- tempfile(tmpdir=dirname(path))
  on.exit(unlink(tmp))
  jsonlite::write_json(value,tmp,pretty=TRUE,auto_unbox=TRUE,digits=17,null="null",na="null")
  stopifnot(file.rename(tmp,path))
}
interval <- function(b,se,df) {
  b <- unname(b)
  se <- unname(se)
  stopifnot(all(is.finite(c(b,se,df))),df>0)
  list(estimate=b,se=se,df=df,ci=b+qt(c(.025,.975),df)*se,ci_level=95,
       p=2*pt(-abs(b/se),df))
}
term <- function(fit,j=2) {
  tab <- coef(summary(fit))
  interval(tab[j,1],tab[j,2],df.residual(fit))
}
average <- function(y) term(lm(y~1),1)
slope <- function(y,predictor=x) term(lm(y~predictor))
both <- function(y,predictor=x) list(n=length(y),mean=average(y),slope=slope(y,predictor))
cell <- function(anchor,alternative,route="primary",failed=NULL) {
  r <- list(evidence_status="eligible",route=route,gate=list(pass=TRUE),
            anchor=anchor,alternative=alternative)
  if(route!="primary") r$primary_gate <- list(fit_completed=TRUE,pass=FALSE,observed=failed)
  r
}
unavailable <- function(reason) list(evidence_status="infeasible",cause="failed_diagnostics",
                                     reason=reason,route="primary",gate=list(pass=FALSE))
failed <- function(keys,reason,...) list(cells=setNames(lapply(keys,function(k) unavailable(reason)),keys),
                                          diagnostics=list(...))
