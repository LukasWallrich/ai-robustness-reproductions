# Human sign-off: bianchi-2023-ej

Pipeline status: ready_for_human_signoff
Release tag: bianchi-2023-ej-release (the tag whose cold audit passed). The audited commit is recorded in `review/final_audit.md`; `git rev-parse bianchi-2023-ej-release` prints it.
Nothing below has been done on the authors' behalf. Agents never tick these boxes, contact anyone, deposit or submit.

## Read and decide

- [ ] I read the rendered manuscript and supplement in full.
- [ ] I checked the verdicts against `results/verdicts.json`, including the judgements, departures and contested readings it lists.
- [ ] I read `review/final_audit.md`, `review/editorial/round1_disposition.md`, and `review/editorial/round2_disposition.md`.
- [ ] I take responsibility for all content, including text drafted by AI models.

## Study-specific decisions to confirm

- [ ] **Partial public scope (INPS exemption):** Confirm the framing of Claim C3 (age 25–35 entry, re-entry, and reservation wages) as `Untested` due to the confidential INPS social-security exemption (`social_security.dta`, original p. 1738), distinct from *The Economic Journal*'s pre-publication temporary-access verification.
- [ ] **Stata-to-R translation (`anchor_mode = translated`):** Confirm acceptance of the verified line-by-line R `4.6.1` translation matching period Stata `reghdfe` degrees-of-freedom rules (`analysis/01_anchor/PATCHES.md`) in place of native Stata 17 execution.
- [ ] **Prior-informed check roles (`Chavez, 2026`):** Confirm the registered distinction between `T1-01` (assignment-group clustering, core correction contributing to C1 and C2-A ratings) and `T1-05` (baseline-by-year enrolment trends, separate sensitivity check kept outside the C1 rating).
- [ ] **Unresolved published discrepancies (`T2-03`):** Confirm the neutral reporting of the two Table 5 nursery-pupil standard errors that diverge from the authors' own deposited `table_5.xls` workbook (`0.746` vs `0.637`; `0.775` vs `0.766`), the one-municipality distant-control count difference (`1,058` vs `1,057`), and the eleven prose summaries, and decide whether to raise them if contacting the original authors.
- [ ] **Raw archive retrieval (gitignored `data/raw/` and `original/`):** Confirm that omitting the Zenodo archive from Git (due to the 189 MB `comunicoord.csv` and third-party SHIW/ESS terms) while documenting literal retrieval and SHA-256 verification commands in `README.md` satisfies your deposit repository's policy.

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
