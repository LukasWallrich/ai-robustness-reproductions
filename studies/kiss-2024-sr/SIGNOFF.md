# Human sign-off: kiss-2024-sr

Pipeline status: ready_for_human_signoff (`ready_for_human_signoff` after a passing cold audit, otherwise `not_submission_ready`).
Release tag: kiss-2024-sr-release (`kiss-2024-sr-release` or `kiss-2024-sr-release-<N>`, the tag whose cold audit passed). The audited commit is recorded in `review/final_audit.md`; `git rev-parse <release-tag>` prints it.
Nothing below has been done on the authors' behalf. Agents never tick these boxes, contact anyone, deposit or submit.

## Read and decide

- [ ] I read the rendered manuscript and supplement in full.
- [ ] I checked the verdicts against `results/verdicts.json`, including the judgements, departures and contested readings it lists.
- [ ] I read `review/final_audit.md`, `review/editorial/round1_disposition.md` (including the Claims Ledger), and `review/editorial/editorial_polish.md`.
- [ ] I take responsibility for all content, including text drafted by AI models.

## Study-specific decisions

- [ ] **Author contact on unresolved discrepancies (`results/concordance.json`, Supplement Section B):** Decide whether to contact Kiss and Linnell regarding the absent analysis scripts, the reaction-time exclusion discrepancy (1,084 printed vs 333 go-trial / 345 all-trial values outside 100–5,000 ms), the Experiment 1 mind-wandering vs task-focus mediation discrepancy, the printed sign conflict on Experiment 1 alertness-to-RT (`+0.153` alongside a wholly negative 95% interval vs `−5.297` ms reconstructed), and the binary mixed-model link/degrees-of-freedom convention.
- [ ] **Raw data redistribution rights (`intake/rights.md`):** Confirm that none of the OSF workbooks (`data/raw/` or `original/`) are included in any public deposit, because the OSF project (`10.17605/OSF.IO/8U6BM`) carries `node_license: null` and no redistribution grant for the workbooks or Spotify-derived metadata.
- [ ] **Compound `Indeterminate` verdicts and borderline contrasts (`results/verdicts.json`, `review/judgements.json`):** Confirm agreement with all four `Indeterminate` focal verdicts (`C1`–`C4`), the six pre-registered judgement legs (`T1-05-C4`, `T1-05-C3`, `T1-07-C2`, `T1-08-C1`, `T1-08-C2`, `T1-08-C3`), the `B1`–`B7` methodological positions (scoped in Table S6 to the documented and reconstructed procedures), and the framing of borderline Experiment 1 external distraction (`T1-01` CI `[−0.0002, 0.697]` vs `T1-02` non-voting slope-plus-period CI `[0.008, 0.704]` and jackknife `[0.057, 0.824]`).
- [ ] **External review (ReviScope) partial file-listing exposure (`provenance/reviscope.json`, Supplement Section E):** Confirm that the disclosure of ReviScope's public OSF file-listing inspection during three verification batches—and the quarantine of `PX-01` through `PX-03` from registration to post-lock triage (`T2-02`)—is transparent and accurate.
- [ ] **Pre-submission checks (`submission/r2_checklist_and_badges.md`):** Decide whether to run statcheck and a fresh check for new replications or retractions prior to submission (all 18 citations in `manuscript/refs.bib` were verified in `review/reference_check.json`, and `intake/prior_knowledge.md` screened 39 OpenAlex citing records).

## Complete in the manuscript

- [ ] Every `[[HUMAN SIGN-OFF: ...]]` field.
- [ ] No author of this paper is an author of the original article.
- [ ] Rights: `intake/rights.md` permits everything in the deposit.

## External actions

- [ ] Decide whether to contact the original authors (an unsent draft can be requested).
- [ ] Deposit the bundle and preprint; insert their DOIs.
- [ ] Choose badges and reviewers (`submission/r2_checklist_and_badges.md`) and submit.

## After any edit

Run `make check`, then `make manifest`, and commit. An edit to an analysis, result or runtime needs a new cold audit; a wording edit does not.
