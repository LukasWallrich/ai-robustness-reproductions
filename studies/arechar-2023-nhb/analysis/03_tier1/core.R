# T1-02. The gradients use the ratio of the two statsby coefficients.
# Keep the exported (float) country ratio itself for pooling.
ratio_details <- function(x,s,fit,term) {
  D <- fit$b[["real"]]
  B <- fit$b[[term]]
  R <- B/D
  V <- s$V[c(term,"real"),c(term,"real")]
  eig <- eigen(V,symmetric=TRUE,only.values=TRUE)$values
  terms <- c(V[1,1],R^2*V[2,2],-2*R*V[1,2])/D^2
  g <- setNames(numeric(length(fit$b)),names(fit$b))
  g[[term]] <- 1/D
  fixed <- score_gate(s,g)
  g[["real"]] <- -R/D
  delta <- score_gate(s,g)
  # An independent calculation combines coefficient influences before clustering.
  u <- s$influence %*% g
  v <- s$fi*sum(rowsum(u,x$id)^2)+s$f*sum(rowsum(u,x$h)^2)-s$fo*sum(u^2)
  check_equal(sum(terms),v)
  A <- D^2-critical^2*V[2,2]
  L <- B*D-critical^2*V[1,2]
  C <- B^2-critical^2*V[1,1]
  lo <- D-critical*sqrt(V[2,2])
  ok <- D>0 && lo>0 && min(eig)>=-1e-10*max(eig) && v>0 && sum(terms)>0
  diag <- data.frame(D=D,D_lo=lo,D_hi=D+critical*sqrt(V[2,2]),D_z=D/sqrt(V[2,2]),
                     B=B,R=stata_divide(B,D),numerator=terms[1],denominator=terms[2],
                     covariance=terms[3],variance=sum(terms),influence_variance=v,
                     min_eigen=min(eig),max_eigen=max(eig),pass=ok,
                     fieller_lo=if(ok) (L-sqrt(L^2-A*C))/A else NA_real_,
                     fieller_hi=if(ok) (L+sqrt(L^2-A*C))/A else NA_real_)
  list(fixed=fixed,delta=delta,diag=diag)
}
delta_cell <- function(a,details) {
  d <- rows(details,function(x) x$diag)
  d$country <- a$d$country
  check_equal(d$R,a$d$b)
  if (!all(d$pass)) {
    weak <- d$country[d$D_lo<=0]
    return(infeasible(a$meta,if(length(weak)) "nonidentified" else "failed_diagnostics",
      "Baseline or joint covariance gate failed.",weak_baselines=as.list(weak),countries=d))
  }
  d$original_se <- a$d$se
  d$delta_se <- sqrt(d$variance)
  m <- pool(d$R,d$delta_se)
  d$weight_original <- weights_dl(a$d$se,a$meta)
  d$weight_delta <- weights_dl(d$delta_se,m)
  cell(a$meta,m,countries=d,
       reml_knha=list(original=pool(d$R,a$d$se,"REML","knha"),
                      delta=pool(d$R,d$delta_se,"REML","knha")))
}
flow_table <- function(input) {
  w <- input$wide
  z <- input$ratings
  # Keep a missing allocation visible if any screened-in start lacks an arm.
  arm <- ifelse(is.na(w$condition),"unknown",c("Sharing","Prompt","Accuracy","Tips")[w$condition])
  d <- data.frame(country=w$country,arm=arm,screened=1L,none=as.integer(z==0),
                  partial=as.integer(z>0 & z<20),complete=as.integer(z==20),ratings=z)
  f <- aggregate(. ~ country + arm,d[!is.na(w$pass_attention1),],sum)
  stopifnot(sum(f$screened)==sum(!is.na(w$pass_attention1)),
            all(f$screened==f$none+f$partial+f$complete))
  f
}

