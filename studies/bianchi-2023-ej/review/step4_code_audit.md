# Step 4B Code, Result and Verification Audit

**Study:** `bianchi-2023-ej` — Bianchi, Giorcelli & Martino (2023), *The Economic Journal* 133(653), 1738–1772  
**Locked plan SHA-256:** `protocol/tier1_plan.md` = `f577e1435deac6f76a1ab88061346dab03105e591364396f0717723d6088add8`; `protocol/checks.json` = `58e10bd6fb5eac5f51a37591fab3bc7dd8a12c367c2d4909910942dd29e2e503` (locked `2026-12-08T20:26:48Z`)  
**Anchor mode:** `translated` (`original_lang: "stata"` → R 4.6.1 with `haven` 2.5.5, `data.table` 1.18.6.1, `fixest` 0.14.2)

## Defects Requiring Fixes

None. All executed scripts, saved Tier 1 and Tier 2 results, concordance attributions, performance notes, and figures comply with the locked plan (`protocol/tier1_plan.md`, `protocol/checks.json`) and contracts (`rubrics/result_contract.md`, `rubrics/verdict_calibration.md`).

*Minor editorial observation (non-blocking):* `analysis/01_anchor/PATCHES.md` line 3 credits the third author as "Nicola Martino" rather than "Enrica Maria Martino" (as printed in the article and replication README); this does not affect any data, code, or numerical output.

---

## 1. Anchor Translation Verification (`anchor_mode == "translated"`)

Audited `analysis/01_anchor/anchor.R`, `analysis/01_anchor/stata.R`, `analysis/01_anchor/export.R`, and `analysis/01_anchor/PATCHES.md` line-by-line against `original/3 Replication package/do_files/` (`table_2.do`, `table_5.do`, `table_a7.do`, `figure_2.do`, `figure_3.do`, `figure_a3.do`, `figure_a4.do`, `figure_a6.do`, `table_1d.do`, `figure_5.do`):

- **Faithful translation without silent bug repair:**
  - `stata.R` preserves Stata's missing-above-numbers ordering in `drop_capital` (`is.na(capoluogo) | capoluogo != 1`), exact positional `var_range()`, iterative singleton removal (`fixef.rm = "singleton"`), and period `reghdfe` single-cluster CR1 finite-sample scaling `(N-1)/(N-K) * G/(G-1)` with bipartite connected-component mobility-group counting (`mobility_groups`) and `df = min(G - 1, N - slopes - absorbed)`.
  - Substantive quirks in the deposited `.do` files are preserved rather than silently repaired: stale `outreg2` summary locals in `table_2.do` and `table_a7.do`; `lincomest, level(90)` followed by bare `parmest` 95% plot limits in `figure_a4.do`; missing 1991 moderator coded to `0` (not top quartile) in `figure_a4.do`; duplicated `region_year` and `pro_com` absorb terms in `figure_a6.do`; and uncleaned post-reform administrative size controls (`popolazione_residente`, `superficie_ha`) in `table_5.do` panel C.
- **Restricted and unavailable targets:**
  - Verified `data/raw/social_security.dta` does not exist. All 11 INPS targets (`t1_inps_newentry_n`, `t1_inps_reentry_n`, `txt_p29_newentry_2528_pct`, and the 8 `txt_p31_*` targets) record `value: null`, `cause_code: "restricted_data"`, citing the journal exemption (p. 1738) and replication README p. 4, item 10.
  - `txt_p33_femaleemp_upto_pct` records `value: null`, `cause_code: "source_unavailable"`, because the conclusion states "female employment increased by up to 20%" while `figure_a4.do` estimates female labour-force participation (`attivi_f`) only.
  - Concordance summary (`results/concordance.json`): `reproduction_scope: "partial"`, `paper_vs_anchor`: 100 computable targets (86 Exact, 5 Minor deviation, 9 Material discrepancy, 0 Unquantified, 0 Not reproducible) plus 12 unavailable (11 `restricted_data`, 1 `source_unavailable`).

---

## 2. Compliance of Tier 1 Code and Saved Results with the Locked Plan

Audited `analysis/03_tier1/{data.R, models.R, geography.R, controls.R, counts_trends.R, moderation.R, run.R}` and all nine `results/tier1/T1-01.json`–`T1-09.json`:

