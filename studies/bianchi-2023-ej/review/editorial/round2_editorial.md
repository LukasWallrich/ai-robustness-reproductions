# Round 2 Editorial, Parsimony and Reader-Experience Review (`bianchi-2023-ej`)

Step 6C. Read from the accuracy-final PDFs (`manuscript.pdf`, 12 pages; `supplement.pdf`, 43 pages; merged, 55 pages), with every manuscript page and every supplement page rasterised and inspected. Quotes are taken from the `review/editorial` snapshots. No manuscript or analysis file was edited.

## Editor's verdict

Not yet ready to read. The science is in good order and the skeleton is right: Results open on Figure 1, headings are plain, no internal IDs or formal verdict labels appear in the main text, natural-language check names are used, and Social Impact and Responsibility addresses this reproduction as well as the target study. What fails is the reading experience. The main text reads as a compliance ledger written for an auditor: the same three findings are told five times, the headline rests on a five-outcome rule and a "core check" vocabulary that the reader is never given, and the Results paragraphs carry row counts, bandwidth lists and cross-tabulations whose relevance is not stated. Two wording habits also mislead: the title says estimates weaken where two of the five checks leave them unchanged or larger, and "across zero" is attached to estimates that stay positive.

16 HARD and 8 SOFT findings follow, ordered by how much each would change what a reader takes away.

**Guardrail for Step 6D.** Much of the density was added in Step 6B to satisfy accuracy findings (E07, E08, E11, E14, E15, E16). Those facts are settled and must survive. The editorial goal throughout is to state each once, in the place it belongs, and to let Supplement Section C carry operational detail it already contains (cluster counts, Conley bandwidths, row-flow changes, the nursery cross-tabulation and the multiplicity adjustments are all already there). Nothing below asks for a number to change or a registered rating to move.

## Measured against the rubric

| Metric | Value | Rubric line | Reading |
|---|---|---|---|
| Rendered main words (incl. tables, excl. Statements and References) | 5,285 | target 3,500–4,800; HARD above ~5,500 | Above target, below the HARD line. S06–S11 would bring it inside the target. |
| Mean prose sentence length | 23.2 words | ≤ 26 | Passes on average, but the mean hides the problem: Results and Computational Reproduction hold a dozen sentences of 46–67 words. |
| Sentences over 35 words | 13.5% | ≤ 25% | Passes. |
| Abstract | 243 words; sentence lengths 33, 18, 27, 28, 19, 42, 43, 31, 31 | 150–250 | In range but telegraphic (S04). |
| Table 2 note | 70 words | ≤ 65 | Over (S12). |
| Other captions and notes | 15–62 words | ≤ 65 | Pass. |
| Body paragraphs | median about 125 words, ten over 150 | none | Dense blocks at a 113-character line measure (S23). |
| Prime apostrophes in PDFs | 0 | 0 | Pass. |
| Formal verdict labels in main text | 0 | 0 | Pass. `untested` appears four times in its plain sense, matching the claim's status; no finding. |
| Internal IDs in main text | 0 | 0 | Pass. |
| Supplement sections cited from main text | A–F all cited | all | Pass. |

## HARD findings

### S01 — HARD — `manuscript.pdf` p. 1, title (and supplement title)

The title says the aggregate estimates "weaken across core checks". The paper's own results say otherwise for two of the five labour checks. Assignment-group clustering leaves every point estimate identical and changes intervals only. Province-by-year effects make all four female headcount estimates larger than the rerun original (Supplement Table 9: 16.37 against 15.30 and 23.43 against 22.78 for the labour force; 15.63 against 13.21 and 20.34 against 18.07 for employment); only the gap estimate falls. Step 6A finding E03 asked for attenuation and wider uncertainty to be kept apart, and the title still merges them. It also uses "Core Checks", a pipeline term the reader has not met, and runs to 22 words. All four tested claims received the same formal rating, which makes the asymmetric framing of the two halves harder to defend. Goal: a shorter title that a reader outside the pipeline can parse and that claims no more than the evidence shows, namely that the aggregate labour-supply result is less certain than published and that the enrolment result is sensitive to baseline trends.

