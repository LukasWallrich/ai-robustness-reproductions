# Synthetic executability verification for Blocker 4 (T1-01, T1-04, T1-07)
suppressPackageStartupMessages({
  library(mice)
  library(lme4)
  library(lmerTest)
  library(broom.mixed)
  library(clubSandwich)
})

source("review/step2_synthetic/generate_synthetic.R")
gen <- generate_synthetic_mids(20240927)
mi <- gen$mids
obs <- mice::complete(mi, 0)
slices <- lapply(1:10, function(m) mice::complete(mi, m))

f_m1 <- acceptance ~ ent_hum + ent_cp + agent_male + serialnr +
  status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job +
  gender_male + gender_other + education_years + age + hhincome +
  country_ger + country_swiaut + vignette_order + (1 | rowid)

f_m2 <- acceptance ~ agent_male + serialnr +
  status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job +
  gender_male + gender_other + education_years + age + hhincome +
  country_ger + country_swiaut + vignette_order + (1 | rowid)

cat("=== BLOCKER 4: T1-01 completed-fit gates & fallbacks ===\n")
t0 <- proc.time()[3]
d1 <- slices[[1]]
d1$profile <- factor(paste(d1$situation, d1$entity, d1$ant_gender, d1$status_high,
                           d1$outcome_neg, d1$transp_yes, d1$bias_yes, sep = "_"))
m1_fit <- lmerTest::lmer(f_m1, data = d1)
f_m1_cr <- update(f_m1, . ~ . + (1 | deck_nr) + (1 | profile))
f_m2_cr <- update(f_m2, . ~ . + (1 | deck_nr) + (1 | profile))
fit_m1_cr <- lmerTest::lmer(f_m1_cr, data = d1)
fit_m2_cr <- lmerTest::lmer(f_m2_cr, data = d1[d1$ent_ai == 1, ])

cat(sprintf("  M1 crossed fit@flist$profile nlevels = %d, ratings range = [%d, %d]\n",
            nlevels(fit_m1_cr@flist$profile),
            min(table(fit_m1_cr@flist$profile)), max(table(fit_m1_cr@flist$profile))))
cat(sprintf("  M2 crossed fit@flist$profile nlevels = %d, ratings range = [%d, %d]\n",
            nlevels(fit_m2_cr@flist$profile),
            min(table(fit_m2_cr@flist$profile)), max(table(fit_m2_cr@flist$profile))))
# Check each profile sits in exactly one deck
prof_decks <- tapply(d1$deck_nr, d1$profile, function(x) length(unique(x)))
cat(sprintf("  Max decks per profile = %d (expected 1)\n", max(prof_decks)))

# F-singular: drop (1 | deck_nr)
fit_m1_sing <- lmerTest::lmer(update(f_m1, . ~ . + (1 | profile)), data = d1)
s1_tab <- summary(fit_m1_sing)$coefficients
cat(sprintf("  T1-01 F-singular M1 ent_hum: est=%.4f se=%.4f df=%.1f\n",
            s1_tab["ent_hum", "Estimate"], s1_tab["ent_hum", "Std. Error"], s1_tab["ent_hum", "df"]))

# F-cr2: CR2 on anchor fit
cr2_v <- clubSandwich::vcovCR(m1_fit, cluster = d1$deck_nr, type = "CR2")
cr2_ct <- clubSandwich::coef_test(m1_fit, vcov = cr2_v, test = "Satterthwaite", coefs = "ent_hum")
cat(sprintf("  T1-01 F-cr2 M1 ent_hum: est=%.4f se=%.4f df=%.2f\n",
            cr2_ct$beta, cr2_ct$SE, cr2_ct$df_Satt))
cat(sprintf("  T1-01 synthetic check wall time: %.2f s\n", proc.time()[3] - t0))
stopifnot(nlevels(fit_m1_cr@flist$profile) == 132L, max(prof_decks) == 1L,
          is.finite(s1_tab["ent_hum", "df"]), s1_tab["ent_hum", "df"] > 2,
          is.finite(cr2_ct$SE), cr2_ct$df_Satt > 2)

cat("\n=== BLOCKER 4: T1-04 completed-fit rank gate & F-controls ===\n")
t0 <- proc.time()[3]
d1_pos1 <- d1[d1$vignette_order == 1, ]
f_pos1 <- acceptance ~ ent_hum + ent_cp + agent_male + serialnr +
  status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job +
  gender_male + gender_other + education_years + age + hhincome +
  country_ger + country_swiaut
fit_pos1 <- lm(f_pos1, data = d1_pos1)
rank_ok <- (fit_pos1$rank == ncol(model.matrix(fit_pos1))) && !any(is.na(coef(fit_pos1)))
cat(sprintf("  Normal pos-1 lm: rank=%d/%d, rank_ok=%s\n",
            fit_pos1$rank, ncol(model.matrix(fit_pos1)), rank_ok))

