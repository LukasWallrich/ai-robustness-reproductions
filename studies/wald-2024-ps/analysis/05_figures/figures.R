# All estimates and uncertainty limits come from completed Tier 1 checks.
suppressPackageStartupMessages(library(ggplot2))
read_check <- function(id) {
  x <- jsonlite::read_json(file.path("results/tier1",paste0(id,".json")),simplifyVector=TRUE)
  stopifnot(x$execution_status=="complete",all(vapply(x$cells,function(z) z$gate$pass,logical(1))))
  x
}
row <- function(x) data.frame(estimate=x$estimate,lower=x$ci[1],upper=x$ci[2])
ink <- "#172936"
accent <- "#21666B"
base_theme <- theme_minimal(base_family="sans",base_size=11) +
  theme(panel.grid.minor=element_blank(),panel.grid.major.y=element_blank(),
        panel.grid.major.x=element_line(colour="#e0e4e5",linewidth=.28),
        axis.text=element_text(colour=ink),axis.title=element_text(colour=ink),
        axis.title.x=element_text(margin=margin(t=8)),axis.title.y=element_text(margin=margin(r=8)),
        strip.text=element_text(colour=ink,face="bold",size=10.5,margin=margin(b=7)),
        legend.position="bottom",legend.title=element_blank(),
        legend.text=element_text(colour=ink,size=10),
        plot.margin=margin(10,12,6,10))
save_figure <- function(g,name,width,height) {
  dir.create("manuscript/figures",showWarnings=FALSE,recursive=TRUE)
  png(file.path("manuscript/figures",paste0(name,".png")),width=width,height=height,
      units="in",res=300,type="cairo",bg="white")
  print(g)
  dev.off()
}
field <- function() {
  one <- read_check("T1-01")$cells
  two <- read_check("T1-02")$cells
  keys <- grep("^deriv_",names(one),value=TRUE)
  df <- do.call(rbind,lapply(seq_along(keys),function(i) {
    k <- keys[i]
    z <- rbind(row(one[[k]]$anchor),row(one[[k]]$alternative),
               row(two[[paste0(k,"_state_cr2")]]$alternative))
    z$year <- i
    z$spec <- factor(seq_len(nrow(z)),labels=c("Original model","Office-specific curves","State clustering"))
    z
  }))
  g <- ggplot(df,aes(x=estimate,y=year)) +
    facet_grid(.~spec) +
    geom_vline(xintercept=0,colour=ink,linewidth=.45,linetype="dashed") +
    geom_segment(aes(x=lower,xend=upper,yend=year),linewidth=.55,colour=accent) +
    geom_point(size=2,colour=ink) +
    scale_y_reverse(breaks=unique(df$year)) +
    scale_x_continuous(breaks=scales::breaks_width(.2),expand=expansion(mult=.055)) +
    labs(x="Difference in experience slopes, women minus men (cloglog scale)",
         y="Years of service") + base_theme + theme(panel.spacing.x=grid::unit(1.5,"lines"))
  save_figure(g,"experience-slopes",7.1,3.5)
}
mediation <- function() {
  seven <- read_check("T1-07")
  eight <- read_check("T1-08")
  series <- function(type) {
    pooled <- seven$history[[seven$cells$diff_norm$route]]$primary[[type]]
    full <- eight$factorial[[type]]
    z <- rbind(row(pooled$indirect1),row(full$imm_self),
               row(pooled$indirect2),row(full$imm_other),row(pooled$diff),row(full$imm_diff))
    z$measure <- factor(rep(c("Self-expectations","Colleagues’ expectations","Others minus self"),each=2),
                        levels=c("Others minus self","Colleagues’ expectations","Self-expectations"))
    z$contrast <- rep(c("Low-experience women\nversus everyone else",
                        "Low minus high experience\nin women versus men"),3)
    z$contrast <- factor(z$contrast,levels=unique(z$contrast))
    z$type <- if(type=="norm") "Normal bootstrap" else "Percentile bootstrap"
    z
  }
  z <- rbind(series("norm"),series("perc"))
  z$mid <- as.numeric(z$measure)+ifelse(z$type=="Normal bootstrap",.105,-.105)
  g <- ggplot(z,aes(x=estimate,y=mid,shape=type,linetype=type)) +
    facet_grid(.~contrast) +
    geom_vline(xintercept=0,colour="grey45",linewidth=.4) +
    geom_segment(aes(x=lower,xend=upper,yend=mid),colour=accent,linewidth=.6) +
    geom_point(size=2.1,colour=ink,fill="white") +
    scale_shape_manual(values=c(16,21)) +
    scale_linetype_manual(values=c("solid","22")) +
    scale_y_continuous(breaks=seq_along(levels(z$measure)),labels=levels(z$measure),
                       expand=expansion(add=.35)) +
    scale_x_continuous(labels=scales::label_number(scale=100,accuracy=1),breaks=scales::breaks_width(.1)) +
    labs(x="Indirect effect on choosing to run (percentage points)",y=NULL) +
    base_theme + theme(panel.spacing.x=grid::unit(1.6,"lines"))
  save_figure(g,"indirect-effects",7.2,3.55)
}
field()
mediation()
