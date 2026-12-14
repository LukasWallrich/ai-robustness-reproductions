# Released data schema

Field definitions, scale codings, and units are in the [Study 1](../intake/codebook/study1.md) and [Study 2](../intake/codebook/study2.md) dictionaries. The audit uses the released working copies before analytic filters. It summarises fields unconditionally. Missingness includes blanks, literal `NA`, the explicit `#N/A` and `Error` markers, and redacted cells. The zero-coded birth year is retained in the descriptive range and flagged separately. Blank role-list cells, unselected checkboxes, and skipped survey branches contribute to the missingness counts.

The tables give distinct observed levels or values, missing cells, and observed ranges. Numeric skew is the adjusted sample skewness. Floor and ceiling percentages use nonmissing values, with documented scale endpoints where available and observed bounds elsewhere. Dashes indicate an inapplicable or undefined statistic. Non-numeric fields show category labels where useful or the number of distinct strings for IDs and free text. Survey timestamps show date ranges. `RaceID` is an index.

## `CandidateData.csv`

One candidate or appointee per event row. The 3,637 race IDs have 1–5 rows each (median 2), and 3,101 repeat. `RaceID + Candidate` is unique. The 3,862 distinct candidate-name strings can recur across events. The file covers 50 states.

**Dimensions and missingness**. 6,894 rows, 20 fields, 28 of 137,880 cells missing (0.02%), 28 rows with at least one missing field.

| Field | Type | Distinct | Missing | Observed range or levels | Skew | Floor / ceiling |
| --- | --- | ---: | ---: | --- | ---: | ---: |
| `RaceID` | integer ID | 3,637 | 0 | 1 to 3637 | — | — |
| `State` | text | 50 | 0 | — | — | — |
| `Office` | text | 4 | 0 | Governor, Senate Class I, Senate Class II, Senate Class III | — | — |
| `Gov1Sen0` | integer | 2 | 0 | 0, 1 | 0.15 | 53.8% / 46.2% |
| `Year` | integer | 97 | 0 | 1920 to 2016 | 0.10 | 2.1% / 1.4% |
| `Type` | text | 4 | 0 | Appointment, General Election, Special Election, Succession | — | — |
| `Election1Appointment2` | integer | 2 | 0 | 1, 2 | 4.04 | 94.8% / 5.2% |
| `Party` | text | 33 | 0 | — | — | — |
| `Candidate` | text | 3,862 | 0 | — | — | — |
| `Female1Male0` | integer | 2 | 28 | 0, 1 | 3.88 | 94.4% / 5.6% |
| `isBlack` | integer | 2 | 0 | 0, 1 | 41.49 | 99.9% / 0.1% |
| `isHispanic` | integer | 1 | 0 | 0 | — | 100.0% / 0.0% |
| `isAsian` | integer | 2 | 0 | 0, 1 | 37.10 | 99.9% / 0.1% |
| `isMinority` | integer | 2 | 0 | 0, 1 | 27.63 | 99.9% / 0.1% |
| `Won` | integer | 2 | 0 | 0, 1 | -0.11 | 47.2% / 52.8% |
| `Incumbent` | integer | 2 | 0 | 0, 1 | 0.81 | 68.7% / 31.3% |
| `RunningAgainstIncumbent` | integer | 2 | 0 | 0, 1 | 0.82 | 69.0% / 31.0% |
| `PresidentialYear` | integer | 2 | 0 | 0, 1 | 0.29 | 57.3% / 42.7% |
| `NumberCompetitiveCandidates` | integer | 5 | 0 | 1, 2, 3, 4, 5 | 0.64 | 7.8% / 0.1% |
| `PercentageVotes` | decimal | 3,586 | 0 | 0.1007 to 1 | 0.90 | 0.0% / 6.6% |

## `RiskPoolData.csv`

One recorded term or office stint per row, with an observed start and end year. The 7,170 name–office–jurisdiction IDs have 1–30 rows (median 2), and 3,723 repeat. The 6,950 harmonised name strings have 1–30 rows (median 2), and 3,808 repeat. Multiple terms and offices are expected. The file includes the 50 states, District of Columbia and Guam. It precedes the person-year panel.

