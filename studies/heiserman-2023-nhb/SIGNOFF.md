# Human sign-off: heiserman-2023-nhb

Pipeline status: [[PENDING STEP 7]] (`ready_for_human_signoff` after a passing cold audit, otherwise `not_submission_ready`).
Release tag: [[PENDING STEP 7]] (`heiserman-2023-nhb-release` or `heiserman-2023-nhb-release-<N>`, the tag whose cold audit passed). The audited commit is recorded in `review/final_audit.md`; `git rev-parse <release-tag>` prints it.
Nothing below has been done on the authors' behalf. Agents never tick these boxes, contact anyone, deposit or submit.

## Read and decide

- [ ] I read the rendered manuscript and supplement in full.
- [ ] I checked the verdicts against `results/verdicts.json`, including the judgements, departures and contested readings it lists.
- [ ] I read `review/final_audit.md`, `review/editorial/round1_disposition.md` (including Protected Distinctions), and `review/editorial/round2_disposition.md`.
- [ ] I take responsibility for all content, including text drafted by AI models.

## Study-specific decisions

- [ ] **Prior-reproduction authorship and connection disclosure:** Confirm any connection between the human sponsor/operator and the authors of Torka, Wallrich, & Wang (2026; I4R Discussion Paper No. 288, cited throughout) or Heiserman & Simpson (2023), and disclose accurately in *Conflicts of Interest and Connection to Original Authors*.
- [ ] **Partial scope and translated execution framing:** Confirm acceptance of presenting `anchor_mode = translated` (Stata 14.2 and Excel workbook translated line-by-line into R 4.6.1 rather than native Stata) and `reproduction_scope = partial` (twelve excluded Study 6 managers absent from the public OSF deposit) as framed in the Abstract, Section 3, and Supplement Section B.
- [ ] **External-review blinding breach disclosure:** Confirm that the disclosure of the partial ReviScope run and its two logged tool-call breaches (live OSF listing fetch quarantining 11 consistency findings; excluded stage downloading `replication code.do`; zero access to raw worker outcomes) in Section 2.3 and Supplement Section E is sufficiently prominent.
- [ ] **Optional outreach to original authors:** Decide whether to request from Heiserman & Simpson (2023) the twelve unreleased Study 6 exclusions, check-level worker exclusion logs, and data-preparation scripts (and whether to inquire about the unresolved Study 4 12% stimulus derivation and Supplementary Table 9a standard-error column swap documented in `T2-02`).
- [ ] **Deposit boundary for third-party files:** Confirm that raw OSF files (LGPL 3.0 at project level) and the publisher-hosted Springer Nature Excel workbook remain excluded from Git and public archive redistribution per `intake/rights.md`, linked via their persistent URLs/DOIs instead.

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
