source("analysis/03_tier1/common.R")
for(f in c("models","mc","decisions","contrast")) source(file.path(base,paste0(f,".R")))
d <- read_survey()
mode <- commandArgs(TRUE)[1]
if(mode=="core") {
  simultaneous(d)
  indirect_contrast(d)
} else if(mode=="separate") {
  source(file.path(base,"separate.R"))
  separate(d)
} else stop("Specify core or separate")
