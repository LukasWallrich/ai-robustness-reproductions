# Design memo: arechar-2023-nhb (2A-inference)

Sources read: `intake/paper.pdf`, `intake/supplement.pdf` (including the pre-registration on Supplement PDF p. 3), `intake/codebook/Codebook.pdf`, `intake/claims.md`, `intake/targets.yaml`, `intake/prior_knowledge.md`, `dossier/schema_summary.md`, `dossier/code_static/` (`230412 CR.do`, `CovidCountryAUC.Rmd`, `bootstrap_fns.R`, `SCREENING.md`), `env/ENVIRONMENT.md`, `env/packages.json` and both rubrics. No study data were opened or run. Do-file line numbers refer to the screened copy, `dossier/code_static/230412 CR.do`.

**Blinding.** All five proposed checks are `outcome_blind`. Each comes from the design, the code, the schema or the pre-registration. `intake/prior_knowledge.md` was read. Its items (the competing-interests correction; the I4R comment's reproduction notes on Stata edits, naming and the pre-registration mapping) did not inform any check.

---

## Part 1. Three-level threat scan (pre-narrowing)

### Level 1: data processing

**T1. Inattentive responders are retained (C1, C2).** AttentionCheck1 comes before the rating task (Supplement PDF pp. 4–5 questionnaire). Participants who failed it were allowed to continue (Table S2 note). The release shows that 22.75% of those reaching it failed (schema: `pass_Attention1` floor share). The pre-registration excludes only screener failures. Careless responding lowers discernment and also pushes CRT scores down and Likert answers towards random values, which can create ID–discernment associations. The paper's own attentiveness association (b = 0.040, PDF p. 3) shows that response quality is linked to the outcome. → **Check 4.**

**T2. Ceiling-heavy Likert predictors and extreme response style (C1(b), C2(a)).** `imp_accuracy` has 47.5% of responses at its maximum, `cues` 44.5% and `WVS250` 39.3% (schema). Each enters as a linear per-SD z-score (do-file l. 48–53). The authors report that more extreme answers on "nearly all Likert scale measures" predict better discernment (Supplement Fig. S7, PDF p. 26). On a 6-point outcome, endpoint users also produce larger true-minus-false gaps. A response-style confound is therefore plausible for the ceiling items. It could be tested by adding an extreme-response index built from unrelated items (`imp_surprising`, `imp_interesting`, `imp_funny`, `imp_pol_aligned`, `risk`, `trust`) × veracity. That check would be a separate diagnostic. It is not proposed here for lack of a slot; it can be promoted.

**T3. A nominal belief item is entered as a linear score (SC3).** `believe` is coded 1 = does not believe, 2 = does not know, 3 = takes no stance, 4 = believes (codebook item 90). It is z-scored and used as a linear predictor (do-file l. 48, l. 127). Placing "no stance" between "unsure" and "believer" is arbitrary. The belief-in-God association (b = −0.015, z = 3.31, PDF p. 4) is repeated in the Conclusion. A believer-versus-other dummy would test it as a separate diagnostic of a secondary claim. Not proposed; promotable.

**T4. Bounded ordinal outcome analysed as interval (C1, C3).** The 1–6 ratings have 27.8% of responses at the floor and 14.8% at the ceiling (schema). Interactions on a bounded scale are not invariant to monotone rescaling. A cumulative-link refit is possible, but it moves the estimand to a latent scale (`changed_estimand`, so never core) and is costly with crossed dependence. Not proposed.

**T5. Listwise deletion differs across the Fig. 3 models (C1, C2).** Each model drops participants who lack the individual difference or a control. All measures come after the rating task. Only 806 participants rated partially (schema), so dropout after the task is small and unlikely to flip a claim.

**T6. Coding slip in an extremity term (supplementary only).** `xrisk = abs(trust - 5)` (do-file l. 63) builds risk extremity from `trust`. It affects only Supplementary Fig. S7, not any focal claim. Record it for Axis B. It cannot flip a claim.

### Level 2: analytical good practice and inference

**T7. The shared headline sample is ignored when pooling countries (C1, C2, C3).** All 16 countries rate the same 45 headlines (schema: "the same headline identifiers recur across countries"). Each per-country model clusters on headline, which treats headlines as sampled (do-file l. 137, 228). The DerSimonian–Laird pooling (`metan … random`, l. 138, 231, 234) then treats the 16 estimates as independent. Headline-specific components therefore average out over countries when they should not. Headline heterogeneity in the treatment effect is large and systematic: across headlines the prompt effect correlates r(43) = 0.908 with perceived accuracy (PDF p. 5). This matters most where between-country τ² is near zero (Tips: I² = 0). → **Check 1.**

**T8. The ratio-scale SE treats its denominator as fixed (C3).** Fig. 5a/d and the printed b = 0.171 / 0.076 are per-cent effects, b6/b1 and b7/b1, with SE = se(b6)/b1 (do-file l. 229–234). This ignores Var(b1) and Cov(b6, b1), which the delta method requires. It is also a departure from the pre-registered raw-scale b6/b7 (Supplement PDF p. 3). This is a demonstrable variance error. Under plausible values (per-country baseline sharing discernment with z ≈ 4–8), per-country SEs would rise by roughly 10–15%, so it is unlikely to flip C3 unless some country's b1 is near zero. Promotable as an Axis-B `correction` if a slot is free.

**T9. DL with Wald z and k = 16 (all meta-analytic claims).** Hartung–Knapp–Sidik–Jonkman (HKSJ) or REML intervals are preferable with heterogeneity (Prompt I² = 0.744). Every focal z is at least 4.30, however, and a t₁₅ reference cannot move p above .05 at that size. Unlikely to flip. Not proposed.

**T10. Small-cluster CR1 within countries (C1, C2 per-country statements).** There are 45 headline clusters per country, split 15 true / 30 false. Two-way CR1 is mildly anti-conservative for veracity-linked contrasts. This bites only on per-country inference (Check 2 keeps the anchor SEs and says so). It is unlikely to flip the meta-analytic claims.

**T11. No headline-sampling uncertainty for the crowd AUCs (C4).** The AUCs are computed on one fixed set of 15 true and 30 false headlines. The only intervals in the code are quantiles over crowd draws (Rmd l. 58). The claimed threshold crossings ("in all countries … over 80%") are therefore asserted for 16 noisy estimates with no inference. With 15 true items, a headline-level SE near 0.05 is likely. → **Check 3.**

### Level 3: alignment of test and theory

**T12. Conjunction claims rest on point-estimate signs (C1, C2).** "In every country", "in all countries" and "in most countries" (abstract; PDF pp. 3–4) rest on per-country point estimates shown only as dots (Fig. 3; Supplement Fig. S5a). There is no per-country inference. A per-country z is roughly the meta-analytic z divided by four (2–4 for most measures), so several per-country intervals probably include zero. → **Check 2.**

**T13. SC2 mechanism via a ratio with a shared term.** Fig. 5b correlates y = b6/b1 with x = b5 (accuracy minus sharing discernment); see do-file l. 238–243. Both contain b1, the baseline sharing discernment. A constant absolute prompt effect would still give y ∝ 1/b1 and x ∝ −b1, so the two correlate positively without any mechanism (spurious correlation of ratios). The pre-registration said to relate the raw b6 to b1 and b5. Fig. 5c (r(43) = 0.908, l. 247–258) pools true and false headlines, so the veracity contrast alone can drive the correlation. → **Check 5.**

**T14. Reactivity of the post-task motivation item (C1(b)).** `imp_accuracy` is asked after 20 accuracy judgements in the Accuracy condition. Answering it after an accuracy task may make it reactive. Condition is randomised, so comparing its distribution between the Accuracy and Sharing conditions would show reactivity. It is unlikely to reverse the association by itself. Not proposed.

**T15. Construct and scope limits that the release cannot test (C1–C4).** Sharing is hypothetical, and the release has no record of real shares. Headline familiarity and translation equivalence vary by country. Samples are quota convenience samples. The pre-registered "trial number" moderator cannot be built: the release has no presentation order (schema). All of these belong in `unresolved_threats` where they bear on scope (the authors' own caveats, PDF p. 9).

**Absence claims.** The secondary absence claims are: no association for generalized trust (b = 0.004, CI −0.001 to 0.008), income equality or moral relativism (SC3); no individual-difference moderation of the interventions (SC5); and no heterogeneity in the Tips effect (C3, I² = 0). No informed smallest effect size of interest (SESOI) exists for a veracity × z-scored-trait interaction on the 0–1 rating scale. Nor is there a defensible prior for τ in this paradigm. No equivalence or Bayes-factor check is proposed. These remain untested for that reason.

---

## Part 2. Proposed checks

Shared conventions:
- **Anchor.** Every check is compared with the translated rerun of the original Stata specification (`anchor_mode: "translated"`), not with the printed number.
- **Margin.** Where a margin δ is needed and the paper states none, δ = 0.5 × |anchor meta-analytic estimate| for that statistic. This is a descriptive margin under `rubrics/verdict_calibration.md` ("below half the estimate in this sample"), never a claim of "no meaningful effect".
- **Per-country inference.** Per-country intervals use normal 95% bounds from the anchor two-way clustered SEs, matching what `metan` receives.

### Check 1: account for the shared headline sample when pooling across countries

- **Claims and statistics.**
  - C1: `p3_pref_thinking_b/z/p/ci_lo/ci_hi`, `p3_crt_*`, `p4_imp_accuracy_*`, `p4_evidence_cues_*`.
  - C2: `p4_democracy_*`, `p4_ind_resp_*`.
  - C3: `p5_prompt_b/z/p/ci_lo/ci_hi`, `p5_tips_*`.
  - The `s7_*_p` values are the same models and are reported alongside.
- **Threat and evidence.** This is T7. The same 45 headline identifiers appear in every country (schema). Per-country models cluster on `item_num` (do-file l. 137 and the parallel C1/C2 blocks; l. 228 for C3). `metan … random` (l. 138, 231, 234) treats country estimates as independent. A headline's idiosyncratic contribution to a coefficient (for example, how strongly a particular false headline attracts low-CRT raters, or how much the prompt reduces its sharing) recurs in all 16 countries. Under independent pooling its variance is divided by about 16 instead of being kept. Fig. 5c (r(43) = 0.908) shows that headline-level heterogeneity in the prompt effect is large and shared across countries.
- **Single change.** The cross-country covariance of the country estimates induced by common headline clusters is added to the variance of the pooled mean. The point estimate, the DL weights and τ² are kept from the anchor.
- **Full effective specification.**
  - Per-country models are exactly as in the anchor, by OLS on the 0–1 rescaled rating (l. 94):
    - C1/C2: Accuracy condition only, `rating ~ real*z + real*zcollege + real*zage + real*zage² + real*zfemale + real*zses + real*zses²` (l. 137).
    - C3: all conditions, `rating ~ real*prompt + real*tips + real*justacc` (l. 228).
  - The anchor two-way vcov V_ii (participant + headline − intersection, with the anchor translation's small-sample factors) is unchanged on the diagonal.
  - For country i and headline h, compute the influence of headline h on the target coefficient: u_ih = [ (X_iᵀX_i)⁻¹ Σ_{r∈i,h} x_r e_r ]_t.
  - Off-diagonal covariance: M_ij = √(f_i f_j) Σ_h u_ih u_jh, where f_i is the anchor's headline-component small-sample factor. Participants and ratings never span countries, so the participant and intersection components contribute nothing off the diagonal.
  - For the C3 per-cent scale, keep the original fixed-denominator convention: M_ij / (b1_i b1_j), with diagonal (se_i/b1_i)². T8 challenges this convention; it is kept here so that only one thing changes.
  - Pooled SE: SE₁ = √(Σ_i Σ_j w_i w_j M_ij + τ̂²_DL Σ_i w_i²) / Σ_i w_i, with w_i = 1/(v_i + τ̂²_DL) from the anchor.
  - Interval and test: b_anchor ± 1.96·SE₁; two-sided z test.
- **Cells.**
  - A0: anchor, the independent DL fit.
  - A1: shared-headline covariance as above. This is the core cell.
  - A2 (diagnostic only): `metafor::rma.mv(yi, V = M, random = ~1 | country, method = "REML")`, a generalised least squares (GLS) re-weighting. It changes the estimator as well, so it cannot be core.
  - Also report SE₁/SE₀ and the mean implied cross-country correlation.
- **Standing: `correction`.**
  - The design shares the headline sample by construction.
  - The authors' own first stage treats headlines as a sampled clustering dimension. Within that inferential target, the second stage's independence assumption is false, not just debatable.
  - Ignoring dependence among effect estimates that share a sampling unit understates pooled uncertainty: Gleser & Olkin on dependent effect sizes; Hedges, Tipton & Johnson (2010); for stimulus sampling, Judd, Westfall & Kenny (2012).
  - The only coherent alternative is fully fixed-stimulus inference. That would also remove the per-country headline clustering, and the authors did not choose it.
  - If the cull judges this argument incomplete, the check falls to `equally_defensible`.
- **Estimand relation.** `same_estimand`: same coefficients, same weights, same point estimate; only the variance changes.
- **Rule** (directional, Axis C table).
  - δ = 0.5 × |anchor| (descriptive). w₀ is the anchor CI width.
  - The estimate equals the anchor, so b ≥ δ always holds and `does_not_hold` cannot occur.
  - `holds` if lo > 0 in the claimed direction (C2 individual responsibility is oriented negative).
  - `weakened_uncertain` if the interval includes 0 and its width is at most 1.5 w₀; `indeterminate` if it is wider.
  - Each statistic is its own core leg. C1 has four legs, C2 two and C3 two (C3-A Prompt, C3-B Tips).
- **Gates and fallbacks.**
  - *Score gate.* f_i Σ_h u_ih² must reproduce the anchor's headline component of V_ii within the deterministic tolerance max(1e-10, 1e-8 × |value|). On failure the check is not run (score construction error); fix and rerun the same specification.
  - *PSD gate.* The 16 × 16 matrix M (per statistic) must have a minimum eigenvalue ≥ −1e-12 × its maximum eigenvalue. Trigger: a negative eigenvalue below that bound on a completed computation. Fallback: set negative eigenvalues to zero (Cameron, Gelbach & Miller 2011) and record it.
  - Retained assumption: τ̂²_DL comes from the anchor. Positive cross-country covariance biases DL τ² downwards, so A1 is, if anything, lenient to the claim.
- **Packages.** `fixest` or base `lm` with `sandwich` (`estfun`, `bread`) for scores and the anchor vcov; `metafor` (`rma`, method "DL"; `rma.mv` for A2); `dplyr`, `tidyr`.
- **What a sceptic concludes.**
  - *Holds:* pooled significance survives treating the 45 headlines as a sample shared by all countries. The "generalises across countries" inference does not rest on counting the same headlines 16 times.
  - *Weakened or indeterminate (most likely for Tips, z = 4.30, τ² ≈ 0, and for individual responsibility, z = 4.63):* the pooled effect is established for these 45 headlines but not for COVID headlines in general. The cross-country precision was overstated.
- **Expected duration.** About 45 minutes (eight models; the C3 model has 676,605 ratings across 16 countries).

### Check 2: per-country inference for "in every country", "in all countries" and "in most countries"

- **Claims and statistics.** C1: all four measures (`p3_pref_thinking_*`, `p3_crt_*`, `p4_imp_accuracy_*`, `p4_evidence_cues_*`), each asserted "in every country". C2(a): `p4_democracy_*`, "in all countries". C2(b): `p4_ind_resp_*`, "in most countries". These statements have no printed per-country targets; the check uses the anchor's per-country coefficients behind Fig. 3 and Supplement Fig. S5a.
- **Threat and evidence.** This is T12. The country qualifiers are read from the signs of point estimates (Fig. 3 small dots; claims.md "How the parts combine"). A claim that an association holds in each of 16 countries is a claim about 16 parameters. Signs of point estimates provide no error control. The meta-analytic z values (8.8–17.3; 4.6 for individual responsibility) imply per-country z values of roughly 2–4.
- **Single change.** Replace sign-counting with per-country inference on the anchor estimates.
  - "Every" and "all" (r = 16) are tested as an intersection–union test: the conjunction holds at α if every country rejects at α (Berger 1982). No multiplicity adjustment is needed for a single conjunction.
  - "Most" (r = 9 of 16, read as more than half) uses the Simes-based partial-conjunction p-value of Benjamini & Heller (2008), p^{9/16} = min_{i=1..8} [(8/i) · p_(8+i)], on one-sided p-values in the claimed direction. Simes is valid here because positive dependence (shared headlines) satisfies positive regression dependence on a subset (PRDS).
- **Full effective specification.**
  - Per-country b_i and se_i exactly as the anchor passes them to `metan` (models from l. 137 for C1/C2), so per-country CR1 is retained (T10 not addressed).
  - Two-sided 95% normal intervals, equivalent to one-sided α = .025 per country.
- **Cells.**
  - A0: anchor sign count.
  - A1 (core): per-country intervals with the rule below.
  - A2 (diagnostic, `changed_estimand`: the population of countries): 95% random-effects prediction interval μ̂ ± t₁₄ √(τ̂² + SE(μ̂)²) (Higgins, Thompson & Spiegelhalter 2009; Riley, Higgins & Deeks 2011), plus empirical-Bayes country estimates from `metafor::blup`. A2 is also reported for C3-A and C3-B as the only quantified reading of "generally positive … across countries". It is never a leg for C3.
- **Standing: `equally_defensible`, core.** Unpooled per-country inference is the literal reading of "in each of these 16 countries". A competent analyst could instead read the qualifier through the random-effects model (A2), which borrows strength across countries. Neither is decisively superior, and the original used neither.
- **Estimand relation.** `same_estimand`: the per-country coefficients of the original models, with an inference layer added.
- **Rule (locked).**
  - δ = 0.5 × |anchor pooled estimate| for that measure (descriptive). Each country interval is the anchor interval, so its width equals w₀ and the width condition is always met.
  - Per-country label:
    - `holds`: lo > 0 in the claimed direction.
    - `weakened_uncertain`: the interval includes 0 and reaches δ.
    - `does_not_hold`: hi < 0, or the interval includes 0 and stays below δ.
  - "Every"/"all" legs (C1 × 4, C2(a)): the weakest of the 16 country labels.
  - "Most" leg (C2(b)):
    - `holds` if p^{9/16} < .025.
    - `does_not_hold` if at least 8 countries are `does_not_hold` under the per-country rule, so that no majority in the claimed direction is possible.
    - Otherwise `weakened_uncertain`.
- **Gates and fallbacks.** Deterministic, with no fallback. If an anchor per-country fit fails, that country is infeasible and the leg is `indeterminate`, with the cause reported.
- **Packages.** `metafor` (`rma`, `predict(..., addpred)`, `blup`); base `stats`.
- **What a sceptic concludes.**
  - *Holds:* the country-by-country wording is supported inferentially.
  - *`weakened_uncertain`* (expected for several measures): the pooled association is clear, but "in every country" should become "positive on average, and consistently signed, across countries". The data cannot confirm the association in each country separately.
  - *`does_not_hold`* (a country with an estimate clearly against or near zero): the universal wording is wrong for that country. The claim is Fragile under this reading.
- **Expected duration.** Minutes once the anchor per-country estimates exist.

### Check 3: headline-sampling uncertainty for the crowd-accuracy thresholds

- **Claims and statistics.** C4: `p8_crowd_k_all` / `p8_crowd_auc_all` (k = 10, AUC > 0.80 in all countries) is the leg. `p8_crowd_k_most` / `p8_crowd_auc_most` (k = 15, AUC > 0.90 in "almost all") is reported descriptively.
- **Threat and evidence.** This is T11. The AUC per country is computed on one set of 15 true and 30 false headlines (Supplement Section 1.4, PDF p. 11; Rmd l. 20–47). The reported intervals (Rmd l. 58) are quantiles over crowd draws on that fixed set, so headline-sampling variability is absent. The wording is general: "differentiate true from false headlines with high accuracy in all countries"; crowdsourcing "not restricted to the United States" (PDF p. 8).
- **Single change.** Add a headline-level standard error for each country's expected AUC at the claimed k. The original estimand (AUC averaged over random crowds of size k, with crowds sampled with replacement and independently per headline from that country's Accuracy-condition ratings) is unchanged.
- **Full effective specification.**
  - Ratings: Accuracy condition (`Condition == 3`), raw 1–6, per country; truth labels are items 31–45 (Rmd l. 31).
  - E[AUC] is a mean over true–false pairs of P_ij = Pr(μ̄_i > μ̄_j) + 0.5 Pr(μ̄_i = μ̄_j). Expectation is linear, so the expected AUC is the average of P_ij over the 450 pairs.
  - Estimate P_ij for k ∈ {10, 15} from M = 20,000 independent crowd means per headline (seed 20261211). Monte Carlo SE per pair ≤ 0.0035; on the averaged AUC it is about 0.0002.
  - Headline-level variance uses the DeLong structural components on P: V10_i = mean_j P_ij and V01_j = mean_i P_ij. Var = s²(V10)/15 + s²(V01)/30. The interval is AUC ± 1.96 SE, clipped to [0, 1].
  - Cross-check: stratified headline bootstrap (15 true and 30 false drawn with replacement; B = 10,000; same seed), percentile interval. It is reported, not used for the label.
- **Cells.**
  - A0: rerun of the original bootstrap (1,000 iterations, `set.seed(3456)` as in `bootstrap_fns.R` l. 9).
  - A1: the pair-matrix expected AUC (must match A0, see gates) with DeLong headline-level intervals. This is the core cell.
  - A2: bootstrap cross-check.
- **Standing: `equally_defensible`, core.** Describing these 45 headlines is a defensible reading. Treating them as a sample of COVID headlines, which matches the paper's general wording, is equally defensible. The original gave no inference at all.
- **Estimand relation.** `same_estimand`: the same expected AUC per country and k, with uncertainty added.
- **Rule (locked).**
  - The margin is the paper's own threshold, 0.80 at k = 10; it is fixed and sourced from PDF p. 8.
  - Leg label: `holds` if all 16 lower bounds exceed 0.80; `does_not_hold` if any country's upper bound is below 0.80; otherwise `weakened_uncertain`.
  - The anchor has no headline-level interval, so w₀ is undefined and the width condition is replaced by this locked mapping.
  - k = 15 / 0.90: report the number of countries whose lower bound exceeds 0.90 and the number whose point estimate does. "Almost all" is unquantified by the authors, so no label is assigned.
- **Gates and fallbacks.**
  - *Anchor gate:* the A1 expected AUC must agree with A0 within 3 × √(mcse₀² + mcse₁²) per country and k. On failure, record the disagreement; the check is not run until the pair matrix is corrected.
  - No statistical fallback.
  - Retained assumption: the rater pool per headline is treated as fixed, so A1 slightly understates total uncertainty.
- **Packages.** Base R; `AUC` (`roc`/`auc`, anchor rerun); `purrr`, `dplyr`, `tidyr`, `plyr` (anchor `rdply`).
- **What a sceptic concludes.**
  - *Holds:* small crowds identify these kinds of headlines with high accuracy in every country, even allowing for which headlines were chosen.
  - *`weakened_uncertain`:* the 80% threshold is met on these headlines, but 45 items cannot establish it for each country. The strongest supported sentence becomes "high on average across countries", with the per-country thresholds uncertain.
  - *`does_not_hold`:* at least one country is credibly below 80% at k = 10.
- **Expected duration.** About 20 minutes (16 countries × 2 values of k × 45 headlines × 20,000 draws).

### Check 4: excluding participants who failed the pre-task attention check (separate)

- **Claims and statistics.** C1: `p3_pref_thinking_b`, `p3_crt_b`, `p4_imp_accuracy_b`, `p4_evidence_cues_b`. C2: `p4_democracy_b`, `p4_ind_resp_b`. Each with z, p and CI.
- **Threat and evidence.** This is T1. AttentionCheck1 sits after the screeners and before the rating task (questionnaire, Supplement PDF pp. 4–5). Failures were allowed to continue (Table S2 note). 22.75% failed (schema). The pre-registration excludes only screener failures. Inattentive responding plausibly lowers both discernment and the quality of each trait measure. For the ceiling-heavy items (T2), random answers sit below the attentive modal response. Both mechanisms can produce positive associations unrelated to analytic style or motivation.
- **Single change.** Restrict the analytic sample to `pass_attention1 == 1`.
- **Full effective specification.** Everything else is as the anchor:
  - The same z-scores, computed within country on `pass_attention1 != .` (l. 49–51), so the units per SD remain the anchor's.
  - Same controls and their veracity interactions; same two-way clustering; same DL pooling.
  - The filter is pre-treatment and pre-outcome; it is not a post-treatment condition.
- **Cells.**
  - A0: anchor.
  - A1: attentive-only.
  - Per-country analytic n is reported for both.
- **Standing and role.** `equally_defensible` as a data-quality choice. Excluding attention-check failures is common practice, but it alters sample composition (Berinsky, Margolis & Sances 2014). Because it changes the population, the estimand relation is **`changed_estimand`** and the role is **`separate`**. It never changes a claim label.
- **Rule.** Directional, with δ = 0.5 × |anchor| (descriptive), w₀ the anchor width; labels from the Axis C table. They are reported beside C1/C2 as a diagnostic of response quality.
- **Gates and fallbacks.** A model is fitted only if a country has at least 100 attentive Accuracy-condition participants with ratings. Trigger: n below 100 in that country. Fallback: that country is omitted from that cell's pooling and the omission is reported. No other fallback.
- **Packages.** Those of the anchor (`fixest` or `sandwich`), plus `metafor`.
- **What a sceptic concludes.**
  - *Estimate stays at or above δ with lo > 0:* careless responding does not account for the associations; the analytic-style and motivation readings gain support.
  - *Estimate falls below δ:* more than half of the sample association is carried by inattentive participants. The construct interpretation of C1/C2 (cognitive style or accuracy motivation, rather than response quality) is weakened, especially for the self-report items. The CRT item serves as the least response-style-sensitive comparison.
- **Expected duration.** About 15 minutes.

### Check 5: SC2 mechanism evidence without ratio coupling (separate diagnostic)

- **Claim.** SC2 (`intake/claims.md`): "the magnitude of the prompt effect across countries is strongly positively correlated (r(14) = 0.762) … with the disconnect", and, across headlines, r(43) = 0.908 (PDF p. 5). The authors present these as support for "the hypothesized mechanism whereby the prompt improves sharing quality by shifting attention to accuracy".

**Leg 5a (Fig. 5b).**
- *Threat.* This is T13. Per country, y = b6/b1 (l. 239) and x = b5 (`_b_IreaXjusta_1`, l. 241); b5 is accuracy discernment minus sharing discernment b1. If the prompt raised discernment by the same absolute amount everywhere, y would still scale with 1/b1 and x with −b1, giving a positive correlation with no mechanism behind it (Pearson's spurious correlation of ratios; Kronmal 1993). The pre-registration (Supplement PDF p. 3) specifies relating the raw b6 to b1 and b5.
- *Single change.* Replace y with the raw b6, the pre-registered coefficient.
- *Full specification.* b5_i and b6_i from the anchor C3 model (l. 228). Pearson r with a Fisher-z 95% CI (df = 14), as in `ci2 …, corr`.
- *Cells.*
  - A0: anchor r (printed 0.762).
  - A1: r(b5, b6).
  - A2: mechanical benchmark r(b5_i, κ/b1_i), with κ the DL-pooled raw b6. This is the correlation the ratio construction produces when the absolute effect is constant.
  - A3: split-half. Sharing-condition participants within each country are split at random (seed 20261212); b5 uses half 1 as control and b6 uses half 2. This removes the sampling noise that x and y share through b1.
  - A4: the pre-registered joint regression b6_i ~ b1_i + b5_i (OLS, df = 13), reporting the b5 coefficient.

**Leg 5b (Fig. 5c).**
- *Threat.* The item-level r(43) = 0.908 (l. 247–258) pools 15 true and 30 false headlines. The veracity contrast alone (the prompt lowers sharing of false headlines more than true ones, which is already C3) can produce a large correlation.
- *Single change.* The partial correlation of `promptEffect` with `perceivedAcc` controlling for `real`, i.e. the within-veracity association (df = 42), computed on the same item-level collapse.

**Applies to both legs.**
- *Standing.* `diagnostic`, role `separate`, targeting a secondary claim. It never alters a focal label.
- *Rule.* Directional on r, with δ = 0.5 × anchor r (0.381 for 5a, 0.454 for 5b; descriptive) and w₀ the anchor Fisher-CI width. Labels from the Axis C table. A2 is a descriptive benchmark with no label.
- *Gates.* None beyond the anchor reproducing r within printed rounding (Axis A). No fallback.
- *Packages.* Base `stats` (`cor`, `cor.test`, `lm`); `metafor` for κ.
- *What a sceptic concludes.*
  - *A1 and A3 hold and A2 is well below A0:* countries with a larger accuracy–sharing gap really do gain more from the prompt in absolute terms, and the mechanism evidence stands.
  - *A1 or A3 weakens and A2 approaches A0:* the printed 0.762 is largely an artefact of dividing by b1, and Fig. 5b adds little evidence for the attention mechanism.
  - *Leg 5b:* a near-zero within-veracity correlation would mean Fig. 5c restates the main treatment effect rather than showing that perceived accuracy governs it.
- *Expected duration.* Under 10 minutes.

---

## Considered but not proposed, and threats the data cannot test

- **Not proposed for lack of a slot; promotable on the cull's judgement.**
  - The delta-method SE for the ratio-scale C3 effects (T8). It is a demonstrable error with a probably small effect.
  - The extreme-response-style control for the ceiling-heavy Likert predictors (T2).
  - The believer dummy for SC3 (T3).
- **Not proposed because they fail the flip screen or change the estimand.**
  - HKSJ or REML pooling (T9).
  - Small-cluster corrections to per-country CR1 (T10).
  - Ordinal refits (T4).
  - Listwise-deletion audit (T5).
  - The `xrisk` slip (T6), which belongs in the Axis B notes.
- **Untestable from the released files** (for `unresolved_threats` where they bear on scope):
  - Actual sharing behaviour.
  - Headline familiarity and translation equivalence by country.
  - Representativeness of social-media users.
  - The pre-registered trial-number moderator (no presentation order released).
  - Pre-CSV screening and deduplication (no raw Qualtrics export).
- **Absence claims** (SC3 trust, income equality and moral relativism; SC5; Tips heterogeneity): no informed SESOI or defended prior exists on this scale, so none is tested.

**Shared assumptions across checks.**
- Checks 1, 2 and 4 keep the per-country two-way CR1 SEs.
- Check 1 keeps the anchor DL τ² and the fixed-denominator ratio SE that T8 challenges.
- Check 2's unpooled reading ignores the cross-country covariance that Check 1 adds. That covariance does not affect per-country intervals.
- Check 4 keeps the linear per-SD functional form that T2 and T4 question.

STATUS: ok
