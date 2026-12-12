# Step 4B Code and Results Audit: Heiserman & Simpson (2023), *Nature Human Behaviour*

## Defects

None. Every executed script, saved result, gate, seed, translation convention, concordance attribution, Tier 2 ticket, equivalence pilot, and figure conforms to the locked plan (`protocol/tier1_plan.md`, `protocol/checks.json`) and contracts (`rubrics/result_contract.md`, `rubrics/verdict_calibration.md`).

### Minor non-defect observations

1. **`T1-07` gate record:** `analysis/03_tier1/meta.R` records `M1: true` alongside the locked `T1-07` gates (`M2`, `M3`, `placement_variance`, `finite`) because `T1-07` also maps Anchor M's pooled `d` and 95% CI onto the probability-of-superiority scale as its cell anchor. All gates pass and no estimate or label is affected.
2. **`T1-06` `rho_star` scale:** `analysis/03_tier1/mediation.R` computes `rho_star = cor(resid(k$m), resid(k$total))` on `T1-06`'s rule-(a) rebuilt anchor (`0.160307`), consistent with the check's rebuilt anchor model. On the shipped z-fields (`z_slope`, `z_ln_effort`), `rho_star = 0.160948` (difference `0.00064`; both round to `0.16`).

---

## 1. Translation Audit (`anchor_mode == "translated"`)

