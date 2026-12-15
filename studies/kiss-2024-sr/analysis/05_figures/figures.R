# Read saved estimates only. Each column has its own horizontal scale.
read_check <- function(i) jsonlite::fromJSON(sprintf("results/tier1/T1-%02d.json",i),simplifyVector=FALSE)
start <- function(file,height) {
  png(file.path("manuscript/figures",file),width=7.3,height=height,units="in",res=300,
      pointsize=10,type="cairo",bg="white")
  par(mar=rep(0,4),family="sans",xaxs="i",yaxs="i")
  plot.new()
  plot.window(xlim=c(0,1),ylim=c(0,1))
}
ink <- c("#666666","#111111","#333333","#555555")
shape <- c(21,16,17,22)
stroke <- c(1.2,1.65,1.3,1.2)
mark <- function(j,x,y) points(x,y,pch=shape[j],col=ink[j],cex=.93,bg="white",lwd=1.25)
key <- function(j,x,y,label) {
  segments(x,y,x+.042,y,col=ink[j],lwd=stroke[j])
  mark(j,x+.021,y)
  text(x+.052,y,label,adj=0,cex=.91)
}
panel <- function(entries,ys,left,right,bottom,top,step,scale_entries=entries) {
  rng <- range(0,unlist(lapply(scale_entries,function(row) lapply(row,function(a) a$ci))))
  ticks <- pretty(rng,4)
  ticks <- ticks[ticks>=rng[1]-.05*diff(rng) & ticks<=rng[2]+.05*diff(rng)]
  rng <- extendrange(c(rng,ticks),f=.06)
  pos <- function(x) left+diff(c(left,right))*(x-rng[1])/diff(rng)
  segments(pos(ticks),bottom,pos(ticks),top,col=ifelse(ticks==0,"#888888","#e0e0e0"),lwd=1)
  text(pos(ticks),bottom-.024,format(ticks,trim=TRUE),cex=.86,col="#333333")
  for(i in seq_along(entries)) for(j in seq_along(entries[[i]])) {
    a <- entries[[i]][[j]]
    y <- ys[i]+step*((length(entries[[i]])+1)/2-j)
    ci <- pos(unlist(a$ci))
    segments(ci[1],y,ci[2],y,col=ink[j],lwd=stroke[j])
    mark(j,pos(a$estimate),y)
  }
}
main <- function() {
  r <- read_check(1)
  start("music-effects.png",5.4)
  key(1,.065,.953,"Random intercepts")
  key(2,.365,.953,"Music slope by participant")
  key(3,.736,.953,"Jackknife interval")
  sets <- list(c("mw","tf","ed"),c("mood","arousal"),"rt")
  labels <- c(mw="Less mind-wandering",tf="More task-focus",ed="More distraction",
              mood="Higher mood",arousal="Higher alertness",rt="Faster responses")
  units <- c("Log odds","Rating points","Milliseconds")
  ys <- list(c(.786,.68,.574),c(.39,.284),.102)
  for(e in 1:2) {
    l <- c(.263,.642)[e]; h <- l+.322
    text((l+h)/2,.882,paste("Experiment",e),font=2,cex=1.11)
    for(g in seq_along(sets)) {
      y <- ys[[g]]
      if(e==1) {
        text(.018,y,labels[sets[[g]]],adj=0,cex=.91)
        text(.018,min(y)-.075,units[g],adj=0,font=3,col="#555555",cex=.85)
      }
      group_rows <- function(e) lapply(sets[[g]],function(k) {
        id <- paste0("e",e,"_",k)
        a <- r$cells[[id]]
        list(a$anchor,a$alternative,list(estimate=a$anchor$estimate,ci=r$jackknife[[id]]$summary$ci))
      })
      panel(group_rows(e),y,l,h,min(y)-.051,max(y)+.051,.03,c(group_rows(1),group_rows(2)))
    }
  }
  dev.off()
}
paths <- function() {
  pool <- read_check(3)$cells
  within <- read_check(4)$cells
  categories <- read_check(9)$cells
  start("indirect-effects.png",5.8)
  key(1,.05,.96,"Pooled, rows")
  key(2,.05,.913,"Pooled, participants")
  key(3,.48,.96,"Within-person, participants")
  key(4,.48,.913,"Rating categories, participants")
  ys <- c(.768,.647,.526,.352,.231,.110)
  for(e in 1:2) {
    y <- ys[(e-1)*3+1:3]
    text(.018,y[1]+.065,paste("Experiment",e),font=2,adj=0,cex=.95)
    text(.018,y,c("Mood","Alertness","Mood first"),adj=0,cex=.93)
  }
  segments(.018,.443,.983,.443,col="#cccccc")
  for(j in 1:3) {
    l <- c(.166,.451,.736)[j]; h <- l+.235
    text((l+h)/2,.839,c("Task-focus","Distraction","Faster RT")[j],font=2,cex=1.03)
    entries <- list()
    for(e in 1:2) for(m in c("mood","arousal","ser_ma")) {
      id <- paste0("e",e,"_",m,"_",c("mwtf","mwed","rt")[j])
      ans <- list(pool[[id]]$anchor,pool[[id]]$alternative,within[[id]]$alternative)
      if(m!="ser_ma") ans[[4]] <- categories[[id]]$alternative
      entries[[length(entries)+1]] <- ans
    }
    panel(entries,ys,l,h,.063,.814,.025)
    text((l+h)/2,.013,if(j==3) "Milliseconds" else "Log odds vs wandering",cex=.8,col="#444444")
  }
  dev.off()
}
main()
paths()
