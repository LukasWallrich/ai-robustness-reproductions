source("analysis/03_tier1/common.R")
source("analysis/03_tier1/mm.R")
for(i in 1:2) write_result(i)
dat <- lapply(1:2,read_exp)
grid <- expand.grid(e=1:2,y=c(outcomes,"qualifier"),stringsAsFactors=FALSE)
models <- workers(seq_len(nrow(grid)), function(i) {
  e <- grid$e[i]; y <- grid$y[i]
  d <- rows(dat[[e]],y)
  a <- mixed(d,y)
  if(y=="qualifier") return(list(anchor=a))
  b <- mixed(d,y,"slope")
  first <- b
  if(!b$pass) b <- mixed(d,y,"F1")
  c1 <- cell(a,b,ok=a$pass && b$pass)
  if(!first$pass) {
    c1$route <- "F1"
    c1$primary_gate <- list(fit_completed=TRUE,pass=FALSE,observed="Correlated fit failed the optimiser ladder.",
                            fit=first)
  }
  p <- mixed(d,y,"period")
  seqfits <- by_name(c("absent_first","music_first"),function(g)
    mixed(droplevels(d[d$first==(g=="music_first"),]),y,"sequence"))
  c2 <- cell(a,p,ok=a$pass && p$pass,by_sequence=seqfits,slope_and_period=mixed(d,y,"both"))
  list(anchor=a,slope=c1,period=c2)
})
names(models) <- ids(grid$e,grid$y)
main <- models[grid$y!="qualifier"]
write_result(2,lapply(main,"[[","period"),sequence_note="The sequence intercept is constant within each sequence and omitted there.")
# Interleave outcomes and experiments so every worker receives a mix of expensive and light fits.
sets <- Map(function(e,y) rows(dat[[e]],y),grid$e,grid$y)
jobs <- do.call(rbind,lapply(seq_along(sets),function(k)
  data.frame(k=k,j=seq_len(nlevels(sets[[k]]$ID)))))
jobs <- jobs[order(jobs$j,jobs$k),]
cache <- Sys.getenv("TIER1_CACHE")
if(nzchar(cache)) dir.create(cache,recursive=TRUE,showWarnings=FALSE)
blocks <- split(seq_len(nrow(jobs)),ceiling(seq_len(nrow(jobs))/64))
res <- list()
for(idx in blocks) {
  file <- file.path(cache,paste0("mixed-",idx[1],".rds"))
  if(nzchar(cache) && file.exists(file)) chunk <- readRDS(file) else {
    chunk <- workers(idx,function(i) {
      k <- jobs$k[i]
      deletion(sets[[k]],grid$y[k],jobs$j[i])
    })
    if(nzchar(cache)) saveRDS(chunk,file)
  }
  res <- c(res,chunk)
  message("Completed deletions ",length(res),"/",nrow(jobs))
}
jk <- lapply(seq_along(models),function(k) {
  fits <- res[jobs$k==k]
  a <- models[[k]]$anchor
  list(anchor=a,summary=jack(vapply(fits,"[[",numeric(1),"b"),a$estimate),deletions=fits)
})
names(jk) <- names(models)
write_result(1,lapply(main,"[[","slope"),jackknife=jk)
