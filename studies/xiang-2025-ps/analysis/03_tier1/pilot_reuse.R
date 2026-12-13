# Separate compile timing for the smaller synthetic data's distinct brms
# prior constants, and verify update() against a direct refit.
suppressPackageStartupMessages({library(brms);library(dplyr)})
source("analysis/03_tier1/models.R")
dir.create("analysis/03_tier1/checkpoints",recursive=TRUE,showWarnings=FALSE)
d <- read.csv("review/step2_synthetic/IID_dat_small.csv") |>
  filter(experiment=="Exp1b") |> group_by(subject,streak) |>
  summarise(repetition=mean(repetition),.groups="drop")
code <- make_stancode(quadratic,data=d)
stopifnot(identical(as.character(code),as.character(make_stancode(piecewise,data=arms(d,5)))))
path <- "analysis/03_tier1/checkpoints/small.rds"
print(system.time({
  compiled <- if(file.exists(path)) readRDS(path) else rstan::stan_model(model_code=code)
}))
if(!file.exists(path)) saveRDS(compiled,path,compress=FALSE)
for(name in c("anchor","two_lines","updated","direct")) {
  sampling <- system.time(fit <- switch(name,
    anchor=brm(quadratic,data=d,iter=160,seed=1,cores=1,refresh=0),
    two_lines=brm(piecewise,data=arms(d,5),iter=160,seed=1,cores=4,refresh=0),
    updated=update(fit,newdata=arms(d,4),iter=160,seed=1,cores=4,refresh=0,recompile=FALSE),
    direct=brm(piecewise,data=arms(d,4),iter=160,seed=1,cores=4,refresh=0)))
  if(name=="updated") previous <- as.matrix(fit)
  if(name=="direct") stopifnot(identical(previous,as.matrix(fit)))
  pp <- system.time(out <- model_summary(fit))
  wr <- system.time(jsonlite::write_json(out,tempfile(),digits=17))
  cat(name,sampling[3],pp[3],wr[3],grep("VmHWM",readLines("/proc/self/status"),value=TRUE),"\n")
}
