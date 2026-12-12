# K uses classical OLS covariance in every equation, including the mediator.
close_k <- function(x,y) all(abs(x-y)<=pmax(1e-10,1e-8*pmax(abs(x),abs(y))))
full_rank <- function(fit) fit$rank==length(coef(fit))
product <- function(a,va,b,vb) {
  c(wald(a*b,sqrt(b^2*va+a^2*vb)),list(a=unname(a),b=unname(b),
    sign_a=unname(sign(a)),sign_b=unname(sign(b)),decoupling=a<0 && b>0))
}
term <- function(f,i) wald(coef(f)[i],sqrt(vcov(f)[i,i]))
khb <- function(d) {
  arm <- factor(d$cond,levels=1:3)
  m <- lm(M~arm,d)
  r <- resid(m)
  red <- lm(Y~arm+r,d)
  full <- lm(Y~arm+M,d)
  total <- lm(Y~arm,d)
  T <- coef(red)[2:3]
  F <- coef(full)[2:3]
  a <- coef(m)[2:3]
  b <- coef(full)[4]
  gates <- list(K1=close_k(T-F,a*b) && close_k(T,coef(total)[2:3]),
                K2=all(table(arm)>0) && all(vapply(list(m,red,full,total),full_rank,logical(1))))
  estimates <- by_name(arms,function(j) {
    i <- match(j,arms)+1
    I <- product(coef(m)[i],vcov(m)[i,i],b,vcov(full)[4,4])
    I$estimate <- unname(coef(red)[i]-coef(full)[i])
    list(I=I,T=term(red,i),F=term(full,i),a=term(m,i),b=term(full,4),
         percent=100*I$estimate/coef(red)[i])
  })
  list(m=m,full=full,total=total,red=red,
       report=list(n_rows=nrow(d),row_flow=flow(d),gates=gates,estimates=estimates))
}
interaction_fit <- function(d,k) {
  arm <- factor(d$cond)
  y <- lm(Y~arm*M,d)
  test <- anova(k$full,y)
  gates <- c(k$report$gates,list(positive_variance=all(tapply(d$M,arm,var)>0),
                                 interaction_rank=full_rank(y)))
  effects <- by_name(arms,function(j) {
    i <- match(j,arms)+1
    a <- coef(k$m)[i]
    va <- vcov(k$m)[i,i]
    slope <- function(fraction) {
      L <- numeric(6)
      L[4] <- 1
      L[i+3] <- fraction
      b <- linear(coef(y),vcov(y),L)
      product(a,va,b$estimate,b$se^2)
    }
    tnie <- slope(1)
    pde <- coef(y)[i]+coef(y)[i+3]*coef(k$m)[1]
    te <- pde+tnie$estimate
    stopifnot(abs(te-coef(k$red)[i])<=1e-8)
    list(TNIE=tnie,PNIE=slope(0),mean_indirect=slope(.5),PDE=unname(pde),
         TE=unname(te),percent=100*tnie$estimate/te,theta=term(y,i+3),gamma=term(y,i))
  })
  list(effects=effects,gates=c(gates,list(total_identity=TRUE)),control_slope=term(y,4),
       test=list(F=test$F[2],df=test$Df[2],residual_df=df.residual(y),p=test[["Pr(>F)"]][2]))
}
interaction_check <- function(d) {
  k <- khb(d)
  inter <- interaction_fit(d,k)
  real <- subset(d,study>=3)
  other <- khb(real)
  cells <- setNames(lapply(arms,function(j)
    cell(k$report$estimates[[j]]$I,inter$effects[[j]]$TNIE,inter$gates)),paste0(arms,"_tnie"))
  c(list(cells=cells,n_rows=nrow(d),row_flow=flow(d),K=k$report,interaction=inter,
         real_effort=list(K=other$report,interaction=interaction_fit(real,other))),
    bootstrap(d,"T1-02"))
}
difference_check <- function(d) {
  k <- khb(d)
  delta <- function(df) linear(coef(k$full),vcov(k$full),c(0,-1,1,0),df)
  a <- linear(coef(k$m),vcov(k$m),c(0,-1,1))
  indirect <- product(a$estimate,a$se^2,coef(k$full)[4],vcov(k$full)[4,4])
  indirect$decoupling <- NULL
  cells <- list(direct_difference=cell(delta(Inf),delta(df.residual(k$full)),k$report$gates))
  c(list(cells=cells,n_rows=nrow(d),row_flow=flow(d),K=k$report,indirect_difference=indirect),
    bootstrap(d,"T1-04",k$report$estimates))
}
level_check <- function(shipped,d,std) {
  d <- subset(d,is.finite(L))
  k <- khb(d)
  groups <- c(list(overall=d),setNames(split(d,d$cond),c("ctrl",arms)))
  r <- lapply(groups,function(g) cor(g$M,g$L))
  gates <- c(k$report$gates,list(correlation=all(abs(unlist(r))<.95)))
  out <- list(n_rows=nrow(d),row_flow=flow(d),K=k$report,correlations=r,
              rho_star=cor(resid(k$m),resid(k$total)),shipped=khb(shipped)$report)
  if (nrow(d)!=nrow(shipped)) out$shipped_common <- khb(subset(shipped,row_id %in% d$row_id))$report
  ids <- paste0(arms,"_slope_given_level")
  if (!gates$correlation) {
    out$cells <- by_name(ids,function(id) cell(NULL,NULL,gates))
    return(out)
  }
  lev <- lm(L~factor(cond),d)
  both <- lm(Y~factor(cond)+M+L,d)
  gates$rank <- full_rank(lev) && full_rank(both)
  effects <- by_name(arms,function(j) {
    i <- match(j,arms)+1
    path <- function(f,t) product(coef(f)[i],vcov(f)[i,i],coef(both)[t],vcov(both)[t,t])
    l <- path(lev,5)
    l$decoupling <- NULL
    m <- path(k$m,4)
    list(slope=m,level=l,direct=term(both,i),
         identity_error=abs(coef(k$red)[i]-coef(both)[i]-l$estimate-m$estimate))
  })
  gates$identity <- all(vapply(effects,function(x) x$identity_error<=1e-8,logical(1)))
  out$cells <- setNames(lapply(arms,function(j)
    cell(k$report$estimates[[j]]$I,effects[[j]]$slope,gates)),ids)
  c(out,list(effects=effects),bootstrap(d,"T1-06"))
}
