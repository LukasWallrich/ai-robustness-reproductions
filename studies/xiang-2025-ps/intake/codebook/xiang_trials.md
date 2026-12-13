# Xiang et al. trial codebook

The OSF [project README](https://api.osf.io/v2/wikis/udkyw/content/) documents
both `IID_dat.csv` and `RH_replication_dat.csv`. The field definitions below
follow its Data section and the experiment source, with observed data summaries
kept in the schema dossier.

| Field | Storage and meaning |
| --- | --- |
| `experiment` | Experiment label. The IID file covers 1a, 1b, 2a, and 2b. The RH replication file covers Experiment 3. |
| `subject` | Anonymised participant identifier. Combine with experiment to identify a participant. |
| `response` | Response format, `probability` for a probability judgement and `point` for a binary prediction. |
| `ground_truth` | Programmed chance of the terminal ball colour, expressed in percent. In Experiment 3 this field gives the instructed base rate. |
| `trial` | Integer trial index within participant. |
| `sequence` | Ordered list of eight binary draws, blue = 0 and red = 1. |
| `streak` | Number of consecutive draws of the final colour, bounded by sequence length. |
| `repetition` | Response in percent, oriented towards the terminal colour. For probability judgements, a 0–100 slider response or its complement, depending on the last colour. For point predictions, 0 for reversal and 100 for repetition. |

One row represents a trial. The trial key is experiment, subject, and trial.
