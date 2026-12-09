# Step 2B shortlist: Bianchi, Giorcelli & Martino (2023)

Built from `protocol/proposals/memo_a.md`, `memo_b.md` and `memo_c.md` alone, using the screens in `rubrics/selection_and_standing.md`. Nothing was run on study data. Evidence statements below are the memos' own; points that the plan must verify against the code or schema before locking are listed in section 6.

Proposal IDs: `A-P1`…`A-P5` (memo A), `B-1`…`B-5` (memo B), `C-1`…`C-5` (memo C). Shortlist IDs: `S1`…`S9`.

## 1. Outcome of the cull

- **Fifteen full proposals** were read. They reduce to **nine shortlisted checks**: six merges of overlapping proposals, three single-memo proposals kept, one proposal cut as a check (`C-2`), and several sub-cells cut (section 4).
- **One threat-scan item is promoted**: memo A's scan item 12 (baseline-outcome bins × year for nursery enrolment), merged into `S5`. Two further scan items enter as non-labelling diagnostic cells (leverage of large municipalities in `S6`; post-treatment moderators in `S9`).
- **Nine exceeds the normal size of eight.** `S3` and `S4` both change the fixed effects that define the comparison set. They are kept as two checks because they guard against different confounders (section 5, disagreement D10). If the plan judges them one assumption, `S4` becomes a reported cell of `S3`.
- **C3 has no check.** All three memos agree its INPS data are restricted, so it reads `Untested`.

| ID | Check | Sources | Claims | Disposition | Provisional standing · role |
|---|---|---|---|---|---|
| S1 | Cluster at the level where treatment is assigned | A-P1, B-2 | C1, C2 (C4 cells) | Merge | `correction` · core |
| S2 | Pre-reform, uncorrupted size controls in the post-only provision regressions | A-P3, B-3, C-1 | C1 | Merge | `correction` (contested) · core |
| S3 | Province-year instead of region-year fixed effects | A-P4 | C1, C2 | Keep | `equally_defensible` · core |
| S4 | Matched-pair-by-year fixed effects | B-1 | C1, C2 | Keep | `equally_defensible` · core |
| S5 | Section 2 trends restored in the census nursery regressions, plus baseline-outcome bins | B-4, A scan 12 | C1 | Merge + promotion | contested: `correction` · core, or `equally_defensible` · separate; `prior_informed` either way |
| S6 | Counts on a multiplicative scale (PPML) | A-P2, B-4 cell B | C1, C2 | Merge | IHST row `correction`; level rows `equally_defensible` · core (estimand relation contested) |
| S7 | Direct test of the young-parent difference behind "up to 20%" | A-P5, C-3 | C2 (C2-B if split) | Merge | `correction` · core |
| S8 | Continue the pre-reform differential trend | C-4 | C2 | Keep (minority) | `equally_defensible` · core (contested) |
| S9 | Direct, in-support test of moderation by political competition | C-5, B-5 | C4 | Merge | `equally_defensible` · core (labour component) |

## 2. Conventions shared by the memos

All three memos agree on the anchor: a line-by-line translation of the Stata code into R (`anchor_mode: "translated"`) with `haven`, `data.table` and `fixest::feols`, mirroring `reghdfe` (recursive singleton removal, CR1 with the Stata finite-sample factor, cluster-nested fixed effects excluded from K, t inference on G − 1 degrees of freedom). Sample rules are unchanged by every check: drop `capoluogo == 1`, keep `layer1_matched_bomb == 1 | layer1_matched_nobomb == 1`, and restrict balance-sheet years to `year <= 2010`. Every comparison is with the rerun anchor, not the printed number.

The memos disagree on the margin and the inference level (section 5, D7 and D8). These are plan-level conventions and do not affect which checks are kept.

## 3. Shortlisted checks

### S1. Cluster at the level where treatment is assigned (merge A-P1 + B-2)

