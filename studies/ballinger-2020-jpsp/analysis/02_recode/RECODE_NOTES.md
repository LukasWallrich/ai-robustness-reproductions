# Independent Recode Notes — Ballinger & Crocker (2020), JPSP

This document records the independent implementation from the Methods text of Ballinger & Crocker (2020), *"Understanding Whites' Perceptions of Multicultural Policies: A (Non)Zero-Sum Framework?"*, in `analysis/02_recode/`, exporting all 342 targets listed in `intake/targets.yaml` to `results/repro_recode.json`.

All methodological ambiguities were resolved from the Methods text and data schemas **before** fitting models or inspecting model outputs. Printed results in the manuscript and supplement were not used to select among readings or tune implementations.

---

## 1. Pipeline Architecture, Seeds, and Checkpointing

- **Entry point:** `analysis/02_recode/run.sh` (executed from the study root using the restored library in `env/renv/library`).
- **Scripts:**
  - `analysis/02_recode/helpers.R`: shared prior builders, `brms` checkpointed fitter (reusing compiled Stan models across structurally identical formulas via `update(..., recompile = FALSE)`), posterior/HDI/MCSE extractors, and bridge-sampling `BF01` helper.
  - `analysis/02_recode/01_study1.R`: Study 1 GSS OLS analyses (37 targets, Claim C1).
  - `analysis/02_recode/02_experiments.R`: Studies 2–6 frequentist manipulation checks and single-level Bayesian MANOVA/ANOVA analyses (172 targets, Claims C2–C4).
  - `analysis/02_recode/03_meta_analysis.R`: Internal meta-analysis multilevel Bayesian MANOVA/ANOVA main-effect and moderation models (133 targets, Claims C2, C3, C5).
  - `analysis/02_recode/04_export.R`: Assembles, validates 1-to-1 target coverage against `intake/targets.yaml`, and writes `results/repro_recode.json`.
- **Reproducibility & Checkpoints:**
  - Every stochastic step uses a fixed deterministic seed derived from `BASE_SEED = 20260101L` (e.g., `BASE_SEED + 201L` for `s2_threat_null`, `BASE_SEED + 202L` for `s2_threat_alt`, `BASE_SEED + 203L` for `s2_threat` bridge sampling, etc.).
  - Every fitted `brms` model (`42` models) and every bridge-sampling Bayes factor object (`21` comparisons, each using `repetitions = 5`) is saved as an `.rds` checkpoint under `analysis/02_recode/checkpoints/`.

---

## 2. Methodological Choices, Alternatives, and Software Defaults

### Study 1 (GSS 2008–2018; Claim C1)

1. **Non-Hispanic White sample restriction:**
   - *Ambiguity:* The Methods text (p. 14) describes respondents as "10,269 non-Hispanic White American adults" across 2008–2018, whereas `data/raw/GSS Raw Data (8.22.19)(JTB).xls` contains only the 3-category `Race of respondent` column (`White`, `Black`, `Other`) and no Hispanic-origin variable.
   - *Choice:* Filter to `year >= 2008` and `Race == "White"` (`N = 10,269`, matching the yearly wave counts).
   - *Alternative:* None computable from the released workbook. Documented in `warnings` in `results/repro_recode.json`.
2. **Dependent variable recoding:**
   - `AFFRMACT`: recoded to 1 = Strongly oppose pref, 2 = Oppose pref, 3 = Support pref, 4 = Strongly support pref; "Not applicable", "Don't know", "No answer" -> `NA` (per p. 15 & fn. 3).
   - `DISCAFF`: recoded to 1 = Not very likely, 2 = Somewhat likely, 3 = Very likely; "Not applicable", "Dont know", "No answer" -> `NA`.
3. **Time coding and quadratic specification:**
   - *Ambiguity:* The text specifies `year` coded with `0 = 2008` in one-year units (`0, 2, 4, 6, 8, 10`) and reports linear and quadratic effects of time without stating whether raw or orthogonal polynomials were used.
   - *Choice:* Raw polynomial terms `lm(y ~ year_0)` for linear models and `lm(y ~ year_0 + I(year_0^2))` for quadratic models, because the text explicitly specifies a one-year unit scale and states that all variables except survey year and sex were standardized. Note that the quadratic coefficient `I(year_0^2)` is invariant to constant shifts of `year_0`.
   - *Alternatives:* Orthogonal polynomials (`poly(year_0, 2)`), wave index (`0..5`), or standardizing `year_0^2`.
