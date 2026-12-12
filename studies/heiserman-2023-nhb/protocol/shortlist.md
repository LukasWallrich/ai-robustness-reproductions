# Shortlist: Heiserman & Simpson (2023), Step 2B

Built from the three proposal memos alone (`protocol/proposals/memo_a.md`, `memo_b.md`, `memo_c.md`), judged against `rubrics/selection_and_standing.md` sections 2 to 5. Nothing was run on study data, and no fact was checked against the paper, code or schema at this stage; every piece of evidence below is as the memos cite it. Standing, role and blinding are the provisional positions the plan starts from.

**IDs.** Claims are C1–C4 and SC1–SC5. Memo proposals are `MA-1`…`MA-5`, `MB-1`…`MB-5`, `MC-1`…`MC-5`. Threat-scan items are `MA-T1`…`MA-T15`, `MB-T1`…`MB-T15`, `MC-T1`…`MC-T15`. Shortlisted checks are `S1`…`S8`.

## 1. Outcome

Fifteen full proposals reduce to **eight shortlisted checks**: two core (S1 for C1 and C2, S2 for C3) and six separate. Two proposals are cut outright (MA-5, MB-5). C4 has no check that passes the flip test and stays untested with unresolved threats.

| ID | Check | Claims | Merged from | Role | Standing / estimand | Blinding |
|---|---|---|---|---|---|---|
| S1 | Heterogeneity-adjusted small-k inference for the mini meta-analysis | C1, C2 | MA-1, MB-2, MC-1 | core | `equally_defensible` / `same_estimand` | `outcome_blind` |
| S2 | Mediation allowing a condition × mediator interaction | C3 | MA-2, MC-3 (bootstrap cell from MB-4) | core | `equally_defensible` / `same_estimand` | `outcome_blind` |
| S3 | Restore excluded workers with observed assignment and effort | C1, C2 (SC3 described) | MB-1, MC-5 | separate | `equally_defensible` / `changed_estimand` | `prior_informed` |
| S4 | Differential-mediation reading: direct-effect difference and uncertainty of the mediated shares | C3 interpretation | MC-4, MB-4 (shares) | separate | diagnostic | `outcome_blind` |
| S5 | Mediator construction: interior-range slope against the endpoint slope | C3 | MB-3, MA-3 (all-levels slope leg) | separate | `equally_defensible` / `changed_estimand` | `outcome_blind` |
| S6 | Competing reward-level mediator (with ρ* reported) | C3 | MA-3 (Leg 3A; ρ* from Leg 3B) | separate | diagnostic / `changed_estimand` | `outcome_blind` |
| S7 | Transformation-invariant pooled effect (probability of superiority) | C1, C2 | MC-2 | separate | `equally_defensible` / `changed_estimand` | `prior_informed` |
| S8 | Preregistered productive output (`score`) in Studies 3–5 | C1, C2 | MA-4 | separate | `equally_defensible` / `changed_estimand` | `outcome_blind` as declared by memo A |

Blinding is as the proposing memos declared it. The plan confirms each status against `intake/prior_knowledge.md`.

## 2. Disposition of every full proposal

