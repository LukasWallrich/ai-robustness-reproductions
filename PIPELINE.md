# Multi-model robustness reproduction pipeline (*Replication Research*)

**Version 1.0** — the first reviewed release. Studies created with it carry `"pipeline": "1.0"` in `state/pipeline.json`.

**Scope:** published quantitative studies in the social and behavioural sciences with open or partially open data and readable code. R and Python releases execute natively; releases in unavailable languages (e.g., Stata, SAS, SPSS, MATLAB) are faithfully translated line-by-line into a pinned R or Python runtime (`init_study.py --original-lang <lang> --lang r|python`). Partial releases with restricted/exempted datasets remain in scope whenever at least one focal empirical claim is computable from the open data, with restricted claims tracked transparently as `Untested` and restricted targets marked `restricted_data`.

**Output:** a robustness reproduction bundle for *Replication Research* ($R^2$), ready for review: manuscript (HTML, PDF, DOCX), supplement (HTML, PDF), a combined review PDF (`manuscript_with_supplement.pdf`), pinned environments, results, provenance, a passed cold audit, and `SIGNOFF.md` with the actions only people can take.

## 1. Principles

1. **Seven steps, one coordinator.** Neon (xhigh) is the sole coordinator on OpenClaw. Prompts in [BRIEFS.md](BRIEFS.md) drive the work, with ReviScope as an integrated tool; standards are in [rubrics/](rubrics/). Step 5 plans a one-page Selection & Exclusion Blueprint (`5A` Neon → `5B` Fable trim & gate) before drafting (`5C` Neon) so the main text stays a crisp 3,000–3,800-word journal article and the exhaustive audit record lives in Supplement Sections A–F. Step 6 runs an independent accuracy & spine audit with recalibrated `HARD` severity and `CUT` nominations (`6A` Astra) → accuracy revision & capped ≤ 8-item Claims Ledger (`6B` Neon) → two-phase direct subtractive editorial polish (`6C` Fable) → fast diff-scoped accuracy & Claims-Ledger gate (`6D` Astra) → non-editorial release packaging (`6E` Neon). Papers are AI-authored by the agent team with model-specific CRediT attribution.
2. **Plan before data.** Raw data are sealed at the end of Step 1 and unsealed only after the plan is committed and tagged. Planning agents see the published article, screened code and a univariate schema. In default scientific mode, published critiques and reanalyses of the paper are compiled in `intake/prior_knowledge.md` during Step 1 and any check they inform is tagged `blinding: "prior_informed"` (a `prior_informed` correction may be core with explicit disclosure; a `prior_informed` equally defensible check stays `separate`). Benchmark runs pass `init_study.py --blind-to-prior` to withhold prior critiques mechanically until after the lock.
3. **Independent views.** Three ideators from three vendors, a paper-only reviewer they never see, a separate cull, a separate audit, a recode blind to the original code, a separate analysis audit and a cross-vendor review. No model culls its own proposals or audits its own code or prose.
4. **Locked rules decide labels.** Executable rules are recomputed from saved estimates by `scripts/claim_rules.py`. A rule that cannot be executed is marked as a judgement in the plan and in every report. Retrospective findings never rewrite a label.
5. **A label says what was tested.** Untested, one threat withstood, and unresolved necessary tests are stated. An interval including zero is not absence, and a margin taken from the same sample is descriptive.
6. **Evidence, not time.** There are no runtime caps. An interruption never triggers a statistical fallback: work is resumed or rerun with the same specification, and if it cannot run the study is incomplete (`review/BLOCKER.md`, `not_submission_ready`).
7. **Science first in prose.** The abstract is for a reader who opens nothing else. Numbers and statuses come from saved outputs.

## 2. Roles

| Role | Model (`delegate_task`) | Steps |
|---|---|---|
| Coordinator | `antigravity` / `gemini-4-neon`, `thought_level: xhigh` | dispatch, gates, commits, tags, log, transcription conflicts |
| Neon delegates | `gemini-4-neon`, `high`, fresh each time | 2A design, 2C, 3B, 4B, 5A, 5C, 6B, 6E |
| Sol | `codex` / `gpt-6.2-sol`, `medium` | 1A, 3A, 7 |
| Astra | `codex` / `gpt-6.3-astra`, `high` | 2A data, 4A, 6A, 6D |
| Opus | `claudeAgent` / `claude-opus-5-5`, `high` | 1B, 2A inference, reading of a contested label |
| Fable | `claudeAgent` / `claude-fable-5-2`, `high` | 2B, 5B, 6C |
| ReviScope | `gpt-6.2-sol`, `high`; verified by `claude-opus-5-5`, `high`; subscription CLIs | external candidates, Steps 1–2 (section 7) |

