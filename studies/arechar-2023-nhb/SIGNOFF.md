# Human sign-off: arechar-2023-nhb

Pipeline status: [[PENDING STEP 7]] (`ready_for_human_signoff` after a passing cold audit, otherwise `not_submission_ready`).
Release tag: [[PENDING STEP 7]] (`arechar-2023-nhb-release` or `arechar-2023-nhb-release-<N>`, the tag whose cold audit passed). The audited commit is recorded in `review/final_audit.md`; `git rev-parse <release-tag>` prints it.
Nothing below has been done on the authors' behalf. Agents never tick these boxes, contact anyone, deposit or submit.

## Read and decide

- [ ] I read the rendered manuscript and supplement in full.
- [ ] I checked the verdicts against `results/verdicts.json`, including the judgements, departures and contested readings it lists.
- [ ] I read `review/final_audit.md`, `review/editorial/round1_disposition.md` (including Protected Distinctions), and `review/editorial/round2_disposition.md`.
- [ ] I take responsibility for all content, including text drafted by AI models.

## Study-specific decisions to review

- [ ] **Translated Stata anchor (`anchor_mode: translated`):** Stata 15 was unavailable on the Linux host, so `230412 CR.do` was translated line by line into R 4.6.1 (`analysis/01_anchor/stata.R`) and `CovidCountryAUC.Rmd` ran on corresponding `CR.csv` fields in place of the unreleased `CR.dta` (Supplement Section B, Tables S6–S7).
- [ ] **Partial external review and OSF blinding breach:** ReviScope ran as a partial paper-intended external review; five verification stages fetched OSF files despite the blocklist, contaminating 25 of 92 findings, all of which were quarantined to post-registration triage (`PX-01`–`PX-10`; Supplement Section E and Table S13).
- [ ] **Contested-choice shift (`B6`):** Choice `B6` (Fig. 5b–c ratio Prompt correlations) shifted from `Equally defensible` to `Inferior` under the pre-registered criterion once the translated rerun confirmed ratio inputs despite captions and pre-registration describing raw differences (Table S5).
- [ ] **Claim verdicts and unresolved scope:** Six focal sub-claims are rated `Qualified` (`C1-A`, `C2-A`, `C2-B`, `C2-C`, `C3-A`, `C3-B`) and three are rated `Indeterminate` (`C1-B`, `C2-D`, `C4`); zero core checks failed, and `T1-08` triggered pre-registered Fallback `F1` across 13 eligible countries.
- [ ] **Redistribution rights:** The OSF deposit (`https://osf.io/g65qu/`) carries no reuse licence (`intake/rights.md`), so raw data and author scripts stay untracked and are referenced by OSF download links and SHA-256 checksums (`intake/inventory.json`, `README.md`).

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
