read_survey <- function(synthetic=FALSE) {
  p <- if(synthetic) "review/step2_synthetic/synth_study2_raw.csv" else
    "data/raw/gender_study2_raw_data.csv"
  h <- names(readr::read_csv(p,n_max=0,show_col_types=FALSE))
  x <- readr::read_csv(p,skip=3,col_names=h,show_col_types=FALSE)
  d <- subset(x,Finished==1 & Status==0 & !is.na(age) & male!=2)
  flow <- NULL
  if(!synthetic) {
    ids <- readr::read_csv("data/raw/gender_study2_cleaned_data.csv",
                           col_select=ResponseId,show_col_types=FALSE)$ResponseId
    groups <- with(x,cbind(unassigned=is.na(condition),
      failed=!is.na(condition) & comp_check==0 & comp_check_2==0,
      other_gender=male %in% 2, included=ResponseId %in% d$ResponseId))
    flow <- list(total=nrow(x),by_arm=rowsum(groups*1,ifelse(is.na(x$condition),
      "unassigned",x$condition)) |> as.data.frame() |> tibble::rownames_to_column("arm"),
      ids_identical=identical(ids,d$ResponseId))
    if(!isTRUE(all(rowSums(groups)==1) && all(colSums(groups)==c(12,4,1,413)) &&
       !anyDuplicated(ids) && flow$ids_identical)) {
      for(i in 5:9) save_check(i,flow=flow)
      stop("Survey flow did not reconcile")
    }
  }
  d <- transform(as.data.frame(d),
    male=factor(male,levels=c(1,0),labels=c("male","female")),
    condition=factor(condition,levels=c("high","low")),
    choice_order=factor(Choice_order,levels=c("first","last")),
    DV_order=factor(DV_order,levels=c("self_first","other_first")),
    self_comp=(self_qualified+self_competent+self_skills+self_succeed)/4,
    other_comp=(other_qualified+other_competent+other_skills+other_succeed)/4,
    other_comp_5=(other_qualified+other_competent+other_skills+other_succeed+other_likelihood)/5,
    self_nosk=(self_qualified+self_competent+self_succeed)/3,
    other_nosk=(other_qualified+other_competent+other_succeed+other_likelihood)/4)
  d$Low <- as.integer(d$condition=="low")
  d$Fem <- as.integer(d$male=="female")
  d$LowFem <- d$condition_dummy <- d$Low*d$Fem
  d$self_Fem <- d$self_comp*d$Fem
  d$other_Fem <- d$other_comp_5*d$Fem
  attr(d,"flow") <- flow
  d
}
anchor_model <- '
choice ~ b1*self_comp + b2*other_comp_5 + c*condition_dummy
self_comp ~ a1*condition_dummy
other_comp_5 ~ a2*condition_dummy
indirect1 := a1*b1
indirect2 := a2*b2
total := c + (a1*b1) + (a2*b2)
self_comp ~~ other_comp_5'
difference <- paste(anchor_model,"diff := a2*b2 - a1*b1",sep="\n")
factorial_model <- '
self_comp ~ a1s*Low + a2s*Fem + a3s*LowFem
other_comp_5 ~ a1o*Low + a2o*Fem + a3o*LowFem
choice ~ b1*self_comp + b2*other_comp_5 + c1*Low + c2*Fem + c3*LowFem
self_comp ~~ other_comp_5
imm_self := a3s*b1
imm_other := a3o*b2
imm_diff := a3o*b2 - a3s*b1
self_men := a1s*b1
self_women := (a1s+a3s)*b1
other_men := a1o*b2
other_women := (a1o+a3o)*b2'
single <- function(m) gsub("MED",m,'
MED ~ a1*Low + a2*Fem + a3*LowFem
choice ~ b*MED + c1*Low + c2*Fem + c3*LowFem
imm := a3*b
men := a1*b
women := (a1+a3)*b')
second <- sub("c1\\*Low","b1f*self_Fem + b2f*other_Fem + c1*Low",
               sub("imm_self :=.*","",factorial_model))
grouped <- '
choice ~ c(b11,b12)*self_comp + c(b21,b22)*other_comp_5 + c(c1,c2)*condition_dummy
self_comp ~ c(a11,a12)*condition_dummy
other_comp_5 ~ c(a21,a22)*condition_dummy
self_comp ~~ other_comp_5
self_first := a11*b11
self_last := a12*b12
other_first := a21*b21
other_last := a22*b22
diff_first := a21*b21-a11*b11
diff_last := a22*b22-a12*b12
delta_self := a11*b11-a12*b12
delta_diff := a21*b21-a11*b11-a22*b22+a12*b12'
models <- list(anchor=anchor_model,main=difference,replicate=difference,
  four=gsub("other_comp_5","other_comp",difference),
  noskills=gsub("self_comp","self_nosk",gsub("other_comp_5","other_nosk",difference)),
  factorial=factorial_model,self=single("self_comp"),other=single("other_comp_5"),
  second=second,choice_order=grouped,DV_order=grouped)
fit_sem <- function(d,key,B=5000L,iseed=if(key=="replicate") 2024L else seed,reuse=TRUE) {
  group <- if(key %in% c("choice_order","DV_order")) key else NULL
  labels <- if(!is.null(group)) levels(d[[group]]) else NULL
  model <- models[[key]]
  path <- file.path(cache,paste0(digest::digest(list(model,d,group,B,iseed,sha,
    hash("env/renv.lock"),body(fit_sem)),algo="sha256"),".rds"))
  if(reuse && file.exists(path)) return(readRDS(path))
  set.seed(iseed)
  fit <- lavaan::sem(model=model,data=d,group=group,group.label=labels,
                     se="bootstrap",bootstrap=B)
  if(!is.null(group)) stopifnot(identical(lavaan::lavInspect(fit,"group.label"),labels))
  if(reuse) {
    tmp <- tempfile(tmpdir=cache)
    saveRDS(fit,tmp)
    stopifnot(file.rename(tmp,path))
  }
  fit
}
effects <- function(fit) {
  b <- lavaan::lavInspect(fit,"boot")
  pe <- function(type) {
    z <- lavaan::parameterEstimates(fit,boot.ci.type=type)
    z <- subset(z,op==":=" | (op=="~" & nzchar(label)))
    setNames(lapply(seq_len(nrow(z)),function(i)
      list(estimate=z$est[i],ci=c(z$ci.lower[i],z$ci.upper[i]),ci_level=95,se=z$se[i])),z$label)
  }
  norm <- pe("norm")
  failed <- length(union(attr(b,"error.idx"),which(!complete.cases(b))))
  list(norm=norm,perc=pe("perc"),draws=nrow(b),failed=failed,
    inadmissible_draws=length(attr(b,"nonadmissible")),
    converged=lavaan::lavInspect(fit,"converged"),admissible=lavaan::lavInspect(fit,"post.check"),
    positive_se=all(vapply(norm,function(x) is.finite(x$se) && x$se>0,logical(1))))
}
# The target contrast and the three cell shares are re-estimated in each sample.
bridge <- function(d,B=5000L) {
  X <- with(d,cbind(1,self_comp,other_comp_5,Low,Fem,LowFem))
  stat <- function(i) {
    x <- X[i,,drop=FALSE]
    b <- lm.fit(x,d$choice[i])$coefficients[2:3]
    a <- lm.fit(x[,c(1,6)],x[,2:3])$coefficients[2,]
    v <- unname(a*b)
    c(self=v[1],other=v[2],diff=v[2]-v[1])
  }
  n <- nrow(d)
  est <- stat(seq_len(n))
  set.seed(seed)
  z <- replicate(B,stat(sample.int(n,n,replace=TRUE)))
  ok <- complete.cases(t(z))
  list(draws=B,failed=sum(!ok),perc=setNames(lapply(names(est),function(k)
    list(estimate=est[[k]],ci=unname(boot:::norm.inter(z[k,ok],c(.025,.975))[,2]),ci_level=95)),
    names(est)))
}
