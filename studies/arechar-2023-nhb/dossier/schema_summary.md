# Schema summary

## Participant survey

`data/raw/CR.csv` is the sole public dataset in the [OSF release](https://osf.io/g65qu/). It contains **54,757 rows and 101 columns**. The released [codebook](../intake/codebook/Codebook.pdf) uses lower-case names. The table below uses the CSV headers. Blank CSV fields are missing. Across all cells, 2,543,146 of 5,530,457 are blank (45.98%). This includes the blank cells expected from survey routing and the headline assignment design.

The row key is `id`. There are 54,757 distinct nonmissing IDs, 0 excess rows with duplicate IDs and 0 missing IDs. Country codes are `ar` (Argentina), `au` (Australia), `br` (Brazil), `cn` (China), `eg` (Egypt), `es` (Spain), `in` (India), `it` (Italy), `mx` (Mexico), `ng` (Nigeria), `pn` (Philippines), `ru` (Russia), `sa` (Saudi Arabia), `uk` (United Kingdom), `us` (United States), `za` (South Africa). The released identifiers for the Philippines and United Kingdom are `pn` and `uk`.

Each participant has one between-participant condition. Ratings repeat within participants and headlines are crossed with participants. In long format, the key is `id` × headline number, with headline numbers derived from column suffixes. Participants are nested in countries, and the same headline identifiers recur across countries. The questionnaire planned 20 ratings from a pool of 45 (10 true and 10 false). The Stata code marks items 1–30 false and 31–45 true, consistent with Supplementary Table S1. The file has no task crossover, longitudinal wave, presentation order or independent flag marking assignment of a headline whose rating is blank.

There are 676,605 observed rating cells and 1,787,460 blank rating cells (72.54%). The count of observed ratings per participant ranges from 0 to 20. 20,471 rows have zero ratings, 806 have 1–19 and 33,480 have 20. There are 0 rows with more than 20 ratings.

## Column metadata and unconditional summaries

Missing percentages use all participant rows. Floor and ceiling shares use nonmissing cells and the defined scale endpoints. Skew is the third standardised central moment of numeric codes. Identifier, nominal and timestamp fields have no numeric skew here. The age floor is the consent eligibility threshold. Timestamps have second precision and no timezone field in the release. The codebook supplies full question wording and category labels.

| CSV field | Type and unit or defined levels | Observed range or levels | Missing n (%) | Skew | Floor / ceiling |
| --- | --- | --- | ---: | ---: | ---: |
| `id` | integer participant key | 1–54757 | 0 (0.00%) | — | — |
| `Country` | nominal, release country code | ar, au, br, cn, eg, es, in, it, mx, ng, pn, ru, sa, uk, us, za | 0 (0.00%) | — | — |
| `Condition` | nominal, 1 Sharing / 2 Prompt / 3 Accuracy / 4 Tips | 1, 2, 3, 4 | 0 (0.00%) | — | — |
| `StartDate` | timestamp, local field as recorded | 2021-02-22 11:38:27 to 2021-04-25 15:39:23 | 0 (0.00%) | — | — |
| `Duration` | integer, seconds | 3–601972 | 0 (0.00%) | 45.86 | 0.00% / — |
| `pass_Screener1` | binary, 0 no / 1 yes | 0–1 | 136 (0.25%) | -5.49 | 3.02% / 96.98% |
| `fb` | binary, 0 no / 1 yes | 0–1 | 0 (0.00%) | -0.91 | 29.25% / 70.75% |
| `tw` | binary, 0 no / 1 yes | 0–1 | 0 (0.00%) | 0.49 | 62.00% / 38.00% |
| `sn` | binary, 0 no / 1 yes | 0–1 | 0 (0.00%) | 1.31 | 77.47% / 22.53% |
| `ig` | binary, 0 no / 1 yes | 0–1 | 0 (0.00%) | -0.23 | 44.27% / 55.73% |
| `wh` | binary, 0 no / 1 yes | 0–1 | 0 (0.00%) | -0.59 | 35.81% / 64.19% |
| `ti` | binary, 0 no / 1 yes | 0–1 | 0 (0.00%) | 0.70 | 66.53% / 33.47% |
| `ot` | binary, 0 no / 1 yes | 0–1 | 0 (0.00%) | 4.12 | 94.98% / 5.02% |
| `no` | binary, 0 no / 1 yes | 0–1 | 0 (0.00%) | 4.84 | 96.22% / 3.78% |
| `pass_Screener2` | binary, 0 no / 1 yes | 0–1 | 2,546 (4.65%) | -0.81 | 31.24% / 68.76% |
| `political` | binary, 0 no / 1 yes | 0–1 | 0 (0.00%) | 0.62 | 64.85% / 35.15% |
| `sports` | binary, 0 no / 1 yes | 0–1 | 0 (0.00%) | 0.35 | 58.65% / 41.35% |
| `celebrity` | binary, 0 no / 1 yes | 0–1 | 0 (0.00%) | 0.54 | 63.08% / 36.92% |
| `science` | binary, 0 no / 1 yes | 0–1 | 0 (0.00%) | 0.00 | 50.00% / 50.00% |
| `business` | binary, 0 no / 1 yes | 0–1 | 0 (0.00%) | 0.50 | 62.15% / 37.85% |
| `other` | binary, 0 no / 1 yes | 0–1 | 0 (0.00%) | 3.49 | 93.40% / 6.60% |
| `none` | binary, 0 no / 1 yes | 0–1 | 0 (0.00%) | 2.07 | 85.99% / 14.01% |
| `pass_Attention1` | binary, 0 no / 1 yes | 0–1 | 20,216 (36.92%) | -1.30 | 22.75% / 77.25% |
| `rating_1` | ordinal rating, 1–6 | 1–6 | 43,552 (79.54%) | 0.53 | 37.66% / 11.42% |
| `rating_2` | ordinal rating, 1–6 | 1–6 | 43,410 (79.28%) | 0.52 | 38.23% / 10.35% |
| `rating_3` | ordinal rating, 1–6 | 1–6 | 43,464 (79.38%) | 0.43 | 36.58% / 10.69% |
| `rating_4` | ordinal rating, 1–6 | 1–6 | 43,471 (79.39%) | 0.52 | 39.22% / 11.23% |
| `rating_5` | ordinal rating, 1–6 | 1–6 | 43,385 (79.23%) | 0.68 | 42.75% / 9.69% |
| `rating_6` | ordinal rating, 1–6 | 1–6 | 43,546 (79.53%) | 0.09 | 24.98% / 12.18% |
| `rating_7` | ordinal rating, 1–6 | 1–6 | 43,454 (79.36%) | 0.56 | 39.97% / 11.14% |
| `rating_8` | ordinal rating, 1–6 | 1–6 | 43,503 (79.45%) | 0.78 | 46.62% / 9.45% |
| `rating_9` | ordinal rating, 1–6 | 1–6 | 43,401 (79.26%) | 0.34 | 31.70% / 11.84% |
| `rating_10` | ordinal rating, 1–6 | 1–6 | 43,399 (79.26%) | 0.68 | 44.49% / 9.76% |
| `rating_11` | ordinal rating, 1–6 | 1–6 | 43,441 (79.33%) | 0.35 | 31.35% / 11.53% |
| `rating_12` | ordinal rating, 1–6 | 1–6 | 43,382 (79.23%) | 0.77 | 44.41% / 8.82% |
| `rating_13` | ordinal rating, 1–6 | 1–6 | 43,429 (79.31%) | 0.55 | 40.52% / 10.93% |
| `rating_14` | ordinal rating, 1–6 | 1–6 | 43,431 (79.32%) | 0.20 | 28.47% / 11.72% |
| `rating_15` | ordinal rating, 1–6 | 1–6 | 43,375 (79.21%) | 0.31 | 28.60% / 9.75% |
| `rating_16` | ordinal rating, 1–6 | 1–6 | 43,473 (79.39%) | 0.52 | 36.82% / 9.84% |
| `rating_17` | ordinal rating, 1–6 | 1–6 | 43,513 (79.47%) | 0.38 | 33.39% / 11.03% |
| `rating_18` | ordinal rating, 1–6 | 1–6 | 43,562 (79.56%) | 0.14 | 27.15% / 16.64% |
| `rating_19` | ordinal rating, 1–6 | 1–6 | 43,583 (79.59%) | 0.88 | 49.22% / 8.67% |
| `rating_20` | ordinal rating, 1–6 | 1–6 | 43,579 (79.59%) | 0.35 | 29.13% / 10.44% |
| `rating_21` | ordinal rating, 1–6 | 1–6 | 43,532 (79.50%) | 0.38 | 32.01% / 12.85% |
| `rating_22` | ordinal rating, 1–6 | 1–6 | 43,533 (79.50%) | 0.31 | 30.82% / 10.39% |
| `rating_23` | ordinal rating, 1–6 | 1–6 | 43,553 (79.54%) | 0.73 | 43.66% / 9.13% |
| `rating_24` | ordinal rating, 1–6 | 1–6 | 43,531 (79.50%) | 0.51 | 37.55% / 10.86% |
| `rating_25` | ordinal rating, 1–6 | 1–6 | 43,511 (79.46%) | 0.47 | 35.52% / 11.15% |
| `rating_26` | ordinal rating, 1–6 | 1–6 | 43,443 (79.34%) | 0.99 | 52.91% / 7.98% |
| `rating_27` | ordinal rating, 1–6 | 1–6 | 43,464 (79.38%) | 0.78 | 45.74% / 9.16% |
| `rating_28` | ordinal rating, 1–6 | 1–6 | 43,514 (79.47%) | 0.74 | 45.68% / 11.30% |
| `rating_29` | ordinal rating, 1–6 | 1–6 | 43,499 (79.44%) | 0.85 | 49.04% / 8.81% |
| `rating_30` | ordinal rating, 1–6 | 1–6 | 43,490 (79.42%) | 0.85 | 47.95% / 8.12% |
| `rating_31` | ordinal rating, 1–6 | 1–6 | 32,126 (58.67%) | 0.03 | 22.81% / 14.06% |
| `rating_32` | ordinal rating, 1–6 | 1–6 | 32,290 (58.97%) | -0.16 | 18.58% / 20.27% |
| `rating_33` | ordinal rating, 1–6 | 1–6 | 32,206 (58.82%) | -0.66 | 10.53% / 27.51% |
| `rating_34` | ordinal rating, 1–6 | 1–6 | 32,221 (58.84%) | -0.84 | 8.43% / 33.37% |
| `rating_35` | ordinal rating, 1–6 | 1–6 | 32,252 (58.90%) | -0.44 | 12.42% / 20.76% |
| `rating_36` | ordinal rating, 1–6 | 1–6 | 32,219 (58.84%) | 0.52 | 36.23% / 9.14% |
| `rating_37` | ordinal rating, 1–6 | 1–6 | 32,204 (58.81%) | -0.28 | 18.02% / 23.08% |
| `rating_38` | ordinal rating, 1–6 | 1–6 | 32,151 (58.72%) | -0.59 | 10.18% / 23.11% |
| `rating_39` | ordinal rating, 1–6 | 1–6 | 32,069 (58.57%) | -0.53 | 10.57% / 20.40% |
| `rating_40` | ordinal rating, 1–6 | 1–6 | 32,283 (58.96%) | -0.04 | 18.48% / 12.14% |
| `rating_41` | ordinal rating, 1–6 | 1–6 | 32,265 (58.92%) | -0.40 | 15.96% / 23.59% |
| `rating_42` | ordinal rating, 1–6 | 1–6 | 32,201 (58.81%) | -0.27 | 12.93% / 15.61% |
| `rating_43` | ordinal rating, 1–6 | 1–6 | 32,145 (58.70%) | 0.09 | 23.24% / 13.82% |
| `rating_44` | ordinal rating, 1–6 | 1–6 | 32,227 (58.85%) | -0.02 | 22.99% / 16.40% |
| `rating_45` | ordinal rating, 1–6 | 1–6 | 32,178 (58.77%) | -0.09 | 16.37% / 13.22% |
| `CRT` | integer, number of CRT responses of this type (0–3) | 0–3 | 21,837 (39.88%) | 1.35 | 61.60% / 7.00% |
| `CRTi` | integer, number of CRT responses of this type (0–3) | 0–3 | 21,837 (39.88%) | -0.71 | 10.92% / 42.24% |
| `CRTw` | integer, number of CRT responses of this type (0–3) | 0–3 | 21,837 (39.88%) | 1.91 | 73.07% / 1.10% |
| `pass_Attention2` | binary, 0 no / 1 yes | 0–1 | 21,884 (39.97%) | -0.64 | 34.69% / 65.31% |
| `imp_accuracy` | ordinal, score 1–5 | 1–5 | 21,996 (40.17%) | -1.20 | 2.32% / 47.52% |
| `imp_surprising` | ordinal, score 1–5 | 1–5 | 21,996 (40.17%) | -0.23 | 8.85% / 12.71% |
| `imp_interesting` | ordinal, score 1–5 | 1–5 | 21,996 (40.17%) | -0.93 | 2.35% / 33.15% |
| `imp_pol_aligned` | ordinal, score 1–5 | 1–5 | 21,996 (40.17%) | -0.20 | 15.22% / 17.08% |
| `imp_funny` | ordinal, score 1–5 | 1–5 | 21,996 (40.17%) | -0.35 | 7.34% / 21.50% |
| `vaccine1` | ordinal codes 1–5 plus distinct code 6 for already vaccinated | 1, 2, 3, 4, 5, 6 | 22,047 (40.26%) | — | — |
| `vaccine2` | numeric, people out of 100 | 0–200000 | 22,309 (40.74%) | 135.82 | 1.35% / 11.38% |
| `best_worse` | ordinal, score 1–7 | -3–3 | 22,104 (40.37%) | -0.41 | 13.25% / 0.00% |
| `nfc` | ordinal, score 1–5 | 1–5 | 22,104 (40.37%) | 0.27 | 27.19% / 14.02% |
| `risk` | ordinal, score 0–10 | 0–10 | 22,161 (40.47%) | -0.47 | 4.18% / 15.88% |
| `trust` | ordinal, score 1–7 | 1–7 | 22,161 (40.47%) | -0.50 | 6.42% / 12.14% |
| `Edu` | ordinal, score 1–7 | 1–7 | 22,276 (40.68%) | -0.57 | 0.46% / 13.56% |
| `SES` | ordinal, score 1–10 | 1–10 | 22,256 (40.65%) | -0.10 | 2.02% / 6.94% |
| `WVS106` | ordinal, score 1–10 | 1–10 | 22,395 (40.90%) | -0.42 | 9.63% / 18.03% |
| `WVS108` | ordinal, score 1–10 | 1–10 | 22,395 (40.90%) | 0.09 | 17.22% / 11.72% |
| `WVS176` | ordinal, score 1–10 | 1–10 | 22,473 (41.04%) | 0.20 | 15.00% / 9.20% |
| `WVS250` | ordinal, score 1–10 | 1–10 | 22,473 (41.04%) | -0.98 | 2.84% / 39.33% |
| `believe` | nominal, 1 does not believe / 2 unsure / 3 no stance / 4 believes in God | 1, 2, 3, 4 | 22,633 (41.33%) | — | — |
| `cues` | ordinal, score 1–7 | 1–7 | 22,912 (41.84%) | -1.05 | 2.59% / 44.48% |
| `tested` | nominal, 1 yes / 2 no / 3 prefer not to say | 1, 2, 3 | 22,912 (41.84%) | — | — |
| `urbanrural` | ordinal, score 1–6 | 1–6 | 22,912 (41.84%) | -0.33 | 7.22% / 31.20% |
| `urchild` | ordinal, score 1–6 | 1–6 | 22,912 (41.84%) | -0.08 | 9.89% / 22.84% |
| `Minority` | nominal, 1 ethnic minority / 2 ethnic majority | 1, 2 | 22,912 (41.84%) | — | — |
| `trhelp` | ordinal, score 1–5 | 1–5 | 38,893 (71.03%) | -0.76 | 7.77% / 35.58% |
| `trlike` | ordinal, score 1–5 | 1–5 | 38,893 (71.03%) | -0.57 | 4.16% / 27.62% |
| `trdislike` | multi-select codes 1–5, comma-delimited | 1, 2, 3, 4, 5 (23 combinations) | 53,280 (97.30%) | — | — |
| `age` | integer, years (18+ eligible) | 18–99 | 0 (0.00%) | 0.72 | 4.13% / — |
| `sex` | nominal, 1 male / 2 female | 1, 2 | 0 (0.00%) | — | — |
| `mobile` | binary, 0 no / 1 yes | 0–1 | 0 (0.00%) | -0.86 | 30.16% / 69.84% |

## Values outside the defined domain

- `vaccine2` asks for a count of people out of 100. 6 rows fall outside 0–100, and 17 rows hold a fractional response (17 within 0–100). The Stata code explicitly blanks values above 100 in its derived variable `guessvaccine2`. The release retains the original entries.
- `best_worse` has 15,726 entries below its documented minimum of 1. The seven released codes span −3 to 3, consistent with a possible centring of the seven-point response scale. The release provides no mapping note.

There are 0 headline ratings outside integer codes 1–6. For the remaining categorical, ordinal and count fields, the table above uses the codebook bounds and the questionnaire’s three CRT items. No row has a combined CRT count above three. Multi-select combinations in `trdislike` are counted as valid when every token is in 1–5 and appears once.

## Unreleased source records

- The CSV includes the survey starts, screening flags and task records underlying the paper’s Methods counts and Supplementary Table S2. Raw Qualtrics response exports, backend eligibility and deduplication logs, and data-cleaning records before the CSV are unavailable in the project. This limits verification of the screening pipeline before the released rows.
- The national census sources for Supplementary Fig. S3, OECD benchmark column in Table S5, and external WVS distributions and overlap inputs for Fig. S4 have no released source file. Their survey-side quantities use the CSV. The supplementary captions specify which external values or comparisons are absent.
- Supplementary Tables S6A–C use country-level indices embedded in the Stata script. Their original source extracts have no released file. The R Studio code for Tables S6B–C is absent, while Supplementary Section 3.1 describes the models.
- The paper’s discussion of the earlier U.S. Studies 3–5 reanalysis (p. 1510) uses source measurements outside this OSF release. The release also has no record of actual shares on social platforms.
- The paper identifies the study as exempt from MIT human-subjects review (p. 1511). The release and paper identify no empirical dataset specifically exempted from disclosure or offered under controlled access. See [scope and availability](../intake/rights.md) for the corresponding claims and sources.
