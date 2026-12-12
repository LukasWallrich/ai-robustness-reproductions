# Tier 1 plan: arechar-2023-nhb (Step 2B)

Arechar et al. (2023), *Nature Human Behaviour* 7, 1502–1513. Pages are PDF pages of `intake/paper.pdf`; "S" pages are PDF pages of `intake/supplement.pdf`. Do-file line numbers refer to `dossier/code_static/230412 CR.do`.

The plan has eight checks: four core and four separate. It follows `protocol/shortlist.md` (S1–S8 become T1-01 to T1-08). No study data were opened or run in writing it. `protocol/checks.json` repeats what code must read and passes `scripts/claim_rules.py`.

## Decisions to review

These choices shape the labels and were made in this step. None blocks the lock.

1. **Claims are split into nine focal sub-claims.** C1 and C2 are each split into the pooled association and the country qualifier, because the paper asserts both (the pooled association on p. 8 without a qualifier, "in every country" on pp. 1 and 3). C2 is also split by measure, because democracy and individual responsibility have opposite directions and different qualifiers ("all", "most"). C3 is split into Prompt and Tips. The split keeps a strict reading of "in every country" from relabelling a pooled association.
2. **For C3, the shared-headline check carries a second labelled cell that applies it on top of the delta-method variance.** T1-01 and T1-02 each correct one defect in the same pooled variance. A claim that passed each alone but not both would be mislabelled, so the combined cell counts.
3. **"Most countries" is labelled with a Bonferroni partial-conjunction test, not memo C's Simes version.** The Bonferroni form can be executed by the cell logic ("at least 9 of 16 cells hold") and is valid under any dependence. It is slightly less powerful. The Simes p-value is reported beside it.
4. **A country whose interval includes zero reads `indeterminate`, not `weakened_uncertain`, in T1-03 and T1-04.** The executable rule compares the width of the country interval with the anchor's, and the anchor has no comparable interval. Where such a leg is a sub-claim's only core leg (C1-B, C2-C, C2-D, C4), the claim then reads Indeterminate where memo C's hand-written mapping would have given Qualified. Section (c) states how to read this.
5. **The "almost all countries" statement for 15 ratings gets counts and no label.** The paper gives no count and the three memos proposed three different ones.
6. **No external candidate becomes a new check.** X-05 and X-09 match checks the memos already proposed; the rest are limits or are cut (section (e)).
7. **T1-07 uses a judgement rule.** Its cells are on the raw scale and the anchor is on the relative scale, so the engine's anchor-based benchmark has no common scale. The rule text is mechanical.
8. **Two unlabelled additions.** T1-01 reports a headline bootstrap as a cross-check that does not share the sandwich approximation. T1-08 locks a rule for reading the direction of the belief item's coding and a fallback for countries with too few non-believers.

## (a) Claims, logic, data availability and coverage

### Claims

All data behind the focal claims are in the single public file `data/raw/CR.csv` (54,757 rows). No dataset is restricted or exempted (`dossier/schema_summary.md`), so every focal sub-claim has availability `open`.

| ID | Claim | Logic | Core checks |
|---|---|---|---|
| C1-A | Averaged over 16 countries, analytic cognitive style (preference for analytic thinking; CRT) and accuracy motivations (importance of accuracy; evidence over party cues) go with better truth discernment (p. 8; statistics on pp. 3–4) | All four pooled veracity × measure interactions positive, 95% interval above zero | T1-01 |
| C1-B | Those four associations hold in every country (pp. 1, 3) | Positive in each of 16 countries, all four measures | T1-03 |
| C2-A | Averaged over countries, valuing democracy goes with better truth discernment (p. 1) | Pooled interaction positive, interval above zero | T1-01 |
| C2-B | Averaged over countries, favouring individual responsibility goes with worse truth discernment (p. 1) | Pooled interaction negative, interval below zero | T1-01 |
| C2-C | The democracy association holds in all countries (p. 4) | Positive in each of 16 countries | T1-03 |
| C2-D | The individual-responsibility association holds in most countries (p. 1) | Negative in at least 9 of 16 countries | T1-03 |
| C3-A | The accuracy prompt raises sharing discernment relative to the Sharing condition (pp. 1, 5) | Pooled relative effect positive, interval above zero | T1-01, T1-02 |
| C3-B | The digital literacy tips raise sharing discernment relative to the Sharing condition (pp. 1, 5) | Pooled relative effect positive, interval above zero | T1-01, T1-02 |
| C4 | Small crowds separate true from false headlines with high accuracy in all countries: AUC above 0.80 with 10 ratings in all 16, above 0.90 with 15 ratings in almost all (pp. 1, 8) | Expected AUC at 10 ratings above 0.80 in all 16 countries; the 15-rating part is reported as counts | T1-04 |

The qualifier sub-claims (C1-B, C2-C, C2-D) have no printed per-country values; the paper shows them only as dots in Fig. 3 and Supplementary Fig. S5a. Their `statistic_ids` name the pooled coefficients of the same models.

Secondary claims with a separate check: **SC2** (the Prompt works through attention to accuracy; p. 5, Fig. 5b–c) and **SC3** (belief in God goes with worse discernment in most countries; p. 4).

The paper's decision criterion is the two-sided meta-analytic z test, with .05 explicit only in Supplementary Table S7. No margin, smallest effect of interest or Bayes-factor threshold is stated. Where a check needs a margin, it uses half of the rerun anchor estimate. That benchmark describes this sample ("below half the estimate here") and supports no statement about a negligible effect.

### Coverage across the three levels

