# Independent headline draws within each veracity stratum. Columns are repeats.
headline_draws <- function(B, true_first=FALSE) {
  replicate(B,{
    if (true_first) yes <- tabulate(sample.int(15,15,TRUE),15)
    no <- tabulate(sample.int(30,30,TRUE),30)
    if (!true_first) yes <- tabulate(sample.int(15,15,TRUE),15)
    c(no,yes)
  })
}
weighted_refits <- function(x,draws,terms) {
  p <- ncol(x$X)
  # Multiplicities are constant within headline, including zero weights.
  sufficient <- vapply(1:45,function(h) {
    take <- x$h==h
    Xh <- x$X[take,,drop=FALSE]
    c(crossprod(Xh),crossprod(Xh,x$y[take]))
  },numeric(p*p+p))
  totals <- sufficient %*% draws
  idx <- match(terms,colnames(x$X))
  out <- vapply(seq_len(ncol(draws)),function(i) {
    solve(matrix(totals[seq_len(p*p),i],p,p),totals[p*p+seq_len(p),i])[idx]
  },numeric(length(idx)))
  matrix(out,nrow=length(idx),dimnames=list(terms,NULL))
}
participant_sums <- function(d) {
  sharing <- d[d$condition==1,]
  with(sharing,rowsum(cbind(rating*real,real,rating*(1-real),1-real),id))
}
half_gaps <- function(s) {
  a <- sample.int(nrow(s),nrow(s)%/%2)
  gap <- function(m) {
    z <- colSums(m)
    if (min(z[c(2,4)])<=0) return(NA_real_)
    z[1]/z[2]-z[3]/z[4]
  }
  unname(c(gap(s[a,,drop=FALSE]),gap(s[-a,,drop=FALSE])))
}
crowd_draws <- function(d,k,B) {
  vapply(d$D,function(h) calc_avg(h$avg_mt,k,B),numeric(B))
}
package_auc <- function(m,y) apply(m,1,function(s) AUC::auc(AUC::roc(s,y)))
pair_scores <- function(m,y) {
  t <- m[,y=="1",drop=FALSE]
  f <- m[,y=="0",drop=FALSE]
  wins <- ties <- numeric(nrow(m))
  for (j in seq_len(ncol(t))) {
    wins <- wins+rowSums(f<t[,j])
    ties <- ties+rowSums(f==t[,j])
  }
  list(wins=wins/450,ties=ties/450)
}
bootstrap_pairs <- function(P,draws) {
  colSums((P %*% draws[1:30,]) * draws[31:45,])/450
}
exact_pairs <- function(d,k,credit) {
  probs <- vapply(d$D,function(h) tabulate(h$avg_mt,6)/length(h$avg_mt),numeric(6))
  # Offset every sum by k. Repeated polynomial multiplication on integer support.
  a <- probs
  for (step in 2:k) {
    b <- matrix(0,nrow(a)+5,45)
    for (j in 0:5) {
      ix <- seq_len(nrow(a))+j
      b[ix,] <- b[ix,]+sweep(a,2,probs[j+1,],"*")
    }
    a <- b
  }
  err <- max(abs(colSums(a)-1),abs(colSums(probs)-1))
  yes <- a[,d$Y=="1"]
  no <- a[,d$Y=="0"]
  wins <- crossprod(yes,apply(no,2,cumsum)-no)
  ties <- crossprod(yes,no)
  P <- wins+credit*ties
  v10 <- rowMeans(P)
  v01 <- colMeans(P)
  se <- sqrt(var(v10)/15+var(v01)/30)
  list(P=P,estimate=mean(P),se=se,ci=pmin(1,mean(P)+c(-1,1)*critical*se),
       strict=mean(wins),ties=mean(ties),credit=credit,probability_error=err,
       components=data.frame(headline=d$headline,veracity=as.integer(as.character(d$Y)),
         component=c(v10,v01)[order(c(which(d$Y=="1"),which(d$Y=="0")))]))
}
# Workers only receive already generated draws. No worker touches a random stream.
post_map <- function(x,f) {
  ans <- parallel::mclapply(x,f,mc.cores=4L,mc.set.seed=FALSE)
  stopifnot(!any(vapply(ans,inherits,logical(1),"try-error")))
  ans
}
