# Editorial Polish (Step 6C): wald-2024-ps

## 1. Cold read (post-6B rendered PDFs and the style rubric only)

Recorded before opening the disposition, the round 1 review, the prose audit, the verdicts, or the Quarto sources.

### 1a. What one reading of the abstract leaves behind

- **What was compared.** Early-career women and men in seeking higher-ranking roles, in two settings: United States officeholders over 96 years and employed adults in a workplace vignette. The original paper said women held back early, that experience closed the gap, and that women's own expectations of success mattered more than what they thought colleagues expected.
- **What we now know.** The published numbers reproduce and the early-career gap holds. The self-versus-colleagues comparison also holds in the authors' pooled comparison. Whether experience closes the gap, and whether the self-expectations pathway is specific to women, are both uncertain.
- **Key limit.** Expectations were measured rather than manipulated, and the field data are observational.

The spine is recoverable, but the second half reads as a list of technical results, not an argument. A reader from a neighbouring field cannot decode "across office curves", "the omitted preregistered factorial mediation", "a negative indirect association linking lower tenure to intended candidacy via self-expectations", "mediator–outcome confounding remains open", "state clustering widens every interval across zero", or "probability-scale narrowing becomes uncertain under flexible curves". The two signed percentage-point figures arrive without the sentence that says why they matter (men show the pathway too). The closing sentence ends on "alongside observational selection", which does not parse on first reading. The reproduction sentence carries a routine detail (the Stata translation) in parentheses. The abstract renders as two paragraphs.

The title is declarative and within length. "Closure" is the only word a cold reader has to work out.

### 1b. Pipeline-language leaks ("would a JPSP/NHB reader recognise this phrase?")

| Location | Phrase | Problem |
|---|---|---|
| Introduction, last sentence | "Complete concordance ledgers, formal scorecards, operational specifications, and provenance records" | Audit inventory |
| Methods, AI paragraph | "registration digest, decision rules, scorecard, and identifier crosswalk" | Audit inventory |
| Methods, AI paragraph | "a truncated search record meant exposure to the authors' Open Science Framework repository could not be ruled out" | Needed disclosure, written as a log entry |
| Table 1 | "early-bird years", "early-bird flags", "at-means bands", "correlation-calibrated simultaneous 95% CI" | Undefined shorthand in a table that should be plain English |
| Table 1 note | "on the original target quantity", "preregistered estimands", "identifier mappings" | Scoring vocabulary |
| Computational Reproduction | "value-by-value concordance", "tolerances", "minor auxiliary issues" | Audit vocabulary |
| Table 2 title, header, note | "Computed baseline specifications", "Computed baseline (95% CI)", "Baselines are computed full-panel reruns", "distinct normal-bootstrap estimands", "do not subtract", "96.9% individual CI", "state df = 1.90, 2.50" | Header does not say what is compared; the note reads as engine output |
| Figure 1 note | "negative modelled indirect components", "the two moderated components" | Opaque |
| Results 4.2 | "state-level CR2 clustering" (undefined), "state-qualified person clustering", "a person jackknife" | Variant list from the audit record |
| Results 4.3 | "row-averaged", "link interaction p = .329" | Shorthand |
| Results 4.4 | "paired-influence correlation" | Internal name for the correlation between the two test statistics |
| Results 4.5 | "failed its strict key-matching check because one name contained a nonbreaking space stripped by current R punctuation handling", "exploratory repair" | Debugging narrative |
| Discussion | "analytically uncertain", "lifting modelled indirect pathways", "(offset in men's total choice by other model components)" | Vague or opaque |
| Social Impact | "Automated multi-model pipelines" | Workflow term |
| Protocol Registration | "Git tag", "single dated software-verification amendment" | Acceptable in a statement, but heavy |

No internal check or claim identifiers and no formal verdict words appear in the main text or main tables.

### 1c. Where the main prose drags, repeats exhibits, or hides Results

