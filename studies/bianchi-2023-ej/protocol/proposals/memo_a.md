# Step 2A proposal memo: Bianchi, Giorcelli & Martino (2023)

Sources read: `PACKET.json` and every file it lists (claims, targets, prior knowledge, paper, codebook, schema summary, static code, environment, rubrics). Nothing was run on study data. Page numbers are PDF pages; journal page = PDF page + 1737. Code lines refer to `dossier/code_static/`.

Main points:

- **Five checks are proposed (P1–P5).** Four test how the original models were fitted and how their uncertainty was assessed (P1, P2, P4, P5). One tests a data-processing defect (P3).
- **The largest threats with testable consequences are these:**
  - Standard errors ignore that treatment is assigned jointly to all neighbours of a seed municipality (P1).
  - Two of the six nursery-provision results already lose significance under the authors' own province-year fixed effects (P4).
  - The cross-sectional provision regressions control for contemporaneous population and area. These are post-treatment variables and contain impossible values (P3).
  - The young-parent heterogeneity behind "up to 20%" rests on comparing which subgroup estimates are significant, not on a test of their difference (P5).
- **A high-consequence threat outside the five checks** is that the nursery-enrolment difference-in-differences has only one pre-reform wave (scan item 12). It is recommended for promotion as a separate check.

---

## Part 1. Three-level threat scan (before narrowing)

### Level 1: data processing

1. **C1 provision rows (Table 5 panel C): the control variables are corrupt and measured after treatment.**
   - *Code:* the post-only regressions control linearly for `popolazione_residente` and `superficie_ha` (`table_5.do`, panel C loop).
   - *Corrupt values:* in `balance_sheets`, both variables share an impossible maximum of 3.120701e+09. Zero population appears in 0.06% of rows and zero area in 0.12%. Both are 39% missing, so they exist only for 1998–2010 (schema).
   - *Post-treatment:* both are measured after the 1993 reform, and Table 5 panel B shows that treatment raised foreign residents (+49.6).
   - Proposed as **P3**.
2. **C1 enrolment rows: some constructed shares are impossible.**
   - `share_iscritti_2` (the share of under-3s enrolled in nursery) reaches 400.
   - `tra_4_5_cap` and `tra_4_9_cap` go negative (minimum −3.03).
   - `iscritti_nido_2` is a non-integer "count" (maximum 25,298.72), so it is derived rather than a raw count (schema, `census_asc`).
   - Impossible shares above 100% can lever the share-below-3 row, which has t ≈ 2.3 (`t5_sharebelow3nursery_ry`).
   - A trimming diagnostic is testable. It is not proposed because it touches only one secondary row.
3. **C2 counts in levels: a few large municipalities may drive the effect.**
   - `attivi_f` has skew 50 and a maximum of 557,523. Capitals are dropped, but large non-capitals remain.
   - The effects of 15 and 23 women could be driven by a handful of large municipalities. The percentages divide by the pooled mean.
   - A leave-out-largest diagnostic is possible. P2 addresses the scale issue.
4. **C2 "up to 20%": the denominator and the moderator coding are questionable.**
   - The percentages divide the top-quartile effect by the pooled mean: 58/0.129 ≈ 450, close to the Table 3 mean of 448.6. The top-quartile subgroup mean is not used.
   - When the moderator `giovani_con_figli` is missing in 1991, the municipality is coded as "not top group" (`figure_a4.do` lines 14–35, `!=.` condition).
   - Reported inside **P5**.
5. **All claims: the treated and control assignment cannot be rebuilt from the release.**
   - Each municipality carries a single pair code, `pro_com_bombed_layer_match` ("city code of adjacent matched targeted city"; codebook), even if it borders several seeds.
   - The released matching file omits municipality IDs, and no mission-level THOR records are included (schema, "Analyses without a released source record").
   - Prior knowledge reports an exploratory failure to recover the exact pairs.
   - Not testable from the release.

### Level 2: analytical good practice

