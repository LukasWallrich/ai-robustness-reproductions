# Tier 1 plan: Pennington et al. (2020), Step 2B

The plan locks eight checks, T1-01 to T1-08, which are the shortlisted checks S1 to S8 in the same order. Eight legs are core and five are separate. No external candidate reached this step, and no package is added to the pinned environment. Page numbers are manuscript pages unless marked as registration pages.

## Decisions to review

- **C3 is split in two.** C3-A is the abstract's finding that the condition RTs are internally consistent ("α > .79") and superior to other paradigms. C3-B is the abstract's conclusion that the task is "a highly reliable method for assessing alcohol-related attentional bias" (p. 2). The paper asserts both, and offers Table 1 as the evidence for both. The split lets T1-05 test each part against its own target.
- **T1-05 is core for both parts, and a `correction` for C3-B.** The paper measures alcohol-related attentional bias (AB) as a difference between two condition means (pp. 10–11) and reports reliability only for the condition RTs. The reliability of a difference score is a different quantity, given by a known formula. It cannot exceed the larger condition reliability when the conditions correlate positively, and it can be far lower when they correlate strongly. If the index falls short, C3-B reads Not supported.
- **T1-05 is `outcome_blind`.** `intake/prior_knowledge.md` names "measurement reliability" as one theme of a 2021 methods review and reports no result or critique about the reliability of this study's AB score. The threat is stated in `intake/claims.md` itself and follows from the manuscript. Memo C read the same file as informing the concern; that reading is recorded as dissent. Under `correction` standing the role would be core either way, so the choice affects only the disclosure in the scope sentence.
- **T1-05's rule is centred on .70 with a margin of .09**, against the shortlist's provisional preference for a rule on .79 alone. The .79 rule needs the whole interval above the bound, which the paper's own lowest coefficient (.79) could not satisfy, and it has no executable form. The adopted rule needs the estimate at or above .79 and the interval above the conventional minimum of .70.
- **T1-01 stays `equally_defensible`.** Omitting a counterbalanced order factor is unbiased under balance and loses only power. No memo shows a consensus that calls it invalid for this design.
- **The superiority comparison ("outperformed 69%") has no check.** File S2 holds the comparator inputs and is not in the design packet, so no specification could be locked on its content. C3-A is marked `partial` for this reason. A check would need S2 in a design packet before the lock.
- **Every claim can read at most Qualified.** Each carries at least one necessary test that the data cannot support (two bottle pairs, questionnaires always first, unreleased comparator data).
- **One decode gate serves T1-03, T1-05 and T1-06.** It passes when at least 99% of the 792 participant × beverage × presence cells match the released values and no participant has more than two mismatching cells.
- **T1-06's labelled model has display intercepts only.** Target positions were matched across target types (p. 9), so a display intercept counts matched position variance as noise and makes the interval conservative. A position-adjusted model is reported beside it.

## (a) Claims, logic, availability and coverage

### Focal claims

| ID | Claim | Logic | Availability | Core legs | Separate legs |
|---|---|---|---|---|---|
| C1 | Drinkers find alcoholic targets faster than matched non-alcoholic targets (pp. 2, 11) | Holds if the mean of non-alcoholic minus alcoholic correct-trial RT, averaged over presence, is positive | open | T1-01, T1-03, T1-06 | T1-08 |
| C2 | Higher AUDIT scores predict a larger AB score (pp. 2, 12) | Holds if the slope of the AB score on AUDIT total is positive | open | T1-01, T1-02, T1-03 | T1-04, T1-07, T1-08 |
| C3-A | Trial RTs within each Target × Presence condition are internally consistent above .79, and more so than in most earlier visual-probe and Stroop studies (pp. 2, 11, 14) | Holds if internal consistency is at least .79 in all four conditions; the superiority component is not tested | partial | T1-05 | none |
| C3-B | The task's index of alcohol-related AB, the score used in C1 and C2, is highly reliable (pp. 2, 13, 17) | Holds if the internal reliability of the AB difference score reaches the paper's bound of .79 | open | T1-05 | none |

No dataset is restricted or exempted; the paper states no exemption, and `dossier/schema_summary.md` lists none. C3-A is `partial` because the comparator studies' participant data, the original Cocron run and the original Table 1 input matrices and settings are not in the release.

The claim split follows the paper's wording. The Findings sentence reports "excellent reliability (α > .79), superior to other paradigms" for RT (Table 1 is titled "for RT"). The Conclusions sentence, p. 13 ("the high reliability and validity of this measure of alcohol-related AB") and p. 17 ("a reliable and valid experimental measure of alcohol-related AB") assert reliability of the AB measure. The Table 1 values are the reported evidence for both, so both sub-claims list them as their statistics.

### Secondary claims

| ID | Claim | Status |
|---|---|---|
| SC1 | Craving and motives explain no unique variance (pp. 12, 15) | Untested for absence; see (e) |
| SC2 | Exploratory bivariate associations (p. 12) | Not checked; presented as exploratory |
| SC3 | Reliability and validity of the measure (p. 13) | Interpretive synthesis of C2 and C3; no own check |
| SC4 | Main effect of Presence (p. 11) | Manipulation check; not checked |
| SC5 | The exclusions do not alter the findings (p. 7) | T1-08, separate |

### Coverage across the three levels

