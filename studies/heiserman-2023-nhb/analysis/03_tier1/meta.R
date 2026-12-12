source("analysis/01_anchor/workbook.R")

# The released log sheet uses single-letter columns and relative references.
# Resolve shared formulas in both directions, then verify each operation of
# mini_meta against the sheet before using that translation on worker data.
verify_graph <- function(path) {
  stopifnot(readxl::excel_sheets(path)[2] == "tokens and ln_numbersearches")
  con <- unz(path,"xl/worksheets/sheet2.xml","rb")
  on.exit(close(con))
  xml <- paste(readLines(con,warn=FALSE),collapse="")
  nodes <- regmatches(xml,gregexpr('<c r="[A-Z]+[0-9]+"[^>]*><f[ >][^<]*',xml))[[1]]
  refs <- sub('^<c r="([^"]+)".*','\\1',nodes)
  eq <- setNames(sub('.*>','',nodes),refs)
  si <- sub('.* si="([0-9]+)".*','\\1',nodes)
  col <- function(z) match(substr(z,1,1),LETTERS)
  row <- function(z) as.integer(substring(z,2))
  for (j in which(eq=="")) {
    base <- which(si==si[j] & eq!="")[1]
    f <- unname(eq[base])
    pos <- gregexpr("[A-Z][0-9]+",f)
    old <- regmatches(f,pos)[[1]]
    regmatches(f,pos) <- list(paste0(LETTERS[col(old)+col(refs[j])-col(refs[base])],
                                      row(old)+row(refs[j])-row(refs[base])))
    eq[j] <- f
  }
  checks <- logical()
  verify <- function(cols, i, pattern) {
    keys <- paste0(cols,i)
    checks <<- c(checks,eq[keys] == gsub("@",i,pattern))
  }
  for (start in c(4,20,36)) {
    for (i in start + 0:4) {
      verify(LETTERS[8:19],i,c("D@^2","G@^2","B@-1","E@-1","H@*J@","I@*K@",
        "L@+M@","(B@+E@)-2","N@/O@","SQRT(P@)","C@-F@","R@/Q@"))
      verify(c("B",LETTERS[5:15]),i+7,c(paste0("S",i),"C@+D@","C@*D@","2*E@",
        "B@^2","E@/F@","H@/G@","I@+J@","SQRT(K@)","L@^2","1/M@","B@*N@"))
    }
    verify(LETTERS[16:22],start+7,c(paste0("SUM(O@:O",start+11,")"),
      paste0("SUM(N@:N",start+11,")"),"P@/Q@","SQRT(1/Q@)","R@/S@",
      "R@-1.96*(S@)","R@+1.96*(S@)"))
  }
  list(verified=isTRUE(all(checks)), formulas=length(checks),
       unmatched=as.list(names(checks)[is.na(checks) | !checks]))
}
meta_audit <- function(a) {
  path <- "data/raw/upstream/41562_2023_1703_MOESM4_ESM.xlsx"
  graph <- verify_graph(path)
  stored <- setNames(lapply(c(4,20,36), function(i)
    workbook_contrast(path,"tokens and ln_numbersearches",i,5,7)),names(pairs_m))
  err <- max(vapply(stored,function(x) x$cache_max_abs_difference,numeric(1)))
  real <- subset(a,study>=3)
  log_err <- max(abs(real$ln_numbersearches-real$logged))
  list(stored=stored, graph=graph, max_cache_error=err, max_log_error=log_err,
       M1=graph$verified && err <= 1e-6, M2=isTRUE(log_err <= 1e-5))
}
valid_counts <- function(a) {
  all(with(a, ifelse(study<=2,raw>=0 & raw<=10,raw>=1 & raw<=30))) &&
    all(table(factor(a$study,1:5),factor(a$cond,1:3))>=2) &&
    all(tapply(a$logged,list(a$study,a$cond),sd)>0)
}
meta_fit <- function(a) {
  # rebuild_meta uses the original sample flag internally.
  a$sample <- 1
  rebuild_meta(a)
}
meta_summary <- function(m) {
  p <- m$pooled
  c(wald(p$d,p$se,critical=1.96),list(variance=p$se^2,
    by_study=data.frame(study=seq_len(nrow(m$inputs)),m$inputs,m$by_study)))
}
kh <- function(y,w,mu,V) {
  df <- length(y)-1
  Q <- sum(w*(y-mu)^2)
  v <- Q/(df*sum(w))
  list(truncated=wald(mu,sqrt(max(v,V)),df), untruncated=wald(mu,sqrt(v),df),Q=Q)
}
small_k <- function(m,gates) {
  y <- m$by_study$d
  w <- m$by_study$weight
  v <- m$by_study$se^2
  mu <- m$pooled$d
  gates$independent_studies <- length(y)==5 && all(w>0) && abs(mu-weighted.mean(y,w))<=1e-8
  h <- kh(y,w,mu,m$pooled$se^2)
  ee <- metafor::rma.uni(yi=y,vi=v,method="EE",test="z")
  re <- metafor::rma.uni(yi=y,vi=v,method="REML",test="knha")
  pred <- predict(re)
  check <- suppressWarnings(metafor::rma.uni(yi=y,vi=v,method="EE",test="adhoc"))
  delta <- max(abs(c(check$se,check$ci.lb,check$ci.ub)-c(h$truncated$se,h$truncated$ci)))
  out <- cell(meta_summary(m),h$truncated,gates)
  out$reported <- list(EE=wald(drop(ee$b),ee$se),
    REML=c(wald(drop(re$b),re$se,re$k-re$p),list(tau2=re$tau2,I2=re$I2,Q=re$QE,
      prediction_interval=c(pred$pi.lb,pred$pi.ub))),
    Q=h$Q,untruncated=h$untruncated, real_effort=meta_summary(mini_meta(m$inputs[3:5,])),
    weighting_inseparable=abs(drop(ee$b)-mu)>.02,adhoc_max_error=delta,
    adhoc_warning=delta>1e-8)
  out$reported$real_effort$by_study$study <- 3:5
  out
}
superiority <- function(a,id,m,gates) {
  pair <- pairs_m[[id]]
  per <- do.call(rbind,lapply(1:5,function(s) {
    x <- a$raw[a$study==s & a$cond==pair[2]]
    y <- a$raw[a$study==s & a$cond==pair[1]]
    placement <- (1+sign(outer(x,y,"-")))/2
    data.frame(study=s,A=mean(placement),v=var(rowMeans(placement))/length(x)+
                 var(colMeans(placement))/length(y))
  }))
  map <- function(d) pnorm(-d/sqrt(2))-.5
  anchor <- list(estimate=map(m$pooled$d),ci=map(c(m$pooled$ci_hi,m$pooled$ci_lo)),
                 ci_level=95,original=meta_summary(m))
  gates$placement_variance <- all(is.finite(per$v) & per$v>0)
  if (!gates$placement_variance) return(cell(anchor,NULL,gates))
  w <- 1/per$v
  A <- weighted.mean(per$A,w)
  V <- 1/sum(w)
  out <- cell(anchor,wald(A-.5,sqrt(V)),gates)
  tfit <- kh(per$A-.5,w,A-.5,V)$truncated
  out$reported <- list(by_study=per, A=A, A_ci=out$alternative$ci+.5,
    A_kh=list(estimate=A,ci=tfit$ci+.5,df=tfit$df,p_against_half=tfit$p),
    d_equivalent_reference_minus_focal=sqrt(2)*qnorm(A))
  out
}
exclusions <- function(d) {
  lapply(1:5,function(s) {
    z <- subset(d,study==s)
    tab <- table(factor(z$sample,0:1),factor(z$cond,1:3))
    group <- lapply(1:3,function(j) {
      g <- z[which(z$cond==j),]
      valid <- is.finite(g$logged)
      retained <- g$logged[valid & g$sample==1]
      added <- g$logged[valid & g$sample==0]
      list(cond=j,released=nrow(g),assigned=nrow(g),flagged=sum(g$sample==1),
        excluded=sum(g$sample==0),exclusion_rate=mean(g$sample==0),
        observed=sum(valid),missing_outcome=sum(!valid),used_before=length(retained),
        used_after=sum(valid),mean_retained=mean(retained),mean_excluded=mean(added),
        mean_after=mean(g$logged[valid]),change=if(length(added))
          length(added)/sum(valid)*(mean(added)-mean(retained)) else 0)
    })
    ordered <- function(field) all(diff(vapply(group,function(x) x[[field]],numeric(1)))<0)
    list(study=s,released=nrow(z),unassigned=sum(is.na(z$cond)),flagged=sum(z$sample==1),
         arms=group,fisher_p=fisher.test(tab)$p.value,
         strict_before=ordered("mean_retained"),strict_after=ordered("mean_after"))
  })
}
meta_check <- function(id,d,a,audit) {
  gates <- c(audit[c("M1","M2")],list(M3=valid_counts(a)))
  all_rows <- subset(d,cond %in% 1:3 & is.finite(logged))
  if (id=="T1-03") gates$M3_restored <- valid_counts(all_rows)
  if (!all(unlist(gates))) return(list(cells=by_name(names(pairs_m),function(k)
    cell(NULL,NULL,gates,if(!gates$M1) "unavailable_inputs" else "insufficient_data")),audit=audit))
  fits <- meta_fit(a)
  if (id=="T1-03") restored <- meta_fit(all_rows)
  cells <- by_name(names(fits),function(k) switch(id,
    "T1-01"=small_k(fits[[k]],gates),
    "T1-03"=cell(meta_summary(fits[[k]]),meta_summary(restored[[k]]),gates),
    "T1-07"=superiority(a,k,fits[[k]],gates)))
  out <- list(cells=cells,n_rows=nrow(a),row_flow=flow(a))
  if (id=="T1-01") {
    audit$input_differences <- by_name(names(fits),function(k) list(
      summaries=fits[[k]]$inputs-audit$stored[[k]]$inputs,
      weighting_counts=fits[[k]]$weight_n-audit$stored[[k]]$weight_n))
    out$audit <- audit
  }
  if (id=="T1-03") {
    out$n_restored <- nrow(all_rows)
    out$exclusions <- exclusions(d)
  }
  out
}