- **Results arrive on page 3**, which meets the target. Methods opens with a housekeeping sentence on pagination instead of the study.
- **Reproduction is asserted four times**: abstract, the first paragraph of Computational Reproduction (three sentences making one point), its third paragraph, and Social Impact.
- **Table 2 sits inside the mediation subsection**, yet six of its eight rows belong to Study 1, which the reader has not yet met. Its note splits across pages 4 and 5.
- **Section 4.2** gives old and new estimates with intervals for two coefficients plus a parenthetical year-1 pair, then lists four clustering variants by name. The reader needs one sentence on what the milder variants show and why the strict variant differs.
- **Section 4.3** spends a paragraph defining quantities before any result, cites "(Table 2)" three times in one paragraph, and interrupts the narrowing result with a year-1 versus year-2 aside and two bare *p* values.
- **Section 4.5** narrates a text-encoding bug. The point a reader needs is short: the registered rebuild did not pass its own check, an exploratory repair did, and the estimates were slightly larger.
- **Results are a sequence of checks**, not yet an argument. The link from the field result (does the gap close?) to the experiment (does experience raise women's willingness more than men's?) to the mechanism (is the confidence pathway specific to women?) is left to the reader. The mediation subsection comes first, ahead of the gap it is meant to explain.
- **Discussion** opens by restating the original account and then lists what held and what did not. Two consecutive paragraphs each begin "Three ... limit(ation)s".
- **Social Impact** covers both required themes. The second paragraph repeats the reproduction result.

### 1d. Exhibit and supplement layout defects

Main text:

- Table 1 breaks across pages 2 and 3, leaving one orphan row under a repeated header.
- Table 2's note breaks across pages 4 and 5.
- Table 2's last row puts two different quantities in the "baseline" and "reanalysis" columns and relies on a "do not subtract" warning. Three rows repeat one baseline value.
- Figure 1's note is near the 80-word limit and hard to parse. Figures 1 and 2 are crisp, with no clipping or overlap.

Supplement:

- **Table S9: long target identifiers overprint the Description column** (for example the Figure 3 caption and recap rows on pages S10 and S11).
- Orphan rows: the last row of Table S9 sits alone on page S35, and the last row of Table S12 alone on page S41.
- Section B opens with a raw label: "(r anchor mode: native; reproduction scope: full)".
- Section C prose carries code-style field names ("female_gap", "ind_self", "diff_norm", "max_abs_difference", "failed_diagnostics") and Section E has "blind_to_prior = FALSE".
- Table S14 prints "0.00 [0.00, 0.00]" for the even-year model at odd years, where no estimate exists, and fills two columns with "See Fig. 2" for years 1 to 9.
- Table S21 still lists the editorial polish as "Planned (subsequent stage)".
- Table S23 runs 271 packages down a narrow single column over six pages.

## 2. Direct edit (after opening the disposition, review, audit, verdicts, paper, and sources)

### 2a. Decisions to review

1. **Table 2 lost its mediation row (eight rows to seven).** The row set the pooled self-expectations pathway beside the factorial gender difference, which are different quantities, under "baseline" and "reanalysis" headers with a "do not subtract" warning. The gender difference (the index of moderated mediation) now appears once in Results 4.1 with its interval, bound to the same saved value, and in Figure 1. The pooled pathway is in Figure 1 and Supplement Table S11. Every remaining row compares one quantity under the original model and under a reanalysis, so the headers are now "Original model, rerun (95% CI)" and "Reanalysis (95% CI)".
2. **Table 2 and Figure 2 moved.** Table 2 now sits in the field-data subsection where it is first cited, not inside the mediation subsection. Figure 2 follows Table 2 so that neither exhibit splits from its note across a page.
3. **The question-order results are reported together in 4.5.** The order split of the rating interaction moved from 4.4 to join the order split of the mediation pathway. Both answer one question (does question order matter?) and neither shows a reliable order difference.
4. **Section order kept.** Results still run mechanism, field gap, closure, experimental moderation, as the approved blueprint specifies. I added one linking sentence at the head of 4.2 and 4.4 so that the sequence reads as an argument.
5. **Abstract is 217 rendered words**, above the 160–210 aim and inside the 140–230 range. I kept the Stata-translation clause and the two percentage-point figures, which account for the excess.
6. **Three supplement helper edits in `manuscript/setup.R`** beyond the main-text tables: long target identifiers in Table S9 now wrap (zero-width spaces after underscores); the years 1–20 interaction row in Table S11 carries its *p* value, which left the main text; and the editorial polish role is no longer listed as planned in Tables S21 and S22. The diff gate, packaging, and replay roles remain "Planned" and need updating at packaging.
7. **Total length is unchanged (3,765 to 3,777 words).** The pass traded audit detail for reasoning. Cuts are listed in 2c.

