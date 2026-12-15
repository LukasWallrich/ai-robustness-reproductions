# Methods-Only Recode Notes: Wald, Abraham, Pike, & Galinsky (2024)

This document records all pre-estimation methodological readings, ambiguity resolutions, software defaults, stochastic settings, and opened files for the independent Methods-only recode (`analysis/02_recode/`). All analytical choices below were committed from the paper text (`intake/paper.pdf`), Supplemental Material (`intake/supplement.pdf`), Preregistration (`intake/preregistration.pdf`), and data dictionaries (`intake/codebook/`), prior to inspecting any estimation outputs.

---

## 1. Study 1 (Field Political Data, 1920–2016)

### 1.1 Input Dataset Choice
- **Choice**: Use the released person-year analysis panel `data/raw/gender_study1_cleaned_data.csv` (25,646 person-year rows).
- **Basis**: `intake/codebook/study1.md` documents `gender_study1_cleaned_data.csv` as the analysis panel, and `intake/supplement.pdf` (pp. 6–10) describes manual name-matching, multi-office resolution, and early-bird/lame-duck boundary adjustments that are already materialized in the analysis panel along with the pre-coded experience quintiles (`quintile_exper2`).
- **Alternatives**: Reconstruct the person-year panel from `RiskPoolData.csv`, `CandidateData.csv`, and `RoleNames.csv`. This was not chosen as primary because exact programmatic name-matching rules and multi-office tie-breaking across all historical records are not fully specified without the original code.

### 1.2 Individual Identifier and Sample Counts (`s1_n_*`, `t2_m1_nind`)
- **Choice**: Count unique individuals and cluster standard errors by `Name`.
- **Basis**: Paper Note 11 (p. 1304) explicitly states that clustering is by exact full name ("This method would treat any individuals who have the exact same full name as part of the same cluster"), and `intake/codebook/study1.md` states "The source code clusters by `Name`."
- **Alternatives**: Cluster/count by `NameState` (name within state). Not chosen because Note 11 specifies clustering by full name across the dataset.

### 1.3 Main Regression Specification (Table 2, Model 1)
- **Choice**: Complementary log-log GLM (`stats::glm(..., family = binomial(link = "cloglog"))`) with:
  - Outcome: `WasCandidateEither` (1 if the individual ran in *any* eligible Senate or governor election that year, 0 otherwise; per paper p. 1290 and `intake/codebook/study1.md`).
  - Core predictors: `Gender` (1 = female, 0 = male), `TotalYearsServiceNoEBLD` (uncentered years of experience, first year = 1), `TotalYearsServiceNoEBLD_sq` (squared experience), `Gender:TotalYearsServiceNoEBLD`, and `Gender:TotalYearsServiceNoEBLD_sq`.
  - Individual-level controls: current risk-pool office dummies `isLtGov`, `isAG`, `isSecState` (`isHouse` as omitted reference group, p. 1291); prior risk-pool office dummies `WasHouse`, `WasLtGov`, `WasAG`, `WasSecState`.
  - Opportunity-level controls: `SenEvent` (person-year indicator for whether *any* eligible election that year was a U.S. Senate election; per paper p. 1291 and Note 8 on p. 1304), `TotalIncumbents`, `NumberOpportunities`, and continuous `Year` (calendar year, per p. 1291 and Supplement Table S2 contrasting continuous year with year fixed effects).
  - State fixed effects: `factor(State)`.
- **Alternatives**:
  - Outcome `WasCandidate` instead of `WasCandidateEither`: rejected because p. 1290 states the variable is coded 1 if the individual ran in *any* election that year.
  - Election-type control `SenateEvent` (retained event record) instead of `SenEvent` (person-year Senate opportunity flag): rejected because Note 8 explicitly states "If multiple elections occurred in the same year, this measure would simply capture whether any of these elections was a U.S. Senate election or not."
  - Logit link instead of cloglog: rejected for Model 1 because p. 1292 specifies complementary log-log for the main model (logit is a supplemental check in Table S1).

