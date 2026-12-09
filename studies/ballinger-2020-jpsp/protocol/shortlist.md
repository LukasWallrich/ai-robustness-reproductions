# Shortlist: Ballinger & Crocker (2020), JPSP

Built from `protocol/proposals/memo_a.md`, `memo_b.md` and `memo_c.md` alone, applying `rubrics/selection_and_standing.md` sections 2, 3 and 5. Evidence (pages, script lines, schema values) is quoted as the memos report it and has not been re-verified here; the plan verifies the items listed in section 6 against the code, schema and paper before the lock. All fifteen proposals declare `outcome_blind`; no memo drew a check from `intake/prior_knowledge.md`.

Claim shorthand used by the memos: **C1** Study 1 GSS trends 2008–2018; **C2** the multicultural policy (MC) did not increase identity threat relative to colorblind (CB); **C3** MC raised the perceived valuing of minorities without lowering Whites' inclusion or valuing; **C4** Study 6 positive control, explicitly exclusive MC (EMC) increased threat relative to MC; **C5** no moderation by ethnic identification, need to belong, ideology or coworker race. **SC1** all-inclusive MC (AIM) versus MC; **SC3** Study 4 status-threat interaction; **SC4** moderation of the Study 1 trends.

## Decisions to review

1. **Eight checks are kept (SL-1 to SL-8). Eleven of the fifteen proposals are kept or merged into them, two of those in split or narrowed form, and four are cut.** Section 2 gives the disposition of every proposal.
2. **The stated-exclusion refit of Studies 5 and 6 (SL-7) is `separate`, not core.** The quality filter conditions on post-assignment comprehension checks, which the rubric keeps `changed_estimand`. Memos B and C take this view; Memo A proposed it as a core correction. Consequence: **C4 has a core leg only if the scripted pair frames contain non-White rows** (a race-only cell is then a same-estimand correction). Otherwise C4 has no core check and reads `Untested`, with the SL-7 result reported beside it.
3. **Memo A's combined directional, calibrated, two-indicator Bayes factor (its Check 1) is cut as a unit.** It changes five things at once and selects the two indicators that the printed tables already show moving. Its parts survive separately: prior scale (SL-2), fixed-margin equivalence (SL-3), single-indicator alternatives (SL-4) and a reported directional cell in SL-2.
4. **C5 keeps two equally defensible core checks (SL-2 prior scale, SL-4 single-indicator mixture).** I treat them as different assumptions: how large effects are under the alternative, and whether the alternative requires all four indicators to move.
5. **The random-slope meta-analysis (SL-5) is kept from a single memo**, narrowed to the policy main effect, with provisional standing `equally_defensible` instead of Memo A's `correction`.
6. **The heteroscedastic, full-factorial and ordinal models (Memo A Check 5), the ordinal Study 1 models (Memo A Check 4) and the GSS nonresponse bounds (Memo C Check 3) are cut** because their outcome is foreseeable or could not move a sceptic.
7. **Provisional basis for the downstream Bayesian checks:** if SL-1's deterministic unit gate confirms the Study 4 scaling defect, SL-2 to SL-5 decide on the corrected Study 4 columns and report the delivered-column result beside it. Memos B and C would decide on the delivered columns. The plan locks this (section 5, item 2).

## 1. Kept checks

Standing, estimand relation and role are provisional positions for the plan to confirm. "Reported" cells never decide a label.

### SL-1. Study 4 within-study standardisation (C2, C3, C5)

