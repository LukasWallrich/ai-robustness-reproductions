# Round 1 editorial review

## 1. First reading of the abstract

The researchers asked whether students who drank relatively heavily were quicker to find a bottle of alcohol than a comparable nonalcoholic drink, whether that advantage was bigger for students with more drinking problems, and whether it could distinguish people consistently. They reconstructed an earlier study from its data and description and varied how they analysed it. The group was quicker and more accurate with alcohol. The association with drinking problems was modest and less certain after accounting for other reasons to drink or changing how responses or participants were selected. The evidence for a dependable measure of individual differences was weaker. Different parts of the task agreed less well than the original report led me to expect, and the sequence of the searches may have made that agreement look better.

I had to guess whether the main comparison included decisions that a bottle was missing as well as searches that found it. I also inferred that the last check tried to remove the effect of search sequence, but could not tell how it did so or whether the earlier researchers had assessed the same individual difference.

## 2. Evidence and scope

I saved Section 1 before opening the other material. I relied on the independent 4B audit for code correctness and execution against the registered plan. My model family wrote the analysis code. I checked the reporting against the plan, article and saved outputs, including selected implementation details to identify the comparisons. I did not rerun the analyses.

### Strongest supported readings (M1, M3, M5, M8)

- **C1 · Qualified.** In these 99 predominantly heavy-drinking students, correct decisions about the two alcoholic bottles were about 0.16 s faster on average than those about the paired soft drinks, pooling presence and absence. The advantage survived equal weighting of orders, restoration of extreme means and modelling display variation. Section 4.2 and the Discussion preserve that group finding. The striking order contrast is real, but its mechanism and transfer to other bottles are unresolved.
- **C2 · Qualified.** Higher AUDIT scores predicted a slightly larger pooled advantage, about 0.016 s per point, across the primary checks. The adjusted, median and wider-sample intervals allow zero and positive slopes. Section 4.3 credits the original adjusted intervals (p. 28) and distinguishes the composite model. The Discussion loses the direction of the association by describing a modest score.
- **C3-A · Fragile, partial coverage.** The original generalisation across conditions fails the registered check. Both absent conditions were highly consistent. Both present estimates were below .79, with only the alcoholic split-half interval wholly below it. The original comparison with other tasks cannot be independently established from summary rows. The abstract attributes superiority to the authors and makes no claim to have reproduced that ranking. Section 4.1 gives the right interval reading, then overstates what reconstructed settings can explain. The Discussion adds an unobserved scanning strategy.
- **C3-B · Qualified.** Pennington et al. reported consistency of condition times (p. 26). Directly estimating the pooled difference gave .75 [.67, .81], compatible both with less than .70 and with .79. Shared order contributed to agreement in an exploratory paired check. Section 4.1 keeps that distinction. The title and Discussion make the evidence sound more categorical than it is.

### Checks that passed and limits of verification (M2, M4, M6–M8)

- The digests of the registered plan and checks match the recorded lock. All eight checks completed on the primary route. I matched all 21 claim-by-comparison rows in S11 to estimates, intervals, routes and labels, including repeated allocations of the wider-sample results. The four scorecard labels and numerators agree with the saved verdicts. The .70 reference, .09 margin and descriptive half-estimate rule are identifiable. The .79 benchmark comes from the original condition α bound. Extending it to the difference score was the reproduction team’s decision. No Bayes factor or equivalence claim was evaluated.
- All 71 S10 targets are present. The displayed recode values and numerical classifications track the saved results, with the independent File S2 exception correctly identified. The 50/71, 49/70 and 59/70 totals are numerical. The inadmissible seven-person ω solution is disclosed separately and did not enter the registered reliability check. There was no Monte Carlo tolerance in reproduction. The missing scripts, two Methods reconstructions, limited comparator evidence, external archive access and quarantine are disclosed. No author-script error or translation is established.
- Figure 1 matches all six saved estimates and intervals. Table 2 preserves signs and separates seconds from seconds per point. The wider-sample rows use unreplaced scores on both sides. The two expanded samples coincide. The two apparently zero lower limits for log time and the present-only slope are very slightly negative before rounding. Neither is evidence of absence. Accuracy and trial-type diagnostics reuse the same participants. All five retrospective tickets appear in D, with the pair-slope and order-centred results clearly flagged in Results.
- All 38 combined PDF pages match the corresponding standalone pages in extracted layout text. I inspected page images, including exhibits. The mechanical dashboard passed with density advisories. I found no evidence of prose scraping. The figure reads structured results directly. The reporting helpers and Quarto sources are outside the 6A packet, so this is not an independent source-level certification of inline bindings. All 16 bibliography entries have positive check records, with an OSF attribution problem below. Human attestations remain open.

