# Design memo: Pennington et al. (2020), checks on analytical practice and inference

All proposed checks are `outcome_blind`. `intake/prior_knowledge.md` was read. It informs no proposed check, and appears only once in the scan, as an untestable test–theory threat (T12). No check needs a package outside `env/packages.json`.

Unless stated otherwise, "anchor" means the Methods recode of the original specification on the 99 analysed participants. The recode keeps the authors' participant-level 3 SD next-value replacement on the four collapsed cell means (Alc_Absent, Alc_Present, NonAlc_Absent, NonAlc_Present). Every comparison is with that rerun, not with the printed values.

## Decisions to review

- **Whether to split C3 before the lock.** `intake/claims.md` defines C3's estimand as ω/α of the condition RTs (Table 1). However, the abstract's conclusion asserts that the task is "a highly reliable method for assessing alcohol-related attentional bias" (p. 2), and the Discussion sets this against the reliability of visual-probe and Stroop bias scores (p. 14). Check 4 measures the reliability of the attentional-bias (AB) index itself. Under the current definition it is a `changed_estimand` diagnostic. If the planner splits C3 along the paper's own wording into C3-A (internal consistency of the condition RTs) and C3-B (a reliable measure of the AB index), Check 4 becomes `same_estimand` for C3-B. Its standing would then be argued as `correction` (see Check 4).
- **Check 1's estimand relation.** Check 1 averages the two block orders with equal weights. I argue `same_estimand`, because equal weighting is the estimand the counterbalanced design defines. If the analysed sample is unbalanced across orders, the planner may instead treat this as a change of weighting.
- **Margins.** No external smallest effect size of interest (SESOI) exists for an AB effect in seconds or for the AUDIT slope on this task. Checks 1, 2, 3 and 5 therefore use δ = half the anchor estimate, a descriptive benchmark. A shortfall supports "below half the estimate in this sample", never "no meaningful effect". Check 4 uses the paper's own reliability bound (α > .79, abstract p. 2), which is a fixed margin stated in the paper.

## Part 1. Three-level threat scan (before narrowing)

### Level 1: data processing

**T1. C1, C2, C3: an unregistered accuracy exclusion.** Twenty-seven of 129 participants (21%) were excluded for task accuracy below 50% (p. 7). The preregistration (item 6) lists only multivariate outliers and observed disengagement. The filter conditions on task performance, an outcome of the task. The authors' S1 reports that the exclusions "do not alter the reported findings" (p. 7), and the pre-exclusion records are partly incomplete (six records have only two aggregate RT slots). This threat matters, but SC5 and Step 3 already address it. Another memo may also propose it.

**T2. C1, C2: the preregistered multivariate-outlier rule was not applied as written.** The registration says that participants who are outlying "on more than one of the measures" are removed entirely (prereg p. 2). The paper replaced the VCS scores of two participants instead (p. 11). If either participant exceeded 3 SD on two or more RT cells (the RT z fields reach 5.35 in Analysis Data), a literal reading requires removal. Counting is cheap. Removal is unlikely to flip C1 (p < .001), but it could move C2 (p = .013). This could be a single cell in a data-processing check.

**T3. C1, C2: no trial-level RT cleaning.** The Methods state no trimming of anticipations or extreme trials. Decoded trial latencies span 0.048–77.1 s (schema, inferred encoding), and pre-exclusion cell means reach 10.15 s. The 3 SD replacement acts only after aggregation, so a few very long search trials can dominate a 9–16-trial cell mean. A trimmed-mean or median check is equally defensible but gated on verifying the trial decode. Part 2 does not include it (see the end of Part 2).

**T4. SC1, SC2: the Coping and Conformity fields are swapped.** In Analysis Data, the field labelled Coping equals the mean of the conformity items, and vice versa (schema: 80 disagreements per column). The Step 3 ΔR² does not depend on the labels, but the Coping and Conformity rows of Tables 3–4 are interchanged. For example, the ".49 with AUDIT" printed for Conformity is the coping motive. This belongs to Axis A and secondary interpretation, not to a robustness check. The manuscript's "range 3–15" for subscale means (p. 10) is a related documentation slip with no inferential effect.

