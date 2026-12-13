#!/usr/bin/env Rscript
# Generate schema-compliant synthetic datasets for Step 2C executability audit.
# Uses only schema_summary.md and Exp*.html (no study data accessed).

suppressPackageStartupMessages({
  library(dplyr)
})

set.seed(20261213)

out_dir <- "review/step2_synthetic"
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

# Exact 46 sequences from Exp3.html (lines 42-54)
filler_pool <- list(
  c(0,1,0,1,0,1,0,1), c(1,0,1,0,1,0,1,0), c(0,0,1,1,0,1,0,1), c(0,0,1,1,0,1,1,0),
  c(0,1,0,1,0,0,1,0), c(0,1,1,0,1,0,1,0), c(1,0,1,0,0,1,1,0), c(1,1,0,0,1,1,0,1),
  c(1,1,0,1,0,0,1,0), c(1,1,0,1,1,0,0,1), c(0,1,0,0,0,1,0,1), c(0,1,0,1,1,1,0,1),
  c(0,1,1,1,0,0,1,0), c(1,0,0,0,1,0,1,0), c(1,1,0,0,0,1,1,0), c(1,1,1,0,1,0,1,0),
  c(0,0,0,0,1,1,0,1), c(0,1,0,1,1,1,1,0), c(1,0,0,0,0,1,0,1), c(1,1,1,1,0,0,1,0),
  c(0,1,0,0,0,0,0,1), c(1,1,1,1,1,0,1,0), c(1,0,0,0,0,0,0,1), c(1,1,1,1,1,1,0,1)
)

target_pool <- list(
  list(c(0,1,0,0,1,0,1,1), c(1,0,1,1,0,1,0,0), c(0,1,0,1,0,1,0,0), c(1,0,1,0,1,0,1,1)), # 2
  list(c(0,1,0,1,0,1,1,1), c(1,0,1,0,1,0,0,0), c(0,1,0,1,1,0,0,0), c(1,0,1,0,0,1,1,1)), # 3
  list(c(0,0,1,0,1,1,1,1), c(1,1,0,1,0,0,0,0), c(0,1,0,1,0,0,0,0), c(1,0,1,0,1,1,1,1)), # 4
  list(c(0,0,1,0,0,0,0,0), c(1,1,0,1,1,1,1,1), c(0,1,0,1,1,1,1,1), c(1,0,1,0,0,0,0,0)), # 5
  list(c(0,1,0,0,0,0,0,0), c(1,0,1,1,1,1,1,1), c(1,1,0,0,0,0,0,0), c(0,0,1,1,1,1,1,1)), # 6
  list(c(0,1,1,1,1,1,1,1), c(1,0,0,0,0,0,0,0))                                          # 7
)

calc_streak <- function(bits) {
  s <- 1L
  for (j in 2:length(bits)) {
    if (bits[j] == bits[j - 1L]) s <- s + 1L else s <- 1L
  }
  s
}

fmt_seq_xiang <- function(bits) {
  paste0("[", paste(bits, collapse = ","), "]")
}

fmt_seq_rh <- function(bits) {
  paste(bits, collapse = "")
}

make_iid_exp <- function(exp_name, resp_type, subj_ids, asymmetric = FALSE) {
  rows <- vector("list", length(subj_ids) * 18L)
  idx <- 1L
  for (s in subj_ids) {
    if (!asymmetric) {
      p_red <- 0.5
    } else {
      p_red <- if (runif(1) < 0.5) 0.6 else 0.4
    }
    # Ensure both 40 and 60 terminal colours appear for asymmetric participants
    repeat {
      seqs <- lapply(1:18, function(k) rbinom(8, 1, p_red))
      gts <- sapply(seqs, function(b) {
        if (!asymmetric) 50L else if ((b[8] == 1L && p_red == 0.6) || (b[8] == 0L && p_red == 0.4)) 60L else 40L
      })
      if (!asymmetric || (any(gts == 60L) && any(gts == 40L))) break
    }
    # Participant-level bias and occasional exact-ground-truth ties
    subj_shift <- rnorm(1, mean = if (resp_type == "point") -6 else -1.5, sd = 8)
    for (tr in 1:18) {
      b <- seqs[[tr]]
      st <- calc_streak(b)
      gt <- gts[tr]
      if (resp_type == "probability") {
        if (runif(1) < 0.25) {
          rep_val <- gt  # exact tie at ground truth
        } else {
          mu <- gt + subj_shift - 0.8 * (st - 1)
          rep_val <- as.integer(round(pmin(100, pmax(0, rnorm(1, mu, 12)))))
        }
      } else {
        # Point prediction: U-shaped in streak for Exp1b synthetic realism
        p_rep <- plogis(qlogis(gt / 100) + subj_shift / 30 - 0.55 * (st - 1) + 0.06 * (st - 1)^2)
        rep_val <- as.integer(rbinom(1, 1, p_rep) * 100L)
      }
      rows[[idx]] <- data.frame(
        experiment = exp_name,
        subject = s,
        response = resp_type,
        ground_truth = gt,
        trial = tr,
        sequence = fmt_seq_xiang(b),
        streak = st,
        repetition = rep_val,
        stringsAsFactors = FALSE
      )
      idx <- idx + 1L
    }
  }
  bind_rows(rows)
}

