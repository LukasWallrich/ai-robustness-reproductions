source("analysis/03_tier1/common.R")
source("analysis/03_tier1/path_models.R")
source("analysis/03_tier1/bootstrap.R")
cache <- Sys.getenv("TIER1_CACHE")
if(nzchar(cache)) dir.create(cache,recursive=TRUE,showWarnings=FALSE)
checks_by_fit <- c(pool=3,within=4,category=9)
voters <- function(f) if(f=="category") ratings else products[1:3]
for(i in c(checks_by_fit,5)) write_result(i)

describe_set <- function(ob,p) {
  d <- ob$d
  slopes <- function(z) as.list(setNames(fit_path(cbind(1,z$X),as.matrix(z[ratings]))[2,],ratings))
  counts <- by_name(c("music","absent"),function(g) {
    w <- d[d$music==(g=="music"),]
    list(rows=nrow(w),participants=length(unique(w$id)))
  })
  constant <- by_name(c("X",ratings,"Y"),function(k)
    sum(vapply(split(d[[k]],d$id),function(x) length(unique(x))==1,logical(1))))
  list(by_condition=counts,subset_slopes=slopes(d),all_probe_slopes=slopes(p),
       no_within_variation=constant,without_rows=sum(lengths(ob$map)==0))
}
# Each experiment has a shared initial batch. If a voting limit triggers
# extension, only checks with a trigger use additional draws in that experiment.
core <- function(ex,rng) {
  e <- ex$e
  full <- lapply(ex$sets,function(ob) path_batch(ob,NULL,seq_len(nrow(ob$d)),families))
  initial <- run_draws(ex,rng,families,cache)
  precision <- by_name(names(checks_by_fit),function(f) {
    records <- list()
    for(y in endpoints) for(m in voters(f)) {
      key <- paste(f,m,sep=".")
      a <- limits(full[[y]][key],initial[[y]][,key],orientation(y))
      records[[ids(e,m,y)]] <- list(ci=a$ci,mcse=a$mcse,trigger=trigger(a))
    }
    list(extend=any(vapply(records,"[[",logical(1),"trigger")),initial=records)
  })
  extend <- names(Filter(function(x) x$extend,precision))
  seeds <- list(initial=rng$seeds)
  if(length(extend)) {
    more <- streams(ex,15000L,TRUE)
    seeds$additional <- more$seeds
    extra <- run_draws(ex,more,unique(c("row","pool",extend)),cache)
  }
  # Descriptive comparisons use the same participants as the voting product.
  details <- workers(endpoints,function(y) {
    ob <- ex$sets[[y]]
    point <- full[[y]]
    s <- orientation(y)
    loo <- t(vapply(seq_len(ex$n),function(j)
      linear_products(ob,which(ob$d$person!=j)),numeric(4)))
    categories <- categorical_products(ob,seq_len(nrow(ob$d)),TRUE)
    ans <- list(pool=list(),within=list(),category=list())
    for(f in names(ans)) {
      x <- initial[[y]]
      if(f %in% extend) x <- rbind(x[,colnames(extra[[y]]),drop=FALSE],extra[[y]])
      summarise <- function(key) limits(point[key],x[,key],s)
      for(m in voters(f)) {
        name <- ids(e,m,y)
        a <- summarise(paste0("row.",m))
        key <- paste(f,m,sep=".")
        b <- summarise(key)
        ok <- a$pass && b$pass
        if(f=="pool") {
          ans[[f]][[name]] <- cell(a,b,ok=ok,jackknife=jack(s*loo[,m],b$estimate,TRUE))
        } else {
          pooled <- paste0("pool.",m)
          ref <- summarise(pooled)
          diff <- s*(x[,key]-.5*x[,pooled])
          b$benchmark_difference_ci <- pct(diff)
          b$benchmark_invalid <- sum(!is.finite(diff))
          ok <- ok && ref$pass && b$benchmark_invalid<=.01*nrow(x)
          # Keep the actual T1-03 interval as well when the precision gates differ.
          z <- cell(a,b,ok=ok,participant_pooled=ref,t1_03=ans$pool[[name]]$alternative)
          if(f=="within") {
            z$between <- summarise(paste0("within.between_",m))
            if(m=="ser_ma") z$within_d_between_b <- summarise("within.mixed_ser_ma")
            drop <- paste0("within.drop_",c("X","mood","arousal"))
            z$intercept_aliases <- list(full=as.list(point[drop]),draws=as.list(colSums(x[,drop])))
          } else z$category_model <- categories[[m]]
          ans[[f]][[name]] <- z
        }
      }
      if(f=="pool") ans$reverse <- summarise("pool.ser_am")
    }
    ans
  })
  names(details) <- endpoints
  list(full=full,initial=initial,seeds=seeds,precision=precision,details=details,
       subsets=lapply(ex$sets,describe_set,p=ex$p))
}
combine <- function(x) do.call(c,unname(x))
experiments <- lapply(1:2,function(e) prepare(read_exp(e),e))
streams_all <- lapply(experiments,streams)
results <- Map(core,experiments,streams_all)
names(results) <- c("e1","e2")
for(f in names(checks_by_fit)) {
  cells <- combine(lapply(results,function(res) combine(lapply(res$details,"[[",f))))
  extra_info <- switch(f,
    pool=list(reverse_serial=lapply(results,function(r) lapply(r$details,"[[","reverse")),
              subsets=lapply(results,"[[","subsets")),
    within=list(subsets=lapply(results,"[[","subsets"),
                serial_note="Between uses both between-person downstream slopes. The additional product uses the within-person middle slope and between-person outcome slope."),
    category=list(frequency_note="Rows give absent then music. Columns follow the original rating order."))
  write_result(checks_by_fit[[f]],cells,seeds=lapply(results,function(r)
    if(r$precision[[f]]$extend) r$seeds else r$seeds["initial"]),
    precision=lapply(results,function(r) r$precision[[f]]),descriptive=extra_info)
}
source("analysis/03_tier1/order.R")
