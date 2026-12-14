# Schema summary

## Files and observation keys

| Released file suffix | Record structure | Rows × columns | Missing cells | Rows with a missing cell |
| --- | --- | ---: | ---: | ---: |
| `.csv` | Observed vignette panel | 3,468 × 18 | 349 / 62,424 (0.56%) | 349 (10.06%) |
| `.rds` | The same observed panel as a tibble | 3,468 × 18 | 349 / 62,424 (0.56%) | 349 (10.06%) |
| `_MI.rds`, original slice | `mids$data` with recodes and derived fields | 3,468 × 35 | 685 / 121,380 (0.56%) | 349 (10.06%) |
| `_MI.rds`, completed slices | Ten completed copies of the same panel | 10 × (3,468 × 35) | 0 / 1,213,800 | 0 in each slice |

The suffixes refer to files with the prefix `data_social_status_AI_schenk_mueller_keiser`. The CSV and observed RDS match cell by cell up to CSV floating-point rounding. The `mids` object stores an original slice, row masks and imputed values for the incomplete fields, plus imputation metadata. The completed slices are calculated from the stored values. Imputation number distinguishes repeated copies rather than additional observations.

`rowid` identifies 578 respondents, each with six rows in positions 1–6 and one assigned `deck_nr`. The pair `(rowid, vignette_order)` is unique within each slice. Each of 22 decks contains six distinct profiles, and each of the 132 profiles appears in one deck. Context, agent, framing, status, vignette outcome, transparency and bias jointly identify a profile. Profiles repeat across respondents within deck. There are 23–28 respondents (138–168 vignette rows) per deck. The experiment varies profiles within respondents and fixes deck assignment between respondents. Position records randomised presentation order. There is one survey occasion per respondent. The design includes 1,261 simple-program, 1,262 AI and 945 human vignette rows.

## Variables and coding

All columns in the MI original and completed slices are doubles. Integer codes in the tables denote levels. The first three factor fields in the observed data are strings in the CSV, and the RDS stores the corresponding factor labels. The four observed binary factors with labels `0/1` instead use numeric factor indices `1/2` in the MI object, with `1` corresponding to observed label `0`. The original R script applies `as.numeric()` to the factors after generating the indicator variables.

| Observed field | RDS / CSV storage | Definition, units and levels | MI coding |
| --- | --- | --- | --- |
| `rowid` | integer / integer | Respondent ID, 1–578 | Same IDs |
| `deck_nr` | double / integer | Assigned deck, 1–22 | Same IDs |
| `acceptance` | double / integer | Moral acceptability in integer scale points, 1 (extremely morally questionable) to 7 (not morally questionable at all) | Same scale |
| `entity` | factor / text | E1 simple program, E2 self-learning AI, E3 human | 1/2/3 |
| `situation` | factor / text | S1 medical diagnosis, S2 recruitment, S3 journalism | 1/2/3 |
| `ant_gender` | factor / text | A1 serial number, A2 Paul, A3 Claudia | 1/2/3 |
| `status_high` | factor / integer | 0 bottom ranking, 1 top ranking | 1/2 |
| `outcome_neg` | factor / integer | 0 positive, 1 negative vignette performance outcome | 1/2 |
| `transp_yes` | factor / integer | 0 opaque, 1 transparent. Codebook calls this `Transparency_yes`. | 1/2 |
| `bias_yes` | factor / integer | 0 unbiased, 1 biased | 1/2 |
| `income_ppp` | double / double | Monthly net household income, adjusted for purchasing power. Codebook appendix defines the unit as German euros using 2020 PPP. Table 2 labels it dollars (PPP). | Same unit |
| `gender` | double / integer | Respondent gender, 1 female, 2 male, 3 other | Same levels |
| `education_years` | double / integer | Whole years of schooling or training | Same unit |
| `age` | double / integer | Age in years | Same unit |
| `country_rec` | factor / integer | 1 Germany, 2 Switzerland/Austria, 3 other EU, 4 outside EU as labelled in the codebook | Same levels, numeric |
| `hh_groesse` | double / integer | Household size, number of people including respondent (1–20) | Same unit |
| `vignette_order` | double / integer | Position in the presentation sequence (1–6) | Same unit |
| `timer_page_submit` | double / double | Time to advance the vignette page in seconds. Codebook calls this `timer_umfrage_page_submit`. | Same unit |

