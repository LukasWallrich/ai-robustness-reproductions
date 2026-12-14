# Run from study root with bash analysis/run.sh figures.
dir.create("manuscript/figures", showWarnings = FALSE, recursive = TRUE)
read_cells <- function(id) {
  x <- jsonlite::read_json(file.path("results/tier1", paste0(id, ".json")), simplifyVector = TRUE)
  stopifnot(x$execution_status == "complete")
  x$cells
}
forest <- function(file, groups, labels, rows) {
  stopifnot(length(rows) == 8, length(labels) == 4, length(groups) == 2)
  ci <- t(vapply(rows, "[[", numeric(2), "ci"))
  q <- vapply(rows, "[[", 0.0, "estimate")
  level <- unique(vapply(rows, "[[", 0.0, "ci_level"))
  stopifnot(length(level) == 1, all(is.finite(c(q, ci))))
  ticks <- pretty(range(0, ci), n = 5)
  width <- diff(range(ticks))
  x <- function(f) min(ticks) + f * width
  y <- c(9:6, 3:0)
  ink <- "#172126"
  png(file.path("manuscript/figures", file), width = 7.4, height = 4.5, units = "in",
      pointsize = 10, res = 300, type = "cairo", bg = "white")
  on.exit(dev.off())
  par(mar = c(3, .3, .2, .4), family = "sans", fg = ink, col = ink, xaxs = "i", yaxs = "i")
  plot.new()
  plot.window(xlim = x(c(-.79, 1.69)), ylim = c(-.65, 10.7))
  rect(x(-.79), c(9.55, 3.55), x(1.69), c(10.6, 4.6), col = "#E8ECEE", border = NA)
  text(x(-.76), c(10.07, 4.07), groups, adj = 0, font = 2)
  text(x(1.655), c(10.07, 4.07), sprintf("Estimate  [%g%% CI]", level), adj = 1, cex = .94)
  for (j in c(0, 6)) {
    segments(ticks, j - .45, ticks, j + 3.45, col = "#D9DEDF", lwd = .8)
    segments(0, j - .45, 0, j + 3.45, col = "#555F63", lty = 2, lwd = 1.2)
  }
  text(x(-.76), y, rep(labels, 2), adj = 0, cex = .96)
  segments(ci[, 1], y, ci[, 2], y, col = ink, lwd = 1.7)
  points(q, y, pch = 21, bg = ink, col = "white", lwd = .9, cex = 1.18)
  fmt <- function(x) sub("^-", "−", sprintf("%.2f", x))
  text(x(1.655), y, sprintf("%s  [%s, %s]", fmt(q), fmt(ci[, 1]), fmt(ci[, 2])), adj = 1, cex = .94)
  axis(1, at = ticks, labels = fmt(ticks), tck = -.012, mgp = c(1, .35, 0), cex.axis = .89,
       col.axis = ink, col = "#697376")
  mtext("Difference in mean acceptance (rating points)", at = x(.5), side = 1, line = 1.73)
}

cross <- read_cells("T1-01")
drop <- read_cells("T1-06")
panel <- function(a, b) {
  stopifnot(a$evidence_status == "eligible", b$evidence_status == "eligible", a$route != "F-cr2")
  list(a$anchor, a$alternative, a$deck_cr2, b$alternative)
}
forest("dependence.png", c("Human minus AI", "Top minus bottom ranking for AI"),
       c("Respondent intercept", "Profile and deck added", "Deck-clustered errors", "No respondent controls"),
       c(panel(cross$m1_human_crossed, drop$m1_human_no_controls),
         panel(cross$m2_status_crossed, drop$m2_status_no_controls)))

scope <- read_cells("T1-03")
keys <- as.vector(outer(c("pos_transp", "pos_opaque", "neg_transp", "neg_opaque"),
                        c("unbiased", "biased"), paste, sep = "_"))
forest("performance.png", c("Human minus AI, bias absent", "Human minus AI, bias present"),
       c("Positive, transparent", "Positive, opaque", "Negative, transparent", "Negative, opaque"),
       lapply(scope[keys], "[[", "alternative"))
