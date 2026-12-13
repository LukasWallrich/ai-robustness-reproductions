# Round 1 editorial review

## 1. First reading of the abstract

Different groups watched draws and either estimated the chance of a colour coming up next or picked the colour they expected. The question was whether people expect a recent outcome to become less likely even when they give odds, or whether that tendency appears only when they have to commit to a pick.

I came away thinking that when one colour is more common, accounting for a standing preference for that colour exposes a modest tendency to bet against a repeat even in people's stated odds. The tendency looks stronger in picks. When the colours are equally likely the evidence still leaves room for a bias. The original calculations could be repeated, but attempts to generate picks from reported chances fell short. Comparing different people can't tell us where in the process the bias enters.

I had to guess whether the adjustment isolates a response to the last draw or to a longer run, whether the rare colour shows the same effect, and whether the near miss means a poor fit or an imprecise simulation. I also could not tell which feature of the deliberately arranged sequences was meant to matter.

## 2. Evidence and scope of review

The title fits the evidence. The central result concerns reported probabilities in this task. Both the earlier critiques and Xiang et al.’s own majority-colour finding deserve their existing credit. The first reading conveyed that result. The raw minority-colour exception is handled adequately in Results and need not be added to the abstract. The most consequential problems concern what the original authors actually tried, how much the sampling exercise establishes, and which quantities the tables compare.

**Files opened.** Paths below are relative to the study except where indicated. I saved Section 1 before opening any other file.

- Review snapshots and planning documents in `review/editorial/` were `abstract.txt`, `manuscript.txt`, `supplement.txt`, `blueprint.md` and `blueprint_gate.md`. The verifier also checks `snapshot.json` against the two rendered HTML files.
- I read `manuscript/rendered/{manuscript,supplement,manuscript_with_supplement}.pdf`, `intake/paper.pdf` and `intake/claims.md`. I inspected page images of both standalone reports. The combined PDF's layout-preserving text matched their concatenation. Original article locators below are journal pages.
- In `protocol/` I used `tier1_plan.md`, `checks.json`, `tier2_tickets.md`, `external_candidates.md` and `postlock_external_candidates.md`. In `review/` I used `step4_code_audit.md`, `verdicts.md`, `judgements.json` and `reference_check.json`. In `results/` I used `verdicts.json`, `concordance.json`, `prose_audit.json`, all eight `tier1/T1-01.json` through `T1-08.json` and all four `tier2/T2-01.json` through `T2-04.json`.
- Within `analysis/` I consulted `01_anchor/{PATCHES.md,first.log,run.log}`, `02_recode/RECODE_NOTES.md`, `03_tier1/{bayes.R,native.sh,checkpoints/setup.sh}`, `03_tier1/checkpoints/work/{Code/plot_figures.R,Figures/supplement.pdf}`, `04_tier2/concordance_causes.yaml` and `05_figures/figures.R`. The staged plotting script links to the authors’ script. I relied on the independent Step 4B audit for implementation and numerical reruns because this model family wrote the analysis. I checked reporting against saved outputs.
- Repository inputs were `scripts/packets.json`, `scripts/review_text.py`, `rubrics/style_and_editorial.md` and `rubrics/verdict_calibration.md`. I also read `~/.config/agent-instructions/{common,box}.md` and `~/Documents/Coding/style_guides/academic/wallrich_academic_style_guide.md`.

**Checks across M1–M8.** Both registration digests match. The seven formal judgements in S3, the 27 comparison labels across 16 legs in S10, the 18 condition rows in S11, the five restricted analyses in S12 and the four retrospective tickets are accounted for. I checked all 91 S9 target IDs and displayed numbers against concordance. Native R matched all 88 computable targets at printed precision with no flagged fits. The three missing recruitment records remain unverified. The recode counts completers as proxies, with 81 printed matches and 90 within tolerance. No translation, material author-code failure or hidden convergence failure emerged. Section D separates the exploratory results and the manuscript marks the simulation and eight-ball diagnostics as exploratory. The two cohort contrasts belong in D.

The figures plot the saved values. Figure 1 shows pseudomedians while Table 2 shows means. Figure 2 uses the larger condition median for Experiment 2. The main exhibits fit their pages, Results starts on page 3, and Methods plus reproduction use 882 words. The reference log records verification for all 14 distinct works across both bibliographies. The prose dashboard reports no hard failure or scraping warning. I traced values to structured fields where available. The role 6A inputs exclude report source and helpers, so this does not independently certify how values were extracted. The human attestations remain visibly unsigned.

