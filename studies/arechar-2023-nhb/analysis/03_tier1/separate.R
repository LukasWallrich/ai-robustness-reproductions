# T1-05. Restrict only after constructing all z scores.
attention <- function(long,anchors) {
  acc <- subset(long,justacc==1)
  cells <- list()
  for (key in names(measures)) for (variant in c("attentive_only","attention_adjusted")) {
    z <- measures[[key]]
    restrict <- variant=="attentive_only"
    d <- if (restrict) subset(acc,pass_attention1==1) else acc
    covars <- c(controls,if (!restrict) "pass_attention1")
    fits <- individual_model(d,z,covars)
    term <- paste0("real:",z)
    a <- anchors[[key]]$meta
    counts <- data.frame(country=names(fits),participants=num(fits,function(f) f$participants),
                         ratings=num(fits,function(f) f$n))
    passed <- vapply(fits,function(f) all(is.finite(f$b)) && f$rank==length(f$b) &&
      f$participants>=2 && f$headlines>=2 && all(is.finite(f$se) & f$se>0),logical(1))
    cells[[paste(key,variant,sep="_")]] <- if (restrict && any(counts$participants<100)) {
      infeasible(a,"insufficient_data","Too few attentive participants.",countries=counts)
    } else if (!all(passed)) {
      infeasible(a,"failed_diagnostics","A country model failed the common gates.",
                 countries=counts,failed=as.list(names(fits)[!passed]))
    } else {
      meta <- metan(fits,term)
      stopifnot(nrow(meta$countries)==16,all(meta$countries$included))
      cell(a,pool(meta$countries$b,meta$countries$se),countries=meta$countries)
    }
  }
  save_check(5,cells)
}

fisher <- function(r,df) {
  stopifnot(is.finite(r),abs(r)<1)
  list(estimate=unname(r),ci=tanh(atanh(r)+c(-1,1)*critical/sqrt(df)),ci_level=95)
}
correlation <- function(x,y) fisher(cor(x,y),length(x)-3)
partial <- function(x,y,z) fisher(cor(resid(lm(x~z)),resid(lm(y~z))),length(x)-4)
arm_b <- function(base,term) num(base$fits,function(f) f$b[[term]])
arm_se <- function(base,term) num(base$fits,function(f) f$se[[term]])

# T1-06. Match the two Step 3 collapse operations, including their order.
mechanism <- function(long,base) {
  D <- arm_b(base,"real")
  B <- arm_b(base,"real:prompt")
  gap <- arm_b(base,"real:justacc")
  gap_se <- arm_se(base,"real:justacc")
  anchor_b <- correlation(gap,base$anchors$prompt$d$b)
  kappa <- pool(B,arm_se(base,"real:prompt"))
  model <- lm(B~D+gap)
  stopifnot(df.residual(model)==13)
  reg <- data.frame(term=names(coef(model)),estimate=coef(model),
                    se=coef(summary(model))[,2],p=coef(summary(model))[,4],
                    lo=confint(model)[,1],hi=confint(model)[,2])
  gaps <- data.frame(country=names(base$fits),estimate=gap,se=gap_se,
                     lo=gap-critical*gap_se,hi=gap+critical*gap_se)
  grouped <- split(long,long$country)
  gap_by_arm <- function(arm) num(grouped,function(d) {
    r <- subset(d,condition==arm)
    mean(r$rating[r$real==1])-mean(r$rating[r$real==0])
  })
  acc <- gap_by_arm(3)
  prompt <- gap_by_arm(2)
  sums <- lapply(grouped,participant_sums)
  set.seed(20261212)
  splits <- replicate(200,{
    halves <- vapply(sums,half_gaps,numeric(2))
    if (anyNA(halves)) NA_real_ else atanh(cor(acc-halves[1,],prompt-halves[2,]))
  })
  split_cell <- if (all(is.finite(splits))) {
    cell(anchor_b,fisher(tanh(mean(splits)),13),mcse_fisher_z=sd(splits)/sqrt(length(splits)),
         mcse_r=(1-tanh(mean(splits))^2)*sd(splits)/sqrt(length(splits)))
  } else infeasible(anchor_b,"failed_diagnostics","A split lacked both veracities or a finite correlation.")

  cells <- aggregate(rating~item_num+condition+country,long,mean)
  cells$rating <- stata_float(cells$rating)
  means <- tidyr::pivot_wider(cells,names_from="condition",values_from="rating",names_prefix="rating")
  means$raw <- means$rating2-means$rating1
  means$relative <- stata_divide(means$raw,means$rating1)
  h <- aggregate(cbind(relative,raw,rating3)~item_num,means,mean)
  stopifnot(nrow(h)==45,all(table(means$item_num)==16))
  real <- h$item_num>30
  anchor_c <- correlation(h$relative,h$rating3)
  within <- by_name(c("false","true"),function(label) {
    r <- h[real==(label=="true"),]
    list(relative=correlation(r$relative,r$rating3),raw=correlation(r$raw,r$rating3))
  })
  save_check(6,list(fig5b_raw_effect=cell(anchor_b,correlation(gap,B)),
                    fig5b_split_control=split_cell,
                    fig5c_within_veracity=cell(anchor_c,partial(h$relative,h$rating3,real))),
             seed=20261212,splits=length(splits),kappa=kappa,
             mechanical=correlation(gap,kappa$estimate/D),regression=reg,df=df.residual(model),
             raw_pooled=correlation(h$raw,h$rating3),raw_partial=partial(h$raw,h$rating3,real),
             within=within,gaps=gaps,headlines=h)
}

