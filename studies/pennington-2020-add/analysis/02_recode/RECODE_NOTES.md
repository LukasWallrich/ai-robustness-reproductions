# Recode Notes — Pennington et al. (2020), *Addiction*

This document records the independent Methods-based recode implemented in `analysis/02_recode/recode.R` and executed via `analysis/02_recode/run.sh` from the study root (`/home/lukas/.cache/ai-repro-packets/pennington-2020-add/3B`), producing `results/repro_recode.json`.

All methodological choices below were locked from the Methods text (`intake/paper.pdf`), preregistration (`intake/preregistration.pdf`), and codebook (`intake/codebook/`) prior to inspecting recode outputs. Printed results in the paper were never used to choose between readings or adjust specifications.

---

## 1. Pipeline Overview and Raw MATLAB Decoding

The pipeline reconstructs all computable targets end-to-end from the raw trial-level MATLAB files (`data/raw/Raw MATLAB Data/*_VisualSearch.mat` and `*_AUDIT.mat`) and stimulus response key (`data/raw/VCS Task Stimuli/Stimuli Checks/Box_Coordinates.xlsx`, sheet `Correct`), saving a decoded trial-level checkpoint at `analysis/02_recode/trial_data_checkpoint.rds`.

Structural verification against the raw sheets of `OSF Data Predictors of Alcohol-related AB.xlsx` (`VisSearch_Raw` and `AUDIT_Raw`) confirmed exact zero discrepancy across all 129 participants:

1. **Trial RT decoding:** In every `*_VisualSearch.mat` file, `response.time` is stored as a negative offset (`rt_sec - onset_ms`). Computing `onset + response.time` recovers positive trial reaction times in seconds that match all 129 × 8 beverage × presence RT cell means in `VisSearch_Raw` to machine precision (`max abs diff = 0`).
2. **Counterbalanced block mapping:** Participants with `CB == 1` ($n = 64$) have `block = [1, 2, 3, 4]`; participants with `CB == 2` ($n = 65$) have `block = [4, 3, 2, 1]`. Presentation column `k` of `onset`, `response.time`, and `response.box` corresponds to `stim.b{block[k]}`. Applying this mapping reproduces all 129 × 8 beverage × presence accuracies and mean correct RTs in `VisSearch_Raw` with `max abs diff = 0`.
3. **Participant ID matching:** Three IDs have formatting differences across files/sheets (`081KH_VisualSearch.mat` has `subID = "081"` vs `"81"` in `VisSearch_Raw`; `026AE` vs `026ae`; `22JW` vs `022JW`). Matching by normalized filename prefix cleanly aligns all 129 participants across `*_VisualSearch.mat`, `*_AUDIT.mat`, `VisSearch_Raw`, and `AUDIT_Raw` with zero unmatched IDs.
4. **Stimulus order invariance:** Every participant's `stim.b1`..`stim.b4` contains the exact same 32 unique stimuli per Target × Presence cell in identical order. Reliability matrices are aligned explicitly by normalized stimulus filename (`tolower(trimws(stim))`).

---

## 2. Methodological Choices, Alternatives, and Software Defaults

### 2.1 Primary Data Source & Numerical Precision
- **Choice:** Reconstruct participant-level condition RTs, collapsed means, AB difference scores, and winsorized values from the raw trial-level MATLAB files at full IEEE-754 double precision.
- **Alternatives:** Read the pre-rounded (2-decimal-place) condition RTs directly from Sheet 7 (`Analysis Data`) of `OSF Data Predictors of Alcohol-related AB.xlsx`.
- **Rationale:** The Methods do not specify rounding intermediate participant-level condition means to 2 decimal places prior to ANOVA, winsorization, or OLS regression. Full-precision reconstruction faithfully implements the Methods from raw data without introducing spreadsheet rounding artifacts.

### 2.2 Participant Exclusions (Methods, p. 7)
- **Accuracy cut-off (`< 50%`):**
  - *Choice:* Exclude any participant achieving `< 50%` accuracy in **at least one of the 8 beverage × presence cells** (`Beer/Wine/Coke/Lemo` × `Present/Absent`). This cleanly separates 27 excluded participants (maximum excluded cell accuracy = 43.75%) from the remaining 102 participants (minimum retained cell accuracy = 56.25%, with zero participants at exactly 50%).
  - *Alternatives:* Overall task accuracy `< 50%` (7 participants) or 4-cell Target × Presence accuracy `< 50%` (13 participants).