- **Integrity and contract checks:**
  - `verdict_engine.py check-results --study .` passes for all 9 checks (`T1-01` through `T1-09`).
  - Every file records `execution_status: "complete"`, `checks_sha256: "58e10bd6fb5eac5f51a37591fab3bc7dd8a12c367c2d4909910942dd29e2e503"` (exact match to `protocol/checks.json`), and `seed: 20261208`.
  - Audited all string fields across all 9 Tier 1 JSONs and 3 Tier 2 JSONs: no computed numbers appear inside strings.
- **Sample rules, signs, contrasts, reference levels, nuisance terms, and inference levels:**
  - Sample rules match `protocol/tier1_plan.md` across all three panels (`drop capoluogo == 1`, `layer1_matched_bomb == 1 | layer1_matched_nobomb == 1`, `year <= 2010` for `balance_sheets`, complete cases per model).
  - Inference levels match the locked table: 95% for C1 (`T1-01`..`T1-06`), 90% for C2-A (`T1-01`, `T1-03`, `T1-04`, `T1-06`, `T1-08`), C2-B (`T1-07`), and C4 (`T1-09`), with the companion level saved in `reported$other_interval_levels`.
  - Verified exact equivalence of data shortcuts on the raw `.dta` files:
    - `top2` (`n = 2, > 1`) in `data.R` has 0 mismatches against `figure_a4.do`'s `n = 10, > 5`.
    - Pre-computed `layer1_matched_bomb_1951`..`_2011` in `census_8mila.dta` have 0 mismatches against `layer1_matched_bomb * yd1`..`yd7`, and `layer1_match_post` has 0 mismatches against `layer1_matched_bomb * post`.
    - `bombed_match_year` in `census_8mila.dta` (2,198 unique values) and `census_asc.dta` (1,570 unique values) is an exact 1-to-1 bijection with `(pro_com_bombed_layer_match, year)`, with 0 missing values.
    - The 2 municipalities in `balance_sheets` lacking 1991 census size controls (`pro_com` `13248`, `28106`) are also absent from unfiltered `census_asc.dta` at `year == 1991`, so no linkage loss is induced by pre-filtering.
  - Contrasts verified against plan formulas:
    - `gap_emp_post = -(d2001 + d2011)/2` on `diff_m_f_occupati` (`models.R` line 148).
    - `T1-06` exact level mapping `(1 - exp(-b)) * ybar` (`-expm1(-beta) * ybar`) over treated anchor-sample rows for each cell's time/treatment indicator; Poisson FOC check `|treated_observed_sum - treated_fitted_sum| <= 4.8e-5` (relative `< 1e-10`) across all 6 cells.
    - `T1-06` variance convention: `models.R` applies the same `reghdfe` CR1 finite-sample factor (`(N-1)/(N-K)*G/(G-1)`) and `t(G-1)` distribution to `fepois` as to `feols`. Checked `fixest::fepois` default covariance and `z` vs `t(G-1)` on borderline cell `lf_2001`: SEs agree to 3 significant digits (`0.011511` vs `0.011517`), all four variants yield a 90% CI crossing zero (`[-0.00065, 0.03724]` on the log scale), and no cell label changes.
    - `T1-07`: anchor = `b_base + b_int` (top quartile), alternative = `b_int` (interaction difference); all 6 cut-off × year Bonferroni/Holm adjustments, denominator comparisons, missing-moderator counts, seed-clustered intervals, and `occupati_f` diagnostics are present.
    - `T1-08`: OLS pre-reform slope `s = (-20*d1951 - 10*d1961 + 10*d1981)/1000`, adjusted `d(1991 + h) - h*s` (`h = 10, 20`), and sign-reversed average `-0.5*d2001 - 0.5*d2011 + 15*s` for `gap_emp_post` with joint clustered covariance.
    - `T1-09`: `per_term = -b_int` (effect at 1 minus effect at 2 terms, matching `(at_0 - at_3)/3`) from the unchanged `figure_a9.do` fit with all four nuisance terms (`numero_confinanti_post`, `l1_numero_confinanti_post`, `contr_15_all_post`, `l1_contr_15_all_post`), plus Table A10 diagnostics and post-treatment moderator regressions.
