# 6C Editorial Polish — xiang-2025-ps

## 1. Phase 1 — Cold read (post-6B rendered PDFs and `rubrics/style_and_editorial.md` only)

Read before opening any disposition, review, audit, or source file: `manuscript/rendered/manuscript.pdf` (9 pp.) and `manuscript/rendered/supplement.pdf` (39 pp.), every page inspected as a page image.

### (a) Abstract, one reading

- **What was compared.** Two ways of predicting the ninth ball after an eight-ball bingo sequence, a percentage probability and a red-or-blue choice, given by separate groups of US online workers at equal odds, unequal odds, and on "designed" sequences.
- **What we now know.** The published statistics reproduce from the authors' scripts. Once a stable colour preference is separated from the reversal bias, unequal-odds probability judgements show a small gambler's fallacy and choices a larger one. The absence of a fallacy at equal odds is not established, and the designed-versus-random contrast is not resolved.
- **Key limit.** Formats were collected in separate, non-randomised cohorts and response-quality logs are unreleased, so the data cannot say where the fallacy originates.
- **Assessment against §1.2.** The central finding and the limit survive one reading, but the abstract reads as a numbered result list rather than an argument:
  - "Our registered reanalyses revise three conclusions" is followed by four findings, and the third does not revise anything (it agrees with the authors that sampling fails to rebuild choices).
  - The third item is audit detail in workflow language: "optional-stopping setting", "failed a simulation-mean check", "the all-settings claim". A neighbouring-field reader cannot decode it.
  - "an informed replication prior leaves absence unproven" assumes the reader knows the original absence claim rested on a Bayes factor and what a prior does to it.
  - "−2.74 percentage points below the true rate" states the direction twice (minus sign plus "below").
  - "designed sequences" is never explained (non-random sequences taken from an earlier study).
  - The enrolment-count caveat occupies a clause although it changes no conclusion.

### (b) Pipeline-language leaks (would a JPSP/NHB reader recognise the phrase?)

| Location | Phrase | Problem |
|---|---|---|
| Abstract | "simulation-mean check", "all-settings claim", "optional-stopping setting" | Workflow labels |
| Comp. Reproduction | "88 of 88 computable prespecified focal targets", "focal target tally", "focal targets within tolerance", "pinned R 4.5.3 environment" | Concordance bookkeeping vocabulary |
| Comp. Reproduction | "one minor Monte Carlo deviation on an Experiment 2b credible-interval bound" | Record-precision non-event narrated in main text |
| §4.1 | "colour-cell deviations", "the 40% cell", "by algebraic identity", "critique-informed" (five uses across Results) | Internal shorthand; the blinding label recurs as a tag |
| §4.4 | "ineligible for formal scoring", "rendered the setting ineligible", "restoring eligibility", "the registered all-settings conclusion", "bootstrap interval passed our precision criterion", "analytical-expectation check", "locked seed stream", "trial-weighted re-implementation", "optional-stopping leads", "eligible settings" | Scoring-engine and gate vocabulary; the paragraph narrates the audit rather than the finding |
| §4.5 | "locked breakpoint", "knot-sensitive" | "locked" is workflow language |
| Discussion | "narrowly tripped our simulation-mean check" | Workflow label |
| Methods | "Citations refer to journal pages 451–464 (PDF pages 1–14 in Supplement Section A)" | Record-keeping note in main prose |

Citation rendering defects that read as machine output: "Xiang et al. (2025) (p. 458)", "(Jeffreys (1961); Lee & Wagenmakers (2014))", "($k = 1$; Vul et al. (2014))", "(…Experiment 2; van den Berg et al. (2026); Choi & DeKay (2026))". "BF10 > 1,000" appears unsubscripted in prose, Table 2, and the Figure 2 note beside subscripted BF₁₀.

### (c) Where main prose drags, repeats exhibits, or buries Results

