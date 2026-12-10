add_lm <- function(prefix, fit, term) {
  tab <- coef(summary(fit))
  interval <- confint(fit, term)
  add_stats(prefix, c(b = tab[term, 1], se = tab[term, 2], p = tab[term, 4],
                      ci_lo = interval[1], ci_hi = interval[2]))
  row_flow[[length(row_flow) + 1L]] <<- list(
    stage = stage, step = prefix, n = nobs(fit))
}

add_descriptives <- function(prefix, outcome, condition, labels) {
  for (label in names(labels)) {
    x <- outcome[which(condition == labels[[label]])]
    add_stats(paste0(prefix, "_", label), c(mean = mean(x, na.rm = TRUE), sd = sd(x, na.rm = TRUE)))
  }
}

add_pairwise <- function(prefix, fit, contrast) {
  tab <- as.data.frame(emmeans::emmeans(fit, pairwise ~ Diversity.f)$contrasts)
  row <- tab[tab$contrast == contrast, ]
  stopifnot(nrow(row) == 1L)
  add_stats(prefix, c(df = row$df, t = row$t.ratio, p = row$p.value))
}

# The manuscript gives d as a magnitude. Only Study 4's script calls cohen.d.
pair_d <- function(outcome, condition, levels) {
  selected <- which(condition %in% levels & !is.na(outcome))
  abs(effsize::cohen.d(outcome[selected], droplevels(factor(condition[selected])))$estimate)
}

add_deterministic <- function() {
  if (stage == "s1") {
    add("s1_n_total", nrow(e$GSS))
    wave <- table(e$GSS$`Gss year for this respondent`)
    for (year in names(wave)) add(paste0("s1_n_", year), as.integer(wave[[year]]))
    add_lm("s1_aa_lin", e$AA_Attitudes_Time, "Year_c")
    add_lm("s1_aa_quad", e$AA_Attitudes_TimeSq, "YearSq_c")
    add_lm("s1_aa_quad_ctrl", e$AA_Attitudes_TimeSqCov, "YearSq_c")
    add_lm("s1_zs_lin", e$AA_WhitesHurt_Time, "Year_c")
    add_lm("s1_zs_quad", e$AA_WhitesHurt_TimeSq, "YearSq_c")
    add_lm("s1_zs_lin_ctrl", e$AA_WhitesHurt_TimeCov, "Year_c")
    return(invisible(NULL))
  }
  if (stage == "meta") {
    stacked <- Filter(function(x) identical(x$object, "WR") && x$line == 32L, row_flow)
    add("meta_n_total", stacked[[1L]]$n)
    add("meta_k_studies", length(unique(e$WR_CBMC$Study)))
    return(invisible(NULL))
  }
  dataset <- e[[sub("^s", "WR", stage)]]
  if (is.data.frame(dataset)) add(paste0(stage, "_n"), nrow(dataset))
  if (stage == "s4") {
    # The author switches Diversity.f from factor to numeric after the manipulation check.
    # Use the factor from the original aov call for the original Welch test and d.
    frame <- model.frame(e$GD_Valued_aov)
    test <- stats::oneway.test(GD_Valued ~ Diversity.f, var.equal = FALSE, data = frame)
    add_stats("s4_gdval", c(df1 = unname(test$parameter[1]), df2 = unname(test$parameter[2]),
                           f = unname(test$statistic), p = test$p.value,
                           d = pair_d(frame$GD_Valued, frame$Diversity.f, c(-0.5, 0.5))))
    add_descriptives("s4_gdval", frame$GD_Valued, frame$Diversity.f, c(mc = 0.5, cb = -0.5))
  }
  if (stage == "s5") {
    frame <- model.frame(e$GD_Valued_aov)
    add_flow("WR5", subset(dataset, Diversity %in% c(1, 2)), 92L,
             "colorblind and multicultural after parent-frame exclusions")
    add_pairwise("s5_gdval", e$GD_Valued_aov, "1 - 2")
    add_descriptives("s5_gdval", frame$GD_Valued, frame$Diversity.f, c(mc = 2, cb = 1))
    add("s5_gdval_d", pair_d(frame$GD_Valued, frame$Diversity.f, 1:2))
  }
  if (stage == "s6") {
    frame <- model.frame(e$Whites_Included_aov)
    add("s6_n_mc_exc", nrow(e$WR6_MCEMC))
    add_flow("WR6", subset(dataset, Diversity %in% c(1, 2)), 103L,
             "colorblind and multicultural after parent-frame exclusions")
    add_flow("WR6", subset(dataset, Diversity %in% c(2, 4)), 103L,
             "multicultural and exclusive multicultural after parent-frame exclusions")
    add_pairwise("s6_incl_cm", e$Whites_Included_aov, "1 - 2")
    add_pairwise("s6_incl_exc", e$Whites_Included_aov, "2 - 4")
    add_descriptives("s6_incl", frame$Whites_Included, frame$Diversity.f, c(exc = 4, mc = 2))
    add("s6_incl_exc_d", pair_d(frame$Whites_Included, frame$Diversity.f, c(2, 4)))
  }
}