| Proposal | Summary | Disposition |
|---|---|---|
| MA-1 | REML random-effects meta-analysis with modified Knapp–Hartung, t₄; `correction`, core | **Merged into S1.** Its REML model becomes a reported cell; its standing is not adopted (section 3, S1). |
| MA-2 | `cond × z_slope` in the outcome model; mean of the two natural indirect effects; BCa bootstrap; `correction`, core | **Merged into S2.** Its estimand and inference are reported cells; its standing is not adopted. |
| MA-3 | Leg 3A: `z_bonus_level` as a second mediator, plus an all-levels OLS slope. Leg 3B: ρ* sensitivity, plus a demographic-adjusted Studies 4–5 refit | **Split.** Competing mediator kept as S6. ρ* folded into S6 as a reported cell. All-levels slope merged into S5 as a cut variant. Demographic-adjusted refit cut (section 4). |
| MA-4 | `score` (number correct) replaces attempts, Studies 3–5; separate | **Kept as S8** with a narrowed anchor. |
| MA-5 | TOST for SC4 at ±0.20 SD; companion test of `cond × s5_majority` on the slope; separate, `prior_informed` | **Cut** (section 4). |
| MB-1 | Drop the `sample` flag, rebuild the mini meta-analysis; separate, `prior_informed` | **Merged into S3** (duplicate of MC-5). |
| MB-2 | Modified Knapp–Hartung with multiplicative residual variance on the original weights, t₄; core | **Merged into S1** (duplicate of MC-1; sets the label cell). |
| MB-3 | Interior-range slope on complete profiles, with a bridge on common rows; separate | **Kept as S5.** |
| MB-4 | Joint stratified bootstrap of the indirect effects (core) and Fieller sets for the mediated shares | **Split.** The bootstrap interval becomes a reported cell of S2; the share uncertainty merges into S4. Not kept as a second core check for C3 (section 3, S2). |
| MB-5 | Share of managers endorsing both competence and work outcomes; separate | **Cut** (section 4). |
| MC-1 | Knapp–Hartung variance with truncation, t₄, anchor weights and point estimate unchanged; core | **Merged into S1** (sets the label cell). |
| MC-2 | Probability of superiority pooled across Studies 1–5; separate, `prior_informed` | **Kept as S7.** |
| MC-3 | `cond × z_slope`; total natural indirect effect; delta method; core | **Merged into S2** (sets the label cell). |
| MC-4 | Wald test of the difference between the two direct effects; bootstrap intervals for the percentages; separate diagnostic | **Kept as S4**, merged with the share part of MB-4. |
| MC-5 | All randomised workers including excluded rows; separate, `prior_informed` | **Merged into S3** (duplicate of MB-1). |

## 3. Shortlisted checks

### S1. Heterogeneity-adjusted small-k inference for the mini meta-analysis (core; C1, C2)

- **Threat.** The headline pooled tests use a fixed-effect mini meta-analysis with a normal reference over five studies that differ in outcome (stated tokens in Studies 1–2, real attempts in Studies 3–5), population and incentives. All three memos propose this check, and all three scans raise it (MA-T6, MB-T8, MC-T1).
- **Evidence cited.** Paper pp. 4 and 8; SI Table 8 (p. 15 [14]); code lines 14–15 and 134–135, which delegate pooling to the Goh, Hall & Rosenthal workbook, sheet `tokens and ln_numbersearches`. Per-study effects range from d = −0.94 to −0.34 (disadvantaged versus control) and −0.56 to −0.20 (disadvantaged versus advantaged). For advantaged versus control, the printed d = −0.23 with s.e. ≈ 0.08 gives z ≈ 2.9, against a t₄ critical value of 2.78 (MC-T1). The asymmetric printed interval for C2 suggests the workbook pools on a transformed scale (MC-1), so the anchor must be translated from the workbook formulas, not from assumed defaults (MB-1 anchor text).
- **Specification kept.** MB-2 and MC-1, which coincide: keep the anchor's per-study inputs, pooling scale, weights and point estimate; replace the model-based variance with the Knapp–Hartung variance truncated at the anchor variance (multiplier max(1, φ̂)), and the normal reference with t on k − 1 = 4 d.f.; back-transform as the anchor does. MC-1's general formula for φ̂ is kept because it stays defined if the workbook weights are not inverse-variance; MB-2 would declare that case infeasible.
- **Cells.** Three label cells: disadvantaged versus control and advantaged versus control (C1, both required) and disadvantaged versus advantaged (C2). Reported, never setting the label: inverse-variance equal-effects with z, isolating the weighting (MC-1 A1); REML random effects with Hartung–Knapp–Sidik–Jonkman inference, τ², I², Q and a prediction interval (MA-1 primary, MC-1 A3); untruncated Knapp–Hartung (MC-1 A4); a real-effort-only Studies 3–5 estimate, descriptive (MA-1 companion; MC-T9, MA-T13).
- **Not carried over.** MA-1's meta-regression on stated versus real effort: five estimates, a 2-versus-3 split and 3 d.f. cannot discriminate, and the per-study table already shows the pattern. MA-1's Paule–Mandel fallback: the label cell is closed-form and needs none.
- **Standing.** `equally_defensible`, `same_estimand`, core, `outcome_blind` (MB-2, MC-1). MA-1 argues `correction`. Memo C's counter-argument stands unanswered in the memos: common-effect inference is valid conditional inference about these five samples, the cited procedure recommends it for one's own studies, and no consensus decides the matter at k = 5. Under the rubric an incomplete argument yields `equally_defensible`. REML is not the label cell because it changes the weights and the point estimate together with the variance, which a single change should not do.

