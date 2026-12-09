# Independent Recode Notes — Bianchi, Giorcelli & Martino (2023, *EJ*)

This document records the methodological readings, ambiguity resolutions, alternatives, software defaults, and diagnostics for the independent R recode (`analysis/02_recode/recode.R`) of Bianchi, Giorcelli & Martino (2023), *The Economic Journal* 133, 1738–1772, targeting all 112 items in `intake/targets.yaml`. All specification choices below were committed prior to running any regression models, based strictly on the Methods text (`intake/paper.pdf`), variable dictionary (`intake/codebook/stata_variables.md`), and non-outcome data structure checks.

---

## 1. Restricted / Exempted Data (Claim C3)

Eleven targets in `intake/targets.yaml` rely on Italian Social Security (INPS) employer–employee microdata aggregated by age, gender, municipality of residence, and year (`social_security.dta`):

- `txt_p29_newentry_2528_pct`
- `txt_p31_reentry_3040_lo_pct`, `txt_p31_reentry_3040_hi_pct`
- `txt_p31_wage_lo_eur`, `txt_p31_wage_hi_eur`
- `txt_p31_wage_lo_pct`, `txt_p31_wage_hi_pct`
- `txt_p31_days_pct`, `txt_p31_outprov_pct`
- `t1_inps_newentry_n`, `t1_inps_reentry_n`

These data are absent from `data/raw/` and exempted from public release:
- Bianchi, Giorcelli & Martino (2023), *The Economic Journal* 133, p. 1738 (opening footnote): *"The authors were granted an exemption to publish parts of their data because access to these data is restricted."*
- Table 1 panel D note (p. 1742) and Section 1.2 (p. 1745): identifies the restricted source as INPS employer–employee data accessed via the VisitINPS program.
- Release README p. 4, item 10 (cited in `intake/rights.md`): states UNIEMENS data *"cannot be redistributed for replication purposes"* and notes `social_security.dta` is absent from the public release.

All 11 targets are exported with `{"value": null, "cause_code": "restricted_data", "cause": "..."}`.

---

## 2. Methodological Choices and Ambiguity Resolutions (Pre-Committed)

### 2.1 Estimating Sample Definition and Municipality Counts (`txt_p15_n_adjacent`, `txt_p15_n_distant`)
- **Choice:** Filter each dataset to `layer1_matched_bomb == 1 | layer1_matched_nobomb == 1` (`Near targets` = `layer1_matched_bomb`, target-distant control = `layer1_matched_nobomb`). Compute `txt_p15_n_adjacent` and `txt_p15_n_distant` as the number of unique `pro_com` with `layer1_matched_bomb == 1` and `layer1_matched_nobomb == 1` in the municipality census universe (`census_8mila.dta`, identical to `census_asc.dta` and `data_maps.dta`).
- **Notes / Alternatives:** In `census_8mila.dta`, `census_asc.dta`, and `data_maps.dta`, `layer1_matched_bomb == 1` has 1,384 unique municipalities and `layer1_matched_nobomb == 1` has 1,057 unique municipalities. In `balance_sheets.dta`, 2 control municipalities have no balance-sheet rows (1,384 treated, 1,055 control). An alternative would be counting from `balance_sheets.dta`, which omits municipalities missing financial reports. Using the census/geographic universe (`census_8mila.dta`) best reflects the paper's full estimating sample.

### 2.2 Table 5 Panel A — Balance Sheets 1990–2010 (`balance_sheets.dta`)
- **Choice:** Estimate Equation (2) with pooled post-reform dummy `layer1_match_post` (`= layer1_matched_bomb * post`, where `post = 1` for `year >= 1993`):
  - Region-year FE (col. 1): `y ~ layer1_match_post | pro_com + region_year + pop_year + alt_year + rural_year`
  - Province-year FE (col. 4): `y ~ layer1_match_post | pro_com + province_year + pop_year + alt_year + rural_year`
  - Standard errors clustered by municipality (`pro_com`).
