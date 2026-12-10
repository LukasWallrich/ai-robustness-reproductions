# Round 1 editorial review

## 1. Abstract-only reading

The comparison concerns White respondents’ reactions to a multicultural versus a colourblind organisational statement. The historical survey trend and the explicit-exclusion experiment answer different questions. The abstract describes a native rerun, an independent recode and nine registered checks, with most computational targets recovered after relabelling. Its most consequential update is that respondents expected less belonging and more bias under multicultural framing on average. A previously unreported Study 4 scale points in the same direction. The survey trends and increased perceived valuing of group differences appear to survive reanalysis.

The size of the threat effect matters. The belonging estimate of 0.20 SD exceeds 0.179 at its centre, but its interval of 0.09 to 0.30 spans the margin. The bias-expectations interval spans it too. The abstract supports a directional shift more clearly than a shift exceeding the margin. The ideology result seems specific to bias expectations, and the abstract does not make clear which moderation contrast produced the Bayes factor change. It leaves inclusion, White valuing and other moderators unresolved because of sampling divergences. The abstract provides no separate reproduction outcome for explicit exclusion and gives little basis for generalising beyond the respondents, statements and anticipated outcomes studied.

## 2. Numbers, methods and operational specifications

The analysis code was written by the same model family as this reviewer (4A, GPT-6.2 Astra). I relied on the independent Step 4B code and results audit for executable correctness, convergence checks and independent reruns. I checked the prose, displayed estimates, contrast directions and verdicts against the frozen results. The issues below concern reporting. None requires changing a registered rating.

The official comparison covers 342 computable targets in native R, with full reproduction scope and zero restricted or unavailable source records. The absence of survey-design and Hispanic-origin fields limits population inference, although it does not render the extracted targets restricted. I independently counted 233 native estimates meeting printed precision or the printed inequality and 36 additional MCSE-toleranced matches. All nine checks completed. The results contain 55 deciding cells, 36 eligible and 19 infeasible. Both post-lock diagnostics were completed, and neither changes the official comparison or claim label.

### Findings

#### E01 · HARD · What crosses the threshold

**Location** — abstract.txt and manuscript.txt, Abstract, §§1, 4.1, 5 and Figure 1.

The pooled belonging estimate is +0.1974 SD with a 95% equal-tailed interval of [0.0915, 0.3023] (T1-03, cells.meta_belong.alternative). The random-slope interval [0.062, 0.326] also straddles 0.179. The authors used this value for design sensitivity (original PDF p. 75, fn. 18). The reproduction applied the registered rule that combines a positive interval with a point estimate at or beyond the margin. Preserve the failed no-increase claim on that rule, distinguish the point estimate from the interval and avoid presenting 0.179 as independently established workplace harm. Figure 1 extends the pooled line through the Study 4 row, whose own design reference was 0.161; its [0.147, 0.540] interval crosses that value as well.

- Verbatim quote: "Multicultural framing credibly reduced belonging (0.20, 95% CI [0.09, 0.30] SD) beyond that margin"

#### E02 · HARD · What was new in Study 4

**Location** — abstract.txt and manuscript.txt, Abstract, Table 2, Figure 1 and §4.1.

The original described all three identity-concerns items, reliability and correlations on accepted-manuscript PDF p. 43, fn. 12. The unpublished quantity was the between-policy contrast. T1-09 found a credible positive contrast and strong evidence (BF₁₀ = 34.19) as a separate outcome. Attribute the measure and rationale to the authors and the between-arm test to this reproduction. Also credit the authors’ explicit discussion of the credible pooled bias/belonging effects and their practical uncertainty on PDF p. 78, beyond their appearance in Table 9.

- Verbatim quote: "An unreported Study 4 identity-concerns scale showed strong threat evidence"

#### E03 · HARD · What the moderation models test

**Location** — manuscript.txt, Table 1, §§4.1–4.2 and 5; abstract.txt.

