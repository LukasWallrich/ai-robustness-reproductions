source("analysis/03_tier1/common.R")
source("analysis/03_tier1/mapping.R")
source("analysis/03_tier1/bootstrap.R")
measure <- function(label, run, post=identity) {
  an <- system.time(x <- run())
  pp <- system.time(s <- post(x))
  wr <- system.time(write_result(s,tempfile()))
  cat(label,size,workers,an[3],pp[3],wr[3],grep("VmHWM",readLines("/proc/self/status"),value=TRUE),"\n")
  x
}
for(size in c("small","full")) {
  d <- load_trials(size)
  m <- mapping(d)
  x <- subset(d,experiment=="Exp1a")
  y <- subset(d,experiment=="Exp3")
  z <- subset(d,experiment=="Exp2b")
  a <- shift_inputs(x,y)
  b <- colour(z)$b+40
  for (workers in c(1L,4L)) {
    one <- measure("sampling",function() m$generate(1,m$x,1:24,cache=workers>1),
                   function(v) simulation(v,m$score(100*m$x),m$observed))
    tie <- measure("ties",function() m$generate(7,NULL,1:24,cache=workers>1))
    five <- measure("shift",function() shift_boot(a,40,stats::wilcox.test),ci95)
    six <- measure("median",function() median_boot(b,40,40,stats::wilcox.test),ci95)
    med <- measure("median_exp3",function() median_boot(a$v,50,40,stats::wilcox.test),ci95)
    now <- list(one,tie,five,six,med)
    if(workers==1) old <- now else stopifnot(identical(old,now))
  }
  for(id in c("T1-02","T1-03","T1-04","T1-08")) {
    input <- switch(id,"T1-02"=a$u-50,"T1-03"=colour(z)$G,"T1-04"=a$v,
                    "T1-08"=colour(subset(z,streak>=2))$G)
    y2 <- if(id=="T1-04") a$u else NULL
    fit <- evidence(input,y2)
    measure(id,function() {
      set.seed(246)
      as.matrix(BayesFactor::posterior(fit,iterations=10000))[,"delta"]
    },function(v) list(median=median(v),ci=ci95(v)))
  }
  cat("All serial/parallel pairs identical\n")
}
