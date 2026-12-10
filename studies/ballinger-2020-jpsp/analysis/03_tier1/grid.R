# Each comparison names its null and alternative. Unmodified fits retain
# their identifier (and seed) when another registered comparison reuses them.
make_grid <- function(db) {
  jobs <- list()
  grid <- list()
  c1 <- c("s4_threat","s4_incl","s4_wval","s4_mval","meta_threat","meta_incl","meta_wval",
          "meta_mval","meta_gdval","mod_ethid","mod_ntb","mod_pol")
  c2 <- c("s2_threat","s3_threat","s4_threat","s5_threat","s6_threat","meta_threat",
          "s4_incl","s4_wval","s5_incl","s5_wval","meta_incl","meta_wval",
          "mod_ethid","mod_ntb","mod_pol","mod_cow","s5_aim_threat","meta_aim_threat")
  fit <- function(cell,h,basis="corrected",selection="script",scale=1,seed=NULL,
                  slope=FALSE,indicator=NULL,bad_code=FALSE,subset_concerns=FALSE) {
    parts <- strsplit(cell,"_",fixed=TRUE)[[1]]
    study <- if(parts[1] %in% c("mod","meta")) "meta" else substring(parts[1],2)
    outcome <- tail(parts,1)
    mod <- if(parts[1]=="mod") outcome else if(outcome=="status") "status"
    if(!is.null(mod)) outcome <- "threat"
    pair <- if("aim" %in% parts) "aim" else if("emc" %in% parts) "emc" else "cbmc"
    model <- switch(outcome,threat="IdentityThreat",incl="WhitesIncluded",wval="WhitesValued",
                    mval="MinoritiesValued",gdval="GDValued")
    if(study=="4" && outcome %in% names(single)) model <- c(incl="WI",wval="WDV",mval="MDV",gdval="GDV")[[outcome]]
    if(!study %in% c("2","3","4")) model <- paste0(model,"_",switch(pair,cbmc="CBMC",aim="MCAIM",emc="MCEMC"))
    if(!is.null(mod) && study=="meta") model <- paste0(model,"x",c(ethid="LEI",ntb="NTB",pol="Conservative",cow="CoworkerRace")[[mod]])
    if(is.null(seed)) seed <- script_seeds(study,model,h,study=="6" && pair=="aim",
                                           if(selection=="exclusions") "_Exclusions" else "")
    if(!study %in% c("4","meta") || pair=="aim" || identical(mod,"cow")) basis <- "delivered"
    if (h==0 && !slope && is.null(mod)) bad_code <- FALSE
    if (subset_concerns && study!="4") stop("Concern items occur only in Study 4")
    d <- study_frame(db,study,outcome,pair,selection,basis,mod,bad_code)
    if (subset_concerns) d <- subset(d,!is.na(concerns))
    ys <- if(outcome=="threat") unname(threat[seq_len(if(study=="6p") 3L else 4L)]) else
      if(outcome %in% names(single)) single[[outcome]] else if(outcome=="bias") threat[["bias"]] else "concerns"
    fs <- if(is.null(mod)) {if(h==1) "x" else character()} else
      if(h==1 && is.null(indicator)) c("x","m","x:m") else c("x","m")
    terms <- rep(list(fs),length(ys))
    if(!is.null(indicator)) terms[[indicator]] <- c("x","m","x:m")
    priors <- rep(1,length(ys))
    if(h==1) priors[if(is.null(indicator)) seq_along(ys) else indicator] <- scale
    group <- if(slope) "slope" else if(study=="meta") "intercept" else "none"
    # Only data used by this model are included in the checkpoint key.
    fields <- unique(c("Study","arm","x",if(!is.null(mod)) "m",ys))
    d <- d[complete.cases(d[,fields,drop=FALSE]),fields,drop=FALSE]
    d$Study <- as.character(d$Study)
    for(k in setdiff(names(d),c("Study","arm"))) d[[k]] <- as.numeric(d[[k]])
    rownames(d) <- NULL
    job <- list(d=d,outcomes=ys,fixed=terms,group=group,scale=priors,seed=seed)
    key <- paste0("fit_",digest::digest(job,algo="xxhash64"))
    if(is.null(jobs[[key]])) jobs[[key]] <<- job
    key
  }
  pairfit <- function(cell,...,seeds=list(NULL,NULL)) c(null=fit(cell,0,...,seed=seeds[[1]]),
                                                       alt=fit(cell,1,...,seed=seeds[[2]]))
  registered <- function(cell,basis="corrected") {
    i <- match(cell,c1)
    if(!any(vapply(unlist(db$audit$study4,recursive=FALSE),`[[`,FALSE,"failed"))) basis <- "delivered"
    if(!is.na(i) && basis=="corrected") pairfit(cell,seeds=20260100L+c(2L*i-1L,2L*i)) else
      pairfit(cell,basis=basis)
  }
  for(cell in c1) grid[["T1-01"]][[cell]] <- list(anchor=registered(cell,"delivered"),
                                                 alternative=registered(cell))
  for(i in seq_along(c2)) {
    cell <- c2[i]
    base <- registered(cell)
    sc <- if(startsWith(cell,"mod_")) .262 else .25
    narrowed <- function(width,seed,basis="corrected") c(null=unname(registered(cell,basis)["null"]),
                           alt=fit(cell,1,basis=basis,scale=width,seed=seed))
    g <- list(anchor=base,alternative=narrowed(.524,20260200L+i),
              stress=narrowed(sc,20260220L+i))
    if(cell %in% c1) g$delivered <- narrowed(.524,20260200L+i,"delivered")
    grid[["T1-02"]][[cell]] <- g
  }
  for(cell in c("meta_threat","meta_incl","meta_wval"))
    grid[["T1-03"]][[cell]] <- list(source=registered(cell)["alt"],delivered=registered(cell,"delivered")["alt"])
  for(st in names(study_margin)) {
    outcomes <- c("threat",if(st %in% c("s4","s5","s6","s7")) "incl",
                  if(st %in% c("s4","s5","s7")) "wval")
    for(out in outcomes) {
      cell <- paste(st,out,sep="_")
      grid[["T1-03"]][[cell]] <- list(source=registered(cell)["alt"])
    }
  }
  mods <- c("mod_ethid","mod_ntb","mod_pol","mod_cow","s4_status")
  for(i in seq_along(mods)) {
    cell <- mods[i]
    base <- if(cell=="s4_status") pairfit(cell,seeds=20260421:20260422) else registered(cell)
    mix <- function(basis) vapply(1:4,function(j)
      fit(cell,1,basis=basis,indicator=j,seed=20260400L+4L*(i-1L)+j),"")
    g <- list(anchor=base,components=mix("corrected"))
    if(cell!="mod_cow") {
      g$delivered_anchor <- if(cell=="s4_status") pairfit(cell,basis="delivered",
        seeds=c(script_seeds("4","IdentityThreat",2),script_seeds("4","IdentityThreat",3))) else registered(cell,"delivered")
      g$delivered_components <- mix("delivered")
    }
    grid[["T1-04"]][[cell]] <- g
  }
  for(i in seq_along(cells <- c("meta_threat","meta_incl","meta_wval","meta_mval","meta_gdval"))) {
    cell <- cells[i]
    seeds <- 20260500L+c(2*i-1L,2*i)
    g <- list(anchor=registered(cell),alternative=pairfit(cell,slope=TRUE,seeds=seeds))
    if(i==1) g$delivered <- pairfit(cell,basis="delivered",slope=TRUE,seeds=seeds)
    grid[["T1-05"]][[paste0(cell,"_rs")]] <- g
  }
  for(i in 1:3) {
    cell <- c("s5_threat","s6_threat","s6_emc_threat")[i]
    nm <- c("s5_cbmc_documented","s6_cbmc_documented","s6_mcemc_documented")[i]
    seed <- 20260700L+c(2*i-1L,2*i)
    grid[["T1-07"]][[nm]] <- list(anchor=registered(cell),
       alternative=pairfit(cell,selection="documented",seeds=seed),
       race=pairfit(cell,selection="race",seeds=seed+10L))
  }
  for(i in 1:3) {
    st <- c("s6","s6","s6p")[i]
    sel <- if(i==1L) "exclusions" else "script"
    nm <- c("s6_exclusions_aim","s6_all_aim","s6p_aim")[i]
    for(out in c("threat","incl")) {
      cell <- paste(st,"aim",out,sep="_")
      base <- pairfit(cell,selection=sel,bad_code=TRUE)
      alt <- c(null=unname(base["null"]),alt=fit(cell,1,selection=sel,
                    seed=20260800L+i+if(out=="incl") 10L else 0L))
      grid[["T1-08"]][[nm]][[out]] <- list(anchor=base,alternative=alt)
    }
  }
  grid[["T1-09"]] <- list(s4_identity_concerns=list(
    anchor=pairfit("s4_bias",subset_concerns=TRUE,seeds=20260903:20260904),
    alternative=pairfit("s4_concerns",subset_concerns=TRUE,seeds=20260901:20260902),
    narrowed=c(null=fit("s4_concerns",0,subset_concerns=TRUE,seed=20260901L),
               alt=fit("s4_concerns",1,subset_concerns=TRUE,scale=.524,seed=20260905L))))
  needed <- unique(unlist(grid,use.names=FALSE))
  jobs <- jobs[needed]
  source_only <- setdiff(unique(unlist(grid[["T1-03"]],use.names=FALSE)),
                         unique(unlist(grid[setdiff(names(grid),"T1-03")],use.names=FALSE)))
  for(k in source_only) attr(jobs[[k]],"source_only") <- TRUE
  list(jobs=jobs,grid=grid)
}