- **Data processing.** Tested: response quality before the task (T1-05) and the coding of the belief item (T1-08). Documented only: attrition after randomisation, as an arm-by-country flow table with T1-02. Not tested: the education control's cutoff, sample composition, duration outliers.
- **Analytical good practice.** Tested: dependence across countries through shared headlines (T1-01), a variance error in the relative effects (T1-02), and headline-sampling and simulation adequacy for the crowd AUCs (T1-04). Not tested: the choice of meta-analytic estimator (logged only), small-cluster corrections, treating the 1–6 rating as interval.
- **Alignment of test and theory.** Tested: the logic of "every / all / most countries" (T1-03), the mechanism correlations (T1-06), and the pre-registered scale and Prompt-versus-Tips contrast (T1-07). Untested or untestable: absence claims, post-task measurement, generalisation to behaviour and to other headlines.

### What no check can test

- **Not released.** Presentation order of the headlines (so the pre-registered trial-number moderator and any decay of the intervention effects across the 20 ratings); raw Qualtrics exports and screening or deduplication logs before the CSV; any record of actual sharing; a flag for which headline was assigned where a rating is blank; individual CRT answers; the census, OECD and World Values Survey sources behind Supplementary Figs. S3–S4 and Table S5; the source extracts for the country indices; the R code for Supplementary Tables S6B–C and Fig. S15.
- **Outside the design.** Different participants rated accuracy and sharing, so the data cannot show whether the people who would share a false headline would themselves recognise it as false. No process measure separates attention from deliberation or demand. Headline familiarity and translation equivalence across countries are unmeasured. The samples are quota convenience samples of social media users.
- **Testable in principle but left open.** Response-style confounding of the ceiling-heavy single items, where the linear score and its distance from the midpoint are near-collinear; the U-shape for individual responsibility; crowds with each country's national education mix (benchmarks are missing for five countries).
- **Absence claims.** No significant heterogeneity in the Tips effect, no association for generalized trust, and no individual-difference moderation of the interventions (SC5) are not tested. No informed smallest effect of interest or defended prior exists on these scales, and a non-significant test is not evidence of absence.

The entries that bear on a focal claim's label are listed as `unresolved_threats` in `checks.json`. Each one rules out Robust for that sub-claim.

## (b) The checks

### Conventions shared by all checks

**Runtime.** Pinned R 4.6.1 environment (`env/ENVIRONMENT.md`). No package is added: every check uses packages already pinned (`readr`, `dplyr`, `tidyr`, `purrr`, `plyr`, `sandwich`, `fixest`, `metafor`, `AUC`, `jsonlite`). Sol has nothing new to pin or cold-restore.

**Anchor and translation.** The original analysis is a Stata 15 do-file, so the anchor is its line-by-line translation into R (`anchor_mode: "translated"`), except for the crowd analysis, whose original is R. Mapping:

| Original | Translation |
|---|---|
| `statsby … by(country): cluster2 y x…, fcluster(id) tcluster(item_num)` | Per-country OLS; covariance = participant-clustered + headline-clustered − intersection-clustered sandwich, each component with Stata's factor G/(G−1) × (N−1)/(N−p) for its own cluster count G |
| `xi: i.real*z` | Main effects of `real` and `z` and their product |
| `metan b se, random` | `metafor::rma(yi, sei, method = "DL", test = "z")`: DerSimonian–Laird τ², weights 1/(v + τ²), normal 95% interval and z test, Cochran Q on 15 df, I² = max(0, 1 − 15/Q) |
| `pwcorr`, `ci2 …, corr` | Pearson correlation with Fisher-z 95% interval |
| `CovidCountryAUC.Rmd` with `bootstrap_fns.R` | Rerun in R with `CR.csv` in place of the unreleased `CR.dta` |

Every check recomputes its anchor cell with the Step 3 anchor functions on the same data and compares the alternative with that rerun, never with a printed number. Deterministic anchor cells must equal the Step 3 values within max(1e-10, 1e-8 × |value|); a mismatch is a coding error to fix before the check runs.

**Rows and variables** (do-file l. 9–104). Participants with at least one rating; one row per observed participant × headline rating; rating rescaled to (rating − 1)/5; `real` = 1 for headlines 31–45 and 0 for 1–30. Conditions: 1 Sharing, 2 Prompt, 3 Accuracy, 4 Tips. Individual-difference variables are z-scored within country over all participants with a non-missing `pass_Attention1`, before reshaping; `nfc` is reversed as 6 − `nfc`; `college` = 1 if `Edu` > 5; `female` = `sex` − 1. No duration or attention exclusion.

