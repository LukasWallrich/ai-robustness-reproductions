order_fit <- function(o) {
  ans <- list(mean=term(lm(d~o),1),slope=term(lm(ab~x+o)))
  long <- data.frame(id=factor(rep(ids,4)),dv=c(processed),
    target=factor(rep(c("alc","nonalc"),each=2*length(ids))),
    presence=factor(rep(c("present","absent","present","absent"),each=length(ids))),
    order=factor(rep(o,4)))
  check <- function(between,est) {
    fit <- afex::aov_ez("id","dv",long,within=c("target","presence"),between=between,type=3)
    em <- emmeans::emmeans(fit,~target,weights="equal")
    test <- summary(emmeans::contrast(em,list(diff=c(-1,1))))
    f <- fit$anova_table["target","F"]
    stopifnot(abs(test$estimate-est$estimate)<1e-9,abs(f-test$t.ratio^2)<1e-7,
              abs(f-(est$estimate/est$se)^2)<1e-7)
    list(estimate=test$estimate,t=test$t.ratio,F=f)
  }
  ans$crosscheck <- list(unadjusted=check(NULL,average(d)),adjusted=check("order",ans$mean))
  ans
}
order_check <- function() {
  keys <- c("order_adjusted_mean","order_adjusted_slope")
  special <- !z$gid$pass && z$gid$unique_sets && length(z$gid$mat_key)==1 &&
    length(z$gid$workbook_key)==1 && z$gid$workbook_key %in% ids
  if(!z$orders$valid || !(special || z$gid$pass))
    return(failed(keys,"Block order or participant linkage failed.",id=z$gid,orders=z$orders))
  anchors <- list(mean=average(d),slope=slope(ab))
  o <- z$o[ids]
  assignments <- if(special) c(1,-1) else unname(o[z$gid$workbook_key])
  fits <- lapply(assignments,function(k) {
    o[z$gid$workbook_key] <- k
    all_o <- z$o
    all_o[ids] <- o
    flow <- table(order=ifelse(all_o==1,"forward","reverse"),retained=names(all_o) %in% ids)
    ft <- fisher.test(flow)
    list(model=order_fit(o),counts=as.data.frame.matrix(flow),fisher_p=ft$p.value,
      odds_ratio=unname(ft$estimate),odds_ci=as.numeric(ft$conf.int),
      target_by_order=term(lm(d~I(o/2))),audit_by_order=term(lm(ab~x*I(o/2)),4),
      forward=average(d[o==1]),reverse=average(d[o==-1]),assignment=k)
  })
  choose <- function(key) {
    a0 <- anchors[[key]]
    alternatives <- lapply(fits,function(f)f$model[[key]])
    grade <- function(b) {
      if(b$ci[1]>0) return(if(b$estimate>=a0$estimate/2) 4 else 3)
      if(b$ci[2]<a0$estimate/2) return(0)
      if(diff(b$ci)<=1.5*diff(a0$ci)) 2 else 1
    }
    j <- order(vapply(alternatives,grade,0),vapply(alternatives,function(b)b$estimate,0))[1]
    cell(a0,alternatives[[j]])
  }
  block <- if(z$gate$pass) with(subset(z$t,correct),as.numeric(tapply(rt,position,mean))) else NULL
  list(cells=setNames(lapply(names(anchors),choose),keys),
       diagnostics=list(id=z$gid,orders=z$orders,analyses=fits,correct_rt_by_position=block))
}
robust_check <- function() {
  frame <- data.frame(AB=ab,AUDIT_TOTAL=x)
  gates <- list()
  for(route in c("primary","F1","F2")) {
    fit <- mm(frame,route)
    gates[[route]] <- fit$gate
    if(fit$gate$pass) break
  }
  base <- lm(ab~x)
  inf <- data.frame(id=ids,hat=hatvalues(base),cook=cooks.distance(base),
                    dfbeta=dfbeta(base)[,2],dfbetas=dfbetas(base)[,2])
  idx <- fit$weights<.5
  down <- data.frame(id=ids[idx],audit=x[idx],ab=ab[idx],weight=fit$weights[idx])
  res <- if(fit$gate$pass) cell(term(base),interval(fit$b,fit$se,df.residual(base)),route,
    "The completed primary fit failed the convergence, warning or finite coefficient gate.") else
    unavailable("All completed MM fits failed their diagnostic gate.")
  list(seed=20200131,cells=list(mm_ks2014=res),diagnostics=list(gates=gates,
       leave_one_out_range=range(coef(base)[2]-inf$dfbeta),max_abs_dfbeta=max(abs(inf$dfbeta)),
       max_abs_dfbetas=max(abs(inf$dfbetas)),influence=inf,low_weights=down,
       spearman=cor(ab,x,method="spearman")))
}
restore_check <- function() {
  keys <- c("restored_mean","restored_slope")
  if(!verified$pass) return(failed(keys,"Raw scores could not be reconciled with the noted replacements.",
                                   verification=verified$checks))
  m <- verified$mapped
  change <- which(verified$changes,arr.ind=TRUE)
  nearest <- apply(m,2,winsor)
  rows <- unique(change[,1])
  delta <- bias(m)-bias(processed)
  contribution <- (x-mean(x))*delta/sum((x-mean(x))^2)
  b <- both(bias(processed))
  alt <- both(bias(m))
  stopifnot(abs(sum(contribution)-(alt$slope$estimate-b$slope$estimate))<1e-12)
  zz <- scale(raw[ids,])
  z_sheet <- as.matrix(a[paste0(fields,"_Z")])
  remove <- rowSums(abs(zz)>3)>=2
  wide <- cbind(zz,scale(a[c("ACQ_Total","DMQ_TOTAL","AUDIT_TOTAL")]))
  medians <- if(z$gate$pass) both(bias(collapse(trial_matrix(z$t,median)))) else
    unavailable("The trial decode failed.")
  list(cells=list(restored_mean=cell(b$mean,alt$mean),restored_slope=cell(b$slope,alt$slope)),
    diagnostics=list(verification=verified$checks,rounded=verified$rounded,stored=slope(ab),
      affected=data.frame(id=ids[change[,1]],cell=fields[change[,2]],processed=processed[change],
        restored=m[change],raw=raw[ids,][change],next_in_range=nearest[change],
        matches_next=close(processed[change],nearest[change])),
      contributions=data.frame(id=ids[rows],delta_d=delta[rows],delta_slope=contribution[rows]),
      max_abs_z_gap=max(abs(zz-z_sheet)),z_flag_disagreements=sum((abs(zz)>3)!=(abs(z_sheet)>3)),
      removed=as.list(ids[remove]),removed_count=sum(remove),wide_removed_count=sum(rowSums(abs(wide)>3)>=2),
      removal=both(bias(processed)[!remove],x[!remove]),median=medians,decode=z$gate,id=z$gid))
}
