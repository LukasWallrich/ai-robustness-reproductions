source("analysis/03_tier1/common.R")
source("analysis/03_tier1/resampling.R")
source("analysis/03_tier1/core.R")
source("analysis/03_tier1/crowds.R")
plan <- jsonlite::read_json("protocol/checks.json")
digest <- strsplit(system("sha256sum protocol/checks.json",intern=TRUE)," ")[[1]][1]
stored <- jsonlite::fromJSON("results/repro_anchor.json")$diagnostics
raw <- read_input()
input <- prepare(raw)
long <- input$long
stopifnot(length(unique(long$country))==16,all(long$condition %in% 1:4),
          !anyNA(long$pass_attention1))
screened <- subset(input$wide,!is.na(pass_attention1))
sds <- lapply(split(screened,screened$country),function(x)
  sapply(x[c(sub("^z","",measures),"college","age","ses","female","believe")],sd,na.rm=TRUE))
stopifnot(all(is.finite(unlist(sds)) & unlist(sds)>0))
dir.create("results/tier1",recursive=TRUE,showWarnings=FALSE)
# A diagnostic rerun can reuse the completed crowd grid. Replay always runs all.
args <- commandArgs(trailingOnly=TRUE)
for (i in 1:3) save_check(i)
baseline <- core(long,stored,input)
if (!"skip-crowds" %in% args) {
  save_check(4)
  crowd_check(raw,stored$crowd$summary)
}
if (!"core-only" %in% args) {
  source("analysis/03_tier1/separate.R")
  for (i in 5:8) save_check(i)
  attention(long,baseline$anchors)
  mechanism(long,baseline)
  raw_effects(baseline)
  belief(long,stored,sds)
}
