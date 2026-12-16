source("analysis/03_tier1/ith_inputs.R")
expands <- readRDS(file.path(cache,"expands.rds"))
py <- caller("b,d","f,h","PyClone")
both <- merge(expands$d,py$d[,.(person,site,pyclone=Y)],by=c("person","site"))
stopifnot(!anyDuplicated(both$person))
full <- describe(expands$d)
before <- describe(both)
after <- describe(copy(both)[,Y:=pyclone])
contrast <- function(key) {
    a <- before[[key]]
    b <- after[[key]]
    if(!all(is.finite(c(a$estimate,b$estimate))) || isFALSE(a$valid) || isFALSE(b$valid))
        return(cell(a,b,failure="Insufficient site rank variation or singular adjusted fit"))
    read <- if(a$estimate<=0 || a$p>=.05) "indeterminate" else if(b$p>=.05) "weakened_uncertain" else
        if(b$estimate>0) "holds" else "does_not_hold"
    cell(a,b,full=full[[key]],full_to_paired=a$estimate-full[[key]]$estimate,
         delta=b$estimate-a$estimate,reading=read)
}
emit("T1-03",nrow(both),list(andor_site_medians=contrast("across"),andor_adjusted_slope=contrast("adjusted")),
     expands=expands$validation,pyclone=py$validation,expands_flow=expands$flow,pyclone_flow=py$flow,
     pairing=expands$d[,.(full=.N,paired=sum(person %in% both$person)),by=.(site,type)],
     full=full,paired_expands=before,paired_pyclone=after)
