# Tier 1 plan: xiang-2025-ps

Xiang, Dorst & Gershman (2025), "On the Robustness and Provenance of the Gambler's Fallacy", *Psychological Science*, 36(6), 451–464.

Pages are PDF pages of `intake/paper.pdf`. SA = `statistical_analysis.R`, PF = `plot_figures.R` (line numbers of the screened copies in `dossier/code_static/Code/`). S1–S8 are the kept checks of `protocol/shortlist.md`; they become T1-01 to T1-08 in the same order. No study data were opened or run for this plan.

## Summary

Eight checks, in the shortlist's order. Four focal claims become seven after three splits along parts the paper asserts separately. Five claims have at least one core check; two (the Exp 1b and Exp 3 one-sample results) have none and will read Untested.

| Check | Shortlist | Threat | Claims | Standing | Blinding | Role |
|---|---|---|---|---|---|---|
| T1-01 | S1 | Mapping from judgement to choice tested for one rule and one random draw | C3 | `equally_defensible` | `outcome_blind` | core |
| T1-02 | S2 | Absence read from a default-prior Bayes factor | C1-A, C1-B | `equally_defensible` | `outcome_blind` | core |
| T1-03 | S3 | Per-colour benchmarks in Exp 2 mix the fallacy with a stable colour preference | C1-B, C2-B | `correction` | `prior_informed` | core |
| T1-04 | S4 | Exp 3 vs. Exp 1a rests on one unregistered p value | C4-B | `equally_defensible` | `outcome_blind` | core |
| T1-05 | S5 | Exp 3 and Exp 1a differ in the mix of streak lengths | C4-B | `equally_defensible` | `outcome_blind` | separate |
| T1-06 | S6 | Signed-rank results reported as statements about medians | C2-A, C2-B, C4-A | `equally_defensible` | `prior_informed` | separate |
| T1-07 | S7 | Quadratic term read as a U-shape | SC1 | `correction` | `prior_informed` | separate |
| T1-08 | S8 | All 18 trials averaged, half of them without a streak | C1-A, C1-B, C2-A, C2-B, C4-A | `equally_defensible` | `prior_informed` | separate |

Positions taken on the shortlist's six open disagreements (details in sections d and f):

1. **S1.** Replicated draws are scored and the integrated expectation is a cross-check. The whole sampling family is one equally defensible leg. A model counts as reconstructing an experiment only if it matches every condition of that experiment. Evidence thresholds are 3 and 10.
2. **S2.** The replication Bayes factor is run as an equally defensible core check. Exp 2a-60 is reported and stays out of the leg.
3. **S3.** Core, as a correction, for both Exp 2a and Exp 2b. This departs from the shortlist's provisional "separate"; the argument is completed below from the paper's own definition of the fallacy and from the estimand of Experiment 1.
4. **S5.** Separate. The reweighted contrast answers a narrower question than the claim the paper states.
5. **S6.** Equally defensible and declared prior-informed as a precaution, hence separate.
6. **Outlier attribution** stays without a dedicated check; T1-03 and T1-06 bear on it.

`protocol/external_candidates.md` lists no candidate: none passed the filter, and ten were routed to post-lock review, which this plan does not see. There is no `X-` ID to answer.

## (a) Claims, logic, data availability and coverage

### Claims

C1, C2 and C4 are split along statements the paper makes separately (Exp 1 Discussion, p. 8; Exp 2 Discussion, p. 10; Exp 3 Discussion, pp. 10–11). C3 is not split. All data behind every claim are released, so every claim is `open`.

| ID | Claim | Paper | Logic | Targets | Core checks |
|---|---|---|---|---|---|
| C1-A | Probability judgements about 50/50 IID sequences show no gambler's fallacy (Exp 1a) | p. 8 | Holds if participant-level P(repeat) is not below 50%, with evidence favouring no effect | `e1a_*`, `n_total_abstract`, `n_e1_intro`, `n_per_exp_intro_p3`, `n_e1_method`, `n_e1_results` | T1-02 |
| C1-B | Probability judgements about 60/40 IID sequences show no consistent gambler's fallacy (Exp 2a) | p. 10 | Holds if no reliable reduction in P(repeat) appears across the two colour cells | `e2a60_*`, `e2a40_*`, `n_e2_intro`, `n_e2_method` | T1-02, T1-03 |
| C2-A | Point predictions about 50/50 IID sequences show a gambler's fallacy (Exp 1b) | p. 8 | Holds if the proportion of repeat predictions is below 50% | `e1b_*` | none |
| C2-B | Point predictions about 60/40 IID sequences show a gambler's fallacy (Exp 2b) | pp. 9, 12 | Holds if repeat predictions are reduced after a colour has just occurred | `e2b60_*`, `e2b40_*` | T1-03 |
| C3 | Point predictions cannot be reconstructed by sampling from the probability judgements | pp. 1, 8, 10, 12 | Holds if no member of the sampling family reproduces observed point-prediction P(repeat) in every condition of an experiment | `thr1_*`, `thr2_60_*`, `thr2_40_*` | T1-01 |
| C4-A | With Rao and Hastie's designed sequences, probability judgements fall below 50% (Exp 3) | pp. 10–11 | Holds if P(repeat) in Exp 3 is below 50% | `e3_*` (one-sample), `e3_pct_below40`, `n_e3_method` | none |
| C4-B | Judgements differ between the designed and the IID sequences (Exp 3 lower than Exp 1a) | pp. 10–11 | Holds if P(repeat) is lower in Exp 3 than in Exp 1a | `e3vs1a_wsr_z`, `e3vs1a_wsr_p`, `e3vs1a_wsr_r` | T1-04 |

C1 is evaluated in the form the General Discussion gives it ("failed to observe a robust gambler's fallacy", pp. 11–12). The abstract's unqualified wording ("were not found to lead to a gambler's fallacy") is already contradicted by the paper's own Exp 2a-60 result (BF10 = 421.9, p. 9); the report says so regardless of any check.

Secondary claim carried: **SC1**, the U-shaped relation between streak length and repeat predictions in Exp 1b (p. 8, Table 1). It bears on the paper's argument that the representativeness heuristic fails "not even qualitatively" (p. 12).

