# Shortlist: kiss-2024-sr

Built from `protocol/proposals/memo_a.md`, `memo_b.md` and `memo_c.md` alone. External candidates and `intake/prior_knowledge.md` played no part. Proposals are cited as `MA1`–`MA5` (memo A checks 1–5), `MB1`–`MB5` (memo B K1–K5) and `MC1`–`MC5` (memo C checks 1–5), so that they cannot be confused with focal claims C1–C4. MW, TF, ED and MB are mind-wandering, task-focus, external distraction and mind-blanking; RT is reaction time; IE is an indirect effect.

## 1. Outcome

Fifteen full proposals reduce to eight shortlisted checks. Eleven proposals are kept or merged, three are split across checks (`MC1`, `MC2`, `MC3`) and one is cut (`MA2`). Some components of the split and merged proposals are also cut (section 5).

| ID | Check | Claims | Sources | Provisional standing · relation · role |
|---|---|---|---|---|
| S1 | By-participant random slope for music in every music-effect model | C1, C2, C3 (main effects) | MB1, MC1 (slope part), MA4 | `correction` · `same_estimand` · core |
| S2 | Fixed period term in the AB/BA crossover | C1, C2, C3 (main effects) | MB4, MC1 (period part), MC2 (by-sequence part) | `equally_defensible` · `same_estimand` · core |
| S3 | Resample participants, not probes, for every path product | C3, C4 | MA5, MB2, MC3 (bootstrap part) | `correction` · `same_estimand` · core |
| S4 | Within-person paths in the mediation models | C3, C4 | MB3, MC3 (decomposition part) | `equally_defensible` · `same_estimand` · core (standing contested) |
| S5 | Order of the path variables: serial-order contrast and lagged diagnostics | C4, C3 | MB5, MC4, order contrast from MA5/MB2/MC3 | `equally_defensible` · `diagnostic` · separate |
| S6 | RT tail, trial type and scale | C2 (RT) | MA1, MC5, memo B "considered" | `equally_defensible` · `changed_estimand` · separate |
| S7 | Where on the alertness scale the extra ED sits | C2 (SC4 context) | MA3 | `equally_defensible` · `diagnostic` · separate |
| S8 | First-period between-participant contrast | C1, C2, C3 (main effects) | MC2 (Period-1 part) | `equally_defensible` · `diagnostic` · separate |

Standing, estimand relation and role are provisional here. The plan argues them and may revise them; the set of checks and the retained specification for each are fixed.

All three memos agree on the frame: no analysis code was released, so every check compares against the clean-room Methods reconstruction (`anchor_mode: "methods_recode"`) refitted in the same code; every proposal is `outcome_blind`; and the paper offers no smallest effect of interest, so the half-of-anchor margin is a descriptive benchmark only.

## 2. Every full proposal, its evidence and its disposition

