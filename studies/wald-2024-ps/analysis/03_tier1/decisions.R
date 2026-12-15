decisions <- function(d) {
  a <- afex::aov_car(run_likelihood ~ condition*male + Error(ResponseId),data=d,type="III")
  means <- emmeans::emmeans(a,~condition*male)
  signs <- with(as.data.frame(means),ifelse((male=="female")==(condition=="high"),1,-1))
  L <- summary(emmeans::contrast(means,list(L=signs)))
  Fint <- a$anova_table["condition:male","F"]
  g <- glm(factor(choice)~condition*male,data=d,family=binomial())
  pooled <- glm(factor(choice)~condition_dummy,data=d,family=binomial())
  welch <- t.test(run_likelihood~condition_dummy,data=d,var.equal=FALSE)
  effect <- function(f,j) interval(-coef(f)[j],sqrt(vcov(f)[j,j]))
  list(n=nrow(d),rating=interval(L$estimate,L$SE,L$df),choice=effect(g,4),
    rating_contrast=interval(-diff(welch$estimate),welch$stderr,welch$parameter),
    choice_contrast=effect(pooled,2),choice_simple_low_vs_high_men=neg(effect(g,2)),
    choice_simple_women_vs_men_high=neg(effect(g,3)),
    F_interaction=Fint,t_squared=L$t.ratio^2,converged=g$converged && pooled$converged,
    pass=g$converged && pooled$converged && abs(L$t.ratio^2-Fint)<1e-8 &&
      all(is.finite(c(L$SE,vcov(g)[4,4]))) && L$SE>0 && vcov(g)[4,4]>0 &&
      L$df==nrow(d)-4)
}
simultaneous <- function(d) {
  save_check(6)
  a <- decisions(d)
  j <- interaction(d$condition,d$male)
  n <- ave(d$choice,j,FUN=length)
  s <- ifelse((d$Fem==1)==(d$Low==0),1,-1)
  p <- ave(d$choice,j)
  u <- s*(d$run_likelihood-ave(d$run_likelihood,j))/n
  v <- s*(d$choice-p)/(n*p*(1-p))
  norms <- sqrt(c(sum(u^2),sum(v^2)))
  rho <- sum(u*v)/prod(norms)
  ok <- a$pass && all(p>0 & p<1) && all(is.finite(norms) & norms>0) &&
    is.finite(rho) && abs(rho)<=1
  prob <- function(cut) {
    cdf <- function(x,y) as.numeric(mvtnorm::pmvnorm(upper=c(x,y),
      sigma=matrix(c(1,rho,rho,1),2),algorithm=mvtnorm::TVPACK()))
    cdf(cut,cut)-cdf(cut,-cut)-cdf(-cut,cut)+cdf(-cut,-cut)
  }
  z <- error <- NA_real_
  if(ok) {
    l <- 1.95; h <- 2.25
    while(h-l>1e-8) {
      m <- (h+l)/2
      if(prob(m)<.95) l <- m else h <- m
    }
    z <- (l+h)/2
    error <- abs(prob(z)-.95)
  }
  fallback <- ok && (!is.finite(z) || !is.finite(error) || error>=1e-6)
  critical <- if(fallback) qnorm(.9875) else z
  adj <- function(x,cval) {
    x$ci <- x$estimate+c(-1,1)*x$se*cval
    x$p <- NULL
    x$family_level <- 95
    x$ci_level <- 100*(2*pnorm(critical)-1)
    x
  }
  save_check(6,nrow(d),list(int_rating_simul=cell(a$rating,
    adj(a$rating,qt(pnorm(critical),nrow(d)-4)),ok,if(fallback) "F1" else "primary",
    "The joint probability calculation failed its accuracy gate.")),
    flow=attr(d,"flow"),anchor=a,int_choice_simul=adj(a$choice,critical),
    rho=rho,norms=norms,critical=critical,probability_error=error,
    choice_outcomes_present=all(p>0 & p<1))
}
