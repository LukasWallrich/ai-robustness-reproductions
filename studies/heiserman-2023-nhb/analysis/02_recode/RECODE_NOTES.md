# Independent Methods-Based Recode Notes (Heiserman & Simpson, 2023, *Nature Human Behaviour*)

All methodological decisions below were committed strictly from the paper's Methods text (`intake/paper.pdf`), Supplementary Information (`intake/supplement.pdf`), codebooks (`intake/codebook/workers.md`, `intake/codebook/managers.md`), and availability audit (`intake/rights.md`) **before running any statistical model or inspecting recoded estimates**. No printed result in the paper or supplement was used to select between readings or to tune any specification.

---

## 1. Runtime, Determinism, and Software Defaults

- **Runtime**: R 4.6.1 restored from `env/renv.lock` via `bash env/restore.sh` (`R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library" Rscript --vanilla analysis/02_recode/recode.R`).
- **Original software vs recode software**: The paper reports using Stata 14.2 (`regress`, `mixed`, `khb`, `ttest`) and an Excel workbook adapted from Goh, Hall & Rosenthal (2016) for the mini meta-analysis. This recode is implemented independently in R using `haven`, `dplyr`, `lme4`, base `stats`, and `jsonlite`.
- **Seed & stochasticity**: A fixed RNG seed (`20261212L`) is set at script startup. All 139 targets use deterministic estimators (`closed_form` for counts, OLS, single-sample $t$-tests, fixed-effects mini meta-analysis, and linear KHB decomposition; deterministic `optimizer` REML via `lme4::lmer` with `nloptwrap`/BOBYQA default for mixed-effects models). No Monte Carlo sampling is required; `lmer` optimizer convergence and singularity diagnostics are recorded in `results/repro_recode.json`.

---

## 2. Methodological Ambiguities, Chosen Readings, and Alternatives

### 2.1 Blank Study 1 Row & Sample Counts (`p1_n_total_s1_5`, `tab1_s1_*`, `fig2_*`)
- **Observation from data audit**: `data/raw/combined data OSF.dta` has 1,184 rows across Studies 1–5, including 102 rows for Study 1 with `sample == 1`. However, one Study 1 row has `cond = NA`, `tokens = NA`, and `NA` across all 47 participant fields (only `method_tokens = 1`, `students = 1`, `study = 1`, `sample = 1` are populated). All other 1,183 rows (both `sample == 1` and `sample == 0`) have valid `cond` and effort measurements.
- **Chosen reading**: Define a valid participant record consistently as `!is.na(cond)` (yielding Study 1 total = 101, analytic = 101; Studies 1–5 total = 1,183, analytic = 1,041). A row lacking treatment assignment and outcome cannot enter any experimental analysis.
- **Alternatives**: Count raw rows in `combined data OSF.dta` (`nrow` = 102 in Study 1, 1,184 total; `sum(sample == 1)` = 102 in Study 1, 1,042 analytic).

### 2.2 Unavailable Study 6 Recruited Counts (`tab1_s6_n_total`, `p1_n_managers`, `p8_s6_n_total`)
- **Finding**: `data/raw/manager survey data OSF.dta` contains only the 107 retained analytic participants. As documented in `intake/rights.md`, screened-out manager records are omitted from the public OSF release (no formal data restriction or exemption is declared).
- **Chosen handling**: Export `{"value": null, "cause_code": "source_unavailable", "cause": "..."}` per `rubrics/result_contract.md` Section 2.

### 2.3 From-Scratch Variable Construction & Within-Study Pooled-SD Standardization
- **Effort (`effort_raw`)**: `tokens` (0–10) in Studies 1–2; `log(numbersearches)` (natural logarithm; all analytic counts $\ge 1$) in Studies 3–5.
- **Effort–reward slope (`slope_raw`)**: Following Methods (p. 7), computed as the mean of adjacent step differences across non-missing pairs (`rowMeans(..., na.rm = TRUE)`, `NaN -> NA`): 5 differences across `s2_tokens_0`..`s2_tokens_10` in Study 2 (0 missing); 4 differences across `muchlower_score`..`muchhigher_score` in Studies 3–5 (leaving 1 case in Study 5 with only `same_score` observed as `NA`, and 5 cases with partial missingness averaged over available adjacent pairs).
  - *Alternative*: Require all 5 bonus-expectation items to be non-missing (complete-item case), which would exclude 5 additional Study 5 participants.