6. **C1 and C2: clustering ignores joint assignment.**
   - Standard errors are clustered by municipality. However, Near targets is assigned jointly to all neighbours of each of the 628 seed municipalities: on average about 4.4 treated neighbours per target and 3.4 control neighbours per matched seed (p. 15).
   - The authors' province-clustered and Conley versions exist only for `attivi_f` (`figure_a17.do` lines 13–50 and 917–950). None covers the nursery rows, employment, or the gender gaps.
   - Proposed as **P1**.
7. **C1 and C2: linear models in levels on skewed counts, read as percentages.**
   - Linear levels models are fitted to skewed counts and then read as percentages ("24%", "3.4%", "5.1%").
   - The IHST row is read as "+0.14 log points" (p. 23) even though `iscritti_nido_2` has about 13% zeros. A log-like transform with zeros does not estimate a percentage effect.
   - Proposed as **P2**.
8. **C1 and C2: the results depend on whether region-year or province-year fixed effects are used.**
   - Footnote 25 (p. 15) says the 110 provinces jointly predict target adjacency, yet the primary model uses region-year fixed effects.
   - Under province-year fixed effects, two nursery-provision rows lose significance (Table 5 col. 4):
     - spending for nursery schools: 0.045 (se 0.065);
     - public nursery schools: 0.005 (0.016).
   - This contradicts the text's statement that results are "robust" to either set of fixed effects.
   - Figure 3 under province-year fixed effects exists only for `attivi_f` (`figure_a17.do` line 155).
   - Proposed as **P4**.
9. **C1: the multiple-testing adjustment is weak but does not matter for the claim.**
   - Table A8 runs Westfall–Young with `bootstrap(200)`, which gives Monte Carlo SE ≈ 0.015 for a p-value near 0.05. It resamples municipalities rather than assignment groups.
   - The panel A province-year command absorbs `pro_com pro_com alt_year rural_year pop_year`, with no year or province-year effects (`table_a8.do`).
   - C1 is a conjunction (all nursery rows must hold), so a multiplicity adjustment cannot weaken it, and the check fails the flip test. The A8 coding error only affects multiplicity statements about the first stage and SC1. Not proposed.
10. **C1 and C2: the decision thresholds differ across outputs.**
    - Figure 3 judges C2 with 90% CIs; Table 5 marks stars down to 10%. A shift in criterion must not be mistaken for a shift in estimate.
    - This is handled by locking the authors' own level per claim (C1 95%, C2 90%) and reporting the other level alongside. It is not a check.

### Level 3: alignment of test and theory

11. **C2: the pre-trend test has little power.**
    - The pre-reform event-study SEs are 17.8, 15.9, 11.1 and 5.4 for 1951–1981 (Table 3). The post-reform effects are 15 and 23.
    - A joint pre-test p of 0.93 therefore rules out little. Its scope is bounded by the linear-trend estimate of 0.06 (se 0.469) per year.
    - A linear-trend-extrapolated event study is possible. It would mostly widen the intervals, so it is not among the five.
12. **C1 enrolment headline: the difference-in-differences has only one pre-reform wave.**
    - The design: enrolment is observed only in 1991, 2001 and 2011 (Table 5 note), so pre-trends cannot be tested.
    - Baseline imbalance: treated municipalities had fewer pupils in 1991 (Table 2: −0.59 (0.41); matched-adjacent −1.04**).
    - The alternative explanation: nursery provision was spreading nationally after the 1971 law, so catch-up or mean reversion could mimic the treatment effect.
    - The remedy is a bracketing check that adds bins of each municipality's 1991 outcome interacted with year.
    - Prior knowledge reports that the nursery effect falls when population × year terms are added. Such a check would therefore be `prior_informed` and, being `equally_defensible`, `separate`.
    - **Recommended for promotion as a separate check;** it is not among the five only because of the cap.
13. **C1 provision rows: no pre-period exists.**
    - The outcomes are post-only cross-sections for 1998–2010. Identification rests on four controls and on 1991 balance in other variables.
    - Pre-reform balance in these outcomes cannot be tested, because balance-sheet service data begin in 1998.
    - Belongs in unresolved threats.
