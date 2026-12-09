# Tier 1 plan: Bianchi, Giorcelli & Martino (2023), *The Economic Journal* 133, 1738–1772

Built from the fixed shortlist (`protocol/shortlist.md`, checks `S1`–`S9`), the three memos, `protocol/external_candidates.md`, the static code, the schema summary and the paper. Nothing was run on study data. Page numbers are PDF pages (journal page = PDF page + 1737). `protocol/checks.json` repeats what code must read; this file is authoritative.

## Decisions that shape the labels

1. **Nine checks, one per shortlisted item.** `T1-01`…`T1-09` implement `S1`…`S9`. Nine exceeds the normal eight because the province-year and matched-pair-year checks test different assumptions (shortlist disagreement D10) and neither can be folded into the other without losing a test of C1 and C2-A.
2. **C2 is split** into C2-A (women's labour force and employment rose; the employment gap narrowed) and C2-B (the increase is "much larger" where young parents are common, "up to 20%"). The paper asserts both (pp. 3, 24). Without the split, the correction in `T1-07` would label the full-sample result.
3. **The trend restoration in the census nursery regressions (`T1-05`) cannot touch the C1 label.** Section 2.2 (p. 11) promises the trend terms only "when the dependent variable has several pre-LPT observations", and nursery enrolment has one. The code therefore does not demonstrably contradict the Methods, the check is `equally_defensible`, and because it is `prior_informed` it must be `separate`.
4. **The size-control check (`T1-02`) is a `correction` labelled by the 1991 census controls.** The administrative fields are post-reform and contain impossible values; whether those values sit in a fitted sample cannot be verified before the lock, so the plan states what follows in either case (section (d), choice B2).
5. **Seed-level clustering (`T1-01`) is a `prior_informed` correction and is core.** The scope sentences of C1 and C2-A will disclose this.
6. **No external candidate becomes a check.** Six name limits the data cannot test, one is already covered, three are cut (section (e)).
7. **Margin and level.** Every executable rule uses half the rerun anchor estimate as a descriptive benchmark, at the authors' own level for that output (95% for Table 5, 90% for Figures 3, A4 and A9).
8. **C3 is `restricted` and reads `Untested`.** C4's label covers only its labour-market component; the service component in Online Appendix Table A10 is reported, because that table is not in the packet and no printed anchor fixes which results the claim rests on.

---

## (a) Claims, logic, availability and coverage

### Claims

| ID | Claim (plain language) | Logic: holds if… | Availability |
|---|---|---|---|
| C1 | After 1993, more-exposed municipalities expanded municipal services, in particular nursery provision and enrolment (abstract, p. 1; pp. 22–23, 33) | all six positive: pupils in nursery schools, share of under-3s enrolled, share of population enrolled (census, Table 5 panel B); has a nursery school, nursery share of spending, number of public nursery schools (balance sheets, panel C) | `open` |
| C2-A | Women's labour-force participation and employment rose in 2001 and 2011, narrowing the male–female employment gap (abstract; p. 24) | δ2001 and δ2011 positive for women in the labour force and for employed women, and the post-reform change in the male-minus-female employment gap negative | `open` |
| C2-B | The female labour-force effect is much larger where young parents are common, "up to 20%" (pp. 3, 24, 33) | the top-quartile minus other-municipality difference in the effect is positive in 2001 and 2011 and at least half the top-quartile effect | `open` |
| C3 | Effects concentrate among women aged about 25–35, whose reservation wage fell (pp. 3, 29–33) | pattern of age-specific triple interactions in INPS data | `restricted` |
| C4 | Service expansion and the female employment effect were larger where political competition was higher (abstract; pp. 3–4, 28, 33) | the treatment effect on women's labour force and employment is larger at lower mayoral tenure in 2001 and 2011 (labour component; the service component is reported, not labelled) | `open` |

All focal estimates are reduced-form effects of adjacency to a wartime target, a proxy for exposure to the property-tax reform. No check converts them into effects per unit of decentralisation.

**Required C1 rows.** `intake/claims.md` reads C1 as "all" over the nursery provision and enrolment outcomes. The plan fixes six cells. The IHST row restates the pupils result on another scale ("robust if we use the IHST", p. 23); it is reported in every check and examined in `T1-06`. Local-services share, local-development programmes and the two first-stage rows are reported as components.

**The gender-gap cell.** The text asserts both years for women ("Both coefficients are statistically different from zero", p. 24) but gives no year for the gap. The gap cell is therefore the average of the 2001 and 2011 coefficients for `diff_m_f_occupati`, sign-reversed so that the claimed direction is positive. Both years, and the labour-force gap, are reported.

**Statistic IDs for C4.** `intake/targets.yaml` has no C4 target, because the main text prints no C4 value. The handoff lists the base effects whose moderation C4 asserts (`t5_pupils_ry_b`, `txt_p24_womenlf_2001_b`, `txt_p24_womenlf_2011_b`) to satisfy the contract. No printed C4 value is reproduced; every C4 anchor is a rerun.

### Data availability

- **Open:** `balance_sheets.dta` (1990–2010), `census_8mila.dta` (1951–2011), `census_asc.dta` (1971–2011). They carry the treatment arms, the matched-pair code and the political-competition measures.
- **Restricted:** the INPS extract `social_security.dta` and its worker-level source (`dossier/schema_summary.md`, final section; p. 1 footnote; master do-file lines 77–79). No synthetic file exists. C3, SC7 and SC9 rest on it. C3 gets `availability: "restricted"`, no core check and `untested_reason`.
- **Not in the release:** mission-level bombing records, the linkage from targets to municipalities, and a municipality identifier in `matching_sample.dta`. The treated and control arms are taken as released.
- **Not in the packet:** the Online Appendix. Figures A4 and A9 and Table A10 have code but no printed values, apart from the four Figure A4 values quoted on p. 24.

### Coverage by level

| Level | Covered by | Not covered |
|---|---|---|
| Data processing | `T1-02` (post-reform size controls with impossible values); `T1-05` (impossible enrolment shares, reported); `T1-07` (moderator coding, denominator of the percentages); `T1-06` (leverage of the largest municipalities, reported) | Rebuilding the treated and control arms; the meaning of `have_asilo` against the count of public schools (descriptive gate only) |
| Analytical good practice | `T1-01` (dependence within assignment groups); `T1-03`, `T1-04` (comparison set); `T1-05` (trend terms, reported beside the claim); `T1-06` (functional form); `T1-08` (pre-trend uncertainty) | Multiplicity: C1 is a conjunction, so an adjustment cannot weaken it |
| Alignment of test and theory | `T1-07`, `T1-09` (difference claims tested as differences, inside the observed range); `T1-08` (counterfactual trend) | See below |

### What no check can test

- **Provision outcomes have no pre-reform measurement.** Has-nursery, nursery spending share and the number of public schools exist only for 1998–2010. Pre-existing differences cannot be separated from a reform effect. The baseline diagnostic in `T1-02` is a partial probe. → `unresolved_threats`, C1.
- **Nursery enrolment has one pre-reform wave** (1991), so its pre-trend cannot be tested, and treated municipalities had fewer pupils in 1991 (Table 2). → `unresolved_threats`, C1.
- **Assignment cannot be rebuilt.** → `unresolved_threats`, C1, C2-A, C2-B, C4.
- **Later local tax changes.** The two post-reform census waves (2001, 2011) follow the municipal income-tax surcharge and, for 2011, the main-residence exemption. No adoption or receipts data are released. → `unresolved_threats`, C2-A (external candidate X-05).
- **Political competition is measured after the reform** and could respond to it; pre-1993 municipal electoral data are not in the release (fn. 43). → `unresolved_threats`, C4.
- **Mechanism.** That nursery schools, and not other services or the household tax burden, drive women's labour supply cannot be isolated in the public data. The age contrasts that address it are in the restricted INPS data.
- **Absence claims.** No male labour-supply effect (part of C2), no private-nursery crowd-out (SC3), no migration or firm response (SC4), no deficit or infraction change (SC1). All three memos found no defended smallest effect of interest or prior on these scales, and none is invented here. They stay untested and must not be reported as evidence of no effect. The gender-gap cell tests the male–female difference directly.
- **Headcounts against rates.** Figure 3 models counts of women. The authors' rate outcomes (Figure A6) are reported in `T1-01`; no male-rate comparator exists.
- **All of C3**, with SC7 and SC9.

---

## (b) Checks

### Conventions for every check

**Anchor and translation.** `anchor_mode: "translated"`, `original_lang: "stata"`. Each anchor is a line-by-line translation of the cited `.do` lines into R 4.6.1 with `haven` 2.5.5, `data.table` 1.18.6.1 and `fixest` 0.14.2 (all in `env/packages.json`; no package is added). Every comparison is with the rerun anchor, not the printed number.

| Stata (`reghdfe`) | R target (`fixest::feols`) |
|---|---|
| `absorb(a b c)` | `y ~ x | a + b + c`; rows with a missing absorbed variable are dropped |
| iterative singleton removal | singleton removal switched on (`fixef.rm`, singleton option) |
| `cluster(pro_com)` | `cluster = ~pro_com`, CR1 |
| finite-sample factor | G/(G−1) × (N−1)/(N−K); absorbed effects nested in the cluster excluded from K (the `ssc()` options documented in the pinned version as `K.adj`/`adj`, `K.fixef`/`fixef.K = "nested"`, `G.adj`/`cluster.adj`) |
| t reference distribution | G−1 degrees of freedom (`t.df = "min"`) |
| `lincomest`, `testparm` | linear contrasts and Wald tests from the same clustered covariance |
| `xtile, n(k)` | cut-points by the Stata percentile rule (R `quantile(type = 2)`); category k if c(k−1) < x ≤ c(k) |

Argument names differ across `fixest` versions; Sol confirms them against the pinned documentation. The mapping is accepted once the rerun anchors reproduce the printed coefficients and standard errors of Table 5 within the Axis A tolerance.

**Sample rules, unchanged by every check.** Drop `capoluogo == 1`. Keep `layer1_matched_bomb == 1 | layer1_matched_nobomb == 1`. Balance-sheet regressions keep `year <= 2010`. Each regression keeps the complete cases of its own variables.

**Anchor specifications.**

| Output | File and lines | Specification |
|---|---|---|
| Table 5 panel A (first stage, reported) | `table_5.do` 19; `balance_sheets` | `y ~ layer1_match_post | region_year + pro_com + year + alt_year + rural_year + pop_year` |
| Table 5 panel B | `table_5.do` 34; `census_asc` | `y ~ layer1_match_post | region_year + pro_com + year`; outcomes `iscritti_nido_2`, `ihs_iscritti`, `share_iscritti_2`, `iscritti_2_cap` |
| Table 5 panel C | `table_5.do` 49; `balance_sheets` | `y ~ layer1_matched_bomb + popolazione_residente + rural + superficie_ha + litorale | region_year + year`; outcomes `have_asilo`, `share_asilo`, `strutture_asilo`, `share_spe_servizi`, `have_econ_dev` |
| Figure 3 | `figure_3.do` 13; `census_8mila` | `y ~ layer1_matched_bomb_1951 + … + _1981 + _2001 + _2011 | region_year + pro_com + alt_year + rural_year + pop_year` (1991 omitted); outcomes `attivi_f`, `occupati_f`, `diff_m_f_attivi`, `diff_m_f_occupati` |
| Figure A4, top quartile | `figure_a4.do` 6–118 | Figure 3 model plus top-quartile × year and treatment × top-quartile × year terms; `attivi_f` |
| Figure A9, mayoral terms | `figure_a9.do` 4–59 | Figure 3 model plus `mean_term` × year, treatment × `mean_term` × year and four nuisance terms; `attivi_f`, `occupati_f` |

All anchors cluster by `pro_com`.

**Cell names.** C1: `pupils`, `share_below3`, `share_pop`, `has_nursery`, `nursery_spend`, `public_nursery`. C2-A: `lf_2001`, `lf_2011`, `emp_2001`, `emp_2011`, `gap_emp_post`. A check uses the subset it can change.

**Interval level.** 95% for Table 5 rows (C1). 90% for Figures 3, A4 and A9 (C2-A, C2-B, C4), the level the code requests (`regsave, ci level(90)`; `lincomest, level(90)`). Each result file records `ci_level` and also stores the other level outside the labelled cell.

**Rule and margin.** Every leg uses the directional rule of `rubrics/verdict_calibration.md`, oriented so that the claimed direction is positive. The margin is `observed_benchmark` with fraction 0.5: half the rerun anchor estimate of the same cell. It is descriptive ("below half the estimate in this sample") and supports no statement about absence. Labelled cells do not carry `benchmark_difference_ci`; the anchor is treated as fixed, as memos A and B proposed.

**Seeds and iterations.** No labelled or reported cell is stochastic. Result files record `seed: 20261208` for form only. Linear fits are closed-form after fixed-effect demeaning (tolerance 1e-8). Poisson fits are specified in `T1-06`.

**Gates common to all checks.**

- G0, translation: where a printed target exists, the rerun anchor reproduces the coefficient and standard error within the Axis A tolerance. A failure is a translation problem to resolve before any alternative is read. An unresolved discrepancy is recorded in the concordance, and the alternative is still compared with the rerun anchor.
- G1, estimability: the labelled coefficient is estimated (not dropped for collinearity) with a finite, positive clustered variance.
- Row flow is reported for every fit by arm and year: rows read, rows after sample rules, singletons removed, rows fitted.

**Interruptions** resume the same specification. No statistical fallback is triggered by an interruption, and no evidence is dropped or reinterpreted for elapsed time. Expected run time for all nine checks is under an hour after the anchors exist; this is for scheduling only.

**Reported cells** are stored in the result file under `reported`, outside `cells`. They never label.

---

### T1-01. Cluster at the level where treatment is assigned (S1)

- **Claims.** C1 (six cells); C2-A (five cells).
- **Threat.** Near targets switches on jointly for every neighbour of one of 314 targets and off for every neighbour of the 314 matched municipalities (p. 15; codebook: `pro_com_bombed_layer_match`, "city code of adjacent matched targeted city"). Table 5 and Figures 3, A4, A6 and A9 cluster by municipality. The authors' province-clustered and Conley versions cover only `attivi_f` (`figure_a17.do` 50), while the balance and validation tables already cluster by province (`table_3.do` 29; `table_4.do` 26).
- **Anchor.** Table 5 panels B and C and Figure 3, as above.
- **Single change.** `cluster = ~pro_com` becomes `cluster = ~seed_id`. Point estimates are identical; only the covariance changes.
  - `seed_id` = `pro_com_bombed_layer_match` × `layer1_matched_bomb`. The schema supports the construction: the pair code has 314 values and is non-missing for the share of rows equal to the analysis sample (30.2% in each file); Table 2 column 2 absorbs it in a treated-against-control regression (`table_3.do` 28–29), so one code spans both arms.
  - A fitted row with a missing pair code forms its own cluster (`pro_com`). A municipality flagged in both arms keeps its `layer1_matched_bomb` value. Both counts are reported.
  - Municipality effects are nested in `seed_id` and stay out of K. CR1 with the Stata factor, t on G−1 degrees of freedom.
- **Contrasts.** As the anchor. `gap_emp_post` = −(δ2001 + δ2011)/2 for `diff_m_f_occupati`, with the interval from the joint covariance.
- **Gates.** G0, G1; at least 50 seed clusters in each fitted sample. Reported, not gating: the number of clusters, the cluster-size distribution, and the largest cluster's share of rows. A count outside 300–700 prompts an audit of the identifier against the codebook before results are read; it is a coding check and triggers no statistical fallback.
- **Fallbacks.** None.
- **Standing.** `correction`. Where treatment is assigned to groups, design-based uncertainty requires clustering at least at the assignment level (Abadie, Athey, Imbens & Wooldridge, 2023, *Quarterly Journal of Economics* 138(1)). Municipality clusters nest strictly inside assignment groups.
- **Blinding.** `prior_informed`; origin includes `prior_knowledge`. Memos A and C acknowledge that the prior report's regional-inference result informed this item. The level used here comes from the design, but the conservative status is locked (D1).
- **Estimand relation · role.** `same_estimand` · core.
- **Rule.** Directional, positive. Because the estimate cannot move, a cell reads `holds`, `weakened_uncertain` or `indeterminate`, never `does_not_hold`. `cell_logic: all` in each leg. C1 at 95%, C2-A at 90%.
- **Reported cells.** The same covariance change for the IHST row, local services, local development and the two first-stage rows; `diff_m_f_attivi`; the Figure A6 rate outcomes; the Figure A4 top-quartile effects and differences; the Figure A9 contrasts of `T1-09`; the Table A10 interaction slopes. Alternative levels for all labelled cells: matched pair (`pro_com_bombed_layer_match`, at most 314 clusters), province (`cod_pro`), two-way province × pair, and Conley at 50, 100, 250 and 1,000 km (`fixest::vcov_conley`, coordinates `lat`, `lng` merged from `census_8mila` by `pro_com`; the share of rows without coordinates is reported).
- **Software.** `fixest`, `data.table`, `haven`.

### T1-02. Pre-reform, uncorrupted size controls in the post-only provision regressions (S2)

- **Claims.** C1: `has_nursery`, `nursery_spend`, `public_nursery`.
- **Threat.** Panel C is a 1998–2010 cross-section without municipality effects. It controls linearly for `popolazione_residente` and `superficie_ha`. Both are measured after the reform, and the paper reports that treatment changed who lives in these municipalities (more foreign residents, Table 5 panel B). Both fields also contain impossible values: a shared maximum of 3.120701e+09 (one row each, by the ceiling share) and zeros (0.06% and 0.12% of observed rows).
- **Anchor.** Table 5 panel C.
- **Single change.** Replace `popolazione_residente` and `superficie_ha` with the 1991 census values of `pop_residente` and `superficie_census`, taken from `census_asc` at `year == 1991` and merged many-to-one on `pro_com`. `rural`, `litorale`, fixed effects, clustering and years are unchanged. The alternative uses the anchor's fitted rows that have 1991 values. `superficie_census` is on another scale (maximum 1,507.6); a linear control does not depend on its unit.
- **Gates.** G0, G1. Merge: at most 1% of the anchor's fitted rows lack 1991 values; a larger loss is a coding problem to audit, not a statistical fallback. The anchor is also refitted on the common rows and reported.
- **Descriptive gates (reported, never gating).**
  - Count of impossible control values in each fitted sample, by arm: population ≤ 0 or > 3,000,000; area ≤ 0 or > 200,000 ha. No Italian municipality exceeds these bounds (largest census population in the release: 2,840,259). Whether both fields are impossible in the same row is reported.
  - Cross-tabulation of `have_asilo` against `strutture_asilo > 0`, by arm and year, with rows missing the count shown separately. This answers memo C's proposal C-2 and external candidate X-06.
- **Fallbacks.** None.
- **Standing.** `correction`. Two defects: values no municipality can have are entered as data, and a post-reform covariate is conditioned on although a pre-reform measurement exists in the release (Rosenbaum, 1984, *Journal of the Royal Statistical Society A* 147; Angrist & Pischke, 2009, *Mostly Harmless Econometrics*, section 3.2.3). The 1991 census values remove both.
- **Blinding.** `outcome_blind`. The prior report does not discuss these controls.
- **Estimand relation · role.** `same_estimand` (same outcomes, years, population and contrast; the adjustment set is measured before the reform) · core.
- **Rule.** Directional, positive, 95%, `cell_logic: all`.
- **Reported cells.**
  - Local-services share and local-development programmes under the same change.
  - Minimal repair (memo C): only impossible values replaced, by linear interpolation between the nearest valid years of the same municipality (nearest valid year if only one side exists); all anchor rows kept. It separates the data error from the change of timing.
  - Altitude: `altitudine_minima` added to the labelled specification (Section 2.2 names altitude among the controls of post-only outcomes; the code omits it).
  - Baseline diagnostic: 1991 nursery enrolment (`iscritti_nido_2` and an indicator for a positive value) and mean per-capita spending in 1990–1992 (`spe_tot_cap`) added to the labelled specification.
- **Software.** `fixest`, `data.table`, `haven`.

### T1-03. Province-year instead of region-year fixed effects (S3)

- **Claims.** C1 (six cells); C2-A (five cells).
- **Threat.** Footnote 25 (p. 15) reports that the 110 provinces jointly predict target adjacency while regions do not. The primary model absorbs region-year effects, which leaves province-level shocks correlated with treatment in the contrast. The text calls the results robust to either choice.
- **Anchor.** Table 5 panels B and C; Figure 3.
- **Single change.** `region_year` becomes `province_year` in every absorb list. Nothing else changes.
- **Gates.** G0, including the printed column 4 values of Table 5 for the C1 cells; G1. Reported: the number of province-years containing one arm only and the share of treated rows in them.
- **Fallbacks.** None.
- **Standing.** `equally_defensible`. Province-year effects answer the selection the authors document. They also discard every contrast between a target's neighbours and matched controls in another province, and raise variance. The authors present both.
- **Blinding.** `outcome_blind` with respect to `intake/prior_knowledge.md`. For C1 the alternative is the paper's own column 4, so its result is visible in print: nursery spending 0.045 (0.065) and public nursery schools 0.005 (0.016) against 0.178 and 0.052 in column 1. The label formalises what a reader can already see. The C2-A estimates are new, except `attivi_f` (Figure A17).
- **Estimand relation · role.** `same_estimand` · core. Assumption: no province-level shocks correlated with adjacency.
- **Rule.** Directional, positive, `cell_logic: all`. C1 at 95%, C2-A at 90%.
- **Reported cells.** IHST row, local services, local development, first-stage rows, `diff_m_f_attivi`, pre-reform coefficients and their joint test.
- **Software.** `fixest`, `data.table`, `haven`.

### T1-04. Matched-pair-by-year fixed effects (S4)

- **Claims.** C1 (six cells); C2-A (five cells).
- **Threat.** The design matches 314 targets to 314 non-targets. The balance table for the preferred comparison conditions on matched-pair effects (`table_3.do` 28–29 and 33–34, columns 2 and 3; verification item V1 confirms memo B). No outcome regression absorbs pair or pair-year effects, although `bombed_match_year` is built in both census files. Treated and control trends are therefore compared across pairs within a region.
- **Anchor.** Table 5 panels B and C; Figure 3.
- **Single change.** Add pair-by-year effects to the absorbed set: `bombed_match_year` in the census files; `pro_com_bombed_layer_match` × `year` in the balance sheets. Nothing else changes. Clustering stays by municipality.
- **Gates.** G0, G1. Support: at least 267 of the 314 pair codes (85%) have a treated and a control municipality in the cell's fitted sample.
- **Fallback F1 (panel C cells only).** Additive `pro_com_bombed_layer_match` plus `region_year + year`. Trigger: on the completed primary fit, the treatment coefficient is dropped for collinearity or the support gate fails. If F1 fails the same gates, the cell is infeasible (`insufficient_data`).
- **Standing.** `equally_defensible`. Conditioning on matched strata uses the comparison the matching was built for. Treating matching as sample selection followed by a pooled difference-in-differences is also common practice.
- **Blinding.** `outcome_blind`.
- **Estimand relation · role.** `same_estimand` · core. Assumption: trends are comparable across matched pairs within a region. This differs from the `T1-03` assumption: a matched control need not be near its target.
- **Rule.** Directional, positive, `cell_logic: all`. C1 at 95%, C2-A at 90%.
- **Reported cells.** Pair-clustered intervals beside the municipality-clustered ones (shared assumption with `T1-01`); pre-reform coefficients and joint test; first-stage rows; IHST row; local services and local development; the number of contributing pairs. The directly matched subsample `layer1_matched_layer1 == 1` with the trend terms kept (`changed_estimand`; `census_asc` lacks the flag, which is merged from `census_8mila` by `pro_com`).
- **Software.** `fixest`, `data.table`, `haven`.

### T1-05. Trend terms and baseline bins in the census nursery regressions (S5)

- **Claims.** C1: `pupils`, `share_below3`, `share_pop`. Separate leg.
- **Threat.** Panel B absorbs `region_year + pro_com + year` only. Panel A and every other census regression add year effects interacted with 1991 population deciles, altitude deciles and a rural dummy (`table_5.do` 9, 19, 34; `figure_a5.do` 157 on the same file). Enrolment has one pre-reform wave, treated municipalities had fewer pupils in 1991, and provision was spreading nationally.
- **Anchor.** Table 5 panel B, refitted on the rows with non-missing trend variables.
- **Single change.** Add `alt_year + rural_year + pop_year` to the absorbed set.
- **Gates.** G0, G1. Retention: the complete-case sample loses at most 3% of the anchor's fitted rows (the trend variables are 1.5–2.4% missing in the file). A larger loss makes the cell infeasible (`insufficient_data`).
- **Fallbacks.** None.
- **Standing.** `equally_defensible`. The correction argument fails on the paper's own wording: Section 2.2 (p. 11) includes these terms "when the dependent variable has several pre-LPT observations, such as the census variables that become available in 1951", and the sentence in the Table 5 note ("These regressions also include all controls described in Section 2") follows the description of panel C. A reader cannot establish that panel B was meant to include them. On the merits, both specifications are difference-in-differences under different parallel-trend conditions.
- **Blinding.** `prior_informed`; origin includes `prior_knowledge`. The prior report describes the enrolment estimate falling when population-by-year terms are added or enrolment is scaled by young children.
- **Estimand relation · role.** `same_estimand` · **separate**, as the rubric requires for a `prior_informed`, `equally_defensible` check. It is reported beside C1 and never changes its label.
- **Rule.** Directional, positive, 95%, `cell_logic: all`.
- **Reported cells.**
  - The IHST row under the same change; each trend term added alone.
  - Baseline bins (memo A, scan item 12): bins of each municipality's 1991 value of the outcome interacted with year, with zero as one bin and deciles of positive values (type-2 quantiles among fitted municipalities).
  - Impossible shares: `share_iscritti_2 > 100` set to missing, and separately capped at 100.
  - Per-child rate (memo B): `fepois(iscritti_nido_2 ~ layer1_match_post | region_year + pro_com + year, offset = log(sotto_3))` on rows with `sotto_3 > 0` (`changed_estimand`). The shortlist placed this cell in `S6`; it is reported here because it mirrors the prior report's scaling result and `T1-06` must stay outcome-blind.
  - Table A10 census columns with the trend terms added. The shortlist placed this in `S9`; it is reported here for the same reason.
- **Software.** `fixest`, `data.table`, `haven`.

### T1-06. Counts on a multiplicative scale (S6)

- **Claims.** C1: `pupils`, `public_nursery`. C2-A: `lf_2001`, `lf_2011`, `emp_2001`, `emp_2011`.
- **Threat.** The headline magnitudes are percentages ("24%", "3.4%", "5.1%", pp. 23–24) taken from linear models of highly skewed counts (`attivi_f` skew 50; `iscritti_nido_2` skew 69 with 13% zeros; `strutture_asilo` 74% zeros). A few large municipalities can drive a levels estimate.
- **Anchor.** The linear coefficients of Table 5 (pupils, public nursery schools) and Figure 3 (`attivi_f`, `occupati_f`).
- **Single change.** Poisson pseudo-maximum likelihood (`fixest::fepois`) replaces least squares, with the same regressors, fixed effects, sample rules and municipality clustering. Fixed effects and controls become multiplicative; this cannot be separated from the change of estimator.
  - `glm.iter = 1000`, `glm.tol = 1e-8`, `fixef.tol = 1e-8`. Fixed-effect groups with only zero outcomes are removed by the estimator; the rows removed are reported by arm. Every removed row has outcome zero.
- **Contrast on the claim's scale.** With coefficient b and interval [lo, hi] on the log scale, the implied level effect is (1 − e^−b) × ȳ, where ȳ is the mean outcome of the treated rows the coefficient refers to (treated post-reform rows for pupils; treated rows for public nursery schools; treated rows of that census year for Figure 3), computed over the anchor's fitted sample. The mapping is exact: the Poisson first-order condition equates fitted and observed totals over these rows, and removed rows contribute zero. The interval is [(1 − e^−lo) ȳ, (1 − e^−hi) ȳ], with ȳ held at its sample value. The cell's alternative is this level effect; its anchor is the linear coefficient.
- **Gates.** G0, G1; `convStatus` true.
- **Fallback F1 (`public_nursery` only).** Anchor and Poisson fit both re-estimated with impossible size-control values replaced by the minimal repair of `T1-02`. Trigger: the completed primary Poisson fit fails the convergence gate. The linear predictor contains the size controls, and a value of 3.1 billion can break an exponential mean. If F1 fails, the cell is infeasible (`failed_diagnostics`). No other cell has a fallback; a non-converged fit is infeasible.
- **Standing.** `equally_defensible`. Parallel trends in levels and in ratios cannot generally both hold, and the design privileges neither (Roth & Sant'Anna, 2023, *Econometrica* 91(2)). The paper states its results as percentages.
- **Blinding.** `outcome_blind`.
- **Estimand relation · role.** `same_estimand`: the effect on treated municipalities after the reform, in children, schools or women, through the exact mapping above (D5 resolved for memo A) · core. Assumption: the reform effect is additive in levels.
- **Rule.** Directional, positive, `cell_logic: all`. C1 at 95%, C2-A at 90%.
- **Reported cells.**
  - Proportional effects e^b − 1 beside the paper's percentages.
  - The IHST row: the Poisson coefficient for pupils against the IHST coefficient read as log points. With zeros in the outcome, an IHST coefficient depends on the unit of measurement and is not a percentage effect (Chen & Roth, 2024, *Quarterly Journal of Economics* 139(2)). It is the same Poisson fit as the `pupils` cell, so it does not label a second time (choice B7).
  - Pre-reform Poisson coefficients for the Figure 3 series.
  - Leverage (promoted from the scans): linear anchors for `pupils` and the four Figure 3 series refitted without municipalities above the 99th percentile (type 7) of 1991 census population among fitted municipalities (`changed_estimand`).
- **Not covered.** The gender-gap series can be negative and stay linear.
- **Software.** `fixest`, `data.table`, `haven`.

### T1-07. Direct test of the young-parent difference behind "up to 20%" (S7)

- **Claims.** C2-B: `diff_2001`, `diff_2011`.
- **Threat.** The text infers concentration among young parents from one subgroup being significant and the other not: 58 and 88 women in the top quartile, while the number "did not significantly increase" elsewhere (p. 24). The plotted quantities are subgroup effects from `lincomest` (`figure_a4.do` 113–116). The difference between the subgroups is never tested, and the headline is the largest of twelve estimates (three cut-offs, two years, two definitions of young parents).
- **Anchor.** `figure_a4.do` 6–118 for `attivi_f`: top-quartile status from `xtile` of 1991 `giovani_con_figli` over all non-capital municipalities before the matched restriction; a missing 1991 value is coded as not top quartile (`figure_a4.do` 35), as in the original. The anchor quantity is the top-quartile effect, b(year) + b_qua(year), with its 90% interval.
- **Single change.** The evidence becomes the interaction coefficient b_qua(2001), b_qua(2011): the top-quartile effect minus the effect elsewhere, from the same fit, with its 90% interval.
- **Gates.** G1. Coding gate: the rerun reproduces the printed 58 and 88 within the Axis A tolerance. If it does not, the discrepancy is reported and the difference is still read from the reproduced model; the specification does not change.
- **Fallbacks.** None.
- **Standing.** `correction`. A significant and a non-significant estimate do not establish a difference; the valid test of "larger in" is the interaction (Gelman & Stern, 2006, *The American Statistician* 60(4)).
- **Blinding.** `outcome_blind`.
- **Estimand relation · role.** `same_estimand`: the contrast the text asserts, on the same municipalities and scale · core.
- **Rule.** Directional, positive, 90%, `cell_logic: all`. With the anchor defined as the top-quartile effect, the margin means: the difference is at least half the top-quartile effect, that is, the effect elsewhere is at most half as large. This is the plan's reading of "much larger".
- **Reported cells.**
  - The six cut-off × year differences (median, tertile, quartile) with Bonferroni intervals (each at 1 − 0.10/6) and Holm p-values.
  - The differences with seed-clustered and 95% intervals. The label is conditional on municipality clustering.
  - Denominators (memo C): the printed 12.9% and 19.6% reconstructed as the top-quartile effect over the pooled pre-reform mean of the Table 3 sample (448.60); the same effects over the pre-reform mean of top-quartile municipalities only. Reported with the locked rounding comparison: does each percentage round to its printed value at one decimal, and does the larger round to 20%? (`changed_estimand`.)
  - The count of municipalities whose missing 1991 moderator was coded as not top quartile, by arm.
  - The same model for `occupati_f`. The conclusion says "female employment increased by up to 20%" (p. 33), but Figure A4 models the labour force only. This outcome was not analysed by the paper and is a diagnostic.
- **Code observation.** `figure_a4.do`, `figure_a8.do` and `figure_a9.do` request 90% intervals in `lincomest` but plot the `min95`/`max95` columns of `parmest`. The plan uses 90% and reports 95%.
- **Software.** `fixest`, `data.table`, `haven`.

### T1-08. Continue the pre-reform differential trend (S8)

- **Claims.** C2-A: `lf_2001`, `lf_2011`, `emp_2001`, `emp_2011`, `gap_emp_post`.
- **Threat.** Every C2-A estimate assumes the two arms would have kept a zero differential trend for twenty years after 1991. The support is a joint pre-test (p = 0.93 for women in the labour force, Table 3) whose coefficients have standard errors of 5.6 to 17.8 against effects of 15 and 23. That uncertainty is not carried into the post-reform contrasts.
- **Anchor.** Figure 3: d(2001), d(2011) for each series, with 90% intervals.
- **Single change.** The counterfactual differential path. With d(1991) = 0 by construction, the pre-reform slope is s = [−20 d(1951) − 10 d(1961) + 10 d(1981)] / 1000, the least-squares slope of the five pre-reform coefficients on calendar year. The alternative is d(1991 + h) − h × s for h = 10 and 20. Each interval comes from the full linear contrast and the joint clustered covariance, including the covariance between slope and post-reform coefficient. `gap_emp_post` is the sign-reversed average of the two adjusted coefficients for `diff_m_f_occupati`.
- **Gates.** G0, G1; all four pre-reform coefficients estimated.
- **Fallbacks.** None. A shorter pre-period is not substituted; an unidentified pre-reform coefficient makes the cell infeasible (`nonidentified`).
- **Standing.** `equally_defensible`, not a stress test (D6). The adjusted estimator is unbiased when trends are parallel and also when they differ linearly, so it rests on a weaker assumption at a cost in variance. No consensus requires it, and extrapolating forty years of slope over twenty more is itself contestable.
- **Blinding.** `outcome_blind`.
- **Estimand relation · role.** `same_estimand` · core. Assumption: zero differential trend after 1991.
- **Rule.** Directional, positive, 90%, `cell_logic: all`.
- **Reported cells.** The slope and its standard error for each series; the adjusted coefficients for `diff_m_f_attivi` and for each gap year.
- **Software.** `fixest`, `data.table`, `haven`.

### T1-09. Direct, in-support test of moderation by political competition (S9)

- **Claims.** C4: `lf_2001`, `lf_2011`, `emp_2001`, `emp_2011` (here: the moderation contrasts for `attivi_f` and `occupati_f`).
- **Threat.** Figure A9 evaluates the treatment effect at 0 and at 3 mean mayoral terms and draws an interval for each (`figure_a9.do` 55–58). `mean_term` ranges from 1 to 2.5 in the released file. Two conditional effects with separate bands do not test their difference, and both sit outside the data.
- **Anchor.** `figure_a9.do` 4–59, with all four nuisance terms and the code's handling of missing `mean_term` (rows dropped). The anchor contrast is the original comparison per term: (effect at 0 − effect at 3) / 3 = −b, where b is the coefficient on treatment × `mean_term` × year, with its 90% interval.
- **Single change.** The reported contrast: effect at one term minus effect at two terms, (a + b) − (a + 2b) = −b, from the same fit. Anchor and alternative coincide numerically; the check reads the test the original model implies and confirms it lies inside the data.
- **Gates.** G1. Support: in the fitted sample, `mean_term` values of 1 or below and of 2 or above are both observed in each arm. If not, the cell is infeasible (`insufficient_data`). The count of municipalities by `mean_term` and arm is reported.
- **Fallbacks.** None. No alternative moderator, cut-point or reduced nuisance set.
- **Standing.** `equally_defensible` (D11, memo C). Plotting conditional effects is legitimate, and the main text does not say that moderation was inferred from the two bands alone; the Online Appendix is not in the packet.
- **Blinding.** `outcome_blind`.
- **Estimand relation · role.** `same_estimand` · core, for the labour component of C4.
- **Rule.** Directional, positive (a larger effect with fewer terms), 90%, `cell_logic: all`. Because anchor and alternative coincide, a cell reads `holds` when the interval excludes zero in the claimed direction and `weakened_uncertain` when the estimate is in the claimed direction but the interval includes zero. If the rerun interaction points the other way, the engine has no benchmark and returns `indeterminate` ("the rerun anchor does not lie in the claimed direction"), whatever the interval; the report then states that the original model's own interaction does not point the claimed way, and whether its interval excludes zero. The check therefore cannot read `does_not_hold`, and C4 can read Qualified or Indeterminate but not Fragile. No fixed margin exists that would make a stricter rule executable.
- **Reported cells.**
  - Seed-clustered and 95% intervals. The label is conditional on municipality clustering.
  - The original effects at 0 and 3 terms.
  - Table A10 interaction slopes (`table_a10.do` 27, 60) as coded, then with one change at a time: size controls as in `T1-02` (balance-sheet columns); an indicator for 1991 population above 15,000 and its interaction with treatment in the runoff columns. The runoff measures are zero for 94.5–96% of rows. Memo B attributes this to a statutory population threshold for two-round elections; neither the paper nor the codebook documents it (verification item V5), so this cell is a diagnostic resting on the schema.
  - Each moderator regressed on Near targets in the Table 5 panel C and Figure 3 specifications (post-treatment moderator diagnostic).
- **Code observation.** `table_a10.do` 64–67 overwrite the moderator's mean and standard deviation with those of the outcome in the census columns.
- **Software.** `fixest`, `data.table`, `haven`.

---

## (c) How labels aggregate

Each cell gets a label from the directional rule. A leg takes the weakest label among its cells (`cell_logic: all` throughout, from each claim's own logic). An infeasible cell counts as `indeterminate`. Claim labels follow `rubrics/verdict_calibration.md`, first match:

1. no core leg, or all infeasible → Untested;
2. a correction `does_not_hold` → Not supported;
3. an equally defensible leg `does_not_hold` → Fragile;
4. a correction `indeterminate`, or every core leg → Indeterminate;
5. any core leg other than `holds`, or any unresolved threat → Qualified;
6. otherwise Robust.

| Claim | Corrections (core) | Equally defensible (core) | Separate | Best possible label |
|---|---|---|---|---|
| C1 | `T1-01`, `T1-02` | `T1-03`, `T1-04`, `T1-06` | `T1-05` | Qualified (unresolved threats) |
| C2-A | `T1-01` | `T1-03`, `T1-04`, `T1-06`, `T1-08` | — | Qualified |
| C2-B | `T1-07` | — | — | Qualified |
| C3 | — | — | — | Untested (restricted data) |
| C4 | — | `T1-09` | — | Qualified (worst: Indeterminate) |

Consequences worth stating before any result exists:

- `T1-01` cannot yield `does_not_hold`, because its estimates equal the anchors; it can make C1 or C2-A Qualified or Indeterminate. `T1-09` cannot either, for the reason given in its rule; C4 reads Qualified or Indeterminate.
- Each equally defensible core check tests a different assumption of the same claim: province-level shocks (`T1-03`), comparability across matched pairs (`T1-04`), additive functional form (`T1-06`), zero differential trend (`T1-08`).
- Each label is conditional on what its check leaves in place. `T1-02` to `T1-09` keep municipality clustering; `T1-01`, `T1-02`, `T1-04` to `T1-09` keep region-year effects; all but `T1-06` keep the linear levels model.
- C1 and C2-A carry a core `prior_informed` correction, so their scope sentences disclose that one check is not outcome-blind to prior published results.

---

## (d) Contested choices (Axis B)

| ID | Original choice | Alternative | Provisional position | What would change it |
|---|---|---|---|---|
| B1 | Cluster by municipality although treatment is assigned jointly to a seed's neighbours | Cluster by seed | Inferior | Equally defensible if assignment groups prove nearly all singletons in the fitted samples, so the two levels coincide |
| B2 | Linear controls for post-reform administrative population and area that contain impossible values | 1991 census population and area | Inferior | Error if a value beyond the physical bounds enters a fitted sample. Equally defensible if no impossible value of either kind enters any fitted sample; the report must then say that the correction rested on the timing argument alone |
| B3 | Region-year effects as the primary comparison although provinces predict adjacency | Province-year effects | Equally defensible | Original preferred if most treated rows lie in province-years with a single arm, so the alternative discards most of the design |
| B4 | Treated and control municipalities pooled across matched pairs | Pair-by-year effects | Equally defensible | Original preferred if fewer than 85% of pairs contain both arms |
| B5 | Census nursery regressions without the Section 2 trend terms | Trend terms added | Equally defensible | Error if the Online Appendix or the replication README states that panel B includes them |
| B6 | Linear levels models for skewed counts, read as percentages of a pooled mean | Poisson pseudo-maximum likelihood | Equally defensible | Inferior if the rerun shows the linear estimates are carried by the largest 1% of municipalities |
| B7 | IHST of a count with zeros read as log points | Poisson coefficient | Inferior | Equally defensible if the fitted sample contains no zeros |
| B8 | Concentration among young parents inferred from subgroup-specific significance | Interaction coefficient | Inferior | Equally defensible if the Online Appendix reports the interaction test as the basis of the statement |
| B9 | Zero differential trend after 1991; pre-trend uncertainty not propagated | Linear continuation of the pre-reform slope | Equally defensible | Inferior if a monotone pre-reform drift is visible across all four pre-reform coefficients of a series |
| B10 | Moderation shown as conditional effects at 0 and 3 mayoral terms, outside the observed 1–2.5 | Direct contrast between 1 and 2 terms | Equally defensible | Inferior if the Online Appendix infers moderation from the two bands alone |

Positions rest on method and design. A moved estimate is not a reason to change one; B6 and B9 name descriptive facts about leverage and pre-reform coefficients, not post-reform results.

---

## (e) Considered, not run

### External candidates

All ten are `outcome-blind`. None is adopted as a check.

| ID | Answer | Reason |
|---|---|---|
| X-01 | Cut; partly covered | The code confirms the concern: Table 4 regresses on tonnage over both arms, and control municipalities carry zero tonnage (`table_4.do` 12–34; the schema records zero for 46% of `log_ton_bombs_layer_match` values). But no focal or documented secondary claim rests on Table 4, and the first stage is estimated directly in Table 5 panel A, so the check fails the flip test. Overlap between arms and multiple neighbours are handled by the `T1-01` coding counts and the unresolved assignment threat. Recorded as a code observation. |
| X-02 | Cut | Arithmetic on printed Table 4 prose. It involves no analytic choice in the code and no focal claim. Noted for the report as a paper-only observation. |
| X-03 | Limit the data cannot test | The statutory transfer offset is institutional description. The release has no data that separate mechanical from chosen resources. It bears on SC1, not on a focal claim. |
| X-04 | Cut | The C1 cells use the 1991 census baseline or post-only data, and C2 uses 1991. Only the first-stage rows pool 1992 into the pre-period, and they are reported components. The check fails the flip test for the focal claims. The description of the 1992 levy is outside the data. |
| X-05 | Limit the data cannot test | Co-exposure of the 2001 and 2011 census waves to later local tax changes. No surcharge adoption or receipts data are released. Entered in `unresolved_threats` for C2-A. |
| X-06 | Already covered by a memo | Memo C (scan item 2, proposal C-2) raised the gap between the has-nursery indicator and the public-school count. The shortlist kept it as a descriptive gate in `S2`; `T1-02` reports the cross-tabulation by arm and year, and every fit reports row flow by arm and year. |
| X-07 | Limit the data cannot test | Sequence of capacity and enrolment, and substitution from private places. Provision is observed only after 1998 and private enrolment only in 2011. Already in `unresolved_threats` for C1. |
| X-08 | Limit the data cannot test | Efficiency is an interpretation of spending shares and revenue per worker (SC2). The release has no unit costs or service quality. No focal claim. |
| X-09 | Limit the data cannot test | The elasticity (SC10) is a ratio of two reduced-form responses, and no exposure contrast separates childcare from the household tax burden. Listed under what no check can test. |
| X-10 | Limit the data cannot test | Concerns C3, whose INPS data are restricted. |

### Proposals from the memos and the shortlist

| Proposal | Source | Reason not run |
|---|---|---|
| Has-nursery indicator against a count-derived indicator, as a check | C-2 | Diagnostic that cannot change a label; kept as the descriptive gate in `T1-02`. What `have_asilo` measures is a construct limit. |
| Regional wild cluster bootstrap (20 regions) | B-2 cell D | Regions are not the assignment level and do not predict treatment (fn. 25). A harsh bound that could not change a label; `prior_informed`. `T1-01` reports province clustering. |
| Decile-by-year size controls in panel C | B-3 cell A | Variant of the control choice `T1-02` already changes. |
| Dropping rows with impossible control values | A-P3 cell (b) | Replaced by interpolation, which keeps the anchor rows. |
| `log1p` rate fallback for the Poisson model | B-4 gate 2 | Reintroduces a zero-sensitive transform. |
| 1992 national-election proxies for competition | B-5 cell C | A different construct; a measure–construct mismatch is carried as a limit, not repaired with a new model. |
| Runoff regressions among municipalities above 15,000 residents | B-5 cell D | Variant of the threshold control reported in `T1-09`, on a different and small population. |
| Westfall–Young rerun; the `table_a8.do` absorb error | A 9, B 7, C 9 | C1 is a conjunction, so a multiplicity adjustment cannot weaken it. The coding error (`table_a8.do` 14 absorbs `pro_com` twice and omits province-year effects) touches only the first stage and SC1. Code observation. |
| Few-cluster inference for the ESS corroboration (SC8) | B 14, C 14 | Secondary corroboration; no result would change a focal claim. |
| Equivalence or Bayes-factor tests of the absence claims | A, B 13, C | No defended smallest effect of interest or prior. |
| IHST row as its own correction leg | A-P2 | Same Poisson fit as the `pupils` cell of `T1-06`; a second leg would count one result twice. Reported, with choice B7. |
| Service-moderation leg for C4 (Table A10) | B-5 | Table A10 is not in the packet, so no printed anchor fixes which of the ten proxy-by-outcome slopes the claim rests on; requiring all or any would be an invented rule. Slopes are reported in `T1-01`, `T1-05` and `T1-09`. |
| Joint interval for the estimate minus half the anchor | plan author | Allowed by the contract, but proposed by no memo, and its effect on a printed comparison (`T1-03`, C1) can be gauged from the paper. Locking it would be a choice made with the result in view. |

---

## (f) Dissent

| Point | Resolution |
|---|---|
| D1. Blinding of `T1-01` (memo A: `prior_informed`; memo B: `outcome_blind`) | `prior_informed`. Two memos acknowledge the prior report's influence. As a correction the check stays core. |
| D2. Level that labels `T1-01` (memo A: seed; memo B: the weaker of pair and province) | Seed. Only the assignment level is covered by the correction argument; province clustering addresses spatial dependence, a different question. Pair, province, two-way and Conley intervals are reported. Memo B's position stands as dissent. |
| D3. Standing and repair in `T1-02` (memos A, B: correction with 1991 values; memo C: equally defensible, interpolate impossible values only) | Correction, labelled by the 1991 values; memo C's repair is reported and isolates the data error. The shortlist's proviso (impossible values must enter a fitted sample) cannot be verified before the lock. The correction is argued on both defects, and choice B2 states what the report must say if the fitted samples contain no impossible value. Memo C's dissent stands: in that case the label would rest on the timing argument alone. |
| D3, altitude (memo B bundles altitude into the core leg) | Not bundled; it is a second change and is reported as its own cell. |
| D4. Standing of the trend restoration in `T1-05` (memo B: correction, core; memo A: equally defensible, separate) | Equally defensible, hence separate. Section 2.2 limits the trend terms to outcomes with several pre-reform observations, so the code does not demonstrably depart from the Methods. Memo B's dissent stands. |
| D5. Estimand relation of the level rows in `T1-06` (memo A: same estimand by exact mapping; memo B: changed estimand) | Same estimand, labelled on the level scale through the exact mapping. Memo B's changed-estimand cell (per-child rate) is a different quantity and is reported in `T1-05`. |
| D6. `T1-08` (memo C: core; memo A dropped it) | Equally defensible, core. Memo A's reason forecast the result. The adjusted estimator rests on a weaker assumption, so it is not a harsh bound. |
| D7. Margin (memos A, B: half the anchor; memo C: zero) | Half the rerun anchor, descriptive. The contract rejects a zero margin. Under memo C's rule no cell could read `weakened_smaller`, and `does_not_hold` would require an interval wholly in the opposite direction. |
| D8. Inference level (memos A, C: the authors' level per output; memo B: 95% throughout) | The authors' level per output, with the other reported, so that a changed criterion is not mistaken for a changed estimate. |
| D9. Splitting C2 (memo A) | Split into C2-A and C2-B. |
| D10. `T1-03` and `T1-04` as one assumption or two | Two. Province-year effects absorb local shocks; pair-year effects restrict the comparison to a target's own matched control. Both are core. |
| D11. Scope and standing of C4 in `T1-09` (memo B: correction, services and labour; memo C: equally defensible, labour only; memo A: C4 is self-described as suggestive) | Equally defensible, labour component. Memo B's control and threshold changes are reported one at a time. |
| Required C1 rows (memo A: six; shortlist lists seven) | Six. The IHST row restates the pupils result and is reported. |
| Gender-gap cell (memos B, C: both years required) | The post-reform average, because the text gives no year for the gap; both years are reported. Figure 3(f) was inspected when making this choice: both post-reform points are negative and the 2001 interval ends close to zero. |
| Relocated reported cells | The per-child rate cell (shortlist: `S6`) and the Table A10 trend cell (shortlist: `S9`) are reported in `T1-05`, so that `T1-06` and `T1-09` remain outcome-blind. |

### Verification items from the shortlist

- **V1.** Confirmed for memo B: both adjacent-municipality columns of the balance table absorb matched-pair effects (`table_3.do` 28–29, 33–34, 51–52, 56–57).
- **V2.** The seed identifier can be built from the pair code and the arm indicator (see `T1-01`). `pro_com_bombed_layer` (692 values, non-missing for 62% of rows) covers neighbours of any targeted or matched municipality and is not used.
- **V3.** Not verifiable before the lock; no data may be run. Handled by the descriptive gate in `T1-02` and choice B2.
- **V4.** Confirmed: `spe_tot_cap` is observed from 1990 (0.24% missing over 1990–2010).
- **V5.** Not documented in the paper or codebook. The threshold cell in `T1-09` is a diagnostic resting on the schema.
