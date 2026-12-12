# Tier 1 plan: Heiserman & Simpson (2023), *Nature Human Behaviour*

Built from the fixed `protocol/shortlist.md` (checks S1–S8), the three memos, `protocol/external_candidates.md`, the released do-file, the schema summary, the codebooks, the paper and the supplement. Nothing was run on study data. Arithmetic in this plan uses printed values only. Page numbers are PDF pages; supplement pages are printed page numbers. "Code line n" refers to `dossier/code_static/replication code.do`.

## Outcome

- **Eight checks** (`T1-01` … `T1-08`, one per shortlisted check S1–S8). Two carry core legs: `T1-01` for C1 and C2, `T1-02` for C3. Six are separate.
- **C4 has no core check** and reads Untested. No testable choice in the manager file could reverse the claim, and the threats that could are untestable from the released records.
- **No external candidate is adopted as a check.** Five are already covered by a memo, four name limits the data cannot test that the memos' scans had already raised, and one is cut. One reported table in `T1-05` comes from X-03 and X-10.
- **Blinding.** `T1-03` and `T1-07` are `prior_informed` and separate. The other six are `outcome_blind`; `T1-08`'s status is confirmed below.
- **No package is added.** Every check runs in the pinned R 4.6.1 environment.

Plan-level decisions that go beyond the shortlist are listed in section (f), items 8–12.

## (a) Claims, logic, data availability and coverage

### Claims

| ID | Claim | Logic | Availability | Core check |
|---|---|---|---|---|
| C1 | Under a manager with a stated category preference, both disadvantaged and advantaged workers put in less effort than control workers (abstract, p. 1; H2 and H3 first part) | Holds if the pooled standardised mean difference in effort (Studies 1–5, mini meta-analysis) is negative for disadvantaged versus control **and** for advantaged versus control | `open` | `T1-01` |
| C2 | The reduction is larger for the disadvantaged than for the advantaged (abstract, p. 1; H3 second part) | Holds if the pooled standardised mean difference, disadvantaged minus advantaged, is negative | `open` | `T1-01` |
| C3 | The effects are mediated by the perceived coupling of effort and reward (abstract, p. 1; p. 4) | Holds if the indirect effect of condition on standardised effort through the standardised effort–reward slope is negative for the advantaged **and** the disadvantaged contrast (Studies 2–5) | `open` | `T1-02` |
| C4 | Shown the effort differential, managers judge the advantaged category more competent and more deserving of advancement (abstract, p. 1; H4, Study 6) | Holds if the mean of each bipolar item (−3 to +3) exceeds 0 for competence, warmth, hire, work with and promote/bonus | `partial` | none |

C1 stays one conjunctive claim, as the abstract and title state it and as `intake/claims.md` records it. Each contrast is a cell, so the results show which contrast sets the leg's label.

**Availability.** The schema summary documents no formal restriction or exemption on either data file, so no claim is `restricted`. The worker file holds all 1,184 recruited workers with the analytic flag, so C1–C3 are `open`. C4 is `partial`: the abstract cites 119 managers, the file holds the 107 retained, and the 12 exclusions and the open-ended responses have no released records.

No secondary claim has a leg. SC3 is described inside `T1-03`. SC2 and SC4 are absence claims without an informed margin and stay untested (section (e)).

### What no check can test

These enter `unresolved_threats` in `protocol/checks.json`. Any entry rules out Robust.

| Claim | Unresolved threat | Source |
|---|---|---|
| C1, C2, C3 | Exclusion reasons are unreleased. The single `sample` flag cannot separate screening failures that precede assignment (Captcha, bot, attention) from manipulation-check and suspicion failures that follow it, so neither the analytic sample nor the all-rows sample is the randomised sample. | Paper p. 7; schema, "Unreleased source records" |
| C1, C2 | 79 rows repeat another row in full and no participant key is released, so repeat participation cannot be told apart from coincident sparse records. | Schema |
| C1 | The control screen promises the promotion to whoever contributes most. Both preference screens announce that the manager may override performance, add a "Favored" star and repeat the preference on the next screen. No arm is equally discretionary but category-neutral, so the contrasts with control cannot separate category favouritism from the loss of a guaranteed performance rule. | SI Figs 12–14 (pp. 45–47); MB-T13; X-01, X-09 |
| C3 | The slope was measured, not randomised, and the mediation was not preregistered. No adjustment on the released fields identifies the mediator–effort path; `T1-06` reports a sensitivity value only. | Paper p. 7; SI p. 40; X-02 |
| C3 | No measure of stress, negative affect, guilt or inequity aversion exists, so the unmediated remainder cannot be attributed to any pathway. | Paper p. 4; MC-T15 |
| C3 | One rating step is a change in hypothetical rank relative to fictitious co-workers (Studies 3–5) or two tokens (Study 2). No field places a worker on that scale, so the perceived return to the next search at the margin a worker actually faced is unobserved. | Paper p. 7; X-03, X-10 |
| C4 | Study 6 has no equal-effort or explained-gap comparison arm and no baseline attitude measure, so the data cannot separate a response to a stated effort gap from stereotype formation, nor verify "no a priori discriminatory attitudes". | Paper pp. 5, 8; X-06 |
| C4 | The 12 excluded managers have no released records, so selection by the randomised colour label cannot be examined. | Schema |
| C4 | The step from managers' ratings to later discriminatory decisions and worker responses is not observed, so the feedback loop is not tested. | Paper p. 6; X-06 |

Also unreleased and noted beside the claims, without a claim-level entry: search-by-search records (accuracy on the compulsory first search cannot be computed, so SC2 cannot be tested on common tasks), the Study 6 open-ended responses behind SC5, raw Qualtrics exports, the preparation code for the slope and the standardised fields, and session keys for the student studies.

### Coverage by level

| Level | Tested | Not testable or not consequential |
|---|---|---|
| Data processing | `T1-03` (exclusions); `T1-05` (mediator construction, bounded endpoints, the 32.5 record, alias agreement); `T1-07` (bounded counts and the log scale); anchor audit of the Study 5 condition mapping | Exclusion reasons; duplicate rows; Study 6 exclusions |
| Analytical good practice | `T1-01` (small-k inference); `T1-02` (functional form of the mediation model); `T1-04` (difference in significance); `T1-07` (transformation and departure from the preregistration) | Random intercepts on within-study standardised outcomes and the unreported Bonferroni adjustment do not bear on the focal estimates (shortlist section 5) |
| Alignment of test and theory | `T1-06` (competing reward-level pathway); `T1-08` (attempts versus preregistered correct output); `T1-05` (endpoint versus interior return) | Mediator identification; the comparator bundle; alternative pathways; the Study 6 design; absence claims SC2 and SC4 |

