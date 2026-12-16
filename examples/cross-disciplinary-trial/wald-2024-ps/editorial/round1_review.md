# Round 1 editorial review

## 1. Single-reading account

The researchers compared how often women and men already in politics tried to move up as they gained experience. They also asked workers to imagine having spent different lengths of time in a job and say whether they would put themselves forward. They looked at whether people’s own prospects of success or the prospects they thought coworkers saw for them better explained their answers.

I came away thinking the original calculations check out and women starting out generally look less inclined to compete. I would hesitate to predict that staying longer eliminates the difference. The shape allowed for change over time and how much independent information the political records contain both affect that conclusion. Imagining a shorter time in the job appears to hurt both sexes’ willingness through their own assessment of their chances. The evidence for that explanation over coworkers’ views comes from singling out newer women against a mixed group. It does not establish that the process is stronger in women.

I guessed that the expectations were about winning and that the coworkers’ views were reported by the respondent. I also had to guess which political comparisons lost precision and whether the same people were followed long enough to observe a change in their own behaviour. I could not tell whose advance plan specified the omitted analysis.

## 2. What the evidence supports

**The main correction concerns the explanation offered for men’s choices.** The model estimates an indirect association for men even though their overall change in willingness remains uncertain. The distinction matters to the proposed explanation of the gender gap. The original authors already saw expectations rise in both groups.

### Focal claims and comparison with the article (M1, M3, M5, M8)

- **C1.** Among sitting US officeholders, women with few years in the four feeder offices appeared less often than men as first-time general-election candidates for governor or senator, and their fitted slopes were steeper through year nine under person clustering even with office-specific curves, but small-sample state inference leaves all those contrasts uncertain and the probability analyses do not establish closure. Results 4.2–4.3 preserve the early pattern and the change in precision. Discussion gives the long-tenure observations more explanatory weight than the comparisons identify. Wald et al. already flagged sparse follow-up, selection and survivorship (pp. 1290, 1292, 1295, 1302).
- **C2.** Among 413 employed US adults in the vignette, women assigned three years at the firm expressed less interest than men on both measures, and the estimated increase in ratings with twelve years was larger for women, although the joint intervals for both interactions include zero. Results 4.4 correctly distinguishes a change in criterion from a change in estimate, but omits the direction in words. Discussion loses the distinction between this uncertain moderation and the low-tenure difference. Neither measure independently replicates the other. Wald et al. reported both tests and the marginal binary result (p. 1300).
- **C3.** For the comparison of low-tenure women with the other respondents pooled, the estimated indirect association with choosing to run was more negative through respondents’ own assessments than through their perceptions of colleagues’ views, whereas within-gender estimates point the same way for both genders and leave the difference between them uncertain. Results 4.1 gets the two comparisons and their units right. Discussion overstates what changed for men. The added evidence is the direct comparison and the factorial analysis. The authors’ original account of expectations in both groups, the simultaneous model and its interpretation are on p. 1301.

The title fairly distinguishes reproduction from uncertainty about closure and mechanism. The abstract need not inventory the joint test, the screening exercise or the rebuild. It makes no claim that both interaction tests passed. Its material risk is that a reader could infer a causal pathway from measured beliefs. The original items concerned doing the job well, with a vote item only in the perceived-colleague scale (p. 1299). That resolves my first-reading guess about winning.

### Evidence and scope of the audit (M2, M4, M6, M7, M8)

