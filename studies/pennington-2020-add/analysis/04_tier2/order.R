# Paired diagnostic. The two scores share half assignments, replacements and draws.
order_reliability <- function(bank,o,i,j,reference=FALSE) {
  side <- function(h) {
    w <- lapply(bank,function(x) {
      m <- x[[h]][i,j,drop=FALSE]
      if(reference) apply(m,2,winsor) else clip_columns(m)
    })
    ((w[[3]]+w[[4]])-(w[[1]]+w[[2]]))/2
  }
  a <- side(1)
  b <- side(2)
  group <- o[i]
  stopifnot(length(unique(group))==2)
  residual <- function(m) {
    if(reference) return(apply(m,2,function(y)residuals(lm(y~factor(group)))))
    for(k in unique(group)) {
      at <- group==k
      m[at,] <- sweep(m[at,,drop=FALSE],2,colMeans(m[at,,drop=FALSE]))
    }
    m
  }
  sb <- function(a,b) {
    if(reference) {
      r <- vapply(seq_along(j),function(u)cor(a[,u],b[,u]),0)
    } else {
      a <- sweep(a,2,colMeans(a))
      b <- sweep(b,2,colMeans(b))
      r <- colSums(a*b)/sqrt(colSums(a*a)*colSums(b*b))
    }
    med(2*r/(1+r))
  }
  base <- sb(a,b)
  centred <- sb(residual(a),residual(b))
  c(original=base,centred=centred,difference=centred-base)
}
paired_draws <- function(bank,o,B,reps,inner,reference=FALSE) {
  n <- length(o)
  set.seed(20261216)
  draws <- replicate(reps,list(i=sample.int(n,n,TRUE),j=sample.int(B,inner)),simplify=FALSE)
  results <- parallel::mclapply(draws,function(d)
    order_reliability(bank,o,d$i,d$j,reference),mc.cores=if(reference)1 else 3,mc.set.seed=FALSE)
  stopifnot(all(vapply(results,is.numeric,TRUE)))
  do.call(rbind,results)
}
