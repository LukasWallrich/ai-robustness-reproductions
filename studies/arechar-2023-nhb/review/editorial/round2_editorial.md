# Round 2 editorial review (Stage 6D)

Reviewed: the post-6C renders `manuscript/rendered/manuscript.pdf` (12 pages) and `supplement.pdf` (31 pages), against `rubrics/style_and_editorial.md`. All quotations come from the 6C snapshots in `review/editorial/`.

## Summary

The paper is accurate in substance and its exhibits are numbered, titled and noted, but it does not yet read easily. Three things hold it back:

1. **The abstract and title carry 6C's accuracy fixes as stacked qualifiers.** The abstract is within length (208 rendered words) but holds 18 numbers and does not let a reader follow the "every country" claim from the original statement to the update.
2. **Methods and the Discussion front-load procedure and repeat caveats.** Section 2.2 opens with the tool-call audit, the one decision rule a reader needs is harder to find than the list of numerical gates, and the same three caveats recur in two or three sections each.
3. **Four exhibits need repair.** Table 2 fails the cover-the-prose test, Figure S1 has a clipped legend, Table S2 words unresolved checks as "Withstood 0 of 1", and all three main tables break across pages.

Counts: 22 findings, 10 `HARD` and 12 `SOFT`. Main text is 5,136 rendered words against the 3,500–4,800 pacing target (`results/prose_audit.json`); findings S04–S07, S09 and S11 are where that length can come out without touching a Protected Distinction.

