# Editorial review, round 2 (Step 6D)

**Outcome.** Six `HARD` and thirteen `SOFT` findings. No finding disputes a registered label, asks for a new analysis, or requires a return to Step 4A–4B. The numbers and distinctions that 6C fixed are intact in the body. The remaining problem is readability: 6C resolved several accuracy findings by adding labels, counts and qualifiers to the Abstract, §2.3 and the Table 2 note, so the distinctions are present but a reader cannot use them.

Two entries in the Protected Distinctions list carry a wrong number while the manuscript is right (S19). 6E and 6F should not "restore" either value.

Page numbers refer to `manuscript/rendered/manuscript_with_supplement.pdf` (main text pp. 1–14, supplement pp. S1–S22). `#k` refers to the Protected Distinctions in `review/editorial/round1_disposition.md`.

## 1. Phase 1 — cold read of the rendered PDFs

### 1.1 What I took from one reading of the abstract

Workers in five online experiments were told either that the best performer would get a bonus or that the manager preferred one colour group. Both groups worked less under the stated preference, and the disfavoured group worked less than the favoured group. A reanalysis in R recovered those directions and the effort differences survived several alternative analyses. The original paper's two further claims are not established: that beliefs about whether effort pays off cause the drop, and that the resulting effort gap feeds back into managers' judgements.

The limit I could state: the belief measure was observed rather than manipulated, and the manager vignette had no comparison condition.

What I could not state without the body: why the comparison with the neutral manager is weaker evidence than the comparison between the two groups. The abstract says this twice in compressed form ("under shared discretion", "pair bias with discretionary pay") and I understood neither until §4.4. I also could not say what "restored worker exclusions", "rank comparisons", "arm-specific slopes" or "a linear causal mediation link" refer to, whether the two printed effect sizes are large, or whether the correct-search result covers all five experiments.

Under §1.2 this is a list of results with its central comparison left to the body, so the abstract is `HARD` (S01) although it sits inside the usual word range at 223 rendered words.

### 1.2 Rubric Parts 1–2, item by item

| Item | Result | Finding |
|---|---|---|
| Title: declarative, scoped, contribution-accurate | Passes; long and partly generic | S07 |
| Abstract: main finding and limit clear after one reading | Fails | S01 |
| Methods free of procedural front-loading | Fails: about 1,600 rendered words of design, baselines, audit counts and tolerances, then §3, before the first result on p. 6 | S02, S08 |
| Headings | Results headings state findings. §2.2 uses a pipeline term. §4.3 misstates registration scope | S03, S06 |
| Prose: plain terms, checks explained, no loose verdict words or internal IDs | No internal IDs or loose verdict words in running prose. Unexplained pipeline terms and two results reported without their meaning | S03, S04, S09 |
| Length and sentence load | 5,457 rendered main-text words against a 3,500–4,800 target; mean sentence 29.8 words; a third of sentences exceed 35 words | S10–S13 |
| Figures 1–2 | Clean, legible, one sign convention, numbered, titled, noted. Figure 2 supplies the per-study display | S14 |
| Table 1 | Numbered, titled, noted; breaks after one row | S15 |
| Table 2: cover-the-prose test | Fails on column roles and scannability | S05 |
| Captions ≤ 65 words | All pass (longest title about 30 words) | — |
| Supplement: numbering, pagination, landscape tables | `Table S1`–`S22` and `S1`–`S22` correct; wide tables are landscape and legible; every section A–F is cited from the main text | S15–S17 |
| Social Impact | Passes both limbs: misreadings invited by this headline, and risks of AI-authored reproductions | — |
| AI authorship and CRediT | Introduced in §2.3; statement brief and points to Supplement F | — |

## 2. Phase 2 — Protected Distinctions alignment

### 2.1 Distinctions that 6C left hard to use, overloaded or blurred

