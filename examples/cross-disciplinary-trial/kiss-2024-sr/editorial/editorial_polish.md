# Step 6C — Direct Subtractive Editorial Polish: kiss-2024-sr

**Outcome.** Main text is 3,777 whitespace words (target 3,000–3,800), Methods plus Computational Reproduction 880 (cap 1,000), abstract 210 words, and Results now open on p. 3 with Figure 1. All seven Claims Ledger entries are intact. `verify_render.py`, `audit_prose.py` (0 hard failures) and `verdict_engine.py verdicts --check` pass. Nothing is committed.

**Decisions to review**

1. **Table 2 became two tables.** The 16-row mixed-unit table is now Table 2 (reaction-time summaries, 7 rows, milliseconds) and Table 3 (lagged relationships, 5 rows), each beside its prose. The four first-session and crossover rows moved to Supplement Table S10; the task-focus estimates they carried are bound in one sentence of Section 4.3. Reason: the old table broke across pages and mixed four quantity types in one column.
2. **Results reordered around one question.** Section 4.1 now covers all six outcomes under the participant-varying model (what held, what held in one setting, what became uncertain), followed by reaction-time summaries, session order, indirect effects and causal order. Reason: one model change was previously spread over three sections.
3. **Word count is flat, not lower** (3,764 before, 3,777 after). Recitation of exhibits was cut and the space reused for the reasoning the rubric asks for: why participant-level modelling matters, why balance makes the period shift harmless, and what the two "novel" original findings have in common.
4. **Abstract limit changed.** The closing limit is now the recording order of ratings (association, not a causal chain). Unverified playback and carryover remain in Methods, Section 4.3 and Discussion.
5. **One sentence on the limits of this reproduction returned to the Discussion** (13 words). Step 6A's cut `E26` removed a 44-word version; the rubric asks the Discussion to cover both the original study and the reproduction.
6. **Layout rules added in `manuscript.qmd`.** A raw Typst block keeps each exhibit with its note and keeps the three short main-text tables on one page; Figures 1 and 2 render at 88% and 92% width so that no exhibit is split and no page has a large gap. `_quarto.yml` is unchanged.
7. **Section 2 heading and figure legends retained.** The heading is the template's; the figures are generated under `analysis/`, which this step may not edit, so their legend labels are decoded in the notes instead.

## 1. Phase 1 — Cold read (rendered PDFs and `rubrics/style_and_editorial.md` only)

Read before opening the disposition, the review, the audit dashboard or the Quarto sources. Basis: `manuscript/rendered/manuscript.pdf` (10 pages) and `supplement.pdf` (50 pages), rasterised in `/tmp/kiss6c`.

### 1a. Abstract after one reading (209 rendered words)

- **What was compared.** Self-selected music against relative silence (Experiment 1) and music over continuous office noise against office noise alone (Experiment 2), in habitual background-music listeners doing a vigilance task at home.
- **What we now know.** Once music's effect is allowed to differ between participants, higher mood, higher self-rated alertness and less mind-wandering hold in both experiments. Faster responding and more external distraction become uncertain, and task-focus holds only against office noise. Most indirect effects through mood survive.
- **Key limit.** Ratings were concurrent and playback was unverified, so causal mediation and carryover are untested.

The spine is recoverable, but the abstract does not stand cleanly on one reading:

1. Sentence 3 lists seven original outcomes plus "mood-before-alertness mediation", so the question is buried under an inventory.
2. It never says why modelling differences between participants matters. A reader from a neighbouring field needs the reason (many trials from one person are not independent evidence) to see why intervals widen.
3. The reaction-time sentence carries four quantities, a fold-change and a bracketed interval introduced by "e.g.". §1.2 asks for roughly one comparison.
4. "Matched within tolerance", "mood-first statistical indirect effects", "participant-level resampling" and "carryover" are unexplained technical labels.
5. "Wide interval" is not turned into the inference a reader should draw (neither a speed benefit nor its absence is shown).

Title (18 words): declarative, finding-first and scoped to habitual listeners. Retain.