`scripts/init_study.py` writes these bindings to `state/pipeline.json`. A model is changed only with human approval, recorded there before dispatch. Neon coordinates, audits and writes, always through separate delegates; the cross-vendor checks on that are 3A against 3B, the executable rules, 5B against 5A, 6A against 5C, 6D against 6C, and 7.

## 3. Steps

| Step | Work | Gate |
|---|---|---|
| **1 Intake** | In parallel: 1A Sol (acquisition, open-vs-restricted scope boundary, pinned runtime including translation packages when needed, screened code, schema, and `intake/prior_knowledge.md` unless `--blind-to-prior`), 1B Opus (all focal claims, value-free targets, Extract B, from the paper alone) and ReviScope. Then a short 1A dispatch for Extract A against the targets. | Extracts reconcile; schema has no outcome by predictor; cold restore works; `data/raw/` sealed |
| **2 Plan** | 2A three blinded memos → anonymised → 2B Fable: shortlist → ReviScope tool-call-log blinding audit & split collect (`X-` pre-lock vs `PX-` post-lock) → 2B: plan, handoff (marking claim `availability`: `open`, `partial`, or `restricted`) → 2C Neon: standing and executability audit → repairs by a fresh 2B, recheck by 2C | 2A/2B/2C web-search activity audited; `LOCK: PASS`; receipt committed; tag `<slug>-tier1-lock` (and GitHub release registration where remote exists); unsealed |
| **3 Reproduce** | 3A Sol: original code (unmodified native execution when available, or faithful line-by-line translation into `analysis/01_anchor/` when `translated: true`; restricted targets exported as `restricted_data`; writes `intake/prior_knowledge.md` if deferred under `--blind-to-prior`). In parallel 3B Neon: clean-room recode from Methods and open data, without the original code. | One row per target in both files, none pending; 3B activity checked against its deny list |
| **4 Analyse** | 4A Astra: concordance, all Tier 1 checks, 0–4 Tier 2 tickets (triaging any post-lock `PX-` candidates), figures → 4B Neon: audit, judgements, computed verdicts. Defects go to a fresh 4A, then back to 4B. | `check-results` passes; `AUDIT: PASS`; `verdicts --check` passes |
| **5 Write** | 5A Neon: 1-page Selection & Exclusion Blueprint (`review/editorial/blueprint.md`) → 5B Fable: blueprint trim & gate (`blueprint_gate.md`) → 5C Neon: manuscript (3,000–3,800 words, exception-only main text), supplement A–F, headline figure, verified references | `BLUEPRINT: PASS`; all outputs render (including `manuscript_with_supplement.pdf`); no hard prose failure |
| **6 Review** | Sequential: 6A Astra (accuracy & spine audit with recalibrated `HARD` severity and `CUT` nominations) → quotes verified → 6B Neon (canonical-location accuracy revision, record-precision routed to Supplement, capped ≤ 8-item Claims Ledger) → 6C Fable (two-phase direct subtractive editorial polish to journal budget, preserving bindings & Claims Ledger) → 6D Astra (fast diff-scoped accuracy & Claims-Ledger gate on `6B → 6C`; max 1 micro-fix if needed) → 6E Neon (non-editorial release packaging) | Every HARD finding from 6A answered; Claims Ledger intact across package; `GATE: PASS` in 6D; all outputs (including `manuscript_with_supplement.pdf`); manifest; tag `<slug>-release` |
| **7 Cold audit** | Sol in a fresh worktree: integrity → restore → documents → full recomputation (or compare-only re-audit on packaging-only fixes) | `COLD AUDIT: PASS` |

`TASKS.md` shows `S1`–`S7`. `update_tasks.py` refuses to complete a stage before earlier ones, without a receipt, or while `review/BLOCKER.md` exists.

**Repair ownership.** Plan: fresh 2B, then 2C. Analysis, results and figures: fresh 4A, then 4B. Prose and helpers: 6B (accuracy/helper fixes) or 6C (direct editorial polish). Release packaging and replay hygiene: 6E. Intake and environment: 1A or 1B. The coordinator repairs only dispatch, tooling and git state, and logs it.

## 4. What each delegate receives

[scripts/packets.json](scripts/packets.json) lists inputs and write paths for every role. 1B, 2A, 2B, 2C and 3B are **packet roles**: `build_packet.py` copies exactly their inputs to `~/.cache/ai-repro-packets/<slug>/<label>/` (`R2_PACKET_ROOT`), and `collect` checks that inputs are unchanged and brings back only declared outputs. They are dispatched in a worktree, which holds no untracked study files. The other roles work in the study checkout with the same kind of list; Step 7 uses a worktree. Receipts with digests are in `provenance/packets/`.

