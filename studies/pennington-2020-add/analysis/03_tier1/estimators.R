RNGkind("Mersenne-Twister", "Inversion", "Rejection")
conditions <- c("alc_present","alc_absent","nonalc_present","nonalc_absent")
beverages <- c("beer","wine","cola","lemonade")
bias <- function(m) ((m[,3]+m[,4]) - (m[,1]+m[,2]))/2
winsor <- function(x) {
  keep <- abs(x - mean(x)) <= 3*sd(x)
  pmax(min(x[keep]), pmin(x, max(x[keep])))
}
mm <- function(d, route) {
  warnings <- 0L
  set.seed(20200131)
  withCallingHandlers({
    fit <- switch(route,
      primary = robustbase::lmrob(AB ~ AUDIT_TOTAL, d, setting="KS2014"),
      F1 = robustbase::lmrob(AB ~ AUDIT_TOTAL, d, control=robustbase::lmrob.control(
        "KS2014", max.it=5000, k.max=20000, maxit.scale=2000, nResample=5000)),
      F2 = robustbase::lmrob(AB ~ AUDIT_TOTAL, d))
    b <- coef(fit)[2]
    se <- summary(fit)$coefficients[2,2]
  }, warning=function(w) {
    warnings <<- warnings + 1L
    invokeRestart("muffleWarning")
  })
  list(b=b, se=se, weights=fit$rweights, gate=list(fit_completed=TRUE,
    converged=isTRUE(fit$converged), warnings=warnings, nResample=fit$control$nResample,
    pass=isTRUE(fit$converged) && !warnings && all(is.finite(c(b,se)))))
}
alpha_raw <- function(m) {
  s <- cov(m, use="pairwise.complete.obs")
  ncol(m)/(ncol(m)-1) * (1-sum(diag(s))/sum(s))
}
item_matrices <- function(t, ids) {
  setNames(lapply(conditions, function(k) {
    a <- t[t$cell==k,]
    m <- with(a,tapply(ifelse(correct,rt,NA_real_),list(id,display),identity))
    m[ids,,drop=FALSE]
  }),conditions)
}
# Draw a uniform permutation by independent random keys in each column.
# An independent fair coin allocates each odd surplus. Cache the half means only.
split_bank <- function(t, ids, B, reference=FALSE) {
  set.seed(20261215)
  groups <- with(t[t$correct,], split(rt, paste(id,beverage,presence)))
  lapply(conditions, function(k) {
    pair <- if (startsWith(k,"alc")) beverages[1:2] else beverages[3:4]
    h <- lapply(pair, function(bev) {
      rows <- lapply(ids,function(id) {
        rt <- groups[[paste(id,bev,sub(".*_","",k))]]
        n <- length(rt)
        key <- matrix(runif(n*B),n)
        a <- n%/%2 + (n%%2)*rbinom(B,1,.5)
        if (reference) return(vapply(seq_len(B),function(j) {
          v <- rt[order(key[,j])]
          c(mean(v[seq_len(a[j])]),mean(v[-seq_len(a[j])]))
        },numeric(2)))
        idx <- order(rep(seq_len(B),each=n),as.vector(key),method="radix")
        v <- matrix(rt[1+(idx-1)%%n],n)
        first <- row(v) <= rep(a,each=n)
        rbind(colSums(v*first)/a,colSums(v*!first)/(n-a))
      })
      list(do.call(rbind,lapply(rows,function(m)m[1,])),
           do.call(rbind,lapply(rows,function(m)m[2,])))
    })
    Map(function(a,b)(a+b)/2,h[[1]],h[[2]])
  })
}
# Rows are sampled participants, columns independent splits.
clip_columns <- function(m) {
  dev <- m - rep(colMeans(m),each=nrow(m))
  out <- abs(dev) > rep(3*sqrt(colSums(dev^2)/(nrow(m)-1)),each=nrow(m))
  if(any(out)) {
    hi <- out & dev>0
    lo <- out & dev<0
    valid <- m
    valid[out] <- NA_real_
    for (j in which(colSums(hi)>0)) m[hi[,j],j] <- max(valid[,j],na.rm=TRUE)
    for (j in which(colSums(lo)>0)) m[lo[,j],j] <- min(valid[,j],na.rm=TRUE)
  }
  m
}
halves <- function(bank, i, j, reference=FALSE) {
  one <- function(side) {
    m <- lapply(bank,function(x)x[[side]][i,j,drop=FALSE])
    w <- if(reference) lapply(m,function(x)apply(x,2,winsor)) else lapply(m,clip_columns)
    d <- function(x) ((x[[3]]+x[[4]])-(x[[1]]+x[[2]]))/2
    c(m,list(d(w),d(m),w[[3]]-w[[1]],w[[4]]-w[[2]]))
  }
  correlate <- function(a,b) {
    if(reference) return(vapply(seq_len(ncol(a)),function(j) cor(a[,j],b[,j]),0))
    a <- a-rep(colMeans(a),each=nrow(a))
    b <- b-rep(colMeans(b),each=nrow(b))
    colSums(a*b)/sqrt(colSums(a*a)*colSums(b*b))
  }
  r <- do.call(cbind,Map(correlate,one(1),one(2)))
  colnames(r) <- c(paste0("rt_",conditions),"ab_index","ab_unreplaced","ab_present","ab_absent")
  2*r/(1+r)
}
med <- function(x) median(x[is.finite(x)])
pct <- function(x) unname(quantile(x[is.finite(x)], c(.025,.975),type=7))
bootstrap <- function(bank, items, B, reps, inner, cores=3, reference=FALSE) {
  set.seed(20261216)
  n <- nrow(items[[1]])
  # Draw all indices on the parent stream, so scheduling cannot alter draws.
  draws <- replicate(reps,list(i=sample.int(n,n,TRUE),j=sample.int(B,inner)),simplify=FALSE)
  rows <- parallel::mclapply(draws,function(d) {
    co <- halves(bank,d$i,d$j,reference)
    c(vapply(items,function(m)alpha_raw(m[d$i,]),0),apply(co,2,med))
  },mc.cores=cores,mc.set.seed=FALSE)
  stopifnot(all(vapply(rows,is.numeric,TRUE)))
  do.call(rbind,rows)
}