## (b) Checks

### Shared rules

**Software.** R 4.6.1 with the pinned library (`env/packages.json`): `haven` 2.5.5, `readxl` 1.5.0, `metafor` 5.0-1, `lme4` 2.0-6, `glmmTMB` 1.1.14, `MASS` 7.3-66, `jsonlite` 2.0.0, base `stats`. No package is added.

**Translation.** The originals are Stata 14.2 and an Excel workbook, so every anchor is a line-by-line translation (`anchor_mode: "translated"`). Estimator mapping:

| Original | R target | Conventions kept |
|---|---|---|
| Workbook sheet `tokens and ln_numbersearches` (code lines 14–15, 134–135) | Closed-form base R, one function per workbook formula | SD denominator, any bias factor, per-study variance, weights, pooling scale, back-transformation and reference distribution exactly as the formula graph defines them |
| `khb reg z_ln_effort i.cond \|\| z_slope if sample==1, disentangle` (line 271) | Three `stats::lm` fits (below) | Classical OLS covariance; normal reference; first-order product variance |
| `mixed y i.cond if … \|\| study:` (line 151) | `lme4::lmer(y ~ cond + (1 \| study), REML = FALSE)` | Maximum likelihood and normal reference, the Stata `mixed` defaults; contrasts unadjusted, as printed |
| `reg y i.cond` | `stats::lm` | Classical variance, t reference on residual d.f. |
| `nbreg` (reported cells only) | `MASS::glm.nb` | Log link, dispersion by maximum likelihood |

**Data handling.** Read numeric codes with `haven`; treat every Stata missing as missing; keep repeated rows; one row per worker; use `cond` as released (1 control, 2 advantage, 3 disadvantage); pool Study 5 over majority and minority; no covariates, weights, priors or multiplicity adjustment; two-sided 95% intervals. Every check compares with its rerun anchor, never with a printed value.

**Anchor M (mini meta-analysis; `T1-01`, `T1-03`, `T1-07`).**

- *Sample.* Rows with `sample == 1` and `cond` in {1, 2, 3}, Studies 1–5. The Study 1 row without a condition stays out. Row counts by study and arm go to `row_flow`.
- *Inputs.* Per study and arm: n, mean and sample SD of `tokens` (Studies 1–2) or of ln(`numbersearches`) (Studies 3–5), rebuilt from rows.
- *Estimator.* The formula graph of the named sheet, read from the workbook XML with base R (`unzip`, `readLines`), shared references resolved, all three five-study blocks translated literally. No meta-analysis default is assumed. The printed interval for C2, (−0.43, −0.12), is symmetric about the SI Table 8 value of −0.27, so the pooling scale is taken from the formulas and from nothing else.
- *Output per contrast.* Per-study effects yᵢ on the workbook's pooling scale, weights aᵢ, pooled estimate ȳ, its variance V_A, the 95% interval and the test, back-transformed as the workbook does.
- *Gates.* (M1) The translated formulas applied to the workbook's stored inputs reproduce its cached per-study and pooled values within 1e-6. (M2) Recomputed ln(`numbersearches`) equals `ln_numbersearches` on analytic rows within 1e-5, the tolerance for a stored single-precision field. (M3) Every arm has at least two rows, a positive SD and valid counts (0–10 tokens, 1–30 searches). A failure of M1 makes every dependent cell infeasible (`unavailable_inputs`); the estimator is not guessed. Differences between row-rebuilt inputs and the workbook's stored inputs are reported for Axis A and do not gate a check.

**Anchor K (KHB mediation; `T1-02`, `T1-04`, `T1-05`, `T1-06`).**

- *Sample.* Rows with `sample == 1`, `cond` observed, and `z_ln_effort` and `z_slope` observed. Line 271 has no study restriction and Study 1 has no mediator, so the sample is Studies 2–5. n by study and arm is reported; the Fig. 3 label of N = 844 is an Axis A item.
- *Models.* X holds an intercept and indicators for advantage and disadvantage (control omitted). Fit M on X (coefficients a, residual r). Fit Y on X and r (reduced coefficients T). Fit Y on X and M (full coefficients F, common mediator coefficient b). No study terms, interactions or covariates.
- *Quantities.* For each arm j: indirect effect Iⱼ = Tⱼ − Fⱼ; percent mediated 100·Iⱼ/Tⱼ, unclipped.
- *Inference.* Residual variance on n − 3 (M model) and n − 4 (Y models); normal reference; Var(Iⱼ) = b²Var(aⱼ) + aⱼ²Var(b). This first-order product variance is a translation assumption, because no native `khb` variance is available. Its standard errors are reconciled with SI Table 15 under Axis A and are not tuned to match print.
- *Gates.* (K1) Iⱼ = aⱼ·b and Tⱼ equals the coefficient from regressing Y on X alone, within max(1e-10, 1e-8 × the larger absolute value). (K2) Full rank with all three arms present.

**Standardisation rule (`T1-05`, `T1-06`, `T1-08`).** The preparation code is unreleased, so the rule behind the shipped z-fields is recovered, not assumed. Candidate (a): centre on the study mean and divide by the study sample SD over analytic rows across all arms (n − 1 divisor). Candidate (b): centre on the study mean and divide by the pooled within-arm SD. The first candidate, in that order, that reproduces `z_effort`, `z_ln_effort` and `z_slope` within 1e-5 on analytic rows is applied to every rebuilt variable. If neither reproduces them, candidate (a) is applied to both sides of each comparison (the anchor variable is rebuilt too) and the shipped-field rerun is shown beside it.

**Anchor audit, Study 5 mapping (not a cell gate).** `s5_cond` 1–2 must correspond to `cond` 1, 3–4 to `cond` 3 and 5–6 to `cond` 2, with even codes matching `s5_majority == 1`. Conflicts are counted and written to `warnings`. The analyses keep `cond`, as the original code does; no repair is guessed. Any conflict opens a Tier 2 ticket and is listed among the affected claims' limits. Duplicate groups are tabulated by study in the same audit.

**Rule conventions.** All legs use the directional rule of `rubrics/verdict_calibration.md` at 95%. The margin is `observed_benchmark` with fraction 0.5: half the rerun anchor estimate for the same cell. The paper states no smallest effect of interest for these contrasts (d = 0.40 on p. 7 is a power target), so the margin is descriptive: "below half the estimate in this sample". w₀ is the rerun anchor's interval width.