### Files opened

Paths are relative to this study unless marked otherwise. Braces group filenames within a directory.

- First, `review/editorial/abstract.txt`. Then `review/editorial/{manuscript.txt,supplement.txt,blueprint.md,blueprint_gate.md}`, `manuscript/rendered/{manuscript.pdf,supplement.pdf,manuscript_with_supplement.pdf}`, `intake/{paper.pdf,claims.md}`.
- `protocol/{tier1_plan.md,checks.json,tier2_tickets.md,external_candidates.md,postlock_external_candidates.md}`, `review/{step4_code_audit.md,verdicts.md,judgements.json,reference_check.json}`, `results/{verdicts.json,concordance.json,prose_audit.json}`, `results/tier1/T1-01.json` through `T1-08.json` and `results/tier2/T2-01.json` through `T2-05.json`.
- Analysis inventory and targeted inspection covered `analysis/run.sh`, `analysis/01_anchor/{PATCHES.md,anchor.R,inputs.R,run.log,run.sh}`, `analysis/02_recode/{RECODE_NOTES.md,recode.R,run.sh}`, `analysis/03_tier1/{PERFORMANCE.md,common.R,core.R,data.R,displays.R,estimators.R,pilot.R,reliability.R,run.R,separate.R}`, `analysis/04_tier2/{concordance_causes.yaml,order.R,pilot.R,run.R}` and `analysis/05_figures/reliability.R`.
- Repository `scripts/{packets.json,review_text.py}` and `rubrics/{style_and_editorial.md,verdict_calibration.md}`. Verification reads `review/editorial/{round1_review.md,snapshot.json}` and the two rendered HTML files. Local guidance was `~/.config/agent-instructions/{common.md,box.md}` and `~/Documents/Coding/style_guides/academic/wallrich_academic_style_guide.md`. I also checked bibliographic metadata against Crossref, OSF and publisher or index records.

## 3. Findings

### E01 · HARD · correct · manuscript.txt, title

The title implies that reliability itself was not demonstrated and locates the result specifically in heavy drinkers. The registered question concerns **high** internal consistency. The lower limit is .67, and the analysis included students below either drinking cut-off (T1-05, T2-01). Scope the headline to the mixed student sample and the high-reliability claim.

- Verbatim quote: "Visual Search Speed Favours Alcoholic Bottles in Heavy-Drinking Students, Yet Bias-Score Reliability Remains Unestablished"

### E02 · HARD · correct · abstract.txt, opening comparison

A reader can take the robustness and AUDIT results as tests of locating a visible target. The pooled score includes correct absence decisions (paper pp. 8, 10–11). For detection alone, the AUDIT interval includes zero (T1-07). Define the pooled decision when introducing the advantage. The closing list of limits comes too late to identify the outcome.

- Verbatim quote: "Do heavy-drinking students locate alcoholic bottles faster than matched soft-drink bottles in visual search, and does the task measure individual attentional bias reliably?"

### E03 · SOFT · correct · manuscript.txt, Table 1

Equal weighting applies to the target contrast. The AUDIT model adds an order term to ordinary participant-level regression (T1-01). Distinguish the two operations in this row.

- Verbatim quote: "Add block order with equal order weights to the target comparison and AUDIT regression."

### E04 · HARD · add_minimal · manuscript.txt, §3 Computational Reproduction

