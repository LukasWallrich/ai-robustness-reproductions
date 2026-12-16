source("analysis/03_tier1/common.R")
library(survival)
tc <- readRDS(file.path(cache,"stem.rds"))
clinical <- book("TCGA-CDR-SupplementalTableS1.xlsx",sheet="TCGA-CDR",col_types="text")
os <- link(tc$d,clinical[,.(person=bcr_patient_barcode,site=type,age=as.numeric(age_at_initial_pathologic_diagnosis),
        OS=as.numeric(OS),days=as.numeric(OS.time))][,valid:=OS %in% 0:1 & is.finite(days) & days>=0])
os$flow$age <- os$d[,.(os=.N,complete=sum(is.finite(age)&age>0)),by=.(site,type)]
cox_data <- os$d[is.finite(age)&age>0]
cox_site <- function(s){
    d <- cox_data[site==s]
    warnings <- character()
    f <- withCallingHandlers(coxph(Surv(days,OS)~S+age+CPE,d,ties="efron",
                  control=coxph.control(iter.max=20),robust=FALSE,x=TRUE),
        warning=function(w){warnings <<- c(warnings,conditionMessage(w));invokeRestart("muffleWarning")})
    se <- sqrt(diag(vcov(f)))
    ok <- f$nevent>0 && all(is.finite(coef(f))) && all(is.finite(se)&se>0) && !length(warnings)
    b <- unname(coef(f)["S"])
    err <- unname(se["S"])
    ph <- cox.zph(f,transform="km")$table
    list(site=s,n=f$n,events=f$nevent,iterations=f$iter,warnings=I(warnings),valid=ok,
        estimate=b,se=err,ci=b+c(-1,1)*qnorm(.975)*err,p=2*pnorm(-abs(b/err)),
        ph=data.frame(term=rownames(ph),ph,row.names=NULL))
}
fits <- setNames(lapply(sites,cox_site),sites)
p <- vapply(fits,`[[`,0,"p")
b <- vapply(fits,`[[`,0,"estimate")
ok <- all(vapply(fits,`[[`,TRUE,"valid")) && all(is.finite(p))
q <- if(ok) p.adjust(p,"BH") else rep(NA_real_,length(p))
discoveries <- function(v) {
    pos <- sites[b>0 & v<.05]
    neg <- sites[b<0 & v<.05]
    list(adverse=length(pos),protective=length(neg),adverse_sites=I(pos),protective_sites=I(neg))
}
decision <- function(adverse) {
    if(!ok) return(cell(NULL,NULL,failure="Incomplete or invalid site Cox fits"))
    a <- discoveries(p)
    alt <- discoveries(q)
    read <- if(adverse) {if(alt$adverse>=11) "holds" else "weakened_uncertain"} else
        if(alt$protective==0) "holds" else "does_not_hold"
    cell(a,alt,reading=read)
}
emit("T1-05",nrow(cox_data),list(adverse_majority=decision(TRUE),zero_protective=decision(FALSE)),
     flow=os$flow,sites=fits,family=data.frame(site=sites,p=unname(p),q=unname(q),log_hr=unname(b)),
     ascending_p=sites[order(p)],ci_level=95)
saveRDS(os,file.path(cache,"os.rds"))
