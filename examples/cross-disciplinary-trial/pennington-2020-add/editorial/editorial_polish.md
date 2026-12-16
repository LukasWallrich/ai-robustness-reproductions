# Step 6C editorial polish: Pennington et al. (2020)

## 1. Cold read

Written from the post-6B rendered PDFs and `rubrics/style_and_editorial.md` only, before opening the round-1 review, disposition, saved results, or Quarto sources.

### (a) The abstract after one reading

- **What was compared:** how fast students responded on blocks whose target was an alcoholic bottle and on blocks whose target was a matched soft drink; and, separately, whether the task measures a person's bias reliably.
- **What we now know:** the group-level speed difference survives reanalysis. Whether the task ranks individuals reliably is not established. I had to assemble this myself: the abstract presents it as a list of checks passed and failed.
- **Key limit:** unclear on one reading. The last sentence lists three limits of different kinds (two bottle pairs, questionnaire order, undocumented settings) without saying which inference each restricts.
- **Why it fails §1.2:** "condition reaction times", "pooled speed advantage", "block-order adjustment, outlier restoration, display variation" and "centring each half within block sequence" are all unexplained labels. It never says why a clear group difference can coexist with an unreliable individual score, which is the paper's main idea. Three bracketed statistics arrive before the reader knows what reliability is being asked about. "Judge arrays featuring alcoholic bottles" also obscures the task, which is to find a bottle.

### (b) Pipeline-language leaks in the main text

| Phrase | Where | Would a JPSP/NHB reader recognise it? |
|---|---|---|
| "withstand registered analytical reanalyses" | Introduction | No; stacked and redundant |
| "external paper-only review inspected the blocked OSF archive during preparation" | Methods | No; the breach must stay but needs plain words |
| "formal scorecard", "identifier crosswalk", "formal archive identifiers" | Methods, Table 1 note | No |
| "Restore verified replaced participant means" | Table 1, 4.2, 4.3 | No; say the original values were put back |
| "matching raw baseline", "unreplaced raw scores", "all scorable drinkers" | Table 1 | Only with explanation |
| "deposited bias score", "at full precision" | Computational Reproduction | No |
| "alignment-free permutation split-half", "pairwise-complete α", "complete-case selection" | 4.1 | Partly; needs a plain gloss |
| "retrospective settings comparison" | 4.1 | No |
| "unreplaced decoded-trial medians", "decoded trials" | 4.3, Table 2 note | No |
| "(a pre-specified diagnostic …)" five times; "(registered; …)", "(diagnostic; …)" in Table 2 rows | 4.2, 4.3, Table 2 | Status tags interrupt the argument |
| "zero-order model", "reference estimates" | 4.3, Table 2 | Borderline |
| "breached repository blinding … quarantine its suggestions" | Social Impact | No |
| "cryptographic digests", "post-lock amendments", "provider bindings" | Statements | No |

### (c) Pacing, repetition, and audit machinery

- **Results start on p. 3**, but only as a heading and one paragraph above half a blank page. Computational Reproduction spends two of its four paragraphs on four enumerated printing or spreadsheet discrepancies, none of which changes a conclusion. They delay the first finding.
- **4.1 recites estimators.** The reader meets split-half, pairwise α, complete-case α, a no-replacement variant, two trial-type variants and a within-order variant, with no sentence explaining why the bias score is the quantity that matters for the paper's use of the task.
- **4.2 orders by check.** The most informative result is that the advantage is large in one block order and absent in the other. It sits after Table 2, behind a run of unchanged estimates. The paragraph before the table carries nine bracketed intervals, and its last sentence (log scale) hides a real qualification.
- **4.3 repeats Table 2** and again lists check by check. The important observation, that the original authors' own table already had an adjusted interval crossing zero, is buried mid-paragraph.
- **The Discussion** opens on interpretation but restates every result within that paragraph. Its paragraph on design improvements is sound.
- **Social Impact** covers both required themes but recaps Results in its first paragraph and the three printing discrepancies in its second.
- **Title:** the finding is there, but "High Bias-Score Reliability Remains Unestablished" is a noun stack.

