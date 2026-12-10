# Manual timing only. Keep all measurements and temporary fits out of replay.
source("analysis/03_tier1/model.R")
args <- commandArgs(TRUE)
shape <- args[1]
route <- args[2]
src <- switch(shape,three="s6p", aim_light="s6p", aim_heavy="s6",
              documented="s6",all_pair="s5", prior_light="s5",
              if(startsWith(shape,"pool")) "pooled" else "s4")
d <- readRDS(paste0("review/step2_synthetic/syn_",src,".rds"))
if(src=="pooled") {
  d <- subset(d,Race==8)
  d$x <- d$DiversityCBMC.f
  d$m <- d$ZConservatism
} else {
  if(src=="s4") {
    d <- subset(d,Race==8)
    d$x <- d$Diversity
    d$m <- d$StatusThreat
    d$concerns <- as.numeric(scale(rowMeans(d[paste0("Concerns_",1:3)])))
  } else {
    if(shape=="documented") d <- subset(d,Race==8 & Master_Outlier==0)
    arms <- if(shape %in% c("three","aim_light","aim_heavy")) c(2,3) else c(1,2)
    d <- d[d$Diversity %in% arms,]
    d$x <- match(d$Diversity,arms)-1.5
  }
  d$Study <- src
}
y <- c("ZBECUT","ZBelong_r","ZNegEmot","ZGPE_r")
if(shape %in% c("one","null","pool_one","pool_one_slope","aim_light","prior_light")) y <- "ZWhites_Included"
if(shape=="concerns") y <- "concerns"
if(shape=="three") y <- y[1:3]
grp <- if(shape %in% c("pool_slope","pool_one_slope")) "slope" else if(src=="pooled") "intercept" else "none"
if(shape=="pool_one_slope") d <- subset(d,Study %in% c("4","5","6p","7"))
fixed <- rep(list(if(shape %in% c("null","prior_light","aim_light","documented")) character() else "x"),length(y))
if(shape %in% c("pool_mod","pool_mix","status_mix")) fixed <- rep(list(c("x","m","x:m")),4)
if(shape %in% c("pool_mix","status_mix")) fixed[-1] <- rep(list(c("x","m")),3)
phase <- function(p) writeLines(p,Sys.getenv("PILOT_PHASE",file.path(cache,"pilot.phase")))
phase("compile")
t0 <- elapsed()
s <- make_spec(d,y,fixed,grp,if(shape=="pool_mix" || shape=="status_mix") c(1,1,1,1) else rep(.524,length(y)),20260101L)
ref <- route=="ordinary"
model <- compile_model(if (ref) s$reference_code else s$code)
dat <- if (ref) s$reference_data else s$dat
t1 <- elapsed()
phase("sample")
f <- sample_model(model,dat,s$seed,grp,if(ref) 4L else 2L,iterations=400L)
stopifnot(f@mode==0L,length(f@sim$samples)==4L)
clock <- rstan::get_elapsed_time(f)
t2 <- elapsed()
phase("post_process")
set.seed(s$seed)
br <- bridgesampling::bridge_sampler(f,method="normal",repetitions=10,cores=2L,silent=TRUE)
b <- grep("^b(\\[|_y[0-9]+\\[)|^Intercept",dimnames(as.array(f))[[3]],value=TRUE)
z <- posterior::summarise_draws(posterior::as_draws_array(as.array(f,pars=b)),"mean","mcse_mean")
# Evaluate the same parameter vectors under each likelihood. This comparison
# includes the additive normalising constants needed by bridge sampling.
points_path <- file.path(cache,paste0("pilot_",shape,"_points.rds"))
if(ref) {
  set.seed(20260101)
  u <- lapply(seq_len(8),function(i) rnorm(rstan::get_num_upars(f),sd=.3))
  atomic_rds(u,points_path)
} else u <- readRDS(points_path)
lp <- vapply(u,function(x) rstan::log_prob(f,x,adjust_transform=TRUE),0)
grad <- lapply(u,function(x) as.numeric(rstan::grad_log_prob(f,x,adjust_transform=TRUE)))
t3 <- elapsed()
phase("write")
dest <- file.path(cache,paste0("pilot_",shape,"_",route,".rds"))
atomic_rds(list(coefs=z,lp=lp,grad=grad,logml=br$logml,chain_seconds=clock),dest)
t4 <- elapsed()
cat("PHASE_SECONDS",shape,route,nrow(s$data),t1-t0,t2-t1,t3-t2,t4-t3,"\n")
phase("finished")