## 3. Strongest readings of the registered evidence

These concern the US MTurk samples of 150 per experiment unless a subset is specified. Each comparison below refers to Results and then Discussion.

| Claim | Strongest supported inference | Fit to the article |
|---|---|---|
| C1-A, equal-odds judgements | In 1a the default test moderately favours no shift, but against the designed-sequence replication prior the evidence is inconclusive. Neither test supports a fallacy. | §4.2 and §5 agree. The one-sided default helps explain why the evidence changes. |
| C1-B, unequal-odds judgements | Averaging the two deviations within each 2a participant reveals a small reversal tendency, mean −2.74 pp, strongly supported under both priors. The 40% judgement alone still favours absence. | §4.1 and §5 preserve the narrower calibration reading. The title and attribution to earlier critiques are fair. Figure 1 needs a distinction between measures. |
| C2-A, equal-odds choices | In 1b repeat choices averaged 8.59 pp below 50%. The median and longer-run analyses support the same direction, with no primary robustness test for this claim. | §4.5 confirms the result. §5 uses it appropriately as part of the descriptive format difference. |
| C2-B, unequal-odds choices | In 2b the mean reversal component remains large at −10.16 pp after allowing for excess majority choices. This withstands the one primary challenge. | §4.1 confirms the result and §5 appropriately distinguishes the exploratory removal check. The response pattern alone does not identify a decision strategy. |
| C3, sampling | Every tested setting shows some mismatch in at least one condition per experiment. All 11 eligible results are strong. The twelfth is moderate but ineligible, leaving the registered family conclusion unresolved. The comparison cannot locate a mental process. | §4.4 acknowledges the unresolved rating late. Its opening, the abstract and the description of what Xiang et al. tested go too far. §5 limits the mechanism appropriately. |
| C4-A, designed sequences | Experiment 3 reproduces a small mean shortfall of 1.78 pp. The median is just 0.33 pp below 50% with its interval still below 50%. The restricted Bayesian result is inconclusive. No primary robustness check addressed the one-sample claim. | §4.3, Table 2 and §4.5 carry the result. §5 rightly concentrates on the between-group inference. |
| C4-B, designed versus independent sequences | The original rank test favours lower reports in 3. The Bayesian mean comparison is inconclusive. A difference persists after streak weighting, while the exact-sequence estimate is imprecise and the cohorts differ. | §4.3 and §5 convey the overall uncertainty. The comparisons do not identify the effect of matching alone. |

## 4. Findings

### E01 · HARD · correct · manuscript.txt §4.4

The original article reports additional thresholds and points to online Fig. S1 (pp. 454, 459). The released plotting script, lines 176–205, and its rerun supplement plot show 2, 10 and 20 alongside the separate main-figure analysis at 5. Lack of a journal supplement in the packet cannot support a claim of non-release. Credit the visual variants and distinguish the present contribution of testing replicated draws statistically, adding 1 and correcting the limit. Keep the error tied to the description on p. 454, not the implementation.

- Verbatim quote: "The authors inspected the sampling rule only visually at \(k = 5\)"

### E02 · HARD · correct · manuscript.txt §2, registration and access

The packet documents verification reading scripts and listing data filenames (PX-01 and PX-06, also Section E). This supports a real breach. It does not establish that the reviewer retrieved participant data. Ten candidates were routed for later consideration, two led to tickets, and none entered the plan. Also, the four checks classified independent of critique results are not evidence that the planners never saw those critiques. Distinguish exposure from influence and describe the documented access precisely.

- Verbatim quote: "An independent paper-only AI review run during planning retrieved released code and data during verification, so its suggestions were excluded from the registered plan and considered only afterwards as exploratory checks"

### E03 · HARD · correct · abstract.txt, second and third findings

The sentence on absence makes the designed-versus-random test sound like a second test of whether equal-odds judgements are unbiased. It tests a different null. The next sentence implies a settled negative result over an unrestricted family. T1-04 concerns a difference between cohorts, and T1-01 leaves the all-settings claim unresolved. Distinguish those questions and bound the negative finding to the tested settings. No further numbers are needed.

- Verbatim quote: "Second, at equal odds, an informed replication prior leaves absence unproven, as does the authors’ Bayesian test for their designed-versus-random contrast. Third, no sampling setting reproduces choices, with one narrowly missing our precision check."