# Force rank deficiency (e.g., gender_other all 0 at pos 1)
d1_pos1_rd <- d1_pos1
d1_pos1_rd$gender_other <- 0
fit_pos1_rd <- lm(f_pos1, data = d1_pos1_rd)
rank_ok_rd <- (fit_pos1_rd$rank == ncol(model.matrix(fit_pos1_rd))) && !any(is.na(coef(fit_pos1_rd)))
cat(sprintf("  Rank-deficient pos-1 lm completed: rank=%d/%d, any_NA_coef=%s, rank_ok=%s\n",
            fit_pos1_rd$rank, ncol(model.matrix(fit_pos1_rd)), any(is.na(coef(fit_pos1_rd))), rank_ok_rd))
stopifnot(!rank_ok_rd)

# Trigger F-controls (drop 7 respondent controls) and compute CR2
f_pos1_noc <- acceptance ~ ent_hum + ent_cp + agent_male + serialnr +
  status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job
fit_pos1_fb <- lm(f_pos1_noc, data = d1_pos1_rd)
rank_ok_fb <- (fit_pos1_fb$rank == ncol(model.matrix(fit_pos1_fb))) && !any(is.na(coef(fit_pos1_fb)))
cr2_pos1 <- clubSandwich::vcovCR(fit_pos1_fb, cluster = d1_pos1_rd$deck_nr, type = "CR2")
ct_pos1  <- clubSandwich::coef_test(fit_pos1_fb, vcov = cr2_pos1, test = "Satterthwaite", coefs = "ent_hum")
cat(sprintf("  F-controls refit: rank_ok=%s | ent_hum est=%.4f se=%.4f df=%.2f (%.2f s)\n",
            rank_ok_fb, ct_pos1$beta, ct_pos1$SE, ct_pos1$df_Satt, proc.time()[3] - t0))
stopifnot(rank_ok_fb, is.finite(ct_pos1$SE), ct_pos1$df_Satt > 2)

cat("\n=== BLOCKER 4 & 1: T1-07 flags, straightliner NA handling, timer gate & F-straightline ===\n")
t0 <- proc.time()[3]
compute_t107_flags <- function(obs_df) {
  obs_df$profile <- paste(obs_df$situation, obs_df$entity, obs_df$ant_gender, obs_df$status_high,
                          obs_df$outcome_neg, obs_df$transp_yes, obs_df$bias_yes, sep = "_")
  prof_med <- tapply(obs_df$timer_page_submit, obs_df$profile, median)
  obs_df$rel_speed <- prof_med[obs_df$profile] / obs_df$timer_page_submit
  resp_ids <- sort(unique(obs_df$rowid))
  speeder <- sapply(resp_ids, function(r) median(obs_df$rel_speed[obs_df$rowid == r]) >= 2.0)
  straight <- sapply(resp_ids, function(r) {
    y <- obs_df$acceptance[obs_df$rowid == r]
    sum(!is.na(y)) == 6L && length(unique(y)) == 1L
  })
  ident_timer <- sapply(resp_ids, function(r) {
    tm <- obs_df$timer_page_submit[obs_df$rowid == r]
    length(unique(tm)) == 1L
  })
  list(
    resp_ids = resp_ids,
    speeder_ids = resp_ids[speeder],
    straight_ids = resp_ids[straight],
    union_ids = resp_ids[speeder | straight],
    frac_ident_timer = mean(ident_timer)
  )
}

fl <- compute_t107_flags(obs)
cat(sprintf("  Normal obs flags: speeders=%d, straightliners=%d, union=%d, frac_ident_timer=%.3f\n",
            length(fl$speeder_ids), length(fl$straight_ids), length(fl$union_ids), fl$frac_ident_timer))
cat(sprintf("  Miss-rating resp %d flagged as straightliner? %s (expected FALSE)\n",
            gen$miss_acc_resp, gen$miss_acc_resp %in% fl$straight_ids))
stopifnot(!(gen$miss_acc_resp %in% fl$straight_ids))

# Test failing timer gate: 100% of respondents have constant intro-page timer across 6 rows
obs_const_timer <- obs
resp_const_t <- rlnorm(578, 3.9, 0.75)
obs_const_timer$timer_page_submit <- resp_const_t[obs_const_timer$rowid]
fl_bad <- compute_t107_flags(obs_const_timer)
d1_union_bad <- d1[!(d1$rowid %in% fl_bad$union_ids), ]
fit_union_bad <- lmerTest::lmer(f_m2, data = d1_union_bad[d1_union_bad$ent_ai == 1, ])
d1_str_only <- d1[!(d1$rowid %in% fl_bad$straight_ids), ]
fit_str_only <- lmerTest::lmer(f_m2, data = d1_str_only[d1_str_only$ent_ai == 1, ])
cat(sprintf("  Constant-timer test: frac_ident_timer=%.3f (>=0.90 fails timer gate), union_fit_rows=%d (completed), F-straightline_rows=%d (%.2f s)\n",
            fl_bad$frac_ident_timer, nrow(model.frame(fit_union_bad)), nrow(model.frame(fit_str_only)), proc.time()[3] - t0))
stopifnot(fl_bad$frac_ident_timer >= 0.90, is.finite(lme4::fixef(fit_union_bad)["status_high"]),
          is.finite(lme4::fixef(fit_str_only)["status_high"]))

cat("\nALL BLOCKER 4 SYNTHETIC TESTS PASSED.\n")
