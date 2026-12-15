# Return average probability and its analytic gradient in coefficient order.
predicted <- function(X,b) {
  eta <- drop(X%*%b)
  c(mean(-expm1(-exp(eta))),drop(crossprod(exp(eta-exp(eta)),X))/nrow(X))
}
# Write the same GLM in its expanded design columns. This allows fractional
# state indicators at means and avoids rebuilding factors at each perturbation.
expanded <- function(o) {
  X <- model.matrix(o$fit)
  # Standardise the finite-difference units. A single tiny step in raw
  # units loses precision for indicator columns, especially in differences
  # of nearly equal probabilities. Undo the scaling on the Jacobian.
  units <- apply(abs(X),2,max)
  X <- sweep(X,2,units,"/")
  nm <- paste0("x",seq_len(ncol(X)))
  colnames(X) <- nm
  d <- data.frame(y=o$fit$y,X)
  f <- glm(y~.-1,data=d,family=binomial("cloglog"))
  stopifnot(max(abs(f$linear.predictors-o$fit$linear.predictors))<1e-8)
  V <- o$V*outer(units,units); dimnames(V) <- list(nm,nm)
  list(f=f,V=V,units=units)
}
average <- marginaleffects::avg_predictions
check_predictions <- function(model,X) {
  X <- sweep(X,2,model$units,"/")
  colnames(X) <- names(coef(model$f))
  nd <- as.data.frame(X)
  nd$group_id <- rep(1:2,each=nrow(nd)/2)
  m <- average(model$f,newdata=nd,vcov=model$V,
    type="response",by="group_id",numderiv=list("fdcenter",eps=1e-4))
  stopifnot(all(m$group_id==1:2))
  cbind(m$estimate,sweep(attr(m,"jacobian"),2,model$units,"*"))
}
probabilities <- function(o,d,atmeans=FALSE) {
  fit <- o$fit
  b <- coef(fit)
  V <- o$V
  ref <- expanded(o)
  years <- if(atmeans) 1:22 else 1:20
  validate <- c(1:5,10)
  out <- check <- matrix(NA_real_,length(years),length(b)+1)
  prob <- matrix(0,length(years),2)
  for(e in years) {
    X <- lapply(0:1,function(g) {
      nd <- d
      nd$Gender <- g
      nd$TotalYearsServiceNoEBLD <- e
      nd$TotalYearsServiceNoEBLD_sq <- e^2
      A <- model.matrix(delete.response(terms(fit)),nd,xlev=fit$xlevels,contrasts.arg=fit$contrasts)
      if(atmeans) matrix(colMeans(A),nrow=1) else A
    })
    p <- lapply(X,predicted,b=b)
    out[e,] <- p[[1]]-p[[2]]
    prob[e,] <- c(p[[1]][1],p[[2]][1])
    if(e %in% validate) {
      pe <- check_predictions(ref,rbind(X[[1]],X[[2]]))
      check[e,] <- pe[1,]-pe[2,]
    }
  }
  delta <- function(x) interval(x[1],sqrt(drop(x[-1]%*%V%*%x[-1])))
  quantities <- function(M) list(gap=delta(colMeans(M[1:5,])),slope=delta((M[1,]-M[10,])/9))
  q <- quantities(out)
  test <- quantities(check)
  vals <- function(z) unlist(lapply(z,function(x) x[c("estimate","se")]))
  errors <- abs(vals(q)-vals(test))/abs(vals(q))
  terms <- names(b)
  sp <- grep("splines::ns",terms,value=TRUE)
  wanted <- if(length(sp)) c("Gender",sp) else focal
  gate <- isTRUE(fit$converged && all(is.finite(b[wanted])) &&
    all(sqrt(diag(V)[wanted])<10) && all(errors<=1e-6))
  joint <- NULL
  if(length(sp)) {
    j <- grep("^Gender:splines",terms)
    w <- drop(crossprod(b[j],solve(V[j,j],b[j])))
    joint <- list(chisq=w,df=length(j),p=pchisq(w,length(j),lower.tail=FALSE))
  }
  link <- function(j) interval(b[j],sqrt(V[j,j]))
  c(q,list(pass=gate,converged=fit$converged,n=nrow(d),max_se=max(sqrt(diag(V)[wanted])),
    crosscheck=test,relative_errors=as.list(errors),years=years,men=prob[,1],women=prob[,2],
    yearly_gap=lapply(years,function(e) delta(out[e,])),
    female_gap=neg(link("Gender")),fxe=if(!length(sp)) link(focal[2]),joint_wald=joint))
}
probability_check <- function(d,pre_workaround=NULL) {
  save_check(3)
  even <- WasCandidateEither ~ Gender + Gender:TotalYearsServiceNoEBLD +
    Gender:TotalYearsServiceNoEBLD_sq + as.factor(pmin(TotalYearsServiceNoEBLD,21)) +
    isLtGov + isAG + isSecState + WasHouse + WasLtGov + WasAG + WasSecState +
    SenEvent + TotalIncumbents + NumberOpportunities + as.factor(Year) + as.factor(State)
  spline <- update(m1,.~.-Gender*TotalYearsServiceNoEBLD_sq-Gender*TotalYearsServiceNoEBLD+
                     Gender*splines::ns(TotalYearsServiceNoEBLD,df=4))
  sp <- direct(d,spline)
  sp_gate <- function(o) {
    terms <- grep("splines::ns",names(coef(o$fit)),value=TRUE)
    list(converged=o$fit$converged,se=as.list(sqrt(diag(o$V)[terms])))
  }
  first <- sp_gate(sp)
  route <- "primary"
  if(!first$converged || !isTRUE(all(unlist(first$se)<10))) {
    route <- "F1"
    sp <- direct(d,update(m1,.~.-Gender*TotalYearsServiceNoEBLD_sq-Gender*TotalYearsServiceNoEBLD+
                   Gender*splines::ns(TotalYearsServiceNoEBLD,df=3)))
  }
  a <- direct(d)
  ref <- probabilities(a,d,TRUE)
  specs <- c("m1_ame","spline","le20","evenfe")
  run <- function(k) {
    frame <- switch(k,evenfe=subset(d,even1odd0==1),le20=d[d[[E]]<=20,],d)
    fit <- switch(k,m1_ame=a,spline=sp,le20=direct(frame),evenfe=direct(frame,even))
    probabilities(fit,frame)
  }
  results <- setNames(parallel_units(specs,run,cores=if(is.null(pre_workaround)) 2L else 4L),specs)
  cells <- list()
  for(k in specs) for(metric in c("gap","slope")) {
    x <- if(k=="m1_ame") ref else results$m1_ame
    y <- results[[k]]
    obj <- cell(x[[metric]],y[[metric]],x$pass && y$pass,if(k=="spline") route else "primary",
                "The original spline failed convergence or the spline standard error gate.",
                reason="Convergence, focal standard errors or delta-method agreement failed.")
    if(k=="m1_ame") obj$anchor_mode <- "translated"
    cells[[paste(metric,k,sep="_")]] <- obj
  }
  args <- list(3,nrow(d),cells,atmeans=ref,models=results,primary_spline=first)
  if(!is.null(pre_workaround)) {
    args$pre_workaround <- pre_workaround
    args$workaround <- "T2-04"
    args$requires_step4b_audit <- TRUE
  }
  do.call(save_check,args)
}
