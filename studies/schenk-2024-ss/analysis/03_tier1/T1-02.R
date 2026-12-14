run_check <- function() {
  main <- absence(anchors)
  crossed <- jsonlite::read_json("results/tier1/T1-01.json")
  stopifnot(crossed$execution_status == "complete", crossed$checks_sha256 == sha)
  cells <- lapply(names(main), function(k) {
    a <- if (startsWith(k, "m1")) anchors$M1 else anchors$M2
    z <- main[[k]]
    c(cell(z, z, a, failed = if (!is.finite(z$df)) "Nonfinite pooled df"),
      list(crossed = crossed$crossed_absence[[k]]))
  })
  names(cells) <- names(main)
  other <- lapply(anchors, function(a) list(
    serial_vs_female = benchmark(contrast(a, c(serialnr = 1))),
    male_vs_serial = benchmark(contrast(a, c(agent_male = 1, serialnr = -1)))))
  other$M1$male_vs_female <- benchmark(contrast(anchors$M1, c(agent_male = 1)))
  other$M1$names_vs_serial <- benchmark(contrast(anchors$M1, c(agent_male = .5, serialnr = -1)))
  n <- sum(obs$ent_hum)
  u <- c(1, 11, 15, 17)
  power <- pf(qf(.95, u, n-u-1), u, n-u-1, ncp = n * .02, lower.tail = FALSE)
  list(n_rows = nrow(obs), ai_rows = sum(obs$ent_ai), cells = cells, additional = other,
       observed_sd = sd(obs$acceptance, na.rm = TRUE),
       power = data.frame(n = n, slopes = u, f_squared = .02, alpha = .05, power = power))
}
