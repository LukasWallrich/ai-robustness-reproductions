# 6C Editorial Polish — Schenk, Müller, & Keiser (2024)

## 1. Cold read (post-6B rendered PDFs and `rubrics/style_and_editorial.md` only)

Recorded before opening the 6A review, the 6B disposition, the Claims Ledger, the prose dashboard, or the Quarto sources. Read: `manuscript/rendered/manuscript.pdf` (8 pp.) and `supplement.pdf` (32 pp.).

### 1a. Abstract, one reading

- **What was compared.** How acceptable 578 German-speaking participants found it for an organisation to use a named human, a simple computer program, or an unsupervised self-learning AI for three tasks, and whether a top-ranked organisation made AI more acceptable.
- **What we now know.** The authors' code reproduces their estimates. The preference for humans survives every reanalysis but roughly halves when the agent discriminates. The ranking benefit for AI is small and loses statistical certainty once the vignette texts are treated as a sample. The "no difference" conclusions are not demonstrated.
- **Key limit.** Human vignettes differ from machine vignettes in supervision, naming, and occupational cues, so agent type cannot be isolated.
- **Where it falls short of §1.2.** A reader can list these results but is not told why each check matters. "Across every pre-registered model estimating that contrast" has no antecedent (the preceding sentence concerns reproduction). "Modelled as a sample", "equivalence margin", and "unestablished" need translating. Four statistics plus an interval are carried (1.81, 0.84, 0.20, 0.19 [−0.05, 0.42]) where one comparison would do. The outcome is never glossed in everyday language.
- **Title.** Finding-first and scoped ("in vignettes"), but "AI ranking certainty depends on clustering" is a noun stack that names a method rather than a finding.

### 1b. Pipeline-language leaks in main text

1. Methods ¶3: "from screened codebook and schema summaries without running analyses on raw observations", "audited as outcome-blind", "identifier crosswalks", "formal scorecards". The paragraph is one 55-word sentence about workflow.
2. Methods ¶1 opens with a pagination rule ("PDF page equals journal page minus 988") before the design.
3. Computational Reproduction: "559 of 5,780 respondent–imputation groups" (record precision); "framing test" unexplained.
4. Results (ranking): "One imputed slice under quadrature and 4 under the Laplace fallback exceeded our pre-registered 10⁻⁴ gradient ceiling … diagnostic-only estimates are relegated" narrates fallback machinery for a check that yields no inference; "profile variance (mean 0.065)".
5. Results (absences): "human-model power of 0.77 … the power script is unavailable and a single contrast at f² = 0.02 has power 0.991 at n = 945 (multi-slope benchmarks …)" reads as an audit note; the reasoning from power statement to "no margin" is compressed out.
6. Results (performance): "all eight performance cells", "by specification, bias shifts it by a common −0.97 points" (opaque).
7. Results (ordering/stability): "splits these claims", "survive joint uncertainty cleanly", "Across the displayed clustering, control-removal, and carryover specifications".
8. Discussion: "our ordinal check did not meet its gradient tolerance", "retain the respondent-only variance or additive mean structure".
9. Author line "Automated Multi-Model Robustness Reproduction Pipeline" and the registration tag are template/record items, not prose leaks.

### 1c. Pacing, repetition, and buried Results

- Results begin on p. 3, which meets the pacing target.
- **Section order works against the argument.** Title, abstract, Figure 1 (top panel), and Discussion all lead with the human advantage, yet Results open with the ranking effect and reach the human advantage's stability last (§4.5), three pages after the panel that shows it. Its conduct-dependence (§4.3) and stability (§4.5) answer one question and sit in separate sections with the ordering tests between them.
- §4.5 mostly re-reads Figure 1 and Table 2. §4.2's post-table paragraph cites Table 2 three times and narrates intervals the table shows.
- §4.1 spends a paragraph on an ordinal model that produced no usable inference.
- Discussion opens with interpretation (good). Paragraph 2 partly recaps Results. Paragraph 3 packs seven design limits and eleven page citations into three sentences, one of about 70 words.
- Social Impact covers both required foci at a suitable length.

### 1d. Exhibit and supplement layout

Main text
- Table 2 carries twelve rows on three topics with repeated first-column labels and a roman "p" header; the first-vignette row sits between unrelated blocks.
- Table 1: "Fit an ordinal cumulative-link model for AI vignettes mapped to rating points" is awkward; otherwise clean.
- Figures 1 and 2 are crisp; axis title says "acceptance" where prose says "acceptability".
- No clipping or overlap in the main PDF.

