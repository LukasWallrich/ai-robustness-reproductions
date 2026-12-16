library(data.table)
setDTthreads(2)
invisible(Sys.setlocale("LC_COLLATE","C"))
sites <- strsplit("ACC BLCA BRCA CESC COAD GBM HNSC KICH KIRC KIRP LGG LIHC LUAD LUSC OV PRAD READ SKCM THCA UCEC UCS"," ")[[1]]
genes <- strsplit("CD276 PVR TGFB1 PTGS2 IDO1 CD274 CSF1R VEGFA FASLG IL10 ADORA2A VTCN1 TNFRSF14 TNFSF10 CEACAM1 EBAG9"," ")[[1]]
cache <- "analysis/03_tier1/checkpoints"
dir.create(cache,recursive=TRUE,showWarnings=FALSE)
book <- function(file, ...) as.data.table(readxl::read_excel(file.path("data/raw/tcga",file), ...,
    .name_repair="unique_quiet"))
unit <- function(x) is.finite(x) & x >= 0 & x <= 1
z <- function(x) {
    stopifnot(all(is.finite(x)),sd(x)>0)
    as.numeric(scale(x))
}
signature <- function(){
    g <- unique(trimws(readxl::read_excel("data/raw/pnas.1818210116.sd01.xlsx")[[3]]))
    g <- g[!is.na(g) & nzchar(g)]
    stopifnot(length(g)==109)
    g
}
select_rows <- function(ids,sym,mu){
    keep <- which(!is.na(sym) & nzchar(trimws(sym)) & is.finite(mu))
    i <- keep[order(-mu[keep],ids[keep],method="radix")]
    sort(i[!duplicated(sym[i])])
}
score <- function(x,sets){
    stopifnot(!anyDuplicated(rownames(x)),!anyDuplicated(colnames(x)),all(is.finite(x)),
              all(vapply(sets,function(g) any(g %in% rownames(x)),FALSE)))
    p <- GSVA::ssgseaParam(x,sets,alpha=.25,minSize=1,maxSize=Inf,normalize=FALSE,verbose=FALSE)
    a <- GSVA::gsva(p,verbose=FALSE,BPPARAM=BiocParallel::SerialParam())
    stopifnot(identical(colnames(a),colnames(x)),all(is.finite(a)))
    a
}