make_exp3 <- function(n_subj) {
  rows <- vector("list", n_subj * 18L)
  idx <- 1L
  for (s in seq_len(n_subj)) {
    f_idx <- sample(seq_along(filler_pool), 12L, replace = FALSE)
    chosen <- filler_pool[f_idx]
    for (l in 1:6) {
      chosen[[12L + l]] <- target_pool[[l]][[sample(seq_along(target_pool[[l]]), 1L)]]
    }
    ord <- c(1L, sample(2:18))
    chosen <- chosen[ord]
    subj_shift <- rnorm(1, mean = -3.5, sd = 9)
    for (tr in 1:18) {
      b <- chosen[[tr]]
      st <- calc_streak(b)
      if (runif(1) < 0.20) {
        rep_val <- 50L
      } else {
        mu <- 50 + subj_shift - 0.5 * (st - 1)
        rep_val <- as.integer(round(pmin(100, pmax(0, rnorm(1, mu, 10)))))
      }
      rows[[idx]] <- data.frame(
        experiment = "Exp3",
        subject = s,
        response = "probability",
        ground_truth = 50L,
        trial = tr,
        sequence = fmt_seq_xiang(b),
        streak = st,
        repetition = rep_val,
        stringsAsFactors = FALSE
      )
      idx <- idx + 1L
    }
  }
  bind_rows(rows)
}

make_rh2023 <- function(n_bingo) {
  rows <- vector("list", n_bingo * 18L)
  idx <- 1L
  for (s in seq_len(n_bingo)) {
    f_idx <- sample(seq_along(filler_pool), 12L, replace = FALSE)
    chosen <- filler_pool[f_idx]
    types <- rep("filler", 12L)
    for (l in 1:6) {
      chosen[[12L + l]] <- target_pool[[l]][[sample(seq_along(target_pool[[l]]), 1L)]]
      types <- c(types, "target")
    }
    ord <- c(1L, sample(2:18))
    chosen <- chosen[ord]
    types <- types[ord]
    subj_shift <- rnorm(1, mean = -4.0, sd = 10)
    for (tr in 1:18) {
      b <- chosen[[tr]]
      st <- calc_streak(b)
      pred_rec <- as.integer(round(pmin(100, pmax(0, rnorm(1, 50 + subj_shift, 10)))))
      pred_raw <- if (b[8] == 1L) pred_rec else 100L - pred_rec
      rows[[idx]] <- data.frame(
        study = "2A",
        participant_id = s,
        generator = "bingo",
        rate = 50L,
        trial = tr,
        sequence = fmt_seq_rh(b),
        type = types[tr],
        terminal_streak_length = st,
        prediction_raw = pred_raw,
        prediction_recode = pred_rec,
        stringsAsFactors = FALSE
      )
      idx <- idx + 1L
    }
  }
  bind_rows(rows)
}

# Small synthetic set (N = 30 per Xiang experiment, N = 25 RH bingo)
N_small <- 30L
iid_small <- bind_rows(
  make_iid_exp("Exp1a", "probability", 1:N_small, FALSE),
  make_iid_exp("Exp1b", "point", (N_small + 1L):(2L * N_small), FALSE),
  make_iid_exp("Exp2a", "probability", (2L * N_small + 1L):(3L * N_small), TRUE),
  make_iid_exp("Exp2b", "point", (3L * N_small + 1L):(4L * N_small), TRUE)
)
exp3_small <- make_exp3(N_small)
rh_small <- make_rh2023(25L)

write.csv(iid_small, file.path(out_dir, "IID_dat_small.csv"), row.names = FALSE)
write.csv(exp3_small, file.path(out_dir, "RH_replication_dat_small.csv"), row.names = FALSE)
write.csv(rh_small, file.path(out_dir, "RH2023_study2A_small.csv"), row.names = FALSE)

# Full-size synthetic set (N = 150 per Xiang experiment, N = 56 RH bingo) for accurate host scaling/timing
N_full <- 150L
iid_full <- bind_rows(
  make_iid_exp("Exp1a", "probability", 1:N_full, FALSE),
  make_iid_exp("Exp1b", "point", (N_full + 1L):(2L * N_full), FALSE),
  make_iid_exp("Exp2a", "probability", (2L * N_full + 1L):(3L * N_full), TRUE),
  make_iid_exp("Exp2b", "point", (3L * N_full + 1L):(4L * N_full), TRUE)
)
exp3_full <- make_exp3(N_full)
rh_full <- make_rh2023(56L)

write.csv(iid_full, file.path(out_dir, "IID_dat_full.csv"), row.names = FALSE)
write.csv(exp3_full, file.path(out_dir, "RH_replication_dat_full.csv"), row.names = FALSE)
write.csv(rh_full, file.path(out_dir, "RH2023_study2A_full.csv"), row.names = FALSE)

cat("Synthetic datasets written successfully.\n")
cat("Small IID rows:", nrow(iid_small), "Exp3 rows:", nrow(exp3_small), "RH rows:", nrow(rh_small), "\n")
cat("Full  IID rows:", nrow(iid_full),  "Exp3 rows:", nrow(exp3_full),  "RH rows:", nrow(rh_full), "\n")
