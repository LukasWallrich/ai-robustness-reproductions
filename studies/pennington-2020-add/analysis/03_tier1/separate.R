partial_check <- function() {
  key <- "registered_partial_slope"
  acq <- sheet("ACQ_Raw")[ids,paste0("acq.",1:12)]
  dmq <- sheet("DMQ_Raw")[ids,paste0("dmq.",1:12)]
  gate <- list(complete=all(complete.cases(acq,dmq)),acq_range=range(acq),dmq_range=range(dmq),
    acq_sum=all(rowSums(acq)==a$ACQ_Total),dmq_sum=all(rowSums(dmq)==a$DMQ_TOTAL))
  if(!isTRUE(gate$complete && gate$acq_sum && gate$dmq_sum && all(as.matrix(acq) %in% 1:7) &&
             all(as.matrix(dmq) %in% 1:5)))
    return(failed(key,"Questionnaire range, linkage or total failed.",checks=gate))
  predictors <- data.frame(AUDIT_TOTAL=x,ACQ_mean=rowMeans(acq),DMQ_mean=rowMeans(dmq))
  fit <- lm(ab~.,predictors)
  if(fit$rank!=4 || !all(is.finite(coef(fit)))) return(failed(key,"Partial model is not identified."))
  f <- summary(fit)$fstatistic
  vif <- diag(solve(cor(predictors)))
  list(cells=list(registered_partial_slope=cell(slope(ab),term(fit))),
    diagnostics=list(checks=gate,rank=fit$rank,audit_beta=coef(fit)[2]*sd(x)/sd(ab),
      acq=term(fit,3),dmq=term(fit,4),f=as.list(f),p=pf(f[1],f[2],f[3],lower.tail=FALSE),
      r2=summary(fit)$r.squared,vif=as.list(vif)))
}
proportion_check <- function() {
  m <- cbind(a$Alc_Stimuli,a$NonAlc_Stimuli)
  if(any(!is.finite(m)|m<=0)) return(failed("log_ratio_beta","Nonpositive or nonfinite stimulus means."))
  overall <- rowMeans(m)
  speed <- scale(overall,scale=FALSE)
  log_ab <- log(m[,2])-log(m[,1])
  r <- cor.test(x,overall)
  beta <- function(y)term(lm(scale(y)~scale(x)))
  list(cells=list(log_ratio_beta=cell(beta(ab),beta(log_ab))),diagnostics=list(
    speed_adjusted=term(lm(ab~x+speed)),speed_correlation=list(estimate=unname(r$estimate),
    ci=as.numeric(r$conf.int)),present=slope(processed[,3]-processed[,1]),
    absent=slope(processed[,4]-processed[,2])))
}
accuracy_check <- function() {
  keys <- c("mean_floor64","slope_floor64","mean_nofloor","slope_nofloor")
  ok <- complete.cases(beverage_rt)
  inconsistent <- grepl("inconsistent",audit$Notes,ignore.case=TRUE)
  eligible <- audit$AUDIT_TOTAL>0 & !inconsistent
  retained <- v$ID %in% ids
  total <- rowSums(counts)
  minimum <- apply(counts,1,min)
  flow <- aggregate(list(n=rep(1,nrow(v))),list(retained=retained,correct=total,
    zero_audit=audit$AUDIT_TOTAL==0,inconsistent=inconsistent,complete=ok),sum)
  checks <- list(grid=all(counts %in% 0:16),note=sum(inconsistent)==1,processed=verified$pass,
    raw_complete=all(complete.cases(raw[ok,])),equal_weights=all(close(raw[ok,],collapse(beverage_rt[ok,]))),retained_complete=all(ok[retained]))
  if(!all(unlist(checks))) return(failed(keys,"Raw score or exclusion verification failed.",checks=checks))
  y <- bias(raw)
  scores <- audit$AUDIT_TOTAL
  base <- both(y[retained],scores[retained])
  expanded <- function(include) {
    keep <- include & ok
    missing <- include & !ok
    centred <- scores-mean(scores[include])
    list(fit=both(y[keep],scores[keep]),identity=all(keep==retained),n_eligible=sum(include),
      unscorable=data.frame(id=v$ID[missing],audit=scores[missing],weight=centred[missing]),
      tipping=list(mean_rule="sum of missing differences <= mean_rhs",mean_rhs=-sum(y[keep]),
        slope_rule="sum of weight times missing difference <= slope_rhs",
        slope_rhs=-sum(centred[keep]*y[keep]),audit_mean=mean(scores[include])))
  }
  literal <- eligible & total>=64
  per_cell <- eligible & minimum>=8
  floor64 <- expanded(literal)
  nofloor <- expanded(eligible)
  ac <- collapse(counts[retained,]/16)
  list(cells=list(mean_floor64=cell(base$mean,floor64$fit$mean),
                  slope_floor64=cell(base$slope,floor64$fit$slope),
                  mean_nofloor=cell(base$mean,nofloor$fit$mean),
                  slope_nofloor=cell(base$slope,nofloor$fit$slope)),
    diagnostics=list(checks=checks,raw_n=nrow(v),flow=flow,below_floor=sum(total<64),
      below_cell_floor=sum(minimum<8),literal_disagreements=sum(retained!=literal),
      per_cell_disagreements=sum(retained!=per_cell),per_cell_matches=all(per_cell==retained),
      baseline=base,floor64=floor64,nofloor=nofloor,
      accuracy_nonalc_minus_alc=list(overall=average(bias(ac)),present=average(ac[,3]-ac[,1]),
                                     absent=average(ac[,4]-ac[,2]))))
}