4. **Covariate coding (`SEX`, `AGE`, `EDUC`, `PARTYID`) and standardization scope:**
   - *Ambiguity:* `PARTYID` includes "Other party" (`n = 295`), `AGE` includes `"89 or older"` (`n = 112`), and the text does not specify whether variables are standardized once across the 2008–2018 White sample or re-standardized inside each model's complete-case frame.
   - *Choice:* Map `PARTYID` to the stated 7-point interval scale (`1 = Strong democrat` .. `7 = Strong republican`) with `"Other party"`, `"Don't know"`, and `"No answer"` set to `NA`; map `"89 or older"` to `89` (per `gss_codes.csv`); standardize `AFFRMACT`, `DISCAFF`, `AGE`, `EDUC`, and `PARTYID` once across all valid observations in the 2008–2018 White sample using R's sample SD (`sd()`, denominator $n-1$).
   - *Alternatives:* Coding "Other party" as midpoint 4; re-standardizing within each regression's listwise-deleted complete-case subset.
5. **Survey weights & CIs:**
   - *Choice / Software default:* Unweighted OLS (`stats::lm()`) with standard t-based 95% confidence intervals (`stats::confint()`), as survey weights are neither mentioned in the Methods nor supplied in the GSS workbook.

### Studies 2–6: Bayesian Models (Claims C2–C4)

6. **Study 4 pre-computed `Z*` arithmetic bug and standardization scope across Studies 2–6:**
   - *Discovery during schema inspection:* In `data/raw/WR+DE Study 4 Data (9.9.19)(JTB).csv`, the pre-computed `Z*` columns (e.g., `ZBECUT`, `ZWhites_Included`) were computed without parentheses as `x - mean(x)/sd(x)` rather than `(x - mean(x))/sd(x)` (yielding, e.g., `ZWhites_Included` mean = 2.195, SD = 1.989 instead of 0 and 1). This same error was carried into `WR+DE Meta-Analysis Aggregate Data.xlsx` for Study 4.
   - *Choice:* Per the Methods text ("all dependent measures were standardized", p. 26), compute standard z-scores `(x - mean(x)) / sd(x)` directly from the raw composite columns (`BECUT`, `Belong_r`, `NegEmot`/`IA`, `GPE_r`, `Whites_Included`, `Whites_Valued`, `Minorities_Valued`) after applying each study's stated exclusions:
     - Study 2: all `N = 199` participants.
     - Study 3: post-exclusion `Master_Outlier == 0` (`N = 221`).
     - Study 4: non-Hispanic White `Race == 8 & Ethnicity == 2` (`N = 393`).
     - Study 5: non-Hispanic White and data-quality clean `Race == 8 & Master_Outlier == 0` (`N = 327`), standardized once across the clean study sample before subsetting to CB vs. MC (`n = 169`).
     - Study 6: data-quality clean `Master_Outlier == 0` (`N = 277`), standardized once across the clean study sample before subsetting to CB vs. MC (`n = 138`, Table S36) and MC vs. EMC (`n = 145`, Table 8).
   - *Alternatives:* (a) Standardizing separately within each 2-condition comparison subset in Studies 5 and 6; (b) using the pre-computed SPSS `Z*` columns standardized on full exports prior to exclusions (which would fail in Study 4 due to the missing-parentheses bug).