- **Individual-difference model** (l. 127–138; C1, C2, SC3). Accuracy condition only. Per country and measure: `rating ~ real*z + real*zcollege + real*zage + real*zage² + real*zfemale + real*zses + real*zses²`, complete rows for that model. Target: the `real × z` coefficient. Measures: `pref_thinking` = reversed `nfc`; `crt` = `CRT`; `imp_accuracy`; `evidence_cues` = `cues`; `democracy` = `WVS250`; `ind_resp` = `WVS108`.
- **Intervention model** (l. 225–235; C3, SC2). All four conditions. Per country: `rating ~ real*prompt + real*tips + real*justacc`. D = coefficient on `real` (Sharing-condition discernment, the pre-registration's b1); B = `real × prompt` (b6) or `real × tips` (b7); b5 = `real × justacc`. Relative effect R = B/D. Anchor standard error: SE(B)/D.

**Directional rule.** As in `rubrics/verdict_calibration.md`, with δ = half the rerun anchor estimate (`observed_benchmark`, fraction 0.5) and all intervals at 95% unless stated. Effects are oriented to the claimed direction (`ind_resp` and `believe` are negative).

**Common gates.** Full-rank design (QR tolerance 1e-7), positive standardising SDs, both veracities present, at least two clusters per dimension, finite coefficients and positive variances, in all 16 countries. A country is never dropped from a pooled decision and no variance is imputed, except under a fallback written into the check. A cell that cannot be computed is `infeasible` with its cause and counts as `indeterminate`.

**Randomness.** R's default generators (Mersenne-Twister, Inversion, Rejection). Each stochastic step sets its seed once and runs serially. Seeds and iteration counts are fixed below and are not changed after a run.

**Interruption and time.** An interrupted run is recorded as `pending` and resumed on the same specification. Durations are for scheduling only; no result is dropped or reinterpreted because of elapsed time.

**Shared assumptions.** T1-01 challenges the independence of country estimates; T1-02, T1-05, T1-07 and T1-08 keep it, so their pooled intervals are conditional on it. T1-02 challenges the fixed denominator; the single-change cells of T1-01 keep it, and T1-01's delta cells drop both assumptions together. All checks keep the linear treatment of the 1–6 rating and the per-country two-way clustered variances.

**Optional checks.** None. Every check is run.

**Blinding.** All eight checks are `outcome_blind`. `intake/prior_knowledge.md` was in the packet; its two items (a competing-interests correction and a reproduction comment on Stata edits, naming and the pre-registration mapping) inform no check. No external candidate is `prior-informed`.

---

### T1-01. Shared headlines when pooling countries (core)

- **Claims.** C1-A, C2-A, C2-B, C3-A, C3-B. Origin: memo C check 1 (specification), memo B cells 1A–1C (same threat), X-09.
- **Threat.** All 16 countries rated the same 45 headlines. Each country model clusters on headline, which treats headlines as sampled; `metan … random` (l. 138, 231, 234) then pools the 16 estimates as independent. A headline's idiosyncratic contribution recurs in every country, so its variance is divided by about 16 when it should be kept.
- **Anchor.** Translated pooled estimate for each statistic. For C3 the anchor uses the original fixed-denominator standard errors.
- **Sample and estimator.** Unchanged: the per-country models, rows, coefficients, two-way clustered variances v_i, DerSimonian–Laird weights w_i = 1/(v_i + τ²), τ² and pooled point estimate are those of the comparison fit.
- **Single change.** For country i and headline h, the headline's influence on the target coefficient is u_ih = c′(X_i′X_i)⁻¹ Σ_{r in i,h} x_r e_r, with c selecting the coefficient. For i ≠ j, M_ij = √(f_i f_j) Σ_h u_ih u_jh, where f_i is the anchor's small-sample factor for the headline component; M_ii = v_i. Participants never span countries, so only the headline component contributes off the diagonal. Pooled variance: [Σ_i Σ_j w_i w_j M_ij + τ² Σ_i w_i²] / (Σ_i w_i)². Interval: estimate ± 1.959964 × SE; two-sided z test.
- **Cells.**
  - `pref_thinking`, `crt`, `imp_accuracy`, `evidence_cues` (C1-A, all must hold); `democracy` (C2-A); `ind_resp` (C2-B, negative).
  - `prompt_fixed_denominator`, `tips_fixed_denominator`: the change alone, with u_ih divided by the anchor's D_i, so that only one thing differs from the anchor.
  - `prompt_delta_denominator`, `tips_delta_denominator`: the same change applied to T1-02's corrected fit. Influence (u^B_ih − R_i u^D_ih)/D_i; v_i, w_i, τ² and the point estimate from T1-02's alternative. Compared with the original anchor.
  - C3-A and C3-B each need both of their cells.
- **Rule.** Directional, δ = half the anchor estimate. In the fixed-denominator cells the estimate equals the anchor, so the outcomes are `holds`, `weakened_uncertain` (interval includes zero, at most 1.5 times the anchor width) or `indeterminate` (wider).
- **Gates.** Common gates. Score gate: f_i Σ_h u_ih² reproduces the anchor's headline variance component within max(1e-10, 1e-8 × |value|); a failure is a construction error to fix before the check runs. Eigenvalue gate: minimum eigenvalue of M ≥ −1e-12 × the maximum. Delta cells also need T1-02's gates; if those fail the delta cells are infeasible.
- **Fallback F1.** Trigger: the eigenvalue gate fails on a completed computation. Specification: set negative eigenvalues to zero, rebuild M and recompute (Cameron, Gelbach & Miller 2011); record the eigenvalues.
- **Reported without a label.** SE ratio to the anchor and mean implied cross-country correlation. A generalised-least-squares refit, `metafor::rma.mv(yi, V = M, random = ~ 1 | country, method = "REML")`, which also changes the weights. A cross-check that does not share the linearised sandwich: a headline bootstrap (15 true and 30 false headlines resampled with replacement, the same draw applied to all 16 countries, B = 2,000, seed 20261211), refitting each country model with the headline multiplicities as weights and pooling with the frozen anchor weights. Its standard deviation is compared with the headline part of the sandwich, √[Σ_h (Σ_i w_i √f_i u_ih)²]/Σ_i w_i. A ratio outside 0.8–1.25 is stated in the report; it does not change the label.
- **Standing.** `correction`. Stage one treats headlines as a sampled clustering dimension. Under that model the country estimates share headline-level error, so independence at stage two is false and the pooled variance omits a term (Gleser & Olkin 2009; Hedges, Tipton & Johnson 2010; Judd, Westfall & Kenny 2012). The adjustment nests the original: without shared headline error the added term is zero in expectation. The only coherent alternative is inference conditional on these 45 headlines, which the authors' own headline clustering does not adopt.
- **Estimand relation and role.** `same_estimand`; core. Blinding: `outcome_blind`.
- **Retained assumptions.** The anchor's τ², which shared covariance biases downward, so the check is lenient to the claims. Per-country CR1-type variances and a normal reference with 45 headline clusters (15 true), which are mildly anti-conservative. Linear rating scale.
- **Inseparable changes.** None in the single-change cells. The delta cells combine two corrections by design; the fixed-denominator cell and T1-02 show each alone.
- **Software.** `sandwich` or `fixest` for scores and covariance; `metafor`. Expected duration about one hour.

### T1-02. Variance of the relative intervention effects (core)

- **Claims.** C3-A, C3-B. Origin: memo A check 3 (specification), memo B cell 2A, memo C threat T8.
- **Threat.** The printed effects are ratios R = B/D. The do-file divides both the coefficient and its standard error by the estimated D (l. 229–234), which omits Var(D) and Cov(B, D) although the same Sharing-condition data enter both.
- **Anchor.** Translated fit: R_i with variance V(B_i)/D_i², pooled by DerSimonian–Laird.
- **Sample and estimator.** Intervention model and rows unchanged.
- **Single change.** Per country, variance [V(B) + R² V(D) − 2R Cov(B, D)]/D², all three terms from the same two-way clustered covariance matrix. Weights, τ², pooled estimate, interval, p, Q and I² are recomputed.
- **Cells.** `prompt_delta` (C3-A), `tips_delta` (C3-B).
- **Rule.** Directional, δ = half the anchor estimate.
- **Gates.** Common gates. D_i > 0 and D_i − 1.959964 × SE(D_i) > 0 in every country: otherwise a 95% set for the ratio can be unbounded and the cell is infeasible (`nonidentified`), with the weak baselines named. The 2 × 2 covariance of (B, D) has no eigenvalue below −1e-10 × its largest. Independent verification: the same variance obtained by applying the gradient (1/D, −B/D²) to each rating's coefficient influence before forming the three cluster sums, agreeing within max(1e-10, 1e-8 × the larger value).
- **Fallbacks.** None. No denominator cutoff, country deletion, trimming or switch to the raw scale.
- **Reported without a label.** Per country: D with its interval and D/SE(D), R, the three variance terms, weight changes, and the Fieller 95% interval for R as a route that does not rely on the first-order approximation. Q and I² in both fits. A REML fit with Hartung–Knapp–Sidik–Jonkman interval for both fits. The flow table from memo A: by country and arm, the numbers screened in (non-missing `pass_Attention1`), with no rating, with 1–19 ratings and with 20.
- **Standing.** `correction`. The estimate is a ratio of two coefficients from one model; treating the estimated denominator as known is invalid to first order, and the delta method is the standard variance for such a ratio (Fieller 1954 for the exact interval).
- **Estimand relation and role.** `same_estimand` (the same relative effect); core. Blinding: `outcome_blind`.
- **Retained assumptions.** Independence across countries (challenged by T1-01, whose delta cells combine both), observed-rating sample, DerSimonian–Laird pooling.
- **Inseparable changes.** New variances change the weights and τ², so the pooled estimate can move.
- **Software.** `sandwich` or `fixest`; `metafor`. Expected duration about 5 minutes.

### T1-03. Inference for "every", "all" and "most" countries (core for the qualifiers)

- **Claims.** C1-B, C2-C, C2-D. Origin: memo C check 2 (specification), memo B cell 1D.
- **Threat.** The qualifiers are read from the signs of 16 point estimates shown as dots, with no per-country inference. Pooled z values of 8.8–17.3 (4.6 for individual responsibility) imply per-country z values of roughly 2–4.
- **Anchor.** The rerun per-country coefficients and two-way clustered standard errors that the anchor passes to `metan`, and the pooled estimate for each measure. The anchor reading is the count of countries with the claimed sign, reported per measure.
- **Sample and estimator.** Unchanged; no model is refitted.
- **Single change.** Sign-counting is replaced by per-country intervals.
  - "Every" and "all": each country's normal 95% interval must exclude zero in the claimed direction (intersection–union test, Berger 1982; no multiplicity adjustment is needed for a conjunction).
  - "Most": at least 9 of 16 countries must exclude zero at the Bonferroni partial-conjunction level for 9 of 16 (Benjamini & Heller 2008), a one-sided .025/8 per country. These cells use intervals with critical value qnorm(1 − .025/8) = 2.7344 (two-sided level 99.375%).
- **Cells.** One per measure and country, named `<measure>_<country>` with country codes `ar au br cn eg es in it mx ng pn ru sa uk us za`. C1-B: 64 cells, all must hold. C2-C: 16 `democracy_*` cells, all must hold. C2-D: 16 `ind_resp_*` cells, at least 9 (negative direction). In each cell `anchor` is the rerun pooled estimate and its 95% interval for that measure, which is the evidence the paper prints; `alternative` is the country's own estimate and interval.
- **Rule.** Directional, δ = half the pooled estimate for the measure. Per country: `holds` if the interval excludes zero and the estimate is at least δ; `weakened_smaller` if it excludes zero with a smaller estimate; `does_not_hold` if the interval lies on the wrong side of zero, or includes zero and stays below δ; `indeterminate` if it includes zero and reaches δ (`weakened_uncertain` only in the unlikely case that the country interval is no wider than 1.5 times the pooled one). With "all", the leg takes its weakest cell. With "at least 9", it takes the ninth-best cell, so it fails only if 8 or more countries fail.
- **Gates.** The country's anchor model passes the common gates; otherwise that cell is infeasible. No fallback.
- **Reported without a label.** Anchor sign counts. The Simes partial-conjunction p-value for "most", p = min over i = 1…8 of (8/i) × p₍₈₊ᵢ₎ on one-sided p-values. For all six measures and for the Prompt and Tips effects: the 95% prediction interval μ̂ ± t₁₄ √(τ̂² + SE(μ̂)²) (Higgins, Thompson & Spiegelhalter 2009) and empirical-Bayes country estimates (`metafor::blup`). For C3 these are the only quantified reading of "generally positive … across countries".
- **Standing.** `equally_defensible`. Unpooled inference is the literal reading of a statement about each of 16 countries. Reading the qualifier as consistency of sign, as the paper does, or through the random-effects distribution, is also defensible. The original used no inference here.
- **Estimand relation and role.** `same_estimand` (the original per-country coefficients); core, for the qualifier sub-claims only. Blinding: `outcome_blind`.
- **Retained assumptions.** Per-country CR1-type standard errors with 15 true-headline clusters. The cross-country covariance of T1-01 does not affect per-country intervals.
- **Software.** Base R; `metafor`. Expected duration: minutes.

### T1-04. Headline-sampling uncertainty for the crowd AUC (core)

- **Claim.** C4. Origin: memo C check 3 (specification), memo A check 4 (exact computation), memo B cell 4A.
- **Threat.** Each country's AUC is computed on one set of 15 true and 30 false headlines. The only intervals in the code (notebook l. 58) are quantiles across random crowds on that fixed set. The claim's wording is general (p. 8).
- **Anchor.** Rerun of the released procedure on Accuracy-condition raw 1–6 ratings: `set.seed(3456)` once, countries and headlines in file order, k = 1 to 50, 1,000 draws of k ratings with replacement per headline, `AUC::auc(AUC::roc(means, labels))` per draw, mean over draws. All k are run to preserve the random stream; only k = 10 and k = 15 are compared. The anchor's interval for its mean is mean ± 1.959964 × SD/√1000 (Monte Carlo error).
- **Estimand.** Unchanged: per country, the expected AUC over random crowds of size k drawn with replacement, independently per headline.
- **Single change.** A headline-level interval is added.
  - Exact expectation. For each headline, the distribution of the sum of k draws from its empirical rating distribution, by k-fold convolution. For each true–false pair, P_ij = Pr(S_i > S_j) + ½ Pr(S_i = S_j). Expected AUC = mean of P_ij over the 450 pairs. This replaces Monte Carlo averaging and has no simulation error.
  - Headline-level variance from the DeLong structural components (DeLong, DeLong & Clarke-Pearson 1988): V10_i = mean_j P_ij, V01_j = mean_i P_ij, Var = s²(V10)/15 + s²(V01)/30, with sample variances. Interval: AUC ± 1.959964 × SE, upper bound capped at 1.
- **Cells.** `k10_<country>` for the 16 countries, all must hold. Each cell is expressed as AUC − 0.80, so zero is the paper's threshold: `anchor` = rerun mean − 0.80 with its Monte Carlo interval; `alternative` = exact value − 0.80 with the headline-level interval.
- **Rule.** Directional, δ = half the anchor's excess over 0.80. In practice: `holds` if the lower bound exceeds 0.80; `does_not_hold` if the upper bound is below 0.80; `indeterminate` if the interval includes 0.80. If a country's rerun anchor is not above 0.80 the cell is `indeterminate` and the failure is reported on Axis A.
- **k = 15 and "almost all".** No label. Reported: the number of countries whose exact AUC exceeds 0.90, whose lower bound exceeds 0.90 and whose upper bound is below 0.90, and which countries fall short.
- **Gates.** All 45 headlines rated in the country, 15 true and 30 false; probabilities sum to one within 1e-10. Scoring gate: `AUC::auc` equals direct pair scoring (wins plus half ties over 450 pairs) within 1e-10 on every anchor draw at k = 10 and 15. Agreement gate: the exact value lies within 3 Monte Carlo standard errors of the anchor mean; a cell that fails is compared instead with an independent 100,000-draw simulation of the same procedure (seed 20261213) and must lie within 3 of its standard errors, otherwise the cell is infeasible (`failed_diagnostics`). The exact value is not within 1e-12 of 0.80.
- **Fallback F1.** Trigger: the scoring gate fails on the completed anchor rerun. Specification: use the tie credit (0 or 1 in place of ½) that reproduces `AUC::auc` on every anchor draw, in both the expectation and the structural components; if neither constant reproduces it, the cell is infeasible.
- **Reported without a label.** Strict-win and tie parts of each AUC (the Fig. 6 caption says "higher"). Per-headline components V10 and V01, which show whether single headlines decide a threshold. A stratified headline bootstrap (15 true and 30 false resampled with replacement from the exact pair matrix; B = 10,000; seed 20261211; percentile interval) as a cross-check on the normal approximation near the ceiling.
- **Standing.** `equally_defensible`. Describing accuracy on these 45 headlines is a legitimate reading, and the paper names the specific set as a limitation (p. 9). Treating them as a sample matches the general wording of the claim. The original made no headline-level inference either way.
- **Estimand relation and role.** `same_estimand`; core. Blinding: `outcome_blind`.
- **Retained assumptions.** The raters of each headline are treated as fixed, so total uncertainty is slightly understated. Nothing here speaks to crowds with a national education mix or to headlines that are less clear-cut.
- **Software.** Base R (convolution); `AUC`, `plyr`, `purrr`, `dplyr`, `tidyr` for the anchor. The anchor rerun may take several hours; the exact computation takes minutes.

### T1-05. Pre-task inattention (separate)

- **Claims.** C1-A, C2-A, C2-B. Origin: memo C check 4 and memo B cell 3A.
- **Threat.** `pass_Attention1` is asked before the rating task; 22.75% of those who reached it failed, and nobody was excluded (S12; schema). Careless responding lowers discernment and distorts the trait measures, which can produce associations unrelated to the named constructs. The paper's own attentiveness association (p. 3) links response quality to the outcome.
- **Anchor.** Translated pooled estimate for each of the six measures.
- **Two variants, each a single change.**
  - `<measure>_attentive_only`: restrict to `pass_Attention1 == 1`. The z-scores are the anchor's, so the per-SD unit is unchanged. Controls, clustering and pooling as the anchor.
  - `<measure>_attention_adjusted`: keep the anchor rows and add `pass_Attention1` and `real × pass_Attention1` to each country model.
- **Cells.** Twelve: both variants for each of the six measures; a leg needs all of its cells.
- **Rule.** Directional, δ = half the anchor estimate (`ind_resp` negative).
- **Gates.** Common gates. Attentive-only cells: at least 100 Accuracy-condition participants who passed remain in the model rows in every country; otherwise the cell is infeasible (`insufficient_data`). No country is omitted and there is no fallback.
- **Reported without a label.** Per-country analytic n in each variant.
- **Standing.** `equally_defensible`. Excluding or adjusting for attention failures is common but changes the sample or the conditioning set (Berinsky, Margolis & Sances 2014). The pre-registration excludes only the two screeners at the outset.
- **Estimand relation and role.** `changed_estimand`: the first variant changes the population, the second conditions on one of the paper's own correlates and so isolates a mechanism. Separate; it never changes a claim label. Blinding: `outcome_blind`.
- **Retained assumptions.** Linear per-SD form; independence across countries.
- **Software.** As the anchor. Expected duration about 15 minutes.

### T1-06. Prompt mechanism correlations (separate, SC2)

- **Claim.** SC2. Origin: memo C check 5 (base), memo B check 5.
- **Threat.** Fig. 5b correlates x = b5 (accuracy minus sharing discernment) with y = b6/b1 (l. 238–243). Both contain b1: under a constant absolute Prompt effect, y varies with 1/b1 and x with −b1, which gives a positive correlation with no mechanism. The caption (p. 7) and the pre-registration (S3) describe the raw difference. Fig. 5c (l. 247–258) pools 15 true and 30 false headlines, so the veracity contrast that C3 already establishes can drive the correlation.
- **Anchor.** Fig. 5b: Pearson r between b5_i and b6_i/b1_i across 16 countries, Fisher interval. Fig. 5c: per headline × country × condition mean rating; prompt effect = (Prompt − Sharing)/Sharing; perceived accuracy = Accuracy-condition mean; both averaged over countries by headline; r across 45 headlines, Fisher interval.
- **Cells and their single changes.**
  - `fig5b_raw_effect`: y is the raw b6. Fisher interval, n = 16.
  - `fig5b_split_control`: raw effect with the Sharing arm split. In each of M = 200 random splits (seed 20261212), Sharing-condition participants are halved within country (the first half takes the smaller share when the count is odd). x = Accuracy discernment minus half-1 discernment; y = Prompt discernment minus half-2 discernment, where discernment is the mean rating of true minus false headlines. The estimate is the back-transformed mean of the 200 Fisher-z values; the interval is that mean ± 1.959964/√13, back-transformed.
  - `fig5c_within_veracity`: the partial correlation of the anchor's two headline-level variables given `real`; Fisher interval with standard error 1/√41.
- **Rule.** Directional (positive), δ = half the anchor correlation of the same panel. The leg needs all three cells.
- **Gates.** Common gates for the intervention model; finite anchor correlations; every split half has ratings of both veracities in every country. No fallback.
- **Reported without a label.** The mechanical benchmark r(b5_i, κ/b1_i) with κ the pooled raw b6: the correlation the ratio produces under a constant absolute effect. The pre-registered regression b6_i ~ b1_i + b5_i (OLS, 13 df) with the b5 coefficient. Fig. 5c with the pre-registered raw difference (Prompt − Sharing), pooled and within veracity. Correlations within the 30 false and within the 15 true headlines. The per-country raw gap b5 with intervals. The Monte Carlo error of the split mean.
- **Standing.** `equally_defensible`. The relative effect is the paper's scale throughout Fig. 5, so the ratio is not indefensible; the raw effect is pre-registered and matches the caption, and the mechanical component of such a correlation is known (Kronmal 1993) and quantified by the benchmark.
- **Estimand relation and role.** `diagnostic`; separate; targets a secondary claim. Blinding: `outcome_blind`.
- **Retained assumptions.** Fisher intervals treat the 16 country estimates and the 45 headline means as error-free points. The split interval is approximate.
- **Inseparable changes.** Halving the Sharing arm makes both axes noisier, which attenuates the correlation.
- **Software.** Base R; `metafor` for κ. Expected duration about 10 minutes.

### T1-07. Pre-registered raw-scale effects and Prompt minus Tips (separate)

- **Claims.** C3-A, C3-B. Origin: memo B cells 2B and 2C, X-05.
- **Threat.** The pre-registration (S3) specifies meta-analyses of the raw interactions b6 and b7 and of b6 − b7. The paper prints relative effects, and the do-file never computes b6 − b7, although the text relies on the Prompt's larger estimate (pp. 5, 9).
- **Anchor.** The translated relative-scale pooled estimates, shown beside the cells for context.
- **Single change.** The pooled quantity is the raw coefficient with its two-way clustered standard error; pooling by DerSimonian–Laird with a z interval as in the anchor, so that only the scale changes.
- **Cells.** `prompt_raw` (C3-A), `tips_raw` (C3-B).
- **Rule.** Judgement, with locked text: `holds` if the 95% interval of the pooled raw-scale interaction lies wholly above zero; `does_not_hold` if wholly below zero; `weakened_uncertain` if it includes zero. Not executable because anchor and cell are on different scales, so the engine's benchmark and width comparison do not apply.
- **Reported without a label.** The pre-registered contrast b6 − b7 per country, with standard error √(V₆₆ + V₇₇ − 2V₆₇), pooled by DerSimonian–Laird; the same contrast on the relative scale, R₆ − R₇, by the delta method with gradient (1/D, −1/D, −(B₆ − B₇)/D²). Estimate, 95% interval and p for each. Q and I² on both scales. No claim in `intake/claims.md` asserts the contrast inferentially, so it carries no label.
- **Gates.** Common gates. No fallback.
- **Standing.** `equally_defensible`. Relative change is a legitimate scale; the raw interaction is the pre-registered estimand. A departure from the pre-registration makes the check eligible without making the original invalid.
- **Estimand relation and role.** `changed_estimand`; separate; reported beside C3 and never called a contradiction. Blinding: `outcome_blind`.
- **Inseparable changes.** The scale change alters weights and heterogeneity.
- **Software.** `sandwich` or `fixest`; `metafor`. Expected duration about 5 minutes.

### T1-08. Belief in God as categories (separate, SC3)

- **Claim.** SC3. Origin: memo A check 5, memo C threat T3.
- **Threat.** `believe` has four codes: 1 disbelief, 2 unsure, 3 no stance, 4 belief (codebook row 90). It is z-scored and entered linearly (l. 48–51, 127–138). The two middle answers have no established order or distance. The questionnaire (S7) lists the options in the reverse order.
- **Anchor.** The individual-difference model with z-scored `believe`. For comparison on one scale, each country's coefficient and standard error are multiplied by 3/SD_i(`believe`), giving the linear fit's implied change in discernment from code 1 to code 4, then pooled. The original per-SD pooled estimate is also reported.
- **Single change.** Replace the z-score and its interaction by indicators for codes 2, 3 and 4 (reference: code 1) with veracity interactions; pool the `real × code 4` coefficient. Everything else as the anchor.
- **Cell.** `believe_endpoint_contrast`.
- **Rule.** Directional (negative), δ = half the anchor's implied contrast.
- **Gates.** Common gates. Count gate: at least 10 Accuracy-condition participants in each of codes 1 and 4 in the model rows, in every country.
- **Fallback F1.** Trigger: the count gate fails in at least one country on the completed tabulation. Specification: pool anchor and alternative over the same countries that pass, if at least 12 remain, and report the omitted countries with their counts; with fewer than 12 the cell is infeasible (`insufficient_data`).
- **Coding direction (locked reading, no label).** Egypt, Nigeria, Saudi Arabia and the Philippines are named here, before any data are seen, as countries where belief is near-universal. If code 4 is the most common answer in all four, the release agrees with the codebook. If code 1 is the most common in all four, the release follows the questionnaire order and the report states that the sign of the belief association is reversed in meaning. Any other pattern leaves the direction unresolved and the reading conditional on the codebook.
- **Reported without a label.** Counts by category and country; the two intermediate contrasts; the number of countries with a negative endpoint contrast.
- **Standing.** `equally_defensible`. A numeric score summarises a proposed continuum efficiently; the categories do not assume one.
- **Estimand relation and role.** `diagnostic`; separate; targets a secondary claim. Blinding: `outcome_blind`.
- **Inseparable changes.** The endpoint contrast rests on the smallest categories and is less precise than a slope.
- **Software.** As the anchor. Expected duration about 5 minutes.

## (c) How labels aggregate

- **Cells to legs.** A leg takes the weakest cell label its cell logic still needs: the weakest cell for "all", the ninth-best of 16 for C2-D.
- **Legs to claims.** Only core legs count, in the rubric's order: a correction that does not hold gives Not supported; an equally defensible leg that does not hold gives Fragile; an indeterminate correction, or all core legs indeterminate, gives Indeterminate; any core leg short of `holds`, or any unresolved threat, gives Qualified; otherwise Robust to the threats tested.
- **Every focal sub-claim lists at least one unresolved threat**, so none can read Robust. This reflects single post-task measures (C1, C2), unobservable attrition (C3) and sample composition (C4).
- **C3-A and C3-B** each have two correction legs (T1-01 with two cells, T1-02). The most demanding cell is the shared-headline adjustment on top of the delta variance.
- **Reading `indeterminate` in T1-03 and T1-04.** It means that a country's own interval includes zero (T1-03) or the 0.80 threshold (T1-04) while still reaching the benchmark: the data do not settle that country. A resulting Indeterminate on C1-B, C2-C, C2-D or C4 says that the per-country statement cannot be confirmed country by country. It does not say the pooled association or the point estimates fail; those are C1-A, C2-A, C2-B and the anchor.
- **Separate legs** (T1-05 to T1-08) and all unlabelled quantities are reported beside the claims and never change a label. Labels from the half-anchor benchmark are descriptive.
- **Parents.** No label is computed for the unsplit C1, C2 or C3. The report gives the sub-claims side by side.

## (d) Contested choices

Positions are provisional and rest on method and design. A moved estimate does not change them.

| ID | Original choice | Alternative | Provisional position | What would change it |
|---|---|---|---|---|
| B1 | Country estimates pooled as independent although all share 45 headlines that stage one treats as sampled | Add the shared-headline covariance | Inferior | Equally defensible if pooled inference were shown to be meant as conditional on these headlines; stage-one headline clustering indicates the opposite |
| B2 | Ratio standard error treats the estimated baseline as known | Delta-method variance | Error | Only if the printed estimates were not ratios of two estimated coefficients; the code shows they are |
| B3 | Country qualifiers read from signs of point estimates | Per-country intervals with conjunction tests | Equally defensible | Inferior if the wording asserted a tested association in each country and not consistency of sign |
| B4 | Crowd AUC on a fixed headline set, intervals over crowds only | Add headline-sampling uncertainty | Equally defensible | Inferior if the thresholds were stated for COVID-19 headlines in general |
| B5 | Pre-task attention failures retained, attentiveness unadjusted | Exclude or adjust | Equally defensible | Inferior if the pre-registration had named the in-survey checks as exclusions |
| B6 | Mechanism correlations use a ratio that shares a term with the other axis, and pool veracities | Raw effect, split control, within-veracity | Equally defensible | Inferior if the rerun confirms the plotted quantity is the ratio while caption and pre-registration describe the raw difference |
| B7 | Relative-scale effects in place of pre-registered b6, b7; b6 − b7 not reported | Raw-scale pooling and direct contrast | Equally defensible | Inferior if the relative scale were nowhere disclosed; the Fig. 5 captions disclose it |
| B8 | Four-category belief item scored linearly | Category indicators | Equally defensible | Inferior if the middle categories were shown to have no defensible order |

## (e) Considered, not run

### From the memos

| Proposal | Outcome |
|---|---|
| Education levels as a factor (memo A check 1) | Cut: a nuisance control; a half-anchor loss is not credible against z of 8.8–17.3; the weak slope is exposed by T1-01 and T1-03 |
| Worst-case bounds for missing ratings (memo A check 2) | Cut: the bound contains zero by arithmetic. Its flow table is reported with T1-02 |
| Simulation-free thresholds as a labelled check (memo A check 4) | Absorbed into T1-04 as its computation |
| Crossed mixed model and two-way bootstrap (memo B cells 1A–1C) | Cut as the label-bearing method: several changes at once. A headline bootstrap is kept as a cross-check in T1-01 |
| Holm-adjusted counts, proportion of true effects (memo B cell 1D) | Cut as redundant with T1-03 |
| REML with Hartung–Knapp intervals as a labelled change (memo B) | Logged beside T1-02 without a label |
| Slope net of same-item extremity (memo B cell 3B) | Cut: reported by the authors; poorly identified at the ceiling. Unresolved threat on C1-A and C2-B |
| Six predictors jointly (memo B cell 3C) | Cut: a different question from the focal statistics |
| Condition effects on post-task measures (memo B cell 3D) | Cut: does not confound within-arm associations; SC5 has no margin |
| Both attention checks passed | Cut: the second check is post-task |
| Education-reweighted and non-college crowds (memo B cell 4B) | Cut: benchmarks missing for five countries. Unresolved threat on C4 |
| Midpoint classification, vaccine subsets (memo B cell 4C) | Cut: different quantities from AUC |
| A label for "almost all" at 15 ratings (memos A, B) | Counts only |
| Ordinal refit; small-cluster corrections | Not proposed in full; stated as retained assumptions |
| Absence claims (Tips heterogeneity, trust, SC5) | Untested: no informed margin or prior |
| Raw-scale Fig. 4 gap (SC1) | No check; the raw per-country gap is reported with T1-06 |

### External candidates

All ten are `outcome-blind`. None carries a vote, and agreement with a memo is not independent support.

| ID | Concern | Answer |
|---|---|---|
| X-01 | Benchmark labels may not be equally valid across countries; country rankings | **Cut.** It targets the exploratory country-level claim (SC4), which has no check, and which headlines are "locally contingent" is a content judgement with no rule in the code or schema. T1-04 reports per-headline components. Familiarity and translation equivalence are listed as limits |
| X-02 | Crowd AUC on a fixed, clear-cut headline bank is not operating accuracy in deployment | **Partly covered by a memo, otherwise a limit.** Headline-sampling uncertainty is T1-04. New articles, prevalence and threshold error rates cannot be tested with these data |
| X-03 | Persistence and transfer; the pre-registered trial-number analysis is missing | **A limit the data cannot test.** The release has no presentation order (schema). Sharing is hypothetical |
| X-04 | The accuracy–sharing gap between arms does not identify within-person overlap | **A limit the data cannot test.** Different participants rated accuracy and sharing. The separate standardisation in Fig. 4 was noted in two memo scans; the raw per-country gap is reported with T1-06 |
| X-05 | The pre-registered Prompt-minus-Tips contrast is not reported | **Already covered by a memo.** T1-07 reports the pooled b6 − b7 contrast on both scales (memo B cell 2C). X-05 is listed in its origin |
| X-06 | Randomisation does not show that attention, as distinct from deliberation or norms, produced the effect | **A limit the data cannot test.** No process measure exists. T1-06 addresses only the correlational mechanism evidence |
| X-07 | Lower baseline discernment does not show who benefits most | **Cut.** The relevant moderation analyses are in the paper (Supplementary Fig. S12); reading them as absence needs a margin that does not exist. A wording limit |
| X-08 | Country-level moderator models may omit country-varying slopes | **Cut.** The R code for Supplementary Tables S6B–C is not released, so there is no faithful anchor; the claim is exploratory |
| X-09 | Shared-headline dependence is unresolved in the pooled inference | **Already covered by a memo.** T1-01 (memo C check 1, memo B check 1). X-09 is listed in its origin. Its point about headline-level correlations is a retained assumption of T1-06 |
| X-10 | The printed Gini three-way interaction has the opposite sign from the text | **Cut.** The model code is not released, and a country-level test has 15 units and little power to settle a sign. Recorded as a possible text-versus-table discrepancy that this study does not verify |

## (f) Dissent

1. **Country qualifiers.** Memo A reads them as sign claims that need no per-country test; memo B reports them as a diagnostic; memo C tests them as a core conjunction. Resolution: core, confined to the qualifier sub-claims.
2. **Simes versus Bonferroni for "most".** Memo C specified Simes. Resolution: Bonferroni for the label so that the rule is executable; Simes reported.
3. **Label for a country interval that includes zero.** Memo C: `weakened_uncertain`. Resolution: the executable rule gives `indeterminate`; see section (c).
4. **Attention handling.** Memo B holds that covariate adjustment is the same estimand and core. Resolution: separate, because attentiveness is one of the paper's own correlates.
5. **Standing of T1-04.** Memo B: correction. Memo A places new headlines outside the design. Resolution: equally defensible.
6. **Pooling estimator.** Memo B treats REML with Hartung–Knapp intervals as consensus. Resolution: the anchor's method for every label; the alternative is logged.
7. **Weak Sharing baselines.** Memo A: indeterminate without fallback. Memo B: trimmed bootstrap with Fieller intervals. Resolution: memo A's rule, with Fieller intervals reported.
8. **Standing of T1-06.** Memo B: correction. Resolution: equally defensible, because the relative effect is the paper's scale throughout Fig. 5.
9. **Too few attentive participants in a country.** Memo C omits the country; memo A never deletes one. Resolution: no deletion in T1-05. T1-08 does allow a like-for-like subset as a locked fallback, because very small non-believer groups are likely in some countries and the check is a diagnostic of a secondary claim.
10. **"Almost all countries" at 15 ratings.** Memo A: 15 or 16. Memo B: at least 14. Memo C: no label. Resolution: counts only.