### E04 · HARD · correct · manuscript.txt §4.4, interpretation of simulated choices

The grid is finite. Moreover, T1-01 marks Experiment 2 at k = 5 as precise for its BF but **infeasible** for scoring. The 40% simulated mean missed the analytical check while the 60% comparison set the mismatch BF of 7.91. T2-04 reproduced the discrepancy and found a small error on another stream. Its ticket explicitly precludes proving the cause or restoring eligibility. Define a mismatch as evidence of a mean difference in at least one condition of an experiment. Restrict the conclusion to the tested grid, distinguish the mean check from interval precision, and avoid treating the independent stream as proof. Keep the diagnostic arithmetic in C.

- Verbatim quote: "No setting of the optional-stopping sampling rule in Xiang et al. (2025) reproduces observed point predictions in either Experiment 1 or Experiment 2"

### E05 · HARD · correct · manuscript.txt §4.3, follow-up comparisons

The prose implies a progression in one estimand. In T1-05 the raw rank shift is −0.78 pp, the common-support shift is −0.83 after losing 27 trials, and the weighted shift is −1.41. The exact-sequence result of −0.47 is a trial regression with sequence indicators on 297 participants. Both the estimator and sample change. Describe the latter as a separate, imprecise estimate. If attributing growth to weighting, compare on common support or just state that the weighted difference persists. Trial order tests differential change between cohorts, not learning in either group alone.

- Verbatim quote: "Yet restricting the comparison to the 46 identical sequences shared across both experiments (147 Experiment 1a participants) shrinks the difference towards zero"

### E06 · HARD · correct · manuscript.txt Figure 1 note

The sign key attributes every negative mark to reversal. A negative preference estimate means average support for the majority colour below 60%. A raw colour deviation combines preference and reversal. Only the common component isolates reversal. T1-03 also gives common Hodges–Lehmann estimates of −2.11 and −13.96 pp, distinct from the headline means. Keep the existing estimator label and give the three rows’ meanings accurately without duplicating values.

- Verbatim quote: "Negative values indicate responses below the true base rate (gambler’s fallacy)."

### E07 · HARD · correct · supplement.txt Section C, Table S10, T1-04

The original-analysis column presents a bound as an observed BF where the authors reported none (p. 460). The saved anchor’s kind is a Sellke–Bayarri–Berger upper bound. Label it BF₁₀ ≤ 4.03 or show the original rank-test p instead. The actual reanalysis BF₁₀ is 0.56. The later paragraph gets this right.

- Verbatim quote: "BF₁₀ = 4.03"

### E08 · HARD · correct · supplement.txt Section C, Table S10, Experiment 2 baselines

T1-03 and T1-08 display the minority-only BF as the sole original comparator without identifying it. In T1-08 this puts 0.15 and 8.82 × 10¹³ against restricted **two-colour** results. The planned all-trial comparisons in `anchor.common` are 1,751.84 and 1.80 × 10¹¹, respectively. Identify the original cell and show the all-trial common comparator for restriction. Flag the reduction from 150 to 137 and 148 via S12. Do not imply a fixed-sample difference. Preserve the registered scores.

- Verbatim quote: "exp2a streak2plus"

### E09 · HARD · correct · supplement.txt Section C, Table S12

The sample and selected-trial columns appear to apply to the adjacent slopes. Every saved `trial_slope` uses 2,700 trials and 150 clusters, including singletons, even where the restricted participant analysis retains 137 or 148. Identify the two denominators and the reuse of observations in the table. The fixed-effects slope is an auxiliary analysis on all trials.

- Verbatim quote: "Trial slope (pp/step, 95% CI)"

### E10 · HARD · correct · manuscript.txt §4.5, final paragraph

The more negative restricted **means** are accurate against all-trial means using the same components, but the claim of strengthening is unsafe as a paired attribution. The 2a and 2b subsets change participants too. Moreover, the Experiment 3 all-trial BF₁₀ of 273.61 supported a difference, so it did not stay inconclusive. Describe the restricted pattern on its own terms and specify that the inconclusive results concern the Bayesian tests. S12 gives Wilcoxon p = .027 and .021 for 1a and 3.

- Verbatim quote: "strengthening evidence for the fallacy in Experiment 2a judgements and both choice experiments while leaving Experiment 1a (BF₀₁ = 1.32) and Experiment 3 (BF₁₀ = 1.16) non-discriminating"

### E11 · SOFT · correct · supplement.txt Section A, Table S5, T1-07