- **Threat and evidence.** Near targets is switched on jointly for all neighbours of each of 314 targets and off for all neighbours of the 314 matched seeds (p. 15; codebook entry for `pro_com_bombed_layer_match`). Table 5, Figure 3 and Figures A4, A6 and A9 and Table A10 cluster by municipality (`pro_com`). The authors' own province-clustered and Conley versions cover only `attivi_f` (`figure_a17.do`), and Tables 2 and 4 already cluster by province (memo B). Memo C's scan item 6 raises the same dependence.
- **Why duplicates.** Both proposals hold every point estimate fixed and change only the variance estimator, on the same Table 5 and Figure 3 statistics.
- **Specification kept.** The labelling cell is memo A's: CR1 clustered by seed (`pro_com_bombed_layer_match` × arm, at most 628 clusters). This is the level at which treatment is assigned, and the level the `correction` argument covers (Abadie, Athey, Imbens & Wooldridge, 2023). Reported, non-labelling cells: matched pair (314 clusters), province (`cod_pro`, 110 clusters), two-way province × pair, and Conley at 50, 100, 250 and 1,000 km. Memo A's coding gates are kept (rows without a pair code, municipalities flagged in both arms, cluster count between 300 and 700, cluster size distribution).
- **Statistics.** C1: the nursery rows of Table 5 (`t5_pupils_ry`, `t5_ihstpupils_ry`, `t5_sharebelow3nursery_ry`, `t5_sharepopnursery_ry`, `t5_hasnursery_ry`, `t5_nurseryspend_ry`, `t5_publicnursery_ry`; the plan fixes the required set against `intake/claims.md`, which memo A reads as six statistics), with `t5_localservices_ry`, `t5_localdev_ry` and the first-stage rows as components. C2: Figure 3 δ2001 and δ2011 for `attivi_f`, `occupati_f`, `diff_m_f_attivi` and `diff_m_f_occupati`. Memo B adds the Figure A6 rate outcomes, the Figure A4 top-quartile effects and the C4 outputs; these are kept as reported cells, and the C4 contrast locked in `S9` gets the same seed-clustered interval.
- **Standing.** `correction`, `same_estimand`, core. Because the estimate cannot move, the leg can read `holds`, `weakened_uncertain` or `indeterminate`, never `does_not_hold`.
- **Open points.** Blinding (D1) and the labelling level (D2).

### S2. Pre-reform, uncorrupted size controls in the post-only provision regressions (merge A-P3 + B-3 + C-1)

- **Threat and evidence.** Table 5 panel C is a 1998–2010 cross-section without municipality fixed effects, controlling linearly for `popolazione_residente` and `superficie_ha` (`table_5.do`, panel C). All three memos report that both controls share an impossible maximum of 3.120701e+09 in `balance_sheets` (skew above 300), with zero-population and zero-area rows. Memos A and B add that both are measured after the reform, while the paper shows treatment changed population composition (foreign residents +49.6, Table 5 panel B). Memo B adds that Section 2.2 (p. 11) promises an altitude control that the panel C code omits.
- **Why duplicates.** All three change only the size controls in the same five panel C regressions.
- **Specification kept.** The labelling cell is memo A's cell (a), which memo B's core leg shares: replace the two contemporaneous controls with their 1991 census counterparts, merged by `pro_com`; keep `rural`, `litorale`, fixed effects, sample and clustering. Reported cells:
  - memo C's minimal repair (values of at least one billion replaced by within-municipality interpolation, all rows retained), which isolates the data error from the change of timing;
  - memo B's addition of `altitudine_minima` on top of the labelling cell, kept as its own step because it is a second change;
  - memo B's baseline diagnostic (1991 nursery enrolment and pre-reform spending added), which is the only partial probe of the missing pre-period.
- **Descriptive gates kept.** Count of impossible control values in each fitted sample (all memos); merge loss below 1%; and, from `C-2`, the cross-tabulation of `have_asilo` against `strutture_asilo > 0` by arm, with missing counts shown separately.
- **Statistics.** `t5_hasnursery_ry`, `t5_nurseryspend_ry`, `t5_publicnursery_ry` (weakest of the three sets the leg); `t5_localservices_ry` and `t5_localdev_ry` reported.
- **Standing.** Contested (D3). Provisional position: `correction`, `same_estimand`, core, `outcome_blind`, provided the gate confirms that impossible values enter a fitted sample.

### S3. Province-year instead of region-year fixed effects (keep A-P4)

