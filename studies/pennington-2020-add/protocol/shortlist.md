# Shortlist: Pennington et al. (2020), Step 2B

Written from the three design memos alone. Full proposals are cited as MA-1 to MA-5, MB-1 to MB-5 and MC-1 to MC-5, and scan items as MA-T1 to T15, MB-s1 to s15 and MC-s1 to s15, so that memo labels cannot be confused with the claims C1 to C3. Page numbers are those the memos give for the manuscript unless marked as registration pages.

**Result.** The fifteen full proposals reduce to eight shortlisted checks, S1 to S8. Fourteen proposals are kept in whole or in part: ten merge into S1, S2, S4 and S5, and four become S3, S6, S7 and S8. One proposal (MC-5) and two parts of another (MB-4) are cut, and MC-4 survives only as a cell of S5. Four scan items that no memo developed into a full proposal are promoted as cells of S3, S7 and S8.

## Decisions to review

- **The absence test for SC1 is cut** (MB-4 leg 2). Two memos argue that no defensible margin or prior exists; the one proposed margin belongs to a different estimand. SC1 stays untested for absence.
- **The α-bound check (MC-4) is not a standalone check.** Its specification is kept as the condition-RT cell of S5. Its own rule would return `indeterminate` almost by construction, because the lowest printed α already equals the bound.
- **Pair-specific Target effects are diagnostics, not labelled cells** (against MB-2). A pair-specific contrast is a different contrast from the pooled one that C1 states, and MB-2's version omits the order term that the design makes necessary.
- **Order adjustment (S1) is provisionally `equally_defensible`**, against MB-3's `correction`.
- **The cross-pair consistency diagnostic (MC-5) is cut.** It is the only `prior_informed` proposal.

Two points are left open for the plan because the memos cannot settle them: whether C3 is split (which fixes the role of S5), and the blinding status of S5. Both are set out under S5 and in the list of disagreements.

## Disposition of every full proposal

| Proposal | Claim | Short description | Disposition |
|---|---|---|---|
| MA-1 | C1 | Counterbalanced block order in the ANOVA | Kept, merged into S1 |
| MB-3 leg 1 | C1 | Order and block-position adjustment | Merged into S1; cell 1B cut to a descriptive |
| MB-3 leg 2 | C2 | AUDIT slope adjusted for order | Kept as the C2 leg of S1; age and sex model cut |
| MA-2 | C2 | MM robust regression | Kept, merged into S2 |
| MB-5 | C2 | MM robust regression | Merged into S2; unreplaced-score cell moved to S3; HC3 cell cut |
| MC-1 | C1, C2 | Restore pre-replacement RTs | Kept as S3 |
| MA-5 | C2, registered H2 | Registered simultaneous regression | Kept, merged into S4 |
| MB-4 leg 1, cell 1A | C2 | Registered simultaneous regression | Merged into S4 |
| MC-3 | C2 | Registered simultaneous regression | Merged into S4 |
| MB-4 leg 1, cell 1B | SC1, SC2 | Unswapped Coping and Conformity | Cut as a check; goes to the reproduction record |
| MB-4 leg 2 | SC1 | Equivalence test and Bayes factor | Cut |
| MA-4 | C3 | Split-half reliability of the AB index | Kept, merged into S5 |
| MB-1 | C3 | Split-half reliability of the AB index | Merged into S5 |
| MC-4 | C3 | Participant uncertainty of the four α values | Merged into S5 as its condition-RT cell |
| MB-2 | C1 | Beverage pairs and crossed-display model | Kept as S6, reshaped |
| MA-3 | C2 | Log-ratio AB index | Kept as S7 |
| MC-2 | SC5 | Relax the accuracy screen | Kept as S8 |
| MC-5 | SC3 | Cross-pair consistency of the bias | Cut |

## Shortlisted checks

### S1. Block order in the model (C1 and C2)

**Sources.** MA-1, MB-3; scan items MA-T6, MB-s12, MC-s13.

**Evidence.** Blocks run in one of two mirror orders, beer–cola–wine–lemonade or the reverse, with 64 and 65 participants before exclusion and no practice block (p. 9; MAT block vectors). Neither the 2 × 2 ANOVA nor the regression includes order (pp. 10–12). A practice gain shifts each participant's AB score in opposite directions in the two orders. Thirty exclusions after the task may have unbalanced the orders in the analysed 99, which would bias the sample-weighted Target effect.

