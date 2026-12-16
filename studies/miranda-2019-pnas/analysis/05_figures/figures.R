read_check <- function(name) jsonlite::read_json(file.path("results/tier1",paste0(name,".json")),simplifyVector=TRUE)
canvas <- function(name,width,height){
    png(file.path("manuscript/figures",name),width=width,height=height,units="in",
        res=300,pointsize=10,type="cairo",bg="white")
}
# Shared row positions within a figure. Labels occupy a dedicated left margin.
panel <- function(labels,x,ticks,title,caption,left){
    n <- length(labels)
    par(mar=c(4.1,left,3.6,.7),mgp=c(1.95,.55,0),tcl=-.25,las=1,
        family="sans",col.axis="grey20",col.lab="grey15",fg="grey20",xaxs="i",yaxs="i")
    plot.new()
    plot.window(xlim=extendrange(c(x,ticks),f=.025),ylim=c(.4,n+.6))
    rows <- seq_len(n)
    u <- par("usr")
    alt <- rows[rows%%2==0]
    rect(u[1],alt-.5,u[2],alt+.5,col="grey96",border=NA)
    abline(v=ticks,col="grey87",lwd=.7)
    abline(v=0,col="grey35",lty=2,lwd=1.2)
    axis(1,at=ticks,lwd=0,lwd.ticks=.8,cex.axis=.86)
    axis(2,at=rows,labels=labels,tick=FALSE,cex.axis=.87)
    mtext(title,3,line=1.85,adj=0,font=2,cex=1.08)
    mtext(caption,3,line=.48,adj=0,cex=.85,col="grey25")
    rows
}
a <- read_check("T1-01")$cells$ihc_partial
s <- read_check("T1-05")
canvas("site-associations.png",8.1,6.15)
par(mfrow=c(1,2),oma=c(1.8,.3,.2,.3))
site <- s$family$site[order(s$family$log_hr)]
before <- a$anchor$sites$r[match(site,a$anchor$sites$site)]
after <- a$alternative$sites$r[match(site,a$alternative$sites$site)]
y <- panel(site,c(before,after),pretty(c(before,after),5),"Immune enrichment",
           "Open before adjustment, filled after",4.2)
segments(before,y+.13,after,y-.13,lwd=1.8,col="grey55")
points(before,y+.13,pch=21,bg="white",cex=1)
points(after,y-.13,pch=16,cex=.83)
mtext("Spearman correlation with stemness",1,line=2.05,cex=.9)
hr <- vapply(s$sites[site],function(f) f$estimate,0)
ci <- vapply(s$sites[site],function(f) f$ci,numeric(2))
sig <- s$family$q[match(site,s$family$site)]<.05
y <- panel(site,ci,pretty(ci,5),"Overall survival",
           sprintf("Filled circle for BH discoveries (%d of %d)",sum(sig),length(site)),3.8)
segments(ci[1,],y,ci[2,],y,lwd=1.3)
points(hr,y,pch=21,bg=ifelse(sig,"grey10","white"),cex=.98)
mtext("Log hazard ratio per stemness SD",1,line=2.05,cex=.9)
mtext(sprintf("Immune ranks adjust for pathology purity. Cox models adjust for age and consensus purity (bars show %d%% Wald intervals).",s$ci_level),
      side=1,outer=TRUE,line=.65,cex=.8,col="grey25")
dev.off()

r <- read_check("T1-07")
b <- r$cells$erv_negative_breadth$alternative
d <- b$loci[order(b$loci$estimate,decreasing=TRUE),]
canvas("erv-slopes.png",6.6,7.7)
par(oma=c(.3,.5,.2,.4))
y <- panel(d$locus,c(d$lower,d$upper),pretty(c(d$lower,d$upper),6),
    "Endogenous retrovirus expression",
    sprintf("%d of %d slopes are negative. Simultaneous bounds range from %d to %d.",b$negative,b$m,b$L,b$U),6.8)
segments(d$lower,y,d$upper,y,lwd=1.3)
points(d$estimate,y,pch=21,cex=.94,bg=ifelse(d$upper<0,"grey10","white"))
mtext("Change in log-transformed expression per stemness SD",1,line=1.95,cex=.93)
mtext(sprintf("%d%% HC3 intervals with Bonferroni correction across all %d screened loci",b$simultaneous_level,b$M),
      1,line=3.0,cex=.79,col="grey25")
dev.off()