### (d) Exhibits and layout

- **Page 3 is half blank** because Figure 1 does not fit below the first Results paragraph.
- **Figure 1** is crisp and unclipped. The note does not say that higher values mean more consistent measurement.
- **Table 1** is readable, though several cells use the phrases listed above.
- **Table 2:** row labels carry status, sample and comparator in one parenthesis and dominate the table. The two block-order rows compare a subgroup with the pooled sample, which the column header "Reference" does not make obvious.
- **Supplement:** one line of Table S7 spills onto an otherwise empty p. S7, and Table S19 spills three rows onto p. S30. Table S12 breaks after its first row on p. S19. Random seeds print with thousands separators ("20,200,131"). Section B describes items as "offloaded from the main text". Nothing is clipped or overlapping.

## 2. Direct edit

Files changed: `manuscript/manuscript.qmd`, `manuscript/supplement.qmd`, and the display helpers `.plain_plan_map` and `tbl_main_results()` in `manuscript/quarto_helpers.R`. No change to `analysis/`, `protocol/`, saved estimates, or packaging files.

### Word counts (rendered whitespace words, `results/prose_audit.json`)

| Section | Before | After |
|---|---:|---:|
| Preamble | 39 | 40 |
| Abstract | 207 | 220 |
| 1 Introduction | 265 | 298 |
| 2 Original Study and Reanalysis Plan (incl. Table 1) | 595 | 696 |
| 3 Computational Reproduction | 352 | 294 |
| 4 Results (incl. Table 2) | 1,548 | 1,574 |
| 5 Discussion (incl. Social Impact) | 575 | 638 |
| **Total** | **3,598** | **3,776** |
| Methods + Computational Reproduction | 947 | 990 |
| Mean sentence length / share over 35 words | 22.9 / 8.9% | 18.6 / 2.4% |

The total rose because the argument needed explanation that earlier compression had removed, and because Table 2 gained five rows that replace bracketed intervals in prose. Methods alone is above the indicative 500–650 words: it now explains the task, the bias score, and which reliability the authors reported, without which the main finding cannot be followed. Methods and Computational Reproduction together stay under 1,000.

### What changed in the argument

- **Title and abstract:** one plain finding and its limit. The abstract now explains why consistent response times do not make a reliable bias score, and carries one statistic.
- **Reliability (4.1):** opens by separating the two kinds of reliability. Restores why the trial-type split matters: the authors defined bias as faster detection of targets that are present (p. 5).
- **Speed advantage (4.2):** stable checks are combined in one paragraph. The block-order difference follows directly, with the reason order matters, then display variation and what it means for generalisation.
- **Drinking severity (4.3):** grouped by question: is the association an artefact, is it independent of craving and motives, is it sensitive to scoring and sample. States that every zero-spanning interval also includes the original estimate (checked against `results/tier1/`).
- **Discussion:** opens with why group effects and individual measurement pull apart, and adds that an unreliable score weakens correlations. Recommends interleaving target types, because randomising block order alone would leave order variance in both halves.
- **Social Impact:** concrete harms in both directions, then limits of AI-authored work, the access breach, errors versus misconduct, and pending human sign-off.

### Cuts from the main text

- Status tags on diagnostics in prose and Table 2, replaced by one rule in Methods: everything in Results was specified in advance unless called exploratory. I checked each retained comparison against `protocol/tier1_plan.md`.
- "No prior study has independently reanalysed" now reads "We found no independent reanalysis", matching `intake/prior_knowledge.md`.
- Repeated intervals already shown in Figure 1 or Table 2, and the results recap in Social Impact.
- "Scorecard", "crosswalk", "cryptographic digests", "provider bindings", "quarantine", "decoded", "unreplaced", "alignment-free", and similar terms.

### Moved to, or now carried only by, the Supplement

