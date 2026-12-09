# Tier 1 plan: Ballinger & Crocker (2020), JPSP

Study `ballinger-2020-jpsp`, step 2B. Built from the fixed shortlist (`protocol/shortlist.md`), the three memos, the external candidates, the released code (read statically), the schema summary and the paper. Nothing was run on study data. Pages are PDF pages of `intake/paper.pdf`; "Supp." pages are PDF pages of `intake/supplement.pdf`. `protocol/checks.json` carries the same plan in machine form.

Abbreviations: MC multicultural, CB colorblind, AIM all-inclusive multicultural, EMC explicitly exclusive multicultural, BF01 Bayes factor for the null over the alternative model, ROPE region of practical equivalence.

## Decisions to review

1. **Nine checks, one more than the usual eight.** T1-01 to T1-08 are the eight shortlisted checks. T1-09 is adopted from external candidate X-07: the policy contrast on Study 4's identity-concerns scale, which the authors collected and reported only as correlations (fn. 12, p. 43). It is `separate` and cannot change a label.
2. **C3 is split along the two parts the abstract asserts.** C3-A: the MC policy did not lower Whites' perceived inclusion or the valuing of Whites' differences (an absence claim). C3-B: it raised the perceived valuing of group differences and of minorities' differences (a positive claim). A leg carries one rule, and the two parts need different rules.
3. **C4 has no core check and will read `Untested`.** The stated-exclusion refit (T1-07) conditions on post-assignment comprehension checks, which the rubric keeps `changed_estimand`. The only same-estimand alternative, the race-only frame, removes exactly one record of 324 in Study 6 (schema: `Race` takes 7 once), so it fails the flip test as a deciding cell and is reported only. T1-07's result is shown beside C4. Memo A wanted the refit core (section f).
4. **The race-only cells of T1-07 are reported, not core, for C2 as well.** They remove at most 8 of 365 records in Study 5 and 1 of 324 in Study 6. This narrows the shortlist's "may be core".
5. **Corrected Study 4 columns are the basis for T1-02 to T1-05.** The schema already shows the defect (13 "Z" columns with raw range width and unit steps). If T1-01's unit gate confirms it at run time, every later Bayesian check fits on the corrected columns and compares with the original specification on the same corrected data. Delivered-column results are reported beside them.
6. **Study 4 standardisation frame.** Default: all non-missing Study 4 records. It switches to the `Race == 8` frame only if Study 5's delivered Z columns are exactly standardised on that frame and not on all records (rule in T1-01).
7. **Bayes-factor thresholds.** Claimed 10 and moderate 3 for C2, C5, SC1 and SC3, because "strong" is the weakest label the paper attaches to those Bayes factors. Claimed 3 and moderate 3 for the C3-A absence Bayes factors, which the paper calls "moderately favored" at BF01 = 5.00 (p. 49). Memo B's per-cell Jeffreys thresholds cannot be expressed, because a leg has one rule.
8. **Equivalence margin ±.179 (T1-03).** It is the paper's own stated ROPE for the meta-analytic CB/MC contrast (p. 75; Table S3, Supp. p. 6) and lies close to the conventional small effect of 0.20. Memo C holds that a design-power ROPE is no substantive margin (section f). The test is one-sided in the direction the claim denies.
9. **Random policy slope (T1-05) stands as `equally_defensible`, not `correction`.** The paper's equations show study-level random slopes (pp. 75–76) and its prose and code a random intercept only. That is an internal inconsistency, not proof that common-slope pooling is invalid with four to seven studies.
10. **C2 and C3-A cells in T1-02 follow the claim's own "all studies plus meta-analysis" logic** (Memo B), not the pooled model alone (Memo C). One consequence is disclosed in T1-02: the paper's own BF01 for Study 5 Whites valued is 2.53 (Table 5, p. 59), already below the moderate bound.
11. **All claims are `open`.** No dataset is restricted or exempted. The GSS fields the released extract lacks (weights, strata, sampling units, Hispanic origin) are recorded as unresolved threats for C1.
12. **Intervals.** The 95% equal-tailed interval decides, because that is what the scripts compute and print under the label "HDI". The 95% highest-density interval is reported beside it.

## (a) Claims, logic, availability and coverage

| ID | Claim | Logic | Availability |
|---|---|---|---|
| C1 | White GSS respondents became more supportive of preferential hiring of Black people and less likely to expect Whites to be harmed by it, 2008–2018 (Study 1, p. 4, pp. 16–17). | Both unadjusted linear year trends must hold: support positive, perceived harm negative; p < .05 implied. | open |
| C2 | The MC (vs. CB) policy did not increase Whites' anticipated identity threat (Studies 2–6 and meta-analysis; p. 4). | All of Studies 2, 3, 4, 5, 6 and the meta-analysis: the multivariate BF01 across four indicators favours the null model. | open |
| C3-A | The MC policy did not make Whites feel less included in the company's diversity efforts or feel their group differences were valued less (p. 4). | Absence on both measures: Whites included (Studies 4, 5, 6, meta-analysis) and Whites' differences valued (Studies 4, 5, meta-analysis); interval includes zero and BF01 > 1. | open |
| C3-B | The MC policy raised how much the company was seen to value group differences and minorities' differences (p. 4). | Increase on both: group differences valued (Studies 4, 5, meta-analysis) and minorities' differences valued (Study 4, meta-analysis). In Study 5 the minorities-valued interval includes zero and BF01 = 1.72 (Table 5, p. 59), so the abstract's "Studies 4-5" overstates that part. | open |
| C4 | An MC policy that explicitly excludes Whites increased their identity threat relative to the standard MC policy (Study 6; p. 4, p. 73). | Multivariate BF01 well below 1 (printed .01), with lower perceived inclusion of Whites as a precondition. | open |
| C5 | The policy effect on threat is not moderated by ethnic identification, need to belong, political ideology or coworker race (meta-analysis; p. 4, p. 81). | All four moderators: BF01 favours the main-effects model over the interaction model. | open |

Secondary claims used by `separate` legs (documented in `intake/claims.md`):

- **SC1:** explicitly including Whites (AIM) did not lower identity threat relative to MC (p. 80, BF01 = 22.06; Study 5, p. 62).
- **SC3:** status-threat information did not change the policy effect in Study 4 (p. 48, BF01 = 632.34).

**Availability.** The OSF release covers every table and figure the focal claims rest on. `dossier/schema_summary.md` reports no restricted or exempted dataset, and the paper states no exemption. Three gaps limit what can be reconstructed:

- The GSS extract has no survey weight, stratum, primary sampling unit or Hispanic-origin field.
- The pooled workbooks have no key linking a pooled row to the raw export.
- The interim files of the power simulations behind Table S3 are absent.

### Coverage across the three levels