- Verbatim quote: "Aggregate Female Labour-Supply Estimates Weaken Across Core Checks and Nursery Enrolment Depends on Baseline Trends in Bianchi, Giorcelli, and Martino (2023)"

### S02 — HARD — `manuscript.pdf` pp. 1, 2, 6, 8, Abstract (twice), §1 para 4, §4.1 para 6 (twice), §4.2 para 2

Six sentences say that a check shrinks, attenuates, weakens or pushes an estimate "across zero". In every case the point estimate stays positive and it is the interval that includes zero (matched-pair-by-year headcounts of 9.97 and 5.26; province-by-year spending share of 0.045 and facility count of 0.005; 2011 employment of 16.74). A reader who meets "shrink all four headcounts across zero" in the abstract will reasonably infer a sign change or a null estimate. This is the reading the Discussion itself warns against. Goal: wherever this construction appears, make the grammatical subject the interval, and reserve verbs of shrinking for cases where the estimate actually fell, with the size of the fall.

- Verbatim quote: "matched-pair-by-year effects shrink all four headcounts across zero"

### S03 — HARD — `manuscript.pdf` pp. 3, 6, 9, §2 para 6, Table 2, §4.4

Section 2 promises one sign convention with a single exception, the employment gap. Section 4.4 contains a second, undeclared one. The four labour slopes are reported "per fewer term", which is the interaction coefficient multiplied by −1 (the supplement states this as a formula). Two sentences later the nursery-pupil mayoral-term interaction is given as −2.63, which is the raw coefficient per additional term (`results/tier1/T1-09.json`, `A10/census/iscritti_nido_2/term`, anchor estimate −2.633). The same moderator is therefore signed in opposite directions within one subsection, and the minus sign reads as "opposite to the claim" when in the flipped convention it would point the same way as the labour slopes. Table 2 labels the unit "women/term" without "fewer". The manuscript also never says which direction of mayoral terms means more competition, so "per fewer term" has nothing to attach to. Goal: tell the reader once how each competition measure is oriented, report every mayoral-term quantity in the same orientation in prose, Table 2 and the supplement, and make the Section 2 statement of the convention true.

- Verbatim quote: "We use one sign convention throughout: natural signs for all outcomes except the male–female employment gap, multiplied by −1 everywhere so positive values uniformly denote a narrower gap."

### S04 — HARD — `manuscript.pdf` p. 1, Abstract

The abstract has the right ingredients in the right order and is within the word limit, but it is written in shorthand that only someone who has read the paper can decode. It leans on terms defined later or never ("core check", "post-only", "corrupted size controls", "sparse upper support", "secondary prose discrepancies", "high young-parent municipalities"), packs two interval parentheticals into 42- and 43-word sentences, and drops "within-subgroup gain 16.3%" with no mention of the "up to 20%" figure that gives it meaning. The closing clause is not a sentence a reader can interpret: "municipal sensitivity" is not a thing, and it is unclear whether the uncertainty comes from the checks, the missing microdata or both. The rubric's test is a reader who opens nothing else. Goal: fewer findings stated in full sentences, each with one estimate, every term either plain or glossed in passing, and a final sentence that says plainly what remains unknown and why.

- Verbatim quote: "with municipal sensitivity and restricted microdata, childcare-driven maternal employment remains uncertain"

### S05 — HARD — `manuscript.pdf` pp. 1–3, 5, 9, Abstract, §1 para 4, §2, Table 1, §4.1 para 1, §5 para 1

The headline for the paper's first finding is a conjunction rule: the labour claim counts as preserved only if all five outcomes exclude zero at 90% within a check. The manuscript states the verdict of that rule five times but never states the rule or defends it. "Required" appears with no indication of who requires it or why five-of-five is the right bar for a claim that bundles participation, employment and the gap. Without that, a reader sees four of five outcomes surviving the clustering correction, with the fifth moving from a lower bound of 2.44 to −0.15, and cannot tell why this is presented as failure. The same passage depends on "core check", used 15 times including in the title and abstract and never defined; on Table 1's role labels ("Core correction", "Core, equally defensible", "Separate sensitivity"), which are not explained before the table; and on two different sets of five (clustering, province, matched pair, Poisson and pre-trend for labour; clustering, size controls, province, matched pair and Poisson for nursery) that the reader must reconstruct from the figures. This anchors the Results on the mechanics of the scorecard, which the rubric asks to keep in Supplement A. Goal: one short passage in Section 2 that says in plain words what distinguishes the main checks from the separate sensitivity check, which checks apply to which claim, and why the labour claim is read as a joint pattern; then let Section 4.1 lead with what happened to the estimates.

