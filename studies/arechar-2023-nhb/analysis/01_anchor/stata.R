# 230412 CR.do. Comments reference the deposited do-file's line numbers.

# Stata's default storage type for generated non-integer numeric variables.
stata_float <- function(x) {
  readBin(writeBin(as.double(x), raw(), size = 4L), "double", length(x), size = 4L)
}

stata_divide <- function(x, y) {
  ratio <- x / y
  ratio[!is.finite(ratio)] <- NA_real_
  stata_float(ratio)
}

z_by_country <- function(x, country, eligible = rep(TRUE, length(x))) {
  result <- rep(NA_real_, length(x))
  for (rows in split(which(eligible), country[eligible])) {
    values <- x[rows]
    result[rows] <- stata_divide(values - stata_float(mean(values, na.rm = TRUE)),
                                stata_float(sd(values, na.rm = TRUE)))
  }
  result
}

prepare_stata <- function(raw) {
  # 1–86. insheet lowercases headers. Stata resolves these unique abbreviations.
  wide <- as.data.frame(raw)
  names(wide) <- tolower(names(wide))
  names(wide)[match(c("imp_accuracy", "imp_surprising", "imp_interesting",
                      "imp_pol_aligned", "imp_funny"), names(wide))] <-
    c("imp_acc", "imp_sur", "imp_int", "imp_pol", "imp_fun")
  wide$country <- factor(wide$country, levels = sort(unique(wide$country)))
  ratings <- grep("^rating_", names(wide), value = TRUE)
  n_ratings <- rowSums(!is.na(wide[ratings]))
  wide$tookpart <- n_ratings > 0L
  wide$complete <- n_ratings == 20L
  wide$social <- ifelse(wide$no %in% 1, 0, ifelse(!is.na(wide$pass_screener2), 1, NA))
  wide$share <- ifelse(wide$none %in% 1, 0, ifelse(!is.na(wide$pass_screener2), 1, NA))
  wide$female <- wide$sex - 1
  wide$numpassed <- wide$pass_attention1 + wide$pass_attention2
  wide$nfc <- 6 - wide$nfc
  wide$college <- as.numeric(wide$edu > 5)
  vaccine_codes <- match(wide$vaccine1, 1:6)
  wide$vaccine1[!is.na(vaccine_codes)] <- c(5, 4, 3, 2, 1, 5)[na.omit(vaccine_codes)]
  wide$dummyminority <- 2 - wide$minority
  wide$guessvaccine2 <- wide$vaccine2
  wide$guessvaccine2[which(wide$guessvaccine2 > 100)] <- NA
  wide$ageq <- NA_integer_
  for (i in seq_len(6L)) {
    lower <- c(0, 24, 34, 44, 54, 64)[i]
    upper <- c(25, 35, 45, 55, 65, Inf)[i]
    wide$ageq[which(wide$age > lower & wide$age < upper)] <- i
  }

  regular <- c("nfc", "crt", "numpassed", "college", "imp_acc", "cues", "trust",
               "wvs250", "wvs108", "believe", "wvs106", "wvs176", "urbanrural",
               "risk", "dummyminority", "vaccine1", "guessvaccine2", "age", "ses", "female")
  screened <- !is.na(wide$pass_attention1)
  for (measure in regular) {
    wide[[paste0("z", measure)]] <- z_by_country(wide[[measure]], wide$country, screened)
  }

  # xrisk uses trust, as in the do-file.
  centres <- c(nfc = 3, imp_acc = 3, cues = 4, trust = 4, wvs250 = 5.5,
               wvs108 = 5.5, wvs106 = 5.5, wvs176 = 5.5, risk = 5, vaccine1 = 3)
  for (measure in names(centres)) {
    source <- if (measure == "risk") "trust" else measure
    distance <- stata_float(abs(wide[[source]] - centres[[measure]]))
    wide[[paste0("zx", measure)]] <- z_by_country(distance, wide$country)
  }

  indices <- list(
    Gini = c(42.9, 34.4, 53.4, 38.5, 31.5, 34.7, 35.7, 35.9, 45.4, 35.1, 42.3, 37.5, NA, 35.1, 41.4, 63),
    GDP_pc_PPP_2019 = c(23040.3, 53378.4, 15300, 16804.4, 12283.8, 43443.6, 6996.6, 45719, 20944, 5362.8, 9302.4, 29181.4, 49040.3, 49930.2, 65297.5, 13034.2),
    PowerDistance = c(49, 38, 69, 80, 70, 57, 77, 50, 81, 80, 94, 93, 95, 35, 40, 49),
    corruption = c(38, 73, 38, 45, 33, 61, 40, 56, 31, 24, 33, 29, 53, 78, 67, 44),
    HDI = c(.845, .944, .765, .761, .707, .904, .645, .892, .779, .539, .718, .824, .854, .932, .926, .709),
    freedom = c(84, 95, 73, 9, 18, 90, 66, 90, 60, 43, 55, 19, 7, 93, 83, 79),
    Individualism = c(46, 90, 38, 20, 25, 51, 48, 76, 30, 30, 32, 39, 25, 89, 91, 65)
  )
  for (index in names(indices)) {
    wide[[index]] <- stata_float(indices[[index]][as.integer(wide$country)])
  }

  # 88–105. CRL holds the nonmissing ratings of participants with any rating.
  keep <- c("id", "country", "condition", ratings, grep("^z", names(wide), value = TRUE),
            names(indices))
  long <- tidyr::pivot_longer(wide[wide$tookpart, keep], tidyselect::all_of(ratings),
                              names_to = "item_num", names_prefix = "rating_",
                              names_transform = list(item_num = as.integer),
                              values_to = "rating", values_drop_na = TRUE)
  long <- as.data.frame(long[order(long$id, long$item_num), ])
  long$rating <- stata_divide(long$rating - 1, 5)
  long$real <- as.integer(long$item_num > 30)
  long$prompt <- as.integer(long$condition %in% 2)
  long$justacc <- as.integer(long$condition %in% 3)
  long$tips <- as.integer(long$condition %in% 4)
  long$rXprompt <- long$real * long$prompt
  long$rXtips <- long$real * long$tips
  long$rXjustacc <- long$real * long$justacc
  list(wide = wide, long = long, ratings = n_ratings, indices = names(indices))
}

