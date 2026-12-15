source("analysis/03_tier1/common.R")
source("analysis/03_tier1/mm.R")
source("analysis/03_tier1/path_models.R")
source("analysis/03_tier1/bootstrap.R")
# Run only after the complete locked portfolio exists.
for(check in checks) stopifnot(fromJSON(paste0("results/tier1/",check$id,".json"),
  simplifyVector=FALSE)$execution_status=="complete")
dat <- lapply(1:2,read_exp)
base <- fromJSON("results/tier1/T1-02.json",simplifyVector=FALSE)$cells
a <- fromJSON("results/repro_anchor.json",simplifyVector=FALSE)$values
b <- fromJSON("results/repro_recode.json",simplifyVector=FALSE)$values
pql <- function(d,y) {
  d$y <- d[[y]]
  d$time <- as.numeric(scale(d$time))
  fit <- MASS::glmmPQL(y~absent+time,random=~1|order/ID,family=binomial(),data=d,verbose=FALSE)
  z <- unname(summary(fit)$tTable["absent",])
  list(estimate=z[1],se=z[2],df=z[3],statistic=z[4],p=z[5],ci=z[1]+c(-1,1)*qt(.975,z[3])*z[2],ci_level=95)
}
grid <- expand.grid(e=1:2,y=outcomes,stringsAsFactors=FALSE)
fits <- workers(seq_len(nrow(grid)),function(i) {
  e <- grid$e[i]; y <- grid$y[i]; key <- ids(e,y)
  d <- rows(dat[[e]],y)
  d$time <- (d$block-1)*34+d$trial-85.5
  timed <- mixed(d,y,"time",s=1)
  z <- list(n=nrow(d),without_time=base[[key]]$anchor$raw,with_time=timed)
  # A change of units for the nuisance slope preserves the fitted design.
  # Retain the centred fit and use the recode scaling for the logit fits.
  if(y %in% binary) {
    z$centred_trial_units <- timed
    z$time_sd <- sd(d$time)
    scaled <- d
    scaled$time <- as.numeric(scale(d$time))
    z$with_time <- mixed(scaled,y,"time",s=1)
  }
  if(y %in% binary) {
    z$gaussian <- mixed(d,y,"time",logit=FALSE,s=1)
    z$pql <- pql(d,y)
    discrepancy <- function(fit,ref) {
      fields <- c("estimate","se","df","statistic","p")
      target <- paste(key,"music",c("b","se","df","t","p"),sep="_")
      as.list(setNames(vapply(fields,function(k) fit[[k]],numeric(1))-
             vapply(target,function(k) ref[[k]]$value,numeric(1)),fields))
    }
    z$gaussian_minus_anchor <- discrepancy(z$gaussian,a)
    z$pql_minus_recode <- discrepancy(z$pql,b)
  }
  z
})
names(fits) <- ids(grid$e,grid$y)
agreement <- all(vapply(fits,function(z) {
  if(is.null(z$pql)) return(TRUE)
  all(abs(unlist(z$gaussian_minus_anchor))<c(1e-6,1e-6,.1,1e-4,1e-6)) &&
    all(abs(unlist(z$pql_minus_recode))<c(1e-6,1e-6,.1,1e-4,1e-6))
},logical(1)))
write_json(list(id="T2-01",status=if(agreement) "confirmed" else "unresolved",
  trigger="The independent reconstructions used different methods for binary outcomes.",
  question="Do estimator choices reproduce the divergence on the same timed design?",
  finding=if(agreement) "Changing the estimation method on the timed design reproduces the two binary reconstructions on their respective scales." else
    "The controlled refits leave differences from the independent reconstructions.",
  direction="Absent minus music",fits=fits),"results/tier2/T2-01.json",digits=NA,pretty=TRUE,auto_unbox=TRUE,null="null")

components <- function(d,i) {
  x <- cbind(1,d$X[i])
  m <- d$mood[i]; a <- d$arousal[i]; y <- d$rt[i]
  total <- fit_path(x,y)[2]
  am <- fit_path(x,m)[2]; aa <- fit_path(x,a)[2]
  da <- fit_path(cbind(x,m),a)
  mood <- fit_path(cbind(x,m),y); arousal <- fit_path(cbind(x,a),y)
  both <- fit_path(cbind(x,m,a),y)
  via <- c(am*both[3],da[2]*both[4],am*da[3]*both[4])
  direct <- c(mood[2],arousal[2],both[2])
  indirect <- c(am*mood[3],aa*arousal[3],sum(via))
  stopifnot(all(abs(direct+indirect-total)<1e-8))
  c(total=total,direct_mood=direct[1],indirect_mood=indirect[1],direct_arousal=direct[2],
    indirect_arousal=indirect[2],serial_direct=direct[3],via_mood=via[1],via_arousal=via[2],
    via_mood_arousal=via[3],serial_indirect=indirect[3])
}
parts <- list()
for(e in 1:2) {
  p <- dat[[e]]
  d <- p[p$probe & p$valid,]
  map <- index_map(d)
  seed <- 20260600L+e
  j <- draws(length(map),5000L,seed)
  full <- components(d,seq_len(nrow(d)))
  boot <- do.call(rbind,workers(seq_len(nrow(j)),function(k) components(d,indices(map,j[k,]))))
  mm <- base[[ids(e,"rt")]]$anchor
  parts[[paste0("e",e)]] <- list(rows=nrow(d),participants=length(unique(d$id)),seed=seed,
    all_go=effect(mm$estimate,unlist(mm$ci),-1),
    probes=by_name(names(full),function(k) limits(full[k],boot[,k])),
    opposing=as.list(setNames(full[c(2,4,6)]*full[c(3,5,10)]<0,c("mood","arousal","serial"))))
}
stopifnot(all(unlist(parts$e1$opposing)), !any(unlist(parts$e2$opposing)),
  all(vapply(parts,function(z) all(vapply(z$probes[c("direct_mood","direct_arousal","serial_direct")],
    function(x) prod(x$ci)<0,logical(1))),logical(1))))
write_json(list(id="T2-02",status="confirmed",
  trigger="Printed mood indirect effects exceed the mixed-model RT contrasts in magnitude.",
  question="How do direct and indirect components combine on the same probe rows?",
  finding="The direct and summed indirect point estimates oppose each other only in the first experiment, and every direct interval includes zero.",
  direction="Music minus absent, milliseconds",experiments=parts),
  "results/tier2/T2-02.json",auto_unbox=TRUE,pretty=TRUE,digits=NA,null="null")
