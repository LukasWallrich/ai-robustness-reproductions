source("analysis/03_tier1/common.R")
source(file.path(base,"panel.R"))
source(file.path(base,"probabilities.R"))

# Modify only the dropped argument in a local copy. Check the pinned
# function's structure first. The installed namespace remains untouched.
forward_numderiv <- function(f) {
  src <- body(f)
  j <- length(src)-1L
  stopifnot(identical(src[[j]][[1]],as.name("<-")),
    identical(src[[j]][[3]][[1]],as.name("predictions")),
    is.null(src[[j]][[3]][["numderiv"]]))
  src[[j]][[3]][["numderiv"]] <- quote(numderiv)
  body(f) <- src
  f
}
fixed <- forward_numderiv(average)
# A small deterministic fixture isolates the argument forwarding from
# model fitting and from the number or distribution of counterfactuals.
fixture <- data.frame(y=c(0,0,1,0,0,1,0,1,1,1),x=seq(-1,1,length.out=10))
test_fit <- glm(y~x,data=fixture,family=binomial("cloglog"))
jac <- function(fun,method) {
  x <- fun(test_fit,newdata=fixture,type="response",by=TRUE,vcov=vcov(test_fit),numderiv=method)
  attr(x,"jacobian")
}
method <- list("fdcenter",eps=1e-4)
requested <- jac(average,method)
default <- jac(marginaleffects::predictions,"fdforward")
centred <- jac(marginaleffects::predictions,method)
repaired <- jac(fixed,method)
comparison <- list(wrapper_vs_default=max(abs(requested-default)),
                   wrapper_vs_centred=max(abs(requested-centred)),
                   repaired_vs_centred=max(abs(repaired-centred)))
print(comparison)
stopifnot(comparison$wrapper_vs_default==0,comparison$wrapper_vs_centred>0,
          comparison$repaired_vs_centred==0)
path <- "results/tier1/T1-03.json"
backup <- file.path(cache,"unrepaired-probabilities.json")
before <- jsonlite::read_json(path)
if(before$execution_status=="pending") before <- jsonlite::read_json(backup)
if(!is.null(before$pre_workaround)) before <- before$pre_workaround
stopifnot(before$execution_status=="complete",before$checks_sha256==sha)
write_result(before,backup)
average <- fixed
probability_check(panel(),before)
after <- jsonlite::read_json(path)
numeric_results <- function(x) unlist(lapply(x$cells,function(cell)
  unlist(cell[c("anchor","alternative")])))
gap <- max(abs(numeric_results(before)-numeric_results(after)))
summarise_gate <- function(result) {
  specs <- c(list(atmeans=result$atmeans),result$models)
  list(max_relative_error=max(unlist(lapply(specs,"[[","relative_errors"))),
       failed_cells=sum(!vapply(result$cells,function(z) z$gate$pass,logical(1))))
}
stopifnot(gap==0)
write_result(list(id="T2-04",status="confirmed",
  trigger="The probability cross-check disagreed despite a requested centred difference.",
  question="Does the wrapper drop the differentiation argument, and does restoring it recover agreement?",
  finding="The wrapper used forward differences and forwarding the requested argument restored centred differences without changing the fitted contrasts.",
  package="marginaleffects",version=as.character(packageVersion("marginaleffects")),
  fixture_max_jacobian_difference=comparison,pre_workaround=summarise_gate(before),
  post_workaround=summarise_gate(after),max_change_in_locked_outputs=gap,
  requires_step4b_audit=TRUE),"results/tier2/T2-04.json")
