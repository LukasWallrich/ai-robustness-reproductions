# Step 4B Code and Results Audit: Pennington et al. (2020)

## Defects

None. No blocking defects, contract violations, plan deviations, or unattributed discrepancies were found.

### Non-blocking observations

1. **Inadmissible complete-case $\omega$ in `analysis/01_anchor/anchor.R` (`t1_nonalc_present_omega`).** Under the primary Methods recode's complete-case covariance convention (motivated by S2's $n = 33$ for alcoholic-present trials), only $n = 7$ of 99 participants have zero errors across all 32 non-alcoholic-present trials, yielding a rank-6 covariance matrix and a Heywood case (`minimum_uniqueness = -0.00423`, `admissible = false`). Because `scripts/verdict_engine.py` flags failed diagnostics only for stochastic estimators (`STOCHASTIC`), `results/concordance.json` grades `t1_nonalc_present_omega` numerically as `Minor deviation` (`0.848` vs printed `0.89`) rather than `Not reproducible`. This is transparently disclosed in `analysis/01_anchor/PATCHES.md`, `results/repro_anchor.json` (`warnings` and `diagnostics`), `results/tier2/T2-03.json`, and `analysis/04_tier2/concordance_causes.yaml`, and does not affect any Tier 1 check (which uses pairwise-complete $\alpha$ and permutation split-half).
2. **Identical scorable samples in `T1-08` (`floor64` and `nofloor`).** Every one of the 7 drinkers with fewer than 64 total correct trials also had at least one of the 8 beverage $\times$ presence cells with 0% accuracy (`NA` RT), so both expanded samples contain the same $n = 107$ scorable participants (with 12 and 19 unscorable drinkers, respectively, listed with exact tipping bounds in `results/tier1/T1-08.json`). Verified independently against `VisSearch_Raw`.

---

## 1. Lock Integrity and Plan-to-Code Audit (`T1-01`–`T1-08`)

- **Lock digests.** `protocol/checks.json` SHA-256 is `5dcaf066b46c0ccc5a07a26d8b0debc8c665fad59d8c5fa5ddf4a62d66ccf2b0` and `protocol/tier1_plan.md` SHA-256 is `c6b9d7d00ae4cd8fb232c81540e1a4bb0f5e859461a5092ff6284cafdceff6ce`, both matching `protocol/lock_receipt.json`. Every `results/tier1/T1-01.json`–`T1-08.json` carries the exact matching `checks_sha256`.
- **Contract checks.** `verdict_engine.py check-results --study .` passed (`Valid: T1-01, T1-02, T1-03, T1-04, T1-05, T1-06, T1-07, T1-08`), `claim_rules.py --checks protocol/checks.json --targets intake/targets.yaml` passed (`Plan handoff valid`), all 8 Tier 1 files have `execution_status: "complete"`, all 14 cells have `evidence_status: "eligible"`, `route: "primary"`, and `gate: {"pass": true}`, no `pending` entries remain, and an automated scan confirmed zero computed numbers embedded inside JSON string fields across all Tier 1 and Tier 2 outputs.
- **Shared preprocessing and gates (`analysis/03_tier1/data.R`, `estimators.R`).**
  - Literal full-text IDs are preserved across `Analysis Data` ($N = 99$), `VisSearch_Raw` ($N = 129$), and `AUDIT_Raw` ($N = 129$), with no numeric-prefix or positional joins.
  - Anchor A1 computes $D = [(\text{NonAlc\_Present} - \text{Alc\_Present}) + (\text{NonAlc\_Absent} - \text{Alc\_Absent})] / 2$ (positive = faster alcoholic RT); Anchor A2 uses stored `Alcohol_AB_Mdiff` (verified against `NonAlc_Stimuli - Alc_Stimuli` to `0` and against $D$ within `0.01 s`, reflecting two-decimal recording).
  - **G-ID passed:** all 4 MATLAB series (`AUDIT`, `ACQ`, `DMQ`, `VisualSearch`) have 129 unique keys matching across series; the sole unmatched workbook ID (`"81"`) maps uniquely to `"081"` and agrees on age, sex, and all 10 AUDIT items.
  - **G-DEC passed:** `rt = onset + response_time`, `stim_b` aligned in presentation `block` order (`beer, cola, wine, lemonade`), normalised basenames joined 1-to-1 to `Box_Coordinates.xlsx` (`Correct`), yielding 128 distinct displays (16 present, 16 absent per beverage), finite positive RTs, 792/792 exact count matches and `max_rt_error = 0`, `max_raw_error = 0`, `min_correct = 9 >= 2`.
