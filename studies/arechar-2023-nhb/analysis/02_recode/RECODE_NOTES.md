# Independent Recode Notes — Arechar et al. (2023), *Nature Human Behaviour*

## 1. Overview & Execution

- **Entry point:** `bash analysis/02_recode/run.sh` (invoked from the study root `/home/lukas/.cache/ai-repro-packets/arechar-2023-nhb/3B` after restoring the runtime with `bash env/restore.sh`).
- **Script:** `analysis/02_recode/recode_analysis.R`
- **Output:** `results/repro_recode.json` (all 81 targets from `intake/targets.yaml`).
- **Checkpoints:** Saved under `analysis/02_recode/checkpoints/`:
  - `regression_and_meta_results.rds` (per-country OLS estimates, two-way clustered SEs, and REML meta-analysis objects for C1, C2, and C3)
  - `crowd_country_<cc>.rds` (16 per-country checkpoints storing the 50 × 1,000 bootstrap AUC replicate matrices for C4)
  - `crowd_auc_by_country_k.csv` (16 × 50 table of mean bootstrap AUC and per-cell Monte Carlo SE)
- **Restricted / exempted data:** None. As documented in `intake/rights.md`, all 81 targets are computable from the publicly released `data/raw/CR.csv`.
- **Blinding discipline:** All analytical choices below were decided from the paper's Methods, Supplementary Information (including the Pre-registration in §1.1 and questionnaire/headline tables in §§1.2–1.4), and `intake/codebook/Codebook.pdf` prior to inspecting model outputs. No choices were changed after seeing results.

---

## 2. Methodological Choices, Ambiguities, Alternatives & Software Defaults

### 2.1 Sample Flow & Counts (`p1_*`, `p2_*`, `p4_fig3_*`, `p7_fig5_*`, `p9_*`, `p10_*`)

- **Survey starts (`p9_began`):** Row count of `data/raw/CR.csv` (`54,757`).
- **Screening filter (`p9_screened_out`, `p10_no_ratings`):**
  - *Methods text:* Methods (PDF pp. 9–10) states that participants were not allowed to continue if they failed either of two initial attention checks or reported not having any social media accounts; Supplementary Table S2 lists `pass_Screener1`, `pass_Screener2`, and having a social media account as the three initial filters (explicitly noting that failing `pass_Attention1` did *not* screen participants out).
  - *Chosen reading:* Literal Codebook flags: `screened_in = !is.na(pass_Screener1) & pass_Screener1 == 1 & !is.na(pass_Screener2) & pass_Screener2 == 1 & !is.na(no) & no == 0`. Respondents failing or missing any of these three flags are counted as `p9_screened_out` (`20,138`), and screened-in respondents with zero non-NA headline ratings are counted as `p10_no_ratings` (`333`).
  - *Alternatives:*
    1. Treating respondents who passed `pass_Screener1`, `pass_Screener2`, and `no == 0` but dropped out before reaching `pass_Attention1` (`is.na(pass_Attention1)`, 78 rows) as screened out rather than screened-in with no ratings.
    2. Requiring at least one specific platform indicator (`fb`, `tw`, `sn`, `ig`, `wh`, `ti`, `ot == 1`) rather than `no == 0` — ruled out because 447 respondents with `no == 0` and all platform dummies equal to `0` proceeded to rate headlines, confirming that the survey's screening branch checked `no == 1`.
- **Analysed & complete samples:**
  - `p10_n_analysed` (`p1_abstract_n`, `p2_intro_n`, `p7_fig5_n_participants`): respondents with `>= 1` non-NA rating across `rating_1`–`rating_45` (`34,286`).
  - `p10_obs` (`p1_abstract_obs`, `p2_intro_obs`, `p7_fig5_n_ratings`): total non-NA ratings across `rating_1`–`rating_45` (`676,605`).
  - `p10_n_complete`: respondents with all 20 non-NA ratings (`33,480`).
  - `p10_min_country_complete`: minimum across the 16 countries of respondents with 20 ratings (`1,928`).
  - `p4_fig3_n_participants` / `p4_fig3_n_ratings`: respondents and ratings in the Accuracy condition (`Condition == 3`) with `>= 1` rating (`8,527` participants; `167,725` ratings).
  - *Alternative for Fig. 3 counts:* Reporting complete-case counts per regression model after dropping missing covariates/individual differences. Rejected because a single pair of counts is reported for all 20 Fig. 3 models despite varying item-level missingness across moderators.

### 2.2 Headline Veracity & Outcome Scaling

