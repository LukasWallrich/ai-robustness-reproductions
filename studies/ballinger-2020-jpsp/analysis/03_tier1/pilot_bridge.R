# Compare bridge output on exactly the same posterior draws and proposals.
# This separates numerical likelihood agreement from finite-chain variability.
source("analysis/03_tier1/model.R")
for(shape in c("pool_mod","pool_mix","pool_slope")) {
  d <- subset(readRDS("review/step2_synthetic/syn_pooled.rds"),Race==8)
  d$x <- d$DiversityCBMC.f
  d$m <- d$ZConservatism
  y <- c("ZBECUT","ZBelong_r","ZNegEmot","ZGPE_r")
  fixed <- rep(list(if(shape=="pool_slope") "x" else c("x","m","x:m")),4)
  if(shape=="pool_mix") fixed[-1] <- rep(list(c("x","m")),3)
  group <- if(shape=="pool_slope") "slope" else "intercept"
  s <- make_spec(d,y,fixed,group,if(shape=="pool_mix") rep(1,4) else rep(.524,4),20260101L)
  ref <- compile_model(s$reference_code)
  compact <- compile_model(s$code)
  f <- sample_model(ref,s$reference_data,s$seed,group,1L,iterations=400L)
  # The second stanfit supplies only the unconstrain and log_prob methods.
  density <- rstan::sampling(compact,data=s$dat,chains=0L,seed=s$seed)
  bridge <- function(model) {
    set.seed(s$seed)
    bridgesampling::bridge_sampler(f,stanfit_model=model,method="normal",repetitions=10L,
                                  cores=1L,silent=TRUE)$logml
  }
  reference <- bridge(f)
  rotated <- bridge(density)
  difference <- max(abs(reference-rotated))
  stopifnot(length(reference)==10L,is.finite(difference),difference<1e-7)
  cat("PAIRED_BRIDGE",shape,difference,"\n")
}
