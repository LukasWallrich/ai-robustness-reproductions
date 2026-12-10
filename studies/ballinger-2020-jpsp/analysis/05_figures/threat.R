r <- jsonlite::read_json("results/tier1/T1-03.json",simplifyVector=TRUE)
labels <- c(meta_bias="Greater bias expectations",meta_belong="Reduced belonging",
            meta_negaff="More negative affect",meta_perf="Lower performance expectations")
cells <- r$cells[names(labels)]
stopifnot(r$execution_status=="complete",all(vapply(cells,function(cell)
  identical(cell$evidence_status,"eligible"),FALSE)))
outcomes <- lapply(cells,`[[`,"alternative")
means <- vapply(outcomes,`[[`,0,"estimate")
limits <- t(vapply(outcomes,`[[`,numeric(2),"unfloored_ci"))
margin <- unique(vapply(outcomes,`[[`,0,"margin"))
level <- unique(vapply(outcomes,`[[`,0,"ci_level"))
stopifnot(length(margin)==1L,length(level)==1L)
dir.create("manuscript/figures",recursive=TRUE,showWarnings=FALSE)
png("manuscript/figures/pooled-threat.png",width=7.7,height=3.8,units="in",res=300,
    pointsize=10,bg="white")
par(mar=c(5.4,13.6,2.7,1.4),mgp=c(2.1,.6,0),tcl=-.2,las=1)
rows <- rev(seq_along(labels))
plot(range(limits,margin,0),range(rows)+c(-.46,.68),type="n",yaxt="n",yaxs="i",
     ylab="",xlab="Multicultural minus colorblind policy (SD units)",bty="n")
title("Pooled policy effects on identity threat",adj=0,line=1.1)
abline(v=0,col="grey70")
segments(margin,par("usr")[3],margin,max(rows)+.4,col="grey30",lty=2)
text(margin,max(rows)+.5,sprintf("Harm margin (%g)",margin),adj=c(0.5,0),cex=.87)
axis(2,at=rows,labels=labels,las=2,tick=FALSE,line=.1)
segments(limits[,1],rows,limits[,2],rows,lwd=1.4)
points(means,rows,pch=16,cex=1)
mtext(sprintf("Points show posterior means. Bars show %g%% equal-tailed credible intervals.",level),
      side=1,line=3.8,cex=.9)
invisible(dev.off())