# T1-07. For each contrast, use the full joint covariance from T1-02.
raw_effects <- function(base) {
  cells <- by_name(arms,function(arm) {
    term <- paste0("real:",arm)
    b <- arm_b(base,term)
    se <- arm_se(base,term)
    cell(base$anchors[[arm]]$meta,pool(b,se),countries=data.frame(country=names(base$fits),b,se))
  })
  names(cells) <- paste0(arms,"_raw")
  contrasts <- by_name(c("raw","relative"),function(scale) {
    d <- rows(names(base$fits),function(cc) {
      b <- base$fits[[cc]]$b
      V <- base$V[[cc]]
      terms <- c("real:prompt","real:tips","real")
      B <- b[[terms[1]]]-b[[terms[2]]]
      D <- if (scale=="relative") b[["real"]] else 1
      g <- c(1/D,-1/D,if (scale=="relative") -B/D^2 else 0)
      se <- sqrt(drop(crossprod(g,V[terms,terms] %*% g)))
      r <- interval(B/D,se)
      data.frame(country=cc,estimate=B/D,se,lo=r$ci[1],hi=r$ci[2],p=r$p)
    })
    list(countries=d,pooled=pool(d$estimate,d$se))
  })
  save_check(7,cells,prompt_minus_tips=contrasts)
}

# T1-08. The completed count table determines the eligible countries before
# fitting any categorical contrasts. Keep a missing middle level out of the design.
belief <- function(long,stored,sds) {
  acc <- subset(long,justacc==1)
  lin <- individual_model(acc,"zbelieve")
  a <- rerun(lin,"real:zbelieve",stored$fig3$zbelieve)
  d <- acc[complete.cases(acc[c("believe",controls)]),]
  counts <- rows(split(d,d$country),function(g) {
    n <- tabulate(g$believe[!duplicated(g$id)],4)
    data.frame(country=as.character(g$country[1]),disbelief=n[1],unsure=n[2],no_stance=n[3],
               belief=n[4],mode=if(sum(n==max(n))==1) which.max(n) else NA_integer_,
               pass=min(n[c(1,4)])>=10)
  })
  modal <- counts$mode[counts$country %in% c("eg","ng","sa","pn")]
  coding <- if (isTRUE(all(modal==4))) "agrees_with_codebook" else
    if (isTRUE(all(modal==1))) "reversed_questionnaire_order" else "unresolved"
  keep <- counts$country[counts$pass]
  omission <- counts[!counts$pass,]
  scale <- 3/num(sds,function(s) s[["believe"]])
  check_equal(rowSums(counts[2:5]),a$d$participants)
  original <- pool(a$d$b*scale,a$d$se*scale)
  if (length(keep)<12) {
    r <- infeasible(original,"insufficient_data","Too few countries pass the endpoint count gate.",
                    route="F1",primary_gate=list(fit_completed=TRUE,pass=FALSE,
                    observed="Endpoint counts below the minimum."))
  } else {
    cat_fits <- statsby(d[d$country %in% keep,],interactions("real",c("factor(believe)",controls)))
    ok <- vapply(cat_fits,function(f) f$rank==length(f$b) && all(is.finite(f$b)) &&
        f$participants>=2 && f$headlines>=2 && all(is.finite(f$se) & f$se>0),logical(1))
    j <- match(keep,a$d$country)
    stopifnot(identical(names(cat_fits),keep))
    ref <- pool(a$d$b[j]*scale[j],a$d$se[j]*scale[j])
    if (!all(ok)) {
      r <- infeasible(ref,"failed_diagnostics","Categorical country model failed the common gates.",
                      failed=as.list(keep[!ok]))
    } else {
      estimates <- by_name(c("unsure","no_stance","belief"),function(label) {
        term <- paste0("real:factor(believe)",match(label,names(counts))-1L)
        b <- num(cat_fits,function(f) coefficient(f$b,term))
        se <- num(cat_fits,function(f) coefficient(f$se,term))
        list(countries=data.frame(country=keep,b,se,lo=b-critical*se,hi=b+critical*se),
             pooled=if (all(is.finite(b))) pool(b,se) else NULL)
      })
      r <- cell(ref,estimates$belief$pooled,
                if (length(keep)<16) "Endpoint counts below the minimum in the omitted countries.",
                negative=sum(estimates$belief$countries$b<0),contrasts=estimates)
    }
  }
  save_check(8,list(believe_endpoint_contrast=r),counts=counts,omitted=omission,
             coding=coding,original_per_sd=a$meta,all_linear_endpoints=original)
}
