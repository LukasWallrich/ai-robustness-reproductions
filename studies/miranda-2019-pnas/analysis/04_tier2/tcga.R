source("analysis/04_tier2/common.R")
library(survival)
x <- readRDS(file.path(cache,"tcga.rds"))$d
r <- readRDS("analysis/02_recode/checkpoints/tcga_scores.rds")$meta
stopifnot(setequal(x$sample,r$sample_id),!anyDuplicated(r$sample_id))
r <- r[match(x$sample,sample_id)]
stopifnot(all(r$cancer_type==x$site),max(abs(r$purity-x$CPE))<1e-12)
y <- copy(x)[,`:=`(S=r$stemness,I=r$immune_signature)]
os <- readRDS(file.path(cache,"os.rds"))$d
med <- os[,.(time=unname(summary(survfit(Surv(days,OS)~1))$table["median"])),by=site][order(site)]
med[is.na(time),time:=Inf]
med[,time:=rank(time)]
analyse <- function(d){
    dd <- copy(os)
    dd[,S:=d$S[match(sample,d$sample)]]
    by_site <- d[,.(S=median(S),I=median(I)),by=site][order(site)]
    stopifnot(identical(by_site$site,med$site))
    h <- dd[is.finite(age),{
        fit <- coxph(Surv(days,OS)~S+age+CPE)
        se <- sqrt(vcov(fit)["S","S"])
        b <- coef(fit)[["S"]]
        list(estimate=b,lower=b-qnorm(.975)*se,upper=b+qnorm(.975)*se,p=2*pnorm(-abs(b/se)))
    },by=site][order(site)]
    h[,q:=p.adjust(p,"BH")]
    fit <- list(age=coxph(Surv(days,OS)~S+age+strata(site),dd[is.finite(age)]),
        score_only=coxph(Surv(days,OS)~S+strata(site),dd),
        score_complete=coxph(Surv(days,OS)~S+strata(site),dd[is.finite(age)]))
    ids <- list(age=dd[is.finite(age),person],score_only=dd$person,score_complete=dd[is.finite(age),person])
    pooled <- lapply(fit,function(f) c(interval(coef(f)["S"],sqrt(vcov(f)["S","S"])),list(n=f$n)))
    as89 <- function(a,b) suppressWarnings(cor.test(a,b,method="spearman")$p.value)
    purity <- lm(CPE~S+site,d)
    list(fits=fit,ids=ids,med=by_site,purity=purity,report=list(site_cox=h,adverse=h[estimate>0 & p<.05,.N],
        adverse_bh=h[estimate>0 & q<.05,.N],protective=h[estimate<0 & p<.05,.N],pooled=pooled,
        age_change=change(fit$score_complete,fit$age,ids$age),purity=slope(purity),
        across_immune_p=as89(by_site$S,by_site$I),trend_p=as89(by_site$S,h$estimate)))
}
a <- analyse(x)
b <- analyse(y)
ticket("T2-01","confirmed","Matched TCGA totals but discrepant association estimates",
       "Do the score vectors and age adjustment account for the survival and immune differences?",
       "The score exchange changes both site rank associations and the pooled log hazard also depends on age adjustment.",
       matched=nrow(x),locked_scores=a$report,recode_scores=b$report,
       score_changes=Map(change,a$fits,b$fits,a$ids),purity_change=change(a$purity,b$purity,x$person),
       median_survival=rank_pair(a$med$S,med$time,b$med$S,med$time),
       hazard_trend=rank_pair(a$med$S,a$report$site_cox$estimate,b$med$S,b$report$site_cox$estimate),
       immune=rank_pair(a$med$S,a$med$I,b$med$S,b$med$I),
       scope="Rank intervals describe between-site variation conditional on the site estimates. Rank tests use the t approximation with separate default R probabilities for concordance.")