- **Basis in text:** Section 2.2 (p. 1748) specifies municipality FE (`α_m`), region-year or province-year FE (`γ_rt`), and year dummies interacted with 1991 population deciles, minimum-altitude deciles, and a rural dummy when pre-LPT observations exist. Table 3 notes (p. 1753) explicitly confirm that balance-sheet regressions include `pop_year`, `alt_year`, and `rural_year`, Table 5 notes (p. 1758) state *"These regressions also include all controls described in Section 2"*, and `balance_sheets.dta` pre-constructs `pop_year`, `alt_year`, and `rural_year`.
- **Alternatives:** Omitting `pop_year + alt_year + rural_year` in Panel A on a narrower reading of *"several pre-LPT observations, such as the census variables that become available in 1951"*.

### 2.3 First-Stage Text Targets (`txt_p18_revlocaltax_eur`, `txt_p18_revtransfers_eur`)
- **Choice:** Report the pooled post-1992 DiD coefficients (`Near targets × Post`, region-year FE) from Table 5 Panel A for `rev_tributi_tot_cap` and `rev_trasferimenti_tot_cap`.
- **Basis in text:** Section 3.1.1 (p. 1755) reports the average post-1992 increase in local-tax revenues and decrease in transfer revenues while referencing Online Appendix Figure A3 (panels A and B). The pooled `Near targets × Post` DiD estimator is the standard summary of average post-1992 effects in Equation (2).
- **Alternatives:** Estimating the yearly event-study version of Equation (2) (`year` dummies 1990–2010 interacted with `layer1_matched_bomb`, omitting 1992 per fn. 26) and taking the simple arithmetic mean of the 18 post-1992 coefficients (`1993–2010`).

### 2.4 Table 5 Panel B — Census Nursery Enrolment 1991–2011 (`census_asc.dta`)
- **Choice:** Estimate Equation (2) on `census_asc.dta` using `layer1_match_post` (`post = 1` for `year >= 2001`) with the same non-linear trend controls as Panel A and Figure 3:
  - Region-year FE (col. 1): `y ~ layer1_match_post | pro_com + region_year + pop_year + alt_year + rural_year`
  - Province-year FE (col. 4): `y ~ layer1_match_post | pro_com + province_year + pop_year + alt_year + rural_year`
  - Standard errors clustered by `pro_com`.
  - Dependent variables: `iscritti_nido_2` (count), `ihs_iscritti` (IHST), `share_iscritti_2` (% of children under 3), `iscritti_2_cap` (% of total population). All four are non-missing in 1991, 2001, and 2011.
- **Basis in text:** Table 5 notes state *"These regressions also include all controls described in Section 2"*, and `census_asc.dta` pre-constructs `pop_year`, `alt_year`, and `rural_year` identically to `balance_sheets.dta` and `census_8mila.dta`.
- **Alternatives:** Omitting `pop_year + alt_year + rural_year` (retaining only `pro_com + region_year` / `province_year`) because nursery enrolment has only a single pre-LPT census year (1991), whereas Section 2.2 says *"When the dependent variable has several pre-LPT observations..."*.

### 2.5 Table 5 Panel C — Post-LPT Balance Sheets 1998–2010 (`balance_sheets.dta`) and Online Appendix Table A7
- **Choice:** Estimate the post-LPT-only specification on `balance_sheets.dta` (non-missing rows, 1998–2010) using `layer1_matched_bomb` as the treatment indicator, dropping `pro_com` FE (which would be collinear with `layer1_matched_bomb`), and absorbing region-year (col. 1) or province-year (col. 4) FE along with the pre-constructed 1991 city-characteristic × year FEs (`pop_year + alt_year + rural_year`):
  - Region-year FE (col. 1): `y ~ layer1_matched_bomb | region_year + pop_year + alt_year + rural_year`
  - Province-year FE (col. 4): `y ~ layer1_matched_bomb | province_year + pop_year + alt_year + rural_year`
  - Standard errors clustered by `pro_com`.
  - Dependent variables for Table 5 Panel C: `share_spe_servizi` (%), `have_econ_dev` (0/1), `have_asilo` (0/1), `share_asilo` (%), `strutture_asilo` (count).
  - Dependent variables for Online Appendix Table A7 (`txt_p21_welfare_education_police_lo_sd`, `_hi_sd`): `share_sociale`, `share_istruzione`, `share_polizia`, standardized by each outcome's estimation-sample SD (`β / sd(y)`), taking `min` and `max` across the three categories.
