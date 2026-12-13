# Rao and Hastie Study 2A trial codebook

The OSF README links the third-party data deposit. The CSV header, the
published Study 2 design, and Xiang et al.'s Figure 3 code provide the field
definitions. There is no standalone dictionary alongside the CSV. [Release
README](https://api.osf.io/v2/wikis/udkyw/content/), [Rao and Hastie
paper](https://wrap.warwick.ac.uk/id/eprint/171648/)

| Field | Storage and meaning |
| --- | --- |
| `study` | Study label. |
| `participant_id` | Integer participant identifier. |
| `generator` | Scenario label, `analyst`, `bingo`, or `stock`. |
| `rate` | Stated base rate in percent. |
| `trial` | Integer trial index within participant. |
| `sequence` | Ordered eight-character string of binary events. Preserve leading zeroes. |
| `type` | Stimulus class, `filler` or `target`. |
| `terminal_streak_length` | Number of consecutive copies of the final event, bounded by sequence length. |
| `prediction_raw` | Probability judgement on the original response scale, in percent. |
| `prediction_recode` | Probability judgement oriented to repetition of the final event, in percent. |

One row represents a trial. The trial key is study, participant, and trial.
