t_stat <- function(d) mean(d)*sqrt(length(d))/sd(d)
likelihood <- function(d) {
  t <- t_stat(d)
  n <- length(d)
  function(delta) dt(t,n-1,ncp=delta*sqrt(n))
}
prior_data <- function() {
  bingo <- subset(read.csv("data/raw/RH2023_study2A.csv"), generator=="bingo")
  d <- vapply(split(bingo$prediction_recode,bingo$participant_id),mean,numeric(1))-50
  stopifnot(length(d)==56)
  d
}
replication <- function(d, original, anchor) {
  if(t_stat(original)>=0)
    return(infeasible(cell(anchor,list()),"nonidentified","Bingo mean is outside the fallacy direction"))
  lo <- likelihood(original)
  lr <- likelihood(d)
  null <- dt(t_stat(d),length(d)-1)
  integral <- function(f) integrate(f,-3,3,rel.tol=1e-10)$value
  reference <- integral(function(x) lo(x)*lr(x))/integral(lo)/null
  grid <- function(step) {
    x <- seq(-3,3,by=step)
    p <- lo(x)
    p <- p/sum(p)
    m <- sum(x*p)
    value <- sum(lr(x)*p)/null
    list(bf10=value, t=t_stat(d), n=length(d), integral=reference, grid_step=step,
         relative_error=abs(value-reference)/reference, endpoints=p[c(1,length(p))]/max(p),
         prior=list(t=t_stat(original),n=length(original),mean=m,sd=sqrt(sum((x-m)^2*p)),
                    ci=x[findInterval(c(.025,.975),cumsum(p))+1]))
  }
  alt <- grid(1e-4)
  failed <- NULL
  if(alt$relative_error>.01) {
    failed <- list(observed="Grid and adaptive integration disagree",primary=alt)
    alt <- grid(1e-5)
  }
  x <- cell(anchor,alt,failed,default_negative_bf10=extractBF(evidence(d,one=TRUE))$bf)
  if(any(alt$endpoints>=1e-8) || alt$relative_error>.01)
    x <- infeasible(x,"failed_diagnostics","Prior density or numerical integration gate failed")
  x
}
prior_check <- function(d) {
  ref <- prior_data()
  j <- subset(d,experiment=="Exp2a")
  v <- list(exp1a=means(subset(d,experiment=="Exp1a"))-50,
            exp2a_40=means(subset(j,ground_truth==40))-40,
            exp2a_60=means(subset(j,ground_truth==60))-60)
  tests <- lapply(v,function(x) replication(x,ref,pipeline(x)))
  result("T1-02",246,sum(lengths(v)),tests[1:2],exp2a_60=tests[[3]])
}
common_check <- function(d) {
  tests <- list()
  ref <- prior_data()
  native <- jsonlite::read_json("results/repro_anchor.json")$values
  for(e in c("Exp2a","Exp2b")) {
    z <- subset(d,experiment==e)
    g <- colour(z)
    a <- means(subset(z,ground_truth==60))
    b <- means(subset(z,ground_truth==40))
    stopifnot(isTRUE(all.equal(mean(g$a)+60,mean(a))),
              isTRUE(all.equal(mean(g$b)+40,mean(b))))
    if(e=="Exp2a") stopifnot(isTRUE(all.equal(mean(a),native$e2a60_mean$value)),
                             isTRUE(all.equal(mean(b),native$e2a40_mean$value)))
    z$Y_maj <- with(z,ifelse(ground_truth==60,repetition,100-repetition))
    trial <- cr2(z,Y_maj ~ I(ground_truth==60)+factor(subject),
                 "I(ground_truth == 60)TRUE",2)[[1]]
    trial$sign_agrees <- sign(trial$estimate)==sign(mean(g$G))
    G <- pipeline(g$G)
    x <- oriented(pipeline(b-40),G,g$G,anchor60=pipeline(a-60),level=pipeline(g$S),
                  dropped=g$dropped,trial=trial)
    if(e=="Exp2a") x$replication <- replication(g$G,ref,G)
    tests[[paste0(tolower(e),"_common")]] <- x
  }
  result("T1-03",246,sum(d$experiment %in% c("Exp2a","Exp2b")),tests)
}
comparison <- function(d) {
  x <- means(subset(d,experiment=="Exp3"))
  y <- means(subset(d,experiment=="Exp1a"))
  w <- rank_test(x,y)
  w$bf10 <- 1/(-exp(1)*w$p*log(w$p))
  w$kind <- "Sellke Bayarri Berger upper bound"
  t <- t.test(x,y)
  alt <- c(bayes(x,y),list(mean=mean(x)-mean(y),welch=list(t=unname(t$statistic),
            df=unname(t$parameter),ci=as.numeric(t$conf.int),p=t$p.value)))
  test <- oriented(w,alt,x,y)
  err <- if(test$route=="primary") alt$proportional_error else test$alternative$one_sided_error
  if(!is.finite(test$alternative$bf10) || err>.01)
    test <- infeasible(test,"failed_diagnostics","Bayes factor integration gate failed")
  result("T1-04",246,length(x)+length(y),list(exp3_vs_exp1a=test))
}
streak_check <- function(d) {
  cells <- list()
  for(e in unique(d$experiment)) {
    z <- subset(d,experiment==e)
    runs <- subset(z,streak>=2)
    z$stratum <- interaction(z$subject,z$terminal,drop=TRUE)
    slope <- cr2(z,I(repetition-ground_truth)~streak+stratum,"streak")[[1]]
    both <- e %in% c("Exp2a","Exp2b")
    if(both) {
      full <- colour(z)
      anchor <- pipeline(full$b)
      anchor$majority <- pipeline(full$a)
      anchor$common <- pipeline(full$G)
      x <- colour(runs)$G
    } else {
      anchor <- pipeline(means(z)-50)
      x <- means(runs)-50
    }
    n <- length(unique(z$subject))
    dropped <- n-length(x)
    if(both && dropped/n>.1) {
      test <- infeasible(cell(anchor,list()),"insufficient_data",
                         "Too many participants lack observations in both colours")
    } else test <- oriented(anchor,pipeline(x),x)
    test$dropped <- dropped
    test$trial_slope <- slope
    test$selected_trials <- sum(as.character(runs$subject) %in% names(x))
    cells[[paste0(tolower(e),"_streak2plus")]] <- test
  }
  result("T1-08",246,nrow(d),cells)
}
