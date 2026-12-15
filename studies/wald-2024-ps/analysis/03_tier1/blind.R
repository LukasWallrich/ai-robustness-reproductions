# One-time preparation before any T1-05 outcome analysis. Do not publish text.
blind <- function() {
  p <- "data/raw/gender_study2_raw_data.csv"
  hdr <- names(readr::read_csv(p,n_max=0,show_col_types=FALSE))
  x <- readr::read_csv(p,skip=3,col_names=hdr,show_col_types=FALSE,
    col_select=c(ResponseId,free_response,Finished,Status,age,male))
  x <- subset(x, Finished==1 & Status==0 & !is.na(age) & male!=2,
              select=c(ResponseId,free_response))
  stopifnot(nrow(x)==413,!anyDuplicated(x$ResponseId))
  set.seed(89126)
  lapply(1:3,function(i) x[sample.int(nrow(x)),])
}
if (!sys.nframe()) {
  orders <- blind()
  for(i in seq_along(orders)) readr::write_csv(orders[[i]],
    sprintf("analysis/03_tier1/checkpoints/blind%d.csv",i))
}