The full alternative frees an interaction on each response. It allows any pattern of magnitudes and does not require all four responses to move. Four free slopes do not impose a fixed fourfold numerical penalty. The mixture fixes three interactions to zero in each component and averages the four BF₁₀ values. T1-04 cells.mod_pol gives BF₀₁ 3,987 to 2.26, an inconclusive comparison under the registered thresholds. The bias-component slope is positive, +0.104 [0.030, 0.178], with only BF₁₀ = 1.60. Explain the changed hypothesis space, retain the large loss of null support, and limit the political inference to a conditional association with measured, largely post-treatment ideology. Do not imply that conservatism caused the response or that the mixture established moderation.

- Verbatim quote: "that null test required conservatism to moderate all four indicators simultaneously."

#### E04 · HARD · Scope of the threat inference

**Location** — abstract.txt and manuscript.txt, Abstract, §§4.1, 5 and 5.1.

The experiment randomised a particular bundled employment-and-cultural-valuation statement and elicited anticipated reactions from students and online respondents. Results do not identify an effect of generic diversity wording on employees across workplaces. T1-03 cells.meta_negaff allows increases beyond the design margin (−0.014 to +0.194), whereas meta_perf fits inside it (−0.044 to +0.168) on the common slope. Preserve these different findings in the takeaway. An interval spanning meaningful deterioration provides no assurance that coworker affect was unaffected. Social Impact should retain both the original-policy and AI-reproduction implications within this scope.

- Verbatim quote: "Generic multicultural statements cannot be treated as threat-free for White respondents."

#### E05 · HARD · Explicit exclusion is a positive result on a different comparison

**Location** — abstract.txt and manuscript.txt, Abstract, §§4.4 and 5.

The abstract attributes the result to the original but omits the reproduction outcome. T1-07 cells.s6_mcemc_documented gives BF₁₀ = 96.44 on the original pair (160), 53.96 on the documented pair (145) and 96.29 for race only. The entire wording package was assigned. There is strong evidence on both samples without a same-estimand core test (results/verdicts.json claims.C4). Credit the confirmation explicitly, distinguish it from the word “only” in the original abstract and from a causal claim about perceived exclusion. This comparison is from Study 6 alone.

- Verbatim quote: "heightened threat only under explicit exclusion in Study 6"

#### E06 · HARD · Keep the two valuing outcomes visible

**Location** — abstract.txt and manuscript.txt, Abstract, §§4.3 and 5.

T1-01 cells.meta_gdval and T1-05 cells.meta_gdval_rs support substantial perceived group valuing. Perceived minority valuing also increased in rescaled Study 4 and in two-stage pooling, but the required pooled Bayesian minority-valuing comparison failed diagnostics. That prevents a conclusion about the joint claim (results/verdicts.json claims.C3-B), independently of the separate White-valuing claim. The abstract reports only group valuing, and the Discussion can be read as settling both. Preserve the persuasive component evidence and identify which component and estimator leave the joint result open.

- Verbatim quote: "Experimentally, multicultural wording substantially raised perceived valuing of group differences even after rescaling Study 4, and perceived valuing of minorities’ differences rose cleanly in Study 4 and two-stage pooling."

#### E07 · HARD · Which models failed and what explains the failure

**Location** — manuscript.txt, §§2–3, 4.3 and 5; supplement.txt, C.

The registered comparisons requiring corrected pooled White inclusion/valuing remained ineligible. The native fits were not uniformly divergent: results/concordance.json values.t9_wval_b and t9_incl_b are Exact and the reproduced diagnostic flags are true. T1-03 reported.meta_wval.delivered_gate_pass is true while source_gate_pass is false. Mark a failed pair/cell separately from a failed individual fit. Persistent divergences are observed, and near-zero variances with a wide scale prior offer a plausible explanation; no registered isolation fit establishes that prior as the unique cause or shows another prior would fix it. Similarly confine the 0.174 maximum method gap to the T1-02 comparisons with both estimators, distinct from the 757 passing-fit non-intercept coefficients checked for interval agreement (judgements B9/B11).

- Verbatim quote: "Every pooled Bayesian model for White inclusion and White valuing failed MCMC convergence with persistent divergences even after high-precision refits."

#### E08 · HARD · Magnitude of agreement of the independent recode

**Location** — manuscript.txt, §3; supplement.txt, B.

