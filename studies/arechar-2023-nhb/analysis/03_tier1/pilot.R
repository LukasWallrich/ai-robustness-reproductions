# Manual only. Run from the study root with the pinned R prefix.
source("analysis/03_tier1/common.R")
source("analysis/03_tier1/resampling.R")
rss <- function() as.numeric(strsplit(grep("^VmHWM",readLines("/proc/self/status"),value=TRUE),"[[:space:]]+")[[1]][2])/1024
now <- function() proc.time()[["elapsed"]]
pilot <- function(label,setup,sample,post,reference) {
  gc()
  t <- now()
  x <- setup()
  t1 <- now()
  set.seed(123)
  a <- sample(x)
  seed <- .Random.seed
  t2 <- now()
  value <- post(x,a)
  t3 <- now()
  path <- tempfile()
  write_result(value,path)
  unlink(path)
  t4 <- now()
  memory <- rss()
  set.seed(123)
  old <- reference(x)
  err <- max(abs(unlist(old)-unlist(value)))
  stopifnot(identical(seed,.Random.seed),err<1e-10)
  cat(label, sprintf("prep %.3f sample %.3f post %.3f write %.3f peak %.1f reference %.3f error %.3g\n",
    t1-t,t2-t1,t3-t2,t4-t3,memory,now()-t4,err))
}
raw <- read.csv("review/step2_synthetic/synthetic_CR.csv")
# Missing columns concern only non-focal branches of prepare_stata.
for (nm in c("none","pass_Attention2","imp_surprising","imp_interesting","imp_pol_aligned",
             "imp_funny","vaccine1","Minority","vaccine2","trust","risk","WVS106","WVS176","urbanrural"))
  raw[[nm]] <- NA_real_
d <- prepare(raw)$long
groups <- split(d,d$country)
light_heavy <- function(n) names(n)[c(which.min(n),which.max(n))]
for (arm in c(TRUE,FALSE)) {
  models <- if (arm) groups else lapply(groups,function(x) x[x$condition==3,])
  formula <- if (arm) arm_formula else interactions("real",c("zcrt",controls))
  terms <- if (arm) c("real","real:prompt","real:tips") else "real:zcrt"
  for (cc in light_heavy(sapply(models,nrow))) {
    pilot(paste("refits",cc,nrow(models[[cc]]),length(terms)),
      function() design(models[[cc]],formula),function(x) headline_draws(100),
      function(x,a) weighted_refits(x,a,terms),function(x) {
        a <- headline_draws(100)
        apply(a,2,function(w) lm.wfit(x$X,x$y,w[x$h])$coefficients[terms])
      })
  }
}
for (cc in light_heavy(sapply(groups,function(x) nrow(participant_sums(x))))) {
  s <- subset(groups[[cc]],condition==1)
  pilot(paste("halves",cc,length(unique(s$id))),function() participant_sums(s),
    function(x) replicate(100,half_gaps(x)),function(x,a) a,function(x) {
      replicate(100,{
        h <- s$id %in% sort(unique(s$id))[sample.int(nrow(x),nrow(x)%/%2)]
        gap <- function(i) mean(s$rating[i & s$real==1])-mean(s$rating[i & s$real==0])
        c(gap(h),gap(!h))
      })
    })
}
nested <- crowd_input(raw)
for (cc in light_heavy(sapply(groups,function(x) sum(x$condition==3)))) {
  country <- nested$data[[match(cc,nested$Country)]]
  for (k in c(1,10,15,50)) {
    pilot(paste("crowd",cc,k),function() country,function(x) crowd_draws(x,k,200),
      function(x,a) {
        r <- package_auc(a,x$Y)
        direct <- pair_scores(a,x$Y)
        check_equal(r,direct$wins+direct$ties/2)
        c(a,r)
      },function(x) {
        a <- vapply(x$D,function(h) replicate(200,mean(sample(h$avg_mt,k,TRUE))),numeric(200))
        c(a,apply(a,1,single_auc,truth=x$Y))
      })
    if (k %in% c(10,15)) pilot(paste("pairs",cc,k),function() exact_pairs(country,k,.5)$P,
      function(x) headline_draws(1000,TRUE),function(x,a) bootstrap_pairs(x,a),function(x)
        replicate(1000,mean(x[sample.int(15,15,TRUE),sample.int(30,30,TRUE)])))
  }
}
set.seed(3456)
batch <- lapply(c(1,10,15,50),function(k) crowd_draws(country,k,200))
draws <- headline_draws(100)
designs <- lapply(groups[1:4],design,formula=arm_formula)
compare_parallel <- function(items,fn) {
  seed <- .Random.seed
  old <- lapply(items,fn)
  a <- post_map(items,fn)
  stopifnot(identical(old,a),identical(seed,.Random.seed))
}
compare_parallel(batch,function(a) package_auc(a,country$Y))
compare_parallel(designs,function(x) weighted_refits(x,draws,c("real","real:tips")))
cat("Parallel results and generator states identical\n")
