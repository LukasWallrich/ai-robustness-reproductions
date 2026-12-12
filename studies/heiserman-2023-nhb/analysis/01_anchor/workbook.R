# Columns H:S of each group-summary block, then E:V of its synthesis block.
mini_meta <- function(inputs, weight_n = inputs[c("n1", "n2")]) {
  with(inputs, {
    pooled_sd <- sqrt(((n1 - 1) * sd1^2 + (n2 - 1) * sd2^2) / (n1 + n2 - 2))
    d <- (mean1 - mean2) / pooled_sd
    n <- weight_n$n1 + weight_n$n2
    variance <- n / (weight_n$n1 * weight_n$n2) + d^2 / (2 * n)
    weight <- 1 / sqrt(variance)^2
    pooled <- sum(weight * d) / sum(weight)
    se <- sqrt(1 / sum(weight))
    z <- pooled / se
    list(inputs = inputs, weight_n = weight_n,
         by_study = data.frame(d = d, se = sqrt(variance), weight = weight),
         pooled = list(d = pooled, se = se, z = z, p = 2 * pnorm(-abs(z)),
                       ci_lo = pooled - 1.96 * se, ci_hi = pooled + 1.96 * se))
  })
}

workbook_contrast <- function(path, sheet, first_row, n_studies, summary_offset) {
  read_block <- function(left, right, first, last) {
    as.data.frame(readxl::read_excel(path, sheet = sheet,
                                    range = sprintf("%s%d:%s%d", left, first, right, last),
                                    col_types = "numeric", col_names = FALSE, .name_repair = "unique_quiet"))
  }
  last_row <- first_row + n_studies - 1
  inputs <- read_block("B", "G", first_row, last_row)
  names(inputs) <- c("n1", "mean1", "sd1", "n2", "mean2", "sd2")
  synthesis_row <- first_row + summary_offset
  cache <- read_block("B", "V", synthesis_row, synthesis_row + n_studies - 1)
  # C:D in the synthesis use their own entries, even when they differ from B:E above.
  result <- mini_meta(inputs, setNames(cache[2:3], c("n1", "n2")))
  cached <- unlist(cache[1, 17:21], use.names = FALSE)
  checked <- unlist(result$pooled[c("d", "se", "z", "ci_lo", "ci_hi")], use.names = FALSE)
  result$cache_max_abs_difference <- max(abs(c(cache[[1]] - result$by_study$d,
                                               cache[[13]] - result$by_study$weight,
                                               cached - checked)))
  result
}

translate_workbook <- function(path) {
  sheets <- readxl::excel_sheets(path)
  contrasts <- c("dis_ctrl", "adv_ctrl", "dis_adv")
  result <- lapply(seq_along(sheets), function(i) {
    if (i <= 3) {
      rows <- c(4L, 20L, 36L)
      n <- 5L
      offset <- 7L
    } else {
      rows <- c(4L, 16L, 28L)
      n <- 3L
      offset <- 5L
    }
    setNames(lapply(rows, function(row) workbook_contrast(path, sheets[i], row, n, offset)), contrasts)
  })
  setNames(result, sheets)
}

rebuild_meta <- function(workers) {
  analytic <- subset(workers, sample == 1 & !is.na(cond))
  analytic$effort <- ifelse(analytic$study <= 2, analytic$tokens, log(analytic$numbersearches))
  group <- function(study_id, condition) {
    x <- with(analytic, effort[study == study_id & cond == condition])
    c(n = sum(!is.na(x)), mean = mean(x, na.rm = TRUE), sd = sd(x, na.rm = TRUE))
  }
  comparison <- function(a, b) {
    inputs <- do.call(rbind, lapply(1:5, function(study_id) {
      c(group(study_id, a), group(study_id, b))
    }))
    inputs <- as.data.frame(inputs)
    names(inputs) <- c("n1", "mean1", "sd1", "n2", "mean2", "sd2")
    mini_meta(inputs)
  }
  list(dis_ctrl = comparison(3, 1), adv_ctrl = comparison(2, 1), dis_adv = comparison(3, 2))
}