# xi: statsby _b _se, by(country): cluster2 ...
# Each one-way meat receives the finite-sample factor of its own regression.
cluster2 <- function(formula, data, clustered = TRUE) {
  fit <- lm(formula, data, na.action = na.omit, x = clustered)
  omitted <- as.integer(fit$na.action)
  used <- if (length(omitted)) data[-omitted, ] else data
  if (!clustered) {
    participants <- if ("id" %in% names(used)) length(unique(used$id)) else NA_integer_
    return(list(b = coef(fit), se = coef(summary(fit))[, 2], n = nobs(fit),
                participants = participants))
  }
  retained <- !is.na(coef(fit))
  x <- fit$x[, retained, drop = FALSE]
  n <- nrow(x)
  k <- ncol(x)
  id <- used$id
  item <- used$item_num
  # The source checks all rows passed to cluster2 before applying its if qualifier.
  duplicate_pairs <- anyDuplicated(data[c("id", "item_num")]) > 0L
  bread <- chol2inv(chol(crossprod(x)))
  scores <- x * residuals(fit)
  clustered_meat <- function(group) {
    grouped <- rowsum(scores, group, reorder = FALSE)
    g <- nrow(grouped)
    (g / (g - 1)) * ((n - 1) / (n - k)) * crossprod(grouped)
  }
  intersection_meat <- if (duplicate_pairs) {
    clustered_meat(interaction(id, item, drop = TRUE))
  } else {
    (n / (n - k)) * crossprod(scores)
  }
  vcov <- bread %*% (clustered_meat(id) + clustered_meat(item) - intersection_meat) %*% bread
  variance <- setNames(diag(vcov), names(coef(fit))[retained])
  se <- sqrt(ifelse(variance >= 0, variance, NA_real_))
  list(b = coef(fit), se = se, n = n, participants = length(unique(id)),
       headlines = length(unique(item)), duplicate_pairs = duplicate_pairs,
       rank = k, negative_variances = names(se)[variance < 0])
}

statsby <- function(data, formula, clustered = TRUE) {
  lapply(split(data, data$country, drop = TRUE), function(country_data) {
    fit <- cluster2(formula, country_data, clustered)
    # statsby collects results as floats unless saving(..., double) is used.
    fit$b <- setNames(stata_float(fit$b), names(fit$b))
    fit$se <- setNames(stata_float(fit$se), names(fit$se))
    fit
  })
}

# metan <coefficient> <standard error>, random
coefficient <- function(x, term) {
  if (term %in% names(x)) return(unname(x[[term]]))
  reversed <- paste(rev(strsplit(term, ":", fixed = TRUE)[[1]]), collapse = ":")
  unname(x[reversed])
}

