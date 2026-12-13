# Human sign-off: xiang-2025-ps

Pipeline status: [[PENDING STEP 7]] (`ready_for_human_signoff` after a passing cold audit, otherwise `not_submission_ready`).
Release tag: [[PENDING STEP 7]] (`xiang-2025-ps-release` or `xiang-2025-ps-release-<N>`, the tag whose cold audit passed). The audited commit is recorded in `review/final_audit.md`; `git rev-parse <release-tag>` prints it.
Nothing below has been done on the authors' behalf. Agents never tick these boxes, contact anyone, deposit or submit.

## Read and decide

- [ ] I read the rendered manuscript and supplement in full.
- [ ] I checked the verdicts against `results/verdicts.json`, including the judgements, departures and contested readings it lists.
- [ ] I read `review/final_audit.md`, `review/editorial/round1_disposition.md` (including the Claims Ledger), and `review/editorial/editorial_polish.md`.
- [ ] I take responsibility for all content, including text drafted by AI models.

## Study-specific decisions

- [ ] **Prior-informed checks and `Untested` labels:** I confirm the framing of the four checks informed by prior published commentaries (van den Berg et al., 2026; Choi & DeKay, 2026; Banki & Simonsohn, 2026), including `T1-03` driving `C1-B` (`Not supported`) and `C2-B` (`Robust`) as a prior-informed core correction while `T1-06` and `T1-08` remain separate checks leaving `C2-A` and `C4-A` formally `Untested`.
- [ ] **Strict Gate 2 infeasibility on `C3` (`T1-01`, Experiment 2, $k = 5$):** I confirm retaining the locked rule's `Indeterminate` rating for `C3` because the 40%-colour simulated mean missed its analytical expectation by 3.01 empirical MCSE (> 3.0 gate) without triggering Fallback F1, and keeping `T2-04` strictly retrospective without reinstating eligibility.
- [ ] **Locked judgement call on `SC1` (`T1-07`):** I confirm the single judgement-based check label (`holds` at locked knot $x_c = 5$) together with the stated sparsity (93 trials strictly above streak 5) and knot-sensitivity caveats ($x_c = 4$).
- [ ] **External paper-only review (ReviScope) quarantine disclosure:** I confirm the disclosure (Manuscript §2; Supplement Section E) that ReviScope verification stages read the OSF R scripts and data filenames (without documented retrieval of participant data) and generating stages saw truncated search previews of Choi & DeKay (2026), leading to 0 pre-lock external candidates and 10 quarantined post-lock candidates (`PX-01`–`PX-10`, yielding retrospective `T2-02` and `T2-03`).
- [ ] **Third-party data rights and partial reproduction scope:** I confirm the rights boundary in `intake/rights.md` (retrieving `RH2023_study2A.csv` from the Xiang OSF deposit with credit to Rao & Hastie, 2023 rather than redistributing third-party CSVs) and the partial computational-reproduction scope reflecting unreleased MTurk recruitment and response-quality logs.
- [ ] **Pre-submission checks and preregistration badge:** I completed `statcheck` and retraction-database checks on the final rendered manuscript and decided whether to leave the Preregistered badge unapplied given that the pre-data GitHub release lock (`xiang-2025-ps-tier1-lock`) is self-attested.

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
