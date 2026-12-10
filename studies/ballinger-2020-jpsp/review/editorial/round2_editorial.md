# Round 2 editorial, parsimony and reader-experience review (Step 6C)

Reviewed: `manuscript/rendered/manuscript.pdf` (12 pages, all rasterised and inspected), `manuscript/rendered/supplement.pdf` (110 pages; pages 1, 2, 5, 12, 50, 93, 95, 99, 102, 104, 106, 107 and 110 rasterised, the rest read as text), `manuscript_with_supplement.pdf` (122 pages), `results/prose_audit.json`, `results/verdicts.json` and `rubrics/style_and_editorial.md`. Quotes are taken from `review/editorial/manuscript.txt` and `supplement.txt`. No manuscript or analysis file was edited.

## 1. Editorial verdict

The paper is not yet ready to read. The science is in place and the accuracy round left the claims properly bounded, but the main text still reads as a ledger of the pipeline. Three things stand between a reader and the findings:

1. **The yardstick that carries the headline is never explained.** The whole threat conclusion rests on a "0.179 SD design-sensitivity margin" and a "no-increase rule" that the main text never defines in plain terms, and that it names seven different ways (S01).
2. **The same results are told five or six times** (Abstract, Introduction, Results prose, Table 2, Discussion, Social Impact), while protocol machinery and reproduction bookkeeping fill Sections 2 and 3. Rendered main text is over the pipeline target and, on a plain word count, over the ~5,500 ceiling (S03–S06).
3. **Pipeline vocabulary has replaced the formal verdict words.** The verdict categories and internal IDs are correctly gone from the main text, but "native", "delivered-basis", "gate", "frame", "half-anchor", "cells" and "same draws" now do the same damage (S07, S08).

Two points go beyond polish and would leave a reader believing something the numbers do not show: the Discussion and Social Impact sections say performance expectations sit inside the margin without the common-slope qualifier, although Figure 1 shows the random-slope interval crossing it (S10); and §4.2 reads as if the headline ideology comparison did not pass its convergence checks (S11).

**What is clean and should be preserved in 6D:** no formal verdict category (`Robust`, `Fragile`, `Indeterminate`, `Qualified`, `Untested`, `Not supported`) appears as a prose word in the main text; no internal claim or check ID appears in main headings or prose; no caption or exhibit note exceeds 65 words; no prime-apostrophe defect; the manuscript-versus-journal pagination note is present; the tone towards the original authors is neutral; Social Impact and Responsibility reflects on this AI-authored reproduction itself; both main figures and both main tables are legible, unclipped and sensibly placed, with APA titles above and notes below.

**Measurements used below.** `results/prose_audit.json` reports 5,199 rendered main words, mean sentence length 22.0, 5.2% of sentences over 35 words and 9 multi-parenthetical sentences. A plain whitespace count of the snapshot from "1 Introduction" to the end of §5.1 (headings, both tables and exhibit notes included; Abstract, Statements and References excluded) gives about 5,600 words: Introduction 458, Section 2 1,170 (Table 1 = 327), Section 3 821, Results 2,308 (Table 2 = 312), Discussion 581, Social Impact 262. My own sentence split of the body paragraphs gives 187 sentences, mean about 25 words, 27 sentences (14%) over 35 words, and 34 sentences carrying two or more parentheticals. The averages pass; the density is local, concentrated in Sections 2–3 and §§4.1, 4.3 and 4.4.

## 2. Findings

### S01 · HARD · The central yardstick and rule are never explained, and are named seven ways

**Location:** `manuscript.pdf` Abstract (p. 1), §1 (pp. 1–2), §2 (p. 3), §4.1 (p. 5), §5 (p. 9), §5.1 (p. 10).

**Problem.** The headline conclusion is that pooled threat "contradicts the no-increase claim" when tested against the authors' 0.179 SD "design-sensitivity margin". A reader is never told, in plain language, what that number is (where the authors got it, what it was designed to do), why it is a fair bar for the authors' own claim, or what the registered rule requires for the claim to pass or fail. §2 says only that a "one-sided test" was applied "using 95% equal-tailed intervals"; the failing condition (interval excludes zero and point estimate at or above the margin) first surfaces inside a Results sentence that applies it. The Introduction's one attempt ("derived a region of practical equivalence (ROPE) on p. 20 and p. 75 for design sensitivity") explains nothing to a reader who does not already know. The same quantity is then called "design-sensitivity margin", "design-sensitivity reference", "design reference", "pooled design margin", "pooled margin", "equivalence bound" and "ROPE", and the rule is called both "the registered equivalence rule" and "the no-increase rule". The result is that the simplest and strongest fact (both intervals exclude zero, on estimates the authors themselves printed) arrives wrapped in rule machinery, and the reader cannot judge how much weight "crosses the margin at its point estimate while its interval spans it" should bear.

**Goal.** Before the first result, one short plain-language passage that says what the 0.179 SD figure is, why it is used as the bar, and what counts as passing or failing. One name for the margin and one name for the rule throughout. In the headline paragraph, lead with the plain finding (the direction and the interval) and let the margin comparison follow as the calibrating second step. Two precisions for the same estimate (0.20 and 0.197) in one sentence should not be needed once the rule is explained.

