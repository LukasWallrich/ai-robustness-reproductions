# Design memo: Heiserman & Simpson (2023), Studies 1–6

Sources read: `intake/claims.md`, `intake/paper.pdf`, `intake/supplement.pdf`, `intake/targets.yaml`, `intake/prior_knowledge.md`, both codebooks, `dossier/schema_summary.md`, `dossier/code_static/replication code.do` (cited as "code line n"), `env/`, and both rubrics. Nothing was run on study data. The arithmetic below uses only values printed in the paper and supplement. Pages are PDF pages; supplement pages are given as printed page numbers.

## Part 1. Three-level threat scan (before narrowing)

**T1. Analytical; C1, C2. Fixed-effect, normal-reference inference with five heterogeneous studies.** The mini meta-analysis (Goh et al. procedure, Excel; p. 8; code line 15) pools k = 5 studies that differ in outcome (stated tokens versus real attempts) and in population (students versus mTurk). It uses z-based common-effect inference. For advantaged versus control, the printed d = −0.23 with s.e. ≈ 0.08 gives z ≈ 2.9 (P = 0.003; SI Table 8). A t reference with 4 d.f. has a critical value of 2.78, so this contrast sits close to the threshold once between-study variation is allowed for.

**T2. Analytical (functional form); C1, C2. Log-OLS replaced the preregistered models after review.** The preregistrations specified ANOVA/OLS/Poisson on raw counts (SI p. 29). The authors concede that negative binomial is "the more suitable count model" and that log-OLS was used "in part to facilitate meta-analysis" (SI p. 35). Under raw and NB models, the smaller contrasts lose significance in single studies and in the pooled Studies 3–5 model (p. 4; SI Tables 8, 9a, 21; for example, the pooled NB advantaged P = 0.092).

**T3. Analytical; C3. KHB forces one slope from mediator to outcome across conditions.** The linear KHB model (code line 271) has no condition × mediator term. In control, the mediator sits near its ceiling: the mean slope is 22.2 on a 0–25 range (SI Table 14), 25.4% of rows are at the bound and 55.3% of Study 2 rows are at its ceiling (schema). The slope may therefore differ by condition, and the percentages mediated depend on that restriction.

**T4. Analytical / test–theory; C3 interpretation. A difference in significance is read as a difference in mechanism.** The direct effects in Fig. 3 have P = 0.601 (advantaged) and P = 0.004 (disadvantaged). The proportions mediated, 76.8% versus 43.2%, are read as evidence of an extra stress pathway for the disadvantaged (p. 4; Discussion p. 5). That difference is never tested, and neither percentage has an interval. The indirect effects are nearly equal (−0.15 versus −0.19; SI Table 15), so the gap in percentages comes from the total effects.

**T5. Data processing; C1, C2. Exclusions conditioned on a post-treatment manipulation check.** 142 workers (12%) were excluded for failing any check, including the manipulation check (p. 7). Differential exclusion was tested only pooled across studies (χ²(2) = 3.33 on p. 7; F(2,1180) = 1.66 in SI §1). The excluded rows for Studies 2, 4 and 5 (7, 48 and 87) are released with `cond` and raw effort (schema: analytic flags and missingness counts).

**T6. Test–theory (identification); C3. Mediator–outcome confounding.** The slope was measured, not manipulated, and the mediation was not preregistered (SI p. 40). General engagement or task comprehension could raise both the stated slope and effort. No sensitivity analysis is reported. Identification cannot be tested; only a sensitivity diagnostic is possible (listed under "considered").

**T7. Data processing; C3. Construction of the mediator.** The averaged adjacent differences telescope to (much higher − much lower)/4 (schema; p. 7), so only the two endpoint ratings enter, and both are heavily censored (42.9% at 0%, 48.1% at 100%). One record exceeds the ±25 bound (32.5), and the preparation code is absent. This is unlikely to flip C3: it is one row among about 940. Dependence on the endpoints is a measurement note.

**T8. Data processing; C1. Duplicate full rows without a participant key.** There are 79 repeat copies (112 rows in duplicate groups; schema). Study 1 rows carry essentially `cond` (3 levels) × `tokens` (11 levels) for 102 rows, so identical rows are expected there. A pre-lock tabulation of duplicate groups by study settles the question without touching results. A de-duplication sensitivity check should be promoted only if any group lies in Studies 3–5, where about 30 fields are populated.

