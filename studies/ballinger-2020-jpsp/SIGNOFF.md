# Human sign-off: ballinger-2020-jpsp

Pipeline status: [[PENDING STEP 7]] (`ready_for_human_signoff` after a passing cold audit, otherwise `not_submission_ready`).
Release tag: [[PENDING STEP 7]] (`ballinger-2020-jpsp-release` or `ballinger-2020-jpsp-release-<N>`, the tag whose cold audit passed). The audited commit is recorded in `review/final_audit.md`; `git rev-parse <release-tag>` prints it.
Nothing below has been done on the authors' behalf. Agents never tick these boxes, contact anyone, deposit or submit.

## Read and decide

- [ ] I read the rendered manuscript and supplement in full.
- [ ] I checked the verdicts against `results/verdicts.json`, including the judgements, departures and contested readings it lists.
- [ ] I read `review/final_audit.md`, `review/editorial/round1_disposition.md`, and `review/editorial/round2_disposition.md`.
- [ ] I take responsibility for all content, including text drafted by AI models.

## Study-specific decisions (`ballinger-2020-jpsp`)

- [ ] **Author-code errors and neutral tone:** Confirm the framing of the three verified implementation errors (`B1` Study 4 unstandardised columns, `B7` Studies 5–6 unfiltered arm-pair subsets, `B8` Study 6/6p AIM contrast coded at 3) and the five unattributed printed pooled count discrepancies (`1,415` vs. `1,408` for political ideology; `802` vs. `801` for White/minority valuing) is fair and strictly factual, and decide whether to notify the original authors before or upon posting the preprint.
- [ ] **ReviScope partial boundary breach:** Review the independent tool-log audit in Supplement Section E documenting that `verification-design-1` accessed OSF `z4umr` and read the Study 1 R script, and confirm the quarantine of `PX-01`–`PX-06` exclusively to post-lock scope qualification.
- [ ] **Unresolved pooled Bayesian models:** Confirm comfort with leaving 19 of 55 registered cells (`C3-A`, `C3-B`, and `C5` pooled models) as `Indeterminate` due to persistent MCMC divergences under the original `student_t(3, 0, 10)` random-intercept prior rather than opening a post-registration prior amendment.
- [ ] **Redistribution boundary:** Confirm `data/raw/` and `original/` remain excluded from public deposits (`intake/rights.md`: OSF project `z4umr` has `node_license: null` and exports contain platform metadata/IP fields; Study 1 uses NORC GSS data under NORC terms).

## Complete in the manuscript

- [ ] Every `[[HUMAN SIGN-OFF: ...]]` field in `manuscript/manuscript.qmd` and `codecheck.yml`.
- [ ] No author of this paper is an author of the original article.
- [ ] Rights: `intake/rights.md` permits everything in the deposit.

## External actions

- [ ] Decide whether to contact the original authors (an unsent draft can be requested).
- [ ] Deposit the bundle and preprint; insert their DOIs.
- [ ] Choose badges and reviewers (`submission/r2_checklist_and_badges.md`) and submit.

## After any edit

Run `make check`, then `make manifest`, and commit. An edit to an analysis, result or runtime needs a new cold audit; a wording edit does not.
