figure3_summary <- function(women, men) {
  stopifnot(identical(women$Tenure, men$Tenure))
  overlap <- women$LowerCI <= men$UpperCI & men$LowerCI <= women$UpperCI
  start_overlap <- women$Tenure[which(overlap)[1]]
  cross <- women$Tenure[which(women$PercentRunning >= men$PercentRunning)[1]]
  list(
    year = women$Tenure,
    female_probability_pct = women$PercentRunning,
    male_probability_pct = men$PercentRunning,
    interval_overlap = overlap,
    overlap_is_paper_rule = TRUE,
    target_years = list(
      s1_fig3_ci_overlap_first_year = start_overlap,
      s1_fig3_caption_gap_last_year = start_overlap - 1L,
      s1_fig3_text_gap_last_year = start_overlap - 1L,
      s1_recap_nonsig_first_year = start_overlap,
      s1_fig3_close_exp_lo = cross - 1L,
      s1_fig3_close_exp_hi = cross,
      s1_recap_substantive_gap_exp_cutoff = cross
    )
  )
}

read_stata_margins <- function(log_lines) {
  starts <- grep("^\\s*_at\\s*\\|", log_lines)
  if (!length(starts)) return(NULL)
  table_lines <- log_lines[seq.int(tail(starts, 1L), length(log_lines))]
  lines <- grep("^\\s*[0-9]+\\s+\\|", table_lines, value = TRUE)
  lines <- sub("\\|", " ", lines)
  fields <- strsplit(trimws(lines), "[[:space:]]+")
  fields <- fields[lengths(fields) == 7L]
  if (length(fields) != 44L) return(NULL)
  margins <- suppressWarnings(matrix(as.numeric(unlist(fields)), ncol = 7, byrow = TRUE))
  if (anyNA(margins[, c(1, 2, 6, 7)]) || !all(margins[, 1] == seq_len(44))) return(NULL)
  # The do-file varies experience from 1 to 22, within Gender 0 and then 1.
  frame <- data.frame(Tenure = rep(1:22, 2), PercentRunning = 100 * margins[, 2],
                      LowerCI = 100 * margins[, 6], UpperCI = 100 * margins[, 7])
  figure3_summary(frame[23:42, ], frame[1:20, ])
}

translate_figure3 <- function(data_path, plot_path) {
  # 1: use gender_study1_cleaned_data.dta
  data <- haven::read_dta(data_path)

  # 3–4: encode Name and State in Stata string-sort order, starting at 1.
  encode <- function(x) match(x, sort(unique(x[nzchar(x)]), method = "radix"))
  data$id <- encode(data$Name)
  data$Stateid <- encode(data$State)

  # 6: cloglog with the gender-specific quadratic and clustering by name.
  fit <- stats::glm(
    WasCandidateEither ~ Gender * TotalYearsServiceNoEBLD +
      Gender * I(TotalYearsServiceNoEBLD^2) + isLtGov + isAG + isSecState +
      WasHouse + WasLtGov + WasAG + WasSecState + SenEvent + TotalIncumbents +
      NumberOpportunities + Year + factor(Stateid),
    family = stats::binomial(link = "cloglog"), data = data[!is.na(data$id), ]
  )
  stopifnot(fit$converged, all(is.finite(stats::coef(fit))))
  covariance <- sandwich::vcovCL(fit, cluster = ~ id, type = "HC0", cadjust = TRUE)

  # 8: margins, at(TotalYearsServiceNoEBLD = (1(1)22) Gender = (0 1)) atmeans
  margins <- expand.grid(Tenure = 1:22, Gender = 0:1, KEEP.OUT.ATTRS = FALSE)
  design_means <- colMeans(stats::model.matrix(fit))
  design <- matrix(rep(design_means, each = nrow(margins)), nrow = nrow(margins),
                   dimnames = list(NULL, names(design_means)))
  design[, "Gender"] <- margins$Gender
  design[, "TotalYearsServiceNoEBLD"] <- margins$Tenure
  design[, "I(TotalYearsServiceNoEBLD^2)"] <- margins$Tenure^2
  design[, "Gender:TotalYearsServiceNoEBLD"] <- margins$Gender * margins$Tenure
  design[, "Gender:I(TotalYearsServiceNoEBLD^2)"] <- margins$Gender * margins$Tenure^2
  eta <- drop(design %*% stats::coef(fit))
  probability <- fit$family$linkinv(eta)
  gradient <- design * fit$family$mu.eta(eta)
  se <- sqrt(rowSums((gradient %*% covariance) * gradient))
  stopifnot(all(is.finite(probability)), all(is.finite(se)))
  half_width <- stats::qnorm(0.975) * se
  margins$PercentRunning <- 100 * probability
  margins$SE <- 100 * se
  margins$LowerCI <- 100 * (probability - half_width)
  margins$UpperCI <- 100 * (probability + half_width)

  # 9: marginsplot over all 22 years, with the two groups and pointwise CIs.
  plot <- ggplot2::ggplot(margins, ggplot2::aes(
    Tenure, PercentRunning, colour = factor(Gender, labels = c("Men", "Women"))
  )) +
    ggplot2::geom_line() +
    ggplot2::geom_point() +
    ggplot2::geom_errorbar(ggplot2::aes(ymin = LowerCI, ymax = UpperCI), width = 0.2) +
    ggplot2::labs(x = "Years of experience", y = "Predicted probability (%)", colour = "Gender")
  ggplot2::ggsave(plot_path, plot, width = 8, height = 5)

  plotted <- margins[margins$Tenure <= 20, ]
  summary <- figure3_summary(plotted[plotted$Gender == 1, ], plotted[plotted$Gender == 0, ])
  list(summary = summary, margins_pct = margins, n = stats::nobs(fit))
}
