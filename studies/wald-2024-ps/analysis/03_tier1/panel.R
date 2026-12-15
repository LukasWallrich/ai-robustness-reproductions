m1 <- WasCandidateEither ~ Gender*TotalYearsServiceNoEBLD_sq + Gender*TotalYearsServiceNoEBLD +
  isLtGov + isAG + isSecState + WasHouse + WasLtGov + WasAG + WasSecState +
  SenEvent + TotalIncumbents + NumberOpportunities + Year + as.factor(State)
offices <- c("isHouse","isLtGov","isAG","isSecState")
E <- "TotalYearsServiceNoEBLD"
focal <- c("Gender",paste0("Gender:",E,c("","_sq")))
year_keys <- sprintf("deriv_y%02d",1:20)
labels <- c("female_gap","fxe",year_keys[1:9])
contrasts_fgh <- rbind(female_gap=c(-1,0,0),fxe=c(0,1,0),
  cbind(0,1,2*(1:20)),year1_gap=c(-1,-1,-1))
rownames(contrasts_fgh)[3:22] <- year_keys
colnames(contrasts_fgh) <- focal
panel <- function() {
  x <- as.data.frame(readr::read_csv("data/raw/gender_study1_cleaned_data.csv",show_col_types=FALSE))
  stopifnot(nrow(x)==25646,length(unique(x$Name))==6439)
  x$Year_c <- x$Year-mean(x$Year)
  x
}
person_fit <- function(d,form=m1) {
  # glm.cluster assigns wgt__ in the caller, where glm evaluates the formula.
  environment(form) <- environment()
  o <- miceadds::glm.cluster(data=d,formula=form,cluster="Name",family=binomial("cloglog"))
  list(fit=o$glm_res,V=o$vcov)
}
direct <- function(d,form=m1,maxit=25L) {
  fit <- glm(form,data=d,family=binomial("cloglog"),control=glm.control(maxit=maxit))
  list(fit=fit,V=sandwich::vcovCL(fit,cluster=d$Name,type="HC0",cadjust=TRUE))
}
summarise_link <- function(o,df=c(Inf,Inf,rep(nobs(o$fit)-1,20),Inf)) {
  b <- coef(o$fit)[focal]
  V <- o$V[focal,focal]
  z <- contrasts_fgh
  e <- as.vector(z%*%b); se <- sqrt(diag(z%*%V%*%t(z)))
  out <- setNames(lapply(seq_along(e),function(j) interval(e[j],se[j],df[j])),rownames(z))
  c(out,list(n=nobs(o$fit),converged=o$fit$converged,iterations=o$fit$iter,
    fgh=as.list(b),focal_covariance=unname(V)))
}
anchor_info <- function(a,d) {
  pos <- names(coef(a$fit))[65:66]
  list(terms_at_positions=pos,interaction_positions_correct=identical(pos,rev(focal[-1])),
       clusters=length(unique(d$Name)),covariance="HC0",cadjust=TRUE,
       multiplier=length(unique(d$Name))/(length(unique(d$Name))-1))
}
fit_gates <- function(o,d) {
  b <- coef(o$fit)[focal]
  v <- o$V[focal,focal]
  list(converged=o$fit$converged,one_office=all(rowSums(d[offices])==1),
       estimable=all(is.finite(b)),coefficient_bound=all(abs(b)<15),
       se_bound=all(sqrt(diag(v))<10),positive_definite=all(eigen(v,symmetric=TRUE)$values>0))
}
last_hold <- function(cells) {
  years <- which(vapply(cells[3:11],function(x) isTRUE(x$gate$pass &&
    x$anchor$estimate>0 && x$alternative$estimate>=.5*x$anchor$estimate &&
    x$alternative$ci[1]>0),logical(1)))
  if(length(years)) max(years) else NULL
}
office <- function(d) sub("^is","",offices[max.col(as.matrix(d[offices]),ties.method="first")])
office_check <- function(d) {
  save_check(1)
  a <- person_fit(d)
  form <- update(m1,.~.+(isLtGov+isAG+isSecState):(TotalYearsServiceNoEBLD+TotalYearsServiceNoEBLD_sq))
  o <- person_fit(d,form)
  backend <- direct(d)
  rel <- function(x,y) max(abs(x-y)/pmax(abs(x),1e-12))
  delta <- c(rel(coef(a$fit),coef(backend$fit)),rel(a$V,backend$V))
  route <- "primary"
  if(!o$fit$converged && all(delta<1e-8)) {
    route <- "F1"
    o <- direct(d,form,100L)
  }
  extra <- setdiff(names(coef(o$fit)),names(coef(a$fit)))
  gates <- fit_gates(o,d)
  gates$added_estimable <- length(extra)==6 && all(is.finite(coef(o$fit)[extra]))
  x <- summarise_link(a); y <- summarise_link(o)
  cells <- setNames(lapply(labels,function(k)
    cell(x[[k]],y[[k]],all(unlist(gates)) && all(unlist(fit_gates(a,d))),route,
         "Primary IRLS did not converge.")),labels)
  house <- update(m1,.~.-isLtGov-isAG-isSecState-WasHouse)
  h <- subset(d,isHouse==1)
  support <- dplyr::summarise(dplyr::group_by(d,office=office(d),Gender,
    period=ifelse(TotalYearsServiceNoEBLD<=9,"early","later")),opportunities=dplyr::n(),
    names=dplyr::n_distinct(Name),events=sum(WasCandidateEither),.groups="drop")
  save_check(1,nrow(d),cells,diagnostics=gates,backend_relative_errors=delta,
    added_terms=as.list(coef(o$fit)[extra]),last_year_holds=last_hold(cells),
    anchor_info=anchor_info(a,d),anchor=x,office_curves=y,support_by_office_gender=support,
    cum_year=summarise_link(person_fit(d,update(form,.~.-Year+Year_c+
      Year_c:(TotalYearsServiceNoEBLD+TotalYearsServiceNoEBLD_sq)))),
    gender_x_year=summarise_link(person_fit(d,update(m1,.~.-Year+Year_c+Gender:Year_c))),
    house_no_race=summarise_link(person_fit(h,house)),
    house_with_race=summarise_link(person_fit(h,update(house,.~.+isMinority))))
}
state_cr2 <- function(fit,d) {
  V <- clubSandwich::vcovCR(fit,cluster=d$State,type="CR2")
  ct <- clubSandwich::coef_test(fit,vcov=V,test="Satterthwaite")
  ci <- clubSandwich::conf_int(fit,vcov=V,test="Satterthwaite")[focal[1:2],]
  C <- matrix(0,9,length(coef(fit)),dimnames=list(year_keys[1:9],names(coef(fit))))
  C[,focal] <- contrasts_fgh[year_keys[1:9],]
  lc <- clubSandwich::linear_contrast(fit,vcov=V,contrasts=C,test="Satterthwaite")
  dfs <- c(ci$df,lc$df)
  valid <- c(dfs,ci$SE,lc$SE,ct[focal[1:2],"df_Satt"],ct[focal[1:2],"SE"])
  if(!all(is.finite(valid) & valid>0)) return(NULL)
  ans <- summarise_link(list(fit=fit,V=V),c(dfs,rep(Inf,12)))
  expected <- rbind(cbind(ci$CI_L,ci$CI_U),cbind(lc$CI_L,lc$CI_U))
  expected[1,] <- -rev(expected[1,])
  stopifnot(max(abs(t(sapply(ans[labels],"[[","ci"))-expected))<1e-9)
  ans
}
state_check <- function(d) {
  save_check(2)
  a <- person_fit(d)
  x <- summarise_link(a)
  fit <- glm(m1,data=d,family=binomial("cloglog"))
  difference <- max(abs(coef(fit)-coef(a$fit)))
  stopifnot(length(unique(d$State))==50)
  y <- tryCatch(state_cr2(fit,d),error=function(e) {
    if(grepl("cannot allocate|interrupt|stopifnot|not TRUE",conditionMessage(e))) stop(e)
    message(conditionMessage(e)); NULL
  })
  route <- "primary"
  if(is.null(y)) {
    route <- "F1"
    y <- summarise_link(list(fit=fit,V=clubSandwich::vcovCR(fit,cluster=d$State,type="CR1")),
                        rep(49,23))
  }
  ok <- isTRUE(fit$converged && a$fit$converged && difference<=1e-10 &&
    all(is.finite(coef(fit)[focal])) && all(vapply(y[labels],function(z)
      is.finite(z$se) && z$se>0 && is.finite(z$df) && z$df>0,logical(1))))
  cells <- setNames(lapply(labels,function(k) cell(x[[k]],y[[k]],ok,route,
    "CR2 calculation failed or returned an invalid variance or degrees of freedom.")),
    paste0(labels,"_state_cr2"))
  covariance <- function(cluster,type="HC0",df=rep(Inf,23))
    summarise_link(list(fit=fit,V=sandwich::vcovCL(fit,cluster=cluster,type=type)),df)
  other <- list(state_anchor_type=covariance(d$State),
    twoway_namestate_stateyear=covariance(data.frame(d$NameState,interaction(d$State,d$Year))),
    namestate_only=covariance(d$NameState),name_cv3_jackknife=covariance(d$Name,"HC3"))
  runners <- with(d,unique(NameState[Gender==1 & WasCandidateEither==1]))
  omit <- function(id) {
    f <- person_fit(d[d$NameState!=id,])
    s <- summarise_link(f)
    c(estimate=s$fxe$estimate,p=s$fxe$p,converged=s$converged)
  }
  runs <- as.data.frame(do.call(rbind,parallel_units(runners,omit,cores=3L)))
  runs$change <- runs$estimate-x$fxe$estimate
  runs$p_change <- runs$p-x$fxe$p
  se <- lapply(c(list(anchor=x,state=y),other),function(obj)
    unname(vapply(obj[year_keys],"[[",numeric(1),"se")))
  save_check(2,nrow(d),cells,anchor=x,anchor_info=anchor_info(a,d),
    max_abs_difference=difference,n_states=length(unique(d$State)),state=y[labels],
    last_year_holds=last_hold(cells),reported=other,ta1_diff_se_by_covariance=se,
    leave_one_runner_out=list(n=length(runners),largest_absolute_change=max(abs(runs$change)),
      largest_absolute_p_change=max(abs(runs$p_change)),refits=runs))
}
