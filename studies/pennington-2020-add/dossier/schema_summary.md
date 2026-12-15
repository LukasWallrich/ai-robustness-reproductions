# Data schema

The release contains participant-level Excel files, four linked sets of MATLAB files, and stimulus materials. The working copies preserve the source file and folder names. The [inventory](../intake/inventory.json) lists each path. The [codebook](../intake/codebook/task_and_measures.md) defines the task and instruments.

The numeric profiles use Excel's stored cell values and MATLAB's stored arrays. Missingness counts blank or non-finite entries among defined slots. “Other nonnumeric” applies to nominally numeric fields. Skew is the unadjusted third standardised central moment. Floor and ceiling shares use the scale limits where known and observed endpoints where marked “obs.” A dash denotes a missing theoretical endpoint or undefined skew for a constant field. RT, task accuracy, and trial response profiles pool all repeated slots for a given measure.

## Participant identifiers and repetitions

- The four MATLAB series have the same 129 distinct text participant codes and one file per code and task. There are 516 MAT files. A participant completes one AUDIT, one ACQ, one DMQ, and all four visual search blocks. The participant is the repeated-measure cluster. Stimulus filenames recur across participants.
- The four raw participant Excel sheets have 129 rows apiece. The two final participant sheets have 99 rows apiece. The workbook ID has 128 text values and one integer in each raw sheet, and 98 text values and one integer in each final sheet. Within each sheet the literal IDs are unique. Converting every ID to a numeric prefix creates one collision per sheet. One exact workbook key fails to match the MATLAB keys. For that row the one unmatched complete MATLAB key in the full raw files has identical age, sex and all ten AUDIT item responses. Preserve full text IDs and verify the exceptional crosswalk before joining.
- Age is an integer in years. Sex is numeric categorical in the deposit (1 male, 2 female). The raw files and raw workbooks have 41 code-1 and 88 code-2 rows. The final workbooks have 35 code-1 and 64 code-2 rows. There are no site, classroom or longitudinal wave identifiers. Questionnaire order was counterbalanced in the procedure. The documented visual-search order is available from the MAT files. A separate questionnaire-order field with the experimenter form's six levels is absent.

## Analysis workbook

The Analysis Codebook tab is documentation with two text columns (sheet or field and definition). Exclusions is one text column containing eight entries across nine rows. Its notes include preprocessing and pre-analysis outlier replacements. The participant row counts below exclude styled blank rows and unheaded empty columns. See the [authors’ sheet and field descriptions](../intake/codebook/aggregate_workbook.md).

### AUDIT_Raw

Columns are ID, Sex, Age, ten AUDIT item codes, a cached integer sum, and optional Notes. The dataset has 1,935 slots, with 126 blank Notes and all other cells present. Three notes use two distinct strings. Item levels are 0–4, with items 9 and 10 restricted to 0, 2, or 4.

| Field | Slots | Missing | Other nonnumeric | Numeric range | Skew | Floor / ceiling (%) | Outside domain |
| --- | ---: | ---: | ---: | --- | ---: | --- | ---: |
| Age (years) | 129 | 0 | 0 | 18 to 45 | 5.3993 | 6.9767 / 0.77519 obs. | 0 |
| AUDIT1 | 129 | 0 | 0 | 0 to 4 | -0.84915 | 2.3256 / 5.4264 | 0 |
| AUDIT2 | 129 | 0 | 0 | 0 to 4 | -0.23479 | 5.4264 / 17.829 | 0 |
| AUDIT3 | 129 | 0 | 0 | 0 to 3 | -0.4869 | 6.9767 / 0 | 0 |
| AUDIT4 | 129 | 0 | 0 | 0 to 3 | 0.96428 | 54.264 / 0 | 0 |
| AUDIT5 | 129 | 0 | 0 | 0 to 3 | 0.63996 | 37.984 / 0 | 0 |
| AUDIT6 | 129 | 0 | 0 | 0 to 2 | 3.1818 | 89.147 / 0 | 0 |
| AUDIT7 | 129 | 0 | 0 | 0 to 4 | 0.77157 | 32.558 / 1.5504 | 0 |
| AUDIT8 | 129 | 0 | 0 | 0 to 3 | 0.34027 | 24.031 / 0 | 0 |
| AUDIT9 | 129 | 0 | 0 | 0 to 4 | 0.68196 | 55.814 / 22.481 | 0 |
| AUDIT10 | 129 | 0 | 0 | 0 to 4 | 2.7101 | 88.372 / 7.7519 | 0 |
| AUDIT_TOTAL | 129 | 0 | 0 | 0 to 30 | 0.44002 | 1.5504 / 0 | 0 |

