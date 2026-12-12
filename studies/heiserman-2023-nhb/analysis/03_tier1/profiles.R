rating_fields <- function(s) {
  if (s==2) paste0("s2_tokens_",seq(0,10,2)) else
    paste0(c("muchlower","lower","same","higher","muchhigher"),"_score")
}
increments <- function(x) x[,-1,drop=FALSE]-x[,-ncol(x),drop=FALSE]
profiles_check <- function(d,a,scaled,std) {
  d$complete <- FALSE
  d$endpoint <- d$interior <- NA_real_
  accounting <- lapply(2:5,function(s) {
    z <- subset(d,study==s)
    x <- as.matrix(z[rating_fields(s)])
    n <- ncol(x)
    endpoint <- (x[,n]-x[,1])/(n-1)
    interior <- (x[,n-1]-x[,2])/(n-3)
    complete <- complete.cases(x)
    d$complete[z$row_id] <<- complete
    d$endpoint[z$row_id] <<- endpoint
    d$interior[z$row_id] <<- interior
    average <- rowMeans(increments(x))
    fit <- lm(z_slope~Mraw,z,subset=K)
    arms <- lapply(1:3,function(j) {
      i <- z$cond==j
      b <- i & complete
      list(cond=j,released=sum(i),analytic=sum(i & z$sample==1),in_K=sum(i & z$K),
           missing_by_item=as.list(colSums(is.na(x[i,,drop=FALSE]))),
           profiles_missing=sum(i & !complete),endpoints=sum(i & is.finite(endpoint)),
           complete=sum(b),bridge=sum(b & z$K),
           raw_alias=agreement(z$slope[i],z$performance_slope[i]),
           z_alias=agreement(z$z_slope[i],z$z_performance_slope[i]),
           average_vs_endpoint=agreement(average[b],endpoint[b]),
           average_vs_stored=agreement(average[b],z$Mraw[b]),
           analytic_average_vs_stored=agreement(average[b & z$sample==1],z$Mraw[b & z$sample==1]))
    })
    list(study=s,arms=arms,scaling=list(intercept=coef(fit)[1],factor=coef(fit)[2],
         max_abs_residual=max(abs(resid(fit))),above_tolerance=sum(abs(resid(fit))>1e-5)))
  })
  unusual <- subset(d,study>=3 & abs(Mraw)>25,
                    select=c(row_id,study,cond,sample,Mraw,z_slope,complete,K))
  b <- subset(scaled,K & d$complete[row_id])
  b$endpoint <- d$endpoint[b$row_id]
  b$interior <- d$interior[b$row_id]
  gates <- list(represented=all(table(factor(b$study,2:5),factor(b$cond,1:3))>0),
                positive_sd=all(tapply(b$endpoint,b$study,sd)>0 & tapply(b$interior,b$study,sd)>0))
  out <- list(n_rows=nrow(b),row_flow=flow(b),accounting=accounting,out_of_range=unusual,
              shipped_all=khb(subset(a,K))$report,
              shipped_bridge=khb(subset(a,row_id %in% b$row_id))$report)
  ids <- paste0(arms,"_interior")
  if (!all(unlist(gates))) {
    out$cells <- by_name(ids,function(id) cell(NULL,NULL,gates,"insufficient_data"))
    return(out)
  }
  fit <- function(x) {
    b$M <- standardise(x,b,std$rule)
    khb(b)$report
  }
  out$full_range <- fit(b$endpoint)
  out$interior <- fit(b$interior)
  gates$K1 <- out$full_range$gates$K1 && out$interior$gates$K1
  gates$K2 <- out$full_range$gates$K2 && out$interior$gates$K2
  out$cells <- setNames(lapply(arms,function(j)
    cell(out$full_range$estimates[[j]]$I,out$interior$estimates[[j]]$I,gates)),ids)
  out$steps <- lapply(list(2,3,4,5,3:5),function(ss) {
    g <- subset(b,study %in% ss)
    fields <- rating_fields(ss[1])
    changes <- increments(as.matrix(g[fields]))
    list(studies=ss,n_rows=nrow(g),contrasts=lapply(seq_len(ncol(changes)),function(i)
      list(from=fields[i],to=fields[i+1],effects=ols(changes[,i],g$cond))))
  })
  out
}