14. **C2 heterogeneity and "up to 20%": the heterogeneity claim is not directly tested.**
    - The authors read subgroup significance as heterogeneity. The figure plots subgroup-specific `lincomest` effects at 90%, and the text says the effect "did not significantly increase … in cities with lower shares" (p. 24).
    - The headline picks the largest of 12 estimates: 3 cutoffs × 2 years × 2 young-parent definitions.
    - The conclusions say "female employment increased by up to 20%" (p. 33), but Figure A4 estimates only labour force (`attivi_f`, `figure_a4.do` line 100).
    - Proposed as **P5**.
15. **C4: the moderators are measured after the reform.**
    - The census version measures them after 1993 (`mean_term_post`, `tot_runoff_post`).
    - The balance-sheet version uses year-varying `term` and `runoff`, sometimes after the reform (`table_a10.do`).
    - If decentralisation changed political competition, the moderation estimates condition on an outcome.
    - The analysis also spans 2 competition measures × 5 outcomes and is labelled "suggestive".
    - A cheap diagnostic (regress the moderators on Near targets) is possible. It is not among the five because C4 prints no targets and is self-described as suggestive.

**Coverage notes:**

- C3 (INPS) is untestable at every level, because the extract is restricted and no synthetic file exists (schema).
- The mechanism behind C2 ("probably through nursery schools") and the exclusion restriction of the Figure A7 IV cannot be tested from the release. The authors themselves note that other services and foreign-resident inflows move with treatment (pp. 3, 25, 29).

---

## Part 2. Proposed checks

### Common anchor (applies to every check)

- **Runtime and translation.** The anchor is a line-by-line translation of the Stata code into R 4.6.1 (`anchor_mode: "translated"`).
  - Packages: `haven` (reading .dta), `data.table`, and `fixest` 0.14.2.
  - Linear fits use `feols`, with these settings chosen to mirror `reghdfe`:
    - singletons are dropped (`fixef.rm = "singleton"`);
    - the small-sample correction is CR1 with G/(G−1) × (N−1)/(N−K);
    - absorbed fixed effects nested within the cluster are excluded from K (`ssc` with `adj = TRUE`, `fixef.K = "nested"`, `cluster.adj = TRUE`);
    - t inference uses G−1 degrees of freedom (`t.df = "min"`).
- **Shared sample rules (unchanged by every check):**
  - drop `capoluogo == 1`;
  - keep `layer1_matched_bomb == 1 | layer1_matched_nobomb == 1`;
  - balance-sheet years are restricted to `year <= 2010`.
- **Treatment variable by output:**
  - Table 5 panels A and B: `layer1_match_post`;
  - Table 5 panel C: `layer1_matched_bomb`;
  - Figure 3: `layer1_matched_bomb_YYYY`, with 1991 omitted.
- **Fixed effects and controls by output:**
  - Panel A: `region_year + pro_com + year + alt_year + rural_year + pop_year`.
  - Panel B: `region_year + pro_com + year`, with no trend terms (this matches the code).
  - Panel C: `region_year + year`, plus controls `popolazione_residente`, `rural`, `superficie_ha`, `litorale`.
  - Figure 3: `region_year + pro_com + alt_year + rural_year + pop_year`.
- **Inference level.** C1 at 95%; C2 at 90%, the authors' Figure 3 criterion. Every cell also reports the other level.
- **Margin δ.** Unless stated otherwise, δ = 0.5 × the rerun anchor estimate, on the scale of the check.
  - Under `rubrics/verdict_calibration.md` this is a descriptive margin: "below half the estimate in this sample". It never supports "no meaningful effect".
  - No informed external smallest effect of interest exists for these outcomes on these scales.
- **Labels.** Directional claims are labelled with the Axis C directional rule.
  - C1 follows the claims file's reading of "all" over the six nursery statistics: the leg takes the weakest label among them.
  - Local-services and local-development rows are reported as components.

### P1. Cluster at the level where treatment is assigned