| `#k` | Canonical home | State after 6C | Finding |
|---|---|---|---|
| #1 | Abstract, §5 | Present in the Abstract only as two undefined phrases. §5 states it clearly. The Abstract prints numbers for the two comparisons it then calls bundled and none for the comparison it calls direct | S01 |
| #2 | Abstract, §4.2, §5 | Intact and not inverted. Abstract wording is technical ("arm-specific slopes", "linear causal mediation link") | S01 |
| #4 | §2.3 (concise), Supplement E (detail) | Overloaded. §2.3 now carries the tool-call total, four finding counts and the candidate cap, which the distinction itself assigns to Supplement E | S02 |
| #6 | §2.3, Supplement C | Overloaded. §2.3 lists six tolerances and three draw thresholds that Supplement C already gives in full | S02 |
| #12(b) | §4.2 | Numbers intact. The text does not say what the two indirect-effect definitions ask, so the contrast cannot be weighed | S04 |
| #14(a), (c) | §4.3 | The first sentence of §4.3 is correct. The §4.3 heading and §5 call correct searches preregistered across Studies 3–5, and "weakens" suggests the outcome change removed an effect | S06 |
| #18(a) | Table 2 note | Every element is present, in a 158-word note that has to rescue four row classes the column headings do not fit | S05 |
| #18(c), #12 | Figure 1 note, Supplement C | The note names the registered baseline for Panel B. The figure title still calls both baselines translated | S14 |

Distinctions #3, #5, #7–#11, #13, #15–#17 are intact at their homes and nothing in this review asks for them to move. None of the Protected Distinctions is inverted.

### 2.2 Slips in the Protected Distinctions list itself

See S19. #4 gives 36 retained methodological findings and #12(b) gives an upper limit of 0.02. The saved results and the rendered manuscript give 46 and 0.01.

## 3. Findings

### S01 · HARD · manuscript/manuscript.qmd — Abstract (p. 1)

- Verbatim quote: "including the direct disfavoured-versus-favoured penalty under shared discretion, withstand between-study variation, restored worker exclusions, and rank comparisons"
- **Defect.** The abstract opens with a good question and a clear description of the design, then turns into a list of check names. The paper's main interpretive point is that the neutral manager promised the bonus to the top performer while both biased managers could override performance, so comparisons with control mix favouritism with loss of a guaranteed rule, whereas the comparison between the two groups does not. That point appears only as "under shared discretion" and "control contrasts pair bias with discretionary pay". One 54-word sentence carries three check labels and two effect sizes with intervals in a parenthesis. The labels switch from favoured/disfavoured to advantaged/disadvantaged inside that sentence. "d" is not put into words. The correct-search clause ("on correct searches, only the disadvantaged drop excluded zero") does not say that it covers the three search experiments only.
- **Why it hurts.** A reader from a neighbouring field can repeat that effort drops "withstand checks" and that two claims are "unverified", but cannot explain which comparison is clean, why, or how large anything is. The numbers attach to the comparisons the abstract then qualifies.
- **Goal.** Follow the opening question through in ordinary language: what the neutral and biased instructions each promised, what was reproduced and with what coverage, which comparison holds the pay rule constant and what it shows, and why the mechanism and feedback claims go only so far. State the argument first without statistics and restore at most the one quantity that changes how a reader judges magnitude, explained with its unit and reference group. Either give the correct-search result its scope or leave it to §4.3.
- **Guardrails.** #1 in full: (a) the disfavoured-versus-favoured difference is under the same discretionary rule, (b) the vignette is a separate sample told of a 12% gap, (c) restored exclusions concern the worker experiments; if a relative gap is cited, name its baseline. #2: negative indirect associations survived; the confounding figure is hypothetical. #14(a), (c) if the correct-search clause stays. Keep the plain statements that the Stata script and workbook were translated into R and that twelve excluded managers were not released.

### S02 · HARD · manuscript/manuscript.qmd — §2.3 (pp. 3–4), with §2.1 sentence 2 (p. 2)

