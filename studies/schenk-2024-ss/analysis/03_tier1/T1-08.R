run_check <- function() {
  gaps <- list(
    human_minus_outcome = c(ent_hum = 1, outcome_neg = 1),
    human_minus_bias = c(ent_hum = 1, bias_yes = 1),
    human_minus_twice_transparency = c(ent_hum = 1, transp_yes = -2),
    outcome_minus_rank_ai = c(outcome_neg = -1, status_high = -1),
    bias_minus_rank_ai = c(bias_yes = -1, status_high = -1),
    transparency_minus_rank_ai = c(transp_yes = 1, status_high = -1),
    performance_sum_minus_status_sum = c(outcome_neg = -1, bias_yes = -1, transp_yes = 1,
                                         ent_hum = -1, status_high = -1))
  signs <- c(ent_hum = 1, status_high = 1, outcome_neg = -1, bias_yes = -1, transp_yes = 1)
  components <- lapply(anchors, function(a) {
    terms <- intersect(names(signs), names(fixef(a$fits[[1]])))
    setNames(lapply(terms, function(k) contrast(a, setNames(1, k))), terms)
  })
  cells <- lapply(names(gaps), function(k) {
    model <- if (endsWith(k, "_ai")) "M2" else "M1"
    L <- gaps[[k]]
    z <- contrast(anchors[[model]], L)
    correct <- all(vapply(names(L), function(t) components[[model]][[t]]$estimate * signs[t] > 0, TRUE))
    failure <- if (!correct) "Component sign differs from claimed direction" else if (z$se^2 <= 0) "Nonpositive variance"
    cell(z, bonf(z, if (k == "performance_sum_minus_status_sum") 1 else 3),
         anchors[[model]], failed = failure, cause = if (!correct) "nonidentified" else "failed_diagnostics",
         gate = list(component_signs = correct, positive_variance = z$se^2 > 0))
  })
  names(cells) <- names(gaps)
  list(n_rows = nrow(obs), ai_rows = sum(obs$ent_ai), cells = cells, components = components,
       performance_sum = contrast(anchors$M1, c(outcome_neg = -1, bias_yes = -1, transp_yes = 1)),
       status_sum = contrast(anchors$M1, c(ent_hum = 1, status_high = 1)))
}
