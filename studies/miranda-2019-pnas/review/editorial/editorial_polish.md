# Step 6C — Direct Subtractive Editorial Polish (Fable)

Study: miranda-2019-pnas. Inputs for Phase 1 were only the post-6B rendered PDFs (`manuscript/rendered/manuscript.pdf`, `supplement.pdf`, rasterised at 60 dpi in a session temp folder and deleted afterwards) and `rubrics/style_and_editorial.md`. Edit logs, the Claims Ledger, and sources were opened only in Phase 2.

## Section 1 — Cold read (post-6B PDFs)

### 1(a) Abstract on one reading

- **What was compared.** Miranda et al. (2019) reported that, across 21 TCGA solid cancer types, tumours with stronger stem-cell-like expression ("stemness") show less inferred immune infiltration, more genomic heterogeneity, worse survival, and lower retrovirus and interferon signalling. We rebuilt their open-data analyses twice from the published Methods (no scripts were released) and subjected the conclusions to preregistered modelling and measurement checks.
- **What we now know.** Within cancers, higher stemness still goes with lower effector-lymphocyte enrichment after adjusting for pathology-estimated purity, so the pattern is not just dilution of cancer transcripts by non-malignant tissue. Survival and heterogeneity associations mostly persist, but the adverse survival association is significant in 10 rather than the claimed majority of 21 cancers, and across-cancer heterogeneity weakens under a different clone-counting algorithm. The retrovirus association, previously supported by a test that could not establish direction, is negative when tested with signed slopes; the cell-line interferon association survives tissue adjustment.
- **Key limit.** Nearly one-third of focal values rest on unreleased staining and single-cell records and could not be reproduced; public colorectal and lung cohorts give weaker correlations than printed; bulk and cell-line data cannot show immune exclusion or mechanism.
- **Verdict on §1.2.** The question and the central inference are recoverable on one reading, and the closing sentence states the inference and its limit cleanly. Two defects: the middle of the abstract reads as a results list (a 45-word survival/heterogeneity sentence followed by a technical retrovirus/interferon sentence, "unsigned multivariate retrovirus test", "locus-level slopes", "tissue-adjusted cell-line interferon pathway scores"), and the rendered length (211 words) sits at the upper end. Rewrite the middle around the question with plainer wording and fewer technical modifiers.

### 1(b) Pipeline-language leaks (would a JPSP/NHB reader recognise this phrase?)

| Location | Phrase | Problem |
|---|---|---|
| Methods, last paragraph | "formal scorecard" | scoring-engine label |
| Table 1 note | "preserve the target estimand"; "identifier crosswalk" | pipeline taxonomy; keep only a plain pointer to Supplement A |
| Computational Reproduction ¶1 | "44 targets in the primary implementation could not be computed" | "targets" and "primary implementation" are workflow vocabulary |
| Computational Reproduction ¶2 | "Exact printed matches were fewer (42 of 92 in the primary implementation; 42 of 91 in the independent recode)" | concordance arithmetic and "recode"; belongs in Supplement B |
| Computational Reproduction ¶2 | "Retrospective diagnostics comparing our two implementations show that exchanging TCGA score vectors (which bundles gene annotation and feature order), reordering CCLE feature rows, and altering the CCLE ERV cutoff shift…" | internal ticket narration; one plain sentence suffices, detail to Supplement D |
| Results 4.1 | "the primary full-cohort reconstruction across cancer medians" | "primary … reconstruction" is workflow vocabulary |
| Results 4.2 | "the separate primary-reconstruction pooled model" | as above |
| Results 4.3 | "the plotted range motivates reconstructing EXPANDS without establishing which caller the authors used"; "historical site membership (including the printed 20-versus-21 cancer count … Thorsson caption versus text) cannot be recovered" | bookkeeping about a caption discrepancy; Supplement B material |
| Results 4.4 | "at least 30 loci are strictly negative simultaneously, with bounds ranging from 30 to 33" | sign-count endpoint language (L/U bounds) unexplained for a reader |
| Results 4.4 | "Exactly 32 of 33 slopes" | audit register ("exactly") |
| Statements | "plan and checks digests" | pipeline bookkeeping (acceptable in a registration statement, but can be plainer) |