- **Origin:** Memo A Check 2 (cell 2a), Memo B Check 5, Memo C Check 2. Merged as duplicates.
- **Threat (level 1):** the Study 4 "Z" columns are on raw 1–7 units, so Table 3 is not in SD units and Study 4 enters every pooled model on a different scale under one common slope, one residual SD and one N(0, 1) prior.
- **Evidence:** in the Study 4 CSV and the Study 4 sheet of the pooled workbook, 13 Z columns have the raw range width and unit steps (ZBECUT −1.19 to 4.81; ZWhites_Included and ZGD_Valued in steps of 1.000), whereas ZCG and ZSI are properly scaled (schema, Study 4 and pooled Study 4 profiles). Table 3 single-item SEs are .20, .16 and .13 against about .10 (p. 47). Table 9 SEs for Whites included and Whites valued are .10 and .09 at n = 960 and 802 (p. 77). The paper states that all dependent measures were standardised within study (pp. 27, 74).
- **Specification kept:** one change, replacing each affected Study 4 column by its within-study z-score in both files; everything else as the anchor, including the N(0, 1) priors.
  - **Gate (Memo C):** for each raw score and its Z column record the affine mapping Z = a + bY, n, mean and SD, and compare with (Y − mean)/SD at tolerance 0.0001 on the all-record frame and the `Race == 8` frame. A column that already matches either frame is left alone. Only columns failing the gate are rescaled.
  - **Columns in scope:** ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r, ZPRS, ZWhites_Included, ZWhites_Valued, ZMinorities_Valued, ZGD_Valued, ZGD_Acknowledged, ZLEI, ZNTB, ZConservatism.
  - **Cells:** Study 4 Table 3 (joint threat BF and four indicators; inclusion, Whites valued, minorities valued); meta-analysis Table 9 (threat; inclusion, both valuing items, group differences valued); Table 10 for ethnic identification, need to belong and ideology. Coworker race uses Studies 2–3 only and is unaffected.
- **Standing and role:** `correction`, `same_estimand`, core. All three memos agree.
- **Open between memos:** the mechanism (Memo A: `X − mean/sd`, non-zero column means; Memo B: centred, not scaled) and the reference frame for the z-score (Memo A: `Race == 8`; Memo B: the frame on which the column has mean zero; Memo C: all non-missing records). The gate records the mechanism. Provisional frame: all non-missing records, unless the schema shows the other six studies' delivered Z columns use a different frame, in which case that one.

### SL-2. Prior scale of the alternative in the absence and moderation Bayes factors (C2, C3 absence parts, C5; SC1 separate)