**T5. All joins: identifier hazards.** One workbook ID matches no MAT key, and numeric-prefix matching creates one collision per sheet (schema). Any check that joins block order or trial data to the 99 analysed rows depends on the documented exceptional crosswalk. This is handled as a gate in Checks 1 and 4, not as a separate threat.

### Level 2: analytical good practice and inference

**T6. C1: the counterbalancing factor is omitted, so block-order practice enters the AB score.** The block vectors are 1,2,3,4 or 4,3,2,1, with stim_b1–b4 holding beer, cola, wine and lemonade (schema). The orders are therefore beer–cola–wine–lemonade (ABAB) and lemonade–wine–cola–beer (BABA). With a practice gain of p seconds per block, each participant's collapsed AB score is shifted by −p in ABAB and +p in BABA. The beer–lemonade contrast spans positions 1 and 4. The 2 × 2 analysis ignores order (p. 10). The order shift therefore sits in the error term. If the 30 exclusions unbalanced the orders (64/65 before exclusion), a bias of p(n_BABA − n_ABAB)/N also leaks into the Target effect. → **Check 1.**

**T7. C1: the printed dz and CI do not match the printed F.** For a 1-df within-subject effect, F(1, 98) = 18.00 implies t = 4.24 and dz = .43. The printed dz (.41) and the CI half-width (.075 s) imply t ≈ 3.9–4.1. This suggests that the F test and the paired comparison may use different inputs, for example winsorised versus raw cells. Reconciling it is an Axis A task for Step 3, not a robustness check.

**T8. C2: a single OLS slope at p = .013 with possible leverage.** N = 99, AUDIT runs 3–30 (skew .64) and the AB score −0.60 to 1.16 s. The 3 SD replacement was applied to cell means, not to the AB difference or to the regression. A few heavy drinkers with large AB values could carry the slope (Figure 2, p. 31). → **Check 2.**

**T9. C2: functional form. A raw difference in seconds scales with overall slowness.** RT differences grow with a person's overall latency (Faust, Balota, Spieler & Ferraro, 1999, *Psychological Bulletin*; Wagenmakers & Brown, 2007, *Psychological Review*). Collapsed cell means span 1.44–6.03 s across participants (schema), so between-person speed variance is large. If AUDIT is related to overall RT, the AUDIT–AB slope can arise without any alcohol-specific process. → **Check 3.**

**T10. C1: Bonferroni correction and the interaction.** The Target effect is p < .001 and survives any plausible correction, and the paper makes no claim about the interaction ("inconclusive", p. 11). This is unlikely to flip the claim, so no check is proposed.

### Level 3: alignment of test and theory

**T11. C3: reliability of condition RTs is not reliability of the AB measure.** Table 1 gives ω/α of the 32 trial RTs within each cell. These coefficients are dominated by stable differences in general speed. The AB index used in C1 and C2 is a difference between highly correlated condition means, and its reliability can be far lower (Hedge, Powell & Sumner, 2018, *Behavior Research Methods*; Parsons, Kruijt & Fox, 2019, *Advances in Methods and Practices in Psychological Science*). The "superior to 69% of former studies" comparison (p. 11) is like-for-like only if the comparator coefficients also refer to RTs rather than bias scores. → **Check 4.**

**T12. C2 (and the registered H2): the paper hypothesises "independent" prediction but tests zero-order prediction.** The registration specifies "a multiple regression" with AUDIT, the ACQ mean and the 12-item DMQ mean (prereg pp. 1–2). The paper hypothesises that each predictor predicts AB "positively and independently" (p. 6). It nonetheless reports the Step 1 zero-order slope as confirmation (p. 12). In Table 3, the AUDIT coefficient at Steps 2 and 3 has a CI that includes zero. The authors report that table; they do not flag the departure. → **Check 5.**

**T13. C1: speed–accuracy trade-off.** Only correct-trial RT is analysed, because accuracy exceeded 95% (p. 10). If alcoholic targets are found faster but with more misses or false clicks, the RT advantage partly reflects a shift in response criterion rather than prioritised attention. Per-cell accuracy is released for all 99 participants (accuracy workbook, 0.5625–1, 57% at ceiling), so a Target effect on accuracy, or a balanced integration score, is a cheap diagnostic. It is not proposed below for lack of room; the planner could promote it.