- Verbatim quote: "Auditing ReviScope’s 682 tool calls from its partial run confirmed 46 outcome-blind methodological findings, while quarantining all 11 consistency findings (10 entering post-lock triage under the ten-candidate cap, one beyond it)"
- **Defect.** §2.3 reads as an audit log. It gives the tool-call total, four finding counts and a candidate cap, then six numerical tolerances and three bootstrap draw thresholds, then reports that every check passed them. §2.1 interrupts its first paragraph with a three-part pagination key. A second example from the same section: "Secondary bootstrap summaries required ≥ 99% valid draws for interaction mediation (4,950/5,000) and differential mediation (19,800/20,000)".
- **Why it hurts.** The reader needs three things from §2.3 before Results: what the eight checks are and why, the yardstick used to read them, and an honest account of how blind the planning was. Those are present but buried, and the first result arrives on p. 6.
- **Goal.** Keep in §2.3 the decision-relevant statements in plain sentences and let Supplement C and E, which already hold every figure, carry the operational detail. The yardstick definition (interval against zero, half-estimate descriptive benchmark, not a smallest effect size of interest) stays ahead of Results. Give the pagination key once in a less prominent position.
- **Guardrails.** #4: never call the external review unconditionally paper-only; §2.3 must still say it was commissioned under a paper-only remit, ran partially, that one call fetched the live file listing and an excluded stage downloaded the script, that the affected findings were kept out of the registered plan, and that no call reached raw worker outcomes. The rubric forbids compressing away a documented access breach. #5: no check was registered or run for Study 6; the 1.08–1.69 range covers four outcomes and warmth is 0.43. #6: fit criteria that decide the registered comparisons, bootstrap thresholds that affect only bootstrap summaries, and clean execution versus substantive support stay three separate ideas in §2.3, with the numbers in Supplement C. #3 stays in §2.1.

### S03 · HARD · manuscript/manuscript.qmd — §2.2 heading and text, §2.3, §3 (pp. 2–5)

- Verbatim quote: "Finally, rebuilt same-sample baselines apply within-study sample-SD standardisation symmetrically to both sides of the interior-slope, reward-level, and correct-search comparisons because neither candidate rule reproduced shipped z-fields within"
- **Defect.** Pipeline vocabulary appears without explanation: "sample-flow bridge" (heading and text), "rebuilt same-sample baselines", "shipped z-fields", "post-lock triage", "ten-candidate cap", "deterministic labels", "fit criterion", "computable targets", "recruitment-count targets", "adjudicated at intake". The quoted sentence states a consequential fact, that the authors' standardised scores could not be regenerated so three checks standardise both sides afresh, in terms only a pipeline reader can parse.
- **Why it hurts.** These terms recur in Table 2 ("rebuilt") and in Results, so a reader who does not decode them here cannot read the exhibits.
- **Goal.** Say in plain words what each object is and why the reader should care, once, where it first matters. Rename the §2.2 heading for what it contains.
- **Guardrails.** #18(a): Table 2 must still mark which rows use freshly standardised scores on both sides. #6 and #4: plain wording must not merge the categories those distinctions separate. #12(d): the "telescoping" point in §4.2 may be reworded but stays distinct from ceiling clustering and from incomplete profiles.

### S04 · HARD · manuscript/manuscript.qmd — §4.2 paragraph 1 (p. 9)

