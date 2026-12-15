# Independent Methods Recode Notes — Kiss & Linnell (2024)

This document records the pre-committed methodological readings, alternatives, software defaults, seeds, diagnostics, and Monte Carlo errors for the independent Methods-based recode of Kiss & Linnell (2024, *Scientific Reports* 14:9485) in `analysis/02_recode/recode.R` (entry point: `analysis/02_recode/run.sh`, run from the study root).

All modeling choices were committed from the Methods/Results prose and structural inspection of the raw data schema **before** fitting any statistical models or inspecting recode estimates. No reading was selected or adjusted to match printed values in the paper.

---

## 1. Data Scope and Restricted-Data Check

All 130 targets in `intake/targets.yaml` are computable from the released `data/raw/Experiment 1/Raw data.xlsx` (106 participants × 340 trials = 36,040 rows) and `data/raw/Experiment 2/Raw data.xlsx` (77 participants × 340 trials = 26,180 rows). None of the 130 targets rely on restricted or exempted datasets (`restricted_data` count = 0).

Structural notes verified prior to modeling:
- `Reaction time` in both workbooks is stored in **seconds** (go-trial median ~0.45–0.46 s), whereas the paper specifies RT in **milliseconds (ms)** (pp. 3, 10); values are converted via `rt_ms = rt_s * 1000`.
- `No-go trial` / `no_go` is `TRUE` for no-go trials (3 per block × 5 blocks × 2 conditions = 30 per participant: 3,180 in Exp 1; 2,310 in Exp 2) and `NA` for go trials (32,860 in Exp 1; 23,870 in Exp 2). Go trials have 0 missing RTs; no-go trials have numeric RT on commission errors (false alarms) and `NA` on correct withholds.
- `Thought probe` / `thought_response`, `Arousal`, and `Mood` are non-missing on the exact same 30 probe rows per participant × condition (6,360 probes in Exp 1; 4,620 probes in Exp 2).
- `presentation order` is constant within each participant (`ID` is strictly nested inside `presentation_order`: Exp 1 has 51 `TRUE` / 55 `FALSE`; Exp 2 has 38 `TRUE` / 39 `FALSE`).
- `trial number` runs 1–34 within each of `block number` 1–5, so `time_on_task = (block - 1) * 34 + trial_in_block` uniquely spans 1–170 in every participant × condition cell.

---

## 2. Methodological Ambiguities, Pre-Committed Choices, and Alternatives

### 2.1 RT Trial Filtering and `rt_excluded_points`
- **Ambiguity:** The paper states that "numbers below 100 ms or above 5000 ms were excluded (in total 1084 data points)" (p. 10), without explicitly stating whether no-go false-alarm RTs (or blank no-go cells) were included in the RT pool or exclusion count.
- **Pre-committed choice:** Restrict RT analyses and the RT exclusion count to **go trials** (`is.na(no_go)`) with `rt_ms < 100 | rt_ms > 5000` (giving 260 in Exp 1 + 73 in Exp 2 = 333 excluded points; 0 exact boundary values at 100 ms or 5000 ms). The Methods explicitly define go trials as the reaction-time task and no-go trials as false-alarm trials whose clock automatically stops at 5 s (p. 6), explaining why only go trials can exceed 5000 ms.
- **Alternatives:**
  1. Count `< 100 ms` or `> 5000 ms` across all non-NA RT rows including no-go false alarms (268 + 77 = 345).
  2. Include no-go `NA` withhold cells in the excluded count or apply a different outlier/trimming rule.

