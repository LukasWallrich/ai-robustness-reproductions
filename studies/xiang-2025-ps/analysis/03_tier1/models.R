# Preserve the authors' order of aggregation and brms defaults.
quadratic <- repetition ~ 1 + I(streak^2) + streak + (1 + I(streak^2) + streak | subject)
piecewise <- repetition ~ 1 + xlow + xhigh + high + (1 + xlow + xhigh | subject)
arms <- function(d, cut) {
  transform(d, xlow = pmin(streak-cut, 0), xhigh = pmax(streak-cut, 0),
            high = as.numeric(streak >= cut))
}
model_summary <- function(fit) {
  s <- posterior::summarise_draws(posterior::as_draws_array(fit),
                                   "rhat", "ess_bulk", "ess_tail")
  p <- brms::fixef(fit)
  coef <- lapply(seq_len(nrow(p)), function(i)
    list(estimate = p[i,1], sd = p[i,2], ci = unname(p[i,3:4])))
  names(coef) <- rownames(p)
  d <- list(max_rhat = max(s$rhat), min_bulk = min(s$ess_bulk),
            min_tail = min(s$ess_tail), divergences = sum(rstan::get_num_divergent(fit$fit)))
  d$pass <- with(d, isTRUE(max_rhat <= 1.01 && min_bulk >= 400 &&
                            min_tail >= 400 && divergences == 0))
  list(coefficients = coef, diagnostics = d, n = nrow(fit$data))
}

shape_check <- function(d,native) {
  anchor <- native$quadratic
  p <- anchor$coefficients
  stopifnot(length(p)==3, names(p)[3]=="streak")
  b <- p[[2]]$estimate
  vertex <- -p$streak$estimate/(2*b)
  cut <- if(b>0) min(7,max(2,floor(vertex+.5))) else 5
  anchor$vertex <- vertex
  trials <- subset(d,experiment=="Exp1b")
  data <- dplyr::summarise(dplyr::group_by(trials,subject,streak),
                           repetition=mean(repetition),.groups="drop")
  stopifnot(nrow(data)==anchor$n)
  # RStan recognises the previously compiled object by exact Stan source.
  # brms supplies the design matrices and column counts as data.
  assign("native_stan",readRDS(file.path(Sys.getenv("stage"),"compiled.rds")),envir=.GlobalEnv)
  summarise_knot <- function(k, fallback=FALSE) {
    # Cache only completed summaries in this replay's private stage.
    file <- file.path(Sys.getenv("stage"),paste0("knot-",k,"-",fallback,".rds"))
    if(file.exists(file)) return(readRDS(file))
    gc()
    message("Fitting knot ", k, if(fallback) " (F1)" else "")
    fit <- if(fallback)
      brms::brm(piecewise,data=arms(data,k),iter=8000,seed=1,cores=workers,
                control=list(adapt_delta=.99),refresh=0) else
      brms::brm(piecewise,data=arms(data,k),iter=4000,seed=1,cores=workers,refresh=0)
    summary <- model_summary(fit)
    tmp <- tempfile(tmpdir=dirname(file))
    saveRDS(summary,tmp)
    stopifnot(file.rename(tmp,file))
    summary
  }
  alt <- summarise_knot(cut)
  failed <- NULL
  if(!alt$diagnostics$pass) {
    failed <- list(observed="Convergence gate failed",primary=alt)
    alt <- summarise_knot(cut,TRUE)
  }
  sensitivity <- lapply(c(cut-1,cut+1),function(k)
    c(list(breakpoint=k),summarise_knot(k)))
  trial <- cr2(arms(trials,cut),repetition~xlow+xhigh+high,c("xlow","xhigh","high"))
  test <- cell(anchor,alt,failed,gate=alt$diagnostics,breakpoint=cut,
               sensitivity=sensitivity,trial=trial,upper_arm_trials=sum(trials$streak>=cut),
               above_breakpoint_trials=sum(trials$streak>cut),trials=nrow(trials))
  if(!alt$diagnostics$pass)
    test <- infeasible(test,"failed_diagnostics","Both completed fits failed the convergence gate")
  result("T1-07",1,nrow(data),list(two_lines=test))
}
