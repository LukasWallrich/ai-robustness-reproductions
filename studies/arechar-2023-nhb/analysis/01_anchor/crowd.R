# CovidCountryAUC.Rmd, lines 20–81, and the active path of bootstrap_fns.R.
# Retain input, country, headline and draw order from the nested source workflow.
crowd_input <- function(raw) {
  accuracy <- raw[raw$Condition %in% 3, ]
  ratings <- grep("^rating", names(accuracy), value = TRUE)
  long <- tidyr::pivot_longer(accuracy[c("Country", ratings)], tidyselect::all_of(ratings),
                              names_to = "headline", values_to = "avg_mt") |>
    dplyr::filter(!is.na(avg_mt))
  nested <- long |>
    dplyr::group_by(Country, headline) |>
    tidyr::nest() |>
    dplyr::mutate(Y = factor(as.integer(as.integer(sub("rating_", "", headline)) > 30))) |>
    dplyr::rename(D = data) |>
    dplyr::ungroup()
  nested |>
    dplyr::group_by(Country) |>
    tidyr::nest()
}

# bootstrap_fns.R calc_avg: identical consecutive sample.int calls in one
# vector, with each column corresponding to one rdply repetition.
calc_avg <- function(ratings, n, iterations) {
  indices <- sample.int(length(ratings), n * iterations, replace = TRUE)
  colMeans(matrix(ratings[indices], nrow = n))
}

# calc_auc/single_auc: trapezoidal empirical ROC area, equivalent to taking
# the proportion of positive-negative pairs correctly ordered, with ties
# worth half. Predictions have the same direction as AUC::roc.
single_auc <- function(predictions, truth) {
  positive <- truth == "1"
  n_pos <- sum(positive)
  n_neg <- sum(!positive)
  ranked <- rank(predictions, ties.method = "average")
  (sum(ranked[positive]) - n_pos * (n_pos + 1) / 2) / (n_pos * n_neg)
}

validate_bootstrap_mapping <- function() {
  saved_seed <- .Random.seed
  on.exit(assign(".Random.seed", saved_seed, envir = .GlobalEnv))
  ratings <- data.frame(avg_mt = c(1, 2, 4, 4, 5, 5, 6))
  source <- plyr::rdply(25L, rbind(dplyr::sample_n(ratings, 4L, replace = TRUE))) |>
    dplyr::group_by(.n) |>
    dplyr::summarise(avg_mt = mean(avg_mt))
  assign(".Random.seed", saved_seed, envir = .GlobalEnv)
  stopifnot(identical(calc_avg(ratings$avg_mt, 4L, 25L), source$avg_mt))
  labels <- factor(c(0, 0, 1, 0, 1, 1, 1))
  fixtures <- list(ratings$avg_mt, rep(1, 7), rev(ratings$avg_mt))
  for (predictions in fixtures) {
    stopifnot(isTRUE(all.equal(single_auc(predictions, labels),
                               AUC::auc(AUC::roc(predictions, labels)), tolerance = 1e-14)))
  }
}

run_crowd <- function(raw) {
  RNGkind("Mersenne-Twister", "Inversion", "Rejection")
  set.seed(3456)
  validate_bootstrap_mapping()
  countries <- crowd_input(raw)
  num_iterations <- 1000L
  num_bootsraps <- 50L

  # wrap_bootstrap_all -> bootstrap_all -> bootstrap_D -> calc_avg.
  # One column per headline, one row (.n in the helper) per iteration.
  country_summary <- lapply(seq_len(nrow(countries)), function(i) {
    country <- countries$Country[[i]]
    data <- countries$data[[i]]
    cat("Crowd bootstrap:", country, "\n")
    sizes <- seq_len(num_bootsraps)
    do.call(rbind, lapply(sizes, function(n) {
      scores <- vapply(data$D, function(headline) calc_avg(headline$avg_mt, n, num_iterations),
                       numeric(num_iterations))
      auc <- apply(scores, 1L, single_auc, truth = data$Y)
      data.frame(country, n, auc = mean(auc), lb = unname(quantile(auc, .025)),
                 ub = unname(quantile(auc, .975)), mcse = sd(auc) / sqrt(num_iterations),
                 iterations = length(auc), headlines = nrow(data))
    }))
  })
  do.call(rbind, country_summary)
}