- **Non-drinkers (`AUDIT == 0`):**
  - *Choice:* Exclude participants with `AUDIT_TOTAL == 0` among those passing the accuracy filter (2 participants: `032AQ`, `096SZ`).
- **Inconsistent AUDIT responding:**
  - *Choice:* Exclude participants reporting never drinking alcohol (`AUDIT1 == 0`) while endorsing an alcohol-related harm item (`AUDIT9 == 4`, all other items 0; 1 participant: `007EB`).
- **Resulting sample flow:** 129 collected → −27 low accuracy → −2 AUDIT = 0 → −1 inconsistent AUDIT → **99 analysed**.

### 2.3 Collapsing Beverage Blocks Within Target × Presence Cells (Methods, p. 8)
- **Choice:** Within each Target × Presence cell, compute the **unweighted mean of the two beverage block means** of correct trials (e.g., `Alc_Present = (Beer_Present_RT + Wine_Present_RT) / 2`, matching `VisSearch_Raw` and giving each beverage block equal weight).
- **Alternative:** Compute a trial-weighted mean across all correct trials pooled over both beverage blocks (which weights blocks unequally whenever accuracy differs between beverages).

### 2.4 Outlier Winsorization (`> 3 SD`; Methods, p. 11; Preregistration, p. 2)
- **Choice:** On the 99 retained participants' 4 condition RTs (`Alc_Present`, `Alc_Absent`, `NonAlc_Present`, `NonAlc_Absent`), flag any value with `|z| > 3` (using sample `mean` and `sd` with $N - 1$ denominator) and replace it with the next highest (or lowest) non-outlying score in that condition at full floating-point precision. This flags 2 unique participants (`084SP` on `NonAlc_Present`; `086MR` on `Alc_Absent`, `NonAlc_Absent`, `NonAlc_Present`).
- **Alternatives:** Winsorizing on collapsed Target RTs rather than the 4 condition cells; winsorizing after rounding to 2 decimal places (`Analysis Data`); or iterative re-standardization after replacing outliers.

### 2.5 Harmful Alcohol Use Threshold (Methods, p. 7; Discussion, p. 15)
- **Choice:** Strict inequality `AUDIT_TOTAL > 8`, following the literal text in both the Participants section ("meeting the threshold for harmful alcohol use (score > 8; 58)", p. 7) and Discussion ("scoring above the clinical cut off of 8.0 ... exceeded the threshold for harmful alcohol use", p. 15). Exported as a percentage on the 0–100 scale (`100 * mean(AUDIT_TOTAL > 8)`).
- **Alternative:** Inclusive inequality `AUDIT_TOTAL >= 8`, which corresponds to the standard WHO clinical guideline cut-off in Babor et al. (2001, ref. 58).

### 2.6 Claim C1: 2 × 2 Repeated-Measures ANOVA, Effect Sizes, Simple Effects, and One-Sample *t*-Tests
- **Repeated-measures ANOVA:**
  - *Choice & software defaults:* `afex::aov_ez(id = "ID", dv = "RT", within = c("Target", "Presence"), data = long_df, anova_table = list(es = "pes", correction = "none"))`. In a balanced 2 × 2 fully within-participant design, Type I, II, and III sums of squares are identical, and sphericity holds trivially ($df_1 = 1$, Greenhouse–Geisser $\epsilon = 1$). Partial eta squared is $\eta_p^2 = SS_{\text{effect}} / (SS_{\text{effect}} + SS_{\text{error}})$.
- **Target marginal means, $\text{CI}_{\text{diff}}$, pairwise $p$, and Cohen's $d_z$:**
  - *Choice & software defaults:* Participant-level Target means are `Alc_Stimuli = (Alc_Present + Alc_Absent) / 2` and `NonAlc_Stimuli = (NonAlc_Present + NonAlc_Absent) / 2`, summarized by sample mean and sample SD ($N - 1$ denominator). Pairwise comparison uses `stats::t.test(Alc_Stimuli, NonAlc_Stimuli, paired = TRUE, conf.level = 0.95)`, giving the 95% $\text{CI}_{\text{diff}}$ for `Alcoholic - Non-alcoholic` (negative when alcoholic detection is faster). Because Target has 2 levels (1 pairwise comparison, $m = 1$), Bonferroni adjustment leaves $p$ and $\text{CI}_{\text{diff}}$ unchanged. Cohen's $d_z$ is computed as $\text{mean}(\text{NonAlc\_Stimuli} - \text{Alc\_Stimuli}) / \text{sd}(\text{NonAlc\_Stimuli} - \text{Alc\_Stimuli})$ (sample SD with $N - 1$ denominator, positive for faster alcoholic detection).
  - *Alternatives:* Using the denominator with $N$ instead of $N - 1$ for $d_z$, or using Hedges' $g_z$ small-sample correction.