- Verbatim quote: "whereas contrasting pure natural indirect effects evaluated at the near-ceiling control slope spanned zero for both arms ([−0.19, 0.01] advantaged, [−0.25, 0.01] disadvantaged; Supplement Table S12)"
- **Defect.** The paragraph opens by saying the indirect association "survived every registered check", then reports that a second version of the same quantity has intervals that include zero, joined by "whereas" and nothing else. It never says what distinguishes the two versions (which arm's belief–effort relation is used) or why the registered check reads one and not the other.
- **Why it hurts.** The reader cannot tell whether the second result undercuts the first. An attentive reader will suspect it does; a hurried one will miss it. Either way the check is reported without its meaning.
- **Goal.** State in plain English what each version asks and what the pair implies for the mediation claim, so the surviving result and its diagnostic can be weighed together.
- **Guardrails.** #12(b): the decision-bearing estimates use each treated arm's slope, became more negative and exclude zero; the control-slope versions span zero for both arms, with these intervals. #12(a), (c): the mixed outcome definition and the full-sample interaction test stay attached to n = 939. #2: do not let the explanation imply that an adjustment erased the association.

### S05 · HARD · manuscript/manuscript.qmd — Table 2 and its note (pp. 8–9)

- Verbatim quote: "T1-04 compares normal z baseline against Wald t(935) alternative on the same OLS model (coinciding at displayed precision)"
- **Defect.** The table frames 23 rows as "Baseline" versus "Alternative", and four row classes do not fit that frame. For correct searches the two columns are different outcomes. For the direct-effect contrast they are identical to displayed precision. For rank superiority the baseline is an effect size converted to another scale with no test. For Study 6 there is no alternative. Each cell packs estimate, interval and p value into a narrow portrait column, so intervals break across lines on every row. The note that repairs this runs to 158 words and is the densest numeric paragraph in the manuscript according to `results/prose_audit.json`.
- **Why it hurts.** With the prose covered, a reader scanning down the two columns reads every row as "original result, then result after our check". That is wrong for at least nine rows, and for the correct-search rows it invites attributing the smaller estimates to the check.
- **Goal.** Give every row class a truthful comparison frame that is visible in the table body, keep one quantity type per column, and make the cells scannable; the note should then need only a short key. Whether that means splitting the table, moving reproduced Study 6 means out, or setting it landscape is 6E's choice.
- **Guardrails.** #18(a): three-arm pooled n versus pairwise counts (701, 696, 685); rank baseline mapped from d with no p versus observed rank A crediting half a tie; untransformed raw attempts as the correct-search comparator; the freshly standardised flag on the three affected checks; normal versus t(935) for the direct-effect contrast; Study 6 direction key. #14(c): raw-attempt intervals for the two smaller contrasts already span zero. #5: Study 6 rows show reproduced means with no registered check, never a robustness result.

### S06 · HARD · manuscript/manuscript.qmd — §4.3 heading (p. 10) and §5 paragraph 1 (p. 11)

- Verbatim quote: "Preregistered Productive Output Weakens the Smaller Contrasts in Studies 3–5"
- **Defect.** The heading, and the Discussion's "On preregistered correct searches in Studies 3–5, only disadvantaged versus control stays clearly away from zero", describe correct searches as preregistered across Studies 3–5. The original authors preregistered that outcome for Studies 4 and 5 only, as the first sentence of §4.3 and Table 1 say. "Weakens" also suggests that changing the outcome removed an effect, whereas §4.3 reports unchanged interval widths, slightly smaller point estimates, and raw-attempt intervals that already include zero in the same model.
- **Why it hurts.** A reader who takes the heading and the Discussion at face value holds a wrong belief about registration scope and about what the outcome change did.
- **Goal.** Make the heading and the Discussion sentence agree with the body of §4.3 on both points.
- **Guardrails.** #14(a): preregistered in Studies 4–5; pooled check covers Studies 3–5, n = 844. #14(c): the shift is smaller point estimates, not lost precision. #14(b), (d) stay in §4.3 untouched.

### S07 · SOFT · manuscript/manuscript.qmd — Title (p. 1)

- Verbatim quote: "Pooled Worker-Effort Reductions Under Stated Managerial Bias Withstand Analytical Checks in Five Online Experiments, While Causal Mediation and Self-Fulfilling Prophecy Claims Remain Unverified"
- **Defect.** The title is declarative, finding-first, scoped to design and population, and fair to what the original authors printed; "remain" correctly avoids claiming the limits as discoveries. At 23 words it is heavy, "Analytical Checks" says little, and "Unverified" can be read as "tested and failed" where the paper means "cannot be tested with the released design and data".
- **Goal.** A shorter title with the same two-part structure, if one can be found without losing scope.
- **Guardrails.** Keep "pooled" (single studies are imprecise for the smaller contrasts, #11), "stated" bias, and "causal" before mediation (#2: the association survived). Keep the effort result separate from the mediation and feedback claims (#1, #16).

### S08 · SOFT · manuscript/manuscript.qmd — §2.1 design description (p. 2)

- Verbatim quote: "were randomly assigned to instructions describing a manager awarding one bonus neutrally (control), favouring Blue (advantaged), or favouring Red (disadvantaged)"
- **Defect.** §2.1 never says what the control screen promised (the bonus goes to the top performer) as against the preference screens (the manager may override performance). The reader meets this in §4.4, after reading all of §4.1 with "relative to control" as if it isolated bias. The Discussion calls it "the central interpretive boundary".
- **Goal.** Describe what each instruction promised where the design is described, so §4.1 can be read correctly. This is a design fact and belongs with the promised rules already in §2.1.
- **Guardrails.** #3(a): promised rules versus actual Mechanical Turk payment. The interpretive consequence stays at its homes: #16 in §5 and #1 in the Abstract and §5; §4.4 keeps the stimulus evidence. Do not turn §2.1 into a second discussion of the limit.

### S09 · SOFT · manuscript/manuscript.qmd — §4.1 paragraph 1 (p. 6)

- Verbatim quote: "all three point estimates remained unchanged and met their half-estimate descriptive benchmarks in magnitude, and every 95% interval still excluded zero, though every lower magnitude limit fell below half the estimate"
- **Defect.** The sentence is accurate and separates the two criteria, but "lower magnitude limit" forces the reader to work out which end of a negative interval is meant and what follows from it.
- **Goal.** Say what the reader may conclude: the intervals rule out zero but do not rule out effects less than half as large as the estimates, and the favoured-group interval comes close to zero.
- **Guardrails.** #11(a) exactly: point estimates unchanged and meeting the benchmark; all three intervals excluding zero; all three extending below half the estimate; advantaged-versus-control bound at −0.01.

### S10 · SOFT · manuscript/manuscript.qmd — §4.1–§4.2 number-dense paragraphs (pp. 7, 9–10)

- Verbatim quote: "Across 20,000 joint resamples (0.42% non-negative advantaged totals, below the 2.5% unboundedness limit)"
- **Defect.** Rendered main text is 5,457 words against a 3,500–4,800 target, mean sentence length is 29.8 words, and 19 sentences carry three or more parentheticals. Several paragraphs read as tables in sentence form: the per-study paragraph under Figure 2, the differential-mediation paragraph, and the mediator-construction paragraph. The quoted parenthesis reports a bootstrap validity diagnostic whose rule is defined only in Supplement C.
- **Goal.** Let each paragraph state its conclusion in words and lean on Figure 2, Table 2 and Tables S11–S15 for the values. Where an exhibit in the same section already shows a number, the prose need not repeat it.
- **Guardrails.** #11(b)–(f), #12(d)–(f), #13(a)–(d) and #14 are each homed in these paragraphs. A number may leave the sentence only if an exhibit at the same home shows it at the same precision (for example the Study 5 weights 51.2%, 49.9%, 49.9% would need one decimal in Figure 2) and the sentence still states the distinction. For #13(b) keep the share-difference interval and its "extremely wide, barely excludes zero" reading in §4.2; the 0.42% and 2.5% figures need either a plain-language gloss or a pointer to Table S12. Never round the 0.0011 shift (#12(f)).

### S11 · SOFT · manuscript/manuscript.qmd — §3 (pp. 4–5)

- Verbatim quote: "invalid random-effects syntax (|| study:) on single-level poisson and nbreg lines 232 and 241 (which also invalidated their paired pwcompare calls at lines 233 and 242)"
- **Defect.** §3 leads correctly with focal reproducibility, then carries code-font commands, script line numbers and a sentence of template boilerplate ("0 matches relied on Monte Carlo tolerance and 0 triggered convergence or diagnostic flags") that says in 26 words that every estimate was deterministic. The retrospective Study 4 paragraph bears on no focal claim.
- **Goal.** Keep the classification of what ran, what failed, what was supplied and what is unavailable in plain words; leave line numbers and command names to Supplement B and Table S7, which already give them.
- **Guardrails.** #9: all four author-code categories stay distinct in §3, plus "no third-party package defect". #7: credit to Torka et al. (2026) and which evidence confirms which scale. #8: numerical reconciliation versus the unresolved caption convention. #10: the 53 cross-implementation differences are not collapsed to a few causes and stay separate from unresolved discrepancies against print. #17: both Study 4 items belong to one retrospective diagnostic and are labelled retrospective in the sentence that reports them.

### S12 · SOFT · manuscript/manuscript.qmd — Introduction final paragraph (p. 2) and §5 paragraph 1 (p. 11)

- Verbatim quote: "Pooled worker effort drops and negative indirect slope associations withstand our registered checks, whereas smaller correct-search contrasts prove imprecise"
- **Defect.** The full result list appears four times: Abstract, end of Introduction, Results, and the first Discussion paragraph, whose second half is a single sentence of about 110 words joined by semicolons. The control-versus-discretion limit is explained in §4.4, §5 and §5.1.
- **Goal.** Let the Introduction end on what the reproduction does, not on its results. Break the Discussion sentence into separate statements. Explain the control-versus-discretion limit once and refer to it elsewhere.
- **Guardrails.** §5 is a canonical home for #2 (surviving associations and hypothetical ρ* = 0.16), #13(c)–(d) (majority share uncertain; no stress measure, so even exact shares could not identify stress) and #16. Shorten sentences there without dropping any of these. The Introduction paragraph is not a home for any distinction.

### S13 · SOFT · manuscript/manuscript.qmd — §5 paragraph 1 (p. 11)

- Verbatim quote: "Readers should revise their beliefs about Heiserman & Simpson (2023) in two directions. First, the primary empirical pattern across the five worker experiments withstands rigorous analytical scrutiny"
- **Defect.** The first "revision" is a confirmation, and "rigorous analytical scrutiny" praises the reproduction's own checks.
- **Goal.** Neutral wording that says what stands and what should be narrowed.
- **Guardrails.** #1 and #16: the confirmed pattern is stated with the override rule attached, as it is now.

### S14 · SOFT · manuscript/manuscript.qmd — Figure 1 title and panel order (p. 6)

- Verbatim quote: "Core pooled worker-effort differences (Panel A) and perceived effort–reward mediation indirect effects (Panel B) comparing translated original baselines with registered core alternatives."
- **Defect.** The title calls both baselines "translated original", while the note identifies Panel B's open circles as "the registered common-slope OLS baseline", which Supplement C distinguishes from the translated helper. "Core" is pipeline vocabulary in a title. Panel B lists disadvantaged first; the matching Table 2 rows list advantaged first.
- **Goal.** One description of each baseline across title, legend and note, and one row order across figure and table.
- **Guardrails.** #18(c) and #12: the registered reference fit and the translated reproduction stay distinguishable in the note; the mixed outcome definition stays in the note.

### S15 · SOFT · manuscript/manuscript.qmd and manuscript/supplement.qmd — page breaks (pp. 3–4, S8–S11, S18–S19, S22)

- Verbatim quote: "Registered robustness checks, threats tested, analytical changes, and blinding status."
- **Defect.** Table 1 leaves its header and one row at the foot of p. 3. Table S18 leaves two rows on p. S19. The Table S9 note sits alone on p. S11 after three landscape pages of a table narrow enough for portrait. The last supplement page holds one reference.
- **Goal.** Keep short tables whole and attach notes to their tables.
- **Guardrails.** None of the Protected Distinctions is affected; #18(b) requires only that Table S9 keep its `Trans. vs. recode` column.

### S16 · SOFT · manuscript/supplement.qmd — Section A text, Tables S2, S9, S10; Section C

- Verbatim quote: "Each leg takes the weakest label among its required cells (all cells required for C1 and C3; single cell for C2)."
- **Defect.** "Leg", "cell", "anchor", "Anchor K", gates `M1`–`M3` and `K1`–`K2`, and "fallback F1" are used without definition. Tables S2 and S10 print classifier labels such as `weakened_uncertain` and `does_not_hold`, and Table S9 uses 139 snake_case target identifiers as row labels. The mechanical audit reports no snake_case table tokens, apparently because these are set in code font.
- **Goal.** Define the recurring terms once in Section A, and give Table S9 readers the grammar of the identifiers (prefix, PDF-page number, statistic) or a readable label beside them.
- **Guardrails.** #18(b)–(c): keep the 139-target scope, tolerance rules, cause keys, the Anchor K versus translated-helper distinction and the Table S10 label key. Frozen registered wording stays labelled as such.

### S17 · SOFT · manuscript/supplement.qmd — Tables S4, S16, S21

- Verbatim quote: "Downstream editorial review substages and cold clean-room replay (7) that have not yet run are listed transparently as scheduled rather than completed work."
- **Defect.** Table S4 repeats the same exclusion-flag sentence in full for three claims. Table S16 gives every ticket the status "Confirmed" without saying what was confirmed; for the Study 4 ticket the finding is a failure to recover the stimulus value. Table S21 will show completed stages as "Scheduled (downstream)" unless it is refreshed at release.
- **Goal.** Keyed notes for repeated scope text, a status vocabulary that reads correctly for each ticket, and stage statuses that are true on the day of release.
- **Guardrails.** #17: tickets stay labelled retrospective with no role in ratings. Scope sentences in Table S4 are frozen verdict text; key them, do not rewrite them. Human sign-off stays pending.

### S18 · SOFT · manuscript/manuscript.qmd — typography and consistency (pp. 3, 7, 8)

- Verbatim quote: "Building on Heiserman & Simpson (2023)‘s non-significant pooled exclusion test"
- **Defect.** An opening quotation mark stands in for the possessive apostrophe after the citation. p values appear both as "p = 0.124" and "p ≤ 0.036" and, elsewhere, without the leading zero. "Pre-registered" and "preregistered" alternate. Figure 2 uses "mTurk" where the text uses "Mechanical Turk". §2.3 nests a parenthetical citation inside a parenthesis.
- **Goal.** One convention for each.
- **Guardrails.** None; the Fisher test value and its interpretation in #11(e) are unchanged.

### S19 · SOFT · review/editorial/round1_disposition.md — Protected Distinctions #4 and #12(b), checked against §2.3 (p. 3) and §4.2 (p. 9)

- Verbatim quote: "confirmed 46 outcome-blind methodological findings"
- **Defect.** Protected Distinction #4 (and disposition row E04) says 36 outcome-blind methodological findings were retained. `provenance/reviscope.json` lists 46 audited findings outside the consistency module (2 blind-spot, 8 design, 8 interpretation, 9 measurement, 11 overview, 8 statistical-inference), and the manuscript binds 46 from saved results. Protected Distinction #12(b) (and row E12) gives the disadvantaged control-slope interval as [−0.25, 0.02]. `results/tier1/T1-02.json` stores an upper limit of 0.0147, which the manuscript prints as 0.01 and Table S12 as 0.015.
- **Why it matters.** The manuscript is right in both places. The risk is that 6E or the 6F gate treats the list as the reference and reads the correct values as regressions.
- **Goal.** Record both corrections in the round-2 disposition and audit table so the gate compares against 46 and [−0.25, 0.01].
- **Guardrails.** #4 and #12(b) otherwise stand as written.

## 4. Record

- **Phase 1 inputs, opened first:** `rubrics/style_and_editorial.md`; `manuscript/rendered/manuscript.pdf`, `supplement.pdf` and `manuscript_with_supplement.pdf` (text, and all 36 pages rasterised to temporary PNGs, since removed). Phase 1 impressions were written down before any Phase 2 file was opened.
- **Phase 2 inputs:** `review/editorial/round1_review.md`, `review/editorial/round1_disposition.md`, `results/prose_audit.json`, `results/verdicts.json`, `intake/paper.pdf` (abstract and limitations, for the title check), and `review/editorial/abstract.txt`, `manuscript.txt`, `supplement.txt` for verbatim quotes. For S19 only: `provenance/reviscope.json` and `results/tier1/T1-02.json`.
- **Not changed:** no manuscript, supplement, analysis or results file.
- **Labels:** the three `Qualified` ratings and one `Untested` rating in `results/verdicts.json` match Table S4; no formal category word is used loosely in main prose.

STATUS: ok
