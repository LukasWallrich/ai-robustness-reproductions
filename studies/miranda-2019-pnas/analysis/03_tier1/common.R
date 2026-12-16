source("analysis/03_tier1/inputs.R")
write_result <- function(x,path){
    tmp <- tempfile(tmpdir=cache)
    on.exit(unlink(tmp))
    jsonlite::write_json(x,tmp,pretty=TRUE,auto_unbox=TRUE,digits=NA,na="null",null="null")
    stopifnot(file.rename(tmp,path))
}
emit <- function(id,n,cells,...){
    digest <- strsplit(system2("sha256sum","protocol/checks.json",stdout=TRUE)," ")[[1]][1]
    result <- list(id=id,execution_status="complete",checks_sha256=digest,
        seed=if(id=="T1-07") 181821L else NULL,n_rows=n,cells=cells,...)
    write_result(result,file.path("results/tier1",paste0(id,".json")))
    message("Completed ",id)
}
cell <- function(anchor,alternative,...,failure=NULL) {
    if(!is.null(failure)) return(list(evidence_status="infeasible",cause="failed_diagnostics",
        reason=failure,gate=list(pass=FALSE),route="primary",anchor=anchor,alternative=alternative))
    list(evidence_status="eligible",route="primary",gate=list(pass=TRUE),
         anchor=anchor,alternative=alternative,...)
}
p_r <- function(r,df) if(abs(r)>=1) 0 else 2*pt(-abs(r)*sqrt(df/(1-r^2)),df)
rho <- function(x,y){
    n <- length(x)
    reason <- if(n<3) "too few observations" else if(!all(is.finite(c(x,y)))) "missing values" else
        if(!sd(x) || !sd(y)) "constant ranks" else NA_character_
    r <- if(is.na(reason)) cor(rank(x),rank(y)) else NA_real_
    list(n=n,estimate=r,p=if(is.finite(r)) p_r(r,n-2) else NA_real_,reason=reason)
}
close_fit <- function(a,b) abs(a-b)<=max(1e-10,1e-8*max(abs(a),abs(b)))
slope <- function(f){
    tab <- summary(f)$coef
    if(f$rank!=length(coef(f)) || df.residual(f)<=0 || !all(is.finite(tab)) || tab["S",2]<=0)
        return(list(valid=FALSE))
    ci <- as.numeric(confint(f,"S"))
    list(valid=TRUE,n=nobs(f),rank=f$rank,df=df.residual(f),estimate=unname(coef(f)["S"]),
         se=tab["S",2],ci=ci,ci_level=95,width=diff(ci),p=tab["S",4])
}
paired <- function(a,b,...){
    if(!a$valid || !b$valid) return(cell(a,b,failure="Nonestimable slope or invalid ordinary uncertainty"))
    cell(a,b,delta=b$estimate-a$estimate,half_anchor=abs(a$estimate)/2,...)
}
# Participant-level sources have no specimen class. Count them by study, then
# break down the expression denominator and overlap by study and material.
link <- function(d,src){
    raw <- src[,.(source=.N),by=site]
    src <- unique(src)
    src[,ambiguous:=.N>1,by=.(person,site)]
    joined <- merge(d,src[ambiguous==FALSE],by=c("person","site"))
    out <- joined[valid==TRUE]
    stopifnot(!anyDuplicated(out$person))
    src[,in_tcga:=paste(person,site) %in% paste(d$person,d$site)]
    list(d=out,flow=list(source=merge(raw,src[,.(distinct=.N,ambiguous=sum(ambiguous),
        valid=sum(valid & !ambiguous),unmatched=sum(!in_tcga),retained=sum(in_tcga & valid & !ambiguous)),by=site],by="site"),
        expression=d[,.(eligible=.N,unmatched=sum(!person %in% joined$person),
          ambiguous=sum(person %in% src[ambiguous==TRUE,person]),matched=sum(person %in% joined$person),
          retained=sum(person %in% out$person)),by=.(site,type)]))
}