### 1.4 Individual-Clustered Standard Errors and Inference
- **Choice**: Cluster-robust covariance matrix clustered on `Name` via `sandwich::vcovCL(fit, cluster = ~ Name, type = "HC0", cadjust = TRUE)` (standard Liang-Zeger / sandwich cluster-robust estimator for GLMs with `G/(G-1)` finite-sample cluster correction; note `sandwich::vcovCL` default for `glm` is `type = "HC0"`, `cadjust = TRUE`), with two-sided Wald z-tests (`lmtest::coeftest`) for regression coefficients.
- **Alternatives**:
  - `type = "HC1"` (adding `(N-1)/(N-k)` degrees-of-freedom scaling) or `cadjust = FALSE` (no `G/(G-1)` factor). With `N = 25,646` and `G = 6,439`, HC0 vs HC1 differs by ~0.1%, and `cadjust = TRUE` vs `FALSE` differs by <0.01%.
  - Two-sided t-tests with `df = G - 1` instead of normal z-tests: negligible difference at `G = 6,439`.
- **Significance star targets (`*_pstar`)**: Exported as exact numeric two-sided p-values per `rubrics/result_contract.md` (Section 2).

### 1.5 Experience Derivatives (Table A1, Years 1–20)
- **Choice**: Compute derivatives of the linear predictor `L` with respect to experience `E` from Model 1:
  - Men (`F = 0`): `dL/dE = b_E + 2 * b_E2 * E`
  - Women (`F = 1`): `dL/dE = (b_E + b_FE) + 2 * (b_E2 + b_FE2) * E`
  - Difference (women minus men): `Delta(E) = b_FE + 2 * b_FE2 * E`
  - Standard error of difference: `sqrt(Var(b_FE) + 4*E^2*Var(b_FE2) + 4*E*Cov(b_FE, b_FE2))` using the Model 1 cluster-robust covariance matrix.
  - Two-sided t-test p-value (per Table A1 note: "Two-sided t tests were used") with `df = G - 1` (number of clusters minus 1).
- **Basis**: Paper p. 1292 specifies the linear predictor equation `L_ei = b0 + b1*F + b2*E + b3*E^2 + b4*F*E + b5*F*E^2 + ...`, and p. 1295 describes computing "the derivatives of our model with respect to experience for women and for men at each level of experience" without referencing predicted probabilities or covariate averaging (in contrast to Figure 3, which explicitly introduces predicted probabilities evaluated at average control values).
- **Alternatives**: Marginal effect on the predicted probability scale `dp/dE` (average marginal effect or marginal effect at means). Not chosen because Table A1 does not specify covariate values or probability-scale transformation.

### 1.6 Study 1 Narrative and Figure Cutoffs (`s1_fig2_*`, `s1_fig3_*`, `s1_text_deriv_*`, `s1_recap_*`)
- **Figure 2 quintile gap closure (`s1_fig2_close_exp_lo`, `s1_fig2_close_exp_hi`)**:
  - **Choice**: Using the pre-coded `quintile_exper2` variable in the analysis panel, compute unadjusted running rates `mean(WasCandidateEither)` by `quintile_exper2` and `Gender`, identify the first quintile where women's rate meets or exceeds men's rate (`p_F >= p_M`), and report that quintile's minimum and maximum `TotalYearsServiceNoEBLD`.
  - **Alternatives**: Recomputing quintiles with `dplyr::ntile` or `stats::quantile(..., probs = seq(0, 1, 0.2))`. Pre-coded `quintile_exper2` is preferred because it is part of the released analysis panel.
- **Table A1 derivative significance range (`s1_text_deriv_sig_last_year`, `s1_text_deriv_nonsig_first_year`)**:
  - **Choice**: From Table A1 two-sided tests at `alpha = 0.05` for `E = 1..20`, `s1_text_deriv_sig_last_year` is the last consecutive year from 1 upward with `p < 0.05` (women > men), and `s1_text_deriv_nonsig_first_year` is the first subsequent year with `p >= 0.05`.
