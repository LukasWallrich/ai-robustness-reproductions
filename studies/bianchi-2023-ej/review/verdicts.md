# Verdicts: Bianchi, Giorcelli & Martino (2023), *The Economic Journal*

**Article:** Nicola Bianchi, Michela Giorcelli, and Enrica Maria Martino (2023), "The Effects of Fiscal Decentralisation on Publicly Provided Services and Labour Markets," *The Economic Journal* 133(653), 1738–1772 (`doi:10.1093/ej/uead022`; replication deposit `doi:10.5281/zenodo.7668245`).  
**Engine verification:** `verdict_engine.py verdicts --study .` agrees exactly with all 56 hand-computed cells, 13 legs, and 5 claim labels (`results/verdicts.json`, `review/step4_code_audit.md`).

---

## Axis A: Reproduction of Reported Values (`anchor_mode: translated`)

Original Stata 17 `.do` scripts were **faithfully translated into R 4.6.1** (`haven` 2.5.5, `data.table` 1.18.6.1, `fixest` 0.14.2 with period `reghdfe` CR1 degrees-of-freedom scaling) rather than executed natively in Stata; software-level estimator and finite-sample DOF conventions are documented in `analysis/01_anchor/PATCHES.md` and `analysis/04_tier2/concordance_causes.yaml`.

Across 112 locked targets (`results/concordance.json`, `reproduction_scope: "partial"`):

- **Computable targets (`paper_vs_anchor`):** **86 of 100 Exact**, **5 Minor deviation**, **9 Material discrepancy**, **0 Unquantified**, **0 Not reproducible**.
- **Restricted/exempted data (`restricted_data`):** **11 targets** (Table 1D sample counts and all p. 29/p. 31 INPS worker-level estimates) depend on `social_security.dta`, which was granted an editorial exemption by *The Economic Journal* (p. 1738) and is accessible only on-site at INPS in Rome.
- **Unavailable source record (`source_unavailable`):** **1 target** (`txt_p33_femaleemp_upto_pct`): the conclusion (p. 33) reports female employment rising "by up to 20%", whereas the deposited `figure_a4.do` estimates female labour-force participation (`attivi_f`) only.
- **Unquantified stochastic noise:** **0 targets** (all target estimators are deterministic).
- **Non-reproducing computable blocks (14 targets):**
  - *Table 5 nursery-pupil SEs (2 targets):* Printed SEs (`0.746` region-year, `0.775` province-year) diverge from both the translated anchor (`0.637`, `0.766`) and the authors' own deposited Stata workbook `table_5.xls` (`0.637`, `0.766`; `results/tier2/T2-03.json`). Cause in the published table remains unresolved.
  - *Control municipality count (1 target):* The article states 1,058 distant control municipalities (p. 15); both `data_maps.dta` and `census_8mila.dta` contain 1,057 (unresolved).
  - *Prose summaries (11 targets):* Equal-year vs pooled fiscal averages (`txt_p18_revlocaltax_eur`, `txt_p18_revtransfers_eur`; pooled coefficients `12.32` and `-19.36` round to printed `12` and `-19`), unrounded vs rounded numerator for top-quartile percentages (`txt_p24_womenlf_topq_{2001,2011}_pct`; `58/448.6 = 12.9%` and `88/448.6 = 19.6%`), and unresolved prose calculations for pre-trend maximum (`txt_p15_womenlf_prenonlinear_max_{b,pct}`), Table A7 standardised spending range (`txt_p21_welfare_education_police_{lo,hi}_sd`), and Figure A6 employment-rate summaries (`txt_p25_shareempwomen_*`).
- **Independent clean-room recode (`paper_vs_recode` / `anchor_vs_recode`):** 31/101 Exact against the paper (15/100 exact machine agreement with anchor). Retrospective diagnostics (`results/tier2/T2-01.json`, `T2-02.json`, `T2-03.json`) confirm that the recode divergences stem from implementing the Methods prose literally (adding `alt_year + rural_year + pop_year` to Table 5 panels B and C, building the young-parent quartile on matched municipalities rather than all non-capitals, and using `fixest` non-nested DOF).