- **Claims and statistics.**
  - C1:
    - `t5_pupils_ry_b/se`, `t5_ihstpupils_ry_b/se`;
    - `t5_sharebelow3nursery_ry_b/se`, `t5_sharepopnursery_ry_b/se`;
    - `t5_hasnursery_ry_b/se`, `t5_nurseryspend_ry_b/se`, `t5_publicnursery_ry_b/se`;
    - components `t5_localservices_ry`, `t5_localdev_ry`;
    - first stage `t5_revlocaltax_ry`, `t5_revtransfers_ry`.
  - C2: Figure 3 δ2001 and δ2011 for `attivi_f`, `occupati_f`, `diff_m_f_attivi` and `diff_m_f_occupati`. Printed targets are `txt_p24_womenlf_2001_b` and `txt_p24_womenlf_2011_b`; the remaining statistics are anchored to the rerun.
- **Threat and evidence.**
  - Near targets switches on for every municipality adjacent to one of 314 targets and off for every neighbour of the 314 matched seeds (p. 15; codebook: `pro_com_bombed_layer_match` = "city code of adjacent matched targeted city"). Assignment therefore happens in groups, and adjacent municipalities share local labour markets and shocks.
  - All main tables and figures cluster by `pro_com` (`table_5.do`; `figure_3.do`).
  - The authors' alternative clustering covers only `attivi_f` (`figure_a17.do`). It never touches C1 or the C2 employment and gap series.
- **Single change.** Replace `cluster = ~pro_com` with `cluster = ~seed_id`.
  - `seed_id` = the combination of `pro_com_bombed_layer_match` and the arm (`layer1_matched_bomb`).
  - Municipality fixed effects are nested in `seed_id`, so they stay out of K.
  - Everything else is the anchor: point estimates are identical, and only the variance changes.
- **Cells.**
  - (a) CR1 by seed, giving at most 628 clusters. This cell sets the label.
  - (b) CR1 by matched pair (`pro_com_bombed_layer_match`, at most 314 clusters). Reported only; it is the coarser nesting suggested for matched-pair designs (de Chaisemartin & Ramirez-Cuellar, 2024, *AEJ: Applied*).
  - Both are compared with the anchor's municipality-clustered interval.
- **Standing: `correction`.** When treatment is assigned in clusters, standard errors must be clustered at least at the assignment level (Abadie, Athey, Imbens & Wooldridge, 2023, *QJE* 138(1)). Municipality clustering nests strictly inside the assignment group, so it is invalid for design-based uncertainty. This holds whatever the outcome correlation turns out to be.
- **Estimand relation:** `same_estimand`, since only the variance estimator changes.
- **Rule.**
  - Because b equals the anchor estimate, b ≥ δ automatically.
  - The leg is `holds` if lo > 0. Otherwise it is `weakened_uncertain` when the width is at most 1.5 × w₀, and `indeterminate` when wider.
  - `does_not_hold` is impossible here, because loss of significance alone never earns it.
- **Gates.**
  1. Count analytic rows with a missing pair code. Each such row becomes a singleton cluster with its own `pro_com`, and the count is reported.
  2. Municipalities flagged in both arms keep their original treatment value and join that arm's seed; the count is reported.
  3. Report G and the size distribution, including the largest cluster's share of observations.
  4. If G_seed < 300 or > 700, the coding gate fails and the identifier construction is re-audited before any result is read. A coding failure never triggers a statistical fallback.
- **Packages:** `haven`, `data.table`, `fixest`.
- **Blinding: `prior_informed`; origin includes `prior_knowledge`.**
  - The prior audit reports that the female labour-force effect becomes imprecise under a regional wild bootstrap.
  - This check uses a different, design-derived level, but it was designed after reading that report.
  - As a `correction`, it may be core; the claim's scope sentence must disclose this.
- **What a sceptic would conclude.**
  - *If every row holds:* C1 and C2 survive correct design-based inference. The municipality-clustered SEs were adequate in practice.
  - *If the nursery or employment rows become uncertain:* the published precision overstated the evidence. C1 or C2 would read as plausible but not established (Indeterminate under a correction).
  - Pair-level results falling between the two are reported, not used for the label.
- **Expected duration:** about 20 minutes.

### P2. Model counts on a multiplicative scale with Poisson pseudo-maximum likelihood (PPML)