The native split is correct: 233 of 342 meet printed rounding or the stated inequality, 36 additional values require MCSE tolerance. The clean-room result gets no corresponding outcome summary. The official paper_vs_recode counts are 130 within tolerance, 16 minor, 71 material, 125 failing comparison gates; anchor_vs_recode has 128 within tolerance, 107 material and 107 gate failures (results/concordance.json summary). State which experimental pattern or direction the recode recovered and distinguish this from numerical agreement. The 293/342 after T2-02 is diagnostic only. A method tag never changes a draw. For the 29 affected native targets, 24 newly meet tolerance, one is minor, four still fail. After retagging 40 native targets still fail gates, including the original 36 direct diagnostic failures.

- Verbatim quote: "An independent clean-room recode from the Methods text confirmed the experimental patterns while exposing Study 4’s scaling error and Study 5 and Study 6’s exclusions."

#### E09 · HARD · Age coding and the denominator of the numerical error

**Location** — manuscript.txt, §3; supplement.txt, D.

The near-zero number is the distance of each diagnostic fit from its own saved pipeline under matching age coding. The two pipelines actually give different values: lower-bound minus exclusion is −0.000291 SD/year² (paired 95% interval [−0.000515, −0.000066]) for adjusted support curvature and −0.000329 SD/year [−0.001168, 0.000510] for adjusted harm. T2-01 fields models and lower_endpoint_minus_excluded also specify the paired respondent-level sandwich intervals conditional on outcome scaling. Show the contrast, treatment order and interval method beside the retrospective attribution in D. The diagnostic identifies the computational source of the differences, not the respondents’ true ages.

- Verbatim quote: "adjusted-model differences between pipelines vanished completely (maximum difference below 3.8e-17)"

#### E10 · HARD · Native execution and what the original code actually did

**Location** — manuscript.txt, §§2–3; supplement.txt, B.

analysis/01_anchor/PATCHES.md records path changes to the source copies, but the native driver selects focal expressions, logs and continues past errors, skips unrelated fits and supplies certain paper targets omitted from the scripts. For example, early missingness tests referenced Year_c before assignment, Study 2 homogeneity checks preceded definition of Diversity.f, and the exporter reconstructed pairwise d in Studies 5–6. Distinguish native targeted execution from successful end-to-end script execution and state which issues affected focal values. The explicit release-era nuisance priors and replacement seed are registered-run conventions; native fitting retained the script's prior/seed arguments and pinned-library defaults. Nine of 250 calls had overflowing seeds; only four belonged to planned models (protocol/tier1_plan.md, common conventions).

- Verbatim quote: "Patching only file paths enabled native execution in pinned R 4.6.1"

#### E11 · HARD · What is verified about Study 4 scaling

**Location** — manuscript.txt, §§3, 4.3 and 5.1; supplement.txt, A–C.

T1-01 reported.unit_gate.study4 shows unit slope against source composites, a constant offset, and SDs from 0.869 to 2.287 on the all-record frame. It does not show the historical preprocessing expression. Supplement A gives 1.15–1.98 for the 13 columns, while §5.1 states missing parentheses as fact. The released values are shifted raw-unit scores, not necessarily within the original 1–7 range. The original pooled estimate 1.058 mixed units across studies, so its change to 0.738 is a numerical decrease of about 0.32, not an identified 0.32 SD of bias. Make the evidence for the error, its magnitude and the proposed mechanism consistent.

- Verbatim quote: "Study 4’s missing parentheses"

#### E12 · HARD · The comparison column changes meaning across rows

**Location** — manuscript.txt, §2 and Table 2; supplement.txt, A/C.

T1-03 cells.meta_belong uses identical corrected-basis draws on both sides (0.1974); Table 2 instead shows delivered vs corrected draws, 0.21 vs 0.20. Its BF₀₁ 104.31, 31.05 and 3,987 are corrected-basis registered references, not native original-code values (the printed omnibus BFs were 79.27, 23.36 and 1,872.98). The minority-valuing row joins the delivered estimate 0.30 to the two-stage result 0.26, whereas T1-05 cells.meta_mval_rs compares a divergent corrected reference 0.267 to the two-stage 0.265. Label the basis and whether the change is scoring, criterion, prior, estimator or outcome; otherwise the table suggests distinct fits where only the rule changed or attributes a bundled difference to one change. Flag the mixed-unit group-valuing reference.