- **Headline veracity:** Per Supplementary Table S1 (PDF p. 10), `rating_1`–`rating_30` are false (`veracity = 0`) and `rating_31`–`rating_45` are true (`veracity = 1`). Verified against the balanced 10-false / 10-true assignment in `CR.csv` for all 33,480 complete respondents.
- **Outcome scale (0–1):** Raw ratings are 1–6 Likert values. Per Figs. 2–3 and `intake/targets.yaml` ("0-1 rating scale"), rescaled linearly via `rating_01 = (rating - 1) / 5`.
  - *Alternative:* `rating / 6` (does not anchor minimum rating at 0) or unscaled 1–6. Note that for C3 proportional effects (`b_treat / b1`), any linear scaling of `rating` cancels out identically.

### 2.3 Individual Differences & Truth Discernment — C1 & C2 (`p3_*`, `p4_*`, `s7_*`)

- **Sample:** Accuracy condition (`Condition == 3`), reshaped to long rating level; listwise deletion of missing RHS variables per country-model (standard OLS behavior in `fixest::feols`).
- **Variable coding:**
  - `pref_thinking`: `6 - nfc` (reverse-coded per Supplement §1.2, PDF p. 6: `nfc [reverse-coded for analysis]`).
  - `crt` / `thinking_perf`: `CRT` (0–3 reflective answers).
  - `imp_accuracy`: `imp_accuracy` (1–5).
  - `evidence_cues`: `cues` (1–7).
  - `democracy`: `WVS250` (1–10).
  - `ind_resp`: `WVS108` (1–10).
- **Standardization (z-scoring):**
  - *Chosen reading:* Within-country z-scoring at the participant level across all analysed respondents with non-NA values in each country, matching Pre-registration §1.1 item 8 ("For each potential moderator, we will z-score it within-country") and ensuring consistent scaling across Accuracy, Sharing, and all-condition moderation analyses. Note that 0 respondents with `< 20` ratings have non-NA post-task covariates, so participant-level and rating-level within-country z-scoring differ only by the negligible Bessel factor `(N-1)/N` vs `(20N-1)/(20N)`.
  - *Alternatives:* Z-scoring within-country restricted to the Accuracy condition only; z-scoring globally across all 16 countries; z-scoring after listwise deletion of missing demographic controls.
