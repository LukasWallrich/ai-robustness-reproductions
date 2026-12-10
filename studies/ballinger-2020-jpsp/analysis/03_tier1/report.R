infeasible <- function(reason) list(evidence_status="infeasible",cause="failed_diagnostics",reason=reason)
cell_value <- function(anchor,alternative,routes,ok,reason="A completed model exhausted its registered diagnostic routes.") {
  route <- if("F-BRIDGE" %in% routes) "F-BRIDGE" else if("F1" %in% routes) "F1" else "primary"
  cell <- if(ok) list(evidence_status="eligible",gate=list(pass=TRUE)) else infeasible(reason)
  cell$route <- route
  if(route!="primary") cell$primary_gate <- list(fit_completed=TRUE,pass=FALSE,
    observed=if(route=="F-BRIDGE") "The range of the normal bridge repetitions exceeded the registered limit." else
      "The completed primary fit failed the registered sampler diagnostics.")
  cell$anchor <- anchor
  cell$alternative <- alternative
  cell
}
two_stage <- function(job) {
  lapply(setNames(job$outcomes,job$outcomes),function(y) {
    tab <- do.call(rbind,lapply(split(job$d,job$d$Study),function(d) {
      f <- lm(reformulate("x",y),d)
      data.frame(study=d$Study[1],n=nobs(f),estimate=coef(f)[2],se=coef(summary(f))[2,2])
    }))
    f <- metafor::rma(yi=estimate,sei=se,data=tab,method="REML",test="knha")
    list(estimate=as.numeric(coef(f)),ci=c(f$ci.lb,f$ci.ub),ci_level=95,
         tau=sqrt(f$tau2),studies=tab)
  })
}
eq <- function(draws,sign=1,margin=.179) {
  v <- interval(sign*draws)
  v$unfloored_ci <- v$ci
  v$ci <- pmax(-margin,v$ci)
  v$margin <- margin
  v
}
welch <- function(y,g,low,high) {
  a <- y[which(g==high & !is.na(y))]
  b <- y[which(g==low & !is.na(y))]
  if(min(length(a),length(b))<2L) return(list(status="unavailable",n_low=length(b),n_high=length(a)))
  t <- t.test(a,b)
  list(estimate=mean(a)-mean(b),ci=as.numeric(t$conf.int),ci_level=95,n_low=length(b),n_high=length(a))
}
timing_contrasts <- function(db) {
  d <- study_frame(db,"meta")
  ans <- lapply(split(d,d$Study),function(st) lapply(setNames(moderators[1:3],names(moderators)[1:3]),
                      function(y) welch(st[[y]],st$x,-.5,.5)))
  s7 <- study_frame(db,"7")
  a <- subset(s7,Counterbalance==2)
  ans$study7_counterbalance <- lapply(moderators[1:3],function(y) {
    if(!y %in% names(s7)) return(list(status="unavailable"))
    list(after=welch(a[[y]],a$x,-.5,.5),order=welch(db$files[["7"]][[y]],db$files[["7"]]$Counterbalance,1,2))
  })
  ans
}
selection_counts <- function(db) {
  lapply(db$files[c("5","6")],function(d) {
    count <- function(x) {
      counts <- table(x$Diversity)
      list(total=nrow(x),by_arm=data.frame(arm=as.numeric(names(counts)),n=as.vector(counts)))
    }
    list(all=count(d),race=count(subset(d,Race==8)),
         documented=count(subset(d,Race==8 & Master_Outlier==0)))
  })
}
public_fit <- function(z) {
  z$final$draws <- NULL
  z$source$draws <- NULL
  if(identical(z$final,z$source)) z$final <- list(same_as="source")
  z
}
report_check <- function(id,reg,paths,db,jobs,counts) {
  fits <- lapply(paths,readRDS)
  getfit <- function(ref) fits[[as.character(ref)]]
  bf <- function(ref) {
    f0 <- getfit(ref["null"])
    f1 <- getfit(ref["alt"])
    logbf <- f1$logml-f0$logml
    list(bf10=exp(logbf),log_bf10=logbf,
         evidence_status=if(is.finite(logbf)) "eligible" else "infeasible",
         mcmc_gate_pass=f0$final$gate$pass && f1$final$gate$pass,coefficients=f1$final$coefficients,
         fits=as.list(ref))
  }
  adjacent <- function(value,thresholds,null_claim=TRUE) {
    support <- (if(null_claim) -1 else 1)*value$log_bf10
    any(abs(support-log(unique(c(thresholds,1/min(thresholds)))))<=log(1.25))
  }
  bayes_cell <- function(g,thresholds=c(3,10),null_claim=TRUE) {
    a <- bf(g$anchor)
    b <- bf(g$alternative)
    a$threshold_adjacent <- adjacent(a,thresholds,null_claim)
    b$threshold_adjacent <- adjacent(b,thresholds,null_claim)
    z <- lapply(c(g$anchor,g$alternative),getfit)
    out <- cell_value(a,b,vapply(z,`[[`,"","route"),all(is.finite(c(a$log_bf10,b$log_bf10))))
    out$threshold_adjacent <- b$threshold_adjacent
    out
  }
  directional <- function(g,scale=1) {
    c <- bayes_cell(g)
    pick <- function(ref,scale) {
      f <- getfit(ref["alt"])
      v <- interval(f$final$draws[[1]]/scale)
      c(v,bf(ref)[c("bf10","fits")])
    }
    c$anchor <- pick(g$anchor,scale)
    c$alternative <- pick(g$alternative,1)
    c
  }
  cells <- other <- list()
  for (nm in names(reg)) {
    g <- reg[[nm]]
    if(id=="T1-01") {
      if(nm %in% c("s4_mval","meta_mval","meta_gdval")) {
        scale <- if(nm=="s4_mval") db$audit$study4$csv$ZMinorities_Valued[[db$audit$frame]]$sd else 1
        cells[[nm]] <- directional(g,scale)
        if(nm=="s4_mval") cells[[nm]]$raw_anchor <- interval(getfit(g$anchor["alt"])$final$draws[[1]])
      } else cells[[nm]] <- bayes_cell(g,if(grepl("incl|wval",nm)) 3 else c(3,10))
      cells[[nm]]$identity <- !any(vapply(unlist(db$audit$study4,recursive=FALSE),`[[`,FALSE,"failed"))
    }
    if(id=="T1-02") {
      cells[[nm]] <- bayes_cell(g,if(grepl("incl|wval",nm)) 3 else c(3,10))
      other[[nm]] <- lapply(g,function(ref) {
        f <- getfit(ref["alt"])
        z <- do.call(cbind,f$final$draws)
        if(is.null(z)) return(list(status="unavailable"))
        prior <- f$prior_scale
        den <- if(ncol(z)==1L) {
          k <- density(z[,1],from=min(0,min(z)),to=max(0,max(z)),n=4096)
          log(approx(k$x,k$y,0)$y)
        } else mvtnorm::dmvnorm(rep(0,ncol(z)),colMeans(z),cov(z),log=TRUE)
        log_sd01 <- den-sum(dnorm(0,sd=prior,log=TRUE))
        value <- bf(ref)
        value$savage_dickey_bf01 <- exp(log_sd01)
        value$log_method_gap <- log_sd01+value$log_bf10
        value$gap_flag <- abs(value$log_method_gap)>.5
        if(nm %in% c("s2_threat","s3_threat","s4_threat","s5_threat","s6_threat","meta_threat")) {
          value$posterior_all_positive <- mean(rowSums(z>0)==ncol(z))
          value$directional_bf10 <- value$bf10*16*value$posterior_all_positive
        }
        value
      })
    }
    if(id=="T1-03") {
      f <- getfit(g$source["alt"])
      orient <- if(grepl("incl|wval",nm)) -1 else 1
      study <- strsplit(nm,"_",fixed=TRUE)[[1]][1]
      margin <- if(study=="meta") .179 else study_margin[[study]]
      for(y in names(f$source$draws)) {
        x <- f$source$draws[[y]]
        tag <- if(grepl("threat",nm)) paste(study,names(threat)[threat==y],sep="_") else nm
        a <- interval(orient*x)
        a$contains_zero <- a$ci[1]<=0 && a$ci[2]>=0
        v <- eq(x,orient,margin)
        cell <- cell_value(a,v,f$source_route,f$source$gate$pass)
        if(study=="meta") {
          cells[[tag]] <- cell
          delivered <- getfit(g$delivered["alt"])
          other[[tag]] <- list(wide=eq(x,orient,.20),narrow=eq(x,orient,.10),
            delivered=eq(delivered$source$draws[[y]],orient,margin),source_fit=g$source[["alt"]],
            source_gate_pass=f$source$gate$pass,delivered_gate_pass=delivered$source$gate$pass)
        } else other[[tag]] <- cell
      }
    }
    if(id=="T1-04") {
      mixture <- function(base,component) {
        z <- lapply(component,function(k) bf(c(null=unname(base["null"]),alt=k)))
        values <- vapply(z,`[[`,0,"bf10")
        list(bf10=mean(values),component_bf10=values,components=z)
      }
      a <- bf(g$anchor)
      b <- mixture(g$anchor,g$components)
      keys <- c(g$anchor,g$components)
      cells[[nm]] <- cell_value(a,b,vapply(keys,function(k) getfit(k)$route,""),
                               all(vapply(keys,function(k) is.finite(getfit(k)$logml),FALSE)))
      cells[[nm]]$threshold_adjacent <- adjacent(list(log_bf10=log(b$bf10)),c(3,10))
      if(!is.null(g$delivered_components)) other[[nm]] <- list(anchor=bf(g$delivered_anchor),
                   mixture=mixture(g$delivered_anchor,g$delivered_components))
    }
    if(id=="T1-05") {
      alt <- getfit(g$alternative["alt"])
      two <- two_stage(jobs[[g$alternative["alt"]]])
      other[[nm]] <- list(two_stage=two,slope_sds=alt$final$slope_sds,
                          fixed_margin=lapply(alt$final$draws,eq))
      if(!is.null(g$delivered)) other[[nm]]$delivered <- bf(g$delivered)
      if(grepl("mval|gdval",nm)) {
        c <- directional(g)
        slope_f1_failed <- any(vapply(g$alternative,function(k)
          isFALSE(getfit(k)$gates$F1$pass),FALSE))
        if(slope_f1_failed) {
          anchor <- getfit(g$anchor["alt"])$source
          before <- interval(anchor$draws[[1]])
          before$fit <- g$anchor[["alt"]]
          before$mcmc_gate_pass <- anchor$gate$pass
          c <- cell_value(before,two[[1]],"primary",anchor$gate$pass)
          c$route <- "F2"
          c$primary_gate <- list(fit_completed=TRUE,pass=FALSE,
            observed="A random-slope fit failed the sampler diagnostics on the registered refit.")
        }
        cells[[nm]] <- c
      } else cells[[nm]] <- bayes_cell(g,if(grepl("incl|wval",nm)) 3 else c(3,10))
    }
    if(id=="T1-07") {
      cells[[nm]] <- bayes_cell(g,null_claim=!grepl("mcemc",nm))
      other[[nm]] <- list(race_only=bf(g$race))
    }
    if(id=="T1-08") {
      cells[[nm]] <- bayes_cell(g$threat)
      x <- jobs[[g$threat$anchor["alt"]]]$d$x
      cells[[nm]]$coding_gate <- list(delivered=sort(unique(x)),corrected=c(-.5,.5))
      cells[[nm]]$identity <- identical(sort(unique(x)),c(-.5,.5))
      other[[nm]] <- list(inclusion=lapply(g$incl,bf))
    }
    if(id=="T1-09") {
      cells[[nm]] <- bayes_cell(g,3)
      other[[nm]] <- list(narrowed=bf(g$narrowed),study_margin=eq(getfit(g$alternative["alt"])$final$draws[[1]],
                                                                   margin=.161))
    }
  }
  for(nm in names(cells)) {
    if(cells[[nm]]$evidence_status!="infeasible") next
    g <- reg[[nm]]
    if(id=="T1-03") {
      source_name <- if(nm %in% paste0("meta_",names(threat))) "meta_threat" else nm
      keys <- reg[[source_name]]$source
    } else if(id=="T1-04") {
      keys <- c(g$anchor,g$components)
    } else {
      if(id=="T1-08") g <- g$threat
      keys <- c(g$anchor,g$alternative)
    }
    if(identical(cells[[nm]]$route,"F2")) keys <- g$anchor["alt"]
    failed <- list()
    for(k in unique(unname(keys))) {
      f <- getfit(k)
      gate <- if(id=="T1-03") f$source$gate else f$final$gate
      if(!gate$pass) {
        failed[[k]] <- list(gate="G-MCMC",observed=gate)
      } else if(id!="T1-03" && !is.finite(f$logml)) {
        failed[[k]] <- list(gate="G-BRIDGE",observed=f$bridges)
      }
    }
    stopifnot(length(failed)>0L)
    gates <- unique(vapply(failed,`[[`,"","gate"))
    cells[[nm]]$failed_fits <- failed
    cells[[nm]]$reason <- if(identical(cells[[nm]]$route,"F2"))
      "The two-stage alternative completed. The reference coefficient used for the benchmark failed the sampler gate after the registered refit." else if(identical(gates,"G-MCMC"))
      "The listed fits failed the sampler diagnostic gate after the registered refit." else
      if(identical(gates,"G-BRIDGE")) "The listed fits failed the bridge stability gate after its registered alternatives." else
        "The listed fits exhausted their sampler or bridge diagnostic routes."
  }
  if(id=="T1-01") other$unit_gate <- db$audit
  if(id=="T1-03") other$pilot_study_margin <- list(study="6p",status="unavailable",reason="Table S3 gives no pilot-study margin.")
  if(id=="T1-03") other$ceilings <- lapply(setNames(c("4","5"),c("s4","s5")),function(st) {
    d <- study_frame(db,st)
    lapply(split(d,d$arm),function(x) lapply(x[c("Whites_Included","Whites_Valued","Minorities_Valued")],
      function(y) list(n=sum(!is.na(y)),n_at_max=sum(y==7,na.rm=TRUE),share_at_max=mean(y==7,na.rm=TRUE))))
  })
  if(id=="T1-04") other$timing <- timing_contrasts(db)
  if(id=="T1-07") {
    other$counts <- counts
    other$printed <- list(study5_total=327,study6_total=277,study5_cbmc=183,
                          study6_cbmc=159,study6_aim=167,study6_emc=160)
    pairs <- list(study5_cbmc=list(study="5",arms=c(1,2),printed=183),
                  study6_cbmc=list(study="6",arms=c(1,2),printed=159),
                  study6_aim=list(study="6",arms=c(2,3),printed=167),
                  study6_emc=list(study="6",arms=c(2,4),printed=160))
    other$pair_counts <- lapply(pairs,function(p) {
      stages <- lapply(counts[[p$study]],function(s) sum(s$by_arm$n[s$by_arm$arm %in% p$arms]))
      list(printed=p$printed,observed=stages,
           observed_minus_printed=lapply(stages,function(n) n-p$printed))
    })
    other$total_discrepancies <- list(study5=counts[["5"]]$documented$total-327,
                                     study6=counts[["6"]]$documented$total-277)
    d <- subset(db$files[["6"]],Race==8 & Master_Outlier==0)
    d$arm <- factor(d$Diversity,levels=1:4,labels=c("CB","MC","AIM","EMC"))
    model <- aov(Whites_Included~arm,d)
    contrasts <- emmeans::contrast(emmeans::emmeans(model,"arm"),"pairwise")
    other$inclusion <- as.data.frame(summary(contrasts,infer=c(TRUE,TRUE)))
  }
  write_run(id,"complete",cells,reported=other,fits=lapply(fits,public_fit))
}