- **Claims and statistics.**
  - C1: `t5_pupils_ry_b` and its percentage (`txt_p23_pupils_pct`); the IHST row (`t5_ihstpupils_ry_b`, `txt_p23_ihstpupils_b`); and `t5_publicnursery_ry_b` (count of public nursery schools).
  - C2: Figure 3 δ2001 and δ2011 for `attivi_f` (`txt_p24_womenlf_2001_b/pct`, `txt_p24_womenlf_2011_b/pct`) and `occupati_f`.
- **Threat and evidence.**
  - The headline magnitudes are percentages ("24%", "3.4%", "5.1%"; pp. 23–24), but they come from linear models on counts.
  - The counts are highly skewed:
    - `attivi_f`: skew 50;
    - `iscritti_nido_2`: skew 69 and 13% zeros;
    - `strutture_asilo`: 74% zeros, range 0–7 (schema).
  - The IHST coefficient is interpreted as log points even though zeros are present (p. 23).
- **Single change.** Swap the linear estimator for an exponential-mean (Poisson pseudo-likelihood) estimator, with identical fixed effects, controls, sample and clustering.
  - Pupils: `fepois(iscritti_nido_2 ~ layer1_match_post | region_year + pro_com + year)` on `census_asc`.
  - Public schools: `fepois(strutture_asilo ~ layer1_matched_bomb + popolazione_residente + rural + superficie_ha + litorale | region_year + year)`, 1998–2010.
  - C2: `fepois(y ~ i(year, layer1_matched_bomb, ref = 1991) | region_year + pro_com + alt_year + rural_year + pop_year)`.
  - All cells use `cluster = ~pro_com`, the default `fixef.rm = "perfect"`, `glm.iter = 100`, `glm.tol = 1e-8`, `fixef.tol = 1e-8`.
  - The fixed effects and trend dummies become multiplicative under PPML. This change cannot be separated from the estimator change and is recorded as such.
