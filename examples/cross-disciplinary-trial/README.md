# Cross-Disciplinary v1.2 Robustness Reproduction Trial (5 Studies)

This folder archives the rendered reports, audit trails, and operational/economic evaluation of **five sequential end-to-end robustness reproductions** run between **14 and 16 December 2026** on the `v1.2` writing workflow and `methods_recode` extension (`main` commit `60af0da`, contract `"1.0"`).

The five articles were selected across five distinct empirical disciplines — **Social Sciences**, **Organizational Behavior**, **Cognitive Psychology**, **Neuroscience**, and **Computational Modelling (Cancer Genomics)** — spanning both open-code packages (2 studies) and open-data-without-code releases requiring dual independent clean-room Methods reconstructions (`--original-lang none`, 3 studies).

**All five studies completed Steps 1–7 and passed independent cold clean-room replay (`COLD AUDIT: PASS`)**, verifying **76,553 numeric values across 127 regenerated outputs with zero comparison failures**, and reaching `ready_for_human_signoff` in `SIGNOFF.md`.

> **Rights and repository layout:** No raw third-party datasets, copyrighted article PDFs, or proprietary original scripts are stored in this folder or on Git. Each subfolder below holds the complete reader-facing reproduction bundle (combined & standalone PDFs, DOCX, study `README.md`, `SIGNOFF.md`, locked `tier1_plan.md`, `verdicts.json`, Step 7 `final_audit.md`, `pipeline.json`, and the full Step 5–6 editorial trail). Each study's full computational deposit (`analysis/`, `env/`, `results/`, `intake/inventory.json`, `MANIFEST.sha256`, and `Makefile`) is published on its corresponding `study/<slug>` branch and annotated release tag linked below.

---

## 1. Portfolio Overview

