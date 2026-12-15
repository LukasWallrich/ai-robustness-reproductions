source("analysis/03_tier1/common.R")
source("analysis/03_tier1/mm.R")
for(i in 6:8) write_result(i)
anchor <- fromJSON("results/tier1/T1-01.json",simplifyVector=FALSE)$jackknife
paired <- function(delta,s=1,alpha=.05) {
  n <- length(delta)
  se <- sd(delta)/sqrt(n)
  b <- mean(delta)
  c(effect(b,b+c(-1,1)*qt(1-alpha/2,n-1)*se,s,100*(1-alpha)),list(n=n,df=n-1,se=se,pass=se>0))
}
period_means <- function(d,v) tapply(v,list(d$ID,d$music),mean)
rt_info <- total <- discrete <- c6 <- c7 <- c8 <- list()
for(e in 1:2) {
  d <- read_exp(e)
  id <- paste0("e",e)
  ref <- d$rt[d$valid & !d$music]
  G <- exp(mean(log(ref))); H <- 1/mean(1/ref)
  counts <- with(d,table(music=music,go=go,probe=probe,band=factor(ifelse(is.na(rt),"blank",
    ifelse(rt<100,"below_floor",ifelse(rt<200,"near_floor",ifelse(rt<=5000,"retained_other","above_ceiling")))),
    levels=c("blank","below_floor","near_floor","retained_other","above_ceiling"))))
  long <- table(d$id[which(d$rt>5000)])
  rt_info[[id]] <- list(bands=as.data.frame(counts),above_ceiling_people=length(long),
    largest_share=max(long)/sum(long),geometric=G,harmonic=H,
    excluded_go=sum(d$go & !d$valid & !is.na(d$rt)),
    excluded_all=sum(d$rt<100 | d$rt>5000,na.rm=TRUE),
    by_condition=by_name(c("absent","music"),function(g) {
      a <- d[d$music==(g=="music") & !is.na(d$rt),]
      list(go_recorded=sum(a$go),go_at_least_500=mean(a$rt[a$go]>=500),no_go_recorded=sum(!a$go))
    }))
  variants <- c("cap5000","cut3000","cut2000","log","speed","allresp")
  fits <- workers(variants,function(v) {
    keep <- switch(v,cap5000=d$go & d$rt>=100,cut3000=d$valid & d$rt<=3000,
       cut2000=d$valid & d$rt<=2000,allresp=d$rt>=100 & d$rt<=5000,d$valid)
    a <- anchor[[ids(e,"rt")]]$anchor
    z <- d[which(keep),]
    if(!all(table(z$ID[z$go],z$period[z$go])>0)) return(cell(a,NULL,ok=FALSE,
      cause="insufficient_data",reason="A participant has a period with no retained go trial."))
    z$rt <- switch(v,cap5000=pmin(z$rt,5000),log=log(z$rt),speed=1000/z$rt,z$rt)
    b <- mixed(z,"rt",s=if(v=="speed") -1 else 1)
    if(b$pass && v %in% c("log","speed")) {
      transform <- if(v=="log") function(t) G*(1-exp(-t)) else function(t) H-1000/(1000/H+t)
      b <- list(estimate=transform(b$estimate),ci=transform(b$ci),ci_level=95,model=b,pass=TRUE)
    }
    cell(a,b,ok=a$pass && b$pass)
  })
  names(fits) <- ids(e,"rt",variants)
  c6 <- c(c6,fits)
  p <- d[d$probe,]
  shift <- function(mask) {
    tab <- period_means(p,as.numeric(p$ed==1 & mask))
    tab[,2]-tab[,1]
  }
  differences <- sapply(1:5,function(k) shift(p$arousal==k))
  discrete[[id]] <- as.numeric(colMeans(differences))
  total[[id]] <- paired(shift(p$arousal<=5),alpha=.005)
  stopifnot(abs(sum(discrete[[id]])-total[[id]]$estimate)<1e-12)
  for(k in 1:4) {
    b <- paired(shift(p$arousal<=k),alpha=.005)
    c7[[ids(e,paste0("ed_le",k))]] <- cell(anchor[[ids(e,"ed")]]$anchor,b,
      qualifier=anchor[[ids(e,"qualifier")]]$anchor,total=total[[id]],ok=b$pass && total[[id]]$pass,
      cause="insufficient_data",reason="The paired contrast has zero sample variance.")
  }
  first <- as.logical(tapply(d$first,d$ID,unique))
  for(y in outcomes) {
    r <- rows(d,y)
    z <- period_means(r,r[[y]])
    x <- z[first,2]; w <- z[!first,1]
    a <- anchor[[ids(e,y)]]$anchor
    s <- -mm_sign(y)
    cross <- paired(z[,2]-z[,1],s)
    ok <- length(x)>1 && length(w)>1 && var(x)>0 && var(w)>0
    b <- NULL
    if(ok) {
      tt <- t.test(x,w)
      b <- c(effect(mean(x)-mean(w),as.numeric(tt$conf.int),s),
             list(df=unname(tt$parameter),se=tt$stderr,music_first=length(x),absent_first=length(w)))
    }
    c8[[ids(e,"p1",y)]] <- cell(a,b,crossover=cross,
      same_sign=ok && b$estimate*cross$estimate>0,
      contains_crossover=ok && b$ci[1]<=cross$estimate && b$ci[2]>=cross$estimate,
      ok=ok,cause="insufficient_data",reason="A sequence lacks estimable variation.")
  }
}
write_result(6,c6,rt=rt_info,reported_exclusions=1084L,observed_exclusions=sum(sapply(rt_info,"[[","excluded_all")))
write_result(7,c7,total=total,disjoint_by_rating=discrete)
write_result(8,c8)
