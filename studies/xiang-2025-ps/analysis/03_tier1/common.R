suppressPackageStartupMessages(library(BayesFactor))
ci95 <- function(x) unname(quantile(x, c(.025,.975)))
workers <- 4L
parallel_map <- function(idx, fn) {
  out <- parallel::mclapply(idx, fn, mc.cores=workers, mc.set.seed=FALSE)
  stopifnot(length(out)==length(idx), !any(vapply(out, is.null, logical(1))),
            !any(vapply(out, inherits, logical(1), "try-error")))
  out
}
write_result <- function(x, path) {
  dir.create(dirname(path), recursive=TRUE, showWarnings=FALSE)
  tmp <- tempfile(tmpdir=dirname(path))
  jsonlite::write_json(x, tmp, digits=17, pretty=TRUE, auto_unbox=TRUE, na="null")
  stopifnot(file.rename(tmp, path))
}
result <- function(id, seed, n_rows, cells=NULL, ...) {
  hash <- unname(strsplit(system("sha256sum protocol/checks.json", intern=TRUE)," ")[[1]][1])
  status <- if (is.null(cells)) "pending" else "complete"
  write_result(list(id=id, execution_status=status, checks_sha256=hash, seed=seed,
                    n_rows=n_rows, cells=cells, ...), paste0("results/tier1/",id,".json"))
}
cell <- function(anchor, alternative, failed=NULL, gate=list(pass=TRUE), ...) {
  c(list(anchor=anchor, alternative=alternative, evidence_status="eligible",
         gate=gate, route=if(is.null(failed)) "primary" else "F1"),
    if (!is.null(failed)) list(primary_gate=c(list(fit_completed=TRUE,pass=FALSE),failed)), list(...))
}
infeasible <- function(x, cause, reason) {
  x$gate$pass <- FALSE
  x$evidence_status <- "infeasible"
  x$cause <- cause
  x$reason <- reason
  x
}
load_trials <- function(size=NULL) {
  read <- function(name) {
    path <- if(is.null(size)) paste0("data/raw/", name, ".csv") else
      paste0("review/step2_synthetic/",name,"_",size,".csv")
    read.csv(path)
  }
  d <- rbind(read("IID_dat"), read("RH_replication_dat"))
  bits <- strsplit(gsub("[^01]", "", d$sequence), "")
  d$terminal <- vapply(bits, function(b) as.integer(tail(b,1)), integer(1))
  d$M <- vapply(bits, function(b) sum(b==tail(b,1)), integer(1))
  d$cluster <- interaction(d$experiment, d$subject, drop=TRUE)
  stopifnot(all(lengths(bits)==8), !anyNA(d), !anyDuplicated(d[c("cluster","trial")]),
    all(table(d$cluster)==18), length(unique(d$experiment))==5,
    all(table(d$experiment)==18 * if(identical(size,"small")) 30 else 150),
    all(d$repetition[d$response=="point"] %in% c(0,100)),
    all(d$streak == vapply(bits, function(b) tail(rle(b)$lengths,1), integer(1))))
  e <- subset(d, experiment %in% c("Exp2a","Exp2b"))
  maj <- ifelse(e$ground_truth==60, e$terminal, 1-e$terminal)
  stopifnot(all(e$ground_truth %in% c(40,60)), all(tapply(maj,droplevels(e$cluster),
                                                         function(x) length(unique(x)))==1))
  d
}
means <- function(d) vapply(split(d$repetition,d$subject), mean, numeric(1))
colour <- function(d) {
  a <- means(subset(d, ground_truth==60))-60
  b <- means(subset(d, ground_truth==40))-40
  ids <- intersect(names(a),names(b))
  list(a=a[ids], b=b[ids], G=(a[ids]+b[ids])/2, S=(a[ids]-b[ids])/2,
       dropped=length(unique(d$subject))-length(ids))
}
rank_test <- function(x,y=NULL,mu=0) {
  w <- wilcox.test(x,y,mu=mu,conf.int=TRUE)
  p <- w$p.value
  stopifnot(p==wilcox.test(x,y,mu=mu)$p.value, all(is.finite(w$conf.int)))
  z <- qnorm(p/2)
  list(estimate=unname(w$estimate), ci=as.numeric(w$conf.int), p=p, z=z,
       r=abs(z)/sqrt(length(x)+length(y)))
}
evidence <- function(x,y=NULL,one=FALSE) {
  if(one) ttestBF(x,y,nullInterval=c(-Inf,0))[1] else ttestBF(x,y)
}
bayes <- function(x,y=NULL) {
  fit <- evidence(x,y)
  b <- extractBF(fit)
  set.seed(246)
  draws <- as.matrix(BayesFactor::posterior(fit, iterations=10000))[, "delta"]
  list(bf10=b$bf, proportional_error=b$error, delta=median(draws), delta_ci=ci95(draws))
}
pipeline <- function(d) {
  l <- nortest::lillie.test(d)
  c(list(n=length(d), mean=mean(d), median=median(d), lillie_d=unname(l$statistic),
         lillie_p=l$p.value, wilcoxon=rank_test(d)), bayes(d))
}
oriented <- function(anchor, alt, x,y=NULL, ...) {
  failed <- NULL
  if (alt$bf10 >= 3 && alt$mean > 0) {
    failed <- list(observed="Opposite mean direction with at least moderate evidence",
                   bf10=alt$bf10, mean=alt$mean)
    alt$two_sided_bf10 <- alt$bf10
    b <- extractBF(evidence(x,y,TRUE))
    alt$bf10 <- b$bf
    alt$one_sided_error <- b$error
    stopifnot(b$bf>0, b$bf<1)
  }
  cell(anchor,alt,failed,...)
}
cr2 <- function(data, formula, terms, divisor=1) {
  model <- lm(formula, data=data)
  out <- clubSandwich::coef_test(model, vcov="CR2", cluster=data$cluster,
                                 coefs=terms, test="Satterthwaite")
  lapply(setNames(terms,terms), function(term) {
    i <- match(term,rownames(out))
    b <- out$beta[i]/divisor
    se <- out$SE[i]/divisor
    df <- out$df_Satt[i]
    stopifnot(all(is.finite(c(b,se,df))))
    list(estimate=b, se=se, df=df, ci=b+c(-1,1)*se*qt(.975,df),
         p=out$p_Satt[i], n=nrow(data), clusters=length(unique(data$cluster)))
  })
}
