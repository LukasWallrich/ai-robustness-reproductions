# Released data schema

These summaries use the two Stata working copies as released, before filtering. Variable
labels, category levels and units are in the linked dictionaries. Missing counts include Stata
numeric missings and blank or whitespace-only text. Ranges and adjusted Fisher–Pearson
skew are computed on observed values pooled over the entire file. Skew for category codes
describes only the numerical coding. Floor and ceiling shares use observed entries as
the denominator and the documented endpoints where available. `obs.` marks observed
extrema when an instrument endpoint is unavailable. A dash denotes an undefined quantity. The audit used pandas 2.1.4 for
Stata storage metadata and univariate profiles. The pinned R readers independently
verified the file dimensions, slope-domain flags and workbook sheet names.

## `combined data OSF.dta`

1,184 rows and 51 variables. 20,049 of 60,384 cells
(33.2%) are empty or missing. [Field types, labels, levels and units](../intake/codebook/workers.md).

The intended observational unit is one worker. `study` identifies the five study
clusters used for pooled models. There is no released participant, workgroup, or
session key. The other workers in the simulated workplaces were fictitious. The
design is between participants, with no crossover or repeated sessions in the file.
Six Study 2 token scenarios or five Studies 3–5 relative-performance scenarios are
repeated ratings within the row. Only total number-search attempts and correct
answers are available for the repeated search task. The worker dataset codes
the three manager-preference conditions. Study 5 additionally crosses them
with the worker's numerical minority or majority status.

| Study | Released rows | Rows flagged analytic |
| --- | --- | --- |
| 1 | 102 | 102 |
| 2 | 103 | 96 |
| 3 | 68 | 68 |
| 4 | 306 | 258 |
| 5 | 605 | 518 |

The one missing assignment code is on a Study 1 row flagged analytic. Table 1
reports 101 Study 1 rows. No participant key or disposition record documents the
extra row. Across the file, 79 rows beyond the first copy duplicate the full
released row values (112 rows lie in duplicate groups). Repeated full records can
arise when several participants have the same values on the available fields.

