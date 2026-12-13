suppressPackageStartupMessages({library(brms); library(dplyr)})
source("analysis/03_tier1/models.R")
dir.create("analysis/03_tier1/checkpoints",recursive=TRUE,showWarnings=FALSE)
pilot <- function(size) {
  d <- read.csv(paste0("review/step2_synthetic/IID_dat_", size, ".csv"))
  d |> filter(experiment=="Exp1b") |> group_by(subject, streak) |>
    summarise(repetition=mean(repetition), .groups="drop") |> arms(5)
}
for (kind in c("quadratic", "piecewise")) {
  f <- get(kind)
  path <- paste0("analysis/03_tier1/checkpoints/",kind,".rds")
  code <- make_stancode(f, data=pilot("full"))
  compile <- system.time({
    compiled <- if (file.exists(path)) readRDS(path) else rstan::stan_model(model_code=code)
  })
  if (!file.exists(path)) saveRDS(compiled, path)
  print(compile)
  for (size in c("small","full")) {
    d <- pilot(size)
    for (cores in c(1,4)) {
      set.seed(246)
      sample_time <- system.time(fit <- brm(f, data=d, iter=160, seed=1, cores=cores, refresh=0))
      state <- .Random.seed
      if (cores==1) {
        draws <- as.matrix(fit)
        rng <- state
      }
      post <- system.time(out <- model_summary(fit))
      write <- system.time(jsonlite::write_json(out, tempfile(),digits=17))
      cat("PILOT",kind,size,cores,nrow(d),sample_time[3],post[3],write[3],
          identical(draws,as.matrix(fit)),identical(rng,state),
          grep("VmHWM",readLines("/proc/self/status"),value=TRUE),"\n")
    }
  }
}
