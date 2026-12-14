# Shortlist: wald-2024-ps

Built from `protocol/proposals/memo_a.md`, `memo_b.md` and `memo_c.md` alone. Proposals are cited as A1–A5, B1–B5 (the memo's P1–P5) and C1–C5; scan items as A-s1…A-s15, B-T1…B-T15 and C-s1…C-s15. No study data were opened.

## Outcome

Fifteen proposals reduce to **nine checks: five core and four separate**. One proposal is cut outright (A3) and one core role is not kept (A5, retained as a reported cell). Nine exceeds the normal eight because the four separate checks reuse fits that the core checks already need and each answers a threat that at least two memos' scans raised; the handoff will need a `portfolio_reason`.

| ID | Check | Claims | Role | Standing (shortlist position) | Blinding | Sources |
|---|---|---|---|---|---|---|
| K1 | Office-specific experience curves | C1 (SC4, SC7 cells) | core | `equally_defensible` | outcome-blind | A2 + C1 |
| K2 | Dependence beyond the person | C1 | core | `equally_defensible` | outcome-blind | B2 + C3 |
| K3 | Experience shape, tail support and probability scale | C1 (SC1) | separate | `equally_defensible`, `changed_estimand` cells | prior-informed | C2; A-s3, A-s11, B-T3, C-s3, C-s8 |
| K4 | Imputed start of service | C1 (SC1) | separate | `stress_test` | outcome-blind | A1; C-s1 |
| K5 | Free-response quality exclusion | C2, C3 | core | contested, see D2 | outcome-blind | B4; C-s4 |
| K6 | Two decision measures, one moderation claim | C2 | core | `equally_defensible` | outcome-blind | A4; B-T11 |
| K7 | Difference between the two indirect effects | C3 | core | `correction` | outcome-blind | B1 + A5 (difference) + C4 (cell 3 difference) |
| K8 | Factorial (four-cell) mediation | C3 (SC6) | separate | `equally_defensible`, `changed_estimand` | outcome-blind | B3 + C4 (cells 1–2) + A5 |
| K9 | Measurement-order diagnostic | C2, C3 | separate | `stress_test`, `diagnostic` | outcome-blind | B5 + C5 |

Common settings carried forward: every check compares with a rerun of the original R specification on the same data, never with printed values; directional rule with δ = half the rerun estimate as a descriptive benchmark and w₀ = the rerun 95% interval width (all three memos agree); bootstrap seed 89126 with 5,000 draws (memos A and B; memo C's 20241011 is dropped).

## Kept checks

**K1. Office-specific experience curves (A2, C1 cell `office_x_exp`: duplicates).** Evidence: secretary of state is 24% of women's opportunities and 7% of men's, and state executive offices 39% against 22% (Table 1); Model 1 lets offices differ only in level (`study1_code.Rmd` 1126–1133); the office interaction test in footnote 7 omits experience (1379–1384); Supplement Table S4 shows F × E at 0.16 (0.14) in the House while also adding the race control. Kept specification: the two memos' identical six nuisance terms, the three non-House indicators × (E, E²), on the same 25,646 rows with `Name` clustering. Legs: −β(Female) and β(F × E), plus the year 1–9 derivative differences as memo A defines them. Reported, not label-driving: memo C's cumulative cell adding `Year_c` × (E, E²); the House cells with and without `isMinority`, which separate the two changes confounded in Table S4 (SC4). Cut cells: `exec_only` and `modern_1970plus` (sparse female events; the interaction cells answer the same question on the full sample).

**K2. Dependence beyond the person (B2, C3: duplicates on the assumption, different primary cell).** Evidence: errors clustered on `Name` only (line 1131); 2,211 state-year cells of 1–58 rows, median 9, share the same races; 96 years within 50 states; F × E has t ≈ 2.4, so about 25% SE inflation crosses .05; `Name` merges six cross-state homonyms (6,439 against 6,445 `NameState`). Kept specification: memo B's primary cell, clustering on `State` with CR2 and Satterthwaite degrees of freedom, fallback CR1 with t(49) on a locked `vcovCR` failure. It is the label cell because state clustering nests person, election-market and serial dependence in one answer. Reported cells: state clustering with the anchor's estimator type; two-way person and state-year (memo C's primary, with `NameState`); `NameState` alone; person-level CV3 jackknife; leave-one-runner-out refits (diagnostic, B-T4); Table A1 difference SEs recomputed under each. Dropped: the `fixest` cross-check, which shares the formula it would be checking.

**K3. Experience shape, tail support and probability scale (C2, all legs; promotes A-s3, A-s11, B-T3, C-s3, C-s8).** Evidence: men reach 60 years, women 36, no woman ran after year 20 (p. 6), and one quadratic spans the range; Table A1 differentiates the cloglog linear predictor and Figure 3 reads gap closure from overlapping at-means bands (`study1_code.Rmd` 1656–1721; Stata line 8). Cells: (i) probability-scale average gap by year and slope difference over years 1–9 from the unchanged Model 1; (ii) natural spline, `ns(E, df = 4)` × gender, same quantities; (iii) the anchor quadratic restricted to E ≤ 20, the window with female events; (iv) the prior reanalysis's single failing specification (even years, year and experience indicators). Role separate for two independent reasons. The probability scale has no exact mapping from the link-scale contrast, so cells (i) and (iii) change the estimand. Cells (ii) and (iv) are prior-informed: memo C's own evidence paragraph cites `intake/prior_knowledge.md` for the spline, and memo B classes flexible experience coding as prior-informed, so an `equally_defensible` version cannot be core. The whole check carries the prior-informed flag. Memo C's `spline_le20` is replaced by cell (iii), which changes the window only.

**K4. Imputed start of service (A1; C-s1).** Evidence: eligibility and experience both rest on imputed early-bird and lame-duck boundaries (lines 422–498, 527–536, 863–865); the supplement (pp. 6–7) concedes possible misclassification; the rule applies only to state executive offices, where women are concentrated. Kept as memo A specifies: rebuild the panel from the source tables, require exact agreement with the released 25,646 rows, then set the remaining early-bird flags to zero and rebuild. `stress_test`, `changed_estimand`, never alters the C1 label. A failed rebuild gate makes the check infeasible, not a finding.

**K5. Free-response quality exclusion (B4; C-s4).** Evidence: Methods (p. 12) and preregistration item 6 state that nonsensical or bot-like free responses are excluded; the code filter (`study2_code.Rmd` line 47) removes 17 of 430 rows on age and gender alone; 412 distinct texts in 413 rows; minimum duration 73 s; the continuous interaction sits at p = .032. Kept as memo B specifies: two blind coders plus adjudicator on `ResponseId` and text only, category A excluded in the label cell, A or B as a reported cell, then all Study 2 analyses unchanged. Legs: continuous interaction and focal contrast for C2, −indirect(self) for C3. Standing is contested (D2). Plan gate: confirm from the survey metadata that the free response precedes the manipulation; if it follows it, the check is separate.

**K6. Two decision measures, one moderation claim (A4; B-T11).** Evidence: preregistration questions 2–5 give the rating and the binary choice equal status; the paper leads with the rating (p = .032) and calls the choice result (p = .064) parallel (p. 14). Kept as memo A specifies: simultaneous 95% intervals for the two interaction tests, calibrated to their estimated correlation, with Bonferroni only as the locked numerical fallback. The rating interaction is the required leg; the choice interaction is reported. Memo B's objection, that Holm on printed values settles it, is not accepted: with t ≈ 2.15 the dependence-adjusted critical value lies between 1.96 and 2.24 according to a correlation that only the data give.

**K7. Difference between the two indirect effects (B1; A5's Iₒ − Iₛ; C4's `diff_dummy`; A-s15, B-T6, C-s10).** All three memos raise it. Evidence: "more than" rests on one significant and one non-significant indirect effect; lines 477–497 define no contrast. Kept as memo B specifies: one defined parameter, others minus self, added to the unchanged lavaan model. Cells: normal-theory bootstrap interval (the anchor's type) and percentile interval; the leg takes the weaker. Gate: if the rerun self effect is not negative the comparison is moot. Promoted as a reported cell from A-s5: the same contrast with the four-item colleague composite that parallels the self scale, because only the colleague scale carries a fifth item (lines 48–50).

**K8. Factorial (four-cell) mediation (B3; C4 cells 1–2; A5).** All three memos raise it. Evidence: preregistration item 5 lists experience as IV with gender as moderator first; only the contrast-code model is reported; the experience × gender interaction on self-expectations is F = 2.64, p = .105, while the experience main effect is F = 39.85; the abstract states the moderated reading. One fit with cell intercepts in every equation yields all cells. Primary cell: both mediators together, linear probability outcome, index of moderated mediation for self, for others and their difference. Reported cells: the single-mediator models the preregistration lists first; memo A's bridging quantity, the original low-tenure-women contrast multiplied by the within-cell slope, which shows how much of any change comes from the slope and how much from the contrast; second-stage moderation by gender (SC6, diagnostic). Role separate on an unsplit C3 (D3).

**K9. Measurement-order diagnostic (B5; C5 both legs; A-s14, C-s13).** Evidence: `Choice_order` and `DV_order` were randomised and coded (lines 52–53) but never analysed; in the choice-first half the mediators were reported after the outcome. Cells for C3, as memo B specifies: two-group model by `Choice_order`, indirect effects per arm, their difference, and the choice-last arm estimate with its interval; by `DV_order` for the K7 contrast. Cells for C2: the three-way condition × gender × order interaction on both decision measures and the arm-specific interactions. Never alters a label (D4).

## Disposition of every proposal

| Proposal | Disposition | Reason |
|---|---|---|
| A1 imputed start of service | Keep → K4 | Only data-processing check on the field panel; threat conceded in the supplement |
| A2 office × experience | Keep, merged with C1 → K1 | Identical six terms in both memos |
| A3 bound for four comprehension failures | **Cut** | The exclusion is registered and four records are involved; a worst-case bound on a p = .032 result moves in a predictable direction, so no outcome would change a sceptic's belief, and it could never change a label. Its 430 → 413 flow reconciliation is kept as an anchor gate for all Study 2 checks |
| A4 two-measure multiplicity | Keep → K6 | Claim depends on one of two registered results |
| A5 within-cell mediator slopes | Core role not kept; merged into K8 as a reported cell. Its difference contrast merges into K7 | Experience explains about 9% of self-expectation variance (F(1, 409) = 39.85), so the pooled slope is already mostly within-cell and a flip is implausible; the quantity comes free from the K8 fit |
| B1 indirect-effect contrast | Keep → K7 | Raised by all three memos; clearest correction |
| B2 state clustering | Keep, merged with C3 → K2 | Same assumption; B's cell is primary |
| B3 moderated mediation | Keep, merged with C4 cells 1–2 → K8 | Registered and unreported |
| B4 free-response exclusion | Keep → K5 | Stated screen with no trace in code or counts |
| B5 order diagnostic | Keep, merged with C5 → K9 | Randomised, recorded, unanalysed |
| C1 office and year × experience | Merged into K1; cumulative year cell reported only; two subsample cells cut | Single-change discipline; era cell has one memo's support and B-T13 judged calendar confounding unlikely to flip |
| C2 probability scale and spline | Keep as separate → K3 | Scale changes the estimand; spline is prior-informed |
| C3 two-way clustering | Merged into K2 as reported cells | `correction` not established (D1) |
| C4 moderated mediation, binary estimator, difference | Split: cells 1–2 → K8, difference → K7. **Cut:** logistic g-computation and WLSMV estimator change; mediation on the rating | The proposal bundles four changes. A linear probability outcome with a two-level contrast is a defensible estimator, so the swap is estimator theatre without a specific reason. The registered mediation DV is the choice |
| C5 order restriction | Merged into K9; core roles not kept | Leg 5B halves N on a p = .032 interaction and its width gate (√2 < 1.5) would label pure power loss as weakening. Leg 5A: see D4 |

## Threat-scan items

Promoted: A-s5 scale asymmetry (cell in K7); A-s3, B-T3, C-s3 tail support (cell iii in K3); A-s11, C-s8 link against probability scale (cell i in K3); B-T4 influential runners (cells in K2).

High-consequence, not covered by a check:

- **Name linkage (A-s2, B-T1).** Runs and exit from the risk set depend on exact name-state matches; a missed link for a woman who changed surname adds years of apparent non-entry. Not promoted: the authors reviewed matches by hand, an audit needs case-by-case judgement with no identity key, and the direction of bias on the experience gradient is unclear. Goes to `unresolved_threats`.
- **General-election outcome, nomination and survivorship (A-s12, B-T5, C-s15).** No primary records; untestable.
- **Absence claims (A-s13, B list, C-s15):** no gap at high experience, no colleague pathway, no slope difference after year 9, SC2, SC6, SC7. No informed smallest effect of interest or defended prior exists on these scales, so they stay untested and are stated as such.
- **Test logic of the pooled contrast (A-s13, C-s14).** A difference between low-tenure women and everyone else can arise from main effects alone. Handled in the C2 label rule, which must require the interaction; no new model.
- **Upstream Study 2 exclusions and repeat participants (A limits, C-s4).** Redacted or unlogged; untestable.

Recorded, not promoted: pointwise tests in Table A1 (B-T9, low flip potential and close to the prior reanalysis's joint test); Figure 1 survival call on person-year rows (A-s6, C-s7, descriptive only); ordinal model for the rating (B-T12, C-s9, interaction not removable by transformation); multi-election collapse and open-seat coding (C-s2, no gender-specific mechanism shown); retry passers and speeders (C-s4, two records and a post-treatment filter); age and race adjustment of measured gender (C-s14, arbitrary covariates). Anchor notes for the plan: take coefficients by name, not by position 65–66; report the year-one gap −(f + g + h); Table A1 rounds t before computing p and uses person-year degrees of freedom.

## Coverage by level

- **Level 1, data processing:** K4 (C1), K5 (C2, C3), leverage cells in K2, tail-support cell in K3. Linkage and upstream exclusions are untestable.
- **Level 2, analytical good practice:** K1 and K2 (C1), K6 (C2), K7 (C3), spline cell in K3. Covered for all three claims.
- **Level 3, test and theory:** K8 and K9 (C3, and C2 through order), probability-scale cell in K3 (C1). For C1 the central threats (nomination, survivorship) and all absence claims are untestable.

## Unresolved disagreements for the plan

- **D1. Clustering standing and primary cell.** Memo C argues `correction` with two-way person and state-year clustering as primary; memo B argues `equally_defensible` with state clustering. Position: `equally_defensible`, state primary. The focal regressors vary within state-year, so no consensus makes person clustering invalid here.
- **D2. Was the free-response screen applied?** Memo B reads the 430 → 413 flow as showing it was not, giving `correction`. Memo C treats the 430-row file as possibly already screened, and the authors may have applied it and found nobody to exclude. Position: `equally_defensible` unless the paper or supplement shows the screen was claimed with a result the release contradicts.
- **D3. Moderated mediation.** Memo C: `correction`, core, same estimand. Memo B: `equally_defensible`, changed estimand, separate, with an option to split C3 into the contrast-code claim and the abstract's gap-closing claim. Memo A: diagnostic. Position: separate on an unsplit C3; the split is decided in the plan against `intake/claims.md`.
- **D4. Order restriction for C3.** Memo C: `correction`, core, on the choice-last arm. Memos A and B: diagnostic. Position: diagnostic. Pooling a counterbalanced design is defensible, and with half the sample a true effect of the rerun's size would still miss zero-exclusion about one time in seven.
- **D5. Probability scale.** Memo C: `correction`, core. Position: separate; the link-scale contrast is a legitimate estimand for the tabled claims, and closure-year statements are absence claims.
- **D6. Blinding of the spline.** Memo C labels it outcome-blind while citing the prior reanalysis as evidence. Position: prior-informed.
- **D7. K7 label cell.** Memo B takes the weaker of normal and percentile intervals; memo C uses percentile. Position: weaker of the two.
- **D8. Era cell in K1.** Memo C makes the office-plus-year cell label-driving. Position: reported only.