- The model family conducting this review wrote the reanalysis code. I rely on the independent Step 4B audit for implementation, reruns, the software workaround and blinding of the response coding. I checked the report against saved results and consulted source definitions where the interpretation depended on them. I did not refit models.
- Both routes meet tolerance for all 50, 25 and 21 focal targets, respectively. Across all 250 targets, 245 and 246 respectively meet printed precision, with four and three further simulation-tolerant matches. Neither route has diagnostic exclusions. The four between-route flags concern method tags and interval types, separate from agreement with the paper. The auxiliary Stata translation, full target coverage and absence of a consequential author-code error are supported. The original focal result does not depend on the auxiliary notebook warnings.
- I matched all 250 S9 identifiers, rerun and recode values and paper-comparison labels, all 43 S10 comparisons and labels, all 23 S11 estimates and intervals, and both columns of all eight Table 2 rows to saved fields at displayed precision. The 43 include two infeasible comparisons. I used the saved membership because the verdict memo’s opening count of 42 omits one from its total. The 11 check-by-claim combinations and three Qualified ratings agree with the rule. The nine planned roles in Table 1 agree with S2. Figures 1 and 2 plot the correct effects and interval families. The combined PDF text matches the two standalone PDFs in sequence.
- No score threshold is a substantive minimum. There is no Bayes factor or formal equivalence test. The four-degree spline converged and failed a standard-error criterion. The three-degree fallback passed. The software correction changed only the numerical verification. The unrepaired panel failed key reconciliation. Section D records all four retrospective investigations and correctly keeps the repaired fit separate from the registered decision.
- The external paper review was partial. The truncated search record leaves possible repository metadata exposure, with no confirmed retrieval of study data or code. The affected suggestion was withheld, and the factorial check has independent pre-lock origins. The prior-informed probability analysis is separate. I found no concealed breach or claim of human approval. All five human attestations remain open.
- All ten distinct bibliography entries have affirmative matching verification records. Wald et al.’s author line and DOI match the supplied paper. Registration item 5 as quoted in PX-01, article p. 1301 and the blueprint gate support the factorial reporting omission, without establishing whether the authors ran it. The dashboard reports no hard failures or scraping warnings. I found no evidence that an empirical value was scraped from narrative prose. The 6A packet excludes report source and the external review’s underlying call log, so source-level binding and independent recounting of tool calls remain outside this check.

## 3. Findings

### E01 · HARD · correct · manuscript.txt §5, second paragraph

The claim of a substantial increase in men’s intended candidacy confuses the indirect estimate with the total response. Men’s ratings were 3.00 and 3.23 (p = .130), and their yes rates were 60.33% and 65.22% (p = .438), per p. 1300 and S9. T1-08 estimates a −11.5 percentage-point indirect component for men, with other components offsetting it. Credit the authors’ observation about both groups’ expectations (p. 1301) and restrict the new inference to the modelled pathway. Preserve uncertainty about the total for men.
- Verbatim quote: "When stated tenure is tested separately by gender, moving from 3 to 12 years boosts self-expectations and intended candidacy substantially for men as well as for women."

### E02 · HARD · correct · abstract.txt, second paragraph

The causal verb attributes the effect of randomised tenure to an identified mediator. Respondents supplied both sets of beliefs, sometimes after choosing. T1-08 multiplies each gender’s tenure contrast in beliefs by the same fitted relationship between that belief and choice. The final generic caveat does not tell a reader which link is observational. Identify the numbers as model estimates, clarify whose beliefs were measured and attach the confounding limit to this interpretation.
- Verbatim quote: "lower stated tenure reduced intended candidacy via self-expectations for both women (−19.4 percentage points) and men (−11.5 percentage points)"

### E03 · HARD · correct · manuscript.txt §4.1, factorial result

The same causal reading is compounded here by a logical inference. Two nonzero within-group estimates imply nothing by themselves about the uncertainty of their difference. T1-08 directly estimates the women-minus-men index at −7.9 pp [−18.0, 2.2] under common second-stage slopes. Explain that the direct interval answers the gender question and that the conditional products depend on the model. The adjacent exhibit can carry the numbers.
- Verbatim quote: "Their gender difference, the index of moderated mediation, therefore spans zero"

### E04 · SOFT · add_minimal · manuscript.txt §4.4, opening

Neither the significance labels nor the positive interaction in Table 2 tells a general reader who responded more. T1-06 defines the rating contrast as the high-minus-low change in women less the same change in men. Give its direction in ordinary language and distinguish it from the low-tenure gender gap that Wald et al. found on both measures (p. 1300). The measures come from the same respondents.
- Verbatim quote: "Wald et al. (2024) reported a significant interaction on the rating (p = .032) alongside a marginal interaction on binary choice (p = .064, p. 1300)."

### E05 · HARD · correct · manuscript.txt §3, opening

The independent code used both released cleaned analysis files. The raw survey supported flow checks, and the clean-room field fit inherited the authors’ panel construction. RECODE_NOTES §§1.1 and 2.1 also identify the supplement, registration and dictionaries as inputs. Distinguish independent estimation from independent reconstruction of eligibility and screening. Preserve full coverage of the focal estimates.
- Verbatim quote: "an independent re-implementation written solely from the published Methods and raw data"

### E06 · HARD · move_to_supplement · supplement.txt §D, T2-01