Additional MI columns are 0/1 dummy variables with 1 for the named category, plus equivalised income.

| MI-only fields | Definition |
| --- | --- |
| `ent_hum`, `ent_ai`, `ent_cp` | Human, AI, simple computer program |
| `serialnr`, `agent_male`, `agent_female` | Serial number, male name, female name |
| `sit_med`, `sit_job`, `sit_jour` | Medical diagnosis, recruitment, journalism |
| `gender_male`, `gender_female`, `gender_other` | Respondent gender |
| `country_ger`, `country_swiaut`, `country_eu`, `country_noneu` | Four region categories in code order 1–4 |
| `hhincome` | `income_ppp / sqrt(hh_groesse)`, monthly PPP-adjusted net household equivalence income |

## Unconditional profiles

Numeric ranges and moment skewness use available cells, with equal weight per vignette row. Floor and ceiling shares use defined scale or physical bounds. A dash indicates an undefined upper bound. Identifiers and nominal codes have no quantitative skew. The binary design fields `status_high`, `outcome_neg`, `transp_yes` and `bias_yes` have respective low/high shares of 49.91/50.09%, 50/50%, 50/50% and 50/50%. The MI indicators take both levels and inherit shares of the corresponding categories.

| Variable | Observed range | Skew | Floor | Ceiling | Missing |
| --- | ---: | ---: | ---: | ---: | ---: |
| `acceptance` | 1–7 | 0.298 | 17.91% | 8.68% | 1 |
| `income_ppp` | 92.59–20,529.46 | 3.303 | 0% | — | 336 |
| `education_years` | 9–18 | −1.133 | 0% | — | 12 |
| `age` | 18–72 | 1.298 | 0% | — | 0 |
| `hh_groesse` | 1–13 | 1.641 | 30.10% | 0% | 0 |
| `vignette_order` | 1–6 | 0.000 | 16.67% | 16.67% | 0 |
| `timer_page_submit` | 2.874–1,321.06 | 7.060 | 0% | — | 0 |
| `hhincome` (original MI slice only) | 92.59–16,250 | 3.693 | 0% | — | 336 |

The other fields have no missing values. In the observed panel, the 336 missing income cells represent 56 respondents and the 12 missing schooling cells represent two respondents. Income is missing for 9.7% of respondents. The paper links the choice of ten imputations to the largest number of missing values (p. 1001). The released count is 56 respondents, and the percentage rounds to ten. Across the ten completed slices, fields with stored imputations have the following marginal profiles. The pooled denominator of 34,680 represents repeated imputation slots.

| Variable | Completed range | Skew | Floor | Ceiling |
| --- | ---: | ---: | ---: | ---: |
| `acceptance` | 1–7 | 0.298 | 17.91% | 8.69% |
| `income_ppp` | 92.59–20,529.46 | 3.307 | 0% | — |
| `education_years` | 9–18 | −1.135 | 0% | — |
| `hhincome` | 65.47–20,529.46 | 3.680 | 0% | — |

## Definition and key checks

- **Rating and counts.** Zero out-of-scale or fractional ratings. Zero out-of-range or fractional household sizes or vignette positions. Zero negative or fractional years of education or age. Zero negative incomes or durations. These counts hold in the observed files and every completed slice.
- **Design.** Zero unrecognised design or respondent codes. Zero human-agent rows with serial-number framing. Zero duplicates of the respondent-position key within a slice. Zero duplicate profiles within a respondent.
- **Respondent-level imputation consistency.** The original observed files have zero respondents with within-person disagreement on schooling or household income. In the completed slices, schooling varies within 17 of 5,780 respondent–imputation groups (1–2 of 578 per slice). Raw and equivalised household income vary within 559 of 5,780 groups each (55–56 per slice). These measures are defined at respondent level, so variation across a respondent's six rows is inconsistent with their definition.

## Source records absent from the release

The paper identifies no formal data exemption and each empirical table (2, 3 and A1) has a released analytic source. The methods total of 3,648 judgements (p. 1000) has no separate source record. The 3,468 released rows match Table 3. Recruitment and screening logs, cognitive-pretest records, the full set of German survey text and design-generation records are absent. Consequently the earlier survey flow, pretest and readability claims, and independently reproducing the published D-efficiency score from original design-generation records are outside the released record. The income inputs and original currency transformations are also absent. The ICC and power claims have analysis inputs but no deposited computation script.
