source("analysis/03_tier1/common.R")
source("analysis/03_tier1/core.R")
dir.create("results/tier2",recursive=TRUE,showWarnings=FALSE)
runs <- lapply(1:8,function(i) jsonlite::fromJSON(paste0("results/tier1/",id_for(i),".json")))
stopifnot(all(vapply(runs,function(x) x$execution_status=="complete",logical(1))))
anchor <- jsonlite::fromJSON("results/repro_anchor.json")
recode <- jsonlite::fromJSON("results/repro_recode.json")
ticket <- function(id,trigger,question,finding,confirmed,...) {
  obj <- list(id=id,status=if (confirmed) "confirmed" else "not_confirmed",
              trigger=trigger,question=question,finding=finding,...)
  write_result(obj,paste0("results/tier2/",id,".json"))
}
# T2-01. Vary one choice along each edge of the variance x estimator grid.
# Compute the same Q-based gamma interval as the translated metan routine.
gamma_interval <- function(m) {
  w <- 1/m$vi
  w1 <- sum(w)
  w2 <- sum(w^2)
  cdl <- w1-w2/w1
  df <- length(w)-1
  q <- m$QE
  t2 <- (q-df)/cdl
  v <- 2*df+4*t2*cdl+2*t2^2*(w2-2*sum(w^3)/w1+(w2/w1)^2)
  lim <- pmax(0,1-df/qgamma(c(.025,.975),shape=q^2/v,scale=v/q))
  if (q<df) lim[1] <- 0
  lim
}
variant <- function(b,se,method,heterogeneity=FALSE) {
  m <- metafor::rma(yi=b,sei=se,method=method,test="z")
  ans <- summary_meta(m)
  if (heterogeneity) {
    ans$gamma <- gamma_interval(m)
    ans$q_profile <- unname(confint(m)$random["I^2(%)",c("ci.lb","ci.ub")])/100
  }
  ans
}
recode_fit <- function(prefix) {
  get_value <- function(suffix) recode$values[[paste0(prefix,"_",suffix)]]$value
  ans <- list(estimate=get_value("b"),ci=c(get_value("ci_lo"),get_value("ci_hi")),
              statistic=get_value("z"),p=get_value("p"))
  if (startsWith(prefix,"p5_")) {
    ans$Q <- get_value("het_chi2")
    ans$Q_p <- get_value("het_p")
    ans$I2 <- get_value("i2")
    ans$q_profile <- c(get_value("i2_ci_lo"),get_value("i2_ci_hi"))
  }
  ans
}
individuals <- by_name(names(measures),function(key) {
  d <- anchor$diagnostics$fig3[[measures[[key]]]]$countries
  prefix <- paste0(if (key %in% c("pref_thinking","crt")) "p3_" else "p4_",key)
  list(DL=variant(d$b,d$se,"DL"),REML=variant(d$b,d$se,"REML"),recode=recode_fit(prefix))
})
interventions <- by_name(arms,function(key) {
  d <- runs[[2]]$cells[[paste0(key,"_delta")]]$countries
  grid <- by_name(c("original_se","delta_se"),function(col)
    by_name(c("DL","REML"),function(method) variant(d$R,d[[col]],method,TRUE)))
  ref <- anchor$diagnostics$fig5[[key]]
  check_equal(grid$original_se$DL$gamma,c(ref$i2_ci_lo,ref$i2_ci_hi))
  grid$recode <- recode_fit(paste0("p5_",key))
  grid
})
signed <- individuals$ind_resp$DL$statistic
check_equal(signed,anchor$values$p4_ind_resp_z$value)
# Read the quoted scalar from the locked flat target block.
lines <- readLines("intake/original_values.yaml")
start <- match("  p4_ind_resp_z:",lines)
end <- min(which(seq_along(lines)>start & grepl("^  [a-z]",lines)))
printed <- as.numeric(gsub("    value: |'", "", grep("^    value:",lines[start:end],value=TRUE)))
stopifnot(length(printed)==1)
stopifnot(is.finite(printed))
match_magnitude <- round(abs(signed),3)==printed
ticket("T2-01","Discrepant regression summaries and test sign.",
       "Can estimator, variance and display choices account for the differences?",
       "The unsigned test matches the print and the delta and REML combination closely tracks the independent intervention fits.",
       match_magnitude && all(vapply(interventions,function(x)
          abs(x$delta_se$REML$estimate-x$recode$estimate)<1e-7,logical(1))),
       individual=individuals,interventions=interventions,
       responsibility=list(signed=signed,unsigned=abs(signed),printed=printed,matches=match_magnitude))