No formal verdict words (Robust, Qualified, Fragile) and no internal IDs (T1-xx, C1, B1) appear in main prose or main tables. Register is British English and first-person plural throughout.

### 1(c) Where main prose drags, repeats exhibits, or buries Results

- **Methods ¶1 (≈300 words)** is one dense paragraph of definitions and citation stacks (seven data-source citations in one sentence) followed by the authors' caveats. Readable but heavy; split the data-source sentence and move the caveat list closer to the plan it motivates. Methods + Computational Reproduction together render at about 1,000 words (650 + 352 including Table 1), at the ceiling.
- **Computational Reproduction** reads as an audit log in places: a list of six reproduced analysis families, match-count arithmetic, and a retrospective-diagnostics sentence that narrates internal tickets. Lead with what reproduced and what could not, then the external cohorts.
- **Results 4.1** restates Figure 1 counts (18 of 21 negative; 11 then 12 discoveries) in prose, which is acceptable as the headline, but then adds two secondary comparisons that do not change the interpretation: the consensus-purity comparator (same 12 discoveries) and the near-zero across-cancer median correlation that the original authors themselves reported. Demote both to Supplement C/D with a pointer.
- **Results 4.2** repeats the pooled Cox estimate already given in Computational Reproduction; the "two design limits" paragraph (Schoenfeld tests in 7 cancers; melanoma timestamps) is a diagnostic aside that interrupts the argument between the within-cancer count and the unreached-median ordering check. Compress to one sentence and keep the detail in Supplement C.
- **Results 4.3** carries the 945 → 888 cohort shift, the caller-unnamed discussion, and the 20-versus-21 caption discrepancy in one paragraph; the scientific point (PyClone halves the slope and dissolves the across-cancer correlation) is in Table 2 and needs one clear sentence of interpretation, not bookkeeping.
- **Results 4.4, third paragraph** (immunosuppressive genes) is restated almost in full in Discussion ¶2 ("Divergent within-group estimates for CD276 in CCLE and TGFB1 in TCGA (including Benjamini–Hochberg significant negative cancer sites for TGFB1) further show…"). State once.
- **Discussion ¶2** opens with interpretation but then recaps ERV, IFN, CD276/TGFB1, and PyClone findings in sequence, which is the fourth pass over Results (abstract, Results, Discussion ¶1, Discussion ¶2). Keep the interpretive claims (bulk data cannot locate ERV transcripts; pooled correlations do not imply lineage uniformity; heterogeneity depends on the caller) and drop the restated numbers.
- **Unavailable private data** is stated six times (abstract, Computational Reproduction, end of 4.1, end of 4.4, Discussion limitations, Social Impact). Keep: abstract, Computational Reproduction, Discussion limitations; trim the rest to a clause where the local argument needs it.

### 1(d) Exhibit and supplement layout defects

- **Table 1** spills its final two words ("cancer type rather than pooling groups.") onto page 3 with a repeated header row. Shorten the last row (and nearby long cells) so the table closes on page 2.
- **Results 4.3** renders a wrong apostrophe glyph in "Miranda et al. (2019)‘s Thorsson caption" (opening single quote instead of an apostrophe). Rephrase to avoid the possessive citation.
- **Table 2** first column wraps across five lines per row because the row labels embed cohort and unit; move cohort/unit to the note and keep short row labels. Headers and note are truthful and within 80 words.
- **Figures 1 and 2** render crisply with APA label/title above and note below; sign convention is consistent (negative = less immune/retrovirus expression; positive log HR = worse survival). Figure 1 note is 78 words and Figure 2 note 58 words.
- **Supplement**: Tables S2, S19, and the package-version table (S27) leave largely empty landscape or portrait pages; this is cosmetic. Wide tables (S5, S6, S9, S10, S12, S17, S18) are set in landscape and legible. Section A rule descriptions use code font for threshold labels, which is acceptable for the audit record. No clipped or overlapping exhibits were seen on the pages inspected (S1–S3, S5, S8, S12, S33, S36, S40, S43, S46, S47).