Supplement
- Table S6 breaks inside "Basis" cells twice and leaves p. S7 with two orphaned lines plus the note.
- Table S3 breaks mid-cell across S2–S3.
- Table S9 repeats one identical four-sentence "Attributed cause" in about twenty rows, stretching the table to five pages.
- Table S10 uses terse internal comparison labels ("m1 human crossed", "m2 status clmm ame") and mixes code-font and roman labels in one column.
- Table S12 mixes "10⁻⁴" and "10−4" exponent styles.
- Section C operational paragraphs run to several hundred words each; the first line on p. S19 is badly spaced around a long file name, and the "L′β̂" glyph is mis-set.
- Table S22 lists about 150 packages in a single narrow column over three pages.
- Half-empty portrait pages precede landscape tables on S8 and S14 (orientation change).
- Table S20 shows live stage statuses ("In progress at rendering", "Scheduled"), which will resolve at the release render.
- Raw configuration keys appear in Section B and E prose (`anchor_mode: native`, `blind_to_prior: false`).

## 2. Decisions to review

1. **Title changed.** New: "Named humans stay more acceptable than unsupervised AI in vignettes, but AI's gain from top-ranked organisations is uncertain" (18 words, both documents). The old second clause ("AI ranking certainty depends on clustering") named a method and could be read as a ranking of AI.
2. **Results reordered around the argument.** The human advantage now comes first and combines its stability (old §4.5) with its dependence on conduct (old §4.3). The ordering tests follow, then the ranking effect, then the claimed absences. This matches the title, abstract, Figure 1 panel order, and Discussion.
3. **Table 2 split into two smaller tables.** Table 2 holds the five ordering tests; Table 3 holds the three claimed absences with the two error structures side by side. The first-vignette row left the table and is reported inline with its estimator named. Helpers `tbl_main_orderings()` and `tbl_main_absences()` in `manuscript/setup.R` replace `tbl_main_results()`; bindings are unchanged.
4. **Main text is 165 words longer than post-6B (3,772 against 3,607), inside the 3,000–3,800 target.** The edit removed audit narration and exhibit recitation but restored three things a cold reader lacked: the supervision and surname difference in Methods (needed to understand "named humans" and "unsupervised AI"), the statement that all reanalyses reuse one sample, and a caption and note for the second table. Headroom below 3,800 is 28 words.
5. **Abstract rewritten to Style D at 219 words** (aim 160–210, usual range 140–230). It carries one comparison (the matched bias pair) and no interval.

## 3. Section word counts (rendered whitespace words, `results/prose_audit.json`)

| Section | Post-6B | Post-6C | Change |
|---|---:|---:|---:|
| Preamble (title, authors, keywords) | 41 | 42 | +1 |
| Abstract | 191 | 219 | +28 |
| 1 Introduction | 269 | 267 | −2 |
| 2 Original Study and Registered Robustness Plan (with Table 1) | 586 | 633 | +47 |
| 3 Computational Reproduction | 247 | 262 | +15 |
| 4 Results (with Tables 2–3 and exhibit notes) | 1,589 | 1,614 | +25 |
| 5 Discussion (with Social Impact and Responsibility) | 667 | 718 | +51 |
| Methods + Computational Reproduction | 833 | 895 | +62 |
| **Total main text** | **3,607** | **3,772** | **+165** |

Other dashboard values after the edit: Results start on PDF p. 3; pre-Results share 30.8%; mean sentence 21.6 words; 9.0% of sentences over 35 words; longest paragraph 155 words; no exhibit note over 80 words; no internal IDs or taxonomy labels in main tables.

## 4. Cuts, demotions, and rewrites

### Cut from main text (already carried by the Supplement or an exhibit)

| Removed from main text | Where the detail lives |
|---|---|
| Range of human-advantage estimates and lowest interval bound across specifications (old §4.5) | Figure 1; Supplement Table S10 |
| First-vignette row in the results table | Inline in §4.1 with estimator; Table S10 |
| First-in-block estimate, interval, and *n* | Pointer in §4.1; Tables S7 and S10 |
| Human-versus-program contraction sentence | Table S11 |
| Combined performance and combined status sums (2.68, 1.47) | Table S11; difference stays in Table 2 |
| Careless-respondent ranking estimate and interval (*p* kept) | Tables S10 and S11 |
| Profile variance value | Supplement Section C, first check |
| Count of imputations failing under quadrature and Laplace | Supplement Section C; Table S12 |
| Schooling within-respondent count | Supplement Section C; Table S7 |
| AIC difference and Wald *F* and *p* for agent-specific ranking effects | Table S11 (estimated range and conclusion stay in §4.4) |
| "Paul"/"She" pronoun mismatch | Table S16, with a pointer from the Discussion |
| Second decision rule in Methods (ordinal gradient criterion) | Now defined once, where it is used, in §4.3 |
| Duplicate Supplement pointers in Figure 2 and Table 2–3 notes | Prose pointers retained |

