# Blueprint gate (5B): Xiang et al. (2025)

Inputs read: `review/editorial/blueprint.md`, `rubrics/style_and_editorial.md` Parts 1–3, `intake/paper.pdf`, `review/verdicts.md`, `results/verdicts.json`; breach and scope facts checked against `provenance/reviscope.json`, `results/concordance.json`, and `review/step4_code_audit.md`.

## Limits after edit

| Requirement | Result |
|---|---|
| Blueprint ≤ 650 words | 648 |
| Central inference ≤ 40 words, no numbers | 36 words, none |
| Main-text budgets ≤ 3,800 | 3,450 |
| Methods + Computational Reproduction ≤ 1,000 | 790 (540 + 250; Computational Reproduction raised from 230 to the rubric floor, Results lowered by 20) |
| Argument sketch 8–12 bullets | 10 |

## Selection and flow

- Merged Experiment 2a and 2b into one bullet: both answer whether a fallacy survives once colour preference is separated, and share Figure 1.
- Merged the Experiment 3 one-sample result with the Experiment 3 versus 1a contrast (one question: sensitivity to designed sequences), and the Experiment 1b confirmation with the U-shape test.
- Added bullets for Introduction (no results), Discussion (opens with interpretation), and Social Impact, which the draft blueprint budgeted but did not plan.
- Results order: Experiment 2, then Experiment 1a, then Experiment 3, sampling rule, Experiment 1b. Experiment 1a now precedes the Experiment 3 contrast (reverse of the ranking in `review/verdicts.md`) because the contrast uses Experiment 1a as its comparison.
- Table 2 cut to six rows. Removed the five streak-restricted rows (one pattern, now one closing sentence; numbers in Supplement C) and the two-lines slopes (not comparable in unit with the original quadratic term; prose only).
- Demoted to the supplement: the exploratory choice-minus-judgement gap across cohorts, Experiment 1b and 2b median intervals, and trial-level corroborations.

## Pipeline vocabulary

- Removed `outcome-blind`, `prior-informed`, "multiverse", "eligible settings", "natively reproducible", "Monte Carlo tail noise fails", figure file names, and the noun-stacked central inference ("equal-odds absence", "sequence sensitivity").
- Table 1 names are now plain descriptions with roles *Primary* and *Sensitivity*; a dagger marks analyses designed with knowledge of published critiques. Terminology list uses *registered*, *critique-informed*, *exploratory*.
- Supplement-only list now also carries verdict labels, internal identifiers, the simulation-precision arithmetic, and external-review tallies.

## Substantive fairness

- **Central inference** matches the saved results: Experiment 2a claim not supported after colour averaging; Experiment 1a, the Experiment 3 contrast, and the sampling claim unresolved. It no longer implies the Experiment 2a result is new: the sketch credits van den Berg et al. (2026) and Choi and DeKay (2026).
- **Counter-evidence added** (absent before): default-prior tests favour absence in Experiment 1a and in Experiment 2a's 40% colour alone (which also holds under the informed prior); every sampling setting still misfits choices; colour averaging is critique-informed and answers a different question under a per-colour calibration reading of the claim.
- **Sampling claim:** the draft said the corrected limit "confirms" mismatch. The registered conclusion is unresolved because one setting (Experiment 2, *k* = 5, moderate misfit) narrowly missed the simulation-precision check. The sketch now says so in plain words.
- **Coverage:** authors' R code ran unmodified (no translation) and all 88 computable values match as printed, but the saved scope is partial: three recruitment counts cannot be checked. The sketch states this rather than "exact native match" alone.
- **Errors:** no consequential defect in the authors' code. The paper's description of its ground-truth cutoff as the infinite-sample limit (p. 4) is carried with its consequence (which Experiment 2 colour misfits), to be stated neutrally. The Table 1 sign typo stays a single clause.
- **Access breach:** confirmed. The paper-only external review's verification stages retrieved the released code and data, and all its suggestions were held until after registration. One plain Methods sentence is planned; tallies stay in Supplement E.
- **Social Impact** now plans both substantive stakes and AI-reproduction responsibility.

## Notes for drafting

- Compression towards 50% in Experiment 2a judgements is only weakly evidenced (Bayes factor near 1). Do not present it as the established cause of the judgement asymmetry; majority-colour maximising in Experiment 2b choices is well supported.
- The informed-prior shift in Experiment 1a comes largely from giving the alternative a direction; neither prior yields evidence for a fallacy.
- Use one sign convention when the Experiment 3 contrast is reported as a rank shift (table) and as a mean difference on identical sequences (prose).

BLUEPRINT: PASS