- **Figure 3 predicted probabilities and cutoffs (`s1_fig3_*`, `s1_recap_*`)**:
  - **Choice**: Evaluate adjusted predicted probabilities `p_hat(F, E) = 1 - exp(-exp(eta_hat(F, E)))` from Model 1 for `F in {0, 1}` and `E in 1..20`, holding all control variables—including each state fixed-effect dummy—at their overall sample means (`atmeans`, per Figure 3 caption: "The graph takes the average values of all control variables"). Compute 95% confidence intervals on the probability scale via the delta method using the Model 1 cluster-robust covariance matrix (`p_hat +/- qnorm(0.975) * SE(p_hat)`, matching Stata `margins, atmeans` / R `marginaleffects::predictions(..., newdata = datagrid(...))` default).
  - Define:
    - `s1_fig3_caption_gap_last_year` and `s1_fig3_text_gap_last_year`: last consecutive integer year `E` (from 1 upward) where women's 95% CI upper bound lies strictly below men's 95% CI lower bound (`CI_hi_F < CI_lo_M`), per p. 1295 prose judging significance from CI overlap.
    - `s1_fig3_ci_overlap_first_year` and `s1_recap_nonsig_first_year`: first integer year where the 95% CIs overlap (`CI_hi_F >= CI_lo_M`).
    - `s1_fig3_close_exp_lo` and `s1_fig3_close_exp_hi`: the two consecutive integer years `[floor(E*), ceiling(E*)]` bracketing the continuous crossover point `E*` where `p_hat(F=1, E*) = p_hat(F=0, E*)` (i.e., where adjusted running probabilities become substantively identical).
    - `s1_recap_substantive_gap_exp_cutoff`: `ceiling(E*)`, the exclusive upper integer cutoff below which women's predicted running probability is lower than men's (`p_hat_F < p_hat_M` for `E < cutoff`).
  - **Alternatives**:
    - Formal pairwise Wald z-test of `p_hat_F(E) - p_hat_M(E) = 0` at `alpha = 0.05` (which is slightly more powerful than non-overlapping 95% CIs, since non-overlapping 95% CIs correspond roughly to `p < 0.006` when SEs are equal). Not chosen as primary because p. 1295 explicitly states "the overlapping confidence intervals starting at [X] years of experience displayed in this figure indicate that this descriptive difference was not statistically significant."
    - Back-transforming linear-predictor CIs `1 - exp(-exp(eta_hat +/- 1.96*SE(eta_hat)))` instead of probability-scale delta-method CIs. Not chosen because standard `margins` / `marginaleffects` defaults compute symmetric delta-method CIs on the response scale.
    - Average marginal predictions (averaging predicted probabilities over all rows rather than evaluating at sample means of controls). Not chosen because Figure 3's caption explicitly specifies "takes the average values of all control variables."

---

## 2. Study 2 (Preregistered Experiment)

### 2.1 Input Dataset Choice
- **Choice**: Use the released analytic dataset `data/raw/gender_study2_cleaned_data.csv` for all Study 2 analyses, while auditing `data/raw/gender_study2_raw_data.csv` for verifiable exclusion counts in `row_flow`.
- **Basis**: As documented in `intake/rights.md`, IP addresses and coordinates were redacted in the public raw Qualtrics export, and no person-level log of free-text bot/nonsense exclusions was released; therefore, the released cleaned file is the only reproducible analytic dataset reflecting the preregistered exclusions.
- **Alternatives**: Re-implement exclusions from `gender_study2_raw_data.csv`. Not chosen as primary because IP deduplication and subjective free-text screening cannot be reproduced identically from the redacted raw export.