- **Within-study standardization ("using the pooled standard deviation within each study", Methods p. 8)**:
  - **Chosen reading**: Standardize `effort_raw` (Studies 1–5) and `slope_raw` (Studies 2–5) within each study's analytic sample by subtracting the study mean and dividing by the **3-arm pooled within-condition SD** ($s_{\text{pooled}} = \sqrt{\text{SSE}/(N-3)}$, i.e., `summary(lm(y ~ cond_f))$sigma`). This directly reflects the phrase "pooled standard deviation within each study" in an experimental 3-arm design.
  - *Alternatives*: (a) Standardize by the overall marginal within-study SD (`sd(y)`); (b) use the pre-computed `z_ln_effort` / `z_slope` columns shipped in `combined data OSF.dta`.

### 2.4 Mini Meta-Analysis of Cohen's $d$ (Goh, Hall & Rosenthal 2016; Claims C1 & C2)
- **Methods text**: "adapting the procedure of ref. 37 [Goh, Hall & Rosenthal, 2016] for meta-analysing Cohen's $d$ across studies" using log-transformed number-search attempts in Studies 3–5 and tokens in Studies 1–2 (Methods, p. 8). The publisher workbook is outside the 3B packet.
- **Chosen reading**: Standard Goh, Hall & Rosenthal (2016) **fixed-effects inverse-variance weighted meta-analysis of two-group Cohen's $d$**:
  - For each study $j \in \{1,\dots,5\}$ and contrast (group 1 vs group 2: Disadvantage vs Control, Advantage vs Control, Disadvantage vs Advantage):
    $$s_{p,j} = \sqrt{\frac{(n_{1j}-1)s_{1j}^2 + (n_{2j}-1)s_{2j}^2}{n_{1j}+n_{2j}-2}}, \quad d_j = \frac{M_{1j} - M_{2j}}{s_{p,j}}$$
    $$v_j = \frac{n_{1j}+n_{2j}}{n_{1j}n_{2j}} + \frac{d_j^2}{2(n_{1j}+n_{2j})}, \quad w_j = \frac{1}{v_j}$$
  - Pooled estimate: $\bar{d} = \frac{\sum w_j d_j}{\sum w_j}$, $\text{SE}(\bar{d}) = \sqrt{1/\sum w_j}$, $Z = \bar{d}/\text{SE}(\bar{d})$, two-tailed $P = 2\Phi(-|Z|)$, 95% CI = $\bar{d} \pm z_{0.975}\text{SE}(\bar{d})$.
- **Discussion approximate magnitudes (`p5_disc_dis_d_approx`, `p5_disc_adv_d_approx`)**: Exported as the exact unsigned magnitudes $|\bar{d}|$ from the mini meta-analysis without rounding to match the Discussion prose.
- **Alternatives**: (a) Meta-analyze 3-arm OLS standardized contrasts and their OLS SEs; (b) apply Hedges' $g$ small-sample correction; (c) convert $d_j$ to $r_j$ and Fisher's $z_j$ weighted by $N_j - 3$; (d) random-effects meta-analysis (DerSimonian–Laird or REML).

### 2.5 Pooled Linear Mixed-Effects Models (`p3_s35_slope_*`, `p4_med_s35_slope_*`)
- **Methods text**: "Where we pooled data from multiple studies, we used mixed effects models with a random intercept for study ID" (p. 8).
- **Chosen reading**: Fit `lme4::lmer(y ~ predictors + (1 | study), REML = TRUE)` (R `lme4` default; REML avoids downward variance-component bias when $J = 3$ studies). Compute two-tailed $p$-values and 95% $t$-CIs using **residual fixed-effect degrees of freedom** ($\text{df} = N - p$, where $p$ is the number of fixed-effect parameters, matching Stata 14 `mixed ..., dfmethod(residual)` integer df convention).
- **Alternatives**: (a) Maximum likelihood (`REML = FALSE`, Stata 14.2 `mixed` default) with asymptotic normal ($z$) tests and CIs; (b) `nlme::lme` containment df ($N - J - p_{\text{within}}$); (c) Kenward–Roger (`pbkrtest`) or Satterthwaite df; (d) OLS without study random intercept.

