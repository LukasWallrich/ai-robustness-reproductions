source("analysis/03_tier1/common.R")
source(file.path(base,"panel.R"))
read_result <- function(path) jsonlite::read_json(file.path("results",path))
quintiles <- function() {
  d <- panel()
  years <- d[[E]]
  breaks <- quantile(years,seq(0,1,.2))
  group <- cut(years,breaks,include.lowest=TRUE,labels=FALSE)
  stopifnot(all(group==d$quintile_exper2))
  # Joint influence of the overlapping summaries, clustered by name.
  rates <- function(rows) {
    gender <- d$Gender[rows]
    y <- d$WasCandidateEither[rows]
    probs <- tapply(y,gender,mean)
    scores <- numeric(nrow(d))
    scores[rows] <- (1-2*gender)*(y-probs[gender+1])/as.numeric(table(gender))[gender+1]
    list(range=range(years[rows]),n=sum(rows),events=sum(y),men=unname(probs[1]),
         women=unname(probs[2]),estimate=unname(probs[1]-probs[2]),scores=scores)
  }
  groups <- lapply(seq_len(length(breaks)-1L),function(k) rates(group==k))
  crossing <- which(vapply(groups,"[[",numeric(1),"estimate")<=0)[1]
  bin <- groups[[crossing]]
  lower <- as.numeric(read_result("concordance.json")$values$s1_fig2_close_exp_lo$original$value)
  expanded <- rates(years>=lower & years<=bin$range[2])
  # Use all names in the full panel as the cluster universe.
  cluster_ci <- function(b,u) {
    s <- rowsum(u,d$Name)
    interval(b,sqrt(sum(s^2)*nrow(s)/(nrow(s)-1)))
  }
  export <- function(z) {
    z$men_minus_women <- cluster_ci(z$estimate,z$scores)
    z$scores <- z$estimate <- NULL
    z
  }
  list(id="T2-01",status="confirmed",trigger="The printed lower bound differs from both reruns.",
       question="Which years enter the first quintile in which the female rate reaches the male rate?",
       finding="The text includes the preceding cut point, which the notebook assigns to the previous quintile.",
       breaks=unname(breaks),crossing_quintile=crossing,printed_lower=lower,
       released_groups_match=all(group==d$quintile_exper2),
       groups=lapply(groups,export),including_preceding_year=export(expanded),
       expanded_minus_original=cluster_ci(expanded$estimate-bin$estimate,expanded$scores-bin$scores))
}
mediation <- function() {
  a <- read_result("repro_anchor.json")$values
  r <- read_result("repro_recode.json")$values
  comparisons <- read_result("concordance.json")$values
  obj <- readRDS("analysis/02_recode/checkpoints/study2_mediation_boot.rds")
  fit <- obj$fit
  stopifnot(lavaan::lavInspect(fit,"converged"),obj$n_boot_failed==0)
  pe <- function(type) lavaan::parameterEstimates(fit,level=.95,boot.ci.type=type)
  normal <- pe("norm"); percentile <- pe("perc")
  pathway <- function(name) {
    id <- paste0("s2m_",name,"_")
    target <- paste0(id,"b")
    ids <- paste0(id,c("ci_lo","ci_hi"))
    extract <- function(z) {
      z <- z[z$label==paste0("ind_",name),]
      c(z$ci.lower,z$ci.upper)
    }
    norm <- extract(normal); perc <- extract(percentile)
    anchor <- unname(vapply(a[ids],"[[",numeric(1),"value"))
    # Compare like intervals using the anchor's disjoint-batch MCSE recipe
    # on the same recode draws. Also quantify precision of the paired shift.
    suffix <- if(name=="self") 1 else 2
    paths <- obj$boot_mat[,paste0(c("a","b"),suffix)]
    parts <- split(seq_len(nrow(paths)),rep(1:20,each=nrow(paths)/20))
    batches <- vapply(parts,function(ii) {
      x <- paths[ii,]
      z <- x[,1]*x[,2]
      ci <- 2*r[[target]]$value-prod(colMeans(x))+qnorm(c(.025,.975))*sd(z)
      c(ci,ci-boot:::norm.inter(z,c(.025,.975))[,2])
    },numeric(4))
    errors <- apply(batches,1,sd)/sqrt(ncol(batches))
    common_tol <- 3*sqrt(errors[1:2]^2+unname(vapply(a[ids],"[[",numeric(1),"mcse"))^2)
    stopifnot(max(abs(perc-unname(vapply(r[ids],"[[",numeric(1),"value"))))<1e-12)
    tolerance <- unname(vapply(comparisons[ids],function(x) x$anchor_vs_recode$tolerance,numeric(1)))
    list(anchor_estimate=a[[target]]$value,recode_estimate=r[[target]]$value,
         anchor_normal=anchor,recode_percentile=perc,recode_normal=norm,
         same_draw_change_to_normal=norm-perc,change_mcse=errors[3:4],recode_normal_mcse=errors[1:2],
         normal_tolerance=common_tol,within_normal_tolerance=abs(anchor-norm)<=common_tol,
         original_absolute_difference=abs(anchor-perc),
         remaining_absolute_difference=abs(anchor-norm),original_tolerance=tolerance,
         within_original_tolerance_after_change=abs(anchor-norm)<=tolerance)
  }
  list(id="T2-02",status="confirmed",trigger="The reruns flag method mismatches and bootstrap endpoint discrepancies.",
       question="What changes when the point estimates share a method tag and both runs use normal intervals?",
       finding="The method tags explain the point-estimate flags, and changing interval type on fixed draws moves the flagged endpoints.",
       seed=obj$seed,draws=obj$n_boot,self=pathway("self"),other=pathway("other"))
}
write_result(quintiles(),"results/tier2/T2-01.json")
write_result(mediation(),"results/tier2/T2-02.json")