### 1b. Pipeline-language leaks ("would a JPSP/NHB reader recognise this phrase?")

| Location | Phrase | Problem |
|---|---|---|
| Methods ¶3 | "paper-only external review", "the three suggestions from those stages" | Workflow narration; the access disclosure needs one plain sentence. |
| Methods ¶3, Table 1 note | "identifier crosswalk" (twice) | Internal term, and a duplicated pointer. |
| Table 1, Role | "Primary reanalysis / Diagnostic" | Hybrid scoring label. |
| Computational Reproduction ¶1 | "focal reported values", "computable targets", "within tolerance", "printed-precision and Monte Carlo tolerance partitions", "continuous and mediation targets" | Audit vocabulary. |
| Computational Reproduction ¶3 | "registered no-time logit and linear baselines", "reconstructed pooled row-bootstrap baseline", "retrospective check of the time-on-task covariate" | Opaque without the workflow; the paper's densest sentence. |
| Results 4.1 | "original-style random-intercept model", "participant-varying 95% interval", "lower limit −0.0002 log-odds" | Coined labels; four-decimal bookkeeping. |
| Results throughout | "jackknife" and "leave-one-participant-out" used interchangeably | Two names for one check. |
| Results 4.2–4.3 | "session-period-adjusted models", "all six contrasts", "all twelve music contrasts", "twelve first-session comparisons" | Cell-count bookkeeping. |
| Results 4.4 | "8 of twelve", "5 of six", "all 6 mood-first serial paths" | Scorecard tallies; mixed digits and words. |
| Results 4.4–4.5, Discussion | "post-treatment subsetting by reported state", "outcome-selected mediation subsets", "probe-row reaction times", "the untestable claim that alertness-first effects are absent" | Cryptic shorthand. |
| Table 2 | "paired participant scale", "Forward lag" / "Reverse lag", "ms equivalent" | Internal row labels. |
| Figure 2 legend | "Pooled, rows", "Pooled, participants", "Within-person, participants", "Rating categories, participants" | Not decoded in the note. |
| Section 2 heading | "Original Study and Registered Robustness Plan" | Reads as a pipeline stage. |

Formal verdict words and internal check or claim identifiers do not appear in main prose or main tables.

### 1c. Where the main text drags, repeats exhibits, or buries Results