### ACQ_Raw

Columns are ID, Sex, Age, twelve scored item codes and a cached integer sum. All 2,064 slots are present. Items have levels 1–7. The sheet reverses items 3, 8, and 11 relative to the MAT response arrays, consistent with the negative wording on the questionnaire.

| Field | Slots | Missing | Other nonnumeric | Numeric range | Skew | Floor / ceiling (%) | Outside domain |
| --- | ---: | ---: | ---: | --- | ---: | --- | ---: |
| Age (years) | 129 | 0 | 0 | 18 to 45 | 5.3993 | 6.9767 / 0.77519 obs. | 0 |
| acq.1 | 129 | 0 | 0 | 1 to 7 | 0.31139 | 18.605 / 8.5271 | 0 |
| acq.2 | 129 | 0 | 0 | 1 to 7 | 1.2854 | 41.86 / 2.3256 | 0 |
| acq.3 | 129 | 0 | 0 | 1 to 7 | -0.44126 | 12.403 / 21.705 | 0 |
| acq.4 | 129 | 0 | 0 | 1 to 7 | 2.6194 | 76.744 / 3.876 | 0 |
| acq.5 | 129 | 0 | 0 | 1 to 7 | 5.3154 | 87.597 / 0.77519 | 0 |
| acq.6 | 129 | 0 | 0 | 1 to 6 | 2.3845 | 75.969 / 0 | 0 |
| acq.7 | 129 | 0 | 0 | 1 to 7 | 0.84827 | 41.86 / 4.6512 | 0 |
| acq.8 | 129 | 0 | 0 | 1 to 7 | -0.10505 | 16.279 / 14.729 | 0 |
| acq.9 | 129 | 0 | 0 | 1 to 7 | 0.78149 | 35.659 / 2.3256 | 0 |
| acq.10 | 129 | 0 | 0 | 1 to 7 | 0.4087 | 32.558 / 7.7519 | 0 |
| acq.11 | 129 | 0 | 0 | 1 to 7 | 0.80555 | 39.535 / 6.2016 | 0 |
| acq.12 | 129 | 0 | 0 | 1 to 7 | 0.10898 | 26.357 / 1.5504 | 0 |
| ACQ_Total | 129 | 0 | 0 | 12 to 71 | 0.54713 | 2.3256 / 0 | 0 |

### DMQ_Raw

Columns are ID, Sex, Age, twelve item codes and a cached integer sum. All 2,064 slots are present. Items have levels 1–5.