---

## Axis B: Contested Original Choices

Positions rest strictly on method and design (not on whether an estimate moved). One choice (`B2`) changed from its provisional position because its locked `would_change_if` trigger was met.

| ID | Original choice | Alternative | Provisional → Final | Basis |
|---|---|---|---|---|
| **B1** | Cluster SEs by municipality (`pro_com`) | Cluster by assignment group (`seed_id`) | Inferior → **Inferior** | Treatment is assigned jointly to all neighbours of each target or matched municipality; only 58 of 593 seed groups (9.8%) are single municipalities (mean 4.09, max 15). Assignment-level clustering is required (Abadie et al., 2023). |
| **B2** | Post-reform administrative population & area controls containing impossible values (Panel C) | 1991 census population & area | Inferior → **Error** | Locked `would_change_if` triggered: every fitted Panel C sample contains impossible values (`11–12` rows with `popolazione_residente == 0`; `65–92` rows with `superficie_ha <= 0` or `> 200,000` ha, up to `10,225,865` ha, including municipality `61077` exceeding `427,000` ha in every observed year), and both fields are post-reform despite 1991 census equivalents existing in the release. |
| **B3** | Region-year FE despite province-level imbalance | Province-year FE | Equally defensible → **Equally defensible** | Only 16.4%–20.1% of treated rows sit in one-arm province-years (not "most"), so both represent a legitimate bias–variance trade-off. |
| **B4** | Pool treated and control arms across matched pairs | Matched-pair-by-year FE | Equally defensible → **Equally defensible** | 279 of 314 matched pairs (88.9% ≥ 85%) contain both arms across fitted samples; conditioning on strata and pooling matched samples are both standard. |
| **B5** | Omit `alt_year`, `rural_year`, `pop_year` from Table 5 panel B | Add all three trend terms | Equally defensible → **Equally defensible** | Neither the article (Section 2.2, p. 11) nor the replication README promises those terms for single-pre-wave outcomes; both are defensible parallel-trend conditioning choices. |
| **B6** | Linear levels models for skewed counts | Poisson PML mapped to counts | Equally defensible → **Equally defensible** | Excluding the top 1% of municipalities by 1991 population retains 62.5%–100.6% of full-sample linear estimates (all positive and excluding zero); neither additive nor multiplicative parallel trends is privileged by the design. |
| **B7** | IHST of a count with zeros read as log points | Poisson PML log coefficient | Inferior → **Inferior** | 1,064 of 7,277 fitted rows (14.6%) are zeros; with zeros, IHST depends on units and is not a log-point effect (Chen & Roth, 2024). |
| **B8** | Infer subgroup concentration from one significant and one non-significant effect | Direct interaction test | Inferior → **Inferior** | `figure_a4.do` computes only separate subgroup linear combinations without testing their difference (Gelman & Stern, 2006). |
| **B9** | Assume zero differential trend after 1991 without propagating pre-trend uncertainty | Linear continuation of pre-reform slope | Equally defensible → **Equally defensible** | None of the three focal C2-A series shows a monotone pre-reform drift (joint pre-trend `p >= 0.91`, slopes `p >= 0.82`); zero trend and 20-year linear extrapolation are both contestable. |
| **B10** | Plot conditional effects at 0 and 3 mayoral terms (outside observed 1–2.5) | Direct contrast between 1 and 2 terms | Equally defensible → **Equally defensible** | The Online Appendix is absent, so whether moderation was inferred solely from the two bands cannot be verified; the underlying linear interaction slope is identical. |

---

## Axis C: Claim-by-Claim Verdicts

