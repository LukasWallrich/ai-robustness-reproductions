passes <- function(e) isTRUE(e$converged && e$admissible && e$positive_se && e$failed<=e$draws*.01)
benchmark <- function(a) {
  x <- neg(a$norm$indirect1)
  list(estimate=a$norm$indirect2$estimate-a$norm$indirect1$estimate,
       ci=x$ci,ci_level=95,width_source="negative self indirect effect")
}
assess_pair <- function(x,y) {
  a <- x$norm$diff; b <- y$norm$diff
  limit <- 3*sqrt(a$mcse^2+b$mcse^2)
  list(primary=x,replication=y,agreement_limit=limit,
       agree=all(abs(a$ci-b$ci)<=limit),resolved=all(abs(a$ci)>3*a$mcse),
       same_side=sign(a$ci)==sign(b$ci),
       failures_ok=all(c(x$failed,y$failed)<=.01*x$draws))
}
indirect_contrast <- function(d) {
  save_check(7)
  run <- function(key,B=5000L) {
    fit <- fit_sem(d,key,B)
    if(key %in% c("main","replicate")) with_mc(fit) else effects(fit)
  }
  keys <- c("main","replicate","anchor","four","noskills")
  units <- setNames(parallel_units(keys,run),keys)
  a <- units$anchor
  stopifnot(identical(a$norm$indirect1$estimate,units$main$norm$indirect1$estimate),
            identical(a$norm$indirect2$estimate,units$main$norm$indirect2$estimate))
  pair <- assess_pair(units$main,units$replicate)
  history <- list(primary=pair)
  route <- "primary"
  refit <- function(B) do.call(assess_pair,parallel_units(keys[1:2],function(key) run(key,B)))
  observed <- NULL
  if(!pair$failures_ok) {
    observed <- "The completed bootstrap exceeded the failed-draw limit."
    route <- "F1"
    history$F1 <- pair <- refit(10000L)
  }
  if(!pair$agree || !pair$resolved) {
    if(is.null(observed)) observed <- if(!pair$agree) "Seed agreement failed." else
      "A normal interval endpoint was within the Monte Carlo resolution limit."
    route <- "F2"
    history$F2 <- pair <- refit(50000L)
  }
  main <- pair$primary
  direction <- a$norm$indirect1$estimate<0
  ok <- direction && passes(main) && passes(pair$replication) && pair$agree &&
    a$converged && a$admissible
  result <- cell(benchmark(a),main$norm$diff,ok,route,observed,
    if(direction) "Mediation fit, bootstrap failure rate or seed agreement failed." else
      "The anchor self indirect effect was not negative.",
    if(direction) "failed_diagnostics" else "nonidentified")
  save_check(7,nrow(d),list(diff_norm=result),flow=attr(d,"flow"),anchor=a,
    replicate_seed=2024L,history=history,diff_perc=main$perc$diff,
    diff_4item=units$four,diff_noskills=units$noskills,
    negative_self_noskills=neg(units$noskills$norm$indirect1),
    mc_boundary_sensitive=route=="F2" && !pair$resolved,seed_same_side=pair$same_side,
    interval_disagreement=any(sign(main$norm$diff$ci)!=sign(main$perc$diff$ci)))
}