| Field | Slots | Missing | Other nonnumeric | Numeric range | Skew | Floor / ceiling (%) | Outside domain |
| --- | ---: | ---: | ---: | --- | ---: | --- | ---: |
| Age (years) | 129 | 0 | 0 | 18 to 45 | 5.3993 | 6.9767 / 0.77519 obs. | 0 |
| dmq.1 | 129 | 0 | 0 | 1 to 5 | -1.2036 | 3.876 / 34.109 | 0 |
| dmq.2 | 129 | 0 | 0 | 1 to 4 | 1.0043 | 55.039 / 0 | 0 |
| dmq.3 | 129 | 0 | 0 | 1 to 5 | 0.96354 | 35.659 / 1.5504 | 0 |
| dmq.4 | 129 | 0 | 0 | 1 to 5 | -0.50478 | 13.178 / 11.628 | 0 |
| dmq.5 | 129 | 0 | 0 | 1 to 5 | 0.5016 | 40.31 / 9.3023 | 0 |
| dmq.6 | 129 | 0 | 0 | 1 to 5 | -0.95679 | 5.4264 / 31.008 | 0 |
| dmq.7 | 129 | 0 | 0 | 1 to 5 | 0.76668 | 34.109 / 3.876 | 0 |
| dmq.8 | 129 | 0 | 0 | 1 to 5 | -0.93916 | 6.9767 / 26.357 | 0 |
| dmq.9 | 129 | 0 | 0 | 1 to 5 | 1.5804 | 58.14 / 2.3256 | 0 |
| dmq.10 | 129 | 0 | 0 | 1 to 5 | -1.0557 | 6.9767 / 39.535 | 0 |
| dmq.11 | 129 | 0 | 0 | 1 to 5 | 1.6378 | 62.016 / 0.77519 | 0 |
| dmq.12 | 129 | 0 | 0 | 1 to 5 | 0.85372 | 37.984 / 2.3256 | 0 |
| DMQ_TOTAL | 129 | 0 | 0 | 12 to 52 | -0.28207 | 1.5504 / 0 | 0 |

### VisSearch_Raw

Columns are ID, Sex, Age, eight RT and eight accuracy columns alternating for beverage × presence (BeerT.Lemo, CokeT.Wine, WineT.Coke, and LemoT.Beer, each absent and present), and four collapsed RT fields T:W (Alcohol_Absent, Alcohol_Present, Non-Alcohol_Absent, Non-Alcohol_Present). RT units are seconds and accuracy is a 0–1 fraction. There are 54 blank cells among 2,967 defined slots. Four aggregate RT slots are available for 122 records, three for one record, and two for six records. This is an unconditional completeness count.

| Field | Slots | Missing | Other nonnumeric | Numeric range | Skew | Floor / ceiling (%) | Outside domain |
| --- | ---: | ---: | ---: | --- | ---: | --- | ---: |
| Age (years) | 129 | 0 | 0 | 18 to 45 | 5.3993 | 6.9767 / 0.77519 obs. | 0 |
| Beverage/presence RTs pooled | 1032 | 41 | 0 | 0.93991 to 10.148 | 2.2268 | 0 / - | 0 |
| Beverage/presence accuracy pooled | 1032 | 0 | 0 | 0 to 1 | -3.1671 | 3.9729 / 51.357 | 0 |
| Cell mean RTs pooled (T:W) | 516 | 13 | 0 | 1.4366 to 8.5126 | 2.2635 | 0 / - | 0 |

### Analysis Data

Columns are Notes, ID, Sex, Age, three questionnaire totals, four drinking-motive subscale means, four RT cell means, a bias difference, seven z-score fields, and four marginal RTs. The RT and difference columns use seconds. The z-score fields have no units. The header for AUDIT_Z contains an invisible U+200E mark. Among 2,673 participant slots, 97 are blank, all in Notes. The label position follows the workbook. The subscale definitions use the workbook's 1–5 mean scale.

