source("analysis/03_tier1/common.R")
source(file.path(base,"panel.R"))
source(file.path(base,"rebuild.R"))
d <- panel()
h <- service_history()
raw <- jsonlite::read_json("results/tier1/T1-04.json",simplifyVector=TRUE)
# Only restore a released key with a nonbreaking space where the source
# spelling is identical and the notebook's normalisation removes that space.
released <- unique(d$Name[grepl("\u00a0",d$Name,fixed=TRUE)])
normalised <- gsub("[[:punct:]]","",gsub(" ","",released))
target <- h$Name %in% released & h$NameNorm %in% normalised
stopifnot(length(released)==1L,any(target),!identical(normalised,released))
h$NameNorm[target] <- h$Name[target]
h$NameNormState[target] <- paste(h$NameNorm[target],h$State[target])
corrected <- service_results(d,h)
stopifnot(all(unlist(corrected$diagnostics)))
paired <- function(k) {
  original <- raw[[k]][c("female_gap","fxe")]
  revised <- corrected[[k]][c("female_gap","fxe")]
  delta <- function(obj) unlist(lapply(obj,function(x) c(x$estimate,x$ci)))
  list(original=original,corrected=revised,
       max_change_in_estimate_or_limits=max(abs(delta(original)-delta(revised))))
}
fits <- lapply(setNames(c("anchor","eb0","clock_all_service"),c("anchor","eb0","clock_all_service")),paired)
stopifnot(all(vapply(fits,"[[",numeric(1),"max_change_in_estimate_or_limits")<1e-10))
write_result(list(id="T2-03",status="confirmed",
    trigger="The exact panel key check failed under the notebook punctuation rule.",
    question="Do the fitted contrasts survive restoration of the discrepant released spelling?",
    finding="Restoring the released keys reconciles the panel and leaves the focal estimates and intervals unchanged to numerical precision.",
    affected_keys=raw$unmatched_released,affected_names=raw$unmatched_names,
    repaired_gates=corrected$diagnostics,fits=fits,changes=corrected$changes,
    restored_total=sum(corrected$changes$restored),shifted_total=sum(corrected$changes$shifted_rows),
    restored_events=sum(corrected$changes$events)),
    "results/tier2/T2-03.json")