- **Results arrive on p. 4.** Methods and Computational Reproduction fill pp. 2–3, and Figure 1 floats to p. 4, leaving half of p. 3 blank. Target is p. 2–3.
- **Introduction.** ¶2 does Methods work with page locators; the closing sentence lists five reanalysis families that Table 1 presents again.
- **Methods ¶3.** Two closing sentences are pointers that the Table 1 note repeats.
- **Computational Reproduction.** Leads with what was unavailable, not with whether the claims reproduced. The degrees-of-freedom example and the exclusion-count arithmetic are record precision. The closing "baselines" sentence is audit machinery between the reader and Results.
- **Results 4.1–4.3 split one question into three.** A single model change (letting music's effect vary across people) sorts six outcomes into "holds", "holds in one setting" and "uncertain", yet that result is spread over three sections, with the weakest outcomes first and the robust ones second. 4.2 is two short paragraphs reciting Figure 1 values.
- **4.1 ¶2** walks through all seven reaction-time rows of Table 2. **4.1 ¶4** (distraction at low alertness) opens "Furthermore, although … indeed" and its point arrives late.
- **4.3** mixes the task-focus result with the crossover checks; the period paragraph recites slowing values without saying why balance makes them harmless.
- **4.4** counts paths and then enumerates them, duplicating Figure 2, without saying what resampling participants changes or why.
- **4.5** ¶1 packs printed and reconstructed values and page locators into one parenthesis; the final sentence exceeds 60 words.
- **Discussion.** ¶1 sentences 2–3 recap Results a fourth time. ¶2 opens with a 65-word sentence. The limitations paragraph covers only the original study, not this reproduction.
- **Social Impact.** Both required halves are present; the first ends by restating results.

### 1d. Exhibit and supplement layout defects

Main text:

- Table 2 has 16 rows over three topics and breaks across pp. 5–6 after seven rows.
- "(1,000/RT" in 4.1 renders in code font; three narrative citations sit inside parentheses, giving doubled brackets.
- Figure 2's note does not define its four markers; Figure 1's legend says "Jackknife interval" where prose says "leave-one-participant-out".
- Table 1 row spacing is uneven where cells wrap to three lines (cosmetic).
- Figures 1 and 2 are crisp, with no clipping or overlap.

Supplement:

- S-pagination, S-numbering and landscape wide tables are in place; nothing is clipped.
- Table S9 runs about 21 landscape pages, each row led by a `snake_case` target identifier in code font.
- Table S10 uses undeclared abbreviations ("e1 mw", "e1 ed") in its comparison column.
- Table S12 uses ASCII "<=".
- Table S23 shows stage statuses "In progress (drafting)" and "Scheduled (post-draft)".
- Section A and B prose carries raw configuration keys in code font (`cell_logic: all`, `anchor_mode: methods_recode`, `reproduction_scope: full`).
- Supplement tables carry no notes.

## 2. Phase 2 — What changed

### 2a. Section word counts (rendered HTML, `audit_prose.py`, whitespace words)

| Section | Post-6B | Post-6C | Delta |
|---|---:|---:|---:|
| Preamble | 39 | 39 | 0 |
| Abstract | 209 | 210 | +1 |
| 1 Introduction | 308 | 292 | −16 |
| 2 Original Study and Registered Robustness Plan (incl. Table 1) | 605 | 581 | −24 |
| 3 Computational Reproduction | 287 | 299 | +12 |
| 4 Results (incl. tables and notes) | 1,811 | 1,818 | +7 |
| 5 Discussion (incl. Social Impact and Responsibility) | 488 | 521 | +33 |
| **Total main text** | **3,764** | **3,777** | **+13** |
| **Methods + Computational Reproduction** | **892** | **880** | **−12** |

| Dashboard measure | Post-6B | Post-6C |
|---|---:|---:|
| Pre-Results share | 31.9% | 31.0% |
| Mean sentence length (words) | 22.6 | 21.4 |
| Sentences over 35 words | 9.8% | 9.0% |
| Longest prose paragraph (words) | 161 | 151 |
| Sentences with several parentheses | 9 | 5 |
| Exhibit notes over 80 words | 0 | 0 |
| Internal IDs or taxonomy terms in main tables | 0 | 0 |
| Manuscript PDF pages | 10 | 9 |
| Page on which Results start | 4 | 3 |

The dashboard's remaining soft findings are ten advisories on the word "mixed", all in the statistical sense ("mixed models").

### 2b. Rewrites, by section

- **Abstract.** Rebuilt around the question (do the conclusions hold when listeners, not single responses, are the unit of evidence?). The inventory of seven outcomes became one sentence; the reason for participant-level modelling is stated; the reaction-time result keeps two estimates and one fold-change and states the inference (neither a benefit nor its absence); the bracketed interval and "within tolerance" are gone.
- **Introduction.** The rationale now says why dense repeated measures matter before citing the Methods locators. The closing list of five reanalysis families was replaced by the two questions the reanalyses answer.
- **Methods.** The access disclosure is one plain sentence. A sentence states that no smallest effect size of interest exists, so intervals are read directly. Duplicate supplement pointers were merged. Table 1 roles read "Primary", "Diagnostic" and "Sensitivity"; its note explains them in one sentence.
- **Computational Reproduction.** Leads with what reproduced (directions) and what did not (fewer than half of printed statistics). The three unresolved discrepancies are named once. The baseline sentence is rewritten in plain terms and tied to why it is needed: the discrepancies do not reveal how the unpublished models treated between-participant variation.
- **Results.** A two-sentence opening gives the logic of the main comparison. Section 4.1 reports held, split and uncertain outcomes in that order and adds the qualification that the experiments were not compared directly. Section 4.2 frames the reaction-time summaries as one question (quicker responding or a few long pauses?). Section 4.3 explains why balanced orders cancel the period shift and why only the first-session comparison avoids order-specific carryover. Section 4.4 describes which paths survive by outcome and states what within-person separation tests. Section 4.5 separates statistical order from temporal order and closes on three design features.
- **Discussion.** Opens with the interpretation (experience more dependably than performance) and the observation that the two findings the authors presented as departures from laboratory work are the two that became uncertain. The second paragraph keeps the simple-versus-serial distinction required by `E09`. Limits credit those the authors already noted.
- **Social Impact and Responsibility.** Both halves retained and tightened; "summary classifications" became "summary judgements".
- **Statements.** One doubled-bracket citation fixed in the Transparency Statement; "exclusion masks" became "exclusion flags" to match Section 3.

### 2c. Pipeline vocabulary removed from main text and main tables

"paper-only external review", "identifier crosswalk", "focal reported values", "computable targets", "within tolerance", "tolerance partitions", "no-time logit and linear baselines", "pooled row-bootstrap baseline", "retrospective check", "original-style random-intercept model", "participant-varying interval", "session-period-adjusted models", "post-treatment subsetting", "outcome-selected mediation subsets", "probe-row", "paired participant scale", "Forward lag", "Reverse lag", "ms equivalent" and the hybrid role "Primary reanalysis / Diagnostic". "Jackknife" survives once, in the Figure 1 note, where it decodes the figure's legend.

### 2d. Cuts and Supplement demotions

| Removed from main text | Where the detail lives |
|---|---|
| Degrees-of-freedom example (printed versus reconstructed, Experiment 1 reaction time) | Supplement B, Table S9 |
| All-trial exclusion count (345) | Supplement B, Table S7 |
| Printed interval limits for the inconsistent alertness indirect effect | Supplement B, Table S9 |
| Pointer to printed-precision versus Monte Carlo tolerance split | Supplement B, Table S8 |
| Four-decimal lower limit for Experiment 1 external distraction | Supplement C, prose and Table S10 |
| Midpoint-alertness excess values for both experiments | Supplement C, Table S12 |
| First-session and crossover rows for task-focus and external distraction (former Table 2, 8 estimates) | Supplement C, Table S10 |
| Experiment 1 first-session mood estimate and interval | Supplement C, Table S10 |
| "First-session interval excluded its own crossover gain" (Experiment 2 task-focus; true at the third decimal only) | Supplement C, Table S10 |
| Opposite sequence-specific reaction-time contrasts | Supplement C, Table S13 |
| Alertness-first estimate under participant resampling, with interval | Supplement C, Table S11 |
| Names of the three forward lagged slopes that excluded zero | Supplement C, Table S10 |
| Experiment 2 alertness-to-reaction-time result under rating categories | Supplement C, prose |
| 20,000-draw extension in the Figure 2 note | Supplement C, prose |
| Pointer to the post-registration reaction-time decomposition | Supplement D, Table S18 (Section D is still cited from Section 3) |
| Three repeated leave-one-participant-out statements | Consolidated into one sentence in Section 4.1 |
| Recitation of all seven reaction-time rows | Table 2 |

### 2e. Exhibits

- **Table 1.** Roles simplified; "jackknife" replaced by "leave-one-participant-out"; note cut from 38 to 32 words.
- **Figure 1.** Note now decodes the three markers and is shorter (72 to 53 words). Rendered at 88% width.
- **Table 2 (new shape).** Seven reaction-time rows in one unit, three columns, note of 42 words.
- **Figure 2.** Note now decodes the four markers and the "Mood first" row (71 to 65 words). Rendered at 92% width.
- **Table 3 (new).** Five lagged rows with a scale column; row labels say which probe predicts which; note of 35 words.
- No main-text exhibit breaks across pages, and each note sits directly under its exhibit.

### 2f. Supplement edits

- Section C gained one pointer sentence saying which main-text tables reproduce which rows and where the comparisons summarised in main-text prose appear in full.
- Table S10 gained a note decoding its abbreviations.
- Table S12 row labels use "≤" and "All ratings (≤ 5)".

Left as they are, with reasons:

- Table S9's `snake_case` identifiers are the audit keys for the value-by-value record and render in code font; the dashboard counts none as stray tokens.
- Table S23's "In progress" and "Scheduled" statuses are bound to the pipeline state and describe Steps 6 and 7 truthfully until packaging.
- Raw configuration keys in Sections A and B belong to the audit record.

## 3. Claims Ledger Verification Table

| # | Ledger entry (short) | Location after polish | Status |
|---|---|---|---|
| 1 | Population, crossover design and the two listening comparisons; no claim that office noise moderates the effect | Abstract; Section 2 ¶1; Section 4.1 ¶2 ("does not show that office noise changes what music does"); Discussion ¶3 | Intact; the non-moderation qualifier is now explicit |
| 2 | Reconstruction provenance; fewer than half of printed values matched; three unresolved discrepancies; precision changes are paired comparisons against our reconstruction and prove nothing about unpublished code | Abstract; Section 3 ¶1–¶3; Discussion ¶3; Supplement B | Intact |
| 3 | Mood, self-rated alertness and mind-wandering hold in both experiments within shared samples; task-focus holds only over office noise | Abstract; Section 4.1 ¶1–¶2; Figure 1; Discussion ¶1 | Intact |
| 4 | Speed and external distraction become uncertain, not disproven; estimates near original size, intervals several-fold wider; distraction borderline in Experiment 1 and wide in Experiment 2 | Abstract; Section 4.1 ¶3–¶4; Figure 1; Social Impact ¶1 | Intact |
| 5 | Pooled state–alertness contrast reproduced; low-alertness cut-point analyses do not show that music added distraction at low alertness; the option can capture the music itself | Section 4.1 ¶5; Discussion ¶3; Supplement Table S12 | Intact |
| 6 | Indirect associations persist for core pathways (simple: three analyses; serial: two); paired contrasts and lagged ratings favour mood first; recording order, selection on reported state, scarce forward lags, reverse task-focus-to-alertness lags and the untestable absence of alertness-first paths leave causal order unestablished | Abstract; Section 4.4; Section 4.5; Figure 2; Table 3; Discussion ¶2 | Intact |
| 7 | Conditional: reaction-time summaries keep the experiment split; session-order text states that slowing cannot separate fatigue from carryover or withdrawal, that first-session contrasts are imprecise by design, and that negative first-session task-focus estimates leave open a withdrawal effect | Section 4.2 and Table 2 (split preserved; both subject to participant-level uncertainty); Section 4.3 ¶1–¶2 (all three qualifiers travel with the comparisons) | Intact; qualifiers present |

## 4. Verification

| Check | Result |
|---|---|
| `verify_render.py --study .` | Verified 6 outputs and 446 manuscript numeric tokens |
| `audit_prose.py` (both rendered HTML files, with verdicts) | 0 hard failures; 10 soft advisories, all on the word "mixed" |
| `verdict_engine.py verdicts --study . --check` | Pass (exit 0) |
| Dynamic bindings | No empirical digit is hand-typed. Design constants (12, 6, cut-off values) carry `allow-num` tags. One binding was added from saved results: the upper end of the leave-one-participant-out range for Experiment 1 reaction time, plus four first-session and crossover task-focus estimates that replace table cells. |
| Visual inspection | All 9 manuscript pages and supplement pp. S38 and S40 rasterised in `/tmp/kiss6c` and inspected: no clipped, overlapping or split exhibits; every note sits beneath its exhibit; no code-font numbers in prose. Temporary PNGs deleted. |
| Files edited | `manuscript/manuscript.qmd`, `manuscript/supplement.qmd`, `manuscript/setup.R` (main-table helpers and one supplement label). `analysis/`, `results/` (apart from the regenerated `prose_audit.json` and `render_receipt.json`), `protocol/` and packaging files are untouched. |

STATUS: ok