### 2b. Section word counts (rendered whitespace words, from `results/prose_audit.json`)

| Section | Before (post-6B) | After | Change |
|---|---:|---:|---:|
| Preamble | 41 | 41 | 0 |
| Abstract | 213 | 217 | +4 |
| 1 Introduction | 259 | 240 | −19 |
| 2 Original Study and Registered Robustness Plan (with Table 1) | 634 | 640 | +6 |
| 3 Computational Reproduction | 182 | 172 | −10 |
| 4 Results (with Table 2 and exhibit notes) | 1,775 | 1,848 | +73 |
| 5 Discussion (with Social Impact) | 644 | 602 | −42 |
| **Methods + Computational Reproduction** | **816** | **812** | **−4** |
| **Total main text** | **3,765** | **3,777** | **+12** |

Mean sentence length is 21.6 words (was 21.8) and 10.0% of sentences exceed 35 words (was 9.4%). No paragraph exceeds 175 words. Results begin on page 3. The manuscript PDF is 8 pages (was 9).

### 2c. Cuts and Supplement demotions

Each demoted item was checked in the rendered supplement.

| Item removed from main text | Where the detail lives now |
|---|---|
| Table 2 mediation row (pooled pathway beside factorial difference) | Factorial difference in Results 4.1; pooled pathway in Figure 1 and Table S11 |
| Leave-one-candidate-out result (57 candidates, largest shift) | Supplement C, diagnostics paragraph |
| Named clustering variants (state-qualified person clustering, person jackknife) | Tables S11 and S13; main text keeps the two most informative variants |
| Four-item colleagues scale and skills-item sensitivities, named individually | Table S11 and Supplement C; main text says "two alternative scorings" |
| Second-stage gender interactions near zero | Supplement C, diagnostics paragraph |
| Year-1 to year-2 widening of the fitted gap (two values) | Table S14; main text keeps the point that steady decline is a stronger claim |
| Years 1–20 interaction *p* value | Table S11 (added to the row label) |
| Nonbreaking-space cause of the failed panel rebuild | Supplement C and D; main text states that the registered rebuild failed its check and that the repair is exploratory |
| Share of secretary-of-state opportunities among women | Table S12 |
| Missing identifying fields listed one by one (Discussion) | Table S3 |
| Study 2 marginal choice interaction in Methods | Stated once, in Results 4.4 |
| Audit inventories in the Introduction and Methods | Supplement Sections A–F, each still cited from the main text |
| Second and third statements that all estimates reproduced | Stated once in Computational Reproduction and once, as a safeguard, in Social Impact |

Reasoning restored or added, kept to one clause or sentence each:

- 4.1: why a pooled comparison cannot show a women-specific pathway, and why a difference in significance is not a test.
- 4.2: why the field pattern matters once the mechanism is not shown to be specific to women; why officeholders in one state are unlikely to be independent; why intervals widen although standard errors barely change.
- 4.3: why overlapping intervals do not test closure; which of the three models changes only the curve.
- 4.4: why the experiment is a second test of closure; "the criterion changed, not the estimate".
- 4.5: why choosing first matters (the expectation questions cannot have prompted the choice); the two free-text coders are identified as language models.
- Discussion: opens with what the evidence changes relative to the ambition literature. The two "Three limitations" lists are one paragraph.

Exhibit changes:

- **Table 1:** plain wording in six cells (no "early-bird", "at-means bands", or "correlation-calibrated"); reanalysis names unchanged, so the Supplement crosswalk still matches. The table now fits on page 2. Note: 48 words.
- **Figure 1 note:** rewritten around what each panel compares and what the sign means; 74 words.
- **Table 2:** seven rows, truthful headers, plain row labels, new title. Note: 79 words, on the same page as the table.
- **Figure 2:** unchanged apart from position.

Supplement prose: the raw "r anchor mode" label, code-style field names in Section C, and "blind_to_prior = FALSE" are reworded with their bound values kept. The Table S14 title explains the "0.00 [0.00, 0.00]" cells.

### 2d. Verification

