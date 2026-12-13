# Only the bootstrap needs many repetitions of the default method. Its four
# table() calls count average ranks, which are positive multiples of 1/2.
# Indexing by twice the rank gives the same ordered nonzero tie counts.
# Use a private function environment, leaving stats and its code intact.
bootstrap_wilcox <- local({
  method <- getS3method("wilcox.test","default")
  rank_counts <- function(x) {
    counts <- tabulate(2*x)
    counts[counts>0L]
  }
  environment(method) <- list2env(list(table=rank_counts),parent=environment(method))
  method
})

# Generate all bootstrap indices in the parent in the same order as serial R.
shift_inputs <- function(x,y) {
  short <- subset(x,streak<=7)
  counts <- table(short$subject, factor(short$streak,levels=1:7))
  by_streak <- with(y,tapply(repetition,list(subject,streak),mean))
  stopifnot(all(counts |> rowSums() > 0), ncol(by_streak)==7,
            all(table(y$subject,y$streak)==rep(c(12,rep(1,6)),each=nrow(by_streak))))
  list(u=means(x), v=means(y), common=means(short), counts=counts, strata=by_streak)
}
shift_boot <- function(a, B, wilcox.test=bootstrap_wilcox) {
  set.seed(505)
  ids <- lapply(seq_len(B), function(i)
    list(sample.int(length(a$u),replace=TRUE), sample.int(length(a$v),replace=TRUE)))
  unlist(parallel_map(ids,function(pair) {
    i <- pair[[1]]
    j <- pair[[2]]
    weights <- prop.table(colSums(a$counts[i,,drop=FALSE]))
    y <- drop(a$strata[j,,drop=FALSE] %*% weights)
    wilcox.test(a$common[i],y,conf.int=TRUE)$estimate -
      .5*wilcox.test(a$u[i],a$v[j],conf.int=TRUE)$estimate
  }),use.names=FALSE)
}
median_boot <- function(x,g,B, wilcox.test=bootstrap_wilcox) {
  set.seed(606)
  ids <- lapply(seq_len(B),function(i) sample.int(length(x),replace=TRUE))
  unlist(parallel_map(ids,function(i) {
    v <- x[i]
    (g-median(v))-.5*(g-wilcox.test(v,mu=g,conf.int=TRUE)$estimate)
  }), use.names=FALSE)
}
shift_check <- function(d) {
  x <- subset(d,experiment=="Exp1a")
  y <- subset(d,experiment=="Exp3")
  a <- shift_inputs(x,y)
  stopifnot(length(unique(c(as.character(x$cluster),as.character(y$cluster))))==300)
  w <- prop.table(colSums(a$counts))
  anchor <- rank_test(a$u,a$v)
  stopifnot(isTRUE(all.equal(anchor$p,wilcox.test(a$v,a$u)$p.value,tolerance=1e-14)))
  bridge <- rank_test(a$common,a$v)
  alt <- rank_test(a$common,drop(a$strata %*% w))
  z <- subset(rbind(x,y),streak<=7)
  z$exp3 <- as.integer(z$experiment=="Exp3")
  z$trial_c <- z$trial-9.5
  adjust <- repetition ~ exp3+factor(streak)+I(M-4)
  trial <- cr2(z,adjust,"exp3")
  order <- cr2(z,update(adjust, . ~ . + trial_c+exp3:trial_c),c("exp3","trial_c","exp3:trial_c"))
  shared <- intersect(unique(x$sequence),unique(y$sequence))
  n <- length(unique(x$subject[x$sequence %in% shared]))
  # All designed strings enter. Strings without IID rows contribute no
  # within-string contrast to the coefficient of experiment.
  exact <- list(participants=n, strings=length(shared), designed=length(unique(y$sequence)))
  if(n>=80 && length(shared)>=35) {
    exact$model <- cr2(subset(z,sequence %in% y$sequence),
                       repetition~exp3+factor(sequence),"exp3")
  } else exact$status <- "insufficient_overlap"
  boot <- shift_boot(a,10000)
  stopifnot(length(boot)==10000,all(is.finite(boot)))
  alt$benchmark_difference_ci <- ci95(boot)
  test <- cell(anchor,alt,bridge=bridge,weights=as.numeric(w),trial=trial,
               trial_order=order,exact_sequences=exact,excluded_trials=nrow(x)-sum(a$counts))
  result("T1-05",505,nrow(z),list(reweighted=test),resamples=length(boot))
}
median_cell <- function(x,g) {
  n <- length(x)
  anchor <- rank_test(x,mu=g)
  anchor$estimate <- g-anchor$estimate
  anchor$ci <- g-rev(anchor$ci)
  k <- max(which(pbinom(seq_len(n)-1,n,.5)<=.025))
  coverage <- 1-2*pbinom(k-1,n,.5)
  stopifnot(is.finite(k), k>=1, coverage>=.95)
  boot <- median_boot(x,g,10000)
  stopifnot(length(boot)==10000,all(is.finite(boot)))
  alt <- list(estimate=g-median(x),ci=g-sort(x)[c(n+1-k,k)],n=n,k=k,
              coverage=coverage,benchmark_difference_ci=ci95(boot))
  cell(anchor,alt,benchmark=g)
}
median_check <- function(d) {
  cases <- list(exp1b_median=c("Exp1b",50),exp2b40_median=c("Exp2b",40),
                exp3_median=c("Exp3",50),exp2b60_median=c("Exp2b",60))
  tests <- lapply(cases,function(pair) {
    message("Median bootstrap ",pair[1]," ",pair[2])
    g <- as.numeric(pair[2])
    median_cell(means(subset(d,experiment==pair[1] & ground_truth==g)),g)
  })
  result("T1-06",606,sum(vapply(tests,function(z) z$alternative$n,integer(1))),
         tests[1:3],exp2b60=tests[[4]],resamples=10000)
}
