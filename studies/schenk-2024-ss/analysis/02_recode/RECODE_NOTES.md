# Recode Design and Methodological Notes (`schenk-2024-ss`)

This document records the analytical decisions made from the paper's Data and Methods section (`intake/paper.pdf`, pp. 9–14 / journal pp. 997–1002), Table 1–3 legends, `intake/supplement.pdf`, and the variable codebook (`intake/codebook/Codebook Social Status and AI Schenk Mueller Keiser.pdf`) **prior to fitting any models or inspecting recode estimates**.

## 1. Summary of Data and Target Mapping

- **Raw observed dataset**: `data/raw/data_social_status_AI_schenk_mueller_keiser.rds` (3,468 vignette rows nested in 578 respondents, 6 vignettes per respondent; verified identical dimensions and column names to the CSV release).
- **Restricted / exempted data**: None. `intake/rights.md` confirms that no formal data exemption or restricted dataset applies to the analysis targets. All 27 targets in `intake/targets.yaml` are computable from the released data.
- **Reported count discrepancy (`txt_p12_n_judgments`)**: Data and Methods (p. 1000) states "Given the number of participants, we arrive at 3,648 vignette judgments", whereas 578 participants × 6 vignettes = 3,468 rows in the raw dataset (and Table 3 reports 3,468 vignettes for M1 and 1,262 + 1,261 + 945 = 3,468 across M2–M4). The recode computes `txt_p12_n_judgments` directly from the dataset (`nrow(d) = 3468`); "3,648" appears to be a digit transposition of 3,468.
- **Missing data in the observed panel**:
  - Level-1 outcome `acceptance`: 1 missing value out of 3,468 rows (0.03%; respondent `rowid = 498`, `entity = E2`, `situation = S2`, `ant_gender = A2`).
  - Level-2 respondent covariate `education_years`: 2 missing respondents (12 rows, 0.35%).
  - Level-2 respondent covariate `income_ppp`: 56 missing respondents (336 rows, 9.69%).
  - All experimental vignette dimensions (`entity`, `status_high`, `ant_gender`, `outcome_neg`, `transp_yes`, `bias_yes`, `situation`, `vignette_order`), `rowid`, `gender`, `age`, `country_rec`, and `hh_groesse` have zero missing values.

## 2. Pre-Execution Methodological Decisions and Alternatives

### 2.1 Fresh Multiple Imputation vs. Deposited `_MI.rds`

- **Choice**: Perform fresh multiple imputation (`m = 10`) starting from the raw observed dataset `data/raw/data_social_status_AI_schenk_mueller_keiser.rds` using `mice` 3.16.0.
- **Basis in Methods text**: Data and Methods (p. 1001) specifies multiple imputation as an active analytical step ("We employ multiple imputations to handle missing values. We use 10 imputations, corresponding to the highest number of missing values (which is for income) (Enders 2010). We checked convergence and the distributions of the imputed data. There were no anomalies."). The codebook documents only the 18 variables of the observed dataset, not the 35-column `data_social_status_AI_schenk_mueller_keiser_MI.rds` file (which contains 17 undocumented pre-created dummy variables and imputes respondent-level `income_ppp` and `education_years` separately per vignette row, yielding up to 6 distinct incomes per respondent within a single imputation).
- **Alternatives**:
  1. Fit the multilevel models directly on the deposited pre-imputed object `data_social_status_AI_schenk_mueller_keiser_MI.rds`.
  2. Listwise deletion (complete-case analysis), which is ruled out by the Methods text.

### 2.2 Multiple Imputation Specification (Multilevel Structure, Method, Iterations, Seed)