- `verify_render.py --study .`: all six outputs verified, 364 manuscript numeric tokens.
- `audit_prose.py`: 0 hard failures. Two advisories remain, both dense-number paragraphs: the office-specific-curves paragraph (two estimates with intervals that appear in no exhibit) and the Table 2 note (sample sizes and degrees of freedom). I kept both.
- `verdict_engine.py verdicts --study . --check`: passed.
- Visual check of all 8 manuscript pages and supplement pages S10–S11 at 60–75 dpi: no clipped or overlapping exhibits; no table or note splits across pages in the main text; Table S9 identifiers wrap inside their column. Temporary PNGs deleted.
- No file under `analysis/`, `protocol/`, or packaging was edited. `results/prose_audit.json` and `results/render_receipt.json` were rewritten by the commands above.

### 2e. Claims Ledger Verification Table

| # | Invariant | Location after polish | Status |
|---|---|---|---|
| 1 | Reproduction from the authors' R scripts and an independent re-implementation; no coding error affecting a focal result; Stata script translated; unseeded bootstrap agrees within Monte Carlo error; independent code ran on released cleaned datasets and inherits upstream construction | Computational Reproduction, both paragraphs; Abstract (reproduction and translation) | Intact |
| 2 | Early-career gap and steeper slopes through year 9 under person clustering and office-specific curves; small-sample state clustering widens every focal interval across zero; wide intervals not read as no gap; no claim about within-state correlation or leverage | Results 4.2, all four paragraphs; Figure 2; Table 2 rows 1–2; Abstract; Social Impact | Intact. The leave-one-candidate-out result moved to Supplement C, so no leverage claim remains in the main text |
| 3 | Probability-scale early gap persists; narrowing uncertain under the spline (curve only), years 1–20 (estimation and averaging), and even-year fixed effects (sample and controls); narrowing distinguished from steady decline or equality; women remain in the panel after year 20 | Results 4.3; Table 2 rows 3–6 and note | Intact |
| 4 | Low-tenure deficit on both correlated outcomes from the same respondents; simultaneous inference moves the unchanged rating interaction just across zero; interaction defined as tenure raising willingness more for women | Results 4.4; Table 2 row 7 and note; Discussion paragraph 1 | Intact |
| 5 | Pooled comparison: direct test confirms the larger self-expectations pathway; factorial model with common second-stage slopes: negative for both genders, gender difference and moderated pathway difference uncertain | Results 4.1; Figure 1; Abstract | Intact |
| 6 | Mediation estimates are model-based associations (beliefs self-reported, some after choosing); credit to the authors for rising self-expectations in both genders; men's uncertain overall shift kept distinct from their modelled pathway | Results 4.1 last paragraph; Abstract; Discussion paragraphs 2–3 | Intact |
| 7 | Conditional: zero-service coefficients identified as outside observed experience; Table 2 baselines labelled as reruns; pooled and factorial quantities distinguished and not subtracted; sample differences retained | Results 4.2 paragraph 1; Table 2 row labels ("at 0 years") and note; Results 4.1 last paragraph | Intact. The mediation comparison left Table 2, and its qualifier travels with it in 4.1 |

### 2f. Not fixed

- Supplement Table S9 ends with one row alone on page S35, and Table S12 with one row alone on page S41.
- Table S23 lists 271 packages in a narrow column over six pages.
- Table S14 fills two columns with "See Fig. 2" for years 1 to 9.
- The author affiliation line reads "Automated Multi-Model Robustness Reproduction Pipeline". It is front matter and I left it.

STATUS: ok

## 3. Post-6D micro-fix (1 item)

**Introduction, paragraph 2, `manuscript/manuscript.qmd:27`.** In the list of assumptions that neither the article nor Akhtar & Seri (2026) tested, "moderation on either of two equally preregistered outcomes" now reads "whether moderation survives simultaneous inference across the two equally preregistered outcomes". Wald et al. tested both interactions (p. 1300; rating *p* = .032, choice *p* = .064), so the untested step is the joint inference, as Results 4.4 and Table S9 report. No other sentence or file was edited.

Verification after the fix:

- `verify_render.py --study .`: all six outputs verified, 364 manuscript numeric tokens.
- `audit_prose.py`: 0 hard failures; the same two dense-number advisories.
- `verdict_engine.py verdicts --study . --check`: passed.
- Visual check of manuscript PDF page 1, standalone and in the combined PDF: the sentence reflows by a few words within its paragraph, with no clipping or overlap. Page 1 ends at the same point, Table 1 still fits on page 2, and the extracted text of pages 2–8 is identical to the 6C render. Temporary PNGs deleted.

STATUS: ok
