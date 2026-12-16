# Human sign-off: wald-2024-ps

Pipeline status: ready_for_human_signoff (`ready_for_human_signoff` after a passing cold audit, otherwise `not_submission_ready`).
Release tag: wald-2024-ps-release-2 (`wald-2024-ps-release` or `wald-2024-ps-release-<N>`, the tag whose cold audit passed). The audited commit is recorded in `review/final_audit.md`; `git rev-parse <release-tag>` prints it.
Nothing below has been done on the authors' behalf. Agents never tick these boxes, contact anyone, deposit or submit.

## Read and decide

- [ ] I read the rendered manuscript and supplement in full.
- [ ] I checked the verdicts against `results/verdicts.json`, including the judgements, departures and contested readings it lists.
- [ ] I read `review/final_audit.md`, `review/editorial/round1_disposition.md` (including the Claims Ledger), and `review/editorial/editorial_polish.md`.
- [ ] I take responsibility for all content, including text drafted by AI models.

## Study-specific decisions

- [ ] **Study 1 Figure 3 Stata translation:** Decide whether to accept the verified R translation (`analysis/01_anchor/figure3.R`, max probability SE difference 0.000105 vs. Stata's observed Hessian, identical seven target boundary years) or re-run `original/Study 1/study1_marginsplot_stata_code.do` with a licensed Stata executable (`WALD_STATA`).
- [ ] **Rights and non-redistribution (`intake/rights.md`):** Confirm that no original OSF data, code, or article PDF is included in the public deposit (`https://osf.io/w8e35/` carries `node_license: null`, and Study 2's consent limits sharing to de-identified data for researchers with aggregate results published) and select an appropriate licence for the independently authored reproduction code and documentation.
- [ ] **Dated software-bug workaround (`protocol/amendments.md`, Ticket T2-04):** Review and approve the isolated local `numderiv` forwarding wrapper in `analysis/04_tier2/derivative.R` for `marginaleffects 0.23.0` (restoring centred differences in the `T1-03` numerical cross-check with zero change to any analytic estimate, SE, or CI; separate leg leaving C1's verdict unchanged).
- [ ] **Infeasible locked rebuild and exploratory repair (`T1-04`, Ticket T2-03):** Confirm the decision to keep `T1-04` marked `infeasible` under the strict locked key-matching gate (one UTF-8 nonbreaking space stripped by R 4.5.3 punctuation normalization) and report the spelling-restored sensitivity only as exploratory retrospective diagnostic `T2-03`.
- [ ] **Non-focal Figure 2 discrepancy and Study 2 bootstrap reconciliation (`T2-01`, `T2-02`):** Confirm the framing of the Figure 2 prose lower-bound discrepancy (`s1_fig2_close_exp_lo`: printed `5` vs. reproduced `6`, non-focal) and the Study 2 mediation bootstrap seeding (`20261215` in anchor, `20260401` in recode, `89126`/`2024` in Tier 1).
- [ ] **Prior knowledge and partial external review:** Confirm disclosure of prior knowledge of Akhtar & Seri (2026, I4R Discussion Paper No. 300; marking `T1-03` prior-informed and separate from C1's verdict) and the handling of the partial ReviScope run (including exclusion of `PX-01` from pre-lock planning after a search snippet returned the OSF URL).
- [ ] **Claim verdicts and Axis B positions:** Review the three `Qualified` claim verdicts (`C1`, `C2`, `C3`) and the Axis B positions (`B4` and `B8` rated `Inferior`; `B5` rated `Original preferred`; all remaining choices `Equally defensible`).

## Complete in the manuscript

- [ ] Every `[[HUMAN SIGN-OFF: ...]]` field (in `manuscript/manuscript.qmd` and `codecheck.yml`).
- [ ] No author of this paper is an author of the original article.
- [ ] Rights: `intake/rights.md` permits everything in the deposit.

## External actions

- [ ] Decide whether to contact the original authors (an unsent draft can be requested).
- [ ] Deposit the bundle and preprint; insert their DOIs.
- [ ] Choose badges and reviewers (`submission/r2_checklist_and_badges.md`) and submit.

## After any edit

Run `make check`, then `make manifest`, and commit. An edit to an analysis, result or runtime needs a new cold audit; a wording edit does not.