| Variable | Stata type | Missing | Observed range or text levels | Skew | Floor / ceiling |
| --- | --- | --- | --- | --- | --- |
| `method_tokens` | float | 0 (0.0%) | 0 to 1 | 1.730 | 82.7% / 17.3% |
| `students` | float | 0 (0.0%) | 0 to 1 | 2.035 | 85.6% / 14.4% |
| `cond` | float | 1 (0.1%) | 1 to 3 | -0.002 | 33.3% / 33.4% |
| `study` | float | 0 (0.0%) | 1 to 5 | -1.218 | 8.6% / 51.1% |
| `sample` | float | 0 (0.0%) | 0 to 1 | -2.343 | 12.0% / 88.0% |
| `s5_cond` | byte | 579 (48.9%) | 1 to 6 | -0.011 | 16.4% / 16.9% |
| `s5_majority` | byte | 579 (48.9%) | 0 to 1 | -0.010 | 49.8% / 50.2% |
| `s2_tokens_0` | byte | 1081 (91.3%) | 1 to 5 | 2.354 | 81.6% / 1.0% |
| `s2_tokens_2` | byte | 1081 (91.3%) | 1 to 5 | 1.096 | 32.0% / 1.0% |
| `s2_tokens_4` | byte | 1081 (91.3%) | 1 to 5 | 0.131 | 9.7% / 1.0% |
| `s2_tokens_6` | byte | 1081 (91.3%) | 1 to 5 | -0.331 | 1.9% / 4.9% |
| `s2_tokens_8` | byte | 1081 (91.3%) | 1 to 5 | -0.877 | 1.0% / 21.4% |
| `s2_tokens_10` | byte | 1081 (91.3%) | 1 to 5 | -2.018 | 1.9% / 66.0% |
| `s2_tokens_mean` | float | 1081 (91.3%) | 1.3333 to 5 | 0.215 | 0.0% / 1.0% |
| `s2_performance_slope` | float | 1081 (91.3%) | -0.6 to 0.8 | -1.899 | 0.0% / 55.3% |
| `tokens` | float | 980 (82.8%) | 0 to 10 | -0.191 | 6.4% / 14.2% |
| `ztokens` | float | 987 (83.4%) | -1.9872 to 1.6554 | -0.184 | 2.5% / 6.6% obs. |
| `muchlower_score` | float | 210 (17.7%) | 0 to 100 | 1.808 | 42.9% / 1.3% |
| `lower_score` | float | 211 (17.8%) | 0 to 100 | 1.065 | 28.9% / 1.5% |
| `same_score` | float | 208 (17.6%) | 0 to 100 | 0.072 | 8.2% / 5.1% |
| `higher_score` | float | 207 (17.5%) | 0 to 100 | -0.703 | 1.5% / 26.0% |
| `muchhigher_score` | float | 207 (17.5%) | 0 to 100 | -1.488 | 0.9% / 48.1% |
| `bonus_chance` | float | 206 (17.4%) | 0 to 100 | 0.154 | 0.9% / 1.0% |
| `performance_slope` | float | 341 (28.8%) | -8.5 to 32.5 | -0.918 | 0.0% / 25.4% |
| `z_performance_slope` | float | 245 (20.7%) | -4.3877 to 2.3246 | -0.972 | 0.1% / 0.1% obs. |
| `z_slope` | float | 245 (20.7%) | -4.3877 to 2.3246 | -0.972 | 0.1% / 0.1% obs. |
| `slope` | float | 341 (28.8%) | -8.5 to 32.5 | -0.918 | 0.0% / 25.4% |
| `score` | float | 205 (17.3%) | 0 to 29 | 1.017 | 2.2% / 0.0% |
| `percent` | float | 205 (17.3%) | 0 to 1 | -0.758 | 2.2% / 15.2% |
| `numbersearches` | float | 205 (17.3%) | 1 to 30 | 0.836 | 4.2% / 4.3% |
| `ln_numbersearches` | float | 340 (28.7%) | 0 to 3.4012 | -0.526 | 3.8% / 4.0% |
| `sqrt_numbersearches` | float | 205 (17.3%) | 1 to 5.4772 | 0.265 | 4.2% / 4.3% |
| `znumbersearches` | float | 340 (28.7%) | -1.5291 to 2.4481 | 0.848 | 1.4% / 2.7% obs. |
| `z_ln_numbersearches` | float | 340 (28.7%) | -2.5541 to 1.6234 | -0.539 | 1.9% / 2.7% obs. |
| `z_sqrt_numbersearches` | float | 340 (28.7%) | -1.8435 to 2.0638 | 0.270 | 0.5% / 2.7% obs. |
| `z_effort` | float | 143 (12.1%) | -1.9872 to 2.4481 | 0.634 | 0.5% / 2.2% obs. |
| `z_ln_effort` | float | 143 (12.1%) | -2.5541 to 1.6554 | -0.465 | 1.5% / 1.2% obs. |
| `z_sqrt_effort` | float | 143 (12.1%) | -1.9872 to 2.0638 | 0.174 | 0.5% / 2.2% obs. |
| `age` | float | 207 (17.5%) | 18 to 73 | 0.775 | 2.8% / — |
| `gender` | float | 273 (23.1%) | 1 to 3 | -0.456 | 30.7% / 1.9% |
| `woman_other` | float | 205 (17.3%) | 0 to 1 | -0.883 | 29.8% / 70.2% |
| `race` | float | 205 (17.3%) | 1 to 8 | 2.205 | 68.5% / 0.4% |
| `nonwhite` | float | 205 (17.3%) | 0 to 1 | 0.800 | 68.5% / 31.5% |
| `educ` | float | 283 (23.9%) | 1 to 6 | -0.152 | 1.3% / 15.2% |
| `college` | float | 283 (23.9%) | 0 to 1 | 0.185 | 54.6% / 45.4% |
| `sses` | float | 205 (17.3%) | 1 to 10 | -0.054 | 1.9% / 0.7% |
| `pol` | float | 273 (23.1%) | 1 to 7 | 0.135 | 11.4% / 2.3% |
| `manage` | float | 273 (23.1%) | 0 to 1 | 0.820 | 68.9% / 31.1% |
| `empstat` | float | 273 (23.1%) | 1 to 7 | 1.241 | 52.7% / 3.2% |
| `working` | float | 273 (23.1%) | 0 to 1 | -0.770 | 32.1% / 67.9% |
| `house_income` | float | 287 (24.2%) | 10 to 375 | 1.769 | 4.9% / 12.5% obs. |

## `manager survey data OSF.dta`

107 rows and 55 variables. 335 of 5,885 cells
(5.7%) are empty or missing. [Field types, labels, levels and units](../intake/codebook/managers.md).

There is one row per retained Study 6 manager and no released participant key,
session key, or cluster identifier. No full released rows are duplicated.
Competence, warmth and personnel decisions are multiple items within the
same row, with no crossover or repeated sessions. The same comparison is
presented with one randomised colour label for the higher-effort category.