- **Cells.** For each statistic, the anchor's linear coefficient (converted to a percentage of the anchor mean) is compared with the PPML coefficient b, reported both as exp(b) − 1 and as the implied level ATT: the sum, over treated post-reform observations, of ŷ − ŷ/exp(b), divided by their count.
- **Standing.**
  - *IHST row: `correction`.* With zeros, transform-based "log-point" effects depend on the units of the outcome and do not estimate a percentage effect. A ratio-of-means estimand estimated by PPML is the recommended alternative (Chen & Roth, 2024, *QJE*; Wooldridge, 2023, *Econometrics Journal*).
  - *Level rows: `equally_defensible`.* Parallel trends in levels and in ratios generally cannot both hold (Roth & Sant'Anna, 2023, *Econometrica*), and neither is privileged by the design. The paper's own claims are proportional.
- **Estimand relation: `same_estimand`.**
  - The population and contrast are the same (ATT for target-adjacent municipalities after the reform).
  - The level ATT maps exactly to the PPML ratio: ATT = E[Y | treated, post] × (1 − e^{−b}). The sign mapping is exact.
  - Only the identifying assumption differs.
  - If the cull judges that the mapping does not meet "same_estimand", the level-row legs become `separate` with `changed_estimand`. The IHST leg remains a correction to a percentage statement.
- **Rule.** Directional claims on the log-ratio scale, with δ = log(1 + 0.5 × b_anchor / ȳ_anchor), where ȳ_anchor is the anchor estimation-sample mean, the paper's own denominator. This is a descriptive margin.
  - C1 at 95%; C2 at 90%.
  - The C1 leg takes the weakest of pupils and public schools. The IHST leg is labelled separately against "+0.14 log points ≈ 14%".
- **Gates and fallbacks.**
  - *Convergence:* if `convStatus` is FALSE on a completed fit, refit once with `glm.iter = 1000`. If it still fails, the cell is infeasible (`indeterminate`) and its cause is reported.
  - *Separation:* report the number of observations dropped, by arm. Fixed-effect groups with all-zero outcomes carry no information for a ratio estimand, so dropping them does not change the target. If more than 25% of treated post-reform observations are dropped, this is flagged in the scope; there is no fallback.
- **Packages:** `fixest`, `data.table`, `haven`.
- **Blinding: `outcome_blind`.** The prior audit's scaling result concerns denominators, not the estimator.
- **What a sceptic would conclude.**
  - *If PPML holds near the printed percentages:* the percentage headlines are not artefacts of a few large municipalities or of the levels specification.
  - *If the proportional effects are clearly smaller* (`weakened_smaller`): the "24%" and "3.4–5.1%" figures overstate the typical municipality's change. The levels-based percentages were driven by large units.
  - *If the IHST leg fails:* the "robust in log points" statement in the text no longer supports a percentage reading.
- **Expected duration:** about 30 minutes.

### P3. Control for pre-reform 1991 population and area in the provision regressions

- **Claims and statistics.** C1, Table 5 panel C:
  - `t5_hasnursery_ry_b/se`, `t5_nurseryspend_ry_b/se`, `t5_publicnursery_ry_b/se`;
  - components `t5_localservices_ry_b/se`, `t5_localdev_ry_b/se`;
  - text restatements `txt_p22_*` and `txt_p23_hasnursery_*`.
- **Threat and evidence.**
  - These outcomes exist only after 1998, so identification is purely cross-sectional with four controls (`table_5.do`, panel C).
  - Two of the four controls are contemporaneous: `popolazione_residente` and `superficie_ha`, observed 1998–2010.
  - They are measured after the reform, and the paper shows that treatment changed population composition (foreign residents +49.6***, Table 5 panel B).
  - Both columns contain an impossible maximum of 3.120701e+09, the same value in each, plus zero population and zero area rows (schema).
- **Single change.** Replace the two contemporaneous controls with their 1991 census counterparts.
  - Merge `pop_residente` and `superficie_census` from `census_asc` at `year == 1991`, 1:1 on `pro_com`, as time-invariant regressors.
  - Keep `rural` and `litorale`, fixed effects `region_year + year`, `cluster = ~pro_com`, the same years and the same sample rules.
  - These are the controls the authors themselves use for the census-based panel C row (`iscritti_nido_privato_2`), measured in 1991.
- **Cells.**
  - (a) 1991 controls. This cell sets the label.
  - (b) Diagnostic, reported only: the original contemporaneous controls with impossible values set to missing. Impossible means population of 0 or above 3,000,000, or area of 0 or above 150,000 ha. This cell isolates how much of any shift comes from the data error.
  - Both are compared with the anchor.
- **Standing: `correction`.** Two independent defects:
  1. Controlling for a variable that treatment affects biases the treatment coefficient ("bad control"; Angrist & Pischke, 2009, *Mostly Harmless Econometrics*, §3.2.3). The paper's own estimates show treatment moved population composition.
  2. Values above every Italian municipality's population and area are data errors.

  Pre-determined versions exist in the release.
- **Estimand relation:** `same_estimand`. The coefficient on Near targets is for the same population, outcomes and years; only the adjustment set changes to pre-reform values.
- **Rule.** Directional, at 95%, with δ = 0.5 × anchor. The leg takes the weakest of the three nursery-provision rows; the two service rows are reported.
- **Gates.**
  1. Report the analytic-sample count of impossible values for each control.
  2. If the merge loses more than 1% of panel C rows, stop and audit the merge before reading results. This is a coding gate, not a statistical fallback.
  3. Note that `superficie_census` (labelled "ha", maximum 1,507.6) is on a different scale from `superficie_ha`. A linear control is unaffected by its units.
- **Packages:** `haven`, `data.table`, `fixest`.
- **Blinding:** `outcome_blind`.
- **What a sceptic would conclude.**
  - *If the provision results hold:* the panel C findings do not depend on the defective controls.
  - *If they weaken:* the "more likely to have nursery schools / more spending" evidence depended on adjusting for post-treatment or corrupt values. C1's provision half would then rest on enrolment alone.
  - Cell (b) shows whether the corrupt values or the post-treatment timing drove any change.
- **Expected duration:** about 15 minutes.

### P4. Province-year fixed effects instead of region-year

- **Claims and statistics.**
  - C1: all P1 Table 5 rows; the province-year columns (`*_py_b/se`) are printed.
  - C2: Figure 3 δ2001 and δ2011 for `occupati_f`, `diff_m_f_attivi` and `diff_m_f_occupati`. None of these province-year estimates is printed; for `attivi_f`, only Figure A17 shows one.
- **Threat and evidence.**
  - Footnote 25 (p. 15): "the 110 smaller provinces jointly do" predict target adjacency, while regions do not.
  - Region-year fixed effects therefore leave province-specific shocks that are correlated with treatment unabsorbed.
  - The text claims robustness to either set of fixed effects, but Table 5 col. 4 shows nursery spending 0.045 (0.065) and public nursery schools 0.005 (0.016).
- **Single change.** Replace `region_year` with `province_year` in every absorb list. All other terms, the sample and municipality clustering stay as in the anchor.
- **Cells.** The province-year fit is compared with the region-year anchor, statistic by statistic.
- **Standing: `equally_defensible`.**
  - *For province-year:* footnote 25 shows provinces predict treatment.
  - *Against:* province-year effects absorb any contrast between targets and matched seeds that lie in different provinces. That discards identifying variation and raises variance. The authors present both specifications.
  - Neither is decisively superior. This is the only core equally defensible check on this assumption.
- **Estimand relation: `same_estimand`.** Same population, contrast and scale. The comparison is restricted to within-province contrasts by construction; the gate below reports how much weight that removes.
- **Rule.** Directional; δ = 0.5 × the region-year anchor; C1 at 95% (weakest of the six nursery rows); C2 at 90%.
- **Gates.**
  - Report the number of province-years containing only one arm, and the share of treated observations in them. These contribute nothing to the estimate.
  - Report whether the reproduced col. 4 values match the printed ones before reading the label.
  - There is no fallback.
- **Packages:** `fixest`, `data.table`, `haven`.
- **Blinding: `outcome_blind`** with respect to prior knowledge. For C1 the outcome is partly visible in the paper itself. The new information for C1 is the registered label; for C2's employment and gap series, the estimates themselves are new.
- **What a sceptic would conclude.**
  - *If the six nursery rows and the C2 series hold:* the results survive the authors' own concern about province-level selection.
  - *If spending share or public nursery schools fall below δ, or their intervals include zero:* C1's "all" provision pattern depends on a fixed-effects choice the paper calls innocuous. Enrolment, if it holds, would remain the robust core.
- **Expected duration:** about 15 minutes.

### P5. Test the young-parent difference directly

- **Claims and statistics.** The C2 component behind "up to 20%":
  - `txt_p24_womenlf_topq_2001_b/pct` and `txt_p24_womenlf_topq_2011_b/pct`;
  - `txt_p3_womenlf_upto_pct` and `txt_p33_femaleemp_upto_pct`;
  - the text claim that effects are "much larger in cities with a higher share of young parents" (p. 24).
  - The cull may split C2 into C2-A (the full-sample increase and the gap reduction) and C2-B (concentration among young parents, "up to 20%"), since the paper asserts both.
- **Threat and evidence.**
  - The figure and text compare subgroup-specific effects: the top quartile (b + b_qua) against all others (b), via `lincomest` at 90% (`figure_a4.do` lines 102–118).
  - The text infers heterogeneity from the lower group being "not significant".
  - The headline takes the largest of the panels (median, tertile, quartile; 2001/2011).
  - The percentages use the pooled mean as the denominator.
  - The conclusions call the outcome "female employment", but only labour force is estimated.
- **Single change.** Evaluate the triple-interaction coefficients b_qua,2001 and b_qua,2011, the difference between top-quartile and other municipalities, from the authors' own regression. The subgroup-specific effects are no longer used as the evidence.
- **Full effective specification (the anchor, unchanged).**
  - Formula: `feols(attivi_f ~ Near×yd_t + Near×TopQ×yd_t + TopQ×yd_t (t ≠ 1991) | region_year + pro_com + alt_year + rural_year + pop_year, cluster = ~pro_com)`.
  - TopQ is the top quartile of 1991 `giovani_con_figli` from `xtile` over all non-capital municipalities; missing values are coded 0, as in the original.
- **Cells.**
  - (a) b_qua,2001 and b_qua,2011, unadjusted, 90%. This cell sets the label.
  - (b) Reported only: the six differences (median, tertile, quartile × 2001/2011) with Bonferroni family intervals (each at 1 − 0.10/6), plus Holm-adjusted p-values. This shows the selection over cutoffs.
  - (c) Reported only:
    - the top-quartile percentages recomputed with the top-quartile municipalities' own mean as the denominator;
    - the count of municipalities whose missing moderator was coded 0;
    - the same triple-difference model for `occupati_f`. This outcome was not analysed in Figure A4, so it is a `separate` diagnostic for the "female employment" wording.
- **Standing: `correction`.** A difference between a significant and a non-significant subgroup estimate is not itself evidence of a difference. The valid test of "larger in" is the interaction coefficient (Gelman & Stern, 2006, *The American Statistician*).
- **Estimand relation:** `same_estimand`. The contrast the text asserts (larger effects where young parents are more common), on the same population and scale.
- **Rule.** Directional on the difference, at 90%, δ = 0.5 × the anchor's b_qua,t. "All" across 2001 and 2011, because the text cites both years.
- **Gates.**
  - Reproduce the 58 and 88 top-quartile effects as b + b_qua, so the coding is confirmed against printed values.
  - If the TopQ construction cannot reproduce them within the Axis A tolerance, report the discrepancy and still evaluate b_qua from the reproduced model. This is not a fallback, because the specification does not change.
- **Packages:** `fixest`, `data.table`, `haven`.
- **Blinding:** `outcome_blind`.
- **What a sceptic would conclude.**
  - *If b_qua holds in both years:* the young-parent concentration is demonstrated, and "up to 20%" is a legitimate subgroup magnitude, subject to the denominator correction in cell (c).
  - *If b_qua is uncertain:* the data show a larger point estimate among young-parent municipalities, but not a demonstrated difference. "Up to 20%" then reads as the largest of several subgroup estimates, and the support it gives the nursery mechanism (p. 27, "Third, while the negative income effects…") weakens accordingly.

---

## Absence claims

The paper makes several absence claims:

- no male labour-supply effect (C2 component b);
- no crowd-out of private nursery enrolment (SC3);
- no migration or firm response (SC4);
- no deficit or infraction change (SC1).

None has an informed smallest effect of interest on its scale: counts of individuals, firms or pupils, or euros per capita. No field-specific benchmark covers these constructs, and an internally estimated margin would only be descriptive. These claims are therefore left untested, and none should be reported as evidence of no effect.

## Threats the data cannot test

- **C3 entirely.** The INPS extract is restricted (schema; p. 1 footnote).
- **Reconstruction of the treated and control assignment.** There is no matching ledger and no mission-level THOR data (scan item 5).
- **Pre-reform balance in the post-only provision outcomes** (scan item 13).
- **The mechanism in C2.** The link from nursery schools to female labour supply, and the IV exclusion restriction (scan, coverage notes).
- **The causal status of the C4 moderators.** It can be probed but not established (scan item 15).

## Considered and not proposed

- **Baseline-outcome-bin × year bracketing for nursery enrolment (scan item 12).** Recommended for promotion as a `separate`, `prior_informed`, `equally_defensible` check, with two reported cells:
  - (i) bins of each outcome's 1991 value × year: zeros as one bin, deciles of positive values;
  - (ii) the Section 2 trend set (population-decile, altitude-decile and rural × year).
- **Trimming impossible shares (scan item 2).** This is a single-row consequence.
- **Leave-out-largest leverage (scan item 3).** Partly covered by P2.
- **Linear-trend-extrapolated event study for C2 (scan item 11).** It would mostly widen intervals.
- **Regional wild cluster bootstrap.** A `prior_informed` stress test with 20 clusters under region-year fixed effects. It is harsh, and it is redundant given P1.
- **Westfall–Young rerun with adequate draws (scan item 9).** It fails the flip test for a conjunctive C1.
- **C4 moderator-endogeneity diagnostic (scan item 15).**

Shared assumptions across the checks:

- P1, P3, P4 and P5 keep the linear levels specification that P2 challenges.
- P2, P3 and P5 keep the municipality clustering that P1 challenges.
- P1, P2, P3 and P5 keep the region-year fixed effects that P4 challenges.

Each label is therefore conditional on the assumptions its check leaves in place.

STATUS: ok
