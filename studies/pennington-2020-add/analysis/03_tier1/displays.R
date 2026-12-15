display_check <- function() {
  key <- "display_random_target"
  if(!z$gate$pass) return(failed(key,"Trial linkage or decoding failed.",id=z$gid,decode=z$gate))
  trials <- transform(subset(z$t,correct),target_c=ifelse(beverage %in% beverages[1:2],-.5,.5),
                      presence_c=ifelse(presence=="absent",.5,-.5))
  layout <- unique(trials[c("display","beverage","presence")])
  if(nrow(layout)!=128 || anyDuplicated(layout$display))
    return(failed(key,"Display nesting or number of observed displays failed.",displays=nrow(layout)))
  random <- c(primary="(1 + target_c * presence_c | id)",F1="(1 + target_c + presence_c | id)",
    F2="(1 + target_c + presence_c || id)",F3="(1 + target_c | id)",F4="(1 + target_c || id)")
  model <- function(route,display=TRUE,position=FALSE,log_scale=FALSE) {
    terms <- c("target_c * presence_c",random[[route]],if(display)"(1 | display)",
               if(position)"(1 | expected_box)")
    f <- reformulate(terms,response=if(log_scale)"log(rt)" else "rt")
    fit <- lmerTest::lmer(f,trials,REML=TRUE,
             control=lme4::lmerControl(optimizer="bobyqa",optCtrl=list(maxfun=2e5)))
    info <- fit@optinfo$conv
    singular <- lme4::isSingular(fit,tol=1e-4)
    messages <- info$lme4$messages
    other <- messages[!grepl("singular",messages,fixed=TRUE)]
    gate <- list(fit_completed=TRUE,optimizer=info$opt,singular=singular,
      convergence_messages=length(messages),other_messages=length(other),
      pass=info$opt==0 && if(route=="F4") !length(other) else !length(messages) && !singular)
    tt <- coef(summary(fit,ddf="Satterthwaite"))["target_c",]
    list(gate=gate,target=interval(tt[1],tt[2],tt[3]),variance=as.data.frame(lme4::VarCorr(fit)))
  }
  attempts <- list()
  for(route in names(random)) {
    fit <- model(route)
    attempts[[route]] <- fit
    if(fit$gate$pass) break
  }
  if(!fit$gate$pass) return(failed(key,"No permitted display model passed the convergence gate.",
                                   attempts=attempts))
  primary <- attempts$primary$gate
  out <- cell(average(d),fit$target,route,if(primary$singular)
              "The completed maximal model was singular." else "The maximal model failed convergence.")
  variants <- parallel::mclapply(list(no_display=list(display=FALSE),position=list(position=TRUE),
    log_rt=list(log_scale=TRUE)),function(args)do.call(model,c(list(route=route),args)),
    mc.cores=3,mc.set.seed=FALSE)
  stopifnot(all(vapply(variants,is.list,TRUE)))
  m <- trial_matrix(z$t,mean)
  beer <- rowMeans(m[,c(4,8)]-m[,c(1,5)])
  wine <- rowMeans(m[,c(3,7)]-m[,c(2,6)])
  o <- z$o[ids]
  equal <- function(y) term(lm(y~o),1)
  list(cells=list(display_random_target=out),diagnostics=list(id=z$gid,decode=z$gate,
       n_trials=nrow(trials),displays=nrow(layout),attempts=attempts,variants=variants,
       paired=average(bias(collapse(m))),lemonade_minus_beer=equal(beer),cola_minus_wine=equal(wine),
       pair_interaction=equal(beer-wine)))
}