- **Choice**:
  - Software: `mice::mice()` (version 3.16.0, R 4.3.0).
  - Number of imputations: `m = 10` (stated in Methods, p. 1001).
  - Iterations: `maxit = 20` (exceeding `mice`'s default `maxit = 5` to verify mixing and convergence).
  - Primary fixed seed: `20260401`.
  - Elementary imputation methods:
    - Level-2 covariates `income_ppp` and `education_years`: `2lonly.pmm` (multilevel Level-2 predictive mean matching in `mice`) clustered on `rowid` (`predictorMatrix[, "rowid"] = -2`), using respondent-level predictors (`gender`, `age`, `country_rec`, `hh_groesse`, `education_years`, `income_ppp`) plus cluster-aggregated `acceptance`. This enforces exact constancy of respondent-level characteristics across a respondent's 6 vignettes within each imputed dataset while preserving observed empirical distributions.
    - Level-1 outcome `acceptance` (1 missing value): `pmm` (predictive mean matching, `mice` default for numeric variables) using all vignette dimensions (`entity`, `situation`, `ant_gender`, `status_high`, `outcome_neg`, `transp_yes`, `bias_yes`, `vignette_order`) and respondent characteristics (`gender`, `age`, `education_years`, `income_ppp`, `hh_groesse`, `country_rec`). `pmm` preserves the discrete 1–7 integer rating scale.
    - Excluded from imputation predictors: `deck_nr` (negligible ICC = 0.006, excluded from final modeling) and `timer_page_submit` (explicitly excluded from final analyses on p. 1001).
  - Passive post-imputation variable construction: `hhincome = income_ppp / sqrt(hh_groesse)` computed identically on each imputed dataset.
  - Subsetting for M2 (AI only): Impute on the full 3,468-row panel first, then subset each of the 10 imputed datasets to `entity == "E2"` (1,262 rows, 578 respondents). This uses all respondent information when imputing respondent-level covariates.
- **Software defaults used**: `mice` default donor pool (`donors = 5`) and default Type-1 matching (`matchtype = 1`) for `pmm`/`2lonly.pmm`; `lme4::lmer` default `REML = TRUE` and `nloptwrap` (BOBYQA) optimizer.
- **Alternatives**:
  1. Flat single-level `pmm` on the long 3,468-row data frame (`mice` default when ignoring clustering), which allows Level-2 covariates (`income_ppp`, `education_years`) to vary across vignettes within the same respondent.
  2. Imputing `hhincome` directly rather than imputing `income_ppp` and computing `hhincome = income_ppp / sqrt(hh_groesse)` passively.
  3. Using continuous multilevel imputation (`2l.norm` / `2l.pan`) for `acceptance`, which can produce non-integer or out-of-range values outside `{1..7}`.
  4. Imputing separately within the AI-only subset for M2.

### 2.3 Household Equivalence Income Scale

- **Choice**: Square-root equivalence scale `hhincome = income_ppp / sqrt(hh_groesse)`, kept unscaled in PPP-adjusted German euros.
- **Basis in Methods text**: Data and Methods (p. 1001) specifies "household equivalence income adjusted for purchase power", and the codebook documents `income_ppp` (PPP-adjusted monthly net household income in German euros) and `hh_groesse` (total household size, 1–20), without distinguishing adults from children. Because child counts are not available in the data, the modified OECD scale (`1 + 0.5*(adults-1) + 0.3*children`) is not directly computable; the OECD/LIS square-root scale (`income_ppp / sqrt(hh_groesse)`) is the standard equivalence scale for total household size. (Data inspection confirmed observed respondent mean = 2,190.67, matching Table 2's 2,190, and exact agreement with `hhincome` in `_MI.rds`.)
- **Alternatives**:
  1. Per-capita income (`income_ppp / hh_groesse`).
  2. Modified OECD scale assuming all additional household members are adults (`income_ppp / (1 + 0.5 * (hh_groesse - 1))`).
  3. Rescaling `hhincome` (e.g., per 1,000 euros) — affects only the income coefficient, not focal vignette coefficients.

### 2.4 Variable Coding and Reference Categories

All predictor codings and reference categories follow Data and Methods (pp. 998–1001), Table 1, Table 2, Table 3 footnotes, and the Codebook:
- `entity`: factor, reference = `"E2"` (Self-learning AI); contrasts `"E3"` (Human) and `"E1"` (Simple computer program). Included in M1 only.
- `status_high`: factor, reference = `"0"` (bottom ranking); contrast `"1"` (top ranking).
- `ant_gender`: factor, reference = `"A3"` (Claudia / female gender framing); contrasts `"A2"` (Paul / male gender framing) and `"A1"` (Serial number / functional framing).
- `outcome_neg`: factor, reference = `"0"` (positive outcome); contrast `"1"` (negative outcome).
- `transp_yes`: factor, reference = `"0"` (opaque); contrast `"1"` (transparent). (Note: codebook spells the column `Transparency_yes`, while the data column is `transp_yes`.)
- `bias_yes`: factor, reference = `"0"` (unbiased); contrast `"1"` (biased).
- `situation`: factor, reference = `"S3"` (Journalism / newspaper fact-checking); contrasts `"S1"` (Medical diagnosis) and `"S2"` (Job hiring / recruitment).
- `gender`: factor, reference = `"1"` (female); contrasts `"2"` (male) and `"3"` (other).
- `region`: factor constructed from `country_rec` by collapsing `"3"` (EU, n = 68) and `"4"` (Non-EU, n = 14) into `"Other"` (n = 82, reference category), with contrasts `"Germany"` (`"1"`, n = 426) and `"Switzerland_Austria"` (`"2"`, n = 70), matching Data and Methods (p. 1001), Table 2, and Table 3 footnote 5.
- `education_years`, `age`, `hhincome`, `vignette_order`: continuous numeric predictors (linear terms).

### 2.5 Multilevel Regression Estimation and Pooling

- **Choice**: Two-level linear random-intercept model via `lme4::lmer(..., REML = TRUE)` with random intercept `(1 | rowid)` (vignettes nested in respondents; deck level omitted per Methods p. 1001 because deck ICC = 0.006 < 0.05). Fixed-effect estimates, standard errors, and two-tailed p-values pooled across the 10 imputations via Rubin's rules in `mice::pool()` (using `broom.mixed` extraction and Barnard-Rubin adjusted degrees of freedom).
- **Software defaults**: `lme4::lmer` defaults (`REML = TRUE`, `optimizer = "nloptwrap"` / BOBYQA); `mice::pool` default Barnard-Rubin degrees of freedom using `df.residual` from `lme4::lmer`.
- **Alternatives**:
  1. Maximum likelihood (`REML = FALSE`) instead of REML.
  2. `nlme::lme()` instead of `lme4::lmer()`.
  3. Satterthwaite or Kenward-Roger degrees of freedom passed as `dfcom` into `mice::pool()`, or asymptotic normal (`z`) p-values instead of Barnard-Rubin `t` p-values. (With $N \ge 1,262$ and negligible FMI on randomized vignette dimensions, `t` and `z` p-values are virtually identical.)

### 2.6 Post-Hoc Framing Equality Test (`txt_p14_framing_eq_f`, `txt_p14_framing_eq_p`)

- **Choice**: Test the linear hypothesis `ant_genderA2 = ant_genderA1` (Male gender framing = Functional framing) in **Model 2 (AI-only model)** using `car::linearHypothesis()` dispatched via `carEx::linearHypothesis.mira` (Li-Raghunathan-Rubin $D_1$ Wald F-test with Reiter denominator degrees of freedom).
- **Basis in Methods/Results text**: On p. 1002 (PDF p. 14), the test is reported inside the paragraph dedicated to M2 ("M2 for the AI is of special interest. ... As before, we do not find significant effects of male gender framing or a functional framing by a serial number in contrast to female gender framing. A post-hoc test on the equality of the coefficients for male gender framing and functional framing turns out insignificant..."). Although the sentence does not repeat "in M2", M2 is the grammatical and substantive subject of the paragraph, and H3/H4 concern the moral acceptability of AI.
- **Alternatives**:
  1. Running the same equality test in **M1 (pooled all-agent model)** rather than M2.
  2. Using `mitml::testConstraints()` (Wald D1 with asymptotic/Reiter df) or `mice::D1()` nested-model Wald test; for a 1-df contrast, the F-statistic $F = (\hat\beta_{\text{male}} - \hat\beta_{\text{func}})^2 / T_{\text{Rubin}}$ is algebraically identical across `carEx::linearHypothesis.mira` and `mitml::testConstraints()`.

### 2.7 Monte Carlo Error and Checkpointing Strategy

- To quantify Monte Carlo error (`mcse`) arising from the stochastic $m = 10$ multiple imputation step, we run `R = 20` independent replicate MI runs with fixed seeds `20260401` through `20260420` (each with `m = 10`, `maxit = 20`), saving checkpoints to `analysis/02_recode/checkpoints/` after each replicate so runs are resumable.
- Primary exported point estimates come from the first fixed seed (`20260401`).
- For every model-derived target, `mcse` is recorded as the sample standard deviation of the pooled target across the `R = 20` independent MI replicates (estimating the Monte Carlo standard error of a single $m = 10$ MI run).
- All diagnostic summaries (MI chain convergence PSRF, bounds checks, respondent-level constancy, `loggedEvents`, `lmer` convergence and singularity across all 10 imputations, Rubin's FMI/RIV) are checked and recorded in `results/repro_recode.json` and Section 3 below.

---

## 3. Execution Diagnostics, Monte Carlo Error, and Verification

Running `bash analysis/02_recode/run.sh` from the study root executed 20 independent `mice` 3.16.0 multiple-imputation replicates (`m = 10`, `maxit = 20`, seeds `20260401`–`20260420`, checkpointed under `analysis/02_recode/checkpoints/`) and exported all 27 targets to `results/repro_recode.json`.

### 3.1 Primary Run Diagnostics (`seed = 20260401`, `m = 10`, `maxit = 20`)

- **Multiple imputation (`mice` 3.16.0)**:
  - `loggedEvents`: `0` (no collinearity drops or warnings).
  - Level-2 constancy within each imputed dataset: `max unique values per respondent = 1` for both `income_ppp` and `education_years`.
  - Support/bounds checks across all 10 imputations: all `acceptance` values are integers in `[1, 7]`, all `income_ppp > 0`, and all `education_years` in `[9, 18]`.
  - Across-chain Gelman-Rubin $\hat{R}$ over iterations 11–20 (`chainMean` / `chainVar`):
    - `income_ppp` mean: `0.9955`, var: `0.9986`
    - `education_years` mean: `1.0349`, var: `1.0155` (only 2 respondents missing `education_years`)
    - `acceptance` mean: `0.9603` (only 1 vignette observation missing `acceptance`)
    - `mi_max_rhat`: `1.0349` (well below `1.10`).
- **Multilevel REML fits (`lme4::lmer` 1.1-35.5)**:
  - **M1 (All agents, 3,468 vignettes, 578 respondents)**: all 10 imputations converged cleanly with `0` optimizer convergence warnings, `0` singular fits, and `max_rel_gradient = 6.40e-09`.
  - **M2 (AI only, 1,262 vignettes, 578 respondents)**: all 10 imputations converged cleanly with `0` optimizer convergence warnings, `0` singular fits, and `max_rel_gradient = 2.07e-08`.
  - Informational scaling note: `lme4` emitted the standard message `"Some predictor variables are on very different scales: consider rescaling"` because `hhincome` is kept unscaled in raw PPP euros (hundreds to thousands) alongside binary 0/1 vignette indicators. This did not affect optimizer convergence (`max_rel_gradient < 3e-08` across all fits).
- **Post-hoc framing equality test in M2 (`car::linearHypothesis` / `carEx::linearHypothesis.mira`)**:
  - Hypothesis: `ant_genderA2 = ant_genderA1` (`num_df = 1`, `den_df = 1239.69`).
  - `F = 0.471888`, `p = 0.492249`, `RIV = 0.001611`, `FMI = 0.001609`.

### 3.2 Exported Targets and Monte Carlo Standard Error (`R = 20` independent MI runs)

| Target ID | Primary Estimate (`seed = 20260401`) | MCSE (`SD` across 20 runs) | Range across 20 runs | Method |
|---|---:|---:|---|---|
| `t3_m1_human_b` / `txt_p14_human_b` | `1.165854` | `0.000613` | `[1.165233, 1.167352]` | `iterative` |
| `t3_m1_human_se` | `0.067962` | `0.000009` | `[0.067928, 0.067962]` | `iterative` |
| `t3_m1_human_p` | `2.3405e-63` | `3.1901e-64` | `[1.4645e-63, 2.5446e-63]` | `iterative` |
| `t3_m2_orgstatus_b` / `txt_p17_m2_orgstatus_b` | `0.201165` | `0.000993` | `[0.198857, 0.202130]` | `iterative` |
| `t3_m2_orgstatus_se` | `0.088392` | `0.000021` | `[0.088323, 0.088413]` | `iterative` |
| `t3_m2_orgstatus_p` | `0.023026` | `0.000669` | `[0.022367, 0.024573]` | `iterative` |
| `t3_m1_cp_b` | `-0.061793` | `0.000446` | `[-0.062208, -0.060616]` | `iterative` |
| `t3_m1_cp_se` | `0.058958` | `0.000006` | `[0.058940, 0.058958]` | `iterative` |
| `t3_m2_male_b` | `-0.054621` | `0.000811` | `[-0.056280, -0.053364]` | `iterative` |
| `t3_m2_male_se` | `0.113755` | `0.000020` | `[0.113699, 0.113785]` | `iterative` |
| `t3_m2_functional_b` | `-0.126824` | `0.000405` | `[-0.127015, -0.125708]` | `iterative` |
| `t3_m2_functional_se` | `0.105869` | `0.000014` | `[0.105809, 0.105869]` | `iterative` |
| `txt_p14_framing_eq_f` | `0.471888` | `0.014501` | `[0.436876, 0.487821]` | `iterative` |
| `txt_p14_framing_eq_p` | `0.492249` | `0.006737` | `[0.485032, 0.508757]` | `iterative` |
| `t3_m1_male_b` | `0.000856` | `0.000456` | `[-0.000373, 0.001255]` | `iterative` |
| `t3_m1_male_se` | `0.058992` | `0.000006` | `[0.058970, 0.058992]` | `iterative` |
| `t3_m1_functional_b` | `-0.013990` | `0.000189` | `[-0.014183, -0.013535]` | `iterative` |
| `t3_m1_functional_se` | `0.067842` | `0.000004` | `[0.067832, 0.067844]` | `iterative` |
| `t3_m1_n_vignettes` / `txt_p12_n_judgments` | `3468` | — | deterministic | `closed_form` |
| `t3_m1_n_resp` / `abs_n_participants` / `txt_p12_n_participants` / `t3_m2_n_resp` | `578` | — | deterministic | `closed_form` |
| `t3_m2_n_vignettes` | `1262` | — | deterministic | `closed_form` |

## 4. Files and Web Pages Opened

All files opened were strictly inside `/home/lukas/.cache/ai-repro-packets/schenk-2024-ss/3B`:

### Packet input files read
- `/home/lukas/.cache/ai-repro-packets/schenk-2024-ss/3B/PACKET.json`
- `/home/lukas/.cache/ai-repro-packets/schenk-2024-ss/3B/rubrics/result_contract.md`
- `/home/lukas/.cache/ai-repro-packets/schenk-2024-ss/3B/intake/targets.yaml`
- `/home/lukas/.cache/ai-repro-packets/schenk-2024-ss/3B/intake/claims.md`
- `/home/lukas/.cache/ai-repro-packets/schenk-2024-ss/3B/intake/rights.md`
- `/home/lukas/.cache/ai-repro-packets/schenk-2024-ss/3B/intake/paper.pdf`
- `/home/lukas/.cache/ai-repro-packets/schenk-2024-ss/3B/intake/supplement.pdf`
- `/home/lukas/.cache/ai-repro-packets/schenk-2024-ss/3B/intake/codebook/Codebook Social Status and AI Schenk Mueller Keiser.pdf`
- `/home/lukas/.cache/ai-repro-packets/schenk-2024-ss/3B/env/ENVIRONMENT.md`
- `/home/lukas/.cache/ai-repro-packets/schenk-2024-ss/3B/env/packages.json`
- `/home/lukas/.cache/ai-repro-packets/schenk-2024-ss/3B/env/restore.sh` (which also read `env/renv.lock` during runtime restoration)
- `/home/lukas/.cache/ai-repro-packets/schenk-2024-ss/3B/data/raw/data_social_status_AI_schenk_mueller_keiser.csv`
- `/home/lukas/.cache/ai-repro-packets/schenk-2024-ss/3B/data/raw/data_social_status_AI_schenk_mueller_keiser.rds`
- `/home/lukas/.cache/ai-repro-packets/schenk-2024-ss/3B/data/raw/data_social_status_AI_schenk_mueller_keiser_MI.rds` (inspected metadata/structure only; not used for modeling)

### Recode files created and read
- `/home/lukas/.cache/ai-repro-packets/schenk-2024-ss/3B/analysis/02_recode/RECODE_NOTES.md`
- `/home/lukas/.cache/ai-repro-packets/schenk-2024-ss/3B/analysis/02_recode/recode.R`
- `/home/lukas/.cache/ai-repro-packets/schenk-2024-ss/3B/analysis/02_recode/run.sh`
- `/home/lukas/.cache/ai-repro-packets/schenk-2024-ss/3B/analysis/02_recode/checkpoints/mi_rep_01_seed_20260401.rds` through `mi_rep_20_seed_20260420.rds`
- `/home/lukas/.cache/ai-repro-packets/schenk-2024-ss/3B/analysis/02_recode/checkpoints/summary_diagnostics.rds`
- `/home/lukas/.cache/ai-repro-packets/schenk-2024-ss/3B/results/repro_recode.json`

### Web pages opened
- None. (Only `bash env/restore.sh` downloaded the pinned R 4.3.0 `.deb` binary and CRAN/Posit/R-Forge packages declared in `env/renv.lock`.)