- Verbatim quote: "Original-code rerun"

#### E13 · HARD · Decision statistics are missing or rounded away

**Location** — supplement.txt, C, Table 8; manuscript.txt, §2.

Table 8 prints BF₁₀ even for directional legs selected on a coefficient, interval and half-anchor benchmark, e.g. s4 mval and meta gdval. Several null-support rows display BF₁₀ = 0.00, and the harm trend's positive lower bound is displayed as 0.00 beside a holds label. Use the statistic that actually selected each label (including BF direction and threshold or estimate, interval and δ), sufficient precision and an explicitly failed reference when applicable. In §2, the directional rule requires a wholly positive interval and a point estimate at least half the anchor, not an interval required to reach or exceed half. Supplement A's hierarchy is substantially correct; C should let readers apply it.

- Verbatim quote: "BF₁₀ = 117121324589889002601760860297571250208768.00"

#### E14 · HARD · Which Study 6 contrast produced a positive inclusion coefficient

**Location** — manuscript.txt, §4.4; supplement.txt, B/C.

The positive 1.2616 [0.4658, 2.0574, approximately] is standard multicultural minus exclusive on a raw inclusion item. The higher-threat contrast uses exclusive minus standard. T1-07 reported.inclusion stores named contrast, estimate, lower.CL, upper.CL, adjusted p and df = 273 for a four-arm Tukey comparison on 277 participants; the BF uses the separate two-arm frame of 145. Identify the direction, unit, intervals/columns and samples so a reader can recover both signs. Likewise identify the actual 140-, 167- and 63-person frames and three-indicator pilot for the separate T1-08 AIM comparison, where the exclusions frame uses Master_Outlier alone.

- Verbatim quote: "alongside lower perceived White inclusion (1.26, 95% CI [0.47, 2.06] raw points, p < .001)."

#### E15 · HARD · Eligibility, outcome availability and denominators

**Location** — manuscript.txt, §§2–3 and Transparency; supplement.txt, B/C.

The original Study 6 contributed an inclusion comparison and group-valuing information, not White/minority-differences-valued observations to the corresponding pooled models. The audit §2.2 lists inclusion k=5/n=960, White/minority valuing k=4/n=801 (4, 5, 6p, 7), general group valuing k=7/n=1,414. Four-indicator threat uses 1,354 records from six studies because 6p lacks performance expectations, whereas 1,998 is the seven-sheet pre-filter total. The pooled models retain quality failures excluded in individual-study results (anchor PATCHES.md). Distinguish the printed per-response/moderator N from complete-case fitted N (e.g. ideology printed 1,415, available on three outcomes 1,408, joint n=1,352). Include enough sample and missingness detail to reproduce these differences without attributing the five printed count mismatches to a proven cause.

- Verbatim quote: "Studies 4–6 also measured single-item White inclusion, single-item valuing of Whites’ differences, a three-item valuing of minorities’ differences composite, and perceived valuing of group differences on 1–7 scales"

#### E16 · HARD · Scoring and interval construction across pipelines

**Location** — supplement.txt, B/C; manuscript.txt, §3.

The B ledger places native, recoded and paper interval endpoints alongside one another without explaining how to reconstruct the columns. Native/script summaries are posterior means, SDs and 2.5%/97.5% quantiles even when a target is labelled HDI. The clean-room recode uses a shortest 95% interval (coda::HPDinterval), recomputes study z-scores on specified post-exclusion frames, and uses five bridge repetitions. The Tier 1 closest-interval check uses its registered HDI comparison and ten bridge repetitions. State what was computed for each pipeline, how supplied composites and reverse directions were used (paired raw/reverse scores sum to 8), and where item-level historical scoring is unverifiable. T1-09 standardises the complete three-item mean using all eligible nonmissing values on the chosen all-record frame *before* the Race == 8 analysis filter; Supplement C's parenthesis obscures that order. Evidence in analysis/01_anchor/PATCHES.md, analysis/02_recode/RECODE_NOTES.md and analysis/03_tier1/data.R.

