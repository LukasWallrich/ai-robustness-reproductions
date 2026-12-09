# Compare estimates on the common scale of women per municipality. All plotted
# endpoints and the interval level come directly from the saved checks.
read_check <- function(n) jsonlite::read_json(sprintf("results/tier1/T1-%02d.json",n), simplifyVector=TRUE)
ids <- c(1,1,3,4,6,8)
sides <- c("anchor",rep("alternative",5))
labels <- c("Original specification","Cluster by assignment group","Province-by-year effects",
            "Matched-pair-by-year effects","Poisson, mapped to counts","Continue pre-reform trend")
checks <- lapply(ids,read_check)
keys <- grep("^lf_[0-9]+$",names(checks[[1]]$cells),value=TRUE)
panels <- lapply(keys, function(key) {
    do.call(rbind,lapply(seq_along(checks),function(i) {
        z <- checks[[i]]$cells[[key]][[sides[i]]]
        c(b=z$estimate,lo=z$ci[1],hi=z$ci[2],level=z$ci_level)
    }))
})
limits <- range(unlist(lapply(panels,function(x) x[,c("lo","hi")])),0)
ticks <- pretty(limits,n=5)
levels <- unique(unlist(lapply(panels,function(x) x[,"level"])))
stopifnot(length(levels)==1)
dir.create("manuscript/figures",recursive=TRUE,showWarnings=FALSE)
png("manuscript/figures/labour_force.png",width=9.1,height=4.3,units="in",res=300,type="cairo",pointsize=11)
layout(matrix(1:3,nrow=1),widths=c(1.28,1,1))
par(oma=c(3.7,.25,2.7,.45),family="sans",xaxs="i",yaxs="i")
pos <- rev(seq_along(labels))
par(mar=c(0,0,1,0))
plot.new()
plot.window(c(0,1),c(.5,length(labels)+.5))
text(.02,pos,labels,adj=0,cex=.93)
for (i in seq_along(panels)) {
    z <- panels[[i]]
    par(mar=c(0,.5,1,.7))
    plot.new()
    plot.window(range(ticks),c(.5,length(labels)+.5))
    abline(v=ticks,col="grey90",lwd=.7)
    abline(v=0,col="grey45",lty=2)
    segments(z[,"lo"],pos,z[,"hi"],pos,lwd=2,col="grey28")
    points(z[,"b"],pos,pch=c(21,rep(19,5)),bg="white",cex=.85)
    axis(1,at=ticks,cex.axis=.83,tck=-.018,mgp=c(1,.4,0),lwd=0,lwd.ticks=.75)
    mtext(sub("^lf_","",keys[i]),side=3,line=.1,font=2,cex=1.05)
}
mtext("Estimated change in the female labour force",3,outer=TRUE,adj=.01,line=.65,font=2,cex=1.25)
mtext(sprintf("Women per municipality, with %g%% confidence intervals",levels),1,outer=TRUE,line=2.15,cex=.98)
invisible(dev.off())