Every executable check compares the rerun anchor (`b0`) and alternative (`b1`) on one locked confidence threshold (95% for C1; 90% for C2-A, C2-B, C4) against a descriptive benchmark of half the rerun anchor estimate (`δ = 0.5 × b0`, "below half the estimate in this sample").

### Claim C1 — Nursery provision and enrolment expansion → **Qualified**

- **Claim:** After 1993, municipalities more exposed to local property taxation expanded municipal services, in particular nursery provision and enrolment (pp. 1, 22–23, 33).
- **Label & scope:** **Qualified** (`availability: open`, `basis: computed`). Withstood 4 of 5 core checks: assignment-group clustering (`T1-01`, `holds`), 1991 census size controls (`T1-02`, `holds`), matched-pair-by-year FE (`T1-04`, `holds`), and Poisson PML (`T1-06`, `holds`). Weakened on province-year FE (`T1-03`, `weakened_uncertain` on `nursery_spend` and `public_nursery`). Not testable here: post-only provision data (1998–2010), single pre-reform enrolment wave (1991), unverifiable target/matching assignment, and capacity-to-enrolment sequencing/private substitution. *Includes 1 prior-critique correction (`T1-01`, not outcome-blind to prior published results).* Effect size judged against a descriptive half-anchor benchmark.
- **Axis A (claim targets):** 16/17 Exact, 1 Material discrepancy (`t5_pupils_ry_se`, where the translated anchor matches the deposited workbook `0.637` vs printed `0.746`).
- **Preferred analyses:** `T1-01` (seed-level clustering) and `T1-02` (1991 census size controls) improve directly on inferior/erroneous original choices (`B1`, `B2`); both preserve positive, statistically distinguishable estimates across every required outcome.

| Check (role · standing) | Cell (95% CI) | Rerun anchor `b0` [95% CI] | Alternative `b1` [95% CI] | Margin `δ` | Cell label |
|---|---|---:|---:|---:|---|
| `T1-01` (core · correction · `prior_informed`) | `pupils` | 2.475 [1.225, 3.725] | 2.475 [1.005, 3.945] | 1.237 | `holds` |
| | `share_below3` | 1.122 [0.184, 2.061] | 1.122 [0.068, 2.177] | 0.561 | `holds` |
| | `share_pop` | 0.039 [0.023, 0.056] | 0.039 [0.018, 0.061] | 0.020 | `holds` |
| | `has_nursery` | 0.054 [0.026, 0.083] | 0.054 [0.020, 0.088] | 0.027 | `holds` |
| | `nursery_spend` | 0.178 [0.050, 0.305] | 0.178 [0.017, 0.338] | 0.089 | `holds` |
| | `public_nursery` | 0.052 [0.022, 0.082] | 0.052 [0.016, 0.088] | 0.026 | `holds` |
| `T1-02` (core · correction) | `has_nursery` | 0.054 [0.026, 0.083] | 0.051 [0.023, 0.080] | 0.027 | `holds` |
| | `nursery_spend` | 0.178 [0.050, 0.305] | 0.166 [0.039, 0.293] | 0.089 | `holds` |
| | `public_nursery` | 0.052 [0.022, 0.082] | 0.041 [0.012, 0.070] | 0.026 | `holds` |
| `T1-03` (core · eq. def.) | `pupils` | 2.475 [1.225, 3.725] | 2.774 [1.271, 4.277] | 1.237 | `holds` |
| | `share_below3` | 1.122 [0.184, 2.061] | 1.376 [0.262, 2.490] | 0.561 | `holds` |
| | `share_pop` | 0.039 [0.023, 0.056] | 0.039 [0.020, 0.058] | 0.020 | `holds` |
| | `has_nursery` | 0.054 [0.026, 0.083] | 0.042 [0.011, 0.073] | 0.027 | `holds` |
| | `nursery_spend` | 0.178 [0.050, 0.305] | 0.045 [-0.082, 0.172] | 0.089 | `weakened_uncertain` |
| | `public_nursery` | 0.052 [0.022, 0.082] | 0.005 [-0.027, 0.036] | 0.026 | `weakened_uncertain` |
| `T1-04` (core · eq. def.) | `pupils` | 2.475 [1.225, 3.725] | 2.761 [1.627, 3.895] | 1.237 | `holds` |
| | `share_below3` | 1.122 [0.184, 2.061] | 1.425 [0.438, 2.412] | 0.561 | `holds` |
| | `share_pop` | 0.039 [0.023, 0.056] | 0.050 [0.033, 0.068] | 0.020 | `holds` |
| | `has_nursery` | 0.054 [0.026, 0.083] | 0.077 [0.046, 0.107] | 0.027 | `holds` |
| | `nursery_spend` | 0.178 [0.050, 0.305] | 0.260 [0.115, 0.405] | 0.089 | `holds` |
| | `public_nursery` | 0.052 [0.022, 0.082] | 0.085 [0.051, 0.119] | 0.026 | `holds` |
| `T1-06` (core · eq. def.) | `pupils` (mapped) | 2.475 [1.225, 3.725] | 1.651 [0.168, 3.009] | 1.237 | `holds` |
| | `public_nursery` (mapped) | 0.052 [0.022, 0.082] | 0.072 [0.033, 0.105] | 0.026 | `holds` |
| *`T1-05` (separate · eq. def. · `prior_informed`)* | `pupils` | 2.465 [1.205, 3.726] | 1.199 [0.053, 2.346] | 1.233 | `weakened_smaller` |
| | `share_below3` | 1.123 [0.179, 2.067] | 0.004 [-0.854, 0.863] | 0.561 | `weakened_uncertain` |
| | `share_pop` | 0.041 [0.024, 0.057] | 0.004 [-0.010, 0.019] | 0.020 | `does_not_hold` |