| Field | Slots | Missing | Other nonnumeric | Numeric range | Skew | Floor / ceiling (%) | Outside domain |
| --- | ---: | ---: | ---: | --- | ---: | --- | ---: |
| Age (years) | 99 | 0 | 0 | 18 to 45 | 5.6695 | 7.0707 / 1.0101 obs. | 0 |
| AUDIT_TOTAL | 99 | 0 | 0 | 3 to 30 | 0.63765 | 0 / 0 | 0 |
| ACQ_Total | 99 | 0 | 0 | 12 to 71 | 0.49999 | 3.0303 / 0 | 0 |
| DMQ_TOTAL | 99 | 0 | 0 | 14 to 52 | 0.02822 | 0 / 0 | 0 |
| Enhancement | 99 | 0 | 0 | 1 to 5 | -0.64703 | 4.04 / 5.05 | 0 |
| Social | 99 | 0 | 0 | 1.33 to 5 | -1.0986 | 0 / 15.2 | 0 |
| Coping | 99 | 0 | 0 | 1 to 4.67 | 0.767 | 19.2 / 0 | 0 |
| Conformity | 99 | 0 | 0 | 1 to 4.33 | 1.2218 | 27.3 / 0 | 0 |
| AUDIT_Z (contains U+200E) | 99 | 0 | 0 | -1.7078 to 2.9551 | 0.63765 | 1.0101 / 2.0202 obs. | 0 |
| ACQ_Z | 99 | 0 | 0 | -1.7485 to 2.8769 | 0.49999 | 3.0303 / 1.0101 obs. | 0 |
| DMQ_Z | 99 | 0 | 0 | -2.6371 to 2.5273 | 0.028223 | 2.0202 / 1.0101 obs. | 0 |
| Cell mean RTs pooled (L:O) | 396 | 0 | 0 | 1.44 to 6.03 | 1.3261 | 0 / - | 0 |
| Alcohol_AB_Mdiff | 99 | 0 | 0 | -0.6 to 1.16 | 0.25815 | 1.0101 / 1.0101 obs. | 0 |
| RT z-scores pooled (T:W) | 396 | 0 | 0 | -1.9044 to 5.3469 | 1.308 | 0.25253 / 0.25253 obs. | 0 |
| Marginal RTs pooled (X:AA) | 396 | 0 | 0 | 1.49 to 5.44 | 1.2247 | 0 / - | 0 |

### Accuracy workbook

Raw Accuracy Data (exclusions removed).xlsx uses one Sheet1 with the same A:S column pattern as VisSearch_Raw. All 1,881 participant slots in A:S are present. Column T is a spacer. Columns U:V are unheaded QA fields containing a repeated ID and the integer result of a check against column A. A footer row stores averages outside the 99 participant records. Both QA columns have 99 populated participant slots.

| Field | Slots | Missing | Other nonnumeric | Numeric range | Skew | Floor / ceiling (%) | Outside domain |
| --- | ---: | ---: | ---: | --- | ---: | --- | ---: |
| Age (years) | 99 | 0 | 0 | 18 to 45 | 5.6695 | 7.0707 / 1.0101 obs. | 0 |
| Beverage/presence RTs pooled | 792 | 0 | 0 | 1.2426 to 10.148 | 2.1612 | 0 / - | 0 |
| Beverage/presence accuracy pooled | 792 | 0 | 0 | 0.5625 to 1 | -2.0839 | 0 / 57.323 | 0 |

## MATLAB files

Each questionnaire file stores scalar participant identifier **subID** (text), **sex** (coded integer), **age** (years), **CB** (integer), **ans** (integer workspace value with undocumented units), **q** (final item index), and **directory** (constant text path). The AUDIT file also has **count** (final item count) and **str**, **str2**, and **str3** (constant task text). These text fields are present in all files. **audit**, **alc**, and **dmq** are row vectors of item-level numeric codes. The raw CB codes are 1 and 2, occurring in 64 and 65 records, respectively, in every file series. The experimenter instructions document those two codes as the VCS block order, with a distinct six-level questionnaire order used at acquisition.

- **AUDIT**. All 2,709 scalar and item slots are present. The 1,290 item codes use the AUDIT levels above.
- **ACQ**. All 2,451 slots are present. The 1,548 raw responses are on 1–7 before reverse-scoring.
- **DMQ**. All 2,451 slots are present. The 1,548 responses are on 1–5.

### AUDIT MAT variable profiles