- Verbatim quote: "yet no core check preserves all five required outcomes above zero at 90%"

### S06 — HARD — `manuscript.pdf` pp. 2–4, 9–10, §1 para 4, §2, §3, §4.5, §5 paras 1–2 and 4, §5.1 para 1

The same material is narrated repeatedly. (i) The three main findings are told in the abstract, again in the last paragraph of the Introduction, in Results, in the first two Discussion paragraphs (which re-list which checks kept which outcomes) and once more in the first Social Impact paragraph. (ii) The restricted social-security data are explained in the Introduction, Section 2, Section 3, Section 4.5, the Discussion and the Transparency Statement; "p. 1738" is cited 11 times, and the journal's temporary access is described three times in near-identical words. (iii) Section 4.5 is a Results subsection that contains no result and restates Sections 2 and 3, including a near-verbatim repeat of the sentence that public municipal comparisons cannot isolate childcare from other services. (iv) The distinct roles of the two checks informed by Chavez (2026) are spelled out in Section 2, in the Table 1 note and again in the Discussion's limitations. (v) The Conley bandwidth result is given in Section 4.1 and again in the limitations paragraph. A reader finishes with the impression of a longer and less certain paper than the evidence warrants, and roughly 600–800 words are spent on restatement. Goal: each point made once where it belongs. The Introduction should end by saying what was done, leaving findings to Results; the Discussion should interpret, with no second inventory of checks; the restricted-data scope should have one home; and the disclosure about Chavez (2026), which Step 6A required, should be kept but stated once in prose with the table carrying the labels.

- Verbatim quote: "Although The Economic Journal obtained temporary access and checked those scripts prior to publication (p. 1738), leaving this claim unexamined here reflects restricted external access rather than evidence against it."

### S07 — HARD — `manuscript.pdf` pp. 2–4, §2 paras 4–6, Table 1 note, §3 para 1

Section 2 drifts from describing a study to describing a pipeline. The rubric names "locked" as opaque internal vocabulary, and the main text has "pre-lock" and "post-lock" candidates, a plan "locked under Git tag" with the raw tag and an ISO date (repeated verbatim in the Protocol Registration statement), "zero post-lock amendments", "no locked target", a "target suite", "unsealing", "every tool call audited for blinding", "prior-informed", "standing rules", "standing judgements", and a pointer to "completed versus scheduled stage status". The Table 1 note tells the reader where to find "internal IDs". Most damaging, the reader is told in Section 2, in the Table 1 note and in Section 4.2 that a check does or does not alter "formal ratings", and once that a component is "reported without a formal label", but the main text never says what a formal rating is or what any claim received. That is machinery without its output. Goal: Section 2 should tell a reader in ordinary words that the plan was registered before the outcome data were opened and never amended, who planned it, and which two checks drew on the public critique; the registration record, audit counts, tag and candidate tallies belong in the Protocol Registration statement and Supplement Sections A and E. Either give the reader one plain sentence on what the supplement's ratings are and that all four tested claims received the same one, or stop referring to them in the main text.

- Verbatim quote: "yielding ten pre-lock external candidates and zero post-lock candidates"

### S08 — HARD — `manuscript.pdf` pp. 5–6, §4.1 paras 2–6