| Detail | Home |
|---|---|
| Intervals for each bottle pair and their difference; position-adjusted display model; *p* for the display model | Section C, `T1-06` (added) |
| Mean reaction time in all four block positions; *p* values for order-adjusted estimates | Section C, `T1-01` (added) |
| Intervals and *p* for the median-based estimates | Section C, `T1-03` (added) |
| *p* for the adjusted, trial-type, and wider-sample AUDIT slopes | Section C, `T1-04`, `T1-07`, `T1-08` (added) |
| Bias-score reliability without outlier replacement | Section C, Table S12 (already there) |
| Intervals for restored extreme means | Section C, Table S11 (already there) |
| Slope difference between bottle pairs (exploratory) | Section D (already there) |
| Counts behind the AUDIT cut-off discrepancy and the "> 80%" statement | Section B (added) |
| Cumulative adjusted *R*² values | Section B (already there) |

### Exhibits and layout

- **Table 1:** plain wording throughout. Three names changed more than cosmetically ("Extreme responses and medians", "Display variation", "Proportional bias score"); the crosswalk in Table S2 updates from the same source.
- **Table 2:** sample size has its own column, status tags are gone, and rows for equal order weighting, order adjustment, robust regression, and the two trial types were added. It renders whole on p. 5.
- **Figure 1:** moved after the paragraph that interprets it, which closes most of the gap on p. 3. The note says what higher values mean.
- **Supplement:** Table S7 no longer spills onto an empty page, Tables S12 and S19 no longer split, random seeds print without thousands separators, and "offloaded from the main text" is gone. 33 pages became 32.

## 3. Verification

- `verify_render.py --study .`: passed, six outputs.
- `audit_prose.py`: 0 hard failures. One advisory remains, a dense numeric paragraph in 4.1. I kept it because its two α intervals appear in no main exhibit and one of them is needed for the claim that only one interval lies wholly below 0.79.
- `verdict_engine.py verdicts --study . --check`: passed.
- All pages of both PDFs were rasterised and inspected: nothing clipped or overlapping. Temporary images were deleted.

### Claims Ledger Verification Table

| # | Type | Location after polish | Status |
|---|---|---|---|
| 1 | Main-text invariant: pooled speed advantage, accuracy, and scope | Abstract; 4.2 paragraphs 1–2; Table 2 Panel A; Discussion paragraph 4 | Intact. Two bottle pairs, trials with and without targets, and questionnaires first are all stated; within-person trade-offs are not ruled out |
| 2 | Main-text invariant: block-order difference and display variation | Abstract (order); 4.2 paragraphs 3–4; Table 2 Panel A | Intact. Practice is only plausible, equal weighting cancels additive position effects, the alcohol-first interval allows a modest advantage, and the standard error is compared within matched trial models |
| 3 | Main-text invariant: AUDIT association and its uncertainty | Abstract; 4.3; Table 2 Panel B; Discussion paragraph 2 | Intact. Original Table 3 (p. 28) is credited; intervals are read as uncertain, not as absence |
| 4 | Main-text invariant: condition-level shortfall and partial coverage | Abstract; section 3 paragraph 2; 4.1 paragraph 2; Figure 1 | Intact. Only the alcoholic target-present split-half interval is described as wholly below 0.79; File S2 and the missing settings are named |
| 5 | Main-text invariant: high bias-score reliability unestablished, not refuted | Title; Abstract; 4.1 paragraphs 1, 4, 5; Figure 1; Discussion paragraph 1 | Intact. The order-centred estimate is exploratory and does not replace the registered one |
| 6 | Main-text invariant: reconstruction, provenance, breach, sign-off | Abstract; Methods paragraph 3; section 3; 4.1; Social Impact; Statements | Intact. Slopes by bottle pair now appear only in Supplement D, labelled post-registration |
| 7 | Conditional qualifier: medians and wider sample | 4.3 paragraph 3; Table 2 note | Kept with its comparison. Both scoring changes, File S1 (p. 7), and task-wide versus per-condition accuracy are stated |
| 8 | Conditional qualifier: complete-case α and trial-type reliability | 4.1 paragraphs 3–4 | Kept with its comparison. Denominators are given, no claim about how Table 1 was produced, no share of pooled consistency attributed, and bracketed values are all 95% confidence intervals |

STATUS: ok