| Field | Slots | Missing | Other nonnumeric | Numeric range | Skew | Floor / ceiling (%) | Outside domain |
| --- | ---: | ---: | ---: | --- | ---: | --- | ---: |
| age | 129 | 0 | 0 | 18 to 45 | 5.3993 | 6.9767 / 0.77519 obs. | 0 |
| ans | 129 | 0 | 0 | 36967 to 3.6692e+06 | 7.1942 | 0.77519 / 0.77519 obs. | 0 |
| q | 129 | 0 | 0 | 10 to 10 | - | 100 / 100 obs. | 0 |
| count | 129 | 0 | 0 | 10 to 10 | - | 100 / 100 obs. | 0 |
| audit[1] | 129 | 0 | 0 | 0 to 4 | -0.84915 | 2.3256 / 5.4264 | 0 |
| audit[2] | 129 | 0 | 0 | 0 to 4 | -0.23479 | 5.4264 / 17.829 | 0 |
| audit[3] | 129 | 0 | 0 | 0 to 3 | -0.4869 | 6.9767 / 0 | 0 |
| audit[4] | 129 | 0 | 0 | 0 to 3 | 0.96428 | 54.264 / 0 | 0 |
| audit[5] | 129 | 0 | 0 | 0 to 3 | 0.63996 | 37.984 / 0 | 0 |
| audit[6] | 129 | 0 | 0 | 0 to 2 | 3.1818 | 89.147 / 0 | 0 |
| audit[7] | 129 | 0 | 0 | 0 to 4 | 0.77157 | 32.558 / 1.5504 | 0 |
| audit[8] | 129 | 0 | 0 | 0 to 3 | 0.34027 | 24.031 / 0 | 0 |
| audit[9] | 129 | 0 | 0 | 0 to 4 | 0.68196 | 55.814 / 22.481 | 0 |
| audit[10] | 129 | 0 | 0 | 0 to 4 | 2.7101 | 88.372 / 7.7519 | 0 |

### ACQ MAT variable profiles

| Field | Slots | Missing | Other nonnumeric | Numeric range | Skew | Floor / ceiling (%) | Outside domain |
| --- | ---: | ---: | ---: | --- | ---: | --- | ---: |
| age | 129 | 0 | 0 | 18 to 45 | 5.3993 | 6.9767 / 0.77519 obs. | 0 |
| ans | 129 | 0 | 0 | 69970 to 3.7634e+06 | 7.0328 | 0.77519 / 0.77519 obs. | 0 |
| q | 129 | 0 | 0 | 12 to 12 | - | 100 / 100 obs. | 0 |
| alc[1] | 129 | 0 | 0 | 1 to 7 | 0.31139 | 18.605 / 8.5271 | 0 |
| alc[2] | 129 | 0 | 0 | 1 to 7 | 1.2854 | 41.86 / 2.3256 | 0 |
| alc[3] | 129 | 0 | 0 | 1 to 7 | 0.44126 | 21.705 / 12.403 | 0 |
| alc[4] | 129 | 0 | 0 | 1 to 7 | 2.6194 | 76.744 / 3.876 | 0 |
| alc[5] | 129 | 0 | 0 | 1 to 7 | 5.3154 | 87.597 / 0.77519 | 0 |
| alc[6] | 129 | 0 | 0 | 1 to 6 | 2.3845 | 75.969 / 0 | 0 |
| alc[7] | 129 | 0 | 0 | 1 to 7 | 0.84827 | 41.86 / 4.6512 | 0 |
| alc[8] | 129 | 0 | 0 | 1 to 7 | 0.10505 | 14.729 / 16.279 | 0 |
| alc[9] | 129 | 0 | 0 | 1 to 7 | 0.78149 | 35.659 / 2.3256 | 0 |
| alc[10] | 129 | 0 | 0 | 1 to 7 | 0.4087 | 32.558 / 7.7519 | 0 |
| alc[11] | 129 | 0 | 0 | 1 to 7 | -0.80555 | 6.2016 / 39.535 | 0 |
| alc[12] | 129 | 0 | 0 | 1 to 7 | 0.10898 | 26.357 / 1.5504 | 0 |

### DMQ MAT variable profiles