This is a scoped read contract on a shared host, not a security boundary: a delegate's account could open other paths, and the repository history is readable. Reports describe it in those words. Outputs of an earlier study of the same paper must be out of the checkout before Step 1; preflight checks this.

3B adds a deny list to its prompt, lists every file it opened, and the coordinator compares that with its recorded T3 activity before collecting it. Symmetrically, before collecting any Step 2 packet (`2A`, `2B`, `2C`), the coordinator inspects its recorded T3 activity (`t3_thread_read`, `view: "activity"`) for web searches or fetches reaching the target paper's data, code or saved results (or prior critiques when `blind_to_prior` is true) and logs the audit in `provenance/log.jsonl`. `build_packet.py` mechanically strips `intake/prior_knowledge.md` from `2A`, `2B` and `2C` packets when `blind_to_prior` is true, and unconditionally forbids `postlock_external_candidates.md` and `blinding_audit*` from every packet.

The recode (3B) is blind to the original code and its outputs, not to the results printed in the paper. Anonymised memos lose names, vendors and lens titles; style can still hint at an author. The mapping and raw memos stay in `~/.cache/ai-repro-keys/` until the lock.

## 5. Data, environments and the lock

- **Data.** The unedited release is in `data/raw/upstream/` and working copies are in `data/raw/`; sealing covers both, and 1A leaves no other plaintext. After unsealing, the release is copied to `original/`. `data/raw/`, `original/` and `intake/paper.pdf` are ignored by Git and never force-added, whatever the licence: `README.md` gives the retrieval steps, `intake/inventory.json` the SHA-256 digests they are checked against, and `cold_replay.py manifest` refuses a release that tracks them.
- **Two runtimes & code translation.** The analysis runtime is pinned in R (`env/renv.lock`) or Python (`env/pyproject.toml` with `env/uv.lock`). When the original release uses software unavailable on this host (such as Stata `.do`, SAS, SPSS, or MATLAB), `init_study.py --original-lang <orig> --lang r|python` sets `translated: true` in `state/pipeline.json`: Step 1A pins the target R/Python translation runtime (data readers and econometric/statistical equivalents), Step 3A translates `original/` faithfully line-by-line into `analysis/01_anchor/` (`anchor_mode: "translated"`), and Step 3B remains a blind clean-room recode from Methods and open data. The report runtime is pinned in `env/render/` and restored by `make restore-report`: R and knitr for `--lang r`, Python and Jupyter for `--lang python`. The two sets of starters and helpers give the same tables and text, and only read saved JSON and YAML.
- **Partial reproduction.** When a paper's release omits restricted or exempted datasets (such as confidential administrative microdata), Step 1A documents the open-vs-restricted boundary in `intake/rights.md` and `dossier/schema_summary.md`, Step 1B still captures all focal claims and targets, restricted targets are exported with `value: null, cause_code: "restricted_data"`, restricted claims are marked `availability: "restricted"` (`Untested`, no core checks), and partially covered claims are marked `availability: "partial"` (requiring `unresolved_threats`, or split into open vs. restricted sub-claims before the lock). Reports state the partial scope prominently.
- **Tools** run with `uv run --locked` from the root `uv.lock` (Python 3.13, PyYAML 6.0.3).
- **Registration (Lock).** `lock_plan.py receipt` validates the handoff, the audit's `LOCK: PASS`, a clean reconciliation and the sealed data, and records digests of the plan, handoff, claims, targets, values, schema, memos, audit, rule files and (when present at lock time) `intake/prior_knowledge.md` and `protocol/postlock_external_candidates.md`. After the commit, `lock_plan.py tag` creates an annotated tag, which is never moved, and `lock_plan.py release` pushes the tag and publishes a timestamped GitHub release attaching the registered plan files (when a GitHub remote is configured). `blind_seal.py unseal` and `verdict_engine.py` verify the tag. Later changes to rules or verified pure software-bug workarounds are dated in `protocol/amendments.md`, and reports say that they exist.

## 6. Tools

| Script | Use |
|---|---|
| `init_study.py`, `preflight.py` | create a study; check this host by running what the study needs |
| `reviscope_track.py` | run, audit and filter the paper-only reviewer |
| `build_packet.py`, `anonymize_memos.py` | role inputs and outputs; memo anonymisation and reveal |
| `reconcile_values.py` | compare transcriptions against the target list; validate targets |
| `blind_seal.py`, `lock_plan.py` | seal and unseal; receipt, tag, verify |
| `claim_rules.py`, `verdict_engine.py` | validate the handoff; concordance, result checks and verdicts |
| `verify_render.py`, `audit_prose.py`, `review_text.py` | renders, prose checks, review snapshots and quotation checks |
| `cold_replay.py` | manifest, replay snapshot and comparison by statistical role |
| `log_event.py`, `update_tasks.py` | provenance log and stage board |