### 2.2 Variable Coding and Composites
- **Gender**: Coded as `female = 1`, `male = 0` per paper p. 1299 ("We coded participant gender as 1 (female) or 0 (male), consistent with the coding used in Study 1").
- **Experience condition**: `"high"` (12 years) vs `"low"` (3 years) from column `condition`.
- **Focal contrast dummy**: `condition_dummy = 1` for low-experience women (`condition == "low" & female == 1`) and `0` for the other three cells (p. 1300).
- **Scale reliabilities (`s2_alpha_other`, `s2_alpha_self`)**: Raw Cronbach's alpha via `psych::alpha(...)$total$raw_alpha` on the 5 others'-expectations items (`other_qualified`, `other_competent`, `other_skills`, `other_succeed`, `other_likelihood`) and 4 self-expectations items (`self_qualified`, `self_competent`, `self_skills`, `self_succeed`). Alternative: standardized alpha (`std.alpha`); raw alpha is standard for items on identical 1–5 scales.
- **Composites**: Row means computed directly from the constituent items (and cross-checked against pre-computed `self_comp` and `other_comp_5`).

### 2.3 Two-Way ANOVAs and Partial Eta Squared (`s2c_*`, `s2o_*`, `s2s_*`)
- **Choice**: Fit `lm(dv ~ condition * gender_f)` with sum-to-zero contrasts (`contr.sum`) and compute **Type III Sums of Squares** via `car::Anova(fit, type = 3)`. Compute partial eta squared as `eta_p^2 = SS_effect / (SS_effect + SS_resid)`.
- **Basis**: Because participant gender is measured rather than experimentally balanced (and condition counts differ slightly), the 2×2 design is unbalanced. Type III SS with orthogonal sum-to-zero contrasts is the standard psychology / APA default for unbalanced factorial ANOVAs (matching SPSS and `afex::aov_car` / `ez::ezANOVA(..., type = 3)`).
- **Alternatives**:
  - Type II SS (`car::Anova(fit, type = 2)`): identical interaction F, slightly different main-effect Fs under unequal cell sizes.
  - Type I sequential SS (`stats::anova(fit)`): order-dependent main-effect Fs under unbalanced cells.

