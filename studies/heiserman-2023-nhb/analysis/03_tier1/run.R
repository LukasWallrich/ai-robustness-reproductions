source("analysis/03_tier1/common.R")
source("analysis/03_tier1/meta.R")
for (f in c("mediation","bootstrap","profiles","output"))
  source(paste0("analysis/03_tier1/",f,".R"))

plan <- jsonlite::read_json("protocol/checks.json")
hash <- strsplit(system("sha256sum protocol/checks.json", intern=TRUE)," ")[[1]][1]
d <- read_data()
duplicates <- lapply(split(d,d$study),function(z) {
  repeated <- duplicated(z) | duplicated(z,fromLast=TRUE)
  list(study=z$study[1],groups=nrow(unique(z[repeated,])),rows=sum(repeated),
       repeats=sum(duplicated(z)))
})
d <- prepare(d)
s5 <- subset(d,study==5)
mapping <- with(s5,list(condition=sum(cond!=c(1,1,3,3,2,2)[s5_cond],na.rm=TRUE),
                         majority=sum(s5_majority!=(s5_cond%%2==0),na.rm=TRUE),
                         missing=sum(!complete.cases(cond,s5_cond,s5_majority))))
a <- subset(d,sample==1 & cond %in% 1:3)
std <- recover(a)
scaled <- rescore(a,std)
audit <- meta_audit(a)
k <- subset(a,K)
ids <- vapply(plan$checks,function(x) x$id,character(1))
requested <- commandArgs(TRUE)
stopifnot(all(requested %in% ids))
dir.create("results/tier1",showWarnings=FALSE)
for (id in ids) {
  if (length(requested) && !(id %in% requested)) next
  message(id)
  path <- paste0("results/tier1/",id,".json")
  header <- list(id=id,checks_sha256=hash)
  write_result(c(header,list(execution_status="pending")),path)
  out <- switch(id,
    "T1-02"=interaction_check(k),
    "T1-04"=difference_check(k),
    "T1-05"=profiles_check(d,a,scaled,std),
    "T1-06"=level_check(k,subset(scaled,K),std),
    "T1-08"=output_check(a,std),
    meta_check(id,d,a,audit))
  if (id=="T1-01") {
    out$warnings <- list(study5_mapping=mapping)
    out$duplicate_audit <- unname(duplicates)
  }
  if (id %in% c("T1-05","T1-06","T1-08")) out$standardisation <- std
  write_result(c(header,list(execution_status="complete"),out),path)
}