- Verbatim quote: "reduced belonging (0.20, 95% CI [0.09, 0.30] SD) fails the no-increase rule because its interval excludes zero and its point estimate (0.197 SD) exceeds 0.179 SD"

### S02 · HARD · The abstract is over length, written in pipeline shorthand, and omits the coding errors it relies on

**Location:** `manuscript.pdf` Abstract (p. 1).

**Problem.** The rendered abstract runs to about 283 words against the 150–250 limit. Its first three sentences (about 95 words) restate the original abstract clause by clause, so the reproduction's own result does not start until the fifth sentence. From there it is shorthand that only a reader of the full paper can decode: "native rerun", "clean-room recode", "single-indicator mixture", "sampling divergences in registered pooled Bayesian models", "scripted and documented samples". It twice leans on "Study 4 rescaling" without ever saying that the released Study 4 scores were not standardised as described, so the abstract forward-references a correction whose cause it never states, and a reader of the abstract alone does not learn that three errors were found in the authors' code. The ideology sentence quoted below gives two Bayes factors and a mechanism but not the plain upshot. The sentence on the threat result says the claim is contradicted and, in the next sentence, that both intervals span the margin, which reads as self-cancelling without the explanation S01 asks for.

**Goal.** An abstract of at most 250 rendered words that compresses the original claims to what a reader needs, states the consequential update and its uncertainty once in plain language, names the coding errors in a clause (so "rescaled" has a referent), and gives the remaining findings strongest first without method nicknames. Each headline estimate stated once.

- Verbatim quote: "A single-indicator mixture drops political-ideology null support (BF₀₁ = 3,987 to 2.26), reflecting a positive bias-expectations association with largely post-treatment conservatism."

### S03 · HARD · Main text is over length because the same results are narrated in up to six places, with near-verbatim repeats

**Location:** `manuscript.pdf` throughout; worst in §1 paragraph 3 (p. 2), §4 (pp. 5–9) and §5 (p. 9).

**Problem.** The main text is about 5,600 words on a plain count (5,199 on the audit metric) against a 3,500–4,800 target and a ~5,500 ceiling. The excess is repetition, not content:

- The third Introduction paragraph is a complete results summary that repeats the Abstract almost clause for clause; the Discussion then repeats it again with the same numbers (0.20, 0.179, 0.17, 0.34, 0.74), and Social Impact repeats it a fourth time.
- The belonging result "crosses the margin at its point estimate while its interval spans it" is stated in the Abstract, Introduction, §4.1 (twice, for common and random slopes), Table 2 and the Discussion.
- The Study 4 identity-concerns scale is described in near-identical sentences in §2 and §4.1, and again in Table 1, the Abstract and the Introduction.
- The authors' own acknowledgement of the pooled shifts on p. 78 is credited four times (§1, §2, §4.1, §5).
- "spreads prior mass across four dimensions" appears in Table 1, §4.1 and §4.2.
- The explanation of the non-converging pooled models is given in near-identical sentences in §4.2 and §5, and the phrase quoted below appears word for word in both §4.2 and §4.3.
- The caveat that Study 6 "cannot separate felt exclusion from explicit devaluation" appears in §4.4 and §5; post-treatment measurement of moderators is explained twice within §4.2 and again in §5.
- The three author-code errors are described in §1, Table 1, §3, §4.4 and §5.1; the pooled sample flow is given in §2, in the Transparency Statement and in Supplement Section B.

**Goal.** State each point once, where it belongs. The Introduction should motivate and preview in a sentence or two, not report results. The Discussion should interpret, not re-report estimates that Results and Table 2 already carry. Together with S04–S06, this should bring the rendered main text inside the 3,500–4,800 target without losing any finding.

- Verbatim quote: "failed MCMC convergence with persistent divergences even after high-precision refits"

### S04 · HARD · Section 2 carries protocol machinery that belongs in the supplement

**Location:** `manuscript.pdf` §2, paragraphs 5–6 (pp. 2–3).

**Problem.** Two paragraphs of the methods read as an operating log: counts of tool-log findings verified as blind ("95 of 101 eligible findings"), "batch-one design findings ... quarantined solely for post-registration scope qualification", a raw Git tag name, sampler thresholds, `adapt_delta` and `max_treedepth` settings, the number of bridge-sampling repetitions and the fallback sequence quoted below. None of this helps a reader understand what was tested or why, and most of it is already in Supplement Sections A, C and E. Meanwhile the things a reader does need are missing or opaque: what the equivalence rule requires (S01), what "outcome-blind in the protocol sense" means, and what "separating estimate shifts from criterion shifts" means (the phrase recurs in §4.1 and is never unpacked). The third paragraph of §2 is likewise a sample-count ledger (k and n for each outcome, which study lacks which measure) that duplicates the Transparency Statement.

**Goal.** A methods section a domain reader can follow in one pass: who planned and ran the checks and that the plan was registered before the data were opened; in plain words, the decision rules that the Results actually use; a pointer to the supplement for sampler settings, fallbacks, blinding audit counts and the registration tag. Explain or drop "outcome-blind in the protocol sense" and "criterion shifts". Table 1 is good and should stay.