The first report of the 0.13 pp change in manuscript.txt §3 lacks a retrospective tag. It is the post-registration expanded-minus-original contrast, already correctly identified in D. Consolidate the non-focal bin discrepancy and reassignment result in D. The nearby main-text citation also points at the adjusted figure on p. 1295. The unadjusted Figure 2 text actually describes an approximate crossing in a 5–8 bin on **p. 1294**, without dating continuous parity from year five. Use that source and distinction for the discrepancy record.
- Verbatim quote: "Reassigning year 5 leaves the unadjusted gender difference nearly unchanged (0.13 percentage points; Supplement Section D)."

### E07 · HARD · correct · manuscript.txt §4.2, first paragraph

The 1.48 and 1.60 are the negative female coefficients at zero years of uncentred service, outside observed experience. The first year is coded one (p. 1291). T1-01 separately gives 1.23 and 1.33 for year one. The same distinction separates the linear interaction from a slope at an observed year. Define the model coefficients once, retaining the observed-year evidence in Figure 2 and the probability contrasts in §4.3.
- Verbatim quote: "The early-career gap (men minus women) rises from 1.48 to 1.60"

### E08 · HARD · correct · manuscript.txt Table 2

The comparator header implies a published baseline throughout. Rows 3–6 use new row averages on the full panel, absent from the published at-means figure. Rows 4–6 also change which rows enter estimation and averaging. Row 7 uses a reconstructed rating contrast, and row 8 uses the pooled rerun with fresh bootstrap draws. Identify the baselines as computed, mark the zero-service coefficients, give the two probability windows and specify the Study 2 contrast directions. Retain the distinct-quantity warning and the different sample sizes.
- Verbatim quote: "Reported specification (95% CI)"

### E09 · HARD · correct · manuscript.txt §4.3, final paragraph

The registered quantity is net narrowing from year one to ten divided by nine. Even the quadratic gap grows from 1.52 to 1.54 pp before declining. No prediction in that contrast goes past year 20. Women contribute non-events up to year 36 (p. 1292). Only the spline comparison holds the estimation and averaging sample fixed. Truncation changes both, and the even-year comparison also changes calendar and tenure controls. Attribute the changes to those combinations and distinguish average narrowing from steady decline or equality.
- Verbatim quote: "the steady narrowing trend depends heavily on extrapolating a global quadratic beyond where women ran."

### E10 · HARD · correct · manuscript.txt §4.2, state clustering

T1-02 varies both the covariance estimator and reference distribution. Even the smallest absolute estimate divided by its CR2 standard error exceeds 1.96 across all eleven contrasts. The wide critical values matter, and the 57 deletions show stability to individual deletions. They do not estimate the extent of within-state correlation or locate the leverage in particular women or states. The plan describes long-tenure concentration as a possible explanation. Keep the observed low degrees of freedom and remove the unsupported exclusion of other sources.
- Verbatim quote: "The wide intervals under the strictest state correction therefore reflect extreme small-sample degrees-of-freedom collapse rather than broad within-state error correlation or a single influential candidate."

### E11 · SOFT · correct · manuscript.txt Figure 1 note

The left predictor combines gender and tenure. The right panel shows differences of indirect effects. A negative value on the right means a more negative low-minus-high component for women than men. The positive bottom point there compares two such differences. Give the sign key by panel so neither panel is read as an overall change in choice.
- Verbatim quote: "Negative values denote lower intended candidacy via expectations; Others minus self is positive when self-expectations carry the larger negative indirect effect."

### E12 · HARD · correct · supplement.txt §C, Table S10, pathway benchmarks

The original-analysis column pairs a difference with another parameter’s interval in T1-07 and both T1-08 difference rows. The JSON explicitly identifies the negative self effect as the source of the reference **width** only. The difference is 0.1298 and its new normal interval is [0.0422, 0.2181]. The interval [0.0832, 0.2274] belongs to the sign-reversed self effect of 0.1551. Separate the scoring benchmark from inferential intervals and identify the pooled reference for factorial rows. Preserve the computed classifications.
- Verbatim quote: "diff norm 0.13 [0.08, 0.23] 0.13 [0.04, 0.22]"

### E13 · HARD · correct · supplement.txt §C, Table S10, probability contrasts

Two-decimal probability formatting erases every narrowing estimate and the signs of all their limits, leaving apparent zero-width intervals under different decisions. T1-03 gives +0.23 [0.01, 0.45] pp/year for row-averaged quadratic narrowing and +0.14 [−0.05, 0.33] for the spline. Use labelled units and enough precision to retain zero crossings, including the at-means lower bound of +0.001 pp/year and the T1-06 rating lower bound of −0.001. Define sign reversals from S9 and Figure 1 for the scored outcomes.
- Verbatim quote: "slope spline 0.00 [0.00, 0.00] 0.00 [0.00, 0.00]"

