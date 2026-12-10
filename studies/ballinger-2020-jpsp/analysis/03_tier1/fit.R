interval <- function(x) list(estimate=mean(x),sd=sd(x),ci=unname(quantile(x,c(.025,.975))),
  ci_level=95,hdi=as.numeric(ggdist::hdi(x,.width=.95)))
inspect_fit <- function(f,s) {
  x <- as.array(f)
  keys <- dimnames(x)[[3]]
  # These constrained-matrix entries are exactly zero or one by construction.
  structural <- function(v) {
    if(!grepl("^(Lrescor|L_[0-9]+|Cor_[0-9]+|Rescor)\\[",v)) return(FALSE)
    ij <- as.integer(strsplit(sub(".*\\[|\\]$","",gsub("\\]$","",v)),",")[[1]])
    if(startsWith(v,"L")) ij[1]<ij[2] || all(ij==1L) else ij[1]==ij[2]
  }
  keep <- !vapply(keys,structural,FALSE)
  diagnostics <- posterior::summarise_draws(posterior::as_draws_array(x[,,keep,drop=FALSE]),
                                            "rhat","ess_bulk","ess_tail")
  div <- sum(vapply(rstan::get_sampler_params(f,inc_warmup=FALSE),function(z) sum(z[,"divergent__"]),0))
  valid <- all(is.finite(as.matrix(diagnostics[,-1])))
  diag <- list(pass=valid && all(diagnostics$rhat<=1.01 & diagnostics$ess_bulk>=400 &
             diagnostics$ess_tail>=400) && div==0,rhat=max(diagnostics$rhat),
             ess_bulk=min(diagnostics$ess_bulk),ess_tail=min(diagnostics$ess_tail),divergences=div)
  coefs <- draws <- group_sd <- list()
  for(i in seq_along(s$outcomes)) {
    sf <- if(length(s$outcomes)==1L) "" else paste0("_y",i)
    pars <- c(paste0("b",sf,"_Intercept"),if(length(s$fixed[[i]]))
              paste0("b",sf,"[",seq_along(s$fixed[[i]]),"]"))
    stopifnot(all(pars %in% keys))
    nm <- c("Intercept",s$fixed[[i]])
    vals <- lapply(pars,function(k) as.numeric(x[,,k]))
    coefs[[s$outcomes[i]]] <- setNames(lapply(vals,interval),nm)
    if(length(nm)>1L) draws[[s$outcomes[i]]] <- tail(vals,1)[[1]]
    if(s$group=="slope") group_sd[[s$outcomes[i]]] <- interval(as.numeric(x[,,paste0("sd_",i,"[2]")]))
  }
  list(gate=diag,parameters=as.data.frame(diagnostics),coefficients=coefs,
       draws=draws,slope_sds=group_sd)
}
fit_job <- function(job,id,cores=2L) {
  signature <- digest::digest(list(job,checks_sha,
    unname(tools::md5sum(c("analysis/03_tier1/model.R","analysis/03_tier1/fit.R")))))
  path <- file.path(cache,paste0(id,"-",signature,".rds"))
  if(file.exists(path)) return(path)
  s <- do.call(make_spec,job)
  model <- compile_model(s$code)
  chainfiles <- character()
  sampled <- function(f1) {
    p <- paste0(path,if(f1) ".F1" else ".primary")
    chainfiles <<- unique(c(chainfiles,p))
    if(file.exists(p)) return(readRDS(p))
    f <- sample_model(model,s$dat,s$seed,s$group,cores,if(f1) 20000L else 10000L,f1)
    expected <- if(f1) 10000L else 5000L
    stopifnot(f@mode==0L,length(f@sim$samples)==4L,all(f@sim$n_save-f@sim$warmup2==expected))
    atomic_rds(f,p,compress=TRUE)
    f
  }
  bridge <- function(f,method) {
    set.seed(s$seed)
    b <- bridgesampling::bridge_sampler(f,method=method,repetitions=10L,cores=cores,silent=TRUE)
    stopifnot(length(b$logml)==10L)
    v <- b$logml
    list(pass=all(is.finite(v)) && diff(range(v))<=.20,method=method,logml=unname(v),
         median=median(v),spread=diff(range(v)))
  }
  message(id," seed ",s$seed," n ",nrow(s$data))
  f <- sampled(FALSE)
  summ <- inspect_fit(f,s)
  gates <- list(primary=summ$gate)
  f1 <- !summ$gate$pass
  failed_primary <- NULL
  if(f1) {
    failed_primary <- summ
    failed_primary$draws <- NULL
    f <- sampled(TRUE)
    summ <- inspect_fit(f,s)
    gates$F1 <- summ$gate
  }
  source <- summ
  route <- if(f1) "F1" else "primary"
  source_route <- route
  bridges <- list()
  ll <- NA_real_
  if(summ$gate$pass && !isTRUE(attr(job,"source_only"))) {
    b <- bridge(f,"normal")
    bridges$normal <- b
    if(!b$pass) {
      route <- "F-BRIDGE"
      b <- bridge(f,"warp3")
      bridges$warp3 <- b
      if(!b$pass) {
        if(!f1) {
          f <- sampled(TRUE)
          summ <- inspect_fit(f,s)
          gates$F1 <- summ$gate
        }
        if(summ$gate$pass) {
          b <- bridge(f,"normal")
          bridges$F1_normal <- b
        }
      }
    }
    if(summ$gate$pass && b$pass) ll <- b$median
  }
  rows <- as.data.frame(table(study=s$data$Study,arm=s$data$arm),stringsAsFactors=FALSE)
  rows <- rows[rows$Freq>0,]
  ans <- list(seed=s$seed,n_rows=nrow(s$data),rows_by_study_arm=rows,
    outcomes=s$outcomes,predictors=s$fixed,prior_scale=s$scale,group=s$group,
    gates=gates,bridges=bridges,source=source,final=summ,source_route=source_route,
    route=route,logml=ll)
  if(!is.null(failed_primary)) ans$failed_primary <- failed_primary
  atomic_rds(ans,path,compress=TRUE)
  unlink(chainfiles)
  path
}
# Compile distinct models in a single process to avoid concurrent DSO writes.
# Two independent fits each use two cores, and each has four locked chains.
run_jobs <- function(keys,jobs) {
  keys <- unique(as.character(keys))
  compiled <- new.env(parent=emptyenv())
  for(k in keys) {
    job <- jobs[[k]]
    shape <- paste(length(job$outcomes),job$group,paste(lengths(job$fixed)>0,collapse=""),sep="-")
    if(is.null(compiled[[shape]])) {
      s <- do.call(make_spec,job)
      compile_model(s$code)
      compiled[[shape]] <- TRUE
    }
  }
  out <- parallel::mclapply(keys,function(k) fit_job(jobs[[k]],k),
        mc.cores=2L,mc.preschedule=FALSE,mc.set.seed=FALSE)
  stopifnot(all(vapply(out,function(p) is.character(p) && length(p)==1L &&
                         !inherits(p,"try-error") && file.exists(p),FALSE)))
  setNames(unlist(out,use.names=FALSE),keys)
}
