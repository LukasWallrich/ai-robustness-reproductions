#!/usr/bin/env Rscript
# Generate synthetic dataset matching dossier/schema_summary.md and run the
# original mice() + recode + as.mids() pipeline to produce a schema-faithful
# synthetic _MI.rds for executability and timing audits.

suppressPackageStartupMessages({
  library(tidyverse)
  library(mice)
})

set.seed(20240927)

out_dir <- file.path("review", "step2_synthetic")
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

# 1. Build 132 distinct profiles partitioned into 22 decks of 6 profiles
#    Matching schema_summary.md:
#    - 3 situations x 3 agents x 3 framing x 2 status x 2 outcome x 2 transp x 2 bias = 432
#    - Exclude Human (E3) x Serial number (A1) -> 384 profiles
#    - 132 profiles in 22 decks of 6, each deck having 2 vignettes per situation
#    - Counts across 578 respondents (23-28 per deck): 1261 CP (E1), 1262 AI (E2), 945 Human (E3)
#      Note: 48 CP profiles, 48 AI profiles, 36 Human profiles (48+48+36 = 132).

full_univ <- expand_grid(
  situation   = c("S1", "S2", "S3"),
  entity      = c("E1", "E2", "E3"),
  ant_gender  = c("A1", "A2", "A3"),
  status_high = c(0L, 1L),
  outcome_neg = c(0L, 1L),
  transp_yes  = c(0L, 1L),
  bias_yes    = c(0L, 1L)
) %>%
  filter(!(entity == "E3" & ant_gender == "A1"))

# Select 48 E1, 48 E2, 36 E3 profiles balanced across situations & binary factors
sample_entity_profiles <- function(df, ent, n_per_sit) {
  df_e <- df %>% filter(entity == ent)
  map_dfr(c("S1", "S2", "S3"), function(s) {
    sub <- df_e %>% filter(situation == s)
    # Sample balanced over status_high
    s0 <- sub %>% filter(status_high == 0L) %>% slice_sample(n = n_per_sit / 2)
    s1 <- sub %>% filter(status_high == 1L) %>% slice_sample(n = n_per_sit / 2)
    bind_rows(s0, s1)
  })
}

# 48 E1 -> 16 per sit; 48 E2 -> 16 per sit; 36 E3 -> 12 per sit
# Total per sit: 16 + 16 + 12 = 44 = 22 decks x 2 profiles per situation!
prof_e1 <- sample_entity_profiles(full_univ, "E1", 16)
prof_e2 <- sample_entity_profiles(full_univ, "E2", 16)
prof_e3 <- sample_entity_profiles(full_univ, "E3", 12)
profiles <- bind_rows(prof_e1, prof_e2, prof_e3) %>%
  mutate(profile_idx = row_number())

# Assign 2 profiles per situation to each of the 22 decks (6 profiles/deck)
assign_decks <- function(prof_df) {
  out <- vector("list", 3)
  sits <- c("S1", "S2", "S3")
  for (k in seq_along(sits)) {
    sub <- prof_df %>% filter(situation == sits[k]) %>% slice_sample(prop = 1)
    sub$deck_nr <- rep(1:22, each = 2)
    out[[k]] <- sub
  }
  bind_rows(out)
}
profiles <- assign_decks(profiles)

# Verify 132 unique profiles, 22 decks of 6
stopifnot(nrow(profiles) == 132L)
stopifnot(all(table(profiles$deck_nr) == 6L))

# 2. Assign 578 respondents across 22 decks (23-28 per deck)
#    22 * 26 = 572, add 6 decks with 27 -> 16 decks of 26, 6 decks of 27 -> sum = 578
#    Better: match E1=1261, E2=1262, E3=945 approximately (counts within 23-28/deck)
deck_sizes <- c(rep(26L, 16), rep(27L, 6))
# Vary slightly across 23-28 while summing to 578:
deck_sizes <- c(23L, 24L, 24L, 25L, 26L, 26L, 26L, 26L, 26L, 26L, 26L,
                26L, 27L, 27L, 27L, 27L, 27L, 27L, 28L, 28L, 28L, 28L)