Numeric tolerances and label rules are in [rubrics/verdict_calibration.md](rubrics/verdict_calibration.md); file formats in [rubrics/result_contract.md](rubrics/result_contract.md). In the replay, strings, labels, counts and file sets match exactly; closed-form numbers within `max(1e-10, 1e-8 × max(|a|,|b|))`; iterative and stochastic leaves only as `replay.json` declares with a reason; PNG figures by pixel; documents by text.

## 7. External candidates (ReviScope)

ReviScope runs online in every study, before the lock, on the published paper and, where they exist, its published supplement and preregistration. `reviscope_track.py start --title "<exact title>"` copies those files outside the repository and starts the review in Step 1 (`--block` is optional); the ideators never see it. After `protocol/shortlist.md` is fixed from the three memos, the coordinator runs `reviscope_track.py export-audit --study .` to dump all eligible findings and full recorded stage `tool_calls` outside the repository, audits those tool-call logs (via an independent LLM auditor reading the tool calls, not merely cited sources), and runs `reviscope_track.py collect --study . --blinding-audit <audit.json>`.

- **What passes.** Published critical or major findings on design, measurement, statistical inference, consistency, interpretation, the overall argument or blind spots that ReviScope's verifier supported, with a located quotation. General external literature and methodological references are permitted so external knowledge can surface high-value checks. Model names and verification tags are removed.
- **Tool-call-log blinding audit and split routing.** Its models have no shell access to the home directory, so no local access to data, code or earlier results, while remaining free to search online. The blinding auditor reads the full recorded `tool_calls` (queries, opened URLs, commands, output previews) of every generating, verifying and shared stage and classifies each eligible finding as `outcome_blind`, `prior_informed` (informed by published critiques or commentaries, not raw data/code), `data_aware` (stage inspected the study's released data, code, outputs or unscreened supplement), or `ambiguous` (cannot rule out data/code exposure, or a shared upstream stage was contaminated). `collect --blinding-audit` routes up to ten `outcome_blind` and (in default mode) `prior_informed` findings to `protocol/external_candidates.md` (`X-01`..`X-10`) for Step 2B under the normal screens with no vote and no protection, and routes up to ten `data_aware`, `ambiguous`, and (under `--blind-to-prior`) `prior_informed` findings to `protocol/postlock_external_candidates.md` (`PX-01`..`PX-10`). `postlock_external_candidates.md` is forbidden from Step 2 packets, frozen at the lock, and handed to Step 4A after unsealing strictly as data-aware Tier 2 diagnostic candidates (never promoted to Tier 1). Calling `collect` without `--blinding-audit` falls back to ReviScope's URL/query audit and likewise routes URL-flagged eligible findings to `protocol/postlock_external_candidates.md`. Reports describe this as instruction plus tool-call-log audit.
- **Accounts and uploads.** Reviewer and verifier run through subscription logins; metered API keys are removed from the environment. `--no-metacheck` keeps the paper off the metacheck conversion server.
- **Failure.** A partial or failed run is resumed once. After that the partial findings, or a statement that there are none with the reason, go forward and are reported. An unavailable command or login stops preflight, like any unavailable model.

`provenance/reviscope.json` holds the command, inputs, audit, pre-lock (`X-`) and post-lock (`PX-`) candidate maps, and the reason for every exclusion; the full run stays in the packet directory. The profile (`quantitative_social_science`, `social_psychology` or `education`) is set at `init_study.py --profile`.

## 8. Earlier formats and design history

This repository contains the current **v1.0** pipeline (`"pipeline": "1.0"` in `state/pipeline.json`). Earlier prototypes (the 13-stage YAML-card prototype, lightweight v2.0–v2.2 drafts, and superseded study runs) are archived locally outside the public repository. See [docs/PIPELINE_HISTORY.md](docs/PIPELINE_HISTORY.md) for how the pipeline was designed, stress-tested, and refined.

## 9. Judging a run

At handoff the coordinator reports four outcomes separately, using existing evidence and no further review: **technical reproducibility** (cold audit), **scientific interpretation** (6A/6D traced each consequential claim; scope, semantic integrity and retrospective status are right), **reader value** (the Style D abstract alone gives comparison, update and uncertainty cleanly) and **autonomy** (manual interventions and their causes).