### 2.2 Model Family for Binary Thought-Probe Mixed Models (`e{1,2}_{tf,mw,ed}_music_*`)
- **Ambiguity:** The paper refers to all mixed models as "linear mixed models" (pp. 8–10) without naming a link function, yet explicitly distinguishes thought-probe outcomes as a **"binary dependent variable"** where each state is "compared to all other states as the reference category" (p. 9) versus the **"continuous dependent variable"** phrasing used for RT, mood, and arousal (pp. 10–12), while reporting `t(df)` tests.
- **Pre-committed choice:** Fit a **binomial generalized linear mixed model with logit link** (`family = binomial(link = "logit")`) via `MASS::glmmPQL` (penalized quasi-likelihood via `nlme::lme`, with nested random intercepts `~ 1 | presentation_order_f / id`), which directly respects the binary dependent variable with reference category and natively yields `b` (log-odds), `se`, finite-sample `t`, Pinheiro–Bates containment `df`, and `p`. Pre-committed technical fallback: `lme4::glmer(..., family = binomial("logit"))` with residual `df = n - p` if `glmmPQL` failed to converge (not triggered; all 6 `glmmPQL` models converged).
- **Alternatives:**
  1. `lme4::glmer(..., family = binomial(link = "logit"))` (Laplace approximation, dispersion fixed at 1, Wald `z` statistic rather than `t(df)`).
  2. Gaussian linear mixed model (`lmerTest::lmer`) treating the 0/1 indicator as continuous (linear probability model; probability-difference scale rather than log-odds).
  3. Multinomial mixed model modeling all four attentional states jointly rather than separate one-vs-rest binary models.

### 2.3 Random-Effects Structure (`subjects`, `presentation order`, and Barr et al. 2013)
- **Ambiguity:** Page 8 states that "presentation order was added to the models as a random effect when testing the effect of music P/A on the dependent variables, following Barr's recommendation to choose the maximum random effect structure^88", while every per-model description (pp. 9–12) states only "subjects and presentation order were entered as random effects and music P/A as a fixed effect" (and for `arousal ~ attentional-state category`, "subjects were entered as random effects") without mentioning random slopes.
- **Pre-committed choice:** **Random intercepts only**—`(1 | id) + (1 | presentation_order_f)` (equivalently `~ 1 | presentation_order_f / id` in `nlme`/`glmmPQL`, since `id` is strictly nested in `presentation_order_f`) for all `music P/A` models, and `(1 | id)` for `arousal ~ att_state`. This follows the literal specification repeated in every model section and reflects the placement of the Barr citation to justify adding `presentation_order` as a random effect.
- **Alternatives:**
  1. Maximal by-subject random slopes for the within-subject factor `music P/A`: `(1 + music_absent_num | id) + (1 | presentation_order_f)` (and by-subject random slopes for `att_state` in `arousal ~ att_state`).
  2. Treating 2-level `presentation_order` as a fixed effect rather than a random effect (which avoids boundary/singular variance estimates on a 2-level grouping factor).

