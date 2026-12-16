source("analysis/03_tier1/common.R")
profile <- function(which_data,full,extra){
    focal <- genes[1:3]
    heat <- c(genes,extra)
    keep <- full[complete.cases(full[,c("S",focal),with=FALSE])]
    d <- if(which_data=="ccle") keep[status=="known"][,.SD[.N>10],by=site] else keep
    groups <- sort(unique(d$site))
    stopifnot(!anyNA(groups),length(groups)>0,which_data!="tcga" || identical(groups,sites))
    tab <- rbindlist(lapply(c("pooled",groups),function(s){
        x <- if(s=="pooled") d else d[site==s]
        rbindlist(lapply(heat,function(g){
            v <- rho(x$S,x[[g]])
            as.data.table(c(list(site=s,gene=g),v))
        }))
    }))
    tab[,q:=p.adjust(p,"BH",n=nrow(tab))]
    tab[,delta:=estimate-estimate[site=="pooled"],by=gene]
    cells <- lapply(focal,function(g){
        a <- tab[gene==g & site=="pooled"]
        b <- tab[gene==g & site!="pooled"]
        all_rows <- full[is.finite(S)&is.finite(get(g))]
        context <- rho(all_rows$S,all_rows[[g]])
        ok <- is.finite(b$estimate)
        if(!is.finite(a$estimate) || !any(ok)) return(cell(a,b,failure="No valid pooled or group rank test"))
        counts <- b[ok==TRUE,.(positive=sum(estimate>0),negative=sum(estimate<0),zero=sum(estimate==0),
                                positive_bh=sum(q<.05 & estimate>0),negative_bh=sum(q<.05 & estimate<0))]
        read <- "indeterminate"
        if(a$estimate>0 && all(ok)){
            if(all(b$estimate>0)) read <- if(counts$positive_bh>0) "holds" else "weakened_uncertain"
            if(all(b$estimate<=0) && counts$negative_bh>0) read <- "does_not_hold"
        }
        cell(as.list(a),list(groups=b,counts=counts,untestable=sum(!ok)),full=context,
             full_to_eligible=a$estimate-context$estimate,reading=read)
    })
    names(cells) <- paste(which_data,tolower(focal),sep="_")
    list(cells=cells,n=nrow(d),family=tab,flow=if(which_data=="tcga")
        full[,.(eligible=.N,retained=sum(sample %in% d$sample)),by=.(site,type)] else
        full[,.(eligible=.N,retained=sum(line %in% d$line)),by=.(status,site)])
}
c1 <- profile("ccle",readRDS(file.path(cache,"ccle.rds")),"BTLA")
c2 <- profile("tcga",readRDS(file.path(cache,"stem.rds"))$d,"CLEC4G")
emit("T1-08",list(ccle=c1$n,tcga=c2$n),c(c1$cells,c2$cells),
     ccle_family=c1$family,tcga_family=c2$family,ccle_flow=c1$flow,tcga_flow=c2$flow)
