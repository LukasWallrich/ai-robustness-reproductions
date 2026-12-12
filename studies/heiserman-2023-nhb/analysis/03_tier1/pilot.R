# Manual only. Evaluate just the fixture constructor, with no audit side effects.
source("analysis/03_tier1/common.R")
source("analysis/03_tier1/mediation.R")
source("analysis/03_tier1/bootstrap.R")
fixture <- "review/step2_synthetic"
expr <- parse(file.path(fixture,"run_synthetic_audit.R"))
for (e in expr) if (is.call(e) && identical(e[[1]],as.name("<-")) &&
                    identical(e[[2]],as.name("make_synthetic_workers"))) eval(e)
args <- commandArgs(TRUE)
id <- args[1]
size <- args[2]
d <- prepare(if (size=="small") read_data(file.path(fixture,"synthetic_workers.dta"))
             else make_synthetic_workers(c(101,103,68,306,605),seed=2027))
a <- subset(d,sample==1 & cond %in% 1:3)
k <- if(id=="T1-06") subset(rescore(a,recover(a)),K & is.finite(L)) else subset(a,K)
point <- khb(k)$report$estimates
B <- 200L
timer <- function() unname(proc.time()["elapsed"])
peak <- function() as.numeric(strsplit(grep("^VmHWM",readLines("/proc/self/status"),value=TRUE),
                                       "[[:space:]]+")[[1]][2])/1024
t0 <- timer()
ref <- draws(k,id,B,reference=TRUE)
t1 <- timer()
actual <- draws(k,id,B)
t2 <- timer()
# Estimate post-processing cost on the short draw matrix irrespective of
# production success thresholds. Never treat pilot draws as evidence.
post <- lapply(as.data.frame(actual),function(x) list(sd=sd(x),ci=percentile(x)))
if (id=="T1-04") {
  for (arm in arms) {
    cols <- paste0(c("I_","T_"),arm)
    p <- point[[arm]]
    post[[arm]] <- fieller(p$I$estimate,p$T$estimate,cov(actual[,cols]))
  }
  post$gap <- percentile(100*(actual[,2]/actual[,4]-actual[,1]/actual[,3]))
}
t3 <- timer()
path <- "analysis/03_tier1/checkpoints"
dir.create(path,showWarnings=FALSE)
destination <- tempfile(tmpdir=path)
write_result(post,destination)
t4 <- timer()
unlink(destination)
stopifnot(isTRUE(all.equal(actual,ref,tolerance=1e-12)))
print(data.frame(id,size,n=nrow(k),B,compile=0,reference=t1-t0,sample=t2-t1,post=t3-t2,
                 write=t4-t3,peak_MiB=peak(),max_error=max(abs(actual-ref)),
                 projected=(t2-t1)*designs[[id]][["B"]]/B+t4-t2),row.names=FALSE)
