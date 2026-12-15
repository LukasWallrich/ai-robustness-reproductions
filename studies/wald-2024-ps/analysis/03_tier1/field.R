source("analysis/03_tier1/common.R")
source(file.path(base,"panel.R"))
d <- panel()
mode <- commandArgs(TRUE)[1]
if(mode=="core") {
  office_check(d)
  state_check(d)
} else if(mode=="separate") {
  source(file.path(base,"probabilities.R"))
  probability_check(d)
  source(file.path(base,"rebuild.R"))
  service_check(d)
} else stop("Specify core or separate")