**Bootstraps.** Base R, `set.seed(seed, kind = "Mersenne-Twister", normal.kind = "Inversion", sample.kind = "Rejection")`. Strata are study × condition in ascending order. Within a stratum, whole rows in release order are drawn with replacement to the observed stratum size. All ratings and outcomes travel together, every equation is refitted on each draw, and both contrasts use the same draws. The shipped standardisation is held fixed. Percentile limits use `quantile` type 7 at 0.025 and 0.975. Failed draws are counted and never replaced.

**Gates, fallbacks, interruption.** Every cell needs finite estimates and intervals and a full-rank fit. A failed gate makes the cell infeasible with its cause. Only `T1-08` has a fallback. An interruption leaves `execution_status: pending` and the same specification is rerun. Each check is expected to run in minutes; that figure is for scheduling only.

### T1-01 (S1). Heterogeneity-adjusted small-k inference for the mini meta-analysis

- **Claims.** C1 (cells `dis_ctrl`, `adv_ctrl`; both required) and C2 (cell `dis_adv`). Statistic IDs: `p4_meta_{dis_ctrl,adv_ctrl,dis_adv}_{d,ci_lo,ci_hi,p}`, `fig2_meta_{adv,dis}_p`.
- **Threat.** The pooled tests treat five studies as estimates of one effect and use a normal reference. The studies differ in outcome (stated tokens in Studies 1–2, real attempts in Studies 3–5), population and incentive (paper pp. 3, 4, 8; SI Table 8).
- **Assumption challenged.** One common effect across the five studies, with a known pooled variance and a normal reference.
- **Anchor and sample.** Anchor M.
- **Before.** ȳ with variance V_A and the workbook's reference distribution.
- **After (single change).** Keep yᵢ, aᵢ, ȳ, the pooling scale and the back-transformation. Replace the variance with V_KH = max(V_A, Σaᵢ(yᵢ − ȳ)² / [(k − 1)·Σaᵢ]), which is the Knapp–Hartung variance truncated at the anchor variance, and the reference with t on k − 1 = 4 d.f. The interval is ȳ ± t₀.₉₇₅,₄·√V_KH and P is two-sided from t₄. When aᵢ = 1/vᵢ and V_A = 1/Σaᵢ the multiplier equals max(1, Q/(k − 1)).
- **Contrasts.** Disadvantaged − control, advantaged − control, disadvantaged − advantaged, as standardised mean differences.
- **Reported cells (no rule).** Inverse-variance equal-effects with z (`metafor::rma.uni(method = "EE", test = "z")`), which isolates the weighting if aᵢ ≠ 1/vᵢ; REML random effects with `test = "knha"`, with τ², I², Q and a 95% prediction interval; untruncated Knapp–Hartung; the translated formulas on Studies 3–5 alone, descriptive. Where the workbook defines no per-study variance, vᵢ = (n₁ + n₂)/(n₁n₂) + dᵢ²/[2(n₁ + n₂)]. If the inverse-variance estimate differs from ȳ by more than 0.02, the weighting is recorded as inseparable from the anchor.
- **Gates.** M1–M3; five independent estimates with positive weights; ȳ equals Σaᵢyᵢ/Σaᵢ within 1e-8 for the recovered weights (otherwise infeasible, `nonidentified`). When aᵢ = 1/vᵢ and the pinned `metafor` accepts the argument, the closed form is compared with `metafor::rma.uni(yi, vi, method = "EE", test = "adhoc")`; a difference above 1e-8 is a warning and the closed form stands.
- **Seeds, iterations, fallbacks.** Deterministic; none.
- **Standing.** `equally_defensible`. Common-effect inference is valid conditional inference about these five samples, and Goh, Hall & Rosenthal (2016), the cited procedure, recommend it for one's own studies. Heterogeneity-adjusted t inference is recommended for few studies that differ by design (Hartung & Knapp 2001; IntHout, Ioannidis & Borm 2014; Röver, Knapp & Friede 2015 for the truncation). No consensus decides the matter at k = 5.
- **Blinding.** `outcome_blind`. The threat comes from the paper and SI Table 8. `intake/prior_knowledge.md` reports a leave-one-study-out analysis and a preregistration review of pooling; neither concerns the reference distribution or the variance.
- **Estimand relation and role.** `same_estimand`; `core`.
- **Rule.** Directional, `negative`, benchmark 0.5. The point estimate is unchanged, so the reachable labels are `holds`, `weakened_uncertain` (interval reaches zero, width at most 1.5·w₀) and `indeterminate` (wider). This check cannot return `does_not_hold`.
- **Shared assumptions.** Keeps the exclusions that `T1-03` relaxes, the log scale that `T1-07` avoids, and the original weights, including Study 5's large share.

### T1-02 (S2). Mediation allowing a condition × mediator interaction

- **Claims.** C3 (cells `adv_tnie`, `dis_tnie`; both required). Statistic IDs: `stab15_log_{adv,dis}_{reduced,full,diff}_{b,se}`, `stab15_log_{adv,dis}_diff_p`, `p4_med_{adv,dis}_pct`, `fig3_{adv,dis}_{reduced,full}_p`, `fig3_n`.
- **Threat.** Line 271 imposes one mediator-to-effort slope across the three conditions. Control slopes sit near the ceiling (means of 21.6–23.5 on a 0–25 range, SI Table 14; 25.4% of Studies 3–5 rows and 55.3% of Study 2 rows at the bound, schema), and the paper reports a slope–effort association of 0.40 in Study 2 against 0.18 in Studies 3–5 (p. 4). SI Table 17 adds study intercepts only.
- **Assumption challenged.** No condition × mediator interaction in the outcome model.
- **Anchor and sample.** Anchor K.
- **Before.** Y ~ cond + M; indirect effect Iₜ = aₜ·b.
- **After (single change).** Y ~ cond + M + cond:M on the same rows, giving γₜ, b (control-arm slope) and θₜ. With α₀ the control mean of M from the M model:
  - total natural indirect effect, TNIEₜ = aₜ(b + θₜ), the label cell;
  - pure direct effect, PDEₜ = γₜ + θₜ·α₀;
  - TEₜ = PDEₜ + TNIEₜ; percent mediated = 100·TNIEₜ/TEₜ.