| Proposal | What it changes | Evidence cited | Disposition |
|---|---|---|---|
| **MA1** Retain long go lapses at the 5,000 ms boundary (C2) | Trials above 5,000 ms are capped at 5,000 instead of deleted | Go clock has no timeout while only the no-go clock stops at 5,000 ms (pp. 6, 10); maxima above 240 s (schema); 345 flagged nonblank times against 1,084 printed exclusions (p. 10) | **Merged into S6** as the cap cell, with its exclusion tabulation |
| **MA2** All-probe mediator equations (C3, C4) | Mediator equations use all probes with both ratings; outcome equations keep their subsets | Music changes state composition (pp. 9–10); path fits keep only probes whose outcome is in the selected pair or has a usable RT (pp. 12–14) | **Cut** (section 5); threat carried to limits; a descriptive table of subset versus all-probe music→rating slopes is kept as non-voting output of S3 |
| **MA3** Joint ED × alertness decomposition (C2) | Outcome becomes "ED and alertness ≤ k", k = 1..5, as paired participant proportions | Pages 1 and 15 tie the *increase* in ED to low alertness; pp. 10, 12–13 supply only a total ED shift and a pooled state contrast | **Kept as S7** |
| **MA4** Leave-one-participant-out jackknife variance for mixed-model contrasts (C1–C3) | Variance and df only; every coefficient unchanged | One continuous exposure per person and condition (pp. 6–10, 12–13); binary df = probes − 2 with 106 and 77 people; RT p = .047 and .030 | **Merged into S1 as duplicate** of the same assumption; its jackknife is kept as S1's cross-check and leverage report, not as the evaluated specification |
| **MA5** Participant bootstrap for path products, with forward-minus-reverse contrasts (C3, C4) | Bootstrap unit from row to participant | Up to 60 probes per person across both conditions; bootstrap unit unspecified (pp. 12–14) | **Merged into S3 as duplicate**; its paired order contrast and reverse-detection audit move to S5 |
| **MB1** By-subject random slope for music (C1, C2, C3a) | `(1 \| ID)` → `(1 + music \| ID)` | Stated random effects are subject and presentation order only (pp. 8–12); printed df count probes or trials; authors cite Barr et al. (2013) | **Kept as S1** (retained specification) |
| **MB2** Participant bootstrap for PROCESS products (C3b, C4) | Bootstrap unit from row to participant | PROCESS 4.0, "observed variable" OLS and logistic paths, 5,000 bootstrap samples (pp. 12–14); probes nested in 106 or 77 people | **Kept as S3** (retained specification); difference cells move to S5 |
| **MB3** Within- versus between-person b-path (C3b) | M in the outcome equation split into person-centred and person-mean parts | X is within-person; no centring reported (p. 12); claimed mechanism is momentary (pp. 2–3, 15–16) | **Merged into S4**; its a-path equality gate is dropped (defect, section 3) |
| **MB4** Fixed period effect (C1, C2, C3a) | Adds a period term to the anchor | AB/BA sequences of 51/55 and 38/39; order enters only as a two-level random intercept (p. 8); 10-minute break (p. 7) | **Kept as S2** (retained specification) |
| **MB5** Cross-lagged mood and arousal diagnostic (C4) | Lag-1 within-block within-person models | Ratings are concurrent, arousal asked first (pp. 6–7); "effects of mood precede those of arousal" (p. 16); six probes per block at known positions (schema) | **Merged into S5** |
| **MC1** Crossover mixed model with period, sequence and random slope (C1–C3) | Three changes at once, plus a marginal risk-difference scale for binary cells | Same as MB1 and MB4; printed df 6,358, 4,618, 7,531.235, 6,109.310, 916.6–1,768.8 (pp. 9–13) | **Split**: slope → S1, period → S2. Fixed sequence term, risk-difference scale and Hills–Armitage promotion not retained (sections 3 and 5) |
| **MC2** Crossover identification audit (C1–C3) | Carryover test, by-sequence effects, Period-1-only contrast | Period, carryover and sequence heterogeneity never examined (pp. 7–8); habitual listeners may react to losing music in Period 2 | **Split**: Period-1 contrast → S8; by-sequence estimates → descriptive output of S2; carryover pre-test cut (section 5) |
| **MC3** Within-person mediation with participant bootstrap and order contrast (C3, C4) | Person-mean decomposition of X and mediators, period term, participant bootstrap, `IE_MA − IE_AM` | Same as MB2 and MB3; outcome subsets break the 30/30 balance of X within person; printed RT indirect effects (−8.4 to −13.3 ms) exceed the total RT effect (about 8 ms) | **Split**: bootstrap → S3; decomposition → S4 (retained specification, without the period term); order contrast → S5 |
| **MC4** Lagged within-period mediation and cross-lag (C3, C4) | Lag-1 and lag-2 prospective paths, reverse lags | Within-probe order is RT, state, arousal, mood (pp. 6–7), the reverse of the claimed chain; the two serial orders fit identically | **Merged into S5** (cross-lag and lag-1 forward/reverse families); lag-2 serial products and cross-block lags cut (section 5) |
| **MC5** RT processing, cutoff and functional-form audit (C2) | Go-only verification, tighter upper cutoffs, log RT and 1000/RT | Skew 70.5 and 123.1 with maxima 243.9 s and 265.0 s (schema); about 70% of no-go trials carry an RT; authors' own PVT reference (Basner & Dinges 2011) recommends response speed | **Merged into S6**; `[150, 5000]` floor cell and maximal-model companion fits cut (section 5) |

