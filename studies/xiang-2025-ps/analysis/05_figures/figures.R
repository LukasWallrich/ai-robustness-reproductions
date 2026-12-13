# All plotted quantities come from the saved checks.
dir.create("manuscript/figures", showWarnings=FALSE, recursive=TRUE)
read_check <- function(id) jsonlite::read_json(file.path("results/tier1",paste0(id,".json")),
                                             simplifyVector=TRUE)
colour_plot <- function(check) {
  pairs <- check$cells[c("exp2a_common","exp2b_common")]
  labels <- c("Majority colour","Minority colour","Common component","Colour preference")
  components <- c("anchor60","anchor","alternative","level")
  titles <- c("Probability judgements","Point predictions")
  data <- do.call(rbind,lapply(pairs,function(x)
    t(vapply(x[components],function(a) with(a$wilcoxon,c(estimate,ci)),numeric(3)))))
  ticks <- pretty(range(data),n=7)
  png("manuscript/figures/colour-components.png",width=7.1,height=4.45,
      units="in",res=300,pointsize=10,type="cairo")
  on.exit(dev.off())
  par(mar=c(3.8,10.5,.7,1),mgp=c(2.15,.45,0),tcl=-.18,las=1,
      xaxs="i",yaxs="i",family="sans",fg="grey25")
  plot.new()
  plot.window(range(ticks),c(.35,10.8))
  abline(v=ticks,col="grey90",lwd=.8)
  abline(v=0,col="grey35",lty=2)
  y <- c(9:6,4:1)
  idx <- rep(1:4,2)
  ink <- ifelse(idx==3,"black","grey32")
  for(i in seq_along(y)) {
    text(min(ticks)-1,y[i],labels[idx[i]],adj=1,xpd=NA,font=if(idx[i]==3) 2 else 1,
         cex=.93,col=ink[i])
  }
  text(min(ticks),c(10.1,5.1),titles,adj=0,font=2,cex=1.08)
  segments(data[,2],y,data[,3],y,col=ink,lwd=ifelse(idx==3,2.6,1.6))
  points(data[,1],y,pch=ifelse(idx==3,23,21),bg=ifelse(idx==3,"black","white"),
         col=ink,cex=1.13,lwd=1.35)
  axis(1,at=ticks,col="grey50",col.axis="grey20",cex.axis=.92)
  mtext("Hodges–Lehmann estimate (percentage points) and 95% CI",1,line=2.2,
        outer=FALSE,cex=.91)
}
colour_plot(read_check("T1-03"))

mapping_plot <- function(check) {
  cells <- check$cells
  keys <- names(cells)
  grid <- sub("^.*_k","",keys)
  levels <- unique(grid)
  levels[levels=="inf"] <- "∞"
  j <- match(grid,unique(grid))
  exp2 <- startsWith(keys,"exp2")
  y <- rev(seq_along(levels))[j]+ifelse(exp2,-.16,.16)
  z <- do.call(rbind,lapply(cells,function(x) with(x$alternative,c(bf10,mc_ci))))
  failed <- vapply(cells,function(x) x$evidence_status=="infeasible",logical(1))
  powers <- seq(0,ceiling(log10(max(z))))
  png("manuscript/figures/sampling-family.png",width=7.1,height=4.2,units="in",
      res=300,pointsize=10,type="cairo")
  on.exit(dev.off())
  par(mar=c(3.9,4.2,2.3,.9),mgp=c(2.25,.55,0),tcl=-.18,las=1,
      xaxs="i",yaxs="i",family="sans",fg="grey25")
  plot.new()
  plot.window(range(powers)+c(-.12,.12),c(.5,length(levels)+.5))
  abline(v=powers,col="grey88",lwd=.9)
  abline(h=seq_along(levels)[-1]-.5,col="grey91")
  ink <- ifelse(exp2,"black","grey35")
  segments(log10(z[,2]),y,log10(z[,3]),y,col=ink,lwd=2.4)
  symbols <- ifelse(failed,4,ifelse(exp2,17,21))
  points(log10(z[,1]),y,pch=symbols,bg="white",col=ink,cex=1.1,lwd=1.5)
  axis(1,at=powers,labels=as.expression(lapply(powers,function(i) bquote(10^.(i)))),cex.axis=.93)
  axis(2,at=rev(seq_along(levels)),labels=levels,tick=FALSE)
  mtext(expression(italic(k)),side=2,line=2.35,las=1)
  mtext("Bayes factor for a mismatch and 95% Monte Carlo interval (log scale)",1,line=2.48)
  legend("top",legend=c("Experiment 1","Experiment 2","Experiment 2, failed check"),
         pch=c(21,17,4),pt.bg="white",col=c("grey35","black","black"),
         pt.lwd=1.5,bty="n",horiz=TRUE,xpd=NA,inset=c(0,-.108),cex=.96)
}
mapping_plot(read_check("T1-01"))