- **Pacing is good up to Results** (first Result on p. 3). Methods is dense but short.
- **§4.1** opens with the behavioural rationale, which works, but the result paragraph then quotes the two headline means, a replication-prior Bayes factor that differs from the default-prior value in Table 2 without saying why, and an exploratory minority-run check with a full interval. The two qualifiers ("Two caveats qualify that revision") are the strongest part and should stay.
- **§4.3** has the right order (reproduce, median wording, missing Bayes factor, mechanism), but the "Follow-up comparisons" paragraph strings three checks and several intervals together without saying what question they jointly answer.
- **§4.4 is the weakest section.** It opens with a 130-word description of what the authors plotted before stating any finding, places the mathematical correction second, and spends its closing paragraph on the diagnostic failure. A reader has to reconstruct the argument: (i) the authors' "infinite-sample" cutoff is not the limit of their own model; (ii) with the correct limit the pattern of misfit reverses across colours; (iii) no setting reproduces choices in every condition; (iv) one setting is unverified. The half-page blank on p. 5 follows this section's first paragraph.
- **§4.5** carries a three-part heading and two low-stakes secondary checks (U-shape and longer streaks). The U-shape passage recites four slope intervals; the longer-streak paragraph is the more consequential of the two because it qualifies the Experiment 3 result.
- **Repetition across sections.** The unreleased-log and unincentivised-slider caveats appear in the abstract, §4.2, and twice in the Discussion; the separate-cohort caveat appears in the abstract, §4.3, §4.4, and the Discussion. "Small but decisive" is used in both Results and Discussion.
- **Discussion** opens with interpretation, as required, and Social Impact covers both stakes and AI-reproduction risk. The third Discussion paragraph partly re-lists Results caveats.

### (d) Exhibit and supplement layout defects

Main text:
- **Figure 1 note splits across pp. 3–4**; the last two lines sit alone at the top of p. 4.
- **Half a page of white space on p. 5** after the first §4.4 paragraph, because Figure 2 floats to p. 6.
- **Table 2:** "1.80 × 10¹¹" and "(Welch p = .078)" break across lines; "BF10 > 1,000" is unsubscripted; the superscript "a" footnote marker is easy to miss.
- **Figure 2:** the axis title "k" floats mid-axis without a descriptive label; the legend is clear.
- Table 1 is clean and plain-English.

Supplement:
- **Near-empty portrait pages** S20, S28, S32, and S35: a short section introduction is stranded before a landscape table.
- **Table S7:** the last column is so narrow that five identical cells each run to seven lines.
- **Table S8:** the first column wraps "Paper vs. original R code" over three lines while the numeric columns have room to spare.
- **Table S12:** the two Wilcoxon *p* values (.027, .021) render in oversized bold.
- **Table S9:** doubled stop in the attributed-cause cells ("records.; The recode…").
- **Table S3:** sentence fragments capitalised after semicolons ("; Whether slider reports…").
- **Table S19:** stage statuses for later steps read "Scheduled" (bound to pipeline state, expected at this stage).
- Landscape tables otherwise read cleanly; S-numbering and S-pagination are in place.

## 2. Phase 2 — Direct subtractive edit

Sources opened for this phase: `review/editorial/round1_disposition.md` (Claims Ledger `#1`–`#8`), `review/editorial/round1_review.md` (CUT nominations `E25`–`E28`), `results/prose_audit.json`, `results/verdicts.json`, `intake/paper.pdf`, and the Quarto sources. Files edited: `manuscript/manuscript.qmd` (Abstract to Social Impact; title, Statements, and References untouched), `manuscript/supplement.qmd`, and `manuscript/report_helpers.R` (table wording and display helpers only). Nothing under `analysis/`, `results/` (other than the two tool-written receipts), `protocol/`, or the packaging files was edited. Every empirical value in the manuscript remains a bound inline expression; no digit was hand-typed.

### Editorial choices that change emphasis (for the 6D gate)

1. **Abstract rebuilt as a question-led argument (Style D, 213 words).** It now carries one bound pair of numbers (the two colour-averaged means). The designed-versus-random contrast and the detail of the unverified sampling setting are no longer in the abstract; the body keeps both, and the abstract's sampling sentence is bounded to "every setting we could verify".
2. **§4.4 gains one interpretive step that 6B did not state in prose:** in Experiment 2 the misfit moves from the minority colour (few samples) to the majority colour (stopping thresholds of 10 and above), so correcting the infinite-sample limit changes which colour appears to be the problem. All four supporting values are bound to saved per-condition results already reported in Table S11; the sentence is description, not a new analysis. It should receive an accuracy read at 6D.
3. **"Inconclusive"/"non-discriminating" replaced by "anecdotal"** for Bayes factors between 1/3 and 3, defined once in Methods with the Jeffreys and Lee and Wagenmakers citations already in the bibliography.
4. **Table 2 moved** from §4.3 to the end of §4.1, where it is first needed; §4.2 and §4.3 now point to it instead of repeating its values.
5. **The two-lines U-shape check is one sentence** in §4.5 with its limits attached ("Bayesian", sparse rising arm, breakpoint-sensitive); slopes, trial counts, and the breakpoint sensitivity are in Supplement Section C.
6. **The two misprints left the main text** (one clause and a pointer remain in §3); the detail is a new paragraph in Supplement Section B.

