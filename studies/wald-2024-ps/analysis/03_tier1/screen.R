source("analysis/03_tier1/blind.R")
coding_dir <- "analysis/03_tier1/coding"
screen <- function(prepare=FALSE) {
  orders <- blind()
  ids <- orders[[3]]$ResponseId
  codes <- sapply(1:2,function(i) {
    x <- readLines(file.path(coding_dir,paste0("coder",i,".txt")))
    stopifnot(length(x)==length(ids),all(x %in% c("A","B","C")))
    x[match(ids,orders[[i]]$ResponseId)]
  })
  a <- codes=="A"
  po <- mean(a[,1]==a[,2])
  pe <- prod(colMeans(a))+prod(colMeans(!a))
  k <- (po-pe)/(1-pe)
  fallback <- !is.na(k) && k < .7
  adjudicate <- fallback | codes[,1]!=codes[,2]
  if(prepare) return(readr::write_csv(orders[[3]][adjudicate,],
                "analysis/03_tier1/checkpoints/adjudicate.csv") |> nrow())
  scores <- codes[,1]
  if(any(adjudicate)) {
    dec <- readLines(file.path(coding_dir,"adjudicator.txt"))
    stopifnot(length(dec)==sum(adjudicate),all(dec %in% c("A","B","C")))
    scores[adjudicate] <- dec
  }
  list(scores=setNames(scores,ids),audit=list(observed=po,expected=pe,kappa=k,
    kappa_status=if(is.na(k)) "undefined due to constant classifications" else "defined",
    coding_route=if(fallback) "F1" else "primary", adjudicated=sum(adjudicate),
    agreement=as.data.frame(table(first=codes[,1],second=codes[,2]))))
}
if (!sys.nframe()) print(screen(TRUE))