The labour section reports diagnostics without saying what they are for, and one conclusion does not follow from its premises. The clustering paragraph gives group counts for the labour panel, then singleton counts for the nursery-pupils panel (a different outcome, in the labour section), and concludes "therefore" that assignment-group clustering is preferable. Group sizes do not establish that; the design argument (exposure assigned at group level) does, and it was already made. The paragraph then lists five further intervals (province clustering and four Conley bandwidths) with no explanation of what a bandwidth is, why 50 to 1,000 km were chosen, or what the reader should conclude from the largest one excluding zero. Elsewhere the shares of treated rows in "single-arm province-years" are given with no statement that this is a check on whether enough within-province comparison remains; and the pre-trend paragraph ends on an unrelated result, clustering applied to a rate outcome from the original's Figure A6, without saying why a rate matters when every other outcome is a headcount. Goal: for each diagnostic kept in the main text, one clause on what it tests and what it implies for the labour claim; move counts and bandwidth lists that serve only as an audit trail to Supplement Section C, where they already appear; give the rate-based outcome its own short, motivated place or leave it to the supplement.

- Verbatim quote: "Assignment-group clustering is therefore methodologically preferable."

### S09 — HARD — `manuscript.pdf` pp. 7–8, §4.2 paras 2–5

The nursery section contains the reproduction's most concrete discovery, impossible values in the original's control variables, and buries it in row arithmetic. The corruption paragraph gives five row counts and two row-flow changes before reaching the result that matters (the nursery differences survive clean controls), then closes on an unintroduced alternative (adding altitude) that reverses the impression in one clause. The province-by-year and baseline-trend paragraphs carry fitted-row counts in parentheses, a "common-sample rerun" distinction, and estimates printed to four decimals. The measurement paragraph has a 59-word sentence with seven counts and a nested parenthetical, after which the reader is told only that the two fields "do not align cleanly". Paragraph openers assert importance ("Two strong pieces of counter-evidence", "Worse") where the numbers should carry it. Because "corrupted size controls" is also mentioned in the abstract, Introduction, Table 1 and Section 3 before this paragraph explains it, the finding is both forward-referenced and under-told. Goal: explain the corruption once, clearly and early in the section, with what was wrong, how it was repaired and what happened to the estimates, in that order. Keep the two challenges to the nursery result as the section's second movement, each with its estimate and one sentence on why the alternative is credible. Send row counts and the full cross-tabulation to Supplement Section C and keep in the main text only the proportion that makes the measurement point.

- Verbatim quote: "Across all 29,031 balance-sheet rows, cross-tabulating the recorded nursery-presence indicator against recorded public nursery facilities shows 7,775 rows with positive presence and zero facilities"

### S10 — HARD — `manuscript.pdf` pp. 8–9, §4.3 para 2, §4.4 para 1

Two statistical procedures are introduced with no account of what they check. In Section 4.3 the reader meets "six cut-off-by-year interactions", a "familywise 0.10 criterion", Bonferroni intervals and Holm p-values in one 55-word sentence. Nothing has said that the original tried several subgroup cut-offs, which is the only reason a multiplicity adjustment is relevant, and the sentence ends without a conclusion: one adjustment says the top-quartile result fails and the other says it passes. In Section 4.4 the core sentence is 67 words and holds four intervals; "algebraically equals the linear per-term slope" is stated without the consequence, which is that this check cannot disagree with the original and tests only whether the result can be expressed inside the observed range. Goal: say why multiplicity arises here and what the two adjustments jointly imply for the subgroup claim; say plainly that the political-competition check re-expresses the original estimate, so the informative content of that subsection is the three limits that follow.

- Verbatim quote: "Second, across the six cut-off-by-year interactions at a familywise 0.10 criterion, Bonferroni-adjusted 90% intervals cross zero for the top quartile and exclude zero only for the median split"

### S11 — HARD — `manuscript.pdf` p. 4, §3 paras 2–5

Computational Reproduction ends on a number that will alarm readers and is never interpreted: the independent recode matched 31 of 101 printed values and agreed with the translation on 15 of 100. The paragraph does not say what the recode is for, whether 31 is good or bad, or what it implies about the original article. The answer appears to be reassuring (the gaps trace to four documented specification differences, the published text does not pin those choices down, and none bears on a focal estimate), but the reader must infer it. Other sentences in the section are opaque for different reasons: "period reghdfe" uses "period" as an unexplained adjective, twice; the sentence about `lincomest` and `parmest` cannot be parsed by anyone who has not read the script and does not say what follows for the published figure; "1,057 distant municipalities (1,057 in the census)" repeats itself; and the paragraph opener about "three layers" announces a structure in place of a finding. Goal: open the section with the bottom line (headline estimates reproduce; fourteen values do not, none of them a headline estimate), state the purpose and the lesson of the recode in a sentence each, and for every listed discrepancy say whether it matters for a claim.