- **Separate/reported context (never alters registered label):** Adding `alt_year + rural_year + pop_year` (`T1-05`, `prior_informed` and `separate`) reduces `pupils` below half the sample anchor (`1.199`) and pushes `share_below3` (`0.004`) and `share_pop` (`0.004`, 95% CI excluding half the anchor) to near zero, driven chiefly by `pop_year` (confirming Chavez, 2026); the Poisson per-child enrolment rate ratio is `1.069` (95% CI `[0.993, 1.151]`). Adding `altitudine_minima` in `T1-02` reduces `nursery_spend` to `0.096` `[-0.032, 0.223]`. Cross-tabulating `have_asilo` against `strutture_asilo > 0` shows 7,775 rows with `have_asilo == 1` and zero recorded public nurseries.
- **Files used:** `results/tier1/T1-{01,02,03,04,05,06}.json`, `results/concordance.json`, `results/tier2/T2-{01,03}.json`.

---

### Claim C2-A — Women's labour-force participation, employment, and gender gap → **Qualified**

- **Claim:** Women's labour-force participation and employment rose in 2001 and 2011, narrowing the male–female employment gap (pp. 1, 24).
- **Label & scope:** **Qualified** (`availability: open`, `basis: computed`). Withstood **0 of 5** core checks across all five required cells: assignment-group clustering (`T1-01`, `weakened_uncertain`), province-year FE (`T1-03`, `weakened_uncertain`), matched-pair-by-year FE (`T1-04`, `weakened_uncertain`), Poisson PML (`T1-06`, `weakened_uncertain`), and linear pre-trend continuation (`T1-08`, `indeterminate`). Not testable here: unverifiable target/matching assignment, confounding post-1993 municipal tax changes (1999 surcharge, 2008 exemption), headcounts without a male-rate comparator, and isolating childcare from other services or tax burdens. *Includes 1 prior-critique correction (`T1-01`, not outcome-blind to prior published results).* Effect size judged against a descriptive half-anchor benchmark.
- **Axis A (claim targets):** 7/7 Exact.
- **Preferred analysis:** `T1-01` (seed-level clustering) corrects municipality-level clustering (`B1`); under it, four of five cells hold at 90% while `emp_2011` (`18.07`, 90% CI `[-0.15, 36.30]`) narrowly crosses zero.

