source("analysis/03_tier1/data.R")
source("analysis/03_tier1/common.R")
for(i in 1:8) {
  result <- jsonlite::read_json(sprintf("results/tier1/T1-%02d.json",i))
  stopifnot(result$execution_status=="complete")
}
anchor <- jsonlite::read_json("results/repro_anchor.json",simplifyVector=TRUE)
recode <- jsonlite::read_json("results/repro_recode.json",simplifyVector=TRUE)
ticket <- function(id,status,trigger,question,finding,...) {
  write_result(list(id=id,status=status,trigger=trigger,question=question,finding=finding,...),
               paste0("results/tier2/",id,".json"))
}
full <- apply(raw[ids,],2,winsor)
stopifnot(all(close(hundredths(full),processed)))
compare <- function(m) {
  present <- m[,3]-m[,1]
  absent <- m[,4]-m[,2]
  y <- bias(m)
  p <- c(present=average(present)$p,absent=average(absent)$p)
  list(overall=both(y),present=average(present),absent=average(absent),
       interaction=average(present-absent),bonferroni=as.list(p.adjust(p,"bonferroni")),
       dz=mean(y)/sd(y),F=(mean(y)/sd(y))^2*length(y))
}
threshold <- function(keep) {
  ci <- binom.test(sum(keep),length(keep))$conf.int
  list(count=sum(keep),n=length(keep),percent=100*mean(keep),percent_ci=100*as.numeric(ci))
}
ticket("T2-01","confirmed","The reconstructed sample proportion and paired tests differ from print.",
  "Which disagreements can be reproduced by changing precision or the AUDIT threshold?",
  "The inclusive cut-off reproduces the sample percentage, while both scoring precisions miss the reported simple-test bound.",
  strict=threshold(x>8),inclusive=threshold(x>=8),at_boundary=threshold(x==8),
  full=compare(full),processed=compare(processed),paired_precision_change=both(d-bias(full)),
  stored=both(ab),stored_minus_processed=both(ab-d),score_check=score_check,
  printed_F=18,implied_dz=sqrt(18/length(x)),printed_dz=.41,implied_F=.41^2*length(x))

# Table 3 uses a separate motive dimension per column in its last step.
nested <- function(y) {
  first <- lm(y~AUDIT_TOTAL,data=a)
  second <- update(first,.~.+ACQ_Total)
  third <- update(second,.~.+Enhancement+Social+Coping+Conformity)
  fits <- list(lm(y~1),first,second,third)
  lapply(2:4,function(i) {
    mod <- fits[[i]]
    comp <- anova(fits[[i-1]],mod)
    s <- summary(mod)
    list(step=i-1,r2=s$r.squared,percent=100*s$r.squared,adjusted=s$adj.r.squared,
      increment=s$r.squared-summary(fits[[i-1]])$r.squared,
      f_change=comp$F[2],df1=comp$Df[2],df2=comp$Res.Df[2],p_change=comp[["Pr(>F)"]][2],
      slopes=setNames(lapply(seq.int(2,length(coef(mod))),function(j)term(mod,j)),names(coef(mod))[-1]))
  })
}
dmq <- sheet("DMQ_Raw")[ids,paste0("dmq.",1:12)]
coping <- rowMeans(dmq[,c(2,3,9)])
conformity <- rowMeans(dmq[,c(7,11,12)])
s2 <- nested(ab)
f <- 6.47
fig <- .0621
df <- length(ids)-2
ticket("T2-02","confirmed","The reported variance units and increment columns differ across sources.",
  "Which scale and which nested summaries agree with the reported regression?",
  "Converting the anchor percentage to a proportion reconciles the two reconstructions of explained variance.",
  stored=s2,full_precision=nested(bias(full)),processed=nested(d),
  paper=list(f=f,implied_r2=f/(f+df),implied_percent=100*f/(f+df),figure_r2=fig,
    figure_implied_f=df*fig/(1-fig),table_increments=c(.06,.06,.09),table_change_p=c(.013,.272,.119)),
  unit_check=list(anchor_percent=anchor$values$abs_audit_ab_r2$value,
    recode_proportion=recode$values$abs_audit_ab_r2$value,
    residual=anchor$values$abs_audit_ab_r2$value/100-recode$values$abs_audit_ab_r2$value),
  max_gap=list(coping_vs_coping=max(abs(coping-a$Coping)),coping_vs_conformity=max(abs(coping-a$Conformity)),
    conformity_vs_coping=max(abs(conformity-a$Coping)),conformity_vs_conformity=max(abs(conformity-a$Conformity))))