### E14 · HARD · correct · supplement.txt §C, diagnostics, T1-08

The reported 11.9 pp is the **difference** between the two reconstructed pathways. The self pathway is −15.3 pp [−22.8, −8.5]. Both are percentile results in T1-08’s bridging output. Identify the displayed contrast and interval family.
- Verbatim quote: "the within-cell-slope bridging check reproduced the pooled contrast pathway (11.9 [4.2, 21.1] percentage points)."

### E15 · SOFT · add_minimal · supplement.txt §C, Table S11 and operational specifications

S10 covers the scored comparisons. S11 selects from the additional outputs promised in the plan. Missing blocks include T1-01 office support, year one and later slopes, T1-02 contrast-specific degrees of freedom and covariance comparisons, T1-03 yearly gaps and the even-year link interaction, T1-04 movements and diagnostic-only contrasts, T1-05 exclusion counts and undefined κ, T1-07 component intervals, T1-08 colleagues’ conditional paths and T1-09 expectation-order contrasts and binary interactions. The even-year link interaction remains positive (p = .029) despite uncertain probability narrowing. Supply a compact indexed record covering the registered outputs, including the exact transformations, interval types, selection rules and fallback triggers. For example, the family calibration gives a normal critical value of 2.1518 and the rating uses its t equivalent with 409 degrees of freedom. Make the two infeasible T1-04 rows unmistakable as diagnostics. Leave the repair in D.
- Verbatim quote: "Table S11 compiles the supplementary reported cells and diagnostics defined in protocol/tier1_plan.md"

### E16 · SOFT · add_minimal · supplement.txt §B, Table S7

The flow totals reconcile but omit the arm-specific losses and several sample changes. T1-05 records all four comprehension losses in the high arm and the gender exclusion in the low arm. T1-09 splits 210/203, the broader screen leaves 402, and T1-04’s diagnostic panel has 25,859 rows with 213 restored opportunities. Complete the flow by arm and sample, preserving the failed rebuild status. Describe the 12 as unassigned without inferring why they left.
- Verbatim quote: "Table S7 summarises the complete sample flow across both studies and all sub-sample checks."

### E17 · SOFT · correct · supplement.txt §A, Tables S4–S6

S4 repeats the scorecard paraphrases from the registration’s text fields. It omits the source wording kept separately in the quote fields, especially consequential for the distinction between the authors’ comparative claim and the stronger abstract reading. Restore the three verbatim extracts with locators. S5 summarises changes, with operational detail belonging in C. S6 shows dashes despite registered alternatives for B4 (direct probability comparison) and B11 (percentile intervals). Use the corresponding choice records.
- Verbatim quote: "Table S4 lists the focal claims and combination logic, Table S5 lists the full registered check specifications, and Table S6 records the Axis B position on each contested original choice before and after viewing results."

### E18 · SOFT · correct · supplement.txt §B, Table S9

The two comparison columns report agreement against print. The explanations on the mediation rows instead refer to between-implementation flags that are invisible in those columns. Distinguish the three comparisons and identify which numerical matches required simulation tolerance. Link the tag and interval explanations to retrospective T2-02, retaining the original classifications. The summary counts already agree.
- Verbatim quote: "The anchor uses normal bootstrap intervals and the recode uses percentile intervals."

### E19 · HARD · correct · supplement.txt §E, Table S14, ordinal model

This planning rationale reads as an empirical finding. Men’s estimated change was positive and uncertain (p. 1300), and a nonsignificant test cannot establish zero or guarantee an interaction under every monotone recoding. Preserve the historical rationale as a planning judgement and distinguish it from what was actually tested.
- Verbatim quote: "Men show no experience effect while women rise, so no monotone transformation removes the interaction."

### E20 · SOFT · correct · supplement.txt §F, Tables S16–S17

The unqualified contribution list includes later editing, packaging and cold replay alongside completed work. At this review these are future roles. Distinguish recorded completion from intended assignments and include the two blinded language-model coding contributions documented in the coding README. Keep human sign-off separate.
- Verbatim quote: "Validation (cold clean-room replay)"

### E21 · SOFT · correct · supplement.txt §E, Table S14, choice of outcome