- **Threat and evidence.** Footnote 25 (p. 15) reports that the 110 provinces jointly predict target adjacency while regions do not, yet the primary model absorbs region-year effects. The text calls results robust to either choice, but Table 5 column 4 prints nursery spending 0.045 (se 0.065) and public nursery schools 0.005 (0.016). For C2, a province-year Figure 3 exists only for `attivi_f` (`figure_a17.do`). Memos B (scan 9) and C (scan 6) cite the same column 4 collapse.
- **Specification kept.** Replace `region_year` with `province_year` in every absorb list; nothing else changes. Gates: province-years containing one arm only, with the share of treated observations in them; reproduction of the printed column 4 values before the label is read.
- **Statistics.** C1: the same nursery rows as `S1` (`*_py_b/se` are printed). C2: Figure 3 δ2001 and δ2011 for all four series.
- **Standing.** `equally_defensible`, `same_estimand`, core, `outcome_blind` to prior knowledge. For C1 the result is largely visible in the paper's own table; the plan should say so in the scope sentence.

### S4. Matched-pair-by-year fixed effects (keep B-1)

- **Threat and evidence.** The design matches 314 targets to 314 non-targets and compares 1,384 target-adjacent with 1,058 control-adjacent municipalities. Memo B reports that Table 2 establishes 1991 balance conditional on matched-pair effects (`pro_com_bombed_layer_match`), while no Table 5 or Figure 3 regression absorbs pair or pair-year effects, although `bombed_match_year` is pre-built in both census files. The authors' directly matched subsample (`figure_a15.do`) covers only `attivi_f` and `occupati_f` and drops the trend terms.
- **Specification kept.** Add `bombed_match_year` (census files) or `pro_com_bombed_layer_match × year` (balance sheets) to the absorbed effects; nothing else changes. Gate: at least 267 of 314 pairs contribute both arms; fallback for panel C only, on rank deficiency or gate failure, to additive pair plus region-year effects. Pre-reform coefficients and first-stage rows are reported as diagnostics. Because pair effects enter the model, the pair-clustered interval is reported beside the municipality-clustered one (shared assumption with `S1`).
- **Cell cut to reported-only.** The `layer1_matched_layer1 == 1` subsample with trends retained is a `changed_estimand` cell; it is reported and never labels.
- **Standing.** `equally_defensible`, `same_estimand`, core, `outcome_blind`. Kept as a single-memo proposal because it tests the paper's own matched counterfactual on every C1 and C2 statistic and has no defect on the memos' evidence. See D10 and verification item V1.

### S5. Section 2 trends restored in the census nursery regressions, plus baseline-outcome bins (merge B-4 core + promoted A scan 12)