# T2-02. Screening definitions on the very same file. Evaluate threshold
# selection on the anchor draws, avoiding Monte Carlo noise between rules.
raw <- read_input()
input <- prepare(raw)
flag <- !is.na(raw$pass_Attention1)
literal <- raw$pass_Screener1 %in% 1 & raw$pass_Screener2 %in% 1 & raw$no %in% 0
flow <- function(mask,ref) {
  out <- sum(!mask)
  none <- sum(mask & input$ratings==0)
  stopifnot(out==ref$values$p9_screened_out$value,none==ref$values$p10_no_ratings$value)
  list(screened_out=out,no_rating=none,raters=sum(mask & input$ratings>0),
       ratings=sum(input$ratings[mask]))
}
grid <- anchor$diagnostics$crowd$summary
thresholds <- lapply(13:15,function(required) {
  count <- tapply(grid$auc>=.9,grid$n,sum)
  first <- which(count>=required)[1]
  selected <- function(k) {
    d <- grid[grid$n==k,]
    r <- d[order(-d$auc)[required],]
    list(k=k,country=r$country,estimate=r$auc,mcse=r$mcse,
         conditional_mc_ci=r$auc+c(-1,1)*critical*r$mcse,meeting=sum(d$auc>=.9))
  }
  list(required=required,first=selected(first),published_grid=selected(15))
})
same <- !any((literal!=flag) & input$ratings>0)
ticket("T2-02","Different screening counts and crowd size for almost all.",
       "Do screening rules change the raters and does the recode rule recover its size on the anchor grid?",
       "The rules retain identical raters and the recode country requirement recovers its selected size on the anchor grid.",
       same && thresholds[[2]]$first$k==recode$values$p8_crowd_k_most$value,
       screening=list(anchor=flow(flag,anchor),recode=flow(literal,recode),same_raters=same,
                      literal_only=sum(literal & !flag),flag_only=sum(flag & !literal)),
       threshold=.9,thresholds=thresholds,recode_k=recode$values$p8_crowd_k_most$value)

# T2-03. Keep every other feature of the intervention models, including
# the translations of float storage and the two-way small-sample factors.
complete <- input$long[input$long$id %in% input$wide$id[input$wide$complete],]
fits <- statsby(complete,arm_formula)
groups <- split(complete,complete$country)
stopifnot(length(fits)==16,all(num(fits,function(f) f$n)==20*num(fits,function(f) f$participants)))
effects <- by_name(arms,function(arm) {
  term <- paste0("real:",arm)
  src <- runs[[2]]$cells[[paste0(arm,"_delta")]]
  m <- metan(fits,term,"real")
  stopifnot(all(m$countries$included))
  details <- by_name(names(groups),function(cc) {
    x <- design(groups[[cc]],arm_formula)
    ratio_details(x,scores(x,fits[[cc]]),fits[[cc]],term)
  })
  alt <- delta_cell(list(d=m$countries,meta=pool(m$countries$b,m$countries$se)),details)
  stopifnot(alt$evidence_status=="eligible")
  list(all=list(fixed=src$anchor,delta=src$alternative),
       complete=list(fixed=alt$anchor,delta=alt$alternative))
})
totals <- aggregate(cbind(screened,none,partial,complete,ratings)~arm,runs[[2]]$flow,sum)
totals$loss_before_first <- totals$none/totals$screened
totals$loss_before_completion <- (totals$none+totals$partial)/totals$screened
ticket("T2-03","Incomplete ratings and possible differential loss by arm.",
       "Do positive pooled intervention effects survive restricting to complete responders?",
       "Both pooled effects remain positive with intervals above zero among complete responders.",
       all(vapply(effects,function(a) min(a$complete$fixed$ci,a$complete$delta$ci)>0,logical(1))),
       flow=totals,effects=effects)