- **Per-check verification against `protocol/tier1_plan.md` and `protocol/checks.json`:**
  - **T1-01 (`core.R`):** Sum-coded block order `o` ($+1$ for `1,2,3,4`; $-1$ for `4,3,2,1`; `cb_disagreements = 0`). `lm(d ~ o)` intercept (97 df) gives the equal-weighted Target contrast and is cross-checked against `afex::aov_ez(..., type = 3)` + `emmeans(..., weights = "equal")` (`|diff| < 1e-9`, `|F - t^2| < 1e-7`). `lm(ab ~ x + o)` (96 df) gives the order-adjusted AUDIT slope. All unlabelled diagnostics (retention by order Fisher test, `target_by_order` on `I(o/2)`, `audit_by_order`, within-order Target effects, `correct_rt_by_position`) are present and correctly signed.
  - **T1-02 (`core.R`, `estimators.R`):** `RNGkind("Mersenne-Twister", "Inversion", "Rejection")`, seed `20200131`, `robustbase::lmrob(AB ~ AUDIT_TOTAL, setting = "KS2014")`, Wald $t$ interval on 97 df. Primary gate passed (`converged = TRUE`, `warnings = 0`, finite slope/SE); F1 (`max.it = 5000, k.max = 20000, maxit.scale = 2000, nResample = 5000`, verified exactly $10\times$ KS2014 defaults without passing redundant `setting = "KS2014"`) and F2 (default MM) match the locked spec and were not triggered. All diagnostics (LOO range, max $|$DFBETA$|$, hat values, Cook's $D$, low-weight list, Spearman $\rho$) are recorded.
  - **T1-03 (`core.R`, `data.R`):** Ties-away-from-zero two-decimal restoration (`hundredths`) reconciles all 97 unflagged rows and identifies the exact 4 replaced cells across `084SP` (`NonAlc_Present`) and `086MR` (`Alc_Absent`, `NonAlc_Present`, `NonAlc_Absent`), matching both `Analysis Data$Notes` and `Exclusions`. Both anchor and alternative rebuild AB from the 4 cells at workbook precision; stored-field slope is reported in diagnostics. Contributions sum to the slope shift within `1e-12`. Unlabelled registered removal (`086MR`, $n = 98$) and G-DEC-gated trial medians ($n = 99$) match the locked specification.
  - **T1-04 (`separate.R`):** Verifies ACQ items in `1:7` (not re-reversed; row sums equal `ACQ_Total`), DMQ items in `1:5` (row sums equal `DMQ_TOTAL`), full rank (4), and fits `lm(ab ~ AUDIT_TOTAL + ACQ_mean + DMQ_mean)` (95 df). Reports $\beta$, ACQ/DMQ coefficients, model $F$, $R^2$, and VIFs.
  - **T1-05 (`reliability.R`, `estimators.R`):** Anchor $\alpha$ uses the explicit pairwise-complete covariance formula on 99 $\times$ 32 stimulus-aligned correct-trial matrices (`min_pair = 56 >= 30`, positive variances), cross-checked against `psych::alpha(..., check.keys = FALSE, use = "pairwise")` within `1e-10`; weakest cell (`alc_present`, `0.6873`) serves as `ab_index` anchor. Permutation split-half uses seed `20261215`, 5,000 splits, fair coin for odd trial counts, equal beverage weights within presence, 1-pass 3-SD replacement inside each half for `ab_index` (unreplaced for condition RTs), negative values retained, and batch-means MCSE over 50 batches of 100 splits (max MCSE `0.00116 <= 0.005`, so the locked 20,000-split expansion did not trigger). Participant bootstrap uses seed `20261216`, 2,000 resamples $\times$ 200 inner splits without replacement, recomputing replacement and anchor $\alpha$ inside every resample, `quantile(..., type = 7)`, all finite fractions `1.00 >= 0.99`. Cells are centred at `0.70` with fixed margin `0.09` (`0.79` at $\delta$). Cross-checks (classical difference-score formula, odd–even split, jackknife, Fisher-$z$ CIs, unreplaced/present/absent AB) are all present.
  - **T1-06 (`displays.R`):** Decoded correct trials ($12{,}031$ rows, 128 displays nested within beverage $\times$ presence), `target_c` ($+0.5$ non-alcoholic, $-0.5$ alcoholic), `presence_c` ($+0.5$ absent, $-0.5$ present), `lmerTest::lmer(rt ~ target_c * presence_c + (1 + target_c * presence_c | id) + (1 | display), REML = TRUE, control = lmerControl(optimizer = "bobyqa", optCtrl = list(maxfun = 2e5)))`, Satterthwaite df. Primary passed (`optimizer = 0`, `singular = FALSE` at `tol = 1e-4`, `convergence_messages = 0`); F1–F4 match the locked spec and were not triggered. Variants (`no_display`, `position` with `(1 | expected_box)`, `log_rt`, `paired`, order-adjusted `lemonade_minus_beer`, `cola_minus_wine`, `pair_interaction`) match the plan.
  - **T1-07 (`separate.R`):** Verifies positive finite `Alc_Stimuli` and `NonAlc_Stimuli`, compares `lm(scale(log_ab) ~ scale(x))` against `lm(scale(ab) ~ scale(x))` (97 df). Reports speed-adjusted slope, `cor.test(x, overall)` with Fisher-$z$ CI, and present/absent slopes.
  - **T1-08 (`separate.R`):** Verifies 1/16 accuracy grid, unique inconsistent-responder note (`sum == 1`), and raw-to-processed consistency. Refits unmodified raw `bias(raw)` on baseline ($n = 99$), `floor64` ($119$ eligible, $107$ scorable, $12$ unscorable), and `nofloor` ($126$ eligible, $107$ scorable, $19$ unscorable), with exact tipping RHS values and retained-sample accuracy contrasts (`nonalc_minus_alc`).

---

## 2. Dual Clean-Room Methods Recode Audit (`anchor_mode == "methods_recode"`)

- `state/pipeline.json`, `results/repro_anchor.json`, and `results/repro_recode.json` consistently record `anchor_mode: "methods_recode"` and `original_lang: "none"`, consistent with `dossier/code_static/SCREENING.md` (zero analysis scripts in the OSF archive).
- **No tuning to printed values.** Neither `analysis/01_anchor/anchor.R` nor `analysis/02_recode/recode.R` reads `intake/original_values*.yaml` or the other recode's outputs. Both independently decode raw MATLAB files, apply the per-cell `< 50%` accuracy and AUDIT exclusion rules, compute full-precision winsorized condition means, and follow literal Methods conventions (e.g., strict `AUDIT > 8`, yielding `75.8%` rather than tuning to printed `81.8%`).
- **Transparent attribution of `anchor_vs_recode` divergences.** Of 70 mutually computable targets, 59 agree within closed-form rerun tolerance (`< 1e-10`), 1 (`txt11_cocron_pct`) is marked `cause_code: "source_unavailable"` in `repro_recode.json` because File S2 was absent from packet 3B (no restricted data exist in this study per `intake/rights.md`, so `restricted_data` does not apply), and 11 show `Material discrepancy`—all 11 transparently attributed in `analysis/04_tier2/concordance_causes.yaml` with single-change evidence:
  - 2 items (`abs_audit_ab_r2`, `txt12_audit_r2`): percent (`6.3186`) vs proportion (`0.063186`) scaling (`T2-02.json`: `residual = 3.60e-14`).
  - 9 items (Table 1 four $\alpha$ values, four $\omega$ values, and `abs_vcs_alpha_bound`): `T2-03.json` confirms that switching only complete-case to pairwise covariance reproduces all 4 recode $\alpha$ values and their minimum (`< 1e-10`), and then switching `minres` to 1-factor `ML` on the pairwise matrix reproduces all 4 recode $\omega$ values (`< 1e-6`).

---

## 3. Independent Verification Reruns

An independent R script (written without sourcing `analysis/03_tier1/` and executed under the pinned R 4.6.1 library) recomputed core comparisons across all four focal claims directly from the raw Excel workbook and MATLAB files:

| Claim | Check / cell | Independent rerun | Saved result | Discrepancy |
|---|---|---:|---:|---:|
| C1 | `T1-01` `order_adjusted_mean` | `0.1421954471` (SE `0.0306799798`) | `0.1421954471` (SE `0.0306799798`) | `0.000e+00` |
| C1 | `T1-03` `restored_mean` | `0.1551515152` (SE `0.0365516168`) | `0.1551515152` (SE `0.0365516168`) | `0.000e+00` |
| C1 | `T1-06` `display_random_target` | `0.1569752837` (SE `0.0768698778`, df `163.826267`) | `0.1569752837` (SE `0.0768698778`, df `163.826267`) | `0.000e+00` |
| C2 | `T1-01` `order_adjusted_slope` | `0.0147559786` (SE `0.0051240415`) | `0.0147559786` (SE `0.0051240415`) | `0.000e+00` |
| C2 | `T1-02` `mm_ks2014` | `0.0150882266` (SE `0.0064502023`) | `0.0150882266` (SE `0.0064502023`) | `0.000e+00` |
| C2 | `T1-03` `restored_slope` | `0.0156315095` (SE `0.0061765756`) | `0.0156315095` (SE `0.0061765756`) | `0.000e+00` |
| C3-A | `T1-05` anchor $\alpha$ (4 cells) | `0.687314, 0.963031, 0.735831, 0.962201` | `0.687314, 0.963031, 0.735831, 0.962201` | `0.000e+00` |
| C3-A | `T1-05` split-half (1,000 splits, fresh seed `99999`) | `0.5969, 0.9680, 0.6815, 0.9646` | `0.5973, 0.9678, 0.6831, 0.9642` | within MCSE (`<= 0.0016`) |
| C3-B | `T1-05` `ab_index` (3 fresh seeds $\times$ 500 splits) | mean `0.7510` (`0.7519, 0.7533, 0.7479`) | `0.7504` | `+0.0006` (within MCSE) |
| Tier 2 | `T2-05` within-order `centred` (3 fresh seeds $\times$ 500 splits) | mean `0.6349` (`0.6351, 0.6384, 0.6311`) | `0.6348` | `+0.0001` (within MCSE) |

Additionally, executing `halves(..., reference = TRUE)` vs `reference = FALSE` directly on all 5,000 real study splits gave a maximum absolute difference of `3.33e-16` across all 8 columns, and `split_bank(..., reference = TRUE)` vs `reference = FALSE` on 100 real study splits gave `0`.

---

## 4. Hand Recomputation of Every Check and Claim Label

All 14 cells across `T1-01`–`T1-08` use the locked positive directional rule (`δ = 0.5 × b₀` for `T1-01`–`T1-04`, `T1-06`–`T1-08`; fixed `δ = 0.09` on the `0.70`-centred scale for `T1-05`):

| Leg (Role, Standing) | Cell | Anchor $b_0$ ($w_0$) | Margin $\delta$ | Alternative $b$ `[lo, hi]` ($w_1$) | Condition met | Hand label |
|---|---|---:|---:|---|---|---|
| `T1-01-C1` (core, eq. def.) | `order_adjusted_mean` | `0.1569` (`0.1466`) | `0.0784` | `0.1422` `[0.0813, 0.2031]` | `lo > 0`, `b >= δ` | `holds` |
| `T1-01-C2` (core, eq. def.) | `order_adjusted_slope` | `0.0159` (`0.0248`) | `0.0079` | `0.0148` `[0.0046, 0.0249]` | `lo > 0`, `b >= δ` | `holds` |
| `T1-02-C2` (core, eq. def.) | `mm_ks2014` | `0.0159` (`0.0248`) | `0.0079` | `0.0151` `[0.0023, 0.0279]` | `lo > 0`, `b >= δ` | `holds` |
| `T1-03-C1` (core, eq. def.) | `restored_mean` | `0.1569` (`0.1466`) | `0.0784` | `0.1552` `[0.0826, 0.2277]` | `lo > 0`, `b >= δ` | `holds` |
| `T1-03-C2` (core, eq. def.) | `restored_slope` | `0.0159` (`0.0248`) | `0.0079` | `0.0156` `[0.0034, 0.0279]` | `lo > 0`, `b >= δ` | `holds` |
| `T1-04-C2` (separate, eq. def.) | `registered_partial_slope` | `0.0159` (`0.0248`) | `0.0079` | `0.0128` `[-0.0030, 0.0286]` (`0.0316`) | `lo <= 0 <= hi`, `hi >= δ`, `w1 <= 1.5 w0` | `weakened_uncertain` |
| `T1-05-C3-A` (core, eq. def.) | `rt_alc_present` | `-0.0127` (`0.2346`) | `0.0900` | `-0.1027` `[-0.2586, 0.0424]` (`0.3010`) | `lo <= 0 <= hi`, `hi < δ` | `does_not_hold` |
| `T1-05-C3-A` (core, eq. def.) | `rt_alc_absent` | `0.2630` (`0.0259`) | `0.0900` | `0.2678` `[0.2492, 0.2810]` | `lo > 0`, `b >= δ` | `holds` |
| `T1-05-C3-A` (core, eq. def.) | `rt_nonalc_present` | `0.0358` (`0.2922`) | `0.0900` | `-0.0169` `[-0.2076, 0.1218]` (`0.3295`) | `lo <= 0 <= hi`, `hi >= δ`, `w1 <= 1.5 w0` | `weakened_uncertain` |
| `T1-05-C3-A` (core, eq. def.) | `rt_nonalc_absent` | `0.2622` (`0.0220`) | `0.0900` | `0.2642` `[0.2473, 0.2784]` | `lo > 0`, `b >= δ` | `holds` |
| `T1-05-C3-B` (core, correction) | `ab_index` | `-0.0127` (`0.2346`) | `0.0900` | `0.0504` `[-0.0272, 0.1122]` (`0.1394`) | `lo <= 0 <= hi`, `hi >= δ`, `w1 <= 1.5 w0` | `weakened_uncertain` |
| `T1-06-C1` (core, eq. def.) | `display_random_target` | `0.1569` (`0.1466`) | `0.0784` | `0.1570` `[0.0052, 0.3088]` | `lo > 0`, `b >= δ` | `holds` |
| `T1-07-C2` (separate, eq. def.) | `log_ratio_beta` | `0.2500` (`0.3902`) | `0.1250` | `0.2221` `[0.0256, 0.4186]` | `lo > 0`, `b >= δ` | `holds` |
| `T1-08-C1/SC5` (separate, stress) | `mean_floor64`, `mean_nofloor` | `0.1550` (`0.1451`) | `0.0775` | `0.1195` `[0.0422, 0.1967]` | `lo > 0`, `b >= δ` | `holds` |
| `T1-08-C2/SC5` (separate, stress) | `slope_floor64`, `slope_nofloor` | `0.0157` (`0.0245`) | `0.0079` | `0.0130` `[-0.0006, 0.0265]` (`0.0271`) | `lo <= 0 <= hi`, `hi >= δ`, `w1 <= 1.5 w0` | `weakened_uncertain` |

**Leg aggregation (`cell_logic: all` throughout):** `T1-01-C1` `holds`; `T1-01-C2` `holds`; `T1-02-C2` `holds`; `T1-03-C1` `holds`; `T1-03-C2` `holds`; `T1-04-C2` `weakened_uncertain`; `T1-05-C3-A` `does_not_hold` (weakest of 4 cells); `T1-05-C3-B` `weakened_uncertain`; `T1-06-C1` `holds`; `T1-07-C2` `holds`; `T1-08-C1` `holds`; `T1-08-C2` `weakened_uncertain`; `T1-08-SC5` `weakened_uncertain`.

**Claim aggregation (core legs + `unresolved_threats`):**
- **C1:** All 3 core legs (`T1-01-C1`, `T1-03-C1`, `T1-06-C1`) `holds`, 2 `unresolved_threats` → **`Qualified`**.
- **C2:** All 3 core legs (`T1-01-C2`, `T1-02-C2`, `T1-03-C2`) `holds`, 1 `unresolved_threats` → **`Qualified`**.
- **C3-A:** Sole core leg (`T1-05-C3-A`, equally defensible) `does_not_hold` → **`Fragile`** (`availability: "partial"`).
- **C3-B:** Sole core leg (`T1-05-C3-B`, correction) `weakened_uncertain`, 1 `unresolved_threats` → **`Qualified`**.

---

## 5. Figures, Tickets, Post-Lock `PX-` Handling, Causes, and Performance Equivalence

- **Figure audit (`analysis/05_figures/reliability.R`, `manuscript/figures/reliability.png`).** Script reads directly from `results/tier1/T1-05.json` and `results/tier2/T2-05.json`. Visual inspection confirms all 6 point estimates and 95% CIs match the saved JSONs to two decimal places (`0.60 (0.44, 0.74)`, `0.68 (0.49, 0.82)`, `0.97 (0.95, 0.98)`, `0.96 (0.95, 0.98)`, `0.75 (0.67, 0.81)`, `0.63 (0.50, 0.74)`), reference lines are placed at `0.70` and `0.79`, and the Tier 2 within-order estimate is explicitly separated with an open diamond and `(exploratory)` label.
- **Ticket timing and `PX-` triage.** Lock receipt was committed at `2026-12-15 15:36:46Z` (`7dd1120`). All 10 data-aware post-lock candidates (`PX-01`–`PX-10` in `protocol/postlock_external_candidates.md`, committed `4990fa2` at `15:06:41Z`) were excluded from Step 2 packets (`checks.json` has zero `X-` or `PX-` origins) and triaged strictly into Tier 2 in `protocol/tier2_tickets.md`. Tickets `T2-01`–`T2-04` were registered in commit `e101a5d` (`15:50:30Z`) and `T2-05` in commit `627a0e0` (`16:00:38Z`), both prior to commit `e7da181` (`16:03:06Z`) that committed the Tier 1 and Tier 2 results.
- **Concordance causes (`analysis/04_tier2/concordance_causes.yaml`).** Every non-exact comparison across `paper_vs_anchor` (21/71), `paper_vs_recode` (21/70), and `anchor_vs_recode` (11/70) is attributed (`unattributed: []`). Confirmed causes (`AUDIT >= 8` reproducing `81.8%` and `> 80%`; deposited `Alcohol_AB_Mdiff` reproducing Step 1 $F = 6.47$, $p = .013$, $\text{CI}_{\text{lo}} = .003$; percent-to-proportion conversion reconciling `anchor_vs_recode`; complete-case vs pairwise covariance and `minres` vs `ML` reconciling `anchor_vs_recode` Table 1 estimates) are each backed by single-change runs in `T2-01.json`–`T2-03.json`. Genuine unknowns ($d_z = .41$ vs implied $.426$, `fig2_r2 = .0621`, `simple_target_ps < .01`, `onesample_ps < .001`, original Table 1 settings, S2 Cocron 9/13 prose vs 10/13 row-wise) are properly left unresolved.
- **Performance equivalence (`analysis/03_tier1/PERFORMANCE.md`).** Verified `analysis/03_tier1/pilot.R` and `analysis/04_tier2/pilot.R` confirm vectorised splitting, column-wise winsorization, correlation, and parent-stream parallel resampling agree with scalar serial reference implementations within `8.88e-16` (T1-05) and `4.44e-16` (T2-05), corroborated by our real-data verification (`3.33e-16` across all 5,000 splits). No locked setting, seed, count, gate, or threshold was altered.

---

## 6. Cross-Checks for Shared Weaknesses and Assumptions Inside Each Reference Model

### Shared weaknesses in cross-checks

1. **`T1-05` random split-half, odd–even split-half (`0.844`), and classical difference-score formula (`0.775`) share fixed block-order variance.** Because every participant keeps the same block order (`forward` vs `reverse`) across both halves, and block order shifts $D$ by $-0.415\text{ s}$ (`T1-01`), between-order variance inflates the apparent reliability of `ab_index` in all three estimators. `T2-05` confirms that removing order means lowers split-half reliability by $-0.116$ `[-0.223, -0.048]` to `0.635` `[0.497, 0.736]`. Odd–even splits additionally share within-block temporal drift, explaining their higher value (`0.844` vs `0.750`).
2. **Mean-based C2 core checks (`T1-01`, `T1-02`, `T1-03` primary) share sensitivity to right-tail trial RTs.** All three core C2 models aggregate trials by arithmetic mean and remain positive (`0.0148`–`0.0156`, $p \le .021$). The unlabelled `T1-03` trial-median diagnostic halves the AUDIT slope to `0.00867` `[-0.00061, 0.01795]` ($p = .067$), showing that slow correct trials within participants carry roughly half of the linear AUDIT association (whereas C1 remains strong under medians: `0.144` `[0.090, 0.198]`, $p = 7.6 \times 10^{-7}$).
3. **`T1-01` `lm(d ~ o)` vs `afex::aov_ez`/`emmeans`** are algebraic identities verifying software implementation rather than independent statistical assumptions.
4. **`T1-06` display-random variants** all use the same decoded correct trials ($12{,}031$) and fixed two-pair stimulus set; `log_rt` (`0.0563` `[-0.00003, 0.1126]`, $p = .0501$) reveals borderline sensitivity to RT right-skew when display variance is modelled.

### Assumptions remaining inside each reference model

- **All reference models (`T1-01`–`T1-07`):** retain the 99-participant sample produced by the per-cell `< 50%` accuracy screen, `AUDIT = 0`, and inconsistent-AUDIT exclusions (relaxed only in separate stress test `T1-08`, where 12–19 excluded drinkers remain unscorable due to zero-correct cells); treat the two fixed bottle pairs (`beer–lemonade`, `wine–cola`) as representing alcohol vs non-alcoholic appetitive cues; cannot separate alcohol-questionnaire priming from baseline bias because questionnaires always preceded the task; and pool target-present detection with target-absent rejection into one AB index.
- **`T1-01` (`lm`):** treats the 128 displays as fixed, retains the authors' two-decimal 3-SD winsorization and raw-seconds scale, assumes additive block-position effects cancel symmetrically across mirror orders without sequence-specific carry-over, and assumes independent Gaussian participant errors.
- **`T1-02` (`lmrob` KS2014):** retains the processed raw-seconds `Alcohol_AB_Mdiff` outcome, omits block order and correlated covariates (craving, motives), and targets the conditional-mean slope only under symmetric error distributions.
- **`T1-03` (restored `lm`):** retains the two-decimal rounding grid, fixed displays, omitted block order, and arithmetic trial-mean aggregation.
- **`T1-04` (simultaneous `lm`):** retains processed `Alcohol_AB_Mdiff`, linear additive effects of AUDIT, ACQ, and DMQ without interactions, and classical homoskedastic OLS errors.
- **`T1-05` (permutation split-half):** depends on the inferred trial clock decode (`onset + response_time`, verified to `0` error across all 792 cells), assumes exchangeable trials within each beverage $\times$ presence block (ignoring within-block trial drift), and—crucially—retains each participant's fixed block order across both halves.
- **`T1-06` (trial LMM):** depends on the trial decode, weights observations by correct-trial count rather than equal cell means, omits participant-level winsorization and block order, and assumes Gaussian random effects over displays and participants (generalising over arrangements of the same four bottles, not new beverage exemplars).
- **`T1-07` (log-ratio `lm`):** retains processed collapsed condition means, omits block order and covariates, and evaluates a proportional rather than absolute-seconds estimand.
- **`T1-08` (accuracy-screen stress tests):** omits replacement to keep cutoffs invariant, still excludes 12 (`floor64`) or 19 (`nofloor`) drinkers with empty beverage $\times$ presence cells, and assumes complete-case raw scores are comparable to low-accuracy responders.

AUDIT: PASS