| Field | Slots | Missing | Other nonnumeric | Numeric range | Skew | Floor / ceiling (%) | Outside domain |
| --- | ---: | ---: | ---: | --- | ---: | --- | ---: |
| age | 129 | 0 | 0 | 18 to 45 | 5.3993 | 6.9767 / 0.77519 obs. | 0 |
| ans | 129 | 0 | 0 | 37991 to 3.8415e+06 | 6.8025 | 0.77519 / 0.77519 obs. | 0 |
| q | 129 | 0 | 0 | 12 to 12 | - | 100 / 100 obs. | 0 |
| dmq[1] | 129 | 0 | 0 | 1 to 5 | -1.2036 | 3.876 / 34.109 | 0 |
| dmq[2] | 129 | 0 | 0 | 1 to 4 | 1.0043 | 55.039 / 0 | 0 |
| dmq[3] | 129 | 0 | 0 | 1 to 5 | 0.96354 | 35.659 / 1.5504 | 0 |
| dmq[4] | 129 | 0 | 0 | 1 to 5 | -0.50478 | 13.178 / 11.628 | 0 |
| dmq[5] | 129 | 0 | 0 | 1 to 5 | 0.5016 | 40.31 / 9.3023 | 0 |
| dmq[6] | 129 | 0 | 0 | 1 to 5 | -0.95679 | 5.4264 / 31.008 | 0 |
| dmq[7] | 129 | 0 | 0 | 1 to 5 | 0.76668 | 34.109 / 3.876 | 0 |
| dmq[8] | 129 | 0 | 0 | 1 to 5 | -0.93916 | 6.9767 / 26.357 | 0 |
| dmq[9] | 129 | 0 | 0 | 1 to 5 | 1.5804 | 58.14 / 2.3256 | 0 |
| dmq[10] | 129 | 0 | 0 | 1 to 5 | -1.0557 | 6.9767 / 39.535 | 0 |
| dmq[11] | 129 | 0 | 0 | 1 to 5 | 1.6378 | 62.016 / 0.77519 | 0 |
| dmq[12] | 129 | 0 | 0 | 1 to 5 | 0.85372 | 37.984 / 2.3256 | 0 |

### VisualSearch MAT variables and layout

The 129 VisualSearch files contain 16,512 trial slots (32 trials × four beverage blocks per participant). Each trial matrix has 32 rows and four beverage columns. **stim_b1** through **stim_b4** store the randomised stimulus names for beer, cola, wine, and lemonade respectively. Each series contains 4,128 populated slots and 32 distinct basenames. Every participant's assigned trial names are unique within each block. The **block** vector encodes the order. The observed vectors are 1,2,3,4 and 4,3,2,1. All 128 distinct trial basenames join to the Correct sheet after trimming whitespace and normalising case. The **pics_list** array is a workspace copy with 4,128 populated slots and 64 distinct names across all participants. **picture** contains partial full paths and has 12,384 empty cells of 16,512. The stimulus assignment remains populated in the four stim_b arrays.

Trial arrays **onset** (integer task timestamp), **response_time** (numeric stored timing field), **response_X** and **response_Y** (integer pointer coordinates), and **response_box** (integer code 0–24, with 0 used for outside the numbered grid) have no blank or non-finite cells. No standalone source defines the transformation of the raw timing field into seconds. The task's named measures in the workbook use seconds. The deposit also stores scalars **ans** (workspace value), **b** (final block counter), **j** (final trial counter), **max** (workspace parameter), **press** (workspace indicator), **x**, **y** (workspace coordinate values), and **age** (years). The seven-element integer **state** vector is a device snapshot. **map** is a constant struct with scalar integer X, Y, Z and Button1 through Button4 entries. **subID**, **sex**, **CB**, and **directory** are as above. The units of the workspace clock, x/y coordinate transformation, and undocumented workspace scalars require confirmation. Overall, 12,384 of 122,808 top-level scalar, struct or array-element slots are empty, all in picture.