- Verbatim quote: "T1-09 averaged Concerns_1 to Concerns_3 (1–7, complete cases on Race == 8), standardised on the locked Study 4 frame of T1-01"

#### E17 · HARD · Diagnostic fallbacks and the scope of the check

**Location** — manuscript.txt, §2; supplement.txt, C.

The locked plan distinguishes sampler failure (F1 after a completed fit) from excessive range of ten bridge log marginal likelihoods (first try warp3 on the same draws, then F1 and normal bridge sampling). BF₁₀ is derived from the difference of model-specific median log marginal likelihoods. T1-03 used no new fits, so its two infeasible cells inherited the reference diagnostics. T1-05's minority-valuing REML alternative succeeded although its comparison remained infeasible; specify the registered two-stage fallback versus the ordinary cross-checks. Report distinct routes and causes rather than inferring that each of 19 cells ran and failed every model. Supplement C also understates the QR check: audit §4 reports maximum absolute gradient difference 2.342 × 10⁻¹¹ for the single-indicator model, above its claimed 2 × 10⁻¹¹ bound.

- Verbatim quote: "All 19 infeasible cells"

#### E18 · HARD · Numerical attributions versus gate attributions

**Location** — supplement.txt, B, Table 7; manuscript.txt, §3.

The ledger joins causes from different comparisons in one unlabelled column. For meta_incl_bf01_text, for example, T2-02 isolates a paper-vs-native method-label difference; the recode also has failed sampler diagnostics. results/concordance.json stores paper_vs_anchor, paper_vs_recode and anchor_vs_recode separately, and the last comparison is absent as a labelled column. A convergence gate explains an eligibility decision, not the source of any numerical gap. Link each explanation and its certainty to the comparison it actually tests. Also distinguish generic target metadata bayes_factor from the historical Methods’ specific claim about Savage–Dickey; T2-02 is a metadata-only experiment.

- Verbatim quote: "Attributed cause"

#### E19 · HARD · Review access, contribution status and provenance

**Location** — manuscript.txt, §2; supplement.txt, E/F and AI Authorship statement.

All nine checks carry blinding=outcome_blind in protocol/checks.json; none is prior_informed. The planners had prior-knowledge notes and could see published outcomes. ReviScope's paper-only remit had a documented exception: one verification session read the original Study 1 script, six data-aware candidates were quarantined, and some review stages did not finish (protocol/external_candidates.md, postlock_external_candidates.md, tier2_tickets.md). E correctly gives the contamination numbers, but its opening and the main paper assert an unrestricted paper-only review. Carry the actual boundary into the summary and identify PX-01–PX-06 as post-lock qualifications only. Section F's model/role/CRediT grid covers the planned stages, but §Statements claims completed cold replay during the still-active accuracy review. Distinguish assigned and completed roles, and include the tool-log auditor's contribution if separate from the named verifier.

- Verbatim quote: "An independent online paper-only review was executed using ReviScope (version 0.5.0a1, profile social_psychology) on the manuscript and supplement PDFs alone"

#### E20 · SOFT · Prior work and exact locators

**Location** — manuscript.txt, Introduction and §2; supplement.txt, E.

Original abstract attribution matches accepted-manuscript PDF p. 4. The note explaining the PDF/journal distinction occurs after the first locators to Tables 9 and 3. Place it at first use. The prior search appropriately distinguishes the 2024 measurement paper and 2022 framework; the inventory also identified Ballinger's 2018 thesis on the same comparison with unknown sample overlap. A short supplement acknowledgement can make the scope of the novelty search more transparent without counting the thesis as independent evidence.

- Verbatim quote: "Our prior-knowledge search found no published correction, direct replication, or computational reanalysis"

#### E21 · SOFT · What the survey time comparisons show

**Location** — manuscript.txt, §4.5; supplement.txt, C/D.