metan <- function(fits, term, denominator = NULL) {
  study <- do.call(rbind, lapply(names(fits), function(country) {
    fit <- fits[[country]]
    b <- coefficient(fit$b, term)
    se <- coefficient(fit$se, term)
    if (!is.null(denominator)) {
      base <- unname(fit$b[denominator])
      b <- stata_divide(b, base)
      se <- stata_divide(se, base)
    }
    data.frame(country, b, se, ratings = fit$n, participants = fit$participants,
               included = is.finite(b) & is.finite(se) & se > 0)
  }))
  included <- study[study$included, ]
  if (nrow(included) < 2) {
    warning("metan: fewer than two usable countries for ", term)
    return(list(countries = study))
  }
  meta <- metafor::rma.uni(yi = included$b, sei = included$se, method = "DL", test = "z")
  q <- meta$QE
  df <- meta$k - 1
  weights <- 1 / included$se^2
  w1 <- sum(weights)
  w2 <- sum(weights^2)
  w3 <- sum(weights^3)
  c_dl <- w1 - w2 / w1
  tau_untruncated <- (q - df) / c_dl
  var_q <- 2 * df + 4 * tau_untruncated * c_dl +
    2 * tau_untruncated^2 * (w2 - 2 * w3 / w1 + (w2 / w1)^2)
  q_ci <- qgamma(c(.025, .975), shape = q^2 / var_q, scale = var_q / q)
  i2 <- pmax(0, 1 - df / c(q, q_ci))
  if (q < df) i2[2] <- 0
  list(b = unname(meta$b[1]), se = meta$se, z = meta$zval, p = meta$pval,
       ci_lo = meta$ci.lb, ci_hi = meta$ci.ub, het_chi2 = q, het_df = df,
       het_p = meta$QEp, tau2 = meta$tau2, i2 = i2[1],
       i2_ci_lo = i2[2], i2_ci_hi = i2[3], countries = study)
}

controls <- c("zcollege", "zage", "X2zage", "zfemale", "zses", "X2zses")
individual <- c("znfc", "zcrt", "znumpassed", "zimp_acc", "zcues", "ztrust", "zwvs250",
                "zwvs108", "zbelieve", "zwvs106", "zwvs176", "zurbanrural", "zrisk",
                "zdummyminority", "zvaccine1", "zguessvaccine2", "zcollege", "zage",
                "zfemale", "zses")

individual_controls <- function(measure) {
  setdiff(controls, c(measure, intersect(c("X2zage", "X2zses"), paste0("X2", measure))))
}

interactions <- function(binary, covariates, outcome = "rating") {
  reformulate(as.vector(outer(binary, covariates, paste, sep = "*")), response = outcome)
}

individual_model <- function(data, measure, covariates = individual_controls(measure)) {
  statsby(data, interactions("real", c(measure, covariates)))
}