z <- decode()
stopifnot(z$gate$pass)
items <- item_matrices(z$t,ids)
minres <- function(s,n) {
  invisible(capture.output(fit <- psych::fa(s,nfactors=1,n.obs=n,rotate="none",fm="minres",
                                    covar=TRUE,smooth=FALSE,scores="none")))
  signal <- sum(fit$loadings[,1])^2
  list(omega=signal/(signal+sum(fit$uniquenesses)),minimum_uniqueness=min(fit$uniquenesses),
       admissible=all(fit$uniquenesses>=0),rank=qr(s)$rank)
}
decompose <- function(k) {
  m <- items[[k]]
  complete <- m[complete.cases(m),]
  s <- cov(m,use="pairwise.complete.obs")
  fit <- factanal(covmat=s,factors=1,n.obs=nrow(m),rotation="none")
  signal <- sum(fit$loadings[,1]*sqrt(diag(s)))^2
  ml <- signal/(signal+sum(fit$uniquenesses*diag(s)))
  one <- minres(cov(complete),nrow(complete))
  two <- minres(s,nrow(m))
  get_value <- function(out,stat) out$values[[paste("t1",k,stat,sep="_")]]$value
  stopifnot(abs(one$omega-get_value(anchor,"omega"))<1e-6,
            abs(ml-get_value(recode,"omega"))<1e-6,
            abs(alpha_raw(complete)-get_value(anchor,"alpha"))<1e-10,
            abs(alpha_raw(m)-get_value(recode,"alpha"))<1e-10)
  list(n_complete=nrow(complete),n_available=nrow(m),min_pair=min(crossprod(!is.na(m))),
       alpha_complete=alpha_raw(complete),alpha_pairwise=alpha_raw(m),
       complete_minres=one,pairwise_minres=two,pairwise_ml=list(omega=ml,converged=fit$converged,
       admissible=all(fit$uniquenesses>=0),minimum_uniqueness=min(fit$uniquenesses)))
}
ref <- anchor$diagnostics$cocron
rows <- ref$comparisons
# Invert the independent-sample Cocron F test on its error-ratio scale.
rows$error_ratio <- (1-rows$alpha)/(1-ref$vcs_alpha)
rows$ratio_lower <- rows$error_ratio/qf(.975,ref$vcs_n-1,rows$n-1)
rows$ratio_upper <- rows$error_ratio/qf(.025,ref$vcs_n-1,rows$n-1)
stopifnot(all((rows$ratio_lower>1)==rows$vcs_higher_significant))
rows$holm_p <- p.adjust(rows$p,"holm")
rows$holm_higher <- rows$alpha<ref$vcs_alpha & rows$holm_p<.05
# S2 prose counts for visual probe, modified Stroop and Jones, in that order.
reported <- c(4,3,2)
group <- rep(c("probe","stroop","jones"),c(4,6,3))
tally <- function(b) list(count=sum(b),n=nrow(rows),percent=100*sum(b)/nrow(rows))
ticket("T2-03","confirmed","The reliability estimates depend on undocumented settings and the comparison tally differs.",
  "Do covariance and extraction account for the discrepancy between implementations?",
  "Changing covariance handling and then extraction reproduces both sets of coefficients.",
  reconstruction=setNames(lapply(conditions,decompose),conditions),
  comparison=list(s2_counts=reported,s2=tally(reported),individual=tally(rows$vcs_higher_significant),
    individual_by_group=as.list(tapply(rows$vcs_higher_significant,group,sum)),holm=tally(rows$holm_higher),
    ratio_definition="Comparator error fraction divided by VCS error fraction",ci_level=95,rows=rows))

m <- trial_matrix(z$t,mean)
o <- z$o[ids]
beer <- rowMeans(m[,c(4,8)]-m[,c(1,5)])
wine <- rowMeans(m[,c(3,7)]-m[,c(2,6)])
pooled <- with(subset(z$t,correct),tapply(rt,list(id,cell),mean))[ids,conditions]
equal <- bias(collapse(m))
stopifnot(max(abs(equal-bias(raw[ids,])))<1e-10)
interaction <- term(lm(I(beer-wine)~x+o))
ticket("T2-04",if(interaction$p<.05)"confirmed" else "not_confirmed",
  "The pooled association combines two bottle pairs and uneven correct counts.",
  "Is there evidence of a difference between the order-adjusted AUDIT slopes?",
  if(interaction$p<.05)"The order-adjusted AUDIT slope differs between pairs." else
    "The interval for the difference in order-adjusted slopes includes zero.",
  lemonade_minus_beer=term(lm(beer~x+o)),cola_minus_wine=term(lm(wine~x+o)),
  slope_difference=interaction,equal=both(equal),pooled=both(bias(pooled)),
  pooled_minus_equal=both(bias(pooled)-equal))

source("analysis/04_tier2/order.R")
locked <- jsonlite::read_json("results/tier1/T1-05.json",simplifyVector=TRUE)
B <- locked$splits
bank <- split_bank(z$t,ids,B)
point <- order_reliability(bank,o,seq_along(ids),seq_len(B))
draws <- paired_draws(bank,o,B,locked$resamples,locked$inner)
ci <- apply(draws,2,pct)
base <- locked$cells$ab_index$alternative
stopifnot(max(abs(c(point[1],ci[,1])-c(base$coefficient,base$coefficient_ci)))<1e-12,
          all(is.finite(draws)))
lower <- ci[2,"difference"] < 0
ticket("T2-05",if(lower)"confirmed" else "not_confirmed",
  "The Target contrast reverses sign across the orders shared by both halves.",
  "Does removing order means lower the split-half reliability of the bias index?",
  if(lower)"The bias score has lower split-half reliability after removing the order means." else
    "The paired interval does not establish a reduction in split-half reliability.",
  seed=locked$seed,bootstrap_seed=locked$bootstrap_seed,splits=B,resamples=nrow(draws),inner=locked$inner,
  n=length(o),estimates=setNames(lapply(names(point),function(k)
    list(estimate=point[[k]],ci=ci[,k],ci_level=95)),names(point)))
