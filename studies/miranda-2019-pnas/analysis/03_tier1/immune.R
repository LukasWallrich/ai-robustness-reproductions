source("analysis/03_tier1/common.R")
tc <- readRDS(file.path(cache,"tcga.rds"))
d <- tc$d
matched <- d[unit(IHC)]
profile <- function(rows,adjust=NULL){
    tab <- rbindlist(lapply(sites,function(s){
        x <- rows[site==s]
        n <- nrow(x)
        a <- rank(x$S)
        b <- rank(x$I)
        ok <- n>3 && sd(a)>0 && sd(b)>0
        if(ok && !is.null(adjust)){
            Z <- cbind(1,rank(x[[adjust]]))
            fit <- lm.fit(Z,cbind(a,b))
            a <- fit$residuals[,1]
            b <- fit$residuals[,2]
            ok <- fit$rank==2 && sd(a)>0 && sd(b)>0 &&
                qr(cbind(Z,rank(x$S)))$rank==3 && qr(cbind(Z,rank(x$I)))$rank==3
        }
        r <- if(ok) cor(a,b) else NA_real_
        data.table(site=s,n=n,r=r,sign=sign(r),p=if(ok) p_r(r,n-2-!is.null(adjust)) else NA_real_)
    }))
    tab[,q:=p.adjust(p,"BH",n=length(sites))]
    bound <- function(upper){
        q <- p.adjust(replace(tab$p,is.na(tab$p),as.numeric(!upper)),"BH")
        negative <- ifelse(is.na(tab$r),upper,tab$r<0)
        list(negative=sum(negative),discoveries=sum(q<.05 & negative))
    }
    list(n=nrow(rows),sites=tab,negative=sum(tab$r<0,na.rm=TRUE),
         discoveries=sum(tab$r<0 & tab$q<.05,na.rm=TRUE),failed=sum(is.na(tab$p)),
         lower=bound(FALSE),upper=bound(TRUE))
}
full <- profile(d)
before <- profile(matched)
ihc <- profile(matched,"IHC")
cpe <- profile(matched,"CPE")
read <- function(a,b){
    if(a$discoveries<11) "indeterminate" else if(b$discoveries>=11) "holds" else
        if(b$negative>=11) "weakened_uncertain" else "does_not_hold"
}
possible <- unique(c(read(before$lower,ihc$lower),read(before$upper,ihc$upper)))
delta <- data.table(site=sites,full_to_matched=before$sites$r-full$sites$r,
                    ihc=ihc$sites$r-before$sites$r,cpe=cpe$sites$r-before$sites$r)
emit("T1-01",nrow(matched),list(ihc_partial=cell(before,ihc,delta=delta,
     reading=if(length(possible)==1) possible else "indeterminate")),
     full=full,common=tc$info,cpe_comparator=cpe,
     full_to_matched=list(negative=before$negative-full$negative,discoveries=before$discoveries-full$discoveries))