- **Contrasts.** Advantaged versus control and disadvantaged versus control (t = adv, dis).
- **Inference.** Delta method, covariance block-diagonal between the M and Y models, normal reference: Var(TNIEₜ) = (b + θₜ)²Var(aₜ) + aₜ²[Var(b) + Var(θₜ) + 2Cov(b, θₜ)]. Inference matches the anchor's, so only the model changes.
- **Reported cells (no rule).** Pure natural indirect effect aₜ·b and the mean of the two (memo A's estimand); stratified bootstrap percentile interval for each TNIE (B = 5,000, seed 20261212); the 2-d.f. F test of cond:M; the same model on Studies 3–5 alone (changed estimand); the signs of aₜ and of b + θₜ.
- **Gates.** K1, K2; TEₜ equals the reduced-model coefficient within 1e-8 (an identity of the saturated model; a failure is a translation error to be fixed, not a trigger); all three arms have positive mediator variance.
- **Fallbacks.** None. If more than 1% of bootstrap draws fail, the bootstrap interval is reported as failed; the label cell is unaffected.
- **Standing.** `equally_defensible`. The causal-mediation literature recommends allowing the interaction (Valeri & VanderWeele 2013; VanderWeele 2015), and the control ceiling gives a specific reason to expect one. The no-interaction model is valid and more efficient if the interaction is absent.
- **Blinding.** `outcome_blind`. Prior knowledge mentions a preregistration review of adding mediation and nothing about the model's functional form.
- **Estimand relation and role.** `same_estimand`: the natural indirect effect of each condition through the slope, same sample and scale; the anchor's product is that effect under the no-interaction restriction. `core`.
- **Rule.** Directional, `negative`, benchmark 0.5 of the anchor indirect effect. All five labels are reachable.
- **Reading.** A negative TNIE supports the decoupling pathway only with aₜ < 0 and b + θₜ > 0. Any other sign pattern is reported as a different pathway in the claim's limits; the locked label stands.
- **Shared assumptions.** Keeps sequential ignorability, the log outcome, pooling without study terms, the exclusions and the endpoint mediator that `T1-05` varies.

### T1-03 (S3). Restore excluded workers with observed assignment and effort

- **Claims.** C1 (cells `dis_ctrl`, `adv_ctrl`; both required) and C2 (cell `dis_adv`). Same pooled IDs as `T1-01`, plus `tab1_s{1..5}_n_analytic`, `p4_n_analytic_s1_5`, `fig2_meta_n`. SC3 is described.
- **Threat.** 142 of 1,184 workers (12%) were excluded, some for failing a manipulation check or reporting suspicion, both of which follow assignment (p. 7). Differential exclusion was tested only pooled across studies (p. 7; SI section 1). The flag removes 7 of 103 rows in Study 2, 48 of 306 in Study 4 and 87 of 605 in Study 5 (schema).
- **Assumption challenged.** Exclusion is unrelated to the effort response within each arm.
- **Anchor.** Anchor M.
- **After (single change).** Drop only the `sample == 1` restriction for rows with `cond` in {1, 2, 3} and an observed outcome. Outcomes are raw `tokens` and ln(`numbersearches`) recomputed for every row, because derived fields are empty on excluded rows. Per-arm inputs are rebuilt and passed through the same translated formulas. The Study 1 row without a condition stays out; rows without an outcome stay out and are counted by arm.
- **Reported cells (no rule).** Counts of released, assigned, flagged, outcome-observed and used rows by study and arm; exclusion rate by condition within each study with a Fisher exact test on each 2 × 3 table; mean effort of retained and excluded workers by arm; the exact change in each arm mean (excluded share × excluded-minus-retained mean); strict control > advantaged > disadvantaged ordering in each study before and after, for SC3, with ties counted as breaking it.
- **Gates.** M1–M3 on both samples. Deterministic; no fallback.
- **Standing.** `equally_defensible`. The screens were preregistered for Studies 4–5 and some precede assignment; the manipulation check follows it. Neither population is decisively correct.
- **Blinding.** `prior_informed`; origin includes `prior_knowledge`. `intake/prior_knowledge.md` reports that including excluded worker records supported the broad pooled OLS pattern. X-04 raises the same threat without knowledge of that result; its agreement is not independent support and does not change the status.
- **Estimand relation and role.** `changed_estimand` (the population becomes all assigned workers with an outcome, probable bots included); `separate`.
- **Rule.** Directional, `negative`, benchmark 0.5 of the anchor d.
- **Limit.** Neither sample is the randomised sample (unresolved threat on C1–C3).

### T1-04 (S4). Differential-mediation reading

- **Claim.** C3's interpretation on pp. 4–5: for the advantaged, working less is "mostly" decoupling, while "just over half" of the disadvantage effect may reflect an added burden. Cell `direct_difference`. Statistic IDs: `p4_med_{adv,dis}_pct`, `fig3_{adv,dis}_full_p`.
- **Threat.** The reading rests on a direct effect with P = 0.601 against one with P = 0.004 (Fig. 3) and on two percentages without intervals. The indirect effects are nearly equal (−0.15 and −0.19, SI Table 15), and the advantaged total is −0.19 with s.e. 0.08, so its percentage is unstable.
- **Assumption challenged.** A difference in significance between two direct effects shows a difference between them.
- **Anchor and sample.** Anchor K. Nothing is re-specified.
- **Before.** Two separate tests of F_adv and F_dis; two percentages.
- **After (single addition).** Δ_direct = F_dis − F_adv on the anchor full model, Wald t test with classical OLS variance on n − 4 d.f. (Stata `reg` conventions). The anchor entry of the cell is the same contrast from the anchor's coefficients with the KHB translation's normal reference, so the label reduces to whether the 95% interval for Δ_direct excludes zero in the negative direction.
- **Contrast.** Disadvantaged direct effect minus advantaged direct effect, each against control.
- **Seeds and iterations.** The label cell is deterministic. The reported bootstrap uses B = 20,000 and seed 20261213.
- **Reported cells (no rule).** Δ_indirect = (a_dis − a_adv)·b by the delta method. From one joint bootstrap of the anchor (B = 20,000, seed 20261213): percentile intervals and bootstrap SDs for I, T, F, a and b; a Fieller set for each mediated share, {r : (I − rT)² ≤ 1.959964²·[V(I) − 2r·Cov(I, T) + r²·V(T)]}, using the bootstrap covariance and the original point estimates, with disconnected, empty or unbounded sets kept as such; a percentile interval for the difference between the two percentages, reported as unbounded if more than 2.5% of draws have T_adv ≥ 0.
- **Locked reading of the shares (descriptive, no label).** With a negative total whose interval excludes zero, a bounded non-empty Fieller set wholly above 50% supports "mostly" for the advantaged, a set wholly below 50% goes against it, and overlap leaves the wording uncertain. For the disadvantaged, the set is reported with its position relative to 50%; no band is invented for "nearly half". An unbounded set, a total compatible with zero or a sign reversal is reported as "the share is not estimable in these data".
- **Gates.** K1, K2. The bootstrap quantities need at least 19,800 finite, full-rank joint draws; otherwise they are reported as failed. The label cell does not depend on the bootstrap.
- **Fallbacks.** None.
- **Standing.** `correction`, for the inferential step only. A difference between a significant and a non-significant estimate is not itself evidence of a difference; the direct contrast is the valid test (Gelman & Stern 2006; Nieuwenhuis, Forstmann & Wagenmakers 2011). The paper words the reading with hedges ("appears", "may"), which section (d) records.
- **Blinding.** `outcome_blind`.
- **Estimand relation and role.** `diagnostic`; `separate`. It never alters C3's label.
- **Rule.** Directional, `negative`, benchmark 0.5.
- **Reading.** `holds`: the disadvantaged carry a larger unmediated component than the advantaged, which fits an added-burden account without showing it, since stress was not measured and direct effects absorb any mediator–effort confounding. Otherwise the two shares cannot be told apart in these data.

### T1-05 (S5). Mediator construction: interior-range slope

- **Claims.** C3 (cells `adv_interior`, `dis_interior`; both required). Same IDs as `T1-02`.
- **Threat.** The average of adjacent differences telescopes to (highest scenario − lowest scenario)/K, so two endpoint ratings define the mediator (p. 7). Both are heavily bounded: 42.9% at 0 for the lowest and 48.1% at 100 for the highest scenario in Studies 3–5; 55.3% of Study 2 slopes and 25.4% of Studies 3–5 slopes at their maximum; one stored slope of 32.5 against a maximum of 25 (schema). Printed per-step coefficients have opposite signs at the extremes: relative to control, the advantaged gain 9.57 points more from "much lower" to "lower" (32.10 − 22.53), and the disadvantaged 4.90 points more from "higher" to "much higher" (−30.97 + 35.87; SI Table 7).
- **Assumption challenged.** The endpoint difference measures the perceived return to effort over the range that matters for the effort decision.
- **Anchor.** Anchor K. A bridge isolates the range choice from sample and scoring.
- **Accounting first.** By study and condition: missing scenarios, endpoint availability, agreement of `slope` with `performance_slope` and of `z_slope` with `z_performance_slope`, and inclusion in line 271. On complete profiles the average of successive differences is checked against (rating at 10 − rating at 0)/5 or (much higher − much lower)/4 and against the stored field. Within each study `z_slope` is regressed on the raw slope; the scale factor, the largest absolute residual and the count above tolerance are reported. The 32.5 record is located and its entry into the decomposition reported. Nothing is imputed, capped or repaired.
- **Bridge sample.** Anchor K rows with a complete rating profile.
- **Before (cell anchor).** The rebuilt full-range slope, (`s2_tokens_10` − `s2_tokens_0`)/5 or (`muchhigher_score` − `muchlower_score`)/4, standardised by the recovered rule on the bridge rows, in the Anchor K models.
- **After (single change).** The interior slope, (`s2_tokens_8` − `s2_tokens_2`)/3 or (`higher_score` − `lower_score`)/2, standardised identically, same rows, same Y. Study 2 codes 4 and 5 stay distinct.
- **Contrasts and inference.** The indirect effect Iⱼ = aⱼ·b for advantaged and for disadvantaged versus control, with the Anchor K first-order variance and normal reference for both scores.
- **Reported cells (no rule).** The shipped-score fit on the bridge rows and on all Anchor K rows, which separates sample restriction and scoring discrepancy from the range choice; aⱼ, b and their signs for each score; and, from X-03 and X-10, the condition contrast in each adjacent increment on the bridge rows (OLS per study and pooled over Studies 3–5).
- **Gates.** K1, K2 on the bridge; every study and arm represented; positive SD of each rebuilt score in each study. Deterministic; no fallback.
- **Standing.** `equally_defensible`. The full range captures large performance changes; the interior better represents a close contest and avoids the most saturated ratings.
- **Blinding.** `outcome_blind`. X-03 and X-10 are also outcome-blind.
- **Estimand relation and role.** `changed_estimand` (a different mediator); `separate`.
- **Rule.** Directional, `negative`, benchmark 0.5 of the rebuilt full-range indirect effect on the bridge rows.
- **Reading.** Persistence supports an association over both ranges. A weaker interior result confines the evidence to large performance differences. A shift that appears only in the bridge implicates scoring or selection and leaves the range reading open. A negative product with aⱼ ≥ 0 or b ≤ 0 is reported as a different pathway.

### T1-06 (S6). Competing reward-level mediator

- **Claims.** C3 (cells `adv_slope_given_level`, `dis_slope_given_level`; both required). Same IDs as `T1-02`.
- **Threat.** The manipulation moves the expected chance of reward as well as its slope: +15.20 points for the advantaged and −14.23 for the disadvantaged (p. 3). On bounded scales a shift in level flattens the endpoint slope mechanically. The claimed pathway is the slope, and line 271 has one mediator.
- **Assumption challenged.** The slope's association with effort is not carried by the co-manipulated reward level.
- **Feasibility.** The shortlist's condition is met. `bonus_chance` is the mean of the five scenario ratings and `s2_tokens_mean` the mean of the six (codebook); the slope is the difference of the two endpoints divided by the number of steps. A mean and an endpoint difference are distinct linear functions of the ratings, so the two mediators are not exactly collinear.
- **Anchor and sample.** Anchor K on rows that also have the level observed. If any Anchor K row lacks it, the anchor is refitted on the common rows and the unrestricted rerun shown beside it.
- **After (single change).** Add L, the level standardised within study by the recovered rule (`s2_tokens_mean` in Study 2, `bonus_chance` in Studies 3–5): M ~ cond (a₁); L ~ cond (a₂); Y ~ cond + M + L (b₁, b₂, direct F′). Slope-specific product a₁ₜ·b₁ (label cell) and level-specific product a₂ₜ·b₂.
- **Contrasts and inference.** Advantaged versus control and disadvantaged versus control. First-order delta method with a normal reference for each product, as in the anchor. The label cells are deterministic.
- **Reported cells (no rule).** Level-specific products; stratified bootstrap percentile intervals for all four products (B = 5,000, seed 20261214); correlation of M and L overall and within arm; ρ*, the correlation between the residuals of M ~ cond and of Y ~ cond on the anchor rows, at which the anchor indirect effects are zero under the linear model (Imai, Keele & Yamamoto 2010).
- **Gates.** K1, K2; Tₜ = F′ₜ + a₁ₜb₁ + a₂ₜb₂ within 1e-8; |r(M, L)| < 0.95 overall and within each arm (equivalent to a variance inflation factor below 10). If the collinearity gate fails, both cells are infeasible (`nonidentified`) and the diagnostics are reported.
- **Fallbacks.** None.
- **Standing.** `equally_defensible`. A single-mediator model is the simpler description of the stated mechanism; holding level fixed is the natural probe of a co-manipulated rival.
- **Blinding.** `outcome_blind`.
- **Estimand relation and role.** `diagnostic`; `separate`. Two mediators measured together have no causal order, so the products show whether the slope association survives holding level fixed. They are not identified path-specific effects.
- **Rule.** Directional, `negative`, benchmark 0.5 of the anchor indirect effect.
- **Reading.** ρ* gives the unresolved ignorability threat a number and carries no rule.

### T1-07 (S7). Transformation-invariant pooled effect

- **Claims.** C1 (cells `dis_ctrl`, `adv_ctrl`; both required) and C2 (cell `dis_adv`). Same pooled IDs as `T1-01`.
- **Threat.** The preregistrations specified raw-count models; log-OLS was adopted after review, "in part to facilitate meta-analysis" (SI section 7.1.5). The smaller contrasts weaken under raw and negative binomial models (p. 4; SI Tables 8, 9a, 9b, 21). The log scale stretches single-attempt cases; 4.2% and 4.3% of counts sit at 1 and 30 (schema). The information criteria in SI Table 20 are compared across response scales without the Jacobian of the transformation, so they cannot rank the log model against the count models.
- **Assumption challenged.** The pooled direction does not depend on the log scale.
- **Anchor.** Anchor M.
- **After (single change).** The per-study effect becomes the probability of superiority, A = P(Y_ref > Y_focal) + 0.5·P(tie), on raw `tokens` (Studies 1–2) and raw `numbersearches` (Studies 3–5). Control is the reference for both C1 contrasts and advantaged for C2, so A > 0.5 means less effort in the focal arm. Variance of A is S₁₀/n_ref + S₀₁/n_focal, the sample variances (n − 1 divisor) of the placement values. A is pooled by inverse-variance equal effects with z, mirroring a common-effect model so that only the metric changes. The cell estimate is A − 0.5.
- **Cell anchor.** The anchor d and its interval limits mapped to the same scale by Φ(−d/√2) − 0.5. The mapping is the normal-theory equivalent and is inexact; it supplies the benchmark and w₀.
- **Contrasts.** Disadvantaged versus control, advantaged versus control, disadvantaged versus advantaged.
- **Reported cells (no rule).** Pooled A with the `T1-01` variance and t₄; per-study A; √2·Φ⁻¹(A) as a descriptive d-equivalent.
- **Gates.** M2, M3; every arm has at least two rows and each study's variance of A is finite and positive. Deterministic; no fallback.
- **Standing.** `equally_defensible`. Raw counts were preregistered, log-OLS came after review and the authors call negative binomial "the more suitable count model"; A is invariant to every monotone transformation.
- **Blinding.** `prior_informed`; origin includes `prior_knowledge`. Memo C declared it, because the prior report's pooled negative binomial extension bears on the same threat. The declaration is kept.
- **Estimand relation and role.** `changed_estimand` (no exact mapping to d); `separate`.
- **Rule.** Directional, `positive`, benchmark 0.5 of the mapped anchor.

### T1-08 (S8). Preregistered productive output in Studies 3–5

- **Claims.** C1 (cells `dis_ctrl`, `adv_ctrl`; both required) and C2 (cell `dis_adv`), on the real-effort studies. IDs: `p4_meta_{dis_ctrl,adv_ctrl,dis_adv}_d`.
- **Threat.** `score`, the number of correct searches, was a preregistered dependent variable for Studies 4 and 5 (SI Table 18) and is deposited, but appears in no table. The reason given is r = 0.91 with attempts (p. 7; SI p. 21). Output is attempts × accuracy, and the disadvantaged were slightly more accurate in the two large studies (+4.2 and +3.2 points against control; +4.3 against advantaged in Study 5, P = .074; SI Table 12), which offsets part of their lower attempt count.
- **Assumption challenged.** Attempts and correct output give the same condition contrasts.
- **Anchor.** Code line 151, `mixed z_effort i.cond if sample==1 & study>=3 || study:`, the standardised raw-attempts model for Studies 3–5 printed in SI Table 8. The log scale is not used because ln(`score`) is undefined at zero (2.2% of rows). The pooled negative binomial line 241 is not the anchor: `nbreg` does not accept `|| study:`, so it cannot be translated as written.
- **Sample.** `sample == 1`, `study` ≥ 3, `cond` observed.
- **After (single change).** The outcome becomes `score` standardised within study by the recovered rule. Model, sample, contrasts and inference are unchanged: `lme4::lmer(z ~ cond + (1 | study), REML = FALSE)`, normal reference, unadjusted contrasts, with disadvantaged − advantaged as a linear combination from the model covariance.
- **Reported cells (no rule).** The unstandardised pair (code line 205 and the same model for `score`); `MASS::glm.nb(y ~ cond + factor(study))` for attempts and for `score`; per-study OLS contrasts of standardised `score`; mean `percent` by study and arm.
- **Gates.** `lmer` raises no convergence warning for anchor or alternative. A singular fit with the study variance at zero is accepted and recorded, since outcomes standardised within study leave nothing for the intercept to absorb.
- **Fallback F1.** `glmmTMB::glmmTMB(z ~ cond + (1 | study), REML = FALSE)` for both anchor and alternative, a numerically equivalent maximum-likelihood backend. Trigger: the `lmer` convergence gate fails on a completed fit of either model.
- **Standing.** `equally_defensible`. Both counts were preregistered; attempts operationalise effort most directly, and correct output is what the simulated organisation receives.
- **Blinding.** `outcome_blind`, confirmed. The threat and specification come from SI Tables 12 and 18, paper pp. 3 and 7 and the schema. `intake/prior_knowledge.md` says nothing about `score`. Its statement that a pooled negative binomial extension weakens the smaller contrasts repeats what SI Table 21 prints and concerns attempts.
- **Estimand relation and role.** `changed_estimand` (outcome and study scope); `separate`, as the rubric requires for a deposited outcome the paper did not analyse.
- **Rule.** Directional, `negative`, benchmark 0.5 of the anchor contrast.
- **Caveat.** In Studies 3–5 alone the two smaller anchor contrasts are themselves imprecise, so each `score` contrast is read against the same-subset attempts contrast and not against the five-study claim. If an anchor contrast is not negative, the rule returns `indeterminate` for that cell.

## (c) How labels aggregate

Only core legs set claim labels, by the first matching rule of `rubrics/verdict_calibration.md`.

| Claim | Core leg | Cell logic | Reachable labels |
|---|---|---|---|
| C1 | `T1-01-C1` (`equally_defensible`) | `all` of `dis_ctrl`, `adv_ctrl`; the leg takes the weaker label | Qualified or Indeterminate; Untested if the anchor cannot be translated |
| C2 | `T1-01-C2` (`equally_defensible`) | `dis_adv` | Qualified or Indeterminate; Untested if infeasible |
| C3 | `T1-02-C3` (`equally_defensible`) | `all` of `adv_tnie`, `dis_tnie` | Qualified, Fragile or Indeterminate; Untested if infeasible |
| C4 | none | none | Untested |

- No claim can read Robust, because each has an unresolved threat.
- C1 and C2 cannot read Fragile from `T1-01`: its point estimate equals the anchor's, so the directional rule cannot return `does_not_hold`.
- Each scope sentence names the single threat its core leg tested. One check supports "withstood this threat", not "robust".
- The margins are descriptive benchmarks from this sample; a `weakened_smaller` label means "below half the anchor estimate here".
- `T1-03` to `T1-08` are reported beside the claims with their estimates and scope. They never change a label, and a changed-estimand result is never called a contradiction.

## (d) Contested choices and provisional positions

A position rests on method and design. It does not move because an estimate moved.

| ID | Original choice | Alternative | Claims | Provisional position | What would change it |
|---|---|---|---|---|---|
| B1 | Common-effect mini meta-analysis with a normal reference over five studies that differ in outcome and population | Heterogeneity-adjusted variance with t on k − 1 d.f. | C1, C2 | Equally defensible | Error if the translated workbook misstates the variance of its own estimator. Inferior if a consensus source is shown to cover syntheses of one's own k = 5 studies that differ by design. |
| B2 | KHB decomposition with one mediator slope for all conditions | Outcome model with a condition × mediator interaction and natural-effect formulas | C3 | Equally defensible | Inferior if consensus is shown that the interaction must be allowed by default in a randomised three-arm design with a bounded mediator. The size of the estimated interaction changes nothing. |
| B3 | Analytic sample conditions on a composite flag that includes manipulation-check and suspicion failures | All assigned workers with an observed outcome | C1, C2, C3 | Equally defensible | Release of exclusion reasons. Mostly pre-assignment screens would make the original preferred; mostly post-assignment exclusions would make it inferior. |
| B4 | Different mechanisms read from a significant against a non-significant direct effect and from two percentages without intervals | A direct test of the difference, with interval estimates of the shares | C3 | Inferior | Equally defensible if the passage is judged a hedged conjecture that makes no inferential claim. |
| B5 | Mediator scored as the endpoint difference per step | An interior-range slope that omits the saturated endpoints | C3 | Equally defensible | Error for the affected rows if the accounting shows the stored slope is not the stated formula (the 32.5 record, incomplete profiles). Original preferred if theory is shown to concern the whole range. |
| B6 | Single-mediator model that omits the co-manipulated reward level | Reward level entered beside the slope | C3 | Equally defensible | Inferior if level and slope are shown to be separately manipulable in this design, which the released fields cannot show. |
| B7 | Log-transformed attempts, adopted after review in place of the preregistered raw-count models and supported by information criteria compared across response scales | Raw counts, a count model, or a transformation-invariant effect | C1, C2 | Equally defensible | The scale choice has no decisive winner. The cross-scale AIC/BIC comparison is not a valid ground for it, and that part would be an Error if judged on its own. |
| B8 | Attempts reported and the preregistered count of correct searches left out | Correct searches as the outcome | C1, C2 | Equally defensible | Original preferred if the claims are read strictly as about effort. Inferior if they are read as about productive output (p. 6). |

## (e) Considered, not run

### Proposals and variants

| Proposal | Reason |
|---|---|
| MA-5: equivalence test for SC4 at ±0.20 SD | No informed margin. The generic small-effect benchmark is not defended for a category-size interaction on log effort, and a share of the paper's own effects is estimated from the same sample. SC4 stays untested; interactions with s.e. ≈ 0.21–0.22 SD cannot establish absence. |
| MA-5 companion: `cond × s5_majority` on the slope | Cannot discriminate. With a mediator-to-effort coefficient near 0.18, a one-SD re-coupling implies an effort shift below one standard error of the Study 5 interaction, and the exclusion restriction is doubtful. |
| MB-5: share of managers endorsing both competence and work outcomes | Fails the flip test for C4 as claimed. With standardised means of 1.18–1.60, a prevalence test against one half has no plausible outcome that contradicts the claim. The conjunction point is a limit on C4's wording. |
| MA-3 Leg 3B as its own check | In a linear model ρ* re-expresses the anchor's partial association and has no outcome against the claim. Reported inside `T1-06`. |
| MA-3: demographic-adjusted Studies 4–5 refit | Changes sample and adds nine covariates at once; the demographics do not measure the named confounders. |
| MA-1: stated-versus-real meta-regression; Paule–Mandel fallback | Five estimates in a 2-versus-3 split cannot discriminate; the label cell is closed-form and needs no fallback. |
| MA-1: REML random effects as the label cell | Changes weights and point estimate together with the variance. Reported inside `T1-01`. |
| MA-2: HC3 Wald tests; MB-4 as a second core check for C3 | HC variants in a large unclustered sample are theatre. No condition was shown under which a first-order interval for a product fails at n ≈ 940; the vulnerable quantity is the ratio, which `T1-04` handles. |
| MA-3: all-levels OLS slope | With five equally spaced levels it puts weight 0.8 on the endpoint difference, so it barely departs from the published score. |
| Leave-one-study-out; pooled negative binomial; study effects in KHB | Already reported (prior knowledge; SI Tables 9a, 17). |
| Tobit for the token ceiling | Censoring attenuates contrasts and cannot create them. |
| Equivalence tests for SC2 and for the advantaged direct effect | No informed margin; `T1-04` addresses the latter through a direct contrast. |
| De-duplication sensitivity | Without a participant key it would down-weight common legitimate responses. Duplicate groups are tabulated by study in the anchor audit. |
| Study 6: colour-label moderation, non-managers, ceiling shares | None can reverse means of 1.08–1.69 with n = 107. Averaging over a randomised label is the design's purpose. |
| Jacobian-adjusted information criteria as a check | The point bears on the justification for the log scale, not on a claim estimate. Recorded under B7. |

### External candidates

Agreement between a candidate and a memo is not independent support. All ten candidates are `outcome-blind`.

| ID | Answer | Detail |
|---|---|---|
| X-01 | Limit the data cannot test; already raised by a memo (MB-T13) | The screens in SI Figs 12–14 confirm the bundle. No category-neutral discretionary arm exists. Unresolved threat on C1. |
| X-02 | Limit the data cannot test; already raised by the memos (MA-T12, MB-T14, MC-T6) | Unresolved threat on C3. `T1-06` reports ρ* as a description. |
| X-03 | Already covered by a memo (`T1-05`, from MB-3) | Its per-step contrasts are added to `T1-05` as a reported table; the figures 9.57 and 4.90 follow from SI Table 7. The missing mapping from a rating step to the next search is an unresolved threat on C3. |
| X-04 | Already covered by a memo (`T1-03`, from MB-1 and MC-5) | The per-study, per-condition exclusion table is in `T1-03`. `T1-03` stays `prior_informed`. The Study 6 part is a limit: the 12 exclusions are unreleased. The one-person differences in N are Axis A items. |
| X-05 | Already covered by a memo (memo A's note under S2) | Line 271 has no study restriction and Study 1 has no mediator, so the sample is Studies 2–5. Anchor K reports n by study; `fig3_n` and the d.f. of 936 are reconciled under Axis A. `T1-02` reports a Studies 3–5 fit. |
| X-06 | Limit the data cannot test; already raised by the memos (MA-T15, MB-T15, MC-T14) | Unresolved threats on C4. |
| X-07 | Already covered by a memo (`T1-08`, from MA-4) for total correct searches; the rest is a limit | Accuracy on the compulsory first search needs search-by-search records, which are unreleased. SC2 stays untested. |
| X-08 | Cut | It concerns how the paper positions its contribution against earlier experiments. No code or schema evidence bears on it, no estimate behind a focal claim would change, and the cited studies could not be verified inside the packet. |
| X-09 | Limit the data cannot test; duplicate of X-01 | Unresolved threat on C1. The absence of a real manager and the guaranteed mTurk bonus are scope limits the authors' debriefing confirms (SI p. 48). |
| X-10 | Already covered by a memo; duplicate of X-03 | The endpoint point is `T1-05`. The compression of the endpoint score by a shift in level is `T1-06`. |

### Reproduction items passed to Step 3 (Axis A, no check)

- The Study 1 row flagged analytic without a condition (N = 101 against 102; 1,041 against 1,042).
- The main-text d = −0.25 for disadvantaged versus advantaged against −0.27 in SI Table 8.
- Fig. 3's N = 844 and the d.f. of 936 labelled Studies 3–5.
- Code lines 232 and 241, which apply `|| study:` to `poisson` and `nbreg`.
- `pwcompare … mcompare(bonferroni)` in code against unadjusted printed P values.
- Two SI Table 25 means (5.42, 5.69) outside the −3 to +3 range.

## (f) Dissent

Items 1–7 are the unresolved disagreements recorded in the shortlist. Items 8–12 are decisions taken in this plan.

1. **Standing of `T1-01`.** Memo A: `correction`, with REML random effects as the estimator. Memos B and C: `equally_defensible`, conditional on the original weights. Planned as the latter; REML is reported.
2. **Standing, estimand and inference of `T1-02`.** Memo A: `correction`, the mean of the two natural indirect effects, BCa bootstrap. Memo C: `equally_defensible`, the total natural indirect effect, delta method. Planned as memo C's; memo A's quantities are reported.
3. **A second core check for C3.** Memo B proposed joint-bootstrap inference on the indirect effects as core. It is a reported cell of `T1-02` and `T1-04`.
4. **SC4.** Memo A would test it at ±0.20 SD; memos B and C hold that no informed margin exists. Untested.
5. **C4.** Memo B proposed a joint-prevalence check; memos A and C proposed none. Untested.
6. **Value of ρ*.** Memo A treats it as a diagnostic leg; memo C holds that it adds little beyond the printed coefficient. Reported inside `T1-06` without a rule.
7. **`T1-05`.** Memo C regards mediator construction as a measurement note that cannot flip C3; memos A and B treat it as testable. Kept as separate.
8. **Standing of `T1-04`.** The shortlist lists it as a diagnostic without a standing. This plan sets `correction` for the inferential step, on cited consensus. The leg is diagnostic and separate, so no claim label depends on it.
9. **Label inference in `T1-06`.** The delta method sets the label, as in the anchor, so that only the model changes; the bootstrap interval the shortlist asks for is reported beside it. Memo A specified BCa.
10. **Gate in `T1-07`.** Memo C required at least 20 rows per arm. Study 3 has 68 rows in three arms, so that threshold could drop a study for a reason unrelated to evidence. The gate is at least two rows per arm with a finite positive variance.
11. **Anchor of `T1-08`.** Of the raw-scale Studies 3–5 specifications, the standardised one (line 151, SI Table 8) is the label anchor because its contrasts are in the units of the claims; the unstandardised pair (line 205) is reported.
12. **Study 5 mapping.** The shortlist promotes it as a gate on every anchor without a repair. It is planned as an audit that reports conflicts and opens a Tier 2 ticket, because a cell gate would discard evidence over an auxiliary field the original analysis never used.

## References for standing arguments

Gelman & Stern (2006), *The American Statistician* 60(4). Goh, Hall & Rosenthal (2016), *Social and Personality Psychology Compass* 10. Hartung & Knapp (2001), *Statistics in Medicine* 20. Imai, Keele & Yamamoto (2010), *Statistical Science* 25(1). IntHout, Ioannidis & Borm (2014), *BMC Medical Research Methodology* 14. Nieuwenhuis, Forstmann & Wagenmakers (2011), *Nature Neuroscience* 14. Röver, Knapp & Friede (2015), *BMC Medical Research Methodology* 15. Valeri & VanderWeele (2013), *Psychological Methods* 18. VanderWeele (2015), *Explanation in Causal Inference*, Oxford University Press. Bibliographic details are from the memos and from memory and were not verified inside the packet; no DOI is given.
