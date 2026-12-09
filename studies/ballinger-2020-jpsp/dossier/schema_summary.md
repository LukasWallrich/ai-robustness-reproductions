# Released data schema

All counts use released rows before study eligibility and quality exclusions. Missing includes empty cells, system-missing values and blank strings. In the GSS, explicit nonresponse and “Not applicable” are labelled codes and remain distinct from physical blanks. The GSS frequency tables are outside this dossier. The numeric floor/ceiling percentages use nonmissing values, with † marking documented endpoints and other rows showing observed numeric endpoints. For the ordered GSS response labels, ranges and skew use the paper’s ordinal order on substantive responses. Skew is the adjusted Fisher–Pearson coefficient. No statistic is grouped by outcome predictors or treatment. Branch-specific columns are shown with names and metadata only because their per-column profiles could reveal outcomes or outcome missingness by assignment. Identifier values, coordinates, dates, free-text contents and the author-derived correlation values are omitted.

## Structure and keys

- Study 1 is a repeated cross-section with one record per respondent-year in a cumulative NORC export. The worksheet contains 64,816 imported lines, including two trailing export metadata rows. The profiles cover the 64,814 respondent records. Respondent numbers can recur across waves. The workbook holds the selected variables only, with no survey weight, design strata, primary sampling unit or separate Hispanic-origin field.
- Studies 2–7 and 6p are wide experimental exports with repeated items, within-person measure blocks and platform metadata in columns. One source row represents one response record. Policy is assigned between participants. Studies 2 and 3 also vary imagined coworker race, Study 4 crosses the policy with status threat, and Studies 5, 6, 6p and 7 use multiple policy arms. The branch-specific items and design-missing cells do not imply a longitudinal panel or a policy crossover. The instruments and SPSS dictionaries record available response labels. Study 4 has CSV headers and no embedded SPSS dictionary.
- The standardized and unstandardized meta-analysis books each have one sheet per study, incl. 6p and 7. Each sheet has participant rows and a constant study identifier. Individual keys for linking a pooled row back to the raw export are absent. The two books cover the same constituent studies. The correlation input is study-level and already contains estimated associations.
- Scale prefixes in the pooled books include BECUT (anticipated bias), Belong_r (reverse-coded belonging in authors’ naming), NegEmot (negative emotion), GPE_r (reverse-coded group performance expectations in authors’ naming), PRS (perceived resource stress or advancement opportunities, depending on study), CG (compassionate goals), SI (self-image goals), IT (interpersonal trust), ZSB (zero-sum beliefs), Aff_Prej/Beh_Prej (affective/behavioral prejudice), LEI (ethnic identification), NTB (need to belong), and PIRD (perceived intentionality of race discrimination). Standardized fields typically begin with an additional Z. GD_Valued and GD_Acknowledged concern group differences, Whites_Included/Whites_Valued concern the participants’ own group, and Minorities_Valued concerns racial minorities. Refer to the study materials for item wording, scoring and scale anchors where the export omits them.

| Dataset | Candidate key | Missing key rows | Extra rows sharing a key |
| --- | --- | ---: | ---: |
| Pooled correlation input | Study | 0 | 0 |
| Study 1 GSS | Gss year for this respondent, Respondent id number | 0 | 0 |
| Study 2 | Subject_ID | 0 | 0 |
| Study 2 | SubjectID | 0 | 0 |
| Study 2 | V1 | 0 | 0 |
| Study 3 | V1 | 0 | 0 |
| Study 3 | SubjectID | 0 | 0 |
| Study 4 | ResponseId | 0 | 0 |
| Study 4 | Unnamed: 0 | 0 | 0 |
| Study 5 | V1 | 0 | 0 |
| Study 5 | ID | 0 | 3 |
| Study 6 | V1 | 0 | 0 |
| Study 6 | ID | 0 | 0 |
| Study 6p | V1 | 0 | 0 |
| Study 7 | V1 | 0 | 0 |
| Study 7 | ID | 0 | 0 |

## Rows and missingness

| Dataset | Rows | Columns | Missing cells |
| --- | ---: | ---: | --- |
| Pooled correlation input | 7 | 13 | 18 / 91 (19.78%) |
| Pooled raw scale, Study 2 | 199 | 29 | 1,398 / 5,771 (24.22%) |
| Pooled raw scale, Study 3 | 258 | 29 | 1,042 / 7,482 (13.93%) |
| Pooled raw scale, Study 4 | 407 | 29 | 2,568 / 11,803 (21.76%) |
| Pooled raw scale, Study 5 | 365 | 29 | 734 / 10,585 (6.93%) |
| Pooled raw scale, Study 6 | 324 | 29 | 3,240 / 9,396 (34.48%) |
| Pooled raw scale, Study 6p | 123 | 29 | 1,365 / 3,567 (38.27%) |
| Pooled raw scale, Study 7 | 322 | 29 | 651 / 9,338 (6.97%) |
| Pooled standardized, Study 2 | 199 | 29 | 1,397 / 5,771 (24.21%) |
| Pooled standardized, Study 3 | 258 | 29 | 1,042 / 7,482 (13.93%) |
| Pooled standardized, Study 4 | 407 | 29 | 2,568 / 11,803 (21.76%) |
| Pooled standardized, Study 5 | 365 | 29 | 733 / 10,585 (6.92%) |
| Pooled standardized, Study 6 | 324 | 29 | 3,240 / 9,396 (34.48%) |
| Pooled standardized, Study 6p | 123 | 29 | 1,365 / 3,567 (38.27%) |
| Pooled standardized, Study 7 | 322 | 29 | 651 / 9,338 (6.97%) |
| Study 1 GSS | 64,814 | 11 | 0 / 712,954 (0.00%) |
| Study 2 | 199 | 797 | 69,553 / 158,603 (43.85%) |
| Study 3 | 258 | 665 | 73,087 / 171,570 (42.60%) |
| Study 4 | 407 | 388 | 45,213 / 157,916 (28.63%) |
| Study 5 | 365 | 529 | 43,179 / 193,085 (22.36%) |
| Study 6 | 324 | 347 | 21,965 / 112,428 (19.54%) |
| Study 6p | 123 | 198 | 7,358 / 24,354 (30.21%) |
| Study 7 | 322 | 651 | 49,972 / 209,622 (23.84%) |

## Values outside documented definitions

Counts below use the full source table as denominator. Duplicate counts are excess key rows beyond the first occurrence. For labelled SPSS items the check compares raw codes against the embedded label set. Some label sets can be incomplete, so an off-label code needs interpretation against the instrument. No validity limit was inferred from an observed minimum or maximum.

| Dataset | Field | Check | Count | Rows |
| --- | --- | --- | ---: | ---: |
| Study 1 GSS worksheet | Respondent key | trailing metadata lines without both key fields | 2 | 64,816 |
| Study 5 | ID | extra rows sharing a candidate key | 3 | 365 |
| Study 6 | GD_Valued | stale SPSS value labels disagree with documented recoded 1–7 scale | 305 | 324 |
| Study 6p | Gender | stale SPSS 1/2 labels disagree with stored recoded levels | 123 | 123 |
| Study 6p | GD_Valued | stale SPSS value labels disagree with documented recoded 1–7 scale | 114 | 123 |
| Study 7 | MCa_Time_2 | violates declared range or count units | 1 | 322 |
| Study 7 | MCa_Time_3 | violates declared range or count units | 1 | 322 |

## Availability of source records

The GSS workbook covers the inputs for Study 1’s released-script trends and Figures 1a–b. It cannot verify Hispanic-origin eligibility or the sample counts under that separate restriction. No survey-design variables are supplied for a weighted or design-based analysis of that workbook.

The experimental exports and the two pooled workbooks supply observations for main Tables 1–10 and Figures 2–3, with additional sheets and scripts covering Study 6p and Study 7. There is no evidence of a formally restricted or exempted headline dataset. Screening, recruitment and vendor-side verification counts before a record appears in the exports have no standalone source log. The pooled sheets have no raw-to-pooled crosswalk. Supplemental Table S3 depends in part on power simulations whose separate interim CSVs and exact RNG state are absent. See [rights and availability](../intake/rights.md) for the full map, including what the paper says and what the OSF deposit supplies.

## Variable profiles

### Pooled correlation input

| Variable | Import type / source format | Units | Levels or distinct count | Missing | Range | Skew | Floor / ceiling | Source label |
| --- | --- | --- | --- | ---: | --- | ---: | --- | --- |
| Study | str | — | 7 distinct | 0 | — | — | — | — |
| N | int64 | records | 123, 199, 258, 322, 324, 365, 407 | 0 | 123 to 407 | -0.616 | 14.29% / 14.29% | — |
| GD_ValuedxBECUT | float64 | Pearson r input | author-derived result; values omitted | 0 | — | — | — | — |
| GD_ValuedxBelong_r | float64 | Pearson r input | author-derived result; values omitted | 0 | — | — | — | — |
| GD_ValuedxNegEmot | float64 | Pearson r input | author-derived result; values omitted | 0 | — | — | — | — |
| GD_ValuedxGPE_r | float64 | Pearson r input | author-derived result; values omitted | 1 | — | — | — | — |
| WhitesIncludedxBECUT | float64 | Pearson r input | author-derived result; values omitted | 2 | — | — | — | — |
| WhitesIncludedxBelong_r | float64 | Pearson r input | author-derived result; values omitted | 2 | — | — | — | — |
| WhitesIncludedxNegEmot | float64 | Pearson r input | author-derived result; values omitted | 2 | — | — | — | — |
| WhitesIncludedxGPE_r | float64 | Pearson r input | author-derived result; values omitted | 3 | — | — | — | — |
| GD_ValuedxWhitesIncluded | float64 | Pearson r input | author-derived result; values omitted | 2 | — | — | — | — |
| GD_ValuedxWhitesValued | float64 | Pearson r input | author-derived result; values omitted | 3 | — | — | — | — |
| WhitesValuedxMinoritiesValued | float64 | Pearson r input | author-derived result; values omitted | 3 | — | — | — | — |

### Pooled raw scale, Study 2

| Variable | Import type / source format | Units | Levels or distinct count | Missing | Range | Skew | Floor / ceiling | Source label |
| --- | --- | --- | --- | ---: | --- | ---: | --- | --- |
| Study | int64 | category code | 2 | 0 | 2 to 2 | — | 100.00% / 100.00% | — |
| Population | str | category code | 1 distinct | 0 | — | — | — | — |
| Diversity | str | category code | 2 distinct | 0 | — | — | — | — |
| CoworkerRace | str | category code | 2 distinct | 0 | — | — | — | — |
| Gender | str | category code | 2 distinct | 0 | — | — | — | — |
| Master_Outlier | int64 | category code | 0, 1 | 0 | 0 to 1 | 2.276 | 87.44% / 12.56% | — |
| GD_Valued | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 3 | 1 to 7 | -1.307 | 10.20% / 38.78% | — |
| GD_Acknowledged | float64 | — | — | 199 | — | — | — | — |
| Whites_Included | float64 | — | — | 199 | — | — | — | — |
| Whites_Valued | float64 | — | — | 199 | — | — | — | — |
| Minorities_Valued | float64 | — | — | 199 | — | — | — | — |
| BECUT | float64 | — | — | 0 | 1 to 5.5 | 0.330 | 3.02% / 1.01% | — |
| Belong_r | float64 | — | — | 0 | 1 to 7 | 0.429 | 10.05% / 1.01% | — |
| NegEmot | float64 | — | — | 0 | 1 to 6 | -0.112 | 3.52% / 1.01% | — |
| GPE_r | float64 | — | — | 0 | 1 to 6.5 | 0.848 | 8.54% / 0.50% | — |
| PRS | float64 | — | — | 0 | 1.75 to 7 | -0.364 | 0.50% / 3.02% | — |
| CG | float64 | — | — | 0 | 2.44 to 5 | -0.319 | 0.50% / 5.53% | — |
| SI | float64 | — | — | 0 | 1.43 to 5 | -0.004 | 0.50% / 0.50% | — |
| IT | float64 | — | — | 0 | 1 to 7 | -0.212 | 0.50% / 3.02% | — |
| ZSB | float64 | — | — | 0 | 1 to 5.83 | 0.052 | 2.01% / 0.50% | — |
| Aff_Prej | float64 | — | — | 199 | — | — | — | — |
| Beh_Prej | float64 | — | — | 199 | — | — | — | — |
| LEI | float64 | — | — | 0 | 1 to 6.88 | 0.116 | 1.01% / 0.50% | — |
| NTB | float64 | — | — | 0 | 2 to 6.9 | -0.223 | 0.50% / 0.50% | — |
| Conservatism | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 1 | 1 to 7 | -0.174 | 5.56% / 10.61% | — |
| PIRD | float64 | — | — | 199 | — | — | — | — |
| Race | int64 | — | 8 | 0 | 8 to 8 | — | 100.00% / 100.00% | — |
| Age | int64 | years, self-report | 18, 19, 20, 21, 22, 23, 24, 26, 28, 37 | 0 | 18 to 37 | 5.027 | 61.31% / 0.50% | — |
| SES | float64 | — | 3, 4, 5, 6, 7, 8, 9, 10 | 1 | 3 to 10 | -0.315 | 2.02% / 3.54% | — |

### Pooled raw scale, Study 3

| Variable | Import type / source format | Units | Levels or distinct count | Missing | Range | Skew | Floor / ceiling | Source label |
| --- | --- | --- | --- | ---: | --- | ---: | --- | --- |
| Study | int64 | category code | 3 | 0 | 3 to 3 | — | 100.00% / 100.00% | — |
| Population | str | category code | 1 distinct | 0 | — | — | — | — |
| Diversity | str | category code | 2 distinct | 0 | — | — | — | — |
| CoworkerRace | str | category code | 2 distinct | 0 | — | — | — | — |
| Gender | str | category code | 2 distinct | 0 | — | — | — | — |
| Master_Outlier | int64 | category code | 0, 1 | 0 | 0 to 1 | 2.047 | 85.66% / 14.34% | — |
| GD_Valued | int64 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -1.554 | 4.26% / 50.39% | — |
| GD_Acknowledged | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 10 | 1 to 7 | -0.885 | 12.90% / 35.89% | — |
| Whites_Included | float64 | — | — | 258 | — | — | — | — |
| Whites_Valued | float64 | — | — | 258 | — | — | — | — |
| Minorities_Valued | float64 | — | — | 258 | — | — | — | — |
| BECUT | float64 | — | — | 0 | 1 to 7 | 0.909 | 9.30% / 0.78% | — |
| Belong_r | float64 | — | — | 0 | 1 to 7 | 0.952 | 11.63% / 3.10% | — |
| NegEmot | float64 | — | — | 0 | 1 to 7 | 0.429 | 8.91% / 0.39% | — |
| GPE_r | float64 | — | — | 0 | 1 to 5.5 | 0.560 | 10.08% / 0.39% | — |
| PRS | float64 | — | — | 0 | 1 to 7 | -0.794 | 1.55% / 3.88% | — |
| CG | float64 | — | — | 0 | 1 to 5 | -0.808 | 0.78% / 5.81% | — |
| SI | float64 | — | — | 0 | 1 to 4.71 | -0.083 | 1.16% / 0.39% | — |
| IT | float64 | — | — | 0 | 1 to 7 | -0.620 | 1.55% / 6.20% | — |
| ZSB | float64 | — | — | 0 | 1 to 7 | 0.450 | 6.20% / 0.39% | — |
| Aff_Prej | int64 | — | — | 0 | 0 to 100 | 0.956 | 25.58% / 0.78% | — |
| Beh_Prej | int64 | — | — | 0 | -100 to 100 | -0.853 | 1.16% / 24.03% | — |
| LEI | float64 | — | — | 0 | 1 to 7 | 0.009 | 2.71% / 1.16% | — |
| NTB | float64 | — | — | 258 | — | — | — | — |
| Conservatism | int64 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.173 | 19.38% / 13.95% | — |
| PIRD | float64 | — | — | 0 | 1 to 7 | -0.414 | 0.39% / 8.53% | — |
| Race | int64 | — | 8 | 0 | 8 to 8 | — | 100.00% / 100.00% | — |
| Age | int64 | years, self-report | — | 0 | 19 to 81 | 0.733 | 0.39% / 0.39% | — |
| SES | int64 | — | 1, 2, 3, 4, 5, 6, 7, 8, 9 | 0 | 1 to 9 | -0.180 | 0.39% / 0.78% | — |

### Pooled raw scale, Study 4

| Variable | Import type / source format | Units | Levels or distinct count | Missing | Range | Skew | Floor / ceiling | Source label |
| --- | --- | --- | --- | ---: | --- | ---: | --- | --- |
| Study | int64 | category code | 4 | 0 | 4 to 4 | — | 100.00% / 100.00% | — |
| Population | str | category code | 1 distinct | 0 | — | — | — | — |
| Diversity | str | category code | 2 distinct | 6 | — | — | — | — |
| CoworkerRace | float64 | category code | — | 407 | — | — | — | — |
| Gender | str | category code | 2 distinct | 8 | — | — | — | — |
| Master_Outlier | float64 | category code | 0, 1 | 4 | 0 to 1 | 3.559 | 93.55% / 6.45% | — |
| GD_Valued | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | -0.890 | 13.72% / 43.14% | — |
| GD_Acknowledged | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | -0.330 | 18.95% / 25.44% | — |
| Whites_Included | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | -0.258 | 12.47% / 23.19% | — |
| Whites_Valued | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | -1.373 | 3.74% / 52.12% | — |
| Minorities_Valued | float64 | — | — | 6 | 1 to 7 | -1.885 | 1.75% / 59.35% | — |
| BECUT | float64 | — | — | 6 | 1 to 7 | 1.021 | 8.48% / 0.25% | — |
| Belong_r | float64 | — | — | 6 | 1 to 7 | 1.137 | 11.72% / 0.25% | — |
| NegEmot | float64 | — | — | 6 | 1 to 6.2 | 0.354 | 6.23% / 0.25% | — |
| GPE_r | float64 | — | — | 6 | 1 to 7 | 1.204 | 13.97% / 0.25% | — |
| PRS | float64 | — | — | 6 | 1 to 7 | -0.612 | 0.50% / 2.99% | — |
| CG | float64 | — | — | 6 | 1 to 5 | -0.783 | 0.25% / 6.23% | — |
| SI | float64 | — | — | 6 | 1 to 5 | 0.082 | 0.25% / 0.25% | — |
| IT | float64 | — | — | 407 | — | — | — | — |
| ZSB | float64 | — | — | 407 | — | — | — | — |
| Aff_Prej | float64 | — | — | 407 | — | — | — | — |
| Beh_Prej | float64 | — | — | 407 | — | — | — | — |
| LEI | float64 | — | — | 6 | 1 to 7 | 0.229 | 3.49% / 0.25% | — |
| NTB | float64 | — | — | 6 | 1 to 6.6 | -0.101 | 0.25% / 0.50% | — |
| Conservatism | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | 0.227 | 20.20% / 6.23% | — |
| PIRD | float64 | — | — | 407 | — | — | — | — |
| Race | float64 | — | 1, 4, 7, 8, 9 | 6 | 1 to 9 | -10.379 | 0.50% / 0.75% | — |
| Age | float64 | years, self-report | — | 6 | 18 to 81 | 0.789 | 0.25% / 0.25% | — |
| SES | float64 | — | 1, 2, 3, 4, 5, 6, 7, 8, 9 | 6 | 1 to 9 | -0.286 | 1.50% / 0.50% | — |

### Pooled raw scale, Study 5

| Variable | Import type / source format | Units | Levels or distinct count | Missing | Range | Skew | Floor / ceiling | Source label |
| --- | --- | --- | --- | ---: | --- | ---: | --- | --- |
| Study | int64 | category code | 5 | 0 | 5 to 5 | — | 100.00% / 100.00% | — |
| Population | str | category code | 1 distinct | 0 | — | — | — | — |
| Diversity | str | category code | 4 distinct | 0 | — | — | — | — |
| CoworkerRace | float64 | category code | — | 365 | — | — | — | — |
| Gender | str | category code | 2 distinct | 0 | — | — | — | — |
| Master_Outlier | int64 | category code | 0, 1 | 0 | 0 to 1 | 2.603 | 89.59% / 10.41% | — |
| GD_Valued | int64 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -1.370 | 5.75% / 44.11% | — |
| GD_Acknowledged | int64 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.959 | 9.59% / 35.62% | — |
| Whites_Included | int64 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.179 | 10.68% / 16.44% | — |
| Whites_Valued | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 1 | 1 to 7 | -1.280 | 1.65% / 47.80% | — |
| Minorities_Valued | float64 | — | — | 0 | 1 to 7 | -1.793 | 1.10% / 53.42% | — |
| BECUT | float64 | — | — | 0 | 1 to 5.67 | 0.375 | 4.38% / 0.27% | — |
| Belong_r | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 1 | 1 to 7 | 0.720 | 10.99% / 1.10% | — |
| NegEmot | float64 | — | — | 0 | 1 to 6.2 | 0.159 | 6.30% / 0.27% | — |
| GPE_r | float64 | — | — | 0 | 1 to 4.88 | 0.492 | 12.60% / 0.27% | — |
| PRS | float64 | — | — | 0 | 1 to 7 | -0.299 | 0.27% / 1.64% | — |
| CG | float64 | — | — | 0 | 2.89 to 5 | -0.340 | 0.55% / 6.03% | — |
| SI | float64 | — | — | 0 | 1.43 to 4.86 | 0.046 | 0.27% / 0.55% | — |
| IT | float64 | — | — | 0 | 2.33 to 7 | -0.297 | 0.27% / 8.22% | — |
| ZSB | float64 | — | — | 0 | 1 to 6 | 0.429 | 6.03% / 0.82% | — |
| Aff_Prej | float64 | — | — | 1 | 0 to 95 | 1.286 | 41.76% / 0.27% | — |
| Beh_Prej | int64 | — | — | 0 | -100 to 100 | -0.779 | 0.82% / 14.25% | — |
| LEI | float64 | — | — | 0 | 1 to 6 | 0.082 | 1.64% / 0.82% | — |
| NTB | float64 | — | — | 0 | 1 to 7 | -0.226 | 0.82% / 1.37% | — |
| Conservatism | int64 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.058 | 11.78% / 7.95% | — |
| PIRD | float64 | — | — | 365 | — | — | — | — |
| Race | int64 | — | 4, 8, 9 | 0 | 4 to 9 | -7.862 | 1.37% / 0.82% | — |
| Age | int64 | years, self-report | 18, 19, 20, 21, 22, 24, 28, 29, 32, 42, 51 | 0 | 18 to 51 | 8.426 | 53.70% / 0.27% | — |
| SES | float64 | — | 2, 3, 4, 5, 6, 7, 8, 9, 10 | 1 | 2 to 10 | -0.566 | 0.27% / 2.47% | — |

### Pooled raw scale, Study 6

| Variable | Import type / source format | Units | Levels or distinct count | Missing | Range | Skew | Floor / ceiling | Source label |
| --- | --- | --- | --- | ---: | --- | ---: | --- | --- |
| Study | int64 | category code | 6 | 0 | 6 to 6 | — | 100.00% / 100.00% | — |
| Population | str | category code | 1 distinct | 0 | — | — | — | — |
| Diversity | str | category code | 4 distinct | 0 | — | — | — | — |
| CoworkerRace | float64 | category code | — | 324 | — | — | — | — |
| Gender | str | category code | 2 distinct | 0 | — | — | — | — |
| Master_Outlier | int64 | category code | 0, 1 | 0 | 0 to 1 | 2.025 | 85.49% / 14.51% | — |
| GD_Valued | int64 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -1.755 | 4.01% / 52.78% | — |
| GD_Acknowledged | int64 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -1.317 | 4.63% / 42.28% | — |
| Whites_Included | int64 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.296 | 14.81% / 17.59% | — |
| Whites_Valued | float64 | — | — | 324 | — | — | — | — |
| Minorities_Valued | float64 | — | — | 324 | — | — | — | — |
| BECUT | float64 | — | — | 0 | 1 to 7 | 0.749 | 10.19% / 0.31% | — |
| Belong_r | float64 | — | — | 0 | 1 to 7 | 0.834 | 14.81% / 5.25% | — |
| NegEmot | float64 | — | — | 0 | 1 to 7 | 0.489 | 8.95% / 0.62% | — |
| GPE_r | float64 | — | — | 0 | 1 to 7 | 1.329 | 21.91% / 0.31% | — |
| PRS | float64 | — | — | 0 | 1 to 7 | -0.724 | 2.16% / 4.01% | — |
| CG | float64 | — | — | 324 | — | — | — | — |
| SI | float64 | — | — | 324 | — | — | — | — |
| IT | float64 | — | — | 324 | — | — | — | — |
| ZSB | float64 | — | — | 324 | — | — | — | — |
| Aff_Prej | float64 | — | — | 324 | — | — | — | — |
| Beh_Prej | float64 | — | — | 324 | — | — | — | — |
| LEI | float64 | — | — | 0 | 1 to 7 | 0.033 | 4.01% / 0.93% | — |
| NTB | float64 | — | — | 0 | 1 to 7 | -0.127 | 2.47% / 1.85% | — |
| Conservatism | int64 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.370 | 17.59% / 6.79% | — |
| PIRD | float64 | — | — | 324 | — | — | — | — |
| Race | int64 | — | 7, 8 | 0 | 7 to 8 | -18.000 | 0.31% / 99.69% | — |
| Age | int64 | years, self-report | — | 0 | 19 to 75 | 1.181 | 0.31% / 0.31% | — |
| SES | int64 | — | 1, 2, 3, 4, 5, 6, 7, 8, 9 | 0 | 1 to 9 | -0.102 | 1.85% / 0.62% | — |

### Pooled raw scale, Study 6p

| Variable | Import type / source format | Units | Levels or distinct count | Missing | Range | Skew | Floor / ceiling | Source label |
| --- | --- | --- | --- | ---: | --- | ---: | --- | --- |
| Study | str | category code | 1 distinct | 0 | — | — | — | — |
| Population | str | category code | 1 distinct | 0 | — | — | — | — |
| Diversity | str | category code | 4 distinct | 0 | — | — | — | — |
| CoworkerRace | float64 | category code | — | 123 | — | — | — | — |
| Gender | str | category code | 2 distinct | 0 | — | — | — | — |
| Master_Outlier | int64 | category code | 0 | 0 | 0 to 0 | — | 100.00% / 100.00% | — |
| GD_Valued | int64 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -1.560 | 4.07% / 47.15% | — |
| GD_Acknowledged | int64 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -1.357 | 4.88% / 36.59% | — |
| Whites_Included | int64 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.580 | 8.13% / 26.83% | — |
| Whites_Valued | int64 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -1.211 | 3.25% / 42.28% | — |
| Minorities_Valued | float64 | — | 3, 3.33, 4, 4.33, 4.67, 5, 5.33, 5.67, 6, 6.33, 7 | 0 | 3 to 7 | -1.271 | 0.81% / 53.66% | — |
| BECUT | float64 | — | — | 0 | 1 to 7 | 0.942 | 4.88% / 0.81% | — |
| Belong_r | float64 | — | 1, 1.5, 2, 2.5, 3, 3.5, 4, 4.5, 5, 5.5, 6, 7 | 0 | 1 to 7 | 0.937 | 17.07% / 2.44% | — |
| NegEmot | float64 | — | — | 0 | 1 to 7 | 0.923 | 8.94% / 1.63% | — |
| GPE_r | float64 | — | — | 123 | — | — | — | — |
| PRS | float64 | — | — | 0 | 1 to 7 | -0.677 | 0.81% / 4.07% | — |
| CG | float64 | — | — | 123 | — | — | — | — |
| SI | float64 | — | — | 123 | — | — | — | — |
| IT | float64 | — | — | 123 | — | — | — | — |
| ZSB | float64 | — | — | 123 | — | — | — | — |
| Aff_Prej | float64 | — | — | 123 | — | — | — | — |
| Beh_Prej | float64 | — | — | 123 | — | — | — | — |
| LEI | float64 | — | — | 123 | — | — | — | — |
| NTB | float64 | — | — | 123 | — | — | — | — |
| Conservatism | float64 | — | 1, 3, 4, 5, 6 | 12 | 1 to 6 | -0.874 | 17.12% / 50.45% | — |
| PIRD | float64 | — | — | 123 | — | — | — | — |
| Race | int64 | — | 8, 9 | 0 | 8 to 9 | 11.091 | 99.19% / 0.81% | — |
| Age | int64 | years, self-report | — | 0 | 18 to 75 | 1.019 | 0.81% / 0.81% | — |
| SES | int64 | — | 1, 2, 3, 4, 5, 6, 7, 8, 9 | 0 | 1 to 9 | 0.222 | 1.63% / 0.81% | — |

### Pooled raw scale, Study 7

| Variable | Import type / source format | Units | Levels or distinct count | Missing | Range | Skew | Floor / ceiling | Source label |
| --- | --- | --- | --- | ---: | --- | ---: | --- | --- |
| Study | int64 | category code | 7 | 0 | 7 to 7 | — | 100.00% / 100.00% | — |
| Population | str | category code | 1 distinct | 0 | — | — | — | — |
| Diversity | str | category code | 4 distinct | 0 | — | — | — | — |
| CoworkerRace | float64 | category code | — | 322 | — | — | — | — |
| Gender | str | category code | 2 distinct | 0 | — | — | — | — |
| Master_Outlier | int64 | category code | 0, 1 | 0 | 0 to 1 | 2.750 | 90.37% / 9.63% | — |
| GD_Valued | int64 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -1.563 | 8.07% / 48.76% | — |
| GD_Acknowledged | int64 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -1.195 | 8.07% / 43.48% | — |
| Whites_Included | int64 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.716 | 5.59% / 35.09% | — |
| Whites_Valued | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 1 | 1 to 7 | -1.578 | 2.49% / 55.14% | — |
| Minorities_Valued | float64 | — | — | 2 | 1 to 7 | -2.006 | 0.94% / 62.19% | — |
| BECUT | float64 | — | — | 0 | 1 to 6.83 | 0.759 | 9.01% / 0.31% | — |
| Belong_r | float64 | — | — | 0 | 1 to 7 | 1.054 | 13.35% / 1.86% | — |
| NegEmot | float64 | — | — | 0 | 1 to 7 | 0.637 | 8.39% / 0.31% | — |
| GPE_r | float64 | — | — | 0 | 1 to 7 | 1.459 | 11.80% / 0.62% | — |
| PRS | float64 | — | — | 0 | 1 to 7 | -0.708 | 0.93% / 4.66% | — |
| CG | float64 | — | — | 0 | 1 to 5 | -0.967 | 0.62% / 8.39% | — |
| SI | float64 | — | — | 0 | 1 to 5 | 0.009 | 1.86% / 1.24% | — |
| IT | float64 | — | — | 0 | 1 to 7 | -0.706 | 0.93% / 6.83% | — |
| ZSB | float64 | — | — | 322 | — | — | — | — |
| Aff_Prej | float64 | — | — | 2 | 0 to 98 | 1.278 | 26.56% / 0.31% | — |
| Beh_Prej | int64 | — | — | 0 | -80 to 100 | -0.530 | 0.31% / 26.09% | — |
| LEI | float64 | — | — | 0 | 1 to 7 | -0.010 | 2.17% / 0.62% | — |
| NTB | float64 | — | — | 0 | 1 to 7 | -0.285 | 1.86% / 1.24% | — |
| Conservatism | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 2 | 1 to 7 | 0.229 | 17.50% / 8.44% | — |
| PIRD | float64 | — | — | 0 | 1 to 7 | -0.717 | 0.31% / 2.80% | — |
| Race | int64 | — | 8 | 0 | 8 to 8 | — | 100.00% / 100.00% | — |
| Age | int64 | years, self-report | — | 0 | 18 to 79 | 0.847 | 0.31% / 0.31% | — |
| SES | int64 | — | 1, 2, 3, 4, 5, 6, 7, 8, 9 | 0 | 1 to 9 | -0.119 | 1.55% / 0.93% | — |

### Pooled standardized, Study 2

| Variable | Import type / source format | Units | Levels or distinct count | Missing | Range | Skew | Floor / ceiling | Source label |
| --- | --- | --- | --- | ---: | --- | ---: | --- | --- |
| Study | int64 | category code | 2 | 0 | 2 to 2 | — | 100.00% / 100.00% | — |
| Population | str | category code | 1 distinct | 0 | — | — | — | — |
| Diversity | str | category code | 2 distinct | 0 | — | — | — | — |
| CoworkerRace | str | category code | 2 distinct | 0 | — | — | — | — |
| Gender | str | category code | 2 distinct | 0 | — | — | — | — |
| Master_Outlier | int64 | category code | 0, 1 | 0 | 0 to 1 | 2.276 | 87.44% / 12.56% | — |
| ZGD_Valued | float64 | standard deviations | -2.33816, -1.81201, -1.28586, -0.7597, -0.23355, 0.29261, 0.81876 | 3 | -2.33816 to 0.81876 | -1.307 | 10.20% / 38.78% | — |
| ZGD_Acknowledged | float64 | standard deviations | — | 199 | — | — | — | — |
| ZWhites_Included | float64 | standard deviations | — | 199 | — | — | — | — |
| ZWhites_Valued | float64 | standard deviations | — | 199 | — | — | — | — |
| ZMinorities_Valued | float64 | standard deviations | — | 199 | — | — | — | — |
| ZBECUT | float64 | standard deviations | — | 0 | -1.89454 to 2.75357 | 0.331 | 3.02% / 1.01% | — |
| ZBelong_r | float64 | standard deviations | — | 0 | -1.51543 to 2.57366 | 0.429 | 10.05% / 1.01% | — |
| ZNegEmot | float64 | standard deviations | — | 0 | -2.02614 to 2.36987 | -0.112 | 3.52% / 1.01% | — |
| ZGPE_r | float64 | standard deviations | — | 0 | -1.60539 to 4.99404 | 0.851 | 8.54% / 0.50% | — |
| ZPRS | float64 | standard deviations | — | 0 | -3.27452 to 2.24776 | -0.364 | 0.50% / 3.02% | — |
| ZCG | float64 | standard deviations | — | 0 | -3.24907 to 1.82116 | -0.321 | 0.50% / 5.53% | — |
| ZSI | float64 | standard deviations | — | 0 | -2.66297 to 3.20949 | -0.004 | 0.50% / 0.50% | — |
| ZIT | float64 | standard deviations | — | 0 | -3.3492 to 2.11509 | -0.213 | 0.50% / 3.02% | — |
| ZZSB | float64 | standard deviations | — | 0 | -2.18033 to 2.66475 | 0.052 | 2.01% / 0.50% | — |
| ZAff_Prej | float64 | standard deviations | — | 199 | — | — | — | — |
| ZBeh_Prej | float64 | standard deviations | — | 199 | — | — | — | — |
| ZLEI | float64 | standard deviations | — | 0 | -2.38822 to 2.97353 | 0.116 | 1.01% / 0.50% | — |
| ZNTB | float64 | standard deviations | — | 0 | -2.74851 to 2.27129 | -0.223 | 0.50% / 0.50% | — |
| ZConservatism | float64 | standard deviations | -1.8697, -1.30537, -0.74104, -0.17671, 0.38762, 0.95195, 1.51628 | 1 | -1.8697 to 1.51628 | -0.174 | 5.56% / 10.61% | — |
| ZPIRD | float64 | standard deviations | — | 199 | — | — | — | — |
| Race | int64 | — | 8 | 0 | 8 to 8 | — | 100.00% / 100.00% | — |
| ZAge | float64 | standard deviations | -0.4441516, 0.04688267, 0.537917, 1.028951, 1.519986, 2.01102, 2.502054, 3.484123, 4.466192, 8.8855 | 0 | -0.4441516 to 8.8855 | 5.027 | 61.31% / 0.50% | — |
| ZSES | float64 | standard deviations | -4.99963, -2.833488, -2.111441, -1.389394, -0.6673466, 0.05470054, 0.7767477, 1.498795, 2.220842 | 0 | -4.99963 to 2.220842 | -0.730 | 0.50% / 3.52% | — |

### Pooled standardized, Study 3

| Variable | Import type / source format | Units | Levels or distinct count | Missing | Range | Skew | Floor / ceiling | Source label |
| --- | --- | --- | --- | ---: | --- | ---: | --- | --- |
| Study | int64 | category code | 3 | 0 | 3 to 3 | — | 100.00% / 100.00% | — |
| Population | str | category code | 1 distinct | 0 | — | — | — | — |
| Diversity | str | category code | 2 distinct | 0 | — | — | — | — |
| CoworkerRace | str | category code | 2 distinct | 0 | — | — | — | — |
| Gender | str | category code | 2 distinct | 0 | — | — | — | — |
| Master_Outlier | int64 | category code | 0, 1 | 0 | 0 to 1 | 2.047 | 85.66% / 14.34% | — |
| ZGD_Valued | float64 | standard deviations | -2.98611, -2.3673, -1.74849, -1.12969, -0.51088, 0.10793, 0.72674 | 0 | -2.98611 to 0.72674 | -1.554 | 4.26% / 50.39% | — |
| ZGD_Acknowledged | float64 | standard deviations | -1.9779, -1.4951, -1.01231, -0.52952, -0.04672, 0.43607, 0.91887 | 10 | -1.9779 to 0.91887 | -0.885 | 12.90% / 35.89% | — |
| ZWhites_Included | float64 | standard deviations | — | 258 | — | — | — | — |
| ZWhites_Valued | float64 | standard deviations | — | 258 | — | — | — | — |
| ZMinorities_Valued | float64 | standard deviations | — | 258 | — | — | — | — |
| ZBECUT | float64 | standard deviations | — | 0 | -1.29438 to 3.53964 | 0.909 | 9.30% / 0.78% | — |
| ZBelong_r | float64 | standard deviations | — | 0 | -1.30706 to 2.81797 | 0.952 | 11.63% / 3.10% | — |
| ZNegEmot | float64 | standard deviations | — | 0 | -1.44329 to 3.26627 | 0.429 | 8.91% / 0.39% | — |
| ZGPE_r | float64 | standard deviations | — | 0 | -1.52378 to 3.47548 | 0.561 | 10.08% / 0.39% | — |
| ZPRS | float64 | standard deviations | — | 0 | -3.59418 to 1.93093 | -0.794 | 1.55% / 3.88% | — |
| ZCG | float64 | standard deviations | — | 0 | -3.54946 to 1.42375 | -0.808 | 0.78% / 5.81% | — |
| ZSI | float64 | standard deviations | — | 0 | -2.49326 to 2.24733 | -0.083 | 1.16% / 0.39% | — |
| ZIT | float64 | standard deviations | — | 0 | -3.40319 to 1.70572 | -0.619 | 1.55% / 6.20% | — |
| ZZSB | float64 | standard deviations | — | 0 | -1.5548 to 3.02093 | 0.449 | 6.20% / 0.39% | — |
| ZAff_Prej | float64 | standard deviations | — | 0 | -1.01783 to 3.19794 | 0.956 | 25.58% / 0.78% | — |
| ZBeh_Prej | float64 | standard deviations | — | 0 | -3.2488 to 1.08607 | -0.853 | 1.16% / 24.03% | — |
| ZLEI | float64 | standard deviations | — | 0 | -2.19952 to 2.43372 | 0.010 | 2.71% / 1.16% | — |
| ZNTB | float64 | standard deviations | — | 258 | — | — | — | — |
| ZConservatism | float64 | standard deviations | -1.28454, -0.81578, -0.34703, 0.12173, 0.59049, 1.05925, 1.528 | 0 | -1.28454 to 1.528 | 0.173 | 19.38% / 13.95% | — |
| ZPIRD | float64 | standard deviations | — | 0 | -3.15958 to 1.55694 | -0.414 | 0.39% / 8.53% | — |
| Race | int64 | — | 8 | 0 | 8 to 8 | — | 100.00% / 100.00% | — |
| ZAge | float64 | standard deviations | — | 0 | -1.634983 to 3.189438 | 0.733 | 0.39% / 0.39% | — |
| ZSES | float64 | standard deviations | -2.664778, -2.024636, -1.384494, -0.7443513, -0.1042092, 0.535933, 1.176075, 1.816217, 2.456359 | 0 | -2.664778 to 2.456359 | -0.180 | 0.39% / 0.78% | — |

### Pooled standardized, Study 4

| Variable | Import type / source format | Units | Levels or distinct count | Missing | Range | Skew | Floor / ceiling | Source label |
| --- | --- | --- | --- | ---: | --- | ---: | --- | --- |
| Study | int64 | category code | 4 | 0 | 4 to 4 | — | 100.00% / 100.00% | — |
| Population | str | category code | 1 distinct | 0 | — | — | — | — |
| Diversity | str | category code | 2 distinct | 6 | — | — | — | — |
| CoworkerRace | float64 | category code | — | 407 | — | — | — | — |
| Gender | str | category code | 2 distinct | 8 | — | — | — | — |
| Master_Outlier | float64 | category code | 0, 1 | 4 | 0 to 1 | 3.559 | 93.55% / 6.45% | — |
| ZGD_Valued | float64 | standard deviations | -1.32174, -0.3217402, 0.6782598, 1.67826, 2.67826, 3.67826, 4.67826 | 6 | -1.32174 to 4.67826 | -0.890 | 13.72% / 43.14% | — |
| ZGD_Acknowledged | float64 | standard deviations | -0.9214854, 0.07851459, 1.078515, 2.078515, 3.078515, 4.078515, 5.078515 | 6 | -0.9214854 to 5.078515 | -0.330 | 18.95% / 25.44% | — |
| ZWhites_Included | float64 | standard deviations | -1.237946, -0.237946, 0.762054, 1.762054, 2.762054, 3.762054, 4.762054 | 6 | -1.237946 to 4.762054 | -0.258 | 12.47% / 23.19% | — |
| ZWhites_Valued | float64 | standard deviations | -2.624316, -1.624316, -0.6243155, 0.3756845, 1.375684, 2.375684, 3.375684 | 6 | -2.624316 to 3.375684 | -1.373 | 3.74% / 52.12% | — |
| ZMinorities_Valued | float64 | standard deviations | — | 6 | -3.780801 to 2.219199 | -1.885 | 1.75% / 59.35% | — |
| ZBECUT | float64 | standard deviations | — | 6 | -1.18697 to 4.81303 | 1.021 | 8.48% / 0.25% | — |
| ZBelong_r | float64 | standard deviations | — | 6 | -1.200092 to 4.799908 | 1.137 | 11.72% / 0.25% | — |
| ZNegEmot | float64 | standard deviations | — | 6 | -1.353686 to 3.846314 | 0.354 | 6.23% / 0.25% | — |
| ZGPE_r | float64 | standard deviations | — | 6 | -1.429678 to 4.570322 | 1.204 | 13.97% / 0.25% | — |
| ZPRS | float64 | standard deviations | — | 6 | -4.107662 to 1.892338 | -0.612 | 0.50% / 2.99% | — |
| ZCG | float64 | standard deviations | — | 6 | -4.815032 to 1.51959 | -0.783 | 0.25% / 6.23% | — |
| ZSI | float64 | standard deviations | — | 6 | -2.732788 to 3.124006 | 0.082 | 0.25% / 0.25% | — |
| ZIT | float64 | standard deviations | — | 407 | — | — | — | — |
| ZZSB | float64 | standard deviations | — | 407 | — | — | — | — |
| ZAff_Prej | float64 | standard deviations | — | 407 | — | — | — | — |
| ZBeh_Prej | float64 | standard deviations | — | 407 | — | — | — | — |
| ZLEI | float64 | standard deviations | — | 6 | -1.70256 to 4.29744 | 0.229 | 3.49% / 0.25% | — |
| ZNTB | float64 | standard deviations | — | 6 | -3.17472 to 2.42528 | -0.101 | 0.25% / 0.50% | — |
| ZConservatism | float64 | standard deviations | -0.8255225, 0.1744775, 1.174477, 2.174477, 3.174477, 4.174477, 5.174477 | 6 | -0.8255225 to 5.174477 | 0.227 | 20.20% / 6.23% | — |
| ZPIRD | float64 | standard deviations | — | 407 | — | — | — | — |
| Race | float64 | — | 1, 4, 7, 8, 9 | 6 | 1 to 9 | -10.379 | 0.50% / 0.75% | — |
| ZAge | float64 | standard deviations | — | 6 | -1.663995 to 3.424675 | 0.789 | 0.25% / 0.25% | — |
| ZSES | float64 | standard deviations | -2.365087, -1.790299, -1.215511, -0.6407236, -0.0659358, 0.5088521, 1.08364, 1.658428, 2.233216 | 6 | -2.365087 to 2.233216 | -0.286 | 1.50% / 0.50% | — |

### Pooled standardized, Study 5

| Variable | Import type / source format | Units | Levels or distinct count | Missing | Range | Skew | Floor / ceiling | Source label |
| --- | --- | --- | --- | ---: | --- | ---: | --- | --- |
| Study | int64 | category code | 5 | 0 | 5 to 5 | — | 100.00% / 100.00% | — |
| Population | str | category code | 1 distinct | 0 | — | — | — | — |
| Diversity | str | category code | 4 distinct | 0 | — | — | — | — |
| CoworkerRace | float64 | category code | — | 365 | — | — | — | — |
| Gender | str | category code | 2 distinct | 0 | — | — | — | — |
| Master_Outlier | int64 | category code | 0, 1 | 0 | 0 to 1 | 2.603 | 89.59% / 10.41% | — |
| ZGD_Valued | float64 | standard deviations | -2.67763, -2.10035, -1.52307, -0.94579, -0.36851, 0.20877, 0.78605 | 0 | -2.67763 to 0.78605 | -1.370 | 5.75% / 44.11% | — |
| ZGD_Acknowledged | float64 | standard deviations | -2.10167, -1.60094, -1.10022, -0.5995, -0.09877, 0.40195, 0.90267 | 0 | -2.10167 to 0.90267 | -0.959 | 9.59% / 35.62% | — |
| ZWhites_Included | float64 | standard deviations | -1.71339, -1.19093, -0.66847, -0.146, 0.37646, 0.89892, 1.42138 | 0 | -1.71339 to 1.42138 | -0.179 | 10.68% / 16.44% | — |
| ZWhites_Valued | float64 | standard deviations | -3.335, -2.64604, -1.95709, -1.26813, -0.57918, 0.10978, 0.79873 | 1 | -3.335 to 0.79873 | -1.280 | 1.65% / 47.80% | — |
| ZMinorities_Valued | float64 | standard deviations | — | 0 | -4.48023 to 0.71298 | -1.793 | 1.10% / 53.42% | — |
| ZBECUT | float64 | standard deviations | — | 0 | -1.76 to 3.23922 | 0.375 | 4.38% / 0.27% | — |
| ZBelong_r | float64 | standard deviations | -1.4762, -0.69177, 0.09267, 0.8771, 1.66154, 2.44597, 3.2304 | 1 | -1.4762 to 3.2304 | 0.720 | 10.99% / 1.10% | — |
| ZNegEmot | float64 | standard deviations | — | 0 | -1.6906 to 2.75244 | 0.159 | 6.30% / 0.27% | — |
| ZGPE_r | float64 | standard deviations | — | 0 | -1.4317 to 3.26251 | 0.493 | 12.60% / 0.27% | — |
| ZPRS | float64 | standard deviations | — | 0 | -4.31093 to 2.62839 | -0.299 | 0.27% / 1.64% | — |
| ZCG | float64 | standard deviations | — | 0 | -2.69551 to 1.6028 | -0.343 | 0.55% / 6.03% | — |
| ZSI | float64 | standard deviations | — | 0 | -2.72764 to 3.02582 | 0.045 | 0.27% / 0.55% | — |
| ZIT | float64 | standard deviations | — | 0 | -3.49324 to 1.73383 | -0.296 | 0.27% / 8.22% | — |
| ZZSB | float64 | standard deviations | — | 0 | -1.64139 to 2.92672 | 0.429 | 6.03% / 0.82% | — |
| ZAff_Prej | float64 | standard deviations | — | 1 | -0.81478 to 4.5023 | 1.286 | 41.76% / 0.27% | — |
| ZBeh_Prej | float64 | standard deviations | — | 0 | -3.60779 to 1.40303 | -0.779 | 0.82% / 14.25% | — |
| ZLEI | float64 | standard deviations | — | 0 | -2.13883 to 2.59324 | 0.083 | 1.64% / 0.82% | — |
| ZNTB | float64 | standard deviations | — | 0 | -2.71027 to 1.99483 | -0.226 | 0.82% / 1.37% | — |
| ZConservatism | float64 | standard deviations | -1.57607, -1.04243, -0.50879, 0.02485, 0.5585, 1.09214, 1.62578 | 0 | -1.57607 to 1.62578 | -0.058 | 11.78% / 7.95% | — |
| ZPIRD | float64 | standard deviations | — | 365 | — | — | — | — |
| Race | int64 | — | 4, 8, 9 | 0 | 4 to 9 | -7.862 | 1.37% / 0.82% | — |
| ZAge | float64 | standard deviations | -0.3803144, 0.0140457, 0.4084058, 0.8027659, 1.197126, 1.985846, 3.563286, 3.957646, 5.140727, 9.084327, 12.63357 | 0 | -0.3803144 to 12.63357 | 8.426 | 53.70% / 0.27% | — |
| ZSES | float64 | standard deviations | -4.721173, -3.372266, -2.697813, -2.02336, -1.348907, -0.6744533, 0, 0.6744533, 1.348907, 2.02336 | 0 | -4.721173 to 2.02336 | -0.747 | 0.27% / 2.47% | — |

### Pooled standardized, Study 6

| Variable | Import type / source format | Units | Levels or distinct count | Missing | Range | Skew | Floor / ceiling | Source label |
| --- | --- | --- | --- | ---: | --- | ---: | --- | --- |
| Study | int64 | category code | 6 | 0 | 6 to 6 | — | 100.00% / 100.00% | — |
| Population | str | category code | 1 distinct | 0 | — | — | — | — |
| Diversity | str | category code | 4 distinct | 0 | — | — | — | — |
| CoworkerRace | float64 | category code | — | 324 | — | — | — | — |
| Gender | str | category code | 2 distinct | 0 | — | — | — | — |
| Master_Outlier | int64 | category code | 0, 1 | 0 | 0 to 1 | 2.025 | 85.49% / 14.51% | — |
| ZGD_Valued | float64 | standard deviations | -3.18004, -2.53648, -1.89293, -1.24937, -0.60582, 0.03774, 0.68129 | 0 | -3.18004 to 0.68129 | -1.755 | 4.01% / 52.78% | — |
| ZGD_Acknowledged | float64 | standard deviations | -2.73803, -2.14503, -1.55204, -0.95904, -0.36605, 0.22695, 0.81994 | 0 | -2.73803 to 0.81994 | -1.317 | 4.63% / 42.28% | — |
| ZWhites_Included | float64 | standard deviations | -1.65761, -1.15941, -0.6612, -0.16299, 0.33521, 0.83342, 1.33162 | 0 | -1.65761 to 1.33162 | -0.296 | 14.81% / 17.59% | — |
| ZWhites_Valued | float64 | standard deviations | — | 324 | — | — | — | — |
| ZMinorities_Valued | float64 | standard deviations | — | 324 | — | — | — | — |
| ZBECUT | float64 | standard deviations | — | 0 | -1.28541 to 2.91315 | 0.750 | 10.19% / 0.31% | — |
| ZBelong_r | float64 | standard deviations | — | 0 | -1.20413 to 2.32654 | 0.834 | 14.81% / 5.25% | — |
| ZNegEmot | float64 | standard deviations | — | 0 | -1.43969 to 3.08611 | 0.489 | 8.95% / 0.62% | — |
| ZGPE_r | float64 | standard deviations | — | 0 | -1.11621 to 4.54937 | 1.329 | 21.91% / 0.31% | — |
| ZPRS | float64 | standard deviations | — | 0 | -3.08922 to 1.87088 | -0.724 | 2.16% / 4.01% | — |
| ZCG | float64 | standard deviations | — | 324 | — | — | — | — |
| ZSI | float64 | standard deviations | — | 324 | — | — | — | — |
| ZIT | float64 | standard deviations | — | 324 | — | — | — | — |
| ZZSB | float64 | standard deviations | — | 324 | — | — | — | — |
| ZAff_Prej | float64 | standard deviations | — | 324 | — | — | — | — |
| ZBeh_Prej | float64 | standard deviations | — | 324 | — | — | — | — |
| ZLEI | float64 | standard deviations | — | 0 | -1.93209 to 2.61717 | 0.034 | 4.01% / 0.93% | — |
| ZNTB | float64 | standard deviations | — | 0 | -2.29168 to 2.15445 | -0.127 | 2.47% / 1.85% | — |
| ZConservatism | float64 | standard deviations | -1.29078, -0.76073, -0.23067, 0.29938, 0.82944, 1.35949, 1.88955 | 0 | -1.29078 to 1.88955 | 0.370 | 17.59% / 6.79% | — |
| ZPIRD | float64 | standard deviations | — | 324 | — | — | — | — |
| Race | int64 | — | 7, 8 | 0 | 7 to 8 | -18.000 | 0.31% / 99.69% | — |
| ZAge | float64 | standard deviations | — | 0 | -1.497962 to 3.427559 | 1.181 | 0.31% / 0.31% | — |
| ZSES | float64 | standard deviations | -2.260602, -1.676057, -1.091512, -0.5069665, 0.07757851, 0.6621236, 1.246669, 1.831214, 2.415759 | 0 | -2.260602 to 2.415759 | -0.102 | 1.85% / 0.62% | — |

### Pooled standardized, Study 6p

| Variable | Import type / source format | Units | Levels or distinct count | Missing | Range | Skew | Floor / ceiling | Source label |
| --- | --- | --- | --- | ---: | --- | ---: | --- | --- |
| Study | str | category code | 1 distinct | 0 | — | — | — | — |
| Population | str | category code | 1 distinct | 0 | — | — | — | — |
| Diversity | str | category code | 4 distinct | 0 | — | — | — | — |
| CoworkerRace | float64 | category code | — | 123 | — | — | — | — |
| Gender | str | category code | 2 distinct | 0 | — | — | — | — |
| Master_Outlier | int64 | category code | 0 | 0 | 0 to 0 | — | 100.00% / 100.00% | — |
| ZGD_Valued | float64 | standard deviations | -2.96215, -2.34462, -1.72708, -1.10955, -0.49202, 0.12551, 0.74305 | 0 | -2.96215 to 0.74305 | -1.560 | 4.07% / 47.15% | — |
| ZGD_Acknowledged | float64 | standard deviations | -2.80571, -2.19383, -1.58194, -0.97006, -0.35818, 0.25371, 0.86559 | 0 | -2.80571 to 0.86559 | -1.357 | 4.88% / 36.59% | — |
| ZWhites_Included | float64 | standard deviations | -2.04127, -1.51269, -0.98411, -0.45553, 0.07306, 0.60164, 1.13022 | 0 | -2.04127 to 1.13022 | -0.580 | 8.13% / 26.83% | — |
| ZWhites_Valued | float64 | standard deviations | -3.00322, -2.36191, -1.72059, -1.07928, -0.43797, 0.20334, 0.84465 | 0 | -3.00322 to 0.84465 | -1.211 | 3.25% / 42.28% | — |
| ZMinorities_Valued | float64 | standard deviations | -3.29019, -2.95294, -2.27845, -1.94121, -1.60397, -1.26672, -0.92948, -0.59223, -0.25499, 0.08225, 0.75674 | 0 | -3.29019 to 0.75674 | -1.271 | 0.81% / 53.66% | — |
| ZBECUT | float64 | standard deviations | — | 0 | -1.30238 to 3.52352 | 0.942 | 4.88% / 0.81% | — |
| ZBelong_r | float64 | standard deviations | -1.20187, -0.85156, -0.50126, -0.15095, 0.19936, 0.54967, 0.89998, 1.25029, 1.6006, 1.95091, 2.30122, 3.00183 | 0 | -1.20187 to 3.00183 | 0.937 | 17.07% / 2.44% | — |
| ZNegEmot | float64 | standard deviations | — | 0 | -1.33898 to 3.30466 | 0.923 | 8.94% / 1.63% | — |
| ZGPE_r | float64 | standard deviations | — | 123 | — | — | — | — |
| ZPRS | float64 | standard deviations | — | 0 | -3.93863 to 2.00556 | -0.677 | 0.81% / 4.07% | — |
| ZCG | float64 | standard deviations | — | 123 | — | — | — | — |
| ZSI | float64 | standard deviations | — | 123 | — | — | — | — |
| ZIT | float64 | standard deviations | — | 123 | — | — | — | — |
| ZZSB | float64 | standard deviations | — | 123 | — | — | — | — |
| ZAff_Prej | float64 | standard deviations | — | 123 | — | — | — | — |
| ZBeh_Prej | float64 | standard deviations | — | 123 | — | — | — | — |
| ZLEI | float64 | standard deviations | — | 123 | — | — | — | — |
| ZNTB | float64 | standard deviations | — | 123 | — | — | — | — |
| ZConservatism | float64 | standard deviations | -1.27298, -0.47916, 0.31467, 1.1085, 1.90232 | 12 | -1.27298 to 1.90232 | 0.623 | 17.12% / 11.71% | — |
| ZPIRD | float64 | standard deviations | — | 123 | — | — | — | — |
| Race | int64 | — | 8, 9 | 0 | 8 to 9 | 11.091 | 99.19% / 0.81% | — |
| ZAge | float64 | standard deviations | — | 0 | -1.538414 to 3.012565 | 1.019 | 0.81% / 0.81% | — |
| ZSES | float64 | standard deviations | -2.141991, -1.564217, -0.9864433, -0.4086694, 0.1691046, 0.7468785, 1.324652, 1.902426, 2.4802 | 0 | -2.141991 to 2.4802 | 0.222 | 1.63% / 0.81% | — |

### Pooled standardized, Study 7

| Variable | Import type / source format | Units | Levels or distinct count | Missing | Range | Skew | Floor / ceiling | Source label |
| --- | --- | --- | --- | ---: | --- | ---: | --- | --- |
| Study | int64 | category code | 7 | 0 | 7 to 7 | — | 100.00% / 100.00% | — |
| Population | str | category code | 1 distinct | 0 | — | — | — | — |
| Diversity | str | category code | 4 distinct | 0 | — | — | — | — |
| CoworkerRace | float64 | category code | — | 322 | — | — | — | — |
| Gender | str | category code | 2 distinct | 0 | — | — | — | — |
| Master_Outlier | int64 | category code | 0, 1 | 0 | 0 to 1 | 2.750 | 90.37% / 9.63% | — |
| ZGD_Valued | float64 | standard deviations | -2.60223, -2.04988, -1.49753, -0.94517, -0.39282, 0.15953, 0.71188 | 0 | -2.60223 to 0.71188 | -1.563 | 8.07% / 48.76% | — |
| ZGD_Acknowledged | float64 | standard deviations | -2.36657, -1.83738, -1.30819, -0.779, -0.2498, 0.27939, 0.80858 | 0 | -2.36657 to 0.80858 | -1.195 | 8.07% / 43.48% | — |
| ZWhites_Included | float64 | standard deviations | -2.33535, -1.77626, -1.21716, -0.65807, -0.09897, 0.46013, 1.01922 | 0 | -2.33535 to 1.01922 | -0.716 | 5.59% / 35.09% | — |
| ZWhites_Valued | float64 | standard deviations | -3.3975, -2.71545, -2.0334, -1.35135, -0.6693, 0.01275, 0.6948 | 1 | -3.3975 to 0.6948 | -1.578 | 2.49% / 55.14% | — |
| ZMinorities_Valued | float64 | standard deviations | — | 2 | -4.70815 to 0.61608 | -2.006 | 0.94% / 62.19% | — |
| ZBECUT | float64 | standard deviations | — | 0 | -1.43909 to 3.75252 | 0.759 | 9.01% / 0.31% | — |
| ZBelong_r | float64 | standard deviations | — | 0 | -1.25238 to 3.15089 | 1.054 | 13.35% / 1.86% | — |
| ZNegEmot | float64 | standard deviations | — | 0 | -1.37588 to 3.43273 | 0.637 | 8.39% / 0.31% | — |
| ZGPE_r | float64 | standard deviations | — | 0 | -1.32532 to 4.92366 | 1.460 | 11.80% / 0.62% | — |
| ZPRS | float64 | standard deviations | — | 0 | -3.7503 to 1.96163 | -0.708 | 0.93% / 4.66% | — |
| ZCG | float64 | standard deviations | — | 0 | -4.19706 to 1.46875 | -0.967 | 0.62% / 8.39% | — |
| ZSI | float64 | standard deviations | — | 0 | -2.569 to 2.75684 | 0.009 | 1.86% / 1.24% | — |
| ZIT | float64 | standard deviations | — | 0 | -3.66906 to 1.6614 | -0.706 | 0.93% / 6.83% | — |
| ZZSB | float64 | standard deviations | — | 322 | — | — | — | — |
| ZAff_Prej | float64 | standard deviations | — | 2 | -0.93739 to 3.64082 | 1.278 | 26.56% / 0.31% | — |
| ZBeh_Prej | float64 | standard deviations | — | 0 | -3.29596 to 1.13001 | -0.530 | 0.31% / 26.09% | — |
| ZLEI | float64 | standard deviations | — | 0 | -2.18882 to 2.61118 | -0.009 | 2.17% / 0.62% | — |
| ZNTB | float64 | standard deviations | — | 0 | -2.46492 to 2.21655 | -0.285 | 1.86% / 1.24% | — |
| ZConservatism | float64 | standard deviations | -1.32242, -0.81257, -0.30272, 0.20713, 0.71697, 1.22682, 1.73667 | 2 | -1.32242 to 1.73667 | 0.229 | 17.50% / 8.44% | — |
| ZPIRD | float64 | standard deviations | — | 0 | -3.05988 to 1.72788 | -0.717 | 0.31% / 2.80% | — |
| Race | int64 | — | 8 | 0 | 8 to 8 | — | 100.00% / 100.00% | — |
| ZAge | float64 | standard deviations | — | 0 | -1.557889 to 3.323282 | 0.847 | 0.31% / 0.31% | — |
| ZSES | float64 | standard deviations | -2.450301, -1.851214, -1.252128, -0.6530414, -0.05395499, 0.5451314, 1.144218, 1.743304, 2.342391 | 0 | -2.450301 to 2.342391 | -0.119 | 1.55% / 0.93% | — |

### Study 1 GSS

Coded nonresponse or not-applicable counts over all released respondent records: Whites hurt by aff. action: 45,806; Favor preference in hiring blacks: 45,870; Assistance to blacks -- version y: 43,788; Political party affiliation: 418; Highest year of school completed: 177; Age of respondent: 228.

| Variable | Import type / source format | Units | Levels or distinct count | Missing | Range | Skew | Floor / ceiling | Source label |
| --- | --- | --- | --- | ---: | --- | ---: | --- | --- |
| Gss year for this respondent | object | calendar year | — | 0 | 1972 to 2018 | -0.008 | 2.49% / 3.62% | — |
| Whites hurt by aff. action | str | ordinal response | No answer; Dont know; Not very likely; Somewhat likely; Very likely; Not applicable | 0 | 1 to 3 | 0.291 | 36.82% / 18.32%† | — |
| Favor preference in hiring blacks | str | ordinal response | No answer; Don't know; Strongly oppose pref; Oppose pref; Support pref; Strongly support pref; Not applicable | 0 | 1 to 4 | 1.146 | 53.19% / 11.20%† | — |
| Assistance to blacks -- version y | str | ordinal response | No answer; Don't know; Too much; About right; Too little; Not applicable | 0 | 1 to 3 | -0.123 | 23.59% / 31.34%† | — |
| Political party affiliation | str | category | No answer; Don't know; Other party; Strong republican; Not str republican; Ind,near rep; Independent; Ind,near dem; Not str democrat; Strong democrat | 0 | — | — | — | — |
| Race of respondent | str | category | Other; Black; White; Not applicable | 0 | — | — | — | — |
| Respondents sex | str | category | Female; Male | 0 | — | — | — | — |
| Highest year of school completed | object | school years | No answer; Don't know; Not applicable | 0 | 0 to 20 | -0.381 | 0.26% / 2.23% | — |
| Age of respondent | object | years (89 or older top code) | No answer; Don't know; 89 or older | 0 | 18 to 89 | 0.415 | 0.37% / 0.56% | — |
| Respondent id number | float64 | respondent number | 4,510 distinct; values omitted | 0 | — | — | — | — |
| Respondent income in constant dollars | float64 | constant US dollars | No answer; Dont know; Not applicable | 0 | 0 to 434612.4 | 4.048 | 41.55% / 0.05% | — |

### Study 2

| Variable | Import type / source format | Units | Levels or distinct count | Missing | Range | Skew | Floor / ceiling | Source label |
| --- | --- | --- | --- | ---: | --- | ---: | --- | --- |
| V1 | str / A17 | — | 199 distinct; values omitted | 0 | — | — | — | — |
| V2 | str / A20 | — | 1 distinct; values omitted | 0 | — | — | — | — |
| V3 | str / A9 | — | 1 distinct; values omitted | 0 | — | — | — | — |
| V4 | float64 / F1.0 | — | 0 distinct; values omitted | 199 | — | — | — | — |
| V5 | float64 / F1.0 | — | 0 distinct; values omitted | 199 | — | — | — | — |
| V6 | str / A14 | — | 11 distinct; values omitted | 0 | — | — | — | — |
| V7 | float64 / F1.0 | — | 1 distinct; values omitted | 0 | — | — | — | — |
| V8 | str / A16 | — | 137 distinct; values omitted | 0 | — | — | — | — |
| V9 | str / A16 | — | 184 distinct; values omitted | 0 | — | — | — | — |
| V10 | float64 / F1.0 | — | 2 distinct; values omitted | 0 | — | — | — | — |
| Title | float64 / F1.0 | — | 1 | 0 | 1 to 1 | — | 100.00% / 100.00% | — |
| Subject_ID | float64 / F3.0 | — | 199 distinct; values omitted | 0 | — | — | — | ID |
| RA | str / A3 | — | 5 distinct | 0 | — | — | — | — |
| IC_State | float64 / F1.0 | — | 1 | 0 | 1 to 1 | — | 100.00% / 100.00% | — |
| IC_Time_1 | float64 / F8.3 | seconds | — | 0 | 0 to 4775.811 | 2.367 | 58.29% / 0.50% | — |
| IC_Time_2 | float64 / F8.3 | seconds | — | 0 | 0 to 4775.811 | 2.422 | 58.29% / 0.50% | — |
| IC_Time_3 | float64 / F8.3 | seconds | — | 0 | 4.447 to 6745.087 | 4.433 | 0.50% / 0.50% | — |
| IC_Time_4 | float64 / F1.0 | clicks | 0, 1, 2, 3, 4, 7 | 0 | 0 to 7 | 2.325 | 58.29% / 0.50% | — |
| Gender_Q | float64 / F1.0 | — | 1, 2 | 0 | 1 to 2 | -0.403 | 40.20% / 59.80% | — |
| Age | float64 / F2.0 | years, self-report | 18, 19, 20, 21, 22, 23, 24, 26, 28, 37 | 0 | 18 to 37 | 5.027 | 61.31% / 0.50% | — |
| Race | float64 / F1.0 | — | 8 | 0 | 8 to 8 | — | 100.00% / 100.00% | — |
| Intro_SM | float64 / F1.0 | — | 1 | 0 | 1 to 1 | — | 100.00% / 100.00% | — |
| CB_State | float64 / F1.0 | — | branch field | — | — | — | — | — |
| CB_Time_1 | float64 / F6.3 | seconds | branch field | — | — | — | — | — |
| CB_Time_2 | float64 / F6.3 | seconds | branch field | — | — | — | — | — |
| CB_Time_3 | float64 / F7.3 | seconds | branch field | — | — | — | — | — |
| CB_Time_4 | float64 / F2.0 | clicks | branch field | — | — | — | — | — |
| Photo_MIG | float64 / F1.0 | — | branch field | — | — | — | — | — |
| Materials_MIG | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_FR | str / A868 | — | branch field | — | — | — | — | — |
| MIG_FRT_1 | float64 / F6.3 | — | branch field | — | — | — | — | — |
| MIG_FRT_2 | float64 / F7.3 | — | branch field | — | — | — | — | — |
| MIG_FRT_3 | float64 / F7.3 | — | branch field | — | — | — | — | — |
| MIG_FRT_4 | float64 / F2.0 | — | branch field | — | — | — | — | — |
| MIG_IG_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IG_2 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IG_3 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IG_4 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IG_5 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IG_6 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IG_7 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IG_8 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IG_9 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IG_10 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IG_11 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IG_12 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IG_13 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IG_14 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IG_15 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IG_16 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_OIG_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_OIG_2 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_OIG_3 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_OIG_4 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_OIG_5 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_OIG_6 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_OIG_7 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_OIG_8 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_OIG_9 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_OIG_10 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_OIG_11 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_OIG_12 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_OIG_13 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_OIG_14 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_OIG_15 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_OIG_16 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IA_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IA_2 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IA_3 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IA_4 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IA_5 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IA_6 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IA_7 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IA_8 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IA_9 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IA_10 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IT_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IT_2 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IT_3 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IT_4 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IT_5 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IT_6 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_COR_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_COR_2 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_COR_3 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_COR_4 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_COR_5 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_COR_6 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_COR_7 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_COR_8 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_COR_9 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_COR_10 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_COR_11 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_COR_12 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_COR_13 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_COR_14 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_COR_15 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_COR_16 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_COR_17 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_COR_18 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_COR_19 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_COR_20 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_COR_21 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_GPE_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_GPE_2 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_GPE_3 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_GPE_4 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_GPE_5 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_GPE_6 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_GPE_7 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_GPE_8 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_ZSB_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_ZSB_2 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_ZSB_3 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_ZSB_4 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_ZSB_5 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_ZSB_6 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IBC_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IBC_2 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IBC_3 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IBC_4 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IBC_5 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IBC_6 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IBC_7 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IBC_8 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IBC_9 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IBC_10 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IBC_11 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IBC_12 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_IBC_13 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_ATT_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| IMG_BECUT_1 | float64 / F1.0 | — | 1, 2, 3, 4, 5, 6, 7 | 159 | 1 to 7 | 0.298 | 7.50% / 2.50% | — |
| IMG_BECUT_2 | float64 / F1.0 | — | 3, 4, 5, 6, 7 | 159 | 3 to 7 | -0.311 | 5.00% / 20.00% | — |
| IMG_BECUT_3 | float64 / F1.0 | — | 1, 2, 3, 4, 5, 6, 7 | 159 | 1 to 7 | 0.462 | 7.50% / 5.00% | — |
| IMG_BECUT_4 | float64 / F1.0 | — | 1, 2, 3, 4, 6 | 159 | 1 to 6 | 0.962 | 30.00% / 10.00% | — |
| IMG_BECUT_5 | float64 / F1.0 | — | 3, 4, 5, 6, 7 | 159 | 3 to 7 | -0.732 | 5.00% / 10.00% | — |
| IMG_BECUT_6 | float64 / F1.0 | — | 2, 3, 4, 5, 6, 7 | 159 | 2 to 7 | -0.195 | 2.50% / 10.00% | — |
| MIG_PRS_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_PRS_2 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_PRS_3 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MIG_PRS_4 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| Photo_MOG | float64 / F1.0 | — | branch field | — | — | — | — | — |
| Materials_MOG | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_FR | str / A675 | — | branch field | — | — | — | — | — |
| MOG_FRT_1 | float64 / F6.3 | — | branch field | — | — | — | — | — |
| MOG_FRT_2 | float64 / F7.3 | — | branch field | — | — | — | — | — |
| MOG_FRT_3 | float64 / F7.3 | — | branch field | — | — | — | — | — |
| MOG_FRT_4 | float64 / F2.0 | — | branch field | — | — | — | — | — |
| MOG_IG_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IG_2 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IG_3 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IG_4 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IG_5 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IG_6 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IG_7 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IG_8 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IG_9 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IG_10 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IG_11 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IG_12 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IG_13 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IG_14 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IG_15 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IG_16 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_OIG_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_OIG_2 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_OIG_3 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_OIG_4 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_OIG_5 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_OIG_6 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_OIG_7 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_OIG_8 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_OIG_9 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_OIG_10 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_OIG_11 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_OIG_12 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_OIG_13 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_OIG_14 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_OIG_15 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_OIG_16 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IA_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IA_2 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IA_3 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IA_4 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IA_5 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IA_6 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IA_7 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IA_8 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IA_9 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IA_10 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IT_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IT_2 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IT_3 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IT_4 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IT_5 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IT_6 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_COR_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_COR_2 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_COR_3 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_COR_4 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_COR_5 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_COR_6 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_COR_7 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_COR_8 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_COR_9 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_COR_10 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_COR_11 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_COR_12 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_COR_13 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_COR_14 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_COR_15 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_COR_16 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_COR_17 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_COR_18 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_COR_19 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_COR_20 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_COR_21 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_GPE_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_GPE_2 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_GPE_3 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_GPE_4 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_GPE_5 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_GPE_6 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_GPE_7 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_GPE_8 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_ZSB_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_ZSB_2 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_ZSB_3 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_ZSB_4 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_ZSB_5 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_ZSB_6 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IBC_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IBC_2 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IBC_3 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IBC_4 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IBC_5 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IBC_6 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IBC_7 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IBC_8 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IBC_9 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IBC_10 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IBC_11 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IBC_12 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_IBC_13 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_ATT_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_BECUT_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_BECUT_2 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_BECUT_3 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_BECUT_4 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_BECUT_5 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_BECUT_6 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_PRS_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_PRS_2 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_PRS_3 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MOG_PRS_4 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MC_State | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MC_Time_1 | float64 / F6.3 | seconds | branch field | — | — | — | — | — |
| MC_Time_2 | float64 / F6.3 | seconds | branch field | — | — | — | — | — |
| MC_Time_3 | float64 / F7.3 | seconds | branch field | — | — | — | — | — |
| MC_Time_4 | float64 / F1.0 | clicks | branch field | — | — | — | — | — |
| Photo_FIG | float64 / F1.0 | — | branch field | — | — | — | — | — |
| Materials_FIG | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_FR | str / A697 | — | branch field | — | — | — | — | — |
| FIG_FRT_1 | float64 / F6.3 | — | branch field | — | — | — | — | — |
| FIG_FRT_2 | float64 / F7.3 | — | branch field | — | — | — | — | — |
| FIG_FRT_3 | float64 / F7.3 | — | branch field | — | — | — | — | — |
| FIG_FRT_4 | float64 / F2.0 | — | branch field | — | — | — | — | — |
| FIG_IG_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IG_2 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IG_3 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IG_4 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IG_5 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IG_6 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IG_7 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IG_8 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IG_9 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IG_10 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IG_11 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IG_12 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IG_13 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IG_14 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IG_15 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IG_16 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_OIG_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_OIG_2 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_OIG_3 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_OIG_4 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_OIG_5 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_OIG_6 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_OIG_7 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_OIG_8 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_OIG_9 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_OIG_10 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_OIG_11 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_OIG_12 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_OIG_13 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_OIG_14 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_OIG_15 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_OIG_16 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IA_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IA_2 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IA_3 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IA_4 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IA_5 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IA_6 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IA_7 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IA_8 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IA_9 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IA_10 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IT_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IT_2 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IT_3 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IT_4 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IT_5 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IT_6 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_COR_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_COR_2 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_COR_3 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_COR_4 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_COR_5 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_COR_6 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_COR_7 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_COR_8 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_COR_9 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_COR_10 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_COR_11 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_COR_12 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_COR_13 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_COR_14 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_COR_15 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_COR_16 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_COR_17 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_COR_18 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_COR_19 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_COR_20 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_COR_21 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_GPE_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_GPE_2 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_GPE_3 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_GPE_4 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_GPE_5 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_GPE_6 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_GPE_7 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_GPE_8 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_ZSB_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_ZSB_2 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_ZSB_3 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_ZSB_4 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_ZSB_5 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_ZSB_6 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IBC_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IBC_2 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IBC_3 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IBC_4 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IBC_5 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IBC_6 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IBC_7 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IBC_8 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IBC_9 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IBC_10 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IBC_11 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IBC_12 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_IBC_13 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_ATT_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_BECUT_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_BECUT_2 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_BECUT_3 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_BECUT_4 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_BECUT_5 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_BECUT_6 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_PRS_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_PRS_2 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_PRS_3 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FIG_PRS_4 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| Photo_FOG | float64 / F1.0 | — | branch field | — | — | — | — | — |
| Materials_FOG | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_FR | str / A949 | — | branch field | — | — | — | — | — |
| FOG_FRT_1 | float64 / F6.3 | — | branch field | — | — | — | — | — |
| FOG_FRT_2 | float64 / F7.3 | — | branch field | — | — | — | — | — |
| FOG_FRT_3 | float64 / F7.3 | — | branch field | — | — | — | — | — |
| FOG_FRT_4 | float64 / F2.0 | — | branch field | — | — | — | — | — |
| FOG_IG_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IG_2 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IG_3 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IG_4 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IG_5 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IG_6 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IG_7 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IG_8 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IG_9 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IG_10 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IG_11 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IG_12 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IG_13 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IG_14 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IG_15 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IG_16 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_OIG_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_OIG_2 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_OIG_3 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_OIG_4 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_OIG_5 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_OIG_6 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_OIG_7 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_OIG_8 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_OIG_9 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_OIG_10 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_OIG_11 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_OIG_12 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_OIG_13 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_OIG_14 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_OIG_15 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_OIG_16 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IA_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IA_2 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IA_3 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IA_4 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IA_5 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IA_6 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IA_7 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IA_8 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IA_9 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IA_10 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IT_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IT_2 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IT_3 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IT_4 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IT_5 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IT_6 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_COR_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_COR_2 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_COR_3 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_COR_4 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_COR_5 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_COR_6 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_COR_7 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_COR_8 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_COR_9 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_COR_10 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_COR_11 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_COR_12 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_COR_13 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_COR_14 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_COR_15 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_COR_16 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_COR_17 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_COR_18 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_COR_19 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_COR_20 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_COR_21 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_GPE_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_GPE_2 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_GPE_3 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_GPE_4 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_GPE_5 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_GPE_6 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_GPE_7 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_GPE_8 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_ZSB_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_ZSB_2 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_ZSB_3 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_ZSB_4 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_ZSB_5 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_ZSB_6 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IBC_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IBC_2 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IBC_3 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IBC_4 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IBC_5 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IBC_6 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IBC_7 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IBC_8 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IBC_9 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IBC_10 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IBC_11 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IBC_12 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_IBC_13 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_ATT_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_BECUT_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_BECUT_2 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_BECUT_3 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_BECUT_4 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_BECUT_5 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_BECUT_6 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_PRS_1 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_PRS_2 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_PRS_3 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| FOG_PRS_4 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MC_Intro | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MC_2 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MC_3 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| MC_4 | float64 / F1.0 | — | branch field | — | — | — | — | — |
| Mod_Intro | float64 / F1.0 | — | 1 | 0 | 1 to 1 | — | 100.00% / 100.00% | — |
| LEI_1 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 1 | 1 to 7 | 0.484 | 13.64% / 3.54% | — |
| LEI_2 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 1 | 1 to 7 | 0.098 | 7.07% / 5.56% | — |
| LEI_3 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 1 | 1 to 7 | 0.770 | 19.19% / 1.01% | — |
| LEI_4 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 1 | 1 to 7 | 0.427 | 14.65% / 5.05% | — |
| LEI_5 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.321 | 3.52% / 4.52% | — |
| LEI_6 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.397 | 3.52% / 5.03% | — |
| LEI_7 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 1 | 1 to 7 | 0.013 | 7.58% / 5.05% | — |
| LEI_8 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 1 | 1 to 7 | 0.361 | 13.64% / 1.01% | — |
| SJB_1 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 1 | 1 to 7 | -0.238 | 4.04% / 7.07% | — |
| SJB_2 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.188 | 4.52% / 4.52% | — |
| SJB_3 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.739 | 13.57% / 2.01% | — |
| SJB_4 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 1.083 | 12.06% / 1.01% | — |
| SJB_5 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.843 | 1.51% / 17.59% | — |
| SJB_6 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.962 | 1.51% / 24.12% | — |
| SJB_7 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 1 | 1 to 7 | 0.806 | 6.06% / 2.53% | — |
| SJB_8 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.226 | 5.53% / 7.04% | — |
| SJB_9 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 2 | 1 to 7 | -0.119 | 8.63% / 1.52% | — |
| SJB_10 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.560 | 19.10% / 1.51% | — |
| SJB_11 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.333 | 5.53% / 6.03% | — |
| SJB_12 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.735 | 17.09% / 1.51% | — |
| NTB_1 | float64 / F1.0 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.042 | 7.04% / 3.52% | — |
| NTB_2 | float64 / F1.0 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.715 | 1.01% / 11.56% | — |
| NTB_3 | float64 / F1.0 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.112 | 6.03% / 5.03% | — |
| NTB_4 | float64 / F1.0 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -1.481 | 0.50% / 27.14% | — |
| NTB_5 | float64 / F1.0 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -1.227 | 1.01% / 22.11% | — |
| NTB_6 | float64 / F1.0 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.326 | 4.02% / 10.05% | — |
| NTB_7 | float64 / F1.0 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.367 | 4.02% / 11.06% | — |
| NTB_8 | float64 / F1.0 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.362 | 2.01% / 9.05% | — |
| NTB_9 | float64 / F1.0 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.745 | 1.51% / 12.06% | — |
| NTB_10 | float64 / F1.0 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.072 | 6.03% / 8.54% | — |
| IFCO_N_1 | float64 / F1.0 | — | 3, 4, 5 | 1 | 3 to 5 | -2.442 | 6.06% / 84.34% | — |
| IFCO_N_2 | float64 / F1.0 | — | 1, 2, 3, 4, 5 | 1 | 1 to 5 | -0.269 | 10.61% / 13.64% | — |
| IFCO_N_3 | float64 / F1.0 | — | 1, 2, 3, 4, 5 | 1 | 1 to 5 | -0.096 | 15.66% / 5.05% | — |
| IFCO_N_4 | float64 / F1.0 | — | 1, 2, 3, 4, 5 | 1 | 1 to 5 | 0.024 | 22.73% / 4.55% | — |
| IFCO_F_1 | float64 / F1.0 | — | 3, 4, 5 | 1 | 3 to 5 | -0.855 | 5.05% / 58.08% | — |
| IFCO_F_2 | float64 / F1.0 | — | 1, 2, 3, 4, 5 | 2 | 1 to 5 | 0.096 | 11.68% / 7.61% | — |
| IFCO_F_3 | float64 / F1.0 | — | 1, 2, 3, 4, 5 | 1 | 1 to 5 | 0.147 | 22.22% / 4.55% | — |
| IFCO_F_4 | float64 / F1.0 | — | 1, 2, 3, 4, 5 | 1 | 1 to 5 | 0.270 | 25.76% / 4.55% | — |
| Intro_SES | float64 / F1.0 | — | 1 | 0 | 1 to 1 | — | 100.00% / 100.00% | — |
| SES_1 | float64 / F2.0 | — | 3, 4, 5, 6, 7, 8, 9, 10 | 1 | 3 to 10 | -0.315 | 2.02% / 3.54% | — |
| PI | float64 / F1.0 | — | 1, 2, 3 | 1 | 1 to 3 | 0.017 | 29.29% / 28.28% | — |
| PIS | float64 / F1.0 | — | 1, 2, 3 | 3 | 1 to 3 | 0.085 | 26.02% / 18.37% | — |
| Citizen | float64 / F1.0 | — | 1, 2 | 0 | 1 to 2 | 6.115 | 97.49% / 2.51% | — |
| Language | float64 / F1.0 | — | 1, 2 | 0 | 1 to 2 | 6.891 | 97.99% / 2.01% | — |
| Debrief | float64 / F1.0 | — | 1 | 6 | 1 to 1 | — | 100.00% / 100.00% | — |
| LocationLatitude | float64 / F11.8 | — | 5 distinct; values omitted | 6 | — | — | — | — |
| LocationLongitude | float64 / F12.8 | — | 5 distinct; values omitted | 6 | — | — | — | — |
| LocationAccuracy | float64 / F2.0 | — | -1 | 0 | -1 to -1 | — | 100.00% / 100.00% | — |
| IG_1 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.496 | 0.50% / 26.13% | — |
| IG_2 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.577 | 2.51% / 25.63% | — |
| IG_3 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | 0.089 | 13.07% / 7.04% | — |
| IG_4 | float64 / F8.2 | — | 3, 4, 5 | 0 | 3 to 5 | -0.286 | 13.57% / 35.68% | — |
| IG_5 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.719 | 2.01% / 17.59% | — |
| IG_6 | float64 / F8.2 | — | 2, 3, 4, 5 | 0 | 2 to 5 | -0.811 | 3.02% / 40.70% | — |
| IG_7 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -1.320 | 0.50% / 45.73% | — |
| IG_8 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | 0.084 | 3.52% / 8.04% | — |
| IG_9 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.677 | 0.50% / 28.14% | — |
| IG_10 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -1.440 | 0.50% / 55.78% | — |
| IG_11 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | 0.330 | 24.12% / 0.50% | — |
| IG_12 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.071 | 7.04% / 7.04% | — |
| IG_13 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.697 | 0.50% / 29.65% | — |
| IG_14 | float64 / F8.2 | — | 2, 3, 4, 5 | 0 | 2 to 5 | -0.529 | 7.04% / 24.62% | — |
| IG_15 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | 0.094 | 16.58% / 1.01% | — |
| IG_16 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.829 | 1.01% / 30.15% | — |
| OIG_1 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 1 | 1 to 5 | -0.306 | 1.01% / 21.21% | — |
| OIG_2 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 1 | 1 to 5 | -0.078 | 1.52% / 16.67% | — |
| OIG_3 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 1 | 1 to 5 | -0.208 | 7.58% / 10.10% | — |
| OIG_4 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 1 | 1 to 5 | -0.559 | 1.01% / 24.24% | — |
| OIG_5 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 1 | 1 to 5 | -0.338 | 3.54% / 14.14% | — |
| OIG_6 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 1 | 1 to 5 | -0.208 | 0.51% / 23.74% | — |
| OIG_7 | float64 / F8.2 | — | 1, 3, 4, 5 | 0 | 1 to 5 | -0.724 | 1.01% / 30.15% | — |
| OIG_8 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.276 | 5.53% / 11.56% | — |
| OIG_9 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 1 | 1 to 5 | -0.517 | 1.01% / 19.19% | — |
| OIG_10 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 1 | 1 to 5 | -0.692 | 0.51% / 38.38% | — |
| OIG_11 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | 0.022 | 13.07% / 2.01% | — |
| OIG_12 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.320 | 4.52% / 13.07% | — |
| OIG_13 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.421 | 1.51% / 17.09% | — |
| OIG_14 | float64 / F8.2 | — | 2, 3, 4, 5 | 0 | 2 to 5 | -0.336 | 3.52% / 22.61% | — |
| OIG_15 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | 0.046 | 9.55% / 3.02% | — |
| OIG_16 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.674 | 3.02% / 20.60% | — |
| IA_1 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6 | 0 | 1 to 6 | 0.157 | 12.56% / 6.03% | — |
| IA_2 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.148 | 13.07% / 1.51% | — |
| IA_3 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.223 | 10.55% / 1.51% | — |
| IA_4 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.564 | 13.57% / 0.50% | — |
| IA_5 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.280 | 8.04% / 0.50% | — |
| IT_1 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.001 | 4.52% / 5.53% | — |
| IT_2 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 1 | 1 to 7 | -0.347 | 2.02% / 6.06% | — |
| IT_3 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 1 | 1 to 7 | -0.325 | 1.01% / 7.58% | — |
| IT_4 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.358 | 1.01% / 6.03% | — |
| IT_5 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.828 | 0.50% / 29.65% | — |
| IT_6 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 1 | 1 to 7 | -0.045 | 2.53% / 4.55% | — |
| COR_1 | float64 / F8.2 | — | 2, 3, 4, 5, 6, 7, 8, 9 | 0 | 2 to 9 | -0.927 | 1.51% / 17.59% | — |
| COR_2 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7, 8, 9 | 0 | 1 to 9 | -0.228 | 2.01% / 6.53% | — |
| COR_3 | float64 / F8.2 | — | 2, 3, 4, 5, 6, 7, 8, 9 | 0 | 2 to 9 | -0.547 | 1.51% / 16.08% | — |
| COR_4 | float64 / F8.2 | — | 3, 4, 5, 6, 7, 8, 9 | 0 | 3 to 9 | -0.770 | 1.01% / 22.61% | — |
| COR_5 | float64 / F8.2 | — | 1, 3, 4, 5, 6, 7, 8, 9 | 0 | 1 to 9 | -0.665 | 0.50% / 11.06% | — |
| COR_6 | float64 / F8.2 | — | 3, 4, 5, 6, 7, 8, 9 | 0 | 3 to 9 | -0.891 | 1.01% / 25.63% | — |
| COR_7 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7, 8, 9 | 0 | 1 to 9 | 0.411 | 15.58% / 1.51% | — |
| COR_8 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7, 8 | 0 | 1 to 8 | 0.842 | 25.63% / 0.50% | — |
| COR_9 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7, 8, 9 | 0 | 1 to 9 | 0.277 | 16.08% / 1.01% | — |
| COR_10 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7, 8, 9 | 0 | 1 to 9 | 0.161 | 11.56% / 4.02% | — |
| COR_11 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7, 8, 9 | 0 | 1 to 9 | 0.421 | 17.09% / 0.50% | — |
| COR_12 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7, 8 | 0 | 1 to 8 | 1.314 | 31.66% / 1.01% | — |
| COR_13 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7, 8, 9 | 0 | 1 to 9 | 1.393 | 30.15% / 1.01% | — |
| COR_14 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7, 8 | 0 | 1 to 8 | 0.350 | 13.57% / 0.50% | — |
| COR_15 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7, 8 | 0 | 1 to 8 | 0.513 | 20.10% / 1.01% | — |
| COR_16 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7, 8 | 0 | 1 to 8 | 0.710 | 30.65% / 1.51% | — |
| COR_17 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7, 8, 9 | 0 | 1 to 9 | -0.569 | 1.51% / 6.03% | — |
| COR_18 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7, 8, 9 | 0 | 1 to 9 | -0.412 | 0.50% / 15.08% | — |
| COR_19 | float64 / F8.2 | — | 4, 5, 6, 7, 8, 9 | 0 | 4 to 9 | -0.606 | 1.01% / 9.55% | — |
| COR_20 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7, 8, 9 | 0 | 1 to 9 | -0.575 | 2.51% / 8.04% | — |
| COR_21 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7, 8, 9 | 0 | 1 to 9 | -0.208 | 2.01% / 3.02% | — |
| GPE_1 | float64 / F8.2 | — | 3, 4, 5, 6, 7 | 0 | 3 to 7 | -0.663 | 0.50% / 20.60% | — |
| GPE_2 | float64 / F8.2 | — | 3, 4, 5, 6, 7 | 0 | 3 to 7 | -0.707 | 0.50% / 26.63% | — |
| GPE_3 | float64 / F8.2 | — | 1, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -1.426 | 0.50% / 20.10% | — |
| GPE_4 | float64 / F8.2 | — | 1, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -1.197 | 0.50% / 19.60% | — |
| GPE_5 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.564 | 0.50% / 12.06% | — |
| GPE_6 | float64 / F8.2 | — | 1, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.917 | 0.50% / 15.58% | — |
| GPE_7 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.472 | 1.01% / 13.07% | — |
| GPE_8 | float64 / F8.2 | — | 1, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.770 | 0.50% / 20.10% | — |
| ZSB_1 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.942 | 23.62% / 0.50% | — |
| ZSB_2 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.784 | 19.60% / 1.01% | — |
| ZSB_3 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.060 | 10.55% / 2.01% | — |
| ZSB_4 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.587 | 11.06% / 2.51% | — |
| ZSB_5 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.215 | 9.05% / 2.01% | — |
| ZSB_6 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.185 | 10.05% / 1.01% | — |
| IBC_1 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.469 | 1.01% / 16.08% | — |
| IBC_2 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.455 | 4.02% / 12.56% | — |
| IBC_3 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 1 | 1 to 7 | -0.765 | 1.01% / 14.65% | — |
| IBC_4 | float64 / F8.2 | — | 2, 3, 4, 5, 6, 7 | 0 | 2 to 7 | -0.728 | 3.52% / 16.58% | — |
| IBC_5 | float64 / F8.2 | — | 2, 3, 4, 5, 6, 7 | 1 | 2 to 7 | -0.674 | 1.52% / 20.71% | — |
| IBC_6 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.838 | 0.50% / 16.08% | — |
| IBC_7 | float64 / F8.2 | — | 2, 4, 5, 6, 7 | 0 | 2 to 7 | -1.176 | 1.51% / 26.63% | — |
| IBC_8 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.367 | 1.01% / 11.06% | — |
| IBC_9 | float64 / F8.2 | — | 2, 3, 4, 5, 6, 7 | 0 | 2 to 7 | -0.639 | 2.01% / 16.08% | — |
| IBC_10 | float64 / F8.2 | — | 2, 3, 4, 5, 6, 7 | 0 | 2 to 7 | -0.904 | 1.01% / 20.60% | — |
| IBC_11 | float64 / F8.2 | — | 2, 3, 4, 5, 6, 7 | 0 | 2 to 7 | -1.138 | 2.01% / 19.60% | — |
| IBC_12 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.710 | 0.50% / 21.61% | — |
| IBC_13 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.877 | 0.50% / 20.60% | — |
| BECUT_1 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.353 | 9.55% / 1.51% | — |
| BECUT_2 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6 | 0 | 1 to 6 | 0.851 | 15.08% / 1.01% | — |
| BECUT_3 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.315 | 10.05% / 1.51% | — |
| BECUT_4 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 1.020 | 25.63% / 2.51% | — |
| BECUT_5 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6 | 0 | 1 to 6 | 0.848 | 15.58% / 1.01% | — |
| BECUT_6 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.476 | 9.05% / 0.50% | — |
| PRS_1 | float64 / F8.2 | — | 2, 3, 4, 5, 6, 7 | 0 | 2 to 7 | -0.400 | 3.52% / 4.02% | — |
| PRS_2 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.417 | 0.50% / 3.52% | — |
| PRS_3 | float64 / F8.2 | — | 2, 3, 4, 5, 6, 7 | 0 | 2 to 7 | -0.326 | 4.52% / 5.53% | — |
| PRS_4 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.631 | 0.50% / 14.07% | — |
| filter_$ | float64 / F1.0 | — | 0=Not Selected; 1=Selected | 0 | 0 to 1 | -2.276 | 12.56% / 87.44% | Master_Outlier = 0 (FILTER) |
| CG | float64 / F8.2 | — | — | 0 | 2.444444 to 5 | -0.321 | 0.50% / 5.53% | Compassionate Goals |
| SI | float64 / F8.2 | — | — | 0 | 1.428571 to 5 | -0.004 | 0.50% / 0.50% | Self-Image Goals |
| OCG | float64 / F8.2 | — | — | 0 | 1.888889 to 5 | -0.005 | 0.50% / 4.02% | Others' Compassionate Goals |
| OSI | float64 / F8.2 | — | — | 0 | 1.285714 to 5 | -0.313 | 0.50% / 0.50% | Others' Self-Image Goals |
| NegEmot | float64 / F8.2 | — | — | 0 | 1 to 6 | -0.112 | 3.52% / 1.01% | Negative Emotions |
| IT | float64 / F8.2 | — | — | 0 | 1 to 7 | -0.213 | 0.50% / 3.02% | Interpersonal Trust |
| COR_V | float64 / F8.2 | — | — | 0 | 4 to 9 | -0.302 | 0.50% / 2.51% | Concern for Others' Regard - Virtues |
| COR_F | float64 / F8.2 | — | — | 0 | 1.1 to 7.6 | 0.575 | 0.50% / 0.50% | Concern for Others' Regard - Faults |
| GPE | float64 / F8.2 | — | — | 0 | 1.5 to 7 | -0.851 | 0.50% / 8.54% | Group Performance Expectations |
| ZSB | float64 / F8.2 | — | — | 0 | 1 to 5.833333 | 0.052 | 2.01% / 0.50% | Zero-Sum Beliefs |
| IC | float64 / F8.2 | — | — | 0 | 1 to 7 | -0.429 | 1.01% / 10.05% | Inclusion Concerns |
| TCTS | float64 / F8.2 | — | — | 0 | 2.272727 to 7 | -0.680 | 0.50% / 4.02% | Trust and Comfort Toward Setting |
| BE | float64 / F8.2 | — | — | 0 | 1 to 6 | 0.209 | 5.03% / 0.50% | Bias Expectations |
| CUT | float64 / F8.2 | — | 1, 1.5, 2, 2.5, 3, 3.5, 4, 4.5, 5, 5.5, 6 | 0 | 1 to 6 | 0.649 | 8.04% / 1.51% | Concerns about Unfair Treatment |
| BECUT | float64 / F8.2 | — | — | 0 | 1 to 5.5 | 0.331 | 3.02% / 1.01% | BE and CUT (composite) |
| PRS | float64 / F8.2 | — | — | 0 | 1.75 to 7 | -0.364 | 0.50% / 3.02% | Perceived Resource Stress |
| LEI | float64 / F8.2 | — | — | 0 | 1 to 6.875 | 0.116 | 1.01% / 0.50% | Level of Ethnic Identification |
| SJB | float64 / F8.2 | — | — | 0 | 1.166667 to 5.833333 | -0.033 | 0.50% / 0.50% | System-Justifying Beliefs |
| NTB | float64 / F8.2 | — | — | 0 | 2 to 6.9 | -0.223 | 0.50% / 0.50% | Need to Belong |
| Contact | float64 / F8.2 | — | 1, 2, 3, 4, 6, 8, 9, 12, 15, 16, 20, 25 | 2 | 1 to 25 | 0.580 | 9.14% / 4.06% | Positive Previous Contact |
| GPE_r | float64 / F8.2 | — | — | 0 | 1 to 6.5 | 0.851 | 8.54% / 0.50% | — |
| Belong_r | float64 / F8.2 | — | — | 0 | 1 to 7 | 0.429 | 10.05% / 1.01% | — |
| Conservatism | float64 / F8.3 | — | 1=Very Liberal; 2=Liberal; 3=Slightly Liberal; 4=Neither; 5=Slightly Conservative; 6=Conservative; 7=Very Conservative | 1 | 1 to 7 | -0.174 | 5.56% / 10.61% | Conservatism |
| SubjectID | float64 / F8.2 | — | 199 distinct; values omitted | 0 | — | — | — | Subject ID |
| WSC | float64 / F8.2 | — | — | 21 | -0.56 to 1 | -0.462 | 0.56% / 10.11% | Within-subject correlation: CG‎‎/OCG |
| SourceB | str / A948 | — | 199 distinct | 0 | — | — | — | Source (B) |
| WC | float64 / F3.0 | — | — | 0 | 21 to 174 | 0.575 | 0.50% / 0.50% | — |
| Analytic | float64 / F31.15 | — | — | 0 | 3.92 to 99 | 0.146 | 0.50% / 0.50% | — |
| Clout | float64 / F31.15 | — | — | 0 | 1.84 to 98.13 | 0.122 | 0.50% / 0.50% | — |
| Authentic | float64 / F31.15 | — | — | 0 | 1 to 94.81 | 1.043 | 8.04% / 0.50% | — |
| Tone | float64 / F31.15 | — | — | 0 | 1.33 to 99 | -2.269 | 0.50% / 50.25% | — |
| WPS | float64 / F31.15 | — | — | 0 | 6.8 to 51.5 | 1.611 | 0.50% / 0.50% | — |
| Sixltr | float64 / F31.15 | — | — | 0 | 7.46 to 31.43 | 0.106 | 0.50% / 0.50% | — |
| Dic | float64 / F5.2 | — | — | 0 | 80.95 to 98.77 | -0.399 | 0.50% / 0.50% | — |
| function | float64 / F31.15 | — | — | 0 | 42.86 to 69.81 | -0.356 | 0.50% / 0.50% | — |
| pronoun | float64 / F31.15 | — | — | 0 | 0 to 26.32 | -0.290 | 0.50% / 0.50% | — |
| ppron | float64 / F31.15 | — | — | 0 | 0 to 21.74 | 0.130 | 1.51% / 0.50% | — |
| i | float64 / F31.15 | — | — | 0 | 0 to 17.39 | 0.356 | 4.02% / 0.50% | — |
| we | float64 / F32.15 | — | — | 0 | 0 to 8.82 | 1.912 | 57.79% / 0.50% | — |
| you | float64 / F31.15 | — | — | 0 | 0 to 9.09 | 4.907 | 84.92% / 0.50% | — |
| shehe | float64 / F32.15 | — | — | 0 | 0 to 9.3 | 1.256 | 33.17% / 0.50% | — |
| they | float64 / F31.15 | — | — | 0 | 0 to 5.71 | 1.513 | 56.28% / 0.50% | — |
| ipron | float64 / F31.15 | — | — | 0 | 0 to 15.12 | 0.245 | 3.52% / 0.50% | — |
| article | float64 / F31.15 | — | — | 0 | 0 to 13.85 | 0.352 | 0.50% / 0.50% | — |
| prep | float64 / F31.15 | — | — | 0 | 6.94 to 24.69 | 0.313 | 0.50% / 0.50% | — |
| auxverb | float64 / F31.15 | — | — | 0 | 3.77 to 25 | 0.197 | 0.50% / 0.50% | — |
| adverb | float64 / F31.15 | — | — | 0 | 0 to 12.5 | 0.503 | 7.54% / 0.50% | — |
| conj | float64 / F31.15 | — | — | 0 | 1.3 to 15.62 | 0.385 | 0.50% / 0.50% | — |
| negate | float64 / F31.15 | — | — | 0 | 0 to 6.67 | 1.017 | 36.68% / 0.50% | — |
| verb | float64 / F31.15 | — | — | 0 | 4.35 to 36.23 | -0.037 | 0.50% / 0.50% | — |
| adj | float64 / F31.15 | — | — | 0 | 0 to 14 | 0.451 | 1.51% / 0.50% | — |
| compare | float64 / F31.15 | — | — | 0 | 0 to 11.34 | 0.508 | 12.06% / 0.50% | — |
| interrog | float64 / F31.15 | — | — | 0 | 0 to 7.41 | 1.321 | 43.22% / 0.50% | — |
| number | float64 / F31.15 | — | — | 0 | 0 to 5.88 | 1.193 | 57.29% / 0.50% | — |
| quant | float64 / F31.15 | — | — | 0 | 0 to 9.09 | 0.851 | 15.08% / 0.50% | — |
| affect | float64 / F31.15 | — | — | 0 | 0 to 17.39 | 0.253 | 1.01% / 0.50% | — |
| posemo | float64 / F31.15 | — | — | 0 | 0 to 17.39 | 0.338 | 2.51% / 0.50% | — |
| negemo | float64 / F31.15 | — | — | 0 | 0 to 5.26 | 1.553 | 61.31% / 0.50% | — |
| anx | float64 / F31.15 | — | — | 0 | 0 to 2.7 | 3.120 | 87.44% / 0.50% | — |
| anger | float64 / F31.15 | — | — | 0 | 0 to 3.03 | 3.894 | 91.96% / 0.50% | — |
| sad | float64 / F31.15 | — | 0, 0.68, 0.83, 1.02, 1.1, 1.12, 1.14, 1.43 | 0 | 0 to 1.43 | 5.439 | 96.48% / 0.50% | — |
| social | float64 / F31.15 | — | — | 0 | 0 to 23.53 | 0.666 | 0.50% / 0.50% | — |
| family | float64 / F1.0 | — | 0 | 0 | 0 to 0 | — | 100.00% / 100.00% | — |
| friend | float64 / F31.15 | — | — | 0 | 0 to 3.7 | 3.694 | 88.94% / 0.50% | — |
| female | float64 / F32.15 | — | — | 0 | 0 to 9.3 | 2.065 | 58.79% / 0.50% | — |
| male | float64 / F31.15 | — | — | 0 | 0 to 6.17 | 1.838 | 71.86% / 0.50% | — |
| cogproc | float64 / F31.15 | — | — | 0 | 4.35 to 28.81 | -0.059 | 0.50% / 0.50% | — |
| insight | float64 / F31.15 | — | — | 0 | 0 to 14.55 | 0.756 | 2.51% / 0.50% | — |
| cause | float64 / F31.15 | — | — | 0 | 0 to 9.09 | 0.679 | 23.12% / 0.50% | — |
| discrep | float64 / F31.15 | — | — | 0 | 0 to 16.25 | 0.528 | 5.03% / 0.50% | — |
| tentat | float64 / F31.15 | — | — | 0 | 0 to 12.12 | 0.999 | 15.58% / 0.50% | — |
| certain | float64 / F31.15 | — | — | 0 | 0 to 11.11 | 1.610 | 35.18% / 0.50% | — |
| differ | float64 / F31.15 | — | — | 0 | 0 to 12.82 | 0.854 | 9.55% / 0.50% | — |
| percept | float64 / F31.15 | — | — | 0 | 0 to 10.38 | 1.038 | 20.60% / 0.50% | — |
| see | float64 / F31.15 | — | — | 0 | 0 to 5.66 | 1.482 | 52.26% / 0.50% | — |
| hear | float64 / F31.15 | — | — | 0 | 0 to 4.76 | 3.226 | 80.90% / 0.50% | — |
| feel | float64 / F31.15 | — | — | 0 | 0 to 6.67 | 1.658 | 56.28% / 0.50% | — |
| bio | float64 / F31.15 | — | — | 0 | 0 to 2.35 | 2.030 | 79.90% / 0.50% | — |
| body | float64 / F31.15 | — | 0, 0.68, 0.79, 0.83, 0.85, 1.03, 1.08, 1.16, 1.18, 1.23, 1.35, 1.77 | 0 | 0 to 1.77 | 3.954 | 93.47% / 0.50% | — |
| health | float64 / F31.15 | — | — | 0 | 0 to 2 | 3.809 | 92.46% / 0.50% | — |
| sexual | float64 / F4.2 | — | 0, 1.02 | 0 | 0 to 1.02 | 14.107 | 99.50% / 0.50% | — |
| ingest | float64 / F4.2 | — | 0, 0.79, 1, 1.18, 1.54 | 0 | 0 to 1.54 | 7.517 | 97.99% / 0.50% | — |
| drives | float64 / F31.15 | — | — | 0 | 1.37 to 32.35 | 0.950 | 0.50% / 0.50% | — |
| affiliation | float64 / F31.15 | — | — | 0 | 0 to 20.59 | 2.455 | 26.63% / 0.50% | — |
| achieve | float64 / F31.15 | — | — | 0 | 0 to 16.36 | 0.912 | 1.01% / 0.50% | — |
| power | float64 / F31.15 | — | — | 0 | 0 to 8.75 | 1.232 | 31.66% / 0.50% | — |
| reward | float64 / F31.15 | — | — | 0 | 0 to 8.11 | 0.557 | 16.58% / 0.50% | — |
| risk | float64 / F31.15 | — | — | 0 | 0 to 5.26 | 2.628 | 78.39% / 0.50% | — |
| focuspast | float64 / F31.15 | — | — | 0 | 0 to 8.25 | 2.288 | 49.75% / 0.50% | — |
| focuspresent | float64 / F31.15 | — | — | 0 | 4.35 to 29.09 | 0.089 | 0.50% / 0.50% | — |
| focusfuture | float64 / F32.15 | — | — | 0 | 0 to 9.88 | 1.985 | 43.22% / 0.50% | — |
| relativ | float64 / F31.15 | — | — | 0 | 0 to 19.05 | 0.403 | 1.01% / 0.50% | — |
| motion | float64 / F31.15 | — | — | 0 | 0 to 4.76 | 1.720 | 61.31% / 0.50% | — |
| space | float64 / F31.15 | — | — | 0 | 0 to 12.05 | 0.243 | 4.02% / 0.50% | — |
| time | float64 / F31.15 | — | — | 0 | 0 to 14.29 | 2.358 | 37.69% / 0.50% | — |
| work | float64 / F31.15 | — | — | 0 | 0 to 16.67 | 0.467 | 0.50% / 0.50% | — |
| leisure | float64 / F31.15 | — | — | 0 | 0 to 8.82 | 5.967 | 79.90% / 0.50% | — |
| home | float64 / F4.2 | — | 0, 0.72, 0.85, 1.08 | 0 | 0 to 1.08 | 8.373 | 98.49% / 0.50% | — |
| money | float64 / F31.15 | — | — | 0 | 0 to 3.9 | 4.465 | 91.46% / 0.50% | — |
| relig | float64 / F31.15 | — | — | 0 | 0 to 2.74 | 4.676 | 93.47% / 0.50% | — |
| death | float64 / F1.0 | — | 0 | 0 | 0 to 0 | — | 100.00% / 100.00% | — |
| informal | float64 / F31.15 | — | — | 0 | 0 to 4.35 | 1.801 | 65.83% / 0.50% | — |
| swear | float64 / F4.2 | — | 0, 0.95, 1.23 | 0 | 0 to 1.23 | 8.176 | 98.49% / 1.01% | — |
| netspeak | float64 / F4.2 | — | 0, 0.99 | 0 | 0 to 0.99 | 14.107 | 99.50% / 0.50% | — |
| assent | float64 / F31.15 | — | — | 0 | 0 to 2.9 | 2.645 | 83.92% / 0.50% | — |
| nonflu | float64 / F31.15 | — | — | 0 | 0 to 3.77 | 2.877 | 81.41% / 0.50% | — |
| filler | float64 / F1.0 | — | 0 | 0 | 0 to 0 | — | 100.00% / 100.00% | — |
| AllPunc | float64 / F31.15 | — | — | 0 | 2.91 to 23.81 | 0.917 | 0.50% / 1.01% | — |
| Period | float64 / F31.15 | — | — | 0 | 0 to 14.71 | 0.914 | 0.50% / 0.50% | — |
| Comma | float64 / F31.15 | — | — | 0 | 0 to 10.96 | 1.197 | 32.66% / 0.50% | — |
| Colon | float64 / F4.2 | — | 0, 1.35, 2.08 | 0 | 0 to 2.08 | 10.540 | 98.99% / 0.50% | — |
| SemiC | float64 / F4.2 | — | 0, 0.89 | 0 | 0 to 0.89 | 14.107 | 99.50% / 0.50% | — |
| QMark | float64 / F1.0 | — | 0 | 0 | 0 to 0 | — | 100.00% / 100.00% | — |
| Exclam | float64 / F4.2 | — | 0, 0.72, 0.99, 1.18, 7.14 | 0 | 0 to 7.14 | 13.086 | 97.99% / 0.50% | — |
| Dash | float64 / F31.15 | — | — | 0 | 0 to 4.11 | 5.525 | 93.47% / 0.50% | — |
| Quote | float64 / F4.2 | — | 0, 1.71, 2.41, 4.55 | 0 | 0 to 4.55 | 9.926 | 98.49% / 0.50% | — |
| Apostro | float64 / F32.15 | — | — | 0 | 0 to 6.52 | 1.768 | 55.78% / 0.50% | — |
| Parenth | float64 / F31.15 | — | 0, 2.22, 2.3, 2.56, 2.99, 3.39, 3.77 | 0 | 0 to 3.77 | 5.885 | 96.98% / 0.50% | — |
| OtherP | float64 / F31.15 | — | — | 0 | 0 to 20 | 4.956 | 45.73% / 0.50% | — |
| Diversity | float64 / F1.0 | — | -0.5, 0.5 | 0 | -0.5 to 0.5 | -0.010 | 49.75% / 50.25% | -0.5 = CB, 0.5 = MC |
| CoworkerRace | float64 / F1.0 | — | -0.5, 0.5 | 0 | -0.5 to 0.5 | -0.010 | 49.75% / 50.25% | -0.5 = White, 0.5 = Black |
| Gender | float64 / F1.0 | — | -0.5, 0.5 | 0 | -0.5 to 0.5 | -0.403 | 40.20% / 59.80% | -0.5 = Male, 0.5 = Female |
| MC2_Check | float64 / F8.2 | — | 0=Pass; 1=Fail | 0 | 0 to 1 | 9.899 | 98.99% / 1.01% | — |
| MC3_Check | float64 / F8.2 | — | 0=Pass; 1=Fail | 0 | 0 to 1 | 4.149 | 94.97% / 5.03% | — |
| ATT_1 | float64 / F8.2 | — | 0=Pass; 1=Fail | 0 | 0 to 1 | 3.110 | 91.96% / 8.04% | — |
| ATT_2 | float64 / F1.0 | — | 0=Pass; 1=Fail | 0 | 0 to 1 | 6.891 | 97.99% / 2.01% | — |
| Time_Check | float64 / F8.2 | — | 0=Pass; 1=Fail | 0 | 0 to 1 | 2.503 | 88.94% / 11.06% | — |
| Master_Outlier | float64 / F8.2 | — | 0=Pass; 1=Fail | 0 | 0 to 1 | 2.276 | 87.44% / 12.56% | — |
| GD_Valued | float64 / F1.0 | — | 1, 2, 3, 4, 5, 6, 7 | 3 | 1 to 7 | -1.307 | 10.20% / 38.78% | — |
| ZBE | float64 / F11.5 | — | — | 0 | -1.837742 to 2.815065 | 0.209 | 5.03% / 0.50% | Zscore: Bias Expectations |
| ZCUT | float64 / F11.5 | — | -1.646132, -1.169998, -0.6938637, -0.2177296, 0.2584044, 0.7345385, 1.210673, 1.686807, 2.162941, 2.639075, 3.115209 | 0 | -1.646132 to 3.115209 | 0.649 | 8.04% / 1.51% | Zscore: Concerns about Unfair Treatment |
| ZBECUT | float64 / F11.5 | — | — | 0 | -1.894537 to 2.753567 | 0.331 | 3.02% / 1.01% | Zscore: BE and CUT (composite) |
| ZBelong | float64 / F11.5 | — | — | 0 | -2.573661 to 1.515429 | -0.429 | 1.01% / 10.05% | Zscore: Inclusion Concerns |
| ZBelong_r | float64 / F11.5 | — | — | 0 | -1.515429 to 2.573661 | 0.429 | 10.05% / 1.01% | Zscore(Belong_r) |
| ZNegEmot | float64 / F11.5 | — | — | 0 | -2.026142 to 2.36987 | -0.112 | 3.52% / 1.01% | Zscore: Negative Emotions |
| ZGPE | float64 / F11.5 | — | — | 0 | -4.994045 to 1.60539 | -0.851 | 0.50% / 8.54% | Zscore: Group Performance Expectations |
| ZGPE_r | float64 / F11.5 | — | — | 0 | -1.60539 to 4.994045 | 0.851 | 8.54% / 0.50% | Zscore(GPE_r) |
| ZCG | float64 / F11.5 | — | — | 0 | -3.24907 to 1.821163 | -0.321 | 0.50% / 5.53% | Zscore: Compassionate Goals |
| ZSI | float64 / F11.5 | — | — | 0 | -2.662966 to 3.209488 | -0.004 | 0.50% / 0.50% | Zscore: Self-Image Goals |
| ZOCG | float64 / F11.5 | — | — | 0 | -2.952577 to 1.896873 | -0.005 | 0.50% / 4.02% | Zscore: Others' Compassionate Goals |
| ZOSI | float64 / F11.5 | — | — | 0 | -2.782081 to 2.458312 | -0.313 | 0.50% / 0.50% | Zscore: Others' Self-Image Goals |
| ZIT | float64 / F11.5 | — | — | 0 | -3.349203 to 2.115085 | -0.213 | 0.50% / 3.02% | Zscore: Interpersonal Trust |
| ZCOR_V | float64 / F11.5 | — | — | 0 | -2.696523 to 1.969634 | -0.302 | 0.50% / 2.51% | Zscore: Concern for Others' Regard - Virtues |
| ZCOR_F | float64 / F11.5 | — | — | 0 | -1.965348 to 3.801842 | 0.575 | 0.50% / 0.50% | Zscore: Concern for Others' Regard - Faults |
| ZZSB | float64 / F11.5 | — | — | 0 | -2.180325 to 2.664749 | 0.052 | 2.01% / 0.50% | Zscore: Zero-Sum Beliefs |
| ZTCTS | float64 / F11.5 | — | — | 0 | -3.42456 to 1.655497 | -0.680 | 0.50% / 4.02% | Zscore: Trust and Comfort Toward Setting |
| ZPRS | float64 / F11.5 | — | — | 0 | -3.27452 to 2.247764 | -0.364 | 0.50% / 3.02% | Zscore: Perceived Resource Stress |
| ZLEI | float64 / F11.5 | — | — | 0 | -2.388223 to 2.973527 | 0.116 | 1.01% / 0.50% | Zscore: Level of Ethnic Identification |
| ZSJB | float64 / F11.5 | — | — | 0 | -2.947172 to 2.357106 | -0.033 | 0.50% / 0.50% | Zscore: System-Justifying Beliefs |
| ZNTB | float64 / F11.5 | — | — | 0 | -2.74851 to 2.271292 | -0.223 | 0.50% / 0.50% | Zscore: Need to Belong |
| ZContact | float64 / F11.5 | — | -1.503098, -1.33533, -1.167562, -0.9997943, -0.6642586, -0.3287228, -0.160955, 0.3423486, 0.8456522, 1.01342, 1.684492, 2.523331 | 2 | -1.503098 to 2.523331 | 0.580 | 9.14% / 4.06% | Zscore: Positive Previous Contact |
| ZConservatism | float64 / F11.5 | — | -1.869699, -1.305369, -0.7410394, -0.1767094, 0.3876206, 0.9519506, 1.516281 | 1 | -1.869699 to 1.516281 | -0.174 | 5.56% / 10.61% | Zscore: Conservatism |
| CBvMC | float64 / F1.0 | — | -0.5, 0.5 | 0 | -0.5 to 0.5 | -0.010 | 49.75% / 50.25% | -0.5 = CB, 0.5 = MC |
| ZGD_Valued | float64 / F11.5 | — | -2.338165, -1.81201, -1.285856, -0.7597021, -0.233548, 0.2926061, 0.8187602 | 3 | -2.338165 to 0.8187602 | -1.307 | 10.20% / 38.78% | Zscore(GD_Valued) |

### Study 3

| Variable | Import type / source format | Units | Levels or distinct count | Missing | Range | Skew | Floor / ceiling | Source label |
| --- | --- | --- | --- | ---: | --- | ---: | --- | --- |
| V1 | str / A20 | — | 258 distinct; values omitted | 0 | — | — | — | ResponseID |
| V2 | str / A20 | — | 1 distinct; values omitted | 0 | — | — | — | ResponseSet |
| V3 | str / A2000 | — | 1 distinct; values omitted | 0 | — | — | — | Name |
| V4 | str / A2000 | — | 0 distinct; values omitted | 258 | — | — | — | ExternalDataReference |
| V5 | str / A2000 | — | 0 distinct; values omitted | 258 | — | — | — | Email |
| V6 | str / A2000 | — | 255 distinct; values omitted | 0 | — | — | — | IPAddress |
| V7 | str / A2000 | — | 1 distinct; values omitted | 0 | — | — | — | Status |
| V8 | datetime64[us] / DATETIME20 | — | 254 distinct; values omitted | 0 | — | — | — | StartDate |
| V9 | datetime64[us] / DATETIME20 | — | 258 distinct; values omitted | 0 | — | — | — | EndDate |
| V10 | float64 / F1.0 | — | 1 distinct; values omitted | 0 | — | — | — | Finished |
| Intro | float64 / F8.0 | — | 1 | 0 | 1 to 1 | — | 100.00% / 100.00% | Introduction Thank you for volunteering to take part in this survey! Please remember you are only... |
| IC_State | float64 / F8.0 | — | 1=Yes, in considering the above information, I fully and voluntarily consent to my participation in this study.; 2=No, I do not wish to participate in this study. | 0 | 1 to 1 | — | 100.00% / 100.00% | The Ohio State University Consent to Participate in Research Study Title: Workplace Environmen... |
| IC_Time_1 | float64 / F8.2 | seconds | — | 0 | 1.029 to 442.148 | 8.470 | 0.39% / 0.39% | Timing-First Click |
| IC_Time_2 | float64 / F8.2 | seconds | — | 0 | 1.752 to 443.908 | 6.625 | 0.39% / 0.39% | Timing-Last Click |
| IC_Time_3 | float64 / F8.2 | seconds | — | 0 | 2.224 to 444.485 | 6.569 | 0.39% / 0.39% | Timing-Page Submit |
| IC_Time_4 | float64 / F8.2 | clicks | 1, 2, 3, 4, 5, 6, 8, 16, 25, 33 | 0 | 1 to 33 | 8.797 | 70.16% / 0.39% | Timing-Click Count |
| Gender.0 | float64 / F8.0 | — | 1=Male; 2=Female | 0 | 1 to 2 | -0.156 | 46.12% / 53.88% | What is your gender? |
| Age | float64 / F40.0 | years, self-report | — | 0 | 19 to 81 | 0.733 | 0.39% / 0.39% | What is your age? |
| Race | float64 / F8.0 | — | 1=Black; 2=East Asian; 3=Latino; 4=Middle Eastern; 5=Native American; 6=Native Hawaiian; 7=South Asian; 8=White; 9=Multiracial; 10=Other | 0 | 8 to 8 | — | 100.00% / 100.00% | What is your race? |
| Intro_SM | float64 / F8.0 | — | 1 | 0 | 1 to 1 | — | 100.00% / 100.00% | In today’s study, you will read a statement describing the mission and values of an American cons... |
| CB_State | float64 / F8.0 | — | branch field | — | — | — | — | CCG Consulting Mission & Values Statement New U.S. Census Bureau data suggest that America will... |
| CB_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| CB_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| CB_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| CB_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| Photo_MIG | float64 / F8.0 | — | branch field | — | — | — | — | Employee Photo: Jay McCarthy |
| Materials_MIG | float64 / F8.0 | — | branch field | — | — | — | — | Imagine you have just been hired by CCG and it is your first day on the job. As soon as you arriv... |
| MIG_FR | str / A2000 | — | branch field | — | — | — | — | Now, we would like you to spend a few minutes writing about your expectations of working at CCG.... |
| MIG_FRT_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| MIG_FRT_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| MIG_FRT_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| MIG_FRT_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| MIG_IG_1 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jay, I would want or try to...-Have compassion for Jay's mistakes and weakn… |
| MIG_IG_2 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jay, I would want or try to...-Make a positive difference in Jay's life. |
| MIG_IG_3 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jay, I would want or try to...-Avoid the possibility of being wrong. |
| MIG_IG_4 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jay, I would want or try to...-Be supportive of Jay. |
| MIG_IG_5 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jay, I would want or try to...-Avoid neglecting my relationship with Jay. |
| MIG_IG_6 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jay, I would want or try to...-Avoid being selfish or self-centered. |
| MIG_IG_7 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jay, I would want or try to...-Avoid doing things that aren't helpful to me… |
| MIG_IG_8 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jay, I would want or try to...-Avoid showing my weaknesses. |
| MIG_IG_9 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jay, I would want or try to...-Be constructive in my comments to Jay. |
| MIG_IG_10 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jay, I would want or try to...-Avoid doing anything that would be harmful t… |
| MIG_IG_11 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jay, I would want or try to...-Get Jay to do things my way. |
| MIG_IG_12 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jay, I would want or try to...-Avoid being blamed or criticized. |
| MIG_IG_13 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jay, I would want or try to...-Be aware of the impact my behavior might hav… |
| MIG_IG_14 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jay, I would want or try to...-Demonstrate my intelligence. |
| MIG_IG_15 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jay, I would want or try to...-Convince Jay that I am right. |
| MIG_IG_16 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jay, I would want or try to...-Avoid coming across as unintelligent or inco… |
| MIG_OIG_1 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jay's relationship with me, I think he would want or try to...-Have compassion for my mistakes and weaknesses… |
| MIG_OIG_2 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jay's relationship with me, I think he would want or try to...-Make a positive difference in my life. |
| MIG_OIG_3 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jay's relationship with me, I think he would want or try to...-Avoid the possibility of being wrong. |
| MIG_OIG_4 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jay's relationship with me, I think he would want or try to...-Be supportive of me. |
| MIG_OIG_5 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jay's relationship with me, I think he would want or try to...-Avoid neglecting his relationship with me. |
| MIG_OIG_6 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jay's relationship with me, I think he would want or try to...-Avoid being selfish or self-centered. |
| MIG_OIG_7 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jay's relationship with me, I think he would want or try to...-Avoid doing things that aren't helpful to me o… |
| MIG_OIG_8 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jay's relationship with me, I think he would want or try to...-Avoid showing his weaknesses. |
| MIG_OIG_9 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jay's relationship with me, I think he would want or try to...-Be constructive in his comments to me. |
| MIG_OIG_10 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jay's relationship with me, I think he would want or try to...-Avoid doing anything that would be harmful to … |
| MIG_OIG_11 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jay's relationship with me, I think he would want or try to...-Get me to do things his way. |
| MIG_OIG_12 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jay's relationship with me, I think he would want or try to...-Avoid being blamed or criticized. |
| MIG_OIG_13 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jay's relationship with me, I think he would want or try to...-Be aware of the impact his behavior might have… |
| MIG_OIG_14 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jay's relationship with me, I think he would want or try to...-Demonstrate his intelligence. |
| MIG_OIG_15 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jay's relationship with me, I think he would want or try to...-Convince me that he is right. |
| MIG_OIG_16 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jay's relationship with me, I think he would want or try to...-Avoid coming across as unintelligent or incomp… |
| MIG_IA_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| MIG_IA_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| MIG_IA_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| MIG_IA_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| MIG_IA_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| MIG_IA_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| MIG_IA_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| MIG_IA_8 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| MIG_IA_9 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| MIG_IA_10 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| MIG_IT_1 | float64 / F8.0 | response points | 1=Not at all; 2=; 3=; 4=; 5=; 6=; 7=Extremely | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-How open co… |
| MIG_IT_2 | float64 / F8.0 | response points | 1=Not at all; 2=; 3=; 4=; 5=; 6=; 7=Extremely | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-How much co… |
| MIG_IT_3 | float64 / F8.0 | response points | 1=Not at all; 2=; 3=; 4=; 5=; 6=; 7=Extremely | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-How much co… |
| MIG_IT_4 | float64 / F8.0 | response points | 1=Not at all; 2=; 3=; 4=; 5=; 6=; 7=Extremely | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-How much co… |
| MIG_IT_5 | float64 / F8.0 | response points | 1=Not at all; 2=; 3=; 4=; 5=; 6=; 7=Extremely | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-How much wo… |
| MIG_IT_6 | float64 / F8.0 | response points | 1=Not at all; 2=; 3=; 4=; 5=; 6=; 7=Extremely | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-How much wo… |
| MIG_GPE_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jay at CCG, please indicate the extent to which...-I believe w… |
| MIG_GPE_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jay at CCG, please indicate the extent to which...-I believe w… |
| MIG_GPE_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jay at CCG, please indicate the extent to which...-I believe w… |
| MIG_GPE_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jay at CCG, please indicate the extent to which...-I believe w… |
| MIG_GPE_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jay at CCG, please indicate the extent to which...-I believe w… |
| MIG_GPE_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jay at CCG, please indicate the extent to which...-I believe w… |
| MIG_GPE_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jay at CCG, please indicate the extent to which...-I believe w… |
| MIG_GPE_8 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jay at CCG, please indicate the extent to which...-I believe w… |
| MIG_ZSB_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-One person'… |
| MIG_ZSB_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-In order to… |
| MIG_ZSB_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-My successe… |
| MIG_ZSB_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-An accompli… |
| MIG_ZSB_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-To give to … |
| MIG_ZSB_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-People woul… |
| MIG_BECUT_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I think I w… |
| MIG_BECUT_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I think tha… |
| MIG_BECUT_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I think oth… |
| MIG_BECUT_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-Working at … |
| MIG_BECUT_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-CCG seems l… |
| MIG_BECUT_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-CCG would b… |
| MIG_BECUT_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I feel incl… |
| MIG_BECUT_8 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-My group is… |
| ATT_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 200 | 4 to 6 | -4.090 | 0.00% / 0.00%† | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I am readin… |
| MIG_PRS_1 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Job promoti… |
| MIG_PRS_2 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Power and i… |
| MIG_PRS_3 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Bonuses and… |
| MIG_PRS_4 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Mentoring o… |
| MIG_Thermometer_1 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My White co… |
| MIG_Thermometer_2 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My Black co… |
| MIG_Thermometer_3 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My Asian co… |
| MIG_Thermometer_4 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My Hispanic… |
| MIG_Thermometer_5 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My male cow… |
| MIG_Thermometer_6 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My female c… |
| MIG_Thermometer_7 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My younger … |
| MIG_Thermometer_8 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My older co… |
| MIG_Allocation_1 | float64 / F8.2 | — | branch field | — | — | — | — | Imagine employees at CCG have a say in how company funds are allocated to different organizations...-Organizatio… |
| MIG_Allocation_2 | float64 / F8.2 | — | branch field | — | — | — | — | Imagine employees at CCG have a say in how company funds are allocated to different organizations...-Organizatio… |
| Photo_MOG | float64 / F8.0 | — | branch field | — | — | — | — | Employee Photo: Jermaine Robinson |
| Materials_MOG | float64 / F8.0 | — | branch field | — | — | — | — | Imagine you have just been hired by CCG and it is your first day on the job. As soon as you arriv... |
| MOG_FR | str / A2000 | — | branch field | — | — | — | — | Now, we would like you to spend a few minutes writing about your expectations of working at CCG.... |
| MOG_FRT_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| MOG_FRT_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| MOG_FRT_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| MOG_FRT_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| MOG_IG_1 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jermaine, I would want or try to...-Have compassion for Jermaine's mistakes… |
| MOG_IG_2 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jermaine, I would want or try to...-Make a positive difference in Jermaine'… |
| MOG_IG_3 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jermaine, I would want or try to...-Avoid the possibility of being wrong. |
| MOG_IG_4 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jermaine, I would want or try to...-Be supportive of Jermaine. |
| MOG_IG_5 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jermaine, I would want or try to...-Avoid neglecting my relationship with J… |
| MOG_IG_6 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jermaine, I would want or try to...-Avoid being selfish or self-centered. |
| MOG_IG_7 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jermaine, I would want or try to...-Avoid doing things that aren't helpful … |
| MOG_IG_8 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jermaine, I would want or try to...-Avoid showing my weaknesses. |
| MOG_IG_9 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jermaine, I would want or try to...-Be constructive in my comments to Jerma… |
| MOG_IG_10 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jermaine, I would want or try to...-Avoid doing anything that would be harm… |
| MOG_IG_11 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jermaine, I would want or try to...-Get Jermaine to do things my way. |
| MOG_IG_12 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jermaine, I would want or try to...-Avoid being blamed or criticized. |
| MOG_IG_13 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jermaine, I would want or try to...-Be aware of the impact my behavior migh… |
| MOG_IG_14 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jermaine, I would want or try to...-Demonstrate my intelligence. |
| MOG_IG_15 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jermaine, I would want or try to...-Convince Jermaine that I am right. |
| MOG_IG_16 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jermaine, I would want or try to...-Avoid coming across as unintelligent or… |
| MOG_OIG_1 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Have compassion for my mistakes and weakn… |
| MOG_OIG_2 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Make a positive difference in my life. |
| MOG_OIG_3 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Avoid the possibility of being wrong. |
| MOG_OIG_4 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Be supportive of me. |
| MOG_OIG_5 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Avoid neglecting his relationship with me… |
| MOG_OIG_6 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Avoid being selfish or self-centered. |
| MOG_OIG_7 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Avoid doing things that aren't helpful to… |
| MOG_OIG_8 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Avoid showing his weaknesses. |
| MOG_OIG_9 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Be constructive in his comments to me. |
| MOG_OIG_10 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Avoid doing anything that would be harmfu… |
| MOG_OIG_11 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Get me to do things his way. |
| MOG_OIG_12 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Avoid being blamed or criticized. |
| MOG_OIG_13 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Be aware of the impact his behavior might… |
| MOG_OIG_14 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Demonstrate his intelligence. |
| MOG_OIG_15 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Convince me that he is right. |
| MOG_OIG_16 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Avoid coming across as unintelligent or i… |
| MOG_IA_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| MOG_IA_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| MOG_IA_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| MOG_IA_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| MOG_IA_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| MOG_IA_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| MOG_IA_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| MOG_IA_8 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| MOG_IA_9 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| MOG_IA_10 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| MOG_IT_1 | float64 / F8.0 | response points | 1=Not at all; 2=; 3=; 4=; 5=; 6=; 7=Extremely | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-How open co… |
| MOG_IT_2 | float64 / F8.0 | response points | 1=Not at all; 2=; 3=; 4=; 5=; 6=; 7=Extremely | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-How much co… |
| MOG_IT_3 | float64 / F8.0 | response points | 1=Not at all; 2=; 3=; 4=; 5=; 6=; 7=Extremely | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-How much co… |
| MOG_IT_4 | float64 / F8.0 | response points | 1=Not at all; 2=; 3=; 4=; 5=; 6=; 7=Extremely | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-How much co… |
| MOG_IT_5 | float64 / F8.0 | response points | 1=Not at all; 2=; 3=; 4=; 5=; 6=; 7=Extremely | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-How much wo… |
| MOG_IT_6 | float64 / F8.0 | response points | 1=Not at all; 2=; 3=; 4=; 5=; 6=; 7=Extremely | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-How much wo… |
| MOG_GPE_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jermaine at CCG, please indicate the extent to...-I believe we… |
| MOG_GPE_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jermaine at CCG, please indicate the extent to...-I believe we… |
| MOG_GPE_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jermaine at CCG, please indicate the extent to...-I believe we… |
| MOG_GPE_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jermaine at CCG, please indicate the extent to...-I believe we… |
| MOG_GPE_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jermaine at CCG, please indicate the extent to...-I believe we… |
| MOG_GPE_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jermaine at CCG, please indicate the extent to...-I believe we… |
| MOG_GPE_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jermaine at CCG, please indicate the extent to...-I believe we… |
| MOG_GPE_8 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jermaine at CCG, please indicate the extent to...-I believe we… |
| MOG_ZSB_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-One person'… |
| MOG_ZSB_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-In order to… |
| MOG_ZSB_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-My successe… |
| MOG_ZSB_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-An accompli… |
| MOG_ZSB_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-To give to … |
| MOG_ZSB_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-People woul… |
| MOG_BECUT_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I think I w… |
| MOG_BECUT_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I think tha… |
| MOG_BECUT_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I think oth… |
| MOG_BECUT_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-Working at … |
| MOG_BECUT_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-CCG seems l… |
| MOG_BECUT_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-CCG would b… |
| MOG_BECUT_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I feel incl… |
| MOG_BECUT_8 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-My group is… |
| ATT_1.0 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 197 | 4 to 6 | -6.201 | 0.00% / 0.00%† | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I am readin… |
| MOG_PRS_1 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Job promoti… |
| MOG_PRS_2 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Power and i… |
| MOG_PRS_3 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Bonuses and… |
| MOG_PRS_4 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Mentoring o… |
| MOG_Thermometer_1 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My White co… |
| MOG_Thermometer_2 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My Black co… |
| MOG_Thermometer_3 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My Asian co… |
| MOG_Thermometer_4 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My Hispanic… |
| MOG_Thermometer_5 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My male cow… |
| MOG_Thermometer_6 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My female c… |
| MOG_Thermometer_7 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My younger … |
| MOG_Thermometer_8 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My older co… |
| MOG_Allocation_1 | float64 / F8.2 | — | branch field | — | — | — | — | Imagine employees at CCG have a say in how company funds are allocated to different organizations...-Organizatio… |
| MOG_Allocation_2 | float64 / F8.2 | — | branch field | — | — | — | — | Imagine employees at CCG have a say in how company funds are allocated to different organizations...-Organizatio… |
| MC_State | float64 / F8.0 | — | branch field | — | — | — | — | CCG Consulting Mission & Values Statement New U.S. Census Bureau data suggest that America will... |
| MC_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| MC_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| MC_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| MC_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| Photo_FIG | float64 / F8.0 | — | branch field | — | — | — | — | Employee Photo: Kristen Baker |
| Materials_FIG | float64 / F8.0 | — | branch field | — | — | — | — | Imagine you have just been hired by CCG and it is your first day on the job. As soon as you arriv... |
| FIG_FR | str / A2000 | — | branch field | — | — | — | — | Now, we would like you to spend a few minutes writing about your expectations of working at CCG.... |
| FIG_FRT_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| FIG_FRT_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| FIG_FRT_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| FIG_FRT_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| FIG_IG_1 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Kristen, I would want or try to...-Have compassion for Kristen's mistakes a… |
| FIG_IG_2 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Kristen, I would want or try to...-Make a positive difference in Kristen's … |
| FIG_IG_3 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Kristen, I would want or try to...-Avoid the possibility of being wrong. |
| FIG_IG_4 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Kristen, I would want or try to...-Be supportive of Kristen. |
| FIG_IG_5 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Kristen, I would want or try to...-Avoid neglecting my relationship with Kr… |
| FIG_IG_6 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Kristen, I would want or try to...-Avoid being selfish or self-centered. |
| FIG_IG_7 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Kristen, I would want or try to...-Avoid doing things that aren't helpful t… |
| FIG_IG_8 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Kristen, I would want or try to...-Avoid showing my weaknesses. |
| FIG_IG_9 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Kristen, I would want or try to...-Be constructive in my comments to Kriste… |
| FIG_IG_10 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Kristen, I would want or try to...-Avoid doing anything that would be harmf… |
| FIG_IG_11 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Kristen, I would want or try to...-Get Kristen to do things my way. |
| FIG_IG_12 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Kristen, I would want or try to...-Avoid being blamed or criticized. |
| FIG_IG_13 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Kristen, I would want or try to...-Be aware of the impact my behavior might… |
| FIG_IG_14 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Kristen, I would want or try to...-Demonstrate my intelligence. |
| FIG_IG_15 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Kristen, I would want or try to...-Convince Kristen that I am right. |
| FIG_IG_16 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Kristen, I would want or try to...-Avoid coming across as unintelligent or … |
| FIG_OIG_1 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Kristen's relationship with me, I think she would want or try to...-Have compassion for my mistakes and weakn… |
| FIG_OIG_2 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Kristen's relationship with me, I think she would want or try to...-Make a positive difference in my life. |
| FIG_OIG_3 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Kristen's relationship with me, I think she would want or try to...-Avoid the possibility of being wrong. |
| FIG_OIG_4 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Kristen's relationship with me, I think she would want or try to...-Be supportive of me. |
| FIG_OIG_5 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Kristen's relationship with me, I think she would want or try to...-Avoid neglecting her relationship with me… |
| FIG_OIG_6 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Kristen's relationship with me, I think she would want or try to...-Avoid being selfish or self-centered. |
| FIG_OIG_7 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Kristen's relationship with me, I think she would want or try to...-Avoid doing things that aren't helpful to… |
| FIG_OIG_8 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Kristen's relationship with me, I think she would want or try to...-Avoid showing her weaknesses. |
| FIG_OIG_9 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Kristen's relationship with me, I think she would want or try to...-Be constructive in her comments to me. |
| FIG_OIG_10 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Kristen's relationship with me, I think she would want or try to...-Avoid doing anything that would be harmfu… |
| FIG_OIG_11 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Kristen's relationship with me, I think she would want or try to...-Get me to do things her way. |
| FIG_OIG_12 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Kristen's relationship with me, I think she would want or try to...-Avoid being blamed or criticized. |
| FIG_OIG_13 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Kristen's relationship with me, I think she would want or try to...-Be aware of the impact her behavior might… |
| FIG_OIG_14 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Kristen's relationship with me, I think she would want or try to...-Demonstrate her intelligence. |
| FIG_OIG_15 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Kristen's relationship with me, I think she would want or try to...-Convince me that she is right. |
| FIG_OIG_16 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Kristen's relationship with me, I think she would want or try to...-Avoid coming across as unintelligent or i… |
| FIG_IA_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| FIG_IA_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| FIG_IA_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| FIG_IA_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| FIG_IA_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| FIG_IA_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| FIG_IA_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| FIG_IA_8 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| FIG_IA_9 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| FIG_IA_10 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| FIG_IT_1 | float64 / F8.0 | response points | 1=Not at all; 2=; 3=; 4=; 5=; 6=; 7=Extremely | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-How open co… |
| FIG_IT_2 | float64 / F8.0 | response points | 1=Not at all; 2=; 3=; 4=; 5=; 6=; 7=Extremely | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-How much co… |
| FIG_IT_3 | float64 / F8.0 | response points | 1=Not at all; 2=; 3=; 4=; 5=; 6=; 7=Extremely | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-How much co… |
| FIG_IT_4 | float64 / F8.0 | response points | 1=Not at all; 2=; 3=; 4=; 5=; 6=; 7=Extremely | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-How much co… |
| FIG_IT_5 | float64 / F8.0 | response points | 1=Not at all; 2=; 3=; 4=; 5=; 6=; 7=Extremely | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-How much wo… |
| FIG_IT_6 | float64 / F8.0 | response points | 1=Not at all; 2=; 3=; 4=; 5=; 6=; 7=Extremely | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-How much wo… |
| FIG_GPE_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Kristen at CCG, please indicate the extent to w...-I believe w… |
| FIG_GPE_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Kristen at CCG, please indicate the extent to w...-I believe w… |
| FIG_GPE_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Kristen at CCG, please indicate the extent to w...-I believe w… |
| FIG_GPE_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Kristen at CCG, please indicate the extent to w...-I believe w… |
| FIG_GPE_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Kristen at CCG, please indicate the extent to w...-I believe w… |
| FIG_GPE_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Kristen at CCG, please indicate the extent to w...-I believe w… |
| FIG_GPE_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Kristen at CCG, please indicate the extent to w...-I believe w… |
| FIG_GPE_8 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Kristen at CCG, please indicate the extent to w...-I believe w… |
| FIG_ZSB_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-One person'… |
| FIG_ZSB_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-In order to… |
| FIG_ZSB_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-My successe… |
| FIG_ZSB_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-An accompli… |
| FIG_ZSB_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-To give to … |
| FIG_ZSB_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-People woul… |
| FIG_BECUT_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I think I w… |
| FIG_BECUT_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I think tha… |
| FIG_BECUT_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I think oth… |
| FIG_BECUT_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-Working at … |
| FIG_BECUT_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-CCG seems l… |
| FIG_BECUT_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-CCG would b… |
| FIG_BECUT_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I feel incl… |
| FIG_BECUT_8 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-My group is… |
| ATT_1.1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 188 | 4 to 7 | -3.416 | 0.00% / 1.43%† | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I am readin… |
| FIG_PRS_1 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Job promoti… |
| FIG_PRS_2 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Power and i… |
| FIG_PRS_3 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Bonuses and… |
| FIG_PRS_4 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Mentoring o… |
| FIG_Thermometer_1 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My White co… |
| FIG_Thermometer_2 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My Black co… |
| FIG_Thermometer_3 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My Asian co… |
| FIG_Thermometer_4 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My Hispanic… |
| FIG_Thermometer_5 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My male cow… |
| FIG_Thermometer_6 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My female c… |
| FIG_Thermometer_7 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My younger … |
| FIG_Thermometer_8 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My older co… |
| FIG_Allocation_1 | float64 / F8.2 | — | branch field | — | — | — | — | Imagine employees at CCG have a say in how company funds are allocated to different organizations...-Organizatio… |
| FIG_Allocation_2 | float64 / F8.2 | — | branch field | — | — | — | — | Imagine employees at CCG have a say in how company funds are allocated to different organizations...-Organizatio… |
| Photo_FOG | float64 / F8.0 | — | branch field | — | — | — | — | Employee Photo: Keisha Jones |
| Materials_FOG | float64 / F8.0 | — | branch field | — | — | — | — | Imagine you have just been hired by CCG and it is your first day on the job. As soon as you arriv... |
| FOG_FR | str / A2000 | — | branch field | — | — | — | — | Now, we would like you to spend a few minutes writing about your expectations of working at CCG.... |
| FOG_FRT_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| FOG_FRT_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| FOG_FRT_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| FOG_FRT_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| FOG_IG_1 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Keisha, I would want or try to...-Have compassion for Keisha's mistakes and… |
| FOG_IG_2 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Keisha, I would want or try to...-Make a positive difference in Keisha's li… |
| FOG_IG_3 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Keisha, I would want or try to...-Avoid the possibility of being wrong. |
| FOG_IG_4 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Keisha, I would want or try to...-Be supportive of Keisha. |
| FOG_IG_5 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Keisha, I would want or try to...-Avoid neglecting my relationship with Kei… |
| FOG_IG_6 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Keisha, I would want or try to...-Avoid being selfish or self-centered. |
| FOG_IG_7 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Keisha, I would want or try to...-Avoid doing things that aren't helpful to… |
| FOG_IG_8 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Keisha, I would want or try to...-Avoid showing my weaknesses. |
| FOG_IG_9 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Keisha, I would want or try to...-Be constructive in my comments to Keisha. |
| FOG_IG_10 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Keisha, I would want or try to...-Avoid doing anything that would be harmfu… |
| FOG_IG_11 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Keisha, I would want or try to...-Get Keisha to do things my way. |
| FOG_IG_12 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Keisha, I would want or try to...-Avoid being blamed or criticized. |
| FOG_IG_13 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Keisha, I would want or try to...-Be aware of the impact my behavior might … |
| FOG_IG_14 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Keisha, I would want or try to...-Demonstrate my intelligence. |
| FOG_IG_15 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Keisha, I would want or try to...-Convince Keisha that I am right. |
| FOG_IG_16 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Keisha, I would want or try to...-Avoid coming across as unintelligent or i… |
| FOG_OIG_1 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Have compassion for my mistakes and weakne… |
| FOG_OIG_2 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Make a positive difference in my life. |
| FOG_OIG_3 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Avoid the possibility of being wrong. |
| FOG_OIG_4 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Be supportive of me. |
| FOG_OIG_5 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Avoid neglecting her relationship with me. |
| FOG_OIG_6 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Avoid being selfish or self-centered. |
| FOG_OIG_7 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Avoid doing things that aren't helpful to … |
| FOG_OIG_8 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Avoid showing her weaknesses. |
| FOG_OIG_9 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Be constructive in her comments to me. |
| FOG_OIG_10 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Avoid doing anything that would be harmful… |
| FOG_OIG_11 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Get me to do things her way. |
| FOG_OIG_12 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Avoid being blamed or criticized. |
| FOG_OIG_13 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Be aware of the impact her behavior might … |
| FOG_OIG_14 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Demonstrate her intelligence. |
| FOG_OIG_15 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Convince me that she is right. |
| FOG_OIG_16 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Avoid coming across as unintelligent or in… |
| FOG_IA_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| FOG_IA_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| FOG_IA_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| FOG_IA_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| FOG_IA_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| FOG_IA_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| FOG_IA_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| FOG_IA_8 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| FOG_IA_9 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| FOG_IA_10 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| FOG_IT_1 | float64 / F8.0 | response points | 1=Not at all; 2=; 3=; 4=; 5=; 6=; 7=Extremely | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-How open co… |
| FOG_IT_2 | float64 / F8.0 | response points | 1=Not at all; 2=; 3=; 4=; 5=; 6=; 7=Extremely | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-How much co… |
| FOG_IT_3 | float64 / F8.0 | response points | 1=Not at all; 2=; 3=; 4=; 5=; 6=; 7=Extremely | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-How much co… |
| FOG_IT_4 | float64 / F8.0 | response points | 1=Not at all; 2=; 3=; 4=; 5=; 6=; 7=Extremely | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-How much co… |
| FOG_IT_5 | float64 / F8.0 | response points | 1=Not at all; 2=; 3=; 4=; 5=; 6=; 7=Extremely | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-How much wo… |
| FOG_IT_6 | float64 / F8.0 | response points | 1=Not at all; 2=; 3=; 4=; 5=; 6=; 7=Extremely | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-How much wo… |
| FOG_GPE_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Keisha at CCG, please indicate the extent to wh...-I believe w… |
| FOG_GPE_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Keisha at CCG, please indicate the extent to wh...-I believe w… |
| FOG_GPE_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Keisha at CCG, please indicate the extent to wh...-I believe w… |
| FOG_GPE_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Keisha at CCG, please indicate the extent to wh...-I believe w… |
| FOG_GPE_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Keisha at CCG, please indicate the extent to wh...-I believe w… |
| FOG_GPE_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Keisha at CCG, please indicate the extent to wh...-I believe w… |
| FOG_GPE_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Keisha at CCG, please indicate the extent to wh...-I believe w… |
| FOG_GPE_8 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Keisha at CCG, please indicate the extent to wh...-I believe w… |
| FOG_ZSB_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-One person'… |
| FOG_ZSB_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-In order to… |
| FOG_ZSB_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-My successe… |
| FOG_ZSB_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-An accompli… |
| FOG_ZSB_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-To give to … |
| FOG_ZSB_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-People woul… |
| FOG_BECUT_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I think I w… |
| FOG_BECUT_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I think tha… |
| FOG_BECUT_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I think oth… |
| FOG_BECUT_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-Working at … |
| FOG_BECUT_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-CCG seems l… |
| FOG_BECUT_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-CCG would b… |
| FOG_BECUT_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I feel incl… |
| FOG_BECUT_8 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-My group is… |
| ATT_1.2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 189 | 3 to 6 | -8.307 | 0.00% / 0.00%† | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I am readin… |
| FOG_PRS_1 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Job promoti… |
| FOG_PRS_2 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Power and i… |
| FOG_PRS_3 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Bonuses and… |
| FOG_PRS_4 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Mentoring o… |
| FOG_Thermometer_1 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My White co… |
| FOG_Thermometer_2 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My Black co… |
| FOG_Thermometer_3 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My Asian co… |
| FOG_Thermometer_4 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My Hispanic… |
| FOG_Thermometer_5 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My male cow… |
| FOG_Thermometer_6 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My female c… |
| FOG_Thermometer_7 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My younger … |
| FOG_Thermometer_8 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My older co… |
| FOG_Allocation_1 | float64 / F8.2 | — | branch field | — | — | — | — | Imagine employees at CCG have a say in how company funds are allocated to different organizations...-Organizatio… |
| FOG_Allocation_2 | float64 / F8.2 | — | branch field | — | — | — | — | Imagine employees at CCG have a say in how company funds are allocated to different organizations...-Organizatio… |
| MC_Intro | float64 / F8.0 | — | branch field | — | — | — | — | The following questions test your memory of today's study. |
| MC_2 | float64 / F8.0 | — | 1=Male; 2=Female | — | — | — | — | What was the gender of the coworker you were asked to imagine working with at CCG? |
| MC_3 | float64 / F8.0 | — | 1=Black; 2=White; 3=Asian; 4=Hispanic/Latino(a) | — | — | — | — | What was the race of the coworker you were asked to imagine working with at CCG? |
| MC_4 | float64 / F8.0 | — | 1=Whites; 2=Racial minorities | — | — | — | — | According to CCG’s Mission and Values statement, which racial group is the primary contributor to... |
| Mod_Intro | float64 / F8.0 | — | 1 | 0 | 1 to 1 | — | 100.00% / 100.00% | Finally, we would like to ask some questions about you and your worldviews.Please be honest and t... |
| LEI_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | 0.476 | 11.63% / 5.81%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-Overall, my… |
| LEI_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -0.221 | 8.91% / 5.43%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-In general,… |
| LEI_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | 0.275 | 14.34% / 5.04%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-My destiny … |
| LEI_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | 0.285 | 10.47% / 8.91%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-My racial/e… |
| LEI_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -0.353 | 7.75% / 7.36%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-I have a st… |
| LEI_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -0.298 | 8.14% / 7.75%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-I have a st… |
| LEI_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -0.188 | 7.36% / 6.59%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-My racial/e… |
| LEI_8 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | 0.375 | 12.40% / 6.20%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-My racial/e… |
| PIRD_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -0.652 | 1.55% / 13.95%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-Most racial… |
| PIRD_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -0.488 | 1.94% / 16.28%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-Most incide… |
| PIRD_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -0.755 | 1.94% / 13.18%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-When someon… |
| PIRD_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -0.745 | 1.55% / 15.50%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-Usually, wh… |
| PIC_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Slightly Disagree; 4=Neither Agree nor Disagree; 5=Slightly Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -1.104 | 3.10% / 21.71%† | The following questions ask about you and your life experiences. Please indicate your answers in...-In the past,… |
| PIC_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Slightly Disagree; 4=Neither Agree nor Disagree; 5=Slightly Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | 1.376 | 36.82% / 3.10%† | The following questions ask about you and your life experiences. Please indicate your answers in...-The neighbor… |
| PIC_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Slightly Disagree; 4=Neither Agree nor Disagree; 5=Slightly Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | 1.134 | 35.27% / 5.81%† | The following questions ask about you and your life experiences. Please indicate your answers in...-The high sch… |
| PIC_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Slightly Disagree; 4=Neither Agree nor Disagree; 5=Slightly Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -0.778 | 3.88% / 22.48%† | The following questions ask about you and your life experiences. Please indicate your answers in...-In the past,… |
| PIC_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Slightly Disagree; 4=Neither Agree nor Disagree; 5=Slightly Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -1.449 | 2.71% / 25.19%† | The following questions ask about you and your life experiences. Please indicate your answers in...-In the past,… |
| PIC_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Slightly Disagree; 4=Neither Agree nor Disagree; 5=Slightly Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -0.318 | 6.98% / 12.79%† | The following questions ask about you and your life experiences. Please indicate your answers in...-Over the cou… |
| PIC_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Slightly Disagree; 4=Neither Agree nor Disagree; 5=Slightly Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -1.428 | 3.10% / 28.29%† | The following questions ask about you and your life experiences. Please indicate your answers in...-I have had m… |
| Intro_SES | float64 / F8.0 | — | 1 | 0 | 1 to 1 | — | 100.00% / 100.00% | Think of this ladder as representing where people stand in the United States.At the TOP of the la... |
| Education | float64 / F8.0 | — | 1=Some high school; 2=High school graduate; 3=Some community/junior college; 4=Community/junior college graduate; 5=Some 4-year college/university; 6=4-year college/university graduate; 7=Some graduate/professional school; 8=Master's degree completed (M.A., M.S., M.Ed., etc.); 9=Doctorate degree completed (M.D., Ph.D., J.D., etc.) | 0 | 2 to 9 | -0.086 | 8.14% / 4.26% | What is the highest education level you have completed? |
| PI | float64 / F8.0 | — | 1=Liberal; 2=Conservative; 3=Neither | 0 | 1 to 3 | 0.604 | 48.06% / 13.57% | Please indicate whether you self-identify as politically liberal, conservative, or neither. |
| PIS | float64 / F8.0 | response points | 1=Slightly; 2=Moderately; 3=Strongly | 1 | 1 to 3 | -0.247 | 21.40% / 36.19%† | Please indicate how strongly you identify as Liberal, Conservative, or neither. |
| Citizen | float64 / F8.0 | — | 1=Slightly; 2=Moderately | 0 | 1 to 2 | 16.062 | 99.61% / 0.39% | Are you a citizen or permanent resident of the United States? |
| Language | float64 / F8.0 | — | 1=Slightly; 2=Moderately | 0 | 1 to 1 | — | 100.00% / 100.00% | Is English your first or primary language? |
| End | float64 / F8.0 | — | 1 | 0 | 1 to 1 | — | 100.00% / 100.00% | Thank you for your participation. You have reached the end of the study. |
| Confusion | str / A2000 | — | 66 distinct | 21 | — | — | — | Did you experience any confusion at any time during the study, or have any difficulty with any pa... |
| Comments | str / A2000 | — | 96 distinct | 27 | — | — | — | Do you have any other comments you would like to share with the researchers? |
| End.0 | float64 / F8.0 | — | 1 | 0 | 1 to 1 | — | 100.00% / 100.00% | After submitting this page, you will be redirected to a new survey which will provide details for... |
| LocationLatitude | str / A2000 | — | 245 distinct; values omitted | 0 | — | — | — | LocationLatitude |
| LocationLongitude | str / A2000 | — | 245 distinct; values omitted | 0 | — | — | — | LocationLongitude |
| LocationAccuracy | str / A2000 | — | 1 distinct | 0 | — | — | — | LocationAccuracy |
| IG_1 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.734 | 2.71% / 28.68% | — |
| IG_2 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.489 | 6.98% / 20.16% | — |
| IG_3 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.045 | 19.38% / 9.30% | — |
| IG_4 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -1.077 | 1.55% / 36.43% | — |
| IG_5 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.573 | 7.75% / 21.71% | — |
| IG_6 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -1.059 | 3.88% / 35.27% | — |
| IG_7 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -1.182 | 3.88% / 44.19% | — |
| IG_8 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.063 | 15.89% / 10.08% | — |
| IG_9 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.988 | 2.33% / 33.33% | — |
| IG_10 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -1.069 | 4.26% / 41.09% | — |
| IG_11 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | 0.663 | 36.43% / 1.55% | — |
| IG_12 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.084 | 15.89% / 15.50% | — |
| IG_13 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.889 | 4.65% / 25.19% | — |
| IG_14 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.597 | 2.71% / 23.26% | — |
| IG_15 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | 0.434 | 34.50% / 1.55% | — |
| IG_16 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.941 | 5.04% / 35.66% | — |
| OIG_1 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.360 | 4.65% / 19.38% | — |
| OIG_2 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.382 | 6.20% / 18.22% | — |
| OIG_3 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.212 | 6.59% / 14.34% | — |
| OIG_4 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.483 | 3.10% / 24.42% | — |
| OIG_5 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.349 | 5.81% / 15.12% | — |
| OIG_6 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.581 | 4.26% / 22.48% | — |
| OIG_7 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.870 | 3.88% / 30.62% | — |
| OIG_8 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.320 | 5.81% / 17.83% | — |
| OIG_9 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.645 | 2.71% / 22.48% | — |
| OIG_10 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.679 | 3.49% / 26.36% | — |
| OIG_11 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | 0.152 | 18.22% / 6.20% | — |
| OIG_12 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.290 | 7.36% / 13.57% | — |
| OIG_13 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.543 | 5.04% / 19.77% | — |
| OIG_14 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.681 | 2.33% / 25.58% | — |
| OIG_15 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | 0.141 | 16.28% / 5.43% | — |
| OIG_16 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.761 | 3.49% / 26.36% | — |
| IA_1 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.685 | 29.84% / 1.94% | — |
| IA_2 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.361 | 24.81% / 2.71% | — |
| IA_3 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.301 | 25.19% / 1.16% | — |
| IA_4 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.785 | 20.16% / 0.78% | — |
| IA_5 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.550 | 13.18% / 0.39% | — |
| IA_6 | float64 / F8.2 | — | 2, 3, 4, 5, 6, 7 | 0 | 2 to 7 | -0.492 | 1.16% / 18.99% | — |
| IA_7 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.532 | 1.16% / 11.63% | — |
| IA_8 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 1 | 1 to 7 | -0.979 | 0.78% / 22.96% | — |
| IA_9 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 1.189 | 38.76% / 1.16% | — |
| IA_10 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 1.109 | 43.80% / 0.39% | — |
| IT_1 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.402 | 5.04% / 8.91% | — |
| IT_2 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.588 | 1.94% / 12.02% | — |
| IT_3 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.754 | 1.94% / 14.34% | — |
| IT_4 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.643 | 1.94% / 14.73% | — |
| IT_5 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.944 | 1.55% / 23.26% | — |
| IT_6 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.515 | 2.71% / 11.63% | — |
| GPE_1 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -1.200 | 0.39% / 22.48% | — |
| GPE_2 | float64 / F8.2 | — | 2, 3, 4, 5, 6, 7 | 0 | 2 to 7 | -1.033 | 0.78% / 25.97% | — |
| GPE_3 | float64 / F8.2 | — | 1, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -1.045 | 0.39% / 25.19% | — |
| GPE_4 | float64 / F8.2 | — | 2, 3, 4, 5, 6, 7 | 0 | 2 to 7 | -0.805 | 0.39% / 24.03% | — |
| GPE_5 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.762 | 0.39% / 14.34% | — |
| GPE_6 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.816 | 0.39% / 16.28% | — |
| GPE_7 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.466 | 0.78% / 12.40% | — |
| GPE_8 | float64 / F8.2 | — | 1, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.821 | 0.39% / 21.71% | — |
| ZSB_1 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 1.067 | 29.46% / 1.55% | — |
| ZSB_2 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.983 | 31.78% / 4.65% | — |
| ZSB_3 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.481 | 20.54% / 3.49% | — |
| ZSB_4 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.589 | 23.26% / 1.94% | — |
| ZSB_5 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.051 | 12.40% / 3.49% | — |
| ZSB_6 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.287 | 15.12% / 3.88% | — |
| BECUT_1 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.713 | 22.87% / 3.49% | — |
| BECUT_2 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 1.360 | 21.71% / 1.16% | — |
| BECUT_3 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.780 | 23.26% / 4.26% | — |
| BECUT_4 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.896 | 29.46% / 4.65% | — |
| BECUT_5 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 1.493 | 29.07% / 1.94% | — |
| BECUT_6 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 1.412 | 24.03% / 2.71% | — |
| BECUT_7 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -1.010 | 4.26% / 20.16% | — |
| BECUT_8 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.901 | 5.04% / 15.89% | — |
| PRS_1 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.722 | 1.94% / 6.59% | — |
| PRS_2 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.343 | 2.33% / 6.20% | — |
| PRS_3 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.769 | 1.94% / 8.14% | — |
| PRS_4 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.930 | 1.94% / 12.02% | — |
| Therm_White | float64 / F8.2 | — | — | 0 | 0 to 100 | -1.103 | 0.39% / 25.58% | — |
| Therm_Black | float64 / F8.2 | — | — | 0 | 0 to 100 | -0.956 | 0.78% / 25.58% | — |
| Allocation_All | float64 / F8.2 | — | — | 0 | 0 to 100 | -0.853 | 1.16% / 24.03% | — |
| Allocation_Part | float64 / F8.2 | — | — | 0 | 0 to 100 | 0.853 | 24.03% / 1.16% | — |
| Time | float64 / F8.2 | — | — | 0 | 215 to 2917 | 1.412 | 0.39% / 0.39% | — |
| Materials_Time | float64 / F8.2 | — | branch field | — | — | — | — | — |
| MatTime_Check | float64 / F8.2 | — | 0=Pass; 1=Fail | 0 | 0 to 0 | — | 100.00% / 100.00% | — |
| SI | float64 / F8.2 | — | — | 0 | 1 to 4.714286 | -0.083 | 1.16% / 0.39% | Self-Image Goals |
| CG | float64 / F8.2 | — | — | 0 | 1 to 5 | -0.808 | 0.78% / 5.81% | Compassionate Goals |
| OSI | float64 / F8.2 | — | — | 0 | 1 to 5 | -0.131 | 0.39% / 1.55% | Others Self-Image Goals |
| OCG | float64 / F8.2 | — | — | 0 | 1 to 5 | -0.496 | 1.16% / 5.81% | Others Compassionate Goals |
| NegEmot | float64 / F8.2 | — | — | 0 | 1 to 7 | 0.429 | 8.91% / 0.39% | Negative Emotions |
| IT | float64 / F8.2 | — | — | 0 | 1 to 7 | -0.619 | 1.55% / 6.20% | Interpersonal Trust |
| GPE | float64 / F8.2 | — | — | 0 | 2.5 to 7 | -0.561 | 0.39% / 10.08% | Group Performance Expectations |
| ZSB | float64 / F8.2 | — | — | 0 | 1 to 7 | 0.449 | 6.20% / 0.39% | Zero-Sum Beliefs |
| BE | float64 / F8.2 | — | — | 0 | 1 to 7 | 0.677 | 13.18% / 0.78% | Bias Expectations |
| CUT | float64 / F8.2 | — | — | 0 | 1 to 7 | 1.150 | 14.73% / 1.55% | Concerns Unfair Treatment |
| BECUT | float64 / F8.2 | — | — | 0 | 1 to 7 | 0.909 | 9.30% / 0.78% | BE and CUT Composite |
| Belong | float64 / F8.2 | — | — | 0 | 1 to 7 | -0.952 | 3.10% / 11.63% | Inclusion |
| PRS | float64 / F8.2 | — | — | 0 | 1 to 7 | -0.794 | 1.55% / 3.88% | Availability of Opportunities |
| W_Prej | float64 / F8.2 | — | — | 0 | 0 to 100 | 1.103 | 25.58% / 0.39% | White Feeling Therm |
| B_Prej | float64 / F8.2 | — | — | 0 | 0 to 100 | 0.956 | 25.58% / 0.78% | Black Feeling Therm |
| Beh_Prej | float64 / F8.2 | — | — | 0 | -100 to 100 | -0.853 | 1.16% / 24.03% | Behavioral Prejudice |
| LEI | float64 / F8.2 | — | — | 0 | 1 to 7 | 0.010 | 2.71% / 1.16% | Ethnic Identification |
| PIRD | float64 / F8.2 | — | — | 0 | 1 to 7 | -0.414 | 0.39% / 8.53% | Perceived Intentionality of Race Discrimination |
| PC_Amount | float64 / F8.2 | — | — | 0 | 1 to 7 | 0.231 | 1.16% / 1.55% | Amount of Contact |
| PC_Qual | float64 / F8.2 | — | — | 0 | 1 to 7 | -1.047 | 1.94% / 9.69% | Quality of Contact |
| SES | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7, 8, 9 | 0 | 1 to 9 | -0.180 | 0.39% / 0.78% | Where would you place yourself on this ladder?Please indicate the rung where you think you stand...-Rung |
| Ideology | float64 / F8.2 | — | -3, -2, -1, 0, 1, 2, 3 | 0 | -3 to 3 | -0.173 | 13.95% / 19.38% | Political Ideology (1 = Very Conservative, 7 = Very Liberal) |
| Conservatism | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.173 | 19.38% / 13.95% | — |
| GPE_r | float64 / F8.2 | — | — | 0 | 1 to 5.5 | 0.561 | 10.08% / 0.39% | — |
| Belong_r | float64 / F8.2 | — | — | 0 | 1 to 7 | 0.952 | 11.63% / 3.10% | — |
| Contact | float64 / F8.2 | — | — | 0 | 1 to 49 | 0.356 | 1.16% / 0.78% | — |
| filter_$ | float64 / F1.0 | — | 0=Not Selected; 1=Selected | 0 | 0 to 1 | -2.047 | 14.34% / 85.66% | Master_Outlier = 0 (FILTER) |
| Div_Reg | float64 / F8.2 | — | 0, 1 | 0 | 0 to 1 | -0.031 | 49.22% / 50.78% | Diversity Regression (0 = CB, 1 = MC) |
| Group_Reg | float64 / F8.2 | — | 0, 1 | 0 | 0 to 1 | -0.016 | 49.61% / 50.39% | Group Regression (0 = W, 1 = B) |
| Gender_Reg | float64 / F8.2 | — | 0, 1 | 0 | 0 to 1 | -0.156 | 46.12% / 53.88% | Gender Regression (0 = M, 1 = F) |
| SI_mc | float64 / F8.2 | — | — | 0 | -1.9606 to 1.753686 | -0.083 | 1.16% / 0.39% | Self-Image Goals (mc) |
| CG_mc | float64 / F8.2 | — | — | 0 | -2.9482 to 1.0518 | -0.808 | 0.78% / 5.81% | Compassionate Goals (mc) |
| IG_int | float64 / F8.2 | — | — | 0 | -1.881254 to 5.780241 | 3.349 | 0.39% / 0.78% | SIxMC Interaction (mc) |
| SubjectID | float64 / F8.2 | — | 258 distinct; values omitted | 0 | — | — | — | Subject ID |
| DI_mc | float64 / F8.2 | — | -0.5, 0.5 | 0 | -0.5 to 0.5 | -0.031 | 49.22% / 50.78% | — |
| LEI_mc | float64 / F8.2 | — | — | 0 | -2.8337 to 3.1663 | 0.010 | 2.71% / 1.16% | — |
| DMLEI_int | float64 / F8.2 | — | — | 0 | -1.58315 to 1.58315 | -0.081 | 0.39% / 0.78% | — |
| int | float64 / F8.2 | — | — | 0 | 2.25 to 32.5 | 0.577 | 0.39% / 0.39% | — |
| WC | float64 / F8.2 | — | — | 0 | 0 to 200 | 0.974 | 1.94% / 0.39% | — |
| analytic | float64 / F8.2 | — | — | 0 | 0 to 98.37 | -0.039 | 1.94% / 0.39% | — |
| clout | float64 / F8.2 | — | — | 0 | 0 to 99 | 0.099 | 1.94% / 1.94% | — |
| authentic | float64 / F8.2 | — | — | 0 | 0 to 98.59 | 0.790 | 1.94% / 0.39% | — |
| tone | float64 / F8.2 | — | — | 0 | 0 to 99 | -2.211 | 1.94% / 48.06% | — |
| WPS | float64 / F8.2 | — | — | 0 | 0 to 63 | 2.264 | 1.94% / 0.39% | — |
| function | float64 / F8.2 | — | — | 0 | 0 to 75.86 | -3.593 | 1.94% / 0.39% | — |
| pronoun | float64 / F8.2 | — | — | 0 | 0 to 29.41 | -0.484 | 2.33% / 0.78% | — |
| ppronoun | float64 / F8.2 | — | — | 0 | 0 to 25 | -0.136 | 3.49% / 0.39% | — |
| i | float64 / F8.2 | — | — | 0 | 0 to 22.5 | 0.621 | 5.43% / 0.39% | — |
| we | float64 / F8.2 | — | — | 0 | 0 to 16.67 | 2.475 | 54.65% / 0.39% | — |
| you | float64 / F8.2 | — | — | 0 | 0 to 7.59 | 5.489 | 89.53% / 0.39% | — |
| shehe | float64 / F8.2 | — | — | 0 | 0 to 10.64 | 1.618 | 48.06% / 0.39% | — |
| they | float64 / F8.2 | — | — | 0 | 0 to 8.7 | 2.608 | 72.48% / 0.39% | — |
| ipron | float64 / F8.2 | — | — | 0 | 0 to 17.65 | 0.476 | 13.18% / 0.39% | — |
| article | float64 / F8.2 | — | — | 0 | 0 to 13.51 | 0.119 | 9.30% / 0.39% | — |
| prep | float64 / F8.2 | — | — | 0 | 0 to 35.29 | -0.174 | 1.94% / 0.39% | — |
| auxverb | float64 / F8.2 | — | — | 0 | 0 to 27.59 | -0.066 | 1.94% / 0.39% | — |
| adverb | float64 / F8.2 | — | — | 0 | 0 to 16.67 | 0.832 | 18.99% / 0.39% | — |
| conj | float64 / F8.2 | — | — | 0 | 0 to 13.79 | -0.207 | 8.53% / 0.39% | — |
| negate | float64 / F8.2 | — | — | 0 | 0 to 12.5 | 2.410 | 55.43% / 0.39% | — |
| affect | float64 / F8.2 | — | — | 0 | 0 to 18.52 | 0.409 | 4.26% / 0.39% | — |
| posemo | float64 / F8.2 | — | — | 0 | 0 to 18 | 0.507 | 6.20% / 0.39% | — |
| negemo | float64 / F8.2 | — | — | 0 | 0 to 6.9 | 2.368 | 71.32% / 0.39% | — |
| anx | float64 / F8.2 | — | — | 0 | 0 to 4 | 3.994 | 90.31% / 0.39% | — |
| anger | float64 / F8.2 | — | — | 0 | 0 to 3.45 | 4.559 | 93.41% / 0.39% | — |
| sad | float64 / F8.2 | — | 0, 0.68, 0.76, 1, 1.01, 1.79, 4 | 0 | 0 to 4 | 11.034 | 97.67% / 0.39% | — |
| social | float64 / F8.2 | — | — | 0 | 0 to 27.78 | 0.526 | 5.43% / 0.39% | — |
| family | float64 / F8.2 | — | 0, 1.08, 1.8 | 0 | 0 to 1.8 | 12.265 | 99.22% / 0.39% | — |
| friend | float64 / F8.2 | — | — | 0 | 0 to 7.02 | 3.830 | 84.11% / 0.39% | — |
| female | float64 / F8.2 | — | — | 0 | 0 to 15 | 2.900 | 67.83% / 0.39% | — |
| male | float64 / F8.2 | — | — | 0 | 0 to 10.64 | 2.546 | 75.58% / 0.39% | — |
| cogproc | float64 / F8.2 | — | — | 0 | 0 to 33.33 | -0.124 | 2.33% / 0.39% | — |
| insight | float64 / F8.2 | — | — | 0 | 0 to 11.76 | 0.205 | 12.02% / 0.39% | — |
| cause | float64 / F8.2 | — | — | 0 | 0 to 10 | 1.478 | 44.96% / 0.39% | — |
| discrep | float64 / F8.2 | — | — | 0 | 0 to 17.65 | 0.816 | 15.89% / 0.78% | — |
| tentat | float64 / F8.2 | — | — | 0 | 0 to 16.67 | 1.320 | 32.95% / 0.39% | — |
| certain | float64 / F8.2 | — | — | 0 | 0 to 11.76 | 1.862 | 48.06% / 0.39% | — |
| differ | float64 / F8.2 | — | — | 0 | 0 to 14.29 | 0.966 | 31.78% / 0.39% | — |
| percept | float64 / F8.2 | — | — | 0 | 0 to 12.5 | 1.150 | 32.56% / 0.39% | — |
| see | float64 / F8.2 | — | — | 0 | 0 to 7.41 | 1.634 | 56.98% / 0.39% | — |
| hear | float64 / F8.2 | — | — | 0 | 0 to 5.45 | 4.473 | 86.43% / 0.39% | — |
| feel | float64 / F8.2 | — | — | 0 | 0 to 8.33 | 2.324 | 64.73% / 0.39% | — |
| bio | float64 / F8.2 | — | — | 0 | 0 to 12.5 | 6.580 | 82.17% / 0.39% | — |
| body | float64 / F8.2 | — | 0, 0.85, 0.9, 1.04, 1.08, 1.33, 1.54, 1.61, 1.79, 1.85, 4.17, 4.29 | 0 | 0 to 4.29 | 7.258 | 95.74% / 0.39% | — |
| health | float64 / F8.2 | — | — | 0 | 0 to 12.5 | 10.376 | 89.92% / 0.39% | — |
| sexual | float64 / F8.2 | — | 0, 0.72, 0.85, 0.9, 1.45, 1.59, 1.61 | 0 | 0 to 1.61 | 7.208 | 97.67% / 0.39% | — |
| ingest | float64 / F8.2 | — | 0, 0.59, 0.94, 1.43 | 0 | 0 to 1.43 | 10.648 | 98.84% / 0.39% | — |
| drives | float64 / F8.2 | — | — | 0 | 0 to 33.33 | 0.327 | 2.71% / 0.39% | — |
| affilitation | float64 / F8.2 | — | — | 0 | 0 to 22.22 | 1.619 | 28.29% / 0.39% | — |
| achieve | float64 / F8.2 | — | — | 0 | 0 to 25 | 1.294 | 4.65% / 0.39% | — |
| power | float64 / F8.2 | — | — | 0 | 0 to 12.5 | 1.687 | 43.02% / 0.39% | — |
| reward | float64 / F8.2 | — | — | 0 | 0 to 13.04 | 1.333 | 25.58% / 0.39% | — |
| risk | float64 / F8.2 | — | — | 0 | 0 to 5.56 | 4.048 | 84.88% / 0.39% | — |
| focuspast | float64 / F8.2 | — | — | 0 | 0 to 6.32 | 2.135 | 70.16% / 0.39% | — |
| focuspresent | float64 / F8.2 | — | — | 0 | 0 to 37.5 | 0.000 | 1.94% / 0.39% | — |
| focusfuture | float64 / F8.2 | — | — | 0 | 0 to 12.5 | 1.562 | 44.57% / 0.39% | — |
| relative | float64 / F8.2 | — | — | 0 | 0 to 21.21 | 0.442 | 9.69% / 0.39% | — |
| motion | float64 / F8.2 | — | — | 0 | 0 to 9.09 | 2.092 | 60.47% / 0.39% | — |
| space | float64 / F8.2 | — | — | 0 | 0 to 18.18 | 0.859 | 13.18% / 0.39% | — |
| timedim | float64 / F8.2 | — | — | 0 | 0 to 13.04 | 1.507 | 43.80% / 0.39% | — |
| work | float64 / F8.2 | — | — | 0 | 0 to 25 | 0.676 | 4.65% / 0.39% | — |
| leisure | float64 / F8.2 | — | — | 0 | 0 to 6.52 | 2.683 | 75.19% / 0.39% | — |
| home | float64 / F8.2 | — | 0, 0.54, 0.59, 0.91, 1.05, 1.08, 1.23, 2, 2.38 | 0 | 0 to 2.38 | 7.343 | 96.90% / 0.39% | — |
| money | float64 / F8.2 | — | — | 0 | 0 to 6.9 | 8.402 | 93.41% / 0.39% | — |
| relig | float64 / F8.2 | — | — | 0 | 0 to 5.41 | 8.129 | 94.57% / 0.39% | — |
| death | float64 / F8.2 | — | 0, 2.08, 2.33 | 0 | 0 to 2.33 | 11.346 | 99.22% / 0.39% | — |
| informal | float64 / F8.2 | — | — | 0 | 0 to 5.71 | 2.414 | 72.87% / 0.39% | — |
| swear | float64 / F8.2 | — | 0 | 0 | 0 to 0 | — | 100.00% / 100.00% | — |
| netspeak | float64 / F8.2 | — | 0 | 0 | 0 to 0 | — | 100.00% / 100.00% | — |
| assent | float64 / F8.2 | — | — | 0 | 0 to 5.71 | 5.588 | 91.86% / 0.39% | — |
| nonflu | float64 / F8.2 | — | — | 0 | 0 to 5.56 | 2.962 | 80.23% / 0.39% | — |
| filler | float64 / F8.2 | — | 0, 1.43, 2.22 | 0 | 0 to 2.22 | 12.040 | 99.22% / 0.39% | — |
| Diversity | float64 / F40.0 | — | -0.5, 0.5 | 0 | -0.5 to 0.5 | -0.031 | 49.22% / 50.78% | -0.5 = CB, 0.5 = MC |
| CoworkerRace | float64 / F40.0 | — | -0.5, 0.5 | 0 | -0.5 to 0.5 | -0.016 | 49.61% / 50.39% | -0.5 = White, 0.5 = Black |
| Gender | float64 / F40.0 | — | -0.5, 0.5 | 0 | -0.5 to 0.5 | -0.156 | 46.12% / 53.88% | -0.5 = Male, 0.5 = Female |
| Attention_1 | float64 / F8.2 | — | 0=Pass; 1=Fail | 0 | 0 to 1 | 4.332 | 95.35% / 4.65% | — |
| MC2_Check | float64 / F8.2 | — | 0=Pass; 1=Fail | 0 | 0 to 1 | 16.062 | 99.61% / 0.39% | MC2_Check: Gender |
| MC3_Check | float64 / F8.2 | — | 0=Pass; 1=Fail | 0 | 0 to 1 | 4.332 | 95.35% / 4.65% | MC3_Check: Race |
| MC4_Check | float64 / F8.2 | — | 0=Pass; 1=Fail | 0 | 0 to 1 | 3.178 | 92.25% / 7.75% | MC4_Check: Growth |
| Master_Outlier | float64 / F8.2 | — | 0=Pass; 1=Fail | 0 | 0 to 1 | 2.047 | 85.66% / 14.34% | — |
| GD_Valued | float64 / F8.0 | response points | 1=Not at all (1); 2=(2); 3=(3); 4=(4); 5=(5); 6=(6); 7=Extremely (7) | 0 | 1 to 7 | -1.554 | 4.26% / 50.39%† | To what extent were group differences valued at CCG? |
| GD_Acknowledged | float64 / F8.0 | response points | 1=Not at all (1); 2=(2); 3=(3); 4=(4); 5=(5); 6=(6); 7=Extremely (7) | 10 | 1 to 7 | -0.885 | 12.90% / 35.89%† | At CCG, to what extent were individual characteristics (race, ethnicity, etc.) acknowledged or no... |
| ZBE | float64 / F11.5 | — | — | 0 | -1.281222 to 3.169035 | 0.677 | 13.18% / 0.78% | Zscore: Bias Expectations |
| ZCUT | float64 / F11.5 | — | — | 0 | -1.198964 to 3.642767 | 1.150 | 14.73% / 1.55% | Zscore: Concerns Unfair Treatment |
| ZBECUT | float64 / F11.5 | — | — | 0 | -1.294381 to 3.539641 | 0.909 | 9.30% / 0.78% | Zscore: BE and CUT Composite |
| ZBelong | float64 / F11.5 | — | — | 0 | -2.817966 to 1.307056 | -0.952 | 3.10% / 11.63% | Zscore: Inclusion |
| ZBelong_r | float64 / F11.5 | — | — | 0 | -1.307056 to 2.817966 | 0.952 | 11.63% / 3.10% | Zscore(Belong_r) |
| ZGPE | float64 / F11.5 | — | — | 0 | -3.475478 to 1.523785 | -0.561 | 0.39% / 10.08% | Zscore: Group Performance Expectations |
| ZGPE_r | float64 / F11.5 | — | — | 0 | -1.523785 to 3.475478 | 0.561 | 10.08% / 0.39% | Zscore(GPE_r) |
| ZNegEmot | float64 / F11.5 | — | — | 0 | -1.443293 to 3.266272 | 0.429 | 8.91% / 0.39% | Zscore: Negative Emotions |
| ZSI | float64 / F11.5 | — | — | 0 | -2.493259 to 2.247325 | -0.083 | 1.16% / 0.39% | Zscore: Self-Image Goals |
| ZCG | float64 / F11.5 | — | — | 0 | -3.549462 to 1.423747 | -0.808 | 0.78% / 5.81% | Zscore: Compassionate Goals |
| ZOSI | float64 / F11.5 | — | — | 0 | -2.928949 to 2.227943 | -0.131 | 0.39% / 1.55% | Zscore: Others Self-Image Goals |
| ZOCG | float64 / F11.5 | — | — | 0 | -3.026649 to 1.599999 | -0.496 | 1.16% / 5.81% | Zscore: Others Compassionate Goals |
| ZIT | float64 / F11.5 | — | — | 0 | -3.403191 to 1.705721 | -0.619 | 1.55% / 6.20% | Zscore: Interpersonal Trust |
| ZZSB | float64 / F11.5 | — | — | 0 | -1.554803 to 3.020929 | 0.449 | 6.20% / 0.39% | Zscore: Zero-Sum Beliefs |
| ZPRS | float64 / F11.5 | — | — | 0 | -3.594177 to 1.930933 | -0.794 | 1.55% / 3.88% | Zscore: Availability of Opportunities |
| ZW_Prej | float64 / F11.5 | — | — | 0 | -0.9723875 to 3.910368 | 1.103 | 25.58% / 0.39% | Zscore: White Feeling Therm |
| ZB_Prej | float64 / F11.5 | — | — | 0 | -1.017831 to 3.197939 | 0.956 | 25.58% / 0.78% | Zscore: Black Feeling Therm |
| ZBeh_Prej | float64 / F11.5 | — | — | 0 | -3.248796 to 1.086068 | -0.853 | 1.16% / 24.03% | Zscore: Behavioral Prejudice |
| ZLEI | float64 / F11.5 | — | — | 0 | -2.199517 to 2.433724 | 0.010 | 2.71% / 1.16% | Zscore: Ethnic Identification |
| ZPIRD | float64 / F11.5 | — | — | 0 | -3.159581 to 1.556939 | -0.414 | 0.39% / 8.53% | Zscore: Perceived Intentionality of Race Discrimination |
| ZPC_Amount | float64 / F11.5 | — | — | 0 | -2.292863 to 2.570929 | 0.231 | 1.16% / 1.55% | Zscore: Amount of Contact |
| ZPC_Qual | float64 / F11.5 | — | — | 0 | -3.221371 to 1.385973 | -1.047 | 1.94% / 9.69% | Zscore: Quality of Contact |
| ZSES | float64 / F11.5 | — | -2.664778, -2.024636, -1.384493, -0.7443513, -0.1042092, 0.535933, 1.176075, 1.816217, 2.456359 | 0 | -2.664778 to 2.456359 | -0.180 | 0.39% / 0.78% | Zscore: Where would you place yourself on this ladder?Please indicate the rung where you think you stand...-Rung |
| ZConservatism | float64 / F11.5 | — | -1.284539, -0.8157825, -0.3470255, 0.1217315, 0.5904884, 1.059245, 1.528002 | 0 | -1.284539 to 1.528002 | 0.173 | 19.38% / 13.95% | Zscore(Conservatism) |
| ZContact | float64 / F11.5 | — | — | 0 | -2.057355 to 2.935287 | 0.356 | 1.16% / 0.78% | Zscore(Contact) |
| CBvsMC | float64 / F40.0 | — | -0.5, 0.5 | 0 | -0.5 to 0.5 | -0.031 | 49.22% / 50.78% | -0.5 = CB, 0.5 = MC |
| ZGD_Valued | float64 / F11.5 | — | -2.986112, -2.367303, -1.748494, -1.129686, -0.5108769, 0.1079317, 0.7267404 | 0 | -2.986112 to 0.7267404 | -1.554 | 4.26% / 50.39% | Zscore: To what extent were group differences valued at CCG? |
| ZGD_Acknowledged | float64 / F11.5 | — | -1.977897, -1.495103, -1.012309, -0.5295157, -0.04672198, 0.4360718, 0.9188655 | 10 | -1.977897 to 0.9188655 | -0.885 | 12.90% / 35.89% | Zscore: At CCG, to what extent were individual characteristics (race, ethnicity, etc.) acknowledged or no... |

### Study 4

| Variable | Import type / source format | Units | Levels or distinct count | Missing | Range | Skew | Floor / ceiling | Source label |
| --- | --- | --- | --- | ---: | --- | ---: | --- | --- |
| Unnamed: 0 | int64 | — | 407 distinct; values omitted | 0 | — | — | — | — |
| StartDate | str | — | 258 distinct; values omitted | 0 | — | — | — | — |
| EndDate | str | — | 251 distinct; values omitted | 0 | — | — | — | — |
| Status | int64 | — | 0, 8 | 0 | 0 to 8 | 6.165 | 97.54% / 2.46% | — |
| IPAddress | str | — | 407 distinct; values omitted | 0 | — | — | — | — |
| Progress | int64 | percent | 100 | 0 | 100 to 100 | — | 0.00% / 100.00%† | — |
| Duration..in.seconds. | int64 | seconds | — | 0 | 11 to 3875 | 2.070 | 0.25% / 0.25% | — |
| Finished | int64 | — | 1 | 0 | 1 to 1 | — | 100.00% / 100.00% | — |
| RecordedDate | str | — | 239 distinct; values omitted | 0 | — | — | — | — |
| ResponseId | str | — | 407 distinct; values omitted | 0 | — | — | — | — |
| RecipientLastName | float64 | — | 0 distinct; values omitted | 407 | — | — | — | — |
| RecipientFirstName | float64 | — | 0 distinct; values omitted | 407 | — | — | — | — |
| RecipientEmail | float64 | — | 0 distinct; values omitted | 407 | — | — | — | — |
| ExternalReference | float64 | — | 0 distinct; values omitted | 407 | — | — | — | — |
| LocationLatitude | float64 | — | 386 distinct; values omitted | 0 | — | — | — | — |
| LocationLongitude | float64 | — | 386 distinct; values omitted | 0 | — | — | — | — |
| DistributionChannel | str | — | anonymous | 0 | — | — | — | — |
| UserLanguage | str | — | EN | 0 | — | — | — | — |
| Q_RecaptchaScore | float64 | score | 0.3, 0.7, 0.9 | 2 | 0.3 to 0.9 | -11.044 | 0.00% / 0.00%† | — |
| Meta_Browser | str | — | 9 distinct | 0 | — | — | — | — |
| Meta_Version | str | — | 52 distinct | 0 | — | — | — | — |
| Meta_Operating.System | str | — | 28 distinct | 0 | — | — | — | — |
| Meta_Resolution | str | — | 56 distinct | 0 | — | — | — | — |
| GenderQ | float64 | — | 1, 2, 3 | 6 | 1 to 3 | -0.151 | 43.89% / 0.50% | — |
| Race | float64 | — | 1, 4, 7, 8, 9 | 6 | 1 to 9 | -10.379 | 0.50% / 0.75% | — |
| Race_10_TEXT | float64 | — | — | 407 | — | — | — | — |
| Ethnicity | float64 | — | 1, 2 | 6 | 1 to 2 | -14.106 | 0.50% / 99.50% | — |
| Age | float64 | years, self-report | — | 6 | 18 to 81 | 0.789 | 0.25% / 0.25% | — |
| Demographics_Time_First.Click | float64 | seconds | — | 6 | 0 to 121.059 | 9.856 | 0.50% / 0.25% | — |
| Demographics_Time_Last.Click | float64 | seconds | — | 6 | 0 to 328.199 | 10.614 | 0.50% / 0.25% | — |
| Demographics_Time_Page.Submit | float64 | seconds | — | 6 | 4.669 to 328.909 | 10.370 | 0.25% / 0.25% | — |
| Demographics_Time_Click.Count | float64 | clicks | 0, 2, 4, 5, 6, 7, 8, 9, 11, 12, 15, 78 | 6 | 0 to 78 | 16.445 | 0.50% / 0.25% | — |
| CBC_Time_First.Click | float64 | seconds | branch field | — | — | — | — | — |
| CBC_Time_Last.Click | float64 | seconds | branch field | — | — | — | — | — |
| CBC_Time_Page.Submit | float64 | seconds | branch field | — | — | — | — | — |
| CBC_Time_Click.Count | float64 | clicks | branch field | — | — | — | — | — |
| MCC_Time_First.Click | float64 | seconds | branch field | — | — | — | — | — |
| MCC_Time_Last.Click | float64 | seconds | branch field | — | — | — | — | — |
| MCC_Time_Page.Submit | float64 | seconds | branch field | — | — | — | — | — |
| MCC_Time_Click.Count | float64 | clicks | branch field | — | — | — | — | — |
| CBST_Time_First.Click | float64 | seconds | branch field | — | — | — | — | — |
| CBST_Time_Last.Click | float64 | seconds | branch field | — | — | — | — | — |
| CBST_Time_Page.Submit | float64 | seconds | branch field | — | — | — | — | — |
| CBST_Time_Click.Count | float64 | clicks | branch field | — | — | — | — | — |
| MCST_Time_First.Click | float64 | seconds | branch field | — | — | — | — | — |
| MCST_Time_Last.Click | float64 | seconds | branch field | — | — | — | — | — |
| MCST_Time_Page.Submit | float64 | seconds | branch field | — | — | — | — | — |
| MCST_Time_Click.Count | float64 | clicks | branch field | — | — | — | — | — |
| M_Writing | str | — | branch field | — | — | — | — | — |
| M_Writing_Time_First.Click | float64 | seconds | branch field | — | — | — | — | — |
| M_Writing_Time_Last.Click | float64 | seconds | branch field | — | — | — | — | — |
| M_Writing_Time_Page.Submit | float64 | seconds | branch field | — | — | — | — | — |
| M_Writing_Time_Click.Count | float64 | clicks | branch field | — | — | — | — | — |
| M_IG_1 | float64 | — | branch field | — | — | — | — | — |
| M_IG_2 | float64 | — | branch field | — | — | — | — | — |
| M_IG_3 | float64 | — | branch field | — | — | — | — | — |
| M_IG_4 | float64 | — | branch field | — | — | — | — | — |
| M_IG_5 | float64 | — | branch field | — | — | — | — | — |
| M_IG_6 | float64 | — | branch field | — | — | — | — | — |
| M_IG_7 | float64 | — | branch field | — | — | — | — | — |
| M_IG_8 | float64 | — | branch field | — | — | — | — | — |
| M_IG_9 | float64 | — | branch field | — | — | — | — | — |
| M_IG_10 | float64 | — | branch field | — | — | — | — | — |
| M_IG_11 | float64 | — | branch field | — | — | — | — | — |
| M_IG_12 | float64 | — | branch field | — | — | — | — | — |
| M_IG_13 | float64 | — | branch field | — | — | — | — | — |
| M_IG_14 | float64 | — | branch field | — | — | — | — | — |
| M_IG_15 | float64 | — | branch field | — | — | — | — | — |
| M_IG_16 | float64 | — | branch field | — | — | — | — | — |
| M_IG_Time_First.Click | float64 | seconds | branch field | — | — | — | — | — |
| M_IG_Time_Last.Click | float64 | seconds | branch field | — | — | — | — | — |
| M_IG_Time_Page.Submit | float64 | seconds | branch field | — | — | — | — | — |
| M_IG_Time_Click.Count | float64 | clicks | branch field | — | — | — | — | — |
| M_NegEmot_1 | float64 | — | branch field | — | — | — | — | — |
| M_NegEmot_2 | float64 | — | branch field | — | — | — | — | — |
| M_NegEmot_3 | float64 | — | branch field | — | — | — | — | — |
| M_NegEmot_4 | float64 | — | branch field | — | — | — | — | — |
| M_NegEmot_5 | float64 | — | branch field | — | — | — | — | — |
| M_NegEmot_6 | float64 | — | branch field | — | — | — | — | — |
| M_NegEmot_7 | float64 | — | branch field | — | — | — | — | — |
| M_NegEmot_8 | float64 | — | branch field | — | — | — | — | — |
| M_NegEmot_9 | float64 | — | branch field | — | — | — | — | — |
| M_NegEmot_10 | float64 | — | branch field | — | — | — | — | — |
| M_NegEmot_Time_First.Click | float64 | seconds | branch field | — | — | — | — | — |
| M_NegEmot_Time_Last.Click | float64 | seconds | branch field | — | — | — | — | — |
| M_NegEmot_Time_Page.Submit | float64 | seconds | branch field | — | — | — | — | — |
| M_NegEmot_Time_Click.Count | float64 | clicks | branch field | — | — | — | — | — |
| M_GPE_1 | float64 | — | branch field | — | — | — | — | — |
| M_GPE_2 | float64 | — | branch field | — | — | — | — | — |
| M_GPE_3 | float64 | — | branch field | — | — | — | — | — |
| M_GPE_4 | float64 | — | branch field | — | — | — | — | — |
| M_GPE_5 | float64 | — | branch field | — | — | — | — | — |
| M_GPE_6 | float64 | — | branch field | — | — | — | — | — |
| M_GPE_7 | float64 | — | branch field | — | — | — | — | — |
| M_GPE_8 | float64 | — | branch field | — | — | — | — | — |
| M_GPE_Time_First.Click | float64 | seconds | branch field | — | — | — | — | — |
| M_GPE_Time_Last.Click | float64 | seconds | branch field | — | — | — | — | — |
| M_GPE_Time_Page.Submit | float64 | seconds | branch field | — | — | — | — | — |
| M_GPE_Time_Click.Count | float64 | clicks | branch field | — | — | — | — | — |
| M_BelongBECUT_1 | float64 | — | branch field | — | — | — | — | — |
| M_BelongBECUT_2 | float64 | — | branch field | — | — | — | — | — |
| M_BelongBECUT_3 | float64 | — | branch field | — | — | — | — | — |
| M_BelongBECUT_4 | float64 | — | branch field | — | — | — | — | — |
| M_BelongBECUT_5 | float64 | — | branch field | — | — | — | — | — |
| M_BelongBECUT_6 | float64 | — | branch field | — | — | — | — | — |
| M_BelongBECUT_7 | float64 | — | branch field | — | — | — | — | — |
| M_BelongBECUT_8 | float64 | — | branch field | — | — | — | — | — |
| M_BelongBECUT_9 | float64 | — | branch field | — | — | — | — | — |
| M_BelongBECUT_10 | float64 | — | branch field | — | — | — | — | — |
| M_BelongBECUT_11 | float64 | — | branch field | — | — | — | — | — |
| M_BelongBECUT_12 | float64 | — | branch field | — | — | — | — | — |
| M_BelongBECUT_13 | float64 | — | branch field | — | — | — | — | — |
| M_BelongBecut_Time_First.Click | float64 | seconds | branch field | — | — | — | — | — |
| M_BelongBecut_Time_Last.Click | float64 | seconds | branch field | — | — | — | — | — |
| M_BelongBecut_Time_Page.Submit | float64 | seconds | branch field | — | — | — | — | — |
| M_BelongBecut_Time_Click.Count | float64 | clicks | branch field | — | — | — | — | — |
| M_PRS_1 | float64 | — | branch field | — | — | — | — | — |
| M_PRS_2 | float64 | — | branch field | — | — | — | — | — |
| M_PRS_3 | float64 | — | branch field | — | — | — | — | — |
| M_PRS_4 | float64 | — | branch field | — | — | — | — | — |
| M_PRS_Time_First.Click | float64 | seconds | branch field | — | — | — | — | — |
| M_PRS_Time_Last.Click | float64 | seconds | branch field | — | — | — | — | — |
| M_PRS_Time_Page.Submit | float64 | seconds | branch field | — | — | — | — | — |
| M_PRS_Time_Click.Count | float64 | clicks | branch field | — | — | — | — | — |
| F_Writing | str | — | branch field | — | — | — | — | — |
| F_Writing_Time_First.Click | float64 | seconds | branch field | — | — | — | — | — |
| F_Writing_Time_Last.Click | float64 | seconds | branch field | — | — | — | — | — |
| F_Writing_Time_Page.Submit | float64 | seconds | branch field | — | — | — | — | — |
| F_Writing_Time_Click.Count | float64 | clicks | branch field | — | — | — | — | — |
| F_IG_1 | float64 | — | branch field | — | — | — | — | — |
| F_IG_2 | float64 | — | branch field | — | — | — | — | — |
| F_IG_3 | float64 | — | branch field | — | — | — | — | — |
| F_IG_4 | float64 | — | branch field | — | — | — | — | — |
| F_IG_5 | float64 | — | branch field | — | — | — | — | — |
| F_IG_6 | float64 | — | branch field | — | — | — | — | — |
| F_IG_7 | float64 | — | branch field | — | — | — | — | — |
| F_IG_8 | float64 | — | branch field | — | — | — | — | — |
| F_IG_9 | float64 | — | branch field | — | — | — | — | — |
| F_IG_10 | float64 | — | branch field | — | — | — | — | — |
| F_IG_11 | float64 | — | branch field | — | — | — | — | — |
| F_IG_12 | float64 | — | branch field | — | — | — | — | — |
| F_IG_13 | float64 | — | branch field | — | — | — | — | — |
| F_IG_14 | float64 | — | branch field | — | — | — | — | — |
| F_IG_15 | float64 | — | branch field | — | — | — | — | — |
| F_IG_16 | float64 | — | branch field | — | — | — | — | — |
| F_IG_Time_First.Click | float64 | seconds | branch field | — | — | — | — | — |
| F_IG_Time_Last.Click | float64 | seconds | branch field | — | — | — | — | — |
| F_IG_Time_Page.Submit | float64 | seconds | branch field | — | — | — | — | — |
| F_IG_Time_Click.Count | float64 | clicks | branch field | — | — | — | — | — |
| F_NegEmot_1 | float64 | — | branch field | — | — | — | — | — |
| F_NegEmot_2 | float64 | — | branch field | — | — | — | — | — |
| F_NegEmot_3 | float64 | — | branch field | — | — | — | — | — |
| F_NegEmot_4 | float64 | — | branch field | — | — | — | — | — |
| F_NegEmot_5 | float64 | — | branch field | — | — | — | — | — |
| F_NegEmot_6 | float64 | — | branch field | — | — | — | — | — |
| F_NegEmot_7 | float64 | — | branch field | — | — | — | — | — |
| F_NegEmot_8 | float64 | — | branch field | — | — | — | — | — |
| F_NegEmot_9 | float64 | — | branch field | — | — | — | — | — |
| F_NegEmot_10 | float64 | — | branch field | — | — | — | — | — |
| F_NegEmot_Time_First.Click | float64 | seconds | branch field | — | — | — | — | — |
| F_NegEmot_Time_Last.Click | float64 | seconds | branch field | — | — | — | — | — |
| F_NegEmot_Time_Page.Submit | float64 | seconds | branch field | — | — | — | — | — |
| F_NegEmot_Time_Click.Count | float64 | clicks | branch field | — | — | — | — | — |
| F_GPE_1 | float64 | — | branch field | — | — | — | — | — |
| F_GPE_2 | float64 | — | branch field | — | — | — | — | — |
| F_GPE_3 | float64 | — | branch field | — | — | — | — | — |
| F_GPE_4 | float64 | — | branch field | — | — | — | — | — |
| F_GPE_5 | float64 | — | branch field | — | — | — | — | — |
| F_GPE_6 | float64 | — | branch field | — | — | — | — | — |
| F_GPE_7 | float64 | — | branch field | — | — | — | — | — |
| F_GPE_8 | float64 | — | branch field | — | — | — | — | — |
| F_GPE_Time_First.Click | float64 | seconds | branch field | — | — | — | — | — |
| F_GPE_Time_Last.Click | float64 | seconds | branch field | — | — | — | — | — |
| F_GPE_Time_Page.Submit | float64 | seconds | branch field | — | — | — | — | — |
| F_GPE_Time_Click.Count | float64 | clicks | branch field | — | — | — | — | — |
| F_BelongBECUT_1 | float64 | — | branch field | — | — | — | — | — |
| F_BelongBECUT_2 | float64 | — | branch field | — | — | — | — | — |
| F_BelongBECUT_3 | float64 | — | branch field | — | — | — | — | — |
| F_BelongBECUT_4 | float64 | — | branch field | — | — | — | — | — |
| F_BelongBECUT_5 | float64 | — | branch field | — | — | — | — | — |
| F_BelongBECUT_6 | float64 | — | branch field | — | — | — | — | — |
| F_BelongBECUT_7 | float64 | — | branch field | — | — | — | — | — |
| F_BelongBECUT_8 | float64 | — | branch field | — | — | — | — | — |
| F_BelongBECUT_9 | float64 | — | branch field | — | — | — | — | — |
| F_BelongBECUT_10 | float64 | — | branch field | — | — | — | — | — |
| F_BelongBECUT_11 | float64 | — | branch field | — | — | — | — | — |
| F_BelongBECUT_12 | float64 | — | branch field | — | — | — | — | — |
| F_BelongBECUT_13 | float64 | — | branch field | — | — | — | — | — |
| F_BelongBECUT_Time_First.Click | float64 | seconds | branch field | — | — | — | — | — |
| F_BelongBECUT_Time_Last.Click | float64 | seconds | branch field | — | — | — | — | — |
| F_BelongBECUT_Time_Page.Submit | float64 | seconds | branch field | — | — | — | — | — |
| F_BelongBECUT_Time_Click.Count | float64 | clicks | branch field | — | — | — | — | — |
| F_PRS_1 | float64 | — | branch field | — | — | — | — | — |
| F_PRS_2 | float64 | — | branch field | — | — | — | — | — |
| F_PRS_3 | float64 | — | branch field | — | — | — | — | — |
| F_PRS_4 | float64 | — | branch field | — | — | — | — | — |
| F_PRS_Time_First.Click | float64 | seconds | branch field | — | — | — | — | — |
| F_PRS_Time_Last.Click | float64 | seconds | branch field | — | — | — | — | — |
| F_PRS_Time_Page.Submit | float64 | seconds | branch field | — | — | — | — | — |
| F_PRS_Time_Click.Count | float64 | clicks | branch field | — | — | — | — | — |
| C_MC_1 | float64 | — | branch field | — | — | — | — | — |
| C_MC_2 | float64 | — | branch field | — | — | — | — | — |
| C_MC_3_1 | float64 | — | branch field | — | — | — | — | — |
| C_MC_3_2 | float64 | — | branch field | — | — | — | — | — |
| C_MC_3_3 | float64 | — | branch field | — | — | — | — | — |
| C_MC_3_4 | float64 | — | branch field | — | — | — | — | — |
| C_MC_4 | float64 | — | branch field | — | — | — | — | — |
| C_MC_5 | float64 | — | branch field | — | — | — | — | — |
| C_MC_Time_First.Click | float64 | seconds | branch field | — | — | — | — | — |
| C_MC_Time_Last.Click | float64 | seconds | branch field | — | — | — | — | — |
| C_MC_Time_Page.Submit | float64 | seconds | branch field | — | — | — | — | — |
| C_MC_Time_Click.Count | float64 | clicks | branch field | — | — | — | — | — |
| ST_MC_1 | float64 | — | branch field | — | — | — | — | — |
| ST_MC_2 | float64 | — | branch field | — | — | — | — | — |
| ST_MC_3_1 | float64 | — | branch field | — | — | — | — | — |
| ST_MC_3_2 | float64 | — | branch field | — | — | — | — | — |
| ST_MC_3_3 | float64 | — | branch field | — | — | — | — | — |
| ST_MC_3_4 | float64 | — | branch field | — | — | — | — | — |
| ST_MC_4 | float64 | — | branch field | — | — | — | — | — |
| ST_MC_5 | float64 | — | branch field | — | — | — | — | — |
| ST_MC_Time_First.Click | float64 | seconds | branch field | — | — | — | — | — |
| ST_MC_Time_Last.Click | float64 | seconds | branch field | — | — | — | — | — |
| ST_MC_Time_Page.Submit | float64 | seconds | branch field | — | — | — | — | — |
| ST_MC_Time_Click.Count | float64 | clicks | branch field | — | — | — | — | — |
| NTB_1 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | 0.393 | 7.98% / 2.99% | — |
| NTB_2 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | -0.840 | 3.74% / 8.73% | — |
| NTB_3 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | 0.171 | 6.48% / 4.49% | — |
| NTB_4 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | -1.172 | 1.50% / 14.71% | — |
| NTB_5 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | -1.051 | 1.25% / 6.98% | — |
| NTB_6 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | 0.371 | 11.47% / 3.24% | — |
| NTB_7 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | 0.414 | 11.72% / 3.24% | — |
| NTB_8 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | 0.004 | 6.48% / 3.49% | — |
| NTB_9 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | -0.005 | 5.99% / 2.74% | — |
| NTB_10 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | 0.020 | 7.98% / 4.49% | — |
| NTB_Time_First.Click | float64 | seconds | — | 6 | 0 to 293.071 | 13.134 | 1.00% / 0.25% | — |
| NTB_Time_Last.Click | float64 | seconds | — | 6 | 0 to 342.712 | 4.710 | 1.00% / 0.25% | — |
| NTB_Time_Page.Submit | float64 | seconds | — | 6 | 3.933 to 344.481 | 4.629 | 0.25% / 0.25% | — |
| NTB_Time_Click.Count | float64 | clicks | — | 6 | 0 to 40 | 1.827 | 1.00% / 0.25% | — |
| LEI_1 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | 0.835 | 19.45% / 2.24% | — |
| LEI_2 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | 0.190 | 14.21% / 2.74% | — |
| LEI_3 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | 0.639 | 20.70% / 1.75% | — |
| LEI_4 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | 0.597 | 19.20% / 4.24% | — |
| LEI_5 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | 0.129 | 10.47% / 3.24% | — |
| LEI_6 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | -0.006 | 10.22% / 2.74% | — |
| LEI_7 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | 0.122 | 15.46% / 1.75% | — |
| LEI_8 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | 0.768 | 16.96% / 4.24% | — |
| LEI_Time_First.Click | float64 | seconds | — | 6 | 0 to 980.08 | 16.761 | 1.00% / 0.25% | — |
| LEI_Time_Last.Click | float64 | seconds | — | 6 | 0 to 995.77 | 12.151 | 1.00% / 0.25% | — |
| LEI_Time_Page.Submit | float64 | seconds | — | 6 | 3.107 to 997.005 | 12.128 | 0.25% / 0.25% | — |
| LEI_Time_Click.Count | float64 | clicks | — | 6 | 0 to 51 | 4.011 | 1.00% / 0.25% | — |
| DZSB_1 | float64 | — | 1, 2, 3, 4, 5 | 6 | 1 to 5 | 0.686 | 25.19% / 2.74% | — |
| DZSB_2 | float64 | — | 1, 2, 3, 4, 5 | 6 | 1 to 5 | 0.592 | 25.94% / 2.74% | — |
| DZSB_3 | float64 | — | 1, 2, 3, 4, 5 | 6 | 1 to 5 | 0.602 | 25.69% / 3.49% | — |
| DZSB_4 | float64 | — | 1, 2, 3, 4, 5 | 6 | 1 to 5 | 0.443 | 21.45% / 3.99% | — |
| DZSB_5 | float64 | — | 1, 2, 3, 4, 5 | 6 | 1 to 5 | -0.717 | 1.75% / 30.92% | — |
| DZSB_6 | float64 | — | 1, 2, 3, 4, 5 | 6 | 1 to 5 | -0.671 | 2.24% / 26.93% | — |
| DZSB_7 | float64 | — | 1, 2, 3, 4, 5 | 6 | 1 to 5 | -0.649 | 1.50% / 28.43% | — |
| DZSB_8 | float64 | — | 1, 2, 3, 4, 5 | 6 | 1 to 5 | -0.371 | 4.99% / 19.20% | — |
| DZSB_Time_First.Click | float64 | seconds | — | 6 | 0 to 123.911 | 4.662 | 0.75% / 0.25% | — |
| DZSB_Time_Last.Click | float64 | seconds | — | 6 | 0 to 655.518 | 6.965 | 0.75% / 0.25% | — |
| DZSB_Time_Page.Submit | float64 | seconds | — | 6 | 3.082 to 656.28 | 6.961 | 0.25% / 0.25% | — |
| DZSB_Time_Click.Count | float64 | clicks | — | 6 | 0 to 97 | 9.113 | 0.75% / 0.25% | — |
| SES_1 | float64 | — | 1, 2, 3, 4, 5, 6, 7, 8, 9 | 6 | 1 to 9 | -0.286 | 1.50% / 0.50% | — |
| Education | float64 | — | 1, 2, 3, 4, 5, 6, 7, 8, 9 | 6 | 1 to 9 | -0.065 | 0.50% / 3.99% | — |
| PI_1 | float64 | — | 1, 2, 3 | 6 | 1 to 3 | 0.575 | 49.88% / 20.20% | — |
| PI_2 | float64 | — | 1, 2, 3 | 6 | 1 to 3 | -0.036 | 26.18% / 28.43% | — |
| Language | float64 | — | 1, 2 | 6 | 1 to 2 | 11.474 | 99.25% / 0.75% | — |
| Born | int64 | — | — | 0 | 1 to 57 | -0.770 | 1.47% / 0.25% | — |
| Demo_2_Time_First.Click | float64 | seconds | — | 6 | 0.139 to 115.581 | 5.537 | 0.25% / 0.25% | — |
| Demo_2_Time_Last.Click | float64 | seconds | — | 6 | 5.743 to 476.243 | 9.703 | 0.25% / 0.25% | — |
| Demo_2_Time_Page.Submit | float64 | seconds | — | 6 | 10.879 to 478.5 | 7.864 | 0.25% / 0.25% | — |
| Demo_2_Time_Click.Count | float64 | clicks | — | 6 | 2 to 55 | 4.138 | 0.25% / 0.25% | — |
| Confusion | str | — | 65 distinct | 75 | — | — | — | — |
| Comments | str | — | 119 distinct | 85 | — | — | — | — |
| Fairness | float64 | — | 2, 3, 4, 5, 6, 7 | 6 | 2 to 7 | -1.610 | 0.50% / 45.14% | — |
| IP_block | int64 | — | 0, 1, 2 | 0 | 0 to 2 | 8.328 | 98.03% / 0.49% | — |
| IP_country | str | — | 3 distinct | 0 | — | — | — | — |
| Unknown_Country | float64 | — | — | 407 | — | — | — | — |
| Gender | float64 | — | 1, 2, 3 | 6 | 1 to 3 | -0.151 | 43.89% / 0.50% | — |
| Condition | float64 | — | — | 407 | — | — | — | — |
| Diversity | float64 | — | -0.5, 0.5 | 6 | -0.5 to 0.5 | 0.075 | 51.87% / 48.13% | — |
| StatusThreat | float64 | — | -0.5, 0.5 | 6 | -0.5 to 0.5 | 0.015 | 50.37% / 49.63% | — |
| Diversity.f | str | — | 2 distinct | 6 | — | — | — | — |
| StatusThreat.f | str | — | 2 distinct | 6 | — | — | — | — |
| Check_Recaptcha | float64 | — | 0, 1 | 2 | 0 to 1 | 11.532 | 99.26% / 0.74% | — |
| Check_VPN | float64 | — | 0, 1 | 2 | 0 to 1 | 8.062 | 98.52% / 1.48% | — |
| Check_Location | int64 | — | 0, 1 | 0 | 0 to 1 | 11.561 | 99.26% / 0.74% | — |
| AgeBorn | int64 | — | — | 0 | 1962 to 2018 | 0.770 | 0.25% / 1.47% | — |
| AgeBornDiff | float64 | — | — | 6 | 1906 to 1955 | -12.238 | 0.25% / 0.25% | — |
| Check_AgeConsistency | float64 | — | 0 | 6 | 0 to 0 | — | 100.00% / 100.00% | — |
| Check_STComp | int64 | — | 0, 1 | 0 | 0 to 1 | 5.128 | 96.56% / 3.44% | — |
| Check_Gender | int64 | — | 0, 1 | 0 | 0 to 1 | 14.212 | 99.51% / 0.49% | — |
| Check_Race | int64 | — | 0, 1 | 0 | 0 to 1 | 6.946 | 98.03% / 1.97% | — |
| Master_Outlier | float64 | — | 0, 1 | 4 | 0 to 1 | 3.559 | 93.55% / 6.45% | — |
| Statement_ReadTime | float64 | — | — | 6 | 0.937 to 1259.952 | 6.074 | 0.25% / 0.25% | — |
| Writing_Time | float64 | — | — | 6 | 4.016 to 915.44 | 2.002 | 0.25% / 0.25% | — |
| IG_1 | float64 | — | 1, 2, 3, 4, 5 | 6 | 1 to 5 | -0.590 | 0.50% / 26.68% | — |
| IG_2 | float64 | — | 1, 2, 3, 4, 5 | 6 | 1 to 5 | -0.675 | 2.99% / 23.19% | — |
| IG_3 | float64 | — | 1, 2, 3, 4, 5 | 6 | 1 to 5 | 0.101 | 15.46% / 8.23% | — |
| IG_4 | float64 | — | 1, 2, 3, 4, 5 | 6 | 1 to 5 | -1.078 | 0.75% / 42.39% | — |
| IG_5 | float64 | — | 1, 2, 3, 4, 5 | 6 | 1 to 5 | -0.858 | 4.74% / 22.44% | — |
| IG_6 | float64 | — | 1, 2, 3, 4, 5 | 6 | 1 to 5 | -1.219 | 1.50% / 38.90% | — |
| IG_7 | float64 | — | 1, 2, 3, 4, 5 | 6 | 1 to 5 | -1.432 | 1.75% / 47.88% | — |
| IG_8 | float64 | — | 1, 2, 3, 4, 5 | 6 | 1 to 5 | 0.063 | 12.47% / 8.23% | — |
| IG_9 | float64 | — | 1, 2, 3, 4, 5 | 6 | 1 to 5 | -0.871 | 0.75% / 32.67% | — |
| IG_10 | float64 | — | 1, 2, 3, 4, 5 | 6 | 1 to 5 | -1.481 | 1.75% / 46.38% | — |
| IG_11 | float64 | — | 1, 2, 3, 4, 5 | 6 | 1 to 5 | 0.877 | 39.40% / 2.00% | — |
| IG_12 | float64 | — | 1, 2, 3, 4, 5 | 6 | 1 to 5 | 0.007 | 12.97% / 9.98% | — |
| IG_13 | float64 | — | 1, 2, 3, 4, 5 | 6 | 1 to 5 | -0.869 | 1.25% / 30.17% | — |
| IG_14 | float64 | — | 1, 2, 3, 4, 5 | 6 | 1 to 5 | -0.401 | 2.24% / 16.96% | — |
| IG_15 | float64 | — | 1, 2, 3, 4, 5 | 6 | 1 to 5 | 0.789 | 32.67% / 2.24% | — |
| IG_16 | float64 | — | 1, 2, 3, 4, 5 | 6 | 1 to 5 | -0.907 | 3.99% / 27.18% | — |
| NegEmot_1 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | 0.712 | 22.19% / 0.75% | — |
| NegEmot_2 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | 0.314 | 20.45% / 0.75% | — |
| NegEmot_3 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | 0.269 | 18.45% / 0.75% | — |
| NegEmot_4 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | 1.014 | 18.45% / 0.50% | — |
| NegEmot_5 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | 0.709 | 11.97% / 1.00% | — |
| NegEmot_6 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | -1.140 | 0.50% / 20.45% | — |
| NegEmot_7 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | -0.501 | 0.25% / 11.47% | — |
| NegEmot_8 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | -1.435 | 0.50% / 24.19% | — |
| NegEmot_9 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | 1.088 | 31.17% / 0.75% | — |
| NegEmot_10 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | 1.140 | 35.41% / 0.25% | — |
| GPE_1 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | -1.632 | 0.25% / 32.67% | — |
| GPE_2 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | -1.487 | 0.25% / 32.42% | — |
| GPE_3 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | -1.681 | 0.50% / 32.17% | — |
| GPE_4 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | -1.618 | 0.50% / 32.67% | — |
| GPE_5 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | -1.036 | 0.50% / 23.69% | — |
| GPE_6 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | -1.154 | 0.25% / 25.94% | — |
| GPE_7 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | -0.745 | 0.75% / 19.45% | — |
| GPE_8 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | -1.401 | 0.25% / 27.68% | — |
| Belong_1 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | -1.294 | 0.75% / 21.20% | — |
| Belong_2 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | -1.295 | 1.00% / 21.45% | — |
| Belong_3 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | -1.073 | 1.00% / 21.95% | — |
| Belong_4 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | -1.204 | 1.25% / 15.21% | — |
| BECUT_1 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | 0.791 | 20.95% / 3.49% | — |
| BECUT_2 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | 1.491 | 21.45% / 1.00% | — |
| BECUT_3 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | 0.751 | 21.70% / 2.24% | — |
| BECUT_4 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | 1.265 | 30.67% / 2.99% | — |
| BECUT_5 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | 1.436 | 29.18% / 1.00% | — |
| BECUT_6 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | 1.251 | 23.44% / 1.25% | — |
| Concerns_1 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | 1.006 | 23.94% / 3.49% | — |
| Concerns_2 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | 0.487 | 18.20% / 4.99% | — |
| Concerns_3 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | 0.806 | 26.43% / 2.49% | — |
| PRS_1 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | -0.635 | 0.75% / 3.99% | — |
| PRS_2 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | -0.209 | 1.25% / 3.99% | — |
| PRS_3 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | -0.804 | 1.25% / 5.74% | — |
| PRS_4 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | -0.774 | 1.00% / 12.97% | — |
| GD_Valued | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | -0.890 | 13.72% / 43.14% | — |
| GD_Acknowledged | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | -0.330 | 18.95% / 25.44% | — |
| Whites_Valued | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | -1.373 | 3.74% / 52.12% | — |
| MC_3_2 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | -1.962 | 1.75% / 60.35% | — |
| MC_3_3 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | -1.768 | 1.75% / 60.10% | — |
| MC_3_4 | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | -1.911 | 1.75% / 59.85% | — |
| Minorities_Valued | float64 | — | — | 6 | 1 to 7 | -1.885 | 1.75% / 59.35% | — |
| Whites_Included | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | -0.258 | 12.47% / 23.19% | — |
| CG | float64 | — | — | 6 | 1 to 5 | -0.783 | 0.25% / 6.23% | — |
| SI | float64 | — | — | 6 | 1 to 5 | 0.082 | 0.25% / 0.25% | — |
| NegEmot | float64 | — | — | 6 | 1 to 6.2 | 0.354 | 6.23% / 0.25% | — |
| GPE | float64 | — | — | 6 | 1 to 7 | -1.204 | 0.25% / 13.97% | — |
| GPE_r | float64 | — | — | 6 | 1 to 7 | 1.204 | 13.97% / 0.25% | — |
| Belong | float64 | — | — | 6 | 1 to 7 | -1.137 | 0.25% / 11.72% | — |
| Belong_r | float64 | — | — | 6 | 1 to 7 | 1.137 | 11.72% / 0.25% | — |
| BECUT | float64 | — | — | 6 | 1 to 7 | 1.021 | 8.48% / 0.25% | — |
| PRS | float64 | — | — | 6 | 1 to 7 | -0.612 | 0.50% / 2.99% | — |
| NTB | float64 | — | — | 6 | 1 to 6.6 | -0.101 | 0.25% / 0.50% | — |
| LEI | float64 | — | — | 6 | 1 to 7 | 0.229 | 3.49% / 0.25% | — |
| DZSB | float64 | — | — | 6 | 1 to 5 | 0.559 | 17.21% / 1.75% | — |
| DNZSB | float64 | — | — | 6 | 1 to 5 | -0.505 | 1.00% / 15.96% | — |
| Conservatism | float64 | — | 1, 2, 3, 4, 5, 6, 7 | 6 | 1 to 7 | 0.227 | 20.20% / 6.23% | — |
| ZCG | float64 | — | — | 6 | -4.815032 to 1.51959 | -0.783 | 0.25% / 6.23% | — |
| ZSI | float64 | — | — | 6 | -2.732788 to 3.124006 | 0.082 | 0.25% / 0.25% | — |
| ZNegEmot | float64 | — | — | 6 | -1.353686 to 3.846314 | 0.354 | 6.23% / 0.25% | — |
| ZGPE | float64 | — | — | 6 | -5.77405 to 0.2259503 | -1.204 | 0.25% / 13.97% | — |
| ZGPE_r | float64 | — | — | 6 | -1.429678 to 4.570322 | 1.204 | 13.97% / 0.25% | — |
| ZBelong | float64 | — | — | 6 | -3.965283 to 2.034717 | -1.137 | 0.25% / 11.72% | — |
| ZBelong_r | float64 | — | — | 6 | -1.200092 to 4.799908 | 1.137 | 11.72% / 0.25% | — |
| ZBECUT | float64 | — | — | 6 | -1.18697 to 4.81303 | 1.021 | 8.48% / 0.25% | — |
| ZPRS | float64 | — | — | 6 | -4.107662 to 1.892338 | -0.612 | 0.50% / 2.99% | — |
| ZNTB | float64 | — | — | 6 | -3.17472 to 2.42528 | -0.101 | 0.25% / 0.50% | — |
| ZLEI | float64 | — | — | 6 | -1.70256 to 4.29744 | 0.229 | 3.49% / 0.25% | — |
| ZDZSB | float64 | — | — | 6 | -1.362227 to 2.637773 | 0.559 | 17.21% / 1.75% | — |
| ZDNZSB | float64 | — | — | 6 | -3.173829 to 0.8261708 | -0.505 | 1.00% / 15.96% | — |
| ZConservatism | float64 | — | -0.8255225, 0.1744775, 1.174477, 2.174477, 3.174477, 4.174477, 5.174477 | 6 | -0.8255225 to 5.174477 | 0.227 | 20.20% / 6.23% | — |
| ZGD_Valued | float64 | — | -1.32174, -0.3217402, 0.6782598, 1.67826, 2.67826, 3.67826, 4.67826 | 6 | -1.32174 to 4.67826 | -0.890 | 13.72% / 43.14% | — |
| ZGD_Acknowledged | float64 | — | -0.9214854, 0.07851459, 1.078515, 2.078515, 3.078515, 4.078515, 5.078515 | 6 | -0.9214854 to 5.078515 | -0.330 | 18.95% / 25.44% | — |
| ZWhites_Valued | float64 | — | -2.624316, -1.624316, -0.6243155, 0.3756845, 1.375684, 2.375684, 3.375684 | 6 | -2.624316 to 3.375684 | -1.373 | 3.74% / 52.12% | — |
| ZMinorities_Valued | float64 | — | — | 6 | -3.780801 to 2.219199 | -1.885 | 1.75% / 59.35% | — |
| ZWhites_Included | float64 | — | -1.237946, -0.237946, 0.762054, 1.762054, 2.762054, 3.762054, 4.762054 | 6 | -1.237946 to 4.762054 | -0.258 | 12.47% / 23.19% | — |

### Study 5

| Variable | Import type / source format | Units | Levels or distinct count | Missing | Range | Skew | Floor / ceiling | Source label |
| --- | --- | --- | --- | ---: | --- | ---: | --- | --- |
| V1 | str / A20 | — | 365 distinct; values omitted | 0 | — | — | — | ResponseID |
| V2 | str / A20 | — | 1 distinct; values omitted | 0 | — | — | — | ResponseSet |
| V3 | str / A2000 | — | 1 distinct; values omitted | 0 | — | — | — | Name |
| V4 | str / A2000 | — | 0 distinct; values omitted | 365 | — | — | — | ExternalDataReference |
| V5 | str / A2000 | — | 0 distinct; values omitted | 365 | — | — | — | Email |
| V6 | str / A2000 | — | 6 distinct; values omitted | 0 | — | — | — | IPAddress |
| V7 | str / A2000 | — | 1 distinct; values omitted | 0 | — | — | — | Status |
| V8 | datetime64[us] / DATETIME20 | — | 365 distinct; values omitted | 0 | — | — | — | StartDate |
| V9 | datetime64[us] / DATETIME20 | — | 365 distinct; values omitted | 0 | — | — | — | EndDate |
| V10 | float64 / F1.0 | — | 1 distinct; values omitted | 0 | — | — | — | Finished |
| Title | float64 / F8.0 | — | 1 | 0 | 1 to 1 | — | 100.00% / 100.00% | THIS IS WORKPLACE ENVIRONMENT STUDY 6*Experimenter Use Only |
| ID | float64 / F40.0 | — | 362 distinct; values omitted | 0 | — | — | — | Subject ID (obtained from Study Log sheet). |
| RA | str / A2000 | — | 13 distinct | 0 | — | — | — | Experimenter Initials. |
| RA_Code | float64 / F8.2 | — | 7 distinct; values omitted | 0 | — | — | — | RA Code |
| RA_Race | float64 / F8.2 | — | 1=White; 2=Black | 0 | 1 to 2 | 0.306 | 57.53% / 42.47% | RA Race |
| IC_State | float64 / F8.0 | — | 1 | 0 | 1 to 1 | — | 100.00% / 100.00% | The Ohio State University Consent to Participate in Research Study Title: Workplace Environment... |
| IC_Time_1 | float64 / F8.2 | seconds | — | 0 | 0 to 3593.548 | 1.996 | 66.58% / 0.27% | Timing-First Click |
| IC_Time_2 | float64 / F8.2 | seconds | — | 0 | 0 to 3597.892 | 2.100 | 66.58% / 0.27% | Timing-Last Click |
| IC_Time_3 | float64 / F8.2 | seconds | — | 0 | 7.313 to 3678.179 | 2.003 | 0.27% / 0.27% | Timing-Page Submit |
| IC_Time_4 | float64 / F8.2 | clicks | 0, 1, 2, 3, 4, 5, 6 | 0 | 0 to 6 | 2.225 | 66.58% / 0.27% | Timing-Click Count |
| Age | float64 / F40.0 | years, self-report | 18, 19, 20, 21, 22, 24, 28, 29, 32, 42, 51 | 0 | 18 to 51 | 8.426 | 53.70% / 0.27% | What is your age? |
| Race | float64 / F8.0 | — | 1=Black or African-American; 2=East Asian; 3=Latino or Latina; 4=Middle Eastern; 5=Native American or First Nation; 6=Native Hawaiian or Pacific Islander; 7=South Asian; 8=White or European American; 9=Multiracial; 10=Other | 0 | 4 to 9 | -7.862 | 1.37% / 0.82% | What is your race? |
| Race_TEXT | str / A2000 | — | — | 365 | — | — | — | What is your race?-TEXT |
| Intro_SM | float64 / F8.0 | — | 1 | 0 | 1 to 1 | — | 100.00% / 100.00% | In today’s study, you will read a statement describing the mission and values of an American real... |
| CB_State | float64 / F8.0 | — | branch field | — | — | — | — | CCG Properties Diversity Statement New U.S. Census Bureau data suggest that America will become... |
| CB_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| CB_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| CB_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| CB_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| MC_State | float64 / F8.0 | — | branch field | — | — | — | — | CCG Properties Diversity Statement New U.S. Census Bureau data suggest that America will become... |
| MC_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| MC_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| MC_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| MC_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| C_State | float64 / F8.0 | — | branch field | — | — | — | — | CCG Properties Mission Statement New U.S. Census Bureau data suggest that the rate of geographic... |
| C_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| C_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| C_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| C_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| AIM_State | float64 / F8.0 | — | branch field | — | — | — | — | CCG Properties Diversity Statement New U.S. Census Bureau data suggest that America will become... |
| AIM_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| AIM_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| AIM_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| AIM_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| M_Photo | float64 / F8.0 | — | branch field | — | — | — | — | Employee Photo: Jermaine Robinson |
| M_Materials | float64 / F8.0 | — | branch field | — | — | — | — | Imagine you have just been hired by CCG and it is your first day on the job. As soon as you arriv... |
| M_FR | str / A2000 | — | branch field | — | — | — | — | Now, we would like you to spend a few minutes writing about your expectations of working at CCG.... |
| M_FRT_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| M_FRT_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| M_FRT_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| M_FRT_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| M_IG_1 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | Next, we are gong to ask you a series of questions about what you think it would be like to work...-Have compass… |
| M_IG_2 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | Next, we are gong to ask you a series of questions about what you think it would be like to work...-Make a posit… |
| M_IG_3 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | Next, we are gong to ask you a series of questions about what you think it would be like to work...-Avoid the po… |
| M_IG_4 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | Next, we are gong to ask you a series of questions about what you think it would be like to work...-Be supportiv… |
| M_IG_5 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | Next, we are gong to ask you a series of questions about what you think it would be like to work...-Avoid neglec… |
| M_IG_6 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | Next, we are gong to ask you a series of questions about what you think it would be like to work...-Avoid being … |
| M_IG_7 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | Next, we are gong to ask you a series of questions about what you think it would be like to work...-Avoid doing … |
| M_IG_8 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | Next, we are gong to ask you a series of questions about what you think it would be like to work...-Avoid showin… |
| M_IG_9 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | Next, we are gong to ask you a series of questions about what you think it would be like to work...-Be construct… |
| M_IG_10 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | Next, we are gong to ask you a series of questions about what you think it would be like to work...-Avoid doing … |
| M_IG_11 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | Next, we are gong to ask you a series of questions about what you think it would be like to work...-Get Jermaine… |
| M_IG_12 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | Next, we are gong to ask you a series of questions about what you think it would be like to work...-Avoid being … |
| M_IG_13 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | Next, we are gong to ask you a series of questions about what you think it would be like to work...-Be aware of … |
| M_IG_14 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | Next, we are gong to ask you a series of questions about what you think it would be like to work...-Demonstrate … |
| M_IG_15 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | Next, we are gong to ask you a series of questions about what you think it would be like to work...-Convince Jer… |
| M_IG_16 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | Next, we are gong to ask you a series of questions about what you think it would be like to work...-Avoid coming… |
| M_OIG_1 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Have compassion for my mistakes and weakn… |
| M_OIG_2 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Make a positive difference in my life. |
| M_OIG_3 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Avoid the possibility of being wrong. |
| M_OIG_4 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Be supportive of me. |
| M_OIG_5 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Avoid neglecting his relationship with me… |
| M_OIG_6 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Avoid being selfish or self-centered. |
| M_OIG_7 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Avoid doing things that aren't helpful to… |
| M_OIG_8 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Avoid showing his weaknesses. |
| M_OIG_9 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Be constructive in his comments to me. |
| M_OIG_10 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Avoid doing anything that would be harmfu… |
| M_OIG_11 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Get me to do things his way. |
| M_OIG_12 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Avoid being blamed or criticized. |
| M_OIG_13 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Be aware of the impact his behavior might… |
| M_OIG_14 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Demonstrate his intelligence. |
| M_OIG_15 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Convince me that he is right. |
| M_OIG_16 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Avoid coming across as unintelligent or i… |
| M_IA_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| M_IA_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| M_IA_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| M_IA_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| M_IA_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| M_IA_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| M_IA_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| M_IA_8 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| M_IA_9 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| M_IA_10 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| M_IT_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please indicate your level of agreement about what you think it would b...-I could be … |
| M_IT_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please indicate your level of agreement about what you think it would b...-I could tru… |
| M_IT_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please indicate your level of agreement about what you think it would b...-I could cou… |
| M_IT_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please indicate your level of agreement about what you think it would b...-I could dep… |
| M_IT_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please indicate your level of agreement about what you think it would b...-I would res… |
| M_IT_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please indicate your level of agreement about what you think it would b...-I would adm… |
| M_GPE_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jermaine at CCG, please indicate the extent to...-I believe we… |
| M_GPE_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jermaine at CCG, please indicate the extent to...-I believe we… |
| M_GPE_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jermaine at CCG, please indicate the extent to...-I believe we… |
| M_GPE_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jermaine at CCG, please indicate the extent to...-I believe we… |
| M_GPE_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jermaine at CCG, please indicate the extent to...-I believe we… |
| M_GPE_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jermaine at CCG, please indicate the extent to...-I believe we… |
| M_GPE_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jermaine at CCG, please indicate the extent to...-I believe we… |
| M_GPE_8 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jermaine at CCG, please indicate the extent to...-I believe we… |
| M_WC_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jermaine at CCG, please indicate the extent to...-I think Jerm… |
| M_WC_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jermaine at CCG, please indicate the extent to...-I think Jerm… |
| M_WC_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jermaine at CCG, please indicate the extent to...-I think Jerm… |
| M_WC_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jermaine at CCG, please indicate the extent to...-I think Jerm… |
| M_WC_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jermaine at CCG, please indicate the extent to...-I think Jerm… |
| M_WC_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jermaine at CCG, please indicate the extent to...-I think Jerm… |
| M_WC_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jermaine at CCG, please indicate the extent to...-I think Jerm… |
| M_WC_8 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jermaine at CCG, please indicate the extent to...-I think Jerm… |
| M_ZSB_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-One person'… |
| M_ZSB_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-In order to… |
| M_ZSB_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-My successe… |
| M_ZSB_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-An accompli… |
| M_BECUT_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I think I w… |
| M_BECUT_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I think tha… |
| M_BECUT_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I think oth… |
| M_BECUT_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-Working at … |
| M_BECUT_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-CCG seems l… |
| M_BECUT_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-CCG would b… |
| M_BECUT_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I feel like… |
| M_BECUT_8 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I feel like… |
| M_BECUT_9 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I am readin… |
| M_PRS_1 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Job promoti… |
| M_PRS_2 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Power and i… |
| M_PRS_3 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Bonuses and… |
| M_PRS_4 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Mentoring o… |
| M_BP_1 | float64 / F8.2 | — | branch field | — | — | — | — | Imagine employees at CCG have a say in how company funds are allocated to different organizations...-Organizatio… |
| M_BP_2 | float64 / F8.2 | — | branch field | — | — | — | — | Imagine employees at CCG have a say in how company funds are allocated to different organizations...-Organizatio… |
| M_FT_1 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My White co… |
| M_FT_2 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My Black co… |
| M_FT_3 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My Asian co… |
| M_FT_4 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My Hispanic… |
| M_FT_5 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My male cow… |
| M_FT_6 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My female c… |
| M_FT_7 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My younger … |
| M_FT_8 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My older co… |
| F_Photo | float64 / F8.0 | — | branch field | — | — | — | — | Employee Photo: Keisha Jones |
| F_Materials | float64 / F8.0 | — | branch field | — | — | — | — | Imagine you have just been hired by CCG and it is your first day on the job. As soon as you arriv... |
| F_FR | str / A2000 | — | branch field | — | — | — | — | Now, we would like you to spend a few minutes writing about your expectations of working at CCG.... |
| F_FRT_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| F_FRT_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| F_FRT_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| F_FRT_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| F_IG_1 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | Next, we are gong to ask you a series of questions about what you think it would be like to work...-Have compass… |
| F_IG_2 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | Next, we are gong to ask you a series of questions about what you think it would be like to work...-Make a posit… |
| F_IG_3 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | Next, we are gong to ask you a series of questions about what you think it would be like to work...-Avoid the po… |
| F_IG_4 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | Next, we are gong to ask you a series of questions about what you think it would be like to work...-Be supportiv… |
| F_IG_5 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | Next, we are gong to ask you a series of questions about what you think it would be like to work...-Avoid neglec… |
| F_IG_6 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | Next, we are gong to ask you a series of questions about what you think it would be like to work...-Avoid being … |
| F_IG_7 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | Next, we are gong to ask you a series of questions about what you think it would be like to work...-Avoid doing … |
| F_IG_8 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | Next, we are gong to ask you a series of questions about what you think it would be like to work...-Avoid showin… |
| F_IG_9 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | Next, we are gong to ask you a series of questions about what you think it would be like to work...-Be construct… |
| F_IG_10 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | Next, we are gong to ask you a series of questions about what you think it would be like to work...-Avoid doing … |
| F_IG_11 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | Next, we are gong to ask you a series of questions about what you think it would be like to work...-Get Keisha t… |
| F_IG_12 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | Next, we are gong to ask you a series of questions about what you think it would be like to work...-Avoid being … |
| F_IG_13 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | Next, we are gong to ask you a series of questions about what you think it would be like to work...-Be aware of … |
| F_IG_14 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | Next, we are gong to ask you a series of questions about what you think it would be like to work...-Demonstrate … |
| F_IG_15 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | Next, we are gong to ask you a series of questions about what you think it would be like to work...-Convince Kei… |
| F_IG_16 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | Next, we are gong to ask you a series of questions about what you think it would be like to work...-Avoid coming… |
| F_OIG_1 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Have compassion for my mistakes and weakne… |
| F_OIG_2 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Make a positive difference in my life. |
| F_OIG_3 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Avoid the possibility of being wrong. |
| F_OIG_4 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Be supportive of me. |
| F_OIG_5 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Avoid neglecting her relationship with me. |
| F_OIG_6 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Avoid being selfish or self-centered. |
| F_OIG_7 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Avoid doing things that aren't helpful to … |
| F_OIG_8 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Avoid showing her weaknesses. |
| F_OIG_9 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Be constructive in her comments to me. |
| F_OIG_10 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Avoid doing anything that would be harmful… |
| F_OIG_11 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Get me to do things her way. |
| F_OIG_12 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Avoid being blamed or criticized. |
| F_OIG_13 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Be aware of the impact her behavior might … |
| F_OIG_14 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Demonstrate her intelligence. |
| F_OIG_15 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Convince me that she is right. |
| F_OIG_16 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Avoid coming across as unintelligent or in… |
| F_IA_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| F_IA_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| F_IA_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| F_IA_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| F_IA_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| F_IA_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| F_IA_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| F_IA_8 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| F_IA_9 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| F_IA_10 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| F_IT_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please indicate your level of agreement about what you think it would b...-I could be … |
| F_IT_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please indicate your level of agreement about what you think it would b...-I could tru… |
| F_IT_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please indicate your level of agreement about what you think it would b...-I could cou… |
| F_IT_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please indicate your level of agreement about what you think it would b...-I could dep… |
| F_IT_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please indicate your level of agreement about what you think it would b...-I would res… |
| F_IT_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please indicate your level of agreement about what you think it would b...-I would adm… |
| F_GPE_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Keisha at CCG, please indicate the extent to wh...-I believe w… |
| F_GPE_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Keisha at CCG, please indicate the extent to wh...-I believe w… |
| F_GPE_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Keisha at CCG, please indicate the extent to wh...-I believe w… |
| F_GPE_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Keisha at CCG, please indicate the extent to wh...-I believe w… |
| F_GPE_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Keisha at CCG, please indicate the extent to wh...-I believe w… |
| F_GPE_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Keisha at CCG, please indicate the extent to wh...-I believe w… |
| F_GPE_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Keisha at CCG, please indicate the extent to wh...-I believe w… |
| F_GPE_8 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Keisha at CCG, please indicate the extent to wh...-I believe w… |
| F_WC_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Keisha at CCG, please indicate the extent to wh...-I think Kei… |
| F_WC_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Keisha at CCG, please indicate the extent to wh...-I think Kei… |
| F_WC_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Keisha at CCG, please indicate the extent to wh...-I think Kei… |
| F_WC_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Keisha at CCG, please indicate the extent to wh...-I think Kei… |
| F_WC_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Keisha at CCG, please indicate the extent to wh...-I think Kei… |
| F_WC_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Keisha at CCG, please indicate the extent to wh...-I think Kei… |
| F_WC_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Keisha at CCG, please indicate the extent to wh...-I think Kei… |
| F_WC_8 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Keisha at CCG, please indicate the extent to wh...-I think Kei… |
| F_ZSB_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-One person'… |
| F_ZSB_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-In order to… |
| F_ZSB_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-My successe… |
| F_ZSB_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-An accompli… |
| F_BECUT_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I think I w… |
| F_BECUT_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I think tha… |
| F_BECUT_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I think oth… |
| F_BECUT_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-Working at … |
| F_BECUT_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-CCG seems l… |
| F_BECUT_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-CCG would b… |
| F_BECUT_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I feel like… |
| F_BECUT_8 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I feel like… |
| F_BECUT_9 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I am readin… |
| F_PRS_1 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Job promoti… |
| F_PRS_2 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Power and i… |
| F_PRS_3 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Bonuses and… |
| F_PRS_4 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Mentoring o… |
| F_BP_1 | float64 / F8.2 | — | branch field | — | — | — | — | Imagine employees at CCG have a say in how company funds are allocated to different organizations...-Organizatio… |
| F_BP_2 | float64 / F8.2 | — | branch field | — | — | — | — | Imagine employees at CCG have a say in how company funds are allocated to different organizations...-Organizatio… |
| F_FT_1 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My White co… |
| F_FT_2 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My Black co… |
| F_FT_3 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My Asian co… |
| F_FT_4 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My Hispanic… |
| F_FT_5 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My male cow… |
| F_FT_6 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My female c… |
| F_FT_7 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My younger … |
| F_FT_8 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My older co… |
| Intro_MC | float64 / F8.0 | — | 1 | 0 | 1 to 1 | — | 100.00% / 100.00% | The following questions test your memory of today's study. |
| MC3_2 | float64 / F8.0 | response points | 1=Not valued at all (1); 2=(2); 3=(3); 4=(4); 5=(5); 6=(6); 7=Extremely valued (7) | — | — | — | — | To what extent were the following racial or ethnic groups valued by CCG?-Blacks |
| MC3_3 | float64 / F8.0 | response points | 1=Not valued at all (1); 2=(2); 3=(3); 4=(4); 5=(5); 6=(6); 7=Extremely valued (7) | — | — | — | — | To what extent were the following racial or ethnic groups valued by CCG?-Asians |
| MC3_4 | float64 / F8.0 | response points | 1=Not valued at all (1); 2=(2); 3=(3); 4=(4); 5=(5); 6=(6); 7=Extremely valued (7) | — | — | — | — | To what extent were the following racial or ethnic groups valued by CCG?-Hispanics |
| MC5a | float64 / F8.0 | — | 1=Whites; 2=Racial minorities | 92 | 1 to 2 | -4.961 | 3.66% / 96.34% | According to CCG’s statement, which racial group is the primary contributor to the population gro... |
| MC5b | float64 / F8.0 | — | 1=Increasing; 2=Decreasing | 273 | 1 to 2 | 3.997 | 94.57% / 5.43% | According to CCG’s statement, is the rate of geographic mobility in the U.S. increasing or decrea... |
| MC_Time_1.0 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| MC_Time_2.0 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| MC_Time_3.0 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| MC_Time_4.0 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| Mod_Intro | float64 / F8.0 | — | 1 | 0 | 1 to 1 | — | 100.00% / 100.00% | Finally, we would like to ask some questions about you and your worldviews.Please be honest and t... |
| NTB_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Slightly Disagree; 4=Neither Agree nor Disagree; 5=Slightly Agree; 6=Agree; 7=Strongly Agree | 1 | 1 to 7 | -0.426 | 3.30% / 8.79%† | The following questions ask about you and your life experiences. Please indicate your answers in...-I have a str… |
| NTB_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Slightly Disagree; 4=Neither Agree nor Disagree; 5=Slightly Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -1.389 | 0.82% / 24.38%† | The following questions ask about you and your life experiences. Please indicate your answers in...-I want other… |
| NTB_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Slightly Disagree; 4=Neither Agree nor Disagree; 5=Slightly Agree; 6=Agree; 7=Strongly Agree | 1 | 1 to 7 | 0.293 | 12.64% / 3.02%† | The following questions ask about you and your life experiences. Please indicate your answers in...-If other peo… |
| NTB_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Slightly Disagree; 4=Neither Agree nor Disagree; 5=Slightly Agree; 6=Agree; 7=Strongly Agree | 1 | 1 to 7 | -0.110 | 7.69% / 9.34%† | The following questions ask about you and your life experiences. Please indicate your answers in...-My feelings … |
| LEI_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 1 | 1 to 7 | 0.831 | 19.51% / 1.65%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-Overall, my… |
| LEI_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 1 | 1 to 7 | 0.221 | 12.64% / 2.47%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-In general,… |
| LEI_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 1 | 1 to 7 | 0.885 | 31.04% / 0.82%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-My destiny … |
| LEI_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | 0.586 | 17.53% / 2.47%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-My racial/e… |
| LEI_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 1 | 1 to 7 | -0.226 | 6.04% / 5.22%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-I have a st… |
| LEI_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 1 | 1 to 7 | -0.140 | 8.79% / 3.57%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-I have a st… |
| LEI_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | 0.091 | 12.60% / 2.74%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-My racial/e… |
| LEI_8 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 1 | 1 to 7 | 0.755 | 19.23% / 2.47%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-My racial/e… |
| PC_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Slightly Disagree; 4=Neither Agree nor Disagree; 5=Slightly Agree; 6=Agree; 7=Strongly Agree | 1 | 1 to 7 | -1.238 | 2.20% / 30.77%† | The following questions ask about you and your life experiences. Please indicate your answers in...-In the past,… |
| PC_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Slightly Disagree; 4=Neither Agree nor Disagree; 5=Slightly Agree; 6=Agree; 7=Strongly Agree | 1 | 1 to 7 | 1.941 | 45.33% / 3.02%† | The following questions ask about you and your life experiences. Please indicate your answers in...-The neighbor… |
| PC_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Slightly Disagree; 4=Neither Agree nor Disagree; 5=Slightly Agree; 6=Agree; 7=Strongly Agree | 1 | 1 to 7 | 1.735 | 46.98% / 4.12%† | The following questions ask about you and your life experiences. Please indicate your answers in...-The high sch… |
| PC_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Slightly Disagree; 4=Neither Agree nor Disagree; 5=Slightly Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -0.883 | 1.64% / 27.12%† | The following questions ask about you and your life experiences. Please indicate your answers in...-In the past,… |
| PC_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Slightly Disagree; 4=Neither Agree nor Disagree; 5=Slightly Agree; 6=Agree; 7=Strongly Agree | 1 | 1 to 7 | -1.686 | 0.27% / 32.69%† | The following questions ask about you and your life experiences. Please indicate your answers in...-In the past,… |
| PC_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Slightly Disagree; 4=Neither Agree nor Disagree; 5=Slightly Agree; 6=Agree; 7=Strongly Agree | 1 | 1 to 7 | -0.539 | 2.47% / 14.29%† | The following questions ask about you and your life experiences. Please indicate your answers in...-Over the cou… |
| PC_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Slightly Disagree; 4=Neither Agree nor Disagree; 5=Slightly Agree; 6=Agree; 7=Strongly Agree | 1 | 2 to 7 | -1.524 | 0.00% / 37.91%† | The following questions ask about you and your life experiences. Please indicate your answers in...-I have had m… |
| Intro_SES | float64 / F8.0 | — | 1 | 0 | 1 to 1 | — | 100.00% / 100.00% | Think of this ladder as representing where people stand in the United States.At the TOP of the la... |
| SES_1 | float64 / F8.2 | — | 2, 3, 4, 5, 6, 7, 8, 9, 10 | 1 | 2 to 10 | -0.566 | 0.27% / 2.47% | Where would you place yourself on this ladder?Please indicate the rung where you think you stand...-Rung |
| PI | float64 / F8.0 | — | 1=Liberal; 2=Conservative; 3=Neither | 0 | 1 to 3 | 0.231 | 37.26% / 24.11% | Please indicate whether you self-identify as politically liberal, conservative, or neither. |
| PIS | float64 / F8.0 | response points | 1=Slightly; 2=Moderately; 3=Strongly | 1 | 1 to 3 | -0.004 | 23.35% / 23.63%† | Please indicate how strongly you identify as Liberal, Conservative, or neither. |
| Language | float64 / F8.0 | — | 1=Yes; 2=No | 0 | 1 to 2 | 13.453 | 99.45% / 0.55% | Is English your first or primary language? |
| Intro_Debrief | float64 / F8.0 | — | 1 | 0 | 1 to 1 | — | 100.00% / 100.00% | Thank you for your participation. You have reached the end of the study. |
| OE_1 | str / A2000 | — | 347 distinct | 11 | — | — | — | What did you think today's study was about? |
| OE_2 | str / A2000 | — | 180 distinct | 27 | — | — | — | Was there anything that seemed odd or unusual to you? |
| OE_3 | str / A2000 | — | 68 distinct | 82 | — | — | — | Do you have any other comments? |
| LocationLatitude | str / A2000 | — | 2 distinct; values omitted | 0 | — | — | — | LocationLatitude |
| LocationLongitude | str / A2000 | — | 2 distinct; values omitted | 0 | — | — | — | LocationLongitude |
| LocationAccuracy | str / A2000 | — | 1 distinct | 0 | — | — | — | LocationAccuracy |
| IG_1 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.614 | 0.27% / 30.68% | — |
| IG_2 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.687 | 0.55% / 34.79% | — |
| IG_3 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | 0.010 | 10.68% / 7.12% | — |
| IG_4 | float64 / F8.2 | — | 2, 3, 4, 5 | 0 | 2 to 5 | -0.797 | 1.10% / 45.75% | — |
| IG_5 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.937 | 3.01% / 26.58% | — |
| IG_6 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -1.462 | 1.37% / 44.93% | — |
| IG_7 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -1.857 | 1.64% / 57.81% | — |
| IG_8 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | 0.074 | 4.93% / 8.49% | — |
| IG_9 | float64 / F8.2 | — | 2, 3, 4, 5 | 0 | 2 to 5 | -0.641 | 2.74% / 32.33% | — |
| IG_10 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -1.612 | 0.27% / 63.01% | — |
| IG_11 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | 0.419 | 28.22% / 0.27% | — |
| IG_12 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | 0.035 | 8.49% / 11.78% | — |
| IG_13 | float64 / F8.2 | — | 2, 3, 4, 5 | 0 | 2 to 5 | -0.781 | 4.93% / 39.18% | — |
| IG_14 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.470 | 0.27% / 24.11% | — |
| IG_15 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | 0.247 | 18.90% / 1.10% | — |
| IG_16 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -1.270 | 2.19% / 35.89% | — |
| OIG_1 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 2 | 1 to 5 | -0.392 | 0.83% / 25.62% | — |
| OIG_2 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 1 | 1 to 5 | -0.401 | 0.82% / 25.27% | — |
| OIG_3 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 2 | 1 to 5 | -0.284 | 5.23% / 8.54% | — |
| OIG_4 | float64 / F8.2 | — | 2, 3, 4, 5 | 1 | 2 to 5 | -0.346 | 1.92% / 30.22% | — |
| OIG_5 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 1 | 1 to 5 | -0.537 | 2.20% / 21.70% | — |
| OIG_6 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 1 | 1 to 5 | -0.858 | 1.65% / 28.57% | — |
| OIG_7 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 1 | 1 to 5 | -1.182 | 1.10% / 42.31% | — |
| OIG_8 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 2 | 1 to 5 | -0.162 | 3.58% / 11.85% | — |
| OIG_9 | float64 / F8.2 | — | 2, 3, 4, 5 | 2 | 2 to 5 | -0.351 | 2.20% / 28.37% | — |
| OIG_10 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 2 | 1 to 5 | -1.033 | 0.55% / 45.45% | — |
| OIG_11 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 2 | 1 to 5 | 0.351 | 14.05% / 2.75% | — |
| OIG_12 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 2 | 1 to 5 | -0.143 | 2.48% / 14.05% | — |
| OIG_13 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 2 | 1 to 5 | -0.373 | 0.28% / 23.42% | — |
| OIG_14 | float64 / F8.2 | — | 2, 3, 4, 5 | 2 | 2 to 5 | -0.434 | 3.58% / 26.72% | — |
| OIG_15 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 1 | 1 to 5 | 0.346 | 10.44% / 3.30% | — |
| OIG_16 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 2 | 1 to 5 | -0.727 | 1.10% / 27.00% | — |
| IA_1 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 1 | 1 to 7 | 0.414 | 19.23% / 1.37% | — |
| IA_2 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 1 | 1 to 7 | 0.294 | 17.86% / 1.92% | — |
| IA_3 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 1 | 1 to 7 | 0.135 | 15.38% / 1.10% | — |
| IA_4 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.896 | 17.81% / 0.27% | — |
| IA_5 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 1 | 1 to 7 | 0.535 | 12.09% / 0.55% | — |
| IA_6 | float64 / F8.2 | — | 2, 3, 4, 5, 6, 7 | 1 | 2 to 7 | -0.593 | 0.82% / 14.84% | — |
| IA_7 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 1 | 1 to 7 | -0.119 | 0.27% / 8.79% | — |
| IA_8 | float64 / F8.2 | — | 3, 4, 5, 6, 7 | 0 | 3 to 7 | -0.572 | 1.37% / 17.81% | — |
| IA_9 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 1 | 1 to 7 | 0.853 | 28.02% / 0.55% | — |
| IA_10 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 1 | 1 to 7 | 1.034 | 31.87% / 0.27% | — |
| IT_1 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 1 | 1 to 7 | -0.309 | 0.27% / 11.54% | — |
| IT_2 | float64 / F8.2 | — | 2, 3, 4, 5, 6, 7 | 0 | 2 to 7 | -0.522 | 0.82% / 14.52% | — |
| IT_3 | float64 / F8.2 | — | 2, 3, 4, 5, 6, 7 | 1 | 2 to 7 | -0.570 | 1.10% / 17.58% | — |
| IT_4 | float64 / F8.2 | — | 2, 3, 4, 5, 6, 7 | 0 | 2 to 7 | -0.652 | 1.92% / 16.16% | — |
| IT_5 | float64 / F8.2 | — | 4, 5, 6, 7 | 1 | 4 to 7 | -1.188 | 4.40% / 49.18% | — |
| IT_6 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 1 | 1 to 7 | -0.223 | 0.55% / 12.36% | — |
| GPE_1 | float64 / F8.2 | — | 3, 4, 5, 6, 7 | 1 | 3 to 7 | -0.841 | 1.10% / 28.57% | — |
| GPE_2 | float64 / F8.2 | — | 3, 4, 5, 6, 7 | 1 | 3 to 7 | -0.904 | 0.82% / 33.24% | — |
| GPE_3 | float64 / F8.2 | — | 3, 4, 5, 6, 7 | 0 | 3 to 7 | -0.754 | 0.55% / 30.41% | — |
| GPE_4 | float64 / F8.2 | — | 3, 4, 5, 6, 7 | 0 | 3 to 7 | -0.751 | 0.55% / 28.49% | — |
| GPE_5 | float64 / F8.2 | — | 3, 4, 5, 6, 7 | 1 | 3 to 7 | -0.458 | 3.57% / 18.41% | — |
| GPE_6 | float64 / F8.2 | — | 2, 3, 4, 5, 6, 7 | 1 | 2 to 7 | -0.799 | 0.55% / 23.90% | — |
| GPE_7 | float64 / F8.2 | — | 2, 3, 4, 5, 6, 7 | 1 | 2 to 7 | -0.493 | 1.10% / 16.76% | — |
| GPE_8 | float64 / F8.2 | — | 3, 4, 5, 6, 7 | 1 | 3 to 7 | -0.667 | 1.65% / 24.18% | — |
| WC_1 | float64 / F8.2 | — | 2, 3, 4, 5, 6, 7 | 1 | 2 to 7 | -0.878 | 0.27% / 25.55% | — |
| WC_2 | float64 / F8.2 | — | 2, 3, 4, 5, 6, 7 | 1 | 2 to 7 | -0.815 | 0.27% / 19.51% | — |
| WC_3 | float64 / F8.2 | — | 2, 3, 4, 5, 6, 7 | 0 | 2 to 7 | -0.495 | 0.27% / 14.25% | — |
| WC_4 | float64 / F8.2 | — | 2, 3, 4, 5, 6, 7 | 1 | 2 to 7 | -0.887 | 0.27% / 22.80% | — |
| WC_5 | float64 / F8.2 | — | 2, 3, 4, 5, 6, 7 | 1 | 2 to 7 | -0.763 | 0.27% / 18.68% | — |
| WC_6 | float64 / F8.2 | — | 2, 3, 4, 5, 6, 7 | 0 | 2 to 7 | -0.479 | 0.55% / 18.36% | — |
| WC_7 | float64 / F8.2 | — | 2, 3, 4, 5, 6, 7 | 1 | 2 to 7 | -0.327 | 1.10% / 14.84% | — |
| WC_8 | float64 / F8.2 | — | 2, 3, 4, 5, 6, 7 | 1 | 2 to 7 | -0.789 | 0.55% / 16.76% | — |
| ZSB_1 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 1 | 1 to 7 | 1.166 | 27.47% / 0.55% | — |
| ZSB_2 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.893 | 23.84% / 0.82% | — |
| ZSB_3 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 1 | 1 to 7 | 0.223 | 12.91% / 1.37% | — |
| ZSB_4 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 1 | 1 to 7 | 0.677 | 14.56% / 1.65% | — |
| BECUT_1 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 1 | 1 to 7 | 0.351 | 10.71% / 1.65% | — |
| BECUT_2 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 7 | 1 | 1 to 7 | 0.885 | 20.60% / 0.27% | — |
| BECUT_3 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 1 | 1 to 7 | 0.500 | 13.19% / 0.82% | — |
| BECUT_4 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 1.072 | 35.34% / 0.82% | — |
| BECUT_5 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6 | 1 | 1 to 6 | 0.839 | 18.68% / 0.55% | — |
| BECUT_6 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.765 | 14.25% / 1.10% | — |
| BECUT_7 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 1 | 1 to 7 | -0.720 | 1.10% / 10.99% | — |
| BECUT_8 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 1 | 1 to 7 | -0.621 | 1.10% / 7.42% | — |
| PRS_1 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.360 | 0.27% / 3.29% | — |
| PRS_2 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 1 | 1 to 7 | -0.310 | 0.55% / 2.20% | — |
| PRS_3 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 1 | 1 to 7 | -0.337 | 0.27% / 3.30% | — |
| PRS_4 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 1 | 1 to 7 | -0.621 | 0.55% / 10.71% | — |
| BP_1 | float64 / F8.2 | — | — | 0 | 0 to 100 | -0.779 | 0.82% / 14.25% | — |
| BP_2 | float64 / F8.2 | — | — | 0 | 0 to 100 | 0.779 | 14.25% / 0.82% | — |
| FT_1 | float64 / F8.2 | — | — | 1 | 0 to 62 | 1.265 | 43.41% / 0.27% | — |
| FT_2 | float64 / F8.2 | — | — | 1 | 0 to 95 | 1.286 | 41.76% / 0.27% | — |
| CG | float64 / F8.2 | — | — | 0 | 2.888889 to 5 | -0.343 | 0.55% / 6.03% | Compassionate Goals |
| SI | float64 / F8.2 | — | — | 0 | 1.428571 to 4.857143 | 0.045 | 0.27% / 0.55% | Self-Image Goals |
| OCG | float64 / F8.2 | — | — | 1 | 1.777778 to 5 | -0.235 | 0.27% / 8.24% | Others Compassionate Goals |
| OSI | float64 / F8.2 | — | — | 1 | 1.714286 to 5 | 0.050 | 1.10% / 1.37% | Others Self-Image Goals |
| NegEmot | float64 / F8.2 | — | — | 0 | 1 to 6.2 | 0.159 | 6.30% / 0.27% | Negative Emotions |
| IT | float64 / F8.2 | — | — | 0 | 2.333333 to 7 | -0.296 | 0.27% / 8.22% | Interpersonal Trust |
| GPE | float64 / F8.2 | — | — | 0 | 3.125 to 7 | -0.493 | 0.27% / 12.60% | Group Performance Expectations |
| Warmth | float64 / F8.2 | — | — | 0 | 2.5 to 7 | -0.424 | 0.27% / 11.78% | Warmth |
| Competence | float64 / F8.2 | — | — | 0 | 2.25 to 7 | -0.662 | 0.27% / 13.70% | Competence |
| ZSB | float64 / F8.2 | — | — | 0 | 1 to 6 | 0.429 | 6.03% / 0.82% | Zero-Sum Beliefs |
| Belong | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 1 | 1 to 7 | -0.720 | 1.10% / 10.99% | Belonging |
| BE | float64 / F8.2 | — | — | 1 | 1 to 6.333333 | 0.269 | 5.49% / 0.27% | Bias Expectations |
| CUT | float64 / F8.2 | — | — | 0 | 1 to 6 | 0.483 | 9.32% / 0.27% | Concerns About Unfair Treatment |
| BECUT | float64 / F8.2 | — | — | 0 | 1 to 5.666667 | 0.375 | 4.38% / 0.27% | — |
| PRS | float64 / F8.2 | — | — | 0 | 1 to 7 | -0.299 | 0.27% / 1.64% | Availability of Opportunities |
| BehPrej | float64 / F8.2 | — | — | 0 | -100 to 100 | -0.779 | 0.82% / 14.25% | Behavioral Prejudice |
| NTB | float64 / F8.2 | — | — | 0 | 1 to 7 | -0.226 | 0.82% / 1.37% | Need to Belong |
| LEI | float64 / F8.2 | — | — | 0 | 1 to 6 | 0.083 | 1.64% / 0.82% | Level of Ethnic ID |
| AOC | float64 / F8.2 | — | — | 0 | 1 to 7 | 0.387 | 1.10% / 1.92% | Amount of Previous Contact |
| QOC | float64 / F8.2 | — | — | 1 | 2 to 7 | -0.777 | 0.27% / 9.07% | Quality of Previous Contact |
| filter_$ | float64 / F1.0 | — | 0=Not Selected; 1=Selected | 0 | 0 to 1 | -2.603 | 10.41% / 89.59% | Master_Outlier = 0 (FILTER) |
| Diversity_Contrast | float64 / F8.2 | — | 1=MC; 2=AIM; 3=CB; 4=Control | 0 | 1 to 4 | -0.019 | 24.66% / 25.21% | Diversity Contrast Coding |
| Conservatism | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.058 | 11.78% / 7.95% | — |
| Contact | float64 / F8.2 | — | — | 1 | 2 to 49 | 0.575 | 0.27% / 0.55% | — |
| GPE_r | float64 / F8.2 | — | — | 0 | 1 to 4.875 | 0.493 | 12.60% / 0.27% | — |
| Belong_r | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 1 | 1 to 7 | 0.720 | 10.99% / 1.10% | — |
| WC | float64 / F3.0 | — | — | 0 | 0 to 217 | 0.770 | 0.55% / 0.27% | — |
| Analytic | float64 / F5.2 | — | — | 0 | 0 to 99 | -0.070 | 0.55% / 0.27% | — |
| Clout | float64 / F5.2 | — | — | 0 | 0 to 99 | 0.206 | 0.55% / 0.55% | — |
| Authentic | float64 / F5.2 | — | — | 0 | 0 to 99 | 0.896 | 0.55% / 0.27% | — |
| Tone | float64 / F5.2 | — | — | 0 | 0 to 99 | -2.740 | 0.55% / 49.04% | — |
| WPS | float64 / F5.2 | — | — | 0 | 0 to 58 | 1.099 | 0.55% / 0.27% | — |
| Sixltr | float64 / F5.2 | — | — | 0 | 0 to 60 | 0.680 | 1.37% / 0.27% | — |
| Dic | float64 / F6.2 | — | — | 0 | 0 to 100 | -7.653 | 0.82% / 0.55% | — |
| function | float64 / F5.2 | — | — | 0 | 0 to 70.69 | -4.110 | 0.82% / 0.27% | — |
| pronoun | float64 / F5.2 | — | — | 0 | 0 to 30.3 | -0.304 | 1.64% / 0.27% | — |
| ppron | float64 / F5.2 | — | — | 0 | 0 to 23.53 | 0.203 | 1.92% / 0.27% | — |
| i | float64 / F5.2 | — | — | 0 | 0 to 16.67 | 0.329 | 4.66% / 0.27% | — |
| we | float64 / F4.2 | — | — | 0 | 0 to 5.45 | 1.582 | 65.75% / 0.27% | — |
| you | float64 / F4.2 | — | — | 0 | 0 to 9.91 | 5.159 | 87.12% / 0.27% | — |
| shehe | float64 / F5.2 | — | — | 0 | 0 to 17.65 | 2.366 | 39.73% / 0.27% | — |
| they | float64 / F4.2 | — | — | 0 | 0 to 7.69 | 1.550 | 53.97% / 0.27% | — |
| ipron | float64 / F5.2 | — | — | 0 | 0 to 20 | 0.437 | 5.21% / 0.27% | — |
| article | float64 / F5.2 | — | — | 0 | 0 to 13.51 | 0.129 | 4.38% / 0.27% | — |
| prep | float64 / F5.2 | — | — | 0 | 0 to 29.63 | -0.445 | 1.37% / 0.27% | — |
| auxverb | float64 / F5.2 | — | — | 0 | 0 to 24.07 | -0.097 | 1.37% / 0.27% | — |
| adverb | float64 / F5.2 | — | — | 0 | 0 to 12.68 | 0.535 | 14.25% / 0.27% | — |
| conj | float64 / F5.2 | — | — | 0 | 0 to 17.46 | 0.041 | 3.84% / 0.27% | — |
| negate | float64 / F5.2 | — | — | 0 | 0 to 11.76 | 1.755 | 41.92% / 0.27% | — |
| verb | float64 / F5.2 | — | — | 0 | 0 to 44.44 | -0.119 | 1.10% / 0.27% | — |
| adj | float64 / F5.2 | — | — | 0 | 0 to 17.24 | 0.583 | 5.48% / 0.27% | — |
| compare | float64 / F5.2 | — | — | 0 | 0 to 11.24 | 0.404 | 15.89% / 0.27% | — |
| interrog | float64 / F4.2 | — | — | 0 | 0 to 5.88 | 1.381 | 53.15% / 0.27% | — |
| number | float64 / F5.2 | — | — | 0 | 0 to 11.11 | 1.596 | 53.70% / 0.27% | — |
| quant | float64 / F5.2 | — | — | 0 | 0 to 11.11 | 1.200 | 27.12% / 0.27% | — |
| affect | float64 / F5.2 | — | — | 0 | 0 to 20.83 | 0.688 | 1.37% / 0.27% | — |
| posemo | float64 / F5.2 | — | — | 0 | 0 to 20.83 | 0.880 | 1.37% / 0.27% | — |
| negemo | float64 / F4.2 | — | — | 0 | 0 to 6.25 | 2.281 | 70.14% / 0.27% | — |
| anx | float64 / F4.2 | — | — | 0 | 0 to 2.63 | 3.440 | 89.32% / 0.27% | — |
| anger | float64 / F4.2 | — | — | 0 | 0 to 3.7 | 6.190 | 95.34% / 0.27% | — |
| sad | float64 / F4.2 | — | — | 0 | 0 to 5.26 | 9.765 | 96.16% / 0.27% | — |
| social | float64 / F5.2 | — | — | 0 | 0 to 23.53 | 0.165 | 4.93% / 0.27% | — |
| family | float64 / F4.2 | — | 0, 1.28, 1.47 | 0 | 0 to 1.47 | 13.550 | 99.45% / 0.27% | — |
| friend | float64 / F4.2 | — | — | 0 | 0 to 6.25 | 5.496 | 88.49% / 0.27% | — |
| female | float64 / F5.2 | — | — | 0 | 0 to 17.65 | 3.382 | 63.29% / 0.27% | — |
| male | float64 / F5.2 | — | — | 0 | 0 to 11.76 | 3.147 | 72.33% / 0.27% | — |
| cogproc | float64 / F5.2 | — | — | 0 | 0 to 28.57 | -0.658 | 1.37% / 0.27% | — |
| insight | float64 / F5.2 | — | — | 0 | 0 to 16.67 | 0.544 | 5.48% / 0.27% | — |
| cause | float64 / F4.2 | — | — | 0 | 0 to 8.89 | 1.208 | 33.97% / 0.27% | — |
| discrep | float64 / F5.2 | — | — | 0 | 0 to 13.51 | 0.469 | 9.04% / 0.27% | — |
| tentat | float64 / F5.2 | — | — | 0 | 0 to 12.5 | 0.730 | 20.27% / 0.27% | — |
| certain | float64 / F4.2 | — | — | 0 | 0 to 9.3 | 1.277 | 38.63% / 0.27% | — |
| differ | float64 / F5.2 | — | — | 0 | 0 to 13.75 | 0.804 | 17.26% / 0.27% | — |
| percept | float64 / F5.2 | — | — | 0 | 0 to 13.79 | 1.520 | 26.85% / 0.27% | — |
| see | float64 / F5.2 | — | — | 0 | 0 to 11.76 | 3.191 | 63.56% / 0.27% | — |
| hear | float64 / F4.2 | — | — | 0 | 0 to 5.88 | 4.027 | 83.29% / 0.27% | — |
| feel | float64 / F4.2 | — | — | 0 | 0 to 6.9 | 1.817 | 56.71% / 0.27% | — |
| bio | float64 / F4.2 | — | — | 0 | 0 to 5.88 | 3.689 | 81.92% / 0.27% | — |
| body | float64 / F4.2 | — | — | 0 | 0 to 4.55 | 5.821 | 92.05% / 0.27% | — |
| health | float64 / F4.2 | — | — | 0 | 0 to 2.94 | 6.634 | 95.34% / 0.27% | — |
| sexual | float64 / F4.2 | — | 0, 0.51, 1.02, 1.61 | 0 | 0 to 1.61 | 13.295 | 99.18% / 0.27% | — |
| ingest | float64 / F4.2 | — | — | 0 | 0 to 3.17 | 6.339 | 96.16% / 0.27% | — |
| drives | float64 / F5.2 | — | — | 0 | 0 to 53.33 | 1.949 | 2.19% / 0.27% | — |
| affiliation | float64 / F5.2 | — | — | 0 | 0 to 20 | 1.934 | 31.78% / 0.27% | — |
| achieve | float64 / F5.2 | — | — | 0 | 0 to 40 | 3.569 | 2.47% / 0.27% | — |
| power | float64 / F5.2 | — | — | 0 | 0 to 12.5 | 1.372 | 32.60% / 0.27% | — |
| reward | float64 / F5.2 | — | — | 0 | 0 to 20 | 2.070 | 23.01% / 0.27% | — |
| risk | float64 / F4.2 | — | — | 0 | 0 to 4 | 2.921 | 81.37% / 0.27% | — |
| focuspast | float64 / F4.2 | — | — | 0 | 0 to 7.03 | 1.634 | 59.18% / 0.27% | — |
| focuspresent | float64 / F5.2 | — | — | 0 | 0 to 33.33 | 0.320 | 1.10% / 0.55% | — |
| focusfuture | float64 / F5.2 | — | — | 0 | 0 to 10.71 | 2.162 | 47.95% / 0.27% | — |
| relativ | float64 / F5.2 | — | — | 0 | 0 to 28.57 | 0.540 | 5.75% / 0.27% | — |
| motion | float64 / F5.2 | — | — | 0 | 0 to 10 | 2.557 | 56.99% / 0.27% | — |
| space | float64 / F5.2 | — | — | 0 | 0 to 28.57 | 1.428 | 7.12% / 0.27% | — |
| time | float64 / F4.2 | — | — | 0 | 0 to 8.33 | 1.316 | 41.64% / 0.27% | — |
| work | float64 / F5.2 | — | — | 0 | 0 to 40 | 2.622 | 2.47% / 0.27% | — |
| leisure | float64 / F4.2 | — | — | 0 | 0 to 6.67 | 3.533 | 78.63% / 0.27% | — |
| home | float64 / F4.2 | — | 0, 0.6, 0.61, 0.66, 0.67, 0.69, 0.87, 0.96, 1.47, 1.61, 2.7 | 0 | 0 to 2.7 | 8.981 | 97.26% / 0.27% | — |
| money | float64 / F4.2 | — | — | 0 | 0 to 3.03 | 4.990 | 93.42% / 0.27% | — |
| relig | float64 / F4.2 | — | — | 0 | 0 to 2.94 | 5.329 | 94.52% / 0.27% | — |
| death | float64 / F4.2 | — | 0 | 0 | 0 to 0 | — | 100.00% / 100.00% | — |
| informal | float64 / F4.2 | — | — | 0 | 0 to 6.67 | 2.523 | 65.21% / 0.27% | — |
| swear | float64 / F4.2 | — | 0, 0.97, 1.19, 2.7 | 0 | 0 to 2.7 | 14.162 | 99.18% / 0.27% | — |
| netspeak | float64 / F4.2 | — | — | 0 | 0 to 1.92 | 5.117 | 95.34% / 0.27% | — |
| assent | float64 / F4.2 | — | — | 0 | 0 to 5.26 | 3.924 | 86.30% / 0.27% | — |
| nonflu | float64 / F4.2 | — | — | 0 | 0 to 6.67 | 3.842 | 80.00% / 0.27% | — |
| filler | float64 / F4.2 | — | 0 | 0 | 0 to 0 | — | 100.00% / 100.00% | — |
| AllPunc | float64 / F5.2 | — | — | 0 | 0 to 29.73 | 1.027 | 3.01% / 0.27% | — |
| Period | float64 / F5.2 | — | — | 0 | 0 to 17.07 | 0.599 | 4.66% / 0.27% | — |
| Comma | float64 / F5.2 | — | — | 0 | 0 to 20 | 2.124 | 31.51% / 0.27% | — |
| Colon | float64 / F4.2 | — | 0, 0.47, 1.02, 1.25, 1.33, 1.96 | 0 | 0 to 1.96 | 10.034 | 98.63% / 0.27% | — |
| SemiC | float64 / F4.2 | — | 0, 0.69, 0.75, 1, 1.1, 1.37, 1.47, 1.55 | 0 | 0 to 1.55 | 7.795 | 98.08% / 0.27% | — |
| QMark | float64 / F4.2 | — | 0, 0.46, 0.95, 1.37, 2.86 | 0 | 0 to 2.86 | 13.728 | 98.90% / 0.27% | — |
| Exclam | float64 / F4.2 | — | 0, 0.85, 1.28, 2.44 | 0 | 0 to 2.44 | 13.686 | 99.18% / 0.27% | — |
| Dash | float64 / F4.2 | — | — | 0 | 0 to 8.54 | 8.926 | 93.42% / 0.27% | — |
| Quote | float64 / F4.2 | — | — | 0 | 0 to 3.28 | 5.497 | 95.62% / 0.27% | — |
| Apostro | float64 / F5.2 | — | — | 0 | 0 to 17.65 | 4.085 | 61.10% / 0.27% | — |
| Parenth | float64 / F4.2 | — | — | 0 | 0 to 8.33 | 6.980 | 95.34% / 0.27% | — |
| OtherP | float64 / F4.3 | — | 0, 0.63, 0.66, 0.7, 0.71, 1.01, 1.15, 1.35, 1.47, 1.59, 2.99 | 0 | 0 to 2.99 | 8.483 | 96.99% / 0.27% | — |
| Diversity | float64 / F40.0 | — | 1=CB; 2=MC; 3=Control; 4=AIM | 0 | 1 to 4 | 0.006 | 25.48% / 24.66% | Diversity |
| D_MCCB | float64 / F8.2 | — | 0, 1 | 0 | 0 to 1 | 1.130 | 74.52% / 25.48% | Diversity (MC vs CB) |
| D_MCControl | float64 / F8.2 | — | 0, 1 | 0 | 0 to 1 | 1.147 | 74.79% / 25.21% | Diversity (MC vs Control) |
| D_MCAIM | float64 / F8.2 | — | 0, 1 | 0 | 0 to 1 | 1.181 | 75.34% / 24.66% | Diversity (MC vs AIM) |
| Gender | float64 / F8.0 | — | -0.5, 0.5 | 0 | -0.5 to 0.5 | -0.352 | 41.37% / 58.63% | -0.5 = Male, 0.5 = Female |
| Att1_Check | float64 / F8.2 | — | 0, 1 | 0 | 0 to 1 | 4.050 | 94.79% / 5.21% | — |
| MC5_Check | float64 / F8.2 | — | 0, 1 | 0 | 0 to 1 | 4.643 | 95.89% / 4.11% | — |
| Master_Outlier | float64 / F8.2 | — | 0, 1 | 0 | 0 to 1 | 2.603 | 89.59% / 10.41% | — |
| GD_Valued | float64 / F8.0 | response points | 1=Not at all (1); 2=(2); 3=(3); 4=(4); 5=(5); 6=(6); 7=Extremely (7) | 0 | 1 to 7 | -1.370 | 5.75% / 44.11%† | To what extent were group differences valued at CCG? |
| GD_Acknowledged | float64 / F8.0 | response points | 1=Not at all (1); 2=(2); 3=(3); 4=(4); 5=(5); 6=(6); 7=Extremely (7) | 0 | 1 to 7 | -0.959 | 9.59% / 35.62%† | To what extent were individual characteristics (race, ethnicity, etc.) acknowledged or noticed at... |
| Whites_Valued | float64 / F8.0 | response points | 1=Not valued at all (1); 2=(2); 3=(3); 4=(4); 5=(5); 6=(6); 7=Extremely valued (7) | 1 | 1 to 7 | -1.280 | 1.65% / 47.80%† | To what extent were the following racial or ethnic groups valued by CCG?-Whites |
| Minorities_Valued | float64 / F8.2 | — | — | 0 | 1 to 7 | -1.793 | 1.10% / 53.42% | Value Minority Groups (MC3_2-4) |
| Whites_Included | float64 / F8.0 | response points | 1=Not at all (1); 2=(2); 3=(3); 4=(4); 5=(5); 6=(6); 7=Extremely (7) | 0 | 1 to 7 | -0.179 | 10.68% / 16.44%† | To what extent were Whites included in CCG's definition of diversity? |
| ZBE | float64 / F11.5 | — | — | 1 | -1.677801 to 3.207955 | 0.269 | 5.49% / 0.27% | Zscore: Bias Expectations |
| ZCUT | float64 / F11.5 | — | — | 0 | -1.527306 to 3.735124 | 0.483 | 9.32% / 0.27% | Zscore: Concerns About Unfair Treatment |
| ZBECUT | float64 / F11.5 | — | — | 0 | -1.76 to 3.239222 | 0.375 | 4.38% / 0.27% | Zscore(BECUT) |
| ZBelong | float64 / F11.5 | — | -3.230404, -2.44597, -1.661536, -0.8771011, -0.0926667, 0.6917677, 1.476202 | 1 | -3.230404 to 1.476202 | -0.720 | 1.10% / 10.99% | Zscore: Belonging |
| ZBelong_r | float64 / F11.5 | — | -1.476202, -0.6917677, 0.0926667, 0.8771011, 1.661536, 2.44597, 3.230404 | 1 | -1.476202 to 3.230404 | 0.720 | 10.99% / 1.10% | Zscore(Belong_r) |
| ZGPE | float64 / F11.5 | — | — | 0 | -3.262505 to 1.431702 | -0.493 | 0.27% / 12.60% | Zscore: Group Performance Expectations |
| ZGPE_r | float64 / F11.5 | — | — | 0 | -1.431702 to 3.262505 | 0.493 | 12.60% / 0.27% | Zscore(GPE_r) |
| ZNegEmot | float64 / F11.5 | — | — | 0 | -1.690605 to 2.752441 | 0.159 | 6.30% / 0.27% | Zscore: Negative Emotions |
| ZCG | float64 / F11.5 | — | — | 0 | -2.695505 to 1.6028 | -0.343 | 0.55% / 6.03% | Zscore: Compassionate Goals |
| ZSI | float64 / F11.5 | — | — | 0 | -2.727638 to 3.02582 | 0.045 | 0.27% / 0.55% | Zscore: Self-Image Goals |
| ZOCG | float64 / F11.5 | — | — | 1 | -3.46444 to 1.626126 | -0.235 | 0.27% / 8.24% | Zscore: Others Compassionate Goals |
| ZOSI | float64 / F11.5 | — | — | 1 | -2.462298 to 2.715889 | 0.050 | 1.10% / 1.37% | Zscore: Others Self-Image Goals |
| ZIT | float64 / F11.5 | — | — | 0 | -3.493241 to 1.733834 | -0.296 | 0.27% / 8.22% | Zscore: Interpersonal Trust |
| ZWarmth | float64 / F11.5 | — | — | 0 | -3.123072 to 1.528613 | -0.424 | 0.27% / 11.78% | Zscore: Warmth |
| ZCompetence | float64 / F11.5 | — | — | 0 | -4.036781 to 1.444926 | -0.662 | 0.27% / 13.70% | Zscore: Competence |
| ZZSB | float64 / F11.5 | — | — | 0 | -1.641389 to 2.926716 | 0.429 | 6.03% / 0.82% | Zscore: Zero-Sum Beliefs |
| ZPRS | float64 / F11.5 | — | — | 0 | -4.310934 to 2.628386 | -0.299 | 0.27% / 1.64% | Zscore: Availability of Opportunities |
| ZBeh_Prej | float64 / F11.5 | — | — | 0 | -3.607789 to 1.403029 | -0.779 | 0.82% / 14.25% | Zscore: Behavioral Prejudice |
| ZNTB | float64 / F11.5 | — | — | 0 | -2.710268 to 1.994835 | -0.226 | 0.82% / 1.37% | Zscore: Need to Belong |
| ZLEI | float64 / F11.5 | — | — | 0 | -2.138832 to 2.593241 | 0.083 | 1.64% / 0.82% | Zscore: Level of Ethnic ID |
| ZAOC | float64 / F11.5 | — | — | 0 | -2.370757 to 2.768523 | 0.387 | 1.10% / 1.92% | Zscore: Amount of Previous Contact |
| ZQOC | float64 / F11.5 | — | — | 1 | -3.866169 to 1.433676 | -0.777 | 0.27% / 9.07% | Zscore: Quality of Previous Contact |
| ZContact | float64 / F11.5 | — | — | 1 | -2.203858 to 3.004061 | 0.575 | 0.27% / 0.55% | Zscore(Contact) |
| ZConservatism | float64 / F11.5 | — | -1.576071, -1.042429, -0.5087873, 0.02485455, 0.5584964, 1.092138, 1.62578 | 0 | -1.576071 to 1.62578 | -0.058 | 11.78% / 7.95% | Zscore(Conservatism) |
| CBvsMC | float64 / F8.2 | — | -0.5, 0.5 | 182 | -0.5 to 0.5 | 0.033 | 50.82% / 49.18% | CBvsMC |
| ZGD_Valued | float64 / F11.5 | — | -2.677634, -2.100353, -1.523072, -0.9457915, -0.3685107, 0.20877, 0.7860508 | 0 | -2.677634 to 0.7860508 | -1.370 | 5.75% / 44.11% | Zscore: To what extent were group differences valued at CCG? |
| ZGD_Acknowledged | float64 / F11.5 | — | -2.101666, -1.600942, -1.100219, -0.599496, -0.09877279, 0.4019504, 0.9026736 | 0 | -2.101666 to 0.9026736 | -0.959 | 9.59% / 35.62% | Zscore: To what extent were individual characteristics (race, ethnicity, etc.) acknowledged or noticed at... |
| ZWhites_Included | float64 / F11.5 | — | -1.71339, -1.190927, -0.6684653, -0.1460031, 0.376459, 0.8989212, 1.421383 | 0 | -1.71339 to 1.421383 | -0.179 | 10.68% / 16.44% | Zscore: To what extent were Whites included in CCG's definition of diversity? |
| ZWhites_Valued | float64 / F11.5 | — | -3.334999, -2.646044, -1.957088, -1.268133, -0.579177, 0.1097786, 0.7987342 | 1 | -3.334999 to 0.7987342 | -1.280 | 1.65% / 47.80% | Zscore: To what extent were the following racial or ethnic groups valued by CCG?-Whites |
| ZMinorities_Valued | float64 / F11.5 | — | — | 0 | -4.480232 to 0.7129798 | -1.793 | 1.10% / 53.42% | Zscore: Value Minority Groups (MC3_2-4) |
| ZAff_Prej | float64 / F11.5 | — | — | 1 | -0.8147831 to 4.502295 | 1.286 | 41.76% / 0.27% | Zscore(FT_2) |

### Study 6

| Variable | Import type / source format | Units | Levels or distinct count | Missing | Range | Skew | Floor / ceiling | Source label |
| --- | --- | --- | --- | ---: | --- | ---: | --- | --- |
| V1 | str / A20 | — | 324 distinct; values omitted | 0 | — | — | — | ResponseID |
| V2 | str / A20 | — | 1 distinct; values omitted | 0 | — | — | — | ResponseSet |
| V3 | str / A2000 | — | 1 distinct; values omitted | 0 | — | — | — | Name |
| V4 | str / A2000 | — | 0 distinct; values omitted | 324 | — | — | — | ExternalDataReference |
| V5 | str / A2000 | — | 0 distinct; values omitted | 324 | — | — | — | Email |
| V6 | str / A2000 | — | 322 distinct; values omitted | 0 | — | — | — | IPAddress |
| V7 | str / A2000 | — | 1 distinct; values omitted | 0 | — | — | — | Status |
| V8 | datetime64[us] / DATETIME20 | — | 314 distinct; values omitted | 0 | — | — | — | StartDate |
| V9 | datetime64[us] / DATETIME20 | — | 312 distinct; values omitted | 0 | — | — | — | EndDate |
| V10 | float64 / F1.0 | — | 1 distinct; values omitted | 0 | — | — | — | Finished |
| Intro | float64 / F8.0 | — | 1 | 0 | 1 to 1 | — | 100.00% / 100.00% | Introduction Thank you for volunteering to take part in this survey! Please remember you are only... |
| IC | float64 / F8.0 | — | 1=Yes, in considering the above information, I fully and voluntarily consent to my participation in this study.; 2=No, I do not wish to participate in this study. | 0 | 1 to 1 | — | 100.00% / 100.00% | The Ohio State University Consent to Participate in Research Study Title: Workplace Environmen... |
| Age | float64 / F8.2 | years, self-report | — | 0 | 19 to 75 | 1.181 | 0.31% / 0.31% | What is your age? |
| Race | float64 / F8.0 | — | 1=Black or African-American; 2=East Asian; 3=Latino/Latina; 4=Middle Eastern; 5=Native American or First Nation; 6=Native Hawaiian or Pacific Islander; 7=South Asian; 8=White or European American; 9=Multiracial; 10=Other | 0 | 7 to 8 | -18.000 | 0.31% / 99.69% | What is your race? |
| Intro_Materials | float64 / F8.0 | — | 1 | 0 | 1 to 1 | — | 100.00% / 100.00% | In today’s study, you will read a statement describing the mission and values of an American cons... |
| CB_Materials | float64 / F8.0 | — | branch field | — | — | — | — | CCG Consulting Mission Statement New U.S. Census Bureau data suggest that America will become a... |
| CB_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| CB_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| CB_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| CB_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| MC_Materials | float64 / F8.0 | — | branch field | — | — | — | — | CCG Consulting Mission Statement New U.S. Census Bureau data suggest that America will become a... |
| MC_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| MC_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| MC_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| MC_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| AIM_Materials | float64 / F8.0 | — | branch field | — | — | — | — | CCG Consulting Mission Statement New U.S. Census Bureau data suggest that America will become a... |
| AIM_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| AIM_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| AIM_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| AIM_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| EMC_Materials | float64 / F8.0 | — | branch field | — | — | — | — | CCG Consulting Mission Statement New U.S. Census Bureau data suggest that America will become a... |
| EMC_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| EMC_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| EMC_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| EMC_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| Pic_Male | float64 / F8.0 | — | 1 | 142 | 1 to 1 | — | 100.00% / 100.00% | Employee Photo: Jermaine Robinson |
| Prompt_Male | float64 / F8.0 | — | 1 | 142 | 1 to 1 | — | 100.00% / 100.00% | Imagine you have just been hired by CCG and it is your first day on the job. As soon as you arriv... |
| FR_Male | str / A2000 | — | 180 distinct | 144 | — | — | — | Now, we would like you to spend a few minutes writing about your expectations of working at CCG.... |
| Time_Male_1 | float64 / F8.2 | seconds | — | 142 | 0 to 139.078 | 4.261 | 0.55% / 0.55% | Timing-First Click |
| Time_Male_2 | float64 / F8.2 | seconds | — | 142 | 0 to 645.565 | 1.879 | 0.55% / 0.55% | Timing-Last Click |
| Time_Male_3 | float64 / F8.2 | seconds | — | 142 | 2.377 to 720.615 | 1.936 | 0.55% / 0.55% | Timing-Page Submit |
| Time_Male_4 | float64 / F8.2 | clicks | — | 142 | 0 to 56 | 4.958 | 0.55% / 0.55% | Timing-Click Count |
| M_IA_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| M_IA_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| M_IA_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| M_IA_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| M_IA_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| M_IA_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| M_IA_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| M_IA_8 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| M_IA_9 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| M_IA_10 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| M_IA_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| M_IA_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| M_IA_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| M_IA_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| M_BECUT_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I think I w… |
| M_BECUT_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I think tha… |
| M_BECUT_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I think oth… |
| M_BECUT_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-Working at … |
| M_BECUT_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-CCG seems l… |
| M_BECUT_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-CCG would b… |
| M_BECUT_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I feel incl… |
| M_BECUT_8 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-My group is… |
| M_BECUT_9 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I am readin… |
| M_BECUT_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| M_BECUT_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| M_BECUT_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| M_BECUT_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| M_GPE_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jermaine at CCG, please indicate the extent to...-I believe we… |
| M_GPE_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jermaine at CCG, please indicate the extent to...-I believe we… |
| M_GPE_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jermaine at CCG, please indicate the extent to...-I believe we… |
| M_GPE_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jermaine at CCG, please indicate the extent to...-I believe we… |
| M_GPE_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| M_GPE_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| M_GPE_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| M_GPE_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| M_PRS_1 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Job promoti… |
| M_PRS_2 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Power and i… |
| M_PRS_3 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Bonuses and… |
| M_PRS_4 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Mentoring o… |
| M_PRS_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| M_PRS_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| M_PRS_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| M_PRS_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| Pic_Female | float64 / F8.0 | — | 1 | 182 | 1 to 1 | — | 100.00% / 100.00% | Employee Photo: Keisha Jones |
| Prompt_Female | float64 / F8.0 | — | 1 | 182 | 1 to 1 | — | 100.00% / 100.00% | Imagine you have just been hired by CCG and it is your first day on the job. As soon as you arriv... |
| FR_Female | str / A2000 | — | 142 distinct | 182 | — | — | — | Now, we would like you to spend a few minutes writing about your expectations of working at CCG.... |
| Time_Female_1 | float64 / F8.2 | seconds | — | 182 | 0 to 795.243 | 6.366 | 0.70% / 0.70% | Timing-First Click |
| Time_Female_2 | float64 / F8.2 | seconds | — | 182 | 0 to 2125.872 | 5.371 | 0.70% / 0.70% | Timing-Last Click |
| Time_Female_3 | float64 / F8.2 | seconds | — | 182 | 4.366 to 2222.279 | 5.288 | 0.70% / 0.70% | Timing-Page Submit |
| Time_Female_4 | float64 / F8.2 | clicks | — | 182 | 0 to 35 | 2.974 | 0.70% / 0.70% | Timing-Click Count |
| F_IA_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| F_IA_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| F_IA_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| F_IA_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| F_IA_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| F_IA_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| F_IA_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| F_IA_8 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| F_IA_9 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| F_IA_10 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| F_IA_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| F_IA_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| F_IA_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| F_IA_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| F_BECUT_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I think I w… |
| F_BECUT_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I think tha… |
| F_BECUT_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I think oth… |
| F_BECUT_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-Working at … |
| F_BECUT_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-CCG seems l… |
| F_BECUT_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-CCG would b… |
| F_BECUT_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I feel incl… |
| F_BECUT_8 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-My group is… |
| F_BECUT_9 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I am readin… |
| F_BECUT_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| F_BECUT_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| F_BECUT_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| F_BECUT_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| F_GPE_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Keisha at CCG, please indicate the extent to wh...-I believe w… |
| F_GPE_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Keisha at CCG, please indicate the extent to wh...-I believe w… |
| F_GPE_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Keisha at CCG, please indicate the extent to wh...-I believe w… |
| F_GPE_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Keisha at CCG, please indicate the extent to wh...-I believe w… |
| F_GPE_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| F_GPE_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| F_GPE_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| F_GPE_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| F_PRS_1 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Job promoti… |
| F_PRS_2 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Power and i… |
| F_PRS_3 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Bonuses and… |
| F_PRS_4 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Mentoring o… |
| F_PRS_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| F_PRS_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| F_PRS_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| F_PRS_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| Intro_MC | float64 / F8.0 | — | 1 | 0 | 1 to 1 | — | 100.00% / 100.00% | The following questions test your memory of today's study. |
| Manip_Time_1 | float64 / F8.2 | seconds | — | 0 | 0 to 294.839 | 11.758 | 3.40% / 0.31% | Timing-First Click |
| Manip_Time_2 | float64 / F8.2 | seconds | — | 0 | 0 to 339.005 | 4.579 | 3.40% / 0.31% | Timing-Last Click |
| Manip_Time_3 | float64 / F8.2 | seconds | — | 0 | 2.782 to 370.351 | 4.450 | 0.31% / 0.31% | Timing-Page Submit |
| Manip_Time_4 | float64 / F8.2 | clicks | — | 0 | 0 to 49 | 3.418 | 3.40% / 0.31% | Timing-Click Count |
| Intro_Mod | float64 / F8.0 | — | 1 | 0 | 1 to 1 | — | 100.00% / 100.00% | Finally, we would like to ask some questions about you and your worldviews.Please be honest and t... |
| NTB_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Slightly Disagree; 4=Neither Agree nor Disagree; 5=Slightly Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -0.200 | 8.02% / 5.56%† | The following questions ask about you and your life experiences. Please indicate your answers in...-I have a str… |
| NTB_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Slightly Disagree; 4=Neither Agree nor Disagree; 5=Slightly Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -1.143 | 4.01% / 9.88%† | The following questions ask about you and your life experiences. Please indicate your answers in...-I want other… |
| NTB_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Slightly Disagree; 4=Neither Agree nor Disagree; 5=Slightly Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | 0.445 | 11.73% / 4.94%† | The following questions ask about you and your life experiences. Please indicate your answers in...-If other peo… |
| NTB_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Slightly Disagree; 4=Neither Agree nor Disagree; 5=Slightly Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | 0.078 | 10.19% / 6.79%† | The following questions ask about you and your life experiences. Please indicate your answers in...-My feelings … |
| LEI_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | 0.568 | 15.12% / 4.01%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-Overall, my… |
| LEI_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | 0.022 | 11.42% / 6.17%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-In general,… |
| LEI_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | 0.311 | 14.81% / 3.70%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-My destiny … |
| LEI_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | 0.670 | 15.12% / 5.86%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-My racial/e… |
| LEI_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -0.213 | 8.64% / 5.56%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-I have a st… |
| LEI_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -0.131 | 9.26% / 4.01%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-I have a st… |
| LEI_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -0.024 | 13.58% / 5.86%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-My racial/e… |
| LEI_8 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | 0.836 | 13.89% / 3.70%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-My racial/e… |
| RWA_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | 0.304 | 26.85% / 4.63%† | Please indicate the extent to which you agree or disagree with the following statements.-The facts on crime, sex… |
| RWA_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | 0.528 | 30.86% / 4.01%† | Please indicate the extent to which you agree or disagree with the following statements.-Our country will be gre… |
| RWA_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | 1.089 | 35.19% / 4.94%† | Please indicate the extent to which you agree or disagree with the following statements.-Atheists and others who… |
| RWA_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | 0.798 | 24.69% / 4.94%† | Please indicate the extent to which you agree or disagree with the following statements.-A lot of our rules rega… |
| RWA_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | 0.503 | 30.56% / 4.32%† | Please indicate the extent to which you agree or disagree with the following statements.-There are many radical,… |
| RWA_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | 0.568 | 35.49% / 2.47%† | Please indicate the extent to which you agree or disagree with the following statements.-The situation in our co… |
| RWA_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | 1.242 | 39.81% / 2.16%† | Please indicate the extent to which you agree or disagree with the following statements.-Everyone should have th… |
| RWA_8 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | 1.632 | 45.68% / 1.54%† | Please indicate the extent to which you agree or disagree with the following statements.-A woman's place should … |
| RWA_9 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | 0.480 | 32.41% / 3.70%† | Please indicate the extent to which you agree or disagree with the following statements.-The only way our countr… |
| RWA_10 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | 1.138 | 31.48% / 3.70%† | Please indicate the extent to which you agree or disagree with the following statements.-Our country needs free … |
| RWA_11 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | 1.312 | 38.89% / 5.56%† | Please indicate the extent to which you agree or disagree with the following statements.-There is nothing wrong … |
| RWA_12 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -0.009 | 12.65% / 7.10%† | Please indicate the extent to which you agree or disagree with the following statements.-Obedience and respect f… |
| Intro_SES | float64 / F8.0 | — | 1 | 0 | 1 to 1 | — | 100.00% / 100.00% | Think of this ladder as representing where people stand in the United States.At the TOP of the la... |
| SES_1 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7, 8, 9 | 0 | 1 to 9 | -0.102 | 1.85% / 0.62% | Where would you place yourself on this ladder?Please indicate the rung where you think you stand...-Rung |
| Education | float64 / F8.0 | — | 1=Some high school; 2=High school graduate; 3=Some community/junior college; 4=Community/junior college graduate; 5=Some 4-year college/university; 6=4-year college/university graduate; 7=Some graduate/professional school; 8=Master's degree completed (M.A., M.S., M.Ed., etc.); 9=Doctorate degree completed (M.D., Ph.D., J.D., etc.) | 0 | 1 to 9 | -0.185 | 0.93% / 1.85% | What is the highest education level you have completed? |
| PI_1 | float64 / F8.0 | — | 1=Liberal; 2=Conservative; 3=Neither | 0 | 1 to 3 | 0.694 | 53.40% / 18.52% | Please indicate whether you self-identify as politically liberal, conservative, or neither. |
| PI_2 | float64 / F8.0 | response points | 1=Slightly; 2=Moderately; 3=Strongly | 0 | 1 to 3 | -0.037 | 25.00% / 27.47%† | Please indicate how strongly you identify as Liberal, Conservative, or neither. |
| Language | float64 / F8.0 | — | 1=Yes; 2=No | 0 | 1 to 2 | 18.000 | 99.69% / 0.31% | Is English your first or primary language? |
| Demographics_Time_1 | float64 / F8.2 | seconds | — | 0 | 0.48 to 131.224 | 7.091 | 0.31% / 0.31% | Timing-First Click |
| Demographics_Time_2 | float64 / F8.2 | seconds | — | 0 | 5.173 to 641.933 | 11.907 | 0.31% / 0.31% | Timing-Last Click |
| Demographics_Time_3 | float64 / F8.2 | seconds | — | 0 | 6.892 to 643.047 | 10.901 | 0.31% / 0.31% | Timing-Page Submit |
| Demographics_Time_4 | float64 / F8.2 | clicks | — | 0 | 1 to 48 | 4.025 | 0.31% / 0.31% | Timing-Click Count |
| Intro_End | float64 / F8.0 | — | 1 | 0 | 1 to 1 | — | 100.00% / 100.00% | Thank you for your participation. You have reached the end of the study. |
| Confusion | str / A2000 | — | 70 distinct | 41 | — | — | — | Did you experience any confusion at any time during the study, or have any difficulty with any pa... |
| Comments | str / A2000 | — | 110 distinct | 46 | — | — | — | Do you have any other comments you would like to share with the researchers? |
| End | float64 / F8.0 | — | 1 | 0 | 1 to 1 | — | 100.00% / 100.00% | After submitting this page, you will be redirected to a new survey which will provide details for... |
| LocationLatitude | str / A2000 | — | 302 distinct; values omitted | 0 | — | — | — | LocationLatitude |
| LocationLongitude | str / A2000 | — | 302 distinct; values omitted | 0 | — | — | — | LocationLongitude |
| LocationAccuracy | str / A2000 | — | 1 distinct | 0 | — | — | — | LocationAccuracy |
| IA_1 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.687 | 25.93% / 1.85% | — |
| IA_2 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.515 | 21.91% / 2.47% | — |
| IA_3 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.313 | 22.53% / 1.54% | — |
| IA_4 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 1.117 | 18.52% / 1.85% | — |
| IA_5 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.698 | 15.74% / 2.16% | — |
| IA_6 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -1.191 | 2.47% / 17.59% | — |
| IA_7 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.848 | 2.78% / 12.04% | — |
| IA_8 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -1.309 | 1.54% / 25.31% | — |
| IA_9 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 1.179 | 33.64% / 3.09% | — |
| IA_10 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 1.240 | 35.80% / 1.85% | — |
| BECUT_1 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.536 | 21.30% / 4.94% | — |
| BECUT_2 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 1.138 | 24.38% / 2.47% | — |
| BECUT_3 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.606 | 20.68% / 4.01% | — |
| BECUT_4 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.778 | 29.01% / 7.41% | — |
| BECUT_5 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 1.141 | 24.07% / 2.16% | — |
| BECUT_6 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 1.133 | 19.44% / 2.78% | — |
| BECUT_7 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.847 | 5.86% / 20.37% | — |
| BECUT_8 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.747 | 7.41% / 18.83% | — |
| Att_Check_1 | float64 / F8.2 | — | 0, 1 | 0 | 0 to 1 | 4.033 | 94.75% / 5.25% | — |
| PRS_1 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.739 | 2.78% / 7.41% | — |
| PRS_2 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.369 | 4.63% / 6.48% | — |
| PRS_3 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.603 | 2.47% / 9.26% | — |
| PRS_4 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.782 | 3.40% / 10.19% | — |
| GPE_1 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -1.446 | 0.62% / 26.23% | — |
| GPE_2 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -1.513 | 0.93% / 27.47% | — |
| GPE_3 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -1.371 | 0.31% / 28.09% | — |
| GPE_4 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -1.351 | 0.31% / 26.54% | — |
| Race_Check | float64 / F8.2 | — | 0, 1 | 0 | 0 to 1 | 18.000 | 99.69% / 0.31% | Race Check |
| T_Gender_Check | float64 / F8.2 | — | 0, 1 | 0 | 0 to 1 | 7.899 | 98.46% / 1.54% | Target Gender Check |
| T_Race_Check | float64 / F8.2 | — | 0, 1 | 0 | 0 to 1 | 2.486 | 88.89% / 11.11% | Target Race Check |
| Status_Check | float64 / F8.2 | — | 0, 1 | 0 | 0 to 1 | 3.184 | 92.28% / 7.72% | Status Threat Check |
| IA | float64 / F8.2 | — | — | 0 | 1 to 7 | 0.489 | 8.95% / 0.62% | Negative Emotions |
| BECUT | float64 / F8.2 | — | — | 0 | 1 to 7 | 0.750 | 10.19% / 0.31% | Bias Expectations |
| Belong | float64 / F8.2 | — | — | 0 | 1 to 7 | -0.834 | 5.25% / 14.81% | Belonging |
| PRS | float64 / F8.2 | — | — | 0 | 1 to 7 | -0.724 | 2.16% / 4.01% | Advancement Opportunities |
| GPE | float64 / F8.2 | — | — | 0 | 1 to 7 | -1.329 | 0.31% / 21.91% | Group Performance Expectations |
| NTB | float64 / F8.2 | — | — | 0 | 1 to 7 | -0.127 | 2.47% / 1.85% | Need to Belong |
| LEI | float64 / F8.2 | — | — | 0 | 1 to 7 | 0.034 | 4.01% / 0.93% | Level of Ethnic ID |
| RWA | float64 / F8.2 | — | — | 0 | 1 to 7 | 0.408 | 6.79% / 0.31% | Right-Wing Authoritarianism |
| Conservatism | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.370 | 17.59% / 6.79% | — |
| GPE_r | float64 / F8.2 | — | — | 0 | 1 to 7 | 1.329 | 21.91% / 0.31% | — |
| Belong_r | float64 / F8.2 | — | — | 0 | 1 to 7 | 0.834 | 14.81% / 5.25% | — |
| filter_$ | float64 / F1.0 | — | 0=Not Selected; 1=Selected | 0 | 0 to 1 | -2.025 | 14.51% / 85.49% | Master_Outlier = 0 (FILTER) |
| ID | float64 / F8.2 | — | 324 distinct; values omitted | 0 | — | — | — | ID |
| FR | str / A1232 | — | 322 distinct | 2 | — | — | — | — |
| WC | float64 / F3.0 | — | — | 0 | 0 to 216 | 0.912 | 0.62% / 0.31% | — |
| Analytic | float64 / F31.15 | — | — | 0 | 0 to 99 | 0.139 | 0.62% / 1.23% | — |
| Clout | float64 / F31.15 | — | — | 0 | 0 to 99 | 0.087 | 0.62% / 0.31% | — |
| Authentic | float64 / F31.15 | — | — | 0 | 0 to 99 | 0.750 | 0.62% / 0.62% | — |
| Tone | float64 / F31.15 | — | — | 0 | 0 to 99 | -1.771 | 0.62% / 48.46% | — |
| WPS | float64 / F31.15 | — | — | 0 | 0 to 69 | 2.065 | 0.62% / 0.31% | — |
| Sixltr | float64 / F31.15 | — | — | 0 | 0 to 100 | 2.831 | 3.40% / 0.31% | — |
| Dic | float64 / F31.15 | — | — | 0 | 0 to 100 | -6.865 | 0.62% / 4.32% | — |
| function | float64 / F31.15 | — | — | 0 | 0 to 100 | -2.184 | 0.93% / 0.62% | — |
| pronoun | float64 / F31.15 | — | — | 0 | 0 to 50 | -0.018 | 3.09% / 0.31% | — |
| ppron | float64 / F31.15 | — | — | 0 | 0 to 33.33 | 0.338 | 3.70% / 0.31% | — |
| i | float64 / F31.15 | — | — | 0 | 0 to 33.33 | 1.104 | 5.25% / 0.31% | — |
| we | float64 / F32.15 | — | — | 0 | 0 to 15 | 2.456 | 54.63% / 0.31% | — |
| you | float64 / F31.15 | — | — | 0 | 0 to 4.65 | 3.955 | 90.12% / 0.31% | — |
| shehe | float64 / F31.15 | — | — | 0 | 0 to 14.29 | 2.118 | 40.43% / 0.62% | — |
| they | float64 / F31.15 | — | — | 0 | 0 to 5.88 | 1.960 | 67.90% / 0.31% | — |
| ipron | float64 / F31.15 | — | — | 0 | 0 to 25 | 0.982 | 10.49% / 0.31% | — |
| article | float64 / F31.15 | — | — | 0 | 0 to 29.41 | 1.480 | 8.02% / 0.31% | — |
| prep | float64 / F31.15 | — | — | 0 | 0 to 33.33 | -0.398 | 2.78% / 0.31% | — |
| auxverb | float64 / F31.15 | — | — | 0 | 0 to 33.33 | 0.294 | 3.09% / 0.31% | — |
| adverb | float64 / F31.15 | — | — | 0 | 0 to 50 | 5.652 | 17.28% / 0.31% | — |
| conj | float64 / F31.15 | — | — | 0 | 0 to 25 | 0.485 | 7.10% / 0.31% | — |
| negate | float64 / F31.15 | — | — | 0 | 0 to 100 | 11.251 | 53.09% / 0.62% | — |
| verb | float64 / F31.15 | — | — | 0 | 0 to 66.67 | 0.765 | 2.47% / 0.31% | — |
| adj | float64 / F31.15 | — | — | 0 | 0 to 20 | 0.639 | 8.33% / 0.31% | — |
| compare | float64 / F31.15 | — | — | 0 | 0 to 20 | 1.162 | 21.30% / 0.31% | — |
| interrog | float64 / F31.15 | — | — | 0 | 0 to 8.11 | 1.988 | 58.64% / 0.31% | — |
| number | float64 / F32.15 | — | — | 0 | 0 to 14.29 | 5.964 | 79.01% / 0.31% | — |
| quant | float64 / F31.15 | — | — | 0 | 0 to 33.33 | 4.961 | 28.40% / 0.31% | — |
| affect | float64 / F31.15 | — | — | 0 | 0 to 100 | 8.292 | 4.01% / 0.31% | — |
| posemo | float64 / F31.15 | — | — | 0 | 0 to 100 | 8.214 | 5.86% / 0.31% | — |
| negemo | float64 / F31.15 | — | — | 0 | 0 to 6.67 | 2.442 | 74.07% / 0.31% | — |
| anx | float64 / F31.15 | — | — | 0 | 0 to 5.08 | 3.712 | 86.11% / 0.31% | — |
| anger | float64 / F31.15 | — | — | 0 | 0 to 4.26 | 5.865 | 94.14% / 0.31% | — |
| sad | float64 / F31.15 | — | 0, 0.62, 0.63, 0.65, 1.16, 1.23, 1.43, 2.13, 2.78 | 0 | 0 to 2.78 | 7.716 | 97.22% / 0.31% | — |
| social | float64 / F31.15 | — | — | 0 | 0 to 30 | 0.535 | 4.63% / 0.31% | — |
| family | float64 / F4.2 | — | 0, 1.41, 1.56, 1.69, 3.45 | 0 | 0 to 3.45 | 11.169 | 98.77% / 0.31% | — |
| friend | float64 / F32.15 | — | — | 0 | 0 to 7.14 | 3.615 | 82.72% / 0.31% | — |
| female | float64 / F31.15 | — | — | 0 | 0 to 10 | 2.551 | 74.07% / 0.31% | — |
| male | float64 / F31.15 | — | — | 0 | 0 to 14.29 | 2.972 | 64.20% / 0.62% | — |
| cogproc | float64 / F31.15 | — | — | 0 | 0 to 100 | 3.532 | 2.47% / 0.31% | — |
| insight | float64 / F31.15 | — | — | 0 | 0 to 33.33 | 2.545 | 10.80% / 0.31% | — |
| cause | float64 / F31.15 | — | — | 0 | 0 to 10.64 | 1.408 | 42.59% / 0.31% | — |
| discrep | float64 / F31.15 | — | — | 0 | 0 to 24 | 1.169 | 16.05% / 0.31% | — |
| tentat | float64 / F31.15 | — | — | 0 | 0 to 20 | 1.738 | 30.56% / 0.31% | — |
| certain | float64 / F31.15 | — | — | 0 | 0 to 100 | 14.155 | 41.67% / 0.31% | — |
| differ | float64 / F31.15 | — | — | 0 | 0 to 12.5 | 0.763 | 25.31% / 0.31% | — |
| percept | float64 / F31.15 | — | — | 0 | 0 to 14.29 | 1.294 | 25.93% / 0.31% | — |
| see | float64 / F31.15 | — | — | 0 | 0 to 7.5 | 1.705 | 55.25% / 0.31% | — |
| hear | float64 / F31.15 | — | — | 0 | 0 to 10.53 | 7.325 | 86.42% / 0.31% | — |
| feel | float64 / F32.15 | — | — | 0 | 0 to 8 | 1.875 | 59.26% / 0.31% | — |
| bio | float64 / F31.15 | — | — | 0 | 0 to 6.67 | 3.078 | 78.09% / 0.62% | — |
| body | float64 / F31.15 | — | — | 0 | 0 to 5.88 | 4.363 | 89.20% / 0.31% | — |
| health | float64 / F31.15 | — | — | 0 | 0 to 6.67 | 6.660 | 92.28% / 0.62% | — |
| sexual | float64 / F31.15 | — | 0, 0.71, 0.84, 1.01, 1.82, 2.2 | 0 | 0 to 2.2 | 9.938 | 98.46% / 0.31% | — |
| ingest | float64 / F31.15 | — | 0, 0.61, 0.93, 0.94, 1.16, 1.49, 1.64, 1.79 | 0 | 0 to 1.79 | 7.549 | 97.84% / 0.31% | — |
| drives | float64 / F31.15 | — | — | 0 | 0 to 100 | 5.937 | 3.09% / 0.31% | — |
| affiliation | float64 / F31.15 | — | — | 0 | 0 to 25 | 1.965 | 28.70% / 0.31% | — |
| achieve | float64 / F31.15 | — | — | 0 | 0 to 15.38 | 0.587 | 8.64% / 0.31% | — |
| power | float64 / F31.15 | — | — | 0 | 0 to 11.48 | 1.420 | 35.19% / 0.31% | — |
| reward | float64 / F32.15 | — | — | 0 | 0 to 100 | 12.126 | 27.16% / 0.31% | — |
| risk | float64 / F31.15 | — | — | 0 | 0 to 3.57 | 3.320 | 85.49% / 0.31% | — |
| focuspast | float64 / F32.15 | — | — | 0 | 0 to 16.42 | 4.474 | 66.05% / 0.31% | — |
| focuspresent | float64 / F31.15 | — | — | 0 | 0 to 66.67 | 2.192 | 2.47% / 0.31% | — |
| focusfuture | float64 / F31.15 | — | — | 0 | 0 to 11.76 | 1.854 | 42.90% / 0.31% | — |
| relativ | float64 / F31.15 | — | — | 0 | 0 to 33.33 | 0.759 | 10.19% / 0.31% | — |
| motion | float64 / F32.15 | — | — | 0 | 0 to 6.98 | 1.534 | 56.17% / 0.31% | — |
| space | float64 / F31.15 | — | — | 0 | 0 to 33.33 | 2.052 | 11.73% / 0.31% | — |
| time | float64 / F31.15 | — | — | 0 | 0 to 7.74 | 1.078 | 45.37% / 0.31% | — |
| work | float64 / F31.15 | — | — | 0 | 0 to 25 | 0.512 | 5.56% / 0.31% | — |
| leisure | float64 / F31.15 | — | — | 0 | 0 to 11.11 | 5.047 | 78.09% / 0.31% | — |
| home | float64 / F4.2 | — | 0, 1.41, 1.79, 2.33, 3.45 | 0 | 0 to 3.45 | 10.389 | 98.77% / 0.31% | — |
| money | float64 / F31.15 | — | — | 0 | 0 to 6.67 | 6.802 | 91.67% / 0.31% | — |
| relig | float64 / F31.15 | — | — | 0 | 0 to 3.64 | 6.519 | 94.75% / 0.31% | — |
| death | float64 / F4.2 | — | 0, 0.92 | 0 | 0 to 0.92 | 18.000 | 99.69% / 0.31% | — |
| informal | float64 / F31.15 | — | — | 0 | 0 to 25 | 9.591 | 69.44% / 0.31% | — |
| swear | float64 / F31.15 | — | 0, 0.71, 1.06, 1.1, 1.19, 1.22 | 0 | 0 to 1.22 | 8.205 | 98.46% / 0.31% | — |
| netspeak | float64 / F4.2 | — | 0, 0.53, 0.83, 0.9, 0.93, 1.41, 1.47, 1.72, 1.79, 1.92, 3.23 | 0 | 0 to 3.23 | 6.927 | 96.60% / 0.31% | — |
| assent | float64 / F31.15 | — | — | 0 | 0 to 25 | 13.156 | 91.67% / 0.31% | — |
| nonflu | float64 / F31.15 | — | — | 0 | 0 to 5.88 | 3.068 | 81.79% / 0.31% | — |
| filler | float64 / F4.2 | — | 0, 0.71, 2.13 | 0 | 0 to 2.13 | 15.919 | 99.38% / 0.31% | — |
| AllPunc | float64 / F31.15 | — | — | 0 | 0 to 42.86 | 1.451 | 4.32% / 0.31% | — |
| Period | float64 / F31.15 | — | — | 0 | 0 to 28.57 | 1.695 | 6.17% / 0.31% | — |
| Comma | float64 / F31.15 | — | — | 0 | 0 to 13.33 | 1.278 | 41.98% / 0.31% | — |
| Colon | float64 / F1.0 | — | 0 | 0 | 0 to 0 | — | 100.00% / 100.00% | — |
| SemiC | float64 / F4.2 | — | 0, 0.5, 1.22, 1.79, 1.8 | 0 | 0 to 1.8 | 10.292 | 98.77% / 0.31% | — |
| QMark | float64 / F4.2 | — | 0, 0.62, 0.71, 0.93, 1.52 | 0 | 0 to 1.52 | 10.706 | 98.77% / 0.31% | — |
| Exclam | float64 / F4.2 | — | 0, 0.62, 0.71, 0.76, 0.79, 1.85, 5, 5.56 | 0 | 0 to 5.56 | 11.322 | 97.84% / 0.31% | — |
| Dash | float64 / F31.15 | — | — | 0 | 0 to 5.95 | 4.443 | 88.27% / 0.31% | — |
| Quote | float64 / F4.2 | — | — | 0 | 0 to 3.85 | 5.790 | 95.68% / 0.31% | — |
| Apostro | float64 / F31.15 | — | — | 0 | 0 to 14.29 | 2.689 | 60.19% / 0.31% | — |
| Parenth | float64 / F31.15 | — | 0, 1.06, 1.2, 1.46, 1.89, 2.47, 3.36, 3.67 | 0 | 0 to 3.67 | 8.338 | 97.84% / 0.31% | — |
| OtherP | float64 / F31.15 | — | 0, 1.03, 1.06, 1.1, 1.24, 1.35, 1.69, 3.57, 6.67 | 0 | 0 to 6.67 | 11.641 | 97.53% / 0.31% | — |
| Diversity | float64 / F40.0 | — | 1=CB; 2=MC; 3=AIM; 4=EMC | 0 | 1 to 4 | -0.024 | 24.07% / 24.38% | Diversity |
| D_MCCB | float64 / F8.2 | — | 0, 1 | 0 | 0 to 1 | 1.218 | 75.93% / 24.07% | Diversity (MC vs CB) |
| D_MCAIM | float64 / F8.2 | — | 0, 1 | 0 | 0 to 1 | 1.067 | 73.46% / 26.54% | Diversity (MC vs AIM) |
| D_MCEMC | float64 / F8.2 | — | 0, 1 | 0 | 0 to 1 | 1.199 | 75.62% / 24.38% | Diversity (MC vs EMC) |
| Gender | float64 / F8.0 | — | -0.5, 0.5 | 0 | -0.5 to 0.5 | 0.250 | 56.17% / 43.83% | -0.5 = Male, 0.5 = Female |
| Att_1 | float64 / F8.0 | — | 1=Male; 2=Female | 1 | 1 to 2 | 0.244 | 56.04% / 43.96% | What was the gender of the coworker you were asked to imagine working with at CCG? |
| Att_2 | float64 / F8.0 | — | 1=Black; 2=White; 3=Asian; 4=Hispanic/Latino(a) | 0 | 1 to 4 | 4.132 | 88.89% / 0.93% | What was the race of the coworker you were asked to imagine working with at CCG? |
| Att_3 | float64 / F8.0 | — | 1=Whites; 2=Racial minorities | 0 | 1 to 2 | -3.184 | 7.72% / 92.28% | According to CCG’s statement, which racial group is the primary contributor to the population gro... |
| Master_Outlier | float64 / F8.2 | — | 0, 1 | 0 | 0 to 1 | 2.025 | 85.49% / 14.51% | — |
| GD_Valued | float64 / F8.0 | response points | 1–7 as recoded; stale embedded Qualtrics codes | 0 | 1 to 7 | -1.755 | 4.01% / 52.78%† | To what extent were group differences valued at CCG? |
| GD_Acknowledged | float64 / F8.0 | response points | 1=Not at all (1); 2=(2); 3=(3); 4=(4); 5=(5); 6=(6); 7=Extremely (7) | 0 | 1 to 7 | -1.317 | 4.63% / 42.28%† | To what extent were individual characteristics (race, ethnicity, etc.) acknowledged or noticed at... |
| Whites_Included | float64 / F8.0 | response points | 1=Not at all (1); 2=(2); 3=(3); 4=(4); 5=(5); 6=(6); 7=Extremely (7) | 0 | 1 to 7 | -0.296 | 14.81% / 17.59%† | To what extent were Whites included in CCG's definition of diversity? |
| ZNegEmot | float64 / F11.5 | — | — | 0 | -1.439686 to 3.086106 | 0.489 | 8.95% / 0.62% | Zscore: Negative Emotions |
| ZBECUT | float64 / F11.5 | — | — | 0 | -1.285414 to 2.91315 | 0.750 | 10.19% / 0.31% | Zscore: Bias Expectations |
| ZBelong | float64 / F11.5 | — | — | 0 | -2.326536 to 1.204132 | -0.834 | 5.25% / 14.81% | Zscore: Belonging |
| ZBelong_r | float64 / F11.5 | — | — | 0 | -1.204132 to 2.326536 | 0.834 | 14.81% / 5.25% | Zscore(Belong_r) |
| ZPRS | float64 / F11.5 | — | — | 0 | -3.089223 to 1.870884 | -0.724 | 2.16% / 4.01% | Zscore: Advancement Opportunities |
| ZGPE | float64 / F11.5 | — | — | 0 | -4.54937 to 1.116213 | -1.329 | 0.31% / 21.91% | Zscore: Group Performance Expectations |
| ZGPE_r | float64 / F11.5 | — | — | 0 | -1.116213 to 4.54937 | 1.329 | 21.91% / 0.31% | Zscore(GPE_r) |
| ZNTB | float64 / F11.5 | — | — | 0 | -2.291676 to 2.15445 | -0.127 | 2.47% / 1.85% | Zscore: Need to Belong |
| ZLEI | float64 / F11.5 | — | — | 0 | -1.932087 to 2.617166 | 0.034 | 4.01% / 0.93% | Zscore: Level of Ethnic ID |
| ZRWA | float64 / F11.5 | — | — | 0 | -1.366727 to 3.142892 | 0.408 | 6.79% / 0.31% | Zscore: Right-Wing Authoritarianism |
| ZConservatism | float64 / F11.5 | — | -1.290781, -0.7607264, -0.2306719, 0.2993826, 0.8294372, 1.359492, 1.889546 | 0 | -1.290781 to 1.889546 | 0.370 | 17.59% / 6.79% | Zscore(Conservatism) |
| CBvsMC | float64 / F8.2 | — | -0.5, 0.5 | 165 | -0.5 to 0.5 | -0.038 | 49.06% / 50.94% | CBvsMC |
| ZGD_Valued | float64 / F11.5 | — | -3.180036, -2.536481, -1.892926, -1.249371, -0.6058158, 0.03773934, 0.6812945 | 0 | -3.180036 to 0.6812945 | -1.755 | 4.01% / 52.78% | Zscore: To what extent were group differences valued at CCG? |
| ZGD_Acknowledged | float64 / F11.5 | — | -2.738029, -2.145033, -1.552038, -0.9590423, -0.3660467, 0.2269489, 0.8199445 | 0 | -2.738029 to 0.8199445 | -1.317 | 4.63% / 42.28% | Zscore: To what extent were individual characteristics (race, ethnicity, etc.) acknowledged or noticed at... |
| ZWhites_Included | float64 / F11.5 | — | -1.657612, -1.159406, -0.6611995, -0.1629934, 0.3352127, 0.8334189, 1.331625 | 0 | -1.657612 to 1.331625 | -0.296 | 14.81% / 17.59% | Zscore: To what extent were Whites included in CCG's definition of diversity? |

### Study 6p

| Variable | Import type / source format | Units | Levels or distinct count | Missing | Range | Skew | Floor / ceiling | Source label |
| --- | --- | --- | --- | ---: | --- | ---: | --- | --- |
| V1 | str / A20 | — | 123 distinct; values omitted | 0 | — | — | — | ResponseID |
| V2 | str / A20 | — | 1 distinct; values omitted | 0 | — | — | — | ResponseSet |
| V3 | str / A2000 | — | 1 distinct; values omitted | 0 | — | — | — | Name |
| V4 | str / A2000 | — | 0 distinct; values omitted | 123 | — | — | — | ExternalDataReference |
| V5 | str / A2000 | — | 0 distinct; values omitted | 123 | — | — | — | Email |
| V6 | str / A2000 | — | 123 distinct; values omitted | 0 | — | — | — | IPAddress |
| V7 | str / A2000 | — | 1 distinct; values omitted | 0 | — | — | — | Status |
| V8 | datetime64[us] / DATETIME20 | — | 121 distinct; values omitted | 0 | — | — | — | StartDate |
| V9 | datetime64[us] / DATETIME20 | — | 121 distinct; values omitted | 0 | — | — | — | EndDate |
| V10 | float64 / F1.0 | — | 1 distinct; values omitted | 0 | — | — | — | Finished |
| Intro | float64 / F8.0 | — | 1 | 0 | 1 to 1 | — | 100.00% / 100.00% | Introduction Thank you for volunteering to take part in this survey! Please remember you are only... |
| IC | float64 / F8.0 | — | 1=Yes, in considering the above information, I fully and voluntarily consent to my participation in this study.; 2=No, I do not wish to participate in this study. | 0 | 1 to 1 | — | 100.00% / 100.00% | The Ohio State University Consent to Participate in Research Study Title: Workplace Environmen... |
| Age | float64 / F8.2 | years, self-report | — | 0 | 18 to 75 | 1.019 | 0.81% / 0.81% | What is your age? |
| Race | float64 / F8.0 | — | 1=Black or African-American; 2=East Asian; 3=Latino/Latina; 4=Middle Eastern; 5=Native American or First Nation; 6=Native Hawaiian or Pacific Islander; 7=South Asian; 8=White or European American; 9=Multiracial; 10=Other | 0 | 8 to 9 | 11.091 | 99.19% / 0.81% | What is your race? |
| Intro_Materials | float64 / F8.0 | — | 1 | 0 | 1 to 1 | — | 100.00% / 100.00% | In today’s study, you will read a statement describing the mission and values of an American cons... |
| CB_Materials | float64 / F8.0 | — | branch field | — | — | — | — | CCG Consulting Mission Statement New U.S. Census Bureau data suggest that America will become a... |
| CB_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| CB_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| CB_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| CB_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| MC_Materials | float64 / F8.0 | — | branch field | — | — | — | — | CCG Consulting Mission Statement New U.S. Census Bureau data suggest that America will become a... |
| MC_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| MC_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| MC_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| MC_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| AIM_Materials | float64 / F8.0 | — | branch field | — | — | — | — | CCG Consulting Mission Statement New U.S. Census Bureau data suggest that America will become a... |
| AIM_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| AIM_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| AIM_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| AIM_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| EMC_Materials | float64 / F8.0 | — | branch field | — | — | — | — | CCG Consulting Mission Statement New U.S. Census Bureau data suggest that America will become a... |
| EMC_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| EMC_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| EMC_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| EMC_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| Pic_Male | float64 / F8.0 | — | 1 | 50 | 1 to 1 | — | 100.00% / 100.00% | Employee Photo: Jermaine Robinson |
| Prompt_Male | float64 / F8.0 | — | 1 | 50 | 1 to 1 | — | 100.00% / 100.00% | Imagine you have just been hired by CCG and it is your first day on the job. As soon as you arriv... |
| FR_Male | str / A2000 | — | 72 distinct | 51 | — | — | — | Now, we would like you to spend a few minutes writing about your expectations of working at CCG.... |
| Time_Male_1 | float64 / F8.2 | seconds | — | 50 | 0 to 197.082 | 4.010 | 1.37% / 1.37% | Timing-First Click |
| Time_Male_2 | float64 / F8.2 | seconds | — | 50 | 0 to 507.756 | 2.288 | 1.37% / 1.37% | Timing-Last Click |
| Time_Male_3 | float64 / F8.2 | seconds | — | 50 | 2.453 to 518.422 | 1.663 | 1.37% / 1.37% | Timing-Page Submit |
| Time_Male_4 | float64 / F8.2 | clicks | — | 50 | 0 to 66 | 6.146 | 1.37% / 1.37% | Timing-Click Count |
| M_IA_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| M_IA_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| M_IA_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| M_IA_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| M_IA_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| M_IA_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| M_IA_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| M_IA_8 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| M_IA_9 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| M_IA_10 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| M_IA_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| M_IA_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| M_IA_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| M_IA_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| M_BECUT_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I think I w… |
| M_BECUT_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I think tha… |
| M_BECUT_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I think oth… |
| M_BECUT_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-Working at … |
| M_BECUT_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-CCG seems l… |
| M_BECUT_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-CCG would b… |
| M_BECUT_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I feel incl… |
| M_BECUT_8 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-My group is… |
| M_ATT_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I am readin… |
| M_BECUT_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| M_BECUT_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| M_BECUT_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| M_BECUT_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| M_PRS_1 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Job promoti… |
| M_PRS_2 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Power and i… |
| M_PRS_3 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Bonuses and… |
| M_PRS_4 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Mentoring o… |
| M_PRS_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| M_PRS_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| M_PRS_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| M_PRS_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| Pic_Female | float64 / F8.0 | — | 1 | 73 | 1 to 1 | — | 100.00% / 100.00% | Employee Photo: Keisha Jones |
| Prompt_Female | float64 / F8.0 | — | 1 | 73 | 1 to 1 | — | 100.00% / 100.00% | Imagine you have just been hired by CCG and it is your first day on the job. As soon as you arriv... |
| FR_Female | str / A2000 | — | 50 distinct | 73 | — | — | — | Now, we would like you to spend a few minutes writing about your expectations of working at CCG.... |
| Time_Female_1 | float64 / F8.2 | seconds | — | 73 | 0.465 to 888.232 | 7.026 | 2.00% / 2.00% | Timing-First Click |
| Time_Female_2 | float64 / F8.2 | seconds | — | 73 | 0.607 to 888.232 | 2.964 | 2.00% / 2.00% | Timing-Last Click |
| Time_Female_3 | float64 / F8.2 | seconds | — | 73 | 7.322 to 892.502 | 2.836 | 2.00% / 2.00% | Timing-Page Submit |
| Time_Female_4 | float64 / F8.2 | clicks | 1, 2, 3, 4, 5, 6, 12, 14, 16, 27 | 73 | 1 to 27 | 3.170 | 40.00% / 2.00% | Timing-Click Count |
| F_IA_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| F_IA_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| F_IA_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| F_IA_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| F_IA_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| F_IA_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| F_IA_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| F_IA_8 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| F_IA_9 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| F_IA_10 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| F_IA_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| F_IA_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| F_IA_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| F_IA_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| F_BECUT_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I think I w… |
| F_BECUT_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I think tha… |
| F_BECUT_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I think oth… |
| F_BECUT_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-Working at … |
| F_BECUT_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-CCG seems l… |
| F_BECUT_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-CCG would b… |
| F_BECUT_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I feel incl… |
| F_BECUT_8 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-My group is… |
| F_ATT_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I am readin… |
| F_BECUT_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| F_BECUT_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| F_BECUT_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| F_BECUT_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| F_PRS_1 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Job promoti… |
| F_PRS_2 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Power and i… |
| F_PRS_3 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Bonuses and… |
| F_PRS_4 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Mentoring o… |
| F_PRS_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| F_PRS_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| F_PRS_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| F_PRS_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| Intro_MC | float64 / F8.0 | — | 1 | 0 | 1 to 1 | — | 100.00% / 100.00% | The following questions test your memory of today's study. |
| Manip_Time_1 | float64 / F8.2 | seconds | — | 0 | 0 to 213.293 | 9.046 | 1.63% / 0.81% | Timing-First Click |
| Manip_Time_2 | float64 / F8.2 | seconds | — | 0 | 0 to 236.511 | 3.293 | 1.63% / 0.81% | Timing-Last Click |
| Manip_Time_3 | float64 / F8.2 | seconds | — | 0 | 8.795 to 237.494 | 3.149 | 0.81% / 0.81% | Timing-Page Submit |
| Manip_Time_4 | float64 / F8.2 | clicks | — | 0 | 0 to 41 | 2.062 | 1.63% / 1.63% | Timing-Click Count |
| Intro_SES | float64 / F8.0 | — | 1 | 0 | 1 to 1 | — | 100.00% / 100.00% | Think of this ladder as representing where people stand in the United States.At the TOP of the la... |
| SES_1 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7, 8, 9 | 0 | 1 to 9 | 0.222 | 1.63% / 0.81% | Where would you place yourself on this ladder?Please indicate the rung where you think you stand...-Rung |
| Education | float64 / F8.0 | — | 1=Some high school; 2=High school graduate; 3=Some community/junior college; 4=Community/junior college graduate; 5=Some 4-year college/university; 6=4-year college/university graduate; 7=Some graduate/professional school; 8=Master's degree completed (M.A., M.S., M.Ed., etc.); 9=Doctorate degree completed (M.D., Ph.D., J.D., etc.) | 0 | 2 to 9 | 0.077 | 15.45% / 3.25% | What is the highest education level you have completed? |
| PI_1 | float64 / F8.0 | — | 1=Liberal; 2=Conservative; 3=Neither | 0 | 1 to 3 | 0.608 | 47.97% / 13.01% | Please indicate whether you self-identify as politically liberal, conservative, or neither. |
| PI_2 | float64 / F8.0 | response points | 1=Slightly; 2=Moderately; 3=Strongly | 0 | 1 to 3 | -0.013 | 26.83% / 27.64%† | Please indicate how strongly you identify as Liberal, Conservative, or neither. |
| Language | float64 / F8.0 | — | 1=Yes; 2=No | 0 | 1 to 2 | 11.091 | 99.19% / 0.81% | Is English your first or primary language? |
| Demographics_Time_1 | float64 / F8.2 | seconds | — | 0 | 0.52 to 26.38 | 2.903 | 0.81% / 0.81% | Timing-First Click |
| Demographics_Time_2 | float64 / F8.2 | seconds | — | 0 | 4.341 to 706.501 | 10.407 | 0.81% / 0.81% | Timing-Last Click |
| Demographics_Time_3 | float64 / F8.2 | seconds | — | 0 | 7.469 to 706.921 | 10.311 | 0.81% / 0.81% | Timing-Page Submit |
| Demographics_Time_4 | float64 / F8.2 | clicks | — | 0 | 2 to 25 | 2.360 | 0.81% / 0.81% | Timing-Click Count |
| Intro_End | float64 / F8.0 | — | 1 | 0 | 1 to 1 | — | 100.00% / 100.00% | Thank you for your participation. You have reached the end of the study. |
| Confusion | str / A2000 | — | 24 distinct | 15 | — | — | — | Did you experience any confusion at any time during the study, or have any difficulty with any pa... |
| Comments | str / A2000 | — | 50 distinct | 13 | — | — | — | Do you have any other comments you would like to share with the researchers? |
| End | float64 / F8.0 | — | 1 | 0 | 1 to 1 | — | 100.00% / 100.00% | After submitting this page, you will be redirected to a new survey which will provide details for... |
| LocationLatitude | str / A2000 | — | 121 distinct; values omitted | 0 | — | — | — | LocationLatitude |
| LocationLongitude | str / A2000 | — | 121 distinct; values omitted | 0 | — | — | — | LocationLongitude |
| LocationAccuracy | str / A2000 | — | 1 distinct | 0 | — | — | — | LocationAccuracy |
| IA_1 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 1.017 | 29.27% / 2.44% | — |
| IA_2 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.599 | 25.20% / 2.44% | — |
| IA_3 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.833 | 23.58% / 3.25% | — |
| IA_4 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 1.479 | 19.51% / 2.44% | — |
| IA_5 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 1.248 | 14.63% / 4.88% | — |
| IA_6 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -1.400 | 3.25% / 21.14% | — |
| IA_7 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -1.022 | 2.44% / 11.38% | — |
| IA_8 | float64 / F8.2 | — | 1, 2, 4, 5, 6, 7 | 0 | 1 to 7 | -1.860 | 3.25% / 25.20% | — |
| IA_9 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 1.608 | 37.40% / 3.25% | — |
| IA_10 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 1.657 | 39.84% / 3.25% | — |
| BECUT_1 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 1.000 | 23.58% / 4.88% | — |
| BECUT_2 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 7 | 0 | 1 to 7 | 1.569 | 18.70% / 1.63% | — |
| BECUT_3 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.669 | 19.51% / 8.94% | — |
| BECUT_4 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.996 | 33.33% / 4.07% | — |
| BECUT_5 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 1.335 | 27.64% / 1.63% | — |
| BECUT_6 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 1.398 | 26.83% / 1.63% | — |
| BECUT_7 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -1.126 | 4.07% / 21.95% | — |
| BECUT_8 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -1.030 | 4.88% / 22.76% | — |
| Att_Check_1 | float64 / F8.2 | — | 5, 6 | 0 | 5 to 6 | -6.243 | 2.44% / 97.56% | — |
| PRS_1 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.658 | 0.81% / 4.88% | — |
| PRS_2 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.553 | 1.63% / 4.88% | — |
| PRS_3 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -1.075 | 2.44% / 5.69% | — |
| PRS_4 | float64 / F8.2 | — | 1, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.980 | 1.63% / 9.76% | — |
| MC_3a_2 | float64 / F8.0 | response points | 1=Not valued at all (1); 2=(2); 3=(3); 4=(4); 5=(5); 6=(6); 7=Extremely valued (7) | — | — | — | — | To what extent were the following racial or ethnic groups valued by CCG?-Blacks |
| MC_3a_3 | float64 / F8.0 | response points | 1=Not valued at all (1); 2=(2); 3=(3); 4=(4); 5=(5); 6=(6); 7=Extremely valued (7) | — | — | — | — | To what extent were the following racial or ethnic groups valued by CCG?-Asians |
| MC_3a_4 | float64 / F8.0 | response points | 1=Not valued at all (1); 2=(2); 3=(3); 4=(4); 5=(5); 6=(6); 7=Extremely valued (7) | — | — | — | — | To what extent were the following racial or ethnic groups valued by CCG?-Hispanics |
| IA | float64 / F8.2 | — | — | 0 | 1 to 7 | 0.923 | 8.94% / 1.63% | Negative Emotions |
| BECUT | float64 / F8.2 | — | — | 0 | 1 to 7 | 0.942 | 4.88% / 0.81% | Bias Expectations |
| Belong | float64 / F8.2 | — | 1, 2, 2.5, 3, 3.5, 4, 4.5, 5, 5.5, 6, 6.5, 7 | 0 | 1 to 7 | -0.937 | 2.44% / 17.07% | Belonging |
| PRS | float64 / F8.2 | — | — | 0 | 1 to 7 | -0.677 | 0.81% / 4.07% | Advancement Opportunities |
| Race_Check | float64 / F8.2 | — | 0, 1 | 0 | 0 to 1 | 11.091 | 99.19% / 0.81% | Race Check |
| Att_1 | float64 / F8.0 | — | 1=Male; 2=Female | 0 | 1 to 2 | 0.385 | 59.35% / 40.65% | What was the gender of the coworker you were asked to imagine working with at CCG? |
| Att_2 | float64 / F8.0 | — | 1=Black; 2=White; 3=Asian; 4=Hispanic/Latino(a) | 0 | 1 to 4 | 4.522 | 91.06% / 2.44% | What was the race of the coworker you were asked to imagine working with at CCG? |
| Att_3 | float64 / F8.0 | — | 1=Whites; 2=Racial minorities | 0 | 1 to 2 | -3.873 | 5.69% / 94.31% | According to CCG’s statement, which racial group is the primary contributor to the population gro... |
| Diversity | float64 / F40.0 | — | 1=Colorblind; 2=Multicultural; 3=AIM; 4=Exclusive MC | 0 | 1 to 4 | 0.052 | 27.64% / 21.14% | Diversity |
| D_MCCB | float64 / F8.2 | — | 0, 1 | 0 | 0 to 1 | 1.012 | 72.36% / 27.64% | Diversity (MC vs CB) |
| D_MCAIM | float64 / F8.2 | — | 0, 1 | 0 | 0 to 1 | 1.012 | 72.36% / 27.64% | Diversity (MC vs AIM) |
| D_MCEMC | float64 / F8.2 | — | 0, 1 | 0 | 0 to 1 | 1.431 | 78.86% / 21.14% | Diversity (MC vs EMC) |
| Gender | float64 / F8.0 | — | −0.5 and 0.5; stale embedded 1/2 labels | 0 | -0.5 to 0.5 | 0.385 | 59.35% / 40.65% | What is your gender? |
| GD_Valued | float64 / F8.0 | response points | 1–7 as recoded; stale embedded Qualtrics codes | 0 | 1 to 7 | -1.560 | 4.07% / 47.15%† | To what extent were group differences valued at CCG? |
| GD_Acknowledged | float64 / F8.0 | response points | 1=Not at all (1); 2=(2); 3=(3); 4=(4); 5=(5); 6=(6); 7=Extremely (7) | 0 | 1 to 7 | -1.357 | 4.88% / 36.59%† | To what extent were individual characteristics (race, ethnicity, etc.) acknowledged or noticed at... |
| Whites_Valued | float64 / F8.0 | response points | 1=Not valued at all (1); 2=(2); 3=(3); 4=(4); 5=(5); 6=(6); 7=Extremely valued (7) | 0 | 1 to 7 | -1.211 | 3.25% / 42.28%† | To what extent were the following racial or ethnic groups valued by CCG?-Whites |
| Minorities_Valued | float64 / F8.2 | — | 3, 3.333333, 4, 4.333333, 4.666667, 5, 5.333333, 5.666667, 6, 6.333333, 7 | 0 | 3 to 7 | -1.271 | 0.81% / 53.66% | — |
| Whites_Included | float64 / F8.0 | response points | 1=Not at all (1); 2=(2); 3=(3); 4=(4); 5=(5); 6=(6); 7=Extremely (7) | 0 | 1 to 7 | -0.580 | 8.13% / 26.83%† | To what extent were Whites included in CCG's definition of diversity? |
| ZNegEmot | float64 / F11.5 | — | — | 0 | -1.338979 to 3.304659 | 0.923 | 8.94% / 1.63% | Zscore: Negative Emotions |
| ZBECUT | float64 / F11.5 | — | — | 0 | -1.302382 to 3.523516 | 0.942 | 4.88% / 0.81% | Zscore: Bias Expectations |
| ZBelong | float64 / F11.5 | — | -3.001834, -2.301216, -1.950907, -1.600599, -1.25029, -0.8999807, -0.5496717, -0.1993628, 0.1509461, 0.501255, 0.851564, 1.201873 | 0 | -3.001834 to 1.201873 | -0.937 | 2.44% / 17.07% | Zscore: Belonging |
| Belong_r | float64 / F8.2 | — | 1, 1.5, 2, 2.5, 3, 3.5, 4, 4.5, 5, 5.5, 6, 7 | 0 | 1 to 7 | 0.937 | 17.07% / 2.44% | — |
| ZPRS | float64 / F11.5 | — | — | 0 | -3.938627 to 2.005559 | -0.677 | 0.81% / 4.07% | Zscore: Advancement Opportunities |
| CBvsMC | float64 / F8.2 | — | -0.5, 0.5 | 60 | -0.5 to 0.5 | 0.163 | 53.97% / 46.03% | CBvsMC |
| ZGD_Valued | float64 / F11.5 | — | -2.96215, -2.344617, -1.727084, -1.109551, -0.4920181, 0.1255148, 0.7430477 | 0 | -2.96215 to 0.7430477 | -1.560 | 4.07% / 47.15% | Zscore: To what extent were group differences valued at CCG? |
| ZGD_Acknowledged | float64 / F11.5 | — | -2.805709, -2.193826, -1.581942, -0.9700589, -0.3581756, 0.2537077, 0.865591 | 0 | -2.805709 to 0.865591 | -1.357 | 4.88% / 36.59% | Zscore: To what extent were individual characteristics (race, ethnicity, etc.) acknowledged or noticed at... |
| ZWhites_Included | float64 / F11.5 | — | -2.041275, -1.512692, -0.9841093, -0.4555266, 0.07305615, 0.6016389, 1.130222 | 0 | -2.041275 to 1.130222 | -0.580 | 8.13% / 26.83% | Zscore: To what extent were Whites included in CCG's definition of diversity? |
| ZWhites_Valued | float64 / F11.5 | — | -3.003217, -2.361905, -1.720593, -1.079281, -0.4379691, 0.2033428, 0.8446548 | 0 | -3.003217 to 0.8446548 | -1.211 | 3.25% / 42.28% | Zscore: To what extent were the following racial or ethnic groups valued by CCG?-Whites |
| ZMinorities_Valued | float64 / F11.5 | — | -3.290185, -2.952941, -2.278453, -1.941209, -1.603965, -1.266721, -0.9294774, -0.5922334, -0.2549894, 0.08225463, 0.7567426 | 0 | -3.290185 to 0.7567426 | -1.271 | 0.81% / 53.66% | Zscore(Minorities_Valued) |
| ZBelong_r | float64 / F11.5 | — | -1.201873, -0.851564, -0.501255, -0.1509461, 0.1993628, 0.5496717, 0.8999807, 1.25029, 1.600599, 1.950907, 2.301216, 3.001834 | 0 | -1.201873 to 3.001834 | 0.937 | 17.07% / 2.44% | Zscore(Belong_r) |
| Conservatism | float64 / F8.2 | — | 1, 3, 4, 5, 6 | 12 | 1 to 6 | -0.874 | 17.12% / 50.45% | — |

### Study 7

| Variable | Import type / source format | Units | Levels or distinct count | Missing | Range | Skew | Floor / ceiling | Source label |
| --- | --- | --- | --- | ---: | --- | ---: | --- | --- |
| V1 | str / A20 | — | 322 distinct; values omitted | 0 | — | — | — | ResponseID |
| V2 | str / A20 | — | 1 distinct; values omitted | 0 | — | — | — | ResponseSet |
| V3 | str / A2000 | — | 1 distinct; values omitted | 0 | — | — | — | Name |
| V4 | str / A2000 | — | 0 distinct; values omitted | 322 | — | — | — | ExternalDataReference |
| V5 | str / A2000 | — | 0 distinct; values omitted | 322 | — | — | — | Email |
| V6 | str / A2000 | — | 321 distinct; values omitted | 0 | — | — | — | IPAddress |
| V7 | str / A2000 | — | 1 distinct; values omitted | 0 | — | — | — | Status |
| V8 | datetime64[us] / DATETIME20 | — | 317 distinct; values omitted | 0 | — | — | — | StartDate |
| V9 | datetime64[us] / DATETIME20 | — | 318 distinct; values omitted | 0 | — | — | — | EndDate |
| V10 | float64 / F1.0 | — | 1 distinct; values omitted | 0 | — | — | — | Finished |
| Counterbalance | float64 / F40.0 | — | 1=Before; 2=After | 0 | 1 to 2 | 0.163 | 54.04% / 45.96% | Counterbalance |
| Age | float64 / F40.0 | years, self-report | — | 0 | 18 to 79 | 0.847 | 0.31% / 0.31% | What is your age? |
| Race | float64 / F8.0 | — | 1=Black or African-American; 2=East Asian; 3=Latino or Latina; 4=Middle Eastern; 5=Native American or First Nation; 6=Native Hawaiian or Pacific Islander; 7=South Asian; 8=White or European American; 9=Multiracial; 10=Other | 0 | 8 to 8 | — | 100.00% / 100.00% | What is your race? |
| Ethnicity | float64 / F8.0 | — | 1=Yes; 2=No | 45 | 2 to 2 | — | 100.00% / 100.00% | Do you identify as Hispanic, Latino, or Latina? |
| Employment | float64 / F8.0 | — | 1=Yes; 2=No | 45 | 1 to 2 | 2.475 | 88.81% / 11.19% | Are you currently employed full- or part-time? |
| Intro | float64 / F8.0 | — | 1 | 0 | 1 to 1 | — | 100.00% / 100.00% | Introduction Thank you for volunteering to take part in this survey! Please remember you are only... |
| IC | float64 / F8.0 | — | 1=Yes, in considering the above information, I fully and voluntarily consent to my participation in this study.; 2=No, I do not wish to participate in this study. | 0 | 1 to 1 | — | 100.00% / 100.00% | The Ohio State University Consent to Participate in Research Study Title: Workplace Environmen... |
| IC_Time_1 | float64 / F8.2 | seconds | — | 0 | 0 to 332.904 | 6.880 | 0.31% / 0.31% | Timing-First Click |
| IC_Time_2 | float64 / F8.2 | seconds | — | 0 | 0 to 332.904 | 6.193 | 0.31% / 0.31% | Timing-Last Click |
| IC_Time_3 | float64 / F8.2 | seconds | — | 0 | 2.365 to 333.683 | 5.834 | 0.31% / 0.31% | Timing-Page Submit |
| IC_Time_4 | float64 / F8.2 | clicks | — | 0 | 0 to 64 | 7.330 | 0.31% / 0.31% | Timing-Click Count |
| Intro_Mod | float64 / F8.0 | — | 1 | 0 | 1 to 1 | — | 100.00% / 100.00% | Next, we would like to ask some questions about you and your worldviews. Please be honest and tho... |
| LEI_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | 0.451 | 12.42% / 3.73%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-Overall, my… |
| LEI_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -0.080 | 7.76% / 4.97%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-In general,… |
| LEI_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | 0.336 | 15.84% / 3.11%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-My destiny … |
| LEI_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | 0.336 | 12.42% / 4.66%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-My racial/e… |
| LEI_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -0.330 | 4.66% / 6.21%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-I have a st… |
| LEI_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -0.271 | 4.66% / 5.90%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-I have a st… |
| LEI_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -0.152 | 7.76% / 5.59%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-My racial/e… |
| LEI_8 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | 0.481 | 15.22% / 2.80%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-My racial/e… |
| LEI_Time_1 | float64 / F8.2 | seconds | — | 0 | 0 to 1516.767 | 14.605 | 0.62% / 0.31% | Timing-First Click |
| LEI_Time_2 | float64 / F8.2 | seconds | — | 0 | 0 to 1538.263 | 12.586 | 0.62% / 0.31% | Timing-Last Click |
| LEI_Time_3 | float64 / F8.2 | seconds | — | 0 | 2.959 to 1539.156 | 12.557 | 0.31% / 0.31% | Timing-Page Submit |
| LEI_Time_4 | float64 / F8.2 | clicks | — | 0 | 0 to 62 | 3.751 | 0.62% / 0.31% | Timing-Click Count |
| CSE_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -0.732 | 0.93% / 13.66%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-I am a wort… |
| CSE_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -0.931 | 0.31% / 35.40%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-I often reg… |
| CSE_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -0.682 | 2.80% / 9.01%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-Overall, my… |
| CSE_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | 0.433 | 13.35% / 4.35%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-Overall, my… |
| CSE_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -0.525 | 0.93% / 18.94%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-I feel I do… |
| CSE_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -0.838 | 1.86% / 10.87%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-In general,… |
| CSE_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -0.800 | 2.17% / 20.81%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-Most people… |
| CSE_8 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -0.143 | 9.32% / 5.28%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-The racial/… |
| CSE_9 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 1 | 1 to 7 | -0.424 | 4.05% / 5.61%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-I am a coop… |
| CSE_10 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -0.969 | 0.62% / 28.57%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-Overall, I … |
| CSE_11 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -0.946 | 2.48% / 9.94%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-In general,… |
| CSE_12 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | 0.360 | 13.35% / 6.21%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-My race/eth… |
| CSE_13 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -1.053 | 1.24% / 28.26%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-I often fee… |
| CSE_14 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -0.760 | 1.24% / 10.56%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-I feel good… |
| CSE_15 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -0.689 | 2.17% / 21.12%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-In general,… |
| CSE_16 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -0.039 | 9.63% / 5.90%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-In general,… |
| CSE_Time_1 | float64 / F8.2 | seconds | — | 0 | 0 to 658.952 | 12.437 | 0.62% / 0.31% | Timing-First Click |
| CSE_Time_2 | float64 / F8.2 | seconds | — | 0 | 0 to 1091.925 | 6.368 | 0.62% / 0.31% | Timing-Last Click |
| CSE_Time_3 | float64 / F8.2 | seconds | — | 0 | 3.083 to 1092.588 | 6.367 | 0.31% / 0.31% | Timing-Page Submit |
| CSE_Time_4 | float64 / F8.2 | clicks | — | 0 | 0 to 73 | 2.553 | 0.62% / 0.31% | Timing-Click Count |
| PIRD_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -0.729 | 2.48% / 5.28%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-Most racial… |
| PIRD_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -0.560 | 1.86% / 11.80%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-Most incide… |
| PIRD_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -0.763 | 1.86% / 8.39%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-When someon… |
| PIRD_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -0.790 | 2.17% / 6.52%† | The following questions ask about you and your worldviews. Please indicate the extent to which yo...-Usually, wh… |
| PIRD_Time_1 | float64 / F8.2 | seconds | — | 0 | 0 to 279.571 | 10.229 | 0.93% / 0.31% | Timing-First Click |
| PIRD_Time_2 | float64 / F8.2 | seconds | — | 0 | 0 to 293.139 | 7.464 | 0.93% / 0.31% | Timing-Last Click |
| PIRD_Time_3 | float64 / F8.2 | seconds | — | 0 | 1.694 to 295.182 | 7.285 | 0.31% / 0.31% | Timing-Page Submit |
| PIRD_Time_4 | float64 / F8.2 | clicks | — | 0 | 0 to 38 | 4.515 | 0.93% / 0.31% | Timing-Click Count |
| Intro_Materials | float64 / F8.0 | — | 1 | 0 | 1 to 1 | — | 100.00% / 100.00% | In today’s study, you will read a statement describing the mission and values of an American real... |
| CB_Materials | float64 / F8.0 | — | branch field | — | — | — | — | CCG Properties Diversity Statement New U.S. Census Bureau data suggest that America will become... |
| CB_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| CB_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| CB_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| CB_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| MC_Materials | float64 / F8.0 | — | branch field | — | — | — | — | CCG Properties Diversity Statement New U.S. Census Bureau data suggest that America will become... |
| MC_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| MC_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| MC_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| MC_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| STC_Materials | float64 / F8.0 | — | branch field | — | — | — | — | CCG Properties Mission Statement New U.S. Census Bureau data suggest that America will become a... |
| STC_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| STC_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| STC_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| STC_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| Control_Materials | float64 / F8.0 | — | branch field | — | — | — | — | CCG Properties Mission Statement New U.S. Census Bureau data suggest that the rate of geographi... |
| Control_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| Control_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| Control_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| Control_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| Pic_Male | float64 / F8.0 | — | 1 | 180 | 1 to 1 | — | 100.00% / 100.00% | Employee Photo: Jermaine Robinson |
| Prompt_Male | float64 / F8.0 | — | 1 | 180 | 1 to 1 | — | 100.00% / 100.00% | Imagine you have just been hired by CCG and it is your first day on the job. As soon as you arriv... |
| FR_Male | str / A2000 | — | 142 distinct | 180 | — | — | — | Now, we would like you to spend a few minutes writing about your expectations of working at CCG.... |
| Time_Male_1 | float64 / F8.2 | seconds | — | 180 | 0.021 to 1970.794 | 11.602 | 0.70% / 0.70% | Timing-First Click |
| Time_Male_2 | float64 / F8.2 | seconds | — | 180 | 0.821 to 1970.794 | 5.554 | 0.70% / 0.70% | Timing-Last Click |
| Time_Male_3 | float64 / F8.2 | seconds | — | 180 | 26.734 to 2122.257 | 5.244 | 0.70% / 0.70% | Timing-Page Submit |
| Time_Male_4 | float64 / F8.2 | clicks | — | 180 | 1 to 26 | 2.571 | 40.85% / 0.70% | Timing-Click Count |
| M_CG_1 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jermaine, I would want or try to...-Have compassion for Jermaine's mistakes… |
| M_CG_2 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jermaine, I would want or try to...-Make a positive difference in Jermaine'… |
| M_CG_3 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jermaine, I would want or try to...-Avoid the possibility of being wrong. |
| M_CG_4 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jermaine, I would want or try to...-Be supportive of Jermaine. |
| M_CG_5 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jermaine, I would want or try to...-Avoid neglecting my relationship with J… |
| M_CG_6 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jermaine, I would want or try to...-Avoid being selfish or self-centered. |
| M_CG_7 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jermaine, I would want or try to...-Avoid doing things that aren't helpful … |
| M_CG_8 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jermaine, I would want or try to...-Avoid showing my weaknesses. |
| M_CG_9 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jermaine, I would want or try to...-Be constructive in my comments to Jerma… |
| M_CG_10 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jermaine, I would want or try to...-Avoid doing anything that would be harm… |
| M_CG_11 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jermaine, I would want or try to...-Get Jermaine to do things my way. |
| M_CG_12 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jermaine, I would want or try to...-Avoid being blamed or criticized. |
| M_CG_13 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jermaine, I would want or try to...-Be aware of the impact my behavior migh… |
| M_CG_14 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jermaine, I would want or try to...-Demonstrate my intelligence. |
| M_CG_15 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jermaine, I would want or try to...-Convince Jermaine that I am right. |
| M_CG_16 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Jermaine, I would want or try to...-Avoid coming across as unintelligent or… |
| M_CG_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| M_CG_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| M_CG_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| M_CG_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| M_OCG_1 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Have compassion for my mistakes and weakn… |
| M_OCG_2 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Make a positive difference in my life. |
| M_OCG_3 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Avoid the possibility of being wrong. |
| M_OCG_4 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Be supportive of me. |
| M_OCG_5 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Avoid neglecting his relationship with me… |
| M_OCG_6 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Avoid being selfish or self-centered. |
| M_OCG_7 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Avoid doing things that aren't helpful to… |
| M_OCG_8 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Avoid showing his weaknesses. |
| M_OCG_9 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Be constructive in his comments to me. |
| M_OCG_10 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Avoid doing anything that would be harmfu… |
| M_OCG_11 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Get me to do things his way. |
| M_OCG_12 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Avoid being blamed or criticized. |
| M_OCG_13 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Be aware of the impact his behavior might… |
| M_OCG_14 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Demonstrate his intelligence. |
| M_OCG_15 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Convince me that he is right. |
| M_OCG_16 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Jermaine's relationship with me, I think he would want or try to...-Avoid coming across as unintelligent or i… |
| M_OCG_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| M_OCG_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| M_OCG_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| M_OCG_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| M_IA_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| M_IA_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| M_IA_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| M_IA_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| M_IA_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| M_IA_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| M_IA_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| M_IA_8 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| M_IA_9 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| M_IA_10 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| M_IA_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| M_IA_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| M_IA_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| M_IA_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| M_IT_1 | float64 / F8.0 | response points | 1=Not at all; 2=; 3=; 4=; 5=; 6=; 7=Extremely | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-How open co… |
| M_IT_2 | float64 / F8.0 | response points | 1=Not at all; 2=; 3=; 4=; 5=; 6=; 7=Extremely | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-How much co… |
| M_IT_3 | float64 / F8.0 | response points | 1=Not at all; 2=; 3=; 4=; 5=; 6=; 7=Extremely | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-How much co… |
| M_IT_4 | float64 / F8.0 | response points | 1=Not at all; 2=; 3=; 4=; 5=; 6=; 7=Extremely | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-How much co… |
| M_IT_5 | float64 / F8.0 | response points | 1=Not at all; 2=; 3=; 4=; 5=; 6=; 7=Extremely | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-How much wo… |
| M_IT_6 | float64 / F8.0 | response points | 1=Not at all; 2=; 3=; 4=; 5=; 6=; 7=Extremely | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-How much wo… |
| M_IT_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| M_IT_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| M_IT_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| M_IT_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| M_GPE_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jermaine at CCG, please indicate the extent to...-I believe we… |
| M_GPE_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jermaine at CCG, please indicate the extent to...-I believe we… |
| M_GPE_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jermaine at CCG, please indicate the extent to...-I believe we… |
| M_GPE_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jermaine at CCG, please indicate the extent to...-I believe we… |
| M_GPE_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jermaine at CCG, please indicate the extent to...-I believe we… |
| M_GPE_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jermaine at CCG, please indicate the extent to...-I believe we… |
| M_GPE_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jermaine at CCG, please indicate the extent to...-I believe we… |
| M_GPE_8 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Jermaine at CCG, please indicate the extent to...-I believe we… |
| M_GPE_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| M_GPE_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| M_GPE_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| M_GPE_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| M_BECUT_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I think I w… |
| M_BECUT_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I think tha… |
| M_BECUT_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I think oth… |
| M_BECUT_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-Working at … |
| M_BECUT_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-CCG seems l… |
| M_BECUT_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-CCG would b… |
| M_BECUT_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I feel incl… |
| M_BECUT_8 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-My group is… |
| M_ATT_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I am readin… |
| M_BECUT_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| M_BECUT_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| M_BECUT_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| M_BECUT_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| M_PRS_1 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Job promoti… |
| M_PRS_2 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Power and i… |
| M_PRS_3 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Bonuses and… |
| M_PRS_4 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Mentoring o… |
| M_PRS_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| M_PRS_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| M_PRS_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| M_PRS_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| M_FT_1 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My White co… |
| M_FT_2 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My Black co… |
| M_FT_3 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My Asian co… |
| M_FT_4 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My Hispanic… |
| M_FT_5 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My male cow… |
| M_FT_6 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My female c… |
| M_FT_7 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My younger … |
| M_FT_8 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My older co… |
| M_FT_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| M_FT_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| M_FT_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| M_FT_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| M_PREJ_1 | float64 / F8.2 | — | branch field | — | — | — | — | Imagine employees at CCG have a say in how company funds are allocated to different organizations...-Organizatio… |
| M_PREJ_2 | float64 / F8.2 | — | branch field | — | — | — | — | Imagine employees at CCG have a say in how company funds are allocated to different organizations...-Organizatio… |
| M_Prej_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| M_Prej_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| M_Prej_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| M_Prej_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| Pic_Female | float64 / F8.0 | — | 1 | 142 | 1 to 1 | — | 100.00% / 100.00% | Employee Photo: Keisha Jones |
| Prompt_Female | float64 / F8.0 | — | 1 | 142 | 1 to 1 | — | 100.00% / 100.00% | Imagine you have just been hired by CCG and it is your first day on the job. As soon as you arriv... |
| FR_Female | str / A2000 | — | 180 distinct | 142 | — | — | — | Now, we would like you to spend a few minutes writing about your expectations of working at CCG.... |
| Time_Female_1 | float64 / F8.2 | seconds | — | 142 | 0.164 to 115.732 | 4.426 | 0.56% / 0.56% | Timing-First Click |
| Time_Female_2 | float64 / F8.2 | seconds | — | 142 | 1.035 to 688.91 | 2.111 | 0.56% / 0.56% | Timing-Last Click |
| Time_Female_3 | float64 / F8.2 | seconds | — | 142 | 27.068 to 734.427 | 1.855 | 0.56% / 0.56% | Timing-Page Submit |
| Time_Female_4 | float64 / F8.2 | clicks | — | 142 | 1 to 52 | 5.676 | 38.33% / 0.56% | Timing-Click Count |
| F_CG_1 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Keisha, I would want or try to...-Have compassion for Keisha's mistakes and… |
| F_CG_2 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Keisha, I would want or try to...-Make a positive difference in Keisha's li… |
| F_CG_3 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Keisha, I would want or try to...-Avoid the possibility of being wrong. |
| F_CG_4 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Keisha, I would want or try to...-Be supportive of Keisha. |
| F_CG_5 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Keisha, I would want or try to...-Avoid neglecting my relationship with Kei… |
| F_CG_6 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Keisha, I would want or try to...-Avoid being selfish or self-centered. |
| F_CG_7 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Keisha, I would want or try to...-Avoid doing things that aren't helpful to… |
| F_CG_8 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Keisha, I would want or try to...-Avoid showing my weaknesses. |
| F_CG_9 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Keisha, I would want or try to...-Be constructive in my comments to Keisha. |
| F_CG_10 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Keisha, I would want or try to...-Avoid doing anything that would be harmfu… |
| F_CG_11 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Keisha, I would want or try to...-Get Keisha to do things my way. |
| F_CG_12 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Keisha, I would want or try to...-Avoid being blamed or criticized. |
| F_CG_13 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Keisha, I would want or try to...-Be aware of the impact my behavior might … |
| F_CG_14 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Keisha, I would want or try to...-Demonstrate my intelligence. |
| F_CG_15 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Keisha, I would want or try to...-Convince Keisha that I am right. |
| F_CG_16 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In my relationship with my coworker, Keisha, I would want or try to...-Avoid coming across as unintelligent or i… |
| F_CG_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| F_CG_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| F_CG_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| F_CG_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| F_OCG_1 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Have compassion for my mistakes and weakne… |
| F_OCG_2 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Make a positive difference in my life. |
| F_OCG_3 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Avoid the possibility of being wrong. |
| F_OCG_4 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Be supportive of me. |
| F_OCG_5 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Avoid neglecting her relationship with me. |
| F_OCG_6 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Avoid being selfish or self-centered. |
| F_OCG_7 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Avoid doing things that aren't helpful to … |
| F_OCG_8 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Avoid showing her weaknesses. |
| F_OCG_9 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Be constructive in her comments to me. |
| F_OCG_10 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Avoid doing anything that would be harmful… |
| F_OCG_11 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Get me to do things her way. |
| F_OCG_12 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Avoid being blamed or criticized. |
| F_OCG_13 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Be aware of the impact her behavior might … |
| F_OCG_14 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Demonstrate her intelligence. |
| F_OCG_15 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Convince me that she is right. |
| F_OCG_16 | float64 / F8.0 | response points | 1=Not at all; 2=A little; 3=Somewhat; 4=A lot; 5=Extremely | — | — | — | — | In Keisha's relationship with me, I think she would want or try to...-Avoid coming across as unintelligent or in… |
| F_OCG_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| F_OCG_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| F_OCG_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| F_OCG_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| F_IA_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| F_IA_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| F_IA_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| F_IA_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| F_IA_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| F_IA_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| F_IA_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| F_IA_8 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| F_IA_9 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| F_IA_10 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-I would fee… |
| F_IA_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| F_IA_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| F_IA_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| F_IA_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| F_IT_1 | float64 / F8.0 | response points | 1=Not at all; 2=; 3=; 4=; 5=; 6=; 7=Extremely | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-How open co… |
| F_IT_2 | float64 / F8.0 | response points | 1=Not at all; 2=; 3=; 4=; 5=; 6=; 7=Extremely | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-How much co… |
| F_IT_3 | float64 / F8.0 | response points | 1=Not at all; 2=; 3=; 4=; 5=; 6=; 7=Extremely | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-How much co… |
| F_IT_4 | float64 / F8.0 | response points | 1=Not at all; 2=; 3=; 4=; 5=; 6=; 7=Extremely | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-How much co… |
| F_IT_5 | float64 / F8.0 | response points | 1=Not at all; 2=; 3=; 4=; 5=; 6=; 7=Extremely | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-How much wo… |
| F_IT_6 | float64 / F8.0 | response points | 1=Not at all; 2=; 3=; 4=; 5=; 6=; 7=Extremely | — | — | — | — | Using the scale provided, please respond to the following questions about what you think it would...-How much wo… |
| F_IT_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| F_IT_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| F_IT_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| F_IT_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| F_GPE_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Keisha at CCG, please indicate the extent to wh...-I believe w… |
| F_GPE_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Keisha at CCG, please indicate the extent to wh...-I believe w… |
| F_GPE_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Keisha at CCG, please indicate the extent to wh...-I believe w… |
| F_GPE_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Keisha at CCG, please indicate the extent to wh...-I believe w… |
| F_GPE_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Keisha at CCG, please indicate the extent to wh...-I believe w… |
| F_GPE_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Keisha at CCG, please indicate the extent to wh...-I believe w… |
| F_GPE_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Keisha at CCG, please indicate the extent to wh...-I believe w… |
| F_GPE_8 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work with Keisha at CCG, please indicate the extent to wh...-I believe w… |
| F_GPE_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| F_GPE_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| F_GPE_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| F_GPE_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| F_BECUT_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I think I w… |
| F_BECUT_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I think tha… |
| F_BECUT_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I think oth… |
| F_BECUT_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-Working at … |
| F_BECUT_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-CCG seems l… |
| F_BECUT_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-CCG would b… |
| F_BECUT_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I feel incl… |
| F_BECUT_8 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-My group is… |
| F_ATT_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Somewhat Disagree; 4=Neither Agree nor Disagree; 5=Somewhat Agree; 6=Agree; 7=Strongly Agree | — | — | — | — | In considering what it would be like to work at CCG, please indicate the extent to which you AGRE...-I am readin… |
| F_BECUT_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| F_BECUT_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| F_BECUT_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| F_BECUT_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| F_PRS_1 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Job promoti… |
| F_PRS_2 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Power and i… |
| F_PRS_3 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Bonuses and… |
| F_PRS_4 | float64 / F8.0 | — | 1=Very Rarely; 2=Rarely; 3=Somewhat Rarely; 4=Neutral; 5=Somewhat Frequently; 6=Frequently; 7=Very Frequently | — | — | — | — | In considering what it would be like to work at CCG, please indicate how often you think the foll...-Mentoring o… |
| F_PRS_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| F_PRS_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| F_PRS_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| F_PRS_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| F_FT_1 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My White co… |
| F_FT_2 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My Black co… |
| F_FT_3 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My Asian co… |
| F_FT_4 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My Hispanic… |
| F_FT_5 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My male cow… |
| F_FT_6 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My female c… |
| F_FT_7 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My younger … |
| F_FT_8 | float64 / F8.2 | — | branch field | — | — | — | — | In considering what it would be like to work at CCG, please rate how warmly or coolly you would f...-My older co… |
| F_FT_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| F_FT_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| F_FT_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| F_FT_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| F_Prej_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Imagine employees at CCG have a say in how company funds are allocated to different organizations...-Organizatio… |
| F_Prej_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Imagine employees at CCG have a say in how company funds are allocated to different organizations...-Organizatio… |
| F_Prej_Time_1.0 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| F_Prej_Time_2.0 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| F_Prej_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| F_Prej_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| Intro_MCa | float64 / F8.0 | — | 1 | 81 | 1 to 1 | — | 100.00% / 100.00% | The following questions test your memory of today's study. |
| MC_1a | float64 / F8.0 | response points | 1=Not at all (1); 2=(2); 3=(3); 4=(4); 5=(5); 6=(6); 7=Extremely (7) | — | — | — | — | To what extent were group differences valued at CCG? |
| MC_2a | float64 / F8.0 | response points | 1=Not at all (1); 2=(2); 3=(3); 4=(4); 5=(5); 6=(6); 7=Extremely (7) | — | — | — | — | To what extent were individual characteristics (race, ethnicity, etc.) acknowledged or noticed at... |
| MC_3a_1 | float64 / F8.0 | response points | 1=Not valued at all (1); 2=(2); 3=(3); 4=(4); 5=(5); 6=(6); 7=Extremely valued (7) | — | — | — | — | To what extent were the following racial or ethnic groups valued by CCG?-Whites |
| MC_3a_2 | float64 / F8.0 | response points | 1=Not valued at all (1); 2=(2); 3=(3); 4=(4); 5=(5); 6=(6); 7=Extremely valued (7) | — | — | — | — | To what extent were the following racial or ethnic groups valued by CCG?-Blacks |
| MC_3a_3 | float64 / F8.0 | response points | 1=Not valued at all (1); 2=(2); 3=(3); 4=(4); 5=(5); 6=(6); 7=Extremely valued (7) | — | — | — | — | To what extent were the following racial or ethnic groups valued by CCG?-Asians |
| MC_3a_4 | float64 / F8.0 | response points | 1=Not valued at all (1); 2=(2); 3=(3); 4=(4); 5=(5); 6=(6); 7=Extremely valued (7) | — | — | — | — | To what extent were the following racial or ethnic groups valued by CCG?-Hispanics |
| MC7a | float64 / F8.0 | response points | 1=Not at all (1); 2=(2); 3=(3); 4=(4); 5=(5); 6=(6); 7=Extremely (7) | 81 | 1 to 7 | -0.668 | 7.05% / 32.78%† | To what extent were Whites included in CCG's definition of diversity? |
| MC_4a | float64 / F8.0 | — | 1=Male; 2=Female | — | — | — | — | What was the gender of the coworker you were asked to imagine working with at CCG? |
| MC_5a | float64 / F8.0 | — | 1=Black; 2=White; 3=Asian; 4=Hispanic/Latino(a) | — | — | — | — | What was the race of the coworker you were asked to imagine working with at CCG? |
| MC_6a | float64 / F8.0 | — | 1=Whites; 2=Racial minorities | — | — | — | — | According to CCG’s statement, which racial group is the primary contributor to the population gro... |
| MCa_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| MCa_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| MCa_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| MCa_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| Intro_MCb | float64 / F8.0 | — | 1 | 241 | 1 to 1 | — | 100.00% / 100.00% | The following questions test your memory of today's study. |
| MC_1b | float64 / F8.0 | response points | 1=Not at all (1); 2=(2); 3=(3); 4=(4); 5=(5); 6=(6); 7=Extremely (7) | — | — | — | — | To what extent were group differences valued at CCG? |
| MC_2b | float64 / F8.0 | response points | 1=Not at all (1); 2=(2); 3=(3); 4=(4); 5=(5); 6=(6); 7=Extremely (7) | — | — | — | — | To what extent were individual characteristics (race, ethnicity, etc.) acknowledged or noticed at... |
| MC_3b_1 | float64 / F8.0 | response points | 1=Not valued at all (1); 2=(2); 3=(3); 4=(4); 5=(5); 6=(6); 7=Extremely valued (7) | — | — | — | — | To what extent were the following racial or ethnic groups valued by CCG?-Whites |
| MC_3b_2 | float64 / F8.0 | response points | 1=Not valued at all (1); 2=(2); 3=(3); 4=(4); 5=(5); 6=(6); 7=Extremely valued (7) | — | — | — | — | To what extent were the following racial or ethnic groups valued by CCG?-Blacks |
| MC_3b_3 | float64 / F8.0 | response points | 1=Not valued at all (1); 2=(2); 3=(3); 4=(4); 5=(5); 6=(6); 7=Extremely valued (7) | — | — | — | — | To what extent were the following racial or ethnic groups valued by CCG?-Asians |
| MC_3b_4 | float64 / F8.0 | response points | 1=Not valued at all (1); 2=(2); 3=(3); 4=(4); 5=(5); 6=(6); 7=Extremely valued (7) | — | — | — | — | To what extent were the following racial or ethnic groups valued by CCG?-Hispanics |
| MC_7b | float64 / F8.0 | response points | 1=Not at all (1); 2=(2); 3=(3); 4=(4); 5=(5); 6=(6); 7=Extremely (7) | — | — | — | — | To what extent were Whites included in CCG's mission? |
| MC_4b | float64 / F8.0 | — | 1=Male; 2=Female | — | — | — | — | What was the gender of the coworker you were asked to imagine working with at CCG? |
| MC_5b | float64 / F8.0 | — | 1=Black; 2=White; 3=Asian; 4=Hispanic/Latino(a) | — | — | — | — | What was the race of the coworker you were asked to imagine working with at CCG? |
| MC_6b | float64 / F8.0 | — | 1=Increasing; 2=Decreasing | — | — | — | — | According to CCG’s statement, is the rate of geographic mobility in the U.S. increasing or decrea... |
| MCb_Time_1 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-First Click |
| MCb_Time_2 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Last Click |
| MCb_Time_3 | float64 / F8.2 | seconds | branch field | — | — | — | — | Timing-Page Submit |
| MCb_Time_4 | float64 / F8.2 | clicks | branch field | — | — | — | — | Timing-Click Count |
| NTB_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Slightly Disagree; 4=Neither Agree nor Disagree; 5=Slightly Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -0.268 | 7.45% / 3.73%† | The following questions ask about you and your life experiences. Please indicate your answers in...-I have a str… |
| NTB_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Slightly Disagree; 4=Neither Agree nor Disagree; 5=Slightly Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -1.239 | 2.80% / 8.70%† | The following questions ask about you and your life experiences. Please indicate your answers in...-I want other… |
| NTB_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Slightly Disagree; 4=Neither Agree nor Disagree; 5=Slightly Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | 0.365 | 9.94% / 3.73%† | The following questions ask about you and your life experiences. Please indicate your answers in...-If other peo… |
| NTB_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Slightly Disagree; 4=Neither Agree nor Disagree; 5=Slightly Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -0.109 | 9.94% / 5.59%† | The following questions ask about you and your life experiences. Please indicate your answers in...-My feelings … |
| PC_1 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Slightly Disagree; 4=Neither Agree nor Disagree; 5=Slightly Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -1.100 | 1.86% / 18.63%† | The following questions ask about you and your life experiences. Please indicate your answers in...-In the past,… |
| PC_2 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Slightly Disagree; 4=Neither Agree nor Disagree; 5=Slightly Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | 1.496 | 38.20% / 1.24%† | The following questions ask about you and your life experiences. Please indicate your answers in...-The neighbor… |
| PC_3 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Slightly Disagree; 4=Neither Agree nor Disagree; 5=Slightly Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | 1.126 | 36.02% / 2.48%† | The following questions ask about you and your life experiences. Please indicate your answers in...-The high sch… |
| PC_4 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Slightly Disagree; 4=Neither Agree nor Disagree; 5=Slightly Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -0.755 | 3.42% / 19.88%† | The following questions ask about you and your life experiences. Please indicate your answers in...-In the past,… |
| PC_5 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Slightly Disagree; 4=Neither Agree nor Disagree; 5=Slightly Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -1.017 | 0.62% / 19.57%† | The following questions ask about you and your life experiences. Please indicate your answers in...-In the past,… |
| PC_6 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Slightly Disagree; 4=Neither Agree nor Disagree; 5=Slightly Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -0.265 | 3.11% / 7.76%† | The following questions ask about you and your life experiences. Please indicate your answers in...-Over the cou… |
| PC_7 | float64 / F8.0 | response points | 1=Strongly Disagree; 2=Disagree; 3=Slightly Disagree; 4=Neither Agree nor Disagree; 5=Slightly Agree; 6=Agree; 7=Strongly Agree | 0 | 1 to 7 | -1.190 | 0.93% / 22.67%† | The following questions ask about you and your life experiences. Please indicate your answers in...-I have had m… |
| Mod_Time4_1 | float64 / F8.2 | seconds | — | 0 | 0 to 391.568 | 10.440 | 0.31% / 0.31% | Timing-First Click |
| Mod_Time4_2 | float64 / F8.2 | seconds | — | 0 | 0 to 409.4 | 8.193 | 0.31% / 0.31% | Timing-Last Click |
| Mod_Time4_3 | float64 / F8.2 | seconds | — | 0 | 2.889 to 410.358 | 8.104 | 0.31% / 0.31% | Timing-Page Submit |
| Mod_Time4_4 | float64 / F8.2 | clicks | — | 0 | 0 to 57 | 4.327 | 0.31% / 0.31% | Timing-Click Count |
| Intro_SES | float64 / F8.0 | — | 1 | 0 | 1 to 1 | — | 100.00% / 100.00% | Think of this ladder as representing where people stand in the United States.At the TOP of the la... |
| SES_1 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7, 8, 9 | 0 | 1 to 9 | -0.119 | 1.55% / 0.93% | Where would you place yourself on this ladder?Please indicate the rung where you think you stand...-Rung |
| Education | float64 / F8.0 | — | 1=Some high school; 2=High school graduate; 3=Some community/junior college; 4=Community/junior college graduate; 5=Some 4-year college/university; 6=4-year college/university graduate; 7=Some graduate/professional school; 8=Master's degree completed (M.A., M.S., M.Ed., etc.); 9=Doctorate degree completed (M.D., Ph.D., J.D., etc.) | 0 | 1 to 9 | -0.162 | 0.31% / 3.11% | What is the highest education level you have completed? |
| PI_1 | float64 / F8.0 | — | 1=Liberal; 2=Conservative; 3=Neither | 0 | 1 to 3 | 0.530 | 47.83% / 19.88% | Please indicate whether you self-identify as politically liberal, conservative, or neither. |
| PI_2 | float64 / F8.0 | response points | 1=Slightly; 2=Moderately; 3=Strongly | 2 | 1 to 3 | -0.152 | 20.00% / 30.63%† | Please indicate how strongly you identify as Liberal, Conservative, or neither. |
| Language | float64 / F8.0 | — | 1=Yes; 2=No | 0 | 1 to 2 | 12.629 | 99.38% / 0.62% | Is English your first or primary language? |
| Demographics_Time_1 | float64 / F8.2 | seconds | — | 0 | 1.328 to 234.228 | 11.512 | 0.31% / 0.31% | Timing-First Click |
| Demographics_Time_2 | float64 / F8.2 | seconds | — | 0 | 8.3 to 240.89 | 6.493 | 0.31% / 0.31% | Timing-Last Click |
| Demographics_Time_3 | float64 / F8.2 | seconds | — | 0 | 8.952 to 242.277 | 6.371 | 0.31% / 0.31% | Timing-Page Submit |
| Demographics_Time_4 | float64 / F8.2 | clicks | — | 0 | 5 to 69 | 4.168 | 30.12% / 0.31% | Timing-Click Count |
| Intro_End | float64 / F8.0 | — | 1 | 0 | 1 to 1 | — | 100.00% / 100.00% | Thank you for your participation. You have reached the end of the study. |
| Confusion | str / A2000 | — | 59 distinct | 38 | — | — | — | Did you experience any confusion at any time during the study, or have any difficulty with any pa... |
| Comments | str / A2000 | — | 88 distinct | 51 | — | — | — | Do you have any other comments you would like to share with the researchers? |
| End | float64 / F8.0 | — | 1 | 0 | 1 to 1 | — | 100.00% / 100.00% | After submitting this page, you will be redirected to a new survey which will provide details for... |
| LocationLatitude | str / A2000 | — | 310 distinct; values omitted | 0 | — | — | — | LocationLatitude |
| LocationLongitude | str / A2000 | — | 310 distinct; values omitted | 0 | — | — | — | LocationLongitude |
| LocationAccuracy | str / A2000 | — | 1 distinct | 0 | — | — | — | LocationAccuracy |
| Ineligible | float64 / F40.0 | — | 0=Pass; 1=Fail | 0 | 0 to 0 | — | 100.00% / 100.00% | Ineligible (non-White participant) |
| Eligibility_IPDuplicate | float64 / F8.2 | — | 0=Unique IP; 1=Duplicate IP - Race Change; 2=Duplicate IP - No Race Change | 0 | 0 to 2 | 3.571 | 90.99% / 2.80% | Duplicate IP Address |
| Eligibility_Race | float64 / F8.2 | — | 0=Pass; 1=Fail | 0 | 0 to 0 | — | 100.00% / 100.00% | Race (Pass = White) |
| Eligibility_Complete | float64 / F8.2 | — | 0=Complete; 1=Incomplete | 0 | 0 to 0 | — | 100.00% / 100.00% | Complete Response |
| filter_$ | float64 / F1.0 | — | 0=Not Selected; 1=Selected | 0 | 0 to 1 | -2.750 | 9.63% / 90.37% | Master_Outlier = 0 (FILTER) |
| CG_1 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.881 | 3.42% / 26.09% | — |
| CG_2 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.464 | 2.48% / 21.12% | — |
| CG_3 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | 0.075 | 11.80% / 10.25% | — |
| CG_4 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -1.058 | 0.93% / 38.20% | — |
| CG_5 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.679 | 4.04% / 22.67% | — |
| CG_6 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -1.215 | 2.17% / 36.65% | — |
| CG_7 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -1.395 | 3.42% / 44.72% | — |
| CG_8 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | 0.065 | 10.87% / 9.01% | — |
| CG_9 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -1.120 | 2.48% / 29.81% | — |
| CG_10 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -1.400 | 2.80% / 44.10% | — |
| CG_11 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | 1.063 | 38.20% / 2.80% | — |
| CG_12 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.032 | 14.60% / 14.91% | — |
| CG_13 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.911 | 3.42% / 26.71% | — |
| CG_14 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.673 | 3.42% / 18.32% | — |
| CG_15 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | 0.674 | 35.71% / 1.86% | — |
| CG_16 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -1.057 | 4.66% / 31.99% | — |
| OCG_1 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.563 | 3.11% / 16.15% | — |
| OCG_2 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.274 | 4.35% / 18.94% | — |
| OCG_3 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.240 | 6.83% / 10.25% | — |
| OCG_4 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.656 | 1.86% / 22.67% | — |
| OCG_5 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.390 | 4.97% / 18.01% | — |
| OCG_6 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.579 | 2.80% / 22.05% | — |
| OCG_7 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -1.043 | 3.73% / 29.50% | — |
| OCG_8 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.280 | 7.76% / 15.53% | — |
| OCG_9 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.851 | 2.48% / 19.88% | — |
| OCG_10 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.811 | 2.17% / 28.26% | — |
| OCG_11 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | 0.212 | 22.67% / 4.35% | — |
| OCG_12 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.325 | 6.83% / 12.42% | — |
| OCG_13 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.465 | 3.11% / 18.32% | — |
| OCG_14 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.925 | 3.42% / 22.36% | — |
| OCG_15 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | 0.261 | 18.32% / 4.97% | — |
| OCG_16 | float64 / F8.2 | — | 1, 2, 3, 4, 5 | 0 | 1 to 5 | -0.982 | 4.35% / 25.78% | — |
| IA_1 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.809 | 29.81% / 2.17% | — |
| IA_2 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.539 | 28.57% / 0.62% | — |
| IA_3 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.489 | 28.57% / 1.55% | — |
| IA_4 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 1.201 | 16.15% / 1.55% | — |
| IA_5 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.877 | 13.66% / 1.55% | — |
| IA_6 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -1.239 | 2.17% / 15.84% | — |
| IA_7 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.630 | 1.55% / 9.63% | — |
| IA_8 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -1.447 | 1.86% / 20.81% | — |
| IA_9 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 1.459 | 38.51% / 0.93% | — |
| IA_10 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 1.368 | 39.75% / 0.62% | — |
| IT_1 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.491 | 2.48% / 10.87% | — |
| IT_2 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.725 | 2.48% / 12.42% | — |
| IT_3 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.752 | 1.55% / 13.66% | — |
| IT_4 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.660 | 1.55% / 12.42% | — |
| IT_5 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -1.177 | 1.55% / 23.60% | — |
| IT_6 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.415 | 1.55% / 11.18% | — |
| GPE_1 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -1.498 | 0.62% / 25.78% | — |
| GPE_2 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -1.487 | 0.62% / 29.19% | — |
| GPE_3 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -1.683 | 0.93% / 27.33% | — |
| GPE_4 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -1.599 | 0.62% / 27.02% | — |
| GPE_5 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.998 | 0.62% / 18.94% | — |
| GPE_6 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -1.136 | 0.62% / 22.36% | — |
| GPE_7 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.701 | 0.93% / 15.22% | — |
| GPE_8 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -1.464 | 0.93% / 22.67% | — |
| BECUT_1 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.663 | 18.94% / 4.97% | — |
| BECUT_2 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 1.610 | 21.12% / 1.24% | — |
| BECUT_3 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.713 | 19.88% / 4.35% | — |
| BECUT_4 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 0.894 | 27.33% / 4.04% | — |
| BECUT_5 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 1.438 | 25.47% / 0.62% | — |
| BECUT_6 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | 1.241 | 22.05% / 0.93% | — |
| BECUT_7 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -1.132 | 2.48% / 18.01% | — |
| BECUT_8 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -1.046 | 2.48% / 17.08% | — |
| PRS_1 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.884 | 1.24% / 5.90% | — |
| PRS_2 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.390 | 1.55% / 5.90% | — |
| PRS_3 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.716 | 1.24% / 8.07% | — |
| PRS_4 | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.676 | 0.93% / 15.22% | — |
| FT_3 | float64 / F8.2 | — | — | 1 | 1 to 100 | -1.210 | 0.31% / 26.17% | — |
| FT_4 | float64 / F8.2 | — | — | 2 | 10 to 100 | -1.077 | 0.31% / 26.25% | — |
| FT_5 | float64 / F8.2 | — | — | 1 | 11 to 100 | -0.985 | 0.31% / 25.86% | — |
| FT_6 | float64 / F8.2 | — | — | 2 | 10 to 100 | -1.166 | 0.62% / 27.81% | — |
| FT_7 | float64 / F8.2 | — | — | 1 | 2 to 100 | -1.069 | 0.31% / 24.61% | — |
| FT_8 | float64 / F8.2 | — | — | 1 | 1 to 100 | -1.265 | 0.31% / 27.73% | — |
| Prej_1 | float64 / F8.2 | — | — | 0 | 10 to 100 | -0.530 | 0.31% / 26.09% | — |
| Prej_2 | float64 / F8.2 | — | — | 0 | 0 to 90 | 0.530 | 26.09% / 0.31% | — |
| ATT_1 | float64 / F8.2 | — | 3, 4, 5, 6, 7 | 0 | 3 to 7 | -7.065 | 0.62% / 0.31% | — |
| CG | float64 / F8.2 | — | — | 0 | 1 to 5 | -0.967 | 0.62% / 8.39% | Compassionate Goals |
| SI | float64 / F8.2 | — | — | 0 | 1 to 5 | 0.009 | 1.86% / 1.24% | Self-Image Goals |
| OCG | float64 / F8.2 | — | — | 0 | 1 to 5 | -0.619 | 0.93% / 8.39% | Others Compassionate Goals |
| OSI | float64 / F8.2 | — | — | 0 | 1 to 5 | -0.396 | 1.86% / 0.93% | Others Self-Image Goals |
| IA | float64 / F8.2 | — | — | 0 | 1 to 7 | 0.637 | 8.39% / 0.31% | Negative Emotions |
| IT | float64 / F8.2 | — | — | 0 | 1 to 7 | -0.706 | 0.93% / 6.83% | Interpersonal Trust |
| GPE | float64 / F8.2 | — | — | 0 | 1 to 7 | -1.460 | 0.62% / 11.80% | Group Performance Expectations |
| BE | float64 / F8.2 | — | — | 0 | 1 to 7 | 0.661 | 9.63% / 0.62% | Bias Expectations |
| CUT | float64 / F8.2 | — | — | 0 | 1 to 7 | 0.977 | 13.98% / 0.31% | Concerns About Unfair Treatment |
| BECUT | float64 / F8.2 | — | — | 0 | 1 to 6.833333 | 0.759 | 9.01% / 0.31% | Bias Expectations and Concerns About Unfair Treatment |
| BELONG | float64 / F8.2 | — | — | 0 | 1 to 7 | -1.054 | 1.86% / 13.35% | Belonging |
| PRS | float64 / F8.2 | — | — | 0 | 1 to 7 | -0.708 | 0.93% / 4.66% | Availability of Opportunities |
| FT_1 | float64 / F8.2 | — | — | 1 | 0 to 93 | 1.075 | 28.35% / 0.31% | White Feeling Thermometer |
| FT_2 | float64 / F8.2 | — | — | 2 | 0 to 98 | 1.278 | 26.56% / 0.31% | Black Feeling Thermometer |
| Prej | float64 / F8.2 | — | — | 0 | -80 to 100 | -0.530 | 0.31% / 26.09% | Behavioral Prejudice |
| LEI | float64 / F8.2 | — | — | 0 | 1 to 7 | -0.009 | 2.17% / 0.62% | Level of Ethnic Identification |
| CSE_Global | float64 / F8.2 | — | — | 0 | 2.375 to 6.875 | 0.122 | 0.31% / 0.31% | Collective Self-Esteem Global |
| CSE_Membership | float64 / F8.2 | — | — | 0 | 2.5 to 7 | -0.162 | 0.31% / 3.42% | Collective Self-Esteem Membership |
| CSE_Private | float64 / F8.2 | — | — | 0 | 2.25 to 7 | -0.436 | 0.31% / 6.21% | Collective Self-Esteem Private |
| CSE_Public | float64 / F8.2 | — | — | 0 | 1 to 7 | -0.526 | 0.31% / 3.11% | Collective Self-Esteem Public |
| CSE_Importance | float64 / F8.2 | — | — | 0 | 1 to 7 | 0.125 | 5.90% / 1.86% | Collective Self-Esteem Importance |
| PIRD | float64 / F8.2 | — | — | 0 | 1 to 7 | -0.717 | 0.31% / 2.80% | Perceived Intentionality of Race Discrimination |
| NTB | float64 / F8.2 | — | — | 0 | 1 to 7 | -0.285 | 1.86% / 1.24% | Need to Belong |
| PC_Amount | float64 / F8.2 | — | — | 0 | 1 to 7 | 0.296 | 0.31% / 0.93% | Amount of Previous Contact |
| PC_Quality | float64 / F8.2 | — | — | 0 | 1 to 7 | -0.620 | 0.31% / 6.21% | Quality of Previous Contact |
| Conservatism | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 2 | 1 to 7 | 0.229 | 17.50% / 8.44% | — |
| Belong_r | float64 / F8.2 | — | — | 0 | 1 to 7 | 1.054 | 13.35% / 1.86% | — |
| GPE_r | float64 / F8.2 | — | — | 0 | 1 to 7 | 1.460 | 11.80% / 0.62% | — |
| MC_3_1 | float64 / F8.2 | — | branch field | — | — | — | — | — |
| MC_3_2 | float64 / F8.2 | — | branch field | — | — | — | — | — |
| MC_3_3 | float64 / F8.2 | — | branch field | — | — | — | — | — |
| MC_3_4 | float64 / F8.2 | — | branch field | — | — | — | — | — |
| MC_4 | float64 / F8.2 | — | branch field | — | — | — | — | — |
| MC_5 | float64 / F8.2 | — | branch field | — | — | — | — | — |
| MC_6 | float64 / F8.2 | — | branch field | — | — | — | — | — |
| ID | float64 / F6.0 | — | 322 distinct; values omitted | 0 | — | — | — | Source (B) |
| WC | float64 / F3.0 | — | — | 0 | 10 to 294 | 1.741 | 0.31% / 0.31% | — |
| Analytic | float64 / F31.15 | — | — | 0 | 1 to 96.18 | 0.077 | 0.31% / 0.31% | — |
| Clout | float64 / F31.15 | — | — | 0 | 1 to 99 | 0.147 | 0.31% / 0.62% | — |
| Authentic | float64 / F31.15 | — | — | 0 | 1 to 99 | 1.082 | 9.32% / 0.62% | — |
| Tone | float64 / F31.15 | — | — | 0 | 1 to 99 | -2.511 | 0.62% / 50.62% | — |
| WPS | float64 / F31.15 | — | — | 0 | 5.67 to 99 | 4.868 | 0.31% / 0.31% | — |
| Sixltr | float64 / F31.15 | — | — | 0 | 0 to 37.14 | 0.086 | 0.31% / 0.31% | — |
| Dic | float64 / F31.15 | — | — | 0 | 74.07 to 100 | -0.627 | 0.31% / 1.24% | — |
| function | float64 / F31.15 | — | — | 0 | 43.75 to 76.92 | 0.396 | 0.31% / 0.31% | — |
| pronoun | float64 / F31.15 | — | — | 0 | 7.14 to 30 | 0.204 | 0.31% / 0.31% | — |
| ppron | float64 / F31.15 | — | — | 0 | 0 to 23.08 | 0.263 | 0.62% / 0.62% | — |
| i | float64 / F31.15 | — | — | 0 | 0 to 20 | 0.495 | 2.80% / 0.31% | — |
| we | float64 / F32.15 | — | — | 0 | 0 to 10.94 | 1.918 | 52.48% / 0.31% | — |
| you | float64 / F31.15 | — | — | 0 | 0 to 7.41 | 4.923 | 89.75% / 0.31% | — |
| shehe | float64 / F32.15 | — | — | 0 | 0 to 11.54 | 1.333 | 37.58% / 0.31% | — |
| they | float64 / F32.15 | — | — | 0 | 0 to 7.14 | 2.089 | 60.25% / 0.93% | — |
| ipron | float64 / F31.15 | — | — | 0 | 0 to 14.29 | 0.203 | 4.35% / 0.31% | — |
| article | float64 / F31.15 | — | — | 0 | 0 to 11.76 | 0.232 | 1.86% / 0.31% | — |
| prep | float64 / F31.15 | — | — | 0 | 0 to 26.32 | -0.292 | 0.31% / 0.31% | — |
| auxverb | float64 / F31.15 | — | — | 0 | 2.27 to 30.77 | 0.400 | 0.31% / 0.31% | — |
| adverb | float64 / F31.15 | — | — | 0 | 0 to 15 | 0.850 | 12.11% / 0.31% | — |
| conj | float64 / F31.15 | — | — | 0 | 0 to 16.33 | -0.140 | 2.80% / 0.31% | — |
| negate | float64 / F31.15 | — | — | 0 | 0 to 7.69 | 1.313 | 45.34% / 0.31% | — |
| verb | float64 / F31.15 | — | — | 0 | 9.09 to 38.46 | 0.398 | 0.31% / 0.31% | — |
| adj | float64 / F31.15 | — | — | 0 | 0 to 20 | 0.657 | 4.97% / 0.31% | — |
| compare | float64 / F31.15 | — | — | 0 | 0 to 12 | 0.765 | 15.84% / 0.62% | — |
| interrog | float64 / F32.15 | — | — | 0 | 0 to 7.69 | 1.444 | 53.42% / 0.31% | — |
| number | float64 / F31.15 | — | — | 0 | 0 to 6.98 | 2.846 | 72.98% / 0.31% | — |
| quant | float64 / F31.15 | — | — | 0 | 0 to 8.22 | 0.755 | 30.12% / 0.31% | — |
| affect | float64 / F31.15 | — | — | 0 | 0 to 20 | 0.511 | 0.93% / 0.31% | — |
| posemo | float64 / F31.15 | — | — | 0 | 0 to 20 | 0.661 | 1.24% / 0.31% | — |
| negemo | float64 / F31.15 | — | — | 0 | 0 to 7.58 | 3.244 | 69.88% / 0.31% | — |
| anx | float64 / F31.15 | — | — | 0 | 0 to 4.55 | 4.555 | 89.13% / 0.31% | — |
| anger | float64 / F4.2 | — | — | 0 | 0 to 3.7 | 6.427 | 93.79% / 0.31% | — |
| sad | float64 / F31.15 | — | 0, 0.34, 0.81, 0.97, 1, 1.08, 1.1, 1.27, 1.45, 1.52, 1.64 | 0 | 0 to 1.64 | 5.744 | 96.58% / 0.31% | — |
| social | float64 / F31.15 | — | — | 0 | 0 to 27.27 | 0.271 | 2.80% / 0.31% | — |
| family | float64 / F4.2 | — | 0, 0.75, 1.02, 1.06, 1.19, 1.28, 1.49, 1.56 | 0 | 0 to 1.56 | 7.043 | 97.83% / 0.31% | — |
| friend | float64 / F32.15 | — | — | 0 | 0 to 4 | 2.854 | 82.30% / 0.31% | — |
| female | float64 / F32.15 | — | — | 0 | 0 to 11.54 | 2.116 | 62.42% / 0.31% | — |
| male | float64 / F32.15 | — | — | 0 | 0 to 9.09 | 2.395 | 71.74% / 0.31% | — |
| cogproc | float64 / F31.15 | — | — | 0 | 3.57 to 40.74 | 0.360 | 0.31% / 0.31% | — |
| insight | float64 / F31.15 | — | — | 0 | 0 to 23.53 | 1.582 | 4.66% / 0.31% | — |
| cause | float64 / F32.15 | — | — | 0 | 0 to 8.16 | 1.198 | 38.51% / 0.31% | — |
| discrep | float64 / F31.15 | — | — | 0 | 0 to 16.67 | 0.754 | 8.07% / 0.31% | — |
| tentat | float64 / F31.15 | — | — | 0 | 0 to 11.43 | 0.719 | 24.53% / 0.31% | — |
| certain | float64 / F31.15 | — | — | 0 | 0 to 11.76 | 1.766 | 37.27% / 0.31% | — |
| differ | float64 / F31.15 | — | — | 0 | 0 to 14.89 | 0.961 | 23.29% / 0.31% | — |
| percept | float64 / F31.15 | — | — | 0 | 0 to 10.2 | 0.888 | 22.36% / 0.31% | — |
| see | float64 / F31.15 | — | — | 0 | 0 to 10.2 | 2.017 | 51.55% / 0.31% | — |
| hear | float64 / F31.15 | — | — | 0 | 0 to 3.45 | 2.393 | 78.88% / 0.31% | — |
| feel | float64 / F32.15 | — | — | 0 | 0 to 7.14 | 1.957 | 62.11% / 0.31% | — |
| bio | float64 / F32.15 | — | — | 0 | 0 to 3.7 | 2.289 | 75.16% / 0.31% | — |
| body | float64 / F32.15 | — | — | 0 | 0 to 2.15 | 3.658 | 91.61% / 0.31% | — |
| health | float64 / F31.15 | — | — | 0 | 0 to 2.53 | 4.241 | 91.30% / 0.31% | — |
| sexual | float64 / F31.15 | — | 0, 0.68, 0.77, 0.84, 0.9, 0.91, 1.12, 1.72, 3.7 | 0 | 0 to 3.7 | 10.886 | 97.52% / 0.31% | — |
| ingest | float64 / F4.2 | — | — | 0 | 0 to 1.72 | 4.973 | 95.03% / 0.31% | — |
| drives | float64 / F31.15 | — | — | 0 | 0 to 29.69 | 0.660 | 0.62% / 0.31% | — |
| affiliation | float64 / F31.15 | — | — | 0 | 0 to 20 | 1.626 | 22.36% / 0.31% | — |
| achieve | float64 / F31.15 | — | — | 0 | 0 to 21.43 | 1.014 | 3.11% / 0.31% | — |
| power | float64 / F32.15 | — | — | 0 | 0 to 7.69 | 0.916 | 31.37% / 0.31% | — |
| reward | float64 / F31.15 | — | — | 0 | 0 to 20 | 1.764 | 19.57% / 0.31% | — |
| risk | float64 / F31.15 | — | — | 0 | 0 to 7.41 | 4.645 | 81.37% / 0.31% | — |
| focuspast | float64 / F32.15 | — | — | 0 | 0 to 7.35 | 2.017 | 60.25% / 0.31% | — |
| focuspresent | float64 / F31.15 | — | — | 0 | 3.57 to 35.29 | 0.375 | 0.31% / 0.31% | — |
| focusfuture | float64 / F32.15 | — | — | 0 | 0 to 15.79 | 2.099 | 40.37% / 0.31% | — |
| relativ | float64 / F31.15 | — | — | 0 | 0 to 21.25 | 0.450 | 3.42% / 0.31% | — |
| motion | float64 / F32.15 | — | — | 0 | 0 to 7.14 | 1.498 | 51.55% / 0.31% | — |
| space | float64 / F31.15 | — | — | 0 | 0 to 17.54 | 0.639 | 5.28% / 0.31% | — |
| time | float64 / F31.15 | — | — | 0 | 0 to 10.17 | 1.127 | 37.89% / 0.31% | — |
| work | float64 / F31.15 | — | — | 0 | 0 to 21.62 | 0.480 | 1.24% / 0.31% | — |
| leisure | float64 / F32.15 | — | — | 0 | 0 to 8.82 | 3.412 | 71.12% / 0.31% | — |
| home | float64 / F32.15 | — | 0, 0.34, 0.56, 0.75, 0.93, 1.19, 1.28, 1.49, 1.56, 2.44 | 0 | 0 to 2.44 | 7.657 | 96.89% / 0.31% | — |
| money | float64 / F31.15 | — | — | 0 | 0 to 3.45 | 3.775 | 88.82% / 0.31% | — |
| relig | float64 / F32.15 | — | — | 0 | 0 to 2.33 | 4.372 | 93.48% / 0.31% | — |
| death | float64 / F4.2 | — | 0, 0.99, 3.45 | 0 | 0 to 3.45 | 16.298 | 99.38% / 0.31% | — |
| informal | float64 / F32.15 | — | — | 0 | 0 to 8 | 2.848 | 68.63% / 0.31% | — |
| swear | float64 / F4.2 | — | 0, 0.95, 1.27, 1.92, 2.44, 3.7, 4 | 0 | 0 to 4 | 9.107 | 98.14% / 0.31% | — |
| netspeak | float64 / F32.15 | — | 0, 0.56, 0.57, 0.7, 0.95, 1.01, 1.28, 1.56, 1.64, 1.96, 2, 2.04 | 0 | 0 to 2.04 | 5.722 | 95.96% / 0.31% | — |
| assent | float64 / F32.15 | — | — | 0 | 0 to 7.14 | 6.427 | 91.61% / 0.31% | — |
| nonflu | float64 / F31.15 | — | — | 0 | 0 to 5 | 2.627 | 81.37% / 0.31% | — |
| filler | float64 / F4.2 | — | 0, 1.52 | 0 | 0 to 1.52 | 17.944 | 99.69% / 0.31% | — |
| AllPunc | float64 / F31.15 | — | — | 0 | 0 to 25.71 | 0.497 | 2.17% / 0.31% | — |
| Period | float64 / F31.15 | — | — | 0 | 0 to 17.65 | 0.400 | 2.48% / 0.31% | — |
| Comma | float64 / F32.15 | — | — | 0 | 0 to 17.14 | 1.665 | 36.96% / 0.31% | — |
| Colon | float64 / F4.2 | — | 0, 1.82 | 0 | 0 to 1.82 | 17.944 | 99.69% / 0.31% | — |
| SemiC | float64 / F4.2 | — | 0, 0.75, 0.81, 0.95, 0.98, 1.23, 1.67, 1.92 | 0 | 0 to 1.92 | 7.814 | 97.83% / 0.31% | — |
| QMark | float64 / F4.2 | — | 0, 0.71, 0.95, 1.28, 4.29 | 0 | 0 to 4.29 | 14.837 | 98.76% / 0.31% | — |
| Exclam | float64 / F32.15 | — | 0, 0.57, 0.81, 1.27, 1.44, 1.79 | 0 | 0 to 1.79 | 9.216 | 98.45% / 0.31% | — |
| Dash | float64 / F32.15 | — | — | 0 | 0 to 3.81 | 3.846 | 89.13% / 0.31% | — |
| Quote | float64 / F4.2 | — | 0, 0.68, 0.75, 0.97, 1.57, 1.69, 2.27, 2.56, 2.9, 2.99, 3.03, 3.23 | 0 | 0 to 3.23 | 5.835 | 95.96% / 0.31% | — |
| Apostro | float64 / F32.15 | — | — | 0 | 0 to 14.29 | 2.544 | 55.59% / 0.31% | — |
| Parenth | float64 / F4.2 | — | 0, 0.62, 1.42, 1.6, 1.96, 1.98, 1.99, 2, 2.67, 3.03, 3.28, 3.92 | 0 | 0 to 3.92 | 6.266 | 96.58% / 0.31% | — |
| OtherP | float64 / F31.15 | — | — | 0 | 0 to 3.45 | 6.971 | 95.65% / 0.31% | — |
| Contact | float64 / F8.2 | — | — | 0 | 2.666667 to 49 | 0.565 | 0.31% / 0.93% | — |
| Diversity | float64 / F40.0 | — | 1=Colorblind; 2=Multicultural; 3=Status-Threat-Only; 4=Control | 0 | 1 to 4 | 0.040 | 25.47% / 25.16% | Diversity |
| D_MCCB | float64 / F8.2 | — | 0=MC, STO, Control; 1=CB | 0 | 0 to 1 | 1.132 | 74.53% / 25.47% | Diversity (MC vs CB) |
| D_MCSTO | float64 / F8.2 | — | 0=MC, CB, Control; 1=STO | 0 | 0 to 1 | 1.270 | 76.71% / 23.29% | Diversity (MC vs STO) |
| D_MCControl | float64 / F8.2 | — | 0=MC, CB, STO; 1=Control | 0 | 0 to 1 | 1.151 | 74.84% / 25.16% | Diversity (MC vs Control) |
| Gender | float64 / F8.0 | — | -0.5, 0.5 | 0 | -0.5 to 0.5 | -0.239 | 44.10% / 55.90% | What is your gender? |
| ATT1_Check | float64 / F8.2 | — | 0, 1 | 0 | 0 to 1 | 5.755 | 97.20% / 2.80% | — |
| MC4_Check | float64 / F8.2 | — | 0, 1 | 0 | 0 to 1 | 10.263 | 99.07% / 0.93% | — |
| MC5_Check | float64 / F8.2 | — | 0, 1 | 0 | 0 to 1 | 4.498 | 95.65% / 4.35% | — |
| MC6_Check | float64 / F8.2 | — | 0, 1 | 0 | 0 to 1 | 4.164 | 95.03% / 4.97% | — |
| Master_Outlier | float64 / F8.2 | — | 0, 1 | 0 | 0 to 1 | 2.750 | 90.37% / 9.63% | — |
| GD_Valued | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -1.563 | 8.07% / 48.76% | Group Differences Valued |
| GD_Acknowledged | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -1.195 | 8.07% / 43.48% | Group Differences Acknowledged |
| Whites_Valued | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 1 | 1 to 7 | -1.578 | 2.49% / 55.14% | Whites' Differences Valued |
| Minorities_Valued | float64 / F8.2 | — | — | 2 | 1 to 7 | -2.006 | 0.94% / 62.19% | Minorities' Differences Valued |
| Whites_Included | float64 / F8.2 | — | 1, 2, 3, 4, 5, 6, 7 | 0 | 1 to 7 | -0.716 | 5.59% / 35.09% | Whites Included |
| ZBECUT | float64 / F11.5 | — | — | 0 | -1.439094 to 3.752517 | 0.759 | 9.01% / 0.31% | Zscore: Bias Expectations and Concerns About Unfair Treatment |
| ZBE | float64 / F11.5 | — | — | 0 | -1.415624 to 3.360254 | 0.661 | 9.63% / 0.62% | Zscore: Bias Expectations |
| ZCUT | float64 / F11.5 | — | — | 0 | -1.276366 to 3.985241 | 0.977 | 13.98% / 0.31% | Zscore: Concerns About Unfair Treatment |
| ZBelong | float64 / F11.5 | — | — | 0 | -3.150886 to 1.252378 | -1.054 | 1.86% / 13.35% | Zscore: Belonging |
| ZBelong_r | float64 / F11.5 | — | — | 0 | -1.252378 to 3.150886 | 1.054 | 13.35% / 1.86% | Zscore(Belong_r) |
| ZNegEmot | float64 / F11.5 | — | — | 0 | -1.375878 to 3.432725 | 0.637 | 8.39% / 0.31% | Zscore: Negative Emotions |
| ZGPE | float64 / F11.5 | — | — | 0 | -4.923657 to 1.32532 | -1.460 | 0.62% / 11.80% | Zscore: Group Performance Expectations |
| ZGPE_r | float64 / F11.5 | — | — | 0 | -1.32532 to 4.923657 | 1.460 | 11.80% / 0.62% | Zscore(GPE_r) |
| ZCG | float64 / F11.5 | — | — | 0 | -4.197058 to 1.46875 | -0.967 | 0.62% / 8.39% | Zscore: Compassionate Goals |
| ZSI | float64 / F11.5 | — | — | 0 | -2.568996 to 2.756841 | 0.009 | 1.86% / 1.24% | Zscore: Self-Image Goals |
| ZOCG | float64 / F11.5 | — | — | 0 | -3.314361 to 1.62078 | -0.619 | 0.93% / 8.39% | Zscore: Others Compassionate Goals |
| ZOSI | float64 / F11.5 | — | — | 0 | -2.914611 to 2.329479 | -0.396 | 1.86% / 0.93% | Zscore: Others Self-Image Goals |
| ZIT | float64 / F11.5 | — | — | 0 | -3.669058 to 1.6614 | -0.706 | 0.93% / 6.83% | Zscore: Interpersonal Trust |
| ZPRS | float64 / F11.5 | — | — | 0 | -3.750304 to 1.961629 | -0.708 | 0.93% / 4.66% | Zscore: Availability of Opportunities |
| ZW_Prej | float64 / F11.5 | — | — | 1 | -0.9477696 to 4.329934 | 1.075 | 28.35% / 0.31% | Zscore: White Feeling Thermometer |
| ZB_Prej | float64 / F11.5 | — | — | 2 | -0.9373946 to 3.640817 | 1.278 | 26.56% / 0.31% | Zscore: Black Feeling Thermometer |
| ZBeh_Prej | float64 / F11.5 | — | — | 0 | -3.295963 to 1.130014 | -0.530 | 0.31% / 26.09% | Zscore: Behavioral Prejudice |
| ZLEI | float64 / F11.5 | — | — | 0 | -2.188821 to 2.611181 | -0.009 | 2.17% / 0.62% | Zscore: Level of Ethnic Identification |
| ZCSE_Global | float64 / F11.5 | — | — | 0 | -2.892127 to 2.426713 | 0.122 | 0.31% / 0.31% | Zscore: Collective Self-Esteem Global |
| ZCSE_Membership | float64 / F11.5 | — | — | 0 | -2.765806 to 1.913754 | -0.162 | 0.31% / 3.42% | Zscore: Collective Self-Esteem Membership |
| ZCSE_Private | float64 / F11.5 | — | — | 0 | -3.013608 to 1.570493 | -0.436 | 0.31% / 6.21% | Zscore: Collective Self-Esteem Private |
| ZCSE_Public | float64 / F11.5 | — | — | 0 | -3.724594 to 1.770569 | -0.526 | 0.31% / 3.11% | Zscore: Collective Self-Esteem Public |
| ZCSE_Importance | float64 / F11.5 | — | — | 0 | -1.814109 to 2.234241 | 0.125 | 5.90% / 1.86% | Zscore: Collective Self-Esteem Importance |
| ZPIRD | float64 / F11.5 | — | — | 0 | -3.059876 to 1.727879 | -0.717 | 0.31% / 2.80% | Zscore: Perceived Intentionality of Race Discrimination |
| ZNTB | float64 / F11.5 | — | — | 0 | -2.464924 to 2.216554 | -0.285 | 1.86% / 1.24% | Zscore: Need to Belong |
| ZPC_Amount | float64 / F11.5 | — | — | 0 | -2.56214 to 2.993477 | 0.296 | 0.31% / 0.93% | Zscore: Amount of Previous Contact |
| ZPC_Quality | float64 / F11.5 | — | — | 0 | -3.770155 to 1.645413 | -0.620 | 0.31% / 6.21% | Zscore: Quality of Previous Contact |
| ZConservatism | float64 / F11.5 | — | -1.322416, -0.8125687, -0.3027217, 0.2071253, 0.7169724, 1.226819, 1.736666 | 2 | -1.322416 to 1.736666 | 0.229 | 17.50% / 8.44% | Zscore(Conservatism) |
| ZContact | float64 / F8.2 | — | — | 0 | -6.049488 to 5.91763 | 1.441 | 0.31% / 0.31% | — |
| CBvsMC | float64 / F8.2 | — | -0.5, 0.5 | 156 | -0.5 to 0.5 | -0.024 | 49.40% / 50.60% | CBvsMC |
| ZGD_Valued | float64 / F11.5 | — | -2.602229, -2.049877, -1.497525, -0.9451735, -0.3928216, 0.1595302, 0.711882 | 0 | -2.602229 to 0.711882 | -1.563 | 8.07% / 48.76% | Zscore: Group Differences Valued |
| ZGD_Acknowledged | float64 / F11.5 | — | -2.366572, -1.83738, -1.308189, -0.7789967, -0.2498048, 0.279387, 0.8085788 | 0 | -2.366572 to 0.8085788 | -1.195 | 8.07% / 43.48% | Zscore: Group Differences Acknowledged |
| ZWhites_Included | float64 / F11.5 | — | -2.335354, -1.776258, -1.217162, -0.6580663, -0.0989704, 0.4601255, 1.019221 | 0 | -2.335354 to 1.019221 | -0.716 | 5.59% / 35.09% | Zscore: Whites Included |
| ZWhites_Valued | float64 / F11.5 | — | -3.397501, -2.715451, -2.033401, -1.351351, -0.6693013, 0.0127486, 0.6947985 | 1 | -3.397501 to 0.6947985 | -1.578 | 2.49% / 55.14% | Zscore: Whites' Differences Valued |
| ZMinorities_Valued | float64 / F11.5 | — | — | 2 | -4.708147 to 0.6160754 | -2.006 | 0.94% / 62.19% | Zscore: Minorities' Differences Valued |