- **Gates and fallbacks:**
  - Every labelled cell across `T1-01`–`T1-09` passed its primary gate (`evidence_status: "eligible"`, `route: "primary"`, `gate.pass: true`); no fallback was triggered.
  - `T1-01`: 593 seed clusters across all fitted samples (inside 300–700 audit band, ≥ 50 gate), 0 missing-pair rows, 0 dual-arm rows/municipalities; 58 of 593 seed clusters (9.8%) contain a single municipality (mean 4.09, median 4, max 15).
  - `T1-02`: merge loss 0.067%–0.069% (≤ 1% gate). Descriptive gate confirms impossible values enter every fitted panel C sample: 12 rows with `popolazione_residente == 0` (4 treated, 8 control in `has_nursery`/`nursery_spend`; 11 in `public_nursery`) and 65–92 rows with `superficie_ha <= 0` or `> 200,000` ha (up to 10,225,865 ha). Minimal interpolation repair is legitimately `infeasible` on the full anchor sample because municipality `61077` (control) has `superficie_ha` equal to `427,180` or `472,780` ha (> 200,000 ha) in every observed year. Descriptive `have_asilo` vs `strutture_asilo > 0` cross-tabulation reveals 7,775 rows with `have_asilo == 1` and `strutture_asilo == 0` versus 3,549 rows with `have_asilo == 1` and `strutture_asilo > 0` (and 11,332 rows with `strutture_asilo` missing).
  - `T1-03`: G0 verifies 44 of 46 printed Table 5 targets exact; only `t5_pupils_ry_se` and `t5_pupils_py_se` differ from print (matching the deposited Stata workbook). One-arm province-years account for 16.4%–20.1% of treated rows.
  - `T1-04`: 279 of 314 matched pairs (88.9%) have both arms across all fitted samples (≥ 267 gate); Fallback F1 not triggered.
  - `T1-05`: retention loss 0.98%–1.10% (≤ 3% gate); `share_iscritti_2 > 100` count is 0 in the fitted sample.
  - `T1-06`: all 6 PPML fits converge (`glm.iter = 1000`, `glm.tol = 1e-8`, `fixef.tol = 1e-8`); Fallback F1 not triggered.
  - `T1-07`: coding gate reproduces printed 58 (`58.360`) and 88 (`88.372`) within half-unit rounding tolerance.
  - `T1-08`: all four pre-reform coefficients estimated for all four series.
  - `T1-09`: support gate passes (`mean_term <= 1` and `mean_term >= 2` both observed in each arm), though upper-tail support is sparse (3 control and 4 treated municipalities with `mean_term >= 2` out of 2,261 municipalities).
- **Performance documentation (`analysis/03_tier1/PERFORMANCE.md`):** Verified accurate. All nine checks are deterministic (closed-form FE-OLS, deterministic PPML, analytic covariances/contrasts); no locked statistical setting was altered for speed.

---

## 3. Independent Reruns (One or More Core Comparisons per Claim)

Ran an independent read-only R script directly on `data/raw/{balance_sheets,census_asc,census_8mila}.dta` without sourcing `analysis/03_tier1/`:

| Claim | Check & cell | Independent rerun estimate | Saved estimate | Agreement |
|---|---|---:|---:|---|
| C1 | `T1-02` `public_nursery` anchor | `0.051926928638` (N=17,326) | `0.051926928638` | Exact (`< 1e-12`) |
| C1 | `T1-02` `public_nursery` 1991 controls | `0.041224093899` (N=17,314) | `0.041224093899` | Exact (`< 1e-12`) |
| C1 | `T1-03` `nursery_spend` province-year | `0.044856865965` | `0.044856865965` | Exact (`< 1e-12`) |
| C1 | `T1-03` `public_nursery` province-year | `0.004709120175` | `0.004709120175` | Exact (`< 1e-12`) |
| C1 | `T1-06` `public_nursery` Poisson mapped | `0.071741714667` (`b_log=0.261954`) | `0.071741714667` | Exact (`< 1e-12`) |
| C2-A | `T1-01` `emp_2011` seed-clustered | `18.071960312` (`se_fixest=11.069`) | `18.071960312` (`se_reghdfe=11.062`) | Exact point; expected DOF delta |
| C2-A | `T1-04` `emp_2001` pair-year | `5.255624083` | `5.255624083` | Exact (`< 1e-12`) |
| C2-A | `T1-06` `lf_2001` Poisson log coef | `0.018293` (`90% CI [-0.00065, 0.03723]`) | `0.018293` (`[-0.00065, 0.03723]`) | Exact |
| C2-A | `T1-08` `gap_emp_post` continued trend | `13.946730318` (anchor `15.623795195`) | `13.946730318` (anchor `15.623795195`) | Exact (`< 1e-12`) |
| C2-B | `T1-07` `diff_2001` / `diff_2011` | `57.592403` / `87.861438` (top `58.359593` / `88.371815`) | `57.592403` / `87.861438` (top `58.359593` / `88.371815`) | Exact (`< 1e-12`) |
| C3 | Restricted INPS data check | `social_security.dta` absent | 11 targets `restricted_data` | Verified |
| C4 | `T1-09` `lf` & `emp` 2001/2011 (`-b_int`) | `115.027325`, `141.427627`, `86.799989`, `107.414122` | `115.027325`, `141.427627`, `86.799989`, `107.414122` | Exact (`< 1e-12`) |

