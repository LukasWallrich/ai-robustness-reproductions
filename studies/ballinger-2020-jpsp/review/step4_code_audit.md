# Step 4B Code and Results Audit: ballinger-2020-jpsp

Audit of executed code, saved results, concordance attributions, Tier 2 tickets, performance equivalence, and figures for `studies/ballinger-2020-jpsp` against the locked plan (`protocol/tier1_plan.md`, SHA-256 `8ced9544...`, and `protocol/checks.json`, SHA-256 `46ca14fe...`, locked 2026-12-09T18:03:20Z in `protocol/lock_receipt.json`).

## 1. Defects

**None.** No blocking defect was found in the Tier 1 code, Tier 1 results, Tier 2 diagnostics, concordance attributions, or generated figures. All nine Tier 1 checks execute the locked specifications faithfully, `verdict_engine.py check-results --study .` passes cleanly, `results/concordance.json` matches a fresh engine evaluation with zero unattributed comparisons, and every independent rerun agrees with the saved outputs.

## 2. Plan-to-Code and Result-Contract Audit

### 2.1 Lock integrity, status fields, and JSON contract
- `protocol/tier1_plan.md` (`8ced9544a2c8...`) and `protocol/checks.json` (`46ca14febdab...`) match `protocol/lock_receipt.json` byte-for-byte.
- All nine result files `results/tier1/T1-01.json` through `results/tier1/T1-09.json` carry `"execution_status": "complete"` and the exact locked `checks_sha256`.
- `verdict_engine.py check-results --study .` exits 0 (`Valid: T1-01, T1-02, T1-03, T1-04, T1-05, T1-06, T1-07, T1-08, T1-09`).
- A recursive scan of all strings in `results/tier1/*.json` (excluding Stan parameter-name tables) and `results/tier2/*.json` confirms zero computed numbers embedded in strings; every computed statistic is stored as a JSON number.

### 2.2 Samples, contrasts, signs, and reference levels
- **Study 1 (`T1-06`, `analysis/03_tier1/T1-06.R` and `io.R`):** Executes the released Study 1 cleaning assignments (`Year >= 2008 & Race == "White"`, `N = 10,269`; `AFFRMACT` `n = 6,827`, `DISCAFF` `n = 6,787`), `Year_c = Year - 2008`, z-scored outcomes, `factor(Year)` wave intercept with `REML = TRUE`, Kenward–Roger covariance and degrees of freedom via `pbkrtest::vcovAdj` / `pbkrtest::Lb_ddf`, and `clubSandwich::coef_test(vcov = "CR2", test = "Satterthwaite")`. `harm_linear` is multiplied by `-1` on both anchor and alternative so positive values represent declining perceived harm, matching the directional rule.
- **Study 4 unit gate & frame rule (`T1-01`, `analysis/03_tier1/data.R`):** Tests all 13 locked `Z*` columns in both the Study 4 CSV and the Study 4 sheet (sheet 3) of `WR+DE Meta-Analysis Aggregate Data.xlsx`. All 13 fail on both the all-record and `Race == 8` frames (slope 1.000 against raw CSV composites, residual `<= 9.7e-10`; raw-unit SDs 1.15–1.98). Study 5's four delivered threat Z-columns (sheet 4) pass on the all-record frame (`|mean| <= 1e-4`, `|sd - 1| <= 1e-4`) and fail on `Race == 8`, selecting `frame = "all"` per the locked rule. `s4_mval` divides the raw-unit anchor draws by the Study 4 frame SD (`1.292055`) so both sides are in SD units and stores `raw_anchor` beside it.
- **Contrasts and signs (`data.R`, `grid.R`, `report.R`):**
  - `CB = -0.5`, `MC = +0.5`; `MC = -0.5`, `AIM / EMC = +0.5`; `White coworker = -0.5`, `Black coworker = +0.5`; Study 4 `StatusThreat` is verified `-0.5 / +0.5` in the raw CSV.
  - `T1-03` reverses signs (`orient = -1`) on `meta_incl` and `meta_wval` (verified: raw `-0.069864` -> `+0.069864`, raw `-0.001211` -> `+0.001211`) so positive denotes the direction C3-A denies, floors both 95% equal-tailed interval bounds at `-0.179`, and stores `unfloored_ci` beside `ci`.
  - `T1-08` `bad_code = TRUE` reproduces the exact released Study 6 supplemental (`Exclusions` `Master_Outlier == 0`, no race filter, `n = 140`; all-participant `n = 167`) and Study 6p (`n = 63`, 3 threat indicators) coding error (`delivered = [-0.5, 3]` vs `corrected = [-0.5, 0.5]`), passing the coding gate (`identity = FALSE`) on all three frames.
