# Schema-faithful synthetic data generator for 2C-recheck
# Matches dossier/schema_summary.md:
# - 578 respondents, 6 rows each (N = 3,468), 22 decks, 132 profiles (6 per deck, 23-28 resp/deck)
# - 1,261 simple-program (E1), 1,262 AI (E2), 945 human (E3) rows; 0 human rows with serialnr
# - 1/2 coding for status_high, outcome_neg, transp_yes, bias_yes in MI slices
# - Observed slice: 1 missing acceptance, 56 resp missing income_ppp/hhincome, 2 resp missing education_years
# - 10 completed slices with within-respondent variation in imputed income/education

generate_synthetic_mids <- function(seed = 20240927) {
  set.seed(seed)

  # 22 decks with 23-28 respondents summing to 578
  # 22 * 26 = 572, add 1 to six decks -> 16 decks of 26, 6 decks of 27 (all in 23..28)
  deck_sizes <- c(rep(26L, 16), rep(27L, 6))
  stopifnot(sum(deck_sizes) == 578L, all(deck_sizes >= 23L & deck_sizes <= 28L))

  # Construct 132 profiles (6 per deck) such that total rows = 1261 CP, 1262 AI, 945 Human
  # Note: sum of deck_sizes over profiles gives entity counts.
  # Let's assign entity counts per deck (6 profiles/deck):
  # Need sum(n_cp_d * deck_sizes[d]) = 1261, sum(n_ai_d * deck_sizes[d]) = 1262, sum(n_hum_d * deck_sizes[d]) = 945
  # Check: 48 CP profiles, 48 AI profiles, 36 Human profiles:
  # Suppose among the 6 decks of size 27:
  #   CP gets 13 profiles (13*27 + 35*26 = 351 + 910 = 1261)
  #   AI gets 14 profiles (14*27 + 34*26 = 378 + 884 = 1262)
  #   Hum gets 9 profiles (9*27 + 27*26 = 243 + 702 = 945)
  # Total profiles in size-27 decks: 13 + 14 + 9 = 36 = 6 * 6. Exact!
  # Total profiles in size-26 decks: 35 + 34 + 27 = 96 = 16 * 6. Exact!
  ent_27 <- c(rep(1L, 13), rep(2L, 14), rep(3L, 9))
  ent_26 <- c(rep(1L, 35), rep(2L, 34), rep(3L, 27))
  ent_vec <- c(sample(ent_26), sample(ent_27))

  # Create 132 unique profile combinations across 22 decks (6 per deck)
  # Ensure 2 situations of each (S1, S2, S3) per deck so situations can be blocked consecutively
  profiles <- data.frame(
    deck_nr = rep(1:22, each = 6L),
    profile_in_deck = rep(1:6, times = 22L),
    entity = ent_vec,
    situation = rep(c(1L, 1L, 2L, 2L, 3L, 3L), times = 22L),
    stringsAsFactors = FALSE
  )

  # Framing: A1=serialnr (1), A2=Paul/male (2), A3=Claudia/female (3); human (3) never has A1
  profiles$ant_gender <- ifelse(
    profiles$entity == 3L,
    sample(c(2L, 3L), nrow(profiles), replace = TRUE),
    sample(c(1L, 2L, 3L), nrow(profiles), replace = TRUE)
  )

  # Balanced binary dimensions (1/2 coding as in _MI.rds)
  # Ensure exact uniqueness of all 132 profiles by drawing without replacement from
  # the 16 combinations of (status_high, outcome_neg, transp_yes, bias_yes) per (sit, ent, ant) cell
  grid4 <- expand.grid(status_high = 1:2, outcome_neg = 1:2, transp_yes = 1:2, bias_yes = 1:2)
  cell_key <- paste(profiles$situation, profiles$entity, profiles$ant_gender, sep = "_")
  profiles$status_high <- NA_integer_
  profiles$outcome_neg <- NA_integer_
  profiles$transp_yes  <- NA_integer_
  profiles$bias_yes    <- NA_integer_
  for (ck in unique(cell_key)) {
    idx <- which(cell_key == ck)
    stopifnot(length(idx) <= nrow(grid4))
    pick <- sample(seq_len(nrow(grid4)), length(idx), replace = FALSE)
    profiles$status_high[idx] <- grid4$status_high[pick]
    profiles$outcome_neg[idx] <- grid4$outcome_neg[pick]
    profiles$transp_yes[idx]  <- grid4$transp_yes[pick]
    profiles$bias_yes[idx]    <- grid4$bias_yes[pick]
  }
  keys <- paste(profiles$situation, profiles$entity, profiles$ant_gender, profiles$status_high,
                profiles$outcome_neg, profiles$transp_yes, profiles$bias_yes, sep = "_")
  stopifnot(length(unique(keys)) == nrow(profiles))

  # Build respondents
  resp_deck <- rep(1:22, times = deck_sizes)
  n_resp <- length(resp_deck)
  resp <- data.frame(
    rowid = seq_len(n_resp),
    deck_nr = resp_deck,
    gender = sample(c(1L, 2L, 3L), n_resp, replace = TRUE, prob = c(0.49, 0.49, 0.02)),
    education_years = sample(9:18, n_resp, replace = TRUE, prob = c(1,1,2,3,4,5,6,8,8,10)),
    age = round(pmin(72, pmax(18, rgamma(n_resp, shape = 6, rate = 0.2) + 12))),
    country_rec = sample(1:4, n_resp, replace = TRUE, prob = c(0.75, 0.15, 0.06, 0.04)),
    hh_groesse = pmin(13L, pmax(1L, rpois(n_resp, 1.5) + 1L)),
    income_ppp = round(pmin(20529.46, pmax(92.59, rlnorm(n_resp, meanlog = 7.8, sdlog = 0.65))), 2),
    u_resp = rnorm(n_resp, 0, 0.9)
  )

  # Expand to 3,468 vignette rows with consecutive situation blocks per respondent
  rows_list <- vector("list", n_resp)
  u_deck <- rnorm(22, 0, 0.12)
  u_prof <- rnorm(132, 0, 0.18)
  profiles$prof_idx <- seq_len(nrow(profiles))

  for (i in seq_len(n_resp)) {
    d <- resp$deck_nr[i]
    p_sub <- profiles[profiles$deck_nr == d, ]
    # Randomize block order of situations 1,2,3 and order within each pair
    sit_ord <- sample(1:3)
    ord_idx <- unlist(lapply(sit_ord, function(s) sample(which(p_sub$situation == s))))
    p_sub <- p_sub[ord_idx, ]
    p_sub$vignette_order <- 1:6
    p_sub$rowid <- resp$rowid[i]
    p_sub$gender <- resp$gender[i]
    p_sub$education_years <- resp$education_years[i]
    p_sub$age <- resp$age[i]
    p_sub$country_rec <- resp$country_rec[i]
    p_sub$hh_groesse <- resp$hh_groesse[i]
    p_sub$income_ppp <- resp$income_ppp[i]
    p_sub$u_resp <- resp$u_resp[i]
    p_sub$u_deck <- u_deck[d]
    p_sub$u_prof <- u_prof[p_sub$prof_idx]
    rows_list[[i]] <- p_sub
  }
  df <- do.call(rbind, rows_list)
  rownames(df) <- NULL

  # Derived MI indicators (matching original script R 66-109)
  df$ent_hum <- as.numeric(df$entity == 3L)
  df$ent_ai  <- as.numeric(df$entity == 2L)
  df$ent_cp  <- as.numeric(df$entity == 1L)
  df$serialnr     <- as.numeric(df$ant_gender == 1L)
  df$agent_male   <- as.numeric(df$ant_gender == 2L)
  df$agent_female <- as.numeric(df$ant_gender == 3L)
  df$sit_med  <- as.numeric(df$situation == 1L)
  df$sit_job  <- as.numeric(df$situation == 2L)
  df$sit_jour <- as.numeric(df$situation == 3L)
  df$gender_male   <- as.numeric(df$gender == 2L)
  df$gender_female <- as.numeric(df$gender == 1L)
  df$gender_other  <- as.numeric(df$gender == 3L)
  df$country_ger    <- as.numeric(df$country_rec == 1L)
  df$country_swiaut <- as.numeric(df$country_rec == 2L)
  df$country_eu     <- as.numeric(df$country_rec == 3L)
  df$country_noneu  <- as.numeric(df$country_rec == 4L)
  df$hhincome <- df$income_ppp / sqrt(df$hh_groesse)

  # Response times (positive, right-skewed like schema: 2.874 to 1321.06)
  df$timer_page_submit <- pmin(1321.06, pmax(2.874, rlnorm(nrow(df), meanlog = 3.9, sdlog = 0.75)))
  # Inject ~20 speeders and ~15 straightliners
  speeder_ids <- sample(seq_len(n_resp), 20L)
  df$timer_page_submit[df$rowid %in% speeder_ids] <- runif(sum(df$rowid %in% speeder_ids), 3, 12)

  # Latent rating -> integer 1..7 with realistic floor/ceiling
  eta <- 3.8 +
    1.15 * df$ent_hum +
    0.04 * df$ent_cp +
    0.05 * df$agent_male -
    0.04 * df$serialnr +
    0.25 * (df$status_high - 1) -
    1.10 * (df$outcome_neg - 1) +
    0.52 * (df$transp_yes - 1) -
    1.05 * (df$bias_yes - 1) +
    0.15 * df$sit_med - 0.10 * df$sit_job +
    0.05 * df$gender_male - 0.01 * df$age + 0.02 * df$education_years +
    0.00001 * df$hhincome - 0.02 * df$vignette_order +
    df$u_resp + df$u_deck + df$u_prof + rnorm(nrow(df), 0, 1.25)

  df$acceptance <- as.numeric(pmin(7L, pmax(1L, round(eta))))

  straight_ids <- sample(setdiff(seq_len(n_resp), speeder_ids), 15L)
  for (sid in straight_ids) {
    df$acceptance[df$rowid == sid] <- sample(1:7, 1)
  }

  # Select exact 35 columns as doubles
  keep_cols <- c(
    "rowid", "deck_nr", "acceptance", "entity", "situation", "ant_gender",
    "status_high", "outcome_neg", "transp_yes", "bias_yes",
    "income_ppp", "gender", "education_years", "age", "country_rec",
    "hh_groesse", "vignette_order", "timer_page_submit",
    "ent_hum", "ent_ai", "ent_cp", "serialnr", "agent_male", "agent_female",
    "sit_med", "sit_job", "sit_jour", "gender_male", "gender_female", "gender_other",
    "country_ger", "country_swiaut", "country_eu", "country_noneu", "hhincome"
  )
  df <- df[, keep_cols]
  for (nm in keep_cols) df[[nm]] <- as.numeric(df[[nm]])

  # Create observed slice (imp 0) with exact schema missingness:
  # 1 missing acceptance (give this respondent identical ratings on the other 5 rows to test T1-07!),
  # 56 respondents missing income_ppp & hhincome, 2 respondents missing education_years
  df_obs <- df
  miss_acc_resp <- setdiff(seq_len(n_resp), c(speeder_ids, straight_ids))[1]
  miss_acc_rows <- which(df_obs$rowid == miss_acc_resp)
  df_obs$acceptance[miss_acc_rows] <- 4
  df_obs$acceptance[miss_acc_rows[6]] <- NA_real_

  miss_inc_resp <- sample(seq_len(n_resp), 56L)
  df_obs$income_ppp[df_obs$rowid %in% miss_inc_resp] <- NA_real_
  df_obs$hhincome[df_obs$rowid %in% miss_inc_resp] <- NA_real_

  miss_edu_resp <- sample(setdiff(seq_len(n_resp), miss_inc_resp), 2L)
  df_obs$education_years[df_obs$rowid %in% miss_edu_resp] <- NA_real_

  # Build long object for mice::as.mids (imp 0 = observed, imp 1..10 = completed with row-wise MI)
  df_obs$.imp <- 0L
  df_obs$.id <- seq_len(nrow(df_obs))

  imp_list <- vector("list", 11L)
  imp_list[[1]] <- df_obs
  for (m in 1:10) {
    d_m <- df_obs
    d_m$.imp <- m
    # Row-wise imputation for missing cells
    na_acc <- is.na(d_m$acceptance)
    d_m$acceptance[na_acc] <- sample(1:7, sum(na_acc), replace = TRUE)
    na_inc <- is.na(d_m$income_ppp)
    d_m$income_ppp[na_inc] <- sample(df_obs$income_ppp[!na_inc], sum(na_inc), replace = TRUE)
    d_m$hhincome[na_inc] <- d_m$income_ppp[na_inc] / sqrt(d_m$hh_groesse[na_inc])
    na_edu <- is.na(d_m$education_years)
    d_m$education_years[na_edu] <- sample(df_obs$education_years[!na_edu], sum(na_edu), replace = TRUE)
    imp_list[[m + 1L]] <- d_m
  }

  long_all <- do.call(rbind, imp_list)
  rownames(long_all) <- NULL
  mids_obj <- mice::as.mids(long_all)

  list(mids = mids_obj, miss_acc_resp = miss_acc_resp, speeder_ids = speeder_ids, straight_ids = straight_ids)
}
