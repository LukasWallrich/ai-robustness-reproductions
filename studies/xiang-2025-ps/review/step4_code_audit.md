# Step 4B Code and Results Audit: xiang-2025-ps

## Defects

None. No blocking defects were found in the anchor reproduction, independent recode, concordance attributions, Tier 1 execution, Tier 2 diagnostics, performance equivalence evidence, or figures.

## Non-blocking audit observations

1. **`T1-01` Gate 2 failure on `exp2_k5` is a genuine Monte Carlo tail event under the locked seed stream, not a code defect.** In `results/tier1/T1-01.json`, `exp2_k5` (`thr2_40`) has simulated mean `24.9383` versus integrated expectation `24.8521`, an error of `+0.08623` against empirical MCSE `0.02860` (`3.0146` MCSE, exceeding the locked `3.0` MCSE gate by `0.0146` SE). Because the paired bootstrap interval for `exp2_k5` (`bf10 = 7.9105`, 95% MC CI `[7.6372, 8.2588]`) cleared all three decision cutoffs (`1/3`, `3`, `10`), Gate 3 passed and Fallback F1 (`M = 10,000`) was properly not invoked. Because Gate 2 has no locked fallback, `mapping.R` strictly obeyed the locked plan by marking `exp2_k5` `infeasible` (`cause: "failed_diagnostics"`). Both `T2-04` and an independent audit rerun confirmed exact numerical agreement (`0.000e+00` difference) on the locked seed stream `300001..301000` (`exact_mcse = 0.02835`, `3.042` exact SE) and verified near-zero error (`-0.00314`, `-0.11` MCSE) on an independent seed block (`800001..801000`). Across 18 `(k, condition)` cells tested at `3` SE, the nominal family-wise false-alarm probability is `1 - (1 - 0.0027)^18 ≈ 4.7%`. Under the locked `cell_logic: "all"`, this single infeasible cell sets `T1-01-C3` to `indeterminate` and `C3` to `Indeterminate` (whereas an eligible `bf10 = 7.91` would have given `weakened_smaller` and `Qualified`). This is a consequence of the locked gate design, not an execution error, and must be highlighted in `judgements.json` and `verdicts.md`.
2. **Untracked local checkpoint artifacts in `analysis/03_tier1/checkpoints/`.** Pilot logs, compiled Stan RDS files, and a `work/` directory remain in `analysis/03_tier1/checkpoints/` (gitignored/untracked; `git ls-files analysis/03_tier1/checkpoints` is empty). `analysis/run.sh` creates and cleans up its own private `mktemp -d` stage on replay, so replayability is unaffected.

## 1. Anchor, recode, and concordance verification

