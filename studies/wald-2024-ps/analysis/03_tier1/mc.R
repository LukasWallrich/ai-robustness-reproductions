# For defined parameters lavaan uses cov of products, but centres normal
# intervals using the product of the column means of free parameters.
with_mc <- function(fit) {
  e <- effects(fit)
  b <- lavaan::lavInspect(fit,"boot")
  names <- c("indirect1","indirect2","diff")
  est <- vapply(e$norm[names],"[[",numeric(1),"estimate")
  endpoints <- function(i) {
    s <- b[i,c("a1","b1","a2","b2"),drop=FALSE]
    s <- s[complete.cases(s),,drop=FALSE]
    product <- function(v) {
      x <- v[,1]*v[,2]; y <- v[,3]*v[,4]
      cbind(x,y,y-x)
    }
    z <- product(s)
    mid <- 2*est-as.numeric(product(t(colMeans(s))))
    half <- qnorm(.975)*apply(z,2,sd)
    rbind(mid-half,mid+half,apply(z,2,function(v) boot:::norm.inter(v,c(.025,.975))[,2]))
  }
  all <- endpoints(seq_len(nrow(b)))
  blocks <- rep(1:20,each=nrow(b)/20)
  jk <- sapply(1:20,function(k) c(endpoints(which(blocks!=k))))
  mc <- matrix(sqrt(19/20*rowSums((jk-rowMeans(jk))^2)),4)
  for(j in seq_along(names)) for(type in c("norm","perc")) {
    rows <- if(type=="norm") 1:2 else 3:4
    stopifnot(max(abs(all[rows,j]-e[[type]][[names[j]]]$ci))<1e-10)
    e[[type]][[names[j]]]$mcse <- mc[rows,j]
  }
  e
}