**Why C2-A and C4-A have no core check.** The only shortlisted checks that bear on these two one-sample results are T1-06 (median intervals) and T1-08 (streak conditioning). Both are prior-informed and equally defensible, which the rubric keeps separate. No other threat to either result passed both screens: the registered Wilcoxon test and the added Bayesian t test agree in each case (Z = −5.56 and BF10 > 1,000 in Exp 1b; Z = −4.02 and BF10 = 273.6 in Exp 3), and both analyses were registered (#181203, #182280). Untested is not a criticism of either claim.

### What no check can test

These limits come from the release boundary in `dossier/schema_summary.md` and from the design. No dataset is restricted or exempted.

- **Response quality (C1-A, C1-B).** Timing, comprehension-check attempts, attention records and post-task comments were collected (`Exp*.html`) and are not released. A constant response at the base rate is also the calibrated answer, so no response-pattern filter separates inattention from correct belief. Inattentive responding would pull judgements toward the benchmark and favour the absence claims.
- **Belief-to-report link (C1-A, C1-B).** The slider was unincentivised and its hidden thumb started at 60 for P(RED) (`Exp1a.html`:97, `Exp2a.html`:109). Whether reported probabilities are the beliefs that drive choices cannot be tested; the authors raise this on p. 12.
- **Cohorts (C3, C4-B).** Each experiment was a separate MTurk collection on different dates (1, 9 and 23 July 2024, pp. 2–3), with no random assignment across formats or sequence types and no released worker identifiers. No participant gave both response formats. Every between-experiment contrast therefore confounds the manipulation with the cohort.
- **Mappings outside the sampling family (C3).** The authors acknowledge on p. 12 that some other mapping might work. Supplemental Fig. S1 is not in the packet.
- **Selection before saving (all claims).** Collection stopped at 150 saved records per experiment. Dropout and failed uploads leave no trace in complete panels.
- **External records.** Rao and Hastie's unknown-rate data (p. 12) and the Asparouhova et al. records (p. 2) are not released; no focal claim rests on them.
- **SC2.** No informed margin or prior exists for a quadratic slope, so the absence of curvature in Exp 3 stays untested (memos A and C).

The first four enter `unresolved_threats` for the claims named. Any entry rules out Robust.

### Coverage across the three levels

- **Level 1, data processing.** Tie handling at the threshold is inside T1-01. Unequal trial counts per colour cell are handled by T1-03's trial-level cross-check. Leverage and outlier attribution have no dedicated check; T1-03 tests the one load-bearing use of the outlier account (discounting Exp 2a-60) and T1-06 shows whether effects hold for the median participant. Response quality and selection before saving are untestable.
- **Level 2, analytical good practice.** T1-01 covers simulation adequacy and the gap between code and Methods. T1-02 covers the prior behind an absence reading. T1-04 covers the evidence standard for the one contrast without a Bayes factor. T1-06 covers the rank test against the stated median. T1-07 covers a quadratic term used as a test of shape. Multiplicity cannot flip a claim (memo B, T11) and is not checked.
- **Level 3, alignment of test and theory.** T1-01 covers the mapping family. T1-03 covers the benchmark confound in Experiment 2. T1-05 covers stimulus composition. T1-08 covers dilution of the construct by trials without a streak. Cohort confounds and the belief-to-report link are untestable.

## (b) Checks

### Common specification

**Software.** Native R; no translation (`anchor_mode: native`). R 4.5.3 with the pinned library in `env/packages.json`: BayesFactor 0.9.12-4.7, nortest 1.0-4, brms 2.22.0 with rstan 2.32.7, posterior 1.6.1, clubSandwich 0.6.0, dplyr 1.1.4, jsonlite 2.0.0, base `stats`. **No package is added by any check**, so Sol has nothing to pin.

**Data.** `IID_dat.csv` (Exp 1a, 1b, 2a, 2b), `RH_replication_dat.csv` (Exp 3) and, for T1-02 only, `RH2023_study2A.csv` (bingo generator). All 18 trials of all 150 participants per experiment; no exclusion, imputation or weighting unless a check states it. Participants are keyed by experiment and subject, because subject numbers overlap between files.

**Integrity gates (every check).** 150 participants with 18 unique trials in each Xiang experiment; point responses are 0 or 100; recorded streak equals the terminal run of the sequence; in Exp 2 each participant's implied majority colour is constant across trials. A failure blocks the affected check; nothing is repaired or dropped silently.

**The paper's pipeline.** For a participant-level vector d of deviations from the benchmark: `nortest::lillie.test(d)`; `wilcox.test(d, mu = 0, alternative = "two.sided", conf.int = TRUE)` with R defaults (`exact = NULL`, `correct = TRUE`), Z = `qnorm(p/2)`, r = |Z|/√n; `BayesFactor::ttestBF(d, mu = 0)` with the default `rscale = "medium"` (Cauchy scale √2/2 on δ); `posterior(bf, iterations = 10000)` for the median of δ and its equal-tailed 95% interval. Z from `qnorm(p/2)` is negative by construction, so direction is always taken from the Hodges–Lehmann estimate and the sample mean.

**Anchors.** Every check reruns the original calls in the same code on the same rows and compares with that rerun, never with the printed value. Adding `conf.int = TRUE` where the original omits it (SA:53, 203, 214) does not change the test; the p value must equal the original call's.

**Seeds.** `set.seed(246)` immediately before each `posterior()` call made by a check. Other seeds are given per check. Bayes factors from `ttestBF` are numerical integrals and need no seed.

**Orientation rule for Bayes-factor cells with a direction (T1-03, T1-04, T1-08).** The paper's Bayes factor is two-sided, whereas the claims are directional. The cell uses the two-sided value unless the *orientation gate* fails: BF10 ≥ 3 with the sample mean in the direction opposite to the gambler's fallacy. Fallback F1 then replaces the cell value with the one-sided Bayes factor for the gambler's-fallacy direction against the point null, `ttestBF(..., nullInterval = c(-Inf, 0))[1]`, same scale. Evidence for an effect in the opposite direction is thereby never scored as evidence for the fallacy.

**Infeasible cells and interruptions.** A cell whose gate and locked fallback both fail is recorded `infeasible` with its cause and counts as indeterminate. An interruption is `pending` and the same specification is resumed. Durations given are for scheduling only.

**Thresholds for Bayes-factor rules.** Moderate evidence is 3 and strong evidence is 10 (Jeffreys, 1961; Lee & Wagenmakers, 2013). The paper states no cutoff and reads values as low as 2.1 as support. These are prospective conventions for labelling, applied identically to anchor and alternative.

---

### T1-01 (S1). Reconstructing point predictions across the sampling family

- **Claim.** C3. Targets `thr1_*`, `thr2_60_*`, `thr2_40_*`.
- **Origin.** `memo_a`, `memo_b`, `memo_c`. Blinding: `outcome_blind`.
- **Threat.** The claim covers "sampling from the probability judgments" (pp. 1, 10, 12). The only statistical test uses one mapping, a cutoff at the ground truth (SA:77). Its ties are settled by one random draw (SA:79–80) on a seed path shared with earlier MCMC calls (SA:5, 40, 61, 69). The sampling rule itself (PF:88–102) is fixed at k = 5 and judged by eye; k = 1 is never examined. The paper calls the cutoff "effectively drawing an infinite number of samples" (p. 4), but the limit of its own rule cuts at 50%, which differs from the ground truth in Experiment 2.
- **Assumption challenged.** The value of the mapping parameter and the adequacy of a single stochastic draw.
- **Anchor.** The in-order rerun of `statistical_analysis.R`, lines 5–86 and 184–190, including both `brm` fits, because the tie draw depends on the random-number state left by every earlier call. Values: `ttestBF(observed, model)` for `thr1`, `thr2_60`, `thr2_40`. The realised tie vector is saved.
- **Sample.** Model side: the 5,400 probability trials of Exp 1a and 2a. Observed side: participant means of the point trials of Exp 1b and 2b by `(subject, ground_truth)`, as SA:43–47, 141–145, 163–167.

**Before.** x = `repetition`/100, g = `ground_truth`. Prediction = 0 if `repetition` < g, 100 if > g, and one draw from Bernoulli(g/100) × 100 if equal. Participant means by `(subject, ground_truth)`. Two-sample `ttestBF(x = observed, y = model)`, equal variance, `rscale = "medium"`.

**After.** The same pipeline with the paper's own sampling rule at each grid value, scored over replicated draws.

- *Mapping.* π_k(x) = x^k / [x^k + (1 − x)^k], the exact absorption probability of `decision_rule` with barrier k, with π_k(0) = 0 and π_k(1) = 1. For k = ∞, π(x) = 1 if x > .5, 0 if x < .5 and .5 if x = .5.
- *Grid.* k ∈ {1, 2, 5, 10, 20, ∞}, indexed j = 1..6. Three conditions: Exp 1a→1b at 50%, Exp 2a→2b at 60%, Exp 2a→2b at 40%. Eighteen specifications, one targeted multiverse.
- *Replicates.* M = 1,000. For replicate m and mapping j: `set.seed(100000 * j + m)`, then `rbinom(5400, 1, π)` × 100 over the probability rows in file order. Aggregation and the Bayes-factor call are unchanged.
- *Condition statistic.* The median BF10 over the M replicates.
- *Cell statistic.* For Experiment 1, the condition statistic at 50%. For Experiment 2, the larger of the two condition statistics (60%, 40%) at the same k. A cell value at or below 1/3 therefore means the model matches in every condition of that experiment; a value of 3 or more means it mismatches in at least one.
- *Unchanged.* Participants, aggregation, the equal-variance two-sample model, the prior scale and the comparison of binary observed choices with binary simulated choices.
- *Inseparable from the declared change.* Replication replaces a single draw. The k = ∞ cell of Experiment 1 changes nothing else relative to the anchor, and the diagnostic below isolates replication alone for Experiment 2.

**Cells in the leg.** `exp1_k1`, `exp1_k2`, `exp1_k5`, `exp1_k10`, `exp1_k20`, `exp1_kinf`, `exp2_k1`, `exp2_k2`, `exp2_k5`, `exp2_k10`, `exp2_k20`, `exp2_kinf`. The anchor entry of each cell is the rerun thresholding Bayes factor (`thr1` for Experiment 1; the larger of `thr2_60` and `thr2_40` for Experiment 2).

**Rule.** `bayes_factor`, claim `alternative` (mismatch), `claimed` = 10, `moderate` = 3, `cell_logic: all`. The leg takes the weakest cell: `does_not_hold` if any model reconstructs an experiment (cell ≤ 1/3), `holds` if every model mismatches each experiment with BF10 ≥ 10, `weakened_smaller` if the weakest mismatch is between 3 and 10, otherwise `indeterminate`. Both rerun anchors would have to exceed 10 for the paper's own evidence to count as `holds` on this scale; the printed values are 21.5 and above 1,000.

**Standing.** `equally_defensible`: k is a free parameter of the paper's own model, chosen by citation (Zhu et al., 2024), and the paper itself cites single-sample decisions (Vul et al., 2014; p. 4). **Estimand relation:** `same_estimand` (observed minus model-generated P(repeat), same scale, same test). **Role:** core.

**Reported beside the leg (no effect on the label).**
- *Tie-lottery diagnostic.* The paper's exact rule (cut at g; ties from Bernoulli(g/100)) with 1,000 tie seeds (`set.seed(700000 + m)`). Per condition: share of trials tied, median and 2.5–97.5% range of BF10, share of seeds with BF10 below 1 and below 3, and the percentile of the anchor's own draw. This gives Axis A the Monte Carlo error of `thr2_60_bf10` (printed 2.097).
- *Per-condition values* for every k, with the sign of observed minus model mean. Where observed P(repeat) lies above the model, the mismatch runs toward less reversal in choices than the mapped judgements imply; this is recorded as running against "originates at the decision stage".
- *Integrated expectation* (memo A's scoring): each trial scored at 100·π_k(x), same Bayes-factor call, per condition and k.

**Gates.**
1. *Backend, before any data.* The closed form matches a verbatim copy of `decision_rule` (10^5 draws each, `set.seed(1)`) at x ∈ {.3, .5, .6} for k ∈ {1, 2, 5} within 0.005. A failure blocks the check until the code is fixed.
2. *Simulation cross-check.* For every condition and k, the mean over replicates of the model-group mean equals the integrated-expectation group mean within 3 Monte Carlo standard errors. This route does not share the Monte Carlo approximation.
3. *Monte Carlo precision.* The 95% percentile bootstrap interval of each cell statistic (2,000 resamples of replicate indices, the two Experiment 2 conditions kept paired, `set.seed(3)`) contains none of 1/3, 3 and 10.
4. All Bayes factors finite and positive.

**Fallback F1** (trigger: gate 3 fails for a cell on the completed run). That cell is rerun with M = 10,000 (seeds continue the same streams). The value at M = 10,000 is final and its bootstrap interval is reported; if the interval still contains a threshold, the scope sentence says the cell lies within Monte Carlo error of it.

**Shared assumptions.** The check keeps the per-colour cells of Experiment 2 that T1-03 challenges, and the mean-level statistic the paper uses. A mean-level match is weaker than a match of the streak profiles in Fig. 5b. For Experiment 1 a match at one k is one constraint for one parameter; for Experiment 2 it is two constraints for one parameter. The scope sentence must say so if a cell reconstructs.

**Duration.** About 10 minutes beyond the anchor rerun; up to an hour if F1 runs.

---

### T1-02 (S2). Replication Bayes factor for the absence cells

- **Claims.** C1-A (cell `exp1a`), C1-B (cell `exp2a_40`). Targets `e1a_bf10`, `e1a_delta`(`_lo`, `_hi`), `e2a40_bf10`, `e2a40_delta`(`_lo`, `_hi`).
- **Origin.** `memo_b`; `memo_c` (Check 5, Cell A, same assumption). Blinding: `outcome_blind`; neither memo derived it from `intake/prior_knowledge.md`.
- **Threat.** Absence is read from BF10 = 0.248 and 0.148 (pp. 4, 9) under the unreported `ttestBF` default (SA:39, 137), which no registration covers. A Cauchy(0, √2/2) alternative spreads its mass over effects far larger than any the literature suggests, which favours the null when a true effect is small. The paper positions its result against Rao and Hastie (2023) (p. 8) and reanalyses their data (SA:9–15, Fig. 3).
- **Assumption challenged.** The prior on δ under the alternative.
- **Anchor.** `ttestBF(d, mu = 0)` on participant means minus the benchmark, for Exp 1a (SA:39) and Exp 2a-40 (SA:137), plus the posterior summaries.
- **Sample.** Exp 1a: 150 participant means minus 50. Exp 2a-40: participant means over trials ending in the 40% colour, minus 40 (n as in the data). Original study: `RH2023_study2A.csv`, `generator == "bingo"`, 56 participant means of `prediction_recode` minus 50 (SA:9–14).

**Before.** H0: δ = 0 against H1: δ ~ Cauchy(0, √2/2), two-sided.

**After.** H0: δ = 0 against Hr: δ distributed as the posterior from the Rao–Hastie bingo data (replication Bayes factor; Verhagen & Wagenmakers, 2014, *JEP: General*).

- t_o and n_o = 56 from the original study; p(δ | t_o) ∝ dt(t_o, 55, ncp = δ√56), from a flat prior on δ.
- t_r and n_r from each replication cell; BF_r0 = ∫ dt(t_r, n_r − 1, ncp = δ√n_r) p(δ | t_o) dδ ÷ dt(t_r, n_r − 1).
- Integration on a fixed grid, δ ∈ [−3, 3], step 1e-4, posterior normalised on the grid. The range keeps |ncp| within the range R supports for the noncentral t.
- Unchanged: participants, aggregation, benchmark, the t-statistic likelihood and the standardised scale.

**Cells.** `exp1a`, `exp2a_40`. Each stores BF_r0 as `bf10` on the alternative side and the default-prior BF10 on the anchor side.

**Rule.** `bayes_factor`, claim `null`, `claimed` = 3, `moderate` = 3, one cell per leg. `holds` if the data favour no effect over a Rao–Hastie-sized effect by 3 or more; `does_not_hold` if they favour the Rao–Hastie-sized effect by 3 or more; otherwise `indeterminate`. Both printed values (4.0 and 6.8 for the null) exceed 3 under the paper's own prior, so one threshold serves anchor and alternative.

**Standing.** `equally_defensible`: the default prior is a recognised convention and the paper's verbal reading is correct given it; the replication prior is the standard way to ask whether new data support an earlier effect or the null. **Estimand relation:** `same_estimand`. **Role:** core for both legs.

**Reported beside the leg.** Posterior mean, SD and 95% interval of δ from the Rao–Hastie data; BF_r0 for Exp 2a-60; the one-sided default-scale Bayes factor for all three cells (memo C's Cell A at r = √2/2), which isolates directionality from scale.

**Gates.**
1. The Rao–Hastie effect is in the gambler's-fallacy direction (t_o < 0). If not, no fallacy-sized alternative exists and both cells are `infeasible` (`nonidentified`).
2. Grid and `stats::integrate` (same limits, `rel.tol = 1e-10`) agree within 1% relative.
3. The posterior density at both grid ends is below 1e-8 of its maximum. A failure makes the cell `infeasible` (`failed_diagnostics`).

**Fallback F1** (trigger: gate 2 fails). Grid step 1e-5 on the same range.

**Shared assumptions.** The check keeps the 18-trial average (challenged by T1-08) and, for `exp2a_40`, the per-colour benchmark that T1-03 corrects; that cell is conditional on the paper's benchmark. Transporting a prior from a 50% generator to the 40% cell is an assumption of the check. Rao and Hastie's sequences were designed, which is the paper's own explanation of their effect; the check asks only whether IID data favour "no effect" over "the effect Rao and Hastie observed", and says nothing about smaller effects.

**Duration.** Under a minute.

---

### T1-03 (S3). The common component across the two colour cells of Experiment 2

- **Claims.** C1-B (cell `exp2a_common`), C2-B (cell `exp2b_common`). Targets `e2a60_*`, `e2a40_*`, `e2b60_*`, `e2b40_*`.
- **Origin.** `memo_a`, `memo_b`, `memo_c`, `prior_knowledge`. Blinding: `prior_informed`; two memos trace the contrast to van den Berg et al. (2026), whose alternative benchmarks identify reversal expectations after the last draw.
- **Threat.** Experiment 2 tests P(repeat) against 60 in one cell and against 40 in the other (SA:89–182, p. 9). A stable tendency toward one colour moves the two cells in opposite directions. A participant who always picks the 60% colour scores 0% in the 40% cell and 100% in the 60% cell without responding to the sequence at all. In judgements, compression toward 50% lowers the 60% cell and raises the 40% cell.
- **Assumption challenged.** That deviation from the base rate within a colour cell identifies the gambler's fallacy.
- **Anchor.** The paper's pipeline per colour cell (SA:89–182), rerun.
- **Sample.** Participants of Exp 2a and of Exp 2b with at least one trial in each colour cell. The number dropped is reported (expected 0).

**Before.** Per participant, a = mean `repetition` over trials ending in the 60% colour, minus 60; b = the same for the 40% colour, minus 40. Each is tested against 0 separately.

**After.** G = (a + b)/2, tested against 0 with the paper's pipeline, separately for Exp 2a and Exp 2b. S = (a − b)/2 is tested the same way and reported. Unchanged: trials, participant aggregation within cell, the pipeline and its prior. The two colours are weighted equally, which the exact cancellation requires.

**Why this is a correction.** Write p_maj for a participant's response in favour of the 60% colour. Then a = p_maj(after the 60% colour) − 60 and b = 60 − p_maj(after the 40% colour), so

- 2G = p_maj(after 60% colour) − p_maj(after 40% colour), and
- S = mean of the two p_maj values − 60.

These are identities, with no modelling assumption. G is half the effect of the last colour drawn on the response in favour of that colour; because sequences are IID, the last colour is randomised within participant. S is the participant's overall level of support for the majority colour relative to 60. The paper defines the fallacy as the belief that an event "is less likely to occur if it has occurred recently" (p. 1), which is G < 0. Each registered test examines G + S or G − S and therefore rejects for a participant with no dependence on the sequence whenever S ≠ 0. The paper's own objective model, which has no fallacy by construction, predicts P(repeat) near 12% in the 40% cell (Fig. 5b). The paper also treats conservatism as distinct from the fallacy (p. 12). The inference from "inconsistent across cells" to "not robust" (pp. 9–10) fails for the same reason: opposite deviations are what S alone produces.

**Why the estimand is the same.** In Experiment 1 the paper pools both terminal colours into one P(repeat), in which any colour preference cancels because the terminal colour is random. C1 and C2 are stated as one phenomenon across Experiments 1 and 2 (p. 10: Experiment 2 "demonstrated the robustness of our findings in Experiments 1a and 1b"). G is the Experiment 2 quantity with that property, on the same 0–100 scale, in the same participants; the per-colour deviations are not. The mapping to the registered statistics is exact: G is their mean.

**Cells and rules.**
- `exp2a_common` (C1-B): `bayes_factor`, claim `null`, `claimed` = 3, `moderate` = 3. `does_not_hold` if G is reliably negative (BF10 ≥ 3 in the fallacy direction).
- `exp2b_common` (C2-B): `bayes_factor`, claim `alternative`, `claimed` = 10, `moderate` = 3.
- Anchor entry: the rerun BF10 of the 40% cell, the cell each claim leans on (absence in 2a, presence in 2b), with the 60% cell stored beside it.

**Standing.** `correction` for both legs (argument above). **Estimand relation:** `same_estimand`. **Role:** core. The scope sentences of C1-B and C2-B disclose that this check is not outcome-blind to prior published results.

**Reported beside the legs.** The Wilcoxon and Lilliefors results for G; the full pipeline for S (compression if negative in 2a, maximising if positive in 2b); for G in Exp 2a, the replication Bayes factor of T1-02; and a trial-level cross-check for unequal cell sizes: `lm(Y_maj ~ I(ground_truth == 60) + factor(subject))`, with Y_maj = `repetition` in the 60% cell and 100 − `repetition` in the 40% cell, CR2 standard errors clustered by subject and Satterthwaite degrees of freedom (`clubSandwich`), coefficient and interval divided by 2.

**Gates.**
1. The per-cell means of a and b reproduce the rerun anchor means (`e2a60_mean`, `e2a40_mean` objects); otherwise the join is wrong and the check is blocked.
2. Orientation gate (common specification).
3. The trial-level estimate has the same sign as mean G; a disagreement is reported with both values and does not change the route.

**Fallback F1.** One-sided Bayes factor, triggered by the orientation gate.

**Shared assumptions.** The check keeps the default prior that T1-02 challenges; a `holds` for C1-B is evidence for absence under that prior only, and the replication-prior value is reported beside it. It keeps the 18-trial pooling that T1-08 challenges.

**Duration.** Under a minute.

---

### T1-04 (S4). Exp 3 vs. Exp 1a under the paper's own Bayesian test

- **Claim.** C4-B (cell `exp3_vs_exp1a`). Targets `e3vs1a_wsr_z`, `e3vs1a_wsr_p`, `e3vs1a_wsr_r`.
- **Origin.** `memo_b`. Blinding: `outcome_blind`.
- **Threat.** The contrast rests on one two-sample Wilcoxon p = .025 (SA:214–218, p. 10). It is absent from registration #182280 and is the only inferential contrast reported without the Bayes factor the authors added "so that we could evaluate the evidence" (p. 4). It carries "clearly sensitive" (p. 11).
- **Assumption challenged.** That a p value of this size is clear evidence of a difference.
- **Anchor.** `wilcox.test(Exp 3 means, Exp 1a means, alternative = "two.sided")` with Z and r as SA:217–218.
- **Sample.** 150 participant means per experiment (`rh_replication$repetition`, `dat_prob_50$repetition`).

**Before.** Two-sample Wilcoxon rank-sum test, two-sided.

**After.** `ttestBF(x = Exp 3 means, y = Exp 1a means, paired = FALSE, rscale = "medium")`, the equal-variance two-sample model the paper uses at SA:85; `posterior(iterations = 10000)` for δ. Unchanged: samples, aggregation, the paper's default prior.

**Rule.** `bayes_factor`, claim `alternative` (Exp 3 lower), `claimed` = 3, `moderate` = 3. The paper printed no Bayes factor here; "clearly" is read as at least moderate evidence. A threshold of 10 would make `holds` unreachable for any contrast with p near .025 at these sample sizes, so 3 is used.

**Anchor entry on the Bayes-factor scale.** The original specification has no Bayes factor. The anchor block stores Z, p and r, and stores as `bf10` the largest Bayes factor a p value can correspond to, 1/(−e·p·ln p) (Sellke, Bayarri & Berger, 2001, *The American Statistician*), labelled as a bound. The label uses only the alternative.

**Standing.** `equally_defensible`: applying the paper's own evidence standard to the one contrast where it was omitted is a reporting choice. **Estimand relation:** `same_estimand`; the paper pairs the rank test and the Bayesian t test on every other contrast as two views of one location difference. **Role:** core.

**Reported beside the leg.** δ with its 95% interval, the difference in means and a Welch t test.

**Gates.** Finite Bayes factor with reported proportional error at most 1%; orientation gate. **Fallback F1:** one-sided Bayes factor, triggered by the orientation gate.

**Shared assumptions.** The check keeps the unadjusted contrast that T1-05 examines. The cohort and date difference is untestable under either.

**Duration.** Under a minute.

---

### T1-05 (S5). Exp 3 vs. Exp 1a with the mix of streak lengths held fixed

- **Claim.** C4-B (cell `reweighted`). Targets `e3vs1a_wsr_*`.
- **Origin.** `memo_c`; `memo_b` (T15); `memo_a` (scan items 6, 15). Blinding: `outcome_blind`.
- **Threat.** Exp 3 has 12 of 18 trials at streak 1 against about 9 under IID sequences, about twice the share of streaks 4–7, and no streak 8 (p. 10; `Exp3.html`:42–72). A difference between 18-trial means can arise from the mix alone, with identical judgements per sequence.
- **Assumption challenged.** That the difference in means reflects a different response to the same stimuli.
- **Anchor.** `wilcox.test(x = Exp 1a means, y = Exp 3 means, conf.int = TRUE)`: the original test with the groups ordered so that the Hodges–Lehmann shift is Exp 1a minus Exp 3 (positive = Exp 3 lower). Its p must equal the original call's.
- **Sample.** Exp 1a trials with streak ≤ 7 (the common support; about 99% of trials) and all Exp 3 trials.

**Before.** Each participant's unweighted mean over 18 trials.

**After.**
- w_s = share of Exp 1a trials at streak s among Exp 1a trials with streak ≤ 7, s = 1..7.
- For each Exp 3 participant: the weighted sum over s of w_s times that participant's mean at streak s (12 trials at s = 1; one each at s = 2..7, by design).
- For each Exp 1a participant: the mean over their trials with streak ≤ 7.
- The same `wilcox.test(..., conf.int = TRUE)`; estimate and 95% interval of the shift.
- Inseparable co-change: Exp 1a loses its streak-8 trials. A bridging value (anchor recomputed on streak ≤ 7) is reported.

**Rule.** `directional`, direction `positive`, margin `observed_benchmark` with fraction 0.5: half the rerun unadjusted shift. This is a same-sample descriptive benchmark and supports only the sentence "below (or at least) half the unadjusted difference in this sample". The cell carries `benchmark_difference_ci`: the 95% percentile interval of (reweighted shift − 0.5 × unadjusted shift) from 10,000 bootstrap resamples of participants within experiment (`set.seed(505)`), with weights recomputed in each resample and both shifts taken from `wilcox.test(...)$estimate`.

**Standing.** `equally_defensible`. **Estimand relation:** `changed_estimand` (different weighting). **Role:** separate. The paper's claim is that the designed sequences produce lower judgements than IID sequences and that the earlier effect "likely resulted from nonrandomness in the sequences" (p. 11). The mix of streak lengths is part of that nonrandomness, so the unadjusted contrast is the stated estimand and the reweighted one isolates a mechanism: whether judgements differ for the same stimuli.

**Reported beside the leg.**
- *Trial-level adjustment:* `lm(repetition ~ exp3 + factor(streak) + I(M − 4))` on streak ≤ 7, M = number of balls of the terminal colour; CR2 by experiment × subject, Satterthwaite degrees of freedom.
- *Exact sequences:* Exp 1a trials restricted to the 46 strings used in Exp 3; `lm(repetition ~ exp3 + factor(sequence))`, CR2. Run only if at least 80 Exp 1a participants and 35 strings overlap; otherwise recorded as not run for lack of overlap. This cell also absorbs terminal-colour balance (memo B, T3).
- *Trial order:* the trial-level model plus `trial_c + exp3:trial_c`, `trial_c = trial − 9.5`. Locked reading: a negative interaction with a 95% interval excluding zero means the gap grows with exposure; a gap present from the start with no interaction points away from learning within the task.

**Gates.** 300 distinct participant clusters; every Exp 3 participant has the designed allocation (12, 1, 1, 1, 1, 1, 1); the anchor p equals the original call's. No fallback: all steps are deterministic except the bootstrap.

**Duration.** A few minutes for the bootstrap.

---

### T1-06 (S6). Distribution-free intervals for the medians the paper names

- **Claims.** C2-A (cell `exp1b_median`), C2-B (cell `exp2b40_median`), C4-A (cell `exp3_median`). Exp 2b-60 is reported only. Targets: the `_wsr_*` families of `e1b`, `e2b40`, `e2b60`, `e3`.
- **Origin.** `memo_a`, `prior_knowledge`. Blinding: `prior_informed`, as a precaution. Memo A derived the check from the paper's wording and declared it outcome-blind. A commentary listed in `intake/prior_knowledge.md` (Banki & Simonsohn, 2026) argues from the shares of participants above and below the benchmark, and an order-statistic interval is the inversion of the sign test on those shares. Independence from that commentary cannot be shown from the packet, so the stricter status applies.
- **Threat.** The paper reports each signed-rank result as a statement that "the median was significantly different" (pp. 4, 9, 10). The signed-rank test concerns the centre of symmetry (pseudomedian) and depends on magnitudes as well as signs; with skew, discrete responses and a point mass at the benchmark the two can differ. The paper itself uses the gap between mean and median to discount effects (p. 9).
- **Assumption challenged.** That the signed-rank result describes the median participant.
- **Anchor.** `wilcox.test(M, mu = g, conf.int = TRUE)` on participant means M: the pseudomedian estimate and its 95% interval, expressed as g minus the value (positive = below the benchmark).
- **Sample.** 150 participant means in Exp 1b and Exp 3; participant means over trials ending in the 40% colour (and, descriptively, the 60% colour) in Exp 2b.

**Before.** Signed-rank location estimate and interval.

**After.** Sample median and the order-statistic interval [M_(k), M_(n+1−k)], with k the largest integer ≥ 1 such that `pbinom(k − 1, n, 0.5)` ≤ .025; expressed as g minus the value. Coincident endpoints from ties are valid. Unchanged: participant means, benchmark, no exclusions.

**Rule.** `directional`, direction `positive`, margin `observed_benchmark` with fraction 0.5: half the rerun pseudomedian deviation, a same-sample descriptive benchmark. `benchmark_difference_ci`: 95% percentile interval of (median deviation − 0.5 × pseudomedian deviation) from 10,000 bootstrap resamples of participants (`set.seed(606)`), the pseudomedian from `wilcox.test(...)$estimate` in each resample. One cell per leg.

**Standing.** `equally_defensible`: the focal claims are claims about location, for which a signed-rank test is standard; the median interval tests the paper's literal wording. **Estimand relation:** `same_estimand` (the paper names the median). **Role:** separate, as the rubric requires for a prior-informed equally defensible check.

**Gates.** The order-statistic interval attains at least 95% coverage (k exists); the anchor p equals the original call's; `wilcox.test` returns finite limits. No fallback.

**Shared assumptions.** The Exp 2b-40 cell keeps the per-colour benchmark that T1-03 corrects.

**Duration.** A few minutes for the bootstrap.

---

### T1-07 (S7). Two-lines test of the U-shape in Experiment 1b

- **Claim.** SC1 (cell `two_lines`). Table 1: quadratic term 1.58 [0.82, 2.32].
- **Origin.** `memo_b`, `prior_knowledge`. Blinding: `prior_informed`; the I4R report (van den Berg et al., 2026) describes reversal expectations increasing with streak length, which raised the priority of this check. Memo A (scan item 10) and memo C (scan item 8) raise the same threat.
- **Threat.** A positive quadratic coefficient is also produced by convex monotone relations and does not establish a U (Simonsohn, 2018, *AMPPS*; Lind & Mehlum, 2010, *Oxford Bulletin of Economics and Statistics*). The upper arm rests on about 3% of trials, entered as cells of a single trial (SA:64–68).
- **Assumption challenged.** That the sign of the quadratic term tests the shape.
- **Anchor.** SA:64–72: `brm(repetition ~ 1 + I(streak^2) + streak + (1 + I(streak^2) + streak | subject), data = dat_point_50_streak, iter = 4000, seed = 1)`, brms defaults (Gaussian likelihood, 4 chains, 2,000 warmup, default priors).
- **Sample.** Exp 1b participant × streak means, as the anchor.

**Before.** Quadratic in streak.

**After.** `brm(repetition ~ 1 + xlow + xhigh + high + (1 + xlow + xhigh | subject), same data, iter = 4000, seed = 1, same defaults)`, with xlow = (streak − x_c)·1[streak < x_c], xhigh = (streak − x_c)·1[streak ≥ x_c], high = 1[streak ≥ x_c]. Unchanged: aggregation, likelihood, software, priors, random-effects logic.

**Breakpoint, locked now.** x_c = `floor(v + 0.5)`, clamped to [2, 7], where v = −b_streak/(2·b_streak²) from the posterior means of the anchor refit. If the refit's quadratic mean is not positive, x_c = 5, the vertex of the printed estimates (15.85/(2 × 1.58)). Simonsohn's procedure sets the breakpoint from a flexible fit; with eight discrete streak lengths the anchor's own vertex is used, and x_c ± 1 are reported to show sensitivity.

**Rule.** `judgement`, applied mechanically to the locked breakpoint only:
- `holds` if the 95% equal-tailed interval of the xlow slope lies wholly below 0 and that of the xhigh slope lies wholly above 0;
- `does_not_hold` if the upper limit of the xhigh slope's interval is below 0 (reversal predictions keep increasing with streak length);
- `indeterminate` otherwise, including an upper-arm interval that contains 0.

It is not executable under the contract because a directional rule needs a positive fixed margin or an anchor estimate on the same scale; a shape claim is tested by sign alone, and the anchor is a quadratic coefficient with no slope counterpart.

**Standing.** `correction`: the quadratic coefficient is an invalid test of a U-shaped relation (Simonsohn, 2018; Lind & Mehlum, 2010). The mixed quadratic model itself is registered (#181203, item 8); the inference from it is the defect. **Estimand relation:** `diagnostic`. **Role:** separate (secondary claim).

**Reported beside the leg.** The same model at x_c − 1 and x_c + 1; and the two-lines formula at trial level (2,700 trials), OLS with CR2 standard errors by subject and Satterthwaite degrees of freedom.

**Gates.** R-hat ≤ 1.01, bulk and tail ESS ≥ 400, zero divergences, for the alternative fit. The anchor's diagnostics are recorded as they come; the breakpoint is taken from it regardless.

**Fallback F1** (trigger: a gate fails on the completed alternative fit). Refit with `control = list(adapt_delta = 0.99)`, `iter = 8000`, same seed. If F1 also fails, the cell is `infeasible` (`failed_diagnostics`).

**Duration.** 15–30 minutes.

---

### T1-08 (S8). Gambler's fallacy conditional on a streak

- **Claims.** C1-A (`exp1a_streak2plus`), C1-B (`exp2a_streak2plus`), C2-A (`exp1b_streak2plus`), C2-B (`exp2b_streak2plus`), C4-A (`exp3_streak2plus`).
- **Origin.** `memo_c`, `prior_knowledge`. Blinding: `prior_informed`; van den Berg et al. (2026) and Choi and DeKay (2026) report reversal expectations that increase with streak length.
- **Threat.** The paper defines the fallacy as expecting a reversal after a recent run (p. 1), but every focal test averages all 18 trials. About half of IID trials and two thirds of Exp 3 trials end in a streak of 1, which follows a reversal. The script has streak models only for Exp 1b and Exp 3 (SA:64–72, 221–227; confirmed against the screened script), so Exp 1a and Exp 2a have none.
- **Assumption challenged.** That the 18-trial average measures the response to a streak.
- **Anchor.** The paper's pipeline on all 18 trials, per experiment (per colour cell in Experiment 2).
- **Sample.** Trials with streak ≥ 2. In Experiment 2, participants with at least one such trial in each colour cell; about 4% are expected to lack one in the 40% cell, and the number dropped is reported.

**Before.** Participant mean over all trials, minus the benchmark.

**After.** The paper's pipeline on the participant mean over trials with streak ≥ 2, minus the benchmark. In Experiment 2 the quantity is G of T1-03 computed on those trials, so that a colour preference still cancels. For Experiment 2 this is two changes relative to the paper; T1-03's all-trial G is stored beside the anchor so that the restriction is isolated.

**Rules.** `bayes_factor`, one cell per leg. C1-A and C1-B: claim `null`, `claimed` = 3, `moderate` = 3. C2-A, C2-B and C4-A: claim `alternative`, `claimed` = 10, `moderate` = 3.

**Standing.** `equally_defensible`: the all-trial average is registered, and the streak restriction is a different operationalisation with a construct argument behind it. **Estimand relation:** `changed_estimand` (subset of trials). **Role:** separate, which that combination with prior-informed status requires. The labels are reported beside the claims and are never called a contradiction.

**Reported beside the legs.** The linear slope of deviation on streak length, per experiment: `lm(I(repetition − ground_truth) ~ streak + factor(subject × terminal colour))`, CR2 by subject, Satterthwaite degrees of freedom. The fixed effects remove any stable colour preference within participant. Locked reading: a negative slope with a 95% interval excluding zero means P(repeat) falls as the streak lengthens. In Exp 1b a linear slope is misspecified if the U of SC1 is real; T1-07 covers the shape.

**Gates.** Orientation gate; at most 10% of participants dropped in any Experiment 2 cell, otherwise the cell is `infeasible` (`insufficient_data`). **Fallback F1:** one-sided Bayes factor, triggered by the orientation gate.

**Shared assumptions.** The absence readings keep the default prior that T1-02 challenges.

**Duration.** Under a minute.

## (c) How labels aggregate

Cell labels follow `rubrics/verdict_calibration.md`; each leg takes the weakest cell its logic needs; only core legs count toward a claim.

| Claim | Core legs | What each outcome gives |
|---|---|---|
| C1-A | T1-02 (equally defensible) | `does_not_hold` → Fragile; `indeterminate` → Indeterminate; `holds` → Qualified, because unresolved threats remain |
| C1-B | T1-02 (equally defensible), T1-03 (correction, prior-informed) | T1-03 `does_not_hold` → Not supported; else T1-02 `does_not_hold` → Fragile; T1-03 `indeterminate` → Indeterminate; otherwise Qualified |
| C2-A | none | Untested |
| C2-B | T1-03 (correction, prior-informed) | `does_not_hold` → Not supported; `indeterminate` → Indeterminate; `weakened_smaller` → Qualified; `holds` → Robust to this one threat |
| C3 | T1-01 (equally defensible) | `does_not_hold` → Fragile; `indeterminate` → Indeterminate; otherwise Qualified, because unresolved threats remain |
| C4-A | none | Untested |
| C4-B | T1-04 (equally defensible) | `does_not_hold` → Fragile; `indeterminate` → Indeterminate; `holds` → Qualified, because the cohort confound is unresolved |

Separate legs (T1-05, T1-06, T1-07, T1-08) are reported beside the claims with their own labels and never change a claim label. Scope sentences for C1-B and C2-B carry the disclosure that T1-03 is a prior-informed correction. The reports for C1-A and C1-B together answer the paper's combined statement about Experiments 1a and 2a; the same holds for C2 and C4.

## (d) Contested choices

Positions rest on method and design and are provisional until Step 4B.

| ID | Original choice | Alternative | Claims | Provisional position | What would change it |
|---|---|---|---|---|---|
| B1 | Sampling rule fixed at k = 5 and compared by eye; one cutoff model tested | Locked grid of k with one test for all | C3 | Equally defensible | Inferior if the cited source for the rule treats k as a parameter to be estimated; Original preferred if the supplement quantifies the k variants |
| B2 | Cutoff at the ground truth, described as the infinite-sample limit | Cutoff at 50%, the actual limit | C3 | Error (for Experiment 2; the two coincide in Experiment 1) | Equally defensible if the supplement defines the thresholding model independently of the sampling rule |
| B3 | Ties settled by one draw on a shared seed path, with no Monte Carlo error | Replicated draws or the exact expectation | C3 | Inferior | Equally defensible if the supplement reports the variability across tie draws |
| B4 | Absence read from a default-prior Bayes factor, prior unreported | Prior informed by the effect the paper positions itself against | C1-A, C1-B | Equally defensible | Original preferred if the Rao–Hastie effect is held not to transport to IID sequences on design grounds, leaving no informed alternative |
| B5 | Separate tests against 60 and 40 in Experiment 2 | Within-participant mean of the two deviations | C1-B, C2-B | Inferior | Equally defensible if C1-B and C2-B are read as claims about calibration to the stated rate and not about dependence on the recent outcome |
| B6 | Exp 3 vs. Exp 1a evaluated by a p value alone | The paper's own Bayesian t test | C4-B | Equally defensible | Inferior if the contrast had been registered with a Bayesian criterion |
| B7 | Comparison of 18-trial means across different stimulus mixes | Contrast with the mix held fixed | C4-B | Equally defensible | Inferior if C4-B is read as a claim that participants changed how they respond to a given sequence |
| B8 | Signed-rank results reported as statements about the median | Order-statistic interval for the median | C2-A, C2-B, C4-A | Equally defensible | Inferior if the focal claims are read literally as claims about the median |
| B9 | U-shape inferred from a positive quadratic term | Two-lines test | SC1 | Inferior | Equally defensible if a flexible fit is shown to be uninformative with eight discrete streak lengths |
| B10 | All 18 trials averaged, including streak 1 | Trials ending in a streak of at least 2 | C1-A, C1-B, C2-A, C2-B, C4-A | Equally defensible | Inferior if the registered construct is held to require a run before the prediction |

## (e) Considered, not run

**External candidates.** None reached this step: `protocol/external_candidates.md` reports that no candidate passed the filter and that ten were routed to post-lock review. Nothing was adopted, covered, or cut.

**Cut by the shortlist.**
- *A2, contribution of eight-rare-ball trials (SC6).* Design arithmetic fixes the outcome: about 2,700 × 0.4^8 ≈ 1.8 such trials are expected, which bounds their contribution far below half the Exp 2b-40 deficit. The bound is stated under SC6 in the report without a run.
- *A3, leverage of extreme reports.* A stress test cannot alter a label, and ordering participants by outcome makes each count a worst-case bound. The load-bearing use of the outlier account is tested by T1-03.
- *C5 Cell B, equivalence at d = −0.20.* Cohen's benchmark is generic and not justified for this construct and scale.

**Variants folded into a kept check or dropped at this step.**
- *C5 Cell A at r = 0.35 and 0.20.* Superseded by T1-02, which takes the alternative from external data; r = 0.35 was set partly from this paper's own estimates.
- *Small-telescopes margin (memo B).* Same assumption as T1-02; one equally defensible check per assumption.
- *C1's colour-balanced cells for Exp 1a and 1b.* The terminal colour is random in 50/50 sequences, so a colour bias cancels in expectation.
- *A5's two-sample median cell.* A union-bound interval has little power on a p = .025 contrast; the test choice for that contrast is T1-04.
- *C2's Cell B (streak ≥ 2 against streak 1) and its "half the Exp 3 slope" margin.* A third variant of the same choice, with a comparator that is itself a post-reversal state; a same-sample benchmark.
- *C3's model-versus-observed comparison of G.* Outside the three components the shortlist carried into S1.
- *Per-condition leg for C3 (memo C).* Reported per condition; the leg uses the experiment-level logic (section f).

**Not proposed, with reason.**
- *Pratt zero handling; share above and below the benchmark.* The first cannot flip Z = −5.56 or −7.57; the second is prior-informed and overlaps T1-06.
- *Response-quality filter.* Constant responding at the base rate is the calibrated answer, and timing and attention records are unreleased.
- *Multiplicity across cells; SC4's normality test on trial rows.* Neither can flip a claim.
- *SC2, absence of curvature in Exp 3.* No informed margin or prior.

## (f) Dissent

1. **T1-03: correction and core, against two memos and the shortlist's provisional position.** Memo A classed the contrast as equally defensible with a changed estimand ("the registration measures calibration; the contrast measures sensitivity to the final colour"). Memo B classed it as a diagnostic because the per-colour tests are registered. Memo C argued correction, same estimand, core. *Resolution:* core as a correction. Registration does not make a test valid for a claim, and the claims concern the gambler's fallacy, which the paper defines as dependence on a recent outcome; the identity in section (b) shows the registered statistics do not isolate it and G does. The shortlist anticipated this for Exp 2b; the identity is the same for Exp 2a. *Residual disagreement:* a reader who holds that C1-B and C2-B are claims about calibration to the stated base rate will class this check as changed-estimand and separate. C2-B would then read Untested and C1-B would rest on T1-02 alone. Rubric 1 also warns against inventing a model to repair a construct mismatch; G is a contrast of the recorded responses and fits no model.
2. **T1-01: standing, scored quantity, logic and threshold.** Memo C argued that the 50% cutoff is a correction and that the leg should take the weakest of the three conditions, with finite k as diagnostics. Memo A scored the integrated expectation and required BF10 ≥ 10. Memo B used a family rule at 3. *Resolution:* one equally defensible leg over the family. The cutoff at the ground truth is mislabelled (choice B2) but is still a coherent candidate mapping, so replacing it is not by itself a correction of the claim. Replicated draws are scored because integrated expectations remove binary-choice noise from one group only, which alters the equal-variance test; the expectation is the cross-check. The experiment-level logic follows the claim (a model that fails in one condition has not reconstructed the predictions); the paper's stronger statement that the cutoff model fails "in either condition" is visible in the per-condition values. Both 3 and 10 are in the rule.
3. **T1-02: whether any absence test is defensible.** Memo A held that no defended prior exists and proposed no test. *Resolution:* run it. The paper frames its result against Rao and Hastie and reanalyses their data, and the replication Bayes factor is a published method for that question. Memo C wanted Exp 2a-60 in the leg; it is reported instead, because its anchor already fails an unqualified absence claim and would fix the label whatever the prior.
4. **T1-05: memo C argued correction and core.** *Resolution:* separate, changed estimand. Holding the stimulus fixed is needed to show that participants respond differently to the same sequence, but the stated claim is satisfied by a difference that arises through the mix.
5. **T1-06: memo A argued correction and outcome-blind.** *Resolution:* equally defensible and prior-informed, hence separate. This leaves C2-A and C4-A without a core check.
6. **Outlier attribution.** After the A3 cut, no check quantifies how concentrated the effects are in a few participants (memo A item 3; memo C item 3). T1-03 and T1-06 bear on it. The paper's statements that effects were "driven by a small percentage" of participants (pp. 9, 10) are not tested as such.