The two annual slopes and their Kenward–Roger intervals match T1-06; the signed raw-wave means and t-based bars in Figure 2 also match. The reported decade interval, however, is a Welch endpoint difference of independent 2018 and 2008 respondents, not ten times the fitted slope (T1-06 reported.*.endpoint_difference and analysis/03_tier1/T1-06.R). Label the estimator. Intermediate support means fluctuate (2012 −0.024 vs 2014 −0.069); no test established a flat early period. The omnibus party-by-time test (B12, F(2,6246)=16.61) was anticipated as a reproduction-audit issue before unsealing, not a tenth registered check or a PX result; it identifies differences in trajectories, not which groups changed most.

- Verbatim quote: "preferential-hiring support stayed flat from −0.11 SD in 2008 to −0.07 SD in 2014"

#### E22 · SOFT · Ranges need a stated basis

**Location** — supplement.txt, A/C; manuscript.txt, §§4.2–4.3.

The frozen C3-A scope quotes 42%–62% ceiling responses; the observed Study 4–5 arm-by-item proportions in T1-03 reported.ceilings range from 43.0% to 64.4%. Distinguish the planning numbers from the observed values without editing the locked scorecard. For Study 7 the largest order point estimate is 0.10084 SD [−0.121, 0.323] (T1-04 reported.timing.study7_counterbalance.pol.order); “within 0.10” only holds approximately at displayed precision and the interval does not bound the order effect that tightly.

- Verbatim quote: "all order differences within 0.10 SD"

#### E23 · SOFT · Reader-facing methods and references

**Location** — manuscript.txt, Methods Table 1, §3 and Statements.

Table 1 imports ledger IDs, raw variables, formulas, fallback conventions and directional hypotheses as settled facts. Explain the assumption and scientific reason for each check in plain language, leaving the exact implementation in C. The authorship statement and Social Impact cover the required topics. The Transparency statement also asserts use of StaRT without identifying the reporting guidance in either bibliography or review/reference_check.json. Identify a verified source for that reporting claim or qualify it. The cited Stevens et al. paper is conceptual; separate a theoretical explanation from experimental evidence in the Introduction.

- Verbatim quote: "This robustness reproduction of Ballinger & Crocker (2021) follows the StaRT reporting guidance."

#### E24 · HARD · What the alternative priors support

**Location** — manuscript.txt, §§4.1, 4.3; supplement.txt, C.

At SD 0.524 the pooled BF₀₁ = 8.96 and Study 4 BF₀₁ = 3.11 both still favour the null; Study 6 is just above the strong threshold at 10.07. SD 0.25 gives BF₀₁ = 0.45 and 0.75 for the *unconstrained*, two-sided model with four free slopes. A BF under one there favours allowing effects in either direction, not a directional increase. The separate all-positive test gives BF₁₀ = 2.97 and 1.52, below the moderate threshold of 3. The field scale and original scale are both judged defensible (B2). Keep the exact common thresholds, direction tested, and distinction between a changed primary evidential category and a stress test in interpreting T1-02 cells and reported.{s4_threat,meta_threat,s6_threat}.

- Verbatim quote: "Bayes factors flip towards increased threat in Study 4 (BF₀₁ = 0.45) and the meta-analysis (BF₀₁ = 0.75)."

#### E25 · SOFT · Separate original wording from operational interpretations

**Location** — supplement.txt, A, Tables 3 and 5; manuscript.txt, §3.

Table 3 gives operational paraphrases linked to p. 4, including the hiring items and indicator-specific definitions, in place of the original wording. The original abstract makes broader claims and says an exclusive policy was the only one that threatened Whites. C4 tests a narrower positive comparison. Keep the original short excerpts, their locations and the operational claim distinguishable (intake/claims.md and protocol/checks.json claims/secondary_claims). Table 5 correctly lists each shared choice once: three Errors, one Inferior and eight Equally defensible in review/judgements.json. Treat missing population fields and method-description mismatches distinctly from the three verified implementation errors.

- Verbatim quote: "What was claimed"

#### E26 · HARD · Where to recover promised secondary estimates and uncertainty

**Location** — supplement.txt, C, registered outputs.