- **Simple effects of Target within Present and Absent (`txt11_simple_target_ps`):**
  - *Choice & software defaults:* `emmeans::emmeans(aov_fit, ~ Target | Presence)` followed by `summary(pairs(...), by = NULL, adjust = "bonferroni")`, applying a Bonferroni correction across the $m = 2$ simple-effect comparisons of Target (Present and Absent). Because the printed target is a common upper bound (`ps < .01`), the exported value is `max(p_present_bonf2, p_absent_bonf2)`, with both Bonferroni-adjusted and unadjusted component p-values stored in `components`.
  - *Alternatives:* Unadjusted per-conditioning-level Bonferroni ($m = 1$, matching default SPSS `EMMEANS COMPARE(Target) ADJ(BONFERRONI)` and default `pairs(emmeans(fit, ~ Target | Presence), adjust = "bonferroni")`), or $m = 4$ across all four simple effects in the 2 × 2 design.
- **One-sample *t*-tests of AB difference scores against zero (`txt12_onesample_ps`):**
  - *Choice & software defaults:* Two-tailed one-sample *t*-tests (`stats::t.test(..., mu = 0)`) on all three AB difference scores (`AB_Total = NonAlc_Stimuli - Alc_Stimuli`, `AB_Present = NonAlc_Present - Alc_Present`, `AB_Absent = NonAlc_Absent - Alc_Absent`). Because the printed target is a common upper bound (`ps < .001`), the exported value is `max(p_ab_total, p_ab_present, p_ab_absent)`, with all three individual p-values stored in `components`.
  - *Alternatives:* Testing only `AB_Total`, or testing beverage-specific AB differences (Beer vs Lemonade, Wine vs Cola).

