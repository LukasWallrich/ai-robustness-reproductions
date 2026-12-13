probability <- function(x,k) {
  if (is.infinite(k)) return((x>.5)+.5*(x==.5))
  x^k/(x^k+(1-x)^k)
}
backend <- function() {
  # Run the released function verbatim with its free variable k in this frame.
  code <- readLines("original/Code/plot_figures.R", warn=FALSE)
  eval(parse(text=code[97:111]))
  set.seed(1)
  rows <- list()
  for (k in c(1,2,5)) for (x in c(.3,.5,.6)) {
    sim <- mean(replicate(1e5,decision_rule(x)))/100
    exact <- probability(x,k)
    stopifnot(abs(sim-exact)<=.005)
    rows[[length(rows)+1]] <- list(k=k,x=x,simulated=sim,exact=exact)
  }
  rows
}
mapping <- function(d) {
  p <- subset(d,response=="probability" & experiment!="Exp3")
  g <- p$ground_truth
  ti <- which(p$repetition==g)
  base <- 100*(p$repetition>g)
  rates <- c(thr1=50,thr2_60=60,thr2_40=40)
  observed <- lapply(rates, function(r) means(subset(d,response=="point" & ground_truth==r)))
  groups <- lapply(rates, function(r) split(which(g==r),p$subject[g==r]))
  score <- function(y, cols=1:3, cache=TRUE) {
    t(vapply(cols,function(i) {
      z <- if(cache) vapply(groups[[i]],function(idx) mean(y[idx]), numeric(1)) else
        tapply(y[g==rates[i]],p$subject[g==rates[i]],mean)
      b <- extractBF(ttestBF(unname(observed[[i]]),as.numeric(z)))$bf
      stopifnot(is.finite(b), b>0)
      c(bf=b,model=mean(z))
    },numeric(2)))
  }
  generate <- function(j,pi,idx,cols=1:3,cache=TRUE) {
    sims <- parallel_map(idx, function(m) {
      set.seed(100000*j+m)
      if(j==7) {
        y <- base
        y[ti] <- rbinom(length(ti),1,g[ti]/100)*100
      } else y <- rbinom(length(g),1,pi)*100
      score(y,cols,cache)
    })
    simplify2array(sims)
  }
  list(x=p$repetition/100,g=g,ties=ti,base=base,rates=rates,observed=sapply(observed,mean),
       score=score,generate=generate)
}
cell_stat <- function(b) max(apply(b,1,median))
simulation <- function(a,expected,obs) {
  b <- a[,"bf",,drop=FALSE]
  dim(b) <- c(length(obs),dim(a)[3])
  n <- ncol(b)
  set.seed(3)
  boot <- replicate(2000, cell_stat(b[,sample.int(n,n,TRUE),drop=FALSE]))
  ci <- ci95(boot)
  cutoffs <- c(1/3,3,10)
  conditions <- lapply(seq_along(obs),function(i) {
    z <- a[i,"model",]
    se <- sd(z)/sqrt(n)
    error <- mean(z)-expected[i,"model"]
    delta <- unname(obs[i])-mean(z)
    list(bf10=median(b[i,]), observed=unname(obs[i]), model=mean(z),
         observed_minus_model=delta, against_decision_stage=delta>0,
         integrated_mean=expected[i,"model"], integrated_bf10=expected[i,"bf"],
         error=error, mcse=se, agreement=abs(error)<=3*se)
  })
  names(conditions) <- names(obs)
  list(bf10=cell_stat(b), mc_ci=ci, replicates=n,
       precise=!any(cutoffs>=ci[1] & cutoffs<=ci[2]), conditions=conditions)
}
reconstruction <- function(d, native, gate1) {
  m <- mapping(d)
  stopifnot(length(m$x)==5400)
  y <- m$base
  y[m$ties] <- native$ties
  anchor <- m$score(y)[,"bf"]
  stopifnot(isTRUE(all.equal(unname(anchor), unname(native$bf),tolerance=1e-12)))
  cells <- list()
  grid <- c(1,2,5,10,20,Inf)
  for(j in seq_along(grid)) {
    pi <- probability(m$x,grid[j])
    expected <- m$score(100*pi)
    a <- primary_draws(m,j,pi)
    for(e in 1:2) {
      ii <- if(e==1) 1 else 2:3
      sub <- a[ii,,,drop=FALSE]
      summarise_draws <- function(v) simulation(v,expected[ii,,drop=FALSE],m$observed[ii])
      alt <- summarise_draws(sub)
      failed <- NULL
      if(!alt$precise) {
        failed <- list(observed="Bootstrap interval includes a decision threshold", primary=alt)
        extra <- m$generate(j,pi,1001:10000,ii)
        alt <- summarise_draws(array(c(sub,extra),c(length(ii),2,10000),
                                    dimnames=dimnames(sub)))
      }
      key <- paste0("exp",e,"_k",if(j==6) "inf" else grid[j])
      entry <- cell(list(bf10=max(anchor[ii])),alt,failed,
                    constraints=length(ii),mapping_parameters=1)
      if(!all(vapply(alt$conditions, function(z) z$agreement, logical(1))))
        entry <- infeasible(entry,"failed_diagnostics","Simulation disagrees with integrated expectation")
      cells[[key]] <- entry
    }
  }
  draws <- primary_draws(m,7,NULL)
  lottery <- lapply(seq_along(m$rates),function(i) {
    bf <- draws[i,"bf",]
    list(anchor_bf10=anchor[i], tied_share=sum(m$g[m$ties]==m$rates[i])/sum(m$g==m$rates[i]),
         median=median(bf), range95=ci95(bf), below_one=mean(bf<1), below_three=mean(bf<3),
         anchor_percentile=100*mean(bf<=anchor[i]))
  })
  names(lottery) <- names(m$rates)
  result("T1-01",246,length(m$x)*2,cells,backend=gate1, tie_lottery=lottery,
         tie_rows=m$ties,tie_vector=native$ties,bootstrap_seed=3,bootstrap_resamples=2000,
         backend_seed=1,replicate_stride=100000,tie_seed_base=700000)
}

# Each replay starts with its own empty stage. The seven primary batches
# depend on the IID rows but not on the native RNG stream or either Stan fit.
primary_draws <- function(m,j,pi) {
  stage <- Sys.getenv("stage")
  stopifnot(nzchar(stage))
  path <- file.path(stage,paste0("mapping-",j,".rds"))
  key <- tools::md5sum(c("data/raw/IID_dat.csv","analysis/03_tier1/mapping.R"))
  if(file.exists(path)) {
    x <- readRDS(path)
    stopifnot(identical(key,x$key))
    return(x$draws)
  }
  draws <- m$generate(j,pi,1:1000)
  tmp <- tempfile(tmpdir=stage)
  saveRDS(list(key=key,draws=draws),tmp)
  stopifnot(file.rename(tmp,path))
  draws
}