Table 8 covers the 55 deciding cells, not all the reported outputs of the nine checks. For example, T1-03 reported contains indicator-by-study estimates and alternative margins (the pilot margin is explicitly unavailable); T1-04 reported.timing contains the policy and order contrasts with intervals; T1-08 and T1-09 include auxiliary estimates outside the grid. The minimal reference to Section C in Table 2 implies that the reader can find them there. Give comprehensible access to those outputs, their exact field paths, definitions, interval construction, and gate flags, or supply the relevant displays. Be clear which are diagnostic, unavailable or ineligible for inference. This requires reporting existing saved values, not a new fit.

- Verbatim quote: "Full results across all registered comparisons appear in Supplement Section C."

## 3. Claim spine across the title, abstract, Results and Discussion

The title's focus on anticipated bias and reduced belonging is supported. Its population and hypothetical policy comparison are implicit. The title need not enumerate the other five claims. The table compares each focal claim with the paper's substantive takeaway. Formal labels and rule precedence follow results/verdicts.json and the Step 4B hand check.

| Claim and registered rating | Strongest supported conclusion | Alignment across the paper |
|---|---|---|
| C1 · Qualified | In six unweighted White GSS respondent samples, support for preferential hiring/promotion of Black people increased by 0.026 SD/year (95% CI 0.008 to 0.044) and perceived job harm to Whites declined by 0.013 SD/year (0.003 to 0.023 decline) under wave-level inference. | Abstract, §4.5 and Discussion retain both trends. The single core check held, with national and construct scope unresolved. Demographic-adjusted support curvature and the auxiliary joint party test answer separate questions. |
| C2 · Fragile | The tested multicultural statement raised expected bias and reduced anticipated belonging on average. The latter point estimate crosses the original design benchmark with substantial posterior uncertainty on either side. Omnibus null evidence survives rescaling and random slopes but weakens with a narrower prior. | The title names the two supported effects. The abstract, Results and Discussion overstate certainty about magnitude. The equally defensible one-sided check failed on belonging; the Study 4 concerns result is corroboration on a distinct outcome. |
| C3-A · Indeterminate | Available single-study evidence is mixed, and the registered pooled Bayesian fits cannot establish that the wording preserved White inclusion or White valuing. Two-stage intervals permit losses and gains (−0.35 to +0.19 and −0.29 to +0.33 SD). | The abstract and §4.3 generally give the appropriate uncertainty. Restrict the failure statement to the relevant fits in the Discussion as well. Four indeterminate core legs include the required scaling correction. Separate absolute ratings cannot establish a perceived trade-off or its absence. |
| C3-B · Indeterminate | Participants perceived substantially greater valuing of group differences (corrected pooled +0.738 SD, 95% credible interval 0.635 to 0.840). Minority valuing rose in Study 4 and in the two-stage synthesis, but the registered pooled Bayesian comparison for that outcome remained unresolved. | §4.3 comes closest. The abstract omits the minority-valuing limitation and the Discussion compresses the joint conclusion. Both core legs needed all their component outcomes; the successful two-stage alternative lacked an eligible benchmark. |
| C4 · Untested on the original estimand | In Study 6, explicitly restrictive versus standard multicultural wording yielded strong evidence for greater threat on the scripted and documented samples, and the restrictive arm reported lower White inclusion. The effect belongs to the assigned wording package. | §4.4 reports both BFs and the post-assignment exclusion qualification. The abstract gives only the original result; the Discussion refers to Studies 5 and 6 as if both tested explicit exclusion. No same-estimand core leg tested this claim. |
| C5 · Indeterminate | Allowing an interaction on just one indicator reduced political-ideology null support to BF₀₁ = 2.26. Bias expectations had a positive interaction coefficient, and the mixture did not decisively support either hypothesis. The remaining comparisons do not establish invariance across all four moderators. | §§4.2 and 5 give the drop but overstate what the original model required and what the replacement established. The calibrated full alternative still gives BF₀₁ = 307.81 for ideology; ethnic identification passes under rescaling. Need to belong and coworker race remain unresolved. All three core legs were indeterminate. |

The secondary AIM result has a different scope again. Correcting its contrast width lowers Study 6 null support to 5.95 on the exclusions frame and 1.76 overall. Study 6p retains strong support (29.42). The Study 4 status-threat mixture gives 5.64, and the identity-concerns policy comparison gives BF₀₁ ≈ 0.029. None changes a core rating.

