# Manual report assembler, never part of analysis replay.
source("analysis/03_tier1/model.R")
source("analysis/03_tier1/data.R")
source("analysis/03_tier1/grid.R")
cache <- "analysis/03_tier1/checkpoints"
shapes <- c("null","one","prior_light","concerns","aim_light","all_pair","documented","aim_heavy",
            "status_mix","pool_one_slope","pool_mod","pool_slope","pool_mix","four","three","pool_one")
metrics <- function(shape,route) {
  logfile <- file.path(cache,paste0("pilot-",shape,"-",route,".log"))
  if(!file.exists(logfile)) return(NULL)
  log <- readLines(logfile)
  line <- grep("^PHASE_SECONDS",log,value=TRUE)
  peak <- grep("^PEAK_PSS_KIB",log,value=TRUE)
  if(length(line)!=1 || length(peak)!=1) return(NULL)
  parts <- strsplit(trimws(line)," +")[[1]]
  peaks <- regmatches(peak,gregexpr("(?<=: )[0-9]+",peak,perl=TRUE))[[1]]
  phase_names <- c("compile","sample","post_process","write")
  phase_peaks <- vapply(phase_names,function(phase) {
    match <- regmatches(peak,regexec(paste0("'",phase,"': ([0-9]+)"),peak))[[1]]
    if(length(match)) as.numeric(match[2])/1024^2 else NA_real_
  },0)
  c(n=as.numeric(parts[4]),compile=as.numeric(parts[5]),sample=as.numeric(parts[6]),
    post=as.numeric(parts[7]),write=as.numeric(parts[8]),peak=max(as.numeric(peaks))/1024^2,
    setNames(phase_peaks,paste0("memory_",phase_names)))
}
both <- lapply(setNames(shapes,shapes),function(s) lapply(c(ordinary="ordinary",compressed="compressed"),
                                                         function(r) metrics(s,r)))
