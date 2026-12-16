source("analysis/03_tier1/ith_inputs.R")
flexible <- function(d){
    desc <- describe(d)
    knots <- d[,.(a=min(CPE),m=median(CPE),b=max(CPE)),by=site][order(site)]
    fail <- function(reason) cell(desc$adjusted,NULL, failure=reason)
    if(!all(knots$a<knots$m & knots$m<knots$b)) return(fail("Median purity is a boundary knot"))
    B <- do.call(cbind,lapply(seq_len(nrow(knots)),function(j){
        k <- knots[j]
        x <- d$CPE
        cubic <- with(k,pmax(x-a,0)^3-(b-a)/(b-m)*pmax(x-m,0)^3+(m-a)/(b-m)*pmax(x-b,0)^3)
        cbind(x,cubic)*(d$site==k$site)
    }))
    f <- lm(Y~S+site+B,d)
    alt <- slope(f)
    if(!alt$valid) return(fail("Purity basis or OLS model is not estimable"))
    nuisance <- model.matrix(~site+B,d)
    e <- lm.fit(nuisance,cbind(d$S,d$Y))$residuals
    fwl <- sum(e[,1]*e[,2])/sum(e[,1]^2)
    if(!close_fit(fwl,alt$estimate)) return(fail("Residualized slope disagrees with OLS"))
    paired(desc$adjusted,alt,knots=knots,fwl=fwl,absolute_error=abs(fwl-alt$estimate),context=desc)
}
expands <- caller("a,c","e,g","EXPANDS")
pan <- book("NIHMS958212-supplement-2.xlsx",col_types="text",na=c("NA",""))
th <- link(tc$d,pan[,.(person=`TCGA Participant Barcode`,site=`TCGA Study`,
              Y=as.numeric(`Intratumor Heterogeneity`))][,valid:=unit(Y)])
emit("T1-02",list(expands=nrow(expands$d),thorsson=nrow(th$d)),
     list(expands_slope=flexible(expands$d),thorsson_slope=flexible(th$d)),
     common=tc$info,expands=expands$flow,validation=expands$validation,thorsson=th$flow,
     thorsson_reported_sites=list(text=21L,caption=20L),
     membership_note="Text and caption site counts differ for Thorsson. All represented sites enter both levels.")
saveRDS(expands,file.path(cache,"expands.rds"))