| Check (role · standing) | Cell (90% CI) | Rerun anchor `b0` [90% CI] | Alternative `b1` [90% CI] | Margin `δ` | Cell label |
|---|---|---:|---:|---:|---|
| `T1-01` (core · correction · `prior_informed`) | `lf_2001` | 15.302 [3.916, 26.687] | 15.302 [2.625, 27.978] | 7.651 | `holds` |
| | `lf_2011` | 22.780 [4.660, 40.900] | 22.780 [1.761, 43.799] | 11.390 | `holds` |
| | `emp_2001` | 13.212 [4.252, 22.173] | 13.212 [2.870, 23.555] | 6.606 | `holds` |
| | `emp_2011` | 18.072 [2.438, 33.706] | 18.072 [-0.153, 36.297] | 9.036 | `weakened_uncertain` |
| | `gap_emp_post` | 15.624 [4.608, 26.639] | 15.624 [1.059, 30.188] | 7.812 | `holds` |
| `T1-03` (core · eq. def.) | `lf_2001` | 15.302 [3.916, 26.687] | 16.371 [1.792, 30.951] | 7.651 | `holds` |
| | `lf_2011` | 22.780 [4.660, 40.900] | 23.427 [0.316, 46.538] | 11.390 | `holds` |
| | `emp_2001` | 13.212 [4.252, 22.173] | 15.632 [3.934, 27.329] | 6.606 | `holds` |
| | `emp_2011` | 18.072 [2.438, 33.706] | 20.345 [0.298, 40.391] | 9.036 | `holds` |
| | `gap_emp_post` | 15.624 [4.608, 26.639] | 7.148 [-7.270, 21.567] | 7.812 | `weakened_uncertain` |
| `T1-04` (core · eq. def.) | `lf_2001` | 15.302 [3.916, 26.687] | 9.967 [-2.286, 22.221] | 7.651 | `weakened_uncertain` |
| | `lf_2011` | 22.780 [4.660, 40.900] | 18.185 [-1.386, 37.757] | 11.390 | `weakened_uncertain` |
| | `emp_2001` | 13.212 [4.252, 22.173] | 5.256 [-3.830, 14.341] | 6.606 | `weakened_uncertain` |
| | `emp_2011` | 18.072 [2.438, 33.706] | 9.089 [-7.015, 25.193] | 9.036 | `weakened_uncertain` |
| | `gap_emp_post` | 15.624 [4.608, 26.639] | 15.998 [4.978, 27.017] | 7.812 | `holds` |
| `T1-06` (core · eq. def.) | `lf_2001` (mapped) | 15.302 [3.916, 26.687] | 13.363 [-0.477, 26.944] | 7.651 | `weakened_uncertain` |
| | `lf_2011` (mapped) | 22.780 [4.660, 40.900] | 19.400 [-2.510, 40.754] | 11.390 | `weakened_uncertain` |
| | `emp_2001` (mapped) | 13.212 [4.252, 22.173] | 11.292 [0.482, 21.920] | 6.606 | `holds` |
| | `emp_2011` (mapped) | 18.072 [2.438, 33.706] | 14.579 [-4.152, 32.846] | 9.036 | `weakened_uncertain` |
| `T1-08` (core · eq. def.) | `lf_2001` | 15.302 [3.916, 26.687] | 14.623 [2.247, 26.999] | 7.651 | `holds` |
| | `lf_2011` | 22.780 [4.660, 40.900] | 21.423 [0.348, 42.498] | 11.390 | `holds` |
| | `emp_2001` | 13.212 [4.252, 22.173] | 12.546 [2.641, 22.451] | 6.606 | `holds` |
| | `emp_2011` | 18.072 [2.438, 33.706] | 16.739 [-2.447, 35.925] | 9.036 | `weakened_uncertain` |
| | `gap_emp_post` | 15.624 [4.608, 26.639] | 13.947 [-3.687, 31.580] | 7.812 | `indeterminate` |