The paragraph introduces numerical explanations from exploratory T2-01 and T2-02 without signalling their timing. These include the six boundary cases, nested model increments and the exchanged-column comparison. Mark the diagnostic calculations as post-registration when first introduced. Distinguish the numerical follow-up from the initial reconstruction. The swapped labels were already noted in the plan, but T2-02 quantified their consequences.

- Verbatim quote: "Four reporting or spreadsheet discrepancies alter how printed figures should be read, though none reverses a headline direction."

### E05 · HARD · correct · manuscript.txt, §4.1 complete cases

The two covariance choices explain a difference between reconstructions. Neither establishes what produced the authors’ coefficients. T2-03 gives .798 and .828 on 33 and 7 complete rows, close to the printed .79 and .82. Present selection as a possible explanation and identify the settings comparison as retrospective. Keep the small denominators.

- Verbatim quote: "Complete-case \(\alpha\) explains why the original Table 1 values (0.79 and 0.82) looked higher."

### E06 · HARD · correct · manuscript.txt, §4.1 trial-type reliability

Separate reliability coefficients do not partition the covariance of the pooled difference. T1-05 estimates agreement within each trial type. It does not quantify either type’s share of pooled agreement. Retain the stronger consistency of the absent-only difference without attributing a majority share to it. Also avoid assuming that participants inspected every item on absent trials. The study recorded their clicks (p. 8).

- Verbatim quote: "whereas target-absent rejection trials drive most of the pooled consistency (0.75 [0.64, 0.82])."

### E07 · HARD · correct · manuscript.txt, §4.2 accuracy

T1-08 subtracts proportions. The difference is −2.6 **percentage points** [−3.7, −1.6], with the same 99 participants. This argues against a mean accuracy cost in that sample. It cannot rule out within-person trade-offs or establish an accuracy advantage for each trial type.

- Verbatim quote: "non-alcoholic minus alcoholic accuracy: −2.6% [−3.7%, −1.6%]), ruling out a speed–accuracy trade-off."

### E08 · HARD · correct · manuscript.txt, §4.2 block sequence

The order interaction is well supported, but two mirror sequences cannot isolate practice from carry-over or other position effects (T1-01, T2-05 ticket). Only equal weighting cancels an additive position effect exactly. The alcohol-first interval also allows a small advantage. Report the observed difference and keep practice as a possible explanation.

- Verbatim quote: "whichever category appeared in blocks 2 and 4 gained a steep practice benefit."

### E09 · HARD · correct · manuscript.txt, §4.2 display variation

The .037 s baseline is the participant-mean analysis. The trial model also changes weighting and drops participant-level replacement. To attribute the precision change specifically to the display intercept, compare the matched T1-06 trial models with SEs .036 and .077 s. Table 2 can retain the registered overall comparison.

- Verbatim quote: "modelling the 128 recurring search arrays as random intercepts preserves the point estimate while doubling its standard error from 0.037 s to 0.077 s"

### E10 · HARD · correct · manuscript.txt, Table 2

The two order-specific samples are compared with the pooled 99, despite the row-specific n and matching-baseline title. The median diagnostic also drops replacement and uses decoded trials (T1-03). Identify the pooled reference and the change in scoring. For a comparison isolating aggregation, T1-08 supplies the unreplaced mean-based slope for the same 99. Its printed value and limits happen to agree with the displayed baseline.

- Verbatim quote: "Informative reanalyses of the speed advantage and AUDIT slope against matching baselines."

### E11 · HARD · correct · manuscript.txt, §4.3 median comparison

The estimate nearly halves, but the contrast does not isolate the influence of slow trials. The median changes how both tails contribute and the printed comparison also changes replacement (T1-03). Attribute the result to the scoring specification and preserve the interval’s compatibility with a positive slope.

- Verbatim quote: "indicating sensitivity to slow right-tail latencies."

### E12 · HARD · correct · manuscript.txt, §5 opening interpretation

The data contain clicks and response times (paper p. 8). They cannot establish exhaustive scanning, stability across sessions, a uniquely alcohol-specific construct or practice as the mechanism. T2-05 concerns the pooled difference only and is exploratory. Bound the interpretation to within-session consistency and the observed order component. State that higher AUDIT scores accompanied a larger pooled advantage.