- **Mode and data availability.** `anchor_mode == "native"`, `original_lang == "r"` (`state/pipeline.json` sets `translated: false`; `results/repro_anchor.json` sets `"anchor_mode": "native"`). All claims have `availability: "open"` with no restricted datasets.
- **Original script fidelity (`analysis/01_anchor/`).** `export.R` sources `original/Code/plot_figures.R` and `original/Code/statistical_analysis.R` verbatim in separate R 4.5.3 processes with the pinned `env/renv.lock` library and untouched relative paths. `analysis/03_tier1/native.sh` inserts only non-RNG-consuming copies (`native_state <- .Random.seed` and `native_ties`) and appends export of the compiled `exp1_mdl` `stanmodel` and summary after both original `brm` fits complete. All anchor values in `results/tier1/T1-01.json` through `T1-08.json` match `results/repro_anchor.json` to full double precision.
- **Concordance (`results/concordance.json` and `analysis/04_tier2/concordance_causes.yaml`).**
  - `paper_vs_anchor`: `88/88` computable targets are `Exact` (`numerical_exact_printed: 88/88`, `diagnostic_flagged: 0`). Three recruitment-count targets (`n_e1_method`, `n_e2_method`, `n_e3_method`) are marked `unavailable` (`cause_code: "external_record"`) because MTurk recruitment/enrolment logs are absent from the public deposit (`intake/rights.md`).
  - `anchor_vs_recode`: `88/88` computable targets are `Exact` (the same three recruitment counts are marked `unavailable` on the anchor side and attributed in `concordance_causes.yaml` to the recode's documented proxy use of completer counts in `analysis/02_recode/RECODE_NOTES.md`).
  - `paper_vs_recode`: `90/91` computable targets are `Exact`; `1/91` (`e2b40_delta_lo`, printed `-0.95`, anchor `-0.9502`, recode `-0.9428`, diff `0.007206` vs tolerance `0.007066`) is `Minor deviation`. `concordance_causes.yaml` attributes this to `results/tier2/T2-01.json`, which held the centred data and `ttestBF` model fixed and varied only the posterior simulation stream (recovering `-0.9502028` for the native stream and `-0.9427940` for the 4-chain recode stream, both matching saved results to `< 1e-10`), while transparently noting that the authors' original posterior draws are unavailable.
  - `unattributed`: empty (`[]`). Every cause matches its cited evidence without speculation.

## 2. Locked plan vs executed Tier 1 code and saved results

`uv run --project ../.. --locked python ../../scripts/verdict_engine.py check-results --study .` passed (`Valid: T1-01, T1-02, T1-03, T1-04, T1-05, T1-06, T1-07, T1-08`). Every Tier 1 JSON carries `execution_status: "complete"`, `checks_sha256: "44f115bcb2b6f45b162a7741cb956c0696c0f3bb6be9ad205d0bd76ac51a1d4a"` (identical to `protocol/lock_receipt.json`), and zero computed numbers embedded inside strings.

| Check | Code | Plan compliance verified |
|---|---|---|
| Integrity gates | `common.R:load_trials` | 5 experiments × 150 subjects × 18 unique trials; binary `{0, 100}` point responses; terminal run equals `streak`; constant majority colour per Exp 2 subject. |
| `T1-01` | `mapping.R` | Exact `pi_k(x)` and 50% limit; `k ∈ {1, 2, 5, 10, 20, Inf}`; 5,400 Exp 1a/2a probability trials in file order; seeds `100000*j + m` (`j = 1..6`, `m = 1..1000`) and tie lottery `700000 + m`; Gate 1 verbatim copy of `plot_figures.R:97-111` (`set.seed(1)`, 9/9 within `0.005`, max error `0.00216`); paired bootstrap (`set.seed(3)`, `2000` resamples); anchor matches `native$bf` within `1e-12`; `exp2_k5` properly flagged `infeasible` (`failed_diagnostics`) on Gate 2. |
| `T1-02` | `bayes.R:1-51` | 56 Rao–Hastie bingo participants (`t_o = -2.7045 < 0`, Gate 1 pass); flat-prior noncentral-t posterior on `[-3, 3]`, step `1e-4`; grid vs `stats::integrate` rel. error `<= 1.20e-11` (`<= 1%`, Gate 2 pass); endpoint density ratios `0 < 1e-8` (Gate 3 pass); `exp2a_60` reported outside `cells`; one-sided default BF10 stored alongside each cell. |
| `T1-03` | `bayes.R:52-76` | Within-participant `G = (a + b)/2` and `S = (a - b)/2` matched by subject ID (`dropped = 0` in Exp 2a/2b); Gate 1 reproduces `repro_anchor.json` `e2a60_mean` and `e2a40_mean`; Gate 2 orientation passes (`mean(G) < 0` in both); Gate 3 trial-level `lm(Y_maj ~ I(ground_truth == 60) + factor(subject))` with CR2/Satterthwaite divided by 2 agrees in sign (`-2.55`, `-10.31`); Exp 2a replication BF on `G` (`12,309.63`) and 60% anchors stored beside legs. |
| `T1-04` | `bayes.R:77-91` | `x = Exp 3`, `y = Exp 1a` (`n = 150` each); Wilcoxon anchor matches `repro_anchor.json` (`p = 0.02463`), Sellke–Bayarri–Berger bound `4.0326`; `ttestBF(x, y)` `rscale = "medium"` (`bf10 = 0.5644`, prop. error `0.00030 <= 1%`), `mean = -1.119 < 0` (orientation pass); Welch t-test and `delta` CrI (`set.seed(246)`) reported. |
| `T1-05` | `bootstrap.R:16-76` | 300 distinct clusters; Exp 3 `(12, 1, 1, 1, 1, 1, 1)` allocation verified; anchor ordered `Exp 1a - Exp 3` (`+0.7778`, positive = Exp 3 lower) with `p` matching original; Exp 1a `streak <= 7` weights (`27` streak-8 trials excluded); bridging shift (`+0.8333`), 10,000-resample joint bootstrap (`set.seed(505)`), trial-level CR2 (`factor(streak) + I(M - 4)`), trial-order interaction (`trial_c = trial - 9.5`), and exact-sequences CR2 (`147 >= 80` participants, `46 >= 35` strings) all match plan. Subject ID ordering across `split()`, `table()`, and `tapply()` verified identical. |
| `T1-06` | `bootstrap.R:77-101` | Anchor pseudomedian and CI oriented as `g - value` (positive = below benchmark), `p` matching original; order-statistic CI with `k = 63` (`coverage = 0.9591 >= 0.95`); 10,000-resample bootstrap (`set.seed(606)`) per cell; `exp2b60` stored outside `cells`. |
| `T1-07` | `models.R` | Anchor `exp1_mdl` vertex `5.0275` → locked breakpoint `x_c = 5`; `arms()` matches `(streak - x_c)*1[streak < x_c]`, `(streak - x_c)*1[streak >= x_c]`, `1[streak >= x_c]`; `brm(..., iter = 4000, seed = 1)` primary fit passes all convergence gates (`max_rhat = 1.0042 <= 1.01`, `min_bulk = 1403.7 >= 400`, `min_tail = 2872.1 >= 400`, `divergences = 0`); sensitivity fits at `x_c ∈ {4, 6}` and trial-level CR2 (`n = 2700`, `183` upper-arm trials, `93` above-breakpoint trials) stored beside leg. |
| `T1-08` | `bayes.R:92-122` | `streak >= 2` across all 5 experiments; Exp 2 uses `G` on `streak >= 2` trials with `dropped = 13` (`8.67% <= 10%`) in Exp 2a and `2` (`1.33% <= 10%`) in Exp 2b; orientation gate passes on all 5 cells (`mean < 0`); all-trial `G` stored beside Exp 2 anchors; within-participant×colour trial-level linear slope CR2 reported for all 5 experiments. |

## 3. Independent audit reruns

An independent R script (`audit_rerun.R`, run under the pinned R 4.5.3 runtime on raw CSVs) recomputed at least one core comparison per claim (plus separate and Tier 2 diagnostics) from scratch without sourcing the Tier 1 model/Bayes/mapping drivers:

- **C1-A (`T1-02` `exp1a`):** `BF_r0 = 0.441478995341` (max abs error vs saved: `5.89e-14`), anchor `BF10 = 0.248234691222` (`0.00e+00`).
- **C1-B (`T1-02` `exp2a_40`, `T1-03` `exp2a_common`):** `BF_r0(exp2a_40) = 0.181035528688` (`0.00e+00`); `mean(G) = -2.74473850686`, `BF10(G) = 1751.83797161`, `mean(S) = -1.78066952029`, `BF10(S) = 0.879320891984`, trial CR2 `est = -2.54936305732`, `se = 0.584973588037` (all `0.00e+00`).
- **C2-A (separate `T1-06` `exp1b_median`, `T1-08` `exp1b_streak2plus`):** median deviation `11.1111111111`, order-stat CI `[5.55555555556, 11.1111111111]`, `streak >= 2` `BF10 = 1.18210108612e9` (all `0.00e+00`).
- **C2-B (`T1-03` `exp2b_common`):** `mean(G) = -10.162999963`, `BF10(G) = 180273449793`, `mean(S) = 7.79783919784`, `BF10(S) = 763.400364376`, trial CR2 `est = -10.3140646336`, `se = 1.21871338981` (all `0.00e+00`).
- **C3 (`T1-01` `exp1_k5`, `exp2_k5`, `exp1_kinf`, `exp2_kinf`):** 1,000-replicate reruns on locked seeds reproduced `exp1_k5 = 302.319794654`, `exp2_k5 = 7.91047650911` (`thr2_40` model mean `24.9382778259`, empirical MCSE `0.0286034772674`, `|err|/mcse = 3.014561`), `exp1_kinf = 60.248172255`, `exp2_kinf = 152.463541373` (all `0.00e+00`).
- **C4-A (separate `T1-06` `exp3_median`, `T1-08` `exp3_streak2plus`):** median deviation `0.333333333333`, CI `[0.111111111111, 1.833333333333]`, `streak >= 2` `BF10 = 1.15561550474` (all `0.00e+00`).
- **C4-B (`T1-04`, `T1-05`):** `BF10 = 0.564422594246`, anchor `p = 0.0246305134997`, SBB bound `4.03262774628`, reweighted HL shift `1.40802748186`, `p = 0.00111166125143` (all `0.00e+00`).
- **SC1 (`T1-07`) and Tier 2 (`T2-02`, `T2-03`):** trial-level CR2 `xlow = -8.06498591067`, `xhigh = 8.34136701051`, `183` upper-arm / `93` above-breakpoint trials (`0.00e+00`); `T2-02` `gap1 = -7.9270`, `gap2 = -7.4183`, interaction `+0.5088` (`<= 8.88e-16`); `T2-03` `3` streak-8 trials across `3` participants, post-removal mean `-17.8680` (`0.00e+00`).

## 4. Hand recomputation of all check, leg, and claim labels

### Check and leg labels

| Leg | Role / Standing / Blinding | Cells & key saved values | Hand label |
|---|---|---|---|
| `T1-01-C3` | core / `equally_defensible` / `outcome_blind` | 11 eligible cells all `bf10 ∈ [60.25, 2.93e7] >= 10` (`holds`); `exp2_k5` `infeasible` (`failed_diagnostics`, `bf10 = 7.91`) → `indeterminate`. `cell_logic: all` takes weakest. | **`indeterminate`** (evidence: `partial`) |
| `T1-02-C1-A` | core / `equally_defensible` / `outcome_blind` | `exp1a`: `bf10 = 0.4415` → `BF0r = 2.265 ∈ (1/3, 3)` | **`indeterminate`** |
| `T1-02-C1-B` | core / `equally_defensible` / `outcome_blind` | `exp2a_40`: `bf10 = 0.1810` → `BF0r = 5.524 >= 3` | **`holds`** |
| `T1-03-C1-B` | core / `correction` / `prior_informed` | `exp2a_common`: `bf10 = 1751.84` (`mean = -2.74 < 0`) → `BF01 = 5.71e-4 <= 1/3` | **`does_not_hold`** |
| `T1-03-C2-B` | core / `correction` / `prior_informed` | `exp2b_common`: `bf10 = 1.80e11` (`mean = -10.16 < 0`) >= 10 | **`holds`** |
| `T1-04-C4-B` | core / `equally_defensible` / `outcome_blind` | `exp3_vs_exp1a`: `bf10 = 0.5644 ∈ (1/3, 3)` (`mean = -1.12 < 0`) | **`indeterminate`** |
| `T1-05-C4-B` | separate / `equally_defensible` / `outcome_blind` | `reweighted`: `alt = 1.408 [0.427, 2.755]`, `lo > 0`, `b >= 0.5 × 0.778 = 0.389` | **`holds`** |
| `T1-06-C2-A` | separate / `equally_defensible` / `prior_informed` | `exp1b_median`: `alt = 11.11 [5.56, 11.11]`, `lo > 0`, `b >= 5.56` | **`holds`** |
| `T1-06-C2-B` | separate / `equally_defensible` / `prior_informed` | `exp2b40_median`: `alt = 22.58 [17.78, 27.50]`, `lo > 0`, `b >= 10.63` | **`holds`** |
| `T1-06-C4-A` | separate / `equally_defensible` / `prior_informed` | `exp3_median`: `alt = 0.333 [0.111, 1.833]`, `lo > 0`, `b < 0.5 × 1.528 = 0.764` | **`weakened_smaller`** |
| `T1-07-SC1` | separate / `correction` / `prior_informed` | `two_lines` (`judgement`, `x_c = 5`): `xlow = -7.48 [-9.95, -4.94] < 0` and `xhigh = +7.54 [+1.32, +13.70] > 0` | **`holds`** |
| `T1-08-C1-A` | separate / `equally_defensible` / `prior_informed` | `exp1a_streak2plus`: `bf10 = 0.7588` → `BF01 = 1.318 ∈ (1/3, 3)` | **`indeterminate`** |
| `T1-08-C1-B` | separate / `equally_defensible` / `prior_informed` | `exp2a_streak2plus`: `bf10 = 2.24e5` → `BF01 = 4.47e-6 <= 1/3` | **`does_not_hold`** |
| `T1-08-C2-A` | separate / `equally_defensible` / `prior_informed` | `exp1b_streak2plus`: `bf10 = 1.18e9 >= 10` | **`holds`** |
| `T1-08-C2-B` | separate / `equally_defensible` / `prior_informed` | `exp2b_streak2plus`: `bf10 = 1.04e15 >= 10` | **`holds`** |
| `T1-08-C4-A` | separate / `equally_defensible` / `prior_informed` | `exp3_streak2plus`: `bf10 = 1.156 ∈ (1/3, 3)` | **`indeterminate`** |

### Focal claim labels

- **`C1-A`:** Core leg `T1-02-C1-A = indeterminate` (all core legs indeterminate) → **`Indeterminate`** (with unresolved threats).
- **`C1-B`:** Core legs `T1-02-C1-B = holds`, `T1-03-C1-B = does_not_hold` (`correction`, `prior_informed`) → **`Not supported`** (scope discloses prior-critique correction and unresolved threats).
- **`C2-A`:** No core legs → **`Untested`**.
- **`C2-B`:** Core leg `T1-03-C2-B = holds` (`correction`, `prior_informed`), no `unresolved_threats` → **`Robust`** (to this one threat; scope discloses prior-critique correction).
- **`C3`:** Core leg `T1-01-C3 = indeterminate` (evidence `partial`, 11/12 eligible, `exp2_k5` infeasible) → **`Indeterminate`** (with unresolved threats).
- **`C4-A`:** No core legs → **`Untested`**.
- **`C4-B`:** Core leg `T1-04-C4-B = indeterminate` → **`Indeterminate`** (with unresolved cohort threat).

## 5. Figures, Tier 2 ticket commit provenance, and `PERFORMANCE.md`

- **Figures (`analysis/05_figures/figures.R`).** Both PNGs were visually inspected and checked against `results/tier1/T1-03.json` and `results/tier1/T1-01.json`:
  - `manuscript/figures/colour-components.png` accurately plots Hodges–Lehmann estimates and 95% CIs for Majority colour (`anchor60`), Minority colour (`anchor`), Common component (`alternative`, bold diamond), and Colour preference (`level`) for Exp 2a and Exp 2b.
  - `manuscript/figures/sampling-family.png` accurately plots log10 `bf10` and 95% Monte Carlo intervals across `k ∈ {1, 2, 5, 10, 20, ∞}` for Experiments 1 and 2, with `exp2_k5` explicitly distinguished by `×` ("Experiment 2, failed check").
- **Tier 2 tickets vs commit times and `PX-` triage.**
  - `21d43d5` (2026-12-13 15:23:57Z) committed `protocol/tier2_tickets.md` registering `T2-01`–`T2-03` and triaging all 10 post-lock candidates (`PX-01`–`PX-10`) before Tier 1 outputs (`15:28`–`15:44Z`) and Tier 2 JSONs (`15:44:20Z`) were generated.
  - `95f3563` (2026-12-13 15:37:09Z) committed `T2-04` before `T1-01.json` (`15:39:19Z`) and `T2-04.json` (`15:44:21Z`).
  - Zero `PX-` items from `protocol/postlock_external_candidates.md` entered `protocol/checks.json` (lock digest unchanged since `36212ca`); `PX-03` (`T2-02`) and `PX-10` (`T2-03`) were handled strictly as retrospective Tier 2 diagnostics.
- **`analysis/03_tier1/PERFORMANCE.md` equivalence verification.**
  - `bootstrap_wilcox` overrides only `table()` inside a private copy of `stats:::wilcox.test.default` with `tabulate(2*x)` filtered to nonzero counts. Audit inspection of `wilcox.test.default` in R 4.5.3 confirms all 4 `table()` calls (`NTIES`, `NTIES.CI`) take average ranks (positive half-integers) and enter only tie-variance sums. Independent audit testing on real study data (`20` resamples each for `T1-05` and `T1-06`) confirmed bit-for-bit `identical()` output against `stats::wilcox.test`.
  - `brms::make_stancode` for `quadratic` and `piecewise` was verified character-for-character identical on the real Exp 1b dataset (`n = 690`), confirming that reusing the compiled `stanmodel` changes no prior, likelihood, or sampling setting. `stan.log` and `pilot_reuse.R` verify bit-for-bit identical draws between 1 and 4 cores (`seed = 1`) and between `update()` and direct refits, while the native anchor preserves serial execution so the R RNG state for `thresholding_prediction` ties is unchanged.
  - The SIGTERM interruption of the first `T1-07` run left `T1-07` `pending` and was resumed with the identical locked specification and `seed = 1`; no statistical fallback was taken.

## 6. Cross-checks for shared weaknesses and remaining model assumptions

### Shared weaknesses across checks

1. **Between-experiment cohort confounding (`C3`, `C4-B`, `T2-02`).** All five experiments were separate non-randomised MTurk collections on different dates (1, 9, and 23 July 2024) without released worker IDs; no check can separate response-format or stimulus-protocol effects from cohort differences or verify zero worker overlap between Exp 1a and Exp 3.
2. **Unreleased response-quality and enrolment logs (all claims, especially `C1-A`, `C1-B`).** Timing, comprehension-check attempts, attention records, and pre-submission dropout were not released, and constant base-rate responding is observationally identical to calibrated judgement; inattentive responding biases toward the null in `C1-A` and `C1-B`.
3. **Belief-to-report mapping (`C1-A`, `C1-B`, `C3`, `C4-A`, `C4-B`).** Unincentivised slider judgements (initial hidden thumb at 60 for P(RED)) are assumed to reflect latent probabilities without rounding, anchoring, or elicitation distortion.
4. **Shared per-colour benchmark in Experiment 2 (`T1-01`, `T1-02`, `T1-06`).** `T1-02` evaluates `exp2a_40` and `T1-06` evaluates `exp2b40_median` on the confounded per-colour benchmarks corrected by `T1-03`; `T1-01` likewise compares observed and simulated choices within separate 60% and 40% cells rather than on `G` and `S` directly (in Exp 2, `k >= 5` already matches the 40% cell [`BF10 = 0.13–0.21`] by reproducing maximising while overshooting the 60% cell).
5. **Shared default JZS Cauchy(0, √2/2) prior (`T1-03`, `T1-04`, `T1-08`).** Absence and presence BFs in `T1-03`, `T1-04`, and `T1-08` rely on the paper's default Cauchy scale (though `T1-03` reports the replication-prior `BF_r0 = 12,309.6` descriptively for Exp 2a `G`, confirming strong agreement across priors).
6. **Shared Gaussian equal-variance assumptions (`T1-01`, `T1-04`).** Both two-sample `ttestBF` comparisons treat bounded, skewed participant means as Gaussian with equal variances (in `T1-04`, Welch's t-test `p = 0.078` agrees with the inconclusive `BF10 = 0.564`; in `T1-01`, the integrated-expectation cross-check omits binary choice variance on the model side only, systematically inflating `integrated_bf10` relative to replicate medians).

### Assumptions remaining inside each reference model

- **`T1-01`:** Independent Bernoulli draws from reported probabilities with symmetric stopping barriers `±k`; mean-level comparison (ignoring streak-length profiles); per-colour Exp 2 scoring; equal-variance two-sample JZS t-test; cohort comparability across Exp 1a/1b and Exp 2a/2b; strict 3-MCSE gate across 18 cells without multiplicity adjustment.
- **`T1-02`:** Transportability of the Rao–Hastie designed-sequence 50/50 effect distribution (under a flat prior on `δ`) to IID 50/50 (`exp1a`) and 40%-terminal (`exp2a_40`) judgements; participant-level Gaussian t-statistic likelihood; 18-trial unweighted averaging; per-colour benchmark for `exp2a_40`.
- **`T1-03`:** Additive decomposition of per-colour deviations into common reversal component `G` and stable colour level `S` (exact by algebraic identity at participant level, assuming equal weighting of the two colours); Gaussian one-sample JZS t-test with default `r = √2/2`; 18-trial pooling across streak lengths.
- **`T1-04`:** Equal-variance Gaussian two-sample JZS t-test (`r = √2/2`) on skewed 18-trial participant means; cohort comparability and participant independence between Exp 3 and Exp 1a; unadjusted stimulus mix.
- **`T1-05`:** Common support at `streak <= 7` (dropping 1% of Exp 1a trials); equal weighting within streak length regardless of prefix composition (explored separately by `exact_sequences`, where `exp3 = -0.47 [-2.85, +1.91]`); location-shift interpretation of two-sample Wilcoxon test; same-sample descriptive half-anchor margin.
- **`T1-06`:** Order-statistic CI assumes i.i.d. participants (valid distribution-free for the population median); per-colour benchmark in Exp 2b-40; 18-trial participant means; same-sample descriptive half-pseudomedian margin.
- **`T1-07`:** Linear slopes on each side of a single locked integer knot (`x_c = 5`, derived from the quadratic vertex; sensitivity at `x_c = 4` yields an upper-arm interval including zero, `[-2.47, +5.64]`); Gaussian errors on participant × streak means (bounded in `[0, 100]`, unweighted by trial count, though unweighted trial-level CR2 agrees at `x_c = 5`); sparse upper-arm support (`183` trials at `streak >= 5`, `93` at `streak >= 6`); default `brms` priors.
- **`T1-08`:** Restricting to `streak >= 2` excludes `13` Exp 2a (`8.7%`) and `2` Exp 2b (`1.3%`) participants who lacked `streak >= 2` trials in both colours (complete-case subset); default Cauchy(0, √2/2) JZS prior; linear functional form in the auxiliary `trial_slope` CR2 model (misspecified if Exp 1b is non-monotone).

AUDIT: PASS