- **Threat and evidence.** Section 2.2 (p. 11) and the Table 5 note (p. 21) say all regressions include year effects interacted with 1991 population deciles, altitude deciles and a rural dummy. `table_5.do` absorbs these in panel A but omits them in panel B, although the variables exist in `census_asc` and are used on the same file in `figure_a5.do` (memo B; memo A's anchor description confirms panel B has no trend terms). Separately, nursery enrolment is observed in 1991, 2001 and 2011 only, so there is one pre-reform wave, treated municipalities had fewer pupils in 1991 (Table 2), and provision was spreading nationally (memo A scan 12).
- **Why merged.** Memo A's promoted bracketing check has two cells; its second cell is exactly memo B's core leg.
- **Specification kept.** Labelling cell: add `alt_year + rural_year + pop_year` to the panel B absorb list, with the anchor refitted on the same complete cases (memo B's retention gate, loss below 3%). Reported cells: memo B's one-at-a-time decomposition; memo A's bins of each municipality's 1991 outcome × year (zeros as one bin, deciles of positive values); and screening of impossible shares (`share_iscritti_2 > 100`, negative or above-100 older-child shares), which memos A, B and C all flag.
- **Statistics.** `t5_pupils_ry`, `t5_ihstpupils_ry`, `t5_sharebelow3nursery_ry`, `t5_sharepopnursery_ry`.
- **Blinding.** `prior_informed`, origin `prior_knowledge`: both memos disclose that the prior report describes the enrolment estimate falling when population × year terms are added.
- **Standing.** Contested (D4). This decides whether the check can touch the C1 label.

### S6. Counts on a multiplicative scale (merge A-P2 + B-4 cell B)

- **Threat and evidence.** The headline magnitudes are percentages ("24%", "3.4%", "5.1%", pp. 23–24) computed from linear models on highly skewed counts (`attivi_f` skew 50; `iscritti_nido_2` skew 69 with 13% zeros; `strutture_asilo` 74% zeros). The IHST coefficient is read as log points despite the zeros (p. 23). All three scans flag the leverage of large non-capital municipalities.
- **Specification kept.** Memo A's: Poisson pseudo-maximum likelihood (`fixest::fepois`) with identical fixed effects, controls, sample and clustering, for pupils, public nursery schools, `attivi_f` and `occupati_f`; coefficient reported as exp(b) − 1 and as the implied level effect. Convergence and separation gates as in memo A. Reported cells: memo B's per-child rate version (offset `log(sotto_3)`); and a promoted leverage diagnostic (section 4).
- **Standing.** IHST row `correction` (Chen & Roth, 2024); level rows `equally_defensible`. `outcome_blind`. Estimand relation contested (D5). The gender-gap series can be negative and are outside this check.
- **Fallback cut.** Memo B's fallback to `log1p` of a rate reintroduces the transform the check corrects, so it is not kept; a non-converged cell is infeasible, as memo A specifies.

### S7. Direct test of the young-parent difference behind "up to 20%" (merge A-P5 + C-3)

- **Threat and evidence.** The text infers concentration among young parents from subgroup-specific effects (top quartile significant, others not) via `lincomest` at 90% (`figure_a4.do`). The headline is the largest of 12 estimates. The printed 12.9% and 19.6% equal the top-quartile effects (58, 88) divided by the pooled pre-reform mean (448.6), not the subgroup's own mean. Quartiles are formed over all non-capital municipalities before the matched restriction, and a missing 1991 moderator is coded as the lower group. The conclusion says "female employment" (p. 33), but Figure A4 estimates the labour force only.
- **Why merged.** Memo C's denominator comparison is memo A's cell (c) in fuller detail, on the same regression.
- **Specification kept.** Labelling cell: the triple-interaction coefficients for 2001 and 2011 from the authors' own regression, at 90%, after reproducing 58 and 88 as a coding gate. Reported cells: the six cutoff × year differences with Bonferroni intervals and Holm p-values; memo C's denominator reconstruction (its `xtile` rule, the pooled-mean reconstruction of the printed percentages, and the subgroup-mean alternative, judged by its locked rounding rule); the count of municipalities with a missing moderator; and the same model for `occupati_f` as a separate diagnostic, since that outcome was not analysed.
- **Statistics.** `txt_p24_womenlf_topq_2001_b/pct`, `txt_p24_womenlf_topq_2011_b/pct`, `txt_p3_womenlf_upto_pct`, `txt_p33_femaleemp_upto_pct`.
- **Standing.** `correction` (Gelman & Stern, 2006), `same_estimand`, core, `outcome_blind` for the difference test; the denominator cell is `equally_defensible`, `changed_estimand`, separate. Whether this leg sits in a split claim C2-B is D9.

### S8. Continue the pre-reform differential trend (keep C-4)

- **Threat and evidence.** Pre-reform event-study coefficients have standard errors of 5.4 to 17.8 against post-reform effects of 15 and 23; the linear pre-trend is 0.060 persons per year (se 0.469) and compounds over the 20 years to 2011. The joint pre-test (p = 0.93) is not propagated into the post-reform contrasts (memo C scan 8; memo A scan 11).
- **Specification kept.** Memo C's: from the Figure 3 fit, estimate the slope of the five pre-reform coefficients (1951–1991, with 1991 = 0) and report d(1991 + h) − h × s for h = 10 and 20, with the interval from the full linear contrast and the joint clustered covariance. No fallback to a shorter pre-period. Memo C fits `attivi_f`, `occupati_f` and `diff_m_f_occupati`; the plan should add `diff_m_f_attivi` so the check covers the same four series as `S1`, `S3` and `S4`.
- **Why kept against memo A's cut.** Memo A set it aside because it "would mostly widen the intervals". That is a forecast of the result, not a factual, logical or feasibility defect, and the threat concerns the identifying assumption of every C2 estimate.
- **Standing.** `equally_defensible`, `same_estimand`, core, `outcome_blind`; contested (D6).

### S9. Direct, in-support test of moderation by political competition (merge C-5 + B-5)

- **Threat and evidence.** Figure A9 draws separate 90% intervals for effects evaluated at 0 and 3 mean mayoral terms, while `mean_term` ranges from 1 to 2.5 in the released file. Separate bands do not test the difference. Runoff indicators are zero for 94.5–96% of rows, which memo B attributes to the statutory 15,000-resident threshold for two-round elections, so the runoff moderator may proxy city size. Both moderators are measured after the reform (all three scans).
- **Why merged.** Memo B's cell A and memo C's check make the same change to the same regression.
- **Specification kept.** Labelling cell: memo C's contrast, the effect at one term minus the effect at two terms (−b) for `attivi_f` and `occupati_f` in 2001 and 2011, from the unchanged `figure_a9.do` fit including its four nuisance terms, with the support check by arm. Reported cells: the Table A10 interaction slopes with memo B's changes entered one at a time (repaired controls as in `S2`; trends as in `S5`; `I(pop_1991 > 15000)` and its interaction with treatment in the runoff columns); and the promoted diagnostic regressing each moderator on Near targets.
- **Standing.** `equally_defensible`, `same_estimand`, core, `outcome_blind`, for the labour-moderation component (memo C's argument: −b is the quantity the original model already implies, and the paper does not say it inferred moderation from the two bands alone). Memo B's `correction` is not adopted for the labelling cell; see D11.

## 4. Cut, with reasons

| Item | Source | Reason |
|---|---|---|
| Has-nursery indicator against a count-derived indicator, as a check | C-2 | Cut as a check, kept as a descriptive gate in `S2`. It is a diagnostic that cannot change a label; its outcome is the extensive margin of `strutture_asilo`, already a required C1 row in `S1`–`S4`; and memo C concedes it cannot separate outsourced provision from inconsistent reporting. The construct limit (what `have_asilo` measures) is carried to the plan's limits. |
| Regional wild cluster bootstrap (20 regions) | B-2 cell D; cut by memo A | Regions are not the assignment level and, per footnote 25, do not predict treatment, so this is a deliberately harsh bound that could never change a label. `S1` already reports province clustering. It would need a hand-built bootstrap for multi-coefficient event studies. It is `prior_informed`. Recorded as not run. |
| Decile-by-year size controls in panel C | B-3 cell A | A variant of the control choice `S2` already changes. Linear 1991 controls are the smallest change from the authors' linear specification. |
| Dropping impossible control values (rows lost) | A-P3 cell (b) | Replaced by memo C's interpolation, which isolates the same data error with the anchor rows held fixed. |
| `log1p` rate fallback for PPML | B-4 gate 2 | Reintroduces a zero-sensitive transform (see `S6`). |
| Pre-reform 1992 national-election proxies for competition | B-5 cell C | Replaces the paper's moderator with a different construct. The rubric directs that a measure–construct mismatch is carried as a limit, not repaired with a new model. |
| Runoff regressions within `pop_1991 > 15000` only | B-5 cell D | A variant of the threshold control kept in `S9`, on a different population and likely a very small sample. |
| Westfall–Young rerun with adequate draws; `table_a8.do` absorb error | A scan 9, B scan 7, C scan 9 | C1 is a conjunction, so a multiplicity adjustment cannot weaken it (fails the flip test). The coding error affects only multiplicity statements about the first stage and SC1. Recorded as a code observation. |
| Regional and few-cluster inference for the ESS corroboration (SC8) | B scan 14, C scan 14 | Secondary claim offered as corroboration; no memo proposes a check and no result would change a focal claim. |
| Equivalence or Bayes-factor tests of the absence claims | A, B scan 13, C | All three memos find no defended smallest effect of interest or prior for male labour supply, private-nursery crowd-out, migration and firms, or deficits and infractions. Left untested. |

Promotions from the threat scans:

- **Baseline-outcome bins × year (A scan 12).** Promoted into `S5` as a reported cell; it passes both screens (one pre-reform wave, documented baseline imbalance).
- **Leverage of large municipalities (A scan 3, B scan 3, C scan 7).** High-consequence and only partly covered, because PPML also weights large units heavily. Promoted as a non-labelling diagnostic cell in `S6`: the Figure 3 and pupils anchors refitted without the largest 1% of municipalities by 1991 population (`changed_estimand`). The plan fixes the exact rule.
- **Post-treatment moderators (A scan 15, B scan 10, C scan 14).** Promoted as a non-labelling diagnostic cell in `S9`.

High-consequence items not covered by any check:

- **Post-only provision outcomes have no pre-period** (A 13, B 11, C 11). Only partly probed by the baseline diagnostic in `S2`; goes to `unresolved_threats` for C1.
- **The treated and control assignment cannot be rebuilt** (A 5, B 15, C 5): no municipality IDs in the matching file and no mission-level records. Untestable; `unresolved_threats` for C1, C2 and C4.
- **Headcounts versus participation rates, and spillovers from target cities** (B 12, C 7, C 12). The authors' Figure A6 rate outcomes are reported cells in `S1`; no male-rate comparator or commuting data exist. The mechanism from nursery schools to women's work is untestable.
- **C3 and its secondary claims** rest on restricted INPS data.

Coverage by level:

- **Data processing.** Covered by `S2` (corrupt and post-treatment controls), `S5` (impossible shares), `S7` (moderator coding and denominator) and the `S6` leverage cell; assignment reconstruction is untestable.
- **Analytical good practice.** Covered by `S1` (dependence), `S3` and `S4` (fixed-effects structure), `S5` (code against Methods), `S6` (functional form) and `S8` (pre-trend uncertainty); multiplicity is cut, and the 90% versus 95% criterion is handled as a reporting convention.
- **Alignment of test and theory.** Covered by `S7` and `S9` (difference claims tested as differences, in support) and `S8` (counterfactual trend); the post-only design, the childcare mechanism, the absence claims and all of C3 cannot be tested from the release.

## 5. Unresolved disagreements for the plan

- **D1. Blinding of `S1`.** Memo A declares it `prior_informed` because it was designed after reading the prior report on regional inference; memo B declares the design-level cells `outcome_blind`. Provisional: `prior_informed`, the conservative reading; as a `correction` it may still be core.
- **D2. Level that labels `S1`.** Memo A: seed. Memo B: the weaker of pair and province. Provisional: seed, because only that level is covered by the assignment argument; province clustering answers a different, spatial-dependence question. Memo B's position is recorded as dissent.
- **D3. Standing and repair in `S2`.** Memos A and B: `correction`, replace with 1991 values. Memo C: `equally_defensible`, interpolate only the impossible values. A further difference: memo B bundles altitude into the core leg.
- **D4. Standing of the trend restoration in `S5`.** Memo B: `correction`, core, because the code departs from the specification the paper states. Memo A: `equally_defensible`, hence separate under the `prior_informed` rule. The plan must argue whether the omission is clearly inferior on its merits, not merely a departure.
- **D5. Estimand relation of the level rows in `S6`.** Memo A: `same_estimand` through an exact mapping, with a stated fallback to `changed_estimand`, separate. Memo B treats its PPML cell as `changed_estimand`.
- **D6. `S8`.** Memo C proposes it as core; memo A considered and dropped it. Open also: whether continuing a noisy slope is `equally_defensible` or a `stress_test`.
- **D7. Margin.** Memos A and B: δ = 0.5 × the rerun anchor, a descriptive benchmark. Memo C: δ = 0, since the claims assert a direction and no minimum magnitude is independently justified.
- **D8. Inference level.** Memos A and C: the authors' own level per output (95% for Table 5, 90% for Figures 3, A4 and A9), with the other reported. Memo B: 95% throughout, 90% alongside.
- **D9. Splitting C2.** Memo A proposes C2-A (full-sample increase and gap reduction) and C2-B (concentration among young parents, "up to 20%"). No other memo addresses a split.
- **D10. `S3` and `S4` as one assumption or two.** Provisional: two. Province-year effects absorb local shocks; pair-year effects restrict comparisons to a target's own matched control, which need not be nearby. If the plan disagrees, `S3` labels and `S4` is reported.
- **D11. Scope and standing of C4 in `S9`.** Memo B: `correction`, with the label requiring service and labour outcomes for at least one competition proxy. Memo C: `equally_defensible`, labour component only. Memo A: C4 is self-described as suggestive and prints no targets.

## 6. Points to verify before locking

- **V1.** Whether the Table 2 balance regressions absorb matched-pair effects in every column, as memo B states, or only in the "matched-adjacent" column that memo A cites. This bears on the motivation for `S4`.
- **V2.** Whether a seed identifier can be built for both arms from `pro_com_bombed_layer_match` and the arm indicator, and how `pro_com_bombed_layer` (692 values per memo B) relates to it (`S1`).
- **V3.** Whether impossible control values enter any fitted panel C sample (`S2`, standing).
- **V4.** Whether pre-reform spending needed for the `S2` baseline diagnostic exists for 1990–1992.
- **V5.** Whether the statutory runoff threshold claimed by memo B is documented in the paper or codebook; if not, the `S9` threshold cell rests on the schema's zero share alone.