| Level | Tested | Not testable or carried as scope |
|---|---|---|
| 1. Data processing | Scale construction in Study 4 (T1-01); sample eligibility and exclusion order in Studies 5–6 (T1-07); contrast coding of the AIM arm (T1-08); an unreported outcome (T1-09) | GSS weights and Hispanic origin (absent from the extract); item nonresponse in the GSS; ceilings of 42–62% on the valuing items; complete-case loss of Study 6p in the four-indicator pooled model (reported as fitted rows, not changed) |
| 2. Analytical good practice | Prior on the alternative (T1-02); between-study heterogeneity (T1-05); dependence within six survey waves (T1-06); Bayes-factor computation route (Savage–Dickey cross-check in T1-02) | Heteroscedastic and ordinal likelihoods (considered, cut: foreseeable or changed scale) |
| 3. Test and theory | Absence inferred without a margin (T1-03); an all-indicators alternative for a claim about any indicator (T1-04); a directional alternative (reported in T1-02) | Construct fit of the belonging and single-item measures; strength and bundling of the manipulation; one vignette; moderators measured after treatment in Studies 2–6; mechanism in Study 6; generalisation beyond the samples |

### Coverage by claim

| Claim | Core legs | Separate legs | What no check can test (`unresolved_threats`) |
|---|---|---|---|
| C1 | T1-06 | – | Survey design variables and Hispanic origin are absent; item nonresponse; one item per construct |
| C2 | T1-01, T1-02, T1-03, T1-05 | T1-07, T1-09 | Belonging measured as inclusion in the company's definition of diversity in Studies 2–3; manipulation strength and one vignette; sensitivity of anticipated self-reports |
| C3-A | T1-01, T1-02, T1-03, T1-05 | – | Ceilings on single items; whether separate absolute ratings show perceived independence of group gains |
| C3-B | T1-01, T1-05 | – | The contrast compares packages of cues, so the source of the higher valuing ratings is not isolated |
| C4 | none (`Untested`) | T1-07 | Overt comparator; mechanism entangled with explicit devaluation and decision-rule cues; one study |
| C5 | T1-01, T1-02, T1-04 | – | Moderators measured after the manipulation in Studies 2–6; linear interaction only |
| SC1 | – | T1-02, T1-08 | – |
| SC3 | – | T1-04 | – |

## (b) Checks

### Conventions shared by all checks

**Software.** R 4.6.1 with the pinned environment (`env/packages.json`): brms 2.22.0, rstan 2.32.7, StanHeaders 2.39.1.1, bridgesampling 1.2-1, posterior 1.8.1, mvtnorm 1.5-0, ggdist 3.3.3, lme4 2.1-0, pbkrtest 0.5.5, clubSandwich 0.7.1, metafor 5.2-1, emmeans 1.4.8, readxl 1.6.0, haven 2.6.0, dplyr 1.2.1. **No package is added.** HDInterval, bayestestR and lmerTest are not pinned and are not used.

**Anchor.** The original scripts are native R (`original_lang: r`, not translated), so no estimator mapping is needed. Every check refits the original specification in the same code on the same rows and compares with that rerun, never with the printed number. The anchor follows each script line by line, with three declared conventions:

1. `save_pars = save_pars(all = TRUE)` replaces the deprecated `save_all_pars = TRUE`; the behaviour is the same.
2. Nuisance priors are written out as the paper states them (p. 28) and as the release-era brms defaulted: `student_t(3, 0, 10)` on `sigma` and on group-level SDs, `lkj(1)` on residual correlations, with `set_rescor(TRUE)` explicit in multivariate models. The pinned brms would otherwise default to a scale of 2.5.
3. A script seed above R's largest integer (2,147,483,647) cannot be used as written: `set.seed()` rejects it and `as.integer()` turns it into `NA` (verified in the pinned R 4.6.1 by the Step 2C audit). **Every such seed is replaced by 20261209**, in the anchor fit, in any F1 refit of it and in the `set.seed()` call before its bridge sampling. The 250 `brm()` calls in the released scripts each carry a numeric seed, and nine of them exceed the limit. Four belong to models this plan fits:
   - 7225667447: meta-analysis, group differences valued, alternative (lines 494–495). Anchor of T1-01 `meta_gdval`.
   - 7897389996: Study 4, Whites included, alternative (line 493). Anchor of T1-01 `s4_incl`.
   - 3555599386: Study 5, CB/MC threat, alternative (lines 231–232). Anchor of T1-02 `s5_threat` and of T1-07 `s5_cbmc_documented`.
   - 4522233441: Study 5, MC/AIM threat, null (lines 991–992). Anchor and reused null of T1-02 `s5_aim_threat`.

   The other five sit in models no check fits: Study 5 supplemental line 579, meta-analysis line 935, Study 6p line 264, and Study 7 lines 428 and 713. The same replacement applies wherever one of them is fitted.

**Sampler.** 4 chains, 10,000 iterations each with 5,000 warm-up (20,000 retained draws), as scripted. `adapt_delta` is what each script sets: the brms default in the single-study scripts and .99 in the meta-analysis script. Priors on the intercept and on every coefficient are `normal(0, 1)` per response, as scripted, unless a check changes them.

**Contrasts.** As each script codes them: the two arms of a pair at −0.5 and +0.5 (CB −0.5, MC +0.5; MC −0.5 against AIM or EMC +0.5; White coworker −0.5, Black +0.5). Continuous moderators are the delivered z-scores. T1-08 is the only check that changes a contrast.

**Seeds.** Anchor fits use the script's seed for that model, or 20261209 where convention 3 replaces it. A fit that no script contains uses seed `20260000 + 100 × check number + index`, with the index defined in each check. `set.seed()` with the fit's seed precedes each bridge-sampling call.

**Gate G-MCMC**, for every fit that feeds a cell, anchors included: R-hat ≤ 1.01, bulk and tail effective sample size ≥ 400 for every parameter, no divergent transitions.

**Fallback F1**, triggered only by G-MCMC failing on a completed fit: refit the same model with the same seed, `adapt_delta = 0.999`, `max_treedepth = 15`, and 20,000 iterations with 10,000 warm-up. If F1 fails G-MCMC, the cell is `infeasible` (`failed_diagnostics`).

**Bayes factors.** As in the scripts, by bridge sampling: `bridgesampling::bridge_sampler(fit, method = "normal", repetitions = 10)` on each model; log BF10 is the median log marginal likelihood of the alternative minus that of the null. The scripts call `brms::bayes_factor`, which uses the same routine once.

- **Gate G-BRIDGE:** for each model, the range of the ten log marginal likelihoods is ≤ 0.20.
- **Fallback F-BRIDGE**, triggered by G-BRIDGE failing: `method = "warp3"` with ten repetitions on the same draws. If that fails, refit under F1's sampler settings and repeat the normal method. If that fails, the cell is `infeasible` (`failed_diagnostics`).
- A Bayes factor within a factor of 1.25 of a rule threshold is flagged `threshold_adjacent` in the result file. The flag changes no label.

**Estimates and intervals.** The estimate is the posterior mean. The deciding interval is the 95% equal-tailed interval (2.5% and 97.5% quantiles). The 95% highest-density interval (`ggdist::hdi`) is reported beside it.

**Basis.** "Corrected basis" means the Study 4 CSV and the Study 4 sheet of the pooled standardised workbook with the columns that fail T1-01's unit gate re-standardised. If the gate finds no failing column, the corrected basis equals the delivered files. Studies 2, 3, 5, 6, 6p and 7 are never altered.

**Reported with every fit:** rows fitted by study and arm, the full coefficient table, diagnostics, and both interval types.

**Scale of the plan.** About 175 model fits. This count is for scheduling only; no result is dropped or reinterpreted because of elapsed time, and an interrupted fit is resumed or rerun under the same specification.