**Kept specification.**
- *C1 leg.* A 2 (Target) × 2 (Presence) × 2 (Order, between participants, sum-coded) mixed ANOVA on the same 99 participants and the same four processed cell means. The labelled cell is the Target contrast with equal weights over orders, with a 95% interval on 97 df. MA-1 and MB-3 cell 1A specify this identically.
- *C2 leg.* The Step 1 regression with sum-coded order added, `AB ~ AUDIT_TOTAL + order` (MB-3 cell 2A). The labelled cell is the AUDIT slope.
- *Diagnostics, unlabelled.* n per order; Target × Order; the Target effect within each order; mean RT by block position; order among excluded versus retained participants; AUDIT × Order.

**Cut from the merge.**
- MB-3 cell 1B, the block-position mixed model, is not a labelled cell. With two mirror orders, any additive position effect cancels exactly in the equal-weighted Target contrast, whatever its shape, so cell 1B repeats the same adjustment through a second model. One equally defensible check per assumption and claim may be core.
- MB-3's regression with age and sex is cut. It bundles a second change, and no scan item shows a confounding route in the data. The authors' caveat on p. 16 stays a stated limit.

**Points for the plan.**
- *Standing.* MB-3 argues `correction` for both legs; MA-1 argues `equally_defensible`, because omitting the factor is valid under balance and costs only power. The provisional position is `equally_defensible`. Imbalance would make the omission biased only if practice effects exist, and no memo shows that the consensus literature calls the omission invalid for this design.
- *Crosswalk failure.* MA-1 fits twice, assigning the one exceptional participant to each order, and takes the weaker label. MB-3 drops to N = 98. The provisional position is MA-1's, because it leaves the sample unchanged.
- Opposite-signed Target effects within the two orders are expected under practice and do not count against C1.

### S2. Robust MM regression for the AUDIT slope (C2)

**Sources.** MA-2, MB-5; scan items MA-T8, MB-s4, MC-s8.

**Evidence.** C2 rests on one OLS slope at p = .013 with N = 99. AUDIT runs from 3 to 30 with a sparse upper tail; Figure 2 (p. 31) shows four observations above 22, two of them with large positive AB scores. The 3 SD rule screened cell means, never the AB score or the regression residuals.

**Kept specification.** `robustbase::lmrob(AB ~ AUDIT_TOTAL, setting = "KS2014")` on the same 99 participants and the same processed AB score, with a locked seed and a Wald interval on 97 df. Both memos specify this estimator. Standing `equally_defensible`, `same_estimand` on the stated assumption of symmetric errors, core.

**Diagnostics, unlabelled.** The range of leave-one-out OLS slopes, maximum |DFBETA|, hat values and Cook's distances, the participants with robustness weight below 0.5, and Spearman's ρ as a rank-based cross-check.

**Cut from the merge.** MB-5's HC3 cell: heteroskedasticity is not the threat the scans document. MB-5's unreplaced-score cell is the subject of S3 and moves there.

**Points for the plan.** The memos lock different seeds; the plan picks one. The fallbacks differ: MA-2 falls back to the default bisquare MM fit, MB-5 first raises the iteration limits and then switches to `MASS::rlm` with a bootstrap interval. The provisional ladder is raised limits, then the bisquare MM fit, then `indeterminate`; a third estimator with a different interval type is not needed.

### S3. Treatment of extreme RTs (C1 and C2)

**Sources.** MC-1; MB-5 cell 3; scan items MA-T2, MA-T3, MB-s3, MC-s3.

**Evidence.** The paper replaced the scores of two participants beyond 3 SD with the next value (p. 11). The registration instead removes participants outlying "on more than one of the measures" (registration p. 2), and does not say which of several correlated RTs to replace. The processed sheet still holds RT z-scores up to 5.35, and retained beverage means reach 10.15 s. Replacing one side of a pair can create a large paired difference where none existed.

