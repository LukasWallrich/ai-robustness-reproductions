# How This Pipeline Was Created

This pipeline (`v1.0`) was developed iteratively between 1 and 9 December 2026 through multi-model co-design, adversarial prompt audits, and five end-to-end empirical stress tests across psychology and economics papers. Every major architectural change was driven by a concrete failure or weakness observed during a real run rather than abstract specification.

## 1. Initial Co-Design and the Anti-Bureaucracy Pivot (1 December 2026)

Work began as an experiment in how far an ensemble of frontier models—coordinated via T3 Code delegation and a structured stage board—could go from a published paper to a submission-ready robustness reproduction for [*Replication Research*](https://www.replicationresearch.org).

Three models (**GPT-6.2 Astra**, **Claude Opus 5.5**, and **Gemini 4 Neon**) independently wrote full architectural proposals. All three converged on five core principles that still anchor the pipeline:

1. **Temporal blinding before execution:** lock the robustness plan before seeing reproduction or clean-room recode outputs.
2. **Two-tier separation:** pre-registered Tier 1 checks evaluate substantive robustness; bugs and anomalies found after unsealing stay in clearly labelled Tier 2 diagnostics and never rewrite Tier 1 verdicts.
3. **Separate verdict axes:** distinguish computational reproducibility, methodological standing of contested choices, and substantive robustness of each focal claim.
4. **Zero hand-typed numbers:** all printed original statistics and computed results flow dynamically from machine-readable YAML/JSON into Quarto renders.
5. **Explicit human sign-off boundary:** external actions (preprint DOIs, authorship/COI declarations, author contact, deposit, submission) stay isolated in `SIGNOFF.md`.

The first synthesis over-reached: 12 stages, 10 CLI harnesses (including null-outcome surrogate generators, canary injection, and 25-field YAML cards), ~170 KB of prompt templates, and heavyweight models assigned to mechanical tasks like file downloads and `renv` pinning. Following human pushback against prompt bloat and model misallocation, the design pivoted to a compact, model-tiered architecture reviewed independently by **Claude Fable 5.2** and **GPT-6.2 Astra**. Their reviews kept the lean brief style while restoring physical data sealing (`scripts/blind_seal.py`), deterministic numeric concordance (`scripts/verdict_engine.py`), strict role separation across vendors, and script-verified verbatim reviewer quotations.

## 2. Empirical Shakedowns on Majeed et al. (1–2 December 2026)

Two prototype trials (`v2.0/v2.1` and `v2.2`) ran end-to-end on Majeed et al. (2021, *Psychomusicology*, a multilevel cross-over trial using R, `brms`/CmdStan, and `mlma`). The runs uncovered genuine substantive and software findings (including a package-version scrambling bug in `mlma 6.1-1`, flat-prior Bayes factor inflation, and late-block habituation), while exposing operational weaknesses:

- **Cross-host replay drift:** moving between macOS and Linux changed CmdStan/OpenBLAS execution behavior; standardizing execution and Step 7 cold audits on one Linux host (`OpenClaw`) stabilized deterministic and toleranced replay.
- **Post-hoc multi-model critique:** three independent reviewers audited the completed `v2.2` manuscript and pipeline—**Astra** (methods and statistical claims), **Fable 5.2** (journal-reader and editorial judgement), and **Neon** running **ReviScope** (`LukasWallrich/reviscope`) against the rendered PDF. Their findings drove concrete rules:
  - Never treat a margin estimated from the same sample as a fixed equivalence bound without joint uncertainty.
  - Add an explicit unavailable/unassessable target classification so missing external recruitment counts do not label an otherwise exact reproduction "Not reproducible".
  - Ban workflow wall-clock limits as scientific interpretation rules—an interruption is resumed or leaves the study incomplete, never triggering a statistical fallback.
  - Require editorial reviewers to replace overclaims with the strongest supported sentence rather than stripping claims down into under-claiming.

## 3. Three-Vendor Full Prompt Audit and v1.0 Freeze (3 December 2026)

Before freezing `v1.0`, **GPT-6.2 Sol**, **Gemini 4 Neon**, and **Claude Opus 5.5** each independently audited the coordinator brief, all stage prompts, all rubrics, starter templates, and scripts against a clean checkout. They identified mismatches between v1 starter templates and v2 scripts, honour-system blinding holes, free-text target-ID collisions during dual value extraction, and model-assigned (rather than recomputed) verdicts.

Integrating those audits with six explicit human design decisions produced **pipeline v1.0**:

1. **Pre-lock package pinning:** packages added by the plan are pinned and cold-restored before the Tier 1 lock.
2. **Parallel intake with shared value-free targets:** Step 1A (acquisition, environment, code screening, univariate schema) and Step 1B (focal claims, value-free `targets.yaml`, Extract B) start in parallel alongside ReviScope; Extract A runs against 1B's target IDs so independent dual transcriptions reconcile cleanly (`scripts/reconcile_values.py`).
3. **R and Python report parity:** matching Quarto/knitr (`env/render/`) and Quarto/Jupyter (`env/render_py/`) report libraries and helpers.
4. **Executable locked verdict rules:** Markdown plans pair with a validated `protocol/checks.json` handoff (`scripts/claim_rules.py`); `scripts/verdict_engine.py` deterministically recomputes check and claim labels from saved estimates.
5. **Scoped packets and activity audits:** `scripts/build_packet.py` builds isolated outside-repo packets for blinded roles (`1B`, `2A`, `2B`, `2C`, `3B`), paired with Step 3B deny-list and recorded-activity verification.
6. **Integrated paper-only external review:** `scripts/reviscope_track.py` launches ReviScope on the published paper in parallel with Steps 1–2A, feeding verified, filtered external candidates (`X-01`..`X-10`) into the cull only after the three-memo shortlist is fixed.

## 4. Iterative Hardening Across Three v1.0 Trials (3–8 December 2026)

Running v1.0 end-to-end on three progressively different social-science studies drove targeted hardening commits:

- **Trial 1 (`majeed-2021-v1`, 3–5 Dec):** Exposed MCMC scheduling bottlenecks and stringified floats inside generated JSON breaking cold replay. Added pre-fit timed pilots on synthetic data (`PERFORMANCE.md`), strict numeric JSON checks and compare-only `recompare` eligibility in `scripts/cold_replay.py`, the Step 2 three-level threat scan (`Data processing`, `Analytical good practice`, `Alignment of test and theory`), and optional `secondary_claims` (`SC1`, …) diagnostics.
- **Trial 2 (`wallrich-2021-study1`, 5–7 Dec) & Trial 3 (`ko-2026-culture-add`, 6–8 Dec):** Surfaced Step 1 numeric-string edge cases, system R library leakage (`R_LIBS_SITE=NULL` enforced in `verify_render.py` and `Makefile`), and editorial tension between factual auditing and prose readability. This drove:
  - Splitting Step 6 into **sequential accuracy (`6A`→`6B`)**, **editorial & parsimony (`6C`→`6D`)**, and a **final regression gate (`6E`)**.
  - Merged `manuscript_with_supplement.pdf` review bundles, APA 7 exhibit formatting, explicit AI authorship + combined CRediT/model-role tables, and a verified software-bug workaround rule.
  - A deliberate **de-overfitting pass** removing study-specific examples from rubrics and briefs so rules stay general across psychology, education, and quantitative social science.
- **Trial 4 (`wallrich-2021-casp`, 8 Dec):** Validated isolated worktree execution with restricted local inputs and prompted two major pipeline generalizations:
  - **Tool-call-log blinding audit & prior-knowledge mode:** an independent LLM auditor reads every recorded ReviScope tool call (queries, URLs, output previews) and routes clean `outcome_blind` / `prior_informed` candidates to `external_candidates.md` (`X-`) while quarantining `data_aware` / `ambiguous` items to post-lock `postlock_external_candidates.md` (`PX-`). Step 1 compiles `intake/prior_knowledge.md` in default scientific mode, with `--blind-to-prior` withholding prior critiques mechanically for benchmark runs.
  - **Cross-language translation & partial reproduction:** `--original-lang` supports faithful line-by-line translation of unavailable software (e.g., Stata `.do`, SAS, SPSS, MATLAB) into R or Python alongside the blind clean-room recode; `restricted_data` target codes and claim-level `availability` (`open` / `partial` / `restricted`) handle exempted administrative microdata cleanly.

## 5. Cross-Language Stress Test and Public Release Cleanup (8–9 December 2026)

Trial 5 (`bianchi-2023-ej`, Bianchi, Giorcelli, & Martino, 2023, *The Economic Journal*) exercised the full v1.0 stack on a 1.27 GB Zenodo replication package in Stata with exempted confidential INPS microdata. It completed every stage (`S1`–`S7`) in one attempt and passed Step 7 cold clean-room replay (`25` outputs, `40,717` numeric values, `0` failures).

Following a final anti-overfitting design review by **Fable 5.2** (which cut paper-specific forensic heuristics and blinding-risky wave-level profiling), two clean general rules were added before public release:

- **Raw data stay gitignored everywhere:** `data/raw/` and `original/` are never force-added regardless of licence; `README.md` documents literal retrieval and `intake/inventory.json` SHA-256 verification, and `cold_replay.py manifest` refuses releases that track raw inputs.
- **Minimal, non-forensic data-plausibility hygiene:** Step 1A lists unconditional rule-violating values (e.g., out-of-scale responses, non-integer counts, duplicated keys); Step 4A opens tickets on data anomalies solely to test whether focal estimates survive excluding or correcting affected records, never speculating on how an anomaly arose.