- **Reported context:** Under `T1-01` Conley 50–250 km spatial SEs and province clustering (`lf_2011` 90% CI `[-0.50, 46.06]`), female labour-force intervals also cross zero; under `T1-04`'s directly matched subsample (`layer1_matched_layer1 == 1`), all C2-A estimates shrink sharply and cross zero (`lf_2001 = 5.77`, `emp_2001 = 3.69`, `gap_emp_post = 3.90`).
- **Files used:** `results/tier1/T1-{01,03,04,06,08}.json`, `manuscript/figures/labour_force.png`, `results/concordance.json`, `results/tier2/T2-03.json`.

---

### Claim C2-B — Concentration in high young-parent municipalities ("up to 20%") → **Qualified**

- **Claim:** The female labour-force effect is much larger in municipalities with a high share of young parents, rising by up to 20% (pp. 3, 24, 33).
- **Label & scope:** **Qualified** (`availability: open`, `basis: computed`). Withstood 1 of 1 core check: direct interaction test (`T1-07`, `holds`). Not testable here: unverifiable treatment/control assignment; Online Appendix Figure A4 is absent beyond the four main-text values. Effect size judged against a descriptive half-anchor benchmark (difference ≥ half the top-quartile effect).
- **Axis A (claim targets):** 3/5 computable Exact, 2 Minor deviation (`txt_p24_womenlf_topq_{2001,2011}_pct`: `13.01%` vs `12.9%` and `19.70%` vs `19.6%`, attributable to rounding the headcount before dividing by `448.60`), plus 1 `source_unavailable` (`txt_p33_femaleemp_upto_pct`).
- **Preferred analysis:** `T1-07` directly tests the top-quartile interaction rather than contrasting separate significance (`B8`).

| Check (role · standing) | Cell (90% CI) | Rerun anchor `b0` (top-Q) [90% CI] | Alternative `b1` (diff) [90% CI] | Margin `δ` | Cell label |
|---|---|---:|---:|---:|---|
| `T1-07` (core · correction) | `diff_2001` | 58.360 [17.446, 99.273] | 57.592 [15.167, 100.018] | 29.180 | `holds` |
| | `diff_2011` | 88.372 [28.007, 148.736] | 87.861 [24.634, 151.089] | 44.186 | `holds` |

- **Reported context:** Seed-clustered 90% intervals for the interaction still exclude zero (`[14.09, 101.10]` in 2001; `[24.68, 151.04]` in 2011). However, dividing the top-quartile effects by the top-quartile subgroup's own pre-reform mean (`541.23` women) instead of the pooled pre-reform mean (`448.60`) yields **10.8%** (2001) and **16.3%** (2011), not 20%. Across the six cut-off × year tests (median, tertile, quartile × 2001, 2011), Bonferroni 90% intervals exclude zero only for the median split (`top2`), and top-quartile Holm-adjusted `p = 0.085`. On female employment (`occupati_f`, unmodelled by the paper), the top-quartile interaction is `+46.45` `[13.34, 79.55]` (2001) and `+68.69` `[14.20, 123.17]` (2011).
- **Files used:** `results/tier1/T1-07.json`, `results/tier1/T1-01.json`, `results/concordance.json`, `results/tier2/T2-{02,03}.json`.

---

### Claim C3 — Age-specific (25–35) entry, re-entry, and reservation-wage mechanism → **Untested**