| Variable | Stata type | Missing | Observed range or text levels | Skew | Floor / ceiling |
| --- | --- | --- | --- | --- | --- |
| `warm` | byte | 0 (0.0%) | 1 to 7 | 0.513 | 0.9% / 3.7% |
| `trustworthy` | byte | 0 (0.0%) | 2 to 7 | 0.316 | 0.0% / 9.3% |
| `friendly` | byte | 0 (0.0%) | 1 to 7 | 0.559 | 0.9% / 3.7% |
| `honest` | byte | 0 (0.0%) | 1 to 7 | 0.462 | 0.9% / 5.6% |
| `likeable` | byte | 0 (0.0%) | 2 to 7 | 0.815 | 0.0% / 5.6% |
| `sincere` | byte | 0 (0.0%) | 2 to 7 | 0.519 | 0.0% / 4.7% |
| `competent` | byte | 1 (0.9%) | 2 to 7 | -0.100 | 0.0% / 12.3% |
| `intelligent` | byte | 0 (0.0%) | 2 to 7 | 0.357 | 0.0% / 9.3% |
| `skilled` | byte | 0 (0.0%) | 2 to 7 | 0.094 | 0.0% / 8.4% |
| `efficient` | byte | 0 (0.0%) | 2 to 7 | -0.829 | 0.0% / 23.4% |
| `assertive` | byte | 1 (0.9%) | 2 to 7 | 0.114 | 0.0% / 15.1% |
| `confident` | byte | 0 (0.0%) | 2 to 7 | 0.013 | 0.0% / 9.3% |
| `warmth` | float | 0 (0.0%) | 2.6667 to 7 | 1.020 | 0.0% / 1.9% |
| `warmth_cent` | float | 0 (0.0%) | -1.3333 to 3 | 1.020 | 0.0% / 1.9% |
| `zwarmth` | float | 0 (0.0%) | -1.4972 to 3.3687 | 1.020 | 0.9% / 1.9% obs. |
| `comp` | float | 0 (0.0%) | 2.8333 to 7 | 0.180 | 0.0% / 4.7% |
| `comp_cent` | float | 0 (0.0%) | -1.1667 to 3 | 0.180 | 0.0% / 4.7% |
| `zcomp` | float | 0 (0.0%) | -1.2827 to 3.2985 | 0.180 | 0.9% / 4.7% obs. |
| `prefer` | byte | 0 (0.0%) | 2 to 7 | -0.408 | 0.0% / 22.4% |
| `prefer_cent` | float | 0 (0.0%) | -2 to 3 | -0.408 | 0.0% / 22.4% |
| `zprefer` | float | 0 (0.0%) | -1.6546 to 2.482 | -0.408 | 0.9% / 22.4% obs. |
| `promote_bonus` | byte | 0 (0.0%) | 2 to 7 | -0.538 | 0.0% / 28.0% |
| `promote_bonus_cent` | float | 0 (0.0%) | -2 to 3 | -0.538 | 0.0% / 28.0% |
| `zpromote_bonus` | float | 0 (0.0%) | -1.8557 to 2.7835 | -0.538 | 0.9% / 28.0% obs. |
| `hire` | byte | 0 (0.0%) | 2 to 7 | -0.889 | 0.0% / 24.3% |
| `hire_cent` | float | 0 (0.0%) | -2 to 3 | -0.889 | 0.0% / 24.3% |
| `zhire` | float | 0 (0.0%) | -1.8184 to 2.7276 | -0.889 | 1.9% / 24.3% obs. |
| `work_outcome_cent` | float | 0 (0.0%) | -2 to 3 | -0.404 | 0.0% / 17.8% |
| `age` | byte | 0 (0.0%) | 21 to 63 | 0.572 | 0.0% / — |
| `age_cent` | float | 0 (0.0%) | -16.187 to 25.813 | 0.572 | 0.9% / 0.9% obs. |
| `gender` | byte | 0 (0.0%) | 1 to 3 | 0.148 | 49.5% / 0.9% |
| `gender_3_text` | str9 | 106 (99.1%) | 1 distinct nonblank strings | — | — |
| `women_nonbin` | byte | 0 (0.0%) | 0 to 1 | -0.019 | 49.5% / 50.5% |
| `race` | byte | 0 (0.0%) | 1 to 8 | 4.036 | 85.0% / 1.9% |
| `race_7_text` | byte | 107 (100.0%) | — | — | — |
| `race_8_text` | str8 | 105 (98.1%) | 2 distinct nonblank strings | — | — |
| `hisp` | byte | 0 (0.0%) | 0 to 1 | 3.040 | 91.6% / 8.4% |
| `racev2` | byte | 0 (0.0%) | 1 to 5 | 2.331 | 79.4% / 0.0% |
| `nonwhite` | byte | 0 (0.0%) | 0 to 1 | 1.478 | 79.4% / 20.6% |
| `educ` | byte | 0 (0.0%) | 1 to 6 | -0.370 | 0.9% / 19.6% |
| `college` | byte | 0 (0.0%) | 0 to 1 | -0.210 | 44.9% / 55.1% |
| `empstat` | byte | 0 (0.0%) | 1 to 4 | 5.327 | 92.5% / 0.0% |
| `occ` | str84 | 2 (1.9%) | 101 distinct nonblank strings | — | — |
| `working` | byte | 0 (0.0%) | 0 to 1 | -10.344 | 0.9% / 99.1% |
| `manage` | byte | 0 (0.0%) | 0 to 1 | -2.653 | 10.3% / 89.7% |
| `manage_num` | byte | 13 (12.1%) | 1 to 4 | 0.800 | 46.8% / 5.3% |
| `income` | float | 0 (0.0%) | 10 to 375 | 3.018 | 4.7% / 1.9% obs. |
| `income_cent` | float | 0 (0.0%) | -66.612 to 298.39 | 3.018 | 4.7% / 1.9% obs. |
| `sses` | byte | 0 (0.0%) | 2 to 9 | -0.521 | 0.0% / 0.0% |
| `sses_cent` | float | 0 (0.0%) | -3.6075 to 3.3925 | -0.521 | 2.8% / 0.9% obs. |
| `polsoc` | byte | 0 (0.0%) | 1 to 7 | 0.439 | 22.4% / 6.5% |
| `polecon` | byte | 0 (0.0%) | 1 to 7 | -0.069 | 15.9% / 8.4% |
| `pol` | float | 0 (0.0%) | 1 to 7 | 0.184 | 15.9% / 6.5% |
| `pol_cent` | float | 0 (0.0%) | -2.5701 to 3.4299 | 0.184 | 15.9% / 6.5% obs. |
| `blue_advantage` | byte | 0 (0.0%) | 0 to 1 | 0.133 | 53.3% / 46.7% |