- **Meta-analysis subsets (`data.R`):** `Race == 8`, `n = 1,354` (threat, 6 studies after complete-case drop of Study 6p's missing `ZGPE_r`), `n = 960` (`incl`, Studies 4, 5, 6, 6p, 7), `n = 801` (`wval` and `mval`, Studies 4, 5, 6p, 7), `n = 1,414` (`gdval`, all 7 studies), `n = 1,354` (`ethid`, excluding 6p), `n = 1,096` (`ntb`, excluding 3 and 6p), `n = 1,352` (`pol`, 6 studies), `n = 457` (`cow`, Studies 2–3), `n = 344` (`meta_aim_threat`, Studies 5–6). All match the original meta-analysis script.

### 2.3 Priors, nuisance terms, sampler defaults, seeds, gates, and fallbacks
- **Priors (`model.R`):** Direct inspection of generated Stan `lprior` code confirms `normal(0, 1)` on `Intercept`, `student_t(3, 0, 10)` on `sigma` and random-intercept `sd`, `lkj(1)` on `Lrescor` with `set_rescor(TRUE)`, `normal(0, scale_y*)` on `b` (verified column order `Intercept, x, m, x:m` so `scale_y* = c(1, 1, 0.524)` narrows ONLY the interaction in `T1-02` C5 fits while keeping main effects at `normal(0, 1)`), and in `T1-05` `normal(0, 0.5)` on random-slope `sd_*[2]` and `lkj(2)` on `L_1..L_4` for both null and alternative models.
- **Sampler & bridge settings (`model.R`, `fit.R`):** 4 chains, 10,000 iterations / 5,000 warmup (`adapt_delta = 0.99` for grouped models, default for single-study models); `F1` uses `adapt_delta = 0.999`, `max_treedepth = 15`, 20,000 iterations / 10,000 warmup. Bridge sampling uses `method = "normal"`, `repetitions = 10`, spread `<= 0.20`, with `set.seed(s$seed)` before each call, and `F-BRIDGE` (`warp3` -> `F1` + `normal`).
- **Seeds (`data.R`, `grid.R`):** Programmatic cross-check of all 274 fit records in `T1-01.json`–`T1-09.json` against all 250 `brm()` calls parsed from `original/Data and Analysis Scripts/` confirms 0 unexpected seeds. All four overflowing anchor seeds (`> 2,147,483,647`) are replaced with `20261209`, and all new fits follow `20260000 + 100 * check + index` per the locked plan.
- **Gates, fallbacks, and infeasibility (`fit.R`, `report.R`):**
  - Every `infeasible` cell (`T1-01`: `meta_incl`, `meta_wval`, `meta_mval`, `mod_ntb`, `mod_pol`; `T1-02`: `meta_incl`, `meta_wval`, `mod_ethid`, `mod_ntb`, `mod_cow`, `meta_aim_threat`; `T1-03`: `meta_incl`, `meta_wval`; `T1-04`: `mod_ethid`, `mod_ntb`, `mod_cow`; `T1-05`: `meta_incl_rs`, `meta_wval_rs`, `meta_mval_rs`) is backed by completed primary and `F1` fits that failed `G-MCMC` due to post-warmup divergent transitions (`1` to `217` divergences; zero-variance random-intercept funnel under `student_t(3, 0, 10)` on `sd_Study`). None is due to interruption or timeout.
  - `T1-03` correctly inherits `F1` via `source_route` (`primary` for `meta_bias..meta_perf`, `F1` infeasible for `meta_incl` and `meta_wval`).
  - `T1-05.meta_mval_rs` ran `F2` (`metafor::rma` REML + Knapp–Hartung, `est = 0.2648 [0.1439, 0.3857]`) when random-slope `F1` failed, and strictly marked the cell `infeasible` because the benchmark anchor fit (`fit_d99e22a9d0505283`) also failed `G-MCMC` (obeying Gate `G-MCMC`: "every fit that feeds a cell, anchors included").
  - `threshold_adjacent` flags match exact `|log(support) - log(threshold)| <= log(1.25)` checks across all eligible Bayes-factor cells (`T1-02.s4_threat`, `T1-02.s6_threat`, `T1-02.meta_threat`, `T1-02.s5_incl` flagged `true`; all others `false`).

## 3. Anchor Mode, Concordance, Tier 2 Tickets, and Post-Lock Candidates

- **Anchor mode:** `anchor_mode == "native"`, `original_lang == "r"`, `translated == false`, `reproduction_scope == "full"`, zero `restricted_data` or unavailable targets (`342/342` computable). `analysis/01_anchor/PATCHES.md` documents path-only patches to the native R scripts.
- **Concordance (`results/concordance.json`):** Matches a fresh run of `verdict_engine.concordance()` identically (`True`), with `unattributed: []`. Over `342` targets (`paper_vs_anchor`): `269` Exact, `3` Minor deviation (`s4_gdval_df2`, `s5_gdval_d`, `t10_ethid_perf_b`), `5` Material discrepancy (integer denominators: `t10_pol_bias_n`, `t10_pol_belong_n`, `t10_pol_negaff_n` printed 1,415 vs recomputed 1,408; `t9_wval_n`, `t9_mval_n` printed 802 vs recomputed 801), and `65` Not reproducible (`29` Bayes-factor method-label mismatch `bayes_factor` vs `bridge_sampling`; `36` convergence-gate failures from divergences in `t10_cow_*`, `t10_ntb_*`, and `t9_mval_*`).
- **Tier 2 tickets vs commit timestamps:**
  - Lock receipt: `31dae2a` (`2026-12-09T18:03:20Z`).
  - Step 3 completion: `897c79f` (`2026-12-10T06:09:48Z`).
  - Tier 2 tickets registered (`protocol/tier2_tickets.md`): `fd944ca` (`2026-12-10T06:12:01Z`), strictly before Step 4A analyses and results were committed (`da3db8c`, `2026-12-10T14:21:42Z`).
- **Post-lock external candidates (`protocol/postlock_external_candidates.md`):** None of `PX-01` through `PX-06` appears in `protocol/checks.json` or Tier 1; all six are disposed of exclusively in `protocol/tier2_tickets.md` as non-identifiable design/construct qualifications or already-covered limits.
- **Causes against evidence (`analysis/04_tier2/concordance_causes.yaml`):**
  - `T2-01` (`confirmed`) isolates ONLY Study 1's treatment of `"89 or older"` (`n = 112`) and reproduces both saved pipelines' adjusted estimates, SEs, p-values, and 95% CIs to `<= 3.8e-17` (recode) and `0` (anchor).
  - `T2-02` (`confirmed`) isolates ONLY the `bayes_factor` vs `bridge_sampling` metadata label in memory via `verdict_engine.compare_detail` without altering any numeric value (`43` comparisons change across `paper_vs_anchor` and `paper_vs_recode`; in `paper_vs_anchor`, `24/29` become `Exact`, `1` becomes `Minor deviation` [`t9_gdval_bf01`], and `4` remain `Not reproducible` due to convergence diagnostics).
  - All other non-exact comparisons (including Study 4/5/6/meta `anchor_vs_recode` differences where multiple choices co-vary) are conservatively marked unresolved rather than attributed without a single-change isolation run.

## 4. `PERFORMANCE.md` Equivalence Verification

`analysis/03_tier1/model.R` replaces the observation-level Gaussian likelihood inside `if (!prior_only) { ... }` with an exact within-study QR rotation of `[X, Y]`, preserving the residual cross-product matrix $\sum_g E_g^\top E_g$ and the exact Gaussian normalising constant and log-determinant using the original $N$, while leaving `parameters`, `transformed parameters`, `lprior`, `generated quantities`, chains, iterations, warmup, `adapt_delta`, seeds, and bridge repetitions completely unchanged.
- `analysis/03_tier1/PERFORMANCE.md` documents synthetic verification across all 16 model shapes (`max |d_log_prob| <= 1.4e-12`, `max |d_grad| <= 1.3e-12`, paired bridge difference on identical draws `<= 2.3e-13`).
- **Auditor's empirical verification on real study data (`N = 1,352`):** Evaluating the ordinary `brms` Stan program vs the QR-compressed Stan program at five identical unconstrained parameter vectors on the real pooled `mod_pol` dataset gave:
  - `T1-02_mod_pol_alt` (`scale = 0.524` on interactions): `max |d_log_prob| = 3.638e-12`, `max |d_grad| = 1.910e-11`.
  - `T1-04_mod_pol_comp1` (single-indicator interaction on `ZBECUT`): `max |d_log_prob| = 7.276e-12`, `max |d_grad| = 2.342e-11`.

## 5. Independent Reruns (All Claims Covered)

Independent scripts were written from scratch against `data/raw/*` (without calling `analysis/03_tier1/` except for the Stan log-density comparison above) using plain `lme4`/`pbkrtest`/`clubSandwich`/`metafor` and plain uncompressed `brms::brm()` + `bridgesampling::bridge_sampler(repetitions = 10)`:

| Claim | Check / Cell | Independent Rerun | Saved Tier 1 Result | Agreement |
|---|---|---|---|---|
| **C1** | `T1-06.support_linear` (OLS / KR / CR2) | OLS `0.026214`; KR `0.026025 [0.008470, 0.043580]`, `df = 4.0814`; CR2 `SE = 0.004750, df = 2.4778` | OLS `0.026214`; KR `0.026025 [0.008470, 0.043580]`, `df = 4.0814`; CR2 `SE = 0.004750, df = 2.4778` | Exact (`max_diff <= 4.0e-15`) |
| **C1** | `T1-06.harm_linear` (OLS / KR / CR2) | OLS `0.012603`; KR `0.012603 [0.002613, 0.022594]`, `df = 4.2144` (singular); CR2 `SE = 0.001415, df = 2.4400` | OLS `0.012603`; KR `0.012603 [0.002613, 0.022594]`, `df = 4.2144`; CR2 `SE = 0.001415, df = 2.4400` | Exact (`max_diff <= 7.6e-15`) |
| **C2** | `T1-02.s2_threat` (plain `brms`, prior `0.524`) | `BF01 = 59.1901` | `BF01 = 58.6716` | Within 0.88% MC noise (`holds`) |
| **C2** | `T1-05` two-stage `rma` (4 threat DVs) | `bias 0.1694`, `belong 0.1992`, `negaff 0.0981`, `perf 0.0642` | Identical | Exact (`max_diff <= 4.4e-16`) |
| **C3-A** | `T1-01.s4_incl` (plain `brms`, corrected) | `BF01 = 9.7471` | `BF01 = 9.7470` | Within 0.001% (`holds`) |
| **C3-A** | `T1-02.s4_incl` (plain `brms`, prior `0.524`) | `BF01 = 5.1786` | `BF01 = 5.1739` | Within 0.09% (`holds`) |
| **C3-B** | `T1-01.s4_mval` (plain `brms`, corrected) | `b = 0.27442 [0.08278, 0.46476]`, `BF10 = 4.8185` | `b = 0.27491 [0.08388, 0.46616]`, `BF10 = 4.8266` | Within 0.18% (`holds`) |
| **C3-B** | `T1-05` two-stage `rma` (`mval`, `gdval`) | `mval 0.2648 [0.1439, 0.3857]`, `gdval 0.7326 [0.5145, 0.9507]` | Identical | Exact (`max_diff <= 3.9e-16`) |
| **C4** | `T1-07.s6_mcemc_documented` (plain `brms`, `n = 145`) | `BF10 = 53.7419`; counts S5 `365/357/327`, S6 `324/323/277` | `BF10 = 53.9633`; identical counts | Within 0.41% (`holds`) |
| **C5** | `T1-02` & `T1-04` `mod_pol` (`N = 1,352`) | Independent `N = 1,352`; `ZBECUT` `x:m` `b = 0.1183 (SE = 0.0528)`; empirical QR vs plain `brms` `max |d_lp| <= 7.3e-12` | `N = 1,352`; anchor `ZBECUT` `x:m` `b = 0.1185 (SD = 0.0531)`, comp1 `b = 0.1040 (SD = 0.0376)` (SUR shrinkage), `BF01 = 2.256` | Exact data & likelihood match |

Additional choice-audit checks performed independently:
- **B9 (Savage–Dickey vs bridge):** Across all eligible `T1-02` cells, `max |log_method_gap| = 0.1739` (`s4_threat.anchor`), well under `0.5` log units (`0` flagged).
- **B11 (ETI vs HDI):** Across all `757` non-intercept coefficients in passing Tier 1 fits, `0` disagreements between 95% ETI and 95% HDI on zero inclusion.
- **B12 (Study 1 party moderation):** Re-running `lm(AA_Attitudes_z ~ Year_c * R_Conservative_z + YearSq_c * R_Conservative_z)` gives `Year_c:pid_z = 0.00296 (p = .820)` and `YearSq_c:pid_z = -0.00228 (p = .068)`, while the joint 2-df F-test of both party-by-time interaction terms is highly significant, **`F(2, 6246) = 16.613, p = 6.37e-08`**; the linear interaction term is absent from both `intake/paper.pdf` and `intake/supplement.pdf`.

## 6. Hand Recomputation of Check and Claim Labels

Every cell, leg, and claim label was recomputed from the saved numbers and locked rules without calling `scripts/claim_rules.py` or `scripts/verdict_engine.py`:

| Leg | Role / Standing | Cell Labels | Leg Label |
|---|---|---|---|
| `T1-01-C2` | core / correction | `s4_threat` holds (`BF01=31.05`), `meta_threat` holds (`104.31`) | `holds` |
| `T1-01-C3-A` | core / correction | `s4_incl` holds (`9.75`), `s4_wval` holds (`8.28`), `meta_incl` indet. (infeasible), `meta_wval` indet. (infeasible) | `indeterminate` |
| `T1-01-C3-B` | core / correction | `s4_mval` holds (`0.275 >= 0.136`), `meta_mval` indet. (infeasible), `meta_gdval` holds (`0.738 >= 0.529`) | `indeterminate` |
| `T1-01-C5` | core / correction | `mod_ethid` holds (`39,321`), `mod_ntb` indet. (infeasible), `mod_pol` indet. (infeasible) | `indeterminate` |
| `T1-02-C2` | core / eq. def. | `s2` holds (`58.67`), `s3` holds (`116.68`), `s4` weakened_smaller (`3.11`), `s5` holds (`126.37`), `s6` holds (`10.07`), `meta` weakened_smaller (`8.96`) | `weakened_smaller` |
| `T1-02-C3-A` | core / eq. def. | `s4_incl` holds (`5.17`), `s4_wval` holds (`4.42`), `s5_incl` holds (`3.01`), `s5_wval` indet. (`1.45`), `meta_incl` indet. (infeasible), `meta_wval` indet. (infeasible) | `indeterminate` |
| `T1-02-C5` | core / eq. def. | `mod_ethid` indet. (infeasible), `mod_ntb` indet. (infeasible), `mod_pol` holds (`307.81`), `mod_cow` indet. (infeasible) | `indeterminate` |
| `T1-02-SC1` | separate / eq. def. | `s5_aim_threat` holds (`55.54`), `meta_aim_threat` indet. (infeasible) | `indeterminate` |
| `T1-03-C2` | core / eq. def. | `meta_bias` weakened_uncertain (`0.168 [0.062, 0.275]`), `meta_belong` **does_not_hold** (`0.197 [0.092, 0.302] >= 0.179`), `meta_negaff` indet. (`0.090 [-0.014, 0.194]`), `meta_perf` holds (`0.064 [-0.044, 0.168]`) | `does_not_hold` |
| `T1-03-C3-A` | core / eq. def. | `meta_incl` indet. (infeasible), `meta_wval` indet. (infeasible) | `indeterminate` |
| `T1-04-C5` | core / eq. def. | `mod_ethid` indet. (infeasible), `mod_ntb` indet. (infeasible), `mod_pol` indet. (`BF01=2.26`), `mod_cow` indet. (infeasible) | `indeterminate` |
| `T1-04-SC3` | separate / eq. def. | `s4_status` weakened_smaller (`BF01=5.64`) | `weakened_smaller` |
| `T1-05-C2` | core / eq. def. | `meta_threat_rs` holds (`BF01=247.92`) | `holds` |
| `T1-05-C3-A` | core / eq. def. | `meta_incl_rs` indet. (infeasible), `meta_wval_rs` indet. (infeasible) | `indeterminate` |
| `T1-05-C3-B` | core / eq. def. | `meta_mval_rs` indet. (F2 ran, anchor infeasible), `meta_gdval_rs` holds (`0.734 >= 0.369`) | `indeterminate` |
| `T1-06-C1` | core / eq. def. | `support_linear` holds (`0.0260 >= 0.0131`), `harm_linear` holds (`0.0126 >= 0.0063`) | `holds` |
| `T1-07-C2` | separate / correction | `s5_cbmc_documented` holds (`1,992`), `s6_cbmc_documented` holds (`477.73`) | `holds` |
| `T1-07-C4` | separate / correction | `s6_mcemc_documented` holds (`BF10=53.96`) | `holds` |
| `T1-08-SC1` | separate / correction | `s6_exclusions_aim` weakened_smaller (`5.95`), `s6_all_aim` indet. (`1.76`), `s6p_aim` holds (`29.42`) | `indeterminate` |
| `T1-09-C2` | separate / eq. def. | `s4_identity_concerns` **does_not_hold** (`BF01=0.029`, `b=0.343 [0.147, 0.540]`) | `does_not_hold` |

**Hand-computed claim labels:**
- **C1:** `Qualified` (`T1-06-C1` holds; 4 unresolved threats)
- **C2:** `Fragile` (`T1-03-C2` equally defensible leg `does_not_hold`)
- **C3-A:** `Indeterminate` (`T1-01-C3-A` core correction `indeterminate`; all 4 core legs `indeterminate`)
- **C3-B:** `Indeterminate` (`T1-01-C3-B` core correction `indeterminate`; both core legs `indeterminate`)
- **C4:** `Untested` (no core leg per locked plan)
- **C5:** `Indeterminate` (`T1-01-C5` core correction `indeterminate`; all 3 core legs `indeterminate`)

## 7. Figures Verification

- `manuscript/figures/survey-trends.png` (generated by `analysis/05_figures/waves.R` directly from `results/tier1/T1-06.json`): Visual inspection confirms two side-by-side panels on a common y-axis (`Support for preferential hiring` and `Perceived harm to Whites`), 2008–2018 biennial wave means with exact t-based 95% confidence bars matching `T1-06.json`, clean labels, and accurate footnote.
- `manuscript/figures/pooled-threat.png` (generated by `analysis/05_figures/threat.R` directly from `results/tier1/T1-03.json`): Visual inspection confirms posterior means and unfloored 95% equal-tailed intervals for all four pooled threat indicators (`meta_bias`, `meta_belong`, `meta_negaff`, `meta_perf`), vertical reference line at `0`, dashed `Harm margin (0.179)` line, clean typography, and exact numeric match to `T1-03.json`.

## 8. Shared Weaknesses Across Checks and Remaining Reference-Model Assumptions

### Shared weaknesses across checks
1. **Zero-variance random-intercept funnel (`T1-01`, `T1-02`, `T1-03`, `T1-04`, `T1-05`):** All five pooled Bayesian checks inherit the paper's `student_t(3, 0, 10)` prior on `sd_Study` with within-study z-scored outcomes (whose true between-study intercept variance is ~0). Even under `F1` (`adapt_delta = 0.999`, `max_treedepth = 15`, 20,000 iterations), NUTS registers residual divergences across the 2–5 study pooled univariate and moderation models, rendering `T1-01/02/03/05` on `C3-A`, `T1-01/05` on `C3-B`, and `T1-01/02/04` on `C5` `indeterminate`. A narrower hierarchical prior or frequentist random-effects cross-check (`T1-05`'s `metafor::rma`) avoids this geometry, but cannot supply a locked Bayes factor under the paper's prior family.
2. **Scripted all-participant pair frames in Studies 5 and 6 (`T1-02`, `T1-05`):** Both checks retain the unfiltered Study 5 (`n = 183`) and Study 6 (`n = 159`) frames that `T1-07` identifies as diverging from the text; `T1-07` shows that applying documented exclusions leaves CB/MC null support intact (higher `BF01`).
3. **Common policy slope (`T1-01`, `T1-02`, `T1-03`, `T1-04`):** All four pool across studies with `(1 | Study)` only. `T1-05` tests random slopes separately and shows that pooled bias (`0.163 [0.026, 0.300]`) and reduced belonging (`0.195 [0.062, 0.326]`) remain credible and belonging still exceeds `0.179` even with random slopes.
4. **Unit-normal prior retained in `T1-04` and `T1-05`:** Each check varies one assumption at a time; combining the single-indicator mixture (`T1-04`) with the narrower prior (`T1-02`) was not locked and would reduce `BF01` further on `mod_pol`.

