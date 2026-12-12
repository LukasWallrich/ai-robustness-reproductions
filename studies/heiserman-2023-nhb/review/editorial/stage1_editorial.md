# Stage 6A Developmental and Structural Editorial Log

**Study:** `heiserman-2023-nhb` (Heiserman & Simpson, 2023, *Nature Human Behaviour*)
**Stage:** 6A — First Developmental & Structural Editorial Pass (pre-accuracy audit)
**Files edited:** `manuscript/manuscript.qmd`, `manuscript/supplement.qmd`, `manuscript/report_helpers.R`
**Packaging files untouched:** `README.md`, `replay.json`, `SIGNOFF.md`, `codecheck.yml`

---

## 1. Title, Style D Abstract, and Narrative Architecture

- **Title sharpened (§1.1):** Revised to a declarative, scoped, finding-first title crediting the original direction and naming the five-experiment design scope: *"Pooled Worker-Effort Reductions Under Stated Managerial Bias Withstand Analytical Checks in Five Online Experiments, While Causal Mediation and Self-Fulfilling Prophecy Claims Remain Unverified"* (synced across `manuscript.qmd` and `supplement.qmd`).
- **Abstract rewritten to Style D (§1.2):** Rebuilt around the everyday research question ("do favoured workers slack off alongside disfavoured ones, and does that effort gap entrench bias?"), defined worker effort in everyday language (tokens contributed or number searches attempted), plainly stated Stata/workbook-to-R translation and partial coverage (12 excluded Study 6 managers unreleased), removed the four-clause finding dump and unexplained $\rho^*$ symbol, kept one clean core comparison in consistent negative Cohen's *d* sign convention relative to control, and closed with what readers should believe and the three decisive limits (209 rendered words, within 140–230).
- **Methods front-loading & pacing (§1.3, §2.2):** Converted the dense 124-word sample-flow paragraph into a scannable three-bullet sample-flow bridge (worker experiments, mediation samples, manager vignette); separated the four comparison baselines cleanly; removed redundant prose repetition of all eight checks right above Table 1; tightened Introduction, Results (§4.3 stopped re-printing standardised estimates already in Table 2), and Discussion to pull rendered main-text length from 5,183 down to <= 4,800 words (target 3,500–4,800).
- **Computational Reproduction (§2.1 #6):** Explicitly separated numerical agreement (121 of 136 computable targets matching at printed precision; 6 minor deviations; 9 material discrepancies; 0 uncomputable failures) from diagnostic eligibility (all 136 deterministic; 0 Monte Carlo-toleranced matches; 0 convergence or diagnostic flags), broke up the flagged 15-number discrepancy paragraph into two focused paragraphs (exhibit discrepancies vs. retrospective Study 4 diagnostics), and preserved the clean separation of software translation, third-party packages (zero bugs), and author-code defects.

## 2. Exhibits, Supplement Layout, and Visual Bug Fixes

- **Table 1 (`tbl-checks`):** Added study scope and exact sample sizes (`n = 1,041`, `939`, `1,183`, `934`, `844`) across all eight rows, replaced ASCII `rho*` with `ρ*`, and defined `C1`–`C4` in `*Note.*` for cover-the-prose completeness.
- **Figure 1 (`fig-core`) and Figure 2 (`fig-per-study`):** Disclosed shared Studies 2–5 participants in Figure 1's `*Note.*`; adjusted Figure 2 height (`7.4` -> `6.3` in) so Figure 2 and its `*Note.*` remain together on a single page (`manuscript.pdf` p. 6); harmonised `t(4)` label and removed code-font ticks around `Wt`. Confirmed zero stale unreferenced files in `manuscript/figures/` (only `core_intervals.png`, referenced in `manuscript.qmd`).
- **Table 2 (`tbl-results`):** Fixed `T1-03` sample column to display `1,041 / 1,183` (baseline / restored alternative); clarified `T1-07` contrast labels as `Control > disadvantaged`, `Control > advantaged`, and `Advantaged > disadvantaged` with `Prob. A (null = 0.50)`; split Study 6 `Warmth / competence` into separate single-quantity rows (`Warmth vs. 0`, `Competence vs. 0`, `Work outcomes composite vs. 0`) with explicit `p` values; updated column headers to `Baseline [95% CI], p` and `Alternative [95% CI], p`; explained `T1-04`'s unchanged anchor OLS direct Wald test in `*Note.*`.
- **Supplement layout & critical Typst rendering fixes (`supplement.qmd`, `report_helpers.R`):**
  1. **Page 1 blank cover & `S1` pagination bug:** Replaced body-level `#set page(numbering: "S1")` (which forced an almost-blank cover page numbered `1`) with Quarto's native `page-numbering: "S1"` YAML option, producing `S1`–`S18` pagination starting directly with title + Section A + Tables S1–S2 on `S1`.
  2. **Table S11 `Fisher p` Typst heading bug:** Stripped leading `= ` from `Fisher p` cells (`sub("^= ", "", fmt_p(...))`), eliminating the Typst heading misparse (`1 1.000`, `2 .301`, etc.).
  3. **Table S7 literal `&#124;&#124;` entity bug:** Replaced markdown pipe-escaped `||` inside backticks with `‖` (documented in Table S7's `*Note.*`), eliminating literal HTML entities in rendered PDF/HTML.
  4. **Cover-the-prose `*Note.*` blocks:** Added concise APA 7 `*Note.*` blocks beneath every supplement table (Tables S1–S21; previously only Table S10 carried a note).
  5. **Table S12 single-quantity rows & landscape compaction:** Split combined `adv / dis` diagnostic rows into single-quantity rows in Table S12; tightened landscape insets in Sections A and C and inserted a clean page break before Table S12, eliminating both single-row orphan landscape pages and compacting `supplement.pdf` from 19/20 pages to 18 full, legible pages.
  6. **Section F hygiene:** Fixed doubled `Typst typst 0.15.1` via `typst_version()`; ordered Table S20 chronologically by pipeline stage and wired Stage 6 substage completion status cleanly to recorded `review/editorial/` artefacts so completed (`1A`–`6A`) vs. scheduled downstream (`6B`–`6F`, `7`) roles are reported transparently.

## 3. Soft Advisories Reviewed (`results/prose_audit.json`)

- **Flagged evaluative term `mixed` (3 pre-edit hits):** Reviewed in context — all three were false positives on statistical terminology (`mixed-model`, `mixed models`). Replaced with the more specific `"random-intercept"` where describing `|| study:` models (`manuscript.qmd` §2.3, `supplement.qmd` Table S13 caption), clearing the advisory without distorting statistical meaning.
- **Dense numeric paragraph (1 pre-edit hit, 15 numbers in 106 words):** Resolved by splitting Computational Reproduction discrepancies into two focused paragraphs and deferring exhaustive target-by-target values to Supplement Table S9.
- **Dense parentheticals (19 -> 5 sentences with 3+ parentheticals, target <= 10):** Untangled stacked 40–82 word multi-parenthetical sentences across Methods, Computational Reproduction, Results, and table notes; mean sentence length dropped from 31.2 to ~27.1 words and sentences > 35 words dropped from 38.2% to ~25.7%.
- **Near-duplicate sentences, em-dashes, uncaptioned tables, `snake_case`, inline bold, prose regex scraping:** All verified at zero (`0 hard failures; 0 soft findings` after final pass).

## 4. Verification Summary

- `verify_render.py --study .`: passed all 6 outputs (`manuscript.html`, `manuscript.pdf`, `manuscript.docx`, `supplement.html`, `supplement.pdf`, `manuscript_with_supplement.pdf`).
- `audit_prose.py --study . ...`: passed (`0 hard failures; 0 soft findings`).
- `verdict_engine.py verdicts --study . --check`: passed (verdicts unchanged and verified).
- Visual check of rasterised PDF pages confirmed crisp typography, no clipped figures or split notes, `S1`–`S18` supplement pagination, clean landscape tables, and zero remaining Typst parse glitches.
