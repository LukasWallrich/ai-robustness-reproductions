# AI Robustness Reproductions

A seven-step, multi-model T3 Code workflow that takes a published quantitative social-science article with open or partially open data and readable code (R, Python, or translated from Stata, SAS, SPSS, or MATLAB) to a cold-audited robustness reproduction bundle for [*Replication Research*](https://www.replicationresearch.org), ready for human sign-off.

## Overview

Each study is coordinated by a single orchestrator delegating isolated stages across frontier models from three providers (**Google Antigravity / Gemini 4 Neon**, **OpenAI Codex / GPT-6.2 Sol & GPT-6.3 Astra**, and **Anthropic Claude / Opus 5.5 & Fable 5.2**), plus an integrated paper-only external review (**ReviScope**). No model culls its own check proposals or audits its own code or prose.

### Seven-step workflow

| Step | Work | Primary roles | Gate |
|---|---|---|---|
| **1. Intake** | Acquire materials, document open-vs-restricted scope, pin runtime, screen code, write unconditional univariate schema, compile `prior_knowledge.md`; in parallel extract focal claims + value-free `targets.yaml` and run ReviScope on the paper alone; dual-transcribe printed values | Sol (`1A`), Opus (`1B`), ReviScope | Values reconcile (`reconcile_values.py`); schema passes blinding check; cold restore works; `data/raw/` encrypted (`blind_seal.py`) |
| **2. Plan & Lock** | Three blinded ideators (design, data, inference) → anonymise → shortlist → audit ReviScope tool-call logs and route `X-` (pre-lock) vs `PX-` (post-lock) → write plan & `checks.json` → pre-lock standing and synthetic executability audit | Neon, Astra, Opus (`2A`); Fable (`2B`); Neon (`2C`) | Tool activity audited; `LOCK: PASS`; lock receipt committed; annotated `<slug>-tier1-lock` tag (and GitHub release where configured); data unsealed |
| **3. Reproduce** | Original code execution (native, or faithful line-by-line translation into R/Python when `--original-lang` differs) in parallel with a code-blind clean-room recode from Methods and open data | Sol (`3A`), Neon (`3B`) | Every target populated (no `pending` rows); 3B activity verified against its deny list |
| **4. Analyse & Audit** | Concordance, all locked Tier 1 checks, bounded post-registration Tier 2 diagnostics (`0–4` tickets), figures → independent code audit, judgements, and recomputed verdicts | Astra (`4A`), Neon (`4B`) | `check-results` passes; `AUDIT: PASS`; `verdict_engine.py verdicts --check` matches hand labels |
| **5. Write** | 1-page Selection & Exclusion Blueprint (`5A`), editorial blueprint trim & gate (`5B`), then finding-first manuscript (3,000–3,800 words, Style D abstract, exception-only main text) and six-section audit supplement (`A–F`) with every empirical number bound dynamically (`5C`), plus verified references | Neon (`5A`, `5C`), Fable (`5B`) | `BLUEPRINT: PASS`; all 6 outputs render (`manuscript_with_supplement.pdf` included); zero hard prose-audit failures |
| **6. Review & Package** | Independent accuracy & spine audit with recalibrated `HARD` severity & `CUT` nominations (`6A`) → accuracy revision & capped ≤ 8-item Claims Ledger (`6B`) → two-phase direct subtractive editorial polish (`6C`) → fast diff-scoped accuracy & Claims-Ledger gate (`6D`) → non-editorial release packaging (`6E`) | Astra (`6A`, `6D`), Neon (`6B`, `6E`), Fable (`6C`) | All verified quotes & HARD findings resolved; Claims Ledger intact; `GATE: PASS`; manifest generated (`cold_replay.py manifest`); `<slug>-release` tag |
| **7. Cold Audit** | Fresh git worktree following `README.md` literally: integrity & raw-data SHA-256 verification → isolated runtime restore → document check & visual PDF inspection → full end-to-end recomputation and role-based comparison | Sol (`7`, isolated worktree) | `COLD AUDIT: PASS`; `SIGNOFF.md` marked `ready_for_human_signoff` |

### Key design principles

- **Temporal blinding & cryptographic lock:** Raw data are sealed with `scripts/blind_seal.py` after Step 1 and unsealed only after `scripts/lock_plan.py` verifies the plan receipt and immutable Git tag.
- **Executable verdict rules:** Directional, equivalence, and Bayes-factor rules are locked in `protocol/checks.json` and deterministically recomputed by `scripts/claim_rules.py` and `scripts/verdict_engine.py`. Retrospective Tier 2 diagnostics never alter locked verdicts.
- **Cross-language & partial releases:** Unavailable original languages (e.g., Stata `.do`) are translated line-by-line into pinned R or Python (`--original-lang`); exempted administrative microdata are tracked transparently via `restricted_data` targets and claim-level `availability` (`open` / `partial` / `restricted`).
- **Raw data stay gitignored:** `data/raw/`, `original/`, and `intake/paper.pdf` are never committed to Git. Every study's `README.md` provides literal retrieval commands and SHA-256 verification against `intake/inventory.json`, and `cold_replay.py manifest` refuses tracked raw inputs.
- **Dynamic reporting & human sign-off:** Zero hand-typed empirical numbers (`templates/quarto_helpers.{R,py}`); papers declare AI authorship with model-specific CRediT tables; external actions (DOIs, COI, author contact, submission) remain isolated in `SIGNOFF.md`.

## Included Example Reports

- **[Cross-disciplinary v1.2 trial (`examples/cross-disciplinary-trial/`)](examples/cross-disciplinary-trial/README.md)** — Five sequential end-to-end robustness reproductions spanning Social Sciences (`schenk-2024-ss`), Organizational Behavior (`wald-2024-ps`), Cognitive Psychology (`kiss-2024-sr`), Neuroscience (`pennington-2020-add`), and Computational Modelling / Cancer Genomics (`miranda-2019-pnas`), covering both open-code and data-only (`--original-lang none` / `methods_recode`) designs. All five passed Step 7 cold clean-room replay (`76,553` numeric values compared, `0` failures). The folder includes all rendered PDFs/DOCX bundles, audit trails, and a cross-study report summarizing token usage, API-equivalent pricing, runtime, and methodological findings; full computational deposits live on branches `study/<slug>` and their annotated release tags.
- **`bianchi-2023-ej`** (`studies/bianchi-2023-ej/`) — Robustness reproduction of Bianchi, Giorcelli, & Martino (2023, *The Economic Journal*, `10.1093/ej/uead022`), exercising Stata-to-R translation (`--original-lang stata --lang r`), partial public scope (restricted INPS microdata marked `Untested`), Step 1 `prior_knowledge.md` disclosure, an 843-tool-call ReviScope blinding audit, sequential Step 6A–6E editorial review, and a passing Step 7 cold clean-room audit (`25` regenerated outputs, `40,717` numeric values compared, `0` failures).
  - *Note on Git history:* This public repository was initialized with a clean Git history (archiving superseded prototype runs and pre-public commits locally). Accordingly, `studies/bianchi-2023-ej/` preserves its exact audited files (`cold_replay.py verify` checks all 160 SHA-256 manifest digests directly), while its original pre-public local lock tag (`bianchi-2023-ej-tier1-lock`) is documented in its `protocol/lock_receipt.json` and `review/final_audit.md`. All subsequent studies run in this repository create live lock tags and GitHub Registration Releases directly here.

## How the Pipeline Was Created

This workflow evolved through multi-model co-design, a pivot away from prompt/schema bureaucracy, a three-vendor audit of all prompts and tools, and five full empirical trials spanning psychology and economics. See [docs/PIPELINE_HISTORY.md](docs/PIPELINE_HISTORY.md) for the complete chronology and design rationale.

## Repository Structure

- [PIPELINE.md](PIPELINE.md) — Architecture, role bindings, stage gates, blinding contract, lock/replay rules, and ReviScope integration (`v1.0`).
- [BRIEFS.md](BRIEFS.md) — Coordinator brief and all stage dispatch prompts.
- [rubrics/](rubrics/) — [Check selection & standing](rubrics/selection_and_standing.md), [verdict calibration](rubrics/verdict_calibration.md), [style & editorial standards](rubrics/style_and_editorial.md), and [machine-readable result contracts](rubrics/result_contract.md).
- [scripts/](scripts/) — Deterministic tooling (`init_study.py`, `preflight.py`, `blind_seal.py`, `build_packet.py`, `anonymize_memos.py`, `reconcile_values.py`, `reviscope_track.py`, `lock_plan.py`, `claim_rules.py`, `verdict_engine.py`, `verify_render.py`, `audit_prose.py`, `review_text.py`, `cold_replay.py`, `log_event.py`, `update_tasks.py`).
- [templates/](templates/) — R and Python Quarto manuscript/supplement starters, dynamic helpers, pinned report environments (`render_env/`, `render_env_py/`), `Makefile`, `replay.json`, `codecheck.yml`, and `SIGNOFF.md`.
- [tests/](tests/) — End-to-end and unit test suite (`tests/test_v1_workflow.py`).
- [docs/PIPELINE_HISTORY.md](docs/PIPELINE_HISTORY.md) — Development history and lessons from earlier trials.
- [examples/cross-disciplinary-trial/](examples/cross-disciplinary-trial/) — Five cross-disciplinary `v1.2` example reproductions (`schenk-2024-ss`, `wald-2024-ps`, `kiss-2024-sr`, `pennington-2020-add`, `miranda-2019-pnas`) with rendered bundles, audit trails, machine-readable metrics, and a token/cost/runtime/methods report.
- [examples/pipeline-development/ballinger-2020-jpsp/](examples/pipeline-development/ballinger-2020-jpsp/) — Post-release multi-reviewer audit, synthesis, and controlled blind A/B editorial-workflow experiment on Ballinger & Crocker (2020/2021) that drove the December 2026 style-guide and Step 6 refinements.
- `studies/` — Active current-version study deposits (currently `studies/bianchi-2023-ej/`).

## Quick Start: Running a Study

### Prerequisites

- `uv`, Python 3.13 (pinned in `.python-version`), Git, GNU Make, OpenSSL, Quarto (with Typst), Poppler (`pdftotext`, `pdftoppm`, `pdfunite`), and R 4.6.1 (for R studies).
- Configured T3 Code providers for the model bindings in `state/pipeline.json` (Antigravity, Codex, Claude) and ReviScope (`REVISCOPE_BIN`) with signed-in Codex/Claude CLIs.

### Initialize and launch

From the repository root:

```bash
uv sync --locked
uv run --locked python scripts/init_study.py <slug> \
  --pdf /path/to/paper.pdf \
  --repo <materials-url> \
  --lang r \
  --profile social_psychology   # or quantitative_social_science | education
  # Optional: --original-lang stata   (for cross-language translation)
  # Optional: --supplement s1.pdf --preregistration prereg.pdf
  # Optional: --blind-to-prior        (withholds prior critiques until after lock)

cd studies/<slug>
make restore-report
git add . && git commit -m "Start <slug>"
uv run --project ../.. --locked python ../../scripts/preflight.py --study .
```

Then give a coordinator (`gemini-4-neon`, `thought_level: xhigh`) the Coordinator brief from [BRIEFS.md](BRIEFS.md) with the study slug, paper PDF, and materials URL. To resume after any interruption, inspect `TASKS.md`, `state/pipeline.json`, and the latest commit.

## Running Tests

Core unit and workflow tests:

```bash
uv sync --locked
uv run --locked python -m unittest discover -s tests -v
```

To also run the full R and Python Quarto-rendering integration tests:

```bash
Rscript --vanilla templates/render_env/restore.R templates/render_env
uv sync --project templates/render_env_py --locked
R_LIBS="$PWD/templates/render_env/library" uv run --locked python -m unittest discover -s tests -v
```

## Limits and Governance

- **Scoped read contract:** Blinding packets (`scripts/build_packet.py`) enforce file-level isolation and audit recorded tool activity on a shared host rather than providing OS-level container sandboxing; manuscripts state this boundary explicitly.
- **Human responsibility:** AI agents author and audit the bundle, but never tick sign-off boxes, contact original authors, deposit bundles, or submit to journals. Every release ends at `SIGNOFF.md` for human verification and accountability.