### 2.6 Mediation: Slope $\to$ Effort Path (`p4_med_s2_slope_*`, `p4_med_s35_slope_*`)
- **Ambiguity**: Results (p. 4) introduces adding the effort–reward slope as a mediator to a model predicting effort from condition, and then reports the slope–effort association separately for Study 2 (tokens) and Studies 3–5 (number searches). It is ambiguous whether those separate slope $\beta$ statistics come from the **full mediation model controlling for condition** (`z_effort ~ cond_f + z_slope`) or a **bivariate regression without condition** (`z_effort ~ z_slope`).
- **Chosen reading**: Full mediation model controlling for condition (`lm(z_effort ~ cond_f + z_slope)` in Study 2; `lmer(z_effort ~ cond_f + z_slope + (1 | study), REML = TRUE)` in Studies 3–5), because in mediation analysis the $b$-path (mediator $\to$ outcome) must adjust for experimental treatment assignment to avoid confounding by condition.
- **Alternatives**: (a) Bivariate regression `z_effort ~ z_slope` without `cond_f`; (b) pooling Studies 2–5 or using OLS without study random intercept for Studies 3–5.

### 2.7 KHB OLS Mediation Decomposition (Studies 2–5 Pooled; `p4_med_*_pct`, `fig3_*`, `stab15_log_*`)
- **Methods & SI text**: Methods (p. 4, p. 8) and SI Section 6 (Table S15) specify pooling **Studies 2–5** using OLS KHB mediation (`khb` in Stata 14.2) with within-study pooled-SD standardized effort and effort–reward slope.
- **Sample size (`fig3_n`)**: Complete cases across Studies 2–5 analytic sample on `(cond, z_effort, z_slope)` yield $N = 939$ (96 + 68 + 258 + 517; 1 Study 5 respondent has `NA` slope). Note that the Fig. 3 caption prints $N = 844$ (the Studies 3–5 count), which conflicts with the Methods/Results/SI Table 15 specification of Studies 2–5 pooled; we report the actual estimation-sample $N = 939$ of the Studies 2–5 model.
- **Chosen KHB implementation in R**:
  - Auxiliary OLS: `z_slope ~ cond_f` ($\hat{\theta}_k$, $\text{SE}(\hat{\theta}_k)$).
  - Reduced OLS (total effect): `z_effort ~ cond_f` ($\hat{\beta}_{\text{red}, k}$, $\text{SE}_{\text{red}, k}$).
  - Full OLS (direct effect): `z_effort ~ cond_f + z_slope` ($\hat{\beta}_{\text{full}, k}$, $\text{SE}_{\text{full}, k}$, $\hat{\gamma}$, $\text{SE}(\hat{\gamma})$).
  - Indirect effect (`Difference`): $\hat{\beta}_{\text{diff}, k} = \hat{\beta}_{\text{red}, k} - \hat{\beta}_{\text{full}, k} = \hat{\gamma}\hat{\theta}_k$, with KHB/Sobel first-order delta-method standard error $\text{SE}_{\text{diff}, k} = \sqrt{\hat{\gamma}^2 \text{SE}(\hat{\theta}_k)^2 + \hat{\theta}_k^2 \text{SE}(\hat{\gamma})^2}$.
  - Two-tailed $p$-values from the standard normal distribution $2\Phi(-|b/\text{SE}|)$ (matching Stata `khb` output).
  - Percent mediated: $100 \times (\hat{\beta}_{\text{diff}, k} / \hat{\beta}_{\text{red}, k})$ on the 0–100 percentage scale.
- **Alternatives**: (a) Computing the Reduced-model SE from `lm(z_effort ~ cond_f + z_slope_resid)` (which uses full-model residual variance $\hat{\sigma}_F^2$ rather than total-effect residual variance $\hat{\sigma}_R^2$); (b) $t$-distribution $p$-values with residual df; (c) mixed-effects mediation with study random intercept (as in SI Table 17); (d) restricting to Studies 3–5 ($N = 843$).

### 2.8 Study 6 Manager Survey & Study 4 Stimulus Percentage (`p5_s6_*`, `fig4_*`, `stab25_*`, `p5_s6_stim_pct`, `p8_s6_stim_pct`)
- **Study 6 scales**: Recode 1–7 items to $-3$ to $+3$ by subtracting 4. Warmth = mean of 6 warmth items minus 4; Competence = available-item mean (`na.rm = TRUE`) of 6 competence items minus 4 (2 respondents each have 1 missing item out of 6); Work outcomes = mean of `prefer - 4`, `hire - 4`, `promote_bonus - 4`. Tested against $\mu_0 = 0$ via two-sided single-sample $t$-tests (`stats::t.test(..., mu = 0)`).
  - *Alternative*: Listwise deletion of the 2 respondents missing 1 competence item ($N = 105$ for competence).