- Verbatim quote: "An independent clean-room R recode written strictly from the Methods text and codebooks matched 31 of 101 computable printed values"

### S12 — HARD — `manuscript.pdf` p. 6, Table 2

Table 2 does not earn its place as built. Every value in it is also in the prose, and four of its intervals appear a third time in the abstract. The "highlighted check" column has no stated selection rule: for 2011 labour force it shows the Poisson model (19.40 [−2.51, 40.75]) although matched-pair-by-year effects reduce that estimate more (18.19 [−1.39, 37.76], Supplement Table 9); most rows show the least favourable check, the nursery-presence row a favourable one, and the three enrolment rows the separate sensitivity check that the text says stands outside the main set. A reader scanning the table sees thirteen outcomes each paired with one alternative and cannot know that most outcomes held under most checks. The last row shows identical numbers on both sides with no explanation, and the row above it compares two different quantities. Rounding differs from the prose for the same estimates (0.004 [−0.854, 0.863] against 0.00 [−0.85, 0.86]; 0.004 [−0.010, 0.019] against 0.0044 [−0.0102, 0.0190]). The note is 70 words. Goal: decide what the table is for. Either it becomes the single home for the numbers, with a transparent rule for what each row shows (for example the range across the main checks, or how many checks kept the interval above zero) and the prose freed to describe patterns, or it is cut and Figures 1 and 2 carry the overview. Whichever is chosen, one rounding for each estimate everywhere.

- Verbatim quote: "Summary of reference rerun and highlighted alternative estimates across the four open focal claims."

### S13 — HARD — `manuscript.pdf` pp. 5 and 7, Figures 1 and 2

Figure 2 has overprinted and clipped panel titles in the rendered PDF. In the top row "Nursery pupils (DiD, 1991–2011)" runs into "Under-three share (pp, DiD)"; in the bottom row "Has nursery (0/1, post-only)" collides with "Nursery spending (pp, post-only)", whose opening letters are overwritten, and the last title is cut off at the page edge as "Public nurseries (count, post-onl". The grey "Not applicable" labels sit on the gold dotted reference lines and are struck through by them, and the figure has no legend, so the four marker types can be decoded only from the note. In Figure 1 the "Linear only" label in the gap panel is likewise hidden behind the gold line. Figure 1 is otherwise legible and well placed. Goal: every panel title fully readable at page width with no collision, annotations clear of reference lines, and marker meanings available on the figure itself. Shorter panel titles with the design and unit moved to row labels or the note would solve most of it.

- Verbatim quote: "Municipal nursery enrolment changes (top row, 1991–2011) and post-only provision differences (bottom row, 1998–2010) across core checks and the separate baseline-trend check, with 95% confidence intervals."

### S14 — HARD — `manuscript.pdf` throughout; `supplement.pdf` p. 1 and all table captions; merged PDF

Exhibit and section references to the original article and to this article are indistinguishable. In the main text "Table 1" means this paper's check table in Section 2 and the original's descriptive table ("Table 1 panel D") in Sections 3 and 4.5. "Table 5", "Figure 4", "Figure 5", "Figure A6", "Section 2.2", "Section 3.2", "Section 3.5", "Section 3.6" and a bare "panel C" all refer to the original with no marker, alongside this paper's own Figure 1, Figure 2, Table 2 and Sections 2 to 5. The supplement then restarts its own numbering at Table 1, so the merged PDF contains two different Tables 1 and 2, and the main text's "Table 2" (results summary) is not the supplement's "Table 2" (registration record). Supplement Section A's opening paragraph uses "Table 5" for the original's nursery table and for this supplement's check specification within a few lines. The original's "Online Appendix" and this paper's "Supplement" add a third layer. A reader cannot follow a cross-reference without guessing whose exhibit it is. Goal: a single visible convention, stated once, that marks every reference to the original's exhibits and sections as the original's, and supplement exhibit numbers that cannot be mistaken for main-text ones.