### 2.4 Simple Effects (Pairwise Contrasts) for Continuous Outcomes
- **Choice**: Use model-based estimated marginal means contrasts via `emmeans::emmeans(fit, ~ gender_f | condition)` and `emmeans::emmeans(fit, ~ condition | gender_f)` with `pairs(..., adjust = "none")` (no multiplicity adjustment, per Methods text).
  - Degrees of freedom equal the 2×2 ANOVA residual df (`N - 4`).
  - Contrast direction: `male - female` (0 minus 1, matching `female = 1, male = 0` factor ordering, so positive when men > women) and `high - low` (alphabetical factor ordering `"high"` before `"low"`, so positive when high > low).
  - Effect size (Cohen's `d`): `emmeans::eff_size(..., sigma = sigma(fit), edf = df.residual(fit))`, which equals `mean_diff / sqrt(MSE)` using the 2×2 model's pooled residual SD—internally consistent with the `df = N - 4` simple-effect t-tests.
- **Alternatives**:
  - Separate two-sample t-tests (`t.test` on cell subsets, with subset df instead of `N - 4`): rejected because the targets explicitly have `df = N - 4` (model residual df).
  - Two-cell pooled-SD Cohen's `d` (`effsize::cohen.d` on the two compared cells only) instead of 4-cell ANOVA residual SD (`sigma(fit)`).

### 2.5 Focal Contrast Tests for Continuous Outcomes (`*_con_*`)
- **Choice**: Independent-samples Welch's two-sample t-test (`stats::t.test(dv ~ condition_dummy, var.equal = FALSE)`), which compares group `0` (other three cells pooled) minus group `1` (low-experience women) and uses Welch-Satterthwaite non-integer degrees of freedom (matching R's `t.test` default and the target descriptions specifying "Welch-type df").
  - Effect size (Cohen's `d`): Standard two-group pooled-SD Cohen's `d` (`(M_0 - M_1) / SD_pooled`, where `SD_pooled = sqrt(((n0 - 1)*s0^2 + (n1 - 1)*s1^2) / (n0 + n1 - 2))`, matching `effsize::cohen.d(..., pooled = TRUE)`).
- **Alternatives**:
  - Student's t-test (`var.equal = TRUE`, integer `df = N - 2`): rejected because the target descriptions specify Welch-type df.
  - Unweighted-variance Cohen's `d` (`(M_0 - M_1) / sqrt((s0^2 + s1^2)/2)`).

### 2.6 Binary Decision to Run (`s2b_*`)
- **Choice**:
  - Omnibus 2×2 model: Logistic regression `stats::glm(choice ~ condition * gender_f, family = binomial(link = "logit"))` with R's default treatment coding (`contr.treatment`): `condition` has alphabetical reference `"high"` (`0`) vs `"low"` (`1`), and `gender_f` has reference `0` (male) vs `1` (female) per p. 1299. Wald z-statistics and two-sided p-values from `summary(fit)`.
  - Cell percentages: `100 * mean(choice)` within each of the 4 cells (exported on the 0–100 percentage scale).
  - Simple effects: `emmeans::emmeans(fit, ~ gender_f | condition)` and `emmeans::emmeans(fit, ~ condition | gender_f)` on the log-odds (link) scale via `pairs(..., adjust = "none")` (same sign convention: `male - female` and `high - low`), reporting asymptotic Wald `z` and two-sided `p`.
  - Focal contrast: Logistic regression `stats::glm(choice ~ condition_dummy, family = binomial(link = "logit"))`, reporting coefficient `b`, Wald `z`, and two-sided `p` for `condition_dummy` (low-experience women = 1 vs other three cells = 0).
- **Alternatives**:
  - Setting `"low"` as reference level for `condition` in the 2×2 logistic regression (reverses signs of `b_exp` and `b_int`, and evaluates `b_gender` at low rather than high experience).
  - Sum-to-zero (`-0.5/+0.5` or `-1/+1`) effect coding in the 2×2 logistic regression (yields marginal main effects rather than simple effects at the reference level).
  - Separate subset logistic regressions or two-proportion chi-squared/z-tests for simple effects.

### 2.7 Simultaneous Mediation Model (`s2m_*`)
- **Choice**: Structural equation / path model in `lavaan::sem()` with:
  - `self_comp ~ a1 * condition_dummy`
  - `other_comp_5 ~ a2 * condition_dummy`
  - `choice ~ c * condition_dummy + b1 * self_comp + b2 * other_comp_5`
  - `self_comp ~~ other_comp_5` (correlated mediator residuals; also `lavaan`'s default for endogenous variables)
  - Defined indirect effects: `ind_self := a1 * b1`, `ind_other := a2 * b2`
  - Estimator: `lavaan` default `estimator = "ML"` (treating binary 0/1 `choice` as a linear probability model in the outcome equation), with `se = "bootstrap"`, `bootstrap = 5000`.
  - Seed: `set.seed(20260401)` fixed immediately prior to `lavaan::sem()`.
  - Inference extraction: `lavaan::parameterEstimates(fit, ci = TRUE, level = 0.95)` using `lavaan`'s default `boot.ci.type` (verified below from the installed `lavaan` package), extracting `est`, `ci.lower`, `ci.upper`, `z`, and `pvalue`.
  - Checkpoint: Save the fitted `lavaan` object and raw 5,000 bootstrap replicate matrix to `analysis/02_recode/checkpoints/study2_mediation_boot.rds`.
  - Monte Carlo Standard Error (`mcse`): Computed directly from the 5,000 converged bootstrap draws for each stochastic quantity:
    - For percentile CI bounds (`ci_lo` at `p = 0.025`, `ci_hi` at `p = 0.975`): asymptotic quantile MCSE `sqrt(p * (1 - p) / (B * f_hat(q_p)^2))` using Gaussian KDE `stats::density`.
    - For bootstrap-SE-based `z` (`est / se_boot`), `p` (`2 * pnorm(-abs(z))`), and normal-theory CI bounds (if applicable): jackknife over the `B` bootstrap replicates (`sqrt(((B-1)/B) * sum((T_{-b} - mean(T_{-b}))^2))`).
- **Basis**: `lavaan::sem()` is the standard R framework for simultaneous parallel mediation with bootstrapping in psychology and directly produces `b`, 95% CI, `z`, and `p` for each indirect path. Passing a numeric 0/1 binary variable to `lavaan::sem()` without `ordered =` invokes default `ML` estimation (linear probability scale), and the paper does not mention probit, WLSMV, or latent response modeling.
- **Alternatives**:
  - `lavaan::sem(..., ordered = "choice", estimator = "WLSMV", se = "bootstrap", bootstrap = 5000)` (probit latent-variable scale for binary outcome).
  - Separate OLS `a`-paths combined with logistic regression `b`-paths via `boot::boot()` (log-odds scale product-of-coefficients, without built-in Wald `z`/`p`).
  - Alternative bootstrap CI types in `lavaan::parameterEstimates()` (`"perc"`, `"bca.simple"`, `"norm"`, `"basic"`).

---

## 3. Verified Software Defaults, Seeds, and Diagnostics

### 3.1 Runtime Environment
- **R version**: `4.5.3` (`x86_64-pc-linux-gnu`), restored via `bash env/restore.sh` into `env/renv/library` (271 locked imports verified).
- **Key package versions**:
  - `sandwich` `3.1.1`
  - `lmtest` `0.9.40`
  - `car` `3.1.3`
  - `emmeans` `1.10.4`
  - `effsize` `0.8.1`
  - `psych` `2.4.6.26`
  - `lavaan` `0.6.19`
  - `readr` `2.1.5`
  - `yaml` `2.3.10`
  - `jsonlite` `1.8.9`

### 3.2 Verified Function Defaults and Data Checks
- `sandwich::vcovCL` / `sandwich::meatCL`: default `cadjust = TRUE`, `multi0 = FALSE`; for `glm`, `type = "HC0"` is default (explicitly passed in `01_study1.R`).
- `stats::glm(..., family = binomial(link = "cloglog"))` and `family = binomial(link = "logit")`: IRLS MLE with default convergence tolerance `1e-8`; Study 1 Model 1 converged in 8 iterations with 0 warnings; Study 2 logistic models converged with 0 warnings.
- `stats::t.test`: default `var.equal = FALSE` (Welch's t-test with Satterthwaite df; explicitly passed in `02_study2.R`).
- `effsize::cohen.d`: default `pooled = TRUE`, `hedges.correction = FALSE`, `paired = FALSE`.
- `psych::alpha`: default `check.keys = FALSE`, `na.rm = TRUE`, returning raw Cronbach's alpha in `$total$raw_alpha`.
- `lavaan::parameterEstimates`: verified default `boot.ci.type = "perc"`, `level = 0.95`, `ci = TRUE`, `se = TRUE`, `zstat = TRUE`, `pvalue = TRUE`.
- Data cross-checks:
  - In Study 1 (`gender_study1_cleaned_data.csv`), `SenEvent` and `SenateEvent` are identical on all 25,646 rows (0 discrepancies); `WasCandidateEither` equals 1 on 789 rows vs `WasCandidate` on 536 rows; 0 NAs in all Model 1 variables; 0 individuals with conflicting gender across observations.
  - In Study 2 (`gender_study2_cleaned_data.csv`), all 413 `ResponseId` values match `gender_study2_raw_data.csv` (430 total raw rows after 3 metadata rows); recomputed `self_composite` and `other_composite` match `self_comp` and `other_comp_5` to machine precision (max abs diff `0`).

### 3.3 Stochastic Step Diagnostics (Study 2 Simultaneous Mediation)
- **Seed**: `set.seed(20260401L)` immediately prior to `lavaan::sem(..., se = "bootstrap", bootstrap = 5000L)`.
- **Checkpoint**: Saved to `analysis/02_recode/checkpoints/study2_mediation_boot.rds`.
- **Convergence**: Model converged (`TRUE`), `5000 / 5000` bootstrap draws converged (`0` failed), `0` warnings.
- **Monte Carlo Standard Errors (MCSE)**:
  - Self-expectations indirect effect (`b = -0.155128`):
    - `ci_lo = -0.227688` (`mcse = 0.001421`)
    - `ci_hi = -0.087880` (`mcse = 0.001084`)
    - `z = -4.326479` (`mcse = 0.043963`)
    - `p = 0.000015` (`mcse = 0.000003`)
  - Others'-expectations indirect effect (`b = -0.025340`):
    - `ci_lo = -0.065236` (`mcse = 0.000778`)
    - `ci_hi = 0.010475` (`mcse = 0.000673`)
    - `z = -1.325730` (`mcse = 0.014632`)
    - `p = 0.184929` (`mcse = 0.004846`)

---

## 4. Files and Web Pages Opened

### Files Opened (All Strictly Within `/home/lukas/.cache/ai-repro-packets/wald-2024-ps/3B`)
1. `/home/lukas/.cache/ai-repro-packets/wald-2024-ps/3B/PACKET.json`
2. `/home/lukas/.cache/ai-repro-packets/wald-2024-ps/3B/rubrics/result_contract.md`
3. `/home/lukas/.cache/ai-repro-packets/wald-2024-ps/3B/intake/targets.yaml`
4. `/home/lukas/.cache/ai-repro-packets/wald-2024-ps/3B/intake/claims.md`
5. `/home/lukas/.cache/ai-repro-packets/wald-2024-ps/3B/intake/rights.md`
6. `/home/lukas/.cache/ai-repro-packets/wald-2024-ps/3B/env/ENVIRONMENT.md`
7. `/home/lukas/.cache/ai-repro-packets/wald-2024-ps/3B/env/restore.sh`
8. `/home/lukas/.cache/ai-repro-packets/wald-2024-ps/3B/env/packages.json`
9. `/home/lukas/.cache/ai-repro-packets/wald-2024-ps/3B/env/renv.lock` (read by `env/restore.sh`)
10. `/home/lukas/.cache/ai-repro-packets/wald-2024-ps/3B/intake/codebook/study1.md`
11. `/home/lukas/.cache/ai-repro-packets/wald-2024-ps/3B/intake/codebook/study2.md`
12. `/home/lukas/.cache/ai-repro-packets/wald-2024-ps/3B/intake/codebook/study2_qualtrics_metadata.csv`
13. `/home/lukas/.cache/ai-repro-packets/wald-2024-ps/3B/intake/preregistration.pdf`
14. `/home/lukas/.cache/ai-repro-packets/wald-2024-ps/3B/intake/paper.pdf`
15. `/home/lukas/.cache/ai-repro-packets/wald-2024-ps/3B/intake/supplement.pdf`
16. `/home/lukas/.cache/ai-repro-packets/wald-2024-ps/3B/data/raw/gender_study1_cleaned_data.csv`
17. `/home/lukas/.cache/ai-repro-packets/wald-2024-ps/3B/data/raw/gender_study2_cleaned_data.csv`
18. `/home/lukas/.cache/ai-repro-packets/wald-2024-ps/3B/data/raw/gender_study2_raw_data.csv`
19. `/home/lukas/.cache/ai-repro-packets/wald-2024-ps/3B/data/raw/RiskPoolData.csv`
20. `/home/lukas/.cache/ai-repro-packets/wald-2024-ps/3B/data/raw/CandidateData.csv`
21. `/home/lukas/.cache/ai-repro-packets/wald-2024-ps/3B/data/raw/RoleNames.csv`
22. `/home/lukas/.cache/ai-repro-packets/wald-2024-ps/3B/data/raw/Polls.csv`

### Web Pages Opened
- None. (Only locked R package archives referenced by `env/renv.lock` were fetched during `bash env/restore.sh`.)
