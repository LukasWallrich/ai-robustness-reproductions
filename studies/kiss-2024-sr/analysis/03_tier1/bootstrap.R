# One stream per experiment or outcome. Generate the full matrices serially,
# before dispatch, using the Step 2 audit's layout (one draw per row).
prepare <- function(d,e) {
  p <- d[d$probe,]
  list(e=e,p=p,n=nlevels(p$ID),sets=by_name(endpoints,function(y) prepare_y(p,y)),lag=lag_data(p))
}
streams <- function(ex,B=5000L,extra=FALSE) {
  seed <- 20260600L+if(extra) 100L else 0L
  row_seeds <- setNames(seed+10L*ex$e+1:3,endpoints)
  list(participants=draws(ex$n,B,seed+ex$e),
       rows=by_name(endpoints,function(y) draws(nrow(ex$sets[[y]]$d),B,row_seeds[[y]])),
       seeds=list(participants=seed+ex$e,rows=as.list(row_seeds)))
}
# The full fit (or a participant deletion) uses the same evaluators, on the
# observed rows in workbook order. Only bootstrap fits use the draw order.
path_batch <- function(ob,who,row_ids,what) {
  i <- if(is.null(who)) seq_len(nrow(ob$d)) else indices(ob$map,who)
  out <- list()
  if("row" %in% what) out$row <- linear_products(ob,row_ids)
  if("pool" %in% what) out$pool <- linear_products(ob,i)
  if("within" %in% what) out$within <- linear_products(ob,i,TRUE)
  if("category" %in% what) out$category <- categorical_products(ob,i)
  unlist(out)
}
families <- c("row","pool","within","category")
run_draws <- function(ex,rng,what,cache="") {
  # Each checkpoint contains complete rows of draws for one outcome and phase.
  items <- if(identical(what,"lag")) "lag" else endpoints
  out <- list()
  for(y in items) {
    ob <- ex$sets[[y]]
    chunks <- split(seq_len(nrow(rng$participants)),ceiling(seq_len(nrow(rng$participants))/1000))
    parts <- lapply(chunks,function(ix) {
      path <- file.path(cache,paste(ex$e,y,rng$seeds$participants,paste(what,collapse="-"),ix[1],"rds",sep="."))
      if(nzchar(cache) && file.exists(path)) return(readRDS(path))
      z <- workers(ix,function(b) {
        j <- rng$participants[b,]
        if(y=="lag") lag_fit(ex$lag,j) else path_batch(ob,j,rng$rows[[y]][b,],what)
      })
      ans <- do.call(rbind,z)
      if(nzchar(cache)) saveRDS(ans,path)
      message("Experiment ",ex$e," ",y," through draw ",tail(ix,1))
      ans
    })
    out[[y]] <- do.call(rbind,unname(parts))
  }
  out
}
pct <- function(x) quantile(x,c(.025,.975),na.rm=TRUE,type=7,names=FALSE)
limits <- function(b,x,s=1) {
  B <- length(x)
  ci <- pct(x)
  batches <- matrix(s*x,nrow=250)
  se <- apply(apply(batches,2,pct),1,sd)/sqrt(ncol(batches))
  bad <- sum(!is.finite(x))
  c(effect(b,ci,s),list(pass=is.finite(b) && bad<=B*.01,invalid=bad,draws=B,mcse=unname(se)))
}
trigger <- function(a) {
  k <- which.min(abs(a$ci))
  isTRUE(a$pass && abs(a$ci[k])<=2*a$mcse[k])
}
orientation <- function(y) if(y=="rt") -1 else 1
