# Independent Recode Notes (`xiang-2025-ps`, Role 3B)

This document records all methodological choices, alternatives, software defaults, stochastic seeds, Monte Carlo errors, convergence diagnostics, and opened inputs for the Methods-based recode of Xiang, Dorst, & Gershman (2025), *"On the Robustness and Provenance of the Gambler's Fallacy"*, *Psychological Science* 36(6), 451–464.

All methodological choices below were locked from the paper's Methods text, the three preregistrations (`intake/preregistration.pdf`), the codebooks, and standard statistical practice **before** running any analyses on the study data. No choices were altered after observing computed results.

---

## 1. Execution, Environment, and Checkpoints

- **Study root:** `/home/lukas/.cache/ai-repro-packets/xiang-2025-ps/3B`
- **Runtime restore:** `bash env/restore.sh` (restored pinned R 4.5.3 / `renv.lock` library into `env/renv/library`).
- **Entrypoint:** `bash analysis/02_recode/run.sh` (invokes `/opt/R/4.5.3/bin/Rscript --vanilla analysis/02_recode/recode.R` using only `env/renv/library`).
- **Checkpoints:** `analysis/02_recode/checkpoint_results.rds` is saved after each major computation stage (deterministic tests, one-sample Bayesian t-tests, thresholding model comparisons).
- **Output:** `results/repro_recode.json` (all 91 targets from `intake/targets.yaml`, validated for exact key match, finite numeric values, and `rubrics/result_contract.md` §2 compliance).
- **Restricted/exempted datasets:** None. Per `intake/rights.md` and `intake/claims.md`, no primary analysis dataset is restricted or exempted. All 91 targets are computable from `data/raw/IID_dat.csv` and `data/raw/RH_replication_dat.csv`. (`data/raw/RH2023_study2A.csv` is not referenced by any target in `intake/targets.yaml`.)

---

## 2. Methodological Choices, Alternatives, and Software Defaults

### 2.1 Data Scope, Exclusions, and Participant-Level Aggregation

- **Choice:** Use all rows of `data/raw/IID_dat.csv` (10,800 trials; 150 participants × 18 trials in each of `Exp1a`, `Exp1b`, `Exp2a`, `Exp2b`) and `data/raw/RH_replication_dat.csv` (2,700 trials; 150 participants × 18 trials in `Exp3`), with zero exclusions. Compute participant-level `P(repeat)` as `mean(repetition)` per `(experiment, ground_truth, subject)` on the 0–100% scale.
- **Textual basis:** Paper p. 453 ("we did not exclude any participants or observations"), p. 454 ("by averaging their predictions across trials. Point predictions ... were treated as 0% and 100%"), p. 459 ("we grouped the trials by the ground truth probability of the terminal ball color and analyzed them separately"), and all three preregistrations (`#181203`, `#183381`, `#182280`). Every participant in `Exp2a` and `Exp2b` had at least 2 trials ending in the 40% color and at least 4 trials ending in the 60% color (no missing cells).
- **Alternatives:** Scaling `P(repeat)` to `[0, 1]` instead of `[0, 100]` (all test statistics `D`, `Z`, `p`, `r`, `BF10`, and `delta` are scale-invariant; descriptive targets carry `unit: "percent"` in `targets.yaml`, requiring 0–100).

### 2.2 Sample-Size Targets (`n_*`)

- **Choice:** Compute all 8 sample-size targets (`n_total_abstract`, `n_e1_intro`, `n_e2_intro`, `n_per_exp_intro_p3`, `n_e1_method`, `n_e1_results`, `n_e2_method`, `n_e3_method`) from unique `(experiment, subject)` counts in the released CSVs (150 per experiment; 300 for Exp 1a+1b; 300 for Exp 2a+2b; 750 total).
- **Textual basis & caveat:** Separate MTurk recruitment/payment logs are not included in the public deposit (`intake/rights.md`), so `n_e1_method`, `n_e2_method`, and `n_e3_method` rely on the paper's explicit no-exclusions statement (p. 453) and stopping rule ("stop data collection once we receive 150 participants' data on our server") equating recruited/enrolled counts with completed counts in the CSVs.
- **Alternative:** Marking `n_e1_method`, `n_e2_method`, `n_e3_method` as `external_record` (`value: null`) due to absence of separate recruitment logs. Because no exclusions occurred, computing from the released CSVs is the most informative and directly supported reading.

### 2.3 Lilliefors (Kolmogorov–Smirnov) Normality Tests (`*_lillie_d`, `*_lillie_p`)

