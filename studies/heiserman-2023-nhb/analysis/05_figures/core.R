# Forest plot of the two core checks, drawn only from saved cell estimates.
read_check <- function(id) jsonlite::read_json(paste0("results/tier1/",id,".json"),simplifyVector=TRUE)$cells
effort <- read_check("T1-01")
mediation <- read_check("T1-02")
labels <- c(dis_ctrl="Disadvantaged − control",adv_ctrl="Advantaged − control",
            dis_adv="Disadvantaged − advantaged",dis_tnie="Disadvantaged − control",
            adv_tnie="Advantaged − control")
dir.create("manuscript/figures",showWarnings=FALSE)
png("manuscript/figures/core_intervals.png",width=8,height=5.9,units="in",res=300,
    type="cairo",pointsize=10,bg="white")
par(mar=rep(0,4),family="sans",xaxs="i",yaxs="i")
plot.new()
plot.window(xlim=c(0,100),ylim=c(0,100))
dark <- "#17232C"
grey <- "#545D64"
draw <- function(x1,x2,y,j,est) {
  colour <- c(grey,dark)[j]
  segments(x1,y,x2,y,lwd=c(1.35,2.1)[j],col=colour)
  points(est,y,pch=c(21,15)[j],col=colour,bg="white",cex=1.02,lwd=1.45)
}
fmt <- function(x) sub("-","−",sprintf("%.2f",x))
panel <- function(cells,top,title,models) {
  level <- cells[[1]]$alternative$ci_level
  text(1,top,title,font=2,adj=0,cex=1.13,col=dark)
  text(99,top,sprintf("Estimate [%g%% CI]",level),adj=1,font=2,col=dark,cex=.97)
  segments(1,top-3,99,top-3,col="#BBC1C6")
  yy <- top-10-11*(seq_along(cells)-1)
  limits <- range(unlist(lapply(cells,function(x) c(x$anchor$ci,x$alternative$ci))),0)
  ticks <- pretty(limits,n=4)
  axis_x <- function(x) 36+36*(x-min(ticks))/diff(range(ticks))
  for (t in ticks) {
    segments(axis_x(t),top-4,axis_x(t),min(yy)-4,col=if (t==0) grey else "#DFE3E5",
             lty=if (t==0) 2 else 1)
    text(axis_x(t),min(yy)-6.9,if (t==0) "0" else fmt(t),cex=.9,col=grey)
  }
  for (i in seq_along(cells)) {
    cell <- cells[[i]]
    stopifnot(cell$gate$pass)
    text(1,yy[i],labels[names(cells)[i]],adj=0,cex=.98,col=dark)
    for (j in 1:2) {
      e <- cell[[c("anchor","alternative")[j]]]
      y <- yy[i]+c(2,-2)[j]
      draw(axis_x(e$ci[1]),axis_x(e$ci[2]),y,j,axis_x(e$estimate))
      text(99,y,sprintf("%s  [%s, %s]",fmt(e$estimate),fmt(e$ci[1]),fmt(e$ci[2])),
           adj=1,cex=.94,col=c(grey,dark)[j],font=j)
    }
  }
  for (j in 1:2) {
    x <- c(1,47)[j]
    y <- min(yy)-12.6
    draw(x,x+4,y,j,x+2)
    text(x+5.6,y,models[j],adj=0,cex=.95,col=c(grey,dark)[j])
  }
}
panel(effort,96,"A    Pooled effort differences (Cohen’s d)",
      c("Workbook interval","Truncated Knapp–Hartung interval"))
panel(mediation[c("dis_tnie","adv_tnie")],43,"B    Indirect effects on standardised effort",
      c("Common mediator slope","Condition-specific mediator slopes"))
invisible(dev.off())
