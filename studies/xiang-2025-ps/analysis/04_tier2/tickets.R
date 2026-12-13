source("analysis/03_tier1/common.R")
stopifnot(all(vapply(sprintf("results/tier1/T1-%02d.json",1:8),function(path)
  jsonlite::read_json(path)$execution_status=="complete",logical(1))))
save_ticket <- function(id,status,trigger,question,finding,...) {
  write_result(list(id=id,status=status,trigger=trigger,question=question,finding=finding,...),
               paste0("results/tier2/",id,".json"))
}

# T2-01. Re-use exactly one model object and vary the posterior stream only.
native <- readRDS(Sys.getenv("NATIVE_CAPTURE"))
fit <- ttestBF(native$d,mu=0)
draws <- function(n) as.matrix(BayesFactor::posterior(fit,iterations=n))[,"delta"]
lower <- function(x) list(limit=unname(quantile(x,.025)),draws=length(x),
                           mcse=unname(posterior::mcse_quantile(x,probs=.025)))
.Random.seed <- native$state
a <- lower(draws(10000))
seeds <- 20250605+6000+1:4
b <- lower(vapply(seeds,function(seed) {
  set.seed(seed)
  draws(27000)[2001:27000]
},numeric(25000)))
target <- function(path) jsonlite::read_json(path)$values$e2b40_delta_lo$value
diff <- b$limit-a$limit
se <- sqrt(a$mcse^2+b$mcse^2)
match_a <- abs(a$limit-target("results/repro_anchor.json"))<1e-10
match_b <- abs(b$limit-target("results/repro_recode.json"))<1e-10
stopifnot(match_a,match_b)
save_ticket("T2-01","confirmed","Minor discrepancy in the lower credible limit for minority-colour choices",
            "Can a change to posterior simulation alone recover both limits?",
            "Changing only the posterior simulation reproduced both rerun limits on the same fitted model.",
            native=a,recode=b,recode_seeds=seeds,recode_burnin=2000,
            matches_anchor=match_a,matches_recode=match_b,
            recode_minus_native=diff,mcse=se,mc_ci=diff+c(-1,1)*qnorm(.975)*se)

# T2-02. Welch variances for independent participant samples.
d <- load_trials()
groups <- list(exp1a=means(subset(d,experiment=="Exp1a"))-50,
               exp1b=means(subset(d,experiment=="Exp1b"))-50,
               exp2a=colour(subset(d,experiment=="Exp2a"))$G,
               exp2b=colour(subset(d,experiment=="Exp2b"))$G)
contrast <- function(w) {
  n <- lengths(groups)
  v <- w^2*vapply(groups,var,numeric(1))/n
  se <- sqrt(sum(v))
  df <- sum(v)^2/sum(v^2/(n-1))
  est <- sum(w*vapply(groups,mean,numeric(1)))
  list(estimate=est,se=se,df=df,ci=est+c(-1,1)*se*qt(.975,df))
}
gap1 <- contrast(c(-1,1,0,0))
gap2 <- contrast(c(0,0,-1,1))
interaction_gap <- contrast(c(1,-1,-1,1))
different <- prod(interaction_gap$ci)>0
save_ticket("T2-02",if(different) "confirmed" else "not_confirmed",
            "PX-03","Does the difference between response formats change across generators?",
            if(different) "The interval for the difference between cohort contrasts excludes zero." else
              "The interval for the difference between cohort contrasts includes zero.",
            groups=lapply(groups,function(x) list(n=length(x),mean=mean(x),sd=sd(x))),
            exp1_choice_minus_judgement=gap1,exp2_choice_minus_judgement=gap2,
            exp2_minus_exp1=interaction_gap)

# T2-03. Zero variance is possible for paired changes if no trial changes.
minority <- subset(d,experiment=="Exp2b" & ground_truth==40)
counts <- lapply(1:8,function(k) {
  z <- subset(minority,streak==k)
  list(streak=k,trials=nrow(z),participants=length(unique(z$subject)))
})
location <- function(x) {
  n <- length(x)
  se <- sd(x)/sqrt(n)
  list(n=n,estimate=mean(x),se=se,ci=mean(x)+c(-1,1)*se*qt(.975,n-1))
}
all_runs <- means(minority)-40
short <- means(subset(minority,streak<8))-40
before <- all_runs[names(short)]
after <- location(short)
persists <- after$ci[2]<0
save_ticket("T2-03",if(persists) "confirmed" else "not_confirmed",
            "PX-10","Does the minority-colour deficit persist when all-minority trials are omitted?",
            if(persists) "The mean remains below the benchmark after removal, including the upper confidence limit." else
              "The interval after removal does not establish a deficit.",
            exposure=counts,dropped=length(all_runs)-length(short),
            original=location(all_runs),before=location(before),after=after,
            paired_change=location(short-before))

# T2-04. Each participant has total weight 1/n across minority trials.
# Draw all probability rows before selecting the condition, as registered.
primary <- jsonlite::read_json("results/tier1/T1-01.json")$cells$exp2_k5
saved <- primary$alternative$conditions$thr2_40
p <- subset(d,response=="probability" & experiment %in% c("Exp1a","Exp2a"))
idx <- which(p$experiment=="Exp2a" & p$ground_truth==40)
ids <- p$subject[idx]
weights <- 100/(length(unique(ids))*ave(rep(1,length(idx)),ids,FUN=sum))
stopifnot(abs(sum(weights)-100)<1e-10)
x <- p$repetition/100
pi5 <- x^5/(x^5+(1-x)^5)
expectation <- sum(weights*pi5[idx])
nrep <- primary$alternative$replicates
exact_se <- sqrt(sum(weights^2*pi5[idx]*(1-pi5[idx]))/nrep)
repeat_stream <- function(base) {
  model <- vapply(seq_len(nrep),function(i) {
    set.seed(base+i)
    sum(weights*rbinom(nrow(p),1,pi5)[idx])
  },numeric(1))
  error <- mean(model)-expectation
  se <- sd(model)/sqrt(nrep)
  list(seed_base=base,replicates=nrep,model=mean(model),error=error,
       empirical_mcse=se,error_in_mcse=error/se,
       error_mc_ci=error+c(-1,1)*qnorm(.975)*exact_se)
}
locked <- repeat_stream(300000)
other <- repeat_stream(800000)
matches <- max(abs(c(saved$model-locked$model,saved$integrated_mean-expectation,
                     saved$mcse-locked$empirical_mcse)))<1e-10
save_ticket("T2-04",if(matches) "confirmed" else "not_confirmed",
            "Sampling mean outside the integrated-expectation gate",
            "Does trial weighting reproduce the discrepancy on the locked stream?",
            if(matches) "Independent trial weighting reproduces the simulated mean, expectation, and Monte Carlo error." else
              "Independent trial weighting does not reproduce every component of the discrepancy.",
            matches=matches,integrated=expectation,exact_mcse=exact_se,
            locked=locked,independent=other)
