source("analysis/03_tier1/estimators.R")
source("analysis/04_tier2/order.R")
s <- readRDS("review/step2_synthetic/synthetic_small.rds")
ids <- as.character(s$analysis_data$ID)
o <- s$cb_map$CB[match(ids,s$cb_map$ID)]
t <- transform(subset(s$trials,id_wb %in% ids),id=id_wb,presence=tolower(presence))
clock <- function(x) {
  start <- Sys.time()
  force(x)
  as.numeric(difftime(Sys.time(),start,units="secs"))
}
for (ref in c(TRUE,FALSE)) {
  split <- clock(bank <- split_bank(t,ids,250,ref))
  point <- clock(v <- order_reliability(bank,o,seq_along(o),1:250,ref))
  sample_time <- clock(u <- paired_draws(bank,o,250,10,200,ref))
  post <- clock(ci <- apply(u,2,pct))
  path <- tempfile()
  write <- clock(jsonlite::write_json(list(v=v,ci=ci),path,digits=16))
  unlink(path)
  cat("reference",ref,"split, point, bootstrap, intervals, write",split,point,sample_time,post,write,
      grep("VmHWM",readLines("/proc/self/status"),value=TRUE),"\n")
  if(ref) baseline <- c(v,u) else {
    print(max(abs(baseline-c(v,u))))
    stopifnot(max(abs(baseline-c(v,u)))<1e-12)
  }
}
