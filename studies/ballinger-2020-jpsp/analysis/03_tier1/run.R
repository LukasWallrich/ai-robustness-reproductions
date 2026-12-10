source("analysis/03_tier1/io.R")
source("analysis/03_tier1/data.R")
source("analysis/03_tier1/grid.R")
source("analysis/03_tier1/model.R")
source("analysis/03_tier1/fit.R")
source("analysis/03_tier1/report.R")
db <- prepare_data()
grid <- make_grid(db)
counts <- selection_counts(db)
ids <- names(grid$grid)
wanted <- commandArgs(TRUE)
if(length(wanted)) {
  stopifnot(all(wanted %in% ids))
  ids <- intersect(ids,wanted)
}
for(id in ids) {
  if(!file.exists(result_path(id))) write_run(id,"pending")
}
for(id in ids) {
  write_run(id,"pending")
  message(id)
  groups <- grid$grid[[id]]
  paths <- run_jobs(unique(unlist(groups,use.names=FALSE)),grid$jobs)
  report_check(id,groups,paths,db,grid$jobs,counts)
}