---

## 4. Hand Recomputation of Every Check and Claim Label

All 56 labelled cells across 13 legs use the locked directional rule (`direction: "positive"`, `margin.basis: "observed_benchmark"`, `fraction: 0.5`, `cell_logic: "all"`):

| Leg | Role · Standing | Blinding | Cell breakdown (hand labels) | Leg label |
|---|---|---|---|---|
| `T1-01-C1` | core · correction | `prior_informed` | All 6 cells `lo > 0`, `b1 = b0 ≥ δ`: 6 `holds` | **`holds`** |
| `T1-01-C2-A` | core · correction | `prior_informed` | `lf_2001`, `lf_2011`, `emp_2001`, `gap_emp_post`: `holds`; `emp_2011` (`[-0.153, 36.297]`, `δ=9.036`, `w1/w0=1.166 ≤ 1.5`): `weakened_uncertain` | **`weakened_uncertain`** |
| `T1-02-C1` | core · correction | `outcome_blind` | `has_nursery` (`0.0514 ≥ 0.0271`), `nursery_spend` (`0.1660 ≥ 0.0888`), `public_nursery` (`0.0412 ≥ 0.0260`), all `lo > 0`: 3 `holds` | **`holds`** |
| `T1-03-C1` | core · eq. def. | `outcome_blind` | `pupils`, `share_below3`, `share_pop`, `has_nursery`: `holds`; `nursery_spend` (`[-0.082, 0.172]`, `δ=0.089`, `w1/w0=0.991`), `public_nursery` (`[-0.027, 0.036]`, `δ=0.026`, `w1/w0=1.047`): `weakened_uncertain` | **`weakened_uncertain`** |
| `T1-03-C2-A` | core · eq. def. | `outcome_blind` | `lf_2001`, `lf_2011`, `emp_2001`, `emp_2011`: `holds`; `gap_emp_post` (`[-7.270, 21.567]`, `δ=7.812`, `w1/w0=1.309`): `weakened_uncertain` | **`weakened_uncertain`** |
| `T1-04-C1` | core · eq. def. | `outcome_blind` | All 6 cells `lo > 0`, `b1 > b0 ≥ δ`: 6 `holds` | **`holds`** |
| `T1-04-C2-A` | core · eq. def. | `outcome_blind` | `gap_emp_post`: `holds`; `lf_2001` (`[-2.286, 22.221]`, `w1/w0=1.076`), `lf_2011` (`[-1.386, 37.757]`, `w1/w0=1.080`), `emp_2001` (`[-3.830, 14.341]`, `w1/w0=1.014`), `emp_2011` (`[-7.015, 25.193]`, `w1/w0=1.030`): all reach `δ` with `w1/w0 ≤ 1.5` → `weakened_uncertain` | **`weakened_uncertain`** |
| `T1-05-C1` | separate · eq. def. | `prior_informed` | `pupils` (`1.1993 < 1.2327`, `lo > 0`): `weakened_smaller`; `share_below3` (`[-0.854, 0.863]`, `δ=0.561`, `w1/w0=0.909`): `weakened_uncertain`; `share_pop` (`[-0.0102, 0.0190]`, `hi < δ=0.0204`): `does_not_hold` | **`does_not_hold`** (separate) |
| `T1-06-C1` | core · eq. def. | `outcome_blind` | `pupils` (`1.6514 ≥ 1.2375`, `lo=0.168`), `public_nursery` (`0.0717 ≥ 0.0260`, `lo=0.033`): 2 `holds` | **`holds`** |
| `T1-06-C2-A` | core · eq. def. | `outcome_blind` | `emp_2001` (`11.292 ≥ 6.606`, `lo=0.482`): `holds`; `lf_2001` (`[-0.477, 26.944]`, `w1/w0=1.204`), `lf_2011` (`[-2.510, 40.754]`, `w1/w0=1.194`), `emp_2011` (`[-4.152, 32.846]`, `w1/w0=1.183`): `weakened_uncertain` | **`weakened_uncertain`** |
| `T1-07-C2-B` | core · correction | `outcome_blind` | `diff_2001` (`57.592 ≥ 29.180`, `lo=15.167`), `diff_2011` (`87.861 ≥ 44.186`, `lo=24.634`): 2 `holds` | **`holds`** |
| `T1-08-C2-A` | core · eq. def. | `outcome_blind` | `lf_2001`, `lf_2011`, `emp_2001`: `holds`; `emp_2011` (`[-2.447, 35.925]`, `w1/w0=1.227`): `weakened_uncertain`; `gap_emp_post` (`[-3.687, 31.580]`, `δ=7.812`, `w1/w0=1.601 > 1.5`): `indeterminate` | **`indeterminate`** |
| `T1-09-C4` | core · eq. def. | `outcome_blind` | All 4 cells `lo > 0`, `b1 = b0 ≥ δ`: 4 `holds` | **`holds`** |

