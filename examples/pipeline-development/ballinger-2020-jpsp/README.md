# Ballinger & Crocker (2020/2021) — Pipeline Development Case Study

This folder archives the rendered reproduction reports, three-way post-release review, synthesis, and controlled blind A/B editorial-workflow experiment on **Ballinger & Crocker (2020/2021, *Journal of Personality and Social Psychology*, `10.1037/pspi0000315`)** that drove the December 2026 refinements to the editorial workflow, style rubric, concordance engine, and automated prose audit.

No raw OSF datasets or copyrighted original-article files are stored here. The full computational study deposit stays on branch `study/ballinger-2020-jpsp` (`ballinger-2020-jpsp-release-2`, `COLD AUDIT: PASS`).

## Why This Case Study Matters

The completed `v1.0` run (`Arm A`, `ballinger-2020-jpsp-release-2`) passed every formal pipeline gate — `LOCK: PASS`, `AUDIT: PASS`, `verdicts --check`, `GATE: PASS`, `COLD AUDIT: PASS`, and `0 hard / 0 soft` in `prose_audit.json` — yet three independent post-release reviewers (**Claude Fable 5.2**, **GPT-6.2 Astra**, and **ReviScope**) converged on five substantive reporting defects (cross-unit arithmetic, ineligible pre/post rescaling attribution, group-vs-personal construct referent drift, undisclosed non-independent corroboration, and conflating numerical agreement with MCMC convergence flags) alongside bloat-then-slash regression churn across the old `Accuracy → Editorial → 3× Gate` Step 6 sequence.

Starting from the exact same Step 5 draft (`d31dcee`), we ran a controlled head-to-head comparison:

| Arm | Step 6 Workflow | Calls | Rendered Length | Substantive Reporting Errors (Blind Judge) | Blind Opus Overall Verdict |
|---|---|---:|---|---|---|
| **Arm A (Baseline `release-2`)** | `Accuracy (Astra → Neon) → Editorial (Fable → Neon) → 3× Gate (Fable / Neon)` | 9 | 48 pp. (11 pp. main + 37 pp. supp) | 7 substantive defects | `6.5 / 10` journal readiness |
| **Arm B (Experimental)** | `First Editorial (Neon) → Accuracy (Astra → Neon + 18 Protected Distinctions) → Informed Editorial (Fable → Neon)` | 5 (**−44%**) | 38 pp. (11 pp. main + 27 pp. landscape supp + Fig. S1) | **0** substantive defects (`9.0 vs. 6.0` accuracy) | **`7.5 / 10` — Winner (6–2 dimensions)** |

The blind judge also identified the two dimensions where Arm A beat Arm B — title/abstract scannability (`8 vs. 6`) and narrative readability (`8 vs. 6`) — because Arm B pushed some Protected Distinctions into the Abstract and Methods rather than anchoring them strictly to their canonical homes. Combining Arm B's `First Editorial → Accuracy + Protected Distinctions → Two-Phase Informed Editorial` architecture with Style D concept-first abstracts (`160–210` rendered words) and canonical-home anchoring produced the updated Step 6 (`6A`–`6F`) workflow now on `main`.

## Contents

- [style_guide_review_synthesis.md](style_guide_review_synthesis.md) — Cross-reviewer synthesis of the three post-release audits and prioritised rubric/tooling proposals.
- **Post-release three-way review of Arm A (`ballinger-2020-jpsp-release-2`):**
  - [post_review/fable_review.md](post_review/fable_review.md) — Independent editorial and scientific review by Claude Fable 5.2.
  - [post_review/astra_review.md](post_review/astra_review.md) — Independent methods, accuracy, and rubric audit by GPT-6.2 Astra.
  - [post_review/reviscope_review.md](post_review/reviscope_review.md) — Independent paper-only ReviScope review (GPT-6.2 Sol + Claude Opus 5.5 verifier, `social_psychology` profile).
- **Controlled blind A/B workflow experiment:**
  - [workflow_experiment/opus_blind_evaluation.md](workflow_experiment/opus_blind_evaluation.md) — Blinded head-to-head evaluation by Claude Opus 5.5 (`Paper 1` = Arm B; `Paper 2` = Arm A) verified against ground-truth JSON outputs and the original article.
  - [workflow_experiment/arm_a_release2_manuscript_with_supplement.pdf](workflow_experiment/arm_a_release2_manuscript_with_supplement.pdf) — Rendered Arm A (`release-2`) combined manuscript and supplement PDF.
  - [workflow_experiment/arm_b_experimental_manuscript_with_supplement.pdf](workflow_experiment/arm_b_experimental_manuscript_with_supplement.pdf) — Rendered Arm B (experimental workflow) combined manuscript and supplement PDF.
  - `workflow_experiment/arm_b_editorial_trail/` — Full intermediate audit trail for Arm B:
    - [stage1_neon_editorial.md](workflow_experiment/arm_b_editorial_trail/stage1_neon_editorial.md) — Stage 1 developmental/structural editorial log (Neon).
    - [round1_review.md](workflow_experiment/arm_b_editorial_trail/round1_review.md) — Stage 2A accuracy & spine audit (Astra).
    - [round1_disposition.md](workflow_experiment/arm_b_editorial_trail/round1_disposition.md) — Stage 2B canonical-location revision & 18 Protected Distinctions (Neon).
    - [round2_editorial.md](workflow_experiment/arm_b_editorial_trail/round2_editorial.md) — Stage 3A informed editorial review (Fable).
    - [round2_disposition.md](workflow_experiment/arm_b_editorial_trail/round2_disposition.md) — Stage 3B final polish & Protected Distinctions audit table (Neon).

## Resulting Pipeline Changes on `main`

- [rubrics/style_and_editorial.md](../../../rubrics/style_and_editorial.md) — Four-part rubric with Style D abstracts, semantic-integrity standards, optional non-default main-text claim table, cover-the-prose exhibit test, landscape supplement guidance, and Step `6A`–`6F` workflow.
- [PIPELINE.md](../../../PIPELINE.md), [BRIEFS.md](../../../BRIEFS.md), [scripts/packets.json](../../../scripts/packets.json), [scripts/init_study.py](../../../scripts/init_study.py), [scripts/preflight.py](../../../scripts/preflight.py) — Updated Step 5 outline (`review/editorial/outline.md`) and Step `6A`–`6F` bindings.
- [scripts/verdict_engine.py](../../../scripts/verdict_engine.py), [rubrics/result_contract.md](../../../rubrics/result_contract.md), [templates/quarto_helpers.R](../../../templates/quarto_helpers.R), [templates/quarto_helpers.py](../../../templates/quarto_helpers.py) — Typed numerical-agreement vs. diagnostic-eligibility concordance fields (`numerical_summary` and matching R/Python helpers).
- [scripts/audit_prose.py](../../../scripts/audit_prose.py) — Advisory editorial word/jargon flagging, rendered abstract word counts, near-duplicate detection, local numeric-density paragraphs, uncaptioned-table & supplement HTML health checks, prose regex-scraping guard, stale figure check, and explicit mechanical-only `scope`.