### S2. Mediation allowing a condition × mediator interaction (core; C3)

- **Threat.** The KHB decomposition (code line 271) imposes one mediator-to-effort slope across control, advantaged and disadvantaged conditions and across Studies 2–5 (MA-T11, MB-T10, MC-T3).
- **Evidence cited.** Control slopes sit near the ceiling: means of 21.6–23.5 on a 0–25 range (SI Table 14); 25.4% of Studies 3–5 rows and 55.3% of Study 2 rows are at the bound (schema). The paper reports a slope–effort association of β = 0.40 in Study 2 against 0.18 in Studies 3–5 (p. 4). SI Table 17 adds study intercepts only, which does not test a common slope (MB-T10). Memo A notes Fig. 3 is labelled N = 844 although the line-271 sample spans Studies 2–5 (about 939–940); that is a reproduction item.
- **Specification kept.** MC-3: add `cond × z_slope` to the outcome model on the anchor's sample with no other change; the label cell is the total natural indirect effect a_t(b + θ_t) for each contrast against control, with delta-method inference and a normal reference so that only the model changes relative to KHB. The identity total effect = reduced-model coefficient is a translation gate.
- **Cells.** Two label cells (advantaged and disadvantaged, both required). Reported: the pure natural indirect effect a_t·b and the mean of the two (MA-2's estimand); a stratified (study × condition) bootstrap interval with rows resampled jointly (MC-3, MA-2, MB-4); the 2-d.f. test of the interaction; a real-effort-only Studies 3–5 fit, changed estimand (MA-2 companion).
- **Not carried over.** MA-2's HC3 Wald test (the rubric treats HC variants in large unclustered samples as theatre; MC "considered" agrees). MB-4 as a second core check: the memos show no condition under which a first-order interval for a product fails at n ≈ 940, so it does not pass the vulnerable-assumption screen in its own right; the quantity that is vulnerable is the ratio, which S4 takes up.
- **Standing.** `equally_defensible`, `same_estimand`, core, `outcome_blind` (MC-3). MA-2 argues `correction`. Memo C notes that the no-interaction model is valid and more efficient if the interaction is absent, so the choice has no decisive winner.
- **Shared assumptions.** Keeps sequential ignorability, the log outcome and pooling without study terms.

### S3. Restore excluded workers with observed assignment and effort (separate; C1, C2; SC3 described)

- **Threat.** 142 of 1,184 workers (12%) were excluded, partly for failing a manipulation check or reporting suspicion, both of which follow assignment. Differential exclusion was tested only pooled across studies (MA-T1, MB-T1, MC-T5).
- **Evidence cited.** Paper p. 7; SI section 1; schema: 7 of 103 rows excluded in Study 2, 48 of 306 in Study 4, 87 of 605 in Study 5, none in Studies 1 and 3. Excluded rows carry `cond` and raw effort; their derived fields are empty. Exclusion reasons are not released.
- **Specification kept.** MB-1 and MC-5 coincide: drop only the `sample == 1` restriction for rows with observed `cond` and outcome, recompute log attempts from `numbersearches`, rebuild per-arm inputs and pass them through the same translated workbook formulas. The Study 1 row without a condition stays out.
- **Cells.** The three pooled contrasts set the label. Reported: exclusion rate by condition within each study with Fisher exact tests, and mean effort of excluded workers by condition (MC-5 E2); the exact decomposition of each arm-mean change, and strict control > advantaged > disadvantaged ordering per study before and after, for SC3 (MB-1).
- **Standing.** `equally_defensible`, `changed_estimand`, separate, `prior_informed` (both memos: an earlier pooled-OLS inclusion analysis is reported in `intake/prior_knowledge.md`).
- **Limit carried.** The composite flag cannot separate pre-treatment bot and attention failures from post-treatment failures, so neither population is the randomised intention-to-treat sample.

### S4. Differential-mediation reading (separate diagnostic; C3 interpretation)

- **Threat.** The paper reads 76.8% mediated for the advantaged against 43.2% for the disadvantaged as a different mechanism (an added burden for the disadvantaged). The reading rests on a difference in significance between two direct effects, and neither percentage has an interval (MC-T4, MB-4, MB-T10).
- **Evidence cited.** Fig. 3: direct effects with P = 0.601 (advantaged) and 0.004 (disadvantaged). SI Table 15: indirect effects of −0.15 and −0.19, nearly equal; the advantaged total is only −0.19 with s.e. 0.08, so its percentage is unstable. Paper pp. 4–5.
- **Specification kept.** Nothing is re-specified. On the anchor full model the label cell is MC-4's Wald test of Δ_direct = γ_dis − γ_adv. The share uncertainty comes from MB-4: one joint stratified bootstrap of the anchor's coefficients, Fieller sets for each mediated share (retaining unbounded or disconnected sets), and its locked reading of "mostly" against 50%. MC-4's bootstrap interval is kept only for the difference between the two percentages, with its gate for totals near zero. Fieller sets replace MC-4's percentile intervals for the individual shares because they stay defined when the total effect approaches zero.
- **Standing.** Diagnostic, separate, `outcome_blind`. It never alters C3's label.

### S5. Mediator construction: interior-range slope (separate; C3)

- **Threat.** The published slope averages adjacent differences, which telescopes to (highest scenario − lowest scenario)/K, so only two heavily bounded endpoint ratings define the mediator (MA-T2, MB-T4, MB-T5, MC-T7).
- **Evidence cited.** Paper p. 7. Schema: 55.3% of Study 2 slopes and 25.4% of Studies 3–5 slopes at the maximum; 42.9% at 0 for the lowest scenario and 48.1% at 100 for the highest; one stored slope of 32.5 against a maximum of 25; item-level missingness and aliased slope variables feeding different models.
- **Specification kept.** MB-3: account for missing scenarios, alias agreement and the 32.5 record; on anchor rows with complete profiles, compare the rebuilt full-range slope with the interior slope (dropping one scenario at each end), standardised identically, with effort held fixed. The rebuilt full range on common rows supplies the benchmark; the shipped-score rerun is shown beside it.
- **Not carried over.** MA-3's all-levels OLS slope. With five equally spaced levels it equals (−2y₁ − y₂ + y₄ + 2y₅)/10, which puts a weight of 0.8 on the endpoint difference per step and 0.2 on the interior difference, so it barely departs from the published score and discriminates less than the interior slope.
- **Standing.** `equally_defensible`, `changed_estimand`, separate, `outcome_blind`. Memo C judged this threat unlikely to flip C3 (one aberrant row in about 940; endpoint dependence as a measurement note). Two memos propose it and the ceiling shares are large, so it stays as a separate check.

### S6. Competing reward-level mediator (separate diagnostic; C3)

- **Threat.** The manipulation moves the overall expected chance of reward as well as its slope, in opposite directions for the two treated arms, and on bounded scales a shift in level mechanically flattens the endpoint slope. The claimed pathway is the slope (decoupling), not the level (MA-T12, MB-T5).
- **Evidence cited.** Paper p. 3: +15.2 points (advantaged) and −14.2 points (disadvantaged) in expected bonus likelihood. Schema: `s2_tokens_mean` in Study 2 and `bonus_chance` in Studies 3–5; floor and ceiling shares of the scenario items (81.6%, 66.0%, 42.9%, 48.1%). Code line 271 has a single mediator.
- **Specification kept.** MA-3 Leg 3A: add the within-study standardised reward level as a second mediator in the anchor's linear system and report the slope-specific and level-specific products for each contrast, with a stratified bootstrap interval; collinearity between the two mediators, overall and within arm, is a gate on interpretability.
- **Reported cell.** ρ*, the residual correlation at which each anchor indirect effect is zero (MA-3 Leg 3B; MC "considered"). It gives the unresolved ignorability threat a number and carries no rule.
- **Standing.** Diagnostic, `changed_estimand`, separate, `outcome_blind`. A minority proposal kept because the threat is high-consequence for C3 and the memos show no defect.
- **Conditions for the plan.** Two mediators measured together have no causal order, so the products describe whether the slope association survives holding level fixed, not identified path-specific effects. The plan must establish from the codebook how `bonus_chance` relates to the scenario ratings; if it is an exact linear function of the items that define the slope, the check is infeasible as specified.

### S7. Transformation-invariant pooled effect (separate; C1, C2)

- **Threat.** The preregistrations specified raw-count models; log-OLS was adopted after review, partly to enable the meta-analysis, and the smaller contrasts weaken under raw and negative binomial models (MA-T3, MA-T7, MB-T3, MB-T9, MC-T2).
- **Evidence cited.** SI pp. 29–35, Tables 8, 9a, 18, 20 and 21; paper p. 4. Attempts are bounded at 1 and 30 with 4.2% and 4.3% at the bounds. Memo A adds that the information-criterion comparison in SI Table 20 omits the Jacobian of the log transformation (about +3,579), which would rank the log model below the negative binomial; that undermines the stated justification for the log scale and supports treating the scale as an open choice.
- **Specification kept.** MC-2: per-study probability of superiority on raw tokens or raw attempts (invariant to any monotone transformation), midranks for ties, placement-value variance, pooled by inverse-variance equal effects with z, mirroring the anchor's model so that only the metric changes. Reported: the same pooled quantity with the S1 variance and t₄; per-study values.
- **Standing.** `equally_defensible`, `changed_estimand`, separate, `prior_informed` (memo C: `intake/prior_knowledge.md` reports a pooled negative binomial extension bearing on the same threat).

### S8. Preregistered productive output in Studies 3–5 (separate; C1, C2)

- **Threat.** `score` (number of correct searches) was preregistered as a dependent variable for Studies 4 and 5 and is deposited, but appears in no reported table. Output is attempts × accuracy, and the disadvantaged were slightly more accurate, which offsets part of their lower attempt count (MA-T13).
- **Evidence cited.** SI Table 18 (p. 29 [28]); paper pp. 3 and 7 (r = 0.91 with attempts given as the reason for omission); SI Table 12 (accuracy +4.2 and +3.2 points versus control in Studies 4 and 5; +4.3 versus advantaged, P = .074); schema (`score` 0–29, 2.2% zeros, no missing values in Studies 3–5; workbook sheet `number correct, ln`).
- **Specification kept, narrowed.** The single change is the outcome, attempts to correct count, within Studies 3–5; estimator, pooling and contrasts must be identical in anchor and check. Memo A's primary anchor is the pooled negative binomial model at code line 241, which memo C reports cannot run as written (`|| study:` is not accepted by `nbreg`; MC-T12). The label cells therefore use the anchor that translates faithfully: the paper's raw-attempts Studies 3–5 specification, which MA-4 lists as its companion route, on the raw scale because ln(score) is undefined at zero. MA-4's negative binomial model with study fixed effects is a reported pair (attempts and score under the same model).
- **Standing.** `equally_defensible`, `changed_estimand`, separate (the rubric admits deposited, unreported outcomes only as separate checks). Memo A declares `outcome_blind`; the plan confirms this, because memo A's own scan ties the pooled negative binomial results to prior knowledge.
- **Caveat carried.** On the Studies 3–5 subset the two smaller anchor contrasts are themselves imprecise, so each `score` contrast is read against the same-subset attempts contrast and not against the five-study claim.

## 4. Cut, with reasons

- **MA-5, equivalence test for SC4 at ±0.20 SD.** The rubric allows an absence claim to be tested only against an informed margin. Memo A's margin is the generic small-effect benchmark, not one defended for a category-size interaction on log effort, and its second justification (0.20 SD as a share of the paper's own main effects) is estimated from the same sample, which the rubric bars from supporting equivalence. Memos B and C independently conclude that no informed margin exists for SC4. SC4 stays untested, and the plan records that non-significant interactions with s.e. ≈ 0.21–0.22 SD cannot establish absence.
- **MA-5 companion, `cond × s5_majority` on the slope (also MC-T11, MB-T11).** It cannot discriminate. With a mediator-to-effort coefficient of about 0.18 in real-effort studies, even a one-SD re-coupling of the slope implies an effort shift of about 0.18 SD, less than one standard error of the Study 5 effort interaction. Memo C adds that the exclusion restriction is doubtful.
- **MB-5, share of managers endorsing both competence and work outcomes (C4).** It fails the flip test for C4 as claimed. The claim concerns mean perceptions with standardised means of 1.18–1.60; a rule that tests prevalence against one half has no plausible outcome that contradicts it, and memo B itself declines to define what "vast majority" would require. Memos A and C independently find no testable C4 threat able to flip the claim. The conjunction point (five marginal tests do not show joint endorsement) is recorded as a limit on C4's wording.
- **MA-3 Leg 3B as a stand-alone check.** In a linear model ρ* is a re-expression of the anchor's partial mediator–effort association and has no outcome that could go against the claim. Kept only as a reported cell of S6.
- **MA-3 demographic-adjusted Studies 4–5 refit.** It changes the sample and adds nine covariates at once, and the released demographics do not measure the confounders the threat names (engagement, attentiveness), so an unchanged estimate would not reassure a sceptic.
- **Variants cut inside merged checks.** The stated-versus-real meta-regression and the Paule–Mandel fallback (S1); HC3 tests and a second core bootstrap check (S2); the all-levels OLS slope (S5). Reasons are given under each check.
- **Carried from the memos' own "considered" lists without change.** Leave-one-study-out and the pooled negative binomial model (already reported); study fixed effects in KHB (SI Table 17); HC variance estimators; Tobit for the token ceiling (censoring attenuates contrasts and cannot create them); equivalence tests for SC2 and for the advantaged direct effect (no informed margin; S4 addresses the latter through a direct contrast).

