first_model <- function(f, data) {
  fixed <- update(nobars(f), . ~ . - vignette_order)
  run <- function(form) {
    fits <- lapply(data, function(d) lm(form, d))
    ranks <- do.call(rbind, lapply(fits, function(m)
      data.frame(rank = m$rank, columns = ncol(model.matrix(m)), aliased = anyNA(coef(m)))))
    list(fits = fits, pass = all(ranks$rank == ranks$columns & !ranks$aliased), ranks = ranks)
  }
  a <- run(fixed)
  if (!a$pass) {
    primary <- a$ranks
    a <- run(no_controls(fixed))
    a$primary <- primary
    a$fallback <- c("F-controls" = "rank gate")
  }
  a
}
first_block <- function(d) {
  d <- d[order(d$rowid, d$vignette_order), ]
  new <- d$vignette_order == 1 | d$situation != c(NA, head(d$situation, -1))
  d[new, ]
}
run_check <- function() {
  first <- lapply(slices, function(d) d[d$vignette_order == 1, ])
  block <- lapply(slices, first_block)
  ai_first <- ai(first)
  ai_block <- ai(block)
  a <- first_model(m1, first)
  b <- mixed(m1, block)
  af <- first_model(models$M2, ai_first)
  ab <- mixed(models$M2, ai_block)
  n_ai <- sum(first[[1]]$ent_ai)
  n_human <- sum(first[[1]]$ent_hum)
  count_ok <- min(n_ai, n_human) >= 100
  consecutive <- mean(vapply(split(first_block(obs)$situation, first_block(obs)$rowid),
                             function(x) !anyDuplicated(x), TRUE))
  h <- hc <- cp <- NULL
  if (a$pass) {
    h <- cr2(a, first, "ent_hum")
    cp <- cr2(a, first, "ent_cp")
    hc <- pool(vapply(a$fits, function(f) coef(f)["ent_hum"], 0.0),
               vapply(a$fits, function(f) sandwich::vcovHC(f, type = "HC2")["ent_hum", "ent_hum"], 0.0),
               df.residual(a$fits[[1]]))
  }
  fail <- if (!count_ok) "Insufficient AI or human first exposures" else if (!a$pass) "Aliased first-position model after removing controls"
  fv <- cell(human, h, failed = fail, cause = if (!count_ok) "insufficient_data" else "nonidentified",
             fallback = a$fallback, gate = list(count = count_ok, full_rank = a$pass))
  fb <- cell(human, contrast(b, c(ent_hum = 1)), b,
             failed = if (consecutive < .99) "Situation blocks lack consecutive positions",
             cause = if (consecutive < .99) "unavailable_inputs" else "failed_diagnostics",
             gate = list(consecutive_share = consecutive))
  list(n_rows = nrow(obs), cells = list(first_vignette = fv, first_in_block = fb),
       first_vignette = list(n_rows = nrow(first[[1]]), ai_rows = n_ai, human_rows = n_human,
         ranks = a$ranks, primary_ranks = a$primary, human_hc2 = hc, program = cp,
         ai_status = if (af$pass) cr2(af, ai_first, "status_high"),
         ai_ranks = af$ranks, ai_primary_ranks = af$primary),
       first_in_block = list(n_rows = nrow(block[[1]]), ai_rows = nrow(ai_block[[1]]),
         program = contrast(b, c(ent_cp = 1)), ai_status = contrast(ab, c(status_high = 1)),
         diagnostics = b$diagnostics, ai_diagnostics = ab$diagnostics))
}