- **Origin:** Memo B Checks 1 and 4, Memo C Check 4, Memo A Check 1 (cell 1c). Merged: same single change, same value derived independently by Memos B and C.
- **Threat (level 2):** every alternative puts N(0, 1) on each standardised effect (for example meta lines 101–108 and 238–241), so a four-indicator BF01 carries a four-fold Occam penalty and favours the null even where indicators credibly move.
- **Evidence:** Study 4 bias and reduced belonging both .33 and credible, yet BF01 = 23.36 (p. 47); Study 6 all four indicators positive, yet BF01 = 93.04 (Supp. p. 41); meta-analysis .18 [.07, .29] and .21 [.10, .32], yet BF01 = 79.27 (p. 77); ideology × policy on bias .12 [.05, .19], yet BF01 = 1,872.98, and coworker race 92.82 (p. 82). The paper defends N(0, 1) with a field benchmark of d = 0.43, SD = 0.30 (p. 28), which implies much smaller effects.
- **Specification kept (Memo B, extended by Memo C's SC1 cells):** prior SD on the tested coefficients from 1 to 0.524 = √(0.43² + 0.30²). For C5 only the four interaction coefficients change; main-effect priors stay N(0, 1). Null models are reused from the anchor.
  - **Cells:** multivariate threat models for Studies 2–6 and the meta-analysis (C2); univariate inclusion and Whites-valued models in Studies 4, 5 and the meta-analysis (C3 absence parts); the four moderator models (C5); Study 5 and pooled AIM-minus-MC threat (SC1, separate).
  - **Reported:** a half-scale stress cell (0.25; 0.262 for interactions); a Savage–Dickey cross-check that shares no approximation with bridge sampling and addresses the Methods statement on p. 30; a directional (all-indicators-increase) alternative for C2, by a route the plan locks that needs no further prior change.
- **Standing and role:** `equally_defensible`, `same_estimand`, core for C2, C3 and C5.
- **Open between memos:** Memo C puts the C2 core leg on the pooled model only; Memo B takes the weakest of the five studies and the meta-analysis.

### SL-3. Equivalence test of the absence claims against the paper's stated margin (C2, C3 absence parts)

- **Origin:** Memo B Check 2, Memo A Check 1 (cell 1b). Merged; Memo B's specification governs. Scan support: Memo A item 11, Memo B item 12, Memo C item 10.
- **Threat (level 3):** absence is inferred from an interval that includes zero and from a joint BF01 that overrides credible per-indicator increases.
- **Evidence:** "a null effect … was among the 95% most credible values … This allowed us to reject the exclusion hypothesis" (pp. 29–30); the meta-analytic bias and belonging effects are called "credible" (p. 78); the paper states regions of practical equivalence of ±.145, ±.150, ±.161 and ±.144 for Studies 2–5 (pp. 20, 33, 42, 53) and ±.179 for the meta-analysis (p. 75) and never applies them.
- **Specification kept (Memo B):** no refit. From the anchor's posterior draws, a one-sided test per indicator in the claimed-absent direction against δ = .179, on the 95% equal-tailed interval the code prints, with the 95% HDI beside it.
  - **Core cells:** the four meta-analytic threat indicators (C2) and meta-analytic Whites included and Whites valued (C3).
  - **Reported:** per-study indicators against each study's own margin, unlabelled; the same cells at ±0.20 (Memo A's external small-effect margin) and ±0.10 (Memo B's stress margin); by-arm share at the scale maximum for the C3 rating items (see section 3, ceiling item).
- **Standing and role:** `equally_defensible`, `same_estimand`, core.
- **Open between memos:** whether the paper's ROPE is an informed margin. Memo B treats it as fixed because the paper states it. Memo A reports that it comes from a defective power script and prefers ±0.20. Memo C holds that no design-power ROPE is a substantive margin and proposes no equivalence test.
- **Cut from this check:** Memo A's ±0.10 margin for the C5 interactions. No memo cites a margin for interactions, so C5's absence is tested by Bayes factor only (SL-2, SL-4).

### SL-4. Single-indicator alternative for the moderation Bayes factors (C5; SC3 separate)

- **Origin:** Memo C Check 5. Related argument in Memo A Check 1; scan support in Memo B item 7.
- **Threat (level 3):** C5 denies moderation on any indicator, but each alternative lets all four interactions vary freely, so moderation confined to one indicator is penalised as if it had to appear on four.
- **Evidence:** the ideology interaction on bias expectations is credible (Table 10, p. 82) beside a joint BF01 of 1,872.98; the paper treats the four indicators as distinct responses (pp. 22–24).
- **Specification kept (Memo C, in full):** against the same main-effects null, an equal-weight (1/4 each) mixture of four alternatives, each freeing the interaction on one indicator with the original N(0, 1) prior; BF01 = 1 / mean(BF10_j) on identical rows. Moderators and samples as in the meta script (lines 1363–1380, 1419–1435, 1478–1485, 1521–1541). SC3 applies the same mixture to the Study 4 status-threat interaction (separate).
- **Standing and role:** `equally_defensible`, `same_estimand`, core for C5. The weights are fixed in advance, so no indicator is picked after the fact.

### SL-5. Random policy slope across studies in the meta-analysis (C2, C3)

- **Origin:** Memo A Check 3, narrowed. Scan support: Memo B item 10 (considered, not proposed), Memo C item 8.
- **Threat (level 2):** the pooled models fit `(1|Study)` only. With outcomes standardised within study the intercept variance is near zero, so the policy effect is pooled as if identical in seven studies, and intervals for a claim generalised across studies are too narrow.
- **Evidence:** Memo A reports that the Methods write study-level random slopes (pp. 75–76) while the code fits intercepts only (meta lines 488, 494, 768, 774). Per-study effects differ widely: reduced belonging −.44 in Study 6p against +.33 in Study 4; Whites included −.40 [−.70, −.09] in Study 7 against +.10 in Study 5; bias .08 to .33. The authors note that their ROPE ignores the study random effect (p. 76, fn. 18).
- **Specification kept (Memo A cells 3a and 3b):**
  - **Deciding cell:** the anchor model with `(1 + DiversityCBMC.f | Study)`, for the four threat indicators (C2) and for Whites included (5 studies), Whites valued (4), minorities valued (4) and group differences valued (7) (C3). Memo A's half-normal(0, 0.5) prior on the slope SD and lkj(2) on the correlation are an inseparable companion change.
  - **Cross-check and locked fallback:** two-stage random-effects pooling of per-study standardised contrasts computed from raw outcomes (REML with Knapp–Hartung), which shares neither MCMC nor the Study 4 Z columns. The per-study estimates table is reported.
- **Standing and role:** provisionally `equally_defensible`, `same_estimand`, core. Memo A argues `correction`; that needs the Methods equations confirmed and an argument that common-effect pooling is invalid here, not only different from the text.
- **Cut from this check:** random interaction slopes for C5 (three slope variances from six or seven studies, two for coworker race); the subgroup meta-regressions by belonging measure and sample type (two against five studies; `diagnostic` at most).
- **For the plan:** lock one deciding rule. Provisional: the paper's own Bayes-factor criterion with study heterogeneity in both models, intervals reported against the SL-3 margin so that a changed criterion is not confused with a changed estimate.

### SL-6. Study 1 trends with wave-level variance (C1)

- **Origin:** Memo B Check 3. Scan support: Memo C item 3 (six wave means, end-wave leverage), Memo A item 13 (support flat 2008–2012, rising after 2014; Figure 1a, p. 17).
- **Threat (level 2):** respondent-level OLS treats six biennial waves as if wave means departed from the trend by sampling error only; inference on a secular trend has about four degrees of freedom.
- **Evidence:** OLS on year at Study 1 lines 131 and 163; year ICCs computed at lines 124–128 and not used; the harm trend is −.013 (SE .004) (p. 16).
- **Specification kept (Memo B, in full):** add a random intercept for survey wave and test the year coefficient with Kenward–Roger degrees of freedom, on the same data, coding and standardisation. Core cells are the two unadjusted linear trends; the quadratic and covariate-adjusted cells are reported. Cross-check: OLS with CR2 standard errors clustered by wave. Fallback on a persistent convergence warning: regression of the six wave means, t(4) interval. The six wave means are reported.
- **Standing and role:** `equally_defensible`, `same_estimand`, core.

### SL-7. Study 5 and 6 pair frames built before the stated exclusions (C2, C4)

- **Origin:** Memo C Check 1, Memo A Check 2 (cells 2b, 2c). Memo B scan item 2 (considered, not proposed). Merged; Memo C's specification governs.
- **Threat (level 1):** the Bayesian models run on arm-pair frames created before the race and data-quality filters, so the analyses printed for N = 327 and N = 277 are all-participant analyses, and the supplement's "all participants" robustness tables repeat them.
- **Evidence:** pair frames at Study 5 lines 47–48 and Study 6 lines 51–54; `Race == 8` at lines 71 and 82; `Master_Outlier == 0` at lines 92 and 103; models on the unfiltered frames (Study 5 lines 225–232; Study 6 lines 263–301, 427–465). Tables S40 and S44 match Tables S36 and 8 up to MCMC noise; Study 5 BF01 is 1,446.69 for "all participants" and 1,449.85 in the main text. Sheet rows are 365 and 324 against stated samples of 327 and 277 (pp. 56, 68).
- **Specification kept (Memo C, in full, plus one contingent cell):**
  - **Documented-sample cells:** filter `Race == 8` and `Master_Outlier == 0` before forming the same pair, keep the released Z scores and the record key `V1`, refit the anchor models. C2: CB versus MC in Studies 5 and 6. C4: MC versus EMC in Study 6, with direction on bias and reduced belonging and Memo C's inclusion-manipulation precondition. Counts are reconciled before fitting; a mismatch with a printed n is reported, not repaired.
  - **Race-only cell (from Memo A cell 2c), contingent on a count gate:** if the scripted pair frames contain rows with `Race != 8`, refit with the race filter alone.
- **Standing and role:** the code–sample mismatch is verifiable (`correction` for provenance). The documented-sample cells are `changed_estimand`, `separate`: the quality filter conditions on post-assignment checks, and Memo A reports that failure of one of them differed marginally by arm in Study 6 (p = .083, p. 68). The race-only cell filters on an attribute that defines the claimed population, so it is `same_estimand` and may be core for C2 and C4.
- **Dissent:** Memo A treats the full documented-sample refit as a core `same_estimand` correction, because it restores the sample the paper describes.
- **Cut from this check:** applying `Master_Outlier == 0` inside the meta-analysis (Memo A cell 2b). The printed meta-analytic Ns (1,998; coworker race 457 = 199 + 258) show the pooled models as all-participant analyses, so there is no mismatch with the text, and the filter is post-assignment.

### SL-8. AIM contrast coding in Studies 6 and 6p (SC1, separate)

- **Origin:** Memo A scan item 3 and Check 2 (cell 2d). Promoted from one memo; no other memo mentions it.
- **Threat (level 1):** the AIM-versus-MC recode replaces level 4 instead of level 3 with +0.5, leaving MC at −0.5 and AIM at 3. The 3.5-unit contrast shrinks the coefficient and SE by 3.5 and widens the effective prior, inflating BF01.
- **Evidence:** Study 6 lines 63–65, Study 6 supplemental lines 78–80 and 100–102, Study 6p lines 63–65; Table S38 SE .04 where about .14 is expected (Supp. p. 43); BF01 = 711.02 (Study 6) and 1,121.39 (Study 6p, Table S50).
- **Specification kept:** one change, recoding the AIM level to +0.5 on each script's own frame; all else as the anchor. Gate: the recode lines and the arm codes are confirmed in the code and dictionary first; if the defect is not there, the check is dropped as an identity.
- **Standing and role:** `correction`, `separate` (SC1 has no core leg). It bears on the paper's reading that explicitly including Whites does not lower threat, which the main text rests on Study 5 and the pooled comparison (covered by SL-2's SC1 cells).

