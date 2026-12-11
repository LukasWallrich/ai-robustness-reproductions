library(plyr)
library(tidyverse)
library(broom)
library(viridis)
library(urltools)
library(AUC)
# library(ROCR)
library(caret)
set.seed(3456)

num_iterations = 1000
num_bootsraps = 26

Mode <- function(x) {
  ux <- unique(x)
  ux[which.max(tabulate(match(x, ux)))]
}

calc_avg <- function(df, n, summarize_fn = mean, replace = TRUE) {
  rdply(num_iterations, rbind(sample_n(df, n, replace = replace))) %>%
    group_by(.n) %>%
    summarize_all(summarize_fn)
}

calc_avg_2 <- function(d, r, n, summarize_fn = mean, replace = TRUE) {
  samples <-rdply(num_iterations, rbind(sample_n(d, n, replace = replace), sample_n(r, n, replace = replace)))
  samples %>%
    group_by(.n) %>%
    summarize_all(summarize_fn)
}

calc_weighted_avg_2 <- function(d, r, n) {
  d_new <- rdply(num_iterations, sample_n(d, n, replace = TRUE)) %>%
    group_by(.n) %>%
    summarize(wt_avg_mt = weighted.mean(avg_mt, weight), avg_mt = mean(avg_mt))
  r_new <- rdply(num_iterations, sample_n(r, n, replace = TRUE)) %>%
    group_by(.n) %>%
    summarize(wt_avg_mt = weighted.mean(avg_mt, weight), avg_mt = mean(avg_mt))
  x <- d_new %>%
    rbind(r_new) %>%
    group_by(.n) %>%
    summarize(avg_mt_old = mean(avg_mt), avg_mt = mean(wt_avg_mt))
  x
}

bootstrap_DR_compare <- function(n_responses, df1, summarize_fn) {
  dem <- bootstrap_D(n_responses, df1) %>% mutate(party = "D")
  rep <- bootstrap_R(n_responses, df1) %>% mutate(party = "R")
  rbind(dem, rep)
}

bootstrap_wo_repl <- function(n_responses, df1, summarize_fn = mean) {
  df1 %>%
    mutate(samp = map(data, function(x, ...) calc_avg(x, n_responses, summarize_fn, replace = FALSE)))
}

bootstrap_w_repl <- function(n_responses, df1, summarize_fn = mean) {
  df1 %>%
    mutate(samp = map(data, function(x, ...) calc_avg(x, n_responses, summarize_fn)))
}

bootstrap_D <- function(n_responses, df1, summarize_fn = mean) {
  df1 %>%
    mutate(samp = map(D, function(x, ...) calc_avg(x, n_responses, summarize_fn)))
}

bootstrap_R <- function(n_responses, df1, summarize_fn = mean) {
  df1 %>%
    mutate(samp = map(R, function(x, ...) calc_avg(x, n_responses, summarize_fn)))
}

bootstrap_RD <- function(n_responses, df1, summarize_fn = mean) {
  df1 %>%
    mutate(samp = map2(D, R, function(x,y, ...) calc_avg_2(x,y,n_responses,summarize_fn)))
}

bootstrap_RD_weight <- function(n_responses, df1, summarize_fn = mean) {
  df1 %>%
    mutate(samp = map2(D, R, function(x,y, ...) calc_weighted_avg_2(x,y,n_responses)))
}

bootstrap <- function(n_responses, df1, bootstrap_fn, test_fn, factor = 1, summarize_fn = mean) {
  tmp <- bootstrap_fn(n_responses, df1, summarize_fn) %>%
    unnest(samp) %>%
    group_by(.n) %>%
    nest %>%
    mutate(corr = map(data, test_fn)) %>%
    unnest("corr") %>%
    ungroup()
  means <- tmp %>%
    select(-.n, -data) %>%
    summarize_all(mean) %>%
    pivot_longer(everything(), values_to = "mean")
  lb <- tmp %>%
    select(-.n, -data) %>%
    summarize_all(function(s) quantile(s, c(.025), na.rm = TRUE)) %>%
    pivot_longer(everything(), values_to = "lb")
  ub <- tmp %>%
    select(-.n, -data) %>%
    summarize_all(function(s) quantile(s, c(.975), na.rm = TRUE)) %>%
    pivot_longer(everything(), values_to = "ub")
  out <- means %>%
    inner_join(lb, by = "name") %>%
    inner_join(ub, by = "name") %>%
    mutate(n = n_responses * factor)
  out
}