**Kept specification.** MC-1 in full. Restore only verified replacements to their recorded pre-replacement values from the raw sheet for the same 99 participants, recompute the AB score by the same arithmetic, and refit both anchors unchanged. No participant is dropped. One labelled cell per claim. The workbook's precision and aggregation are verified before any change is attributed to replacement; if a changed cell cannot be traced to replacement, the comparison is withheld. Standing `equally_defensible`, `same_estimand`, core for each claim.

**Promoted cells** (see the scan section).
- The registered rule as written: count participants beyond 3 SD on two or more RT cells and refit without them (MA-T2).
- Trial-level aggregation by the median of correct-trial RTs in each beverage × presence cell, with no participant-level replacement, gated on the trial decode (MA-T3, MB-s3, MC-s3). The median is chosen because it needs no cutoff.

Both promoted cells are reported beside the labelled cell. The first changes the sample and the second the location measure, so neither is `same_estimand` unless the plan argues otherwise.

### S4. The registered simultaneous regression (C2 and registered H2; separate)

**Sources.** MA-5, MB-4 leg 1 cell 1A, MC-3; scan items MA-T12, MB-s7, MC-s14. All three memos propose it with the same standing.

**Evidence.** The registration specifies one multiple regression with AUDIT, the ACQ mean and the 12-item DMQ mean (registration pp. 1–2). The paper hypothesises that each predicts AB "positively and independently" (p. 6), then enters AUDIT first in a three-step model with four motive subscales and reads Step 1 as confirmation (pp. 10–12). Only the subscale change is flagged as a deviation. AUDIT correlates .41 to .51 with the other predictors (Table 4), and its interval includes zero at Steps 2 and 3 (Table 3).

**Kept specification.** `lm(AB ~ AUDIT_TOTAL + ACQ_mean + DMQ_mean)` on the same 99 participants and the same processed AB score, OLS with classical standard errors and 95 residual df. Both means are computed from the raw item sheets (12 scored ACQ items with items 3, 8 and 11 already reversed; 12 DMQ items at equal weight) and verified against the workbook totals, following MB-4 and MC-3. The 12-item DMQ mean makes the subscale label swap irrelevant. Standing `equally_defensible`, `changed_estimand` (a partial slope), separate. It never changes C2's label.

**Points for the plan.** MA-5 puts the rule on the standardised β; MB-4 and MC-3 put it on the raw slope. The provisional position is the raw slope in seconds per AUDIT point, the scale of the other C2 checks, with β reported. The ACQ and DMQ coefficients are reported with intervals and carry no absence label. The report credits Table 3, which already shows part of this result.

### S5. Reliability of the AB index itself (C3)

**Sources.** MA-4, MB-1, MC-4; scan items MA-T11, MB-s10, MC-s9, MC-s15.

**Evidence.** Table 1 (p. 26) reports ω and α for the 32 trial RTs within each Target × Presence cell. The abstract concludes that the task is "a highly reliable method for assessing alcohol-related attentional bias" (p. 2), and p. 14 sets this against bias-score paradigms. The AB index used in C1 and C2 is a difference between two condition means that correlate at about .80 across people (MB-1, from Table 2 and dz), so its reliability can be far lower than that of either condition. No reliability is reported for the difference score.