## 2. Disposition of every full proposal

| Proposal | Decision | Reason |
|---|---|---|
| A1 Directional, calibrated, two-indicator BF with equivalence (C2, C5, SC1) | **Cut as a unit**; parts merged | Changes prior scale, direction, indicator set, composite and decision rule together, so a changed label could not be attributed. The indicator pair coincides with the two effects already printed as credible. `correction` is not established: no proof or consensus makes a two-sided joint BF invalid. Its scale of 0.43 treats a mean as an SD; Memos B and C derive 0.524 from the same citation. Parts go to SL-2 (scale, directional reported cell), SL-3 (equivalence, ±0.20 reported) and SL-4 (selective alternatives). |
| A2 Study 4 scaling; exclusion order; AIM coding (C2–C5, SC1) | **Split and kept** | 2a → SL-1. 2b and 2c for Studies 5–6 → SL-7. 2d → SL-8. 2b for the meta-analysis cut (see SL-7). |
| A3 Random-slope meta-analysis (C2, C3, C5) | **Kept, narrowed** → SL-5 | C5 slopes and subgroup meta-regressions cut (see SL-5). |
| A4 Study 1 ordinal, discrete-wave, HC3 and partisan audit (C1, SC4) | **Cut** | Bundles four changes. A mean trend on a 3- or 4-point item will not change sign under an ordinal model mapped back to the mean (Memo B). HC3 in an unclustered sample of thousands is on the rubric's theatre list. The six-wave concern is tested directly by SL-6, which reports the wave means. The party-moderation tests and the unreported `natracey` item are recorded in section 4. |
| A5 Heteroscedastic, full-factorial, within-pair-standardised and ordinal models (C2, C3, C4) | **Cut** | Bundles four changes. In near-balanced two-arm comparisons, arm-specific residual SDs leave the mean contrast and its SE essentially unchanged, and adding an orthogonal randomised factor does not move it, so the outcome is foreseeable. Within-pair standardisation is a constant rescaling. The cumulative-probit models change the scale (`changed_estimand`); the ceiling they address is recorded in section 3. |
| B1 Prior scale, absence BFs (C2, C3) | **Kept** → SL-2 | Merged with B4 and C4. |
| B2 Equivalence against the paper's ROPEs (C2, C3) | **Kept** → SL-3 | Governs SL-3. |
| B3 Study 1 wave-level variance (C1) | **Kept** → SL-6 | Unchanged. |
| B4 Prior scale, moderation BFs (C5) | **Merged** → SL-2 | Same change as B1 on the interaction coefficients. |
| B5 Study 4 standardisation (C2, C3, C5) | **Merged** → SL-1 | Duplicate of A2a and C2. |
| C1 Participants in the Study 5 and 6 models (C2, C4) | **Kept** → SL-7 | Governs SL-7. |
| C2 Study 4 SD units (C2, C3) | **Merged** → SL-1 | Its unit gate governs; C5 cells added from Memo B. |
| C3 GSS item-nonresponse bounds (C1) | **Cut** | A `stress_test`, which cannot change a label, and it fails the flip test. With 5.2% and 3.7% explicit nonresponse (p. 15) and free assignment to the scale extremes, the bound moves the yearly slope by roughly .013 to .019 SD (my arithmetic from the memo's weighting formula, assuming similar wave sizes and a score range of about 2.8 SD), which is as large as the reported harm trend of .013 (SE .004). The bound therefore reaches or crosses zero only under an assignment that puts every early nonrespondent at one extreme and every late one at the other; a crossing would not move a sceptic, and a narrow miss would add little. The limit is carried into C1's scope. |
| C4 Prior width, pooled threat and AIM (C2, SC1) | **Merged** → SL-2 | Same change and value as B1; supplies the SC1 cells. |
| C5 Single-indicator mixture for moderation (C5, SC3) | **Kept** → SL-4 | Unchanged. |

## 3. Threat-scan items: promoted, or high-consequence and not covered

**Promoted into the shortlist**

- **AIM contrast coding** (Memo A item 3) → SL-8.
- **Random policy slope** (Memo B item 10, Memo C item 8; a full proposal only in Memo A) → SL-5.
- **Directional alternative** (Memo B item 13, Memo C item 11, Memo A item 10) → reported cell in SL-2, not a separate check: it is a variant of the same choice (the alternative's prior), and one equally defensible check per assumption and claim may be core.
- **Bridge sampling in the code against Savage–Dickey in the Methods** (Memo A item 8, Memo B item 9, Memo C item 7) → cross-check in SL-2 and an Axis A note.

**High-consequence, not covered by a check**

- **Ceilings on the C3 rating items** (Memo A item 5, Memo C item 9): 42–62% of responses at the scale maximum for Whites valued and minorities valued. A mean contrast between randomised arms stays unbiased, but the ceiling limits how much decrease the items could register. Not promoted: the available model changes the scale. SL-3 reports by-arm shares at the maximum, and the limit goes into C3's scope.
- **Complete-case loss in the multivariate meta-analysis** (Memo B item 4, Memo C item 6): Study 6p has no performance indicator, so its rows probably drop from the four-indicator model while Table 9 prints per-indicator Ns. No change is proposed; every anchor reports fitted rows by study and arm, and the discrepancy is an Axis A matter.
- **Quality-excluded participants pooled in the meta-analysis** (Memo A item 2, Memo B item 3): not covered; see SL-7.
- **Moderators measured after the manipulation in Studies 2–6** (Memo A item 14, Memo C item 12): untestable without pre-treatment measures → `unresolved_threats` for C5.
- **Construct drift in belonging** (all three memos): Studies 2–3 ask about inclusion in the company's definition of diversity, later studies use workplace belonging items. Untestable from the released composites → `unresolved_threats` for C2 and C3. SL-5's per-study table shows the pattern descriptively.
- **GSS weights, strata, PSUs and Hispanic origin absent from the extract** (all three memos): untestable → `unresolved_threats` for C1.
- **Manipulation strength, the overt EMC comparator and a single vignette** (Memo A item 14, Memo B item 15, Memo C items 10–11): untestable → `unresolved_threats` for C2 and C4.
- **One preferential-hiring item generalised to "diversity policies"** (all three memos): a construct limit carried into C1's scope.
- **Anchor nuisance priors** (Memo B item 11): the pinned brms defaults differ from the release-era student-t(3, 0, 10). An anchor convention, not a check; see section 5, item 7.

**Coverage by level**

- **Level 1, data processing:** tested for scale construction (SL-1), sample eligibility and exclusion order (SL-7) and contrast coding (SL-8); survey weights and Hispanic origin are untestable; ceilings and item nonresponse are carried as scope limits.
- **Level 2, analytical good practice:** tested for the prior on the alternative (SL-2), between-study heterogeneity (SL-5), wave-level dependence with six clusters (SL-6) and the Bayes-factor computation route (SL-2 cross-check); heteroscedasticity and ordinal likelihoods were considered and cut.
- **Level 3, alignment of test and theory:** tested for absence-versus-equivalence logic (SL-3) and the all-indicators alternative against a claim about any indicator (SL-4), with a directional alternative reported (SL-2); construct fit, comparator strength, post-treatment moderators and scope of generalisation are untestable and go to `unresolved_threats`.

**Claim coverage**

| Claim | Core | Separate | No check can test |
|---|---|---|---|
| C1 | SL-6 | – | weights, Hispanic origin, item nonresponse, construct breadth |
| C2 | SL-1, SL-2, SL-3, SL-5; SL-7 race-only cell if the gate opens | SL-7 | construct drift, manipulation strength, vignette |
| C3 | SL-1, SL-2 and SL-3 (absence parts), SL-5 | – | ceilings, construct drift |
| C4 | SL-7 race-only cell if the gate opens; otherwise none (`untested_reason`) | SL-7 | overt comparator, sensitivity of the measures |
| C5 | SL-1, SL-2, SL-4 | – | post-treatment moderators, linearity |
| SC1 | – | SL-2 cells, SL-8 | – |
| SC3 | – | SL-4 cell | – |

## 4. Serious items considered and not kept

- **Joint test of party × time and party-stratified trends for SC4** (Memo A Check 4c; Memo C item 3). The paper reports one of two interaction terms (p = .068, p. 16). Not kept: SC4 is an absence-of-moderation claim for which no memo can defend a margin (Memo C), stratified trends are subgroup estimands, and no outcome would change C1. The plan records the one-coefficient reporting under Axis B.
- **Unreported GSS item `natracey`** (Memo A): eligible only as a separate check; it measures spending on assistance, not the claimed attitudes, and no claim attaches to it.
- **Equivalence margin for interactions** (Memo A): no cited margin; see SL-3.
- **Positive-control-validated indicator pair and threat composite** (Memo A): see A1 in section 2.
- **Window other than 2008–2018 for Study 1** (Memo B): the claim names the past ten years.
- **Study 7 order-of-measurement diagnostic for moderators** (Memo A, mentioned and not specified): no proposal to carry.

## 5. Unresolved disagreements for the plan to lock

1. **Study 4 mechanism and reference frame** (SL-1): see SL-1.
2. **Basis for SL-2 to SL-5 when Study 4 is mis-scaled.** Memo A decides on corrected columns with a delivered-column isolation cell; Memos B and C decide on delivered columns and state the conditional scope. Provisional: corrected columns decide if the SL-1 gate confirms the defect, with SL-1's corrected refit as the comparator so each check still isolates one change; the delivered-column result is reported.
3. **Bayes-factor thresholds.** Memos A and C use 3 and 10; Memo B uses Jeffreys' 3.16, 10, 31.6 and 100, with the claimed threshold taken from the paper's verbal label for each BF.
4. **C2 leg logic in SL-2.** Weakest of five studies and the meta-analysis (Memo B) or the pooled model only (Memo C).
5. **Equivalence margin in SL-3.** Paper-stated ±.179 (Memo B), external ±0.20 (Memo A), or no defensible margin (Memo C).
6. **Role of SL-7.** Separate (Memos B, C; adopted) or core (Memo A).
7. **Anchor nuisance priors.** Explicit student-t(3, 0, 10) as the paper states (Memos A, B) or the pinned defaults with scale 2.5 (Memo C). Provisional: explicit student-t(3, 0, 10).
8. **Bridge-sampling route and stability gate.** Warp-3 with five repetitions (Memo A), normal method with ten repetitions and the median (Memo B), or two independent fit pairs agreeing within 0.2 log units (Memo C).
9. **Standing and deciding rule of SL-5:** see SL-5.
10. **Rule for the positive C3 parts in SL-1 and SL-5.** The rubric's directional rule with a descriptive half-anchor benchmark (Memos A, B) or BF10 ≥ 3 with a positive interval (Memo C).
11. **Interval type.** The equal-tailed interval the code prints (Memo B primary) or the HDI the paper names (Memos A, C).
12. **Per-study sampler settings.** `adapt_delta` .99 throughout (Memo A) or the default per study and .99 pooled (Memos B, C); the anchor follows the scripts.

## 6. Facts the plan verifies before relying on them

- Study 4 Z columns: mechanism, affected columns and the standardisation frame used in the other studies (schema).
- The random-slope equations on pp. 75–76 (SL-5 standing).
- The AIM recode lines and arm codes in the Study 6, Study 6 supplemental and Study 6p scripts (SL-8).
- Whether any `Race != 8` rows exist in the Study 5 and 6 pair frames (SL-7 race-only cell, and so C4's core coverage).
- How the paper derives and words its ROPEs (pp. 20, 33, 42, 53, 75; Table S3) (SL-3 margin).
- Original seeds, sampler settings and which seeds exceed R's integer range (anchors).
