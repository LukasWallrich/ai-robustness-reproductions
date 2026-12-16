source("analysis/03_tier1/common.R")
tc <- readRDS(file.path(cache,"stem.rds"))
caller <- function(tab,companion,label){
    file <- "41591_2016_BFnm3984_MOESM9_ESM.xlsx"
    # The participant sheet is a pivot table. The last column is CloneNumber.
    p <- book(file,sheet=tab,col_types="text")
    setnames(p,as.character(unlist(p[1])))
    p <- p[startsWith(p[[1]],"TCGA-")]
    counts <- as.matrix(p[,2:(ncol(p)-1),with=FALSE])
    storage.mode(counts) <- "numeric"
    stopifnot(all(rowSums(!is.na(counts))==1))
    src <- data.table(person=p[[1]],site=colnames(counts)[max.col(!is.na(counts),ties.method="first")],
                      Y=as.numeric(p[["Grand Total"]]))
    clones <- book(file,sheet=companion)
    n <- clones[,.(rows=.N),by=.(person=`TCGA ID`,site=CancerType)]
    compare <- merge(src,n,by=c("person","site"),all=TRUE)
    ok <- names(clones)[3]==paste0("CloneSize_",label) && !anyDuplicated(src$person) &&
        !anyNA(compare) && all(compare$rows==compare$Y) && all(src$Y==rowSums(counts,na.rm=TRUE))
    src[,valid:=is.finite(Y) & Y>0 & Y==floor(Y)]
    stopifnot(ok,all(src$valid))
    c(link(tc$d,src),list(validation=list(sheet=tab,companion=companion,field=names(clones)[3],
      participants=nrow(src),clone_rows=nrow(clones),agreed=sum(compare$rows==compare$Y),verified=ok)))
}
describe <- function(d){
    med <- d[,.(n=.N,median_S=median(S),median_Y=median(Y)),by=site][order(site)]
    list(n=nrow(d),patient_sites=sort(unique(d$site)),median_sites=med$site,medians=med,
        patient_membership=lapply(split(d$person,d$site), function(x) I(sort(x))),
        across=rho(med$median_S,med$median_Y),pooled=rho(d$S,d$Y),
        site_only=slope(lm(Y~S+site,d)),adjusted=slope(lm(Y~S+site+CPE,d)))
}