- Verbatim quote: "A log-marginal-likelihood range above 0.20 first triggered warp3 bridge sampling on the same draws before falling back to a high-precision refit with normal bridge sampling."

### S05 · HARD · Section 3 buries the author-code errors and the real reproduction result under runtime trivia and self-inflicted bookkeeping

**Location:** `manuscript.pdf` §3 (p. 4, a full page of four unbroken paragraphs).

**Problem.** Three things a reader most wants from this section are hard to find.

First, the three verified errors in the authors' code, which drive several results, arrive in the third paragraph, after a paragraph on Dropbox paths, seed overflows, out-of-order variable references and "an early runner pointer error". That paragraph also never says why the seed detail matters.

Second, the opening paragraph frames the reproduction with "Only 3 targets showed minor deviations" and then mentions 65 targets, nearly a fifth, that "failed strict automated gates", without saying what a gate is or what failed. The explanation comes two paragraphs later in language about "a metadata-only diagnostic" that "harmonised the generic Bayes-factor target label". A reader cannot tell that 29 of the 65 reflect a label mismatch in this project's own target table and say nothing about the original paper, while the remaining 36 are a substantive finding: several of the authors' own pooled models do not pass convergence checks when rerun. The plain message is lost.

Third, the paragraph announcing "Two retrospective diagnostics" introduces the first with "First" and never marks the second, which surfaces unannounced in the middle of the next paragraph on the independent recode.

**Goal.** Reorder by importance to the reader: what reproduced and what did not, in plain terms and with the artefactual and substantive failures clearly separated; then the three author-code errors and their mechanism; then, briefly, runtime behaviour and the absence of third-party software bugs. Runtime minutiae and the recode's four-way concordance counts can live in Supplement Section B, which already holds them. Break the page into paragraphs that each open with what they establish.

- Verbatim quote: "Only 3 targets showed minor deviations, 5 showed material discrepancies on printed pooled counts, and 65 failed strict automated gates (Supplement Section B)."

### S06 · HARD · Diagnostics and secondary checks are reported without saying why they matter

**Location:** `manuscript.pdf` §3 (pp. 4–5), §4.1 paragraph 3 (p. 6), §4.2 (pp. 6–7), §4.4 (p. 7), §4.5 (pp. 8–9).

**Problem.** A run of numbers is reported with no stated consequence for any conclusion:

- The age-89 coding diagnostic gives six-decimal shifts, a machine-precision figure in computer notation ("3.8e-17") and "paired respondent-level sandwich intervals". The reader is not told that the upshot is "the gap between the two pipelines in Study 1 is a coding choice and is negligible". Supplement Section D already carries every number.
- The agreement between bridge sampling and Savage–Dickey ratios, and between equal-tailed and highest-density intervals, does matter: it shows that two reporting discrepancies noted two paragraphs earlier are harmless. But the two closing sentences of §3 are detached from those discrepancies and do not say so.
- In §4.1, the "tighter stress test (prior SD 0.25)" and the "directional all-positive test" add six Bayes factors whose stated upshot is that nothing can be concluded from them.
- In §4.2, the Study 4 status-threat moderation result is a single dangling sentence with no interpretation, and the Study 7 order comparison is not connected to the argument it serves.
- In §4.4, the four-arm Tukey check and the "race-only pair" are reported without saying what question they answer.
- In §4.5, the paragraph promises "Three limits" but the first is a description of wave means, a Welch endpoint comparison and a non-significant adjusted quadratic slope, with no statement of what limit follows (presumably that the rise may be a late step rather than a steady trend).

**Goal.** For every diagnostic kept in the main text, one plain clause on what it checks and what it means for the conclusion; move the rest, with their numbers, to the supplement. The age-89 result should shrink to its conclusion. The estimator-agreement results should sit next to the discrepancies they resolve.

- Verbatim quote: "Between pipelines, lower-endpoint coding minus exclusion shifted adjusted support curvature by −0.000291, 95% CI [−0.000515, −0.000066] SD/year² and adjusted harm by −0.000329, 95% CI [−0.001168, 0.000510] SD/year"

### S07 · HARD · Unexplained pipeline vocabulary runs through main prose

**Location:** `manuscript.pdf` §§3–5 and exhibit notes (pp. 4–9).

**Problem.** The internal IDs are gone, but internal vocabulary remains and is never defined:

- "native" (15 uses: "native rerun", "native targets", "native driver", "native fits");
- "delivered" and "delivered-basis" (for the data as deposited, before rescaling);
- "gate" and "gates" (8 uses: "strict automated gates", "MCMC gates", "passed its gate", "failed gate");
- "frame" and "frames" for data sets ("arm-pair frames", "all-record frame", "Tukey frames", "quality-excluded frame");
- "half-anchor benchmarks" in the Discussion ("anchor" is one of the terms the rubric rules out by name);
- "Full deciding cells" in the Table 2 note ("cells" likewise);
- "(unfloored)" in the Figure 1 note;
- "judged equally defensible" as a bare parenthetical;
- "same-estimand core test", "retagging", "pipelines", "target expressions", "prior-knowledge search".

The quoted sentence is the clearest case: a reader cannot work out what converged, on which data, or what "passed its gate" implies.