**Dimensions and missingness**. 26,721 rows, 15 fields, 25,097 of 400,815 cells missing (6.26%), 25,070 rows with at least one missing field.

| Field | Type | Distinct | Missing | Observed range or levels | Skew | Floor / ceiling |
| --- | --- | ---: | ---: | --- | ---: | ---: |
| `NameOfficeState` | text | 7,170 | 0 | — | — | — |
| `State` | text | 52 | 0 | — | — | — |
| `OriginalName` | text | 7,078 | 0 | — | — | — |
| `Start` | integer | 174 | 0 | 1793 to 2018 | -0.16 | 0.0% / 0.0% |
| `End` | integer | 178 | 0 | 1794 to 2018 | -0.16 | 0.0% / 1.7% |
| `Office` | text | 4 | 0 | Attorney General, House, LtGov, Secretary of State | — | — |
| `Name` | text | 6,950 | 0 | — | — | — |
| `isBlack` | integer | 2 | 0 | 0, 1 | 5.52 | 97.0% / 3.0% |
| `isHispanic` | integer | 2 | 1 | 0, 1 | 7.42 | 98.3% / 1.7% |
| `isAsian` | integer | 2 | 0 | 0, 1 | 14.64 | 99.5% / 0.5% |
| `isMinority` | integer | 2 | 0 | 0, 1 | 4.05 | 94.8% / 5.2% |
| `LameDuck` | integer | 2 | 0 | 0, 1 | 3.68 | 93.9% / 6.1% |
| `Gender` | integer | 2 | 26 | 0, 1 | 3.59 | 93.7% / 6.3% |
| `BirthYear` | integer | 108 | 25,070 | 0 to 1984 | -29.43 | 0.1% / 0.1% |
| `EarlyBird` | integer | 2 | 0 | 0, 1 | 10.11 | 99.0% / 1.0% |

## `RoleNames.csv`

Independent text vocabularies for raw office-name matching. A row can hold labels from separate lists and has no common entity key. Blank cells are padding. Each nonblank label is unique within its own column.

**Dimensions and missingness**. 64 rows, 5 fields, 201 of 320 cells missing (62.81%), 51 rows with at least one missing field.

| Field | Type | Distinct | Missing | Observed range or levels | Skew | Floor / ceiling |
| --- | --- | ---: | ---: | --- | ---: | ---: |
| `LtGov` | text | 15 | 49 | — | — | — |
| `House` | text | 13 | 51 | — | — | — |
| `SecState` | text | 13 | 51 | — | — | — |
| `AttorneyGeneral` | text | 14 | 50 | — | — | — |
| `MultipleOfficesAndEBorLD` | text | 64 | 0 | — | — | — |

## `Polls.csv`

One row per calendar year, including years without an opinion value. `Year` is unique. This is a national time series joined to the Study 1 panel by year.

**Dimensions and missingness**. 97 rows, 2 fields, 17 of 194 cells missing (8.76%), 17 rows with at least one missing field.

| Field | Type | Distinct | Missing | Observed range or levels | Skew | Floor / ceiling |
| --- | --- | ---: | ---: | --- | ---: | ---: |
| `Year` | integer | 97 | 0 | 1920 to 2016 | 0.00 | 1.0% / 1.0% |
| `Opinion` | decimal | 63 | 17 | 33 to 95 | -0.38 | 0.0% / 0.0% |

## `gender_study1_cleaned_data.csv`

One eligible name–state opportunity-year. `NameState + Year` is unique. There are 6,445 name–state IDs with 1–32 rows (median 3), of which 4,742 repeat, and 6,439 name clusters with 1–32 rows (median 3), of which 4,743 repeat. The paper and R code cluster by `Name`. The 2,211 state-year cells have 1–58 rows (median 9). A name–state can have nonconsecutive years, and a person-year can have multiple eligible elections recorded in its opportunity fields.

**Dimensions and missingness**. 25,646 rows, 38 fields, 76,666 of 974,548 cells missing (7.87%), 23,962 rows with at least one missing field.