- Verbatim quote: "Table 3 gives the formal scorecard, Table 4 provides the verbatim claim ledger with published journal pages, Table 5 documents all registered checks"

### S15 — HARD — `supplement.pdf` pp. 9–36, Tables 8 and 9; p. 1

The supplement's two largest tables are cramped to the point of overprinting. Table 8 (the value-by-value concordance) runs for 23 pages, from p. 9 to p. 31, because its "Attributed cause" column is about 20 characters wide and each cell wraps to 15–25 lines; the same boilerplate explanation is repeated for dozens of rows. Its first column holds raw identifiers too long for the cell, which overprint the "Reported" column so that neither can be read (for example `t5_sharepopnursery_ry_b` over 0.039 on p. 21). In Table 9 the "Cell label" and "Leg label" columns collide wherever the label is `weakened_uncertain` (pp. 32–35). On p. 1 the classification labels are printed with literal backtick characters around them. More than half the supplement is a ribbon of repeated text, and the two tables a reader most needs for checking a value are the hardest to read. Goal: no overprinted cell anywhere; a concordance a reader can scan, with a plain description leading each row, the identifier secondary, and repeated causes stated once and referred to by a short key; code-styled labels rendered as code with no stray markup.

- Verbatim quote: "Reported values against the translated original code and the independent clean-room recode."

### S16 — HARD — `supplement.pdf` pp. 13–30, Table 8 row descriptions

The main text is consistently British. The supplement is mixed: the Table 8 row descriptions and attributed causes use "program" seven times for a local-development programme, "standardized" twice and "percent" twice, while the main text writes "standardised" and the supplement itself uses "labour" throughout. ("Welfare programs" in Table 4 is a verbatim quotation from the original and should stay.) The CRediT role names "Conceptualization" and "Visualization" are the taxonomy's own spelling and can stay. Goal: British spelling in every author-written description and label in the supplement.

- Verbatim quote: "text: difference in probability of a local-development program (percentage points)"

## SOFT findings

### S17 — SOFT — `manuscript.pdf` pp. 7–10, §4.2, §4.4, §5

The register drifts from matter-of-fact to emphatic. "Genuine data corruption", "Worse", "Two strong pieces of counter-evidence", "Three major limits", "two serious challenges", "clear limitations" and "sharply" (four times) tell the reader how to feel about numbers that are already on the page. "Establishing that choice as an error" is a verdict where a description would be more persuasive and fairer to the authors. Goal: let estimates and counts carry the weight; drop intensifiers and announcements of importance.

- Verbatim quote: "Auditing the post-only provision regressions uncovered genuine data corruption in the original administrative controls, establishing that choice as an error."

### S18 — SOFT — `manuscript.pdf` pp. 9–10, §5 paras 1, 2 and 4

Several Discussion sentences are commentary on the paper's own presentation and say nothing about the study: the instruction that readers "should update their beliefs in a clear order of consequence", findings that "merit equal prominence", a closing sentence about what "stating these confirmations plainly" achieves, and the filler opener to the limitations paragraph. They also produce the summarising paragraph endings the rubric asks to avoid. Goal: open each Discussion paragraph with its substantive claim and end it when the claim is made.

- Verbatim quote: "Readers of Bianchi et al. (2023b) should update their beliefs in a clear order of consequence."

### S19 — SOFT — `manuscript.pdf` p. 10, §5 para 3

