# Human sign-off: pennington-2020-add

Pipeline status: ready_for_human_signoff (`ready_for_human_signoff` after a passing cold audit, otherwise `not_submission_ready`).
Release tag: pennington-2020-add-release-3 (`pennington-2020-add-release` or `pennington-2020-add-release-<N>`, the tag whose cold audit passed). The audited commit is recorded in `review/final_audit.md`; `git rev-parse <release-tag>` prints it.
Nothing below has been done on the authors' behalf. Agents never tick these boxes, contact anyone, deposit or submit.

## Read and decide

- [ ] I read the rendered manuscript and supplement in full.
- [ ] I checked the verdicts against `results/verdicts.json`, including the judgements, departures and contested readings it lists.
- [ ] I read `review/final_audit.md`, `review/editorial/round1_disposition.md` (including the Claims Ledger), and `review/editorial/editorial_polish.md`.
- [ ] I take responsibility for all content, including text drafted by AI models.

## Study-specific decisions

- [ ] **Dual Methods-based reconstruction without original code:** Confirm acceptance of reconstructing analyses from the OSF author-accepted manuscript (`intake/paper.pdf`; automated retrieval of Wiley Version of Record DOI `10.1111/add.14997` returned HTTP 403 during intake, and post-audit verification against the manually supplied published Version of Record confirmed identical numerical results, tables, figures, and all four reporting discrepancies) and open OSF files, including the inadmissible rank-6 complete-case `minres` omega diagnostic on non-alcoholic target-present trials (`analysis/01_anchor/PATCHES.md`, `results/tier2/T2-03.json`).
- [ ] **External review blinding breach disclosure:** Confirm that the disclosure in Manuscript Sections 2 and 5.1 and Supplement Section E accurately and sufficiently reports that the online external review opened blocked OSF/Wiley URLs and that all its findings were excluded from pre-registration planning (`protocol/external_candidates.md` empty; `PX-01`–`PX-10` triaged post-lock into Tier 2).
- [ ] **Claim verdicts and `B3` judgement shift:** Confirm agreement with the four claim verdicts (`C1` Qualified, `C2` Qualified, `C3-A` Fragile with partial availability, `C3-B` Qualified), the operational reading of `C3-B` applying the original abstract's 0.79 reliability bound to the attentional-bias difference score, and the post-result shift of choice `B3` (3-SD replacement) from `Equally defensible` to `Inferior` under the preregistered multi-measure exclusion rule (`review/judgements.json`).
- [ ] **Framing of reporting discrepancies and author notification:** Confirm the neutral framing of the four reporting/spreadsheet discrepancies (`.06%` proportion-with-percent-sign, AUDIT `> 8` vs `>= 8`, Table 3 `ΔR²` vs cumulative adjusted `R²`, and swapped `Coping`/`Conformity` workbook labels) and decide whether to notify Pennington et al. before posting a preprint or submitting.
- [ ] **Optional abstract wording note (`review/editorial/final_gate.md`):** Decide whether to adopt Step 6D's optional clarification describing the 99 students in the Abstract explicitly as the analysed sample (Section 2 already distinguishes 99 analysed from 129 tested).
- [ ] **Participant-code privacy and third-party rights (`intake/rights.md`):** Confirm that keeping participant-level files (`data/raw/`, whose codes incorporate initials) and third-party branded beverage TIFFs out of Git while pointing to the public CC BY 4.0 OSF archive (`https://osf.io/46sn8/`) meets institutional and journal deposit policies, with proper attribution to Pennington et al. (2020) and Pennington & Shaw (OSF).
- [ ] **Preregistration badge and external CODECHECK:** Decide whether to archive a third-party registration before applying for the Preregistered badge (the current lock tag `pennington-2020-add-tier1-lock` is self-attested) and whether to submit `codecheck.yml` for an external CODECHECK.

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