The quoted registration in PX-01 names choice to run, while the article explicitly identifies its mediation outcome as binary (p. 1301). PX-01 records that the intended coverage of both measures cannot be settled from that language. Attribute the binary interpretation to the reproduction plan and the authors’ reported analysis. Do not imply that the registration expressly ruled out the rating.
- Verbatim quote: "The registered mediation outcome is the binary choice."

### E22 · SOFT · add_minimal · supplement.txt §C, T1-07 scale comparison

Wald et al. already reported a check excluding the voting item (p. 1304, note 12). The present analysis adds a direct difference under that scale. Credit the earlier check without attributing the new contrast to them. Specify that the skills sensitivity removes the parallel item from both composites.
- Verbatim quote: "Pooled pathway difference, 4-item colleague scale (pp)"

## 4. Files opened

Paths below are relative to the study unless prefixed otherwise. Braces group filenames and numbered ranges are inclusive.

- First and alone, `review/editorial/abstract.txt`. I wrote §1 in `review/editorial/round1_review.md` before opening the remaining files.
- Instructions and standards — `/home/lukas/.config/agent-instructions/{common,box}.md`, `/home/lukas/Documents/Coding/style_guides/academic/wallrich_academic_style_guide.md`, `../../scripts/{packets.json,review_text.py,audit_prose.py}`, `../../rubrics/{style_and_editorial,verdict_calibration}.md`.
- Draft and evidence — `review/editorial/{manuscript.txt,supplement.txt,blueprint.md,blueprint_gate.md}`, `manuscript/rendered/{manuscript,supplement,manuscript_with_supplement}.pdf`, `intake/{paper.pdf,claims.md}`, `protocol/{tier1_plan.md,checks.json,tier2_tickets.md,external_candidates.md,postlock_external_candidates.md}`, `review/{step4_code_audit.md,verdicts.md,judgements.json,reference_check.json}`.
- Outputs — `results/{verdicts,concordance,prose_audit}.json`, `results/tier1/T1-01.json` through `T1-09.json`, `results/tier2/T2-01.json` through `T2-04.json`.
- Analysis definitions and documentation consulted — `analysis/01_anchor/PATCHES.md`, `analysis/02_recode/{RECODE_NOTES.md,01_study1.R,02_study2.R}`, `analysis/03_tier1/{panel,probabilities,decisions,contrast,models,separate}.R`, `analysis/03_tier1/coding/README.md`, `analysis/04_tier2/concordance_causes.yaml`, `analysis/05_figures/figures.R`. No participant files were needed.
- Quote verification uses `review/editorial/snapshot.json`, the three snapshots, the review and the hashes of `manuscript/rendered/{manuscript,supplement}.html`. I inspected temporary raster views of the standalone PDFs and compared extracted text with the combined PDF.

## Main-Text Cut Nominations

### E23 · CUT · SOFT · delete · manuscript.txt §4, opening

The headings already organise the evidence. Start with the substantive question.
- Verbatim quote: "We order the results by their impact on substantive conclusions, grouping checks under the questions they resolve."

### E24 · CUT · SOFT · delete · manuscript.txt §2, final sentence

The interpretive policy repeats the supplement pointers without defining a substantive threshold. Retain the Table 1 introduction.
- Verbatim quote: "we interpret confidence intervals directly in main prose and house mechanical scorecard thresholds in Supplement Sections A and C."

### E25 · CUT · SOFT · move_to_supplement · supplement.txt §C, spline diagnostics

Section C already states the trigger, fit status and fallback. Keep the fitted curve in §4.3.
- Verbatim quote: "triggered by our pre-specified fallback after a four-degree spline showed an unstable tail standard error; Supplement Section C"

### E26 · CUT · SOFT · delete · manuscript.txt §5, second paragraph, last sentence

This repeats §4.2–4.3 and turns two separate sensitivities into a diagnosis of their cause. Preserve the substantive uncertainty in the opening paragraph.
- Verbatim quote: "Extending the specification grid of Akhtar & Seri (2026) to probability-scale contrasts and state clustering likewise shows that Study 1’s closure narrative depends on extrapolating a global quadratic past year 20 and on the small set of states supplying experienced female officeholders."

### E27 · CUT · SOFT · delete · manuscript.txt §4.4, second paragraph, opening

The following sentence already explains why the interval widens around an unchanged estimate.
- Verbatim quote: "Separating the threshold change from the effect estimate clarifies the shift."

STATUS: ok