**Goal.** Plain descriptions throughout: say what was rerun, on which version of the data, and what check passed or failed. Where a term is truly needed more than once, define it once in ordinary words and use it consistently. Nothing in the main text should require knowledge of how the pipeline names its stages.

- Verbatim quote: "Although the native rerun converged for delivered pooled White-inclusion and White-valuing slopes (and the delivered-basis White-valuing equivalence check passed its gate)"

### S08 · HARD · Table 2, the main results table, is a telegraphic ledger

**Location:** `manuscript.pdf` Table 2 (p. 6).

**Problem.** The table that should let a reader see every key comparison at a glance needs a decoder. The "Change (basis)" column uses private shorthand ("Rule only (S4 rescaled)", "Prior 1 to 0.524", "Scoring (raw+SD to S4 rescaled)", "4-slope to 1-slope mix"). The abbreviations S4, MC, KR and REML are not defined in the note. The first two rows put a rule outcome, not an estimate, in the "Registered alternative" column, with an ASCII ">=". Pipeline status words appear as cell annotations ("failed gate", "REML; ineligible", "Same draws"). The identity-concerns row sets a null-over-alternative Bayes factor for a different outcome ("BF₀₁ = 0.14 (bias contrast)") against an alternative-over-null one (BF₁₀ = 34.19), so the two cells in one row are neither the same quantity nor the same direction. The column headings "Registered reference" and "Registered alternative" describe the protocol's bookkeeping, not what the reader is comparing (the original analysis versus the changed one).

**Goal.** A table a reader can use without the prose: plain row and column labels, one kind of quantity per column, typographic symbols, abbreviations defined in the note, no status jargon, and comparable cells within each row. If a row cannot be made comparable (the identity-concerns contrast has no original counterpart), say so in the cell.

- Verbatim quote: "Same draws; est. >= 0.179 (CI spans margin)"

### S09 · HARD · Bayes factors switch direction without warning, and the same model carries three different values

**Location:** `manuscript.pdf` §4.1 (pp. 5–6), §4.2 (pp. 6–7), §4.4 (pp. 7–8), Table 2.

**Problem.** The main text uses BF₀₁ (null over alternative) 34 times and BF₁₀ (alternative over null) 16 times, often side by side. The quoted sentence gives each value in both directions; §4.2 moves from BF₀₁ = 2.26 to component BF₁₀ values of 1.60 and "0.050 to 0.067" in consecutive sentences; §4.4 reports "strong null support (29.42)" and "(55.54)" with no symbol at all. A reader must keep inverting to know which hypothesis a number favours, which is the Bayes-factor equivalent of a silent sign flip. Separately, the pooled threat Bayes factor appears as 79.27 (printed), 87.53 (rerun on the deposited data) and 104.31 (after rescaling), and Study 4's as 23.36, 23.29 and 31.05, across §4.1, Table 2 and §4.4, without one sentence telling the reader which is which and why they differ. The abstract and §4.2 use 3,987 as the starting point for the ideology comparison without saying that the paper printed 1,872.98.

**Goal.** One direction per kind of claim, stated once (for example, null support for the null claims and evidence for an effect only where the claim is that an effect exists), with every bare number labelled. One early sentence distinguishing printed, rerun and rescaled values, after which the text can use one of them consistently.

- Verbatim quote: "the unconstrained two-sided four-slope model yields BF₀₁ = 0.45 in Study 4 (BF₁₀ = 2.21) and BF₀₁ = 0.75 pooled (BF₁₀ = 1.33)"

### S10 · HARD · Discussion and Social Impact say performance expectations sit inside the margin; Figure 1 shows the random-slope interval crossing it

**Location:** `manuscript.pdf` §5 paragraph 1 (p. 9), §5.1 paragraph 1 (p. 10); compare §4.1 (p. 5) and Figure 1 (p. 5).

**Problem.** §4.1 says, correctly and with its qualifier, that performance expectations fit inside the margin "on the common slope". The Discussion and Social Impact sections drop the qualifier and state it flatly. Figure 1, on the page a reader has just seen, shows the random-slope interval for lower performance expectations extending past the dashed 0.179 line; the saved output gives 0.06, 95% CI [−0.07, 0.20] SD under random slopes (and the two-stage cross-check reaches 0.18). The random-slope model is one of the paper's own core checks, justified in Table 1 as matching the original multilevel equations. The unqualified statement therefore presents as bounded something the paper's preferred model does not bound, and it is used in §5.1 as reassurance that multicultural policies do not lower performance.

**Goal.** The two later statements should carry the same scope as the Results sentence and agree with what Figure 1 shows, so that a reader is not told a possible increase has been ruled out where one model leaves it open.

- Verbatim quote: "performance expectations fit inside the pooled margin"

### S11 · HARD · §4.2 reads as if the headline ideology comparison did not pass its convergence checks

**Location:** `manuscript.pdf` §4.2 paragraph 2 (p. 7); compare §4.2 paragraph 1 (p. 6) and Supplement Table 8 (`supplement.pdf` pp. 95–97).