- **Study 4 stimulus percentage (`p5_s6_stim_pct`, `p8_s6_stim_pct`)**:
  - **Chosen reading**: Following "tended to put in [X]% more work than the other type" drawn from Study 4 advantaged and disadvantaged conditions (Methods, p. 8), compute $100 \times (\bar{Y}_{\text{adv}} - \bar{Y}_{\text{dis}}) / \bar{Y}_{\text{dis}}$ using raw `numbersearches` in Study 4's analytic sample.
  - *Alternatives*: (a) Denominator = $\bar{Y}_{\text{adv}}$, i.e., $100 \times (\bar{Y}_{\text{adv}} - \bar{Y}_{\text{dis}}) / \bar{Y}_{\text{adv}}$; (b) geometric mean ratio from log-transformed counts, $100 \times (\exp(\overline{\ln Y}_{\text{adv}} - \overline{\ln Y}_{\text{dis}}) - 1)$.

---

## 3. Runtime Diagnostics

- **Execution**: `bash analysis/02_recode/run.sh` exited with status 0 from `/home/lukas/.cache/ai-repro-packets/heiserman-2023-nhb/3B`, exporting all 139 targets in `intake/targets.yaml` order (136 computable numeric targets, 3 unavailable `source_unavailable` targets for Study 6 total recruited N).
- **Deterministic / optimizer diagnostics**:
  - `s35_slope_mixed` (`lme4::lmer(slope_raw ~ cond_f + (1 | study), REML = TRUE)`, $N = 843$, $J = 3$ studies): `nloptwrap` converged with `opt_code = 0` and finite SEs, with a boundary (singular) fit (`re_sd_study = 0`, `residual_sd = 6.5453`), indicating negligible between-study random-intercept variance across Studies 3–5.
  - `s35_med_slope_mixed` (`lme4::lmer(z_effort ~ cond_f + z_slope + (1 | study), REML = TRUE)`, $N = 843$, $J = 3$ studies): `nloptwrap` converged with `opt_code = 0` and finite SEs, with a boundary (singular) fit (`re_sd_study = 0`, `residual_sd = 0.9869`), which is expected because `z_effort` is mean-centered within each study.
- **Monte Carlo error**: Not applicable; all estimators are deterministic (`closed_form` or deterministic `optimizer`), with RNG seed fixed at `20261212L`.
- **Blank Study 1 row**: Logged in `warnings` (1 row in `combined data OSF.dta` with `study == 1`, `sample == 1`, `cond == NA`, `tokens == NA`, excluded from valid participant counts and models).

---

## 4. Files and Web Pages Opened

### Local files opened (all strictly within `/home/lukas/.cache/ai-repro-packets/heiserman-2023-nhb/3B`)
1. `/home/lukas/.cache/ai-repro-packets/heiserman-2023-nhb/3B/PACKET.json`
2. `/home/lukas/.cache/ai-repro-packets/heiserman-2023-nhb/3B/rubrics/result_contract.md`
3. `/home/lukas/.cache/ai-repro-packets/heiserman-2023-nhb/3B/intake/targets.yaml`
4. `/home/lukas/.cache/ai-repro-packets/heiserman-2023-nhb/3B/intake/claims.md`
5. `/home/lukas/.cache/ai-repro-packets/heiserman-2023-nhb/3B/intake/rights.md`
6. `/home/lukas/.cache/ai-repro-packets/heiserman-2023-nhb/3B/env/ENVIRONMENT.md`
7. `/home/lukas/.cache/ai-repro-packets/heiserman-2023-nhb/3B/env/restore.sh`
8. `/home/lukas/.cache/ai-repro-packets/heiserman-2023-nhb/3B/env/packages.json`
9. `/home/lukas/.cache/ai-repro-packets/heiserman-2023-nhb/3B/env/renv.lock` (read by `bash env/restore.sh`)
10. `/home/lukas/.cache/ai-repro-packets/heiserman-2023-nhb/3B/intake/codebook/managers.md`
11. `/home/lukas/.cache/ai-repro-packets/heiserman-2023-nhb/3B/intake/codebook/workers.md`
12. `/home/lukas/.cache/ai-repro-packets/heiserman-2023-nhb/3B/intake/paper.pdf`
13. `/home/lukas/.cache/ai-repro-packets/heiserman-2023-nhb/3B/intake/supplement.pdf`
14. `/home/lukas/.cache/ai-repro-packets/heiserman-2023-nhb/3B/data/raw/combined data OSF.dta`
15. `/home/lukas/.cache/ai-repro-packets/heiserman-2023-nhb/3B/data/raw/manager survey data OSF.dta`

### Web pages opened
- None.