### Pipeline language replaced

- Methods: "screened codebook and schema summaries … audited as outcome-blind … identifier crosswalks … formal scorecards" became a plain account of what the plan was drafted from, the partly completed external review, the log audit, and pending sign-off.
- Results: "imputed slice", "Laplace fallback", "gradient ceiling", "diagnostic-only estimates are relegated", "performance cells", "by specification", "splits these claims", "displayed clustering, control-removal, and carryover specifications" all removed or reworded.
- "Omnibus power figure" (Introduction, Table 1) became "a general power statement", so no test is attributed to the authors that their unavailable script cannot confirm.
- Citations of "Table 3" that mean the original article now read "the article's Table 3" or "their Table 3", because this manuscript now has its own Table 3.

### Reasoning restored

- Methods states the supervision and surname difference and why the contrast is named as it is.
- §4.3 explains why few distinct texts make the ranking estimate less certain than the number of ratings suggests.
- §4.1 says why bias dominates the range of the human lead and why the reduction is common to all combinations.
- §4.4 gives the power-statement argument in three short sentences.
- Discussion opens with interpretation, states the ranking-construct limit beside the ranking finding, and no longer repeats the absence intervals.

### Exhibits

- Figure 1 and 2 captions reworded; Figure 1 note now says which row is the authors' model.
- Table 1: several cells shortened or de-jargoned; note cut to 29 words.
- All notes are at or under 68 words (limit 80).

### Supplement

- Title matched to the manuscript.
- Section C operational specifications split from two paragraphs of several hundred words into one paragraph per check; text and bindings unchanged.
- Raw configuration keys in Sections B and E replaced with plain wording.

### Not changed

- `manuscript/figures/` (generated under `analysis/`): the axis title still reads "acceptance".
- Supplement table helpers were outside this turn's remit, so three layout points from the cold read remain: the repeated "Attributed cause" text in Table S9, terse comparison labels in Table S10, and the three-page package list in Table S22.
- Mid-cell page breaks in Tables S3 and S6 remain. A Typst rule that keeps rows together was tried and reverted because it lengthened the supplement from 32 to 43 pages.
- Statements, author line, and references.

## 5. Verification

| Check | Result |
|---|---|
| `verify_render.py --study .` | Verified 6 outputs and 336 manuscript numeric tokens |
| `audit_prose.py` (both rendered HTML files, with verdicts) | 0 hard failures; 2 soft findings, both in the supplement and unchanged from post-6B ("Robust" in the decision-rule list; "Untested" in a table) |
| `verdict_engine.py verdicts --study . --check` | Passed (exit 0) |
| Page counts | Manuscript 8, supplement 32, combined 40 (unchanged) |
| Visual inspection | Main-text pages 1–7 viewed after restructuring, pages 4–6 (both figures, Tables 2–3) viewed again after the final table layout, and supplement pages S8 and S19–S21 viewed: no clipping or overlap; Tables 2 and 3 fit in portrait. Page 4 ends with white space because Table 2 moves whole to page 5. Later edits were wording only. Temporary PNGs deleted. |

No file under `analysis/`, `protocol/`, or the packaging set was edited. `results/prose_audit.json` and `results/render_receipt.json` were rewritten by the verification tools. Nothing was committed.

## 6. Claims Ledger verification