both <- Filter(function(z) !is.null(z$ordinary) && !is.null(z$compressed),both)
jobs <- make_grid(prepare_data())
table <- memory_table <- proof <- character()
for(s in names(both)) {
  for(route in c("ordinary","compressed")) {
    x <- both[[s]][[route]]
    values <- x[paste0("memory_",c("compile","sample","post_process","write"))]
    memory_table <- c(memory_table,paste0("| ",s," | ",route," | ",
      paste(ifelse(is.na(values),"—",sprintf("%.2f",values)),collapse=" | ")," |"))
    table <- c(table,sprintf("| %s | %s | %d | %.2f | %.2f | %.2f | %.3f | %.2f |",
                 s,route,x[1],x[2],x[3],x[4],x[5],x[6]))
  }
  p <- lapply(c("ordinary","compressed"),function(r)readRDS(file.path(cache,paste0("pilot_",s,"_",r,".rds"))))
  a <- p[[1]]
  b <- p[[2]]
  dg <- max(abs(unlist(a$grad)-unlist(b$grad)))
  dp <- max(abs(a$lp-b$lp))
  z <- max(abs(a$coefs$mean-b$coefs$mean)/sqrt(a$coefs$mcse_mean^2+b$coefs$mcse_mean^2))
  stopifnot(dp<1e-7,dg<1e-7,all(is.finite(c(z,a$logml,b$logml))))
  proof <- c(proof,sprintf("| %s | %.2g | %.2g | %.2f | %.3f |",s,dp,dg,z,abs(median(a$logml)-median(b$logml))))
}
shape_for <- function(j) {
  q <- length(j$outcomes)
  if(j$group=="slope") return(if(q==1L) "pool_one_slope" else "pool_slope")
  if(j$group=="intercept") return(if(q==1L) "pool_one" else if(length(unique(lengths(j$fixed)))>1L) "pool_mix" else "pool_mod")
  if(q==3L) return("three")
  if(q==4L) return(if(any(lengths(j$fixed)>1)) "status_mix" else "four")
  if(length(j$fixed[[1]])) "one" else "null"
}
estimate <- function(keys) {
  total <- 0
  for(k in keys) {
    s <- shape_for(jobs$jobs[[k]])
    if(is.null(both[[s]])) return(NA_real_)
    x <- both[[s]]$compressed
    total <- total+25*(x["sample"]+x["post"])+x["write"]
  }
  as.numeric(total/2/3600)
}
seen <- character()
projections <- character()
for(id in names(jobs$grid)) {
  keys <- setdiff(unique(unlist(jobs$grid[[id]],use.names=FALSE)),seen)
  seen <- union(seen,keys)
  est <- estimate(keys)
  projections <- c(projections,sprintf("| %s | %d | %s |",id,length(keys),
                             if(is.na(est)) "Awaiting pilot" else sprintf("%.2f",est)))
}
eqlog <- grep("^DRAW_PHASE_SECONDS",readLines(file.path(cache,"pilot-eq.log")),value=TRUE)
paired <- grep("^PAIRED_BRIDGE",readLines(file.path(cache,"paired-bridge.log")),value=TRUE)
stopifnot(length(paired)==3L)
paired <- vapply(strsplit(trimws(paired)," +"),function(z) sprintf("| %s | %.2g |",z[2],as.numeric(z[3])),"")
doc <- c("# Stan performance on openclaw","",
 "The reference host has four cores and 15.5 GiB RAM. The Step 2 full-size synthetic benchmark projected 1,986 seconds of sampling and 147 seconds of bridge work for a pooled interaction fit, and 3,000 and 170 seconds for a multivariate random-slope fit. Those timings use four cores per fit. The grid below counts distinct seeded inputs, including the requested delivered-basis comparisons and reporting-only models.","",
 "## Synthetic pilots","",
 "The manual pilot used the Step 2 synthetic RDS files, four chains, 400 iterations including 200 warm-up, and ten normal bridge repetitions. Each ordinary fit used the brms-generated observation-level likelihood. Each compressed fit used the same parameters, priors, group effects and residual correlations. The compact calculation uses a QR decomposition of the joint design and response matrix within each study. Orthogonal rotation preserves the residual cross-product for every coefficient vector. The normalising constant and log determinant use the original observation count. Bridge sampling therefore sees the complete normalised density.","",
 "Compilation is cached by the Stan source digest. Generic response names, data-supplied predictor indices and data-supplied coefficient prior scales permit reuse across outcomes, priors and single-indicator assignments. Each full-fit worker uses two cores across four chains and across bridge evaluations. Two independent workers can run together. During synthetic compilation the first sixteen Study 4 fits and the corrected pooled threat alternative used one worker core each with four sequential chains. Every comparison reuses its unchanged null and any shared source draws. Source fits used only for equivalence skip marginal likelihood estimation. The checkpoints include the locked seed, actual inputs and implementation digest. Sampling interruptions resume the same specification.","",
 "Cold compilation took 69.94 seconds for the ordinary scalar null and 72.59 seconds for its compact equivalent. The pooled four-response interaction took 99.88 and 104.61 seconds, respectively. The compile column below includes preparing data and loading the existing DSO when available. Process-tree memory is peak proportional set size sampled every tenth of a second, including compiler children. Timings can include contention from another pilot. Writes below the clock resolution are recorded as zero.","",
 "| Synthetic unit | Likelihood | Rows | Compile/load (s) | Sample (s) | Post-process (s) | Write (s) | Peak GiB |",
 "|---|---|---:|---:|---:|---:|---:|---:|",table,"",
 "<details>","<summary>Peak memory by phase (GiB)</summary>","",
 "A dash marks phases that finished between memory samples.","",
 "| Synthetic unit | Likelihood | Compile/load | Sample | Post-process | Write |",
 "|---|---|---:|---:|---:|---:|",memory_table,"","</details>","",
 "T1-01 spans the scalar null and pooled interaction. T1-02 spans the Study 5 scalar null and pooled interaction. T1-04 spans the Study 4 status comparison and the pooled mixture/interaction models. T1-05 spans the single- and four-response random-slope models. T1-07 spans the documented two-arm subset and all-participant pair. T1-08 includes the pilot-study inclusion outcome and Study 6 multivariate AIM fit. T1-09 compares scalar bias and concern fits. T1-06 uses closed-form and REML analyses. T1-03 reads existing draws, with no additional sampling or bridge estimation.","",
 "The synthetic T1-03 timings give the number of indicators, draws per indicator, post-processing seconds and write seconds. The process used 1.20 GiB maximum resident memory including both source fits.","",paste0("- ",sub("^DRAW_PHASE_SECONDS ","",eqlog)),"",
 "## Numerical agreement","",
 "For each unit the ordinary and compact programs evaluate eight identical unconstrained parameter vectors. The first two differences include prior, transformation and Gaussian normalisation terms. The posterior column reports the largest absolute coefficient-mean difference in combined Monte Carlo standard errors across coefficients and intercepts. Bridge gaps are absolute differences between median log marginal likelihoods on these short pilots.","",
 "| Unit | Max log-density difference | Max gradient difference | Max posterior difference (MCSE) | Log bridge gap |","|---|---:|---:|---:|---:|",proof,"",
 "The paired bridge check reuses the same ordinary posterior draws, normal proposals and bridge seed, changing only the evaluator of the normalised log density. Each row gives the largest absolute difference across all ten corresponding log marginal likelihoods. This isolates the likelihood calculation from differences between finite MCMC samples.","",
 "| Paired synthetic unit | Maximum absolute difference |","|---|---:|",paired,"",
 "## Reporting-only seed assignments","",
 "For delivered-basis sensitivity fits without a separately numbered seed, the run reuses the corrected-basis seed for the same comparison. The reported narrower-prior concerns alternative uses the first unassigned T1-09 index, 20260905. The deciding fits use the locked script seeds and replacement rule.","",
 "## Full-run projection","",
 "Before starting empirical T1-01 fits, the scalar and four-response interaction pilots bounded a simple scheduling estimate. Using 5 to 12 seconds per short fit for sampling plus post-processing, 48 distinct primary fits, a factor of 25 for the iteration count, and two concurrent units gives approximately 0.8 to 2.0 hours for T1-01 before cold compilation and fallbacks. The detailed schedule below uses additional shape-specific pilots.","",
 "Hours below use the measured compressed sample and post-processing time multiplied by 25 for 10,000 iterations, divided across two concurrent independent fits. Compilation and output are additional. Sample and bridge setup costs are included in the scaled quantity. Full-size geometry, convergence-triggered refits and warp-3 costs introduce uncertainty. The earlier full-size benchmark put the F1 sampling cost for pooled intercept models near four times primary sampling. Only completed fits determine the registered gates.","",
 "| Check | Additional distinct fitted inputs | Projected primary hours |","|---|---:|---:|",projections,"",
 "Manual measurement scripts are pilot.R, pilot_memory.py, pilot_draws.R, pilot_bridge.R and performance.R under analysis/03_tier1. Their scratch outputs are under the ignored checkpoints directory.")
writeLines(doc,"analysis/03_tier1/PERFORMANCE.md")
