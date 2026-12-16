source("analysis/03_tier1/common.R")
db <- reactome.db::reactome.db
paths <- unique(AnnotationDbi::select(db,AnnotationDbi::keys(db,keytype="PATHID"),"PATHNAME","PATHID"))
hit <- paths[which(startsWith(paths$PATHID,"R-HSA-") &
    sub("^Homo sapiens: *","",paths$PATHNAME)=="Interferon alpha/beta signaling"),]
stopifnot(nrow(hit)==1)
entrez <- unique(na.omit(AnnotationDbi::select(db,hit$PATHID,"ENTREZID","PATHID")$ENTREZID))
symbols <- AnnotationDbi::mapIds(org.Hs.eg.db::org.Hs.eg.db,entrez,"SYMBOL","ENTREZID",multiVals="asNA")
ifn <- unique(unname(symbols[!is.na(symbols) & nzchar(symbols)]))
g <- signature()
gct <- fread(list.files("data/raw","^CCLE.*gct.gz$",full.names=TRUE),skip=2)
mat <- as.matrix(gct[,-(1:2)])
idx <- select_rows(gct$Name,gct$Description,rowMeans(mat))
x <- log2(mat[idx,]+1)
rownames(x) <- gct$Description[idx]
rm(mat,gct)
gc()
scores <- score(x,list(S=g,F=ifn))
id <- function(x) toupper(trimws(x))
lines <- data.table(line=id(colnames(x)),S=z(scores["S",]),F=z(scores["F",]))
heat <- c(genes,"BTLA")
stopifnot(all(heat %in% rownames(x)),!anyDuplicated(lines$line))
lines[,(heat):=as.data.table(t(x[heat,]))]
ann <- fread("data/raw/ccle/Cell_lines_annotations_20181226.txt",select=c("CCLE_ID","Site_Primary"))
ann <- unique(ann[,.(line=id(CCLE_ID),site=gsub("[^A-Z0-9]+","_",id(Site_Primary)))])
ann[,ambiguous:=.N>1,by=line]
lines[ann[ambiguous==FALSE],on="line",`:=`(matched=TRUE,site=i.site)]
lines[,status:=fcase(line %in% ann[ambiguous==TRUE,line],"ambiguous",is.na(matched),"unmatched",
                       is.na(site)|site=="","missing site",default="known")]
eligible <- lines[status=="known"][,.SD[.N>10],by=site]
blood <- "HAEMATOPOIETIC_AND_LYMPHOID_TISSUE"
d <- eligible[site!=blood]
stopifnot(blood %in% eligible$site,uniqueN(d$site)>=2,!anyDuplicated(d$line))
info <- list(pathway=hit,release=as.character(packageVersion("reactome.db")),
    entrez=length(entrez),unresolved_entrez=I(names(symbols)[is.na(symbols)]),
    ifn_symbols=ifn,ifn_mapped=intersect(ifn,rownames(x)),ifn_missing=I(setdiff(ifn,rownames(x))),
    stem_mapped=intersect(g,rownames(x)),stem_missing=I(setdiff(g,rownames(x))),
    unique_features=nrow(x),annotation_rows=nrow(ann),gct=nrow(lines),crosswalk=lines[,.N,by=status],
    exclusions=lines[status!="known",.(line,status)],
    tissues=lines[status=="known",.(n=.N,eligible=.N>10,nonheme=.N>10 & site!=blood),by=site])
a <- slope(lm(F~S,d))
b <- slope(lm(F~S+site,d))
emit("T1-06",nrow(d),list(ccle_nonheme_tissue=paired(a,b,tissues=d[,.N,by=site])),
     inputs=info,all_eligible=list(rho=rho(eligible$S,eligible$F),adjusted=slope(lm(F~S+site,eligible))))
saveRDS(lines,file.path(cache,"ccle.rds"))