**Problem.** The first paragraph of §4.2 builds its conclusion on the single-indicator comparison for political ideology (3,987 to 2.26). The second paragraph then says that "several ethnic-identification and ideology checks failed MCMC convergence" and that "Only" two fits passed, neither of which is the comparison just reported. A careful reader concludes that the headline ideology result rests on a fit that failed its diagnostics. Supplement Table 8 lists the single-indicator ideology comparison as completed with both values, so the sentence appears to be listing something narrower than it says (which fits passed under some particular condition), but the main text does not let the reader see that.

**Goal.** The reader should be able to tell, without the supplement, which moderation comparisons completed and which did not, and in particular that the ideology comparison in the previous paragraph is among those that did. If the "Only ..." sentence has a narrower scope, that scope needs to be stated; the wording should be reconciled against Supplement Table 8 and the saved results.

- Verbatim quote: "Only ethnic identification under Study 4 rescaling (BF₀₁ = 39,321) and political ideology under the calibrated full alternative (BF₀₁ = 307.81) passed convergence gates."

### S12 · HARD · The §4.1 heading is ungrammatical and mixes directions

**Location:** `manuscript.pdf` §4.1 heading (p. 5).

**Problem.** The headline section's heading says the framing "Raises ... Lower Belonging". The verb governs three objects, and the second already contains its own direction, so the heading literally says that lower belonging was raised. It is the most prominent line in Results and it stumbles on exactly the sign question the paper works hard elsewhere to keep straight. It also presents a single-study outcome (identity concerns, Study 4 only) in the same breath as the pooled results, without marking the difference.

**Goal.** A short heading that states the headline finding in one consistent direction and does not put a single-study result on the same footing as the pooled ones.

- Verbatim quote: "4.1 Multicultural Framing Raises Anticipated Bias, Lower Belonging, and Identity Concerns"

### S13 · HARD · A focal claim is filed under a heading about coding errors

**Location:** `manuscript.pdf` §4.4 (pp. 7–8).

**Problem.** The original paper's claim that explicit exclusion raises threat (Study 6) is one of the six focal claims and the half of the original conclusion that survives. Its results appear only as the second item under "Coding Errors Affect Secondary Comparisons More Than Headline Experimental Contrasts", a heading that tells the reader the section concerns secondary matters. The section's opening sentence ("two confirmations and one sharp shift on a secondary claim") likewise mixes a focal confirmation with a secondary correction. A reader scanning headings would not find where the explicit-exclusion claim is assessed. The effects of the Study 4 rescaling are meanwhile spread over §4.1 (the corrected Bayes factor is used there), §4.3 (the valuing estimate changes from 1.06 to 0.74) and §4.4 (where the rescaling's effect on the Bayes factors is finally described), so the consequence of the most pervasive correction is reported after it has been relied on for two sections.

**Goal.** The explicit-exclusion claim should be findable under a heading that names it. The consequences of each code correction should be stated once, in a place the reader meets before or alongside the results that depend on them.

- Verbatim quote: "4.4 Coding Errors Affect Secondary Comparisons More Than Headline Experimental Contrasts"

### S14 · HARD · The answer on White inclusion and White valuing is buried

**Location:** `manuscript.pdf` §4.3 paragraph 2 (p. 7).

**Problem.** This paragraph addresses a focal claim (that multicultural wording did not make White respondents feel less included or less valued). It opens by saying the matter "remains unsettled in the registered comparisons", continues with the sentence quoted under S07, and then lists eight Bayes factors, two intervals with "tau" values, a Study 7 point estimate and five ceiling percentages. What the data actually show is never said plainly: the pooled estimates are close to zero, but the intervals allow a decrease in inclusion of up to about a third of a standard deviation, one study shows a sizeable decrease, and the single-study evidence for no change is moderate at best. The reader gets the bookkeeping reason the registered comparison could not be scored, and has to assemble the substantive answer alone.

**Goal.** Open with what the available estimates say about White inclusion and valuing and how wide the remaining uncertainty is; give the reason the registered pooled comparison could not be completed in a clause; keep only the numbers that support those two statements and send the rest to Supplement Section C.

- Verbatim quote: "Whether multicultural framing left White inclusion and White valuing unchanged also remains unsettled in the registered comparisons."

### S15 · HARD · It is often unclear whose manuscript, supplement and tables are meant

**Location:** `manuscript.pdf` §1 (p. 1), §2 (pp. 2–3), §4.1 (p. 5), §5 (p. 9), AI Authorship statement (p. 10); `supplement.pdf` Tables 1–19.

**Problem.** Three collisions confuse references to the original paper with references to this article.

- "The manuscript and supplement PDFs" (§2, and again in the AI Authorship statement) means the original paper's, but in an article that also has a manuscript and a supplement it reads as though the external review tool reviewed this article.
- Table numbers: the main text cites the original's "Table 9" and "Table 3" bare (in §4.1 and §5 without "their" or a page), next to its own Table 2. The supplement then numbers its own tables 1 to 19, so the merged PDF has two Tables 1 and two Tables 2, and "Table 9" and "Table 3" exist in both the original and this supplement. Inside the supplement, the scorecard text says "Table 3 is not in SD units" (the original's Table 3) on the page before this supplement's own Table 3, and Table 11 cites "Table S3 margin" (the original's supplemental table) in an article whose own supplement tables would naturally be read as "S" tables.
- "Supplement locators cite PDF pages of the online supplemental tables" sits two sentences away from the first "Supplement Section" reference to this article's supplement.

