source("analysis/03_tier1/common.R")
t <- function() proc.time()[["elapsed"]]
peak <- function() as.numeric(scan(text=grep("VmHWM",readLines("/proc/self/status"),value=TRUE),what="",quiet=TRUE)[2])/1024
for(expr in parse("review/step2_synthetic/run_synthetic_audit.R")) {
  if(identical(expr[[2]],as.name("gen_exp"))) { eval(expr); break }
}
syn <- list(read_exp(1,gen_exp(106,51,1,9001)),read_exp(2,gen_exp(77,38,2,9002)))
if(commandArgs(TRUE)[1]=="mm") {
  source("analysis/03_tier1/mm.R")
  for(y in c("qualifier","mw","rt")) {
    d <- rows(syn[[if(y=="qualifier") 2 else 1]],y)
    a <- mixed(d,y)
    start <- t()
    ref <- lapply(1:4,\(j) deletion(d,y,j))
    mid <- t()
    ans <- workers(1:4,\(j) list(res=deletion(d,y,j),rss=peak()))
    end <- t()
    stopifnot(identical(ref,lapply(ans,"[[","res")))
    jk <- jack(vapply(ref,"[[",numeric(1),"b"),a$estimate)
    post <- t()
    write_json(jk,tempfile())
    print(list(y=y,serial=mid-start,parallel=end-mid,post=post-end,write=t()-post,
               peak_parent=peak(),peak_worker=max(sapply(ans,"[[","rss")),same=TRUE))
  }
}
if(commandArgs(TRUE)[1]=="paths") {
  source("analysis/03_tier1/path_models.R")
  source("analysis/03_tier1/bootstrap.R")
  B <- 12L
  for(e in 2:1) {
    ex <- prepare(syn[[e]],e)
    rng <- streams(ex,B)
    # Serial reference recomputes the person-level means and category masks
    # from the unresampled design before each draw.
    for(y in c("rt","mwed","mwtf","lag")) {
      ob <- ex$sets[[y]]
      one <- function(b,rebuild) {
        who <- rng$participants[b,]
        if(y=="lag") return(lag_fit(if(rebuild) lag_data(ex$p) else ex$lag,who))
        path_batch(if(rebuild) prepare_y(ex$p,y) else ob,who,rng$rows[[y]][b,],families)
      }
      start <- t()
      ref <- lapply(1:B,one,TRUE)
      mid <- t()
      ans <- workers(1:B,function(j) list(res=one(j,FALSE),rss=peak()))
      end <- t()
      stopifnot(identical(ref,lapply(ans,"[[","res")))
      q <- apply(do.call(rbind,ref),2,pct)
      post <- t()
      write_json(q,tempfile())
      cat(e,y,"serial parallel post write parent_MiB worker_MiB identical",
          mid-start,end-mid,post-end,t()-post,peak(),max(sapply(ans,"[[","rss")),TRUE,"\n")
    }
  }
}
if(commandArgs(TRUE)[1]=="units") {
  source("analysis/03_tier1/path_models.R")
  source("analysis/03_tier1/bootstrap.R")
  B <- 24L
  for(e in 2:1) {
    ex <- prepare(syn[[e]],e)
    rng <- streams(ex,B)
    for(y in c("rt","mwed","mwtf")) {
      ob <- ex$sets[[y]]
      for(f in c(families,"deletion")) {
        one <- function(b) {
          if(f=="deletion") return(linear_products(ob,which(ob$d$person!=b)))
          path_batch(ob,rng$participants[b,],rng$rows[[y]][b,],f)
        }
        start <- t()
        ref <- lapply(1:B,one)
        mid <- t()
        ans <- workers(1:B,function(j) list(res=one(j),rss=peak()))
        end <- t()
        stopifnot(identical(ref,lapply(ans,"[[","res")))
        q <- apply(do.call(rbind,ref),2,if(f=="deletion") function(v) jack(v,mean(v)) else pct)
        post <- t()
        write_json(q,tempfile())
        cat(e,y,f,mid-start,end-mid,post-end,t()-post,peak(),max(sapply(ans,"[[","rss")),TRUE,"\n")
      }
    }
  }
}
if(commandArgs(TRUE)[1]=="decomposition") {
  source("analysis/03_tier1/path_models.R")
  for(expr in parse("analysis/04_tier2/diagnostics.R")) {
    if(identical(expr[[2]],as.name("components"))) { eval(expr); break }
  }
  for(e in 2:1) {
    d <- syn[[e]]
    d <- d[d$probe & d$valid,]
    map <- index_map(d)
    j <- draws(length(map),48L,20260600L+e)
    start <- t()
    ref <- lapply(1:48,function(i) components(d,indices(map,j[i,])))
    mid <- t()
    ans <- workers(1:48,function(i) list(res=components(d,indices(map,j[i,])),rss=peak()))
    end <- t()
    stopifnot(identical(ref,lapply(ans,"[[","res")))
    q <- apply(do.call(rbind,ref),2,quantile,probs=c(.025,.975))
    post <- t()
    write_json(q,tempfile())
    cat(e,mid-start,end-mid,post-end,t()-post,peak(),max(sapply(ans,"[[","rss")),TRUE,"\n")
  }
}
