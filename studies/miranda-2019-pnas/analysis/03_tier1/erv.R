source("analysis/03_tier1/common.R")
source("analysis/03_tier1/erv_methods.R")
tc <- readRDS(file.path(cache,"tcga.rds"))$d
r <- book("NIHMS717941-supplement-Table_S5.xlsx",sheet="S5B_ERVExpressionRPM")
provenance <- r[,.N,by=Provenance]
r <- unique(r[Provenance=="TCGA"])
loci <- grep("^ERV",names(r),value=TRUE)
stopifnot(all(nchar(r[[1]])==28))
r[,sample:=substr(r[[1]],1,16)]
r[,ambiguous:=.N>1,by=sample]
r[,type:=substr(sample,14,15)]
# S5B supplies barcodes but no cancer field. Recover project where known
# from the expression source, even for ineligible specimens.
projects <- rbindlist(lapply(sites,function(s){
    con <- gzfile(sprintf("data/raw/TCGA-%s.star_fpkm-uq.tsv.gz",s),"rt")
    on.exit(close(con))
    samples <- strsplit(readLines(con,1),"\t",fixed=TRUE)[[1]][-1]
    data.table(site=s,person=substr(samples,1,12))
}))
projects <- unique(projects)
stopifnot(!anyDuplicated(projects$person))
r[,site:=projects$site[match(substr(sample,1,12),projects$person)]]
d <- merge(tc,r[ambiguous==FALSE,c("sample",loci),with=FALSE],by="sample")
stopifnot(!anyDuplicated(d$sample),!anyDuplicated(d$person),all(is.finite(d$I)),all(is.finite(d$S)))
flow <- list(provenance=provenance,
    source=r[,.(source=.N,ambiguous=sum(ambiguous),unmatched=sum(!sample %in% tc$sample & !ambiguous),
               matched=sum(sample %in% d$sample)),by=.(site,type)],
    expression=tc[,.(eligible=.N,unmatched=sum(!sample %in% r$sample),
        ambiguous=sum(sample %in% r[ambiguous==TRUE,sample]),matched=sum(sample %in% d$sample)),by=.(site,type)])
obj <- prepare(d,as.matrix(d[,..loci]))
a <- permutations(obj,nrow(d),1000L)
saveRDS(a$matrix,file.path(cache,"permutations.rds"),compress=FALSE)
b <- signed(d,obj)
reading <- if(b$L>b$m/2) "holds" else if(b$U<=b$m/2) "does_not_hold" else
    if(b$negative>b$m/2) "weakened_uncertain" else "indeterminate"
emit("T1-07",nrow(d),list(erv_negative_breadth=cell(a$test,b,reading=reading)),
    flow=flow,screen=obj$iqr,joint_inertia=obj$joint_inertia,joint_eigenvalues=obj$joint_eigenvalues,
    row_order=d$sample)