## Section 2 — Direct subtractive edit (Phase 2)

Inputs opened in Phase 2: `review/editorial/round1_disposition.md` (Claims Ledger #1–#8), `review/editorial/round1_review.md`, `results/prose_audit.json`, `results/verdicts.json`, `results/tier2/T2-01.json`, `intake/paper.pdf`, `intake/original_values.yaml`, `manuscript/manuscript.qmd`, `manuscript/supplement.qmd`, `manuscript/setup.R`, `manuscript/quarto_helpers.R`. Files edited: `manuscript/manuscript.qmd`, `manuscript/supplement.qmd`, `manuscript/setup.R` (Table 1 cell wording and Table 2 row labels only). No edits to `analysis/`, `results/` (other than regenerated `prose_audit.json` and `render_receipt.json` written by the verification scripts), `protocol/`, or packaging files. Nothing committed.

### 2.1 Main-text word counts before and after (rendered HTML, whitespace words, `audit_prose.py`)

| Section | Post-6B | Post-6C | Delta |
|---|---:|---:|---:|
| Preamble | 41 | 41 | 0 |
| Abstract | 209 | 213 | +4 |
| 1 Introduction | 228 | 228 | 0 |
| 2 Original Study and Registered Robustness Plan (incl. Table 1) | 633 | 611 | −22 |
| 3 Computational Reproduction | 348 | 300 | −48 |
| 4 Results (incl. Figures 1–2, Table 2) | 1,562 | 1,467 | −95 |
| 5 Discussion (incl. Social Impact and Responsibility) | 545 | 541 | −4 |
| **Methods + Computational Reproduction** | **981** | **911** | **−70** |
| **Total main text** | **3,583** | **3,418** | **−165** |

Dashboard after polish: 0 hard failures; mean sentence length 21.3 words (was 22.6); 6.8% of sentences over 35 words (was 10.1%); longest paragraph 161 words; 0 long exhibit notes (Table 2 note now 79 words); 0 main-table internal IDs or taxonomy labels; abstract 213 rendered words. Three soft advisories remain and are accepted: "colorectal" (correct British spelling in oncology usage, as in 6B), and two dense numeric paragraphs (the ERV and immunosuppressive-gene paragraphs, whose counts are the finding and are not in an adjacent exhibit).

### 2.2 Edits by section

**Abstract (Style D).** Rewritten around the question. Opening names the population, comparison, and what the authors reported; the reproduction sentence states the two independent rebuilds and the preregistered checks; the central inference ("the central within-cancer pattern reproduces … so dilution … cannot be its sole source") precedes the qualifications; the survival/heterogeneity sentence is split in two; the retrovirus sentence now says in plain words that the published test could not establish direction and that signed re-estimation confirms a negative association; the closing sentence states the inference and its limit. Removed technical modifiers ("unsigned multivariate retrovirus test", "locus-level slopes", "tissue-adjusted cell-line interferon pathway scores"). All three bound numbers retained.

**Methods.** Split the data-source citation stack into two sentences; moved the 103-of-109 mapping note into its own sentence; dropped "formal scorecard" and "paper-only external review" (now "an independent review of the published paper alone"); dropped the duplicate preview of Table 1's role categories from prose. Table 1 note rewritten in plain words (no "target estimand", no "identifier crosswalk") and shortened to 64 words. Table 1 cells shortened (`tbl_plan_overview()` in `setup.R`) so the table and its note now close on page 2.

**Computational Reproduction.** Leads with the two rebuilds and the 44 uncomputable values, then what reproduced, then the external cohorts. Removed "targets", "primary implementation", "independent recode" from prose; the recode's exact-match count (42 of 91) is demoted to Supplement Section B (Table S7, already present). The retrospective-diagnostics sentence is reduced to one plain sentence that remains labelled "Retrospective", attributes no cause to the original study, and points to Supplement Section D (Claims Ledger #8). Colorectal/lung cohort paragraph kept with all bindings; the exploratory restriction remains labelled "conceived after registration".

**Results 4.1.** Kept the headline, the before/after counts, and the KIRP crossing. Demoted two secondary comparisons: (i) the consensus-purity comparator is now one clause ("gives the same 12 discoveries") with its 20-negative-sites count moved to Supplement Section C; (ii) the across-cancer median immune correlation (ρ = 0.04, P = .863) is removed from main text and now sits in Supplement Section D with the Claims Ledger #7 framing (separate from the matched analysis, grounded in the primary full-cohort reconstruction, near zero with wide uncertainty, not evidence of absence). Closing paragraph restructured as three short sentences preserving all three boundaries of Claims Ledger #2.

**Results 4.2.** Pooled Cox estimate retained once (Claims Ledger #3). The "two design limits" paragraph compressed to three sentences, keeping both the per-cancer and pooled proportional-hazards flags and the melanoma biopsy-date gap; "separate primary-reconstruction pooled model" replaced by "the pooled stratified model reported above", which is the same model. Unreached-median paragraph now opens with a word rather than a bound numeral.

**Results 4.3.** First paragraph compressed; the caller paragraph now opens with the scientific point, keeps the E18 wording that the plotted range is consistent with EXPANDS without establishing the authors' choice, keeps the 945 → 888 restriction and the PyClone halving as within-comparison statements (Claims Ledger #4), and ends with the interpretive sentence that the across-cancer pattern is the less secure finding. The 20-versus-21 Thorsson caption-versus-text count is demoted to Supplement Section B (new bound sentence after the Figure 4 caption clarification), which also removes the mis-rendered possessive apostrophe.

**Results 4.4.** ERV paragraph rewritten in four sentences: what the published test was, why it cannot carry a sign, what the signed re-estimation shows, and the simultaneous bound stated in plain words ("place the number of negative loci between 30 and 33"); removed "Exactly" and "bounds ranging". IFN paragraph adds the interpretive clause "does not reduce to tissue of origin" and states the lung single-cell gap in one sentence. Immunosuppressive-gene paragraph kept with all bindings (Claims Ledger #6).

**Table 2.** Row labels shortened to plain comparison names (`tbl_key_comparisons()` in `setup.R`); cohort sizes and units moved into the note with dynamic bindings; note 79 words. The first column no longer wraps over five lines.

**Discussion.** Paragraph 1 unchanged in substance. Paragraph 2 rewritten as interpretation: the cascade remains a hypothesis; the reanalysis strengthens two correlational links (signed ERV test; IFN not reducible to tissue); neither shows ERV origin or mediation; pooled correlations do not imply uniform within-lineage associations; heterogeneity depends on the caller; Zhang et al. (2022) shares the cohorts. The restated CD276/TGFB1 counts and the "Figure 5D inferential gap" recap were removed (they remain in Results 4.4). Limitations paragraph split into shorter sentences.

**Social Impact and Responsibility.** Content unchanged (both substantive stakes and AI-reproduction responsibility); first sentence split.

**Supplement.** Section B: new bound note on the Thorsson cancer-count discrepancy (text p. 9023 vs. Fig. 4C caption p. 9025). Section C: new bound sentence giving the full/IHC-partial/CPE-comparator sign and discovery counts for the within-cancer immune check. Section D: new bound sentence giving the primary full-cohort across-cancer median immune correlation with the Claims Ledger #7 framing and a pointer to the T2-01 jackknife interval in Table S20.

### 2.3 Cuts and Supplement demotions

| # | Passage (post-6B) | Action |
|---|---|---|
| 1 | §3: "Exact printed matches were fewer (42 of 92 in the primary implementation; 42 of 91 in the independent recode)" | Kept the primary count in plain words; recode count demoted to Supplement B (Table S7) |
| 2 | §3: "Retrospective diagnostics … exchanging TCGA score vectors (which bundles gene annotation and feature order), reordering CCLE feature rows, and altering the CCLE ERV cutoff …" | Reduced to one plain, labelled sentence; detail stays in Supplement D |
| 3 | §3: list of six reproduced analysis families including "CIBERSORT macrophage–CD8 polarisation" and "TCGA ERV redundancy analysis" | Shortened to five plain items |
| 4 | §4.1: "Adjusting instead for consensus purity … yields 20 negative correlations and the same 12 discoveries" | Compressed to one clause; negative-site count demoted to Supplement C |
| 5 | §4.1: "Separately from the matched purity analysis, the primary full-cohort reconstruction across cancer medians yields a near-zero correlation (ρ = 0.04, P = .863 …)" | Demoted to Supplement D with Claims Ledger #7 framing |
| 6 | §4.2: "Two design limits further qualify survival inference. First, … Second, …" | Compressed to three sentences; both limits retained |
| 7 | §4.3: "historical site membership (including the printed 20-versus-21 cancer count in Miranda et al. (2019)'s Thorsson caption versus text) cannot be recovered" | Demoted to Supplement B (bound note); main text keeps "historical cancer membership also cannot be recovered" |
| 8 | §4.4: "Exactly 32 of 33 slopes …"; "with bounds ranging from 30 to 33" | Rewritten in plain words; all bindings kept |
| 9 | §5 ¶2: "Our directional correction resolves an inferential gap in Figure 5D …"; "Divergent within-group estimates for CD276 in CCLE and TGFB1 in TCGA (including Benjamini–Hochberg significant negative cancer sites for TGFB1) …"; "Likewise, PyClone attenuation shows …" | Replaced by interpretive sentences without restated numbers |
| 10 | Table 1 note: "preserve the target estimand"; "identifier crosswalk" | Rewritten in plain words |
| 11 | Table 2 row labels carrying cohort, n, and unit | Moved to the note; rows now carry plain comparison names |
| 12 | Methods ¶3: "formal scorecard"; "paper-only external review"; prose preview of Table 1's role categories | Removed or reworded |

### 2.4 Verification

- `verify_render.py --study .`: "Verified 6 output(s) and 416 manuscript numeric tokens" (HTML, PDF, DOCX, supplement HTML/PDF, merged PDF).
- `audit_prose.py …`: `pass: true`, 0 hard failures, 3 soft advisories (listed in 2.1).
- `verdict_engine.py verdicts --study . --check`: exit 0, "Computed verdicts for miranda-2019-pnas", verdicts unchanged.
- Visual inspection (rasterised at 60 dpi, PNGs deleted afterwards): manuscript pp. 1–8 after each render round; supplement pp. S27 and S35 (the pages carrying the three new sentences). Table 1 and its note now close on p. 2; Computational Reproduction opens p. 3; Figure 1, Figure 2, and Table 2 render without clipping or overlap; no numeral opens a sentence; the apostrophe-glyph defect is gone. Manuscript 10 pages, supplement 47 pages, merged PDF 57 pages.
- Inline binding audit: 111 inline R expressions before, 106 after. The five removed expressions (across-cancer immune ρ and P, Thorsson caption and text cancer counts, recode exact and computable counts, CPE-comparator negative count) all now render in the Supplement (Sections B, C, D, and Table S7) or were already there. No new hand-typed empirical digits; every `allow-num` tag travels with its design constant.

### 2.5 Claims Ledger Verification Table

| # | Type | Location after polish | Status |
|---|---|---|---|
| 1 | Main-text invariant — Methods-based reconstruction and partial reach | Abstract (sentences 3 and 7); §3 ¶1 (two independent rebuilds; 44 of 136 values uncomputable, 30 IHC + 14 lung single-cell, privately supplied); §3 ¶3 (weaker public colorectal and lung correlations); §5 ¶3 | Intact |
| 2 | Main-text invariant — Within-cancer immune association and purity boundary | §4.1 ¶1–¶3 and Figure 1 left (negative in 18 of 21 before and after IHC partialling; discoveries 11 → 12; argues against dilution as sole source; purity conditioning changes the marginal contrast; bulk scores cannot separate composition or spatial exclusion; external staining corroboration untested); Abstract; §5 ¶1 | Intact |
| 3 | Main-text invariant — Survival breadth shortfall, pooled hazard, design limits | §4.2 ¶1 (pooled log HR matches print), ¶2 (10 of 21 nominal and after BH, one short of majority; 0 protective), ¶3 (time-varying hazards in 7 cancers and the pooled model; melanoma biopsy dates), ¶4 (negative across every feasible ordering of unreached medians); Figure 1 right | Intact |
| 4 | Main-text invariant — Heterogeneity: splines vs. clone-caller dependence | §4.3 ¶1 (both patient slopes positive and essentially unchanged under splines), ¶2 (PyClone on identical patients halves the slope, lower bound just above zero, across-cancer correlation weak and uncertain; neither caller validated; authors' caller not established); Table 2 rows 1–2 | Intact; no cross-sample dominance claim |
| 5 | Main-text invariant — Bulk ERV direction and cell-line IFN pathway score | §4.4 ¶2 and Figure 2 (sign-invariant test cannot establish direction; signed slopes 32 of 33 negative; simultaneous bound 30–33; ERV expression as outcome in caption); §4.4 ¶3 and Table 2 row 3 (tissue fixed effects + non-haematopoietic restriction reduce slope by 44% but keep it negative; "type I interferon pathway score" used throughout); §4.4 ¶3 and §5 ¶2 (lung single-cell irreproducible; ERV origin and mediation unresolved) | Intact |
| 6 | Main-text invariant — Within-group heterogeneity of named immunosuppressive genes | §4.4 ¶4 (authors displayed group heatmaps; sign counts and BH support; CCLE CD276 10/10 with 0 negative tissues passing adjustment; TCGA TGFB1 10/11 with 3 BH-negative sites; pooled columns do not reflect uniform positivity; no reversal or compositional claim); §5 ¶2 (pooled ≠ uniform within-lineage; mRNA ≠ protein-level suppression); §5.1 | Intact |
| 7 | Conditional qualifier — Across-cancer immune medians | Removed from main text; Supplement Section D now carries the primary full-cohort value (ρ = 0.04, P = .863), kept separate from the matched analysis, framed as near zero with wide uncertainty and not evidence of absence, pointing to the T2-01 jackknife interval in Table S20 | Condition satisfied (Supplement route) |
| 8 | Conditional qualifier — Retrospective diagnostics and observational scope | §3 ¶2 ("Retrospective diagnostics …" at first mention; no causal attribution of historical-vs-current differences), §3 ¶3 ("exploratory analysis conceived after registration"); §4.1/§5 observational boundaries; Methods ¶2 author caveats with page locators; all `[[HUMAN SIGN-OFF: …]]` placeholders untouched | Intact |

## Section 3 — Post-6D micro-fix (Fable)

Scope: the four items in `review/editorial/final_gate.md` (`GATE: MICRO-FIX (4 items)`), all in `manuscript/manuscript.qmd`. No other prose, no `analysis/`, `results/` (beyond the verification tools' own outputs), `protocol/`, or packaging files were touched. Inline R expressions: 106 before and after; no hand-typed empirical digits were added.

### 3.1 Targeted edits

| # | Location | Before | After | Ledger |
|---|---|---|---|---|
| 1 | Abstract | "… so dilution of cancer transcripts by non-malignant tissue **cannot be** its sole source." | "… **is unlikely to be** its sole source." Now matches §4.1 ("argue against … as the sole explanation") and §5 ("unlikely to be its sole source"). | #2 |
| 2 | §3 ¶2 | "For the remaining `r repro_count("computable", …)` values, both reconstructions recover …" / "Fewer than half match the printed numbers exactly (42 of 92; Supplement Section B)." | "Both reconstructions recover …" / "In the primary reconstruction, fewer than half of the `r repro_count("computable", …)` computable values match the printed numbers exactly (42 of 92; Supplement Section B)." The 92 denominator and the 42-of-92 bound are now attached to the primary reconstruction alone; the recode's 42 of 91 stays in Table S7. Both bindings retained. | #1 |
| 3 | §3 ¶2 | "… show that gene annotation, feature ordering, and the CCLE ERV expression cutoff shift …" | "… show that exchanging TCGA scores, reordering CCLE features, and varying the CCLE ERV cutoff shift …" Annotation is no longer presented as a separate effect (T2-01 exchanged complete score vectors; Table S19). "Retrospective diagnostics" label kept at first mention. | #8 |
| 4 | §4.2 ¶1 | "… yet adverse within-cancer associations fall just short of a strict majority …" | "… yet **significant** adverse within-cancer associations fall just short of a strict majority …" Consistent with 16 of 21 adverse point estimates (Figure 1, Table S12) and 10 of 21 significant nominally and after BH (Table S11, ¶2). | #3 |

### 3.2 Main-text word counts (rendered HTML, whitespace words, `audit_prose.py`)

| Section | Post-6C | Post-micro-fix | Delta |
|---|---:|---:|---:|
| Preamble | 41 | 41 | 0 |
| Abstract | 213 | 215 | +2 |
| 1 Introduction | 228 | 228 | 0 |
| 2 Original Study and Registered Robustness Plan (incl. Table 1) | 611 | 611 | 0 |
| 3 Computational Reproduction | 300 | 306 | +6 |
| 4 Results (incl. Figures 1–2, Table 2) | 1,467 | 1,468 | +1 |
| 5 Discussion (incl. Social Impact and Responsibility) | 541 | 541 | 0 |
| **Methods + Computational Reproduction** | **911** | **917** | **+6** |
| **Total main text** | **3,418** | **3,427** | **+9** |

Longest paragraph unchanged at 161 words; 0 paragraphs over 175 words.

### 3.3 Verification

- `verify_render.py --study .`: "Verified 6 output(s) and 416 manuscript numeric tokens" (HTML, PDF, DOCX, supplement HTML/PDF, merged PDF); `results/render_receipt.json` refreshed with `pass: true`.
- `audit_prose.py … --out results/prose_audit.json`: `pass: true`, 0 hard failures, the same 3 soft advisories as Section 2.1 ("colorectal" spelling; two dense numeric paragraphs in §4.4).
- `verdict_engine.py verdicts --study . --check`: exit 0, "Computed verdicts for miranda-2019-pnas"; `results/verdicts.json` unchanged.
- Rendered-text check: all four replacement strings appear once in `manuscript/rendered/manuscript.html`; "cannot be its sole source" and "For the remaining" no longer appear.
- Changed pages (page-wise `pdftotext` comparison against the pre-edit PDF): manuscript pp. 1, 3 and 4 only; no supplement page text changed (47 pages compared). Pages 1–4 rasterised at 60 dpi in a session temp folder and inspected: Abstract, §3 and §4.2 reflow within their pages, Figure 1 and its note are intact, no clipped or overlapping exhibits, no numeral opens a sentence. Temporary PNGs and PDF copies deleted.

STATUS: ok