# T1-01. U already includes the square root of the headline correction.
shared_cell <- function(anchor,d,m,scores,boot) {
  U <- rows(scores,function(x) x$u)
  M <- tcrossprod(U)
  diag(M) <- d$se^2
  eig <- eigen(M,symmetric=TRUE)
  bad <- min(eig$values) < -1e-12*max(eig$values)
  failure <- NULL
  if (bad) {
    failure <- "The completed country covariance failed the eigenvalue gate."
    M <- tcrossprod(sweep(eig$vectors,2,sqrt(pmax(0,eig$values)),"*"))
  }
  after <- eigen(M,symmetric=TRUE,only.values=TRUE)$values
  stopifnot(min(after)>=-1e-12*max(after))
  w <- weights_dl(d$se,m)
  check_equal(sum(w*d$b),m$estimate)
  se <- sqrt(drop(crossprod(w,M %*% w))+m$tau2*sum(w^2))
  alt <- interval(m$estimate,se)
  alt$ci <- m$estimate+c(-1,1)*critical*se
  alt$z <- m$estimate/se
  corrs <- cov2cor(M)
  gls <- metafor::rma.mv(yi=b,V=M,random=~1|country,data=d,method="REML")
  sandwich <- sqrt(sum(crossprod(w,U)^2))
  empirical <- sd(drop(boot %*% w))
  ratio <- empirical/sandwich
  d$weight <- w
  d$headline_variance <- num(scores,function(x) x$variance)
  d$score_error <- num(scores,function(x) x$error)
  cell(anchor,alt,failure,countries=d,tau2=m$tau2,eigenvalues=eig$values,
       final_eigenvalues=after,se_ratio=se/anchor$se,mean_correlation=mean(corrs[lower.tri(corrs)]),
       gls_reml=list(estimate=as.numeric(gls$b),se=gls$se,ci=c(gls$ci.lb,gls$ci.ub),
                     p=gls$pval,tau2=gls$sigma2),
       bootstrap=list(sd=empirical,sandwich_sd=sandwich,ratio=ratio,outside=ratio<.8 || ratio>1.25))
}
core <- function(long,stored,input) {
  groups <- split(long,long$country)
  accuracy <- lapply(groups,function(x) x[x$justacc==1,])
  acc <- long[long$justacc==1,]
  fits <- statsby(long,arm_formula)
  anchors <- by_name(arms,function(arm) rerun(fits,paste0("real:",arm),stored$fig5[[arm]],"real"))
  set.seed(20261211)
  draws <- headline_draws(2000)
  joint <- post_map(names(groups),function(cc) {
    x <- design(groups[[cc]],arm_formula)
    s <- scores(x,fits[[cc]])
    list(V=s$V,boot=weighted_refits(x,draws,c("real","real:prompt","real:tips")),
         ratios=by_name(arms,function(arm) ratio_details(x,s,fits[[cc]],paste0("real:",arm))))
  })
  names(joint) <- names(groups)
  details <- by_name(arms,function(arm) lapply(joint,function(j) j$ratios[[arm]]))
  delta <- by_name(arms,function(arm) delta_cell(anchors[[arm]],details[[arm]]))
  save_check(2,setNames(delta,paste0(arms,"_delta")),flow=flow_table(input))
  shared <- list()
  for (key in names(measures)) {
    message("Headline refits ",key)
    measure <- measures[[key]]
    term <- paste0("real:",measure)
    mfits <- individual_model(acc,measure)
    a <- rerun(mfits,term,stored$fig3[[measure]])
    anchors[[key]] <- a
    pieces <- post_map(names(groups),function(cc) {
      x <- design(accuracy[[cc]],interactions("real",c(measure,controls)))
      s <- scores(x,mfits[[cc]])
      list(score=score_gate(s,as.numeric(colnames(x$X)==term)),
           boot=weighted_refits(x,draws,term))
    })
    shared[[key]] <- shared_cell(a$meta,a$d,a$meta,lapply(pieces,"[[","score"),
                                 vapply(pieces,function(p) drop(p$boot),numeric(2000)))
  }
  for (arm in arms) for (mode in c("fixed","delta")) {
    key <- paste(arm,mode,"denominator",sep="_")
    a <- anchors[[arm]]
    dc <- delta[[arm]]
    if (mode=="delta" && dc$evidence_status!="eligible") {
      shared[[key]] <- infeasible(a$meta,dc$cause,dc$reason)
      next
    }
    d <- a$d
    m <- a$meta
    if (mode=="delta") {
      d$se <- dc$countries$delta_se
      m <- dc$alternative
    }
    boot <- vapply(names(groups),function(cc) {
      b <- joint[[cc]]$boot
      den <- if (mode=="delta") b["real",] else fits[[cc]]$b[["real"]]
      b[paste0("real:",arm),]/den
    },numeric(2000))
    shared[[key]] <- shared_cell(a$meta,d,m,lapply(details[[arm]],"[[",mode),boot)
  }
  save_check(1,shared,seed=20261211,replicates=ncol(draws))
  qualifiers(anchors)
  list(anchors=anchors,fits=fits,V=lapply(joint,"[[","V"))
}

# T1-03. Copy the pooled comparator, including its interval, to each country.
qualifiers <- function(anchors) {
  cells <- extra <- list()
  for (key in names(anchors)) {
    a <- anchors[[key]]
    d <- a$d
    m <- a$meta
    negative <- key=="ind_resp"
    level <- if (negative) 99.375 else 95
    if (key %in% names(measures)) for (i in seq_len(nrow(d))) {
      cells[[paste(key,d$country[i],sep="_")]] <- cell(m,interval(d$b[i],d$se[i],level))
    }
    eb <- metafor::blup(metafor::rma(yi=d$b,sei=d$se,method="DL",test="z"))
    extra[[key]] <- list(sign_count=sum(if (negative) d$b<0 else d$b>0),
      prediction=m$estimate+c(-1,1)*qt(.975,14)*sqrt(m$tau2+m$se^2),
      empirical_bayes=data.frame(country=d$country,estimate=eb$pred,se=eb$se,
                                 lo=eb$pi.lb,hi=eb$pi.ub))
    if (negative) {
      p <- sort(pnorm(d$b/d$se))
      extra[[key]]$simes <- min(1,8/(1:8)*p[9:16])
      extra[[key]]$bonferroni <- min(1,8*p[9])
    }
  }
  save_check(3,cells,measures=extra)
}
