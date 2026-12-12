source("analysis/01_anchor/stata.R")
source("analysis/01_anchor/crowd.R")
RNGkind("Mersenne-Twister", "Inversion", "Rejection")
critical <- 1.959964
measures <- c(pref_thinking="znfc", crt="zcrt", imp_accuracy="zimp_acc",
              evidence_cues="zcues", democracy="zwvs250", ind_resp="zwvs108")
arms <- c("prompt","tips")
arm_formula <- rating ~ real * prompt + real * tips + real * justacc
by_name <- function(keys, f) setNames(lapply(keys, f), keys)
num <- function(x, f) unname(vapply(x, f, numeric(1)))
rows <- function(x, f) do.call(rbind, lapply(x, f))
check_equal <- function(x, y) {
  stopifnot(length(x) == length(y), all(is.finite(x)),
            all(abs(x-y) <= pmax(1e-10, 1e-8*abs(y))))
}
read_input <- function() {
  readr::read_csv("data/raw/CR.csv", col_types=readr::cols(
    .default=readr::col_double(), Country=readr::col_character(),
    StartDate=readr::col_character(), trdislike=readr::col_character()), num_threads=1)
}
prepare <- function(raw) {
  a <- prepare_stata(raw)
  d <- a$long
  d$X2zage <- stata_float(d$zage^2)
  d$X2zses <- stata_float(d$zses^2)
  idx <- match(d$id, a$wide$id)
  d$pass_attention1 <- a$wide$pass_attention1[idx]
  d$believe <- a$wide$believe[idx]
  a$long <- d[c("country","condition","rating","id","item_num","real","prompt","tips",
                "justacc",controls,unname(measures),"pass_attention1","believe","zbelieve")]
  a
}
write_result <- function(obj, path) {
  tmp <- tempfile(tmpdir=dirname(path))
  on.exit(unlink(tmp))
  jsonlite::write_json(obj, tmp, digits=NA, rownames=FALSE, auto_unbox=TRUE, pretty=TRUE, na="null", null="null")
  stopifnot(jsonlite::validate(paste(readLines(tmp), collapse="")), file.rename(tmp,path))
}
id_for <- function(i) sprintf("T1-%02d", i)
save_check <- function(i, cells=NULL, ...) {
  id <- id_for(i)
  message(id, if (is.null(cells)) " pending" else " complete")
  if (!is.null(cells)) {
    wanted <- unlist(lapply(plan$checks[[i]]$legs, "[[", "cells"))
    stopifnot(id == plan$checks[[i]]$id, setequal(names(cells), wanted))
  }
  write_result(list(id=id, execution_status=if (is.null(cells)) "pending" else "complete",
                    checks_sha256=digest, n_rows=nrow(long), cells=cells, ...),
               paste0("results/tier1/",id,".json"))
}
cell <- function(anchor, alternative, fallback=NULL, ...) {
  ans <- list(evidence_status="eligible",route="primary",gate=list(pass=TRUE),
              anchor=anchor,alternative=alternative,...)
  if (!is.null(fallback)) {
    ans$route <- "F1"
    ans$primary_gate <- list(fit_completed=TRUE,pass=FALSE,observed=fallback)
  }
  ans
}
infeasible <- function(anchor, cause, reason, ...) {
  list(evidence_status="infeasible", anchor=anchor, alternative=NULL, cause=cause, reason=reason,...)
}
interval <- function(b,se,level=95) {
  stopifnot(is.finite(b),is.finite(se),se>0)
  list(estimate=unname(b),se=unname(se),ci=unname(b+c(-1,1)*qnorm(.5+level/200)*se),
       ci_level=level,p=unname(2*pnorm(-abs(b/se))))
}
summary_meta <- function(m) {
  list(estimate=as.numeric(m$b),se=m$se,ci=c(m$ci.lb,m$ci.ub),ci_level=95,
       statistic=m$zval,p=m$pval,tau2=m$tau2,Q=m$QE,Q_p=m$QEp,I2=m$I2/100)
}
pool <- function(b,se,method="DL",test="z") {
  stopifnot(all(is.finite(b)),all(is.finite(se) & se>0))
  summary_meta(metafor::rma(yi=b,sei=se,method=method,test=test))
}
weights_dl <- function(se,meta) {
  w <- 1/(se^2+meta$tau2)
  w/sum(w)
}
# Keep statsby's binary32 outputs for every unchanged country input.
rerun <- function(fits,term,stored,den=NULL) {
  stopifnot(length(fits)==16L, all(vapply(fits,function(f)
    f$rank==length(f$b) && all(is.finite(f$b)) && f$participants>=2 && f$headlines>=2 &&
      all(is.finite(f$se) & f$se>0) && !f$duplicate_pairs,logical(1))))
  a <- metan(fits,term,den)
  d <- a$countries
  stopifnot(all(d$included),identical(d$country,stored$countries$country))
  for (nm in c("b","se","ratings","participants")) check_equal(d[[nm]],stored$countries[[nm]])
  for (nm in c("b","se","ci_lo","ci_hi","z","p","het_chi2","i2","tau2"))
    check_equal(a[[nm]],stored[[nm]])
  meta <- pool(d$b,d$se)
  check_equal(meta$estimate,a$b)
  check_equal(meta$ci,c(a$ci_lo,a$ci_hi))
  list(meta=meta,d=d)
}
# Complete-case design shared by the influence and weighted refit calculations.
design <- function(d,formula) {
  d <- d[complete.cases(d[all.vars(formula)]),]
  X <- model.matrix(formula,d)
  fit <- lm.fit(X,d$rating,tol=1e-7)
  stopifnot(fit$rank==ncol(X),length(unique(d$real))==2L,length(unique(d$id))>=2L,
            all(is.finite(fit$coefficients)),setequal(d$item_num,1:45),!anyDuplicated(d[c("id","item_num")]))
  list(X=X,y=d$rating,h=d$item_num,id=d$id,e=fit$residuals,b=fit$coefficients)
}
# Cluster sums at full precision, before statsby rounds any standard errors.
scores <- function(x,fit) {
  n <- nrow(x$X)
  p <- ncol(x$X)
  adj <- function(g) g/(g-1)*(n-1)/(n-p)
  bread <- solve(crossprod(x$X))
  score <- x$X*x$e
  influence <- score %*% bread
  h <- rowsum(score,x$h)
  fh <- adj(nrow(h))
  fi <- adj(length(unique(x$id)))
  fo <- n/(n-p)
  H <- fh*crossprod(h)
  V <- bread %*% (fi*crossprod(rowsum(score,x$id))+H-fo*crossprod(score)) %*% bread
  check_equal(stata_float(x$b),fit$b)
  check_equal(stata_float(sqrt(diag(V))),fit$se)
  list(V=V,headline=bread %*% H %*% bread,U=rowsum(influence,x$h),f=fh,
       influence=influence,fi=fi,fo=fo)
}
score_gate <- function(s,g) {
  u <- drop(s$U %*% g)
  v <- drop(crossprod(g,s$headline %*% g))
  check_equal(s$f*sum(u^2),v)
  list(u=sqrt(s$f)*u,variance=v,error=abs(s$f*sum(u^2)-v))
}