- **Choice:** `nortest::lillie.test(x)` (`nortest 1.0-4`) on the 150 participant-level `P(repeat)` values in each of the 7 cells (`e1a`, `e2a60`, `e2a40`, `e1b`, `e2b60`, `e2b40`, `e3`).
- **Software default:** Analytical p-value approximation implemented in `nortest::lillie.test` (Dallal & Wilkinson 1986 / Stephens 1974). Deterministic (`method: "closed_form"`).
- **Alternatives:** Monte Carlo simulation of the Lilliefors null distribution (e.g., `KScorrect::LcKS`) or Shapiro–Wilk test (ruled out by paper explicitly naming Lilliefors).

### 2.4 One-Sample and Two-Sample Wilcoxon Tests (`*_wsr_z`, `*_wsr_p`, `*_wsr_r`, `e3vs1a_wsr_*`)

- **Choice:**
  - Base R `stats::wilcox.test` specification: two-sided (`alternative = "two.sided"`), normal approximation with tie adjustment and continuity correction (`exact = FALSE, correct = TRUE`, which is also `stats::wilcox.test`'s automatic default for $N = 150$), and standard Wilcoxon zero-dropping (`x == mu` dropped in one-sample tests).
  - Signed `Z` computed directly from the normal-approximation numerator and tie-adjusted variance matching `stats:::wilcox.test.default` identically (cross-checked programmatically against `stats::wilcox.test(...)$p.value` to `< 1e-12` tolerance). Sign convention: negative when `P(repeat) < mu` (one-sample) or `Exp3 < Exp1a` (two-sample, `x = Exp3`, `y = Exp1a`, matching the sentence order on p. 460: "median in Experiment 3 was significantly different from the median in Experiment 1a").
  - Effect size `r`: Rosenthal's unsigned magnitude $r = |Z| / \sqrt{N}$, with $N = 150$ for one-sample tests (`length(x)`) and $N = 300$ for the two-sample test (`length(x) + length(y)`).
- **Textual basis:** The paper reports `(Z, p, r)` for one-sample Wilcoxon signed-rank tests (pp. 454, 459, 460) and the two-sample Wilcoxon test (p. 460) without defining the `Z` or `r` formula. Using base R's `stats::wilcox.test` normal approximation paired with Rosenthal's $r = |Z| / \sqrt{N}$ is standard psychology reporting practice in R.
- **Alternatives:**
  1. `correct = FALSE` (no continuity correction; alters $Z$ by $\approx 0.001$ at $N = 150$).
  2. Pratt's zero-handling method (`coin::wilcoxsign_test` default `zero.method = "Pratt"`, which retains ties with `mu` during ranking instead of dropping them as in `stats::wilcox.test`).
  3. Using $N = n_{\text{nonzero}}$ (number of non-zero differences) instead of $N = 150$ in $r = |Z| / \sqrt{N}$.
  4. Rank-biserial correlation $r_{\text{rb}}$ instead of $|Z| / \sqrt{N}$, or signed $r = Z / \sqrt{N}$.

### 2.5 Descriptive Statistics (`e2a60_mean`, `e2a60_median`, `e2a40_mean`, `e2a40_median`, `e3_pct_below40`)

- **Choice:** Sample arithmetic mean (`base::mean`), sample median (`stats::median`, R default quantile type 7), and `100 * mean(p_e3 < 40)` (strict inequality matching p. 460: "less than 40%"), all exported on the percentage scale (0–100).
- **Alternatives:** Non-strict inequality (`<= 40`) for `e3_pct_below40`; alternative quantile types for sample medians (irrelevant for even $N = 150$ where standard median averages the 75th and 76th order statistics).

### 2.6 Bayesian One-Sample t-Tests (`*_bf10`, `*_delta`, `*_delta_lo`, `*_delta_hi`)

- **Choice:**
  - `BayesFactor::ttestBF(x = x - mu, mu = 0, rscale = "medium")` (`BayesFactor 0.9.12-4.7`): two-sided JZS Cauchy prior $\delta \sim \text{Cauchy}(0, \sqrt{2}/2)$ (the universal default of both `BayesFactor` and JASP when no custom prior is stated).
  - **Important software detail:** Data are explicitly centered as `x - mu` with `mu = 0`. In `BayesFactor 0.9.12-4.7`, calling `posterior(ttestBF(x = x, mu = mu))` without pre-centering places the Cauchy prior on $\mu / \sigma$ around 0 instead of $(\mu - \mu_0) / \sigma$ around 0, producing uncentered `delta` draws around $\mu_0 / \sigma$. Pre-centering `x - mu` preserves the exact same `BF10` while yielding properly centered posterior draws for $\delta = (\mu - \mu_0) / \sigma$.
  - `bf10`: extracted via `BayesFactor::extractBF(bf_obj)$bf` (deterministic numerical quadrature; `method: "bayes_factor"`, with `mcse = abs(bf) * rel_error` and `diagnostics: {converged, rel_error}`).
  - `delta`, `delta_lo`, `delta_hi`: posterior median and equal-tailed 95% credible interval (2.5% and 97.5% quantiles) from 4 independent Gibbs chains via `BayesFactor::posterior()`, each run for 27,000 iterations with 2,000 burn-in discarded (100,000 post-warmup draws total), with fixed per-test/per-chain seeds (`MASTER_SEED + {1000..7000} + chain`). Diagnostics (`rhat`, `ess_bulk`, `ess_tail`) and MCSEs (`mcse_median`, `mcse_quantile`) computed via `posterior 1.6.1`; `divergences = 0` (Gibbs sampler).
- **Alternatives:**
  1. Different Cauchy prior scales (`rscale = "wide"` = 1, `"ultrawide"` = $\sqrt{2}$).
  2. One-sided prior (`nullInterval = c(-Inf, 0)`).
  3. Highest posterior density (HPD) 95% credible interval instead of equal-tailed quantiles.
  4. Analytical 1D numerical integration of the exact posterior density of $\delta$ instead of MCMC sampling via `BayesFactor::posterior()`.

### 2.7 Thresholding Model Comparisons (`thr1_*`, `thr2_60_*`, `thr2_40_*`)

This analysis contains the largest methodological ambiguity in the paper (pp. 454, 456, 459–460). Every sub-choice was locked from the text before running the code:

1. **Unit of thresholding (trial-level vs participant-level):**
   - **Choice:** Apply the thresholding rule to **each trial's** probability judgment in Exp 1a (50%) and Exp 2a (60% and 40%), then average across trials per participant (within ground truth condition in Exp 2a) to obtain 150 participant-level `P(repeat)` values, mirroring observed point predictions in Exp 1b / Exp 2b.
   - **Textual basis:** Paper p. 454 describes the sampling models as operating "For each trial in Experiment 1a" and introduces the thresholding model immediately afterward as converting probability judgments to point predictions "(which is effectively drawing an infinite number of samples)".
   - **Alternative:** Applying the threshold to participant-level mean `P(repeat)`.

2. **Cutoff value (`ground_truth` vs `50%`):**
   - **Choice:** Cutoff at `ground_truth` (50% in Exp 1a, 60% in Exp 2a-60%, 40% in Exp 2a-40%).
   - **Textual basis:** Paper p. 454 explicitly defines the thresholding model as "applying a cutoff at the ground truth". Moreover, p. 459 notes that "the thresholding model seemed closer to the data in the 60% condition visually (see Fig. S1) but not in the 40% condition", which qualitatively matches thresholding at `ground_truth` (60% / 40%), whereas thresholding at 50% would push the 60% condition toward ~90% (far from the data) and the 40% condition toward ~15% (close to the data).
   - **Alternative:** Cutoff at 50% in all conditions (the literal infinite-sample limit of symmetric optional stopping from $\text{Bernoulli}(p)$).

3. **Tie-breaking when `repetition == ground_truth`:**
   - **Choice:** Random binary draw `rbinom(1, 1, ground_truth / 100) * 100` (yielding genuine `{0, 100}` binary trial predictions), with a fixed primary seed (`MASTER_SEED + {8000, 9000, 10000}` where `MASTER_SEED = 20250605L`). To quantify the Monte Carlo error induced by this stochastic tie-breaking step, we additionally ran `TIE_MC_REPS = 100` independent tie-breaking seeds and combined the across-seed SD in quadrature with quadrature/MCMC error for `mcse` (recording both components in `diagnostics`).
   - **Textual basis:** Exact ties occur on 325/2,700 trials in Exp 1a (12.0%), 82/1,688 in Exp 2a-60% (4.9%), and 64/1,012 in Exp 2a-40% (6.3%). While p. 454 does not state the thresholding tie rule, p. 458 explicitly states the authors' tie-breaking convention for their other thresholded point-prediction model (representativeness model): *"If the proportion equals the ground truth, the model randomly predicts the next ball color on the basis of the ground truth."*
   - **Alternatives:**
     - Deterministic expected value at ties (`repetition == ground_truth` $\to$ `ground_truth`, or $\to$ `50`), which eliminates tie-breaking seed variance.
     - Random 50/50 tie-breaking (`rbinom(1, 1, 0.5) * 100`) instead of `ground_truth / 100` (identical in Exp 1a; differs slightly in Exp 2a).
     - Deterministic strict inequality (`>` assigning all ties to 0, or `>=` assigning all ties to 100), which breaks symmetry at 50%.

4. **Test specification (two-sample vs one-sample Bayesian t-test; direction):**
   - **Choice:** Independent two-sample Bayesian t-test `BayesFactor::ttestBF(x = obs_point, y = model_pred, rscale = "medium")` comparing the 150 observed Exp 1b / 2b participants (`x`) against the 150 thresholding-model participant scores from Exp 1a / 2a (`y`), with posterior `delta` representing `(obs - model) / sigma_pooled` (4 chains × 27,000 iterations, 2,000 burn-in).
   - **Textual basis:** Experiments 1a/1b and 2a/2b are between-subjects with distinct participants (so a paired test is not defined), and a two-sample test properly reflects sampling uncertainty in both the observed point predictions and the Exp 1a/2a probability judgments from which the thresholding predictions are derived.
   - **Alternative:** One-sample Bayesian t-test of Exp 1b/2b against the thresholding model's grand mean (treats the model prediction as a fixed constant without Exp 1a/2a sampling variance).

---

## 3. Stochastic Seeds, Monte Carlo Error, and Diagnostics Summary

- **Master seed:** `20250605L`
  - One-sample Bayesian t-tests (`e1a`, `e2a60`, `e2a40`, `e1b`, `e2b60`, `e2b40`, `e3`): chain seeds `MASTER_SEED + {1000..7000} + {1..4}`.
  - Thresholding primary tie-break seeds (`thr1`, `thr2_60`, `thr2_40`): `MASTER_SEED + {8000, 9000, 10000}`; MCMC chain seeds: `seed_primary + 100 + {1..4}`; 100-replication tie-breaking MCSE seeds: `MASTER_SEED + {80000, 90000, 100000} + {1..100}`.
- **MCMC convergence (all 10 Bayesian t-tests):**
  - Every `rhat` fell in `[0.99999, 1.00003]` (threshold `< 1.01`).
  - Every `ess_bulk` fell in `[93555, 101266]` and every `ess_tail` in `[94956, 100759]`.
  - `divergences = 0` for all fits; `converged = true` for all 40 stochastic targets; 0 warnings.
- **Monte Carlo error:**
  - For all 7 one-sample Bayesian t-tests, MCMC `mcse` on `delta` is `0.00032–0.00038` and on 95% CrI bounds is `0.00063–0.00083`; quadrature relative error on `BF10` is `<= 1.28e-03`.
  - For the 3 thresholding comparisons, MCMC `mcse` on `delta` is `0.00043–0.00047`, while across-seed tie-breaking SD (`tie_mc_reps = 100`) is the dominant source of Monte Carlo variability (`mcse_tie_delta`: `0.0198` for `thr1`, `0.0080` for `thr2_60`, `0.0144` for `thr2_40`; `tie_mc_sd` on `BF10`: `37.10` for `thr1`, `0.404` for `thr2_60`, `7.17e5` for `thr2_40`). Both components are recorded explicitly in `results/repro_recode.json`.

---

## 4. Complete List of Files and Web Pages Opened

### Files opened (all strictly within `/home/lukas/.cache/ai-repro-packets/xiang-2025-ps/3B`)

1. `/home/lukas/.cache/ai-repro-packets/xiang-2025-ps/3B/PACKET.json`
2. `/home/lukas/.cache/ai-repro-packets/xiang-2025-ps/3B/rubrics/result_contract.md`
3. `/home/lukas/.cache/ai-repro-packets/xiang-2025-ps/3B/intake/targets.yaml`
4. `/home/lukas/.cache/ai-repro-packets/xiang-2025-ps/3B/intake/claims.md`
5. `/home/lukas/.cache/ai-repro-packets/xiang-2025-ps/3B/intake/rights.md`
6. `/home/lukas/.cache/ai-repro-packets/xiang-2025-ps/3B/env/ENVIRONMENT.md`
7. `/home/lukas/.cache/ai-repro-packets/xiang-2025-ps/3B/env/restore.sh`
8. `/home/lukas/.cache/ai-repro-packets/xiang-2025-ps/3B/env/renv.lock` (read by `env/restore.sh`)
9. `/home/lukas/.cache/ai-repro-packets/xiang-2025-ps/3B/intake/codebook/rao_hastie_study2a.md`
10. `/home/lukas/.cache/ai-repro-packets/xiang-2025-ps/3B/intake/codebook/xiang_trials.md`
11. `/home/lukas/.cache/ai-repro-packets/xiang-2025-ps/3B/intake/paper.pdf`
12. `/home/lukas/.cache/ai-repro-packets/xiang-2025-ps/3B/intake/preregistration.pdf`
13. `/home/lukas/.cache/ai-repro-packets/xiang-2025-ps/3B/data/raw/IID_dat.csv`
14. `/home/lukas/.cache/ai-repro-packets/xiang-2025-ps/3B/data/raw/RH_replication_dat.csv`
15. `/home/lukas/.cache/ai-repro-packets/xiang-2025-ps/3B/results/repro_recode.json` (generated by this recode; read back for verification)

### Web pages opened

- None. (No web searches or web page fetches were performed. `env/restore.sh` restored packages via `renv` from the local cache and the Posit Package Manager CRAN snapshot URL pinned in `env/renv.lock`.)