## 4. Fairness and attribution

The accepted manuscript abstract on PDF p. 4 supports the five headline attributions, with inclusion/valuing split for evaluation. Its Results on pp. 47, 77–78 explicitly report credible individual-indicator changes alongside the omnibus result. The reproduction's contribution is the registered comparison of decision rules, priors and outcome definitions. The caution about practical significance, acknowledged design sensitivity, sample composition and vignette limitations should travel with the original authors' interpretation. The underlying inventories establish no published correction, direct independent replication or computational reanalysis in their search. The material contains no grounds for an inference about intent or misconduct.

All nine registered checks were outcome-blind in the protocol sense. The six PX candidates addressed survey design, construct coverage, period/cohort ambiguity, bundled policy cues, shared company impressions and the exclusive-statement mechanism. Their post-lock triage qualified scope only. No prior-informed check or PX item drove a label. The scorecard counts a shared method choice once across claims. For unresolved recode differences, multiple changes to rows, units, priors, interval algorithm and draws preclude assigning a single cause without an isolation comparison.

## 5. Coverage, references and files opened

Supplement A records the lock, decision rules, six claim ratings and choice ledger. B supplies target-level concordance and sample counts. C gives the deciding cells and two-stage estimates. D reports both retrospective diagnostics. E documents review provenance and dissent. F gives a model-specific CRediT table and software versions. All six sections are cited in the main paper. Both Social Impact topics are present. The reference ledger marks all 21 entries verified. I checked the titles returned by the DOI resolver for the 17 distinct DOIs actually printed across the two snapshots. The ledger supplies the non-DOI sources for Jeffreys and the GSS. The reporting-guidance attribution is addressed in E23. The automated prose audit recorded zero hard failures and zero soft findings, 4,731 rendered main words including tables, a mean of 22.1 words per sentence and 5.1% over 35 words. Those metrics do not assess the scientific distinctions above.

**Files opened.** Paths below are relative to the study unless otherwise indicated. Section 1 was written and saved after reading only the abstract. I then opened the following materials.

- Snapshots and PDFs: `review/editorial/abstract.txt`, `review/editorial/manuscript.txt`, `review/editorial/supplement.txt`, `intake/paper.pdf`, `manuscript/rendered/manuscript.pdf`, `manuscript/rendered/supplement.pdf`, `manuscript/rendered/manuscript_with_supplement.pdf` (merged PDF metadata).
- Registration, original claims and governance: `intake/claims.md`, `intake/prior_knowledge.md`, `protocol/tier1_plan.md`, `protocol/checks.json`, `protocol/tier2_tickets.md`, `protocol/external_candidates.md`, `protocol/postlock_external_candidates.md`, `provenance/packets/6A.json`.
- Audits and results: `review/step4_code_audit.md`, `review/verdicts.md`, `review/judgements.json`, `review/reference_check.json`, `results/verdicts.json`, `results/concordance.json`, `results/prose_audit.json`, all nine `results/tier1/T1-01.json` through `T1-09.json`, and `results/tier2/T2-01.json` and `T2-02.json`.
- Implementation and display details consulted for interpretation: `analysis/01_anchor/PATCHES.md`, `analysis/02_recode/RECODE_NOTES.md`, `analysis/03_tier1/data.R`, `analysis/03_tier1/io.R`, `analysis/03_tier1/T1-06.R`, `analysis/04_tier2/T2-01.R`, `analysis/04_tier2/concordance_causes.yaml`, `analysis/05_figures/threat.R`, `analysis/05_figures/waves.R`, `manuscript/manuscript.qmd`, `manuscript/setup.R`, `manuscript/quarto_helpers.R`.
- Repository guidance and verification: `scripts/packets.json`, `scripts/review_text.py`, `rubrics/style_and_editorial.md`, `rubrics/verdict_calibration.md` (repository root), the two requested global instruction files (`common.md`, `box.md`) and Lukas's `academic/wallrich_academic_style_guide.md`. The review file was reopened for verification.

STATUS: ok