- **Contract metadata:** `results/repro_anchor.json` and `results/concordance.json` set `"anchor_mode": "translated"`, `"original_lang": "stata"`, and `"reproduction_scope": "partial"`.
- **Restricted data check:** `intake/rights.md` confirms that no formal data restriction or exemption applies to either released OSF file. The three unavailable targets (`tab1_s6_n_total`, `p8_s6_n_total`, `p1_n_managers`, all corresponding to Study 6's 119 recruited managers when only 107 retained rows are released) properly use `cause_code: "external_record"` in `results/repro_anchor.json` and `"source_unavailable"` in `results/repro_recode.json` (not `restricted_data`).
- **Line-by-line fidelity (`analysis/01_anchor/` vs `original/replication code.do`):**
  - `analysis/01_anchor/anchor.R` verifies via `stopifnot(identical(as.integer(names(commands)), executables))` that every executable non-comment line of `original/replication code.do` is mapped in `analysis/01_anchor/translated_do.R`.
  - Substantive bugs and invalid calls in the original script are preserved rather than silently repaired: lines 232 and 241 (`poisson ... || study:`, `nbreg ... || study:`) throw `r(198)` errors and invalidate their dependent `pwcompare` calls (lines 233, 242); lines 303 and 304 (`sktest numbersearches if sample==1 & study==1/2`) fail on empty samples; `study>=` filters preserve Stata's missing-sorts-high semantics (`is.na(study) | study >= ...`); `pwcompare cond, mcompare(bonferroni)` is preserved in logs while Fig. 2's printed p-values are extracted from unadjusted OLS coefficients as documented in `analysis/01_anchor/PATCHES.md`.
  - `analysis/01_anchor/targets.R` maps Fig. 2 Studies 1–2 to lines 136 and 139 (`z_effort`) and Studies 3–5 to lines 161, 164, 167 (`z_ln_effort`). Direct check confirms `max(|z_effort - z_ln_effort|) == 0` in Studies 1 and 2.
  - The single omission in the original do-file—the one-sample t-test on `work_outcome_cent` described in SI Table 25 (`fig4_workoutcomes_p`, `stab25_workoutcomes_mean`, `stab25_workoutcomes_se`)—is supplied transparently in `targets.R` and documented in `PATCHES.md`.
  - `khb_fit` in `analysis/01_anchor/estimators.R` translates Stata `khb`'s `sureg` divisor (`N`) for the helper equation and normal `z` reference; `analysis/03_tier1/mediation.R` uses classical OLS covariance (`n - 3`, `n - 4` df) as explicitly locked in `protocol/tier1_plan.md` (Anchor K).
- **Workbook formula translation (`original/41562_2023_1703_MOESM4_ESM.xlsx`):**
  - Independent XML inspection of `xl/worksheets/sheet2.xml` (`tokens and ln_numbersearches`) confirms all formulas in the three five-study blocks match `analysis/01_anchor/workbook.R` (`mini_meta`): pooled two-group SD, Cohen's `d = (mean1 - mean2)/pooled_sd`, `variance = n/(n1*n2) + d^2/(2*n)`, `weight = 1/variance`, `pooled = sum(weight*d)/sum(weight)`, `se = sqrt(1/sum(weight))`, literal `1.96` 95% CI bounds, and two-sided normal `p`.
  - `verify_graph()` checks all 381 formulas (`unmatched: []`), and `max_cache_error == 0` (`<= 1e-6`). Row-rebuilt inputs differ from the workbook's rounded cached inputs by at most `4.5e-7`, reproducing every cached pooled estimate to 6+ decimals (e.g., `dis_adv` cached `R43 = -0.27391157`, `U43 = -0.42456940`, `V43 = -0.12325373`).

---

## 2. Plan vs Executed Code and Saved Results

`uv run --project ../.. --locked python ../../scripts/verdict_engine.py check-results --study .` passed for all 8 checks (`T1-01` through `T1-08`). All 16 SHA-256 digests in `protocol/lock_receipt.json` match the files on disk; every Tier 1 JSON carries `execution_status: "complete"` and `checks_sha256: "e826e3dfdb78b6a59c1e9e308cd0c1223388b6c9656f15b90637e4507f0dc77a"`. No generated Tier 1 or Tier 2 JSON stores any computed number inside a string.

| Check | Sample (`n_rows`) | Contrasts / Ref / Direction | Model & Inference Match | Seed & Draws | Gates & Route |
|---|---|---|---|---|---|
| `T1-01` | 1,041 (`sample==1`, `cond %in% 1:3`, S1–5) | `dis_ctrl` (3−1), `adv_ctrl` (2−1), `dis_adv` (3−2); negative | Anchor M (literal 1.96) vs truncated Knapp–Hartung `V_KH = max(V_A, Q/(4*sum(w)))`, `t_4`. Reported EE, REML+knha (with `tau2`, `I2`, `Q`, PI), untruncated KH, S3–5 subset, `metafor` adhoc check (`<= 2.2e-16`), Study 5 mapping audit (0 conflicts), duplicate audit (79 repeats). | Deterministic | `M1, M2, M3, independent_studies, finite`: all pass; `primary` |
| `T1-02` | 939 (Anchor K, S2–5) | `adv_tnie`, `dis_tnie` vs control (1); negative | Anchor K (`lm` OLS, `n-3`/`n-4`, normal) vs `Y ~ cond*M` TNIE `a_t(b+theta_t)`, delta normal. Reported PNIE, mean indirect, 2-df F-test (`F=1.032, p=0.357`), S3–5 subset (`n=843`), sign flags (`decoupling: true`). | `20261212`, `B=5,000` (0 failed); MT/Inversion/Rejection, study×cond strata, quantile type 7 | `K1, K2, positive_variance, interaction_rank, total_identity, finite`: all pass; `primary` |
| `T1-03` | 1,041 anchor / 1,183 restored | `dis_ctrl`, `adv_ctrl`, `dis_adv`; negative | Anchor M vs all assigned rows with observed outcome (`tokens` / `log(numbersearches)`). Reported per-study/arm counts, Fisher exact tests, retained/excluded means, exact arm-mean shifts, strict ordering (SC3: `TRUE` in all 5 studies before and after). | Deterministic | `M1, M2, M3, M3_restored, finite`: all pass; `primary` |
| `T1-04` | 939 (Anchor K, S2–5) | `direct_difference` (`F_dis - F_adv`); negative | Anchor full model, normal vs Wald `t` on `df = 935`. Reported delta indirect diff (`-0.0469, p=0.0034`), joint bootstrap SDs/CIs, Fieller sets (`adv: [34.00%, 320.86%]`, `dis: [22.74%, 75.20%]`, both overlap 50%), diff in % mediated (`-33.53` pp, CI `[-234.25, -0.16]`, `nonnegative_T_adv = 0.0042 <= 0.025`). | `20261213`, `B=20,000` (0 failed; `>= 19,800`) | `K1, K2, finite`: all pass; `primary` |
| `T1-05` | 934 (Anchor K complete profiles) | `adv_interior`, `dis_interior`; negative | Standardisation rule check failed both candidates (a) and (b), so candidate (a) applied to both sides (`rebuilt_both: true`), with shipped-all (`n=939`) and shipped-bridge (`n=934`) reported beside it. Full accounting, alias checks, Study-by-study scaling checks, `32.5` record located (`row_id=1041`, Study 5 control, incomplete profile `[NA, NA, 25, 50, 90]`), X-03/X-10 per-step OLS contrasts. | Deterministic | `represented, positive_sd, K1, K2, finite`: all pass; `primary` |
| `T1-06` | 939 (Anchor K, all have level `L`) | `adv_slope_given_level`, `dis_slope_given_level`; negative | Rule-(a) rebuilt `Y, M, L` (`rebuilt_both: true`), shipped anchor reported beside it. Added `L` (`s2_tokens_mean` / `bonus_chance`), first-order delta normal. Reported level products, `r(M,L)` (overall `0.040`, within arms `-0.428` to `+0.377`, all `< 0.95`), `rho* = 0.1603`, identity error `<= 2.8e-17`. | `20261214`, `B=5,000` (0 failed) | `K1, K2, correlation, rank, identity, finite`: all pass; `primary` |
| `T1-07` | 1,041 (Anchor M) | `dis_ctrl`, `adv_ctrl`, `dis_adv`; **positive** (`A - 0.5`) | Placement-value probability of superiority `A = P(Y_ref > Y_focal) + 0.5 P(tie)` on raw `tokens` / `numbersearches`, variance `S_10/n_ref + S_01/n_focal`, IV equal-effects z; anchor mapped via `Phi(-d/sqrt(2)) - 0.5` with reversed CI endpoints. Reported KH `t_4`, per-study `A`, `d`-equivalent. | Deterministic | `M1, M2, M3, placement_variance, finite`: all pass; `primary` |
| `T1-08` | 844 (`sample==1`, `study>=3`, `cond %in% 1:3`) | `dis_ctrl`, `adv_ctrl`, `dis_adv`; negative | `lmer(z ~ cond + (1 | study), REML = FALSE)`, normal reference; rule-(a) rebuilt `numbersearches` vs `score` (`rebuilt_both: true`), shipped `z_effort` reported beside it. Both singular (`study_variance ~ 1e-33`) with 0 convergence warnings; fallback `F1` (`glmmTMB`) not triggered. Reported raw `lmer`, `glm.nb` with study FE (both converged), per-study OLS on `score`, mean `percent` by study×arm. | Deterministic | `converged, full_rank, finite`: all pass; `primary` |

---

## 3. Independent Rerun Verification

An independent R script reading only `data/raw/combined data OSF.dta` and `data/raw/manager survey data OSF.dta` (without sourcing any file under `analysis/`) recomputed all core checks (`T1-01` for C1/C2, `T1-02` for C3), Study 6's five single-sample t-tests (C4 baseline), and all six separate checks (`T1-03` through `T1-08`):

| Comparison | Claim(s) | Quantities checked | Max abs difference vs saved JSON |
|---|---|---|---|
| `T1-01` (`dis_ctrl`, `adv_ctrl`, `dis_adv`) | C1, C2 (core) | Anchor & alt estimates, 95% CIs, alt `p` | `1.11e-16` |
| `T1-02` (`adv_tnie`, `dis_tnie`) | C3 (core) | Anchor & alt estimates, 95% CIs | `2.78e-17` |
| Study 6 single-sample t-tests (5 outcomes) | C4 (baseline) | Means and 95% CIs | `2.22e-16` |
| `T1-03` (`dis_ctrl`, `adv_ctrl`, `dis_adv`) | C1, C2 (separate) | Restored pooled estimates & 95% CIs | `0.00e+00` |
| `T1-04` (`direct_difference`) | C3 (separate) | `F_dis - F_adv` estimate & `t_935` 95% CI | `0.00e+00` |
| `T1-05` (`adv_interior`, `dis_interior`) | C3 (separate) | Interior-slope indirect estimates & 95% CIs | `2.78e-17` |
| `T1-06` (`adv_slope_given_level`, `dis_slope_given_level`) | C3 (separate) | Slope-given-level indirect estimates & 95% CIs | `0.00e+00` |
| `T1-07` (`dis_ctrl`, `adv_ctrl`, `dis_adv`) | C1, C2 (separate) | `A - 0.5` pooled estimates & 95% CIs | `0.00e+00` |
| `T1-08` (`dis_ctrl`, `adv_ctrl`, `dis_adv`) | C1, C2 (separate) | Rebuilt attempts & correct-search estimates & 95% CIs | `0.00e+00` |

---

## 4. Hand Recomputation of Check and Claim Labels

Every rule in `protocol/checks.json` is an executable directional rule with `margin.basis = "observed_benchmark"` (`fraction = 0.5`). Orienting all cells so the claimed direction is positive (`b0`, `b1`, `[lo, hi]`, `delta = 0.5 * b0`, `w0 = ahi - alo`):

| Leg | Role | Cell | `b0` | `delta` | `b1` | Oriented `[lo, hi]` | `hi - lo` vs `1.5*w0` | Hand cell label | Hand leg label |
|---|---|---|---|---|---|---|---|---|---|
| `T1-01-C1` | core | `dis_ctrl` | 0.4892 | 0.2446 | 0.4892 | `[0.1962, 0.7822]` | `lo > 0, b1 >= delta` | `holds` | **`holds`** |
| `T1-01-C1` | core | `adv_ctrl` | 0.2260 | 0.1130 | 0.2260 | `[0.0145, 0.4374]` | `lo > 0, b1 >= delta` | `holds` | |
| `T1-01-C2` | core | `dis_adv` | 0.2739 | 0.1370 | 0.2739 | `[0.0605, 0.4873]` | `lo > 0, b1 >= delta` | `holds` | **`holds`** |
| `T1-02-C3` | core | `adv_tnie` | 0.1471 | 0.0736 | 0.1907 | `[0.0844, 0.2969]` | `lo > 0, b1 >= delta` | `holds` | **`holds`** |
| `T1-02-C3` | core | `dis_tnie` | 0.1940 | 0.0970 | 0.2133 | `[0.0794, 0.3472]` | `lo > 0, b1 >= delta` | `holds` | |
| `T1-03-C1` | separate | `dis_ctrl` | 0.4892 | 0.2446 | 0.4709 | `[0.3291, 0.6127]` | `lo > 0, b1 >= delta` | `holds` | **`holds`** |
| `T1-03-C1` | separate | `adv_ctrl` | 0.2260 | 0.1130 | 0.2488 | `[0.1084, 0.3891]` | `lo > 0, b1 >= delta` | `holds` | |
| `T1-03-C2` | separate | `dis_adv` | 0.2739 | 0.1370 | 0.2307 | `[0.0905, 0.3709]` | `lo > 0, b1 >= delta` | `holds` | **`holds`** |
| `T1-04-C3` | separate | `direct_difference` | 0.2101 | 0.1051 | 0.2101 | `[0.0528, 0.3675]` | `lo > 0, b1 >= delta` | `holds` | **`holds`** |
| `T1-05-C3` | separate | `adv_interior` | 0.1458 | 0.0729 | 0.1862 | `[0.1040, 0.2685]` | `lo > 0, b1 >= delta` | `holds` | **`holds`** |
| `T1-05-C3` | separate | `dis_interior` | 0.1928 | 0.0964 | 0.2183 | `[0.1229, 0.3137]` | `lo > 0, b1 >= delta` | `holds` | |
| `T1-06-C3` | separate | `adv_slope_given_level` | 0.1423 | 0.0711 | 0.1427 | `[0.0813, 0.2041]` | `lo > 0, b1 >= delta` | `holds` | **`holds`** |
| `T1-06-C3` | separate | `dis_slope_given_level` | 0.1890 | 0.0945 | 0.1897 | `[0.1110, 0.2684]` | `lo > 0, b1 >= delta` | `holds` | |
| `T1-07-C1` | separate | `dis_ctrl` | 0.1353 | 0.0676 | 0.1358 | `[0.0950, 0.1766]` | `lo > 0, b1 >= delta` | `holds` | **`holds`** |
| `T1-07-C1` | separate | `adv_ctrl` | 0.0635 | 0.0317 | 0.0680 | `[0.0253, 0.1107]` | `lo > 0, b1 >= delta` | `holds` | |
| `T1-07-C2` | separate | `dis_adv` | 0.0768 | 0.0384 | 0.0697 | `[0.0268, 0.1126]` | `lo > 0, b1 >= delta` | `holds` | **`holds`** |
| `T1-08-C1` | separate | `dis_ctrl` | 0.3087 | 0.1543 | 0.2518 | `[0.0887, 0.4149]` | `lo > 0, b1 >= delta` | `holds` | **`weakened_uncertain`** |
| `T1-08-C1` | separate | `adv_ctrl` | 0.1508 | 0.0754 | 0.1164 | `[-0.0473, 0.2800]` | `0.3273 <= 0.4897` | `weakened_uncertain` | |
| `T1-08-C2` | separate | `dis_adv` | 0.1578 | 0.0789 | 0.1354 | `[-0.0302, 0.3011]` | `0.3313 <= 0.4956` | `weakened_uncertain` | **`weakened_uncertain`** |

**Claim aggregation:**
- **C1:** Core leg `T1-01-C1` = `holds`; 3 unresolved threats -> **`Qualified`**.
- **C2:** Core leg `T1-01-C2` = `holds`; 2 unresolved threats -> **`Qualified`**.
- **C3:** Core leg `T1-02-C3` = `holds`; 4 unresolved threats -> **`Qualified`**.
- **C4:** No core leg (`availability: "partial"`, 3 unresolved threats) -> **`Untested`**.

---

## 5. Figure, Commit-Time, Ticket, Cause, and Performance Audits

- **Figure (`analysis/05_figures/core.R`, `manuscript/figures/core_intervals.png`):** Visual inspection confirms all 10 plotted point estimates and 95% CIs (Panel A: `T1-01` `dis_ctrl`, `adv_ctrl`, `dis_adv`; Panel B: `T1-02` `dis_tnie`, `adv_tnie`), axis scales, dashed zero lines, and legends match `results/tier1/T1-01.json` and `results/tier1/T1-02.json` exactly to two decimal places.
- **Commit chronology and `PX-` triage:**
  - `2026-12-12 12:00:56 +0000` (`2b6e4000`): `protocol/external_candidates.md` and `protocol/postlock_external_candidates.md` committed.
  - `2026-12-12 12:14:44 +0000` (`bd921b38`): `protocol/tier1_plan.md` and `protocol/checks.json` committed. Confirmed zero `PX-` strings in either file.
  - `2026-12-12 12:25:30 +0000` (`a28bea59`): `protocol/lock_receipt.json` committed.
  - `2026-12-12 12:50:46 +0000` (`bad93a78`): Step 3 outputs (`repro_anchor.json`, `repro_recode.json`) committed.
  - `2026-12-12 12:57:49 +0000` (`cfe8a2de`): `protocol/tier2_tickets.md` committed (registering `T2-01`, `T2-02`, `T2-03` and documenting post-lock triage of `PX-01` through `PX-10`) **before** Tier 2 results were committed.
  - `2026-12-12 13:03:37 +0000` (`c522f9fb`): Step 4A outputs (`results/concordance.json`, `results/tier1/*.json`, `results/tier2/*.json`, `analysis/04_tier2/concordance_causes.yaml`, `manuscript/figures/core_intervals.png`) committed.
  - All 10 `PX-` candidates were handled strictly as Tier 2 triage (`PX-03` and `PX-07` investigated in `T2-02`; none promoted to Tier 1).
- **Concordance causes (`analysis/04_tier2/concordance_causes.yaml` vs evidence):**
  - `results/concordance.json` has `unattributed: []`. Over 136 computable targets, `paper_vs_anchor` has 121 Exact, 6 Minor deviations, 9 Material discrepancies, 0 Not reproducible (plus 3 unavailable Study 6 recruitment-count records); `paper_vs_recode` has 109 Exact, 10 Minor, 17 Material; `anchor_vs_recode` has 83 Exact, 53 Material.
  - Every `anchor_vs_recode` and `paper_vs_recode` attribution linked to `results/tier2/T2-01.json` was verified against the sequential step endpoints: start values match `repro_anchor.json` and end values match `repro_recode.json` within `<= 2.84e-14`.
  - Every unresolved `paper_vs_anchor` difference (`p4_meta_dis_adv_d`, `p4_meta_dis_adv_ci_lo`, `p5_disc_*_d_approx`, `fig2_meta_n`, `fig2_s1_n`, `fig3_n`, `fig3_adv_full_p`, `stab15_log_dis_full_se`, `p3_s35_slope_ctrl_mean`, `p4_med_s2_slope_beta`, `p4_med_s35_slope_df`, `p5_s6_stim_pct`, `p8_s6_stim_pct`) is properly marked `Unresolved`, backed by `T1-01.json`, `T1-03.json`, `T2-01.json`, or `T2-02.json`.
  - `T2-02` confirms neither the Study 4 raw arithmetic ratio (`10.59%`, 95% CI `[-12.52%, 39.82%]`) nor the geometric mean ratio (`24.03%`, 95% CI `[-6.02%, 63.70%]`) recovers the printed `12%` stimulus, and that Study 4 Poisson SEs (`0.044, 0.046`) and NB2 SEs (`0.108, 0.109`) match the opposite columns of SI Table 9a while each model's Wald `p` matches its own column.
  - `T2-03` confirms deleting `row_id = 1041` (`performance_slope = 32.5`) leaves both common-slope and interaction TNIE intervals strictly below zero (`n = 938`).
- **`PERFORMANCE.md` equivalence verification:**
  - `analysis/03_tier1/bootstrap.R` caches the condition design matrix `X` and calls `lm.fit()` instead of `lm()` inside the bootstrap loop, without changing seeds, draw counts, strata, quantile type, or estimators.
  - Independent verification on the actual study data (200 draws per check with the locked seeds) confirmed `max(|lm.fit - lm|) == 0` for `T1-02`, `T1-04`, and `T1-06`.

---

## 6. Cross-Check Shared Weaknesses

1. **Unidentifiable post-assignment attrition (`T1-01`, `T1-02`, `T1-03`, `T1-04`, `T1-05`, `T1-06`, `T1-07`, `T1-08`):** Exclusion reasons are unreleased, so the single `sample` flag merges pre-assignment screening failures with post-assignment manipulation-check and suspicion exclusions. Neither the analytic subset (`n = 1,041`) nor the restored all-assigned subset (`n = 1,183` in `T1-03`) isolates the true randomised intention-to-treat population free of bots.
2. **Duplicate sparse records without participant keys (all worker checks):** 79 rows repeat another row identically (69 in Study 1, 10 in Study 2; 0 in Studies 3–5). Because no participant identifier is released, all checks retain them and cannot separate repeat participation from coincident sparse responses.
3. **Bundled control vs preference comparator (`T1-01`, `T1-03`, `T1-07`, `T1-08` on C1):** Every contrast against control compares a guaranteed performance-based promotion rule against preference screens that simultaneously introduce managerial discretion to override performance and display a "Favored" star; no released arm separates category bias from discretionary override.
4. **Study 5 sample-size dominance (`T1-01`, `T1-03`, `T1-07`, `T1-08`):** Study 5 accounts for 518 of 1,041 analytic workers (61% of Studies 3–5) and carries the largest weight in every pooled effort check.
5. **Unidentified mediator–effort path and shared pooled OLS structure (`T1-02`, `T1-04`, `T1-05`, `T1-06` on C3):** All four C3 checks rely on an observational, unpreregistered mediator–effort correlation (`rho* = 0.160` suffices to reduce both indirect effects to zero under the linear model), fit pooled OLS over Studies 2–5 without study fixed/random effects or study × slope interactions, condition on `sample == 1`, use the log-attempt scale, and rely on hypothetical rank/token rating scenarios that do not map onto each worker's actual marginal effort return.
6. **Unreleased standardisation preparation code (`T1-05`, `T1-06`, `T1-08`):** Neither candidate (a) nor candidate (b) reproduced the shipped z-fields within `1e-5` (though the locked rule-(a) rebuild and the shipped-field reruns closely agree).

---

## 7. Assumptions Remaining Inside Each Reference Model

- **Anchor M (mini meta-analysis; `T1-01`, `T1-03`, `T1-07`):** Independent observations and studies (no session clustering in student Studies 1 and 3); comparability of stated token allocations (0–10, Studies 1–2) and log-transformed real search attempts (1–30, Studies 3–5) on one standardized `d` metric; large-sample Cohen's `d` variance `v_i = (n1+n2)/(n1*n2) + d_i^2/(2*(n1+n2))` without small-sample Hedges' `g` correction; pooling over Study 5's minority/majority factor; approximate normality of study-level estimates and fixed weights under the workbook `z` and `T1-01` `t_4` references.
- **Anchor K (KHB linear mediation; `T1-02`, `T1-04`, `T1-05`, `T1-06`):** Sequential ignorability (zero unobserved mediator–outcome confounding, no post-treatment mediator–outcome confounders); linear additive effect of `M` (and `L` in `T1-06`) pooled across Studies 2–5 without study intercepts or study-specific slopes; no measurement error in self-reported bonus expectations; independent homoskedastic errors and classical OLS covariance; normal first-order delta-method approximation (cross-checked via stratified bootstrap in `T1-02`, `T1-04`, `T1-06`).
- **Studies 3–5 mixed model (`T1-08`, line 151):** Linear Gaussian homoskedastic model on bounded counts/scores standardised within study; boundary-singular random study intercept accepted at zero variance; asymptotic normal `z` inference; Study 5 pooled across majority/minority; analytic subset (`sample == 1`).
- **Study 6 single-sample t-tests (C4 baseline):** Independent observations across the 107 retained managers; `t`-approximated sampling distribution on bounded −3 to +3 items; missing-at-random for 2 single-item omissions in `comp_cent`; colour counterbalancing removing aggregate colour bias; interpreting midpoint deviations as stereotype formation without an equal-effort control arm, baseline attitude measure, or longitudinal follow-up.

AUDIT: PASS
