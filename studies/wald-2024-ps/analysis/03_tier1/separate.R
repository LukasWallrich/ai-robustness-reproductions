source(file.path(base,"screen.R"))
screen_check <- function(d,coding) {
  save_check(5)
  code <- coding$scores[d$ResponseId]
  stopifnot(!anyNA(code))
  counts <- as.data.frame(table(condition=d$condition,gender=d$male,category=factor(code,c("A","B","C"))))
  get <- function(x) {
    m <- effects(fit_sem(x,"anchor"))
    first <- NULL
    if(m$failed>.01*m$draws) {
      first <- m
      m <- effects(fit_sem(x,"anchor",10000L))
    }
    list(decision=decisions(x),mediation=m,primary_failure=first)
  }
  a <- get(d)
  y <- if(any(code=="A")) get(d[code!="A",]) else a
  both <- if(any(code=="B")) get(d[code=="C",]) else y
  route <- if(!is.null(y$primary_failure)) "F2" else coding$audit$coding_route
  observed <- switch(route,F1="Intercoder agreement fell below the kappa threshold.",
                      F2="The completed bootstrap exceeded the failed-draw limit.")
  decision <- function(k) cell(a$decision[[k]],y$decision[[k]],a$decision$pass && y$decision$pass,
                               route,observed)
  cells <- list(int_rating_exA=decision("rating"),contrast_rating_exA=decision("rating_contrast"),
    ind_self_exA=cell(neg(a$mediation$norm$indirect1),neg(y$mediation$norm$indirect1),
      passes(a$mediation)&&passes(y$mediation),route,observed))
  save_check(5,nrow(d),cells,flow=attr(d,"flow"),coding=coding$audit,
    holds_by_identity=!any(code=="A"),excluded_A=sum(code=="A"),excluded_A_or_B=sum(code!="C"),
    counts_by_cell=counts,anchor=a,exclude_A=y,exclude_A_or_B=both)
}
sem_result <- function(key,d) {
  get <- function(B) if(key=="bridge") bridge(d,B) else effects(fit_sem(d,key,B))
  z <- get(5000L)
  if(z$failed>z$draws*.01) {
    first <- z
    z <- get(10000L)
    z$primary_failure <- first
  }
  z
}
contrast_cell <- function(a,b,z,ok) cell(a,b,ok,if(is.null(z$primary_failure)) "primary" else "F1",
    "The completed bootstrap exceeded the failed-draw limit.")
factorial_check <- function(d,z) {
  a <- z$anchor
  y <- z$factorial
  verify <- function(response,labels) {
    d$response <- d[[response]]
    fit <- lm(response~Low+Fem+LowFem,d)
    means <- with(d,tapply(response,list(Low,Fem),mean))
    did <- diff(means[,2])-diff(means[,1])
    Fint <- afex::aov_car(response~condition*male+Error(ResponseId),data=d,type="III")$anova_table["condition:male","F"]
    squared <- summary(fit)$coefficients[4,3]^2
    b <- vapply(y$norm[labels],"[[",numeric(1),"estimate")
    list(did=unname(did),interaction=unname(b[3]),t_squared=squared,F_interaction=Fint,
         ols_max_error=max(abs(b-coef(fit)[-1])),
         pass=abs(b[3]-did)<1e-6 && abs(squared-Fint)<1e-8 && max(abs(b-coef(fit)[-1]))<1e-6)
  }
  s <- verify("self_comp",c("a1s","a2s","a3s"))
  o <- verify("other_comp_5",c("a1o","a2o","a3o"))
  ols <- lm(choice~self_comp+other_comp_5+Low+Fem+LowFem,data=d)
  err <- max(abs(coef(ols)[-1]-vapply(y$norm[c("b1","b2","c1","c2","c3")],"[[",numeric(1),"estimate")))
  ok <- passes(a) && passes(y) && s$pass && o$pass && err<1e-6
  cells <- list()
  for(type in c("norm","perc")) {
    # Both interval types compare with the original normal-bootstrap width.
    cells[[paste0("imm_self_",type)]] <- contrast_cell(neg(a$norm$indirect1),
      neg(y[[type]]$imm_self),y,ok)
    cells[[paste0("imm_diff_",type)]] <- contrast_cell(benchmark(a),y[[type]]$imm_diff,y,ok)
  }
  save_check(8,nrow(d),cells,flow=attr(d,"flow"),anchor=a,factorial=y,
    verification=list(self=s,other=o,choice_ols_max_error=err),
    single_mediator_self=z$self,single_mediator_other=z$other,
    bridging_contrast_times_within_cell_slope=z$bridge,second_stage_moderation=z$second)
}
order_check <- function(d,z) {
  a <- decisions(d)
  first <- decisions(subset(d,choice_order=="first"))
  last <- decisions(subset(d,choice_order=="last"))
  counts <- with(d,table(condition,male,choice_order))
  aov <- afex::aov_car(run_likelihood~condition*male*choice_order+Error(ResponseId),
                        data=d,type="III")
  g <- glm(factor(choice)~condition*male*choice_order,data=d,family=binomial())
  three <- lm(run_likelihood~condition*male*choice_order,data=d)
  # Treatment-coded three-way coefficient = signed L(first) - L(last).
  int3 <- interval(coef(three)[8],sqrt(vcov(three)[8,8]),df.residual(three))
  logit3 <- interval(coef(g)[8],sqrt(vcov(g)[8,8]))
  Fint <- aov$anova_table["condition:male:choice_order","F"]
  stopifnot(abs((int3$estimate/int3$se)^2-Fint)<1e-8,
            abs(first$rating$estimate-last$rating$estimate-int3$estimate)<1e-8,
            abs(first$choice$estimate-last$choice$estimate-logit3$estimate)<1e-6)
  y <- z$choice_order
  ok <- min(counts)>=15 && first$pass && last$pass
  cells <- list(int_rating_choice_first=cell(a$rating,first$rating,ok),
    ind_self_choice_last=contrast_cell(neg(z$anchor$norm$indirect1),neg(y$norm$self_last),
      y,ok && passes(y) && passes(z$anchor)))
  save_check(9,nrow(d),cells,flow=attr(d,"flow"),cell_counts=as.data.frame(counts),
    anchor=list(decision=a,mediation=z$anchor),first=first,last=last,
    threeway_first_minus_last=list(rating=int3,choice=logit3,F_interaction=Fint),
    choice_order=y,DV_order=z$DV_order,
    DV_order_groups=levels(d$DV_order),choice_order_groups=levels(d$choice_order),
    delta_indirect_self_first_minus_last=y$perc$delta_self,
    delta_excludes_zero=prod(y$perc$delta_self$ci)>0)
}
separate <- function(d) {
  for(i in c(5,8,9)) save_check(i)
  manifest <- read.table(file.path(coding_dir,"SHA256SUMS"),stringsAsFactors=FALSE)
  stopifnot(all(vapply(manifest$V2,hash,character(1))==manifest$V1))
  coding <- screen()
  coding$audit$sha256 <- as.list(setNames(manifest$V1,basename(manifest$V2)))
  keys <- c("choice_order","DV_order","factorial","second","self","other","screen","bridge","anchor")
  units <- parallel_units(keys,function(key) {
    if(key=="screen") {screen_check(d,coding); return(TRUE)}
    sem_result(key,d)
  })
  z <- setNames(units,keys)
  factorial_check(d,z)
  order_check(d,z)
}