## 5. Threat-scan items

**Promoted.**

- **MB-T6, Study 5 condition mapping.** `s5_cond` codes 3–4 mean disadvantaged and 5–6 advantaged, the reverse of the `cond` label order, and Study 5 supplies 518 of the retained workers. Promoted as a gate on every anchor (verify the mapping, report conflicts, do not guess a repair), not as a check.
- **MC-T12, pooled count-model lines that cannot run as written.** Promoted as a constraint on S8's anchor and as a reproduction item for the secondary rows of SI Tables 9a, 9b and 21.
- **MB-T5 and MA-T12** enter through S6; **MC-T4** through S4; **MA-T7's Jacobian point** as evidence for S7's standing.

**High-consequence and not covered by any check.**

- **Duplicate rows (MA-T5, MB-T2, MC-T8).** 79 excess exact repeats and no participant key. De-duplication cannot separate repeat participation from legitimately identical sparse records and would down-weight common responses. Not promoted. The plan records it under unresolved threats and has the anchors report duplicate groups by study; memo C's concern applies if any group lies in Studies 3–5, where about 30 fields are populated.
- **Comparator bundle (MB-T13).** The control screen guarantees promotion on points; the treated screens add a manager override, a star and a reminder. C1's contrasts with control therefore bundle bias with rule certainty and salience. Untestable; unresolved threat for C1. C2 compares the two treated arms and is less exposed.
- **Mediator identification (MA-T12, MB-T14, MC-T6).** The slope was measured, not randomised, and the mediation was not preregistered. Untestable; unresolved threat for C3. S6 reports ρ* only as a description.
- **Alternative route for the advantaged (MC-T15).** Inequity aversion or guilt could lower effort without decoupling; no measure exists. Unresolved.
- **Study 6 design (MA-T4, MA-T15, MB-T7, MB-T12, MB-T15, MC-T13, MC-T14).** No comparison arm, no baseline attitudes, 12 unreleased exclusions, a 12% stimulus drawn from one imprecise contrast, and unreleased open-ended responses for SC5. Untestable; C4 is untested with these as unresolved threats.
- **Absence claims SC2 and SC4 (MA-T10, MA-T14, MB-T11, MB-T14, MC "absence claims").** Untested for want of an informed margin.