| Field | Type | Distinct | Missing | Observed range or levels | Skew | Floor / ceiling |
| --- | --- | ---: | ---: | --- | ---: | ---: |
| `Name` | text | 6,439 | 0 | — | — | — |
| `State` | text | 50 | 0 | — | — | — |
| `NameState` | text | 6,445 | 0 | — | — | — |
| `Gender` | integer | 2 | 0 | 0, 1 | 3.38 | 93.0% / 7.0% |
| `isMinority` | integer | 2 | 0 | 0, 1 | 4.46 | 95.6% / 4.4% |
| `Year` | integer | 97 | 0 | 1920 to 2016 | 0.06 | 2.2% / 1.7% |
| `TypeOfEvent` | text | 2 | 0 | General Election, Special Election | — | — |
| `isLtGov` | integer | 2 | 0 | 0, 1 | 3.49 | 93.4% / 6.6% |
| `isHouse` | integer | 2 | 0 | 0, 1 | -1.24 | 23.6% / 76.4% |
| `isSecState` | integer | 2 | 0 | 0, 1 | 2.98 | 91.5% / 8.5% |
| `isAG` | integer | 2 | 0 | 0, 1 | 2.97 | 91.5% / 8.5% |
| `WasHouse` | integer | 2 | 0 | 0, 1 | 19.64 | 99.7% / 0.3% |
| `WasAG` | integer | 2 | 0 | 0, 1 | 15.61 | 99.6% / 0.4% |
| `WasLtGov` | integer | 2 | 0 | 0, 1 | 14.28 | 99.5% / 0.5% |
| `WasSecState` | integer | 2 | 0 | 0, 1 | 10.86 | 99.2% / 0.8% |
| `TotalYearsServiceNoEBLD` | integer | 56 | 0 | 1 to 60 | 1.51 | 2.3% / 0.0% |
| `BirthYear` | integer | 106 | 23,902 | 0 to 1984 | -29.85 | 0.1% / 0.1% |
| `WasCandidate` | integer | 2 | 0 | 0, 1 | 6.70 | 97.9% / 2.1% |
| `Opinion` | decimal | 63 | 4,959 | 33 to 95 | -0.33 | 0.0% / 0.0% |
| `Age` | integer | 59 | 23,903 | 26 to 87 | -0.01 | 0.1% / 0.1% |
| `Age.sq` | integer | 60 | 23,902 | 676 to 3.8103e+06 | 41.75 | 0.1% / 0.1% |
| `even1odd0` | integer | 2 | 0 | 0, 1 | -3.60 | 6.3% / 93.7% |
| `TotalYearsServiceNoEBLD_log` | decimal | 56 | 0 | 0 to 4.0943 | -0.10 | 2.3% / 0.0% |
| `GovernorEvent` | integer | 2 | 0 | 0, 1 | 1.24 | 76.3% / 23.7% |
| `SenateEvent` | integer | 2 | 0 | 0, 1 | -1.24 | 23.7% / 76.3% |
| `WasCandidateEither` | integer | 2 | 0 | 0, 1 | 5.44 | 96.9% / 3.1% |
| `NumberOpportunities` | integer | 4 | 0 | 1, 2, 3, 4 | 0.71 | 55.9% / 0.2% |
| `GovEvent` | integer | 2 | 0 | 0, 1 | -0.70 | 33.6% / 66.4% |
| `SenEvent` | integer | 2 | 0 | 0, 1 | -1.24 | 23.7% / 76.3% |
| `TotalIncumbents` | integer | 4 | 0 | 0, 1, 2, 3 | 0.17 | 23.7% / 0.6% |
| `PriorRuns` | integer | 1 | 0 | 0 | — | 100.0% / 100.0% |
| `TotalYearsServiceNoEBLD_sq` | integer | 56 | 0 | 1 to 3600 | 3.89 | 2.3% / 0.0% |
| `quintile_exper2` | integer | 5 | 0 | 1, 2, 3, 4, 5 | 0.02 | 21.0% / 18.5% |
| `quintile_1` | integer | 2 | 0 | 0, 1 | 1.43 | 79.0% / 21.0% |
| `quintile_2` | integer | 2 | 0 | 0, 1 | 1.58 | 81.0% / 19.0% |
| `quintile_3` | integer | 2 | 0 | 0, 1 | 1.36 | 78.1% / 21.9% |
| `quintile_4` | integer | 2 | 0 | 0, 1 | 1.54 | 80.5% / 19.5% |
| `quintile_5` | integer | 2 | 0 | 0, 1 | 1.62 | 81.5% / 18.5% |