## Unconditional validity checks

We checked all nonmissing labelled codes, binary flags, documented numeric bounds and
integer-valued counts/ratings. The following findings are counts over each full file.

### `combined data OSF.dta`

- `performance_slope` and its alias `slope` each exceed the −25 to +25 percentage-point bound in 1 row, the same record. The five-rating formula in the paper (PDF p. 7) averages four adjacent differences, which telescope to the difference between the extreme ratings divided by four. The release lacks the preparation code for this field.
- `score` exceeds the `numbersearches` count in 0 rows. The two counts meet the integer and bound checks.
- `cond` is missing in 1 analytic-flagged record, so it cannot serve as an assignment for that row.
- The 79 identical-row repetitions above cannot be classified as duplicate participants, since no participant key is released.

### `manager survey data OSF.dta`

- Zero numeric values fell outside the checked bounds or coding.
- `race_7_text` is labelled a multiracial text-entry field but is stored as a numeric byte and contains 107 missing entries, with zero nonmissing values to check.

## Publisher mini-meta-analysis workbook

The file `data/raw/upstream/41562_2023_1703_MOESM4_ESM.xlsx` stores aggregate inputs and results. Each sheet contains three
study-by-contrast blocks and pooled calculation fields for the reported study contrasts.
It stores text headings, numeric inputs (study code, group counts, means and SDs),
and formulas and cached values for effect sizes, weights and pooled estimates.
The layout uses blank cells for spacing and separates intermediate and output fields.
A worksheet does not contain a uniform participant table, a respondent key, or a panel.
The printed outcomes and calculation inputs stay in raw storage.

| Sheet | Declared cell extent | Formula cells |
| --- | --- | --- |
| `tokens and number searches` | A1:V49 | 389 |
| `tokens and ln_numbersearches` | A1:V49 | 393 |
| `tokens and sqrt_numbersearches` | A1:V49 | 389 |
| `percent` | A1:V37 | 237 |
| `number correct, ln` | A1:V37 | 245 |

## Unreleased source records

No formal restrictions or exemptions for the two data files are documented.
Study 6's 119 total recruits and 12 exclusions (paper Table 1 and Study 6 Methods)
have no released case-level records for the exclusions. Likewise, the full-study
screening flow and reason-specific exclusions in the Reporting Summary have no
released check or recruitment logs. The worker file gives overall sample flags
and supports the worker exclusion totals, with the Study 1 count discrepancy above.
The Study 6 open-ended responses about managers' experiences, raw Qualtrics
exports, and search-by-search records are absent. The demographic measures
not collected in Studies 1 and 2 do not have source records for Supplementary
Tables S1–S2. Supplementary Table S10 uses paper and preregistration assumptions
for planned power, and S18 compares preregistrations with the paper. For headline
analyses and the mapping to supplementary tables, see [the availability boundary](../intake/rights.md).