**Thresholds in Bayes-factor rules.** For a null claim, support is BF01. Support ≥ claimed reads `holds`; ≥ moderate reads `weakened_smaller`; above 1/moderate reads `indeterminate`; otherwise `does_not_hold`.

---

### T1-01. Study 4 dependent measures standardised within study

- **Claims:** C2, C3-A, C3-B, C5. **Origin:** Memo A (Check 2a), Memo B (Check 5), Memo C (Check 2). **Blinding:** `outcome_blind`. **Choice:** B1.
- **Threat (level 1).** The Study 4 "Z" columns are on raw 1–7 units. Table 3 is then not in SD units, the `normal(0, 1)` prior is not on the scale the paper describes, and Study 4 enters each pooled model on a different scale from the other six studies under one slope and one residual SD.
- **Evidence.** In the Study 4 CSV and the Study 4 sheet of the pooled standardised workbook, 13 Z columns keep the raw range width and unit steps (for example `ZWhites_Included` −1.238 to 4.762; `ZBECUT` −1.187 to 4.813), whereas `ZCG`, `ZSI`, `ZAge` and `ZSES` are properly scaled (schema, Study 4 profiles). The minima are consistent with `X − mean/sd`, an operator-precedence slip. Table 3 single-item SEs are .20, .16 and .13 (p. 47) where about .10 is expected at n = 393. The paper says all dependent measures were standardised within study (pp. 27, 74).
- **Sample.** As the anchor: Study 4 `Race == 8` rows (script line `WR4 <- subset(WR4, WR4$Race == 8)`); meta-analytic frames as scripted (`Race == 8`, lines 71 ff.; subsets at lines 591, 647, 703, 1363, 1419).
- **Before.** The original models on the delivered columns: Study 4 threat (`mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ 1` against `~ Diversity.f`, BF at line 277), Whites included (lines 488/493), Whites valued (535/540), minorities valued (588/593); meta-analysis threat (768/774), Whites included (600/606), Whites valued (656/662), minorities valued (712/718), group differences valued (488/494); moderators ethnic identification (1372/1378), need to belong (1428/1434), ideology (1478/1484).
- **After.** The same models, priors, seeds and settings on the corrected basis. The single change is the data transformation below.
  - **Unit gate (deterministic, run first).** For each of `ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r, ZPRS, ZWhites_Included, ZWhites_Valued, ZMinorities_Valued, ZGD_Valued, ZGD_Acknowledged, ZLEI, ZNTB, ZConservatism`, in each of the two files, record n, mean and SD (n − 1 denominator) on the all-record frame and on the `Race == 8` frame. A column **fails** if on both frames |mean| > 0.0001 or |SD − 1| > 0.0001. The gate also records the mapping to the same-named raw-scale column (intercept and slope of Z on raw, by row order in the pooled workbooks and by row in the CSV) to document the mechanism.
  - **Frame rule.** Compute the same statistics for Study 5's delivered `ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r` in the pooled standardised workbook. If all four pass on the `Race == 8` frame and fail on the all-record frame, the Study 4 frame is `Race == 8`. In every other case it is all non-missing Study 4 records.
  - **Correction.** Each failing column is replaced by `(Z − mean) / SD`, with mean and SD taken from that column on the locked frame. Because the delivered column is an exact linear function of the raw score, this equals the z-score of the raw score.
  - Columns that pass are left alone. If no column fails, the check is an identity: each cell reports the anchor on both sides and is flagged `identity`.
- **Contrast.** `Diversity.f` / `DiversityCBMC.f`: CB −0.5, MC +0.5, as scripted.
- **Cells and rules.**

  | Leg | Cells | Rule | Logic |
  |---|---|---|---|
  | C2 | `s4_threat`, `meta_threat` | Bayes factor, null claim, claimed 10, moderate 3 | all |
  | C3-A | `s4_incl`, `s4_wval`, `meta_incl`, `meta_wval` | Bayes factor, null claim, claimed 3, moderate 3 | all |
  | C3-B | `s4_mval`, `meta_mval`, `meta_gdval` | Directional, positive; benchmark half the rerun anchor estimate (descriptive) | all |
  | C5 | `mod_ethid`, `mod_ntb`, `mod_pol` | Bayes factor, null claim, claimed 10, moderate 3 | all |

  - Coworker race uses Studies 2–3 only and is unaffected.
  - For `s4_mval` the anchor estimate and interval are divided by the frame SD of the outcome, so both sides of the cell are in SD units; the raw-unit anchor is stored beside it. The benchmark is descriptive: it supports a sentence about this sample's estimate only.
- **Seeds.** Anchors: script seeds. Corrected fits: index = 2 × (position − 1) + 1 for the null and + 2 for the alternative, with positions in the order `s4_threat, s4_incl, s4_wval, s4_mval, meta_threat, meta_incl, meta_wval, meta_mval, meta_gdval, mod_ethid, mod_ntb, mod_pol` (seeds 20260101 to 20260124).
- **Gates.** Unit gate; G-MCMC; G-BRIDGE. **Fallbacks.** F1; F-BRIDGE.
- **Standing.** `correction`: the paper states within-study standardisation and SD-unit priors, the delivered columns are verifiably on another scale, and no defensible reading makes raw units the intended input. **Estimand relation:** `same_estimand` (same rows, contrast and the scale the paper names). **Role:** core.
- **Reported, not deciding.** Per-indicator estimates and intervals for Tables 3, 9 and 10 on both bases; the unit-gate table.

### T1-02. Prior scale of the alternative in the absence and moderation Bayes factors

- **Claims:** C2, C3-A, C5; SC1 (`separate`). **Origin:** Memo B (Checks 1, 4), Memo C (Check 4), Memo A (Check 1c). **Blinding:** `outcome_blind`. **Choice:** B2.
- **Threat (level 2).** Every alternative model puts `normal(0, 1)` on each tested standardised coefficient. A four-indicator BF01 then carries a four-fold penalty against the alternative and can favour the null while indicators credibly move.
- **Evidence.** Study 4: bias and reduced belonging both .33 with intervals excluding zero, BF01 = 23.36 (p. 47). Meta-analysis: .18 [.07, .29] and .21 [.10, .32], BF01 = 79.27 (p. 77). Ideology × policy on bias .12 [.05, .19], BF01 = 1,872.98 (p. 82). The paper defends its prior with a field benchmark of d = 0.43, SD = 0.30 (p. 28), which implies effects far smaller than a unit-normal prior allows.
- **Sample.** Each model's scripted frame. Study 3 after its scripted quality filter; Studies 5 and 6 on the scripted pair frames, which include all participants (T1-07 challenges this; see shared assumptions).
- **Before.** The original null and alternative models on the corrected basis (for Study 4 and meta-analytic cells these are T1-01's corrected fits; for the others the script's own fits).
- **After.** One change: the prior SD on the tested coefficients goes from 1 to **0.524 = √(0.43² + 0.30²)**.
  - C2, C3-A, SC1: the policy coefficient on each response in the alternative model.
  - C5: the interaction coefficient on each of the four responses; main-effect priors stay `normal(0, 1)`.
  - Null models are reused unchanged, because they contain no tested coefficient.
