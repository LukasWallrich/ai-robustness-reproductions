source("analysis/03_tier1/common.R")
source("analysis/03_tier1/bayes.R")
source("analysis/03_tier1/mapping.R")
source("analysis/03_tier1/bootstrap.R")
args <- commandArgs(TRUE)
for(id in args) {
  message("Starting ",id)
  result(id, switch(id,"T1-05"=505,"T1-06"=606,"T1-07"=1,246),0)
  if(id=="T1-01") gate1 <- readRDS(file.path(Sys.getenv("stage"),"backend.rds"))
  d <- load_trials()
  switch(id,
    "T1-01"=reconstruction(d,readRDS(Sys.getenv("NATIVE_CAPTURE")),gate1),
    "T1-02"=prior_check(d),
    "T1-03"=common_check(d),
    "T1-04"=comparison(d),
    "T1-05"=shift_check(d),
    "T1-06"=median_check(d),
    "T1-07"={source("analysis/03_tier1/models.R"); shape_check(d,readRDS(Sys.getenv("NATIVE_CAPTURE")))},
    "T1-08"=streak_check(d),
    stop("Unknown check"))
}