**Raised and not consequential for a focal claim.** Random intercepts on within-study standardised outcomes and residual d.f. with three study clusters (MA-T8): these affect the pooled Studies 3–5 mixed models, not the mini meta-analysis behind C1 and C2. Bonferroni adjustment present in code but unreported (MA-T9): the pooled P values survive a threefold adjustment. The rank-order argument (MC-T10): rhetorical; S3 reports the ordering. The Study 1 row without a condition (MA-T5, MB-T2): dropped automatically, a reproduction note for N = 101 versus 102. Two SI Table 25 means outside the centred range (MB-T7): reproduction.

**Coverage by level.**

- **Data processing:** covered by S3 (exclusions), S5 (mediator construction, bounds) and S7 (bounded counts and the log scale), with the Study 5 mapping as an anchor gate; duplicates and exclusion reasons are untestable.
- **Analytical good practice:** covered by S1 (small-k inference), S2 (functional form of the mediation model), S4 (difference in significance) and S7 (transformation and departure from the preregistration).
- **Alignment of test and theory:** partly covered by S6 (competing pathway) and S8 (effort versus output); mediator identification, the comparator bundle, the Study 6 design and both absence claims cannot be tested from the released files.

## 6. Unresolved disagreements

1. **Standing of S1.** Memo A: `correction`, with REML random effects as the estimator. Memos B and C: `equally_defensible`, conditional on the original weights. Shortlisted as the latter; REML is reported.
2. **Standing, estimand and inference of S2.** Memo A: `correction`, mean of the two natural indirect effects, BCa bootstrap. Memo C: `equally_defensible`, total natural indirect effect, delta method. Shortlisted as memo C's; memo A's quantities are reported.
3. **A second core check for C3.** Memo B proposed joint-bootstrap inference on the indirect effects as core. Folded into S2 and S4 as reported cells.
4. **SC4.** Memo A would test it at ±0.20 SD; memos B and C hold that no informed margin exists. Left untested.
5. **C4.** Memo B proposed a joint-prevalence check; memos A and C proposed none. Left untested.
6. **Value of ρ*.** Memo A treats it as a diagnostic leg; memo C holds that it adds little beyond the printed coefficient. Reported inside S6 without a rule.
7. **S5.** Memo C regards mediator construction as a measurement note that cannot flip C3; memos A and B treat it as testable. Kept as separate.