## `gender_study1_cleaned_data.dta`

The Stata version has the same rows, column order, missingness, and identifier structure as the CSV. After mapping `Age_sq` to CSV `Age.sq`, values agree apart from floating-point differences in the log of experience (maximum absolute difference below 1e−15). The DTA has 34 double-valued or text columns and four Stata long columns (`TotalYearsServiceNoEBLD`, `WasCandidate`, `WasCandidateEither`, `NumberOpportunities`). It has no variable or value labels. The preceding dictionary and univariate table apply to this export too.

**Dimensions and missingness**. 25,646 rows, 38 fields, 76,666 of 974,548 cells missing (7.87%), 23,962 rows with at least one missing field.

## `gender_study2_raw_data.csv`

One Qualtrics response per observation. The first three logical records are field names, question labels, and import IDs. `ResponseId` is unique. The release provides one assigned vignette per response and separately counterbalanced measure order. The second comprehension-check column is a retry measure. There is no repeated exposure or crossover. Respondent-level repeats across response IDs cannot be checked from the redacted link fields.

**Dimensions and missingness**. 430 rows, 55 fields, 8,755 of 23,650 cells missing (37.02%), 430 rows with at least one missing field.

| Field | Type | Distinct | Missing | Observed range or levels | Skew | Floor / ceiling |
| --- | --- | ---: | ---: | --- | ---: | ---: |
| `StartDate` | datetime | 348 | 0 | 2022-02-25 to 2022-03-02 | — | — |
| `EndDate` | datetime | 345 | 0 | 2022-02-25 to 2022-03-02 | — | — |
| `Status` | integer | 1 | 0 | 0 | — | 100.0% / 100.0% |
| `IPAddress` | redacted text | 0 | 430 | Redaction marker only | — | — |
| `Progress` | integer | 1 | 0 | 100 | — | 0.0% / 100.0% |
| `Duration (in seconds)` | integer | 288 | 0 | 14 to 2886 | 4.52 | 0.2% / 0.2% |
| `Finished` | integer | 1 | 0 | 1 | — | 0.0% / 100.0% |
| `RecordedDate` | datetime | 344 | 0 | 2022-02-25 to 2022-03-02 | — | — |
| `ResponseId` | text | 430 | 0 | — | — | — |
| `RecipientLastName` | ID or contact text | 0 | 430 | — | — | — |
| `RecipientFirstName` | ID or contact text | 0 | 430 | — | — | — |
| `RecipientEmail` | ID or contact text | 0 | 430 | — | — | — |
| `ExternalReference` | ID or contact text | 0 | 430 | — | — | — |
| `LocationLatitude` | redacted text | 0 | 430 | Redaction marker only | — | — |
| `LocationLongitude` | redacted text | 0 | 430 | Redaction marker only | — | — |
| `DistributionChannel` | text | 1 | 0 | anonymous | — | — |
| `UserLanguage` | text | 1 | 0 | EN | — | — |
| `consent` | integer | 1 | 0 | 1 | — | 0.0% / 100.0% |
| `attention` | integer | 3 | 0 | 3, 4, 5 | -7.47 | 0.9% / 97.7% |
| `attention_5_TEXT` | text | 4 | 12 | — | — | — |
| `comp_check` | integer | 2 | 12 | 0, 1 | -8.20 | 1.4% / 98.6% |
| `comp_check_2` | integer | 2 | 424 | 0, 1 | 0.97 | 66.7% / 33.3% |
| `run_likelihood` | integer | 5 | 16 | 1, 2, 3, 4, 5 | -0.08 | 11.8% / 11.8% |
| `choice` | integer | 2 | 16 | 0, 1 | -0.43 | 39.6% / 60.4% |
| `self_qualified` | integer | 5 | 16 | 1, 2, 3, 4, 5 | -0.41 | 4.3% / 20.0% |
| `self_competent` | integer | 5 | 16 | 1, 2, 3, 4, 5 | -0.56 | 4.3% / 19.6% |
| `self_skills` | integer | 5 | 16 | 1, 2, 3, 4, 5 | -0.48 | 5.1% / 19.1% |
| `self_succeed` | integer | 5 | 16 | 1, 2, 3, 4, 5 | -0.30 | 5.1% / 15.0% |
| `other_likelihood` | integer | 5 | 16 | 1, 2, 3, 4, 5 | -0.07 | 6.5% / 6.8% |
| `other_qualified` | integer | 5 | 16 | 1, 2, 3, 4, 5 | -0.40 | 5.6% / 11.1% |
| `other_competent` | integer | 5 | 16 | 1, 2, 3, 4, 5 | -0.31 | 2.7% / 12.6% |
| `other_skills` | integer | 5 | 16 | 1, 2, 3, 4, 5 | -0.31 | 4.6% / 13.3% |
| `other_succeed` | integer | 5 | 16 | 1, 2, 3, 4, 5 | -0.29 | 4.3% / 9.9% |
| `male` | integer | 3 | 16 | 0, 1, 2 | -0.25 | 42.8% / 0.2% |
| `male_2_TEXT` | text | 1 | 429 | — | — | — |
| `age` | integer | 42 | 16 | 23 to 64 | 0.33 | 0.2% / 0.2% |
| `race_wh5_1` | integer | 1 | 400 | 1 | — | 0.0% / 100.0% |
| `race_wh5_2` | integer | 1 | 427 | 1 | — | 0.0% / 100.0% |
| `race_wh5_3` | integer | 1 | 393 | 1 | — | 0.0% / 100.0% |
| `race_wh5_4` | integer | 1 | 429 | 1 | — | 0.0% / 100.0% |
| `race_wh5_5` | integer | 1 | 89 | 1 | — | 0.0% / 100.0% |
| `race_wh5_6` | integer | 1 | 404 | 1 | — | 0.0% / 100.0% |
| `race_wh5_7` | integer | 1 | 428 | 1 | — | 0.0% / 100.0% |
| `race_wh5_7_TEXT` | text | 2 | 428 | — | — | — |
| `free_response` | text | 413 | 16 | — | — | — |
| `feedback` | text | 91 | 296 | — | — | — |
| `PROLIFIC_PID` | ID or contact text | 0 | 430 | — | — | — |
| `STUDY_ID` | ID or contact text | 0 | 430 | — | — | — |
| `SESSION_ID` | ID or contact text | 0 | 430 | — | — | — |
| `mainControl` | text | 1 | 0 | consentOn attentionOn | — | — |
| `condition` | text | 2 | 12 | high, low | — | — |
| `number_years` | integer | 2 | 12 | 3, 12 | 0.03 | 50.7% / 49.3% |
| `number_years_wrong` | integer | 2 | 12 | 3, 12 | -0.03 | 49.3% / 50.7% |
| `DV_order` | text | 2 | 12 | other_first, self_first | — | — |
| `Choice_order` | text | 2 | 12 | first, last | — | — |

