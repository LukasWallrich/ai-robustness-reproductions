# Run by hand only from the study root.
source("analysis/03_tier1/common.R")
source(file.path(base,"models.R"))
source(file.path(base,"mc.R"))
invisible(lapply(c("lavaan","boot","miceadds","sandwich","digest"), loadNamespace))
d <- read_survey(TRUE)
fixture <- readLines("review/step2_synthetic/recheck_blockers.R")
eval(parse(text=fixture[grep("^set.seed",fixture)[1]:(grep("^# 2. Blocker",fixture)[1]-2)]))
runners <- with(s1,unique(Name[Gender==1 & WasCandidateEither==1]))
sz <- table(s1$Name)[runners]
keys <- c("drop_min","drop_max","hc3","anchor","excluded","main","replicate","four","noskills",
          "bridge","factorial","self","other","second","choice_order","DV_order")
pilot <- function(key,reuse) {
  clock <- function() proc.time()[["elapsed"]]
  peak <- function() as.numeric(strsplit(grep("VmHWM",readLines("/proc/self/status"),value=TRUE),
                                        "[[:space:]]+")[[1]][2])/1024
  tt <- clock()
  data <- if(key=="excluded") d[-seq_len(11),] else d
  if(startsWith(key,"drop")) {
    id <- runners[if(key=="drop_min") which.min(sz) else which.max(sz)]
    data <- subset(s1,Name!=id)
  }
  if(key=="hc3") data <- s1
  environment(f_m1) <- environment()
  ts <- clock()
  obj <- switch(key,
    drop_min=, drop_max=miceadds::glm.cluster(data=data,formula=f_m1,cluster="Name",family=binomial("cloglog")),
    hc3=glm(f_m1,data=data,family=binomial("cloglog")),
    bridge=bridge(data,60L),
    fit_sem(data,if(key=="excluded") "anchor" else key,60L,reuse=reuse))
  tp <- clock()
  value <- switch(key,
    drop_min=,drop_max=list(b=coef(obj),V=vcov(obj)),
    hc3=sandwich::vcovCL(obj,cluster=data$Name,type="HC3"),
    bridge=obj, main=,replicate=with_mc(obj),effects(obj))
  tw <- clock()
  path <- tempfile(tmpdir=cache)
  write_result(value,path)
  unlink(path)
  list(timing=c(prepare=ts-tt,sample=tp-ts,post=tw-tp,write=clock()-tw,MiB=peak()),
       value=value,draws=if(inherits(obj,"lavaan")) lavaan::lavInspect(obj,"boot"))
}
bench <- function(reuse) {
  ans <- setNames(if(reuse) parallel_units(keys,function(k) pilot(k,TRUE)) else
    lapply(keys,pilot,reuse=FALSE),keys)
  print(do.call(rbind,lapply(ans,"[[","timing")))
  lapply(ans,function(x) x[c("value","draws")])
}
print(system.time(before <- bench(FALSE)))
print(system.time(after <- bench(TRUE)))
stopifnot(identical(before,after),identical(after$anchor$draws,after$main$draws),
          identical(after$anchor, pilot("anchor",TRUE)[c("value","draws")]))
cat("Identical outputs, draws, cached anchor and nested model draws.\n")
