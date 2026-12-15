difference_formula <- function(alphas) {
  composite <- function(m,r) {
    s <- cov(m)
    (sum(diag(s)*r)+2*s[1,2])/sum(s)
  }
  rx <- composite(processed[,1:2],alphas[1:2])
  ry <- composite(processed[,3:4],alphas[3:4])
  u <- rowMeans(processed[,1:2])
  v <- rowMeans(processed[,3:4])
  list(alc=rx,nonalc=ry,covariance=cov(u,v),correlation=cor(u,v),
       ab=(var(u)*rx+var(v)*ry-2*cov(u,v))/var(v-u))
}
odd_even <- function(t) {
  m <- lapply(0:1,function(parity)
    collapse(trial_matrix(t[t$trial%%2==parity,],mean)))
  h <- lapply(1:4,function(j)lapply(m,function(v)matrix(v[,j],ncol=1)))
  as.list(halves(h,seq_along(ids),1)[1,])
}
centred <- function(b,ci) list(estimate=unname(b)-.70,ci=ci-.70,ci_level=95,
                                coefficient=unname(b),coefficient_ci=ci)
reliability_check <- function() {
  keys <- c(paste0("rt_",conditions),"ab_index")
  if(!z$gate$pass) return(failed(keys,"Trial linkage or decoding failed.",id=z$gid,decode=z$gate,
    printed_formula=difference_formula(c(.79,.97,.82,.97))))
  if(z$gate$min_correct<2) return(failed(keys,"Insufficient correct trials to split.",decode=z$gate))
  items <- item_matrices(z$t,ids)
  quality <- lapply(items,function(m) {
    s <- cov(m,use="pairwise.complete.obs")
    list(min_pair=min(crossprod(!is.na(m))),min_variance=min(diag(s)),total_variance=sum(s))
  })
  if(!all(vapply(quality,function(q)q$min_pair>=30 && q$min_variance>0 && q$total_variance>0,TRUE)))
    return(failed(keys,"Item coverage or variance gate failed.",items=quality))
  alphas <- vapply(items,alpha_raw,0)
  cross <- vapply(items,function(m) {
    invisible(capture.output(f <- psych::alpha(m,check.keys=FALSE,use="pairwise",delete=FALSE)))
    f$total$raw_alpha
  },0)
  stopifnot(max(abs(alphas-cross))<1e-10)
  jack <- lapply(items,function(m) {
    values <- vapply(seq_along(ids),function(i)alpha_raw(m[-i,]),0)
    list(se=(length(ids)-1)*sd(values)/sqrt(length(ids)),range=range(values))
  })
  history <- list()
  for(B in c(5000L,20000L)) {
    bank <- split_bank(z$t,ids,B)
    samples <- halves(bank,seq_along(ids),seq_len(B))
    batches <- apply(samples,2,function(y)apply(matrix(y,nrow=100),2,med))
    mcse <- apply(batches,2,sd)/sqrt(nrow(batches))
    history[[length(history)+1]] <- list(splits=B,batches=nrow(batches),mcse=as.list(mcse))
    if(all(mcse[keys]<=.005)) break
  }
  boot <- bootstrap(bank,items,B,2000,200)
  rates <- list(splits=as.list(colMeans(is.finite(samples))),
                bootstrap=as.list(colMeans(is.finite(boot))))
  estimates <- apply(samples,2,med)
  stats <- setNames(lapply(colnames(samples),function(k) {
    sb <- samples[,k]
    r <- med(sb/(2-sb))
    limits <- tanh(atanh(r)+qnorm(c(.025,.975))/sqrt(length(ids)-3))
    list(coefficient=estimates[[k]],bootstrap_ci=pct(boot[,k]),split_range=pct(sb),
         median_r=r,fisher_r_ci=limits,fisher_corrected_ci=2*limits/(1+limits))
  }),colnames(samples))
  weakest <- names(which.min(alphas))
  anchors <- c(conditions,weakest)
  cells <- setNames(lapply(seq_along(keys),function(j) {
    k <- keys[j]
    h <- anchors[j]
    if(min(rates$splits[[k]],rates$bootstrap[[k]],rates$bootstrap[[h]])<.99 ||
       !is.finite(mcse[k]) || mcse[k]>.005)
      return(unavailable("Finite coefficient or Monte Carlo precision gate failed."))
    cell(centred(alphas[h],pct(boot[,h])),centred(estimates[k],pct(boot[,k])))
  }),keys)
  list(seed=20261215,bootstrap_seed=20261216,splits=B,resamples=nrow(boot),inner=200,
    centre=.70,margin=.09,cells=cells,diagnostics=list(id=z$gid,decode=z$gate,items=quality,
      alpha=as.list(alphas),psych_alpha=as.list(cross),weakest=weakest,jackknife=jack,
      precision=history,finite_fractions=rates,split_half=stats,odd_even=odd_even(z$t),
      difference_formula=difference_formula(alphas)))
}
