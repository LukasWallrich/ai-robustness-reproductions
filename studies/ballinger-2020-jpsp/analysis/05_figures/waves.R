# Full-resolution figure, based solely on the numeric T1-06 results.
r <- jsonlite::read_json("results/tier1/T1-06.json")
dir.create("manuscript/figures",recursive=TRUE,showWarnings=FALSE)
png("manuscript/figures/survey-trends.png",width=7.8,height=4.05,units="in",res=300,
    pointsize=10,bg="white")
level <- r$cells$support_linear$anchor$ci_level
par(oma=c(1.7,0,0,0),mfrow=c(1,2),mar=c(4.3,3.7,2.4,1.0),mgp=c(2.2,.6,0),tcl=-.2,las=1)
series <- lapply(r$reported,function(panel) {
  d <- do.call(rbind,lapply(panel$waves,as.data.frame))
  d$year <- as.numeric(names(panel$waves))
  d$radius <- with(d,qt((1+level/100)/2,n-1)*sd/sqrt(n))
  d
})
ylim <- range(unlist(lapply(series,function(d) c(d$mean-d$radius,d$mean+d$radius))))
for (id in c("support_linear","harm_linear")) {
  d <- series[[id]]
  plot(d$year,d$mean,type="n",ylim=ylim,xaxt="n",bty="l",xlab="Survey year",
       ylab="Mean (SD units)",main=if(id=="support_linear") "Support for preferential hiring" else
         "Perceived harm to Whites",cex.main=1.06)
  axis(1,at=d$year,labels=d$year,cex.axis=.86)
  abline(h=0,lty="dotted",col="grey65")
  segments(d$year,d$mean-d$radius,d$year,d$mean+d$radius)
  points(d$year,d$mean,pch=16,cex=.92)
  lines(d$year,d$mean,col="grey35")
}
mtext(sprintf("Bars show %g%% confidence intervals for each survey-wave mean.",level),
      side=1,outer=TRUE,adj=0,line=.2,cex=.85)
dev.off()