**Hand-computed claim labels (first match over core legs):**

- **C1:** Core corrections `holds`, `holds`; core equally defensible `weakened_uncertain` (`T1-03`), `holds`, `holds`; 4 `unresolved_threats` → **`Qualified`** (includes 1 `prior_informed` core correction; separate `T1-05-C1` `does_not_hold` does not label C1).
- **C2-A:** Core correction `weakened_uncertain` (`T1-01`); core equally defensible `weakened_uncertain` (`T1-03`, `T1-04`, `T1-06`) and `indeterminate` (`T1-08`); 4 `unresolved_threats` → **`Qualified`** (includes 1 `prior_informed` core correction).
- **C2-B:** Core correction `holds` (`T1-07`); 2 `unresolved_threats` → **`Qualified`**.
- **C3:** No core legs (`availability: "restricted"`) → **`Untested`**.
- **C4:** Core equally defensible `holds` (`T1-09`); 3 `unresolved_threats` → **`Qualified`**.

---

## 5. Figures, Tickets, Commit Discipline, and Concordance Causes

- **Figures:** Inspected `analysis/05_figures/labour_force.R` and rendered `manuscript/figures/labour_force.png`. All 12 plotted point estimates and 90% CIs (2001 and 2011 `lf` across the original specification, `T1-01`, `T1-03`, `T1-04`, `T1-06`, and `T1-08`) read directly from the saved Tier 1 JSON files and match the saved numbers on a common women-per-municipality axis.
- **Tickets and commit times:**
  - `protocol/postlock_external_candidates.md` (commit `cc03d8d`, `19:52:41Z`) contains zero `PX-` candidates; none entered Tier 1.
  - `protocol/lock_receipt.json` committed at `20:26:58Z` (`acf8487`); Step 3 completed at `20:37:20Z` (`ab77308`).
  - `protocol/tier2_tickets.md` (`T2-01`, `T2-02`, `T2-03`) committed at `20:38:26Z` (`7dd3e59`), 14 minutes 40 seconds before Step 4A results (`5fb6621`, `20:53:06Z`).
- **Concordance causes (`analysis/04_tier2/concordance_causes.yaml` vs `results/tier2/T2-01..03.json`):**
  - `results/concordance.json` has `unattributed: []`.
  - All 18 Table 5 recode-vs-anchor differences are verified by single-specification refits in `T2-01.json` (`matches_saved_anchor: true` and `matches_saved_recode: true` for every target).
  - Young-parent subgroup recode-vs-anchor differences are verified by single-change membership rebuilds in `T2-02.json` (`59.926` vs saved `59.926`; `92.929` vs saved `92.929`).
  - Pre-trend Wald F/p anchor-vs-recode differences match `T2-03.json` to 6 decimals (`0.221566`, `0.200397`, `0.084810`).
  - Deposited Stata workbook `table_5.xls` agrees with the translated anchor SEs for nursery pupils (`0.637` vs `0.6373`, `0.766` vs `0.7665`), establishing that the printed Table 5 SEs (`0.746`, `0.775`) diverge from the authors' own deposited output; `concordance_causes.yaml` appropriately labels the printed discrepancy unresolved.
  - All other unresolved paper discrepancies (`txt_p15_n_distant`, `txt_p15_womenlf_prenonlinear_max_*`, `txt_p21_welfare_education_police_*_sd`, `txt_p25_shareempwomen_*`, `txt_p33_femaleemp_upto_pct`) are stated conservatively as unresolved or `source_unavailable`, without claiming candidate arithmetic matches as confirmed causes.

