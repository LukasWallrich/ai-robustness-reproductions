suppressPackageStartupMessages(library(jsonlite))
checks <- fromJSON("protocol/checks.json", simplifyVector=FALSE)$checks
digest <- strsplit(system("sha256sum protocol/checks.json", intern=TRUE), " ")[[1]][1]
outcomes <- c("mw","tf","ed","rt","mood","arousal")
binary <- outcomes[1:3]
ids <- function(e, ...) paste(paste0("e", e), ..., sep="_")
by_name <- function(x, f) setNames(lapply(x, f), x)
workers <- function(x, f) {
  a <- parallel::mclapply(x, f, mc.cores=4L, mc.set.seed=FALSE)
  stopifnot(!any(vapply(a, function(b) is.null(b) || inherits(b,"try-error"), logical(1))))
  a
}
read_exp <- function(e, raw=NULL) {
  real <- is.null(raw)
  if(real) raw <- readxl::read_excel(sprintf("data/raw/Experiment %d/Raw data.xlsx",e),
    sheet="raw data", col_types=c("numeric","numeric","logical",rep("numeric",5),"logical","logical"))
  d <- as.data.frame(raw)
  stopifnot(identical(tolower(trimws(names(d))), c("id","reaction time",c("no-go trial","no_go")[e],
    c("thought probe","thought_response")[e],"arousal","mood","trial number","block number",
    "music-present","presentation order")))
  names(d) <- c("id","rt","nogo","state","arousal","mood","trial","block","music","first")
  d$probe <- !is.na(d$state)
  d$go <- is.na(d$nogo)
  d$rt <- 1000*d$rt
  d$valid <- d$go & !is.na(d$rt) & d$rt>=100 & d$rt<=5000
  d$X <- as.numeric(d$music)
  d$absent <- 1-d$X
  d$absent_c <- d$absent-.5
  d$period <- 1+(d$music!=d$first)
  d$period_c <- d$period-1.5
  d$order <- factor(d$first)
  d$ID <- factor(d$id)
  d$person <- as.integer(d$ID)
  for (i in 1:3) d[[binary[i]]] <- as.numeric(d$state==i)
  d$group <- relevel(factor(d$state),"2")
  b <- interaction(d$ID,d$music,d$block)
  stopifnot(!anyNA(d[c("id","music","block","trial","first")]), nlevels(d$ID)==c(106,77)[e],
    !anyDuplicated(d[c("id","music","block","trial")]), all(d$trial %in% 1:34), all(d$block %in% 1:5),
    all(table(b)==34), all(d$go | d$nogo), all(tapply(!d$go,b,sum)==3),
    all(tapply(d$probe,b,sum)==6), all(d$probe==!is.na(d$mood)), all(d$probe==!is.na(d$arousal)),
    all(d$state[d$probe] %in% 1:4), all(d$mood[d$probe] %in% 1:5), all(d$arousal[d$probe] %in% 1:5),
    all(vapply(split(d,d$ID), function(a) length(unique(a$first))==1 &&
      all(a$period==rep(1:2,each=170)),logical(1))))
  if(real) stopifnot(sum(d$rt<100,na.rm=TRUE)==c(167,64)[e], sum(d$rt>5000,na.rm=TRUE)==c(101,13)[e])
  d
}
write_result <- function(i, cells=NULL, ...) {
  id <- checks[[i]]$id
  if(!is.null(cells)) stopifnot(setequal(names(cells),unlist(lapply(checks[[i]]$legs,function(l) l$cells))),
                                !anyDuplicated(names(cells)))
  obj <- list(id=id, execution_status=if(is.null(cells)) "pending" else "complete",
              checks_sha256=digest, cells=cells, ...)
  write_json(obj, sprintf("results/tier1/%s.json",id), auto_unbox=TRUE, digits=NA, pretty=TRUE, null="null")
  message(id," ",obj$execution_status)
}
cell <- function(a,b,...,ok=TRUE,cause="failed_diagnostics",reason="A fitted model failed its diagnostic gate.") {
  z <- list(evidence_status=if(ok) "eligible" else "infeasible", route="primary",
            gate=list(pass=ok), anchor=a, alternative=b,...)
  if(!ok) { z$cause <- cause; z$reason <- reason }
  z
}
effect <- function(b,ci,s=1,level=95) list(estimate=unname(s*b),ci=sort(unname(s*ci)),ci_level=level,
                                         raw=list(estimate=unname(b),ci=unname(ci)))
jack <- function(x,b,normal=FALSE) {
  n <- length(x)
  if(any(!is.finite(x))) return(list(pass=FALSE, failures=sum(!is.finite(x))))
  se <- sqrt((n-1)/n * sum((x-mean(x))^2))
  list(pass=TRUE,n=n,se=se,ci=b+c(-1,1)*se*if(normal) qnorm(.975) else qt(.975,n-1),
       range=range(x),max_shift=max(abs(x-b)),sign_reversal=any(x*b<0))
}