## 3. Retained specifications and the choices made in merging

**S1. Random slope.** Retained: `MB1`'s single change, a correlated by-participant random intercept and music slope, with everything else as the anchor; a singular fit is a valid result that returns the anchor. `MA4` and `MC1` test the same assumption, that the music contrast can be judged against probe- or trial-level variation, so they are duplicates rather than separate checks. `MA4`'s leave-one-participant-out jackknife of the anchor model is kept as the cross-check, because it reaches the standard error without the covariance model at risk, and it supplies the participant-leverage report that memo C's scan asks for (item 3). It has no vote. `MC1`'s treatment of singularity as a gate failure is not retained: it would replace a valid estimate of zero slope variance with a different estimator.

**S2. Period.** Retained: `MB4`'s fixed period term added to the anchor, with the period coefficient reported in every cell, by-sequence within-person estimates as descriptive output (from `MC2`), and `MB4`'s slope-plus-period family reported beside the cells without a vote. S1 and S2 stay separate because they challenge different assumptions (dependence; period confounding) and `MC1`'s bundle cannot attribute a change to either.

**S3. Participant bootstrap.** Retained: `MB2`/`MA5`, identical in substance: same point estimates, same outcome-specific rows, 5,000 participant draws, percentile limits. Cells are the 12 simple products (C3) and six mood-first serial products (C4); the six arousal-first products are reported descriptively. The plan fixes seed, stratification by sequence (`MC3`) or none (`MA5`, `MB2`), the invalid-draw rule and the Monte Carlo error rule.

**S4. Within-person paths.** Retained: `MC3`'s person-mean decomposition of X and each mediator within the analysed rows, applied to the S3 participant-bootstrap specification, without `MC3`'s period term (a second change, already tested in S2). `MB3`'s gate asserting that the pooled and within-person music→mediator slopes agree to 1e-8 is dropped: it holds only on all probes, and `MC3` shows that the outcome subsets break the within-person balance of X. S4 inherits S3's correction and says so. The plan fixes whether person means come from all probes (`MB3`) or the analysed rows (`MC3`), and whether the six mood-first serial cells are included (`MC3`) or only the 12 simple cells (`MB3`).

**S5. Order of the path variables.** One separate check with three cell families, all on the participant bootstrap: (a) the paired oriented contrast of mood-first minus arousal-first serial products for each outcome and experiment, with `MA5`'s audit of how many reverse intervals exclude zero; (b) lag-1, within-block, person-centred cross-lagged mood and arousal coefficients and their difference (`MB5`, `MC4` part 1); (c) lag-1 forward (rating → next state or RT) against reverse (state or RT → next rating) coefficients (`MC4` part 2). Never labelled into a focal verdict.

**S6. RT tail, trial type and scale.** One targeted set of cells on the RT music effect under the anchor's model: cap at 5,000 ms instead of deletion (`MA1`); upper cutoffs of 3,000 and 2,000 ms (`MC5`); log RT and response speed 1000/RT (`MC5`, memo B "considered"); and all recorded responses including no-go false alarms against the anchor's go-only rule (`MC5` cell 5a, memo A scan item 2). Descriptive output: the exclusion tabulation against the printed 1,084 (`MA1`) and the share of responses at or above 500 ms (`MC5`). The anchor's trial-type rule is fixed in the plan from the Methods, not from closeness to print, so `MC5`'s conditional `correction` standing for cell 5a is not retained.