### Assumptions remaining inside each reference model
- **Study 1 (`T1-06`):** Unweighted respondents treated as a simple random sample within waves (GSS weights, strata, PSUs, and Hispanic-origin indicator absent from the released extract); listwise deletion of item nonresponse and rotating-ballot subsets; linear trend parameterization (despite the documented quadratic surge in 2016–2018); single-item indicators of preferential hiring generalized to broader diversity policies; cross-sectional design cannot separate period shift from cohort replacement.
- **Experiments & meta-analysis (`T1-01`–`T1-05`, `T1-07`–`T1-09`):** Gaussian homoscedastic likelihood on 1–7 Likert items with severe ceiling effects (51%–62% at the scale maximum on Study 4 valuing items; 42%–57% in Study 5); complete-case listwise exclusion of Study 6p (`ZGPE_r` unmeasured) in four-indicator pooled models; individual-difference moderators (`ZLEI`, `ZNTB`, `ZConservatism`) measured after treatment in Studies 2–6 (with `T1-04`'s timing diagnostic showing a `-0.286 [-0.483, -0.089]` post-treatment shift in Study 4 Need to Belong); bundled multi-cue mission statements in a single hypothetical company vignette; anticipated self-reports rather than behavioral or in-situation threat; composite scores taken as delivered without item-level re-scoring; `Belong_r` in Studies 2–3 operationalized as inclusion in the company's definition of diversity.

## 9. Minor Non-Blocking Notes

1. In `T1-01.json`, per-indicator estimates and intervals for Tables 3, 9, and 10 on both bases are stored inside `cells.<name>.{anchor,alternative}.coefficients` and `fits.<id>.source.coefficients` rather than duplicated under `reported`. All required numbers are present.
2. In `T1-05.meta_gdval_rs`, the directional alternative fit passed primary `G-MCMC`, while its companion null (fitted to report the Bayes factor beside the directional estimate) triggered `F1` (`1` divergence on primary, `0` on `F1`); marking the cell `route = "F1"` is conservative and matches the locked fallback rules.

AUDIT: PASS