The description suggests continuity. The registered model includes a separate upper-arm indicator as well as the two slopes. Its fitted step is 1.02 pp. Specify the level change allowed at the rounded vertex, the participant random intercept and slopes, and the separate arm definitions. The reported opposite signs at 5 and uncertainty at 4 are supported.

- Verbatim quote: "replace the quadratic in streak length with two lines joined at a locked breakpoint"

### E12 · SOFT · correct · manuscript.txt §4.1, interpretation of colour preference

The decomposition identifies excess majority choices, consistent with maximising. It does not establish that participants followed a maximising strategy. In 2a the observed raw gap equals twice the estimated preference component by definition. Uncertainty concerns the population tendency and its explanation. Keep the reversal finding strong and distinguish descriptive preference from the strategy inferred from it.

- Verbatim quote: "so majority-colour maximising inflated the raw 40%-colour deficit while masking the 60%-colour fallacy."

### E13 · SOFT · correct · manuscript.txt §2, original measures and caveats

Define repetition once by linking the response to the last colour, including complementing a red rating after blue. The authors on p. 454 distinguish a proportion of choices from a judged probability. On p. 462 they discuss difficulty reporting beliefs accurately. The hidden default and absence of incentives are design observations, not the authors’ stated account on that page. Attribute those observations separately and keep the between-format contrast descriptive.

- Verbatim quote: "On p. 462, the authors noted that another belief-to-choice mapping might exist, unincentivised sliders might misrepresent internal beliefs, and MTurk workers might not generalise broadly."

### E14 · SOFT · correct · manuscript.txt §4.5, shape evidence

Xiang et al. call their positive curvature consistent with the plotted U (p. 458). The stronger claim that they established the shape from the sign alone overstates their wording. Distinguish the Bayesian slope intervals as credible intervals. The 93 trials count those strictly above five, while the upper arm includes 183 from five onwards.

- Verbatim quote: "Xiang et al. (2025) also inferred a U-shape over terminal streak length from a positive quadratic term"

### E15 · SOFT · add_minimal · supplement.txt Section A, Table S4 and decision hierarchy

S4 repeats the summaries in S3 in place of the original passages. Use the registered quote fields with the existing locators. The formal hierarchy omits the all-infeasible case under Untested and uses informal substitutes for the formal Fragile, Indeterminate and Robust outcomes. Match the calibration rubric. No observed claim label changes.

- Verbatim quote: "untested (no core leg)"

### E16 · SOFT · add_minimal · supplement.txt Section C, operational specifications

All scored comparisons are present, but the record omits several promised details. Give the sign and pp key for S10’s positive rank and median contrasts, a pointer to the two slopes behind its blank T1-07 estimates, and distinguish posterior intervals from sampling intervals. Specify the paired bootstrap threshold check, the orientation rule and unused fallback triggers, the half-scaled majority-response regression, exact-sequence indicators and the convergence limits. Complete the tie-lottery summaries and the T1-03 normality and preference outputs from the saved fields. A compact supplement-only key can cover the shared rules.

- Verbatim quote: "Table S 10 presents every comparison in every registered check alongside its saved estimate, route, and label."

### E17 · SOFT · correct · supplement.txt Section B, Table S9

The displayed “Exact” includes tolerance-only agreement, notably 21.514 versus 93.828 in the first threshold comparison. S8 partitions this correctly. Give S9 a short key explaining that the status includes stochastic tolerance, and clarify that zero missing fields in S7 concerns released records. The original trial-level slider and choice responses needed to check Xiang’s recoding are unavailable according to PATCHES.md.

- Verbatim quote: "thr1-bf10: BF10 of the Bayesian t test comparing observed point-prediction P(repeat) with the thresholding model’s P(repeat) derived from probability judgments, Experiment 1b vs model from Experiment 1a (50%)"

### E18 · SOFT · correct · supplement.txt Section D, T2-04

The ticket restricts the conclusion to reproducibility of the discrepancy and compatibility with simulation noise. Qualify the causal interpretation. The saved 95% Monte Carlo intervals for the two discrepancies are available here if needed.

- Verbatim quote: "confirming a random simulation tail fluctuation rather than a coding defect."

### E19 · SOFT · correct · supplement.txt Section E, Table S17

The first row describes an analysis as never run and says a design bound appeared in the report. The proposal was declined at registration, but the retrospective T2-03 directly tested removal. Distinguish pre-registration decisions from eventual execution with a pointer to Section D.

