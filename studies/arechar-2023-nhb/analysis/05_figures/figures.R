# Forest plots use saved estimates, intervals, and thresholds only.
country <- c(ar="Argentina",au="Australia",br="Brazil",cn="China",eg="Egypt",
             es="Spain", "in"="India",it="Italy",mx="Mexico",ng="Nigeria",
             pn="Philippines",ru="Russia",sa="Saudi Arabia",uk="United Kingdom",
             us="United States",za="South Africa")
ink <- "#181818"
grey <- "#5b5b5b"
output <- function(file,width,height) {
  dir.create("manuscript/figures",showWarnings=FALSE,recursive=TRUE)
  png(file.path("manuscript/figures",file),width=width,height=height,units="in",
      res=300,type="cairo",bg="white",pointsize=10)
  par(family="sans",fg=ink,col=ink,col.axis=grey,xaxs="i",yaxs="i",lend=1)
}
# A common coordinate system keeps rows and text aligned between panels.
forest <- function(panels,labels,reference,ticks,axis_title,note,pooled=FALSE) {
  n <- length(labels)
  count <- length(panels)
  y <- n:1
  par(mar=c(4.4,8.9,3.5,.8),mgp=c(1.7,.36,0),tcl=0)
  plot.new()
  plot.window(xlim=c(0,count),ylim=c(.45,n+.55))
  for (i in seq(2,n,2)) rect(-.04,y[i]-.5,count+.04,y[i]+.5,col="#f3f3f3",border=NA,xpd=NA)
  text(-.055,y,labels,adj=1,xpd=NA,cex=.91,font=if (pooled) c(2,rep(1,n-1)) else 1)
  if (pooled) segments(-.05,n-.5,count,n-.5,col="#aaaaaa",lwd=.8,xpd=NA)
  bounds <- range(unlist(lapply(panels,function(p) c(p$lo,p$hi))),ticks)
  for (i in seq_along(panels)) {
    p <- panels[[i]]
    stopifnot(nrow(p)==n,all(is.finite(p$lo)),all(p$lo<=p$b),all(p$b<=p$hi))
    xpos <- function(v) i-1+.066+.868*(v-bounds[1])/diff(bounds)
    ref <- reference[i]
    for (t in ticks) if (t!=ref)
      segments(xpos(t),.5,xpos(t),n+.5,col="#dddddd",lwd=.65)
    abline(v=xpos(ref),lty="33",lwd=1.05,col=grey)
    crossing <- p$lo<=ref & p$hi>=ref
    segments(xpos(p$lo),y,xpos(p$hi),y,lwd=1.4,col=ifelse(crossing,grey,ink))
    shape <- if (pooled) c(23,rep(21,n-1)) else rep(21,n)
    points(xpos(p$b),y,pch=shape,cex=ifelse(shape==23,1.13,.86),lwd=1.2,
           bg=ifelse(crossing,"white",ink),col=ink)
    text(i-.5,n+1.57,names(panels)[i],font=2,cex=1,xpd=NA)
    text(xpos(ticks),-.14,format(ticks,trim=TRUE,digits=2),cex=.84,col=grey,xpd=NA)
    if (i<count) abline(v=i,col="white",lwd=4)
  }
  mtext(axis_title,side=1,line=1.7,cex=.97)
  mtext(note,side=1,line=3,cex=.85,col=grey)
  invisible(dev.off())
}
traits <- function() {
  a <- jsonlite::fromJSON("results/tier1/T1-03.json")$cells
  titles <- c(pref_thinking="Preference for\nanalytic thinking",crt="Cognitive\nreflection",
              imp_accuracy="Importance of\naccuracy", evidence_cues="Evidence over\nparty cues",
              democracy="Value of\ndemocracy",ind_resp="Individual\nresponsibility")
  codes <- names(sort(country))
  panels <- lapply(names(titles),function(key) {
    cells <- a[paste(key,codes,sep="_")]
    collect <- function(r) data.frame(b=r$estimate,lo=r$ci[1],hi=r$ci[2])
    rbind(collect(cells[[1]]$anchor),do.call(rbind,lapply(cells,function(x) collect(x$alternative))))
  })
  names(panels) <- titles
  output("country-associations.png",11.7,6.3)
  forest(panels,c("Pooled",country[codes]),rep(0,length(panels)),c(-.05,0,.05,.10),
         "Change in truth discernment per standard deviation of the predictor",
         sprintf("Intervals are %g%% for individual responsibility by country and %g%% elsewhere. Open circles indicate intervals that include zero.",
                 a$ind_resp_ar$alternative$ci_level,a$crt_ar$alternative$ci_level),TRUE)
}
crowds <- function() {
  r <- jsonlite::fromJSON("results/tier1/T1-04.json")
  names(r$cells) <- sub("^k10_","",names(r$cells))
  codes <- names(sort(vapply(r$cells,function(x) x$exact$estimate,numeric(1)),decreasing=TRUE))
  panels <- lapply(list(r$cells,r$k15),function(s) {
    do.call(rbind,lapply(s[codes],function(x)
      data.frame(b=x$exact$estimate,lo=x$exact$ci[1],hi=x$exact$ci[2])))
  })
  names(panels) <- sprintf("%d ratings per headline\nThreshold %.2f",r$crowd_sizes,r$thresholds)
  output("crowd-accuracy.png",8.3,5.9)
  forest(panels,country[codes],r$thresholds,seq(.7,1,.05),
         sprintf("Expected area under the ROC curve with %g%% headline intervals",r$ci_level),
         "Open circles indicate intervals that include the threshold.")
}
traits()
crowds()
