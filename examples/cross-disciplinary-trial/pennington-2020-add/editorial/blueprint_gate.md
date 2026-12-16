# Blueprint Gate (Step 5B): Pennington et al. (2020)

Reviewed `review/editorial/blueprint.md` against `rubrics/style_and_editorial.md` Parts 1–3, `intake/paper.pdf`, `review/verdicts.md`, `results/verdicts.json`, `results/tier1/T1-01.json`, `results/tier2/T2-02.json`, `results/tier2/T2-03.json` and `provenance/reviscope.json`. The blueprint was edited in place; no manuscript prose was drafted.

## Length and budgets after the edit

| Requirement | Result |
|---|---|
| Blueprint ≤ 650 words | 649 (`wc -w`) |
| Central inference ≤ 40 words, no numerals | 39 words, none |
| Main-text budgets ≤ 3,800 | 3,500 (190 + 280 + 500 + 320 + 1,500 + 480 + 230) |
| Methods + Computational Reproduction ≤ 1,000 | 820 |
| Argument sketch of 8–12 bullets | 8 |

## Changes

**Selection and flow**

- Moved the reproduction outcome to the first bullet, where Computational Reproduction needs it, and cut the list of reporting errors from six to the four that change how a reader takes a printed number or table: the `.06%` unit, the AUDIT ≥ 8 threshold, the Table 3 ΔR² entries, and the exchanged Coping and Conformity columns. The ω diagnostics, rounding gaps and the absent-trial *p* bound go to the supplement.
- Removed the separate "Exclusions & outliers" bullet. Its substantive content (the wider sample) already sits in the speed-advantage and AUDIT-slope bullets; the participant who met the preregistered removal rule changes no estimate and goes to the supplement.
- Split the old "Scope & stakes" bullet into a Discussion bullet (interpretation first, then redesign, limits stated once) and a Social Impact bullet.
- Table 2 now has two panels with one unit each. Dropped the order-adjusted and log-ratio AUDIT rows: both are near-identical to the baseline, and the log-ratio row is a standardised β that would mix quantity types in one column. Replaced the order-adjusted speed row with the by-order estimates, which carry the informative contrast. Results budget reduced from 1,600 to 1,500 accordingly.
- Table 1 roles reduced to *Primary reanalysis* and *Sensitivity analysis*; "Stress test" removed.

**Vocabulary**

- Replaced "Dual Methods reconstructions", "display-intercept", "Target SE", "mirror orders", "expanded sampling" and "post-lock triage" with plain wording in the sketch and exhibit plan.
- Internal IDs and scoring terms now appear only on the Supplement-Only Exclusion List, which gained `clean-room` and lost the `floor64`/`nofloor` and ReviScope names.

**Fairness**

- Central inference: "lacks high reliability" overstated the registered result, whose interval reaches .79. It now reads "remains unestablished", and the order-inflation claim is hedged ("may") because that analysis is exploratory. "Heavy social drinkers" became "mostly heavy-drinking students" (75.8% under the stated AUDIT > 8 rule), and "modestly tracked" became "small unadjusted link".
- Added a "Strongest counter-evidence" line, which the blueprint lacked: consistent target-absent responses, the registered bias-score interval reaching .79, and the exploratory status of order inflation.
- Condition consistency: the blueprint omitted that complete-case α roughly recovers the printed target-present values (0.80 and 0.83 against printed .79 and .82) while using 33 and 7 of 99 participants. Added. Also made explicit that only the alcoholic split-half interval lies wholly below .79; the pairwise α interval reaches it.
- Task structure: "mirror orders invert the contrast" overstated the forward-order estimate, whose interval spans zero. It now says the advantage appears in one block order only.
- Speed advantage: added the log-time model, whose interval touches zero.
- AUDIT slope: the interval spanning zero after adjustment for craving and motives is already printed in the authors' Table 3. The blueprint now credits them, so the draft does not present it as a discovery.
- Partial coverage is stated plainly in the reproduction bullet (unreleased Table 1 settings; the 69% comparison uncheckable beyond the authors' summary file). No translation was involved (`original_lang: none`).
- Access breach: the external paper-only reviewer inspected the blocked OSF archive, so all its suggestions were held back until after registration. The blueprint requires one plain Methods sentence and a mention under AI-reproduction responsibility; logs stay in Supplement E.
- Social Impact plans both substantive stakes and AI-reproduction responsibility.

## For the drafting step to verify from saved results

- Which block order shows the advantage (alcoholic blocks first or later).
- Whether the printed Table 3 Coping and Conformity rows inherit the column exchange; state only what the saved results support.
- The registration status of each Table 2 row (medians were a diagnostic within a registered check).
- "p. 16" is accepted-manuscript pagination; note this once.

BLUEPRINT: PASS