- **Basis in text & data schema:** Section 2.2 (p. 1748) states that when outcomes are available only after the LPT, the model drops `Year_t` and municipality FE `α_m` and controls for *"city-level characteristics, such as population, altitude and a dummy for rural cities."* Schema inspection of `balance_sheets.dta` revealed two crucial facts: (i) the clean census population variable `pop_residente` is populated only in census years 1991 and 2001 (missing in 11 of the 13 years in 1998–2010), and (ii) the annual Ministry of the Interior variable `popolazione_residente` contains 409 non-integer European thousands-separator parsing errors (e.g. `3.063` instead of `3,063`) and 12 zeros inside the estimating sample. By contrast, `pop_year`, `alt_year`, and `rural_year` are cleanly pre-constructed from 1991 ISTAT census baselines on every 1998–2010 row of `balance_sheets.dta`, non-parametrically controlling for 1991 population deciles, minimum-altitude deciles, and rural status in every year without post-treatment or corrupted covariates.
- **Alternatives:**
  1. Carrying forward 1991 census `pop_residente` within each `pro_com` and entering linear controls `pop1991 + altitudine_minima + rural` with `region_year` (or `province_year`) FE only (analogous to cross-sectional Table 2 and Table 4 col. 5).
  2. Entering raw `popolazione_residente + altitudine_minima + rural` linearly with `region_year` (or `province_year`) FE.
  3. For Table A7 SD scaling: dividing by the control-group SD or full-Italy SD rather than the estimation-sample SD.

### 2.6 Outcome Means and Percentage-of-Mean Text Conversions
- **Choice:**
  - For pre+post outcomes (Table 5 Panels A & B, Table 3, Figure 3, Figure A4, Figure A6): compute the baseline reference mean as the **pre-LPT mean** (`post == 0`) within the region-year regression estimation sample. This directly follows Section 3.1.2 (p. 1760), which explicitly describes the percentage change as *"from the pre-LPT mean"*, and Section 2.3 (p. 1752), *"of the pre-reform mean"*.
  - For post-LPT-only outcomes (Table 5 Panel C): compute the reference mean over the entire post-LPT (1998–2010) estimation sample (since no pre-LPT observations exist).
  - For `0/1` indicators reported in percentage points in the text (`txt_p22_localdev_pp`, `txt_p22_hasnursery_pp`, `txt_p23_hasnursery_pp`), scale the regression coefficient by 100 (`100 * coef`). Variables already stored on a 0–100 scale (`share_spe_servizi`, `share_asilo`, `share_iscritti_2`, `iscritti_2_cap`, `cap_occupati_f`) are already in percentage points.
- **Alternatives:** Using the full estimation-sample mean (pre + post combined) for Panels A & B or Figure 3, or using the 1991-only mean or control-group mean as the denominator.

### 2.7 Table 3 — Pre-LPT Trends (`census_8mila.dta`, 1951–1991)
- **Choice:** Restrict `census_8mila.dta` to `year <= 1991` and `layer1_matched_bomb == 1 | layer1_matched_nobomb == 1`:
  - **Panel A (linear pre-LPT trend, `txt_p15_womenlf_prelinear_b`, `_pct`):** Regress `attivi_f` on `I(layer1_matched_bomb * year)` with FE `pro_com + region_year + pop_year + alt_year + rural_year`, clustered by `pro_com`. Using calendar `year` (1951, 1961, ..., 1991) yields units of *"individuals per pre-reform year"* as stated on p. 1752. Divide by the pre-LPT estimation-sample mean of `attivi_f` for the percentage.
  - **Panel B (non-linear pre-LPT trends, `t3_womenlf_F/p`, `t3_empwomen_F/p`, `t3_gapemp_F/p`, `t3_census_n`):** Regress each outcome (`attivi_f`, `occupati_f`, `diff_m_f_occupati`) on `layer1_matched_bomb_1951 + layer1_matched_bomb_1961 + layer1_matched_bomb_1971 + layer1_matched_bomb_1981` (omitting 1991 per Table 3 notes) with FE `pro_com + region_year + pop_year + alt_year + rural_year`, clustered by `pro_com`. Compute the joint Wald F-statistic (`df1 = 4`, `df2 = G - 1`) and two-sided p-value testing `H0: δ_1951 = δ_1961 = δ_1971 = δ_1981 = 0`.
  - **Max pre-reform difference (`txt_p15_womenlf_prenonlinear_max_b`, `_pct`):** Because p. 1752 cites `(Figure 3(a))`, compute `max(abs(δ_t))` over `t ∈ {1951, 1961, 1971, 1981}` from the full-sample (1951–2011) Figure 3(a) event study for `attivi_f`, and express it as a percentage of the pre-LPT mean of `attivi_f`.