stopifnot(sum(deck_sizes) == 578L)

# Respondent-level attributes matching Table 2 / schema_summary.md
resp <- tibble(
  rowid = 1:578,
  deck_nr = rep(1:22, times = deck_sizes),
  gender = sample(c(rep(1L, 285), rep(2L, 289), rep(3L, 4))),
  education_years = as.integer(pmin(18, pmax(9, round(rnorm(578, 16, 2))))),
  age = as.integer(pmin(72, pmax(18, round(18 + rgamma(578, shape = 2.5, rate = 0.18))))),
  country_rec = sample(c(rep(1L, 426), rep(2L, 70), rep(3L, 50), rep(4L, 32))),
  hh_groesse = as.integer(pmin(13, pmax(1, 1 + rpois(578, 1.3)))),
  income_ppp = round(pmin(20529.46, pmax(92.59, rlnorm(578, log(2600), 0.6))), 2)
)

# Inject exact missingness counts: 56 respondents missing income_ppp, 2 missing education_years
miss_inc_ids <- sample(resp$rowid, 56)
miss_edu_ids <- sample(setdiff(resp$rowid, miss_inc_ids), 2)
resp$income_ppp[resp$rowid %in% miss_inc_ids] <- NA_real_
resp$education_years[resp$rowid %in% miss_edu_ids] <- NA_integer_

# 3. Expand to 3,468 vignette rows with situation-blocked randomized order
panel <- resp %>%
  inner_join(profiles, by = "deck_nr", relationship = "many-to-many") %>%
  group_by(rowid) %>%
  group_modify(~ {
    sit_ord <- sample(c("S1", "S2", "S3"))
    .x %>%
      mutate(sit_rank = match(situation, sit_ord),
             within_rank = runif(n())) %>%
      arrange(sit_rank, within_rank) %>%
      mutate(vignette_order = row_number()) %>%
      select(-sit_rank, -within_rank)
  }) %>%
  ungroup()

stopifnot(nrow(panel) == 3468L)

# Generate synthetic moral acceptability ratings with floor/ceiling piling & realistic effects
u_resp <- rnorm(578, 0, 0.55)
u_prof <- rnorm(132, 0, 0.20)
u_deck <- rnorm(22, 0, 0.10)

mu_latent <- 4.2 +
  1.15 * (panel$entity == "E3") -
  0.05 * (panel$entity == "E1") +
  0.22 * panel$status_high -
  1.10 * panel$outcome_neg +
  0.52 * panel$transp_yes -
  1.05 * panel$bias_yes -
  0.35 * (panel$situation == "S1") +
  0.20 * (panel$situation == "S2") +
  0.30 * (panel$gender == 2L) +
  0.04 * (panel$education_years %>% replace_na(16) - 16) +
  u_resp[panel$rowid] +
  u_prof[panel$profile_idx] +
  u_deck[panel$deck_nr] +
  rnorm(nrow(panel), 0, 1.45)

panel$acceptance <- as.double(pmin(7, pmax(1, round(mu_latent))))

# Inject 1 missing acceptance value (on an E1 row so AI count stays exact, or anywhere)
miss_acc_row <- which(panel$entity == "E1")[1]
panel$acceptance[miss_acc_row] <- NA_real_

# Inject right-skewed per-vignette page timer (some speeders, some long pauses)
fast_ids <- sample(1:578, 30)
panel$timer_page_submit <- round(
  pmin(1321.06, pmax(2.874, rlnorm(nrow(panel), log(55), 0.7))), 3
)
panel$timer_page_submit[panel$rowid %in% fast_ids] <- round(
  pmax(2.874, panel$timer_page_submit[panel$rowid %in% fast_ids] * 0.25), 3
)

# Make 10 straightliners
straight_ids <- sample(setdiff(1:578, c(fast_ids, panel$rowid[miss_acc_row])), 10)
for (sid in straight_ids) {
  panel$acceptance[panel$rowid == sid] <- sample(1:7, 1)
}