---

## 6. Cross-Check Shared Weaknesses and Assumptions Inside Each Reference Model

- **Shared weaknesses across checks:**
  1. **Unverifiable treatment assignment:** Every check takes the released treatment indicator (`layer1_matched_bomb`, `layer1_matched_nobomb`) and matched-pair identifier (`pro_com_bombed_layer_match`) as given; mission-level THOR bombing records, target-to-municipality linkages, and municipality IDs in `matching_sample.dta` are not in the release.
  2. **Single-change conditioning:** Because each Tier 1 check alters one dimension at a time, `T1-02`–`T1-09` retain municipality-level clustering (leaving out seed-level assignment clustering from `T1-01`), `T1-01`/`T1-02`/`T1-04`–`T1-09` retain region-year FE (leaving out province-level shocks from `T1-03`), all checks except `T1-06` remain linear in levels, and all panel C checks except `T1-02` keep the post-reform, corrupted administrative size controls. (Cross-combinations reported outside labelled cells show, for example, that pair-clustered `T1-04` C2-A intervals widen further while `T1-01` seed-clustered `T1-07` and `T1-09` intervals still exclude zero.)
  3. **Post-only provision data (C1 panel C):** `have_asilo`, `share_asilo`, and `strutture_asilo` are observed only in 1998–2010; no check separates pre-1993 cross-sectional differences from a 1993 reform effect, and `have_asilo == 1` co-occurs with `strutture_asilo == 0` in 7,775 of 11,324 rows where both are observed.
  4. **Single pre-reform enrolment wave (C1 panel B):** Only 1991 precedes the reform, so parallel trends in enrolment cannot be tested; the separate `prior_informed` trend check (`T1-05`) shows severe attenuation (`share_below3` → `0.004`, `share_pop` → `0.004`, `pupils` → `1.20`) once `alt_year + rural_year + pop_year` are added.
  5. **Confounded post-reform tax regimes and headcount scaling (C2-A, C2-B, C4):** The 2001 and 2011 census outcomes follow later municipal tax changes (1999 income-tax surcharge; 2008 primary-residence property-tax exemption) that are absent from the release, and all main labour outcomes are headcounts rather than rates (with no male-rate comparator).
  6. **Post-treatment moderator and sparse upper support (C4):** `mean_term` is constructed from post-1993 elections (so it could respond to the reform), and only 7 of 2,261 municipalities (3 control, 4 treated) have `mean_term >= 2`, so the linear interaction slope in `T1-09` relies heavily on a narrow `1.0–1.8` core and linear extrapolation.
  7. **Reduced-form target-adjacency estimand:** Every reference model estimates the reduced-form effect of adjacency to a wartime target rather than an elasticity per unit of fiscal decentralisation or childcare slots, and no public data isolate childcare from other municipal services or household tax burdens.

- **Assumptions remaining inside each reference model:**
  - *Table 5 panel B (`census_asc`):* Parallel trends in nursery enrolment levels (or ratios in `T1-06`) across treated and control municipalities conditional on municipality, year, and region-year (or province-year/pair-year) effects; no spillovers across adjacent/control boundaries; uncorrupted `iscritti_nido_2` and `sotto_3` denominators.
  - *Table 5 panel C (`balance_sheets`):* Selection on observables (no unobserved pre-1993 differences in municipal nursery provision conditional on region/province/pair-year FE and linear size/rural/coastal controls); no differential reporting missingness in `strutture_asilo`.
  - *Figure 3 (`census_8mila`):* Conditional parallel trends in female/male labour headcounts across 1991–2011 (or linear continuation of the 1951–1991 slope in `T1-08`) given `region_year + pro_com + alt_year + rural_year + pop_year`; no differential migration or confounding 1993–2011 municipal shocks.
  - *Figure A4 (`T1-07`):* Unbiasedness of the Figure 3 DiD within both top-quartile and non-top-quartile 1991 young-parent strata; coding 5 missing-moderator municipalities as non-top-quartile; linear additive moderation.
  - *Figure A9 (`T1-09`):* Exogeneity of post-reform `mean_term` (and nuisance terms `numero_confinanti`, `contr_15_all`); linearity of treatment-effect moderation across `mean_term`; parallel trends conditional on all interacted controls.

AUDIT: PASS