**Goal.** A reader should never have to work out which document a table, page or supplement belongs to. This needs distinct numbering for this article's supplementary exhibits, and a consistent, explicit way of marking references to the original paper's tables, manuscript and supplement.

- Verbatim quote: "An external review tool (ReviScope) was launched on the manuscript and supplement PDFs alone."

### S16 · HARD · Supplement Table 8 prints its thresholds as blanks

**Location:** `supplement.pdf` Table 8 (pp. 95–97).

**Problem.** The table is introduced as reporting "the exact decision statistic, threshold or margin" behind every label, but in 42 rows the rule column shows the words with the numbers missing. The values the label depends on are absent from the one table that is supposed to show them. The same column elsewhere uses code-style expressions such as "est >= 0.5*b0".

**Goal.** Every row shows the thresholds or margin that decided it, in ordinary notation.

- Verbatim quote: "BF₀₁ (claimed , mod )"

### S17 · HARD · Supplement Table 7 is 81 pages of three-word lines, with overlapping text

**Location:** `supplement.pdf` Table 7 (pp. 12–92).

**Problem.** The value-by-value table gives its two long text columns (the target description and the "Attributed cause") the narrowest widths, so paragraphs wrap at two or three words per line and single rows run most of a page. This is why the supplement is 110 pages. Long identifiers do not break and overprint the next column: on p. 12 the first identifier runs into the reported value so that the two read as one string. The same explanatory paragraph about method labels is repeated in full in every affected row.

**Goal.** A concordance table that can be scanned: readable column widths (a landscape or small-type layout if needed), no overprinting, and repeated explanations given once as a keyed note. The page count should fall substantially.

- Verbatim quote: "meta_incl_bf01_text: Bayes factor BF01 (null over alternative model): meta-analysis colorblind vs multicultural, Whites included (text)"

### S18 · HARD · The supplement mixes US and UK spelling in the article's own wording

**Location:** `supplement.pdf` Sections A–C (Tables 2–5, 7, and prose).