### 2.4 Time-on-Task Covariate
- **Ambiguity:** Page 3 and Page 8 explicitly state that `time-on-task` (trials 1–170 across 5 blocks of 34 trials) was added as a covariate when testing the effect of `music P/A` on the dependent variables, whereas the per-subsection model summaries (pp. 9–12) list only `music P/A` as fixed effect.
- **Pre-committed choice:** Include `time_on_task` (1–170, standardized to `tot_z` for numerical Hessian conditioning—mathematically invariant for the `music_absent_num` fixed effect, SE, df, t, and p) as an additive fixed covariate in all `Y ~ music P/A` mixed models, and omit it in `arousal ~ att_state` (matching p. 8's explicit scope "when testing the effect of music P/A on the dependent variables" and p. 12).
- **Alternatives:**
  1. Omit `time_on_task` from all mixed models.
  2. Model `block` (1–5) as a categorical/linear covariate, or cumulative trial 1–340 across both halves.

### 2.5 Coding and Sign Conventions
- **Mixed models (`Y ~ music P/A`):** Per the Results text (pp. 9–13) and `intake/targets.yaml`, positive `b` denotes higher values in `music-absent` than `music-present`. Implemented via `music_absent_num = 1` (`music-absent`) vs `0` (`music-present`).
- **Mixed models (`arousal ~ attentional-state category`):** Per p. 12–13 and `intake/targets.yaml`, `task-focus` (code `2`) is the reference level and `external-distraction` (code `3`) is contrasted against it (`ED - TF`, so negative `b` means higher arousal in task-focus).
- **PROCESS v4.0 mediation (`X`, `M`, `Y`):**
  - `X = music_present_num` (`1` = music-present, `0` = music-absent), matching the raw boolean column in `Raw data.xlsx` and the verbal causal direction in pp. 12–14 ("music P/A increases mood valence ... which increases subjective arousal ... which in turn leads to more frequent task-focus / external-distraction and faster RT").
  - Binary `Y` for balance outcomes follows the raw Coding sheet ordering (`1` = mind-wandering < `2` = task-focus; `1` = mind-wandering < `3` = external-distraction) and PROCESS v4.0's documented convention (smaller numeric value = 0, larger value = 1): `Y = 1` for task-focus (MW vs TF) and `Y = 1` for external-distraction (MW vs ED).
  - Continuous `Y` for RT is `rt_ms` on valid go-trial probes.
  - **Alternative:** Reversing `X` or binary `Y` negates the sign of `IE` and its CI bounds.

### 2.6 PROCESS v4.0 Mediation Unit, Subsetting, Covariates, and Bootstrap
- **Ambiguity:** The paper states it used PROCESS macro v4.0 ("an observed variable ordinary least squares and logistic regression path analysis modelling tool", Hayes 2022) with 5000 bootstrap samples for unstandardised indirect effects, without stating how participant clustering was handled, exact RT-probe subsetting, whether covariates were included, or the bootstrap CI type.
- **Pre-committed choice:**
  - **Unit:** Probe-level observed rows (required for logistic regression on binary probe states and consistent with PROCESS v4.0's observed-variable OLS/logistic architecture):
    - MW vs TF: probes with `thought_probe %in% c(1, 2)` (Exp 1: `n = 5064`; Exp 2: `n = 3475`).
    - MW vs ED: probes with `thought_probe %in% c(1, 3)` (Exp 1: `n = 2842`; Exp 2: `n = 2036`).
    - RT: go-trial probes with valid RT in `[100, 5000]` ms (Exp 1: `n = 5724`; Exp 2: `n = 4184`).
  - **Path models:** Standard PROCESS Model 4 (`M ~ X` OLS, `Y ~ X + M` OLS/logistic; `IE = a * b`) and Model 6 (`M1 ~ X` OLS, `M2 ~ X + M1` OLS, `Y ~ X + M1 + M2` OLS/logistic; `IE = a1 * d21 * b2`), **no covariates** (matching pp. 12–14).
  - **Point estimate and CI:** Original-sample product of coefficients for `IE`; 95% **percentile** bootstrap CI (`2.5%` and `97.5%` quantiles via R's `quantile(..., type = 7)`) from `B = 5000` nonparametric row-level resamples with replacement (matching PROCESS v4.0 defaults).
- **Alternatives:**
  1. Cluster (participant-level) bootstrap or multilevel mediation accounting for repeated measures within participants.
  2. Including no-go false-alarm probe trials with RT in `[100, 5000]` ms in the RT mediation models (`n = 6123` in Exp 1; `n = 4476` in Exp 2).
  3. Aggregating to participant × condition averages before mediation (incompatible with logistic regression for binary outcomes).
  4. Including `time_on_task` and/or `presentation_order` as covariates in PROCESS.
  5. BCa instead of percentile bootstrap intervals.

---

## 3. Software Defaults, Seeds, Checkpointing, and Diagnostics

- **Runtime:** R `4.6.1` (`x86_64-pc-linux-gnu`) restored via `bash env/restore.sh` into `env/renv/library`.
- **Key packages:** `readxl 1.6.0`, `dplyr 1.2.1`, `lme4 2.1-0`, `lmerTest 3.2-1`, `MASS 7.3-66`, `nlme 3.1-172`, `jsonlite 2.0.0`.
- **Software defaults:**
  - `MASS::glmmPQL`: PQL iteration via `nlme::lme` (default REML inner step, estimated quasi-binomial dispersion `sigma`, Pinheiro–Bates containment `DF`).
  - `lmerTest::lmer`: `REML = TRUE`, default `nloptwrap` (BOBYQA) optimizer, Satterthwaite denominator degrees of freedom (`ddf = "Satterthwaite"`).
  - Mediation path fits: `stats::lm.fit` (OLS) and `stats::glm.fit(..., family = binomial("logit"), control = glm.control(epsilon = 1e-8, maxit = 50))` (IRLS).
- **Seeds & Checkpoints:**
  - `MASTER_SEED = 20260401L`; each of the 19 bootstrap mediation models uses a deterministic seed `MASTER_SEED + i` (`20260402L`–`20260420L`) with `N_BOOT = 5000L`.
  - Checkpoints are saved to `analysis/02_recode/checkpoints/` (`mixed_models.rds` and `med_<tag>.rds`); pass `--force` to `run.sh` to recompute from scratch.

### 3.1 Mixed-Model Diagnostics
All 14 mixed models converged (`converged = TRUE`):
- **Binary GLMMs (`MASS::glmmPQL`):** All 6 models converged cleanly (Exp 1: `n = 6360`, `df = 6252`; Exp 2: `n = 4620`, `df = 4541`).
- **Continuous LMMs (`lmerTest::lmer`):** All 8 models converged with `opt == 0` and no convergence warnings. Three models (`e2_rt_music`, `e1_mood_music`, `e1_arousal_music`) had `isSingular == TRUE` due to the 2-level `presentation_order` random-intercept variance hitting its 0 boundary (expected with a 2-level grouping factor; logged in `warnings` and `diagnostics.singular`).

### 3.2 Bootstrap Mediation Diagnostics and Monte Carlo Error (MCSE)
All 19 mediation models completed 5000/5000 converged bootstrap draws (`n_failed = 0`, `converged = TRUE`).
- `mcse` on `*_ie` is `boot_se / sqrt(5000)` (note: the exported `IE` point estimate is the deterministic original-sample product of coefficients, while `mcse` records the Monte Carlo standard error of the bootstrap mean at `B = 5000`).
- `mcse` on `*_ci_lo` and `*_ci_hi` is the quantile Monte Carlo SE $\sqrt{p(1-p)} / (\sqrt{B}\,\hat{f}(\hat{q}_p))$ with Gaussian kernel density $\hat{f}$ evaluated at $\hat{q}_p$.

| Model | Seed | `n` | Failed | `IE` | `95% CI` | `MCSE(IE)` | `MCSE(CI_lo)` | `MCSE(CI_hi)` |
|---|---:|---:|---:|---:|---|---:|---:|---:|
| `e1_med_mood_mwtf` | 20260402 | 5064 | 0 | 0.1782 | [0.1461, 0.2143] | 0.00025 | 0.00054 | 0.00070 |
| `e1_med_mood_mwed` | 20260403 | 2842 | 0 | 0.0635 | [0.0188, 0.1102] | 0.00033 | 0.00085 | 0.00090 |
| `e1_med_mood_rt` | 20260404 | 5724 | 0 | -10.2974 | [-15.4878, -5.5700] | 0.03599 | 0.10058 | 0.08233 |
| `e2_med_mood_mwtf` | 20260405 | 3475 | 0 | 0.2933 | [0.2375, 0.3555] | 0.00043 | 0.00100 | 0.00127 |
| `e2_med_mood_mwed` | 20260406 | 2036 | 0 | 0.1381 | [0.0783, 0.1999] | 0.00045 | 0.00098 | 0.00117 |
| `e2_med_mood_rt` | 20260407 | 4184 | 0 | -13.3349 | [-18.2585, -8.8797] | 0.03368 | 0.10069 | 0.07631 |
| `e1_med_arousal_mwtf` | 20260408 | 5064 | 0 | 0.1923 | [0.1265, 0.2613] | 0.00049 | 0.00116 | 0.00129 |
| `e1_med_arousal_mwed` | 20260409 | 2842 | 0 | 0.0178 | [0.0052, 0.0345] | 0.00011 | 0.00018 | 0.00040 |
| `e1_med_arousal_rt` | 20260410 | 5724 | 0 | -5.2968 | [-7.7141, -3.1560] | 0.01638 | 0.05402 | 0.03925 |
| `e2_med_arousal_mwtf` | 20260411 | 3475 | 0 | 0.3672 | [0.2542, 0.4875] | 0.00084 | 0.00204 | 0.00241 |
| `e2_med_arousal_mwed` | 20260412 | 2036 | 0 | 0.1731 | [0.1199, 0.2311] | 0.00040 | 0.00096 | 0.00113 |
| `e2_med_arousal_rt` | 20260413 | 4184 | 0 | -8.6987 | [-11.9741, -5.8365] | 0.02217 | 0.06698 | 0.04257 |
| `e1_ser_ma_mwtf` | 20260414 | 5064 | 0 | 0.3194 | [0.2674, 0.3763] | 0.00039 | 0.00096 | 0.00110 |
| `e1_ser_am_mwtf` | 20260415 | 5064 | 0 | -0.0285 | [-0.0425, -0.0165] | 0.00009 | 0.00028 | 0.00020 |
| `e2_ser_ma_mwtf` | 20260416 | 3475 | 0 | 0.4294 | [0.3544, 0.5128] | 0.00056 | 0.00142 | 0.00157 |
| `e1_ser_ma_mwed` | 20260417 | 2842 | 0 | 0.0405 | [0.0127, 0.0711] | 0.00021 | 0.00052 | 0.00064 |
| `e2_ser_ma_mwed` | 20260418 | 2036 | 0 | 0.1558 | [0.1185, 0.1993] | 0.00029 | 0.00067 | 0.00104 |
| `e1_ser_ma_rt` | 20260419 | 5724 | 0 | -8.4201 | [-11.3769, -5.5942] | 0.02080 | 0.06153 | 0.04622 |
| `e2_ser_ma_rt` | 20260420 | 4184 | 0 | -9.7375 | [-12.7079, -7.0609] | 0.02022 | 0.06259 | 0.04596 |

---

## 4. Files and Web Pages Opened

### Files Opened (all within `/home/lukas/.cache/ai-repro-packets/kiss-2024-sr/3B`)
1. `/home/lukas/.cache/ai-repro-packets/kiss-2024-sr/3B/PACKET.json`
2. `/home/lukas/.cache/ai-repro-packets/kiss-2024-sr/3B/rubrics/result_contract.md`
3. `/home/lukas/.cache/ai-repro-packets/kiss-2024-sr/3B/intake/targets.yaml`
4. `/home/lukas/.cache/ai-repro-packets/kiss-2024-sr/3B/intake/claims.md`
5. `/home/lukas/.cache/ai-repro-packets/kiss-2024-sr/3B/intake/rights.md`
6. `/home/lukas/.cache/ai-repro-packets/kiss-2024-sr/3B/intake/codebook/README.md`
7. `/home/lukas/.cache/ai-repro-packets/kiss-2024-sr/3B/intake/codebook/experiment_1_coding.tsv`
8. `/home/lukas/.cache/ai-repro-packets/kiss-2024-sr/3B/intake/codebook/experiment_2_coding.tsv`
9. `/home/lukas/.cache/ai-repro-packets/kiss-2024-sr/3B/env/ENVIRONMENT.md`
10. `/home/lukas/.cache/ai-repro-packets/kiss-2024-sr/3B/env/restore.sh`
11. `/home/lukas/.cache/ai-repro-packets/kiss-2024-sr/3B/env/packages.json`
12. `/home/lukas/.cache/ai-repro-packets/kiss-2024-sr/3B/env/renv.lock` (read programmatically by `bash env/restore.sh`)
13. `/home/lukas/.cache/ai-repro-packets/kiss-2024-sr/3B/intake/paper.pdf`
14. `/home/lukas/.cache/ai-repro-packets/kiss-2024-sr/3B/data/raw/Experiment 1/Raw data.xlsx`
15. `/home/lukas/.cache/ai-repro-packets/kiss-2024-sr/3B/data/raw/Experiment 2/Raw data.xlsx`

### Web Pages Opened
- None. (Only `bash env/restore.sh` accessed the locked CRAN snapshot repository configured in `env/renv.lock` to restore R packages.)