# Match exact observed RDS types from schema_summary.md
df_obs <- panel %>%
  transmute(
    rowid             = as.integer(rowid),
    deck_nr           = as.double(deck_nr),
    acceptance        = as.double(acceptance),
    entity            = factor(entity, levels = c("E1", "E2", "E3")),
    situation         = factor(situation, levels = c("S1", "S2", "S3")),
    ant_gender        = factor(ant_gender, levels = c("A1", "A2", "A3")),
    status_high       = factor(status_high, levels = c(0L, 1L)),
    outcome_neg       = factor(outcome_neg, levels = c(0L, 1L)),
    transp_yes        = factor(transp_yes, levels = c(0L, 1L)),
    bias_yes          = factor(bias_yes, levels = c(0L, 1L)),
    income_ppp        = as.double(income_ppp),
    gender            = as.double(gender),
    education_years   = as.double(education_years),
    age               = as.double(age),
    country_rec       = factor(country_rec, levels = c(1L, 2L, 3L, 4L)),
    hh_groesse        = as.double(hh_groesse),
    vignette_order    = as.double(vignette_order),
    timer_page_submit = as.double(timer_page_submit)
  )

write_rds(df_obs, file.path(out_dir, "synthetic_obs.rds"))

# 4. Run exact original mice() + recode + as.mids() pipeline (R lines 35-114)
t0 <- proc.time()[["elapsed"]]
init <- mice(df_obs, maxit = 0, printFlag = FALSE)
meth <- init$method
pred <- init$predictorMatrix
meth[c("status_high", "outcome_neg", "transp_yes", "bias_yes")] <- "logreg"
meth[c("country_rec", "situation", "entity", "ant_gender")] <- "polyreg"

set.seed(20)
MI_data <- mice(df_obs, method = meth, maxit = 10, predictorMatrix = pred, m = 10, printFlag = FALSE)

MI_long <- complete(MI_data, action = "long", include = TRUE) %>%
  mutate(
    ent_hum = ifelse(entity == "E3", 1, 0),
    ent_ai  = ifelse(entity == "E2", 1, 0),
    ent_cp  = ifelse(entity == "E1", 1, 0),
    serialnr     = ifelse(ant_gender == "A1", 1, 0),
    agent_male   = ifelse(ant_gender == "A2", 1, 0),
    agent_female = ifelse(ant_gender == "A3", 1, 0),
    sit_med  = ifelse(situation == "S1", 1, 0),
    sit_job  = ifelse(situation == "S2", 1, 0),
    sit_jour = ifelse(situation == "S3", 1, 0),
    gender_male   = ifelse(gender == 2, 1, 0),
    gender_female = ifelse(gender == 1, 1, 0),
    gender_other  = ifelse(gender == 3, 1, 0),
    country_ger    = ifelse(country_rec == 1, 1, 0),
    country_swiaut = ifelse(country_rec == 2, 1, 0),
    country_eu     = ifelse(country_rec == 3, 1, 0),
    country_noneu  = ifelse(country_rec == 4, 1, 0),
    hhincome = income_ppp / sqrt(hh_groesse)
  ) %>%
  mutate(across(c(rowid, entity, situation, ant_gender, status_high, outcome_neg,
                  transp_yes, bias_yes, country_rec), as.numeric))

MI_data <- as.mids(MI_long)
t_mi <- proc.time()[["elapsed"]] - t0

write_rds(MI_data, file.path(out_dir, "synthetic_MI.rds"))

cat(sprintf("Synthetic data generated in %.2fs\n", t_mi))
cat(sprintf("Rows: %d | Respondents: %d | AI rows: %d | CP rows: %d | Human rows: %d\n",
            nrow(df_obs), n_distinct(df_obs$rowid),
            sum(df_obs$entity == "E2"), sum(df_obs$entity == "E1"), sum(df_obs$entity == "E3")))
cat(sprintf("Floor (1): %.2f%% | Ceiling (7): %.2f%% | Missing acceptance: %d\n",
            100 * mean(df_obs$acceptance == 1, na.rm = TRUE),
            100 * mean(df_obs$acceptance == 7, na.rm = TRUE),
            sum(is.na(df_obs$acceptance))))
