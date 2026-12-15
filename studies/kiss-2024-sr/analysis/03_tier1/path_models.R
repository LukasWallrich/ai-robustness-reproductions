endpoints <- c("mwtf","mwed","rt")
ratings <- c("mood","arousal")
products <- c(ratings,"ser_ma","ser_am")
draws <- function(n,B,seed) {
  set.seed(seed,"Mersenne-Twister","Inversion","Rejection")
  matrix(sample.int(n,n*B,replace=TRUE),nrow=B)
}
# Keep empty factor levels in every index map. Resampling an ID repeats its
# entire block, including the same person-specific means for each copy.
index_map <- function(d) split(seq_len(nrow(d)),d$ID)
indices <- function(map,j) unlist(map[j],use.names=FALSE)
subset_y <- function(p,y) {
  d <- switch(y,mwtf=p[p$state %in% 1:2,], mwed=p[p$state %in% c(1,3),], rt=p[p$valid,])
  d$Y <- switch(y,mwtf=d$tf,mwed=d$ed,rt=d$rt)
  d
}
# glm.fit is the fitting engine of stats::glm. All matrices include an intercept
# and the treatment, so the rank check also tests that both treatments occur.
logistic <- binomial()
fit_path <- function(x,y,bin=FALSE) {
  bad <- rep(NA_real_,ncol(x))
  if(bin) {
    if(!any(y==1) || !any(y==0)) return(bad)
    run <- function(iter) suppressWarnings(stats::glm.fit(x,y,family=logistic,
      control=glm.control(epsilon=1e-8,maxit=iter)))
    fit <- run(25)
    if(!fit$converged && fit$iter>=25) fit <- run(100)
    eps <- 10*.Machine$double.eps
    if(!fit$converged || any(fit$fitted.values<eps | fit$fitted.values>1-eps)) return(bad)
  } else fit <- lm.fit(x,y)
  if(fit$rank<ncol(x) || any(!is.finite(fit$coefficients))) return(bad)
  unname(fit$coefficients)
}
category <- function(m,d,bin) {
  level <- 1:5
  merges <- list()
  repeat {
    k <- sort(unique(level))
    ct <- table(factor(level[m],levels=k),if(bin) d$Y else rep(1,nrow(d)))
    sparse <- which(rowSums(ct)<50 | (bin & apply(ct,1,min)<10))
    if(!length(sparse)) break
    old <- k[sparse[which.max(abs(k[sparse]-3))]]
    stopifnot(old!=3)
    into <- old+sign(3-old)
    merges[[length(merges)+1]] <- list(from=old,to=into)
    level[level==old] <- into
  }
  list(z=outer(level[m],k,"==")*1,info=list(levels=I(k),merges=merges,
       frequency=unclass(table(condition=factor(d$X,labels=c("absent","music")),rating=m))))
}
prepare_y <- function(p,y) {
  d <- subset_y(p,y)
  z <- as.matrix(d[c("X","mood","arousal")])
  means <- apply(z,2,function(v) ave(v,d$id))
  w <- z-means
  list(d=d,map=index_map(d),y=y,bin=y!="rt",pooled=cbind(1,z),
       within=cbind(1,w[,1],means[,1],w[,2],means[,2],w[,3],means[,3]),
       categories=by_name(ratings,function(m) category(d[[m]],d,y!="rt")))
}
# The two serial orders share the fitted outcome equation.
linear_products <- function(ob,i,split=FALSE) {
  design <- if(split) ob$within[i,,drop=FALSE] else ob$pooled[i,,drop=FALSE]
  y <- ob$d$Y[i]
  m <- ob$d$mood[i]; a <- ob$d$arousal[i]
  # Drop only intercept aliases. Other rank failures invalidate the equation.
  omit <- if(split) c(3,5,7)[vapply(c(3,5,7),function(j) all(design[,j]==design[1,j]),logical(1))]
  xcols <- if(split) 1:3 else 1:2
  mcols <- if(split) 4:5 else 3
  acols <- if(split) 6:7 else 4
  fit <- function(response, extra=NULL, bin=FALSE) {
    cols <- setdiff(c(xcols,extra),omit)
    b <- rep(NA_real_,ncol(design))
    b[cols] <- fit_path(design[,cols,drop=FALSE],response,bin)
    b
  }
  am <- fit(m)[2]; aa <- fit(a)[2]
  dma <- fit(a,mcols); dam <- fit(m,acols)
  bm <- fit(y,mcols,ob$bin); ba <- fit(y,acols,ob$bin)
  both <- fit(y,c(mcols,acols),ob$bin)
  j <- mcols[1]; k <- acols[1]
  out <- c(mood=am*bm[j],arousal=aa*ba[k],ser_ma=am*dma[j]*both[k],ser_am=aa*dam[k]*both[j])
  if(split) out <- c(out,between_mood=am*bm[5],between_arousal=aa*ba[7],
    between_ser_ma=am*dma[5]*both[7],mixed_ser_ma=am*dma[4]*both[7],
    drop_X=as.integer(3 %in% omit),drop_mood=as.integer(5 %in% omit),drop_arousal=as.integer(7 %in% omit))
  out
}
categorical_products <- function(ob,i,details=FALSE) {
  x <- ob$pooled[i,1:2,drop=FALSE]
  out <- by_name(ratings,function(m) {
    z <- ob$categories[[m]]$z[i,,drop=FALSE]
    a <- fit_path(x,z)[2,]
    b <- c(0,fit_path(cbind(x,z[,-1,drop=FALSE]),ob$d$Y[i],ob$bin)[-(1:2)])
    if(details) return(c(ob$categories[[m]]$info,list(a=a,b=b)))
    sum(a*b)
  })
  if(details) out else unlist(out)
}
lag_data <- function(p) {
  p <- p[order(p$id,p$period,p$block,p$trial),]
  p$m <- p$mood-ave(p$mood,p$id)
  p$a <- p$arousal-ave(p$arousal,p$id)
  p$rt[!p$valid] <- NA_real_
  k <- which(rep(1:6,nrow(p)/6)>1)
  stopifnot(all(p$id[k]==p$id[k-1] & p$period[k]==p$period[k-1] & p$block[k]==p$block[k-1]))
  list(map=index_map(p[k,]),all_map=index_map(p),m=p$m,a=p$a,
    pairs=cbind(1,X=p$X[k],period=p$period[k],m=p$m[k-1],a=p$a[k-1],
      mood=p$m[k],arousal=p$a[k],prev=p$state[k-1],current=p$state[k],
      last_rt=p$rt[k-1],rt=p$rt[k],outer(p$state[k-1],2:4,"==")))
}
lag_fit <- function(ob,j) {
  z <- ob$pairs[indices(ob$map,j),,drop=FALSE]
  # Pooled within-person SD over all probes. Both ratings have the same df.
  h <- indices(ob$all_map,j)
  ratio <- sqrt(sum(ob$m[h]^2)/sum(ob$a[h]^2))
  ma <- fit_path(z[,1:5],z[,"arousal"])[4]
  am <- fit_path(z[,1:5],z[,"mood"])[5]
  out <- c(ma=ma*ratio,am=am/ratio,delta=ma*ratio-am/ratio,raw_ma=ma,raw_am=am)
  for(y in endpoints) {
    bin <- y!="rt"
    target <- if(y=="mwtf") 2 else 3
    f <- if(bin) z[,"current"] %in% c(1,target) else complete.cases(z[,10:11])
    r <- if(bin) z[,"prev"] %in% c(1,target) else !is.na(z[,"last_rt"])
    fy <- if(bin) as.numeric(z[f,"current"]==target) else z[f,"rt"]
    ry <- if(bin) as.numeric(z[r,"prev"]==target) else z[r,"last_rt"]
    for(m in ratings) {
      jj <- if(m=="mood") 4 else 5
      fx <- z[f,c(1:3,jj,if(bin) 12:14 else 10),drop=FALSE]
      rx <- cbind(z[r,c(1:3,jj),drop=FALSE],ry)
      fw <- fit_path(fx,fy,bin)[4]
      rev <- fit_path(rx,z[r,m])[5]
      out <- c(out,setNames(c(fw,rev),paste(c("forward","reverse"),m,y,sep="_")))
    }
  }
  out
}