bootstrap_all <- function(n_responses, df1, bootstrap_fn, test_fn, factor = 1, summarize_fn = mean) {
  tmp <- bootstrap_fn(n_responses, df1, summarize_fn) %>%
    unnest(samp)
  tmp <- tmp %>%
    group_by(.n) %>%
    nest %>%
    mutate(corr = map(data, test_fn)) %>%
    unnest("corr") %>%
    rename_if(is.numeric, function(x) paste0(x, "_corr")) %>%
    ungroup()
  # means <- tmp %>%
  #   select(-.n, -data) %>%
  #   summarize_all(mean) %>%
  #   pivot_longer(everything(), values_to = "mean")
  # lb <- tmp %>%
  #   select(-.n, -data) %>%
  #   summarize_all(function(s) quantile(s, c(.025), na.rm = TRUE)) %>%
  #   pivot_longer(everything(), values_to = "lb")
  # ub <- tmp %>%
  #   select(-.n, -data) %>%
  #   summarize_all(function(s) quantile(s, c(.975), na.rm = TRUE)) %>%
  #   pivot_longer(everything(), values_to = "ub")
  # out <- means %>%
  #   inner_join(lb, by = "name") %>%
  #   inner_join(ub, by = "name") %>%
  #   mutate(n = n_responses * factor)
  tmp %>% select(-data) %>% mutate(n = n_responses * factor)
}

wrap_bootstrap <- function(df, df_fn, factor, test_fn = ind_corr, check_nrows = FALSE) {
  if (check_nrows) {
    boots <- df %>% mutate(nrows = map_dbl(data, nrow)) %>% select(nrows) %>% min()
  } else{
    boots <- num_bootsraps
  }
  1:(boots / factor) %>%
    map_dfr(bootstrap, df1 = df, bootstrap_fn = df_fn, test_fn = test_fn, factor)
}

wrap_bootstrap_all <- function(df, df_fn, factor, test_fn = ind_corr, check_nrows = FALSE) {
  if (check_nrows) {
    boots <- df %>% mutate(nrows = map_dbl(data, nrow)) %>% select(nrows) %>% min()
  } else{
    boots <- num_bootsraps
  }
  1:(boots / factor) %>%
    map_dfr(bootstrap_all, df1 = df, bootstrap_fn = df_fn, test_fn = test_fn, factor)
}
iid_example <- function(data, V=10){
  
  .cvFolds <- function(Y, V){  #Create CV folds (stratify by outcome)
    Y0 <- split(sample(which(Y==0)), rep(1:V, length=length(which(Y==0))))
    Y1 <- split(sample(which(Y==1)), rep(1:V, length=length(which(Y==1))))
    folds <- vector("list", length=V)
    for (v in seq(V)) {folds[[v]] <- c(Y0[[v]], Y1[[v]])}		
    return(folds)
  }
  .doFit <- function(v, folds, data){  #Train/test glm for each fold
    fit <- glm(Y~., data=data[-folds[[v]],], family=binomial)
    pred <- predict(fit, newdata=data[folds[[v]],], type="response")
    return(pred)
  }
  folds <- .cvFolds(Y=data$Y, V=V)  #Create folds
  predictions <- unlist(sapply(seq(V), .doFit, folds=folds, data=data))  #CV train/predict
  predictions[unlist(folds)] <- predictions  #Re-order pred values
  # Get CV AUC and confidence interval
  out <- ci.cvAUC(predictions=predictions, labels=data$Y, folds=folds, confidence=0.95)
  return(out)
}

calc_auc_cv <- function(df, vars) {
  vars %>%
    set_names(vars) %>%
    map_dfr(function (x) iid_example(df %>% select(x, Y))[["cvAUC"]])
}
fc_auc_single_cv <- function(df) {
  calc_auc_cv(df, c("avg_mt"))
}
fc_auc_single_cv_mis <- function(df) {
  calc_auc_cv(df, c("mis_bin"))
}
calc_auc <- function(df, vars, comp) {
  vars %>%
    set_names(vars) %>%
    map_dfr(function (x) auc(roc(df[[comp]],df[[x]])))
}
single_auc_mis <- function(df) {
  calc_auc(df, c("Y"), "mis_bin")
}

single_auc <- function(df) {
  calc_auc(df, c("Y"), "avg_mt")
}
single_acc <- function(df) {
  calc_acc_cv(df, c("Y"), "avg_mt")
}

calc_acc_cv <- function(df, vars, comp) {
  vars %>%
    set_names(vars) %>%
    map_dfr(function (x) acc_cv(df, comp, x))
}

acc_cv <- function(df, x, y) {
  train_control <- trainControl(method = "cv", number = 5)
  # train the model on training set
  model <- train(as.formula(paste(y, x, sep = "~")),
                 data = df,
                 trControl = train_control,
                 method = "glm",
                 family=binomial(),
                 metric = "Accuracy")
  model$results$Accuracy
}

get_corr_many_fc <- function(df, vars, comp) {
  vars %>%
    set_names(vars) %>%
    map_dfr(function (x) cor(df[comp], df[x], method = "pearson"))
}
ind_corr <- function(df) {
  get_corr_many_fc(df, c("avg_fc"), "avg_mt")
}

all_fcs_corr <- function(df) {
  get_corr_many_fc(df, c("fc_1", "fc_2", "fc_3"), "avg_mt")
}

