source("analysis/03_tier1/data.R")
source("analysis/03_tier1/models.R")
source("analysis/03_tier1/geography.R")
source("analysis/03_tier1/controls.R")
source("analysis/03_tier1/counts_trends.R")
source("analysis/03_tier1/moderation.R")
order <- sprintf("T1-%02d",c(1,2,3,4,6,7,8,9,5))
specified <- commandArgs(TRUE)
if (length(specified)) {
    stopifnot(all(specified %in% order))
    order <- intersect(order,specified)
}
dir.create("results/tier1",recursive=TRUE,showWarnings=FALSE)
for (id in order) {
    message(id)
    reset()
    check <- Filter(function(z) identical(z$id,id),plan$checks)[[1]]
    wanted <- unlist(lapply(check$legs,"[[","cells"),use.names=FALSE)
    header <- list(id=id,checks_sha256=plan_sha,seed=seed)
    file <- file.path("results/tier1",paste0(id,".json"))
    save_json(c(header,list(execution_status="pending")),file)
    z <- switch(id,
        "T1-01"=geography(id,wanted), "T1-03"=geography(id,wanted), "T1-04"=geography(id,wanted),
        "T1-02"=size_controls(), "T1-05"=nursery_trends(), "T1-06"=multiplicative(),
        "T1-07"=parents(), "T1-08"=continued_trend(), "T1-09"=mayors())
    stopifnot(setequal(names(z$cells),wanted))
    for (key in names(z$cells)) for (side in c("anchor","alternative")) {
        entry <- z$cells[[key]][[side]]
        z$reported$other_interval_levels[[key]][[side]] <- list(ci=entry$other_ci,ci_level=entry$other_ci_level)
        z$cells[[key]][[side]]$other_ci <- NULL
        z$cells[[key]][[side]]$other_ci_level <- NULL
    }
    sources <- unique(vapply(samples,"[[",character(1),"source"))
    save_json(c(header,list(execution_status="complete",n_rows=sum(vapply(sample_counts[sources],
        function(d) sum(d$after_rules),numeric(1)))),z,
        list(translation_targets=checked_targets,rows_read=raw_counts[sources],
             estimation_samples=samples,fits=fits_meta)),file)
}

