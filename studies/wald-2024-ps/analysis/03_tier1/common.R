stopifnot(getRversion()=="4.5.3")
RNGkind("Mersenne-Twister","Inversion","Rejection")
seed <- 89126L
base <- "analysis/03_tier1"
cache <- file.path(base,"checkpoints")
dir.create(cache,recursive=TRUE,showWarnings=FALSE)
hash <- function(path) digest::digest(file=path,algo="sha256")
contract <- jsonlite::read_json("protocol/checks.json")
sha <- hash("protocol/checks.json")
write_result <- function(value,path) {
  dir.create(dirname(path),recursive=TRUE,showWarnings=FALSE)
  tmp <- tempfile(tmpdir=cache)
  jsonlite::write_json(value,tmp,pretty=TRUE,auto_unbox=TRUE,na="null",null="null",digits=17)
  stopifnot(file.rename(tmp,path))
}
save_check <- function(i, n=NULL, cells=NULL, ...) {
  spec <- contract$checks[[i]]
  if(length(cells)) stopifnot(setequal(names(cells),unlist(lapply(spec$legs,"[[","cells"))))
  status <- if(length(cells)) "complete" else "pending"
  write_result(list(id=spec$id,execution_status=status,checks_sha256=sha,
    seed=if(i %in% c(5,7:9)) seed else NULL,n_rows=n,cells=cells,...),
    sprintf("results/tier1/%s.json",spec$id))
  message(spec$id," ",status)
}
cell <- function(anchor,alternative,pass=TRUE,route="primary",observed=NULL,
                 reason="The completed model failed a diagnostic gate.",cause="failed_diagnostics") {
  out <- list(evidence_status=if(pass) "eligible" else "infeasible",route=route,
              gate=list(pass=pass),anchor=anchor,alternative=alternative)
  if(!pass) {out$reason <- reason; out$cause <- cause}
  if(route!="primary") out$primary_gate <- list(fit_completed=TRUE,pass=FALSE,observed=observed)
  out
}
interval <- function(b,se,df=Inf,critical=qt(.975,df)) {
  list(estimate=unname(b),se=unname(se),df=if(is.finite(df)) unname(df) else NULL,
       ci=unname(b+c(-1,1)*critical*se),ci_level=95,p=unname(2*pt(-abs(b/se),df)))
}
neg <- function(x) {x$estimate <- -x$estimate; x$ci <- -rev(x$ci); x}
parallel_units <- function(jobs,f,cores=4L) {
  ans <- parallel::mclapply(jobs,f,mc.cores=min(cores,length(jobs)),mc.set.seed=FALSE,
                            mc.preschedule=FALSE)
  for(x in ans) if(is.null(x)||inherits(x,"try-error")) stop("Unit did not complete: ",x)
  ans
}