| # | Invariant | Location after polish | Status |
|---|---|---|---|
| 1 | Original script ran unchanged and reproduced every focal model estimate within printed rounding; sole discrepancy is the unresolved printed judgement count, which alters no estimate | Abstract (reproduction clause); §3 ¶1 | Intact |
| 2 | Human advantage in every registered model estimating it, including first exposure and all eight combinations; matched bias drop of about one point kept distinct from the smallest lead under negative, opaque, biased conduct, with no reversal; supervision, surname, and occupational-label bundling prevents isolating agent type | Abstract; §2 ¶1; §4.1 with Figures 1–2; §5 ¶1 and ¶3 | Intact; design detail now also stated in Methods |
| 3 | Ranking benefit for AI holds for fielded texts under respondent-level errors, control removal, and response-quality screening; certainty lost with crossed profile and deck intercepts (fewer degrees of freedom) or parallel deck-clustered CR2 errors on the original fit; no manipulation check separating status from competence or resources; ordinal model failed its registered gradient criterion and gives no inference | Abstract; §4.3; Figure 1; §5 ¶2 and ¶4 | Intact |
| 4 | Claimed absences unestablished on separate bases: program contrast comparatively tight under respondent-level errors and wider with sampled texts; naming intervals admit effects as large as the ranking estimate; no defensible single-contrast margin; unavailable questionnaire and pretest records and unreported manipulation checks limit null interpretation | Abstract; §2 ¶3; §4.4 with Table 3; §5 ¶2–¶3 | Intact |
| 5 | All reanalyses reuse the same ratings (sensitivity, not replication); plan drafted from screened summaries before any analysis of raw observations; partial external review with no exposure to data or results; human sign-off pending | §2 ¶3; §5 ¶4; Social Impact ¶2; Statements | Intact; shared-sample scope now explicit |
| 6 | Conditional: row-wise imputation attributed to the deposited script, not page 1001; refit without the seven controls and the one missing rating shows contrasts survive omitting controls without isolating imputation repair | §3 ¶2 | Comparison kept; qualifier travels with it |
| 7 | Conditional: human-over-performance orderings unestablished; AI performance-over-ranking and combined performance-over-status hold for the fielded manipulations, with combined status using the all-agent ranking effect; authors said "highly consistent", and valid maximum-likelihood comparisons and a joint Wald test neither detect a difference nor show equality | §4.2 with Table 2 and note; §4.4 ¶1 and ¶3; test statistics in Table S11 | Comparisons kept; qualifiers travel with them |
| 8 | Conditional: authors' order and response-time checks credited, first exposure shows prior comparison unnecessary without excluding later carryover; authors' stratified bias slopes credited and common bias shift follows from the two-way model; power script unavailable with no claim about what the authors ran, multi-slope benchmarks in Section C | §4.1 ¶2–¶4; §4.4 ¶1 | Comparisons kept; qualifiers travel with them |

## 7. Post-6D Micro-Fix

Scope: the two attribution corrections in `review/editorial/final_gate.md`. No other prose, helper, analysis, or packaging edit.

**Decision to review.** The Table 3 caption departs from the gate's exact wording. The gate's "Schenk et al.’s (2024)" printed in the PDF with an opening quotation mark (“al.‘s”), because Typst reads an apostrophe that follows a full stop as the start of a quotation. The caption now makes the same attribution without a possessive. The HTML and Word outputs were unaffected.

| # | Location | Before | After |
|---|---|---|---|
| 1 | Table 3 caption, `manuscript/manuscript.qmd:119` | "Contrasts that Schenk et al. (2024) reported as absent, under two error structures." | "Reanalyses of claims by Schenk et al. (2024) about machine type and AI naming under two error structures." |
| 2 | Supplement B opening, `manuscript/supplement.qmd:106` | "All analyses ran the authors’ original R code in the study’s pinned R 4.3.0 runtime, with …" | "We ran the authors’ original R code in the study’s pinned R 4.3.0 runtime, with …" (scope and patch details retained) |

| Check | Result |
|---|---|
| `verify_render.py --study .` | Verified 6 outputs and 336 manuscript numeric tokens; receipt hashes match the files in `manuscript/rendered/` |
| `audit_prose.py` (both rendered HTML files, with verdicts) | 0 hard failures; the same 2 soft findings in the supplement |
| `verdict_engine.py verdicts --study . --check` | Passed (exit 0) |
| Main-text whitespace words | 3,777 (was 3,772; target 3,000–3,800); Results 1,614 → 1,619 from the longer caption |
| Page counts | Manuscript 8, supplement 32, combined 40 (unchanged) |
| Changed pages | Page text differs on p. 6, S8 and S27 only. On S27 the change is the generated stage-status column of Table S20 (6C and 6D now "Completed"), which follows the provenance record. |
| Visual inspection | p. 6, S8 and S27 viewed: the caption fits on one line, Table 3 and the Supplement B opening paragraph are set cleanly, and no clipping, overlap or page-break shift appears. The matching combined-PDF pages carry identical text. Temporary PNGs deleted. |

`results/prose_audit.json` and `results/render_receipt.json` were rewritten by the verification tools. Nothing was committed.