**T9. Test–theory (scope); C1. Pooling stated and real effort.** The stated-effort studies give the largest disadvantage effects (−0.94, −0.85), against −0.36 to −0.56 for real effort (SI Table 8). The printed s.e.s imply visible heterogeneity in the disadvantage contrast. Real-effort-only results are already printed (Studies 3–5 pooled, SI Table 8), so this is a scope note rather than a new check. T1's check reports Q, I² and τ².

**T10. Test–theory; C1 / SC3. The rank-order argument overstates the evidence.** "All studies consistently found the same rank ordering … unlikely if differences … were null" (p. 6). Given the large disadvantage effect, nearly all the remaining information concerns advantaged < control in 5 of 5 studies. That is an exact sign test with one-sided p = 1/32 and two-sided p = 0.0625. It is a rhetorical point and could not flip the meta-analytic claim, so no check is proposed.

**T11. Test–theory; C3. Category size as a second shifter of the mediator.** In Study 5, majority/minority status moved reward expectations but not effort (SI pp. 36–37, Tables 22–23). If it also moved the slope, the lack of an effort response counts against the slope's causal role. This is testable as a Study 5 interaction (first stage versus reduced form), but power is low and the exclusion restriction is doubtful. Not proposed; diagnostic candidate.

**T12. Analytical (code versus Methods); C1 robustness rows.** Code lines 232 and 241 apply the `|| study:` random-effects syntax to `poisson` and `nbreg`, which those commands do not accept. The pooled Poisson/NB rows of SI Tables 9a, 9b and 21 cannot come from these lines as written. This matters for reproduction (Axis A) of secondary rows, not for focal estimates.

**T13. Analytical; C4. Study 6 single-sample t-tests on bounded, ceiling-heavy items.** 22–28% of responses are at the top of the 1–7 scale (schema). The means of 1.08–1.69, with CIs far from 0 and n = 107, leave no room for multiplicity correction or non-normality to flip any test. Unlikely to flip.

**T14. Test–theory; C4. The self-fulfilling prophecy is inferred without a comparison condition.** Managers are told that one arbitrary group does 12% more work and then rate it higher, warmth included (a halo or demand pattern). "Did not have a priori discriminatory attitudes" is not measured, and the side of the bipolar scale on which the advantaged category appeared is not in the file. Untestable from the released files.

**T15. Test–theory (mechanism); C1. An alternative route for the advantaged.** Advantaged participants also learn that their co-worker is disfavoured, so inequity aversion or guilt could reduce effort without any decoupling. There is no measure of either, so this is untestable.

**Level coverage.** Data processing: T5, T7 and T8; only T5 is consequential and testable. Analytical good practice: T1–T4, T12 and T13. Test–theory alignment: T6, T9–T11, T14 and T15; the consequential parts (identification of the mediator, the Study 6 design, alternative mechanisms) are untestable from the released files apart from sensitivity diagnostics.

**Absence claims.** SC2 (quality unaffected), SC4 (category size did not affect effort) and the implied null direct effect of advantage (Fig. 3, P = 0.601, read as "mostly a matter of recognizing…") are all absence claims. None has an informed smallest effect of interest. The authors' power target, d = 0.40 (p. 7), is a design choice, not a benchmark for work quality or for direct effects, and I know of no defended field benchmark for these constructs. They are left untested. Check 4 handles the third claim through a direct contrast instead.