| Field | Slots | Missing | Other nonnumeric | Numeric range | Skew | Floor / ceiling (%) | Outside domain |
| --- | ---: | ---: | ---: | --- | ---: | --- | ---: |
| age | 129 | 0 | 0 | 18 to 45 | 5.3993 | 6.9767 / 0.77519 obs. | 0 |
| ans | 129 | 0 | 0 | 5.8288e+05 to 4.4368e+06 | 6.402 | 0.77519 / 0.77519 obs. | 0 |
| b | 129 | 0 | 0 | 4 to 4 | - | 100 / 100 obs. | 0 |
| j | 129 | 0 | 0 | 32 to 32 | - | 100 / 100 obs. | 0 |
| max | 129 | 0 | 0 | 10 to 10 | - | 100 / 100 obs. | 0 |
| onset | 16512 | 0 | 0 | 1.1805e+05 to 4.4343e+06 | 5.4009 | 0.0060562 / 0.0060562 obs. | 0 |
| press | 129 | 0 | 0 | 1 to 1 | - | 100 / 100 obs. | 0 |
| response_X | 16512 | 0 | 0 | -17213 to 6786 | -3.8343 | 0.0060562 / 0.0060562 obs. | 0 |
| response_Y | 16512 | 0 | 0 | -5187 to 10643 | 9.3918 | 0.0060562 / 0.0060562 obs. | 0 |
| response_box | 16512 | 0 | 0 | 0 to 24 | 1.0291 | 47.856 / 1.4172 | 0 |
| response_time | 16512 | 0 | 0 | -4.4343e+06 to -1.1805e+05 | -5.4009 | 0 / - | 16512 |
| x | 129 | 0 | 0 | -1077 to 937 | -0.49671 | 0.77519 / 0.77519 obs. | 0 |
| y | 129 | 0 | 0 | -448 to 352 | -0.74517 | 0.77519 / 0.77519 obs. | 0 |
| state | 903 | 0 | 0 | -884 to 1147 | 1.8496 | 0.11074 / 0.11074 obs. | 0 |
| Field | Slots | Missing | Other nonnumeric | Numeric range | Skew | Floor / ceiling (%) | Outside domain |
| --- | ---: | ---: | ---: | --- | ---: | --- | ---: |
| Field | Slots | Missing | Other nonnumeric | Numeric range | Skew | Floor / ceiling (%) | Outside domain |
| --- | ---: | ---: | ---: | --- | ---: | --- | ---: |
| Field | Slots | Missing | Other nonnumeric | Numeric range | Skew | Floor / ceiling (%) | Outside domain |
| --- | ---: | ---: | ---: | --- | ---: | --- | ---: |

## Stimulus metadata and images

The layout and accuracy lookup in Box_Coordinates.xlsx have four grid rows of six boxes. The Boxes tab gives integer box labels and X and Y coordinate endpoints, two per axis per box (96 coordinate endpoints, all present). Additional unlabelled scratch entries occupy a single column below the grid. The Correct tab has 128 rows, one unique trimmed stimulus basename and one expected response code per row. All 256 cells are present. Code 0 denotes an absent target and codes 1–24 index grid positions.

Matched Alcohol Images_Alcohol AB Visual Search.xlsx has four rows keyed by a textual image filename. Text fields are type (alcohol, non-alcohol), subtype (beer, wine, soft_drinks), exemplar (grolsch, red_spanish, coca_cola, 7up_small), context (passive), sub.context (bottle), and an unheaded experiment label. Its numeric fields give consumption and recognition counts and proportions. All 44 defined slots are present. These are the stimulus selection norms, external to the experiment's participant outcomes.

Target Display.xlsx has 32 numbered trial rows with one position code in each of four beverage/distractor columns. The entries are integer grid row codes 1–4. Its five footer rows hold four position counts and their totals per column. All 148 numeric slots are present.