- Verbatim quote: "Design arithmetic fixes the outcome (about 1.8 such trials expected), so the check has no discriminating power; the bound is stated in the report without a run."

### E20 · SOFT · add_minimal · supplement.txt Section F, Table S19

Provider, model, effort and roles are present. Execution status is missing, so assigned future work such as the independent replay reads as a completed contribution. Distinguish scheduled and completed work using recorded stage status while keeping sponsor attestations separate.

- Verbatim quote: "Validation (cold clean-room replay)"

### E21 · SOFT · correct · supplement.txt Section A, Table S6

B1 repeats the claim that the sampling parameter was fixed throughout. Preserve the registration as history and add the factual qualification from E01 as a table note. B2’s opposite-prediction range also depends on the terminal colour. The disagreement region lies between 50% and the relevant 40% or 60% cutoff, with ties handled separately. Plain-text citations to Zhu, Simonsohn and Lind and Mehlum here lack entries in the standalone supplement bibliography, though all are verified in the main reference log. Resolve the citations locally.

- Verbatim quote: "The sampling rule is fixed at k = 5 and compared with the data by eye; only one cutoff model is tested statistically."

### E22 · SOFT · correct · manuscript.txt Table 2

The original-analysis column mixes published tests with estimates reconstructed for this report. Xiang et al. give the rank p on p. 460, but neither the −0.78 pp shift with interval nor the −1.53 pp pseudomedian there. Identify rerun estimates, distinguish the original 18-trial sample from the common support used for matching, and give the interval type. For the evidence key, BF₁₀ compares an alternative with the null even when its value is below one. A two-sided alternative gets its direction from the estimate.

- Verbatim quote: "Unadjusted: −0.78 [−1.94, −0.06]"

### E23 · SOFT · correct · manuscript.txt Figure 2 note

The markers and intervals agree with T1-01. The note leaves k undefined and calls the failed diagnostic a precision check, despite the bootstrap interval passing. Explain that k is the lead needed to stop sampling, and identify the failed simulation-mean comparison. The tick values are stopping leads, not fixed numbers of samples.

- Verbatim quote: "marks the setting that narrowly missed the registered simulation-precision check."

### E24 · SOFT · correct · manuscript.txt §3, scope of the reproduction

The count refers to prespecified focal targets. Other printed statistics include the regression intervals on p. 458, where the refit differs even aside from the apparent sign error. Limit the scope of “all” to the targeted values. The positive 10.24 endpoint looks like a missing minus sign, but the refitted −10.22 cannot recover the exact intended typesetting. Keep the separate minor issue out of the headline tally.

- Verbatim quote: "reproduced all 88 of 88 computable reported values within printed rounding intervals"

## Main-Text Cut Nominations

### E25 · CUT · SOFT · move_to_supplement · manuscript.txt §3 → Supplement B

The sub-print interval comparison and attribution already appear in B and D. Retain the recode outcome and proxy distinction in the article. Its notes also document use of codebooks, so remove the exclusivity claim about the source material.

- Verbatim quote: "One credible-interval bound in Experiment 2b’s 40% colour showed a minor Monte Carlo difference: recode −0.9428 versus printed −0.95 and original-code rerun −0.9502."

### E26 · CUT · SOFT · delete · manuscript.txt §4.1

This repeats the same participants’ evidence as corroboration without saying so. Section C already gives the trial-level estimates and their purpose. Delete the sentence.

- Verbatim quote: "Trial-level regressions adjusting for unequal cell counts corroborate both Experiment 2 fallacy components (Supplement Section C)."

### E27 · CUT · SOFT · delete · manuscript.txt §5, second paragraph

The paragraph repeats the numerical argument of §§4.2–4.4 and claims novelty more broadly than the three checked commentaries establish. Keep the credit to prior reanalyses and cut the inventory of findings.

- Verbatim quote: "Our results converge with prior reanalyses of Experiment 2 (Choi & DeKay, 2026; van den Berg et al., 2026) while adding three new findings."

### E28 · CUT · SOFT · delete · manuscript.txt §5.1

This duplicates the access disclosure and overstates the documented retrieval. Keep one precise account in Methods (E02), with the audit in E. Retain the discussion of reliance on automation and human oversight.

- Verbatim quote: "Here, an independent paper-only AI review retrieved released code and data during verification, requiring all of its suggestions to be quarantined as exploratory."

STATUS: ok
