source("analysis/03_tier1/common.R")
library(survival)
os <- readRDS(file.path(cache,"os.rds"))
km <- os$d[,{
    f <- survfit(Surv(days,OS)~1)
    list(n=.N,events=sum(OS),last=max(days),med=f$time[which(f$surv<=.5)[1]],S=median(S))
},by=site][order(site)]
km[,tied_high:=rank(replace(med,is.na(med),Inf))]
anchor <- rho(km$S,km$tied_high)
# Each state has placed a prefix of time blocks and a subset of unknowns.
# Track the best suffix for each objective and follow its choices to the end.
witness <- function(km,direction){
    n <- nrow(km)
    times <- sort(unique(km$med))
    blocks <- lapply(times,function(t) which(km$med==t))
    u <- which(is.na(km$med))
    x <- as.integer(2*rank(km$S)-n-1)
    bits <- bitwShiftL(1L,seq_along(u)-1L)
    need <- findInterval(km$last[u],times)
    memo <- new.env(parent=emptyenv())
    solve_state <- function(i,mask,pos){
        key <- paste(i,mask)
        if(!is.null(memo[[key]])) return(memo[[key]]$score)
        if(pos==n) return(0)
        actions <- which(bitwAnd(mask,bits)==0 & i>=need)
        if(i<length(blocks)) actions <- c(0L,actions)
        best <- -Inf
        for(a in actions){
            members <- if(a==0) blocks[[i+1]] else u[a]
            k <- length(members)
            next_mask <- if(a==0) mask else bitwOr(mask,bits[a])
            value <- direction*sum(x[members])*(2L*pos+k-n)+solve_state(i+(a==0),next_mask,pos+k)
            if(value>best){
                best <- value
                memo[[key]] <- list(score=value,members=members,i=i+(a==0),mask=next_mask)
            }
        }
        best
    }
    objective <- direction*solve_state(0,0,0)
    rk <- numeric(n)
    i <- mask <- pos <- 0
    while(pos<n){
        step <- memo[[paste(i,mask)]]
        k <- length(step$members)
        rk[step$members] <- pos+(k+1)/2
        i <- step$i
        mask <- step$mask
        pos <- pos+k
    }
    test <- rho(km$S,rk)
    known <- which(!is.na(km$med))
    verified <- all(rank(rk)==rk) && all(rank(km$med[known])==rank(rk[known])) &&
        all(vapply(u,function(j) sum(rk==rk[j])==1 && all(rk[which(km$med<=km$last[j])]<rk[j]),TRUE)) &&
        abs(test$estimate-objective/sqrt(sum(x^2)*sum((2*rk-n-1)^2)))<1e-12
    c(test,list(verified=verified,objective=objective,order=data.table(site=km$site,rank=rk)[order(rank)]))
}
bounds <- function(){
    if(!setequal(km$site,sites) || all(is.na(km$med)) || !is.finite(anchor$estimate))
        return(cell(anchor,NULL,failure="Incomplete or constant site ranks"))
    lo <- witness(km,-1)
    hi <- witness(km,1)
    if(!lo$verified || !hi$verified) return(cell(anchor,NULL,failure="Inconsistent witness ranks"))
    cell(anchor,list(lower=lo,upper=hi),reading=if(hi$estimate>=0) "does_not_hold" else
        if(hi$p<.05) "holds" else "weakened_uncertain")
}
emit("T1-04",nrow(os$d),list(median_order_bounds=bounds()),flow=os$flow,curves=km,
     unreached=sum(is.na(km$med)))
