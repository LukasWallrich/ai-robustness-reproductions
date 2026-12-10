threat <- c(bias="ZBECUT",belong="ZBelong_r",negaff="ZNegEmot",perf="ZGPE_r")
single <- c(incl="ZWhites_Included",wval="ZWhites_Valued",mval="ZMinorities_Valued",gdval="ZGD_Valued")
moderators <- c(ethid="ZLEI",ntb="ZNTB",pol="ZConservatism",cow="CoworkerRace.f",status="StatusThreat")
study_margin <- c(s2=.145,s3=.150,s4=.161,s5=.144,s6=.145,s7=.144)
zcols <- c(unname(threat),"ZPRS",unname(single),"ZGD_Acknowledged","ZLEI","ZNTB","ZConservatism")
unit <- function(x) {
  n <- sum(!is.na(x))
  m <- mean(x,na.rm=TRUE)
  s <- sd(x,na.rm=TRUE)
  list(n=n,mean=m,sd=s,pass=isTRUE(abs(m)<=1e-4 && abs(s-1)<=1e-4))
}
unit_audit <- function(d,raw,cols) setNames(lapply(cols,function(nm) {
  x <- d[[nm]]
  original <- raw[[substring(nm,2)]]
  stopifnot(length(x)==length(original))
  line <- lm(x~original)
  all <- unit(x)
  race <- unit(x[which(d$Race==8)])
  list(all=all,race=race,failed=!all$pass && !race$pass,
       intercept=unname(coef(line)[1]),slope=unname(coef(line)[2]),
       max_abs_residual=max(abs(resid(line))))
}),cols)
prepare_data <- function() {
  files <- list()
  for (k in c("2","3","4","5","6","6p","7")) {
    d <- if (k=="4") read.csv(Sys.glob("data/raw/*Study 4 *.csv")) else
      as.data.frame(haven::read_sav(Sys.glob(paste0("data/raw/*Study ",k," *.sav"))))
    d$Study <- k
    files[[k]] <- d
  }
  book <- Sys.glob("data/raw/*Aggregate Data.xlsx")
  sheets <- lapply(seq_len(7),function(i) as.data.frame(readxl::read_excel(book,sheet=i)))
  pool <- do.call(rbind,sheets)
  idx <- which(as.character(pool$Study)=="4")
  raw <- as.data.frame(readxl::read_excel(Sys.glob("data/raw/*Unstandardized.xlsx"),sheet=3))
  s4 <- files[["4"]]
  check <- list(csv=unit_audit(s4,s4,zcols),workbook=unit_audit(pool[idx,],raw,zcols))
  s5 <- sheets[[4]]
  frame_test <- lapply(s5[unname(threat)],function(x) list(all=unit(x),race=unit(x[which(s5$Race==8)])))
  frame <- if(all(vapply(frame_test,function(x) x$race$pass && !x$all$pass,FALSE))) "race" else "all"
  fix <- function(d,audit) {
    for (nm in names(audit)) if(audit[[nm]]$failed) {
      pars <- audit[[nm]][[frame]]
      d[[nm]] <- (d[[nm]]-pars$mean)/pars$sd
    }
    d
  }
  clean4 <- fix(s4,check$csv)
  cleanp <- pool
  cleanp[idx,] <- fix(pool[idx,],check$workbook)
  items <- paste0("Concerns_",1:3)
  stopifnot(all(items %in% names(clean4)),all(as.matrix(clean4[items]) %in% c(1:7,NA)))
  concerns <- rowMeans(clean4[items],na.rm=FALSE)
  stats <- unit(if(frame=="all") concerns else concerns[which(clean4$Race==8)])
  clean4$concerns <- (concerns-stats$mean)/stats$sd
  list(files=files,pool=pool,clean4=clean4,cleanp=cleanp,
       audit=list(study4=check,study5=frame_test,frame=frame))
}
study_frame <- function(db,study,outcome="threat",pair="cbmc",selection="script",basis="corrected",moderator=NULL,bad_code=FALSE) {
  grouped <- study=="meta"
  if(grouped) {
    d <- if(basis=="corrected") db$cleanp else db$pool
    d <- subset(d,Race==8)
    keep <- switch(outcome,incl=c("4","5","6","6p","7"),wval=c("4","5","6p","7"),
                   mval=c("4","5","6p","7"),unique(as.character(d$Study)))
    if(pair=="aim") keep <- intersect(keep,c("5","6","6p"))
    if(!is.null(moderator)) {
      if(moderator=="ethid") keep <- setdiff(keep,"6p")
      if(moderator=="ntb") keep <- setdiff(keep,c("3","6p"))
      if(moderator=="cow") keep <- c("2","3")
    }
    arms <- if(pair=="aim") c("MC","AIM") else c("CB","MC")
    d <- d[d$Study %in% keep & d$Diversity %in% arms,,drop=FALSE]
    d$x <- match(d$Diversity,arms)-1.5
    d$CoworkerRace.f <- match(d$CoworkerRace,c("White","Black"))-1.5
  } else {
    d <- if(study=="4" && basis=="corrected") db$clean4 else db$files[[study]]
    if (bad_code) d$script_level <- as.numeric(as.factor(d$Diversity))
    if(study=="3") d <- subset(d,MC2_Check==0 & MC3_Check==0 & MC4_Check==0 & Attention_1==0)
    if(study=="4" || selection %in% c("race","documented")) d <- subset(d,Race==8)
    if(selection %in% c("exclusions","documented")) d <- subset(d,Master_Outlier==0)
    arms <- if(study %in% c("2","3","4")) c(-.5,.5) else switch(pair,
      cbmc=1:2,aim=c(2,if(study=="5") 4 else 3),emc=c(2,4))
    d <- d[d$Diversity %in% arms,,drop=FALSE]
    d$x <- match(d$Diversity,arms)-1.5
    if(bad_code) {
      d$x <- d$script_level
      d$x[d$x==2] <- -.5
      d$x[d$x==4] <- .5
    }
  }
  d$arm <- ifelse(d$x==-.5,if(pair=="cbmc") "CB" else "MC",
                  switch(pair,cbmc="MC",aim="AIM",emc="EMC"))
  if(!is.null(moderator)) d$m <- as.numeric(d[[moderators[[moderator]]]])
  d
}
# Get the original model seed from the parsed code, including the locked
# replacement for author seeds that overflow an R integer.
script_seeds <- local({
  stored <- new.env(parent=emptyenv())
  function(study,model,hyp,supplement=FALSE,suffix="") {
    folder <- if(study=="meta") "Meta-Analysis" else paste("Study",study)
    src <- list.files(file.path("dossier/code_static/Data and Analysis Scripts",folder),full.names=TRUE)
    src <- src[grepl(if(supplement) "Supplemental Analysis Script" else paste(folder,"Analysis Script"),basename(src),fixed=TRUE)]
    stopifnot(length(src)==1L)
    if(is.null(stored[[src]])) {
      exprs <- parse(src)
      seeds <- list()
      for(e in exprs) if(is.call(e) && identical(e[[1]],as.name("<-")) &&
          is.call(e[[3]]) && identical(e[[3]][[1]],as.name("brm"))) {
        v <- e[[3]]$seed
        seeds[[as.character(e[[2]])]] <- if(v>.Machine$integer.max) 20261209L else as.integer(v)
      }
      stored[[src]] <- seeds
    }
    name <- paste0(model,"_H",hyp,"_Model",suffix)
    seed <- stored[[src]][[name]]
    if(is.null(seed)) stop("No script seed for ",folder," ",name)
    seed
  }
})
