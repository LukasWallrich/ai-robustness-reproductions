# Manual only. Synthetic units exercise both paths without changing any study settings.
source("analysis/03_tier1/estimators.R")
s <- readRDS("review/step2_synthetic/synthetic_small.rds")
d <- transform(s$analysis_data,AB=Alcohol_AB_Mdiff)
ids <- as.character(d$ID)
t <- transform(subset(s$trials,id_wb %in% ids),id=id_wb,presence=tolower(presence))
t$cell <- paste(ifelse(t$beverage %in% beverages[1:2],"alc","nonalc"),t$presence,sep="_")
items <- item_matrices(t,ids)
time <- function(expr) {
  start <- Sys.time()
  force(expr)
  as.numeric(difftime(Sys.time(),start,units="secs"))
}
profile_unit <- function(name, sample, post, times=1) {
  path <- tempfile()
  on.exit(unlink(path))
  sampling <- time(for (ii in seq_len(times)) values <- sample())
  process <- time(for (ii in seq_len(times)) summary <- post(values))
  write <- time(for (ii in seq_len(times)) jsonlite::write_json(summary,path,digits=16))
  cat(name, c(compile=0,sampling,process,write)/times,
      grep("VmHWM",readLines("/proc/self/status"),value=TRUE),"\n")
  values
}
loadNamespace("jsonlite")
loadNamespace("robustbase")
for (route in c("F2","primary","F1")) {
  fit <- profile_unit(route,function()mm(d,route),function(x)
    list(b=x$b,ci=x$b+c(-1,1)*qt(.975,nrow(d)-2)*x$se),10)
  print(fit$gate)
}
for (ref in c(TRUE,FALSE)) {
  B <- 250L
  bank <- profile_unit(if(ref)"scalar splits" else "batched splits",
    function()split_bank(t,ids,B,ref),function(x)apply(halves(x,seq_along(ids),1:B,ref),2,med))
  co <- halves(bank,seq_along(ids),1:B,ref)
  boot <- profile_unit(if(ref)"serial bootstrap" else "parallel bootstrap",
    function()bootstrap(bank,items,B,30,200,if(ref)1 else 3,ref),function(x)apply(x,2,pct))
  if(ref) { base <- list(bank=unlist(bank),co=co,boot=boot) } else {
    err <- c(bank=max(abs(base$bank-unlist(bank))),co=max(abs(base$co-co)),boot=max(abs(base$boot-boot)))
    print(err)
    stopifnot(max(err)<1e-12)
  }
}
