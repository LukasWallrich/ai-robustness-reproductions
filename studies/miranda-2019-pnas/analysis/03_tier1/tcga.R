source("analysis/03_tier1/inputs.R")
# Stage expression blocks locally, using all specimens to select features.
files <- setNames(sprintf("data/raw/TCGA-%s.star_fpkm-uq.tsv.gz",sites),sites)
tmp <- file.path(cache,paste0(sites,".rds"))
names(tmp) <- sites
meta <- list()
for (s in sites) {
    message("Reading ",s)
    d <- fread(files[s])
    if(s==sites[1]) {
        ids <- d[[1]]
        stopifnot(!anyDuplicated(ids))
        total <- numeric(length(ids))
    }
    stopifnot(identical(ids,d[[1]]))
    samples <- names(d)[-1]
    meta[[s]] <- data.table(sample=samples,site=s,person=substr(samples,1,12),type=substr(samples,14,15))
    mat <- as.matrix(d[,-1])
    stopifnot(all(is.finite(mat)))
    total <- total + rowSums(2^mat - 1)
    saveRDS(mat,tmp[s],compress=FALSE)
    rm(d,mat)
    gc()
}
meta <- rbindlist(meta)
pur <- book("ncomms9971-s2.xlsx",skip=3,col_types="text")
pur <- unique(pur[,.(sample=`Sample ID`,site=`Cancer type`,CPE=as.numeric(CPE),IHC=as.numeric(IHC))])
pur[,type:=substr(sample,14,15)]
stopifnot(!anyDuplicated(pur$sample),!anyDuplicated(meta$sample),
          all(nchar(pur$sample)==16),all(nchar(meta$sample)==16))
meta[,material:=type=="01" | (type=="06" & site=="SKCM")]
meta[,single:=material & sum(material)==1,by=person]
meta[pur,on=.(sample,site),`:=`(matched=TRUE,CPE=i.CPE,IHC=i.IHC)]
flow <- meta[,.(expression=.N,material=sum(material),unique_material=sum(single),
                unmatched=sum(single & is.na(matched)),ambiguous=0L,
                invalid_cpe=sum(single & !is.na(matched) & !unit(CPE)),
                eligible=sum(single & unit(CPE)),ihc=sum(single & unit(CPE) & unit(IHC))),by=.(site,type)]
d <- meta[single & unit(CPE)]
stopifnot(!anyDuplicated(d$person),setequal(sites,d$site))
map <- fread("data/raw/gencode.v36.annotation.gtf.gene.probemap")
stopifnot(!anyDuplicated(map$id))
sym <- map$gene[match(ids,map$id)]
idx <- select_rows(ids,sym,total/nrow(meta))
g <- signature()
data("xCell.data",package="xCell")
shared <- intersect(sym[idx],xCell.data$genes)
report <- c(genes,"CLEC4G")
stopifnot(all(report %in% sym[idx]),length(shared)>=5000)
xcell <- matrix(NA_real_,length(shared),nrow(d),dimnames=list(shared,d$sample))
# Unnormalised ssGSEA is column-wise. Split only the columns with a fixed universe.
for(s in sites){
    message("Scoring ",s)
    i <- which(d$site==s)
    x <- readRDS(tmp[s])[idx,d$sample[i],drop=FALSE]
    rownames(x) <- sym[idx]
    d[i,raw_S:=as.numeric(score(x,list(S=g))[1,])]
    d[i,(report):=as.data.table(t(x[report,,drop=FALSE]))]
    xcell[,i] <- x[shared,]
    rm(x)
    gc()
}
d[,S:=z(raw_S)]
coverage <- list(features=length(ids),symbols=length(idx),signature=g,mapped=intersect(g,sym[idx]),
                 missing=setdiff(g,sym[idx]),xcell_total=length(xCell.data$genes),xcell_shared=length(shared))
info <- list(flow=flow,purity_source=pur[,.(source=.N,matched=sum(sample %in% d$sample)),by=.(site,type)],
             coverage=coverage)
saveRDS(list(d=d,info=info),file.path(cache,"stem.rds"))
unlink(tmp)
# xCell first intersects with its reference genes. Supply exactly that pooled matrix.
message("Pooled xCell")
BiocParallel::register(BiocParallel::SerialParam())
raw <- xCell::rawEnrichmentAnalysis(xcell,xCell.data$signatures,xCell.data$genes,parallel.sz=1)
cells <- c("CD8+ T-cells","NK cells","B-cells")
stopifnot(all(cells %in% rownames(raw)),ncol(raw)==nrow(d),
          identical(make.names(d$sample),make.names(colnames(raw))))
d[,I:=rowSums(apply(as.matrix(raw[cells,]),1,z))]
saveRDS(list(d=d,info=info),file.path(cache,"tcga.rds"))