| # | Field | Original Article | Mode | Cold Audit | Focal Claim Verdicts | Rendered Bundle | Full Computational Deposit |
|---|---|---|---|---|---|---|---|
| 1 | **Social Sciences** | Schenk, Müller, & Keiser (2024, *Sociological Science*, [`10.15195/v11.a36`](https://doi.org/10.15195/v11.a36)) | Native R (author permission; CC-BY-NC-4.0) | **PASS** (attempt 1; 23 files, 6,659 numbers, 0 failures) | `C1`: Qualified · `C2`: Qualified · `C3`: Untested · `C4`: Untested | [PDF (40 pp.)](schenk-2024-ss/manuscript_with_supplement.pdf) · [folder](schenk-2024-ss/) | [`study/schenk-2024-ss`](https://github.com/LukasWallrich/ai-robustness-reproductions/tree/study/schenk-2024-ss/studies/schenk-2024-ss) · [`schenk-2024-ss-release`](https://github.com/LukasWallrich/ai-robustness-reproductions/tree/schenk-2024-ss-release/studies/schenk-2024-ss) |
| 2 | **Organizational Behavior** | Wald, Abraham, Pike, & Galinsky (2024, *Psychological Science*, [`10.1177/09567976241266778`](https://doi.org/10.1177/09567976241266778)) | Native R (+ verified R port of auxiliary Fig. 3 Stata `.do`) | **PASS** (attempt 2; 27 files, 12,242 numbers, 0 failures) | `C1`: Qualified · `C2`: Qualified · `C3`: Qualified | [PDF (66 pp.)](wald-2024-ps/manuscript_with_supplement.pdf) · [folder](wald-2024-ps/) | [`study/wald-2024-ps`](https://github.com/LukasWallrich/ai-robustness-reproductions/tree/study/wald-2024-ps/studies/wald-2024-ps) · [`wald-2024-ps-release-2`](https://github.com/LukasWallrich/ai-robustness-reproductions/tree/wald-2024-ps-release-2/studies/wald-2024-ps) |
| 3 | **Cognitive Psychology** | Kiss & Linnell (2024, *Scientific Reports*, [`10.1038/s41598-024-60218-z`](https://doi.org/10.1038/s41598-024-60218-z)) | `methods_recode` (PDF + OSF data; no code) | **PASS** (attempt 1; 25 files, 17,545 numbers, 0 failures) | `C1`–`C4`: Indeterminate | [PDF (60 pp.)](kiss-2024-sr/manuscript_with_supplement.pdf) · [folder](kiss-2024-sr/) | [`study/kiss-2024-sr`](https://github.com/LukasWallrich/ai-robustness-reproductions/tree/study/kiss-2024-sr/studies/kiss-2024-sr) · [`kiss-2024-sr-release`](https://github.com/LukasWallrich/ai-robustness-reproductions/tree/kiss-2024-sr-release/studies/kiss-2024-sr) |
| 4 | **Neuroscience** | Pennington et al. (2020, *Addiction*, [`10.1111/add.14997`](https://doi.org/10.1111/add.14997)) | `methods_recode` (OSF AM + VoR verified + OSF data; no code) | **PASS** (attempt 3; 26 files, 3,273 numbers, 0 failures) | `C1`: Qualified · `C2`: Qualified · `C3-A`: Fragile (`partial`) · `C3-B`: Qualified | [PDF (40 pp.)](pennington-2020-add/manuscript_with_supplement.pdf) · [folder](pennington-2020-add/) | [`study/pennington-2020-add`](https://github.com/LukasWallrich/ai-robustness-reproductions/tree/study/pennington-2020-add/studies/pennington-2020-add) · [`pennington-2020-add-release-3`](https://github.com/LukasWallrich/ai-robustness-reproductions/tree/pennington-2020-add-release-3/studies/pennington-2020-add) |
| 5 | **Computational Modelling** | Miranda et al. (2019, *PNAS*, [`10.1073/pnas.1818210116`](https://doi.org/10.1073/pnas.1818210116)) | `methods_recode` (PDF + BioStudies SI + TCGA/GEO/CCLE; no code) | **PASS** (attempt 1; 26 files, 36,834 numbers, 0 failures) | `C1`: Untested (`partial`) · `C2`: Qualified · `C3`: Qualified · `C4`: Qualified (`partial`) | [PDF (57 pp.)](miranda-2019-pnas/manuscript_with_supplement.pdf) · [folder](miranda-2019-pnas/) | [`study/miranda-2019-pnas`](https://github.com/LukasWallrich/ai-robustness-reproductions/tree/study/miranda-2019-pnas/studies/miranda-2019-pnas) · [`miranda-2019-pnas-release`](https://github.com/LukasWallrich/ai-robustness-reproductions/tree/miranda-2019-pnas-release/studies/miranda-2019-pnas) |

Machine-readable tables for all metrics below are saved in [`metrics.json`](metrics.json) and [`metrics.csv`](metrics.csv).

---

## 2. Token Usage and API-Equivalent Pricing

### Accounting Scope and Verification

Token counts were extracted directly from the raw native provider logs for every thread in each study's T3 orchestration tree (root coordinator plus all delegated subagents, including retries, micro-fixes, and ReviScope blinding-audit delegates): **159 of 159 native sessions matched on disk (`0` missing sessions, `0` unpriced calls)**. Raw parsers were cross-validated against T3 Code's local usage caches with **100% single-token agreement across all three providers** (`50/50` Antigravity conversation databases, `38/38` Claude Code JSONL sessions, and `3/3` unarchived Codex JSONL sessions).

- **Subscription vs. API-equivalent pricing:** All runs executed through provider subscriptions (Google Antigravity, OpenAI Codex, Anthropic Claude). Dollar figures below are **API-equivalent costs** computed per request against T3 Code's LiteLLM rate card (`usage-model-rates.json`, fetched 16 December 2026), applying exact cache-read rates, 1-hour Anthropic cache-creation rates (`ephemeral_1h_input_tokens`), and OpenAI `>272k` long-context tier multipliers where triggered.
- **Excluded subprocess compute (ReviScope):** The external paper-only reviewer (**ReviScope `0.5.0a1`**) invokes `codex exec --ephemeral` (`gpt-6.2-sol`, `high`) and `claude -p --no-session-persistence` (`claude-opus-5-5`, `high`), so its internal LLM calls do not persist token logs on disk. Its stage counts, tool-call volumes (`760–1,758` tool calls per study), and compute times are reported separately in Section 3. The T3-orchestrated ReviScope blinding-audit delegate *is* included in the metered totals below.
- **Minor boundary note:** On `wald-2024-ps`, one trivial post-completion user turn (`"give me a link to the PDF"`, 13 s, 2h 41m after S7 finished) is excluded from runtime metrics; its single coordinator response sits inside the coordinator database (`<$0.10`).

### Per-Study Token Usage and API-Equivalent Cost

| Study | Sessions | API Calls | Uncached Input | Cache Read | Cache Write (1h) | Output (Reasoning) | Total Tokens | Cache Share of Input | API-Equiv. Cost | Cache Savings | Uncached List Equiv. |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `schenk-2024-ss` | 28 | 948 | 4.42M | 139.91M | 1.33M | 1.25M (0.58M) | **146.91M** | 96.0% | **$87.99** | $539.66 (86.0%) | $627.65 |
| `wald-2024-ps` | 37 | 1,655 | 7.83M | 250.30M | 1.55M | 1.53M (0.68M) | **261.20M** | 96.4% | **$124.14** | $897.21 (87.8%) | $1,021.35 |
| `kiss-2024-sr` | 24 | 929 | 4.82M | 124.71M | 1.14M | 1.12M (0.50M) | **131.80M** | 95.4% | **$80.73** | $492.41 (85.9%) | $573.14 |
| `pennington-2020-add` | 29 | 986 | 6.21M | 139.73M | 1.15M | 1.21M (0.55M) | **148.31M** | 95.0% | **$85.00** | $472.23 (84.7%) | $557.23 |
| `miranda-2019-pnas` | 41 | 1,716 | 7.93M | 245.93M | 1.45M | 1.41M (0.53M) | **256.72M** | 96.3% | **$111.75** | $765.39 (87.3%) | $877.14 |
| **Total (5 studies)** | **159** | **6,234** | **31.21M** | **900.58M** | **6.62M** | **6.52M (2.84M)** | **944.94M** | **96.0%** | **$489.61** | **$3,166.90 (86.6%)** | **$3,656.51** |
| **Mean per study** | **31.8** | **1,246.8** | **6.24M** | **180.12M** | **1.32M** | **1.30M (0.57M)** | **188.99M** | **96.0%** | **$97.92** | **$633.38** | **$731.30** |

### Cost and Token Breakdown by Model (Across All 5 Studies)

| Model | Pipeline Roles | API Calls | Uncached Input | Cache Read | Cache Write | Output | Total Tokens | API-Equiv. Cost | Share of Spend |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `gemini-4-neon` | Coordinator, `2A-design`, `2C`, `3B`, `4B`, `5A`, `5C`, `6B`, `6E` | 2,607 | 25.27M | 523.77M | 0.00M | 3.80M | 552.84M (58.5%) | **$211.35** | 43.2% |
| `claude-fable-5-2` | `2B`, `5B`, `6C` (Studies 1–4; blocked on Study 5) | 398 | 0.00M | 66.25M | 4.12M | 1.22M | 71.60M (7.6%) | **$128.12** | 26.2% |
| `gpt-6.3-astra` | `2A-data`, `4A`, `6A`, `6D` | 873 | 2.62M | 85.47M | 0.00M | 0.31M | 88.41M (9.4%) | **$67.65** | 13.8% |
| `gpt-6.2-sol` | `1A`, `3A`, `S7` cold audit (+ `2B`/`5B` fallback on Study 5) | 2,030 | 3.31M | 190.86M | 0.00M | 0.62M | 194.79M (20.6%) | **$31.88** | 6.5% |
| `claude-opus-5-5` | `1B`, `2A-inference` (Studies 1–4; blocked on Study 5 `2A`) | 222 | 0.00M | 22.57M | 1.76M | 0.40M | 24.73M (2.6%) | **$26.50** | 5.4% |
| `claude-fable-5-1` | `2A-inference`, `6C` fallback on Study 5 (`5B` blocked) | 93 | 0.00M | 10.66M | 0.62M | 0.17M | 11.45M (1.2%) | **$23.47** | 4.8% |
| `claude-sonnet-5-5` | Single blocked `2A-inference` attempt on Study 5 | 11 | 0.00M | 0.99M | 0.12M | 0.01M | 1.12M (0.1%) | **$0.65** | 0.1% |

### Cost Breakdown by Pipeline Stage (Across All 5 Studies)

| Stage | API Calls | Total Tokens | Total Cost | Mean / Study | Share of Spend | Per-Study Range |
|---|---:|---:|---:|---:|---:|---|
| **S2 — Plan & lock** (`2A`, `2B`, `2C`, blocker repairs) | 672 | 97.95M | **$120.55** | $24.11 | 24.6% | $18.13–$32.95 |
| **S6 — Review & package** (`6A`–`6E` + micro-fixes) | 884 | 133.09M | **$114.22** | $22.84 | 23.3% | $19.02–$26.21 |
| **S5 — Write** (`5A` blueprint, `5B` gate, `5C` draft) | 614 | 134.59M | **$68.21** | $13.64 | 13.9% | $11.59–$16.46 |
| **Coordinator** (orchestration across S1–S7) | 979 | 240.78M | **$66.59** | $13.32 | 13.6% | $7.40–$21.80 |
| **S4 — Analyse & audit** (`4A` + `4B` + free-response coding) | 665 | 92.93M | **$53.66** | $10.73 | 11.0% | $8.33–$17.13 |
| **S1 — Intake & environment** (`1A` + `1B` + package pins) | 810 | 86.90M | **$24.56** | $4.91 | 5.0% | $2.68–$10.34 |
| **S3 — Reproduce** (`3A` + `3B` parallel clean-room recode) | 649 | 70.99M | **$20.85** | $4.17 | 4.3% | $1.97–$6.86 |
| **S2 — ReviScope blinding audit** (T3 auditor delegate) | 190 | 21.96M | **$11.45** | $2.29 | 2.3% | $1.43–$3.05 |
| **S7 — Cold clean-room audit** (1–3 attempts per study) | 771 | 65.75M | **$9.52** | $1.90 | 1.9% | $1.06–$3.30 |

**Key economic observations:**
1. **Prompt caching is decisive:** 96.0% of all input tokens were cache hits, reducing API-equivalent cost from **$3,656.51** to **$489.61** (**−86.6%**).
2. **Planning and editorial review dominate spend:** Together, Step 2 (`$132.00` including ReviScope blinding audit) and Step 6 (`$114.22`) represent **50.3%** of total cost. `claude-fable-5-2`/`5-1` account for **31.0% of total spend (`$151.59`) on just 8.8% of tokens** because of high 1-hour cache-write (`$16–$20/M`) and output (`$40–$50/M`) rates.
3. **Cold clean-room verification is remarkably cheap:** Full end-to-end Step 7 cold audits — fresh raw-data download, cache-disabled `renv` restore, pixel-level PDF layout inspection, and full `make reproduce` comparison — cost just **$1.06–$3.30 per study** (`$9.52` across all five studies, including retries on `wald` and `pennington`) on `gpt-6.2-sol`.
4. **Anthropic `[bio]` retry/fallback overhead on `miranda-2019-pnas`:** Seven safety-blocked or superseded Claude/Codex attempts added **`~$17.70`** (principally blocked `5B` Fable 5.1 `$5.06`, blocked `2B` Fable 5.2 `$5.34`, blocked `2A` Opus/Sonnet attempts `~$2.90`, and Step 1A/3A transient Codex drops `~$4.40`).

### API Rate Card Used (USD per 1M Tokens, 16 December 2026)

| Model | Uncached Input | Cache Read | Cache Write (5m) | Cache Write (1h) | Output (incl. Reasoning) | Long-Context Tier (`>272k` input) |
|---|---:|---:|---:|---:|---:|---|
| `gemini-4-neon` | $3.00 | $0.15 | — | — | $15.00 | Standard |
| `gpt-6.2-sol` | $2.00 | $0.10 | $2.50 | — | $10.00 | $4.00 in / $0.20 cr / $5.00 cw / $15.00 out |
| `gpt-6.3-astra` | $8.00 | $0.40 | $10.00 | — | $40.00 | $16.00 in / $0.80 cr / $20.00 cw / $60.00 out |
| `claude-opus-5-5` | $4.00 | $0.20 | $5.00 | $8.00 | $20.00 | Standard |
| `claude-sonnet-5-5` | $2.00 | $0.10 | $2.50 | $4.00 | $10.00 | Standard |
| `claude-fable-5-2` | $8.00 | $0.20 | $10.00 | $16.00 | $40.00 | Standard |
| `claude-fable-5-1` | $10.00 | $0.25 | $12.50 | $20.00 | $50.00 | Standard |

---

## 3. Runtime and External-Review Telemetry

All studies ran **strictly sequentially** on a single 4-core, 15.5 GiB RAM Linux host (`Ubuntu 24.04.4 LTS`, R `4.6.1`, Python `3.13.15`, Quarto `1.10.18`).

| Study | Gross Wall-Clock Span | Active Wall-Clock (Merged Runs) | Cumulative Agent-Hours | Step 7 Cold Restore (`make restore`) | Step 7 Cold Replay (`make reproduce`) | ReviScope Stages & Tool Calls | ReviScope Blinding Audit (Pre / Post-Lock) |
|---|---:|---:|---:|---:|---:|---|---|
| `schenk-2024-ss` | **5.06 h** | 5.06 h | 5.52 h | 6m 53s | 7m 31s | 43/45 stages · 760 calls · 2 attempts (`8,855s` stage compute) | **`clean`** (`10` pre / `0` post) |
| `wald-2024-ps` | **8.56 h** | 8.56 h | 9.27 h | 5m 20s | 49m 34s | 48/50 stages · 773 calls · 2 attempts (`9,977s` stage compute) | **`split`** (`10` pre / `1` post) |
| `kiss-2024-sr` | **5.11 h** | 5.11 h | 5.64 h | 3m 33s | 26m 23s | 31/33 stages · 1,015 calls · 3 attempts (`10,729s` stage compute) | **`split`** (`6` pre / `3` post) |
| `pennington-2020-add` | **4.93 h** | 4.93 h | 5.46 h | 3m 42s | 2m 47s | 46/49 stages · 890 calls · 3 attempts (`9,767s` stage compute) | **`flagged`** (`0` pre / `10` post) |
| `miranda-2019-pnas` | **25.97 h*** | 12.82 h* | 16.73 h* | 12m 44s | 25m 49s | 40/42 stages · 1,758 calls · 5 attempts (cached on final resume) | **`clean`** (`10` pre / `0` post) |
| **Total** | **49.63 h** | **36.48 h** | **42.62 h** | **32m 12s** | **1h 52m 04s** | **5,196 tool calls** | **36 pre-lock / 14 quarantined** |

*\*`miranda-2019-pnas` runtime breakdown:* Of the `25.97 h` gross span, **13.04 h** were human-decision pauses (`12.45 h` overnight wait for Step `2A-inference` fallback approval after Opus/Sonnet `[bio]` blocks + `0.59 h` wait for Step `2B` fallback approval). The remaining `12.82 h` of merged run intervals still include **~5.1 h** across two host-sleep / server-restart interruptions during Step 1A Attempt 2 (`18:28–21:21Z`, 2.89 h) and Step 3A/3B (`13:35–17:04Z`, where host sleep suspended wall clock between ~`14:08Z` and `16:39Z`). True uninterrupted active compute on Miranda was approximately **~7.5–8 hours** (dominated by 108 TCGA/GEO/CCLE inputs, 217 Bioconductor packages, and pan-cancer GSVA/xCell scoring).

---

## 4. Cross-Study Methodological Synthesis

1. **Data-only `methods_recode` (`--original-lang none`) proved viable across three fields:** Three of five randomly selected open-data studies (`kiss-2024-sr`, `pennington-2020-add`, `miranda-2019-pnas`) had no original analysis scripts despite open data. Extending the pipeline to dual independent clean-room Methods reconstructions (`3A` Sol + `3B` Neon) without original code worked end-to-end on all three — recovering published focal estimates where Methods were explicit while cleanly isolating genuinely under-specified procedures (e.g., trial-item alignment and error handling in `pennington-2020-add`; RT trimming and multilevel specification gaps in `kiss-2024-sr`; historical TCGA/Reactome/CCLE snapshots and unshared contributor IHC/single-cell crosswalks in `miranda-2019-pnas`).
2. **Independent tool-call blinding audits of ReviScope caught real contamination:** Across 5,196 ReviScope tool calls, the independent auditor admitted `36` clean outcome-blind candidates (`10` each in `schenk`, `wald`, and `miranda`; `6` in `kiss`) and quarantined `14` data-aware candidates (`1` in `wald`, `3` in `kiss`, and **all `10/10`** in `pennington-2020-add`, where ReviScope opened blocked OSF/Wiley URLs despite blocklist flags). Every study also encountered a downstream ReviScope `0.5.0a1` `editorial`-stage `RuntimeError` / `input_too_large` failure *after* review and verification stages finished; all five papers disclose this partial status transparently in Supplement Section E.
3. **Anthropic `[bio]` safety-classifier false positives on cancer genomics:** On `miranda-2019-pnas` (a published *PNAS* pan-cancer bioinformatics study mentioning endogenous retroviruses, `ERV`), Anthropic's automated `[bio]` classifier repeatedly halted `claude-opus-5-5` (twice on `2A-inference`, though it completed `1B` and ReviScope verification), `claude-sonnet-5-5` (`2A-inference`), and `claude-fable-5-2` (`2B-shortlist` and `5B`), and halted `claude-fable-5-1` on `5B` (while `claude-fable-5-1` completed `2A-inference` and `6C` cleanly). All model substitutions were paused for explicit human approval, logged in `state/pipeline.json` and `provenance/log.jsonl`, and preserved multi-vendor separation (`gpt-6.2-sol` stepped into `2B` and `5B`).
4. **Step 7 cold audits caught genuine packaging and replay defects:** Two of five studies failed Step 7 Attempt 1 and required targeted release patches before passing:
   - `wald-2024-ps`: caught 3 stray metadata keys in `results/tier1/T1-03.json:/pre_workaround` (fixed in `wald-2024-ps-release-2`; all 12,242 numbers matched on Attempt 2).
   - `pennington-2020-add`: caught README heredoc issues (Attempt 1) and OSF HTTP 429 rate-limiting on 636 concurrent individual file downloads (Attempt 2), driving a switch to ZIP-first OSF archive retrieval with SHA-256 verification across all 1,265 intake files (passed Attempt 3 in `2m 23s` download + `2m 47s` replay).
   - `miranda-2019-pnas`: pre-tag review caught a README cold-replay contradiction for the Cloudflare-gated PNAS article PDF, allowing Attempt 1 to pass cleanly across all 108 required open inputs (despite two transient GDC TCP resets handled cleanly by re-running the idempotent README retrieval block).
5. **v1.2 writing and editorial quality held tightly across disciplines:** Every manuscript passed `audit_prose.py` with **0 hard failures** (`1–10` soft advisories, mostly dense numeric Results paragraphs), stayed squarely within the `3,000–3,800` main-text whitespace-word target (**3,427–3,780 words**), kept Style D abstracts concise (**210–220 words**), and held pre-Results share to **27.9%–34.1%** (down from 44%–48% in pre-v1.2 pilots).
6. **Zero-claim-inflation discipline across verdict classes:** Across 19 focal claims in 5 studies, the deterministic verdict engine assigned **11 Qualified**, **4 Indeterminate**, **3 Untested**, and **1 Fragile** (`partial` availability) — **0** inflated "Robust" verdicts where unresolved design limits or partial data remained, and **0** over-stated "Refuted" verdicts where wide intervals still covered the original effect.

---

## 5. Per-Study Methodological Notes

### 1. `schenk-2024-ss` — Social Sciences
- **Original article:** Schenk, P., Müller, V. A., & Keiser, L. (2024). *Social Status and the Moral Acceptance of Artificial Intelligence.* *Sociological Science*, 11, 989–1016. [`10.15195/v11.a36`](https://doi.org/10.15195/v11.a36)
- **Reproduction title:** *Named humans stay more acceptable than unsupervised AI in vignettes, but AI’s gain from top-ranked organisations is uncertain*
- **Metrics:** `$87.99` · `146.91M` tokens (`948` calls, `28` sessions) · `5.06 h` wall clock · `40 pp.` PDF (`8` main + `32` supp) · `3,777` main whitespace words (`0` hard / `2` soft)
- **Verdicts (`8` Tier 1, `1` Tier 2):** `C1` Qualified · `C2` Qualified · `C3` Untested · `C4` Untested
- **Key methodological notes:**
  - **Rights & permission:** Zenodo deposit (`10.5281/zenodo.13850549`) carries CC-BY-NC-4.0 and requested explicit author permission in script headers; explicit permission was obtained from Patrick Schenk before execution.
  - **Computational concordance (`26/27` Exact against anchor; `25/27` against recode):** Uncovered one unresolved published count discrepancy (`3,648` vignette judgements stated on Methods p. 1000 vs. `3,468 = 578 × 6` in the released panel and Table 3 M1). The 20 `anchor_vs_recode` differences reflect intentional seed/imputation independence between the stored 10-imputation `_MI.rds` file and the 20-seed clean-room multiple imputation.
  - **Substantive & code findings:** Exposed two bugs in the original R script — row-wise imputation of respondent-level income and schooling across repeated vignettes (`T1-06`), and an invalid REML-based AIC model comparison (`T1-03`). Under clustered/respondent-level variance and corrected imputation, the named-human advantage over unsupervised AI (`C1`) and AI's organisational-status contrast (`C2`) remained Qualified (with AI's high-status gain more uncertain), while the original authors' null/absence claims (`C3`, `C4`) lacked equivalence margins and appropriately stayed `Untested`.
  - **Deliverables:** [Combined PDF](schenk-2024-ss/manuscript_with_supplement.pdf) · [SIGNOFF.md](schenk-2024-ss/SIGNOFF.md) · [final_audit.md](schenk-2024-ss/final_audit.md) · [verdicts.json](schenk-2024-ss/verdicts.json)

### 2. `wald-2024-ps` — Organizational Behavior
- **Original article:** Wald, K. A., Abraham, M., Pike, B. E., & Galinsky, A. D. (2024). *Gender Differences in Climbing up the Ladder: Why Experience Closes the Ambition Gender Gap.* *Psychological Science*, 35(11), 1288–1305. [`10.1177/09567976241266778`](https://doi.org/10.1177/09567976241266778)
- **Reproduction title:** *Early-Career Gender Gaps in Pursuing Leadership Reproduce (Wald et al., 2024), yet Closure and Gender-Specific Mediation Remain Uncertain*
- **Metrics:** `$124.14` · `261.20M` tokens (`1,655` calls, `37` sessions) · `8.56 h` wall clock · `66 pp.` PDF (`8` main + `58` supp) · `3,780` main whitespace words (`0` hard / `2` soft)
- **Verdicts (`9` Tier 1, `4` Tier 2):** `C1` Qualified · `C2` Qualified · `C3` Qualified
- **Key methodological notes:**
  - **Multi-study scale & Stata translation:** Largest multi-study package (`250` extracted targets across 5 studies, `249/250` Exact in both anchor and recode; `49m 34s` cold `make reproduce`). Because Stata was unavailable, the auxiliary Study 1 Figure 3 `.do` script was faithfully translated to R (`max probability SE diff = 0.000105`, identical on all 7 targets).
  - **Prior-knowledge integration (`blind_to_prior = false`):** Step 1 documented the published I4R replication by Akhtar & Seri (2026, Discussion Paper No. 300), routing the corresponding check (`T1-03`) as `prior_informed` and separate from `C1`'s outcome-blind verdict.
  - **Independent blinded LLM coding check & software-bug workaround:** Step 4A executed an independent blinded free-response coding check for Study 5's leadership rationales (`$0.63`, 11 calls). Also documented a dated software-bug workaround (`marginaleffects 0.23.0` `numderiv` forwarding wrapper, Ticket `T2-04`) and strictly preserved `T1-04` as `infeasible` under the locked UTF-8 key-matching gate (diagnosing a single stripped nonbreaking space in exploratory `T2-03`).
  - **Cold audit & fix:** Attempt 1 failed solely on 3 extra metadata keys in `T1-03.json:/pre_workaround`; repaired `probabilities.R`, re-tagged `wald-2024-ps-release-2`, and passed Attempt 2 (`27` files, `12,242` numbers, `0` failures).
  - **Deliverables:** [Combined PDF](wald-2024-ps/manuscript_with_supplement.pdf) · [SIGNOFF.md](wald-2024-ps/SIGNOFF.md) · [final_audit.md](wald-2024-ps/final_audit.md) · [verdicts.json](wald-2024-ps/verdicts.json)

### 3. `kiss-2024-sr` — Cognitive Psychology
- **Original article:** Kiss, L., & Linnell, K. J. (2024). *The role of mood and arousal in the effect of background music on attentional state and performance during a sustained attention task.* *Scientific Reports*, 14, 9485. [`10.1038/s41598-024-60218-z`](https://doi.org/10.1038/s41598-024-60218-z)
- **Reproduction title:** *Background Music Reliably Lifts Mood and Curbs Mind-Wandering in Habitual Listeners, Whereas Speed and Distraction Remain Uncertain*
- **Metrics:** `$80.73` · `131.80M` tokens (`929` calls, `24` sessions) · `5.11 h` wall clock · `60 pp.` PDF (`9` main + `51` supp) · `3,777` main whitespace words (`0` hard / `10` soft)
- **Verdicts (`9` Tier 1, `2` Tier 2):** `C1`–`C4` Indeterminate
- **Key methodological notes:**
  - **First live `methods_recode` stress test:** Exhaustive OSF/GitHub/supplement search confirmed open OSF workbooks (`10.17605/OSF.IO/8U6BM`, no licence file) with zero analysis scripts. Dual clean-room R reconstructions agreed on `100/130` targets exactly (`30` `Not reproducible` between anchor/recode traced to ambiguous undocumented RT exclusion and repeated-measures specifications), while recovering `59–60/130` exact and `16/130` minor deviations against printed values (`54–55` material discrepancies driven by undocumented preprocessing/model choices).
  - **Compound `Indeterminate` verdicts:** All four focal claims combined mood/arousal/attentional-state effects with behavioural RT/error or mediation links; while mood and mind-wandering effects held consistently across alternatives, speed/distraction contrasts and within-subject mediation paths crossed the decision bounds, driving all four compound verdicts to `Indeterminate`.
  - **Compute & audit:** Full cold replay ran `1,281` leave-one-participant-out fits plus all 9 Tier 1 checks in `26m 23s`, passing Step 7 Attempt 1 (`25` files, `17,545` numbers, `0` failures). ReviScope audit returned `split` (`6` clean pre-lock, `3` quarantined after public OSF file-listing exposure).
  - **Deliverables:** [Combined PDF](kiss-2024-sr/manuscript_with_supplement.pdf) · [SIGNOFF.md](kiss-2024-sr/SIGNOFF.md) · [final_audit.md](kiss-2024-sr/final_audit.md) · [verdicts.json](kiss-2024-sr/verdicts.json)

### 4. `pennington-2020-add` — Neuroscience
- **Original article:** Pennington, C. R., Shaw, D. J., Adams, J., Kavanagh, P., Reed, H., Robinson, M., Shave, E., & White, H. (2020). *Where’s the wine? Heavy social drinkers show attentional bias towards alcohol in a visual conjunction search task.* *Addiction*, 115(9), 1650–1659. [`10.1111/add.14997`](https://doi.org/10.1111/add.14997)
- **Reproduction title:** *Student Drinkers Search Faster for Alcoholic Bottles, but High Reliability of Individual Scores Is Not Established*
- **Metrics:** `$85.00` · `148.31M` tokens (`986` calls, `29` sessions) · `4.93 h` wall clock · `40 pp.` PDF (`8` main + `32` supp) · `3,776` main whitespace words (`0` hard / `1` soft)
- **Verdicts (`8` Tier 1, `5` Tier 2):** `C1` Qualified · `C2` Qualified · `C3-A` Fragile (`partial`) · `C3-B` Qualified
- **Key methodological notes:**
  - **Accepted manuscript vs. Wiley Version of Record verification:** Intake used the open CC BY 4.0 OSF author-accepted manuscript (`https://osf.io/46sn8/`, no analysis code) because Wiley DOI `10.1111/add.14997` returned HTTP 403. Post-audit verification against the published Wiley *Addiction* Version of Record confirmed **100% identical numerical results across all 71 extracted targets, Tables 1–4, Figure 2, and all 4 reporting discrepancies**; a wording-only verification note was added to the manuscript Statements, Supplement Section B, and `SIGNOFF.md` (branch HEAD `a455e38`, post `pennington-2020-add-release-3`), re-verified with `make check && make manifest && make verify`.
  - **Substantive & reporting findings:** Reconstructed the group speed advantage (`C1`, Qualified — concentrated heavily in the soft-drink-first block order, with a `0.42 s` `[0.29, 0.54]` order contrast) and unadjusted AUDIT association (`C2`, Qualified — uncertain once craving/motives are entered). Overturned the headline claim of high individual-level reliability (`C3-A` Fragile, `C3-B` Qualified): condition-level target-present split-half reliability fell below the published `0.79` bound, difference-score reliability was `0.75 [0.67, 0.81]` (dropping to `0.63 [0.50, 0.74]` after removing mean block-order differences in exploratory `T2-05`), and four reporting/workbook discrepancies were documented (`0.06%` proportion-with-percent-sign, AUDIT `> 8` vs. `≥ 8`, Table 3 `ΔR²` tracking cumulative adjusted `R²`, and swapped `Coping`/`Conformity` workbook column labels).
  - **Blinding quarantine & cold audit:** ReviScope's blinding audit flagged blocked OSF/Wiley accesses across all 5 modules (`flagged`: `0` pre-lock, `10` quarantined post-lock). Step 7 cold audit passed on Attempt 3 after switching 636 OSF downloads from individual HTTP calls (which hit HTTP 429) to ZIP-first retrieval (`2m 23s` download, `2m 47s` replay, `26` files, `3,273` numbers, `0` failures).
  - **Deliverables:** [Combined PDF](pennington-2020-add/manuscript_with_supplement.pdf) · [SIGNOFF.md](pennington-2020-add/SIGNOFF.md) · [final_audit.md](pennington-2020-add/final_audit.md) · [verdicts.json](pennington-2020-add/verdicts.json)

### 5. `miranda-2019-pnas` — Computational Modelling (Cancer Genomics)
- **Original article:** Miranda, A., Hamilton, P. T., Zhang, A. W., Pattnaik, S., Becht, E., Mezheyeuski, A., Bruun, J., Micke, P., de Reynies, A., & Nelson, B. H. (2019). *Cancer stemness, intratumoral heterogeneity, and immune response across cancers.* *PNAS*, 116(18), 9020–9029. [`10.1073/pnas.1818210116`](https://doi.org/10.1073/pnas.1818210116)
- **Reproduction title:** *Expression-based stemness tracks lower lymphocyte enrichment after purity adjustment within TCGA solid cancers, with limited external validation*
- **Metrics:** `$111.75` · `256.72M` tokens (`1,716` calls, `41` sessions) · `25.97 h` gross / `12.82 h` active (`~7.5–8 h` excl. host sleep) · `57 pp.` PDF (`10` main + `47` supp) · `3,427` main whitespace words (`0` hard / `3` soft)
- **Verdicts (`8` Tier 1, `4` Tier 2):** `C1` Untested (`partial`) · `C2` Qualified · `C3` Qualified (judgement-based) · `C4` Qualified (`partial`) · Axis B `B7`: **Error** (`B1–B6, B8`: Equally defensible)
- **Key methodological notes:**
  - **High-dimensional bioinformatics without original code:** Reconstructed pan-cancer GSVA/ssGSEA stemness and xCell immune-infiltration scoring, survival Cox models, intratumoral heterogeneity (EXPANDS/Thorsson), and ERV partial-RDA analyses across **108 open analytical/SI inputs** (retrieved headless from UCSC Xena, GDC, GEO, CCLE 18Q1, ArrayExpress, and ungated EMBL-EBI BioStudies `S-EPMC6500180` for `sd01.xlsx`, `sd02.xlsx`, and `sapp.pdf` — verified SHA-256 identical to manually downloaded PNAS SI files) inside an isolated 217-package Bioconductor 3.23 R runtime.
  - **Partial open-data scope & Axis B methodological error:** Transparently classified `44–45/136` targets as `restricted_data` (privately contributed IHC records for Fig. 3A–D and Lambrechts lung single-cell patient/cell-type crosswalks for Fig. 6B), yielding `C1: Untested` (`partial`) while confirming purity-adjusted inverse stemness–immune associations across TCGA solid cancers (`C2–C4: Qualified`). Identified an Axis B `Error` on `B7`: interpreting an unsigned partial-RDA permutation *P* value as directional negative evidence for ERV suppression.
  - **Safety-classifier substitutions & cold replay:** Experienced repeated Anthropic `[bio]` classifier false positives on the ERV schema (`claude-opus-5-5`, `claude-sonnet-5-5`, `claude-fable-5-2`), resolved via explicit human-approved substitutions (`claude-fable-5-1` for `2A-inference` and `6C`; `gpt-6.2-sol` for `2B` and `5B`). Passed Step 7 cold audit on Attempt 1 (`12m 44s` Bioconductor restore, `25m 49s` replay, `26` files, `36,834` numbers, `0` failures, `6` floating-point leaves within `1e-12` vs. `2.0e-6` tolerance).
  - **Deliverables:** [Combined PDF](miranda-2019-pnas/manuscript_with_supplement.pdf) · [SIGNOFF.md](miranda-2019-pnas/SIGNOFF.md) · [final_audit.md](miranda-2019-pnas/final_audit.md) · [verdicts.json](miranda-2019-pnas/verdicts.json)