- **Level 1, data processing.** T1-03 covers the replacement of extreme RTs, the registered outlier rule and trial-level aggregation. T1-08 covers the accuracy screen. Identifier and decode hazards are gates. The Coping–Conformity label swap goes to the reproduction record.
- **Level 2, analytical good practice.** T1-01 covers the omitted design factor, T1-02 influence and leverage, T1-06 dependence on recurring displays and T1-07 functional form. Multiplicity is not checked because no focal claim depends on it.
- **Level 3, alignment of test and theory.** T1-04 covers independent against zero-order prediction, and T1-05 the reliability of the measure the claims use.

### What no check can test

- **Two bottle pairs.** With one beer–lemonade and one wine–cola pair, variance between stimuli cannot be estimated, low-level features cannot be separated from alcohol content, and non-drinkers were excluded. T1-06 reports pair-specific effects only as diagnostics.
- **Engagement against disengagement.** One overall index cannot separate faster engagement with alcohol targets from slower rejection of distractors.
- **Questionnaires always before the task** (the authors' limitation, p. 16). There is no variation in the data.
- **The superiority comparison.** The unit counted, the comparator scores and the multiplicity of the Cocron tests depend on File S2 and on comparator data outside the release.
- **Original settings for Table 1.** The item definition and the handling of error trials are undocumented. T1-05 states its reconstruction and replaces it with an estimator that needs no item alignment.
- **Whether a person's bias carries across bottle pairs.** Each pair is tied to fixed block positions, so cross-pair consistency is confounded with practice.
- **SC1's absence claim.** No informed smallest effect of interest or defended prior exists for unique variance beyond AUDIT.
- **Acquisition records.** The task program, clock semantics and 27 trial image files are not released; the trial decode is inferred and gated.

The handoff carries these as `unresolved_threats`: the two-pair and engagement limits on C1; the questionnaire order on C2; the superiority comparison and the original Table 1 settings on C3-A; and cross-pair generalisation on C3-B.

## (b) Checks

### Common specification

**Software.** R 4.6.1 with the pinned library in `env/packages.json`: readxl 1.6.0, R.matlab 3.8.1, dplyr 1.2.1, tidyr 1.3.2, afex 1.5-1, emmeans 2.0.5, robustbase 0.99-7, lme4 2.1-0, lmerTest 3.2-1, psych 2.6.9, jsonlite 2.0.0 and the recommended boot 1.3-32. No package is added. Random numbers use `RNGkind("Mersenne-Twister", "Inversion", "Rejection")`.

**Anchor mode.** No original analysis code was released (`dossier/code_static/SCREENING.md`), so `anchor_mode` is `methods_recode` and no script is translated. The estimator mapping is: Target main effect of the 2 × 2 repeated-measures ANOVA ≡ one-sample t test on the per-participant contrast D, F = t² (cross-checked with `afex::aov_ez`); Step 1 of the hierarchical regression ≡ `lm`; Cronbach's α ≡ the explicit covariance formula (cross-checked with `psych::alpha`). Every check refits its anchor in the same script on the same data and compares with that rerun, not with the printed value.

**Sample.** The 99 participants of the Analysis Data sheet, unless a check says otherwise. Full text IDs are kept; an integer ID is converted to its decimal text only. Joins are never by numeric prefix or row position.

**Anchor A1 (C1).** From the four processed cell means in Analysis Data (Alc_Absent, Alc_Present, NonAlc_Absent, NonAlc_Present, with the authors' replacement in place), D = [(NonAlc_Present − Alc_Present) + (NonAlc_Absent − Alc_Absent)] / 2 in seconds. The estimate is mean(D) with a two-sided 95% t interval on 98 df. The Bonferroni multiplier is one, because Target has one pairwise comparison.

**Anchor A2 (C2).** OLS of the AB score on AUDIT_TOTAL with an intercept, classical standard errors and a 95% t interval on 97 df. The AB score is the stored Alcohol_AB_Mdiff, verified against D and against NonAlc_Stimuli − Alc_Stimuli. Where a check rebuilds the AB score, anchor and alternative both use AB = [(NonAlc_Present + NonAlc_Absent) − (Alc_Present + Alc_Absent)] / 2 at the workbook's recording precision, and the stored-field fit is reported for reference.

**Crosswalk gate (G-ID).** Each of the 99 rows maps to exactly one participant in each MAT series by full text ID. The one workbook ID without a match is linked to the one unmatched MAT key only if the pair is unique and agrees on age, sex and all ten AUDIT items.

**Decode gate (G-DEC).** For each of the 99 participants, each 32-row beverage column of the VisualSearch file is aligned with its own stim_b vector (stored order beer, cola, wine, lemonade). Trimmed, case-normalised basenames join one-to-one to the Correct sheet of Box_Coordinates.xlsx. Presence is expected box 1–24, absence is 0, and a trial is correct when response_box equals the expected box. Trial RT is response_time + onset in seconds. The gate passes when all of the following hold:
- every decoded RT is finite and positive;
- every participant has 128 distinct displays, with 16 present and 16 absent per beverage;
- in at least 99% of the 792 participant × beverage × presence cells, the recomputed number correct equals 16 × the released accuracy exactly and the recomputed mean correct RT lies within 0.005 s of the released value (Raw Accuracy Data workbook, cross-checked against VisSearch_Raw);
- no participant has more than two mismatching cells.

Every mismatching cell is listed. Trial-level analyses use the decoded values throughout. No alternative clock transformation is tried after a failure.

**Directional rule (Axis C).** For mean and slope cells, the estimate is oriented so that the claimed direction is positive. The margin δ is half the rerun anchor estimate, a descriptive benchmark for this sample (`observed_benchmark`, fraction 0.5), because no external smallest effect of interest exists for an AB effect in seconds or for the AUDIT slope on this task. A shortfall supports "below half the estimate in this sample" and nothing about absence. w₀ is the width of the rerun anchor's 95% interval.

**Failed gates and interruptions.** A cell whose data gate fails is `infeasible` and counts as `indeterminate`, with its cause. A statistical fallback runs only when a locked gate fails on a completed fit. An interruption leaves the check `pending` for an identical rerun.

### T1-01. Block order in the model (C1 and C2; core)

- **Claims and statistics.** C1: txt11_target_f, txt11_target_f_p, txt11_target_cidiff_lo, txt11_target_cidiff_hi, txt11_target_dz. C2: t3_s1_audit_b, t3_s1_audit_ci_lo, t3_s1_audit_ci_hi, txt12_audit_p.
- **Threat.** Blocks ran in one of two mirror orders, beer–cola–wine–lemonade or the reverse, with 64 and 65 participants before exclusion and no practice block (p. 9; MAT block vectors). Neither model includes order (pp. 10–12). A practice gain shifts each AB score in opposite directions in the two orders, and 30 later exclusions may have unbalanced the orders.
- **Assumption tested.** Block order can be left out of the models.
- **Before.** A1 and A2.
- **After, C1 leg.** `lm(D ~ o)` on the same 99 and the same D, with o = +1 for order 1,2,3,4 and −1 for 4,3,2,1. The cell `order_adjusted_mean` is the intercept, which is the Target contrast with equal weights over the two orders, with a 95% t interval on 97 df. With two mirror orders any additive block-position effect cancels exactly in this contrast. Cross-check: `afex::aov_ez(id, dv, within = c("target", "presence"), between = "order", type = 3)` with `emmeans` equal weights must return the same estimate and t² = F.
- **After, C2 leg.** `lm(AB ~ AUDIT_TOTAL + o)`, classical standard errors, 96 df. The cell `order_adjusted_slope` is the AUDIT slope in seconds per point.
- **Inseparable changes.** None for the slope. For the mean, the weighting over orders changes from sample to equal; under exact balance the two estimates coincide.
- **Diagnostics, unlabelled.** n per order among retained and excluded participants (Fisher's exact test); Target × Order; the Target effect within each order; mean RT by block position; AUDIT × Order. Opposite-signed Target effects within the two orders are expected under practice and do not count against C1.
- **Gates.** G-ID. The block vector is 1,2,3,4 or 4,3,2,1 for every participant; if it disagrees with CB, the block vector governs and the count is reported. Finite estimates and positive residual df.
- **Unverified crosswalk.** If G-ID fails for the exceptional participant only, each model is fitted twice, assigning that participant to each order, and the fit with the weaker label is the reported cell. The sample stays at 99. This is part of the primary specification.
- **Fallbacks.** None.
- **Seeds and iterations.** None; deterministic.
- **Standing.** `equally_defensible`. Including the counterbalancing factor is recommended (Pollatsek & Well, 1995, *Journal of Experimental Psychology: Learning, Memory, and Cognition*), but omitting it stays unbiased under balance.
- **Estimand relation.** `same_estimand`. Order is a design factor assigned by the experimenter, not a population attribute; population, contrast and scale are unchanged.
- **Blinding.** `outcome_blind`.
- **Rule.** Directional rule, one cell per leg.
- **Reading.** If the cell holds, block-order practice and post-exclusion imbalance do not produce the effect. A cell that does not hold makes the claim Fragile.

### T1-02. Robust MM regression for the AUDIT slope (C2; core)

- **Claims and statistics.** C2: t3_s1_audit_b, t3_s1_audit_se, t3_s1_audit_ci_lo, t3_s1_audit_ci_hi, txt12_audit_p, abs_audit_ab_p.
- **Threat.** C2 rests on one OLS slope at p = .013 with N = 99. AUDIT runs from 3 to 30 with a sparse upper tail; Figure 2 (p. 31) shows four observations above 22. The 3 SD rule screened cell means, never the AB score or the regression residuals.
- **Assumption tested.** No small set of observations carries the OLS slope.
- **Before.** A2.
- **After.** `robustbase::lmrob(AB ~ AUDIT_TOTAL, setting = "KS2014")` on the same 99 and the same stored AB score, after `set.seed(20200131)`. All other control values are those of `lmrob.control(setting = "KS2014")`. The cell `mm_ks2014` is the slope with interval b ± qt(.975, 97) × SE, using the standard error of `summary(fit)`.
- **Inseparable changes.** The estimator's standard error comes with it. The MM slope equals the conditional-mean slope only if errors are symmetric.
- **Diagnostics, unlabelled.** The range of leave-one-out OLS slopes; maximum |DFBETA|; hat values and Cook's distances; participants with robustness weight below 0.5 and their AUDIT and AB values; Spearman's ρ as a rank-based cross-check that shares no estimating equation with the MM fit.
- **Gates.** `fit$converged` is TRUE, no warning is raised, and the slope and its standard error are finite.
- **Fallbacks.** F1, triggered by the gate failing on the completed primary fit: the same call with `max.it`, `k.max` and `maxit.scale` at ten times their KS2014 values and `nResample = 5000`, same seed. F2, triggered by the gate failing on the completed F1 fit: `lmrob(AB ~ AUDIT_TOTAL)` with the default MM control (bisquare ψ, 95% efficiency), same seed. If F2 fails the gate, the cell is infeasible.
- **Seeds and iterations.** Seed 20200131; resampling counts as in the control object.
- **Standing.** `equally_defensible`. MM regression is a standard guard against influential observations; OLS is not invalid here.
- **Estimand relation.** `same_estimand`, on the stated assumption of symmetric errors.
- **Blinding.** `outcome_blind`.
- **Rule.** Directional rule.
- **Shared assumption.** Keeps the raw-seconds AB scale that T1-07 challenges and the replacement that T1-03 challenges.

### T1-03. Treatment of extreme RTs (C1 and C2; core)

- **Claims and statistics.** C1: txt11_n_winsorized and the A1 statistics. C2: the A2 statistics.
- **Threat.** The paper replaced the scores of two participants beyond 3 SD with the next value (p. 11). The registration does not say which of several correlated RTs to replace, and it removes participants who are outlying "on more than one of the measures" (registration p. 2). Replacing one side of a pair can create a large paired difference where none existed. The processed sheet still holds RT z-scores up to 5.35.
- **Assumption tested.** Replacing extreme participant RT means with the next value leaves the mean and the slope unchanged.
- **Before.** A1 and A2 on the processed cells, with AB rebuilt by the common formula.
- **After.** The same two models on the same 99, with every verified replacement restored to its recorded pre-replacement value from VisSearch_Raw (collapsed columns). D and AB are recomputed by the same arithmetic. No participant is dropped. Cells: `restored_mean` (C1) and `restored_slope` (C2).
- **Verification before any comparison.**
  1. The collapsed raw means equal the equal-weighted mean of their two beverage means.
  2. For rows without a replacement note, raw and processed cells agree within max(1e−10, 1e−8 × the larger absolute value). If they do not, two-decimal recording is accepted only if rounding the raw value to hundredths (ties away from zero) reconciles every such row and every processed value lies on that grid; the same map is then applied to restored values.
  3. Every cell that differs after step 2 belongs to a participant with a replacement note in Analysis Data or the Exclusions sheet. Whether each replaced value equals the next most extreme score is reported, not gated.
- **Reported, unlabelled.** The affected participants and cells with before and after values; each participant's change in D and its contribution to the slope change, (xᵢ − x̄)ΔDᵢ / Σ(x − x̄)².
- **Reported cells, unlabelled.**
  - *Registered removal rule.* z-scores of the four pre-replacement collapsed means across the 99 (sample SD), cross-checked against the workbook's z fields. Participants beyond 3 SD on two or more of the four cells are removed and both anchors refitted on the rest with the processed values. The count under the wider reading (two or more of the four RT cells and three questionnaire totals) is also reported. This changes the sample.
  - *Trial-level medians.* The median correct-trial RT in each participant × beverage × presence cell, aggregated as the workbook does, with no participant-level replacement; both anchors refitted. Gated on G-DEC. This changes the location measure.
- **Gates.** Unique ID join for 99 rows; verification steps 1 to 3. If a step fails, or the two reported replacements cannot be identified from the workbook, the labelled cells are infeasible and the audit is reported.
- **Fallbacks.** None.
- **Seeds and iterations.** None; deterministic.
- **Standing.** `equally_defensible`. Replacement is the registered guard against lapses; keeping recorded responses protects real slow searches and within-person differences. Neither reading of the extreme RTs is verified.
- **Estimand relation.** `same_estimand`: same participants, contrast and scale.
- **Blinding.** `outcome_blind`.
- **Rule.** Directional rule, one cell per leg.

### T1-04. The registered simultaneous regression (C2; separate)

- **Claims and statistics.** C2: t3_s1_audit_b, t3_s1_audit_beta, txt12_audit_beta, txt12_audit_p. Context: SC1 and Table 3.
- **Threat.** The registration specifies one multiple regression with AUDIT, the ACQ mean and the 12-item DMQ mean (registration pp. 1–2). The paper hypothesises that each predicts AB "positively and independently" (p. 6), then enters AUDIT first in a three-step model with four motive subscales and reads Step 1 as confirmation (pp. 10–12). Only the subscale change is flagged as a deviation (p. 11). AUDIT correlates .41 to .51 with other predictors (Table 4).
- **Assumption tested.** The zero-order AUDIT slope stands for AUDIT's independent prediction.
- **Before.** A2.
- **After.** `lm(AB ~ AUDIT_TOTAL + ACQ_mean + DMQ_mean)` on the same 99 and the same stored AB score, classical standard errors, 95 df. ACQ_mean is the mean of the 12 scored ACQ_Raw items (items 3, 8 and 11 are already reversed in the sheet and are not reversed again). DMQ_mean is the mean of the 12 DMQ_Raw items at equal weight, which makes the subscale label swap irrelevant. The cell `registered_partial_slope` is the AUDIT slope in seconds per point.
- **Reported, unlabelled.** The standardised β of AUDIT; the ACQ and DMQ coefficients with intervals, without an absence label; model F and R²; variance inflation factors. The whole-model F is not compared with the Step 1 F.
- **Gates.** Item ranges 1–7 and 1–5; complete, uniquely matched rows; item sums equal the Analysis Data totals for all 99 rows; full column rank.
- **Fallbacks.** None.
- **Seeds and iterations.** None; deterministic.
- **Standing.** `equally_defensible`. Hierarchical entry with AUDIT first is a defensible order. The unflagged departure makes the check eligible; it does not make it a correction.
- **Estimand relation.** `changed_estimand`: a partial slope, not the zero-order slope.
- **Role.** Separate. It never changes C2's label.
- **Blinding.** `outcome_blind`.
- **Rule.** Directional rule on the raw slope, against half the Step 1 slope.
- **Reading.** The report credits Table 3, which already shows AUDIT's interval including zero at Steps 2 and 3.

### T1-05. Reliability of the condition RTs and of the AB index (C3-A and C3-B; core)

- **Claims and statistics.** C3-A: abs_vcs_alpha_bound and the four t1_*_alpha values, with the ω values as context. C3-B: abs_vcs_alpha_bound, against which the index is judged.
- **Threat.** Table 1 (p. 26) reports ω and α for 32 trial RTs within each Target × Presence cell. Two links are open. First, trial order was randomised and errors were dropped, so what counts as an "item" and how missing trials were handled are undocumented. Second, the AB index is a difference between two condition means that correlate strongly across people, so its reliability can be far below that of either condition (Hedge, Powell & Sumner, 2018, *Behavior Research Methods*; Parsons, Kruijt & Fox, 2019, *Advances in Methods and Practices in Psychological Science*). No reliability is reported for the index.
- **Assumption tested.** Cronbach's α of the condition RTs establishes the reliability of the task's measure.
- **Before (anchor).** Cronbach's α for each of the four cells on the 99 × 32 matrix of RTs, with columns fixed by stimulus identity and incorrect trials missing: α = (32/31)[1 − trace(S)/sum(S)], S being the pairwise-complete sample covariance matrix. No reversal, standardisation or item removal. Item indexing and missing-data handling are Methods assumptions, because the original matrices and settings are not released. The anchor for the C3-B cell is the coefficient that is smallest in the full sample; its interval comes from that same cell in the resamples.
- **After.** Permutation split-half reliability with Spearman–Brown correction.
  1. In each of 5,000 splits, each participant's correct trials are divided at random into two halves within each of the eight beverage × presence cells. With an odd count, a fair random draw decides which half takes the extra trial.
  2. Half cell means are aggregated as the workbook does: the two alcoholic and the two non-alcoholic beverages are averaged with equal weight within presence.
  3. *Condition RTs (C3-A).* For each of the four Target × Presence cells, the Pearson r between half means across the 99 is corrected by 2r/(1 + r). No participant-level replacement, as in Table 1. Cells: `rt_alc_present`, `rt_alc_absent`, `rt_nonalc_present`, `rt_nonalc_absent`.
  4. *AB index (C3-B).* Within each half, each of the four collapsed columns receives the registered replacement in one pass: a value beyond 3 sample SDs of the column mean is set to the nearest value within 3 SDs in the same tail. The half index is [(NonAlc_Present + NonAlc_Absent) − (Alc_Present + Alc_Absent)] / 2; r across the 99 is corrected as above. Negative values are kept. Cell: `ab_index`.
  5. The point estimate is the median over the 5,000 splits.
- **Interval.** Participant bootstrap: 2,000 resamples of the 99 with replacement. In each resample the statistic is the median over 200 of the 5,000 splits, drawn at random without replacement, recomputed on the resampled participants (including the replacement step). The interval is the 2.5th to 97.5th percentile (`quantile`, type 7). The anchor α values are recomputed on the same 2,000 resamples for their intervals.
- **Inseparable changes.** For C3-B the score and the estimator change together, because α has no item alignment for a difference of means. The C3-A cells apply the new estimator to the old score and so isolate the estimator change.
- **Reported, unlabelled.** The AB index without the replacement step; reliability of the present-only and absent-only AB scores; the 2.5th to 97.5th percentile range over splits; whole-participant jackknife standard errors and deletion ranges for the four α values; a Fisher-z interval around the median r as a second interval.
- **Cross-checks that do not share the random-split approximation.** The classical difference-score formula, r_D = (σ_X² r_X + σ_Y² r_Y − 2σ_XY) / (σ_X² + σ_Y² − 2σ_XY), and an odd–even split by trial order.
- **Gates.** G-ID and G-DEC. Every participant has at least two correct trials in each of the eight cells. For the anchor: at least 30 participants per item pair, positive item and total variances. At least 99% of split and bootstrap coefficients are finite.
- **Monte Carlo rule.** The Monte Carlo standard error of the point estimate is estimated from 50 batches of 100 splits. If it exceeds 0.005, the check is rerun with 20,000 splits. This is a locked rule, not a fallback.
- **If G-DEC fails.** All five cells are infeasible. The formula value, built from the printed Table 1 α values and the workbook variances and covariances, is reported as a point value only; it shares Table 1's raw-RT α and tends to overstate.
- **Fallbacks.** None.
- **Seeds and iterations.** `set.seed(20261215)` for the 5,000 splits; `set.seed(20261216)` for the 2,000 resamples of 200 splits.
- **Standing, C3-A.** `equally_defensible`. α over an assumed item alignment and permutation split-half are both standard estimators of internal consistency; the second needs no alignment.
- **Standing, C3-B.** `correction`. By the classical formula, the reliability of a difference between positively correlated scores is not the reliability of its components and cannot exceed the larger of them; with equal variances and equal component reliability ρ it is (ρ − r)/(1 − r), below ρ whenever r > 0. The cited consensus calls for the reliability of the bias score itself and covers this design, a within-person difference between two RT conditions.
- **Estimand relation.** `same_estimand` for both legs: internal consistency on the 0–1 scale, in the same 99, of the condition mean RT (C3-A) and of the measure C3-B names.
- **Blinding.** `outcome_blind` (see Decisions to review).
- **Rule.** Each cell is entered as the coefficient minus .70, the conventional minimum for acceptable reliability (Nunnally & Bernstein, 1994, *Psychometric Theory*). The fixed margin is .09, which places the paper's own bound of .79 (p. 2) at δ. w₀ is the width of the anchor α's bootstrap interval. The labels are:
  - `holds`: lower limit above .70 and estimate at least .79;
  - `weakened_smaller`: lower limit above .70 and estimate below .79;
  - `does_not_hold`: upper limit below .70, or an interval that includes .70 and stops short of .79;
  - `weakened_uncertain` or `indeterminate`: an interval that includes .70 and reaches .79, by its width against 1.5 × w₀.
- **Cell logic.** C3-A needs all four cells, as the abstract's bound covers the lowest. C3-B has one cell.
- **Reading.** If `ab_index` does not hold, the "excellent reliability" describes how fast people search, not the bias measure used in C1 and C2, and C3-B is Not supported. If it holds, the index itself is reliable, which the paper did not show.

### T1-06. Recurring displays in the Target effect (C1; core)

- **Claims and statistics.** C1: the A1 statistics.
- **Threat.** The analysis collapses 128 trials per participant into four means and treats the 128 recurring displays as fixed (pp. 8–11). Target varies between displays, so display variance belongs in the Target effect's standard error.
- **Assumption tested.** The recurring displays add no variance to the Target effect.
- **Before.** A1.
- **After.** On the decoded correct trials of the same 99: `lmer(rt ~ target_c * presence_c + (1 + target_c * presence_c | id) + (1 | display), REML = TRUE)` with `lmerControl(optimizer = "bobyqa", optCtrl = list(maxfun = 2e5))`. Coding: non-alcoholic +0.5, alcoholic −0.5; absent +0.5, present −0.5. `display` is the normalised basename (128 levels). The cell `display_random_target` is the `target_c` fixed effect in seconds, with a 95% interval from lmerTest's Satterthwaite df.
- **Inseparable changes.** The model uses trial data without the participant-level replacement, and it weights trials, not cell means. Accuracy above 95% keeps the trial counts near balance.
- **Reported, unlabelled.**
  - The same model without the display intercept, and the paired analysis on decoded unreplaced means, which separate the move to trial data from the display term.
  - The same model with an added `(1 | expected_box)` intercept. Target positions were matched across target types (p. 9), so the labelled model's interval is conservative; this cell shows by how much.
  - The same model on log RT.
  - The Target effect within each bottle pair and the Target × Pair contrast, from participant-level differences with equal weights over orders.
- **Gates.** G-ID and G-DEC; 128 display levels, each within one beverage and presence level. The fit raises no lme4 convergence message and `isSingular(fit, tol = 1e-4)` is FALSE.
- **Fallbacks,** each triggered by the fit gate failing on the previous completed fit:
  - F1: `(1 + target_c + presence_c | id) + (1 | display)`.
  - F2: `(1 + target_c + presence_c || id) + (1 | display)`.
  - F3: `(1 + target_c | id) + (1 | display)`.
  - F4: `(1 + target_c || id) + (1 | display)`, accepted when the optimiser converges even if the fit is singular.

  The by-participant Target slope is never dropped. If F4 does not converge, the cell is infeasible.
- **Seeds and iterations.** None; deterministic optimiser.
- **Standing.** `equally_defensible`. The registered analysis is a repeated-measures ANOVA on means; treating recurring stimuli as random is an equally standard choice (Judd, Westfall & Kenny, 2012, *Journal of Personality and Social Psychology*).
- **Estimand relation.** `same_estimand`: the same 99, the same non-alcoholic minus alcoholic contrast in seconds averaged over presence. Only the weighting through unequal correct-trial counts differs.
- **Blinding.** `outcome_blind`.
- **Rule.** Directional rule. A wider interval alone cannot produce `does_not_hold`, which needs the upper limit below the benchmark.
- **Limit.** Display intercepts generalise over arrangements of the same four bottles. They do not address the two-pair limit.

### T1-07. Proportional AB index (C2; separate)

- **Claims and statistics.** C2: txt12_audit_beta, t3_s1_audit_beta.
- **Threat.** The AB score is a raw difference in seconds (p. 10). Participant cell means span 1.44 to 6.03 s and Table 2's SDs rise with the means. If RT effects scale with overall latency (Faust, Balota, Spieler & Ferraro, 1999, *Psychological Bulletin*), slower people show larger raw differences, and any relation between AUDIT and general speed would produce a slope without an alcohol-specific process.
- **Assumption tested.** The slope does not depend on measuring bias as an absolute difference in seconds.
- **Before.** `lm(scale(AB) ~ scale(AUDIT_TOTAL))` on the 99, giving the standardised β with a 95% interval on 97 df.
- **After.** `lm(scale(AB_log) ~ scale(AUDIT_TOTAL))`, with AB_log = ln(NonAlc_Stimuli) − ln(Alc_Stimuli) from the same processed collapsed means. The cell `log_ratio_beta` is the standardised β.
- **Reported, unlabelled.** Raw AB on AUDIT plus the centred overall mean RT; r(AUDIT, overall mean RT) with a Fisher-z interval, which closes the artefact route if near zero; the AUDIT slope for the present-only and the absent-only AB score.
- **Gates.** All collapsed means are positive and finite.
- **Fallbacks.** None.
- **Seeds and iterations.** None; deterministic.
- **Standing.** `equally_defensible`. Absolute and proportional scales are both in use for RT bias indices.
- **Estimand relation.** `changed_estimand`: a proportional bias with no exact mapping to seconds.
- **Role.** Separate. It never changes C2's label.
- **Blinding.** `outcome_blind`. The presence diagnostic follows from the paper's own hypothesis about detecting the presence of targets (p. 5) and Table 2; it does not address the engagement critique recorded in `intake/prior_knowledge.md`, which stays untestable.
- **Rule.** Directional rule on the standardised β, against half the anchor β.

### T1-08. The accuracy screen (SC5, with C1 and C2 contrasts; separate)

- **Claims and statistics.** SC5; txt7_n_collected, txt7_n_excl_accuracy, txt7_n_excl_nondrinker, txt7_n_excl_inconsistent, txt7_n_final; the A1 and A2 statistics.
- **Threat.** Twenty-seven of 129 participants were excluded for accuracy below 50% (p. 7). The registration lists only multivariate outliers and observed disengagement (registration p. 2). The filter conditions on task performance. The paper asserts that the exclusions do not alter the findings (p. 7, File S1).
- **Assumption tested.** The findings do not depend on the accuracy floor.
- **Audit.** On all 129 raw rows, actual retention is cross-tabulated against overall accuracy (the sum of the eight correct counts over 128), AUDIT = 0, the documented inconsistent responder and RT completeness. The literal rule of at least 64 correct is compared with actual membership; whether a per-cell rule reproduces membership is reported as an audit only. No rule is chosen by fit.
- **Before (baseline).** A1 and A2 refitted on the original 99 with the unmodified collapsed raw means, so that changing the sample cannot also change the outlier cutoffs.
- **After.** The same two models, without new replacement, on:
  - (a) drinkers with at least 64 correct responses: cells `mean_floor64` and `slope_floor64`;
  - (b) drinkers with no accuracy floor: cells `mean_nofloor` and `slope_nofloor`.

  Both sets keep the AUDIT = 0 and inconsistent-responder exclusions and need all eight beverage RT means. n and df are recalculated. A set identical to the baseline is recorded as an identity, not as confirmation.
- **Reported, unlabelled.** Participants who cannot be scored, listed separately, with the exact tipping conditions for a non-positive mean and slope: Σ_U Dᵢ ≤ −Σ_O Dᵢ and Σ_U (xᵢ − x̄)Dᵢ ≤ −Σ_O (xᵢ − x̄)Dᵢ, with the observed right sides. No imputation. Also the Target effect on accuracy in the retained 99, overall and by presence, as a speed–accuracy diagnostic.
- **Gates.** Eight accuracy fractions per row on the 1/16 grid; the inconsistent responder identified uniquely from the raw notes, otherwise the expansion is withheld; any break between raw and processed scores beyond replacement or recording precision is identified before the comparison.
- **Fallbacks.** None.
- **Seeds and iterations.** None; deterministic.
- **Standing.** `stress_test`. The floor is discretionary, but very low accuracy can mean misunderstood instructions, and the wider samples admit that risk on purpose.
- **Estimand relation.** `changed_estimand`: a different population.
- **Role.** Separate, with one leg on SC5 and one each beside C1 and C2. It never changes a focal label.
- **Blinding.** `outcome_blind`.
- **Rule.** Directional rule against the raw baseline. SC5 needs all four cells; the C1 and C2 legs need their two.
- **Limit.** This does not reproduce File S1's analysis or test the questionnaire exclusions.

## (c) How labels aggregate

Only core legs count, and the first matching rule of `rubrics/verdict_calibration.md` applies.

| Claim | Core legs | Outcome |
|---|---|---|
| C1 | T1-01-C1, T1-03-C1, T1-06-C1, all equally defensible | Any `does_not_hold` gives Fragile; all indeterminate gives Indeterminate; otherwise Qualified |
| C2 | T1-01-C2, T1-02-C2, T1-03-C2, all equally defensible | As C1 |
| C3-A | T1-05-C3-A, equally defensible, all four cells | `does_not_hold` gives Fragile; `indeterminate` gives Indeterminate; otherwise Qualified |
| C3-B | T1-05-C3-B, correction | `does_not_hold` gives Not supported; `indeterminate` gives Indeterminate; otherwise Qualified |

Each claim has unresolved threats, which rule out Robust. Separate legs (T1-04, T1-07, T1-08) are reported beside their claims with estimates and scope and never change a label. **Shared assumptions.** All core legs keep the 99-person sample that T1-08 varies, so every label is conditional on the paper's exclusions. T1-01, T1-02, T1-04 and T1-07 keep the replacement that T1-03 challenges, and all but T1-07 keep the raw-seconds scale. T1-05, T1-06 and the median cell of T1-03 rebuild scores from trial data and depend on the inferred decode.

## (d) Contested choices

| ID | Original choice | Alternative | Provisional position | What would change it |
|---|---|---|---|---|
| B1 | Block order left out of both models | Include the counterbalanced order | Equally defensible | A clearly unbalanced retained sample across orders (a fact of the row flow) would make the unadjusted mean biased under any practice effect: Inferior |
| B2 | OLS for the AUDIT slope | MM robust regression | Equally defensible | Hat values showing that a few AUDIT scores dominate the design: Inferior |
| B3 | Next-value replacement of extreme RT means | Keep recorded values, or remove by the registered rule | Equally defensible | The audit showing the replacement was not applied as stated, or flagged participants meeting the registered removal rule: Inferior |
| B4 | Step 1 slope read as the test of AUDIT's prediction | The registered simultaneous model | Equally defensible for C2 as stated | Judging the registered hypothesis of independent prediction instead of the zero-order claim: Inferior |
| B5 | Condition-RT α offered as the reliability of the AB measure | Reliability of the AB difference score | Inferior | Reading "method for assessing AB" as the condition RT (p. 8, "Quicker RT was used as an index of AB"), which is C3-A: Equally defensible |
| B6 | α over 32 trial "items" with unreported settings | Permutation split-half | Equally defensible | Documentation of the original item definition and error handling: Original preferred |
| B7 | Four participant means, displays fixed | Trial-level model with display intercepts | Equally defensible | Evidence that display arrangements were a random sample meant to generalise: Inferior |
| B8 | AB as a raw difference in seconds | Proportional index | Equally defensible | A methodological consensus that RT differences must be scored proportionally when overall latency varies several-fold between people: Inferior |
| B9 | Unregistered 50% accuracy floor | All measurable drinkers, or a prespecified floor | Equally defensible | Membership not following the stated rule: Error in the description; excluded records with almost no correct present-trial responses: Original preferred |

## (e) Considered, not run

**External candidates.** `protocol/external_candidates.md` contains no `X-` candidate: none passed the filter, and the review was partial. Ten candidates were routed to post-lock review and are not part of this step. Nothing is adopted, and no `X-` ID needs an answer.

**Cut or reduced, with reasons.**
- **Equivalence test and Bayes factor for SC1** (memo B). The ±.19 bound is a meta-analytic zero-order correlation across tasks (p. 16); SC1 concerns unique variance, and a mean effect is not a smallest effect of interest. SC1 stays untested for absence.
- **Unswapped Coping and Conformity** (memo B). The swap is real, but its consequence is fixed algebraically: two table rows exchange places and no focal claim can move. It goes to the reproduction record.
- **Cross-pair consistency of the bias** (memo C; prior-informed). Imprecise at N = 99 and confounded with pair-specific practice; T1-05 addresses the shared concern with more data per person.
- **Participant uncertainty of the four α values as its own check** (memo C). Its rule on .79 alone would be indeterminate almost by construction. Its jackknife is reported in T1-05, and its simultaneous-interval judgement rule is replaced by the executable cell rule.
- **Block-position mixed model** (memo B). With two mirror orders it repeats T1-01's adjustment through a second model.
- **Regression with age and sex** (memo B). A second, bundled change with no documented confounding route; the authors' caveat (p. 16) stays a stated limit.
- **HC3 standard errors** (memo B). Heteroskedasticity is not the documented threat.
- **Pair-specific Target effects as labelled cells** (memo B). A pair-specific contrast is not the pooled contrast C1 states; they are diagnostics in T1-06.
- **Search over clock transformations after a failed decode** (memo B). A search after a failed gate.
- **`MASS::rlm` with a bootstrap interval as third fallback** (memo B). A third estimator with a different interval type is not needed.
- **Like-for-like Cocron comparison** (memo A). File S2 is outside the design packet, so the unit, item counts and test family could not be locked.
- **Bonferroni family, the mismatch between printed F and dz, and the exploratory bivariate tests.** No focal claim depends on the first; the second is a reproduction task; the third is presented as exploratory.

## (f) Dissent

1. **Role of T1-05 and the C3 split.** Memo B: core correction for C3 undivided. Memo A: core correction after a split. Memo C: the bound does not extend to the bias score, which is a separate diagnostic. Resolved by the split; memo C's position stands as dissent for C3-B.
2. **Blinding of T1-05.** Memo C treated the reliability concern as also present in the prior-knowledge record. Resolved as `outcome_blind` for the reasons given above.
3. **Rule for T1-05.** Memo A: the paper's .79 alone. Memo B: .70 with a .09 margin. Resolved for memo B's rule, against the shortlist's provisional position.
4. **Replacement within halves.** Memo A applies it; memo B does not. Resolved for memo A's version as the labelled cell, with the other reported.
5. **Standing of T1-01.** Memo B: correction. Resolved as equally defensible.
6. **SC1.** Memo B would test absence against ±.19 and a Bayes factor. Left untested; memo B's dissent stands.
7. **Pair-specific effects.** Memo B: labelled, weakest cell. Resolved as diagnostics.
8. **Fallbacks.** Memo C allows none. Resolved per check: statistical fallbacks only for T1-02 and T1-06, each triggered by a fit gate; failed data gates make a cell infeasible.
9. **Crosswalk failure.** Memo A fits twice, memo B reduces to 98, memo C fails the cell. Resolved as memo A's rule for T1-01 and memo C's for trial-level cells.
10. **Standing of T1-08.** The registered analysis had no accuracy floor, which argues for equally defensible. Kept as memo C's stress test; the role is separate either way.

STATUS: ok
