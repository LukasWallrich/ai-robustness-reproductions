# Change only the origin of the four binary dimensions.
binary <- c(status_high = "status01", outcome_neg = "outcome01",
            transp_yes = "transp01", bias_yes = "bias01")
recoded <- function(d) {
  d[unname(binary)] <- d[names(binary)] - 1
  d
}
check_recode <- function(a) {
  terms <- names(fixef(anchors$M1$fits[[1]]))[-1]
  do.call(rbind, lapply(terms, function(k) {
    before <- contrast(anchors$M1, setNames(1, k))
    term <- if (k %in% names(binary)) binary[[k]] else k
    after <- contrast(a, setNames(1, term))
    delta <- abs(after$estimate - before$estimate)
    tol <- max(.001 * abs(before$estimate), .01 * before$se)
    data.frame(term = k, difference = delta, tolerance = tol, pass = delta <= tol)
  }))
}
scope_weights <- function(agent, o, t, b) {
  w <- c(1, .5, .5, 1/3, 1/3, o, t, b)
  setNames(w, c(agent, paste0(agent, ":", c("status01", "agent_male", "sit_med", "sit_job",
                                             "outcome01", "transp01", "bias01"))))
}
slopes <- function(a, status_var) {
  S <- setNames(1, status_var)
  H <- setNames(1, paste0("ent_hum:", status_var))
  P <- setNames(1, paste0("ent_cp:", status_var))
  lapply(list(ai = S, human = c(S, H), program = c(S, P), human_minus_ai = H,
              program_minus_ai = P, human_minus_program = c(H, -P)), function(L) contrast(a, L))
}
aic_pair <- function(reduced, full) {
  r <- vapply(reduced$fits, AIC, 0.0)
  f <- vapply(full$fits, AIC, 0.0)
  list(reduced = mean(r), full = mean(f), full_minus_reduced = mean(f - r))
}
run_check <- function() {
  rec <- lapply(slices, recoded)
  rec_m1 <- update(m1, . ~ . - status_high - outcome_neg - transp_yes - bias_yes +
                         status01 + outcome01 + transp01 + bias01)
  m5 <- update(m1, . ~ . + ent_hum:status_high + ent_cp:status_high)
  m5_01 <- update(rec_m1, . ~ . + ent_hum:status01 + ent_cp:status01)
  full <- acceptance ~ (ent_hum + ent_cp) * (status01 + agent_male + outcome01 +
          transp01 + bias01 + sit_med + sit_job) + serialnr + ent_cp:serialnr +
          gender_male + gender_other + education_years + age + hhincome +
          country_ger + country_swiaut + vignette_order + (1 | rowid)
  reduced <- update(full, . ~ . - ent_hum:status01 - ent_cp:status01)
  fits <- list(recode = mixed(rec_m1, rec), M5 = mixed(m5, slices), M5_01 = mixed(m5_01, rec),
               full = mixed(full, rec), reduced = mixed(reduced, rec),
               ML_M1 = mixed(m1, slices, FALSE), ML_M5 = mixed(m5, slices, FALSE),
               ML_reduced = mixed(reduced, rec, FALSE), ML_full = mixed(full, rec, FALSE))
  gate <- check_recode(fits$recode)
  reason <- if (!all(gate$pass)) "Recoded M1 slopes exceeded the tolerance"
  cells <- list()
  for (o in 0:1) for (t in 1:0) for (b in 0:1) {
    key <- paste(if (o) "neg" else "pos", if (t) "transp" else "opaque",
                 if (b) "biased" else "unbiased", sep = "_")
    h <- scope_weights("ent_hum", o, t, b)
    p <- scope_weights("ent_cp", o, t, b)
    cells[[key]] <- cell(human, bonf(contrast(fits$full, h), 8), fits$full, fits$recode,
                         failed = reason, gate = list(recode = all(gate$pass)))
    cells[[key]]$human_minus_program <- contrast(fits$full, c(h, -p))
  }
  H <- scope_weights("ent_hum", .5, .5, .5)
  framing <- c("ent_hum:agent_male", "ent_cp:agent_male", "ent_cp:serialnr")
  full_mi <- mice::as.mira(fits$full$fits)
  red_mi <- mice::as.mira(fits$reduced$fits)
  test <- tryCatch(mice::D1(full_mi, red_mi)$result, error = function(e) NULL)
  steps <- NULL
  if (is.null(test) || !is.finite(test[1, 1])) {
    steps <- c("F-wald" = if (is.null(test)) "D1 error" else "Nonfinite D1 statistic")
    test <- car::linearHypothesis(full_mi, c("ent_hum:status01 = 0", "ent_cp:status01 = 0"))
    wald <- list(method = "carEx", F = test$F, df1 = test[["num df"]], df2 = test[["den df"]], p = test[["Pr(>F)"]])
  } else {
    wald <- list(method = "D1", F = test[1, 1], df1 = test[1, 2], df2 = test[1, 3], p = test[1, 4])
  }
  stopifnot(wald$df1 == 2, isTRUE(all.equal(unname(wald$p), unname(pf(wald$F, 2, wald$df2, lower.tail = FALSE)))))
  before <- list(slopes = slopes(fits$M5, "status_high"), reml_aic = aic_pair(anchors$M1, fits$M5))
  after <- list(slopes = slopes(fits$full, "status01"), wald = wald,
                ml_aic = list(M1_vs_M5 = aic_pair(fits$ML_M1, fits$ML_M5),
                              agent_specific = aic_pair(fits$ML_reduced, fits$ML_full)))
  cells$status_slope_by_agent <- do.call(cell, c(list(anchor = before, alternative = after,
                              failed = reason, fallback = steps), unname(fits)))
  list(n_rows = nrow(obs), cells = cells, recode = gate,
       average_human_minus_ai = contrast(fits$full, H),
       framing = setNames(lapply(framing, function(k) contrast(fits$full, setNames(1, k))), framing),
       M5_recoded = list(human = contrast(fits$M5_01, c(ent_hum = 1)),
                         program = contrast(fits$M5_01, c(ent_cp = 1))),
       M5_original = list(human = contrast(fits$M5, c(ent_hum = 1)),
                          program = contrast(fits$M5, c(ent_cp = 1))),
       diagnostics = lapply(fits, "[[", "diagnostics"))
}