**Problem.** The main text is consistently British ("colourblind", "standardised"). The supplement, outside quotations from the original, uses "colorblind" (264 occurrences, including this article's own operational claim wording and every Table 7 label), "standardized" (85), "standardization", "operationalizations", "generalizing", "favored" and "recognize", alongside "standardised" and "standardisation" in the same sections.

**Goal.** British spelling throughout this article's own text, tables and labels, with US spelling only inside verbatim quotations and reference titles.

- Verbatim quote: "both the omnibus four-indicator interaction alternative and an equal-weight mixture of single-indicator alternatives are legitimate operationalizations of the moderation hypothesis"

### S19 · HARD · The supplement scorecard still describes the moderation model in terms the main text now rejects

**Location:** `supplement.pdf` Section A, Tables 2 and 4 (pp. 2–6); compare `manuscript.pdf` §4.2 (p. 6).

**Problem.** After the accuracy round, §4.2 states that the original four-slope alternative "allows any pattern of magnitudes rather than requiring all four responses to move". The supplement's scorecard and check specification still say that moderation on one indicator "is penalised as if it had to appear on four" and that a four-indicator Bayes factor "penalises the alternative four-fold"; the choice ledger speaks of a "four-fold Occam penalty". If this is the frozen wording of the registered plan it cannot simply be rewritten, but nothing tells the reader that, so the supplement appears to contradict the main text on the mechanism behind one of the two headline results.

**Goal.** A reader comparing the two documents should understand that the supplement text is the plan's wording as registered, and what the main text's more careful description is. If the wording is not frozen, the two descriptions should agree.

- Verbatim quote: "so moderation confined to one indicator is penalised as if it had to appear on four"

### S20 · SOFT · The Discussion re-reports instead of interpreting, and never returns to the literature that motivated the paper

**Location:** `manuscript.pdf` §5 (p. 9).

**Problem.** The Discussion opens with a counting frame (two conclusions, several claims, three patterns, later "three empirical patterns ... alongside two open questions") and then walks through the Results again with the same estimates. The first paragraph ends on a summarising sentence ("The pattern is therefore differentiated: ..."). What is missing is the interpretation a domain reader expects. The Introduction sets the original paper against earlier experiments reporting anticipated bias and lower fit (Dover et al., 2016; Plaut et al., 2011); the reproduction's headline is that the original data point the same way as that earlier work on two of four indicators, yet the Discussion never says so or compares magnitudes. Nor does it consider why bias expectations and belonging might move while affect and performance expectations do not, or what a shift of about a fifth of a standard deviation in anticipated belonging amounts to. "Both studies carry clear limitations" is also confusing in a paper about a seven-study article; it means the original paper and this reproduction.

**Goal.** A Discussion that states each conclusion once without re-reporting numbers, places the revised threat finding against the prior literature and the nonzero-sum account, and reserves its length for what the results mean and what would resolve the open questions.

- Verbatim quote: "Readers should revise two headline conclusions from Ballinger & Crocker (2021), treat several pooled Bayesian claims as unresolved, and retain three substantiated patterns."

### S21 · SOFT · The title is a garden path

**Location:** `manuscript.pdf` title (p. 1); repeated in the supplement title.

**Problem.** "Reduced Belonging Challenge" parses as a noun phrase on first reading, and "Null Threat Claims" is a compressed coinage. The reader has to re-read the title to find the verb. It also names only the threat result, which is defensible, but gives no hint that the paper is a reproduction.

**Goal.** A title that reads correctly at first pass, signals a robustness reproduction, and keeps the present, appropriately bounded strength of claim.

- Verbatim quote: "Anticipated Bias and Reduced Belonging Challenge Null Threat Claims in Ballinger and Crocker (2021)"

### S22 · SOFT · Statistical typography and APA details are inconsistent

**Location:** `manuscript.pdf` throughout; examples on pp. 4, 6, 7, 8, 9.

**Problem.** Small inconsistencies accumulate into an unfinished look:

- Narrative citations use an ampersand ("Ballinger & Crocker (2021) reported", 11 times across the manuscript), where APA 7 uses "and" outside parentheses.
- Statistical symbols are italic in some places and upright in others: *d* in "Cohen's *d*" but upright in the §4.1 prior-benchmark parenthetical ("d = 0.43, SD = 0.30"), the end of which is quoted below; *p* italic in most places but upright in "(p = .068, p. 16)"; *F* upright in "F(2, 6246)".
- "tau" is spelled out; "3.8e-17" is in computer notation; "SD/yr" and "SD/year" both appear.
- Package names, `brm()` and the OSF and GSS URLs are in code font, while the GitHub URL, `adapt_delta`, `max_treedepth`, "student-t(3, 0, 10)" and "lkj(1)" are in body font.
- Counts below ten are numerals in some sentences ("9 pre-registered robustness checks", "6 pooled studies", "All 7 studies") and words in others ("six biennial GSS waves", "nine of 250").
- That same parenthetical nests a citation's parentheses inside another parenthetical and strings four items on semicolons.

**Goal.** One consistent convention for citations, statistical symbols, units, numerals and code font across text, tables and notes.

- Verbatim quote: "Richard et al. (2003); judged equally defensible) still favours the null in the pooled model"

### S23 · SOFT · Figure labelling details

**Location:** `manuscript.pdf` Figure 1 (p. 5), Figure 2 (p. 8).

**Problem.** Both figures are legible, unclipped and well placed. Three small points remain. The axis titles say "standardised SD units", which is redundant. Figure 1 labels the fourth indicator "Lower performance expectations" while the prose calls it "Performance expectations" when reporting the same positive-is-threat estimate, so the direction is clear in the figure and ambiguous in the text. Figure 2's note gives n = 6,472 and 6,515 for a sample described in §2 as 10,269 respondents; the reason for the difference appears only in the Transparency Statement. The Figure 1 note's "(unfloored)" is covered under S07.

**Goal.** Axis titles without redundancy, indicator names that match between figure and prose, and a brief clue in or near Figure 2 to why the item-level sample sizes are smaller than the Study 1 sample.

- Verbatim quote: "Positive values indicate greater anticipated threat under multicultural relative to colourblind statements (Study 4 rescaled)."

### S24 · SOFT · The pagination note interrupts the Introduction's argument, and "pre-registration" is used ambiguously

**Location:** `manuscript.pdf` §1 paragraph 2 (p. 1); §4.5 (p. 8).

**Problem.** The required note on accepted-manuscript pagination is present, but it sits as two housekeeping sentences in the middle of the first of three motivating points, between the evidence and the sentence that completes it. Separately, "pre-registration code inspection" and "our pre-registration static code audit" use "pre-registration" to mean "carried out before registration", which a reader will first take to mean an inspection of the pre-registration. "Our prior-knowledge search" is an internal name for a literature search.

**Goal.** The pagination note placed where it does not break an argument (a note or the end of the paragraph would both serve), and unambiguous wording for what was inspected and when.

- Verbatim quote: "Throughout this article, page locators cite PDF pages of the accepted manuscript released with the project"

### S25 · SOFT · Study 6p and Study 7 are used before they are introduced

**Location:** `manuscript.pdf` §2 paragraph 1 (p. 2); §4.2 (p. 7); §4.3 (p. 7); §4.4 (p. 8).

**Problem.** The reader is told only that the meta-analysis adds "supplemental Study 6p and Study 7". That 6p is a pilot emerges in §4.4; what Study 7 was, and why its "counterbalanced order comparison" bears on moderator timing, is never said, although §4.2 and §4.3 both draw on it.

**Goal.** One clause at first mention saying what each supplemental study was, so later uses make sense.

- Verbatim quote: "The paper reports one survey analysis, five experiments, and an internal meta-analysis adding supplemental Study 6p and Study 7."

### S26 · SOFT · Statements: one 240-word sentence, and status wording that will be stale at release

**Location:** `manuscript.pdf` Statements (p. 10).

**Problem.** The Transparency Statement's sample flow is a single sentence of about 240 words held together by semicolons; it is the same information as §2 and Supplement Section B and would be far easier to read as a small table in the supplement with a pointer here. The AI Authorship statement describes later pipeline stages as "pending", which will be wrong in the released version, and it carries tool-log audit detail ("six data-aware items were quarantined") that exceeds the two or three sentences the rubric asks for.

**Goal.** A short Transparency Statement that points to a readable sample-flow exhibit; an AI Authorship statement that is brief and true at release.

- Verbatim quote: "while independent models are assigned for the pending editorial polish, final regression gate, and cold clean-room replay"

### S27 · SOFT · The supplement is hard to navigate from the main text

**Location:** `supplement.pdf` Sections A, C, F and final page; `manuscript_with_supplement.pdf`.

**Problem.** Several small things compound.

- The main-text Table 1 names checks in plain words and carries no IDs; the supplement uses only IDs (T1-01 to T1-09, C1 to C5, B-numbers) from its first paragraph, and the plain names do not reappear until p. 93. There is no crosswalk.
- Section C uses undefined codes in prose and tables ("G-MCMC", "F1", "F2", "primary").
- The supplement's reference list on p. 110 follows the package table with no heading.
- In the merged PDF the supplement restarts at page 1, so page numbers 1–12 occur twice.
- The registered check specification uses "oriented" (twice), a term the rubric excludes from human-facing prose; if that is frozen plan wording it should be marked as such.
- The pinned-package list occupies five pages in a single narrow column.
- Several table notes cite raw result paths.

**Goal.** A supplement a reader can enter from any main-text pointer: a short key mapping IDs and codes to the plain names used in the main text, a headed reference list, distinct supplement page numbers, and compact layouts for long lists.

- Verbatim quote: "Direct primary + F1 G-MCMC failures (16 cells)"

### S28 · SOFT · Results headings are long, and one relies on jargon

**Location:** `manuscript.pdf` §§4.2, 4.3, 4.5 headings (pp. 6–8); §5.1 (p. 9).

**Problem.** The §4.3 heading runs to 17 words and wraps to two lines; §4.5's carries a trailing qualifier. "Alternative Hypothesis Space" in the §4.2 heading is not a phrase a domain reader would use for "how the moderation hypothesis is specified". Social Impact and Responsibility is numbered 5.1 with no 5.2.

**Goal.** Headings of a line or less that state the finding in plain words, and a section structure without a lone numbered subsection.

- Verbatim quote: "4.3 Perceived Valuing of Group Differences Rises Clearly While Pooled Minority Valuing and White Inclusion Remain Unsettled"

## 3. Summary for Step 6D

| ID | Severity | Where | One-line defect |
|---|---|---|---|
| S01 | HARD | Abstract, §§1, 2, 4.1, 5 | Central 0.179 SD margin and rule never explained; seven names |
| S02 | HARD | Abstract | About 283 words, pipeline shorthand, coding errors absent |
| S03 | HARD | Whole main text | Over length through multi-section re-narration and repeated sentences |
| S04 | HARD | §2 | Protocol machinery in main text |
| S05 | HARD | §3 | Code errors and real reproduction result buried under runtime trivia |
| S06 | HARD | §§3, 4.1, 4.2, 4.4, 4.5 | Diagnostics without stated consequence |
| S07 | HARD | §§3–5, notes | Unexplained pipeline vocabulary |
| S08 | HARD | Table 2 | Telegraphic ledger with status jargon and non-comparable cells |
| S09 | HARD | §§4.1, 4.2, 4.4, Table 2 | Bayes factor direction flips; three values for one model |
| S10 | HARD | §§5, 5.1 vs Figure 1 | Performance expectations stated as inside the margin without qualifier |
| S11 | HARD | §4.2 | Reads as if the headline ideology comparison failed convergence |
| S12 | HARD | §4.1 heading | "Raises ... Lower Belonging" |
| S13 | HARD | §4.4 | Focal explicit-exclusion claim filed under coding errors |
| S14 | HARD | §4.3 | Substantive answer on White inclusion and valuing buried |
| S15 | HARD | Main text and supplement | Whose manuscript, supplement and tables; colliding table numbers |
| S16 | HARD | Supplement Table 8 | Thresholds print as blanks |
| S17 | HARD | Supplement Table 7 | 81 pages, three-word lines, overprinting |
| S18 | HARD | Supplement A–C | Mixed US and UK spelling |
| S19 | HARD | Supplement A vs §4.2 | Scorecard wording contradicts main text on the moderation mechanism |
| S20 | SOFT | §5 | Discussion re-reports; no return to prior literature |
| S21 | SOFT | Title | Garden-path title |
| S22 | SOFT | Throughout | Inconsistent statistical typography and APA details |
| S23 | SOFT | Figures 1–2 | Redundant axis wording; label and sample-size mismatches with prose |
| S24 | SOFT | §1, §4.5 | Pagination note placement; ambiguous "pre-registration" |
| S25 | SOFT | §2 | Study 6p and Study 7 not introduced |
| S26 | SOFT | Statements | 240-word sentence; "pending" status wording |
| S27 | SOFT | Supplement | No ID crosswalk, undefined codes, unheaded references, duplicate page numbers |
| S28 | SOFT | §4 headings, §5.1 | Long or jargon headings; lone subsection |

19 HARD, 9 SOFT. None requires new analysis or changes a registered rating. S10 and S11 should be checked against the saved results when revised, since both concern what the text says the numbers show.

STATUS: ok