stata_models <- function(wide, long, indices) {
  long$X2zage <- stata_float(long$zage * long$zage)
  long$X2zses <- stata_float(long$zses * long$zses)
  accuracy <- long[long$condition == 3, ]
  sharing <- long[long$condition == 1, ]
  out <- list()

  # 116–125, 453–460. Intercept-only fits by veracity and country.
  mean_by_veracity <- function(data) {
    lapply(0:1, function(value) {
      metan(statsby(data[data$real == value, ], rating ~ 1), "(Intercept)")
    })
  }
  out$fig2 <- mean_by_veracity(accuracy)
  cat("Figure 3 country fits and pooling\n")
  # 127–180, 462–518. Separate models for each individual difference.
  fit_individual <- function(data, measures = individual) {
    setNames(lapply(measures, function(measure) {
      metan(individual_model(data, measure), paste0("real:", measure))
    }), measures)
  }
  out$fig3 <- fit_individual(accuracy)

  # 182–221. Within-country, within-condition z-scoring of rating.
  accuracy$zr <- z_by_country(accuracy$rating, accuracy$country)
  sharing$zr <- z_by_country(sharing$rating, sharing$country)
  out$fig4a <- list(accuracy = metan(statsby(accuracy, zr ~ real), "real"),
                    sharing = metan(statsby(sharing, zr ~ real), "real"))
  out$fig4b <- metan(statsby(rbind(accuracy, sharing), zr ~ real * justacc), "real:justacc")
  importance <- c("imp_acc", "imp_sur", "imp_int", "imp_pol", "imp_fun")
  out$fig4c <- lapply(wide[importance], table)

  # 223–258, 520–540. All arms including Accuracy. The interaction and its
  # standard error are both divided by Sharing's veracity coefficient.
  cat("Figure 5 country fits and pooling\n")
  intervention <- statsby(long, rating ~ real * prompt + real * tips + real * justacc)
  out$fig5 <- list(prompt = metan(intervention, "real:prompt", "real"),
                   tips = metan(intervention, "real:tips", "real"))
  out$fig5_country_models <- intervention
  justacc <- vapply(intervention, function(fit) fit$b[["real:justacc"]], numeric(1))
  out$fig5b <- cor.test(justacc, out$fig5$prompt$countries$b)$estimate
  out$figS11c <- cor.test(justacc, out$fig5$tips$countries$b)$estimate

  cells <- aggregate(cbind(rating, real) ~ item_num + condition + country, long, mean)
  cells[c("rating", "real")] <- lapply(cells[c("rating", "real")], stata_float)
  cells$IC <- cells$item_num + as.integer(cells$country) * 1000
  ratings <- tidyr::pivot_wider(cells[c("IC", "country", "item_num", "condition", "rating")],
                                names_from = "condition", values_from = "rating",
                                names_prefix = "rating")
  ratings$promptEffect <- stata_divide(ratings$rating2 - ratings$rating1, ratings$rating1)
  ratings$tipsEffect <- stata_divide(ratings$rating4 - ratings$rating1, ratings$rating1)
  ratings$perceivedAcc <- ratings$rating3
  headline_means <- aggregate(cbind(promptEffect, perceivedAcc) ~ item_num, ratings, mean)
  out$fig5c <- cor.test(headline_means$promptEffect, headline_means$perceivedAcc)$estimate

  # 260–269, 625–639. reg, beta reports standardised slopes in addition to
  # the unstandardised _b and _se used by statsby and metan.
  treatment <- wide[wide$condition %in% c(2, 4), ]
  out$helpfulness <- metan(statsby(treatment, trhelp ~ condition, FALSE), "condition")
  out$likeability <- with(treatment, table(trlike, condition))
  by_treatment_country <- list(treatment$condition, treatment$country)
  out$figS13b <- lapply(treatment[c("trhelp", "trlike")], function(values) {
    aggregate(values, by_treatment_country, function(x) {
      observed <- x[!is.na(x)]
      c(mean = mean(observed), sem = sd(observed) / sqrt(length(observed)))
    })
  })

  # 273–316. Descriptive output and survey-flow tables.
  out$method_tabs <- lapply(wide[c("no", "pass_screener1", "pass_screener2", "pass_attention1")], table)
  out$method_duration <- summary(wide$duration[wide$complete])
  out$method_demographics <- lapply(wide[c("age", "female")], summary)
  md <- paste0(substr(wide$startdate, 6, 7), substr(wide$startdate, 9, 10))
  out$figS1 <- with(wide, table(md[tookpart], country[tookpart]))
  out$tableS2 <- lapply(split(wide, wide$country), function(data) {
    with(data, c(Initial_N = nrow(data), Mobile = sum(mobile, na.rm = TRUE),
      Pass_filter1 = sum(pass_screener1, na.rm = TRUE),
      Pass_filter2 = sum(pass_screener2, na.rm = TRUE), Pass_filter3 = sum(social, na.rm = TRUE),
      Pass_filters = sum(!is.na(pass_attention1)), Pass_att1 = sum(pass_attention1, na.rm = TRUE),
      at_least_1 = sum(tookpart), complete_task = sum(complete),
      minute = median(duration[complete] / 60, na.rm = TRUE),
      complete_crt = sum(!is.na(pass_attention2)), Pass_att2 = sum(pass_attention2, na.rm = TRUE),
      complete_demo = sum(!is.na(minority))))
  })
  country_means <- function(data, columns) {
    aggregate(data[columns], list(country = data$country), mean, na.rm = TRUE)
  }
  out$tableS3 <- country_means(wide, c("fb", "tw", "sn", "ig", "wh", "ti", "ot", "no",
                                       "political", "sports", "celebrity", "science", "business",
                                       "other", "none"))
  out$tableS4 <- country_means(wide, c("crt", "crti", "crtw", "vaccine1", "vaccine2", "nfc",
                                       "risk", "trust", "ses", "dummyminority", "believe", "cues",
                                       "tested", "urbanrural", "urchild"))
  out$figS2 <- lapply(wide[importance], function(x) table(wide$country, x))
  out$figS3 <- with(wide, table(country[tookpart], ageq[tookpart], sex[tookpart]))
  out$tableS5 <- country_means(wide[which(wide$age > 24 & wide$age < 65), ], "college")

  # 318–351. Country indices and country-level Pearson correlations.
  lookup <- country_means(long, indices)
  correlate_indices <- function(fits, term) {
    effects <- vapply(fits, function(fit) coefficient(fit$b, term), numeric(1))
    effects <- effects[as.character(lookup$country)]
    lapply(lookup[indices], function(x) {
      test <- cor.test(effects, x)
      c(r = unname(test$estimate), p = test$p.value)
    })
  }
  out$tableS6a <- list(accuracy = correlate_indices(statsby(accuracy, rating ~ real), "real"),
                       sharing = correlate_indices(statsby(sharing, rating ~ real), "real"),
                       difference = correlate_indices(intervention, "real:justacc"))

  # 353–403. Run the active quadratic-with-controls Table S7 commands.
  out$tableS7 <- lapply(setNames(c("znfc", "zage", "zses"), c("znfc", "zage", "zses")),
                          function(measure) {
    accuracy$q <- stata_float(accuracy[[measure]]^2)
    fits <- individual_model(accuracy, measure, c("q", individual_controls(measure)))
    list(linear = metan(fits, paste0("real:", measure)), quadratic = metan(fits, "real:q"))
  })
  # 405–451. Extremity models and vaccine-false headline moderation.
  extremes <- paste0("zx", c("nfc", "imp_acc", "cues", "trust", "wvs250", "wvs108",
                            "wvs106", "wvs176", "vaccine1", "risk"))
  out$figS7 <- lapply(setNames(extremes, extremes), function(extreme) {
    measure <- sub("^zx", "z", extreme)
    metan(individual_model(accuracy, measure, c(extreme, controls)), paste0("real:", extreme))
  })
  vaccine <- accuracy
  vaccine$vaccine_fake_headline <- as.integer(vaccine$item_num %in% c(1, 3, 4, 5, 7, 12, 13, 18, 21, 28, 29))
  vaccine$novaccine_fake_headline <- as.integer(vaccine$vaccine_fake_headline == 0 & vaccine$real == 0)
  vaccine$rating <- -vaccine$rating
  vaccine_fits <- statsby(vaccine, interactions(c("vaccine_fake_headline", "novaccine_fake_headline"),
                                                 c("zvaccine1", controls)))
  out$figS8 <- list(vaccine = metan(vaccine_fits, "vaccine_fake_headline:zvaccine1"),
                     nonvaccine = metan(vaccine_fits, "novaccine_fake_headline:zvaccine1"))
  out$figS9 <- mean_by_veracity(sharing)
  out$figS10 <- fit_individual(sharing)

  # 520–552. The other S11 blocks refer to absent false and rating_4 variables.
  out$figS11_false <- list(prompt = metan(intervention, "prompt"), tips = metan(intervention, "tips"))
  warning("Original Stata line 528 refers to undefined false; S11 true-headline branch cannot run.")
  warning("Original Stata lines 546–547 refer to rating_4, rating_1, rating_3 after creating rating4, rating1, rating3; S11d cannot run.")

  # 554–623. Separate indicator-by-measure products, including manually
  # generated veracity-by-treatment indicators. The uncontrolled list repeats college.
  indicators <- c("real", "prompt", "tips", "justacc", "rXprompt", "rXtips", "rXjustacc")
  moderator_model <- function(measure, covariates) {
    fits <- statsby(long, interactions(indicators, c(measure, covariates)))
    # reformulate orders the interaction as indicator:measure.
    list(prompt = metan(fits, paste0("rXprompt:", measure)),
         tips = metan(fits, paste0("rXtips:", measure)))
  }
  cat("Supplementary moderation models\n")
  out$figS12ab <- setNames(lapply(individual, function(x) moderator_model(x, individual_controls(x))), individual)
  uncontrolled <- append(individual, "zcollege", after = 0)
  out$figS12cd <- setNames(lapply(uncontrolled, moderator_model, covariates = character()), uncontrolled)

  # 641–659. Only the prompt regression is active.
  for (measure in c("tipsEffect", "promptEffect", "perceivedAcc")) {
    ratings[[paste0("zr_", measure)]] <- z_by_country(ratings[[measure]], ratings$country)
  }
  out$figS14 <- metan(statsby(ratings, zr_perceivedAcc ~ zr_promptEffect, FALSE), "zr_promptEffect")
  out
}