- **Claim:** Labour-supply effects concentrate among women aged 25–35, who entered work more as their reservation wage fell (pp. 3, 29–33).
- **Label & scope:** **Untested** (`availability: restricted`, `basis: computed`). No eligible check tested this claim: the INPS social-security data (`social_security.dta` and the worker-level source) are exempt from public release and accessible only on-site at INPS in Rome. Untested is not a criticism of the claim.
- **Axis A (claim targets):** 0 computable; 5 of 5 claim targets (and 11 INPS targets overall) marked `restricted_data`.
- **Files used:** `results/concordance.json`, `intake/rights.md`, `original/3 Replication package/MS20210123_README.pdf`.

---

### Claim C4 — Moderation by political competition → **Qualified**

- **Claim:** Service expansion and the female employment effect were larger where political competition was higher (pp. 3–4, 28, 33).
- **Label & scope:** **Qualified** (`availability: open`, `basis: computed`). Labour component withstood 1 of 1 core check: direct in-support interaction contrast (`T1-09`, `holds`). Not testable here: political competition is measured after the 1993 reform (no pre-1993 municipal electoral data released), treatment/control assignment cannot be rebuilt, and Online Appendix Table A10 (service moderation) is absent from the packet and reported without a label. Effect size judged against a descriptive half-anchor benchmark.
- **Axis A (claim targets):** Main text prints no C4 values; the 3 base-effect statistic IDs listed for contract linkage are 3/3 Exact.

| Check (role · standing) | Cell (90% CI) | Rerun anchor `b0` (`-b_int`) [90% CI] | Alternative `b1` (1 vs 2 terms) [90% CI] | Margin `δ` | Cell label |
|---|---|---:|---:|---:|---|
| `T1-09` (core · eq. def.) | `lf_2001` | 115.027 [53.070, 176.984] | 115.027 [53.070, 176.984] | 57.514 | `holds` |
| | `lf_2011` | 141.428 [44.464, 238.391] | 141.428 [44.464, 238.391] | 70.714 | `holds` |
| | `emp_2001` | 86.800 [37.737, 135.863] | 86.800 [37.737, 135.863] | 43.400 | `holds` |
| | `emp_2011` | 107.414 [26.134, 188.694] | 107.414 [26.134, 188.694] | 53.707 | `holds` |

- **Reported context:** Seed-clustered 90% intervals still exclude zero for all four labour interactions (`[45.66, 184.40]`, `[34.11, 248.75]`, `[36.54, 137.06]`, `[18.57, 196.26]`). Crucially, however, only **7 of 2,261 municipalities** (3 control, 4 treated) have `mean_term >= 2`, so the linear 1-vs-2-term contrast is driven by extrapolating a linear slope over narrow support (`1.0–1.8`). In the unlabelled Table A10 service-moderation regressions, neither runoff nor mayoral-term interactions are statistically distinguishable from zero for nursery pupils (`iscritti_nido_2`: `+3.75` `[-0.56, 8.05]` and `-2.63` `[-8.61, 3.34]` at 95%), and the social-spending runoff slope (`+1.94` `[0.01, 3.87]`) crosses zero under seed clustering (`[-0.06, 3.94]`), 1991 size controls (`1.72` `[-0.24, 3.69]`), or a 15,000-resident threshold control (`1.47` `[-0.72, 3.65]`).
- **Files used:** `results/tier1/T1-09.json`, `results/tier1/T1-01.json`, `results/tier1/T1-05.json`, `results/concordance.json`.

---

## Findings Ranked by Belief Update (Including Confirmations)