### Structure after polish

- **Abstract:** question, design, original conclusion, what reproduces, the unequal-odds revision, the equal-odds and sampling results, and the cohort limit.
- **Introduction (3 paragraphs):** theory at stake, the three prior critiques, the remaining analytic choices.
- **Methods (3 paragraphs + Table 1):** design; measures, original tests, and the authors' own caveats; planning, disclosure, and evidence thresholds.
- **Computational Reproduction (3 short paragraphs).**
- **Results, five question-headed subsections:** 4.1 unequal-odds judgements and choices (Figure 1, Table 2); 4.2 equal odds; 4.3 designed sequences; 4.4 sampling (Figure 2); 4.5 longer streaks. Each opens with the original claim or rationale and closes with what the reanalysis leaves standing.
- **Discussion (3 paragraphs):** theoretical interpretation first, then limits of the original design, then limits of the reanalyses and the design that would settle the question. **Social Impact (2 paragraphs):** real-world stakes, then risks and limits of automated reproduction.

## 3. Word counts before and after

Whitespace words in `manuscript/rendered/manuscript.html` from `results/prose_audit.json` (Statements and References excluded). "Before" is the committed post-6B audit.

| Section | Before (post-6B) | After 6C |
|---|---:|---:|
| Title block | 37 | 37 |
| Abstract | 216 | 213 |
| 1 Introduction | 257 | 247 |
| 2 Original Study and Registered Robustness Plan | 691 | 665 |
| 3 Computational Reproduction | 212 | 166 |
| 4 Results | 1,980 | 1,994 |
| 5 Discussion (incl. 5.1 Social Impact) | 470 | 453 |
| **Main text total** | **3,880** | **3,792** |
| Methods + Computational Reproduction (limit 1,000) | 903 | 831 |
| Share of words before Results | 29.9% | 28.4% |

| Readability advisory | Before | After |
|---|---:|---:|
| Mean sentence length (words; advisory 24) | 23.4 | 21.1 |
| Sentences over 35 words (advisory 12%) | 11.5% | 1.4% |
| Sentences with two or more parentheticals | 13 | 7 |
| Longest paragraph (words; advisory 175) | 174 | 172 |
| Exhibit notes over 80 words | 0 | 0 |
| Internal IDs / scoring labels in main tables | 0 / 0 | 0 / 0 |
| Audit soft findings | 8 | 2 |
| Pages: main / supplement / combined | 9 / 39 / 48 | 8 / 34 / 42 |

The post-6B total was 80 words above the 3,000–3,800 target; it is now inside it. The edit was mainly a rewrite for argument and density, not for length. Results did not shrink: recited intervals and diagnostic detail were removed, and the freed space went to the behavioural rationale in §4.1, the prior explanation in §4.2, and the misfit pattern in §4.4. Results begins on p. 3.

## 4. Cuts and Supplement demotions