- **Cells and rules.**

  | Leg | Cells | Rule | Logic |
  |---|---|---|---|
  | C2 | `s2_threat`, `s3_threat`, `s4_threat`, `s5_threat`, `s6_threat`, `meta_threat` | Bayes factor, null claim, claimed 10, moderate 3 | all |
  | C3-A | `s4_incl`, `s4_wval`, `s5_incl`, `s5_wval`, `meta_incl`, `meta_wval` | Bayes factor, null claim, claimed 3, moderate 3 | all |
  | C5 | `mod_ethid`, `mod_ntb`, `mod_pol`, `mod_cow` | Bayes factor, null claim, claimed 10, moderate 3 | all |
  | SC1 (separate) | `s5_aim_threat`, `meta_aim_threat` | Bayes factor, null claim, claimed 10, moderate 3 | all |

  - Model lines: Study 5 threat 225/231, inclusion 711/716, Whites valued 767/772, AIM threat 991/997; Study 6 CB/MC threat 263/269; meta-analytic AIM threat 1264/1270; coworker race 1534/1540; Studies 2 and 3 as their main scripts.
  - The paper's own BF01 for `s5_wval` is 2.53 (p. 59), below the moderate bound, so this cell can read no better than `indeterminate` if the rerun matches the print. The result table shows the anchor beside the alternative for every cell so that a reader can see which cells moved.
- **Seeds.** Index = position in the order `s2_threat, s3_threat, s4_threat, s5_threat, s6_threat, meta_threat, s4_incl, s4_wval, s5_incl, s5_wval, meta_incl, meta_wval, mod_ethid, mod_ntb, mod_pol, mod_cow, s5_aim_threat, meta_aim_threat` (20260201 to 20260218). Stress fits: 20 + position.
- **Gates.** G-MCMC; G-BRIDGE. **Fallbacks.** F1; F-BRIDGE.
- **Standing.** `equally_defensible`: the paper's own cited benchmark supports 0.524, but no consensus makes a unit-normal prior invalid. **Estimand relation:** `same_estimand`. **Role:** core for C2, C3-A, C5; separate for SC1.
- **Reported, not deciding.**
  - A stress prior of 0.25 on main effects and 0.262 on interactions for every cell.
  - A Savage–Dickey cross-check, which shares no approximation with bridge sampling and is the method the paper names (p. 30). Univariate cells: posterior density of the coefficient at zero (kernel estimate) over its prior density. Multivariate cells: a multivariate normal fitted to the joint posterior of the four coefficients (`mvtnorm`), evaluated at zero, over the product of prior densities. A gap above 0.5 log units from the bridge estimate is flagged.
  - A directional alternative for C2 (all four indicators increase), by the encompassing-prior route: BF10 multiplied by the posterior share of draws with all four coefficients positive and divided by the prior share of 1/16. It needs no further prior change.
  - The delivered-column result for Study 4 and meta-analytic cells.

### T1-03. Equivalence test of the absence claims against the paper's stated margin