1. **Women's aggregate labour-supply effects (C2-A) lose precision across every single core robustness check—0 of 5 core checks hold across all outcomes—even though point estimates stay positive.** Under assignment-group clustering (`T1-01`), `emp_2011` crosses zero (`[-0.15, 36.30]` at 90%); under province-year FE (`T1-03`), the gender employment gap falls by more than half and crosses zero (`7.15` `[-7.27, 21.57]`); under matched-pair-year FE (`T1-04`), all four female labour-force and employment series cross zero (`lf_2001 = 9.97`, `emp_2001 = 5.26`); under Poisson PML (`T1-06`), three of four series cross zero; and under linear pre-trend continuation (`T1-08`), `emp_2011` crosses zero and `gap_emp_post` becomes indeterminate (`1.60×` wider CI). A reader should treat the headline aggregate labour-supply claim as substantially less certain than the original municipality-clustered linear specification implies.
2. **Nursery enrolment effects (C1 panel B) are acutely sensitive to the baseline-by-year trend terms used elsewhere in the paper (`T1-05`, separate `prior_informed` check; confirms Chavez, 2026).** Adding `alt_year + rural_year + pop_year` cuts `pupils` by half (`2.47 → 1.20` `[0.05, 2.35]`) and reduces `share_below3` (`1.12 → 0.004` `[-0.85, 0.86]`) and `share_pop` (`0.041 → 0.004` `[-0.010, 0.019]`, `does_not_hold`) to near zero, while `T1-03` (core) already weakens post-only `nursery_spend` (`0.045` `[-0.082, 0.172]`) and `public_nursery` (`0.005` `[-0.027, 0.036]`) under province-year FE. Because `T1-05` is `prior_informed` and `equally_defensible`, it does not alter C1's registered `Qualified` label, but together with the post-only provision window and `have_asilo == 1` vs `strutture_asilo == 0` discrepancy (7,775 rows), it is the sharpest threat to causal interpretation of C1.
3. **Confirmation — C1 nursery effects withstand four of five core checks, including repairing genuine data corruption in Panel C controls (`T1-01`, `T1-02`, `T1-04`, `T1-06`).** Every fitted Panel C sample truly contains impossible size values (zero populations and municipal areas up to 10.2 million ha, changing `B2` to **Error**), yet replacing them with 1991 census values (`T1-02`) leaves all three provision outcomes positive and statistically distinguishable (`has_nursery` `0.051`, `nursery_spend` `0.166`, `public_nursery` `0.041`). All six C1 outcomes likewise survive assignment-group clustering (`T1-01`) and matched-pair-year FE (`T1-04`, where estimates strengthen), and both count outcomes survive Poisson PML (`T1-06`).
4. **Confirmation with denominator caveat — Young-parent subgroup concentration (C2-B) withstands the direct interaction test (`T1-07`), but "up to 20%" overstates the within-subgroup percentage.** Testing the difference directly rather than comparing separate significance (`B8`) confirms large, statistically distinguishable top-quartile interactions (`+57.6` in 2001, `+87.9` in 2011; seed-clustered 90% CIs still exclude zero). However, the headline "up to 20%" uses the pooled sample's lower pre-reform mean (`448.6`) rather than the top-quartile mean (`541.2`, which yields `16.3%`), Holm adjustment across the six cut-offs leaves top-quartile `p = 0.085`, and the conclusion's "20% employment" statement has no matching deposited estimate.
5. **Confirmation with severe support and service-component caveats — Political-competition labour moderation (C4) holds as a linear slope (`T1-09`), but upper-range support is tiny and service moderation is weak.** All four `T1-09` labour interaction slopes are positive and exclude zero at 90% under both municipality and seed clustering, yet only 7 of 2,261 municipalities have `mean_term >= 2`, the moderator is measured post-reform, and Table A10's unlabelled service-moderation slopes show no statistically distinguishable effect on nursery pupils and fragile social-spending runoff slopes.
6. **Core mechanism (C3) remains completely untested from public materials, and Axis A reveals specific reporting discrepancies alongside broad computational reproduction.** The translated anchor reproduces 86/100 computable targets exactly, including all focal labour and balance-sheet coefficients, while confirming that printed Table 5 nursery-pupil SEs (`0.746`, `0.775`) differ from the authors' own deposited Stata workbook (`0.637`, `0.766`). Because the INPS microdata are exempt from release, the age-25–35 reservation-wage mechanism (C3) cannot be evaluated here.