**Kept specification.**
- *Labelled cell.* Permutation split-half reliability of the AB index with Spearman–Brown correction: 5,000 random splits of each participant's correct trials within each of the eight beverage × presence cells, the index rebuilt in each half as the anchor builds it, Pearson r across the 99 participants.
- *Condition-RT cell.* The same split-half procedure for the four condition RTs (MA-4's calibration cell), and the four α coefficients with MC-4's whole-participant jackknife intervals and deletion ranges, compared with .79.
- *Diagnostics, unlabelled.* Reliability of the present-only and absent-only AB scores (MB-1 cell 2); the classical difference-score formula and an odd–even split as cross-checks that do not share the random-split approximation.
- *Gate.* The trial decode: recomputed correct-trial means and accuracy counts for the 792 participant × beverage × presence cells must match the released values.
- *Fallback.* If the decode gate fails, the formula value is reported as a point estimate only and the leg is `indeterminate` (MA-4). MB-1's search over alternative clock transformations is cut: it is a search after a failed gate.

**Why MC-4 is a cell here and not its own check.** MA-4 and MB-1 both need condition-RT reliability with participant-level uncertainty, and MC-4 is the only complete specification of it. As a standalone check its rule has little discriminating power: the lowest printed α is .79, so a lower limit above .79 is nearly impossible for that cell and `indeterminate` is the expected label. MC-4 itself states that an uncertain population bound "does not contradict a literal sample inequality", so an adverse result would not move a sceptic. The cell becomes a labelled leg only if the plan splits C3 and assigns it to the condition-RT sub-claim.

**Points for the plan.**
- *Role and split.* Three positions. MB-1: `correction`, `same_estimand`, core for C3 as it stands. MA-4: a `changed_estimand` diagnostic for C3 as defined, and `correction`, core for a sub-claim C3-B if C3 is split along the paper's wording into reliability of the condition RTs (C3-A) and a reliable measure of the bias (C3-B). MC-4 and MC-5: the .79 bound does not extend to the bias score, which is a separate diagnostic. The split needs the claim definition and is decided in the plan.
- *Blinding.* MC-5 states that the validation concern behind it "also appears in the methods review summarised in `prior_knowledge`" and declares `prior_informed`. MA-4 and MB-1 rest on the same concern and declare `outcome_blind`, each stating that the prior-knowledge file informed no check. The plan reads the file and sets S5's blinding. If the file states this concern, S5 is `prior_informed` and can be core only with standing `correction`.
- *Rule.* MA-4 uses the paper's own bound: `holds` if the lower limit exceeds .79, `does_not_hold` if the upper limit is below it, with .70 reported as context. MB-1 centres the rule on .70 with a margin of .09. The provisional position is MA-4's, because .79 is the margin the paper states.
- *Interval.* MB-1 uses a participant bootstrap with nested splits; MA-4 uses a Fisher-z interval around the median r. The provisional position is the participant bootstrap as the rule-carrying interval and the Fisher-z interval as cross-check.
- *Replacement within halves.* MA-4 applies the anchor's 3 SD replacement within each half; MB-1 applies none. The provisional position is MA-4's, since the claim concerns the index as analysed, with the unreplaced version reported.
- *Decode tolerance.* MA-4 requires 95% of cells within 0.005 s; MB-1 requires all cells; MC-4 requires agreement at stored precision. One gate must serve S3, S5 and S6.
- *Superiority component.* MA-4's like-for-like `cocron` cell depends on File S2's comparator coefficients. MC notes that S2 supplies printed comparator inputs only and is absent from the design packet. Unless the plan can lock a gate on S2's content, the "superior to 69%" component goes to `unresolved_threats`.

### S6. Stimulus generalisation of the Target effect (C1)

**Sources.** MB-2; MA-1 cell (c); scan items MA-T14, MB-s6, MB-s11, MC-s15.

**Evidence.** The analysis collapses 128 trials per participant into four means and treats the 128 recurring displays as fixed (pp. 8–11). Target varies between displays, so display variance belongs in the Target effect's standard error. "Alcoholic cues" are one beer–lemonade pair and one wine–cola pair, matched only on dominant colour and luminosity (pp. 7–8); a search asymmetry in one pair could carry the collapsed effect.

**Kept specification.** MB-2 bundles two changes; they are separated.
- *Labelled cell.* MB-2 cell 3: a trial-level mixed model of correct-trial RT with Target, Presence and their interaction, by-participant random slopes and a random intercept for each of the 128 displays, with MB-2's locked simplification ladder. The cell is the Target fixed effect in seconds. Standing `equally_defensible`, core. Gated on the trial decode; if the gate fails the cell is `indeterminate`.
- *Diagnostics, unlabelled.* The Target effect within each beverage pair and the Target × Pair interaction, from a model that includes order with equal weights (MA-1's version); the same mixed model on log RT.

**Why the pair cells are not labelled.** MB-2 takes the weakest label across both pairs and the mixed model. A pair-specific contrast is not the pooled contrast C1 states, so it is not `same_estimand`. Requiring each pair to clear the benchmark alone tests a conjunction the paper does not assert, and a pair that fails alone does not show that the pairs differ. MB-2's pair cells also omit order: beer and lemonade sit at block positions 1 and 4, so a pair-specific contrast carries the full practice effect unless orders are weighted equally. If one pair carries the whole effect, the scope sentence says so.

**Points for the plan.** The trial-level model cannot be separated from two further changes: it uses trial data without the participant-level replacement, and it weights trials equally, not cell means. The plan records both and argues the estimand relation. Two pairs cannot yield an estimate of between-stimulus variance; that limit stays in `unresolved_threats`.

### S7. Proportional AB index (C2; separate)

**Sources.** MA-3; scan items MA-T9, MB-s8; MB-2's log-RT diagnostic.

**Evidence.** The AB score is a raw difference in seconds (p. 10). Participant cell means span 1.44 to 6.03 s, and Table 2's SDs rise with the means. If RT effects scale with overall latency, slower people show larger raw differences, and any relation between AUDIT and general speed would produce a slope without an alcohol-specific process.

**Kept specification.** MA-3 in full: OLS of ln(NonAlc) − ln(Alc), from the same processed participant means, on AUDIT_TOTAL for the same 99. The labelled cell is the standardised β against the anchor's. Reported beside it: the raw-score slope adjusted for overall mean RT, and r(AUDIT, overall mean RT) with its interval. Standing `equally_defensible`, `changed_estimand`, separate.

**Promoted diagnostic.** The AUDIT slope for the present-only and the absent-only AB score (see the scan section).

### S8. The accuracy screen (SC5, with C1 and C2 contrasts; separate)

**Sources.** MC-2; scan items MA-T1, MB-s2, MC-s1, MC-s2. All three scans list the threat; only memo C develops it.

**Evidence.** Twenty-seven of 129 participants (21%) were excluded for accuracy below 50% (p. 7). The registration lists only multivariate outliers and observed disengagement (registration p. 2). The filter conditions on task performance. The paper asserts that the exclusions do not alter the findings (p. 7, File S1). Seven raw records lack some RT cells.

**Kept specification.** MC-2 in full. Audit the stated rule against actual membership, never choosing a rule by fit. Refit both anchors on unreplaced raw scores for the original 99 as baseline, then on (a) drinkers with at least 64 correct responses and (b) drinkers with no accuracy floor, holding the other exclusions and the completeness rule fixed. Report participants who cannot be scored separately, with the exact tipping conditions for a non-positive mean and slope. No imputation. Standing `stress_test`, `changed_estimand`, separate.

**Promoted diagnostic.** The Target effect on accuracy in the retained 99 (see the scan section).

**Points for the plan.** MA-T1 notes the overlap with File S1 and the incomplete records. The registered analysis had no accuracy floor, so the plan may weigh `equally_defensible` against MC-2's `stress_test`; the role is separate either way because the population changes.

## Cut proposals

- **MB-4 leg 2: equivalence test and Bayes factor for SC1.** Cut. The proposed bound of ±.19 is a meta-analytic zero-order correlation between craving and AB across tasks (p. 16). SC1 concerns variance unique of AUDIT, a partial quantity, and MB-4 itself concedes that no benchmark exists for motives. MA-T15 and MC-3 reach the same conclusion independently. A mean effect is also not a smallest effect of interest. Two further defects: at N = 99 the 90% interval for a partial correlation has a half-width near .17, so equivalence could be shown only for an estimate within about .02 of zero; and the proposal uses .19 as the prior scale of the Bayes factor without a stated mapping from a correlation to that scale. SC1 is left untested for absence and should be read as "not distinguishable at this N".
- **MB-4 leg 1, cell 1B: unswapped Coping and Conformity.** Cut as a check. The swap is documented in all 99 rows and is a real labelling error, but its consequence is algebraically fixed: the two rows of Tables 3 and 4 exchange places, and the joint test, ΔR² and the AUDIT coefficient are unchanged (MA-T4, MC-s6). No outcome is uncertain and no focal claim can move. It goes to the reproduction record and to the reading of SC1 and SC2.
- **MC-5: cross-pair consistency of the bias (`prior_informed`).** Cut. S5 addresses the same concern, whether the difference score carries stable person variance, with far more data per person. A two-component coefficient from two pair differences is imprecise at N = 99, and by MC-5's own account it is confounded with pair-specific practice and cannot refute the condition coefficients or the group mean. Its distinct question, whether a person's bias carries across the two bottle pairs, stays open and is recorded with the two-exemplar limit.
- **MC-4 as a standalone check.** Not kept separately; retained as a cell of S5 for the reasons given there.

## Threat scans

### Items promoted into the shortlist

| Scan item | Threat | Promoted to |
|---|---|---|
| MA-T2 | The registered multivariate-outlier rule requires removal, not replacement | S3, reported cell |
| MA-T3, MB-s3, MC-s3 | No trial-level RT cleaning; decoded latencies span 0.048 to 77.1 s | S3, reported cell (median aggregation) |
| MA-T13, MB-s13, MC-s5 | Speed–accuracy trade-off; only correct-trial RT is analysed | S8, unlabelled diagnostic |
| MA-T15, MB-s14, MC-s12 | The pooled index mixes target-present detection with target-absent search | S7, unlabelled diagnostic |

The first two pass both screens: the original analysis used discretion at each point, and a slope at p = .013 could move. The last two are kept as diagnostics. Mean accuracy exceeds 95% with 57% of cells at ceiling, so a trade-off can explain little of C1. MB-s14 links the presence decomposition to the prior-knowledge file, while MA-T15 and MC-s12 derive it from the manuscript; the plan checks its blinding, which cannot alter a role because S7 is separate.

### High-consequence items not covered by any check

- **Two exemplar pairs and low-level stimulus features** (MA-T14, MB-s11, MC-s15). Untestable beyond S6's pair diagnostics: two pairs give no estimate of stimulus variance, and the non-drinkers were excluded.
- **Engagement versus disengagement** (MA-T14, MB-s14; from the prior-knowledge record). Untestable with one overall index.
- **Questionnaires always before the task** (MA-T15, MC-s13; the authors' limitation, p. 16). No variation in the data.
- **The "superior to 69%" comparison** (MB-s9, MC-s10): unit counted, comparator score and multiplicity. Depends on File S2; see S5.
- **Original settings for Table 1** (MB-s5, MC-s9): item definition and the handling of error trials are undocumented. The reconstruction states its assumptions; the gap is an unresolved threat for C3.
- **Absence claim SC1** (MA-T15, MB-s15, MC-s14). Left untested; see the cut of MB-4 leg 2.

Items judged unlikely to change a claim and not promoted: the Bonferroni family (MA-T10, MB-s9, MC-s7), since the Target effect is p < .001 and the paper makes no claim about the interaction; the mismatch between the printed F and dz (MA-T7, MC-s7), which is a reproduction task; and the exploratory bivariate tests (MB-s9, MC-s11), which the paper presents as exploratory.

### Coverage by level

- **Level 1, data processing.** Covered by S3 (replacement, registered outlier rule, trial-level aggregation) and S8 (accuracy screen); identifier and decode hazards are gates; the subscale swap goes to the reproduction record.
- **Level 2, analytical good practice.** Covered by S1 (design factor), S2 (influence), S6 (dependence on displays) and S7 (functional form); multiplicity is not checked because no claim depends on it.
- **Level 3, alignment of test and theory.** Covered by S4 (independent versus zero-order prediction) and S5 (reliability of the measure the claims use); exemplar generalisation, engagement versus disengagement, questionnaire order and SC1's absence claim are untestable or untested and go to `unresolved_threats`.

## Unresolved disagreements carried to the plan

1. **S5 role and the C3 split.** Core `correction` for C3 as it stands (memo B), core `correction` only after a split (memo A), or a separate diagnostic (memo C).
2. **S5 blinding.** `outcome_blind` (memos A and B) or `prior_informed` (memo C's reading of the same concern).
3. **S1 standing.** `correction` (memo B) or `equally_defensible` (memo A).
4. **SC1.** Test against ±.19 and a Bayes factor (memo B) or leave untested (memos A and C). Decided here as untested; memo B's dissent stands.
5. **Pair-specific effects.** Labelled, weakest-cell (memo B) or diagnostic (memo A). Decided here as diagnostic.
6. **Fallbacks.** Memo C allows no statistical fallback: a failed gate fails the cell. Memos A and B lock fallback estimators. The provisional positions are given per check.
7. **Crosswalk failure.** Fit twice (memo A), reduce to N = 98 (memo B), or fail the cell (memo C).
8. **Rules and margins.** Half the anchor estimate as a descriptive benchmark is common to all three memos for C1 and C2. For S5 the memos differ (.79 against .70 with a .09 margin).

STATUS: ok
