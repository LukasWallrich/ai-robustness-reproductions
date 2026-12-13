source("analysis/03_tier1/common.R")
source("analysis/03_tier1/bootstrap.R")
stopifnot(identical(body(bootstrap_wilcox),body(getS3method("wilcox.test","default"))))
for(size in c("small","full")) {
  d <- load_trials(size)
  a <- shift_inputs(subset(d,experiment=="Exp1a"),subset(d,experiment=="Exp3"))
  x <- colour(subset(d,experiment=="Exp2b"))
  v <- list(means(subset(d,experiment=="Exp1b")),x$b+40,a$v,x$a+60)
  for(i in 0:4) {
    for(f in list(stats::wilcox.test,bootstrap_wilcox)) {
      plain <- identical(f,stats::wilcox.test)
      workers <- if(plain) 1L else 4L
      elapsed <- system.time(r <- if(i==0) shift_boot(a,80,f) else
        median_boot(v[[i]],c(50,40,50,60)[i],80,f))
      post <- system.time(ci <- ci95(r))
      wr <- system.time(write_result(ci,tempfile()))
      if(plain) orig <- r else stopifnot(identical(orig,r))
      cat(size,i,workers,elapsed[3],post[3],wr[3],grep("VmHWM",readLines("/proc/self/status"),value=TRUE),"\n")
    }
  }
}
print(unique(names(warnings())))