## `gender_study2_cleaned_data.csv`

One analysis record per `ResponseId`. All 413 IDs are unique and present in the current raw file. The questionnaire items are recorded in wide format. Experimental experience is between respondents and measure order is counterbalanced within the survey. There is no multilevel recruitment identifier or crossover series in the release.

**Dimensions and missingness**. 413 rows, 63 fields, 8,096 of 26,019 cells missing (31.12%), 413 rows with at least one missing field.

| Field | Type | Distinct | Missing | Observed range or levels | Skew | Floor / ceiling |
| --- | --- | ---: | ---: | --- | ---: | ---: |
| `StartDate` | datetime | 410 | 0 | 2022-02-25 to 2022-03-02 | — | — |
| `EndDate` | datetime | 411 | 0 | 2022-02-25 to 2022-03-02 | — | — |
| `Status` | integer | 1 | 0 | 0 | — | 100.0% / 100.0% |
| `IPAddress` | redacted text | 0 | 413 | Redaction marker only | — | — |
| `Progress` | integer | 1 | 0 | 100 | — | 0.0% / 100.0% |
| `Duration (in seconds)` | integer | 274 | 0 | 73 to 2886 | 4.68 | 0.2% / 0.2% |
| `Finished` | integer | 1 | 0 | 1 | — | 0.0% / 100.0% |
| `RecordedDate` | datetime | 412 | 0 | 2022-02-25 to 2022-03-02 | — | — |
| `ResponseId` | text | 413 | 0 | — | — | — |
| `RecipientLastName` | ID or contact text | 0 | 413 | — | — | — |
| `RecipientFirstName` | ID or contact text | 0 | 413 | — | — | — |
| `RecipientEmail` | ID or contact text | 0 | 413 | — | — | — |
| `ExternalReference` | ID or contact text | 0 | 413 | — | — | — |
| `LocationLatitude` | redacted text | 0 | 413 | Redaction marker only | — | — |
| `LocationLongitude` | redacted text | 0 | 413 | Redaction marker only | — | — |
| `DistributionChannel` | text | 1 | 0 | anonymous | — | — |
| `UserLanguage` | text | 1 | 0 | EN | — | — |
| `consent` | integer | 1 | 0 | 1 | — | 0.0% / 100.0% |
| `attention` | integer | 1 | 0 | 5 | — | 100.0% / 100.0% |
| `attention_5_TEXT` | text | 3 | 0 | — | — | — |
| `comp_check` | integer | 2 | 0 | 0, 1 | -14.32 | 0.5% / 99.5% |
| `comp_check_2` | integer | 1 | 411 | 1 | — | 0.0% / 100.0% |
| `run_likelihood` | integer | 5 | 0 | 1, 2, 3, 4, 5 | -0.08 | 11.9% / 11.9% |
| `choice` | integer | 2 | 0 | 0, 1 | -0.42 | 39.7% / 60.3% |
| `self_qualified` | integer | 5 | 0 | 1, 2, 3, 4, 5 | -0.40 | 4.4% / 19.9% |
| `self_competent` | integer | 5 | 0 | 1, 2, 3, 4, 5 | -0.55 | 4.4% / 19.6% |
| `self_skills` | integer | 5 | 0 | 1, 2, 3, 4, 5 | -0.49 | 5.1% / 19.1% |
| `self_succeed` | integer | 5 | 0 | 1, 2, 3, 4, 5 | -0.30 | 5.1% / 15.0% |
| `other_likelihood` | integer | 5 | 0 | 1, 2, 3, 4, 5 | -0.07 | 6.5% / 6.8% |
| `other_qualified` | integer | 5 | 0 | 1, 2, 3, 4, 5 | -0.39 | 5.6% / 11.1% |
| `other_competent` | integer | 5 | 0 | 1, 2, 3, 4, 5 | -0.30 | 2.7% / 12.6% |
| `other_skills` | integer | 5 | 0 | 1, 2, 3, 4, 5 | -0.31 | 4.6% / 13.3% |
| `other_succeed` | integer | 5 | 0 | 1, 2, 3, 4, 5 | -0.28 | 4.4% / 9.9% |
| `male` | text | 2 | 0 | female, male | — | — |
| `male_2_TEXT` | text | 0 | 413 | — | — | — |
| `age` | integer | 42 | 0 | 23 to 64 | 0.33 | 0.2% / 0.2% |
| `race_wh5_1` | integer | 1 | 383 | 1 | — | 0.0% / 100.0% |
| `race_wh5_2` | integer | 1 | 410 | 1 | — | 0.0% / 100.0% |
| `race_wh5_3` | integer | 1 | 376 | 1 | — | 0.0% / 100.0% |
| `race_wh5_4` | integer | 1 | 412 | 1 | — | 0.0% / 100.0% |
| `race_wh5_5` | integer | 1 | 73 | 1 | — | 0.0% / 100.0% |
| `race_wh5_6` | integer | 1 | 387 | 1 | — | 0.0% / 100.0% |
| `race_wh5_7` | integer | 1 | 411 | 1 | — | 0.0% / 100.0% |
| `race_wh5_7_TEXT` | text | 2 | 411 | — | — | — |
| `free_response` | text | 412 | 0 | — | — | — |
| `feedback` | text | 90 | 279 | — | — | — |
| `PROLIFIC_PID` | ID or contact text | 0 | 413 | — | — | — |
| `STUDY_ID` | ID or contact text | 0 | 413 | — | — | — |
| `SESSION_ID` | ID or contact text | 0 | 413 | — | — | — |
| `mainControl` | text | 1 | 0 | consentOn attentionOn | — | — |
| `condition` | text | 2 | 0 | high, low | — | — |
| `number_years` | integer | 2 | 0 | 3, 12 | 0.04 | 51.1% / 48.9% |
| `number_years_wrong` | integer | 2 | 0 | 3, 12 | -0.04 | 48.9% / 51.1% |
| `DV_order` | text | 2 | 0 | other_first, self_first | — | — |
| `Choice_order` | text | 2 | 0 | first, last | — | — |
| `self_comp` | decimal | 17 | 0 | 1 to 5 | -0.47 | 2.7% / 9.7% |
| `other_comp` | decimal | 17 | 0 | 1 to 5 | -0.36 | 2.2% / 6.1% |
| `other_comp_5` | decimal | 21 | 0 | 1 to 5 | -0.33 | 1.9% / 3.9% |
| `choice_order` | text | 2 | 0 | first, last | — | — |
| `age_center` | decimal | 42 | 0 | -18.179 to 22.821 | 0.33 | 0.2% / 0.2% |
| `race` | integer | 2 | 0 | 0, 1 | -1.70 | 17.7% / 82.3% |
| `condition_combined` | text | 4 | 0 | female_high, female_low, male_high, male_low | — | — |
| `condition_dummy` | integer | 2 | 0 | 0, 1 | 1.37 | 78.2% / 21.8% |

