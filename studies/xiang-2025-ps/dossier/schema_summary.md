# Released data schema

The three files are trial panels. The outcome diagnostics below use each entire
file as deposited. Skew is the third standardised central moment. Floor and
ceiling percentages use the two ends of the defined measurement scale and all
nonmissing rows. For streak, the scale runs from 1 to 8 draws, even in the
designed-sequence panels, where 5.56% of trials in each file reach the design
ceiling of 7. Nominal labels,
identifiers and sequence strings have no numeric skew or scale endpoints.

## `IID_dat.csv`

10,800 rows and 8 columns. The key is `experiment, subject, trial`, and the
participant cluster is `experiment, subject`. Each of the 600 clusters has
exactly 18 ordered trials. Each experiment contributes 150 clusters and 2,700
rows. Subject identifiers are distinct across experiments within this file.
Exp1a and Exp1b use the 50% base rate. Exp2a and Exp2b include both 40% and 60%
terminal-colour rates within each participant's trial panel, arising from the
terminal colour. Prediction format is between participants, with no repeated
measurement of both formats for any participant. Missing cells and rows with
any missing field both total 0.

| Field | Type, units or observed levels | Observed range | Skew | Floor / ceiling |
| --- | --- | --- | --- | --- |
| `experiment` | Nominal, Exp1a, Exp1b, Exp2a, Exp2b | — | — | — |
| `subject` | Integer identifier, 600 levels | 1–600 | — | — |
| `response` | Nominal, point or probability | — | — | — |
| `ground_truth` | Integer percent, levels 40, 50, 60 | 40–60 | −0.150 | 0.00% / 0.00% |
| `trial` | Integer trial index | 1–18 | 0.000 | 5.56% / 5.56% |
| `sequence` | Ordered eight-bit sequence string, 256 levels | — | — | — |
| `streak` | Integer terminal draw count | 1–8 | 1.774 | 49.30% / 1.25% |
| `repetition` | Integer percent, 101 distinct levels across the file | 0–100 | 0.135 | 29.17% / 21.49% |

## `RH_replication_dat.csv`

2,700 rows and 8 columns. The key is `experiment, subject, trial`, and the
participant cluster is `experiment, subject`. Each of the 150 clusters has
exactly 18 ordered trials. Sequence designs repeat across clusters. Participant
identifiers overlap numerically with those in the IID file, so retain
`experiment` when combining files. This panel has one judgement format and
one instructed base rate, with no crossover. Missing cells and rows with any
missing field both total 0.

| Field | Type, units or observed levels | Observed range | Skew | Floor / ceiling |
| --- | --- | --- | --- | --- |
| `experiment` | Nominal, Exp3 | — | — | — |
| `subject` | Integer identifier, 150 levels | 1–150 | — | — |
| `response` | Nominal, probability | — | — | — |
| `ground_truth` | Integer percent, level 50 | 50–50 | — | 0.00% / 0.00% |
| `trial` | Integer trial index | 1–18 | 0.000 | 5.56% / 5.56% |
| `sequence` | Ordered eight-bit sequence string, 46 levels | — | — | — |
| `streak` | Integer terminal draw count | 1–7 | 1.406 | 66.67% / 0.00% |
| `repetition` | Integer percent, 101 distinct levels | 0–100 | −0.020 | 1.11% / 0.59% |

## `RH2023_study2A.csv`

2,808 rows and 10 columns. The key is `study, participant_id, trial`, and the
participant cluster is `study, participant_id`. Each of the 156 clusters has
exactly 18 ordered trials. The bingo50 subset used in Figure 3 contains 56
clusters and 1,008 rows. Each participant belongs to a single generator
scenario and the base rate is fixed at 50% throughout the file. Target and
filler sequences both occur within each participant's panel. Missing cells
and rows with any missing field both total 0. The file has CR line endings.
Read sequence tokens as text to preserve leading zeroes.

| Field | Type, units or observed levels | Observed range | Skew | Floor / ceiling |
| --- | --- | --- | --- | --- |
| `study` | Nominal, 2A | — | — | — |
| `participant_id` | Integer identifier, 156 levels | 1–156 | — | — |
| `generator` | Nominal, analyst, bingo, stock | — | — | — |
| `rate` | Integer percent, level 50 | 50–50 | — | 0.00% / 0.00% |
| `trial` | Integer trial index | 1–18 | 0.000 | 5.56% / 5.56% |
| `sequence` | Ordered eight-bit sequence string, 46 levels | — | — | — |
| `type` | Nominal, filler or target | — | — | — |
| `terminal_streak_length` | Integer terminal draw count | 1–7 | 1.406 | 66.67% / 0.00% |
| `prediction_raw` | Integer percent, 101 distinct levels | 0–100 | −0.125 | 1.46% / 1.60% |
| `prediction_recode` | Integer percent, 101 distinct levels | 0–100 | 0.006 | 2.07% / 1.00% |

## Values outside their definitions

Each cell below is an unconditional violation count across the named file.
Numeric scale checks include out-of-range and non-integer values. Streak
validation also checks its exact agreement with the terminal run in the
eight-bit sequence.

| Check | IID | RH replication | Rao–Hastie Study 2A |
| --- | ---: | ---: | ---: |
| Rows beyond the first occurrence of each trial key | 0 | 0 | 0 |
| Participant clusters with an incomplete trial index set | 0 | 0 | 0 |
| Non-integer participant identifiers | 0 | 0 | 0 |
| Invalid experiment, study, response, generator, stimulus class or benchmark levels | 0 | 0 | 0 |
| Invalid trial indices | 0 | 0 | 0 |
| Sequences other than eight binary draws | 0 | 0 | 0 |
| Streak outside its range or inconsistent with sequence | 0 | 0 | 0 |
| Outcomes outside their percent scale or with a non-integer code | 0 | 0 | 0 |
| Point responses outside their two possible codes | 0 | — | — |
| First trials violating the designed streak constraint | — | 0 | — |
| Participant clusters violating the designed allocation of terminal streak lengths | — | 0 | — |
| Filler or target labels incompatible with the terminal streak | — | — | 0 |
| Recoded response inconsistent with the raw response and terminal bit | — | — | 0 |

## Source records outside the release

The authors cite no primary dataset as restricted or exempted. Both Table 1
blocks have released source rows. Completed participant and trial counts are
available for all five Xiang experiments. Counts for recruitment, payments,
screening failures, or comprehension-check completion have no released
source log. The two trial totals in the Experiment 1 method text on p. 453
refer to compensation and procedure respectively, and the release only
records completed trials. The raw browser event records, timings,
demographics, post-task comments, and pilot data are absent. The Study 2A
export supplies Figure 3. It excludes the separate Rao and Hastie
unknown-rate records cited on p. 462. The Asparouhova et al. records behind
the prior-study count and descriptive statements on p. 452 are also absent.
See the [release boundary](../intake/rights.md) for the source mapping.
