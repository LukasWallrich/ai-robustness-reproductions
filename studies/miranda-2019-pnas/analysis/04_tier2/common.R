source("analysis/03_tier1/common.R")
ticket <- function(id,status,trigger,question,finding,...){
    write_result(list(id=id,status=status,trigger=trigger,question=question,finding=finding,...),
                 file.path("results/tier2",paste0(id,".json")))
}
interval <- function(b,se) list(estimate=unname(b),se=unname(se),ci=as.numeric(b+c(-1,1)*qnorm(.975)*se),ci_level=95)
# Delete one independent observation from both estimates, including from the
# larger set alone where the observation is absent from the smaller set.
rank_pair <- function(x,y,x2,y2,first=seq_along(x),second=seq_along(x2)){
    ids <- union(first,second)
    a <- rho(x,y)
    b <- rho(x2,y2)
    stopifnot(is.finite(a$estimate),is.finite(b$estimate))
    leave <- vapply(ids,function(i) c(cor(x[first!=i],y[first!=i],method="spearman"),
        cor(x2[second!=i],y2[second!=i],method="spearman")),numeric(2))
    jack <- function(v) sd(v)*(length(v)-1)/sqrt(length(v))
    describe <- function(r,v) c(interval(r$estimate,jack(v)),list(n=r$n,p=r$p))
    list(first=describe(a,leave[1,]),second=describe(b,leave[2,]),
         delta=interval(b$estimate-a$estimate,jack(leave[2,]-leave[1,])),
         method="Paired delete-one jackknife normal intervals conditional on fixed scores")
}
# Sandwich covariance for differences, aligning row contributions on their
# union so shared observations contribute to both sides of the contrast.
influence <- function(f,ids){
    if(inherits(f,"coxph")){
        u <- residuals(f,type="dfbeta")
        u <- if(is.matrix(u)) u[,match("S",names(coef(f)))] else u
    } else {
        X <- model.matrix(f)
        u <- as.numeric(X %*% solve(crossprod(X))[, "S"])*residuals(f)
    }
    stopifnot(length(u)==length(ids),!anyDuplicated(ids))
    setNames(u,ids)
}
change <- function(f,g,ids,other=ids){
    x <- influence(f,ids)
    y <- influence(g,other)
    u <- setNames(numeric(length(union(ids,other))),union(ids,other))
    u[ids] <- -x
    u[other] <- u[other]+y
    c(interval(coef(g)[["S"]]-coef(f)[["S"]],sqrt(sum(u^2))),
      list(method="Paired sandwich normal interval conditional on fixed scores"))
}
