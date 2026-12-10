source("analysis/03_tier1/io.R")
# Use the independent recode through the preparation of the cleaned GSS data.
# The expression boundary precedes all estimation, exports and checkpoint writes.
e <- new.env(parent=globalenv())
for (expr in parse("analysis/02_recode/01_study1.R")) {
  if (is.call(expr) && identical(expr[[1]],as.name("<-")) &&
      identical(expr[[2]],as.name("extract_lm_term"))) break
  eval(expr,e)
}
d <- e$gss
reference <- lapply(c(anchor="anchor",recode="recode"),function(kind)
  jsonlite::read_json(paste0("results/repro_",kind,".json"))$values)
fits <- influence <- list()
discrepancies <- numeric()
for (reading in c("lower_endpoint","excluded")) {
  frame <- d
  if (reading=="excluded") frame$age[frame$age_raw=="89 or older" & !is.na(frame$age_raw)] <- NA
  frame$z_age <- zscore(frame$age)
  fits[[reading]] <- list()
  for (support in c(TRUE,FALSE)) {
    model <- if(support) lm(z_affrmact~year_0+I(year_0^2)+sex+z_age+z_educ+z_partyid,frame) else
      lm(z_discaff~year_0+sex+z_age+z_educ+z_partyid,frame)
    prefix <- if(support) "s1_aa_quad_ctrl" else "s1_zs_lin_ctrl"
    term <- if(support) "I(year_0^2)" else "year_0"
    sm <- coef(summary(model))[term,]
    ci <- as.numeric(confint(model,term))
    vals <- c(b=unname(sm[1]),se=unname(sm[2]),p=unname(sm[4]),ci_lo=ci[1],ci_hi=ci[2])
    design <- model.matrix(model)
    score <- as.numeric(design %*% solve(crossprod(design))[,term]) * residuals(model)
    padded <- numeric(nrow(frame))
    padded[as.integer(rownames(design))] <- score
    influence[[reading]][[prefix]] <- padded
    ref <- reference[[if(reading=="excluded") "anchor" else "recode"]]
    delta <- vals-vapply(paste(prefix,names(vals),sep="_"),function(k) ref[[k]]$value,0)
    discrepancies <- c(discrepancies,delta)
    fits[[reading]][[prefix]] <- list(n=nobs(model),estimate=vals[["b"]],se=vals[["se"]],
                                      p=vals[["p"]],ci=ci,ci_level=95,
                                      max_abs_difference_from_saved=max(abs(delta)))
  }
}
contrasts <- lapply(setNames(names(fits$excluded),names(fits$excluded)),function(term) {
  difference <- fits$lower_endpoint[[term]]$estimate-fits$excluded[[term]]$estimate
  se <- sqrt(sum((influence$lower_endpoint[[term]]-influence$excluded[[term]])^2))
  list(estimate=difference,se=se,ci=difference+c(-1,1)*qnorm(.975)*se,ci_level=95,
       method="Paired respondent-level sandwich interval conditional on the outcome scale")
})
ok <- max(abs(discrepancies)) < 1e-10
write_json(list(id="T2-01",status=if(ok) "confirmed" else "unresolved",
  trigger="The adjusted GSS coefficients differ between the two pipelines.",
  question="Does treatment of the open-ended oldest age category explain the difference?",
  finding=if(ok) "Changing the treatment of the oldest age category reproduces both pipelines' adjusted estimates and intervals." else
    "The age coding alone leaves a discrepancy in the adjusted results.",models=fits,
  lower_endpoint_minus_excluded=contrasts,
  oldest_age_records=sum(d$age_raw=="89 or older",na.rm=TRUE)), "results/tier2/T2-01.json")
