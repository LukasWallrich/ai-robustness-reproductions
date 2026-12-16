source("analysis/04_tier2/common.R")
tab <- fread(list.files("data/raw","^CCLE.*gct.gz$",full.names=TRUE),skip=2)
x <- as.matrix(tab[,-(1:2)])
mu <- rowMeans(x)
idx <- which(!is.na(tab$Description)&nzchar(tab$Description))
idx <- idx[order(-mu[idx],idx)]
idx <- idx[!duplicated(tab$Description[idx])]
x <- x[idx,]
rownames(x) <- tab$Description[idx]
rm(tab)
gc()
sets <- list(S=signature(),F=jsonlite::read_json("results/tier1/T1-06.json",simplifyVector=TRUE)$inputs$ifn_symbols)
ev <- x[startsWith(rownames(x),"ERV"),]
evaluate <- function(i){
    sc <- score(x[i,],sets)
    d <- data.table(line=colnames(x),S=z(sc["S",]),F=z(sc["F",]),site=sub("^[^_]+_","",colnames(x)))
    elig <- d[,.SD[.N>10],by=site]
    non <- elig[site!="HAEMATOPOIETIC_AND_LYMPHOID_TISSUE"]
    fits <- list(tissue=lm(F~S+site,elig),nonheme=lm(F~S+site,non))
    tbl <- rbindlist(lapply(rownames(ev),function(g){
        y <- log2(1+ev[g,])
        a <- slope(lm(y~S,d))
        b <- slope(lm(y~S+site,d))
        if(!a$valid || !b$valid) return(NULL)
        data.table(gene=g,median=median(ev[g,]),estimate=a$estimate,lower=a$ci[1],upper=a$ci[2],p=a$p,
            adjusted=b$estimate,adjusted_lower=b$ci[1],adjusted_upper=b$ci[2],adjusted_p=b$p)
    }))
    counts <- rbindlist(lapply(c(0,1),function(t){
        z <- tbl[median>t]
        neg <- z$estimate<0 & p.adjust(z$p,"BH")<.05
        data.table(threshold=t,expressed=nrow(z),negative=sum(neg),
            retained=sum(neg & z$adjusted<0 & p.adjust(z$adjusted_p,"BH")<.05))
    }))
    y <- log2(1+ev["ERVK3-1",])
    fits$ervk3 <- lm(y~S,d)
    fits$ervk3_adjusted <- lm(y~S+site,d)
    list(report=list(models=lapply(fits,slope),ervs=tbl,discovery_counts=counts),
         data=elig,fits=fits,ids=list(elig$line,non$line,d$line,d$line))
}
a <- evaluate(order(idx))
b <- evaluate(seq_along(idx))
stopifnot(identical(a$ids,b$ids))
ticket("T2-03","confirmed","Discrepant CCLE IFN and ERV statistics",
       "Do feature order and the expression threshold account for differences?",
       "Feature order changes the estimated associations and the expression threshold changes the ERV discovery count.",
       source_order=a$report,decreasing_mean=b$report,
       rho=rank_pair(a$data$S,a$data$F,b$data$S,b$data$F),
       changes=Map(change,a$fits,b$fits,a$ids))