- **Claims:** C2, C3-A. **Origin:** Memo B (Check 2), Memo A (Check 1b). **Blinding:** `outcome_blind`. **Choice:** B3.
- **Threat (level 3).** Absence is inferred from an interval that includes zero and from a joint BF01 that overrides credible increases on single indicators. Neither bounds how large an effect the data still allow.
- **Evidence.** "a null effect of diversity policy was among the 95% most credible values ... This allowed us to reject the exclusion hypothesis" (p. 30). The paper states that rejecting the nonzero-sum hypothesis requires the interval to "fall outside the ROPE" (p. 20) and gives a ROPE of [−.179, .179] for the meta-analysis (p. 75; Table S3, Supp. p. 6), then never applies it to the results. The meta-analytic bias and belonging effects are described as credible (p. 78).
- **Sample and estimator.** No refit. The posterior draws of the policy coefficient come from the original alternative models of the meta-analysis on the corrected basis (T1-01's fits): the four-indicator threat model (line 774), Whites included (606) and Whites valued (662).
- **Before.** The paper's reading of each interval: absence if it includes zero.
- **After.** One change, the decision rule: equivalence against the fixed margin **δ = .179**.
  - **Orientation.** Positive means the direction the claim denies: more threat (C2), less inclusion and less valuing (C3-A, sign reversed).
  - **One-sided test through the engine's rule.** The cell reports the posterior mean and the 95% equal-tailed interval of the oriented coefficient with both ends floored at −δ, that is `[max(lo, −δ), max(hi, −δ)]`, at `ci_level` 95. The engine's rule then reads `holds` when the upper end is at most δ, `does_not_hold` when the interval lies above zero and the estimate is at least δ, `weakened_uncertain` when the interval lies above zero and the estimate is below δ, and `indeterminate` otherwise. The unfloored interval is stored beside it.
- **Cells and rules.**

  | Leg | Cells | Rule | Logic |
  |---|---|---|---|
  | C2 | `meta_bias`, `meta_belong`, `meta_negaff`, `meta_perf` | Equivalence, margin .179 (paper), interval level 95 | all |
  | C3-A | `meta_incl`, `meta_wval` | Equivalence, margin .179 (paper), interval level 95 | all |

- **Margin source.** The paper's own ROPE for the meta-analytic CB/MC contrast. It was derived for the threat comparison at n = 1,417 and is applied unchanged to the two C3-A cells (N = 960 and 802). It is close to the conventional small standardised effect of 0.20. The authors note that it ignores the random effect of study (fn. 18, p. 75).
- **Gates.** G-MCMC on the source fits. G-BRIDGE does not apply, because no cell uses a marginal likelihood.
- **Fallbacks.** **F1**, inherited from the T1-01 source fits. A cell takes its draws from the primary source fit when that fit passes G-MCMC (route `primary`), whatever T1-01's bridge-sampling gate then does. If the primary source fit fails G-MCMC, the cell takes its draws from T1-01's F1 refit of the same model (same seed, `adapt_delta = 0.999`, `max_treedepth = 15`, 20,000 iterations with 10,000 warm-up) and applies the same floored rule (route `F1`). If the F1 refit fails G-MCMC, the cell is `infeasible` (`failed_diagnostics`). The four C2 cells share one source fit and so share one route.
- **Standing.** `equally_defensible`: a fixed-margin test is a standard reading of an absence claim, and the margin is the paper's; whether a design-power ROPE is a substantive margin is contested. **Estimand relation:** `same_estimand` (same model, coefficient and scale). **Role:** core.
- **Reported, not deciding.** The same cells at ±0.20 and ±0.10; each study's indicators against that study's own Table S3 margin; the delivered-column result; by-arm shares at the scale maximum for Whites included, Whites valued and minorities valued in Studies 4 and 5.
- **Shared assumption.** The test keeps the common policy slope that T1-05 challenges; its result is conditional on that pooling.

### T1-04. Single-indicator alternative for the moderation Bayes factors

- **Claims:** C5; SC3 (`separate`). **Origin:** Memo C (Check 5); external candidate X-03 for the reported diagnostic. **Blinding:** `outcome_blind`. **Choice:** B4.
- **Threat (level 3).** C5 denies moderation on any indicator. Each original alternative frees the interaction on all four indicators at once, so moderation confined to one indicator is penalised as if it had to appear on four.
- **Evidence.** The ideology interaction on bias expectations excludes zero (.12 [.05, .19]) beside a joint BF01 of 1,872.98 (Table 10, p. 82). The paper treats the four indicators as distinct responses (pp. 22–24).
- **Sample.** As scripted on the corrected basis: ethnic identification on `Study != "6p"` (line 1363), need to belong without Studies 3 and 6p (1419), ideology on `WR_CBMC`, coworker race on Studies 2–3 (1525). SC3: Study 4, `Race == 8`.
- **Before.** Null `mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f + M + (1|Study)` against the alternative with `DiversityCBMC.f * M` on all four responses (lines 1372/1378, 1428/1434, 1478/1484, 1534/1540). SC3: `~ Diversity.f + StatusThreat.f` against `~ Diversity.f * StatusThreat.f` (Study 4 lines 438/444).
- **After.** One change, the alternative hypothesis: an equal-weight mixture (1/4 each) of four alternatives. Alternative j adds the interaction on indicator j only, written as four `bf()` formulas joined with `set_rescor(TRUE)`; all priors as the anchor, including `normal(0, 1)` on the single interaction. The null is reused. **BF10(mixture) = mean over j of BF10_j**, on identical rows.
- **Cells and rules.**

  | Leg | Cells | Rule | Logic |
  |---|---|---|---|
  | C5 | `mod_ethid`, `mod_ntb`, `mod_pol`, `mod_cow` | Bayes factor, null claim, claimed 10, moderate 3 | all |
  | SC3 (separate) | `s4_status` | Bayes factor, null claim, claimed 10, moderate 3 | all |

- **Seeds.** Index = 4 × (position − 1) + j, positions `mod_ethid, mod_ntb, mod_pol, mod_cow, s4_status`, j = 1 bias, 2 belonging, 3 negative affect, 4 performance (20260401 to 20260420). The Study 4 status-threat null and four-indicator alternative on the corrected basis use indices 21 and 22.
- **Gates.** G-MCMC; G-BRIDGE on the null and on each of the four alternatives. **Fallbacks.** F1; F-BRIDGE.
- **Standing.** `equally_defensible`: the claim's wording supports an any-indicator alternative, and the joint alternative is also a legitimate reading. Weights are fixed in advance, so no indicator is picked after the fact. **Estimand relation:** `same_estimand`. **Role:** core for C5; separate for SC3.
- **Shared assumption.** Keeps the `normal(0, 1)` interaction prior that T1-02 changes; the two checks address different assumptions (which indicators move, and how far).
- **Reported, not deciding.**
  - Each BF10_j and the interaction estimates with intervals.
  - **Timing diagnostic (answers X-03).** For each study and each of `ZLEI`, `ZNTB`, `ZConservatism`: the MC-minus-CB difference in the moderator with its 95% interval, which shows whether assignment shifted a score measured after it. For Study 7, from its own file, the same difference within `Counterbalance == 2` (measured after) and the difference in moderator means between `Counterbalance` 1 and 2. If the Study 7 file lacks the moderator composites, that part is recorded as unavailable.

### T1-05. Random policy slope across studies in the meta-analysis

- **Claims:** C2, C3-A, C3-B. **Origin:** Memo A (Check 3); external candidate X-04. **Blinding:** `outcome_blind`. **Choice:** B5.
- **Threat (level 2).** The pooled models fit `(1|Study)` only. With outcomes standardised within study the intercept variance is near zero, so the policy effect is pooled as if identical across studies and its interval is too narrow for a claim that generalises across them.
- **Evidence.** The level-two equations give the policy slope a study-level deviation (β1j = γ10 + u1j, pp. 75–76), while the prose says "A random intercept accounted for the random effect of study at level two" (p. 76) and the code fits `(1|Study)` (lines 768, 774). Study-level effects differ in sign and size, for example Whites included −.40 [−.70, −.09] in Study 7 (Table S56, Supp. p. 61) against +.10 in Study 5 (p. 59).
- **Sample.** As scripted on the corrected basis: threat on `WR_CBMC`; Whites included on Studies 4, 5, 6, 6p, 7 (line 591); Whites valued and minorities valued on Studies 4, 5, 6p, 7 (647, 703); group differences valued on all seven.
- **Before.** `y ~ 1 + (1|Study)` against `y ~ DiversityCBMC.f + (1|Study)`.
- **After.** `y ~ 1 + (1 + DiversityCBMC.f | Study)` against `y ~ DiversityCBMC.f + (1 + DiversityCBMC.f | Study)`, so both models allow study-varying effects and the Bayes factor tests the mean effect. Inseparable companion changes, which a random slope cannot be fitted without: `normal(0, 0.5)` (half-normal through the lower bound) on the SD of the slope, and `lkj(2)` on the intercept–slope correlation. All other priors and settings as the anchor (`adapt_delta = 0.99`).
- **Cells and rules.**

  | Leg | Cells | Rule | Logic |
  |---|---|---|---|
  | C2 | `meta_threat_rs` | Bayes factor, null claim, claimed 10, moderate 3 | all |
  | C3-A | `meta_incl_rs`, `meta_wval_rs` | Bayes factor, null claim, claimed 3, moderate 3 | all |
  | C3-B | `meta_mval_rs`, `meta_gdval_rs` | Directional, positive; benchmark half the rerun anchor estimate (descriptive) | all |

- **Seeds.** Index = 2 × (position − 1) + 1 for the null and + 2 for the alternative, positions `meta_threat_rs, meta_incl_rs, meta_wval_rs, meta_mval_rs, meta_gdval_rs` (20260501 to 20260510).
- **Gates.** G-MCMC; G-BRIDGE. **Fallbacks.** F1; F-BRIDGE. **F2**, for the two C3-B cells only, if F1 fails G-MCMC: the two-stage estimate below with its Knapp–Hartung interval. The Bayes-factor cells have no further fallback and become `infeasible`.
- **Cross-check (shares neither MCMC nor the pooled likelihood).** Per study, ordinary least squares of the within-study z-scored outcome on `DiversityCBMC.f`; the coefficients and standard errors are pooled with `metafor::rma(method = "REML", test = "knha")`. Reported: the pooled estimate, its interval, τ and the per-study table.
- **Standing.** `equally_defensible`: the paper's equations and prose conflict, a common slope is a legitimate summary of these experiments if stated as the target, and four to seven studies identify the slope variance weakly. **Estimand relation:** `same_estimand` (the mean policy effect across studies on the same scale). **Role:** core.
- **Reported, not deciding.** Slope SDs with intervals; the fixed policy coefficients against ±.179; the result on delivered columns for the threat model.

### T1-06. Study 1 trends with wave-level variance

- **Claims:** C1. **Origin:** Memo B (Check 3); external candidate X-06 for the reported wave means. **Blinding:** `outcome_blind`. **Choice:** B6.
- **Threat (level 2).** Respondent-level least squares treats the six biennial waves as if wave means departed from the trend by sampling error alone. Inference on a secular trend across six waves has about four degrees of freedom.
- **Evidence.** `lm(AA_Attitudes_z ~ Year_c)` and `lm(AA_WhitesHurt_z ~ Year_c)` in the Study 1 script; the year intraclass correlations are computed with `lmer(... ~ (1|Year_c))` and not used. Printed trends .026 (SE .004) and −.013 (SE .004) (p. 16). The support trend is "qualified by a significant quadratic effect of time" (p. 16), and Memo A reads Figure 1a (p. 17) as flat to 2012 and rising after 2014.
- **Sample.** As scripted: `Year >= 2008 & Race == "White"`, "Don't know", "No answer" and "Not applicable" set to missing, outcomes z-scored on that sample, `Year_c = Year − 2008`.
- **Before.** `lm(y ~ Year_c)`, model-based standard errors, 95% confidence interval.
- **After.** One change: `lme4::lmer(y ~ Year_c + (1 | factor(Year)), REML = TRUE)`, with the year coefficient tested and its 95% interval formed with Kenward–Roger standard errors and degrees of freedom (`pbkrtest`).
- **Cells and rules.**

  | Leg | Cells | Rule | Logic |
  |---|---|---|---|
  | C1 | `support_linear`, `harm_linear` | Directional, positive; benchmark half the rerun anchor estimate (descriptive) | all |

  - A rule has one direction, so `harm_linear` reports the year coefficient multiplied by −1 on both sides (a positive value is a decline in perceived harm).
- **Gates.** The mixed model converges without an optimiser warning. A singular fit (wave variance estimated at zero) is a valid result, not a gate failure. **Fallback F1,** triggered by a convergence warning that persists after refitting with `optimizer = "bobyqa"`: unweighted least squares of the six wave means on `Year_c`, interval from t with 4 degrees of freedom.
- **Standing.** `equally_defensible`: wave-level variation is a standard concern with few time points, and respondent-level least squares is also common for repeated cross-sections. **Estimand relation:** `same_estimand`. **Role:** core.
- **Reported, not deciding.**
  - The quadratic and covariate-adjusted models with the same random intercept.
  - Cross-check: least squares with CR2 standard errors clustered by wave and Satterthwaite degrees of freedom (`clubSandwich`).
  - The six wave means with their n, and the 2018-minus-2008 difference in each outcome with a Welch interval. This answers X-06, which reads a ten-year change of about 0.07 SD off Figure 1a against 0.26 implied by the linear coefficient.

### T1-07. Study 5 and 6 models on the documented samples

- **Claims:** C2, C4 (both `separate`). **Origin:** Memo C (Check 1), Memo A (Checks 2b, 2c); external candidate X-02. **Blinding:** `outcome_blind`. **Choice:** B7.
- **Threat (level 1).** The Bayesian models run on arm-pair frames created before the race and data-quality filters. The analyses printed for N = 327 and N = 277 are therefore all-participant analyses, and the supplement's "all participants" tables repeat them.
- **Evidence.** Pair frames at Study 5 lines 47–48 and Study 6 lines 51–54; `Race == 8` at lines 71 and 82; `Master_Outlier == 0` at lines 92 and 103; models on the unfiltered pair frames (Study 5 lines 225/231; Study 6 lines 263/269 and 427/433). Sheets hold 365 and 324 rows against stated samples of 327 and 277 (pp. 56, 68). Study 6's printed pair sizes 159, 167 and 160 (p. 67; Supp. p. 100) cannot all be subsets of 277 (X-02).
- **Sample.** Before: the scripted pair frames (all participants in the two arms). After: rows with `Race == 8` and `Master_Outlier == 0`, filtered first, then the same pair frames and recodes.
- **Before.** The anchor models: Study 5 CB/MC threat (225/231), Study 6 CB/MC threat (263/269), Study 6 MC/EMC threat (427/433).
- **After.** One change, the order of filtering and pair construction. The released Z scores, priors, seeds and settings are kept. Rows per arm are tabulated at three stages (all records, race filter, both filters) and compared with the printed 327, 277, 183, 159, 167 and 160; a mismatch is reported, not repaired.
- **Cells and rules.**

  | Leg | Cells | Rule | Logic |
  |---|---|---|---|
  | C2 (separate) | `s5_cbmc_documented`, `s6_cbmc_documented` | Bayes factor, null claim, claimed 10, moderate 3 | all |
  | C4 (separate) | `s6_mcemc_documented` | Bayes factor, alternative claim, claimed 10, moderate 3 | all |

- **Seeds.** Documented-sample fits: index = 2 × (position − 1) + 1 for the null and + 2 for the alternative, positions `s5_cbmc, s6_cbmc, s6_mcemc` (20260701 to 20260706). Race-only fits: 10 + the same index.
- **Gates.** Count table completed before any fit; G-MCMC; G-BRIDGE. **Fallbacks.** F1; F-BRIDGE.
- **Standing.** `correction` for provenance: the code verifiably fits a different sample from the one the paper describes. **Estimand relation:** `changed_estimand`, because the quality filter conditions on comprehension checks answered after assignment (failure of one differed marginally by arm in Study 6, p = .083, p. 68). **Role:** separate; the result is reported beside C2 and C4 and is never called a contradiction.
- **Reported, not deciding.**
  - The race-only frames (same models). They differ from the anchor by at most 8 records in Study 5 and 1 in Study 6, so they cannot carry a label.
  - For C4: the direction and intervals of bias expectations and reduced belonging, and the four-arm inclusion manipulation check as scripted (`aov` with `emmeans` pairwise comparisons) on the documented sample.
- **Shared assumption.** T1-02 keeps the scripted all-participant frames for Studies 5 and 6; its conclusions for those cells are conditional on that sample.

### T1-08. AIM contrast coding in Studies 6 and 6p

- **Claims:** SC1 (`separate`). **Origin:** Memo A (scan item 3, Check 2d). **Blinding:** `outcome_blind`. **Choice:** B8.
- **Threat (level 1).** The AIM-versus-MC recode sets level 2 to −0.5 and level 4 to +0.5, but AIM is level 3 in Study 6 and stays at 3. The contrast is 3.5 units wide, which shrinks the coefficient and its SE by 3.5 and widens the effective prior, inflating BF01.
- **Evidence.** Study 6 script lines 63–65; the same lines in the Study 6 supplemental script (about 78–80 and 100–102) and the Study 6p script (63–65). Table S38 prints SEs of .04 where about .14 is expected (Supp. p. 43); BF01 = 711.02 (Study 6) and 1,121.39 (Study 6p, Table S50, Supp. p. 55). The pooled meta-analytic AIM model codes by label and is unaffected.
- **Sample.** Each script's own frame: Study 6 supplemental "Exclusions" frame (`Master_Outlier == 0`, no race filter; models 221/227) and all-participant frame (474/480); Study 6p (315/321, three indicators, as scripted; the performance column is empty in Study 6p).
- **Before.** The scripted models with the scripted coding.
- **After.** One change: MC = −0.5 and AIM = +0.5. Null models do not contain the contrast and are reused.
- **Cells and rules.**

  | Leg | Cells | Rule | Logic |
  |---|---|---|---|
  | SC1 (separate) | `s6_exclusions_aim`, `s6_all_aim`, `s6p_aim` | Bayes factor, null claim, claimed 10, moderate 3 | all |

- **Seeds.** Recoded threat alternatives: index = position in `s6_exclusions_aim, s6_all_aim, s6p_aim` (20260801 to 20260803). Recoded inclusion alternatives: 10 + position.
- **Gates.** Coding gate: on each anchor frame the contrast takes values other than {−0.5, +0.5}; a frame where it already takes exactly those values is reported as an identity. G-MCMC; G-BRIDGE. **Fallbacks.** F1; F-BRIDGE.
- **Standing.** `correction`: a verifiable coding error. **Estimand relation:** `same_estimand`. **Role:** separate, because SC1 is a secondary claim. The main text rests SC1 on Study 5 and the pooled comparison, which T1-02 covers.
- **Reported, not deciding.** The AIM-versus-MC inclusion models with the corrected coding (Study 6 supplemental lines 165/170 and 418/423; Study 6p 428/433).

### T1-09. Policy contrast on Study 4's identity-concerns scale

- **Claims:** C2 (`separate`). **Origin:** external candidate X-07. **Blinding:** `outcome_blind` (the candidate is audited as outcome-blind). **Choice:** B10.
- **Threat (level 3, with a level 1 reporting choice).** Study 4 collected a three-item scale of concern about being judged on the basis of race, the measure closest to the definition of identity threat the paper gives (p. 7). The paper reports only its correlations with the four indicators (fn. 12, p. 43; r = .82 with bias expectations), not the policy contrast.
- **Evidence.** `Concerns_1` to `Concerns_3` (1–7) are in the Study 4 CSV (schema, Study 4 profile). The Study 4 script correlates the composite (lines 642–648) and fits no model to it.
- **Sample.** Study 4, `Race == 8`, rows with all three items.
- **Before (anchor).** The paper's univariate template applied to the indicator the footnote pairs with this scale: `ZBECUT ~ 1` against `ZBECUT ~ Diversity.f` on the corrected basis, priors `normal(0, 1)` on intercept and coefficient, `student_t(3, 0, 10)` on sigma.
- **After.** The same template with the outcome replaced by the mean of the three items, z-scored on T1-01's locked Study 4 frame.
- **Cells and rules.**

  | Leg | Cells | Rule | Logic |
  |---|---|---|---|
  | C2 (separate) | `s4_identity_concerns` | Bayes factor, null claim, claimed 3, moderate 3 | all |

- **Seeds.** Identity concerns null 20260901, alternative 20260902; bias expectations null 20260903, alternative 20260904.
- **Gates.** The three items are present with the documented 1–7 range; G-MCMC; G-BRIDGE. **Fallbacks.** F1; F-BRIDGE.
- **Standing.** `equally_defensible`: reporting the contrast is as defensible as the four-indicator set the authors chose. **Estimand relation:** `changed_estimand` (a different outcome, deposited but not analysed as an outcome). **Role:** separate, as the rubric requires for data the paper did not analyse.
- **Reported, not deciding.** The estimate with both intervals; the same contrast with the 0.524 prior; the interval against Study 4's own margin of ±.161 (Table S3).

## (c) How labels aggregate

`scripts/claim_rules.py` applies the locked rules. Each cell compares the alternative with the rerun anchor. A leg takes the weakest cell label its `cell_logic` still needs; every leg here uses `all`. A claim's label then comes from its core legs only:

1. No tested core leg: **Untested** (C4).
2. A `correction` leg that does not hold: **Not supported**.
3. An `equally_defensible` leg that does not hold: **Fragile**.
4. A `correction` leg that is indeterminate, or every core leg indeterminate: **Indeterminate**.
5. Any core leg short of `holds`, or any unresolved threat: **Qualified**.
6. Otherwise: **Robust**.

Consequences specific to this plan:

- Every focal claim lists at least one unresolved threat, so none can read `Robust`.
- An infeasible cell counts as indeterminate. T1-01 is the only core correction, so an infeasible T1-01 leg would make its claim `Indeterminate`.
- `separate` legs (T1-07, T1-08, T1-09, and the SC1 and SC3 legs) appear in the verdict file beside the claims and change no label.
- Directional rules use a descriptive benchmark, half the rerun anchor estimate. They support a statement about this sample's estimate, not about equivalence.
- T1-02, T1-03, T1-04 and T1-05 are four equally defensible core checks on different assumptions (prior scale, absence criterion, which indicators move, common slope). No claim has two equally defensible core legs on one assumption.

## (d) Contested choices (Axis B)

| ID | Original choice | Alternative | Claims | Provisional position | What would change it |
|---|---|---|---|---|---|
| B1 | Study 4 measures entered on raw 1–7 units while described as standardised | Within-study z-scores | C2, C3-A, C3-B, C5 | Error | The unit gate shows the delivered columns already have mean 0 and SD 1 on a candidate frame |
| B2 | `normal(0, 1)` on every tested standardised coefficient | Prior SD 0.524 from the paper's cited field benchmark | C2, C3-A, C5, SC1 | Equally defensible | Inferior if a cited consensus source rules out a unit-normal prior for standardised mean differences in tests of absence; Original preferred if a preregistration fixed it |
| B3 | Absence read from intervals including zero and a joint BF01, with the stated ROPE unused | One-sided equivalence against the stated ROPE | C2, C3-A | Equally defensible | Original preferred if the ROPE is shown to be only a design-power quantity with no substantive reading; Inferior if the authors committed to the ROPE as their decision rule |
| B4 | Moderation alternative frees the interaction on all four indicators | Equal-weight mixture of single-indicator alternatives | C5, SC3 | Equally defensible | Original preferred if the theory under test predicts moderation on all indicators together |
| B5 | Common policy slope across studies (random intercept only) | Random policy slope | C2, C3-A, C3-B | Equally defensible | Error if the authors confirm that the equations on pp. 75–76 describe the intended model; Original preferred if the target is stated as the average effect in these seven experiments only |
| B6 | Respondent-level least squares across six waves | Random wave intercept with Kenward–Roger inference | C1 | Equally defensible | Inferior if wave-level variance is clearly above zero; Original preferred if it is estimated at zero for both outcomes |
| B7 | Pair frames built before the race and quality filters, so models run on all participants | Filter first, as the text describes | C2, C4 | Error (code against text); the filtered sample is a changed estimand | The count table shows the fitted rows already equal the documented samples |
| B8 | AIM arm left at 3 in the AIM-versus-MC contrast (Studies 6, 6p) | MC −0.5, AIM +0.5 | SC1 | Error | The coding gate shows the contrast already takes −0.5 and +0.5 |
| B9 | Bayes factors by bridge sampling while the Methods name the Savage–Dickey ratio (p. 30) | Savage–Dickey density ratio | C2, C3-A, C4, C5 | Equally defensible | Inferior if the two routes disagree by more than 0.5 log units on a deciding cell |
| B10 | Identity-concerns scale reported as correlations only | Report its policy contrast | C2 | Equally defensible | Original preferred if the scale was registered as a validation measure only |
| B11 | Equal-tailed intervals printed as "HDI" | Highest-density intervals | C2, C3-A, C3-B, C4, C5 | Equally defensible | Inferior if the two interval types disagree about zero on a reported effect |
| B12 | One of two party-by-time interaction terms reported for Study 1 (p = .068, p. 16) | Joint test of both terms | C1 | Inferior | Equally defensible if the unreported term is shown in the supplement |

B9, B11 and B12 have no check of their own. B9 is covered by the cross-check in T1-02, B11 by reporting both intervals everywhere, and B12 is recorded for the reproduction audit.

## (e) Considered, not run

**From the memos (shortlist sections 2 and 4).**

- **Memo A Check 1, directional calibrated two-indicator Bayes factor as a unit.** Five changes at once, and its indicator pair is the two effects the tables already show moving. Its parts are in T1-02 (scale, directional cell), T1-03 (equivalence) and T1-04.
- **Memo A Check 4, ordinal, discrete-wave and HC3 models for Study 1.** A bundle; an ordinal model will not change the sign of a mean trend on a 3- or 4-point item, and HC3 in a large unclustered sample is on the rubric's theatre list. T1-06 tests the six-wave concern directly.
- **Memo A Check 5, heteroscedastic, full-factorial and ordinal models.** Foreseeable in near-balanced randomised arms; the ordinal models change the scale.
- **Memo C Check 3, GSS nonresponse bounds.** A stress test that fails the flip test: the bound crosses zero only if every early nonrespondent sits at one extreme and every late one at the other.
- **`Master_Outlier` filter inside the meta-analysis.** The printed pooled Ns show the meta-analysis as an all-participant analysis, so there is no mismatch with the text, and the filter is post-assignment.
- **Random interaction slopes for C5.** Three slope variances from six or seven studies, two for coworker race.
- **Equivalence margin for the interactions.** No memo or source gives a margin for an interaction, so C5's absence is tested by Bayes factor only.
- **Joint and party-stratified tests for SC4; the unreported `natracey` item.** No margin can be defended for SC4, and no claim attaches to `natracey`.
- **Subgroup meta-regressions by belonging measure and sample type.** Two studies against five; diagnostic at most.

**Variants folded into a check as reported cells.**

- Race-only frames as a deciding cell (T1-07): at most 8 and 1 records differ from the anchor.
- Margins of ±0.20 and ±0.10, per-study margins (T1-03).
- Half-scale prior and directional alternative (T1-02).
- Two-stage random-effects pooling as the deciding estimate (T1-05): it yields no Bayes factor, so it is the cross-check and the fallback for the directional cells.
- Per-cell Jeffreys thresholds (Memo B): a leg has one rule.

**External candidates.** All ten are audited as outcome-blind.

| ID | Answer | What became of it |
|---|---|---|
| X-01 Generalisation from vignettes to workplace threat and backlash | Limit the data cannot test | Carried in C2's unresolved threats (one vignette, anticipated self-reports). The authors state the sample and operationalisation limits (pp. 88–89). |
| X-02 Study 6 pair counts cannot be subsets of 277 | Already covered by a memo | T1-07 (Memo C Check 1). The code confirms the mechanism: pair frames are built before the filters. X-02 is listed in T1-07's origin, and its count table reconciles 159, 167 and 160 with 324 and 277. |
| X-03 Moderators measured after treatment | Partly a limit, partly adopted as a reported diagnostic | Untestable for Studies 2–6, so it is an unresolved threat for C5 (memos' scan items). The testable part, whether assignment shifted the moderator scores and Study 7's counterbalanced order (`Counterbalance` in the Study 7 dictionary), is reported in T1-04. It is `diagnostic` and decides nothing. |
| X-04 Random slopes in the equations, random intercept in the prose | Already covered by a memo | T1-05 (Memo A Check 3). Verified on pp. 75–76. Listed in T1-05's origin. |
| X-05 Study 1 items do not measure nonzero-sum construal | Limit the data cannot test | C1's text is stated in terms of the two survey items, and the construct limit is an unresolved threat for C1. |
| X-06 Figure 1a against the reported coefficient | Already covered, as reported cells | T1-06 reports the six wave means and the 2018-minus-2008 difference; the reproduction step redraws Figure 1a. No separate check: a figure-to-text mismatch is a reproduction matter, and the flat-then-rising shape is what T1-06 tests. |
| X-07 Headline against indicator-level increases; unreported identity-concerns contrast | Adopted in part | The indicator-level argument is already covered by T1-03 and T1-04. The identity-concerns contrast is adopted as **T1-09**, `equally_defensible`, `changed_estimand`, `separate`: the items exist in the Study 4 CSV, the result could move a sceptic, and the authors chose not to report it. |
| X-08 Manipulations are packages of cues | Limit the data cannot test | Unresolved threat for C2 and C3-B. No released arm separates the cues. |
| X-09 Separate ratings do not show perceived independence | Limit the data cannot test | Unresolved threat for C3-A. It concerns what the ratings can mean (and SC2's correlations), not a model choice. |
| X-10 Study 6 mechanism entangled with devaluation cues | Limit the data cannot test | Unresolved threat for C4. |

## (f) Dissent

| Point | Who | Resolution |
|---|---|---|
| The documented-sample refit of Studies 5 and 6 should be a core `same_estimand` correction, because it restores the sample the paper describes. | Memo A | Not adopted. The quality filter conditions on post-assignment checks, which the rubric keeps out of core. Reported beside C2 and C4; C4 reads `Untested`. |
| The race-only cell could give C4 and C2 a core leg. | Shortlist (provisional) | Not adopted. One record differs in Study 6 and at most eight in Study 5, so the cell cannot inform a label. |
| The random policy slope is a `correction`, because the Methods equations specify it. | Memo A | `equally_defensible`. The paper contradicts itself, and nothing shows common-slope pooling to be invalid for this target. |
| No design-power ROPE is a substantive margin, so no equivalence test should run. | Memo C | T1-03 runs with the paper's ±.179 as an equally defensible core leg, because the paper itself states the ROPE as the region practically equivalent to zero. The objection is recorded in B3, and ±0.20 and ±0.10 are reported. |
| The margin should be the external ±0.20. | Memo A | Reported cell. The paper's own margin is fixed and close to it. |
| Later checks should decide on the delivered Study 4 columns. | Memos B, C | Corrected columns decide once the unit gate confirms the defect; delivered-column results are reported. A check that isolates one change should not also inherit a known scaling error. |
| Jeffreys thresholds per printed label (3.16, 10, 31.6, 100). | Memo B | Rubric defaults of 10 and 3 for "strong" claims, 3 and 3 for "moderately favored" ones. One rule per leg; half-decade thresholds would not change which cells are near a boundary, and those are flagged. |
| The C2 leg of the prior check should rest on the pooled model alone. | Memo C | All six cells, as the claim's own logic requires. Per-cell results are shown, so the pooled cell can be read alone. |
| The Study 4 frame should be `Race == 8`. | Memo A | All non-missing records unless Study 5's delivered columns identify the race frame (rule in T1-01). |
| Anchor nuisance priors should be the pinned defaults (scale 2.5). | Memo C | Explicit `student_t(3, 0, 10)`, which the paper states and the release-era software used. |
| `adapt_delta = .99` in every model. | Memo A | As each script sets it; F1 raises it only when the convergence gate fails. |
| Highest-density intervals should decide. | Memos A, C | Equal-tailed intervals decide because the code computes them; both are reported. |
| The positive C3 parts should need BF10 ≥ 3 with a positive interval. | Memo C | Directional rule with a descriptive half-anchor benchmark. The Bayes factors for these cells are reported. |
| Bridge sampling by warp-3 with five repetitions, or two independent fit pairs. | Memos A, C | The anchor's normal method with ten repetitions and a 0.20 log-unit gate; warp-3 is the locked fallback, and the Savage–Dickey ratio is an independent cross-check. |
| The mechanism of the Study 4 defect is centring without scaling. | Memo B | Left to the unit gate, which records the mapping. The correction is the same either way. |