| Item | Where it was | Where it is now |
|---|---|---|
| Replication-prior Bayes factor for the Experiment 2a common component | §4.1 | Supplement Section C; §4.1 says "strongly supported under both the default prior (Table 2) and the informed prior" |
| Eight-ball minority-run trial counts and interval (exploratory) | §4.1 | Supplement Section D (Table S14); one-clause pointer, labelled exploratory |
| Exact-sequence regression estimate and trial-order interaction | §4.3 | Supplement Section C; one sentence keeps the two as distinct comparisons |
| Tie-draw 95% range, bootstrap-precision detail | §4.4 | Supplement Section C (Table S11 and text) |
| Seed-stream detail of the exploratory re-implementation | §4.4 | Supplement Section D |
| Two-lines slopes, upper-arm trial counts, breakpoint sensitivity | §4.5 | Supplement Section C, with a new closing sentence there summarising the limits |
| Two misprints (sign in the article's Table 1; "eight trials") | §3 | Supplement Section B (new paragraph after Table S8); one-clause pointer in §3 |
| Pinned R version | §3 | Already in Supplement Sections B and F |
| Slider caveat in §4.2; duplicate cohort and response-quality caveats in Discussion | §4.2, §5 | Stated once each: slider in Methods and Discussion ¶2; response quality in §4.2 and Discussion ¶2 |
| Duplicate per-colour calibration qualifier and list of critique-informed checks | §5 | Deleted (qualifier stays in §4.1; list is Table 1's † markers) |
| Designed-versus-random contrast; unverified-setting detail | Abstract | Body only (§4.3, §4.4) |
| Prose recitation of Table 2 and Figure 2 values | §4.1–§4.4 | Deleted; the text cites the exhibit and gives only values the exhibits do not show |

Pipeline vocabulary removed from main prose and main tables: "focal targets", "eligible/ineligible for formal scoring", "locked seed stream", "locked breakpoint", "analytical-expectation check", "critique-informed", "colour-cell", "optional-stopping leads", "non-discriminating", and the "oriented" Bayes-factor label. Check identifiers appear only in the Supplement.

## 5. Layout

Fixed:
- **Figure 1 and Figure 2** each sit with their full note on one page; the half-page gap before Figure 2 is gone.
- **Table 2:** Bayes-factor and *p* expressions no longer break mid-expression; "BF₁₀ > 1,000" is subscripted.
- **Supplement, four near-empty portrait pages removed:** the headings and introductions of Sections C–F now sit on the preceding landscape page in a 17 cm text block.
- **Table S7:** the repeated seven-line cell shortened. **Table S8:** shorter row labels, kept on one page with the misprint paragraph beneath it. **Table S9:** doubled stop removed. **Table S12:** Wilcoxon *p* values no longer render as headings. **Table S16:** no longer splits across pages.

Not fixed (outside 6C's edit scope):
- **Figure 2's bare "k" axis title** is drawn by the figure script under `analysis/`; the note defines *k*.
- **Table S3's capitalised fragments after semicolons** come from `results/verdicts.json` through the shared `quarto_helpers.R`.
- **Table S19 "Scheduled" statuses** for later stages are bound to pipeline state and will update.
- Two audit advisories remain: the word "Robust" in the Supplement's decision-rule list (the registered label), and the numerically dense first Methods paragraph (design facts).

## 6. Claims Ledger Verification Table

Checked against the final rendered `manuscript.pdf` and `supplement.pdf`.

| # | Invariant (short form) | Location after polish | Status |
|---|---|---|---|
| `#1` | Colour averaging exposes a small, strongly supported fallacy in Experiment 2a judgements (building on prior critiques); it tests reversal, not per-colour calibration; evidence for compression is weak | Abstract; §4.1 ¶1–3; Figure 1 and note; Table 2; Discussion ¶1 | Intact. Both qualifiers are in §4.1 ¶3 ("Two qualifications apply") |
| `#2` | Large choice fallacies in Experiments 1b and 2b; majority-colour preference "consistent with, though not proof of" maximising inflates the minority shortfall and masks the majority reversal | §4.1 ¶4; Figure 1; Table 2; Abstract (Experiment 2b mean) | Intact |
| `#3` | Informed prior leaves equal-odds absence unproven without supporting a fallacy; unreleased response-quality records and the unincentivised slider limit inference | Abstract; §4.2 ¶1–2 (prior, response quality); Table 2; Methods ¶2 and Discussion ¶2 (slider) | Intact. The slider caveat moved out of §4.2 and is stated in Methods and Discussion |
| `#4` | Experiment 3 reproduces with a much smaller sample median; the authors' Bayesian *t* test leaves the unregistered contrast unresolved; cohorts confound sequence type | §4.3 ¶1–3; Table 2; Discussion ¶2 | Intact. No longer in the abstract |
| `#5` | Credit for the authors' visual checks; p. 454 limit error; strong mismatch in every verified setting; the *k* = 5 Experiment 2 setting fails its check and leaves the all-settings claim unresolved; a mismatch would not establish a decision-stage origin | §4.4 ¶1–3; Figure 2 and note; Abstract ("every setting we could verify"); Discussion ¶1 and ¶3 | Intact |
| `#6` | All computable checked statistics reproduce; coverage partial (unreleased logs); critique availability distinguished from reliance; external review's access disclosed once; exploratory work separated; human sign-off pending | §3 ¶1–2; Methods ¶3; Table 1 († markers); §5.1 ¶2; Statements (unchanged) | Intact. The access disclosure appears once, in Methods ¶3 |
| `#7` | Conditional: follow-up comparisons keep distinct estimands and samples | §4.3 ¶3 (streak reweighting, with Table 2; exact-sequence regression and trial-order test named as separate comparisons); numbers in Supplement Section C | Intact; qualifier travels with each comparison |
| `#8` | Conditional: two-lines limits; streak-of-two-or-more limits; eight-ball and *k* = 5 re-implementation labelled exploratory | §4.5 ¶2 (two-lines: "Bayesian", sparse, breakpoint-sensitive); §4.5 ¶1–2 (excluded Experiment 2 participants; Bayes factors versus Wilcoxon; Experiment 3 "down from strong evidence"); §4.1 ¶4 ("exploratory check"); §4.4 ¶3 ("consistent with simulation noise but neither demonstrates it nor reinstates the setting"); detail in Supplement Sections C and D | Intact; each qualifier travels with its comparison |

## 7. Verification

Run from the study directory after the final edit:

- `verify_render.py --study .` — exit 0: "Verified 6 output(s) and 418 manuscript numeric tokens".
- `audit_prose.py --study . --rendered manuscript/rendered/manuscript.html --rendered manuscript/rendered/supplement.html --verdicts results/verdicts.json --out results/prose_audit.json` — exit 0: 0 hard failures, 2 soft findings (listed in Section 5).
- `verdict_engine.py verdicts --study . --check` — exit 0; `results/verdicts.json` unchanged.
- All 8 main-text pages and every changed supplement page (Sections B–F openings, Tables S7–S9, S12, S13, S15–S19) were rasterised and inspected: no clipped, overlapping, or split exhibits. Temporary images were deleted.

## 8. Post-6D micro-fix

One item from `review/editorial/final_gate.md` (Ledger `#4`), and nothing else, was changed.

| Location | Rendered text before | Rendered text after |
|---|---|---|
| `manuscript/manuscript.qmd` line 99, §4.3 ¶2, PDF p. 5 | "The authors' own Bayesian two-sample *t* test gives only anecdotal evidence for a mean difference of −1.12 percentage points (Table 2)." | "The observed mean difference was −1.12 percentage points, but the authors' own Bayesian two-sample *t* test weakly favours equal means (Table 2)." |

The earlier wording read as weak evidence *for* a difference. The saved Bayes factor is BF₁₀ = 0.56 (`results/tier1/T1-04.json`, `cells.exp3_vs_exp1a.alternative.bf10`), which weakly favours equal means, as Table 2 and Supplement Section C already report. The sentence now separates the estimate from the test. The inline binding for the mean difference (`t1_val("T1-04", "exp3_vs_exp1a", "alternative", "mean")`), the `@tbl-results` cross-reference, and the paragraph's `allow-num` comment are unchanged. The next sentence, that the claim remains unresolved, stands as written. Ledger `#4` stays intact.

Verification after the micro-fix, run from the study directory:

- `verify_render.py --study .` — exit 0: "Verified 6 output(s) and 418 manuscript numeric tokens". The new sentence is present in `manuscript.html`, `manuscript.docx`, `manuscript.pdf` and `manuscript_with_supplement.pdf`; the old one is absent.
- `audit_prose.py --study . --rendered manuscript/rendered/manuscript.html --rendered manuscript/rendered/supplement.html --verdicts results/verdicts.json --out results/prose_audit.json` — exit 0: 0 hard failures, 2 soft findings (the two advisories in Section 5).
- `verdict_engine.py verdicts --study . --check` — exit 0; `results/verdicts.json` unchanged.
- Page counts are unchanged at 8 / 34 / 42. PDF p. 5 was rasterised and inspected, with pp. 4 and 6 checked for reflow: the paragraph runs to five lines, Figure 2 stays on p. 5 with its full note, and nothing is clipped or overlapping. Temporary images were deleted.
