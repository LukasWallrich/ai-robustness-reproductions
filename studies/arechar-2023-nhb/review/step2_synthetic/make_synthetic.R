# Synthetic data generator matching dossier/schema_summary.md for Step 2C audit
# Usage: R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library" Rscript --vanilla review/step2_synthetic/make_synthetic.R

suppressPackageStartupMessages({
  library(readr)
  library(dplyr)
})

set.seed(20261212)

countries <- c("ar", "au", "br", "cn", "eg", "es", "in", "it",
               "mx", "ng", "pn", "ru", "sa", "uk", "us", "za")
high_belief <- c("eg", "ng", "sa", "pn")

# Headline-level latent effects shared across all 16 countries (15 true: 31-45, 30 false: 1-30)
h_base <- c(rnorm(30, mean = 2.3, sd = 0.55), rnorm(15, mean = 4.6, sd = 0.55))
h_slope_id <- rnorm(45, mean = 0, sd = 0.12)
h_slope_prompt <- c(rnorm(30, mean = -0.20, sd = 0.10), rnorm(15, mean = 0.04, sd = 0.06))
h_slope_tips <- c(rnorm(30, mean = -0.10, sd = 0.06), rnorm(15, mean = 0.02, sd = 0.04))

rows_list <- vector("list", length(countries))
next_id <- 1L