**T14. C1: two stimulus exemplars and low-level confounds.** "Alcoholic cues" are represented by one beer–lemonade pair and one wine–cola pair, matched only on dominant colour and luminosity (pp. 7–8). With two pairs, variance between stimuli cannot be estimated (Judd, Westfall & Kenny, 2012, *Journal of Personality and Social Psychology*). Differences in the discriminability of bottle shapes cannot be separated from alcohol content, and the two non-drinkers were excluded. Pair-specific effects are reported as a diagnostic inside Check 1. The rest is **untestable** from the released files. So is the critique, recorded in `intake/prior_knowledge.md` (Heitmann et al., 2021), that one overall AB index cannot separate engagement from disengagement.

**T15. C1 and SC1: further alignment issues unlikely to flip a claim or untestable.**
- The headline pools target-absent trials, where faster "absent" decisions index how participants end their search rather than detection of an alcohol cue. The present-only simple effect is larger (2.02 vs 2.21 s) and is reported (ps < .01), so this is unlikely to flip C1.
- The questionnaires always preceded the task (the authors' limitation, p. 16). This has no variation in the data and is **untestable**.
- SC1's absence claim cannot be tested for equivalence. No informed SESOI exists for craving's or motives' *incremental* variance beyond AUDIT. The meta-analytic r = .19 cited on p. 16 is a zero-order benchmark, and the observed zero-order r is .22 (Table 4). SC1 should therefore read "not distinguishable at this N", and is left untested.

## Part 2. Proposed checks

### Check 1. C1: Target effect with counterbalanced block order in the model (analytical; core)

- **Claim and statistics.** C1: txt11_target_f, txt11_target_f_df1, txt11_target_f_df2, txt11_target_f_p, txt11_target_pes, txt11_target_cidiff_lo, txt11_target_cidiff_hi, txt11_target_pairwise_p, txt11_target_dz, abs_target_p, abs_target_dz.
- **Threat and evidence.** This is T6. Blocks are counterbalanced "so that each participant started on a block of alcoholic or non-alcoholic target trials" (p. 9). The schema records block vectors 1,2,3,4 and 4,3,2,1 over stim_b1–b4 (beer, cola, wine, lemonade), and 64 and 65 participants per CB code before exclusion. The 2 × 2 RM ANOVA (p. 10) has no Order term. Under linear practice, order adds ∓p to every participant's AB score, and an unbalanced analysed sample biases the sample-weighted Target effect by p(n_BABA − n_ABAB)/N.
- **Single change.** Add Order (ABAB vs BABA, between participants, sum-coded) to the model. Everything else stays as in the anchor:
  - the same 99 participants;
  - the same four winsorised collapsed cell means in seconds as the dependent variable;
  - no covariates.
- **Full effective specification.** `afex::aov_ez(id, dv = "rt", within = c("target","presence"), between = "order", type = 3)`, using afex's default sum-to-zero contrasts. No sphericity correction applies, because all effects have 1 df. The Target contrast (non-alcoholic − alcoholic) is estimated with `emmeans` using its default equal weights over Order and Presence, giving a 95% CI on df = 97. Cross-check: the intercept test of `lm(AB ~ order_sumcoded)` on the per-participant AB score must give the same estimate and t² = F. Report ηp², but compare on the raw difference scale, because adding Order changes the error term that ηp² and dz use.
- **Cells.**
  - (a) Anchor: the 2 × 2 RM ANOVA without Order (sample-weighted mean difference).
  - (b) Check: the 2 × 2 × 2 mixed ANOVA, Target effect with equal order weights.
  - (c) Diagnostics, unlabelled: n per order; the Target × Order F; the Target effect within each order; and the pair-specific effects (beer–lemonade, wine–cola), averaged over orders, from the eight beverage × presence cells. The pair-specific effects answer T14 descriptively.
- **Standing: `equally_defensible`.** Pollatsek and Well (1995, *Journal of Experimental Psychology: Learning, Memory, and Cognition*) recommend including the counterbalancing factor. Omitting it remains valid under balance and costs only power, so this is not a correction.
- **Estimand relation: `same_estimand`.** Population, contrast and scale are unchanged. The equal order weights are the estimand the counterbalanced design defines. If the orders are exactly balanced, the point estimate equals the anchor's (see Decisions to review).
- **Rule.** Axis C directional label, with the claimed direction positive (non-alcoholic − alcoholic > 0). δ = 0.5 × the anchor estimate, a descriptive benchmark from this sample. w₀ = the anchor's 95% CI width.
- **Gates and fallbacks.**
  - Each of the 99 analysed rows must map to exactly one MAT VisualSearch file by its full text ID. The documented exceptional crosswalk is accepted only if age, sex and all ten AUDIT items are identical.
  - The block vector must be 1,2,3,4 or 4,3,2,1, and must agree with CB. If they disagree, the block vector governs, and the disagreement count is reported.
  - Trigger: the exceptional crosswalk cannot be verified. Fallback: fit the check twice, assigning that participant to each order in turn, and let the leg take the weaker label. The sample is never reduced.
- **Packages.** readxl, R.matlab, dplyr, tidyr, afex, emmeans, effectsize.
- **What a sceptic would conclude.**
  - `holds`: block-order practice and post-exclusion imbalance do not produce the AB effect.
  - `weakened_*`: part of the printed effect reflects imbalance in order.
  - `does_not_hold`: C1 is Fragile, because the effect cannot be separated from block position. Target effects of opposite sign within the two orders are expected under practice and do not count against C1; only the average matters. If one beverage pair carries the whole pair-specific effect, generalisation rests on one exemplar, and the scope sentence says so.
- **Expected duration.** About 1 hour.

### Check 2. C2: robust MM regression for leverage and outliers (analytical; core)

- **Claim and statistics.** C2: t3_s1_audit_b, t3_s1_audit_se, t3_s1_audit_ci_lo, t3_s1_audit_ci_hi, t3_s1_audit_beta, txt12_audit_beta, txt12_audit_f, txt12_audit_p, t3_s1_p, abs_audit_ab_p.
- **Threat and evidence.** This is T8. One OLS slope at p = .013 (p. 12) and N = 99, with an AB range of −0.60 to 1.16 s and AUDIT up to 30 (schema). The outcome inherits skew from the absent-trial cells (pooled skew 1.33, maximum 6.03 s). The 3 SD rule screened cell means but never the AB score or the regression residuals.
- **Single change.** Replace the OLS estimator with an MM-type robust estimator. The outcome (anchor AB = NonAlc_Stimuli − Alc_Stimuli), the predictor (AUDIT_TOTAL, 0–40, uncentred), the intercept, the absence of covariates and the 99 participants are all unchanged.
- **Full effective specification.** `robustbase::lmrob(AB ~ AUDIT, setting = "KS2014")`. This is the SMDM method with the lqq ψ at 95% efficiency, Koller and Stahel's small-sample defaults; all other control values stay at their defaults. The seed is locked with `set.seed(20200131)` before the fit. Inference uses a Wald t test with lmrob's default covariance for this setting; the 95% CI is b ± t(97, .975) × SE. Reported: b, SE, CI, the number of participants with robustness weight < 0.5, and their AUDIT and AB values.
- **Cells.**
  - (a) Anchor OLS.
  - (b) Check: MM, KS2014.
  - (c) Diagnostic, unlabelled: the range of OLS slopes from deleting one case at a time, and the maximum |DFBETA|.
- **Standing: `equally_defensible`.** MM regression is a standard guard against influential observations. OLS is not invalid here.
- **Estimand relation: `same_estimand`,** on the stated assumption that the errors are symmetric, so that the MM slope targets the conditional-mean slope on the same scale.
- **Rule.** Axis C directional label. δ = 0.5 × the anchor OLS slope (descriptive). w₀ = the width of the anchor OLS CI.
- **Gates and fallbacks.**
  - Gate: `fit$converged == TRUE`.
  - Trigger: the KS2014 fit does not converge. Fallback: `lmrob` with its default MM settings (bisquare ψ, 95% efficiency) and the same seed.
  - If both fail, the leg is infeasible and counts as `indeterminate`.
- **Packages.** robustbase, readxl, dplyr.
- **What a sceptic would conclude.**
  - `holds`: the AUDIT–AB association is not carried by a few influential participants.
  - `weakened_smaller`: part of the slope comes from downweighted cases.
  - `does_not_hold`: C2 is Fragile, because the association rests on a handful of observations.
- **Expected duration.** About 30 minutes.

### Check 3. C2: does the AUDIT–AB slope survive a proportional (log-ratio) AB index? (analytical, functional form; separate)

- **Claim and statistics.** C2: txt12_audit_beta, t3_s1_audit_beta, with the anchor standardised β as comparator.
- **Threat and evidence.** This is T9. AB is a raw difference in seconds (p. 10), and condition means vary about fourfold across participants (1.44–6.03 s, schema). Under the proportional scaling of RT effects (Faust et al., 1999), people with slower overall responses show larger raw differences. A correlation between AUDIT and general speed would then produce the C2 slope without any alcohol-specific process.
- **Single change.** Replace the raw-second AB index with the log-ratio index ln(NonAlc_Stimuli) − ln(Alc_Stimuli). It is computed from the same winsorised, collapsed participant means as the anchor; all means exceed 1.4 s, so the logarithm is defined. The model stays OLS on AUDIT_TOTAL with an intercept, N = 99.
- **Full effective specification.** `lm(scale(AB_log) ~ scale(AUDIT))` with classical standard errors; the 95% CI of the standardised β uses df = 97.
- **Cells.**
  - (a) Anchor: the standardised β for raw AB.
  - (b) Check: the standardised β for log-ratio AB. This cell is labelled.
  - (c) Reported, unlabelled: raw AB on AUDIT plus the centred overall mean RT (the mean of the four cells), giving AUDIT's partial β.
  - (d) Diagnostic: r(AUDIT, overall mean RT) with a 95% CI. If this correlation is near zero, the artefact route is closed whatever (b) shows.
- **Standing: `equally_defensible`.** Both the absolute and the proportional scales are used for RT bias indices, with no consensus winner.
- **Estimand relation: `changed_estimand`.** The bias is proportional rather than absolute, with no exact mapping between the two. Role: `separate`. It never changes C2's label.
- **Rule.** Axis C directional label on the standardised β. δ = 0.5 × the anchor standardised β (descriptive). w₀ = the width of the anchor β CI.
- **Gates and fallbacks.** Gate: all eight collapsed means are greater than 0, which the schema already shows. There is no fallback.
- **Packages.** base R (stats), readxl, dplyr, parameters (for the standardised CI cross-check).
- **What a sceptic would conclude.**
  - `holds` with (d) near zero: the AUDIT association is not an artefact of general slowing.
  - `weakened` or `does_not_hold` together with a clear AUDIT–speed correlation in (d): the C2 slope depends on the absolute-seconds scale and is better described as "heavier drinkers are slower, and their raw differences are larger". This is reported beside C2.
- **Expected duration.** About 30 minutes.

### Check 4. C3: split-half reliability of the AB index itself (test–theory; separate, or core for C3-B if split)

- **Claim and statistics.** C3: abs_vcs_alpha_bound, txt11_cocron_pct, and t1_*_alpha and t1_*_omega as context.
- **Threat and evidence.** This is T11. Table 1 (p. 26) reports reliability "for RT" within each cell, and Claims C3 notes that no reliability is reported for the AB difference score. The abstract nevertheless concludes "a highly reliable method for assessing alcohol-related AB" (p. 2), and p. 14 compares this with bias-score paradigms. Condition RTs correlate strongly across people, so the difference can be much less reliable (Hedge et al., 2018). The trial-level inputs exist (schema: 32 × 4 response_time, onset, response_box and stim_b arrays), but the Table 1 settings were not released.
- **Specification.**
  - **Decoding.** Trial RT = response_time + onset (the schema's inferred encoding). A trial is correct when response_box equals the expected code in Box_Coordinates.xlsx (Correct sheet). The join uses trimmed basenames with case normalised. Each trial is assigned to a beverage block (stim_b1–b4 = beer, cola, wine, lemonade) and to present or absent from its stimulus name.
  - **Splitting.** In each of 5,000 permutations (seed 20200131), split each participant's correct trials at random into halves of equal size, within each beverage × presence cell.
  - **Rebuilding the index.** Rebuild each half's AB index exactly as the anchor does: average the two alcoholic and the two non-alcoholic blocks within presence, average over presence, and apply the anchor's 3 SD next-value replacement to the four collapsed cells within each half. The half AB is non-alcoholic minus alcoholic.
  - **Estimate.** Take the Pearson r between half AB scores across the 99 participants and apply Spearman–Brown (2r/(1 + r)). The point estimate is the median over permutations.
  - **Sampling interval.** A Fisher-z 95% CI around the median uncorrected r with n = 99, transformed through Spearman–Brown. This interval carries the rule.
  - **Also reported.** The 2.5–97.5 percentile range over splits, and a participant bootstrap cross-check (`boot`, 1,000 resamples × 100 splits each, percentile interval).
  - **Calibration.** The same procedure for each of the four collapsed condition RTs, to show the contrast with Table 1.
- **Cells.**
  - (a) Split-half reliability of the AB index (labelled).
  - (b) Split-half reliability of the four condition RTs (calibration, unlabelled).
  - (c) Gated secondary cell: whether the "superior to 69%" comparison holds like for like. Use `cocron::cocron.two.coefficients(alpha = c(r_AB, r_comp), n = c(99, n_comp), items = c(2, k_comp), dep = FALSE, los = .05)` on S2's comparator inputs, and report the share the VCS AB index significantly exceeds against 69%. This cell runs only if S2's comparator coefficients are bias-score reliabilities with stated n; otherwise it is recorded as not like for like and not run.
- **Standing.**
  - Under the current C3 definition this is a diagnostic, with no original choice being replaced.
  - If C3 is split, the standing for C3-B is `correction`. Reading condition-RT internal consistency as the reliability of a difference-based bias measure is invalid by the cited methodological consensus (Hedge et al., 2018; Parsons et al., 2019), and that consensus covers this design: a within-person difference between two RT conditions.
- **Estimand relation.** `changed_estimand` for C3 as currently defined (reported beside it). `same_estimand` for a C3-B split.
- **Rule.** Fixed margin from the paper: .79 (the abstract's "α > .79"). Orient the estimate as ρ_SB − .79:
  - `holds` if the lower CI bound exceeds .79;
  - `does_not_hold` if the upper bound is below .79;
  - `indeterminate` otherwise.

  Values are also reported against .70 for context, without a label.
- **Gates and fallbacks.**
  - **Decode gate.** Among the 792 participant × beverage × presence cells of the final sample, at least 95% of recomputed correct-trial mean RTs must lie within 0.005 s of the released values (VisSearch_Raw / accuracy workbook), and at least 95% of recomputed accuracies must match exactly.
  - **Crosswalk gate.** As in Check 1.
  - **Trigger and fallback.** If the decode gate fails, use the formula fallback. It takes the collapsed-score reliabilities as composites (Mosier) of the Table 1 α values and the workbook cell variances and covariances, then computes the classical difference-score reliability r_D = (σ_X² r_X + σ_Y² r_Y − 2σ_XY)/(σ_X² + σ_Y² − 2σ_XY). This is reported as a point value only, and the leg counts as infeasible (`indeterminate`) with its cause. The fallback shares Table 1's raw-RT α, so it tends to overstate.
  - **Monte Carlo error.** Report the MCSE of the median. If it exceeds 0.005, rerun with 20,000 permutations; this is a locked rule, not a fallback.
- **Packages.** R.matlab, readxl, dplyr, tidyr, boot, psych (for the calibration α cross-check), cocron.
- **What a sceptic would conclude.**
  - `holds`: a genuinely notable result. The AB index, not just RT speed, is reliable, which supports C3's conclusion and the like-for-like superiority claim.
  - `does_not_hold`: the "excellent reliability" applies to how fast people search, not to the bias measure used in C1 and C2. C3's conclusion and the comparison with bias-score paradigms are then misaligned, and C2's correlation is constrained by an unreliable outcome.
- **Expected duration.** About 3–4 hours, most of it spent on decoding and the gate.

### Check 5. C2 and registered H2: the preregistered simultaneous multiple regression (test–theory; separate)

- **Claim and statistics.** C2: t3_s1_audit_b, t3_s1_audit_beta, txt12_audit_beta, txt12_audit_p. Context: SC1 (Table 3 Steps 2–3, not in targets).
- **Threat and evidence.** This is T12. The registration specifies "A multiple regression analysis" with AUDIT total, the ACQ-SF mean and the 12-item DMQ mean (prereg pp. 1–2). The paper hypothesises that each predictor predicts AB "positively and independently" (p. 6). It runs a three-step hierarchical model with four DMQ subscales and reads Step 1 as confirming. Only the subscale change is flagged as a deviation (p. 11). In Table 3, AUDIT's Step 2 and Step 3 CIs include zero.
- **Single change.** Replace the Step 1 zero-order model with the registered simultaneous model. The anchor AB outcome, N = 99 and OLS with classical standard errors are all unchanged.
- **Full effective specification.** `lm(AB ~ AUDIT_TOTAL + ACQ_mean + DMQ_mean)`:
  - ACQ_mean = ACQ_Total/12, using the workbook's reverse-scored items 3, 8 and 11;
  - DMQ_mean = DMQ_TOTAL/12, the 12-item mean, which leaves the subscale-label swap (T4) irrelevant;
  - no interactions, centring or covariates.

  Reported: AUDIT's b, SE, 95% CI and standardised β (all variables z-scored, df = 95); the ACQ and DMQ coefficients; the model F and R²; and the VIFs.
- **Cells.**
  - (a) Anchor: the Step 1 AUDIT β.
  - (b) Check: AUDIT's partial β in the registered model. This cell is labelled.
  - (c) Reported: the registered model's omnibus F for all three predictors.
- **Standing: `equally_defensible`.** Hierarchical entry with AUDIT first is a defensible order grounded in theory, so it is not invalid. The departure makes the check eligible; it does not make it a correction.
- **Estimand relation: `changed_estimand`.** This is a partial slope, not the zero-order slope. Role: `separate`. It is reported beside C2 and never changes C2's label.
- **Rule.** Axis C directional label on the standardised β. δ = 0.5 × the anchor Step 1 β (descriptive). w₀ = the width of the anchor β CI.
- **Gates and fallbacks.** Gate: ACQ_Total and DMQ_TOTAL in Analysis Data must reproduce the raw item sums for all 99 rows. If any row fails, recompute both from the raw item sheets (a locked rule, not a fallback).
- **Packages.** base R, readxl, dplyr, car (VIF), parameters.
- **What a sceptic would conclude.**
  - `holds`: AUDIT predicts AB independently of craving and motives, as hypothesised.
  - `weakened_uncertain` or `does_not_hold`: AUDIT's zero-order association stands, but the registered claim that it predicts *independently* is not supported. AUDIT, craving and social motives then share one modest association with AB.

  This partly restates what Table 3 already shows, and the report should credit that table.
- **Expected duration.** About 30 minutes.

### Threats the data cannot test, and proposals deferred

- **Untestable from the released files:**
  - whether low-level stimulus features or alcohol content drive the effect (T14), given two exemplar pairs and no non-drinker comparison;
  - engagement versus disengagement (T14, from `intake/prior_knowledge.md`);
  - effects of the questionnaire-first order (T15);
  - whether File S2's comparator coefficients refer to bias scores. This decides whether Check 4(c) runs; it can be read from S2 before the lock.
- **Deferred but eligible:**
  - trial-level trimming or medians (T3), which shares Check 4's decode gate and could be added cheaply if the gate passes;
  - the registered multivariate-outlier rule (T2);
  - the accuracy-exclusion sensitivity (T1), which overlaps the authors' S1;
  - a speed–accuracy diagnostic for C1 (T13).
- **Left untested:** SC1's absence claim, because no informed SESOI or defended prior exists for incremental variance (T15).
- **Shared assumptions:**
  - Checks 1, 2, 3 and 5 keep the anchor's 99-person sample, its cell-level 3 SD replacement and correct-trial mean RTs. Their scope is conditional on those choices.
  - Check 4 alone rebuilds the cells from trial data.
  - Check 2 keeps the raw-second AB scale that Check 3 challenges.

STATUS: ok