- **Demographic controls:**
  - *Methods text:* Main text (PDF p. 3) specifies "demographic controls for age, sex, education and socio-economic status (and their interactions with headline veracity, as well as quadratic terms of age and socio-economic status)"; Pre-registration (PDF p. 3) and Fig. S12 caption specify "age, gender, education (college degree), and income" (and Table S7 treats `College` as dichotomous).
  - *Chosen reading:* `rating_01 ~ veracity * (z_mod + age_s + I(age_s^2) + female + college + ses_s + I(ses_s^2))`, where `female = as.numeric(sex == 2)`, `college = as.numeric(Edu >= 6)` (Bachelor's or Graduate degree per Table S5 and §3.10), and `age_s`, `ses_s` are within-country z-scored `age` and `SES` (linear scaling leaves the `veracity:z_mod` coefficient and SE invariant while improving conditioning of the quadratic terms). Quadratic terms are interacted with `veracity` because in a balanced 10-true / 10-false design, main-effect-only participant covariates do not adjust truth-discernment slopes.
  - *Alternatives:* Treating `Edu` as continuous (1–7) or a 7-level factor; omitting `veracity:I(age_s^2)` and `veracity:I(ses_s^2)` (main-effect-only quadratic terms); omitting controls (Table S7 col 1).
- **Two-way clustered robust SEs:**
  - *Chosen reading:* Per-country OLS with Cameron-Gelbach-Miller (2011) two-way cluster-robust covariance on participant (`id`) and headline (`headline_num`) via `fixest::feols(..., vcov = ~ id + headline_num, ssc = fixest::ssc(adj = TRUE, cluster.adj = TRUE, cluster.df = "conventional"))`. This matches `sandwich::vcovCL(..., type = "HC1", cadjust = TRUE, multi0 = FALSE)` exactly.
  - *Software default / alternatives:* `fixest::feols` defaults to `cluster.df = "min"` (applying `G_min/(G_min-1) = 45/44` to all cluster dimensions rather than each dimension's own `G_g/(G_g-1)`). `fixest` also defaults to `vcov_fix = TRUE` (eigenvalue truncation if the two-way VCOV matrix is not positive semi-definite); this triggered once out of 96 country regressions (`imp_accuracy` in India, recorded in `warnings`).
- **Random-effects meta-analysis across 16 countries:**
  - *Chosen reading:* `metafor::rma(yi = b, sei = se, method = "REML")` (`metafor` software default and standard estimator for `k = 16` studies).
  - *Alternatives:* DerSimonian-Laird (`method = "DL"`, the default in Stata 15's user-written `metan` command), Paule-Mandel (`method = "PM"`), or Hartung-Knapp-Sidik-Jonkman (`test = "knha"`) inference.
- **Sign of `p4_ind_resp_z`:** Exported as the signed Wald statistic `z = b / se` (`-4.5948`) produced by `metafor::rma()`. *Alternative:* Reporting the unsigned two-sided test statistic `|z|` (Stata `metan`'s display convention, noted in `intake/claims.md`).
- **Supplementary Table S7 col (3) targets (`s7_*_b`, `s7_*_p`):** Per Supplement §3.3 (PDF p. 25), Table S7 column (3) reports the exact same linear-with-controls models as main-text Fig. 3; exported from the identical `metafor::rma` fits.

### 2.4 Interventions — Prompt & Tips vs Sharing — C3 (`p5_prompt_*`, `p5_tips_*`)

- **Model specification:** Exact Pre-registration §1.1 4-condition saturated regression per country with no demographic controls (Methods PDF p. 5):
  `rating_01 ~ veracity * factor(Condition, levels = c(1, 3, 2, 4))` (reference `1` = Sharing; `3` = Accuracy, `2` = Prompt, `4` = Tips), with conventional CGM two-way clustered VCOV on `id` and `headline_num`.
- **Effect size scale (`b`, `z`, `p`, `ci_lo`, `ci_hi`):**
  - *Ambiguity:* The Pre-registration specifies meta-analyzing the raw interaction coefficients `b6` (Prompt) and `b7` (Tips), whereas main text p. 5 cites Fig. 5a and Fig. 5d directly next to the meta-analytic estimates, and Fig. 5a/5d captions explicitly define the plotted quantity and meta-analytic horizontal line as `(mean discernment in treatment - mean discernment in Sharing) / mean discernment in Sharing` (i.e., `b6 / b1` and `b7 / b1`, plotted as percentages in Fig. 5 and reported as proportions in text).
  - *Chosen reading:* Per-country proportional change in sharing discernment `r_prompt = b6 / b1` and `r_tips = b7 / b1` (invariant to 1–6 vs 0–1 rating scaling), with delta-method standard errors computed from the 2 × 2 joint two-way clustered covariance matrix of `(b1, b6)` and `(b1, b7)` (analogous to Stata `nlcom`), pooled via `metafor::rma(..., method = "REML")`.
  - *Alternatives:*
    1. Dividing `b6` and `SE(b6)` by the point estimate `b1` while ignoring sampling uncertainty in `b1` and `Cov(b1, b6)`.
    2. Meta-analyzing unnormalized raw interaction coefficients `b6` and `b7` on the 0–1 or 1–6 rating scale.
    3. Using DerSimonian-Laird (`method = "DL"`) instead of `REML`.
- **Heterogeneity (`het_chi2`, `het_p`, `i2`, `i2_ci_lo`, `i2_ci_hi`):**
  - Cochran's `Q` (`res$QE`, closed-form, invariant to `tau^2` estimator) and its chi-squared p-value (`res$QEp`, `df = 15`).
  - `I^2` from `metafor::rma(..., method = "REML")` and its 95% Q-profile confidence interval from `metafor::confint(res)$random["I^2(%)", ]`, divided by 100 to match the printed `[0, 1]` proportion scale in main text p. 5.
  - *Alternative:* `I^2` and Wald/M-based CIs under DerSimonian-Laird (`DL`), or exporting `I^2` on the `0–100` percentage scale.

### 2.5 Wisdom of Crowds Bootstrap — C4 (`p8_crowd_*`)

- **Resampling procedure:** Exact implementation of Supplementary Section 1.4 (PDF p. 11) on Accuracy-condition (`Condition == 3`) ratings: for each of 16 countries (sorted alphabetically `ar`–`za`), each crowd size `k = 1..50`, and each of `B = 1,000` bootstrap replicates, sample `k` ratings with replacement independently from each headline's country-level Accuracy rating pool (`i = 1..45`), compute headline means, and compute ROC AUC predicting binary headline veracity (`1..30 = 0`, `31..45 = 1`).
- **AUC computation:** Exact Mann-Whitney U / Wilcoxon rank-sum formula with average-rank tie handling; verified identical to `pROC::auc(..., direction = "<")`, `AUC::auc(AUC::roc(...))`, and `cvAUC::AUC` on synthetic data with ties.
- **Seeds & Monte Carlo error:**
  - Primary bootstrap seed: `20261212` (R default Mersenne-Twister PRNG, sequential single-stream across countries so output is deterministic and core-count independent).
  - Outer MCSE resampling seed: `20261213` (`M = 1,000` outer resamples of the `B = 1,000` replicate AUCs per `(country, k)` cell to quantify Monte Carlo SE for both the discrete threshold-crossing crowd sizes and the achieved AUC percentages).
- **Threshold operationalization (`k_all`, `auc_all`, `k_most`, `auc_most`):**
  - *Ambiguity:* Main text p. 8 reports descriptive summary thresholds ("in almost all countries, as few as [k] ratings per headline are enough to differentiate true from false headlines over [auc]% of the time; and in all countries, [k] ratings per headline enabled differentiation over [auc]% of the time") without defining "almost all" numerically.
  - *Chosen reading (pre-committed before running):*
    - `p8_crowd_k_all`: smallest `k` in `1..50` such that all 16/16 countries achieve mean bootstrap `AUC >= 0.80` -> `k = 10` (MCSE `0.1984`).
    - `p8_crowd_auc_all`: achieved minimum country AUC (%) across all 16 countries at `k = k_all` -> `80.956%` (MCSE `0.2472%`).
    - `p8_crowd_k_most`: smallest `k` in `1..50` such that at least 14/16 countries (87.5%) achieve mean bootstrap `AUC >= 0.90` -> `k = 19` (MCSE `0.3602`).
    - `p8_crowd_auc_most`: achieved 14th-highest (3rd-lowest) country AUC (%) at `k = k_most` -> `90.111%` (MCSE `0.1285%`).
  - *Alternatives:* Defining "almost all" as `>= 13/16` (81.25%; e.g. excluding the 3 lowest countries) or `>= 15/16` (93.75%); reporting the nominal round threshold constants (`80`, `90`) rather than the achieved order-statistic AUCs at `k_all` and `k_most`.

---

## 3. Diagnostics & Runtime Summary

- **Runtime:** R `4.6.1` (`x86_64-pc-linux-gnu`), `readr 2.2.0`, `dplyr 1.2.1`, `tidyr 1.3.2`, `fixest 0.14.2`, `metafor 5.2.1`, `jsonlite 2.0.0`. End-to-end clean execution time: `77.08 s`.
- **Convergence:** All 8 `metafor::rma(..., method = "REML")` models converged cleanly without warnings. All 112 per-country OLS models (`96` for C1/C2 + `16` for C3) estimated cleanly; 1 of 96 C1/C2 models (`imp_accuracy`, India) emitted `fixest`'s non-PD two-way VCOV warning and applied automatic CGM eigenvalue truncation (`warnings` array in `results/repro_recode.json`).
- **Bootstrap Monte Carlo precision:** Maximum per-`(country, k)` AUC MCSE across all 800 cells (`16 x 50`) was `0.002628` (0.26 percentage points).

---

## 4. Files and Web Pages Opened

### Files Opened (all strictly inside `/home/lukas/.cache/ai-repro-packets/arechar-2023-nhb/3B`)
1. `/home/lukas/.cache/ai-repro-packets/arechar-2023-nhb/3B/PACKET.json`
2. `/home/lukas/.cache/ai-repro-packets/arechar-2023-nhb/3B/rubrics/result_contract.md`
3. `/home/lukas/.cache/ai-repro-packets/arechar-2023-nhb/3B/intake/targets.yaml`
4. `/home/lukas/.cache/ai-repro-packets/arechar-2023-nhb/3B/intake/claims.md`
5. `/home/lukas/.cache/ai-repro-packets/arechar-2023-nhb/3B/intake/rights.md`
6. `/home/lukas/.cache/ai-repro-packets/arechar-2023-nhb/3B/env/ENVIRONMENT.md`
7. `/home/lukas/.cache/ai-repro-packets/arechar-2023-nhb/3B/env/restore.sh`
8. `/home/lukas/.cache/ai-repro-packets/arechar-2023-nhb/3B/env/packages.json`
9. `/home/lukas/.cache/ai-repro-packets/arechar-2023-nhb/3B/env/renv.lock` (read by `bash env/restore.sh`)
10. `/home/lukas/.cache/ai-repro-packets/arechar-2023-nhb/3B/intake/codebook/Codebook.pdf`
11. `/home/lukas/.cache/ai-repro-packets/arechar-2023-nhb/3B/intake/paper.pdf`
12. `/home/lukas/.cache/ai-repro-packets/arechar-2023-nhb/3B/intake/supplement.pdf`
13. `/home/lukas/.cache/ai-repro-packets/arechar-2023-nhb/3B/data/raw/CR.csv`
14. `/home/lukas/.cache/ai-repro-packets/arechar-2023-nhb/3B/results/repro_recode.json` (generated by this recode and inspected for contract validation)

### Web Pages Opened
- None. (Only the pinned CRAN snapshot URL inside `env/renv.lock` was accessed internally by `bash env/restore.sh` to restore locked packages.)