for (ci in seq_along(countries)) {
  cc <- countries[ci]
  # 160 Accuracy (cond 3) + 60 Sharing (1) + 60 Prompt (2) + 60 Tips (4) = 340 screened-in
  # plus 20 screened-out (pass_Attention1 = NA, 0 ratings) = 360 per country (5,760 total)
  n_acc <- 160L
  n_other <- 60L
  n_scr_in <- n_acc + 3L * n_other
  n_scr_out <- 20L
  n_tot <- n_scr_in + n_scr_out

  ids <- seq.int(next_id, length.out = n_tot)
  next_id <- next_id + n_tot

  cond <- c(rep(3L, n_acc), rep(1L, n_other), rep(2L, n_other), rep(4L, n_other),
            sample(1:4, n_scr_out, replace = TRUE))

  is_scr_in <- seq_len(n_tot) <= n_scr_in
  pass_scr1 <- ifelse(is_scr_in, 1L, rbinom(n_tot, 1, 0.5))
  pass_scr2 <- ifelse(is_scr_in, 1L, ifelse(pass_scr1 == 1L, 0L, NA_integer_))
  no_sm <- ifelse(is_scr_in, 0L, ifelse(pass_scr1 == 1L & is.na(pass_scr2), 1L, 0L))

  # Pre-task attention check (~78% pass among screened-in; NA if screened out)
  pass_att1 <- ifelse(is_scr_in, rbinom(n_tot, 1, 0.80), NA_integer_)

  # Demographics (0% missing for age, sex; ~4% missing post-task among screened-in)
  age <- sample(18:80, n_tot, replace = TRUE)
  sex <- sample(1:2, n_tot, replace = TRUE)
  edu <- ifelse(is_scr_in, sample(1:7, n_tot, replace = TRUE, prob = c(0.02, 0.05, 0.12, 0.16, 0.15, 0.35, 0.15)), NA_integer_)
  ses <- ifelse(is_scr_in, sample(1:10, n_tot, replace = TRUE), NA_integer_)

  # Individual differences (only among screened-in, with ~4% late-survey missingness)
  latent_cog <- rnorm(n_tot)
  # nfc is reverse-coded in raw CSV (so 6 - nfc is positively correlated with discernment)
  nfc_raw <- pmin(5L, pmax(1L, round(3.0 - 0.8 * latent_cog + rnorm(n_tot, 0, 0.9))))
  crt <- pmin(3L, pmax(0L, round(0.8 + 0.6 * latent_cog + rnorm(n_tot, 0, 0.8))))
  imp_acc <- pmin(5L, pmax(1L, round(4.2 + 0.5 * latent_cog + rnorm(n_tot, 0, 0.8))))
  cues <- pmin(7L, pmax(1L, round(5.8 + 0.7 * latent_cog + rnorm(n_tot, 0, 1.1))))
  wvs250 <- pmin(10L, pmax(1L, round(8.2 + 0.9 * latent_cog + rnorm(n_tot, 0, 1.5))))
  wvs108 <- pmin(10L, pmax(1L, round(5.2 - 0.7 * latent_cog + rnorm(n_tot, 0, 2.2))))

  if (cc %in% high_belief) {
    # Still ensure >= 12 code-1 participants in Accuracy so primary gate passes; fallback tested separately
    bel_prob <- c(0.14, 0.10, 0.08, 0.68)
  } else {
    bel_prob <- c(0.25, 0.20, 0.15, 0.40)
  }
  believe <- sample(1:4, n_tot, replace = TRUE, prob = bel_prob)

  # Apply screened-out NAs and ~3% late-survey dropout NAs
  drop_late <- !is_scr_in | (runif(n_tot) < 0.03)
  nfc_raw[drop_late] <- NA_integer_
  crt[drop_late] <- NA_integer_
  imp_acc[drop_late] <- NA_integer_
  cues[drop_late] <- NA_integer_
  wvs250[drop_late] <- NA_integer_
  wvs108[drop_late] <- NA_integer_
  believe[drop_late] <- NA_integer_
  edu[drop_late] <- NA_integer_
  ses[drop_late] <- NA_integer_

  # Ratings matrix: n_tot x 45
  Rmat <- matrix(NA_integer_, nrow = n_tot, ncol = 45)
  colnames(Rmat) <- paste0("rating_", 1:45)

  # Country-level baseline sharing discernment and prompt heterogeneity
  c_share_disc <- runif(1, 0.35, 0.95)
  c_acc_boost <- runif(1, 0.50, 1.10)
  c_prompt_eff <- 0.25 + 0.25 * c_acc_boost + rnorm(1, 0, 0.05)
  c_tips_eff <- 0.18 + rnorm(1, 0, 0.03)

  for (r in seq_len(n_scr_in)) {
    # 2% zero ratings, 3% partial (10 ratings), 95% complete (20 ratings: 10 false, 10 true)
    u <- runif(1)
    if (u < 0.02) next
    if (u < 0.05) {
      f_items <- sample(1:30, 5)
      t_items <- sample(31:45, 5)
    } else {
      f_items <- sample(1:30, 10)
      t_items <- sample(31:45, 10)
    }
    items <- c(f_items, t_items)
    is_real <- as.integer(items > 30)
    att_mult <- if (!is.na(pass_att1[r]) && pass_att1[r] == 1L) 1.0 else 0.4
    bel_shift <- if (!is.na(believe[r])) -0.15 * (believe[r] - 1) else 0

    mu <- h_base[items]
    if (cond[r] == 3L) {
      # Accuracy condition
      mu <- mu + is_real * (c_acc_boost * att_mult + 0.35 * latent_cog[r] + bel_shift) +
        (2 * is_real - 1) * h_slope_id[items] * latent_cog[r]
    } else {
      # Sharing / Prompt / Tips
      mu <- 2.1 + 0.35 * (h_base[items] - 3.0) + is_real * c_share_disc
      if (cond[r] == 2L) {
        mu <- mu + h_slope_prompt[items] + is_real * c_prompt_eff
      } else if (cond[r] == 4L) {
        mu <- mu + h_slope_tips[items] + is_real * c_tips_eff
      }
    }
    vals <- pmin(6L, pmax(1L, round(mu + rnorm(length(items), 0, 1.05))))
    Rmat[r, items] <- vals
  }

  df_c <- tibble::tibble(
    id = ids,
    Country = cc,
    Condition = cond,
    pass_Screener1 = pass_scr1,
    pass_Screener2 = pass_scr2,
    no = no_sm,
    pass_Attention1 = pass_att1,
    CRT = crt,
    imp_accuracy = imp_acc,
    nfc = nfc_raw,
    Edu = edu,
    SES = ses,
    WVS108 = wvs108,
    WVS250 = wvs250,
    believe = believe,
    cues = cues,
    age = age,
    sex = sex
  )
  rows_list[[ci]] <- dplyr::bind_cols(df_c, tibble::as_tibble(Rmat))
}

syn_df <- dplyr::bind_rows(rows_list)
dir.create("review/step2_synthetic", recursive = TRUE, showWarnings = FALSE)
readr::write_csv(syn_df, "review/step2_synthetic/synthetic_CR.csv", na = "")
cat(sprintf("Wrote synthetic_CR.csv: %d rows x %d cols, %d observed ratings\n",
            nrow(syn_df), ncol(syn_df), sum(!is.na(as.matrix(syn_df[, paste0("rating_", 1:45)])))))