**Untestable from the released files.** Session or lab clustering in the student studies (no session key); the reasons for each exclusion (no logs; schema); Study 6 exclusions (no records); reactivity of the bonus-expectation questions on later effort; T6 identification beyond sensitivity analysis; T14; T15; generalisation from overt, arbitrary-category discrimination (authors' caveat, p. 6).

## Part 2. Proposed checks

Each check refits a faithful R translation of the original specification (`anchor_mode: translated`): the Stata lines cited, and the Goh workbook formulas for the mini meta-analysis, with `sample==1`, Study 5 pooled over majority/minority, and no covariates. Each check compares with that rerun, not with the printed values. Checks 1–3 address the estimator, functional form and inference. Checks 4 and 5 go where the next-largest threats lie.

### Check 1: heterogeneity-adjusted small-k inference for the mini meta-analysis (core)

- **Claims and IDs.** C1: `p4_meta_dis_ctrl_{d,ci_lo,ci_hi,p}`, `p4_meta_adv_ctrl_{d,ci_lo,ci_hi,p}`, `fig2_meta_adv_p`, `fig2_meta_dis_p`. C2: `p4_meta_dis_adv_{d,ci_lo,ci_hi,p}`.
- **Threat and evidence.** T1: Methods p. 8; SI p. 14, Table 8; code line 15. With k = 5 and z-based inference, between-study variation is assumed away even though the studies differ in outcome and population. The asymmetric printed interval for C2, (−0.43, −0.12) around −0.25, suggests the workbook pools on the Fisher-z(r) scale and converts back.
- **Single change.** Replace the anchor's model-based variance and normal reference with the Knapp–Hartung variance, using the ad hoc truncation, and a t reference with k − 1 = 4 d.f. The point estimate, effect scale, weights and per-study inputs stay those of the anchor.
- **Full effective specification.**
  - **Anchor (A0).** The workbook sheet `tokens and ln_numbersearches` is translated to R. Its inputs (per-arm n, mean and SD of tokens in Studies 1–2 and of ln attempts in Studies 3–5, `sample==1`) are recomputed from the data and checked against the workbook's cached inputs. The translation applies the workbook's own d formula, including any small-sample correction, its pooling scale, its weights aᵢ, the pooled estimate ȳ, the model-based variance V_A and its test.
  - **Check (A2).** φ̂ = Σ aᵢ(yᵢ − ȳ)² / [(k − 1) · V_A · Σ aᵢ]. This reduces to Q/(k − 1) when aᵢ = 1/vᵢ and V_A = 1/Σaᵢ, for example N − 3 weights on Fisher z. Then V_KH = V_A · max(1, φ̂), and the 95% interval is ȳ ± t₀.₉₇₅,₄ √V_KH, back-transformed with the anchor's conversion. P is two-sided from t₄.
  - **Implementation.** Closed form in base R. When aᵢ = 1/vᵢ, cross-check against `metafor::rma.uni(yi, vi, method = "EE", test = "adhoc")` to within 1e-8.
- **Cells compared.**
  - A0: anchor.
  - A1: inverse-variance equal-effects with a z test. This isolates the weighting if the anchor's weights are not inverse-variance.
  - A2: the check; it sets the label.
  - A3 (reported only; changed weighting): REML random effects with Hartung–Knapp–Sidik–Jonkman inference (`test = "knha"`), with τ², I², Q and a 95% prediction interval.
  - A4 (reported only): Knapp–Hartung without truncation.
- **Standing: `equally_defensible`.** Common-effect inference is valid conditional inference about these five samples, and Goh, Hall & Rosenthal (2016) recommend it for one's own studies. But the claims are general (title and abstract), and the studies vary in outcome and sample. For that situation with few studies, heterogeneity-adjusted t-based inference is recommended (Hartung & Knapp 2001; IntHout, Ioannidis & Borm 2014; Röver, Knapp & Friede 2015 for the truncation). There is no consensus that decides the matter for k = 5.
- **Estimand: `same_estimand`.** Same contrasts, scale, weights and point estimate; only the variance and the reference distribution change. If |A1 − A0| > 0.02 d, the weighting is recorded as an inseparable difference between the anchor and the standard common-effect estimator.
- **Rule.** Axis C directional, oriented so that a reduction is positive, at 95%. δ = 0.5 × |anchor estimate| for each contrast; this is descriptive ("below half the anchor in this sample"). The point estimate is unchanged, so the label turns on whether the interval excludes 0, with w₀ = A0's width. C1 requires both contrasts ("all"), so its leg takes the weaker of the two labels. C2 is its own leg.
- **Gates and fallbacks.** A0 must reproduce the workbook's cached per-study d and pooled values to 1e-6; if not, it is resolved in Step 1B before the lock. If the workbook's P comes from a Stouffer combination rather than the pooled estimate, the label still rests on A2's interval and the mismatch is recorded. Any non-positive vᵢ makes the check infeasible (`indeterminate`). The check is deterministic, with no seed or fallback.
- **Packages.** Base R `stats`; `haven` 2.5.5; `readxl` 1.5.0 (cached reference values); `metafor` 5.0-1 (cross-check; confirm before the lock that `test = "adhoc"` is accepted, otherwise the closed form alone stands); `jsonlite` 2.0.0.
- **What a sceptic concludes.**
  - **Holds:** the advantage and disadvantage effects survive allowing for between-study variation with five studies.
  - **Interval reaches 0 for advantaged versus control:** "advantaged workers also reduce effort" holds only if the five studies share one effect. C1 would read Fragile, and so would C2 if its interval also reaches 0.
  - **Reported cells:** τ̂² and the prediction interval show whether a new study of this kind would be expected to show the advantaged reduction.
- **Duration.** Minutes.

### Check 2: transformation-invariant pooled effect (probability of superiority) (separate)

- **Claims and IDs.** C1 (both contrasts) and C2, the same IDs as Check 1, reported beside them.
- **Threat and evidence.** T2: SI pp. 29–35, Tables 8, 9a and 21; p. 4. The authors' log choice departs from the preregistration and was partly made to enable the meta-analysis. A rank-based effect is invariant to the contested monotone transformation (raw, log or square root). It is also insensitive to the 1–30 bounds and to single-attempt cases, which the log scale stretches.
- **Single change.** The per-study effect metric changes from Cohen's d on tokens or log attempts to the probability of superiority, A = P(Y_reference > Y_focal) + 0.5·P(tie). Raw tokens are used in Studies 1–2 and raw attempts in Studies 3–5; log and square root give the same A. Orientation: control is the reference for both C1 contrasts, and advantaged is the reference for C2. A > 0.5 means less effort in the focal condition.
- **Full effective specification.** Data as in the anchor (`sample==1`, nonmissing `cond`, Studies 1–5, Study 5 pooled). Per-study A uses midranks for ties, with the DeLong placement-value variance. A is pooled by inverse-variance equal effects with a z test at 95%. This mirrors the anchor's common-effect model, so only the metric changes.
- **Cells compared.**
  - B0: anchor d (A0 of Check 1).
  - B1: pooled A; sets the label.
  - B2 (reported): pooled A with the Check 1 Knapp–Hartung variance and t₄.
  - B3 (reported): per-study A.
  - B4 (descriptive only): the normal-theory equivalent √2·Φ⁻¹(A). The mapping is inexact.
- **Standing: `equally_defensible`.** Raw counts were preregistered, log-OLS was adopted after review, and NB is conceded to be more suitable. Competent analysts could choose any of these, and A sidesteps the choice for a directional claim.
- **Estimand: `changed_estimand`.** The scale is a probability of superiority with no exact mapping to d, so the result is reported beside the claims and never called a contradiction.
- **Blinding: `prior_informed`.** `intake/prior_knowledge.md` reports that evidence for the smaller contrasts weakens in a pooled NB extension, which bears on the same threat. Origin: paper p. 4; SI §7.1; prior_knowledge. The check is separate in any case.
- **Rule.** Directional on A − 0.5. δ = 0.5 × (Φ(|d_A0|/√2) − 0.5) for each contrast, descriptive and taken from the anchor.
- **Gates.** Every study arm must have at least 20 observations and non-degenerate ranks; otherwise that study is infeasible and the pooled cell is reported over the remaining studies, labelled `indeterminate`. Deterministic.
- **Packages.** Base R `stats`; `metafor` 5.0-1 (pooling cross-check); `haven`; `jsonlite`.
- **What a sceptic concludes.**
  - **Holds:** the reductions are not created by the log scale.
  - **Fails or is uncertain for the advantaged contrast:** that contrast depends on how effort is scaled, so the claim should be confined to the log-scale mean.
- **Duration.** Minutes.

### Check 3: mediation allowing a condition × mediator interaction (core for C3)

- **Claims and IDs.** C3: `stab15_log_adv_diff_{b,se,p}`, `stab15_log_dis_diff_{b,se,p}`, `p4_med_adv_pct`, `p4_med_dis_pct`, `fig3_adv_reduced_p`, `fig3_adv_full_p`, `fig3_dis_reduced_p`, `fig3_dis_full_p`.
- **Threat and evidence.** T3: code line 271; SI Table 14 (control means 21.6–23.5 against a maximum of 25); schema ceiling shares. A common slope from mediator to outcome is imposed, and in control the mediator varies little and is bunched at the ceiling.
- **Single change.** Add `cond × z_slope` to the outcome model and decompose by the counterfactual natural-effects formulae (VanderWeele 2015; Valeri & VanderWeele 2013).
- **Full effective specification.**
  - **Anchor.** OLS on `sample==1` rows with nonmissing `z_ln_effort`, `z_slope` and `cond` (Studies 2–5), with no study terms and no covariates. Reduced model: Y ~ cond. Full model: Y ~ cond + M. The KHB difference equals reduced minus full, which in linear OLS on a common sample equals a·b. Its s.e. is the KHB delta-method s.e. with a normal reference.
  - **Check.** M ~ cond, giving a_t and the intercept β₀ᴹ. Y ~ cond + M + cond:M, giving γ_t, b and θ_t. For each contrast t ∈ {adv, dis} against control:
    - total natural indirect effect, TNIE_t = a_t(b + θ_t);
    - pure direct effect, PDE_t = γ_t + θ_t·β₀ᴹ;
    - TE_t = PDE_t + TNIE_t;
    - percent mediated = TNIE_t / TE_t.
  - **Inference.** Delta method with a block-diagonal covariance (M and Y models), normal reference, 95% intervals, matching KHB's inference so that only the model changes.
- **Cells compared.**
  - C0: anchor KHB.
  - C1: TNIE; sets the label.
  - C2 (reported): the pure natural indirect effect, a_t·b.
  - C3 (reported): stratified bootstrap percentile intervals for TNIE (B = 5000, strata study × condition, seed 20261212).
  - C4 (reported): the 2-d.f. F-test of cond × M.
- **Standing: `equally_defensible`.** The literature above recommends allowing an exposure–mediator interaction by default. The no-interaction model is valid and more efficient if the interaction is absent. The ceiling in control gives a specific reason to expect one.
- **Estimand: `same_estimand`.** Both target the natural indirect effect of each condition on standardised effort through the standardised slope, in the same sample and on the same scale. Product of coefficients is that effect under the no-interaction restriction.
- **Rule.** Directional for each contrast, oriented so that a negative TNIE counts as positive. δ = 0.5 × the anchor KHB difference for that contrast, descriptive. C3 requires both contrasts ("all"), so the leg takes the weaker label.
- **Gates.**
  - The identity TE_t = reduced-model coefficient must hold within 1e-8, or the translation is wrong. That is fixed in Step 1B and does not trigger a fallback.
  - The bootstrap cell is reported only. Failed resamples are counted, and none may be replaced.
- **Packages.** Base R `stats`; `boot` 1.3-32; `haven`; `jsonlite`.
- **Shared assumptions.** This check keeps sequential ignorability (T6), pooling without study terms, and the log outcome that Check 2 questions. Its scope is conditional on them.
- **What a sceptic concludes.**
  - **Holds:** mediation of both effects does not depend on assuming one slope for all conditions.
  - **Advantaged TNIE interval includes 0:** mediation of the advantage effect, the 76.8% headline, rests on that restriction, and C3 is Fragile.
- **Duration.** Minutes, including the bootstrap.

### Check 4: a direct test of the differential-mediation reading (separate diagnostic)

- **Claims and IDs.** C3's interpretation on p. 4 and in the Discussion on p. 5: for the advantaged, reduced effort is "mostly" decoupling, while "just over half" of the disadvantage effect may reflect stress. IDs: `p4_med_adv_pct`, `p4_med_dis_pct`, `fig3_adv_full_p`, `fig3_dis_full_p`. This is not a focal-claim leg.
- **Threat and evidence.** T4: Fig. 3 (P = 0.601 versus 0.004); SI Table 15 (similar indirect effects); no test of the difference and no intervals for the percentages.
- **Single change.** Nothing is re-specified. The anchor full model is kept, and the contrast the interpretation needs, which the paper did not run, is added.
- **Full effective specification.** Anchor full model, Y ~ cond + M, OLS, same sample as Check 3. Primary quantity: Δ_direct = γ_dis − γ_adv, a Wald t test with classical OLS variance and residual d.f., matching Stata `reg`, at 95%.
- **Cells compared.**
  - D0: Δ_direct; sets the label.
  - D1 (reported): Δ_indirect = (a_dis − a_adv)·b, delta method.
  - D2 (reported): percent mediated for each contrast, and the difference between the two percentages, with stratified bootstrap percentile intervals (B = 5000, strata study × condition, seed 20261213).
- **Standing and estimand.** Diagnostic, with `role: separate`. It never alters C3's label.
- **Rule.** Directional on Δ_direct, oriented so that a more negative disadvantage effect is positive. δ = 0.5 × the rerun estimate, descriptive.
- **Gate (D2).** If more than 2.5% of bootstrap draws have TE_adv ≥ 0, the ratio's interval is reported as unbounded rather than as percentiles.
- **Packages.** Base R; `boot` 1.3-32.
- **What a sceptic concludes.**
  - **Holds:** disadvantage carries an unmediated component beyond that of advantage. This is consistent with an added-burden account but does not show it, since stress was not measured and direct effects absorb any confounding of the mediator and outcome.
  - **Fails or is uncertain:** the 76.8% versus 43.2% contrast cannot be told apart in these data, and the stress reading lacks support from this analysis.
  - **Wide D2 intervals** on their own would show that "three-quarters" is imprecise.
- **Duration.** Minutes.

### Check 5: all randomised workers, including excluded records (separate)

- **Claims and IDs.** C1 (both contrasts) and C2, the same IDs as Check 1.
- **Threat and evidence.** T5: p. 7; SI §1; schema. The released excluded rows carry `cond` and raw effort, and the exclusions include a post-treatment manipulation check. Differential exclusion was tested only pooled across studies.
- **Single change.** Drop the `sample==1` filter for rows with a nonmissing `cond` and a nonmissing outcome.
- **Full effective specification.** Studies 2, 4 and 5 gain 7, 48 and 87 rows; Studies 1 and 3 have no excluded rows. ln attempts are recomputed from `numbersearches` for every row, because `ln_numbersearches` is missing for excluded rows. Per-arm n, means and SDs are fed to the translated workbook formulas, so d is unaffected by within-study rescaling. Pooling, test and α follow the anchor.
- **Cells compared.**
  - E0: anchor.
  - E1: all randomised workers; sets the label.
  - E2 (diagnostic): exclusion rate by condition within each study, with a Fisher exact test on each 2 × 3 table, and mean effort of excluded workers by condition.
- **Standing: `equally_defensible`.** The filters were preregistered for Studies 4–5, and some are pre-treatment (Captcha, bot and attention checks), but the manipulation check is post-treatment. Reasons for each exclusion are not released, so neither population is decisively correct.
- **Estimand: `changed_estimand`.** The population is all randomised workers, including probable bots, so the result is reported beside the claims.
- **Blinding: `prior_informed`.** `intake/prior_knowledge.md` reports that including excluded worker records supported the broad pooled OLS pattern. That report does not cover the meta-analytic advantaged contrast tested here. Origin: paper p. 7; schema; prior_knowledge.
- **Rule.** Directional, with δ = 0.5 × |anchor|, descriptive. C1 requires both contrasts ("all").
- **Gates.**
  - Recomputed ln attempts must equal the released `ln_numbersearches` on analytic rows within 1e-6.
  - The Study 1 row with missing `cond` stays excluded.
  - Rows with missing effort stay out and are counted by condition as attrition.
  - Deterministic.
- **Packages.** `haven`; base R; `jsonlite`.
- **What a sceptic concludes.**
  - **Holds, with balanced exclusions in E2:** the effects are not produced by conditioning on uptake of the manipulation.
  - **Advantaged contrast shrinks and E2 shows exclusions differing by condition:** that contrast may partly reflect who passed the manipulation check.
- **Duration.** Minutes.

### Considered and not proposed

- **Sensitivity to mediator–outcome confounding** (T6; Imai, Keele & Yamamoto 2010). This would report ρ* at which each indirect effect is zero, computed in closed form for linear models in base R. It is a legitimate diagnostic, and the cull may promote it. In linear models ρ* is close to the observed partial association between mediator and outcome, so it adds little beyond the printed β.
- **Leave-one-study-out and the pooled NB model.** Already reported in prior knowledge and SI Table 9a.
- **Real-effort-only pooling.** Printed in SI Table 8.
- **Study fixed effects in KHB.** SI Table 17 is nearly identical.
- **HC variance estimators.** Large unclustered samples, so theatre here.
- **Tobit for the token ceiling.** Censoring attenuates the contrasts and cannot create them.
- **Equivalence tests for SC2, SC4 and the advantaged direct effect.** No informed smallest effect of interest.
- **Study 5 category size as an instrument** (T11). Low power and a doubtful exclusion restriction.

STATUS: ok
