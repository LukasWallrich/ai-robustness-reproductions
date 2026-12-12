# Joint draws. A single set of row indices indexes every equation in a draw.
designs <- list("T1-02"=c(seed=20261212,B=5000),
                "T1-04"=c(seed=20261213,B=20000),
                "T1-06"=c(seed=20261214,B=5000))
draws <- function(d,id,B=designs[[id]][["B"]],reference=FALSE) {
  set.seed(designs[[id]][["seed"]],kind="Mersenne-Twister",normal.kind="Inversion",
           sample.kind="Rejection")
  strata <- split(seq_len(nrow(d)),10*d$study+d$cond)
  X <- model.matrix(~factor(cond),d)
  one <- function(i) {
    m <- d$M[i]
    y <- d$Y[i]
    x <- X[i,,drop=FALSE]
    if (reference) {
      arm <- factor(d$cond[i])
      first <- lm(m~arm)
      a <- coef(first)[2:3]
      if (id=="T1-02") {
        p <- coef(lm(y~arm*m))
        return(unname(a*(p[4]+p[5:6])))
      }
      if (id=="T1-06") {
        l <- d$L[i]
        p <- coef(lm(y~arm+m+l))
        return(unname(c(a*p[4],coef(lm(l~arm))[2:3]*p[5])))
      }
      reduced <- lm(y~arm+resid(first))
      full <- lm(y~arm+m)
    } else {
      first <- lm.fit(x,m)
      a <- coef(first)[2:3]
      if (id=="T1-02") {
        p <- coef(lm.fit(cbind(x,x*m),y))
        return(unname(a*(p[4]+p[5:6])))
      }
      if (id=="T1-06") {
        l <- d$L[i]
        p <- coef(lm.fit(cbind(x,m,l),y))
        return(unname(c(a*p[4],coef(lm.fit(x,l))[2:3]*p[5])))
      }
      reduced <- lm.fit(cbind(x,resid(first)),y)
      full <- lm.fit(cbind(x,m),y)
    }
    T <- coef(reduced)[2:3]
    F <- coef(full)[2:3]
    unname(c(T-F,T,F,a,coef(full)[4]))
  }
  keys <- switch(id,"T1-02"=paste0("tnie_",arms),
    "T1-06"=c(paste0("slope_",arms),paste0("level_",arms)),
    c("I_adv","I_dis","T_adv","T_dis","F_adv","F_dis","a_adv","a_dis","b"))
  out <- matrix(NA_real_,B,length(keys),dimnames=list(NULL,keys))
  for (b in seq_len(B)) {
    i <- unlist(lapply(strata,function(s) s[sample.int(length(s),length(s),replace=TRUE)]),
                use.names=FALSE)
    out[b,] <- one(i)
  }
  out
}
percentile <- function(x) quantile(x,c(.025,.975),type=7,names=FALSE)
fieller <- function(I,T,V) {
  z2 <- 1.959964^2
  A <- T*T-z2*V[2,2]
  B <- -2*(I*T-z2*V[1,2])
  C <- I*I-z2*V[1,1]
  D <- B*B-4*A*C
  if (A==0 && B!=0) return(list(type=if (B>0) "upper_bounded" else "lower_bounded",
                                  boundary_pct=-100*C/B))
  if (A==0 || D<0 || (A<0 && D==0))
    return(list(type=if (A<0 || (A==0 && C<=0)) "all_real" else "empty"))
  roots <- sort(100*(-B+c(-1,1)*sqrt(D))/(2*A))
  list(type=if (A>0) "bounded" else "disconnected", boundaries_pct=roots)
}
summarise_draws <- function(x,id,point=NULL) {
  ok <- rowSums(!is.finite(x))==0
  out <- list(requested=nrow(x),failed=sum(!ok),successful=sum(ok))
  if ((id=="T1-02" && mean(!ok)>.01) || (id=="T1-04" && sum(ok)<19800) || !any(ok))
    return(c(out,list(status="failed")))
  x <- x[ok,,drop=FALSE]
  out$status <- "complete"
  out$statistics <- by_name(colnames(x),function(k)
    list(sd=sd(x[,k]),ci=percentile(x[,k]),ci_level=95))
  if (id=="T1-04") {
    out$shares <- by_name(arms,function(arm) {
      cols <- paste0(c("I_","T_"),arm)
      V <- cov(x[,cols])
      p <- point[[arm]]
      set <- fieller(p$I$estimate,p$T$estimate,V)
      limits <- out$statistics[[cols[2]]]$ci
      reading <- if (set$type!="bounded" || limits[2]>=0 || p$T$estimate>=0 ||
                     p$I$estimate>=0) "not_estimable" else if (min(set$boundaries_pct)>50)
        "above_half" else if (max(set$boundaries_pct)<50) "below_half" else "overlaps_half"
      list(fieller=set,covariance_IT=unname(V),position=reading)
    })
    out$nonnegative_T_adv <- mean(x[,"T_adv"]>=0)
    out$dis_minus_adv_percentage_points <- if (out$nonnegative_T_adv>.025)
      list(status="unbounded") else list(status="bounded",ci=percentile(
        100*(x[,"I_dis"]/x[,"T_dis"]-x[,"I_adv"]/x[,"T_adv"])),ci_level=95)
    out$dis_minus_adv_percentage_points$estimate <- point$dis$percent-point$adv$percent
  }
  out
}
bootstrap <- function(d,id,point=NULL) {
  list(seed=designs[[id]][["seed"]],bootstrap=summarise_draws(draws(d,id),id,point))
}
