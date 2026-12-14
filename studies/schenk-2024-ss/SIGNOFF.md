# Human sign-off: schenk-2024-ss

Pipeline status: [[PENDING STEP 7]] (`ready_for_human_signoff` after a passing cold audit, otherwise `not_submission_ready`).
Release tag: [[PENDING STEP 7]] (`schenk-2024-ss-release` or `schenk-2024-ss-release-<N>`, the tag whose cold audit passed). The audited commit is recorded in `review/final_audit.md`; `git rev-parse <release-tag>` prints it.
Nothing below has been done on the authors' behalf. Agents never tick these boxes, contact anyone, deposit or submit.

## Read and decide

- [ ] I read the rendered manuscript and supplement in full.
- [ ] I checked the verdicts against `results/verdicts.json`, including the judgements, departures and contested readings it lists.
- [ ] I read `review/final_audit.md`, `review/editorial/round1_disposition.md` (including the Claims Ledger), and `review/editorial/editorial_polish.md`.
- [ ] I take responsibility for all content, including text drafted by AI models.

## Study-specific decisions to confirm

- [ ] **CC-BY-NC-4.0 licence and author permission (`intake/rights.md`):** Confirm that the deposit licence is compatible with CC-BY-NC-4.0 attribution to Patrick Schenk, Vanessa A. Müller, Luca Keiser, and Gabriel Abend (`10.5281/zenodo.13850549`), that `data/raw/`, `original/`, `intake/paper.pdf`, and `intake/supplement.pdf` remain excluded from redistribution, and whether the corresponding author's permission note in Statements needs further detail.
- [ ] **Verdicts and absence-claim policy (`results/verdicts.json`):** Confirm agreement with `C1: Qualified`, `C2: Qualified`, `C3: Untested`, and `C4: Untested`—specifically that `C3` and `C4` remain `Untested` (no defensible fixed smallest effect size of interest for this single-item rating), that `T1-05-C2` (ordinal CLMM) remains `infeasible`/`indeterminate` after exceeding the locked `10⁻⁴` gradient ceiling, and that `C1` and `C2` remain `Qualified` due to the bundled supervision/surname/occupation confound (`C1`) and unverified status-versus-competence/resources interpretation (`C2`).
- [ ] **Unresolved published count discrepancy (`txt_p12_n_judgments`):** Confirm the neutral treatment of Methods p. 1000 (`3,648`) versus the released panel, `578 × 6`, and Table 3 M1 (`3,468`) as unresolved, and decide whether to raise it if contacting the original authors.
- [ ] **Reported code errors (`T1-06`, `T1-03`):** Confirm the factual, non-accusatory framing of the deposited R script's row-wise imputation of respondent-level income and schooling and the invalid REML AIC comparison across models with differing fixed effects.
- [ ] **Partial external review (`provenance/reviscope.json`, Supplement Section E):** Confirm that disclosing the partial completion status of the blinded paper-only external review (zero contamination, 10 pre-lock candidates, 0 post-lock candidates) is acceptable for submission.
- [ ] **Preregistration status and badges (`submission/r2_checklist_and_badges.md`):** Decide whether to submit with the self-attested GitHub release registration (`schenk-2024-ss-tier1-lock`) without claiming the Preregistered badge or to add a third-party registry record, and whether to apply for Open Data, Open Materials, Open Code, and Code works badges.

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
