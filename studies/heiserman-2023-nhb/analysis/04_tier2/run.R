source("analysis/03_tier1/common.R")
source("analysis/03_tier1/mediation.R")
source("analysis/03_tier1/profiles.R")
source("analysis/01_anchor/workbook.R")
source("analysis/04_tier2/conventions.R")

study_four <- function(d) {
  # Independent arm means. Delta variance on the log ratio for raw attempts,
  # Welch inference on log attempts for the ratio of geometric means.
  gap <- function(geometric) {
    y <- if (geometric) d$logged else d$raw
    stats <- lapply(2:3,function(j) {
      x <- y[d$cond==j]
      list(n=length(x),mean=if (geometric) exp(mean(x)) else mean(x),
           v=var(x)/length(x)/(if (geometric) 1 else mean(x)^2))
    })
    v <- vapply(stats,function(s) s$v,numeric(1))
    n <- vapply(stats,function(s) s$n,integer(1))
    df <- if (geometric) sum(v)^2/sum(v^2/(n-1)) else Inf
    means <- vapply(stats,function(s) s$mean,numeric(1))
    log_ratio <- wald(log(means[1]/means[2]),sqrt(sum(v)),df)
    list(adv_mean=means[1],dis_mean=means[2],estimate=100*expm1(log_ratio$estimate),
         ci=100*expm1(log_ratio$ci),ci_level=95,log_ratio=log_ratio)
  }
  # SI Table 9a, Study 4, in order advantage then disadvantage.
  printed <- list(poisson=c(.11,.11),negative_binomial=c(.04,.05))
  anchor <- jsonlite::read_json("results/repro_anchor.json")$command_results
  control <- function(line,model,other) {
    by_name(arms,function(j) {
      i <- match(j,arms)
      p <- anchor[[line]]$coefficients[[paste0("factor(cond)",i+1)]]
      c(wald(p$b,p$se),list(printed_se=printed[[model]][i],
        matches_own=round(p$se,2)==printed[[model]][i],
        matches_other=round(p$se,2)==printed[[other]][i],
        matches_p=if (model=="poisson") p$p<.001 else round(p$p,3)==c(.082,.008)[i]))
    })
  }
  poisson <- control("228","poisson","negative_binomial")
  nb <- control("237","negative_binomial","poisson")
  swapped <- all(vapply(c(poisson,nb),function(x)
    !x$matches_own && x$matches_other && x$matches_p,logical(1)))
  raw <- gap(FALSE)
  geo <- gap(TRUE)
  recovered <- any(round(c(raw$estimate,geo$estimate))==12)
  finding <- if (swapped && !recovered)
    "Neither mean ratio recovers the stated gap, and the standard errors match the opposite columns while the Wald tests match their own." else
    "The joint pattern of a missing stimulus gap and interchanged standard errors was not confirmed."
  list(id="T2-02",status=if(swapped && !recovered) "confirmed" else "not_confirmed",
    trigger="The stimulus gap differs from both reruns and the count standard errors appear inconsistent with the tests.",
    question="Do mean ratios recover the stimulus gap and do the count standard errors match the opposite model?",
    finding=finding,
    n_rows=nrow(d),row_flow=flow(d),gap_status="unresolved",gap_recovered=recovered,
    arithmetic_pct=raw,geometric_pct=geo,poisson=poisson,negative_binomial=nb,
    swapped_se_compatible=swapped,variance="Poisson information and joint observed negative-binomial information")
}
influence <- function(d) {
  unusual <- d$study>=3 & abs(d$Mraw)>25
  fit <- function(z) {
    k <- khb(z)
    alt <- interaction_fit(z,k)
    list(n_rows=nrow(z),common=lapply(k$report$estimates,function(x) x$I),
         interaction=lapply(alt$effects,function(x) x$TNIE))
  }
  after <- fit(d[!unusual,])
  retained <- all(vapply(c(after$common,after$interaction),function(x) x$ci[2]<0,logical(1)))
  stopifnot(sum(unusual)==1)
  list(id="T2-03",status=if(retained) "confirmed" else "not_confirmed",
    trigger="The shipped mediator includes an out-of-range slope on an incomplete control profile.",
    question="Do the common and arm-specific indirect effects remain negative after deleting the affected record?",
    finding=if(retained) "All indirect effects remain negative with intervals below zero after deletion." else
      "At least one indirect effect has an interval reaching or exceeding zero after deletion.",
    deleted=d$row_id[unusual],survives=retained,before=fit(d),after=after)
}
dir.create("results/tier2",showWarnings=FALSE)
d <- prepare(read_data())
a <- subset(d,sample==1 & cond %in% 1:3)
write_result(conventions(a),"results/tier2/T2-01.json")
write_result(study_four(subset(a,study==4)),"results/tier2/T2-02.json")
write_result(influence(subset(a,K)),"results/tier2/T2-03.json")