| Field | Slots | Missing | Other nonnumeric | Numeric range | Skew | Floor / ceiling (%) | Outside domain |
| --- | ---: | ---: | ---: | --- | ---: | --- | ---: |
| Box X endpoints | 48 | 0 | 0 | -413 to 415 | 0.015958 | 8.3333 / 8.3333 obs. | 0 |
| Box Y endpoints | 48 | 0 | 0 | -312 to 310 | 0.014714 | 12.5 / 12.5 obs. | 0 |
| Expected response box | 128 | 0 | 0 | 0 to 24 | 1.1525 | 50 / 1.5625 | 0 |
| consumed_perc | 4 | 0 | 0 | 0.85507 to 0.98611 | -0.9959 | 0 / 0 | 0 |
| consumed_n | 4 | 0 | 0 | 66 to 85 | 0.86751 | 0 / - | 0 |
| know_perc | 4 | 0 | 0 | 0.92754 to 1 | -0.9916 | 0 / 25 | 0 |
| know_n | 4 | 0 | 0 | 66 to 85 | 0.86751 | 0 / - | 0 |
| Display target position code | 128 | 0 | 0 | 1 to 4 | 0 | 25 / 25 | 0 |
| Display row-count/total checks | 20 | 0 | 0 | 8 to 32 | 1.5 | 0 / 20 | 0 |

The 106 TIFF files have distinct case-normalised basenames. Of the 128 assigned trial basenames, 101 have an exact case-normalised TIFF match and 27 lack one. Five deposited image names are outside the trial lookup. TIFF dimensions and colour modes are 827 × 620 RGB (99 files), 827 × 620 RGBA (two), 403 × 403 RGBA (three), 402 × 402 RGBA (one), and 1260 × 708 RGB (one).

## Definition and integrity checks

| Field or key | Unconditional count and implication |
| --- | --- |
| Participant ID | One numeric ID and one duplicated key after extracting numeric prefixes in each of six participant-level Excel sheets. Zero duplicate literal IDs. The MAT participant keys are unique within each task. |
| AUDIT, ACQ, and DMQ items | Zero responses outside their documented item levels. Zero non-integer questionnaire responses. |
| DMQ subscale ranges | Zero values outside the 1–5 three-item mean scale. Applying the manuscript's stated lower limit of 3 to these means flags 24 Enhancement, 8 Social, 78 Coping, and 86 Conformity values. |
| Coping and Conformity | Across all 99 retained rows, the field labelled Coping equals the rounded mean of the three conformity items, and the field labelled Conformity equals the mean of the three coping items. Against the corresponding named item definitions, each column has 80 disagreements. Enhancement and Social each match their own item definitions in all 99 rows. |
| Raw response_time | All 16,512 values are negative as stored. A schema check of response_time + onset yields 16,512 finite positive values in the range 0.0482–77.1, consistent in scale with a seconds-valued latency. That encoding is inferred and needs independent verification before trial-level reproduction. |
| Mouse coordinates | Relative to the documented 1024 × 768 screen and a hypothesised centred coordinate system, 3,549 X and 241 Y trial values would fall outside the screen. Their internal coordinate semantics are undocumented. These counts do not establish measurement errors. Response box codes have zero entries outside 0–24. |
| Stimulus joins and missingness | Zero trial stimulus basenames lack an expected response-box key and 27 lack an exact TIFF match. There are 12,384 structural blanks in the picture array and zero missing stimulus assignments across the four stim_b vectors. |

## Source boundaries

Tables 2–4, Figure 2 and the manuscript's sample demographics and questionnaire summaries have participant-level workbook source records. Table 1 and S2 Table 1 have trial-level response and timing fields, but the source code, decoded reliability input matrices, and detailed reliability settings are absent. S2 Tables 2–3 supply published comparator inputs only. The comparator participant-level data and original Cocron run have no record in the focal release. S1's alternative-sample results have open pre-exclusion records, with some incomplete aggregate RT rows and no exact run manifest. The original recruitment, name-to-code and consent forms, vision screening logs, MATLAB Experiment acquisition program, G*Power run file, and 27 assigned trial TIFF basenames have no matching released source file. The [scope and rights record](../intake/rights.md) documents the boundaries and provenance.
