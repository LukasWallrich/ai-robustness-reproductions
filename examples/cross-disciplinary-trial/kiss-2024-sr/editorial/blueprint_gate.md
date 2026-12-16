# Blueprint Gate (Step 5B): Kiss & Linnell (2024)

Reviewed `review/editorial/blueprint.md` against `rubrics/style_and_editorial.md` Parts 1–3, `intake/paper.pdf`, `review/verdicts.md`, `results/verdicts.json`, and both figure files. The blueprint was edited directly.

## Limits checked

| Requirement | Result |
|---|---|
| Blueprint ≤ 650 words | 648 (`wc -w`) |
| Central inference ≤ 40 words, no numbers | 40 words, no numbers |
| Main-text budgets ≤ 3,800 | 3,720 (unchanged) |
| Methods + Computational Reproduction ≤ 1,000 | 950 (unchanged) |
| Argument sketch 8–12 bullets | 9 |

## Changes

**Selection and flow**
- Merged the two mediation bullets (single-mediator and mood-first effects) into one question: do the indirect effects survive resampling participants?
- Merged mediator order and causal timing into one question; the order evidence and the reverse task-focus-to-alertness lags now qualify each other in one place.
- Added three planning bullets the draft lacked: an Introduction that motivates without results, a Discussion that opens with interpretation and states limits once, and a two-part Social Impact section.
- Table 1 reduced from nine rows to seven by pairing changes that answer one question (session adjustment with the first-session comparison; within-person separation with categorical ratings). Roles renamed *Primary reanalysis*, *Sensitivity*, *Diagnostic*.
- Table 2: dropped the paired mood-first versus alertness-first contrasts. The alertness-first effects are near zero, so each contrast nearly equals the mood-first effect already in Figure 2 (for example 0.348 vs 0.319). They move to Supplement C. Table 2 keeps only comparisons neither figure shows.
- Dropped the retrospective reaction-time decomposition from the main-text plan (Supplement D); it adds wide intervals and no change in interpretation.
- Replaced the "Original Contribution & Precise Update" paragraph, which recapped results, with a one-line statement of what kind of update this is.

**Pipeline vocabulary**
- Replaced "dual recodes", "binary splits", "clustered resampling", "within-person splitting", "jackknifes", "orient exhibits positively", "Primary correction", and the check-style Table 1 names with plain journal wording.
- Internal IDs and scoring labels now appear only in the Supplement-only list, as items to keep out.
- The external-review item no longer names the tool or its tallies. It instructs one plain Methods sentence on the access that occurred.

**Substantive fairness**
- Central inference: the draft tied "causal mediation remains unestablished" to modelling participant variation. The verdict files attribute it to concurrent ratings and outcome-selected subsets, so the sentence now separates the two.
- Added an explicit counter-evidence line, in both directions. Against over-reading "uncertain" as absent: reaction-time point estimates are unchanged (7.3 vs 7.6 ms; 7.5 vs 7.5 ms), Experiment 2's advantage holds under all six reaction-time summaries in the original-style model, and Experiment 1's distraction interval ends at −0.0002. Against over-reading "reliably": first-session comparisons confirm only Experiment 1 mood and Experiment 2 distraction.
- Corrected the Experiment 1 reaction-time description. The draft said the advantage "sits in >5 s pauses". The saved results show it shrinks when responses over 2–3 s are trimmed, vanishes on response speed, and doubles when pauses over 5 s are retained and capped. The blueprint now says it depends on how multi-second pauses are handled.
- Reproduction bullet now leads with the two material limits: no analysis code was released (two independent reconstructions from the Methods), and fewer than half of the 130 printed values match exactly (59 and 60 of 130). The draft's "match most mediation products" understated this.
- Softened "extra distraction peaks at midpoint alertness" to "low-alertness distraction is not established"; every interval includes zero.
- Access disclosure retained: parts of the paper-only external review retrieved the OSF file listing without data contents, and the three affected suggestions were considered only after registration.
- No translation from other software, restricted data, or consequential author-code error applies (`reproduction_scope: full`, no original code). The one printed sign conflict (Experiment 1 alertness to reaction time) stays in Computational Reproduction with its page locator and does not affect a conclusion.

## Notes for the drafting step
- Figure 1's third series is a leave-one-participant-out interval around the original-style estimate, not around the participant-varying estimate (Experiment 1 mind-wandering: 0.41, interval 0.08 to 0.74, against 0.80 for the participant-varying model). The figure note must say so.
- Removing one participant reverses the sign of Experiment 1's reaction-time estimate. This was cut from the blueprint for length and can return as one clause if Results has room.
- All four formal claim labels are "Indeterminate". The main text should describe what held and what became uncertain per outcome, since the joint labels hide the confirmed mood, alertness, and mind-wandering effects.

BLUEPRINT: PASS
