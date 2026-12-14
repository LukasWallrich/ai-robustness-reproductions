run_check <- function() {
  d <- obs[!is.na(obs$acceptance), ]
  data <- list(M1 = list(d), M2 = ai(list(d)))
  forms <- lapply(models, no_controls)
  counts <- Map(function(f, s) sum(!complete.cases(s[[1]][all.vars(f)])), forms, data)
  stopifnot(nrow(d) == 3467, all(unlist(counts) == 0))
  fits <- Map(mixed, forms, data)
  variation <- lapply(slices, function(s) {
    v <- sapply(c("income_ppp", "education_years", "hhincome"), function(k)
      tapply(s[[k]], s$rowid, function(x) length(unique(x)) > 1))
    as.list(c(colSums(v), any_field = sum(rowSums(v) > 0)))
  })
  list(n_rows = nrow(d), ai_rows = sum(d$ent_ai), incomplete = counts,
       cells = list(m1_human_no_controls = cell(human, contrast(fits$M1, c(ent_hum = 1)), fits$M1),
                    m2_status_no_controls = cell(status, contrast(fits$M2, c(status_high = 1)), fits$M2)),
       absence = absence(fits), within_person_variation = variation,
       diagnostics = lapply(fits, "[[", "diagnostics"))
}