- **Alternatives:** Computing `txt_p15_womenlf_prenonlinear_max_b` from the pre-1991-only Table 3 Panel B regression instead of the full-sample 1951–2011 Figure 3(a) event study.

### 2.8 Figure 3 & Online Appendix Figure A6 — Labour-Market Event Studies (`census_8mila.dta`, 1951–2011)
- **Choice:** Estimate Equation (2) over all census years 1951–2011 with omitted year 1991:
  `y ~ layer1_matched_bomb_1951 + layer1_matched_bomb_1961 + layer1_matched_bomb_1971 + layer1_matched_bomb_1981 + layer1_matched_bomb_2001 + layer1_matched_bomb_2011 | pro_com + region_year + pop_year + alt_year + rural_year`, clustered by `pro_com`.
  - Figure 3(a) (`attivi_f`): extract `δ_2001` and `δ_2011` and divide by the pre-LPT (`year <= 1991`) estimation-sample mean of `attivi_f`.
  - Figure 3(c) (`attivi_m`): `txt_p24_menlf_post_b` is stated jointly for 2001 and 2011 (*"by eight individuals (0.8%) in both 2001 and 2011"*); export the arithmetic mean `(δ_2001 + δ_2011) / 2` and its percentage of the pre-LPT estimation-sample mean of `attivi_m`, while logging both individual coefficients in diagnostics.
  - Figure A6 (`cap_occupati_f`, share of employed women over women aged 15–65, already in 0–100 percentage points): extract `δ_2001` and `δ_2011` and divide by the pre-LPT estimation-sample mean of `cap_occupati_f`.
- **Alternatives:** For `txt_p24_menlf_post_b`, reporting `δ_2001` or `δ_2011` individually, or a pooled `Post` coefficient. For Figure A6, using `100 * occupati_f / popolazione_f` instead of the pre-computed `cap_occupati_f` variable.

### 2.9 Online Appendix Figure A4 — Triple Difference by Share of Young Parents (`census_8mila.dta`, 1951–2011)
- **Choice:** Construct a time-invariant indicator `topq_yp` equal to 1 if a municipality's 1991 value of `giovani_con_figli` (*"Giovani (15-34) in coppie con figli sul tot giovani"*) is strictly greater than or equal to the 75th percentile (top quartile) of `giovani_con_figli` in 1991 among estimating-sample municipalities (`layer1_matched_bomb == 1 | layer1_matched_nobomb == 1`). Following Section 3.2 (p. 1761) and fn. 34, estimate the triple-difference event study (omitted year 1991):
  `y ~ i(year, layer1_matched_bomb, ref = 1991) + i(year, topq_yp, ref = 1991) + i(year, layer1_matched_bomb * topq_yp, ref = 1991) | pro_com + region_year + pop_year + alt_year + rural_year`, clustered by `pro_com`.
  - The total post-LPT effect for top-quartile young-parent treated municipalities in year `t ∈ {2001, 2011}` is the linear combination `β_t + λ_t` (coefficient on `Near × Year_t` plus `Near × TopQ × Year_t`), with delta-method / linear-combination SE computed from the clustered variance-covariance matrix.
  - Convert to percentage of the pre-LPT (`year <= 1991`) estimation-sample mean of `y`.
  - For `txt_p24_womenlf_topq_2001_b/pct`, `txt_p24_womenlf_topq_2011_b/pct`, and `txt_p3_womenlf_upto_pct`, use `y = attivi_f`.
  - For `txt_p33_femaleemp_upto_pct` (Conclusions p. 1770: *"female employment increased by up to 20%"*), use `y = occupati_f` (2011 top-quartile effect as % of pre-LPT mean of `occupati_f`), adhering literally to the variable named in the Conclusions sentence.