**S7. Joint ED × alertness.** `MA3` as proposed, including its Bonferroni limits across five cutpoints and two experiments and its `judgement` rule.

**S8. First-period contrast.** `MC2`'s Period-1-only comparison of participant means or proportions between the music-first and absent-first groups (51 versus 55; 38 versus 39), for the same 12 main-effect cells, read descriptively against the crossover estimate. It is the only released-data handle on carryover, withdrawal and within-person demand, and its low power is stated in advance: a wide interval is no evidence either way.

## 4. Threat scans: promotions, uncovered items and coverage

**Promoted from a scan into the shortlist.**
- *No-go RTs possibly pooled into the RT models* (memo A item 2; memo C item 1). Not a standalone proposal in memo A; promoted as the trial-type cell of S6.
- *Participant leverage* (memo C item 3). Promoted as the non-voting leave-one-participant-out report of S1.
- *"Low-arousal ED" test-to-claim gap* (memo B T11; memo C item 13), which memo B set aside as wording. Covered by S7.
- *Difference in significance read as precedence* (memo A item 14; memo B T4; memo C item 12). Covered by S5 family (a).

**High-consequence items not covered by a check.**
- *False alarms fell in Experiment 2 but not Experiment 1 (SC1), with no experiment × music test* (memo C item 14; memo A item 15). Testable in principle by pooling experiments. Not promoted: it bears on a secondary claim, no memo proposed it, cohorts differ in eligibility so a pooled interaction would not identify noise moderation, and it would take the portfolio past eight. Recorded as considered, not run.
- *Mediators and outcome are concurrent self-reports* (memo A item 14; memo B T6; memo C item 12). S5 narrows this; the core threat is untestable and belongs in `unresolved_threats` for C3 and C4.
- *Outcome-selected rows in the path models* (memo A item 4; memo C item 2). Not repaired by any check after the cut of `MA2`; `unresolved_threats` for C3 and C4.
- *The ED option covers sounds and bodily sensations, possibly the music itself* (memo A item 13). Untestable; scope limit on C2.
- *Linear arousal path where the theory predicts an inverted U* (memo A item 10; memo C item 13). No memo offers a single defensible alternative product; scope limit on C3 and C4.
- *Carryover and treatment × period interaction* (all three). Aliased in two periods; S8 informs but cannot identify it.
- *Unverified playback, unblinded self-selected listeners, missing IDs and screening records, unknown exclusion history and blank-RT semantics, cross-study contrast with the laboratory RT null.* Untestable from the release.
- *Musical training and playlist features (SC6, SC7).* Training is unreleased and only 41 of 106 and 20 of 77 playlists are deposited without a verified crosswalk; untested.

**Anchor decisions, not checks.** Link for the binary state models (memo A item 8), inclusion of the time-on-task covariate (memo B T9; memo C item 9), which RT is paired with a probe (memo B T8), structural row gates (memo A item 1), and the printed anomalies (opposite-signed Experiment 1 arousal–RT IE; the "similarly" reading of a negative arousal-first IE). These are resolved prospectively in the reconstruction and reported under reproduction.

**Coverage by level.**
- *Data processing:* S6 covers RT tail, trial type and scale; S1's leverage report covers influential participants; attrition, exclusion history and blank-RT meaning are untestable.
- *Analytical good practice:* S1 (dependence in the main effects), S2 (period), S3 (bootstrap unit) and S4 (within- versus between-person paths) cover the main threats; multiplicity needs no check because every focal claim is a conjunction.
- *Alignment of test and theory:* S5 (order and precedence), S7 (low-arousal ED) and S8 (carryover-free contrast) are diagnostics; mediation identification, the ED construct, compliance and demand remain untestable.

## 5. Cut, with reasons