- Verbatim quote: "High internal consistency on target-absent trials reflects stable individual differences in exhaustive visual scanning speed across 24-item arrays."

### E13 · SOFT · correct · manuscript.txt, §5.1 Social Impact

Questionnaires preceded the task for everyone. The original authors identified priming as a possibility (p. 16). Avoid asserting that it occurred. Likewise, the discrepancy lies in the printed inequality versus the reported percentage. The inclusive convention itself is not a demonstrated clinical error.

- Verbatim quote: "Treating the modest unadjusted correlation in primed, heavy-drinking students as a validated clinical biomarker risks misallocating intervention research and overstating individual diagnostic precision."

### E14 · HARD · correct · manuscript.txt, References, shared OSF entry

The article’s eight authors have been copied onto the project citation. The [OSF bibliographic record](https://api.osf.io/v2/nodes/46sn8/citation/) lists Charlotte R. Pennington and Daniel Shaw only. Its [generated APA citation](https://api.osf.io/v2/nodes/46sn8/citation/apa/) dates the mutable project to 29 October 2026. The verification note covers the title, availability, licence and URL, leaving the byline and 2020 date unsupported. Correct the shared citation from OSF or document a dated version, refresh its verification and let the year suffixes update.

- Verbatim quote: "Pennington, C. R., Shaw, D. J., Adams, J., Kavanagh, P., Reed, H., Robinson, M., Shave, E., & White, H. (2020b)."

### E15 · SOFT · add_minimal · manuscript.txt, §4.3 wider sample

The authors already reported an exclusion sensitivity analysis (p. 7, File S1). T1-08 relaxes only the accuracy screen, retains both questionnaire exclusions and needs eight scorable conditions. Credit that earlier check and distinguish this narrower question. The original paper describes a task-wide threshold without specifying the per-condition implementation inferred from membership.

- Verbatim quote: "Third, adding the eight scorable drinkers excluded by the unregistered accuracy screen widens the interval across zero"

### E16 · SOFT · correct · manuscript.txt, Figure 1

The note carrying the sample size, interval method and marker key falls on p. 4, apart from the plot on p. 3. Keep them together. Identify the student sample and define the difference score briefly so the two diamonds are interpretable independently.

- Verbatim quote: "Filled circles and diamond show registered analyses; the open diamond shows the exploratory post-registration within-order check."

### E17 · SOFT · correct · supplement.txt, A, Table S5

The Methods promise verbatim claims. S5 repeats the registered summaries, including the reproduction team’s interpretation of the original conclusion as a claim about the difference score. Use the source quotations in the registered claim records alongside the logic, keeping the authors’ words distinct from that interpretation. The paper reports condition coefficients only (pp. 2, 26).

- Verbatim quote: "The task’s index of alcohol-related attentional bias, the difference score used in C1 and C2, is highly reliable."

### E18 · HARD · correct · supplement.txt, B, Table S10

On the abstract and text variance rows S10 juxtaposes .06%, 6.319 and .063 and calls the independent result Exact. That mechanical label compares bare numbers in different units. T2-02 gives 6.3186% = .063186 for both reconstructions. Mark the raw units, supply the common-scale reading and identify the label as a numerical classification only. Preserve the saved labels without implying agreement with the literal percentage.

- Verbatim quote: "abs_audit_ab_r2: R squared for AUDIT predicting alcohol-related AB, abstract (printed with a percent sign)"

### E19 · SOFT · correct · supplement.txt, B, concordance explanation

The claim of exactly matching both adjusted values merits a precision note here. T2-02’s deposited-score Step 2 adjusted value is .054974, which rounds directly to .05 at two decimals. The full-precision reconstruction gives .055938, rounding to .06. Step 3 rounds to .09 on both bases. This supports a close correspondence, without establishing the authors’ calculation. Keep these details here and mark the T2-01 to T2-03 reconciliations as retrospective at their introduction in B, before the values and Holm sensitivity are presented.

- Verbatim quote: "Every non-exact comparison is attributed in results/concordance.json and backed by single-change checks in T2-01 through T2-03."

### E20 · HARD · correct · supplement.txt, C, Table S11

The column heading identifies every baseline as the primary reproduction. That reproduction used complete-case α, whereas T1-05 uses pairwise α. The .687 in the bias row is the weakest condition coefficient used for the decision rule, never an earlier estimate of bias-score reliability. T1-08 uses unreplaced raw means. Name the within-check baselines and identify this special reference, units and interval types in a note.

- Verbatim quote: "Primary recode anchor"

### E21 · SOFT · correct · supplement.txt, C, T1-01

Only the unadjusted and order-adjusted target means underwent the ANOVA cross-check (T1-01, model.crosscheck). The AUDIT regression did not. Restrict the verification statement to those means and distinguish the estimate tolerance from the F versus squared-t tolerance if retaining that detail.

- Verbatim quote: "Models lm(d ~ o) (97 df) and lm(ab ~ x + o) (96 df) matched Type III repeated-measures ANOVA"

### E22 · SOFT · add_minimal · supplement.txt, C, diagnostic coverage

The scored rows are complete. Several promised supporting results are missing, including the T1-05 jackknife explicitly promised in S15, split ranges and Fisher intervals, the T1-03 replacement changes, T1-04 standardised AUDIT coefficient and T1-08 accuracy by presence. The slope tipping bound shown applies only to the no-floor group (−44.56 versus −45.33 for the 64-correct rule). Supply a compact diagnostic table or precise links to these saved fields. Specify the within-beverage and presence splits, percentile bootstrap and T1-06 fallback sequence or point to their exact plan subsections.

- Verbatim quote: "Operational specifications, data-verification gates, diagnostics, and unused fallbacks for each registered check are documented below from saved results."

### E23 · SOFT · correct · supplement.txt, C, T1-03

The reproduction operationalises “more than one of the measures” as multiple reaction-time conditions. The primary reconstruction notes a different interpretation involving distinct measures (PATCHES.md). Attribute the removal to the reproduction’s registered reading. The data establish the three flagged conditions, while the authors’ intended grouping remains unclear.

- Verbatim quote: "meeting the authors’ preregistered multi-measure removal rule (1 participant removed)."

### E24 · SOFT · add_minimal · supplement.txt, F, Table S17

The contribution table includes later revision, packaging and replay roles without distinguishing scheduled responsibilities from completed work. Record the stage status at rendering so the cold replay cannot be mistaken for completed validation. Human sign-off is already correctly reserved.

- Verbatim quote: "Validation (cold clean-room replay)"

## Main-Text Cut Nominations

### E25 · CUT · SOFT · delete · manuscript.txt, §1 final sentence

The preceding sentence already defines the scope. Remove the second preview.

- Verbatim quote: "We focus on what the reanalyses shift and what remains bounded by the original design."

### E26 · CUT · SOFT · move_to_supplement · manuscript.txt, §3 → Supplement B

The exchanged headers leave the focal estimate unchanged. Keep the consequence brief and house the gap calculations and row-specific coefficients with the retrospective reconciliation. The source is Table 3, p. 28, and the released analysis sheet.

- Verbatim quote: "maximum gap 0.003 when exchanged vs. 2.67 as labelled"

### E27 · CUT · HARD · delete · manuscript.txt, §4.3 opening paragraph

Section 4.1 defines every bracketed interval as a 95% confidence interval. These are the extrema of leave-one-out fits (T1-02), so the notation gives them a false statistical label. Delete the range. The robust slope and the qualitative influence result suffice.

- Verbatim quote: "with leave-one-out OLS slopes remaining strictly positive ([0.014, 0.018])."

### E28 · CUT · SOFT · delete · manuscript.txt, §5 limitations

Section 3 already explains missing scripts, reliability settings and comparator limits, and §4.2 gives the unscorable count. Remove the repeated inventory while retaining the substantive scope limits.

- Verbatim quote: "On the reproduction side, because no original scripts or Table 1 reliability settings were released, our computational reproduction relied on dual Methods-based reconstructions"

STATUS: ok