- **Alternatives:**
  1. Defining the young-parents share as `giovani_con_figli + govani_monogenitori` (partnered + single young parents) rather than `giovani_con_figli` alone.
  2. Computing the 75th percentile across all Italian municipalities in 1991 rather than within the estimating sample, or using strict inequality `>` vs `>=` (continuous variable, so virtually identical), or using Stata `xtile(..., nq(4)) == 4`.
  3. Dividing the top-quartile effect by the top-quartile subgroup pre-LPT mean rather than the full estimation-sample pre-LPT mean.
  4. Reporting `txt_p33_femaleemp_upto_pct` as a direct restatement of the `attivi_f` 2011 top-quartile percentage (`txt_p24_womenlf_topq_2011_pct`) rather than re-estimating on `occupati_f`.

---

## 3. Software Defaults, Seed, and Stochasticity

- **Software:** R 4.6.1 with `fixest` (0.14.2), `haven` (2.5.5), `data.table` (1.18.6.1), `jsonlite` (2.0.0) from the restored `env/renv/library`.
- **High-dimensional FE and clustered SE defaults (`fixest::feols`):**
  - Singleton FE observations are dropped (`fixef.rm = "singleton"`), matching Stata `reghdfe` default behavior.
  - Clustered variance-covariance uses `vcov = ~pro_com` with `fixest` small-sample correction `ssc(adj = TRUE, fixef.K = "nested", cluster.adj = TRUE, cluster.df = "min")`, matching Stata `reghdfe ..., vce(cluster pro_com)`.
  - Joint Wald F-tests (`fixest::wald`) use the clustered covariance matrix with `df1 = 4`, `df2 = G - 1`.
- **Stochasticity and Seed:** All 101 computable targets are deterministic closed-form / alternating-projection OLS estimators (`method: "closed_form"`), as the propensity-score matching indicators (`layer1_matched_bomb`, `layer1_matched_nobomb`) are pre-computed in `data/raw/`. A fixed RNG seed (`set.seed(20261208)`) is nonetheless set at script start for reproducibility; Monte Carlo error is zero (N/A, deterministic).

---

## 4. Files and Web Pages Opened

### Files opened (all strictly within `/home/lukas/.cache/ai-repro-packets/bianchi-2023-ej/3B`)
- `/home/lukas/.cache/ai-repro-packets/bianchi-2023-ej/3B/PACKET.json`
- `/home/lukas/.cache/ai-repro-packets/bianchi-2023-ej/3B/env/ENVIRONMENT.md`
- `/home/lukas/.cache/ai-repro-packets/bianchi-2023-ej/3B/env/restore.sh`
- `/home/lukas/.cache/ai-repro-packets/bianchi-2023-ej/3B/intake/claims.md`
- `/home/lukas/.cache/ai-repro-packets/bianchi-2023-ej/3B/intake/rights.md`
- `/home/lukas/.cache/ai-repro-packets/bianchi-2023-ej/3B/intake/targets.yaml`
- `/home/lukas/.cache/ai-repro-packets/bianchi-2023-ej/3B/rubrics/result_contract.md`
- `/home/lukas/.cache/ai-repro-packets/bianchi-2023-ej/3B/intake/codebook/stata_variables.md`
- `/home/lukas/.cache/ai-repro-packets/bianchi-2023-ej/3B/intake/paper.pdf`
- `/home/lukas/.cache/ai-repro-packets/bianchi-2023-ej/3B/data/raw/balance_sheets.dta`
- `/home/lukas/.cache/ai-repro-packets/bianchi-2023-ej/3B/data/raw/census_asc.dta`
- `/home/lukas/.cache/ai-repro-packets/bianchi-2023-ej/3B/data/raw/census_8mila.dta`
- `/home/lukas/.cache/ai-repro-packets/bianchi-2023-ej/3B/data/raw/census_8mila_extended.dta`
- `/home/lukas/.cache/ai-repro-packets/bianchi-2023-ej/3B/data/raw/census_8mila_more_extended.dta`
- `/home/lukas/.cache/ai-repro-packets/bianchi-2023-ej/3B/data/raw/census_8mila_reg_stratified.dta`
- `/home/lukas/.cache/ai-repro-packets/bianchi-2023-ej/3B/data/raw/census_8mila_rip_stratified.dta`
- `/home/lukas/.cache/ai-repro-packets/bianchi-2023-ej/3B/data/raw/data_maps.dta`
- `/home/lukas/.cache/ai-repro-packets/bianchi-2023-ej/3B/data/raw/matching_sample.dta`

### Web pages opened
- None.
