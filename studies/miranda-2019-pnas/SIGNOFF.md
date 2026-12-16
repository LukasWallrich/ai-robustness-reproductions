# Human sign-off: miranda-2019-pnas

Pipeline status: ready_for_human_signoff (`ready_for_human_signoff` after a passing cold audit, otherwise `not_submission_ready`).
Release tag: miranda-2019-pnas-release (`miranda-2019-pnas-release` or `miranda-2019-pnas-release-<N>`, the tag whose cold audit passed). The audited commit is recorded in `review/final_audit.md`; `git rev-parse <release-tag>` prints it.
Nothing below has been done on the authors' behalf. Agents never tick these boxes, contact anyone, deposit or submit.

## Read and decide

- [ ] I read the rendered manuscript and supplement in full.
- [ ] I checked the verdicts against `results/verdicts.json`, including the judgements, departures and contested readings it lists.
- [ ] I read `review/final_audit.md`, `review/editorial/round1_disposition.md` (including the Claims Ledger), and `review/editorial/editorial_polish.md`.
- [ ] I take responsibility for all content, including text drafted by AI models.

## Study-specific decisions

- [ ] **No original code (`methods_recode`) and partial open-data scope:** I reviewed the dual clean-room Methods reconstructions (`analysis/01_anchor/` and `analysis/02_recode/`) and the `partial` scope caused by privately contributed IHC records (Fig. 3A–D, 30 targets) and Lambrechts lung single-cell annotations/patient codes (Fig. 6B, 14 targets). Decide whether to request those contributor crosswalks or historical TCGA/CCLE manifests from the original or contributing authors before submission.
- [ ] **Model-judged verdicts and Axis B `Error` on `B7`:** I reviewed `review/judgements.json` for the six judgement-based Tier 1 checks (`T1-01`, `T1-03`, `T1-04`, `T1-05`, `T1-07`, `T1-08`), the resulting claim verdicts (`C1`: `Untested`; `C2`, `C3`, `C4`: `Qualified`), the Axis B `Error` position on `B7` (interpreting an unsigned partial-RDA permutation *P* value as directional negative ERV evidence), and the strict within-group uniformity rule returning `indeterminate` on `T1-08`.
- [ ] **Modern public inputs versus historical snapshots:** I confirmed that substituting current UCSC Xena STAR FPKM-UQ (`GENCODE v36` in Tier 1 and the primary reconstruction; `GENCODE v22` in the independent recode), pinned `reactome.db` 1.96.0 / `org.Hs.eg.db` 3.23.1, and CCLE 18Q1 for unavailable historical downloads is transparently disclosed and acceptable.
- [ ] **Partial external review disclosure:** I reviewed Supplement Section E noting that the pre-lock ReviScope run was partial (the final editorial stage halted on input size with zero tool calls) and passed the blinding audit (`clean`, zero shared-stage contamination).

## Complete in the manuscript

- [ ] Every `[[HUMAN SIGN-OFF: ...]]` field (five fields in `manuscript/manuscript.qmd` Statements and `paper.reference` in `codecheck.yml`).
- [ ] No author of this paper is an author of the original article.
- [ ] Rights: `intake/rights.md` permits everything in the deposit (raw third-party inputs in `data/raw/` and `original/` remain excluded from the repository and deposit).

## External actions

- [ ] Decide whether to contact the original authors (an unsent draft can be requested).
- [ ] Deposit the bundle and preprint; insert their DOIs.
- [ ] Choose badges and reviewers (`submission/r2_checklist_and_badges.md`) and submit.

## After any edit

Run `make check`, then `make manifest`, and commit. An edit to an analysis, result or runtime needs a new cold audit; a wording edit does not.
