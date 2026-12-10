# T1-03 only post-processes source draws. Time its lightest and heaviest
# summaries directly on posterior draws from one- and four-response synthetic fits.
source("analysis/03_tier1/model.R")
source("analysis/03_tier1/fit.R")
source("analysis/03_tier1/report.R")
for(shape in c("one","pool_mod")) {
  d <- readRDS(paste0("review/step2_synthetic/syn_",if(shape=="one") "s4" else "pooled",".rds"))
  if(shape=="one") {
    d <- subset(d,Race==8)
    d$x <- d$Diversity
    d$Study <- "4"
    y <- "ZWhites_Included"
    group <- "none"
  } else {
    d <- subset(d,Race==8)
    d$x <- d$DiversityCBMC.f
    y <- c("ZBECUT","ZBelong_r","ZNegEmot","ZGPE_r")
    group <- "intercept"
  }
  s <- make_spec(d,y,rep(list("x"),length(y)),group,rep(1,length(y)),20260101L)
  model <- compile_model(s$code)
  f <- sample_model(model,s$dat,s$seed,group,2L,iterations=400L)
  z <- inspect_fit(f,s)
  times <- system.time(v <- lapply(z$draws,function(x) lapply(c(.179,.10,.20),function(m) eq(x,margin=m))))
  wt <- system.time(atomic_rds(v,file.path(cache,paste0("pilot_eq_",shape,".rds"))))
  cat("DRAW_PHASE_SECONDS",shape,length(z$draws),length(z$draws[[1]]),times[3],wt[3],"\n")
}