- **`MA2` all-probe mediator equations.** Logical defect acknowledged by its proposer: the hybrid product takes one path from all probes and the other from an outcome-selected subset, so it is an indirect effect for no population, and a stable result would still leave the outcome equation conditioned on a post-exposure state. Low flip potential on its own. The music→rating slope on all probes is already the C3 main-effect cell in S1 and S2.
- **`MC2` differential-carryover pre-test (`sum ~ sequence`).** A between-participant test with little power whose non-significance would be read as absence without a margin; carryover is aliased with treatment × period in two periods (memo B, citing Freeman 1989).
- **`MC1` fixed sequence term.** Sequence is constant within a person and absorbed by the participant intercept; it cannot move the within-person contrast.
- **`MC1` marginal risk-difference scale for binary cells.** Changes the comparison scale on both sides and adds a simulation layer for a claim that is directional and printed as conditional coefficients. See disagreement 2.
- **`MC4` lag-2 serial products and cross-block lags.** A product of three lagged slopes over roughly 100 s is expected near zero under either account, so it cannot discriminate; cross-block lags span optional breaks of unknown length.
- **`MC5` `[150, 5000]` floor cell and maximal-model companion fits.** No evidence in the paper or schema singles out 150 ms; the companion fits combine two changes.
- **Ordinal models for the 1–5 ratings, multinomial state model, response-quality screens** (considered in all three memos, proposed by none). Endpoint shares of 5–15% with |t| ≥ 6.2 make a flip implausible; any response-quality screen conditions on post-treatment answers.
- **Equivalence or Bayes-factor tests for the arousal-first serial nulls, Experiment 1 false alarms, Experiment 2 mind-blanking and the training interaction.** All three memos agree that no informed smallest effect or defended prior exists on these scales. These absence statements stay untested.

## 6. Unresolved disagreements for the plan

1. **Standing of S1.** Memos B and C argue `correction` (within-person treatment tested against the wrong error term; the authors' own cited standard). Memo A argues `equally_defensible`, because the paper does not document the full covariance specification. Provisional: `correction`, on the stated random-effects lists (pp. 8–12).
2. **Scale of S1's binary cells.** Memo B treats the conditional log-odds with a slope variance as the same estimand; memo C compares marginal risk differences because of non-collapsibility. Provisional: conditional log-odds, with the scale shift recorded as a change inseparable from the declared one.
3. **Evaluated specification of S1 when the slope model fails its gate.** Memo B: uncorrelated slopes, then infeasible. Memo C: promote the participant-period paired regression. Provisional: memo B, because the paired regression changes the scale of the binary cells.
4. **Standing of S2.** Memo B: `equally_defensible` (near-balanced sequences). Memo C: `correction` as part of its bundle. Provisional: `equally_defensible`.
5. **Whether the row bootstrap is established as the original procedure (S3).** Memos B and C rest on PROCESS having no cluster option; memo A notes the unit is not printed and scopes the correction to the reconstructed row procedure. All three give `correction`.
6. **Standing and estimand relation of S4.** Memo C: `correction`, core. Memo B: `correction` proposed, `equally_defensible` if the argument is judged incomplete, and `changed_estimand`, separate, if the claim's estimand is read as the pooled product. Memo A lists the threat as an untested limit. Provisional: `equally_defensible`, `same_estimand`, core.
7. **Logic of C4.** Memo C makes a positive order contrast part of the core C4 leg. Memos A and B keep the core leg to the six mood-first products and treat the order contrast and the reverse nulls as diagnostic or untested. Provisional: memos A and B, subject to the claim's own logic in `intake/claims.md`.
8. **Orientation of path products.** Memo A orients by the claimed direction; memo B orients so that the anchor rerun is positive. Provisional: claimed direction, fixed before any result.
9. **Margin when the anchor rerun estimate is not positive.** Memo A sets the margin to zero and flags it; memos B and C do not address the case.
10. **Invalid bootstrap draws.** Memo A requires all 5,000 valid with no redraws; memos B and C tolerate up to 1% dropped and counted.
