source("analysis/02_recode/helpers.R")
source("analysis/04_tier2/common.R")
meta <- function(lines,name){
    x <- lines[startsWith(lines,paste0("!Sample_",name,"\t"))]
    stopifnot(length(x)==1)
    gsub('"',"",strsplit(x,"\t",fixed=TRUE)[[1]][-1])
}
compare <- function(x,i,j){
    # Freeze the recode's larger-cohort probe choice, scores and scaling.
    s <- as.numeric(compute_ssgsea_scores(x,list(stemness=signature()))$z)
    y <- compute_xcell_immune_signature(x)$immune_signature[colnames(x)]
    stopifnot(all(is.finite(s)),all(is.finite(y)))
    rank_pair(s[i],y[i],s[j],y[j],i,j)
}
crc <- parse_geo_series_matrix("data/raw/geo/GSE39582_series_matrix.txt.gz")
stopifnot(identical(meta(crc$meta_lines,"geo_accession"),colnames(crc$expr)))
tumour <- which(grepl("primary colorectal",meta(crc$meta_lines,"source_name_ch1"),ignore.case=TRUE))
map <- load_gpl_annot_map("data/raw/GPL570.annot.gz")
x <- collapse_to_max_mean_symbol(crc$expr,unname(map[rownames(crc$expr)]))
colorectal <- compare(x,seq_len(ncol(x)),tumour)
rm(crc,x)
gc()
titles <- meta(readLines(gzfile("data/raw/geo/GSE81089_series_matrix.txt.gz"),warn=FALSE),"title")
lung <- fread("data/raw/geo/GSE81089_FPKM_cufflinks.tsv.gz")
ids <- names(lung)[-1]
ids <- ids[sub("_[0-9]+$","",ids) %in% titles[endsWith(titles,"T")]]
stopifnot(setequal(sub("_[0-9]+$","",ids),titles[endsWith(titles,"T")]))
mapping <- load_gencode_map()
x <- collapse_to_max_mean_symbol(as.matrix(lung[,..ids]),unname(mapping[sub("\\..*$","",lung[[1]])]))
resp <- compare(x,which(endsWith(ids,"T")),seq_along(ids))
ticket("T2-02","confirmed","Different GEO sample counts and pooled rank correlations",
       "How sensitive are the public expression correlations to specimen selection?",
       "Restricting colorectal samples to primary tumours attenuates the negative correlation while the lung estimate changes little.",
       colorectal_all_to_primary=colorectal,lung_suffix_to_metadata=resp,additional_lung_ids=I(ids[!endsWith(ids,"T")]))
