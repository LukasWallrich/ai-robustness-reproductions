# *Replication Research* submission checklist: ballinger-2020-jpsp

Taken from the [submission page](https://www.replicationresearch.org/about/submissions/) on 3 December 2026. Check it again before submitting. Evidence columns are completed in Step 6D; "author" rows stay open.

| Requirement | Evidence or owner |
|---|---|
| Preprint on a non-commercial repository with a DOI | author |
| Cover letter: preprint DOI, at least two reviewer suggestions, badges applied for, reporting guideline; optional results-blind review request (reproductions) | author |
| Preregistration link, or a statement that the study was not preregistered; deviations discussed | Pre-registered on 2026-12-09 prior to opening raw data under Git tag `ballinger-2020-jpsp-tier1-lock` and published GitHub release (`https://github.com/LukasWallrich/ai-robustness-reproductions/releases/tag/ballinger-2020-jpsp-tier1-lock`); zero post-registration amendments; two post-registration diagnostics (`T2-01`, `T2-02`) and quarantined ReviScope items (`PX-01`–`PX-06`) disclosed in Protocol Registration and Supplement Sections A, D, and E. |
| Data, materials and code linked in the manuscript, or reasons why sharing is not feasible | Original materials linked at `https://osf.io/z4umr/` and NORC GSS at `https://gss.norc.org`; raw OSF exports are not redistributed because `node_license: null` and files contain platform metadata (`intake/rights.md`); all reproduction code, lockfiles, and non-identifying results linked via repository DOI placeholder in Data, Code and Reproducibility. |
| Reproduction instructions linked in the manuscript | Data, Code and Reproducibility points to `README.md` with pinned runtimes (`R 4.6.1`, `Python 3.13`), OSF retrieval/SHA-256 verification script against `intake/inventory.json`, `Makefile` targets, and cold-replay commands. |
| Social Impact & Responsibility subsection in the body | Section 6 (`# Social Impact and Responsibility`) in `manuscript/manuscript.qmd`, reflecting on both the target study's claims and this AI-authored reproduction itself. |
| Conflicts of interest, funding and CRediT | author (AI model-by-role CRediT table in Supplement Section F Table S21; human COI/funding/oversight sign-off placeholders in Statements) |
| Transparency statement: sample size, exclusions, manipulations, measures; connection to the original authors | Transparency Statement in `manuscript/manuscript.qmd` pointing to complete study-by-study sample flows and exclusions in Supplement Section B Table S7; manipulations and measures detailed in §2; author connection placeholder in Conflicts of Interest and Connection to Original Authors. |
| AI use with model names and versions; authors reviewed all parts | Introduced in §2, summarised in AI Authorship and Author Contributions (CRediT), and enumerated with providers, model names, effort settings, and CRediT roles in Supplement Section F Table S21; human review and responsibility confirmation in `[[HUMAN SIGN-OFF]]` and `SIGNOFF.md`. |
| File-drawer statement | File-Drawer Statement in `manuscript/manuscript.qmd` (all nine registered checks and both retrospective diagnostics reported; human sponsor confirmation placeholder included). |
| Original study and claim disclosed; reproduction extends the original analyses | Ballinger & Crocker (2021, DOI `10.1037/pspi0000315`) and all six focal claims disclosed in Abstract, §1, §2, and Supplement Section A Table S4; extended via independent clean-room recode and nine pre-registered robustness checks. |
| No authorship overlap with the original article | author |
| Rights to publish all figures, images and data; licences compatible with the deposit | All figures and tables are newly generated from saved non-identifying JSON outputs; raw OSF data/scripts/PDFs are excluded per `intake/rights.md` (`node_license: null`, platform metadata) and retrieved directly from OSF/NORC. |
| Pre-submission checks (statcheck, non-cited replications, retracted references) | All 21 references verified against Crossref API / OUP / NORC (`review/reference_check.json`); literature search (`intake/prior_knowledge.md`) found zero published corrections, direct replications, or computational reanalyses (noting Ballinger's 2018 thesis in Supplement Section E); `audit_prose.py` and `verify_render.py` passed with 0 hard failures and 0 soft findings (730 manuscript numeric tokens verified across HTML/DOCX). |

| Badge | Evidence | Apply? |
|---|---|---|
| Open Data | Public raw data linked at `https://osf.io/z4umr/` and `https://gss.norc.org` with SHA-256 inventory (`intake/inventory.json`); non-identifying summary results deposited in `results/`. | author |
| Open Materials | Original stimuli/questionnaires linked at `https://osf.io/z4umr/`; full analysis plan, rubrics, and audit logs deposited in repository. | author |
| Open Code | Complete original-code runner patches, independent clean-room recode, Tier 1/2 scripts, figure scripts, Quarto sources, and pinned lockfiles (`env/renv.lock`, `env/render/renv.lock`) deposited in repository. | author |
| Preregistered | Timestamped GitHub release (`ballinger-2020-jpsp-tier1-lock`, 2026-12-09) locked prior to data unsealing; note that a GitHub release alone is self-attested unless deposited on a dedicated registry. | author |
| Code works | `codecheck.yml` populated and verified against all 10 deposited manifest files; local cold clean-room replay scheduled in Step 7 (`review/final_audit.md`) supports an external CODECHECK application. | author |