### 2.7 Claim C2: Hierarchical OLS Regression Step 1 and Figure 2
- **Choice & software defaults:** `stats::lm(AB_Total ~ AUDIT_TOTAL, data = df99)` with 95% confidence interval for unstandardised slope $b$ from `stats::confint(..., level = 0.95)` ($t_{97, 0.975}$), model $F(1, 97)$ and $p$ from `summary(mod_s1)`, $R^2 = \Delta R^2$, and standardised coefficient $\beta = b \cdot \text{sd}(\text{AUDIT\_TOTAL}) / \text{sd}(\text{AB\_Total})$.
- **Scale of `abs_audit_ab_r2` and `txt12_audit_r2`:** Exported on the proportion scale (0–1), consistent with Table 3 (`ΔR²`), Figure 2 (`R²`), `intake/targets.yaml` (`kind: other`), and `intake/claims.md` (which notes that the manuscript's printed `.06%` in the abstract and text is a proportion with an erroneous percent sign).
- **Alternative:** Fitting Step 1 on the pre-rounded 2-decimal `Analysis Data` sheet rather than full-precision reconstructed RTs.

### 2.8 Claim C3: Internal Reliability of VCS Task (McDonald's $\omega$ and Cronbach's $\alpha$, Table 1)
- **Item matrix & missing/incorrect trials:**
  - *Choice:* For each of the 4 Target × Presence cells, build the 99 × 32 matrix of trial RTs (in seconds) aligned by unique stimulus name (`stim_key`), coding **incorrect trials as `NA`** in accordance with the Methods (p. 8: *"The dependent variable was reaction time (RT) in seconds for correct responses"*). Trial RTs are not winsorized (Methods specify participant-level winsorization only). Because listwise deletion retains only 7 of 99 participants in `Non-alcoholic_Present` (producing a rank-deficient $7 \times 32$ covariance matrix), covariances are estimated pairwise-complete (`cov(X, use = "pairwise.complete.obs")`).
  - *Alternatives:* Retaining all 32 trial RTs including incorrect responses (complete 99 × 32 matrix with zero missingness); imputing incorrect trials with the participant's cell mean or item mean; applying trial-level outlier trimming/winsorization.
- **Cronbach's $\alpha$:**
  - *Choice & software defaults:* Unstandardized covariance-based Cronbach's $\alpha$ via `psych::alpha(X, check.keys = FALSE, use = "pairwise")$total$raw_alpha`, because all 32 trials share the same physical unit (seconds). `abs_vcs_alpha_bound` exports the minimum Cronbach's $\alpha$ across the 4 cells.
  - *Alternative:* Standardized Cronbach's $\alpha$ (`std.alpha`, correlation-based).
- **McDonald's $\omega$:**
  - *Choice & software defaults:* Unidimensional total reliability $\omega_t = (\sum \lambda_i)^2 / [(\sum \lambda_i)^2 + \sum \psi_i]$ computed from a 1-factor maximum likelihood factor analysis via `stats::factanal(covmat = S, factors = 1L, n.obs = 99L, rotation = "none")`, rescaling the scale-invariant ML standardized loadings and uniquenesses back to the unstandardized covariance scale ($\lambda_i = \lambda_i^{\text{std}} \sqrt{S_{ii}}$, $\psi_i = \psi_i^{\text{std}} S_{ii}$). All 4 pairwise covariance matrices are strictly positive definite (`min_eigenvalue` between `0.00627` and `0.04140`), all 4 ML fits converged (`converged = true`), and zero Heywood cases occurred (`heywood_case = false`).
  - *Alternatives:* Standardized (correlation-based) $\omega_t$; bifactor Schmid–Leiman $\omega_t$ or $\omega_h$ via `psych::omega(..., nfactors = 3)`; or minimum-residual (`fm = "minres"`) / principal-axis factor extraction.
  - *Implementation bugfix note:* An initial test of `recode.R` checked `isTRUE(fa_obj$converged)` on `psych::fa(..., fm = "ml")`, which does not return a `$converged` field (`NULL`), inadvertently triggering the `minres` fallback despite strictly positive-definite covariance matrices. Switching to `stats::factanal(..., factors = 1L)` fixed this bug and restored the locked 1-factor ML specification with verified convergence (`$converged == TRUE`).

### 2.9 Claim C3: Cocron Literature Comparison (`txt11_cocron_pct`)
- **Choice:** Exported as `{"value": null, "cause_code": "source_unavailable", "cause": "..."}`.
- **Rationale:** Supporting Information File S2 and the external study alpha, sample-size, and item-count tables from Ataya et al. (2012) and Jones et al. (2018) are not included in the packet inputs (`PACKET.json`). Per `intake/rights.md`, no dataset is restricted/exempted; the input table is simply absent from the packet.

---

## 3. Seed, Stochasticity, and Diagnostics

- Fixed integer seed `20261215` is set at the start of `analysis/02_recode/recode.R`.
- All 66 non-factor-analytic numeric targets are deterministic closed-form computations (`method: "closed_form"`).
- The 4 McDonald's $\omega$ targets use iterative maximum likelihood optimization (`method: "optimizer"`) with convergence, positive-definiteness, minimum eigenvalue, Heywood check, sample/item counts, and observed trial proportion recorded under `diagnostics` in `results/repro_recode.json`. No Monte Carlo sampling is used, so Monte Carlo standard error is not applicable.
- `results/repro_recode.json` passed contract validation: 71/71 targets matching `intake/targets.yaml` (70 numeric, 1 `source_unavailable`), 0 warnings.

---

## 4. Opened Files and Web Pages

### Files opened (all within `/home/lukas/.cache/ai-repro-packets/pennington-2020-add/3B`)
- `PACKET.json`
- `rubrics/result_contract.md`
- `env/ENVIRONMENT.md`
- `env/restore.sh`
- `env/packages.json`
- `env/renv.lock` (read during `bash env/restore.sh`)
- `intake/targets.yaml`
- `intake/claims.md`
- `intake/rights.md`
- `intake/codebook/aggregate_workbook.md`
- `intake/codebook/task_and_measures.md`
- `intake/preregistration.pdf`
- `intake/paper.pdf`
- `data/raw/Analysis Data [aggregate]/OSF Data Predictors of Alcohol-related AB.xlsx`
- `data/raw/Analysis Data [aggregate]/Raw Accuracy Data (exclusions removed).xlsx`
- `data/raw/VCS Task Stimuli/Stimuli Checks/Box_Coordinates.xlsx`
- `data/raw/Raw MATLAB Data/*_VisualSearch.mat` (all 129 files listed in `PACKET.json`)
- `data/raw/Raw MATLAB Data/*_AUDIT.mat` (all 129 files listed in `PACKET.json`)
- `results/repro_recode.json` (generated and verified)

### Web pages opened
- None (`0` web pages opened; `env/restore.sh` retrieved locked R packages from its configured Posit Package Manager CRAN snapshot `https://packagemanager.posit.co/cran/__linux__/noble/2026-12-01`).
