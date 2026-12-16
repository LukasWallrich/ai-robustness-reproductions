prepare <- function(d,rpm){
    stopifnot(all(is.finite(rpm)),all(rpm>=0),!anyDuplicated(colnames(rpm)))
    iq <- apply(rpm,2,IQR,type=7)
    keep <- iq>median(iq)
    stopifnot(any(keep))
    Y <- log2(1+rpm[,keep,drop=FALSE])
    tri <- vegan::rda(Y~S+I+Condition(site),data=d,scale=FALSE)
    marginal <- vegan::rda(Y~S+Condition(site+I),data=d,scale=FALSE)
    list(Y=Y,iqr=data.frame(locus=names(iq),iqr=unname(iq),selected=unname(keep)),
         joint_inertia=tri$CCA$tot.chi,joint_eigenvalues=unname(as.numeric(tri$CCA$eig)),model=marginal)
}
permutations <- function(obj,n,B){
    RNGkind("Mersenne-Twister","Inversion","Rejection")
    set.seed(181821L)
    perm <- permute::shuffleSet(n,nset=B)
    a <- vegan::anova.cca(obj$model,model="reduced",permutations=perm,parallel=1)
    simulated <- as.numeric(attr(a,"F.perm"))
    Fobs <- a$F[1]
    stopifnot(length(simulated)==B,all(is.finite(simulated)),is.finite(Fobs))
    hits <- sum(simulated>=Fobs-sqrt(.Machine$double.eps))
    p <- (hits+1)/(B+1)
    stopifnot(p==a[["Pr(>F)"]][1])
    q <- (hits+.5)/(B+1)
    ci <- as.numeric(binom.test(hits,B)$conf.int)
    list(matrix=perm,test=list(pseudo_F=Fobs,permutations=B,exceedances=hits,p=p,floor=1/(B+1),
        exceedance_ci=ci,ci_level=95,mcse=sqrt(B*q*(1-q))/(B+1),ambiguous=ci[1]<=.05 && ci[2]>=.05))
}
signed <- function(d,obj){
    M <- nrow(obj$iqr)
    X <- model.matrix(~site+I,d)
    e <- lm.fit(X,d$S)$residuals
    crit <- qnorm(1-.05/(2*M))
    tab <- rbindlist(lapply(colnames(obj$Y),function(g){
        y <- obj$Y[,g]
        f <- lm(y~site+I+S,d)
        beta <- coef(f)[["S"]]
        fwl <- sum(e*lm.fit(X,y)$residuals)/sum(e^2)
        h <- max(hatvalues(f))
        stopifnot(f$rank==length(coef(f)),df.residual(f)>0,h<1,var(resid(f))>0,close_fit(beta,fwl))
        se <- sqrt(sandwich::vcovHC(f,type="HC3")["S","S"])
        stopifnot(is.finite(se),se>0)
        data.table(locus=g,estimate=beta,sign=sign(beta),se=se,lower=beta-crit*se,upper=beta+crit*se,
                   residualized=fwl,error=abs(beta-fwl),max_leverage=h,residual_df=df.residual(f))
    }))
    list(M=M,m=nrow(tab),negative=sum(tab$estimate<0),L=sum(tab$upper<0),U=sum(tab$lower<0),
         critical_value=crit,simultaneous_level=95,loci=tab)
}
