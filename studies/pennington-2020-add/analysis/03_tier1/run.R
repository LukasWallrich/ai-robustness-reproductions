source("analysis/03_tier1/data.R")
source("analysis/03_tier1/common.R")
source("analysis/03_tier1/core.R")
source("analysis/03_tier1/reliability.R")
source("analysis/03_tier1/displays.R")
source("analysis/03_tier1/separate.R")
hash <- strsplit(system2("sha256sum","protocol/checks.json",stdout=TRUE)," ")[[1]][1]
spec <- list("T1-01"=order_check,"T1-02"=robust_check,"T1-03"=restore_check,
             "T1-05"=reliability_check,"T1-06"=display_check,"T1-04"=partial_check,
             "T1-07"=proportion_check,"T1-08"=accuracy_check)
requested <- commandArgs(TRUE)
stopifnot(all(requested %in% names(spec)))
if(length(requested)) spec <- spec[names(spec) %in% requested]
if(any(names(spec) %in% c("T1-01","T1-03","T1-05","T1-06"))) z <- decode()
for(id in names(spec)) {
  message("Running ",id)
  path <- paste0("results/tier1/",id,".json")
  result <- list(id=id,checks_sha256=hash,n_rows=length(ids),execution_status="pending",
                 score_verification=score_check)
  write_result(result,path)
  output <- spec[[id]]()
  result$execution_status <- "complete"
  write_result(c(result,output),path)
}