The Discussion introduces new factual material that Results never established and that carries no citation: two later tax changes (a 1999 income-tax surcharge and a 2008 main-residence exemption) and "rising foreign-resident populations" blended into the headcounts. These may be right and may matter, but a reader cannot tell whether they come from the original article, the planning memos or general knowledge. Goal: source each (a page in the original, a reference, or the supplement's list of unresolved threats) or drop it.

- Verbatim quote: "the 1999 municipal income-tax surcharge and the 2008 main-residence exemption"

### S20 — SOFT — `manuscript.pdf` pp. 1–3, §1 para 2, §2 para 3

Page locators are stacked up to four deep on nearly every sentence of the claims paragraph and the limits paragraph, which makes two of the most important orienting paragraphs hard to read. The exact locations are already in Supplement Table 4. Goal: one locator per claim in the main text, with the full list left to the supplement's claim ledger.

- Verbatim quote: "(pp. 1738, 1740–1741, 1765, 1770)"

### S21 — SOFT — `manuscript.pdf` pp. 3 and 5–9, Table 1, Figures 1–2, §4

Check names drift between exhibits and prose. Table 1's "Linear pre-trend continuation" is "Continue pre-reform slope" in Figure 1; "1991 census size controls" is also "1991 size controls", "clean 1991 census controls" and "repairing corrupted size controls"; "assignment-group clustering" sits beside "pair clustering" (a different estimator) and "treatment assignment group"; and the separate check is "baseline-by-year enrolment trends", "baseline-by-year trends", "baseline-by-year population trends", "the baseline-trend check" and "the trend check". Units are also uneven: nursery presence is given as 0.051 with no unit, and Table 2 abbreviates to "top-Q" and "LF". Goal: one name per check, identical in Table 1, both figures, Table 2 and prose, and a unit on every estimate at first mention.

- Verbatim quote: "Linear pre-trend continuation"

### S22 — SOFT — `manuscript.pdf` pp. 2 and 11, §2 para 4 and Statements

The AI Authorship statement and Section 2 describe the pipeline's own progress ("remain pending at this revision", "completed versus scheduled stage status"), and Social Impact says human oversight "remains pending until attested". This is accurate today and will be wrong in the released article. The statement also names an orchestration tool and a review tool that the rubric's 2–3 sentence brief does not need. Section numbering gives Discussion a lone subsection 5.1. Goal: release text that describes the finished process, with stage-by-stage status left to Supplement Section F; sign-off placeholders stay as they are.

- Verbatim quote: "editorial polish, final regression gating, and cold replay are configured for subsequent stages and remain pending at this revision"

### S23 — SOFT — `manuscript.pdf` all pages; pp. 3–4, Table 1 note

The page is hard to read as typeset. Body lines average 113 characters at 20 mm margins, well past a comfortable measure, in unindented paragraphs of 120–190 words; twelve pages hold about 6,600 words. The Table 1 note breaks across pp. 3–4, leaving two orphaned lines above the Section 3 heading, and it repeats a sentence of Section 2 almost word for word. Goal: a narrower measure or larger type so that lines fall near 75–90 characters, table notes kept with their tables, and a Table 1 note limited to what the table needs.

- Verbatim quote: "Full specifications, internal IDs, standing judgements, contested choices, and formal ratings appear in Supplement Section A."

### S24 — SOFT — `supplement.pdf` pp. 1, 9, 37–38, Sections A–D prose

Internal IDs are welcome in the supplement, but its prose also uses working vocabulary that is never defined for an outside reader: "anchor" (37 times), "leg", "cell", "ticket", "gate" ("the 1% gate", "the 267-pair gate"), "the engine", and status strings such as "status: infeasible; cause: insufficient_data". Section C's operational paragraphs are set almost entirely in code font, with variable names standing in for descriptions. One municipality code is printed with a thousands separator as if it were a count. Goal: a three- or four-line key at the head of the supplement defining the recurring terms, a plain-language phrase alongside each variable name at first use, and identifiers formatted as identifiers.

- Verbatim quote: "control municipality 61,077 exceeds the physical ceiling"

## Checked, no finding

- Formal verdict categories: none in the main text; the six-tier scheme and cell labels are confined to Supplement Sections A and C.
- Internal IDs in headings or main prose: none.
- Journal versus PDF pagination: explained once in Section 2 and mapped in Supplement Section A.
- Prime apostrophes: none in either PDF.
- Captions: titles above exhibits, notes below, bold label and italic title on separate lines, in both documents.
- Social Impact and Responsibility: reflects on the target study and on the risks of this AI-authored reproduction.
- Patronising praise of the original authors: none. Their own caveats are reported neutrally in Section 2.
- British spelling in the main text: consistent ("labor" occurs only in a cited title).
- Em dashes: none.
- Results open on Figure 1; no bullet lists in Introduction, Results or Discussion.

STATUS: ok