No Protected Distinction is inverted. Three are blurred outside their canonical homes (#1 in the Abstract, #7 in the Discussion, #8 in the title), two are loaded into the Abstract or Methods beyond what they need (#1, #15), and the disposition carries figures that do not match the render (S22).

What already works and should be left alone: finding-first headings in Sections 4.1–4.4; Figure 1 (legible, one sign convention, threshold lines labelled); captions all within 65 words; `S1`–`S31` pagination and landscape supplement tables, which are legible throughout; and a Social Impact section that addresses both this headline's use and AI-reproduction risk.

## Phase 1 — cold read

Read before opening any round 1 file, `results/`, or `intake/paper.pdf`. Pages were rasterised at 100 dpi (figures at 170–220 dpi) in the session scratch directory under `/tmp` and removed afterwards.

- **Title.** Declarative and scoped at 25 words, but the second clause does not parse in one pass and "Guarantees" names something I could not find the original authors offering.
- **Abstract.** Sentence 1 runs to 66 words and lists five conclusions; sentence 4 has 41 words, a semicolon, a parenthesis and "alongside". I could not tell what the "four unresolved positive-predictor comparisons" were four out of, or what "left three countries open" was open against. Terms arrive undefined: "Fixed-bank expected AUC", "headline-sampling uncertainty", "shared-headline dependence".
- **Methods.** Section 2.1's second sentence is a pagination convention. Section 2.2 tells me about 1,078 tool calls before it tells me what was tested. I had to read the decision-rule sentence three times and still could not put a number on the "half-baseline benchmark".
- **Results and Discussion.** The prose is correct but defensive: "rather than" appears about 14 times and "without" about 19 times in the body, mostly denying readings no reader has proposed. Mean sentence length is 28.5 words and a quarter of sentences exceed 35.
- **Exhibits.** Figure 1 is good. Figure 2 is small and most of its pooled diamonds hide their own intervals. Table 2's last two column headings mean different things in different rows. Every main table breaks across a page.
- **Supplement.** Usable and well laid out. Figure S1's legend is cut off at the right edge, and Table S2's "Withstood 0 of 1" reads as failure.

## Phase 2 — Protected Distinctions alignment

Status of each distinction in `round1_disposition.md` after 6C. "Intact" means present and correct at its canonical home.

| # | Distinction | Status | Findings |
|---|---|---|---|
| 1 | Title and Abstract scope boundary | Blurred in part: the two complete 16-country predictor sets are not recoverable from the Abstract. Also over-loaded: 6C met the nine-item Abstract inventory by apposition | S01, S02, S03 |
| 2 | Sample flow and the 78-record bridge | Intact at §2.1 | S06 |
| 3 | Source pools, denominators, non-independent reuse | Intact at §2.1, but the non-independence clause is hard to parse; the list's Sharing-control counts do not match the render | S06, S09, S22 |
| 4 | Ethics exemption versus data availability | Intact at §2.1; reads as a reply to a reviewer | S06 |
| 5 | Planned eligibility and decision rules | Intact at §2.2; the rule is buried and "baseline" has three senses | S05 |
| 6 | Translation scope, sign, warning, residuals | Intact at §3 | S07 |
| 7 | Tie credit; descriptive status of 15 ratings | Intact at §4.1; the descriptive status is dropped when restated in §5 and §5.1 | S10, S13 |
| 8 | Country-qualifier widths and fair attribution | Intact at §4.2, §5 and Table 3; the title's "Guarantees" pulls against it | S01, S08, S16 |
| 9 | Intervention variance mechanisms and Table 2 alignment | Intact in §4.3 prose; Table 2 does not yet deliver it without the prose | S11, S14, S18 |
| 10 | Retrospective attrition; prediction intervals | Intact at §4.3 | S11 |
| 11 | Measurement limits and quadratic provenance | Intact at §4.4 | S11 |
| 12 | Mechanism-correlation estimands; belief coding | Intact at §4.5; published baseline correlations absent from main text | S08, S12 |
| 13 | Scoped Discussion synthesis; crowd-ranking risk | Intact at §5 and §5.1; stated twice within one paragraph | S09, S11, S21 |
| 14 | Supplement scorecard, concordance, coverage | Intact | S19, S20 |
| 15 | AI independence, partial review, breach, lifecycle | Intact; tool-call accounting sits in Methods as well as Section E; Table S17 statuses now stale | S04, S09, S20, S21 |

## Findings

### S01 HARD — manuscript/manuscript.qmd, Title (p. 1; repeated on supplement p. S1)

"Guarantees" attributes to the original article something it does not offer: the word does not occur in `intake/paper.pdf`, and Section 5 itself says the authors reported signs and thresholds "rather than tested universal guarantees". A reader of the title alone will think the authors promised universality and this paper withdrew it. The three stacked modifiers before "Crowd Guarantees" also leave it unclear whether "Universal" and "Majority-Country" describe crowds or countries.
- Editorial goal: a title that parses in one pass and names the unresolved items by what they are in the source (country quantifiers and crowd thresholds).
- Protected Distinctions: keep #1 (associations and hypothetical sharing intentions, 16 convenience panels, unresolved items limited to universal or majority country claims and fresh-headline crowd thresholds) and #8 (no implication of author error).
- Verbatim quote: "Whereas Universal, Majority-Country, and Fresh-Headline Crowd Guarantees Remain Unresolved"

### S02 HARD — manuscript/manuscript.qmd, Abstract, sentences 1 and 4

The Abstract never says that the original claimed the analytic-style and accuracy-motivation associations "in every country" (original abstract, p. 1502), so the later update has nothing to attach to. "Four unresolved positive-predictor comparisons" gives no denominator: it can be read as four of five predictors, when it is 4 of 80 country intervals and two predictors hold in all 16 panels. The round 1 cold read raised the same doubt and it survives the rewrite.
- Editorial goal: a reader of the Abstract alone can state which original claims were universal and how much of each survives.
- Protected Distinctions: this is a blur of #1 (the two complete 16-country sets); resolve it inside the Abstract without importing the width rule from #8, whose home is §4.2.
- Verbatim quote: "alongside four unresolved positive-predictor comparisons"

### S03 HARD — manuscript/manuscript.qmd, Abstract (whole)

Style D asks for two or three headline numbers; the Abstract has 18. Six of them are the two full confidence intervals, and the unit ("of Sharing baseline") trails the first interval instead of the estimate. Sentence 1 packs five original conclusions into 66 words. Technical terms appear without a plain gloss. The cause is visible in Protected Distinction #1, whose second sentence lists nine items the Abstract "must distinguish": 6C satisfied each by inserting a phrase.
- Editorial goal: an Abstract that reads as an argument. Treat #1's items as distinctions the Abstract must not contradict, expressed in ordinary words, and take the number load down where #1 is silent (the intervals, the participant total, sentence structure).
- Protected Distinctions: #1 in full. In particular keep the denominator on both intervention percentages, ratio correction applying to interventions only, the contrast of 14 negative estimates with 5 intervals excluding zero, and numerical agreement stated separately from diagnostic flags. Do not add #5, #7 or #9 detail here.
- Verbatim quote: "kept the accuracy prompt (15.5%, 95% CI [7.8%, 23.3%] of Sharing baseline) and digital literacy tips (7.1%, 95% CI [3.0%, 11.2%]) positive"

### S04 HARD — manuscript/manuscript.qmd, §2.2, paragraph 1 (p. 3)

The subsection that should tell the reader what was tested opens with pipeline provenance and an audit of the review tool's calls. Three counts in one sentence (1,078, 67 of 92, 25) delay the design by a paragraph, and the same accounting already sits in Supplement Section E.
- Editorial goal: Methods states AI authorship and the blinding breach plainly and briefly, then moves to the checks; the accounting lives once in Section E.
- Protected Distinctions: #15 names §2.2 as a canonical home, so the disclosure itself stays here: role separation with recurring model families, an external review that was partial, the breach, and quarantine of affected findings. Only the tool-call arithmetic is surplus.
- Verbatim quote: "Auditing all 1,078 ReviScope tool calls showed 67 of 92 findings stayed outcome-blind"

### S05 HARD — manuscript/manuscript.qmd, §2.2, paragraphs 3–4 (p. 3)

Every "holds", "weakened" and "unresolved" in Results depends on one rule, and it is the hardest sentence in Methods to find and to read. It follows the partial-conjunction arithmetic, and "baseline" carries three meanings across the paper (the rerun estimate, the interval width of that rerun, and Sharing-arm discernment as a denominator). The half-baseline benchmark is named five times in the main text but never given a value, so a reader cannot see why an interval that "reaches" it is open instead of failed. The next paragraph then lists numerical gates ("score-sum and gradient-influence agreement", an undefined symbol for the lower Sharing bound) without saying what any of them protects; Supplement Section C already holds that list.
- Editorial goal: the reader meets the decision rule first, in plain terms, with what it is for; gates that do not affect a reported result are a pointer.
- Protected Distinctions: #5 in full, at §2.2: the one-sided .025/8 cutoff and its 99.375% interval, the supplementary role of Simes and prediction intervals, the per-check benchmark bases, the sign-only rule for raw-scale checks, the 1.5× width rule, and the belief-in-God eligibility rule stated as planned (13 countries is an observation, not the plan).
- Verbatim quote: "an interval spanning the null while reaching the benchmark is weakened if at most 1.5 times the baseline width, or unresolved if wider, never establishing absence"

### S06 SOFT — manuscript/manuscript.qmd, §2.1 (p. 2)

Three readability problems in one subsection. The second sentence of Methods is a pagination convention. The third bullet holds 14 numbers in 118 words, which is table content set as prose. Its closing clause, which carries the paper's non-independence disclosure, is a double negative that most readers will skip. Separately, the ethics-exemption parenthesis, with its "beside Data and Code availability" locator, answers a question the reader has not asked.
- Editorial goal: denominators a reader can scan, and the non-independence point as its own plain sentence.
- Protected Distinctions: #2 (four screening concepts; the 78-record reconciliation labelled retrospective), #3 (Accuracy-arm totals versus model-specific complete cases; standardisation before restriction; shared control; no independent corroboration) and #4 (ethics review is not data access) all stay at §2.1. Use the rendered Sharing-control counts, not those in the disposition (S22).
- Verbatim quote: "agreements across models reuse one study without independent sample corroboration or supplied inter-outcome correlations"

### S07 SOFT — manuscript/manuscript.qmd, §3 (pp. 4–5)

Section 3 is written for someone re-running the code. Main prose carries script file names, variable names, a seed call and float-storage detail, against the rubric's rule on raw paths and variable codes. "R 3.6.1 RNG" two lines after "R 4.6.1" looks like a typo to a cold reader. The first paragraph reports zero twice in brackets, which reads as template residue.
- Editorial goal: lead with what reproduced and the two values that did not, in words; leave file-level mapping to Tables S6–S7.
- Protected Distinctions: #6 stays at §3, each point once: corresponding fields for the unreleased data file, equivalence shown only on available inputs, translation limited to the focal analyses, no verified third-party bug (not proof of none), signed z in both rerun and recode, and the single covariance-repair warning kept apart from eligibility failure.
- Verbatim quote: "batched sampling and rank scoring were verified equivalent to the active R chain on available CSV inputs under R 3.6.1 RNG"

### S08 HARD — manuscript/manuscript.qmd, running prose in §4.2, §4.5, §5 and Statements

Pipeline vocabulary appears in running prose without explanation. "Equally defensible" and "inferior" are categories from Table S5, used twice as if they were ordinary adjectives; a reader cannot know they are formal positions. Others: "carried distinct registered implications", "passing countries", "delta-only", "original-fit", "positive baseline gate", "focal chain", "paper-intended review engine", "pending cold clean-room replay", "open-data and outcome-blind". Internal IDs appear in the File-Drawer Statement ("T2-01 through T2-03"), and the head-to-head contrast is set in code font in §4.3 while the same coefficients are set as mathematics in §4.5.
- Editorial goal: each term either replaced by what it means or defined once where first used.
- Protected Distinctions: the meaning behind "equally defensible" is protected by #8 at §5 paragraph 2 (a legitimate stronger question, not a correction of author error) and by #12 at §4.5. #15 protects the fact that the external review was meant to see only the paper and did not.
- Verbatim quote: "Verifying this departure shifted our evaluation of that choice from equally defensible to inferior (Table S5)."

### S09 HARD — manuscript/manuscript.qmd, §2.1, §2.2, §4.1, §5, §5.1 and Statements

The same facts are narrated in several sections. Non-independent reuse of one study appears in §2.1 and twice more within the first Discussion paragraph. The crowd result (three panels at 0.80, most at 0.90) is given with the same counts in §4.1, §5 and §5.1. The blinding breach is told in §2.2, §5.1 and the AI Authorship statement. The 1.5× width distinction appears in §4.2, Table 3 and §5. Lowest priority: sample-flow counts recur in the Transparency Statement.
- Editorial goal: each fact told once where it belongs; later sections interpret it and do not recite it.
- Protected Distinctions: several distinctions name two homes (#8: §4.2 and §5; #13: §5 and §5.1; #15: §2.2 and Statements), so the second home must still carry the distinction, as synthesis. #3 lives at §2.1 only; #13 needs one statement in §5 paragraph 1 that the sensitivity checks reuse one study, not two.
- Verbatim quote: "while reusing one experiment rather than providing independent replication"

### S10 SOFT — manuscript/manuscript.qmd, §4 opening and §4.1, paragraph 1 (p. 5)

Results opens with a sentence about its own ordering, and that ordering (crowd accuracy first, as "the largest practical update") differs from the title, Abstract and Discussion, which all lead with what held. In §4.1 the topic sentence promises the headline-sampling result, but the paragraph is about tie credit and states India's dependence on it twice in one sentence; the promised result arrives after the figure.
- Editorial goal: one visible ordering logic across Abstract, Results and Discussion, and a first Results paragraph that delivers what its topic sentence announces.
- Protected Distinctions: #7 keeps the tie-credit facts in §4.1 (registered half-tie quantity versus the original's strictly-higher wording; India's 0.793 plus half of 0.029), stated once.
- Verbatim quote: "which clears 0.80 even on the fixed bank only with half credit for ties"

### S11 SOFT — manuscript/manuscript.qmd, §4.3–§4.5 and §5 (pp. 7–10)

Many sentences end by denying a reading nobody proposed, which is how 6C attached each round 1 caveat. Individually they are accurate; together they bury the result. Two Discussion sentences are close to unparseable: the 43-word sentence beginning "Separately, under independent pooling reusing the same study", and the limits sentence quoted below, where "leaving" has no clear subject. Discussion paragraph 4 has no topic sentence, and "national benchmarks in five countries" appears there without earlier explanation.
- Editorial goal: say the result, then the one qualification that changes how to read it, in separate sentences.
- Protected Distinctions: every one of these qualifiers is protected at its home and must survive once there: #9 (head-to-head contrast is neither a subtraction of Table 2 rows nor a test under the combined correction), #10 (no inference of zero Tips heterogeneity), #11 (ceiling pattern does not prove a response-style account), #12 (counterfactual correlation is not a partition of the observed one) and #13 (attention checks concern one pre-task screen).
- Verbatim quote: "hypothetical sharing without released presentation order leaving trial decay and field transfer beyond U.S. Twitter evidence untested"

### S12 SOFT — manuscript/manuscript.qmd, §4.5, paragraphs 1–2 (pp. 8–9)

The main text says the mechanism correlations "survived" but never gives the published values they are compared with; those appear only in Table S11. The first paragraph also presents a counterfactual benchmark before any observed correlation, so the reader meets the caveat before the finding.
- Editorial goal: the reader sees the original value, the re-estimated value and the size of the change before the methodological caution.
- Protected Distinctions: #12 at §4.5 (between-arm gap precludes within-person inference; the counterfactual correlation is a benchmark; split halves add noise; no direct process measure).
- Verbatim quote: "Positive mechanism correlations nonetheless survived every check."

### S13 SOFT — manuscript/manuscript.qmd, §5 paragraph 2 and §5.1 (p. 10)

Section 4.1 is careful that the 15-rating comparison with 0.90 is descriptive and has no registered country-count rule. When the Discussion and Social Impact restate it, they use the same words ("open", "unresolved") as for the registered 10-rating test, so the two read as equally formal.
- Editorial goal: the descriptive comparison stays visibly descriptive wherever it is mentioned, in a word or two.
- Protected Distinctions: this is a blur of #7 outside its canonical home; fix by wording in §5 and §5.1, not by repeating §4.1's detail.
- Verbatim quote: "and most countries open against 0.90 at 15 ratings"

### S14 HARD — manuscript/manuscript.qmd, Table 2 and note (pp. 7–8)

Table 2 fails the cover-the-prose test. For the six association rows the note identifies "Sample restriction" and "Alt. specification" only by check ID, so a reader cannot tell they are attentive-only and attention-adjusted fits. For the two intervention rows the same columns hold different analyses (complete responders; the raw 0–1 interaction), and "Primary correction" adds a second fix. Two cells hold two estimates each. The column heads therefore label three different contrasts depending on the row.
- Editorial goal: a reader with only the table and note can say what each cell estimates and what it is compared with; one quantity type per column.
- Protected Distinctions: #9 (independent versus shared-headline pooling labelled; complete-responder fit shown beside its matched full-sample comparator; raw units marked where they occur), #10 (complete-responder fit labelled retrospective) and #3 (denominator pointer in the note).
- Verbatim quote: "whereas Sample restriction and Alt. specification (T1-05) retain independent pooling and compare with Original rerun"

### S15 SOFT — manuscript/manuscript.qmd, Tables 1–3 (pp. 3–4, 7–8, 9–10)

All three main tables break across pages. Table 2 is the worst case: the digital-literacy-tips row sits alone on page 8, separated from the accuracy-prompt row it is compared with. Table 3's note, which defines the two rating labels and the source keys, falls on the page after the table.
- Editorial goal: each table and its note readable without turning a page, or broken at a meaningful boundary.
- Protected Distinctions: none affected; layout only.
- Verbatim quote: "Pooled truth-discernment associations and sharing-intervention effects across original, corrected, and sensitivity specifications."

### S16 SOFT — manuscript/manuscript.qmd, Table 3 and Table 1 (pp. 3, 9)

Table 3's "Revised finding" cells are compressed to shorthand that needs the prose to decode: "2/4 complete (16/16)", and two-letter country codes that are never expanded. A source key wraps across a line. Table 1 uses claim IDs six pages before Table 3 gives the claims they refer to.
- Editorial goal: cells a reader can decode from the table and its note alone.
- Protected Distinctions: #8 names Table 3 as a home: keep the two complete predictor sets, the three wide exceptions versus China's narrower interval, and the single group test for individual responsibility (p = .668; 5 of 16).
- Verbatim quote: "2/4 complete (16/16); 61/64 CIs > 0"

### S17 SOFT — manuscript/manuscript.qmd, Figure 2 and construct labels (p. 6)

The note says the diamonds show pooled 95% intervals, but in five of six panels the marker covers its interval completely. In-figure text is markedly smaller than the body text at printed scale, short of the rubric's "enlarged and legible". Construct labels also drift: the democracy item is "valuing democracy" in prose, "Importance of democracy" in Tables 2–3, "Value of democracy" in Figure 2 and "democratic values" in the Discussion; the analytic-style pair has three names ("analytic cognitive style", "analytic style", "analytic engagement"); "panels" and "countries" alternate.
- Editorial goal: a figure that shows what its note describes at reading size, and one name per construct.
- Protected Distinctions: #3 (the Figure 2 note keeps the Accuracy-arm total and the model-specific complete-case range) and #1 (convenience panels, not national populations).
- Verbatim quote: "Diamonds show original DerSimonian–Laird pooled 95% intervals"

### S18 HARD — manuscript/supplement.qmd, Figure S1 (p. S14)

The legend inside the figure is clipped at the right edge and ends mid-word ("includes zer"). The dashed Fieller extensions are also faint against the grey bands.
- Editorial goal: a complete, legible in-figure legend.
- Protected Distinctions: #9 places the Tips disagreement between delta-method and Fieller intervals (Australia, Italy) in Figure S1; the open-circle convention must remain tied to the delta-method interval.
- Verbatim quote: "Per-country and pooled relative sharing-intervention effects across 16 countries with delta-method and Fieller 95% intervals."

### S19 HARD — manuscript/supplement.qmd, Table S2 (pp. S2–S3)

Four rows say "Withstood 0 of 1 core check" where the check left the claim unresolved or weakened, not refuted; one of those rows is rated Qualified. A reader will take "0 of 1" as failure, which is the misreading Section 5.1 warns against. The rubric asks that these summaries separate failed from unresolved or infeasible comparisons. One boilerplate sentence also repeats in all nine rows and another in six, where a keyed note would do.
- Editorial goal: scorecard wording from which a reader can tell failed, unresolved and held apart.
- Protected Distinctions: #14 (the dagger and double-dagger overlap notes; counts not summable) and #8 (unresolved is not refuted). Rating labels must continue to match `results/verdicts.json`.
- Verbatim quote: "Withstood 0 of 1 core check."

### S20 SOFT — manuscript/supplement.qmd, Table S5, Table S17 and Section F (pp. S6–S8, S29–S30)

Residue that a reader will notice. Table S17 and Section F report lifecycle status as of 6C ("In progress (Stage 6C)", "Scheduled"), and identify roles by stage codes. Table S5's "Basis" column cites the original by PDF page (7, 8, 9) while the rest of the paper uses journal pages, uses a US spelling, and calls the original article "the manuscript". If that column is frozen registered wording, it is not labelled as such. Sections B and D are cited from the main text only by table number.
- Editorial goal: statuses true at release; one pagination convention or a visible label on frozen text.
- Protected Distinctions: #15 (human sign-off and the cold replay stay explicitly pending) and #14.
- Verbatim quote: "headline-sampling intervals are required for generalization beyond this stimulus bank"

### S21 SOFT — manuscript/manuscript.qmd, §5.1 and AI Authorship statement (pp. 10–11)

Social Impact meets the rubric on both prongs. Three smaller points. It restates the crowd counts a third time (S09). It asserts an equivalence of harms that nothing in the paper supports. And it credits multi-model pipelines with enforcing pre-registration in the same paragraph that reports this pipeline's review tool breaching blinding. The AI Authorship statement is two sentences but about 110 words, against the rubric's brief statement with a pointer to Section F.
- Editorial goal: reflection without re-narration or unsupported comparison; a short authorship statement.
- Protected Distinctions: #13 (risk framed as mistaking pairwise ranking for false-flagging rates; no regional claim) and #15 (recurring model families, partial review, breach, pending sign-off each disclosed once in Statements).
- Verbatim quote: "prematurely discarding verified average gains is as damaging as overgeneralising fixed-bank crowd thresholds"

### S22 SOFT — review/editorial/round1_disposition.md, Protected Distinctions #3 and row E22 (no manuscript change)

Two figures in the disposition differ from the render. Distinction #3 gives the shared Sharing control as 8,487 participants and 167,561 ratings; the manuscript gives 8,631 and 170,511, bound to the saved arm flow (8,672 screened less 41 with no ratings; `results/tier2/T2-03.json`), and the four arms then sum to 34,286 and 676,605. I could not find the disposition's figures in `results/`. Row E22 gives Australia's delta-method lower bound as −0.0027; the supplement renders −0.0026. The manuscript appears correct in both cases.
- Editorial goal: the 6E audit table and the 6F gate check #3 and #9 against the rendered, results-bound values, and nobody "restores" the disposition's figures.
- Protected Distinctions: #3 and #9 (wording of the list, not the manuscript).
- Verbatim quote: "Sharing control participants (8,631 raters; 170,511 ratings)"

STATUS: ok
