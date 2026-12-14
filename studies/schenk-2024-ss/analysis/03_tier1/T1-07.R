screen <- function(ids) {
  keep <- lapply(slices, function(d) d[!d$rowid %in% ids, ])
  fits <- list(M1 = mixed(m1, keep), M2 = mixed(models$M2, ai(keep)))
  list(fits = fits, results = c(list(m2_status = contrast(fits$M2, c(status_high = 1))), absence(fits)),
       counts = list(excluded = length(ids), n_rows = nrow(keep[[1]]), ai_rows = sum(keep[[1]]$ent_ai),
                     too_few_to_change = length(ids) < 6))
}
run_check <- function() {
  times <- obs$timer_page_submit
  stopifnot(all(is.finite(times) & times > 0))
  relative <- ave(times, obs$profile, FUN = median) / times
  groups <- split(seq_len(nrow(obs)), obs$rowid)
  flags <- do.call(rbind, lapply(groups, function(i) {
    y <- obs$acceptance[i]
    data.frame(id = obs$rowid[i[1]], deck = obs$deck_nr[i[1]],
               identical_timer = length(unique(times[i])) == 1,
               speeder = median(relative[i]) >= 2,
               straightliner = !anyNA(y) && length(y) == 6 && length(unique(y)) == 1)
  }))
  flags$either <- flags$speeder | flags$straightliner
  union_fit <- screen(flags$id[flags$either])
  same <- mean(flags$identical_timer)
  timer_ok <- same < .90
  speed <- screen(flags$id[flags$speeder])
  straight <- screen(flags$id[flags$straightliner])
  selected <- if (timer_ok) union_fit else straight
  steps <- if (!timer_ok) c("F-straightline" = "timer gate")
  baseline <- c(list(m2_status = status), absence(anchors))
  cells <- lapply(names(baseline), function(k) {
    m <- if (startsWith(k, "m1")) "M1" else "M2"
    z <- cell(baseline[[k]], selected$results[[k]], selected$fits[[m]], fallback = steps,
              gate = list(timer = timer_ok), failed = if (!union_fit$fits[[m]]$pass) "Union fit failed G-fit after refit")
    z$speeder_only <- speed$results[[k]]
    z$straightliner_only <- straight$results[[k]]
    z
  })
  names(cells) <- paste0(names(baseline), "_screened")
  screens <- list(either = union_fit, speeder = speed, straightliner = straight)
  list(n_rows = selected$counts$n_rows, ai_rows = selected$counts$ai_rows, cells = cells,
       identical_timer_share = same, counts = lapply(screens, "[[", "counts"),
       by_deck = aggregate(cbind(speeder, straightliner, either, identical_timer) ~ deck, flags, sum),
       diagnostics = lapply(screens, function(x) lapply(x$fits, "[[", "diagnostics")))
}