7. **`brms` formula, priors, and MCMC settings:**
   - *Specification:* 4 chains, 10,000 iterations, 5,000 warmup (`20,000` post-warmup draws), `family = gaussian()`, multivariate identity threat via `brms::bf(mvbind(y1, y2, y3, y4) ~ 1)` (null) vs. `~ 1 + policy` (alternative) with `brms::set_rescor(TRUE)` (explicitly set since `brms 2.22.0` warns that future versions will default `rescor` to `FALSE`).
   - *Priors (p. 27):* `normal(0, 1)` on `class = "Intercept"` and `class = "b"`, `student_t(3, 0, 10)` on `class = "sigma"` (explicitly set per p. 27, overriding `brms 2.22.0`'s data-adaptive `student_t(3, 0, 2.5)` default), and `lkj(1)` on `class = "rescor"`. Applied per-response (`resp = "y1".."y4"`) in multivariate models so `brms 2.22.0` does not retain default per-response priors.
   - *Alternative:* Using `0 + Intercept` (uncentered intercept prior) instead of `brms`'s default centered `class = "Intercept"` prior; negligible difference because `policy` is `-0.5 / +0.5` and nearly balanced.
8. **Posterior summaries and 95% HDI:**
   - *Choice:* `beta_est` = posterior mean, `SE` = posterior SD, 95% HDI = true highest posterior density interval via `coda::HPDinterval(coda::as.mcmc(draws), prob = 0.95)` (matching the explicit "95% highest density interval [HDI]" wording and Kruschke citations, p. 29).
   - *Alternative:* `brms::summary()` default equal-tailed 95% credible intervals (2.5% and 97.5% quantiles).
9. **Bayes factors (`BF01`):**
   - *Ambiguity:* Page 30 states "All hypothesis tests calculated a Bayes Factor (BF01) using the Savage-Dickey density ratio", while pp. 26, 47, 74 and Supplement Tables S8–S26 explicitly specify fitting separate Null and Alternative (or Main Effects and Interaction) models for every univariate and 4-DV multivariate test. Moreover, `brms::hypothesis()` does not compute a joint 4D multivariate Savage-Dickey density ratio.
   - *Choice:* Compute $BF_{01} = p(y \mid M_0) / p(y \mid M_1)$ directly from the paired Null and Alternative `brms` models (`save_pars = save_pars(all = TRUE)`) using bridge sampling (`bridgesampling::bridge_sampler(..., repetitions = 5)`), which targets the exact same marginal-likelihood ratio as the theoretical Savage-Dickey density ratio for nested models with identical nuisance priors and independent tested-slope priors, works identically for 1D and 4D models, and provides direct empirical Monte Carlo SE across 5 independent repetitions.
   - *Alternatives:* Univariate `brms::hypothesis()` (logspline Savage-Dickey) for 1D tests and multivariate-normal density approximation for 4D joint Savage-Dickey ratios.

### Studies 4–6: Frequentist Manipulation Checks and Sample Counts (Claims C3–C4)

10. **Study 4 Welch's ANOVA and Cohen's $d$ (`s4_gdval_*`):**
    - `stats::oneway.test(GD_Valued ~ factor(Diversity), var.equal = FALSE)` on `N = 393`, and pooled-SD Cohen's $d$ via `lsr::cohensD(mc, cb, method = "pooled")` (default `lsr` method).
    - *Alternative:* Unequal-variance Cohen's $d$ (`method = "unequal"`).
11. **Studies 5 and 6 Tukey-adjusted pairwise comparisons (`s5_gdval_*`, `s6_incl_cm_*`, `s6_incl_exc_*`):**
    - *Ambiguity:* Both studies mention Welch's omnibus ANOVAs followed by Tukey HSD pairwise comparisons with OLS residual degrees of freedom (`df = 323` in Study 5 = `327 - 4`; `df = 273` in Study 6 = `277 - 4`), and the sign convention of the pairwise `t` statistics is not stated in the prose.
    - *Choice:* Fit 4-group OLS one-way ANOVA `aov(y ~ Diversity_f)` on the post-exclusion sample (`N = 327` in Study 5; `N = 277` in Study 6) and extract Tukey-adjusted pairwise contrasts via `pairs(emmeans::emmeans(fit, ~ Diversity_f), adjust = "tukey")` using each dataset's numeric `Diversity` level ordering (Study 5: `1=CB, 2=MC, 3=Control, 4=AIM` -> contrast `CB - MC`; Study 6: `1=CB, 2=MC, 3=AIM, 4=EMC` -> contrasts `CB - MC` and `MC - EMC`). Pairwise Cohen's $d$ computed with `lsr::cohensD(..., method = "pooled")` on the compared pair.
    - *Alternatives:* Reversing contrast direction (`MC - CB`, `EMC - MC`); Games-Howell pairwise tests (which would yield non-integer Welch dfs instead of 323 and 273).
12. **Study 6 combined MC + EMC sample count (`s6_n_mc_exc`):**
    - *Ambiguity:* `s6_n_mc_exc` references p. 67 (Statistical Validity section, before data-quality exclusions are introduced on p. 68). Pre-exclusion MC + EMC count is `160` (`81 + 79`); post-exclusion (`Master_Outlier == 0`) MC + EMC count used in Table 8 is `145` (`73 + 72`).
    - *Choice:* Export the pre-exclusion MC + EMC count (`160`) for `s6_n_mc_exc` (matching p. 67's Statistical Validity context, distinct from `s6_n` on p. 68 which specifies "after exclusions"), while fitting the Table 8 Bayesian MANOVA on the post-exclusion MC + EMC sample (`n = 145`).
    - *Alternative:* Exporting `145` for `s6_n_mc_exc`.

### Internal Meta-Analysis (Tables 9–10; Claims C2, C3, C5)

13. **Input dataset and within-study standardization:**
    - *Choice:* Load `data/raw/WR+DE Meta-Analysis Aggregate Data Unstandardized.xlsx` (all 7 study sheets, `N = 1,998` total rows), exclude ineligible non-White participants (`Race != 8`), retain participants who failed data-quality checks (`Master_Outlier == 1`, consistent with the Methods statement pooling all collected data with `N = 1,998` total and `n = 1,417` in CB vs. MC, pp. 74–75), and standardize each outcome and continuous moderator properly within each study (`(x - mean) / sd`). This avoids propagating the Study 4 arithmetic bug from the pre-standardized workbook.
    - *Alternatives:* (a) Using `WR+DE Meta-Analysis Aggregate Data.xlsx` as-is (which contains the buggy Study 4 `Z*` columns); (b) also excluding `Master_Outlier == 1` rows (`n = 1,290` in CB/MC); (c) standardizing across all rows including `Race != 8` before filtering.
14. **Random-intercept SD prior (`class = "sd"`):**
    - *Ambiguity:* The Meta-Analysis Methods (p. 74) specify random intercepts `(1 | Study)` with "weakly-informative priors for each parameter class as outlined in Study 2", without separately naming a `sd` prior (since Study 2 had no random effects).
    - *Choice:* Explicitly specify `prior(student_t(3, 0, 10), class = sd)` to match Study 2's stated scale-parameter prior (`student_t(3, 0, 10)` on `sigma`) and the release-era (2018–2020) `brms` default for `sd`.
    - *Alternative:* Using `brms 2.22.0`'s newer default `student_t(3, 0, 2.5)` on `sd`.
15. **Missing `GPE_r` in Study 6p and sample-size targets (`t9_*_n`, `t10_*_n`):**
    - *Ambiguity:* Study 6p did not measure performance expectations (`GPE_r` is 100% missing). In `brms`, `mvbind(y1, y2, y3, y4)` with `set_rescor(TRUE)` performs listwise deletion across the 4 responses (fitting `n = 1,354` across 6 studies for Table 9 identity threat, and `n = 1,352` across 6 studies for Table 10 political ideology), whereas Tables 9 and 10 print separate per-row `N` values.
    - *Choice:* Fit standard `brms` complete-case multivariate models (matching Supplement Tables S24 and S26 parameter counts `n = 87/91` and `n = 95/99`, confirming 6 studies without `mi()`), and export per-variable non-missing counts in the eligible White CB/MC sample for `t9_*_n` (and non-missing on both DV and moderator for `t10_*_n`). Complete-case `nobs(fit)` counts are also recorded in `row_flow`.
    - *Alternative:* Exporting listwise complete-case `nobs(fit)` for all four rows of each multivariate model, or modeling missing `GPE_r` via `brms::mi()`.

---

## 3. Monte Carlo Error and Convergence Diagnostics Summary

- **Single-level models (Studies 2–6; 24 `brms` fits, 12 bridge-sampling `BF01` pairs):**
  - All 24 models converged cleanly with **0 divergent transitions**, $\max \hat{R} \in [1.0002, 1.0008]$, $\min \text{ESS}_{\text{bulk}} \in [9{,}378, 20{,}062]$, and $\min \text{ESS}_{\text{tail}} \in [11{,}128, 15{,}034]$.
  - Posterior mean MCSEs are $\le 0.0014$; bridge-sampling $\log BF_{01}$ MCSEs across 5 repetitions are $\in [0.00012, 0.00173]$.
- **Multilevel meta-analysis models (Tables 9–10; 18 `brms` fits, 9 bridge-sampling `BF01` pairs; fitted with `adapt_delta = 0.95`):**
  - Because every outcome is standardized to mean 0 within each study, the true between-study random-intercept variance is near zero (`ICCs < .091`), creating a classic Neal's funnel geometry under the wide `student_t(3, 0, 10)` prior on `sd_Study`.
  - Across the 16 multilevel models with 4–7 studies (`t9_*`, `t10_ethid_*`, `t10_ntb_*`, `t10_pol_*`), mixing is strong ($\max \hat{R} \in [1.0005, 1.0037]$, $\min \text{ESS}_{\text{bulk}} \in [1{,}958, 6{,}779]$, $\min \text{ESS}_{\text{tail}} \in [744, 10{,}448]$; focal fixed-effect slopes have $\hat{R} \le 1.0006$ and $\text{ESS} > 15{,}000$; bridge-sampling $\log BF_{01}$ MCSEs $\in [0.0028, 0.0082]$), with 1 to 48 post-warmup divergent transitions out of 20,000 draws (`0.005%–0.24%`). Testing `adapt_delta = 0.99, max_treedepth = 12` on `t9_wval_alt` yielded nearly identical divergences (`39` vs. `37`) and virtually unchanged slope estimates (`-0.0006` vs. `-0.0008`), confirming this is inherent to the zero-variance funnel geometry rather than step-size tuning.
  - For the 2-study coworker-race moderation models (`t10_cow_main`, `t10_cow_int`; Studies 2 and 3 only, `N = 457`), placing a `student_t(3, 0, 10)` prior on a 2-group random intercept SD induces substantial funnel/ridge pathologies in `sd_Study` and `b_Intercept`/`r_Study` (`519` divergences in `main`, `1,189` in `int`; `t10_cow_int` $\max \hat{R} = 1.0102$, $\min \text{ESS}_{\text{tail}} = 140$, bridge-sampling $\log BF_{01}$ MCSE $= 0.2276$), while the focal interaction slopes `b_y*_policy:mod` themselves mix well ($\hat{R} \le 1.0012$, $\text{ESS}_{\text{bulk}} \in [2{,}547, 11{,}751]$).
  - All strict convergence flags (`converged = (rhat < 1.01 & ess_bulk >= 400 & ess_tail >= 400 & divergences == 0)`), exact `rhat`, `ess_bulk`, `ess_tail`, `divergences`, and `mcse` values are exported transparently in `results/repro_recode.json`.

---

## 4. Files and Web Pages Opened

All files opened were strictly inside `/home/lukas/.cache/ai-repro-packets/ballinger-2020-jpsp/3B` (listed in `PACKET.json`, plus outputs created by this recode under `analysis/02_recode/` and `results/repro_recode.json`).

### Files Opened
1. `PACKET.json`
2. `rubrics/result_contract.md`
3. `intake/targets.yaml`
4. `intake/claims.md`
5. `intake/rights.md`
6. `intake/paper.pdf`
7. `intake/supplement.pdf`
8. `intake/codebook/README.md`
9. `intake/codebook/gss_variables.csv`
10. `intake/codebook/gss_codes.csv`
11. `intake/codebook/study_2_spss_dictionary.csv`
12. `intake/codebook/study_3_spss_dictionary.csv`
13. `intake/codebook/study_5_spss_dictionary.csv`
14. `intake/codebook/study_6_spss_dictionary.csv`
15. `intake/codebook/study_6p_spss_dictionary.csv`
16. `intake/codebook/study_7_spss_dictionary.csv`
17. `env/ENVIRONMENT.md`
18. `env/restore.sh` (executed via `bash env/restore.sh`, which runs `env/restore.R`, reads `env/renv.lock`, `env/packages.json`, and `env/smoke.R`)
19. `data/raw/GSS Raw Data (8.22.19)(JTB).xls`
20. `data/raw/WR+DE Study 2 Data File.sav`
21. `data/raw/WR+DE Study 3 Data File.sav`
22. `data/raw/WR+DE Study 4 Data (9.9.19)(JTB).csv`
23. `data/raw/WR+DE Study 5 Data File.sav`
24. `data/raw/WR+DE Study 6 Data File.sav`
25. `data/raw/WR+DE Study 6p Data File.sav`
26. `data/raw/WR+DE Study 7 Data File.sav`
27. `data/raw/WR+DE Meta-Analysis Aggregate Data.xlsx`
28. `data/raw/WR+DE Meta-Analysis Aggregate Data Unstandardized.xlsx`

### Web Pages Opened
- None.
