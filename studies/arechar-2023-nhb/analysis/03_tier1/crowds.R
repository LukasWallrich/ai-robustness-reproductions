# T1-04. Keep the complete anchor grid in its file order, including all
# non-target sizes. Evaluate the package itself on every draw.
score_grid <- function(d) {
  stopifnot(setequal(d$headline,paste0("rating_",1:45)),nrow(d)==45,
            sum(d$Y=="1")==15,sum(d$Y=="0")==30,all(vapply(d$D,nrow,integer(1))>0))
  grid <- lapply(1:50,function(k) crowd_draws(d,k,1000))
  auc <- post_map(grid,function(m) package_auc(m,d$Y))
  lapply(c(10,15),function(k) {
    p <- pair_scores(grid[[k]],d$Y)
    errors <- vapply(c(.5,0,1),function(c) max(abs(auc[[k]]-p$wins-c*p$ties)),numeric(1))
    list(k=k,mean=mean(auc[[k]]),mcse=sd(auc[[k]])/sqrt(1000),errors=errors)
  })
}
crowd_check <- function(raw,stored) {
  nested <- crowd_input(raw)
  countries <- nested$Country
  data <- setNames(nested$data,countries)
  set.seed(3456)
  validate_bootstrap_mapping()
  anchors <- by_name(countries,function(cc) {
    message("Crowd grid ",cc)
    a <- score_grid(data[[cc]])
    for (r in a) {
      ref <- stored[stored$country==cc & stored$n==r$k,]
      check_equal(c(r$mean,r$mcse),c(ref$auc,ref$mcse))
    }
    a
  })
  # A single tie convention must work on every target draw.
  errors <- apply(do.call(rbind,lapply(anchors,function(a) rows(a,function(r) r$errors))),2,max)
  credit <- c(.5,0,1)[which(errors<=1e-10)[1]]
  failure <- if (errors[1]>1e-10) "Half credit did not reproduce package scoring."
  # Separate serial streams. Generate bootstrap multiplicities in country code
  # order, using each draw for both k values in a country.
  set.seed(20261211)
  boot <- by_name(sort(countries),function(cc) headline_draws(10000,TRUE))
  set.seed(20261213)
  cells <- at15 <- list()
  for (cc in countries) for (a in anchors[[cc]]) {
    d <- data[[cc]]
    ref <- list(estimate=a$mean-.8,ci=a$mean-.8+c(-1,1)*critical*a$mcse,ci_level=95,mcse=a$mcse)
    if (is.na(credit)) {
      result <- infeasible(ref,"failed_diagnostics","No constant tie credit reproduces the package.")
    } else {
      e <- exact_pairs(d,a$k,credit)
      e$bootstrap_ci <- unname(quantile(bootstrap_pairs(e$P,boot[[cc]]),c(.025,.975)))
      e$P <- NULL
      e$agreement <- abs(e$estimate-a$mean)<=3*a$mcse
      ok <- e$agreement
      if (!ok) {
        # Gate verification only. This does not replace the registered anchor.
        m <- crowd_draws(d,a$k,100000)
        s <- pair_scores(m,d$Y)
        v <- s$wins+credit*s$ties
        e$verification <- list(mean=mean(v),mcse=sd(v)/sqrt(length(v)),draws=length(v))
        ok <- abs(mean(v)-e$estimate)<=3*e$verification$mcse
      }
      if (!ok || abs(e$estimate-.8)<=1e-12 || e$probability_error>1e-10) {
        result <- infeasible(ref,"failed_diagnostics","Agreement, threshold or probability gate failed.",exact=e)
      } else {
        result <- cell(ref,list(estimate=e$estimate-.8,ci=e$ci-.8,ci_level=95,se=e$se),
                       failure,exact=e,anchor_auc=a$mean)
      }
    }
    if (a$k==10) cells[[paste0("k10_",cc)]] <- result else
      at15[[cc]] <- list(anchor_auc=a$mean,mcse=a$mcse,exact=result$exact,
                         evidence_status=result$evidence_status)
  }
  counts <- NULL
  if (all(vapply(at15,function(r) r$evidence_status=="eligible",logical(1)))) {
    above <- num(at15,function(r) r$exact$estimate)>.9
    lower <- num(at15,function(r) r$exact$ci[1])>.9
    upper <- num(at15,function(r) r$exact$ci[2])<.9
    counts <- list(above=sum(above),lower_above=sum(lower),upper_below=sum(upper),
                   short=as.list(countries[!above]),lower_short=as.list(countries[!lower]),
                   below=as.list(countries[upper]))
  }
  save_check(4,cells,thresholds=c(.80,.90),crowd_sizes=c(10,15),ci_level=95,seed=3456,iterations=1000,bootstrap_seed=20261211,bootstrap_B=10000,
             verification_seed=20261213,tie_credits=c(.5,0,1),max_score_errors=errors,
             k15=at15,k15_counts=counts)
}