## Definition and key checks

- **CandidateData**. `Female1Male0` has 28 literal `Error` markers and zero other out-of-domain values. There are zero duplicated candidate–race keys, non-integer candidate counts, or vote shares outside 0–1.
- **RiskPoolData**. `Gender` has 26 `Error` markers. `isHispanic` has one whitespace-only field. `BirthYear` has 25,070 `#N/A` markers and one zero outside the calendar-year definition. There are 12 excess rows under the proposed `NameOfficeState + Start + End` key, including 10 excess whole-row duplicates. No term has a start after its end.
- **Study 1 analysis panel, both exports**. The name-only key `Name + Year` has one excess row across two states. The state-qualified key has zero duplicates. One `BirthYear` is zero. One corresponding squared-age field is populated despite missing `Age`. Among rows with age, there are zero squares inconsistent with `Age²`. There are zero non-integer opportunity or incumbent counts, and zero records with more incumbent opponents than opportunities.
- **Polls and RoleNames**. No duplicate poll-year key or duplicate label within a role-list column. No recorded `Opinion` falls outside 0–100.
- **Study 2, both exports**. Zero duplicate response IDs, choices outside 0–1, observed single-item responses outside the integer 1–5 scale, non-integer durations, or reported ages outside the paper’s 18–65 range. The cleaned export has zero composite values outside 1–5. The raw file contains 430 redaction markers in each of the IP and two coordinate fields, and the cleaned file has 413 in each.

## Results with source coverage limits

Released inputs cover the main-paper Study 1 Tables 1–3 and Appendix Tables A1–A2, Study 2 Appendix Table A3, supplemental Tables S1–S4, and the reported Study 2 contrasts and mediation. Study 1’s age robustness check relies on the available birth-year subset, the polling check relies on the years with recorded opinion and the authors’ interpolation rule, and the race-adjusted supplement uses the current-House subset. Comprehensive records for the remaining birth years, poll gaps and race classifications were unavailable or not collected, as described on paper pp. 1296–1297 and supplement pp. 13–14.

Original historical record snapshots and itemised coding decisions are absent. The Study 2 release has no pre-survey recruitment or payment log, unredacted person-level linkage, or itemised list of subjective free-text exclusions. The paper’s reported restriction and exclusion counts are therefore verifiable only where an applicable field or row link remains. The notebook’s IP-based duplicate check has no released IP source after the December 2026 replacement. See [the scope and availability boundary](../intake/rights.md).
