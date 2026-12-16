# Round 1 editorial review

## 1. What I took away on one reading of the abstract

People read scenarios about an organisation handing a decision to a person, a conventional program or a learning system working on its own. They judged whether doing so was morally acceptable. The researchers also varied the organisation’s standing and how the decision maker was introduced.

The original calculations could be repeated. Across different ways of analysing the ratings, people preferred the human option to the autonomous system, though much less so when the decision maker discriminated. A prestigious employer helped the automated option in the stories people saw. The evidence was less clear about whether that would hold in other stories, because many ratings drew on the same wording. The study could neither establish that the two computer options were interchangeable nor rule out an effect of how they were named. And the human advantage might partly reflect other clues in the descriptions.

I guessed that the discrimination comparison involved otherwise similar decisions with and without biased performance. I also inferred that the analyses varied how much independent information repeated ratings of the same story supplied. I could not tell whose names changed or exactly which cues travelled together.

## 2. What the evidence supports

The title gets the two main directions right, though “AI ranking” could be mistaken for a ranking of the AI itself. The abstract conveyed the main question, reproduction, scope of the ranking result and limits of the null claims. My first-reading guess about bias was wrong for the two numbers it pairs. That is the main correction. No additional abstract result is needed.

### Strongest supported claims and comparison with the article (M1, M3, M8)

All four claims concern judgements of **using** an agent in the three hypothetical tasks by the same German-speaking Prolific sample. The alternative analyses reuse these ratings. They provide sensitivity evidence, with no independent replication.

| Claim | Strongest supported inference | Comparison with Results and Discussion |
|---|---|---|
| C1 · Qualified | Schenk et al.’s human advantage survives both primary reanalyses, first exposure and all eight modelled performance combinations, with a roughly one-point reduction under bias at fixed outcome and transparency, but autonomy wording and personalisation travel with the agent. | §§4.3 and 4.5 support both the positive sign and variable magnitude. §5 wrongly attaches the entire best-to-worst change to bias. The design limit remains essential. |
| C2 · Qualified | For these texts, using AI at a top-ranked organisation gained about 0.20 points under the authors’ model, while modelling shared profiles and decks gave 0.19 [−0.05, 0.42], leaving generalisation uncertain and the meaning of the ranking cue unresolved. | §§4.1 and 5 preserve this distinction. The ordinal check contributes no eligible evidence. The CR2 interval uses the original fit, while the other wider interval comes from a refit. |
| C3 · Untested | The program averaged slightly below AI (−0.06), with no detected difference and a comparatively tight respondent-only interval [−0.18, 0.05] that widens to [−0.24, 0.11] for shared texts, leaving practical equivalence open. | §4.2 correctly distinguishes precision from equivalence. §5 uses evidence about names to explain uncertainty about programs. Neither a shared perceived category nor equal status follows. |
| C4 · Untested | For AI, neither Paul versus Claudia (−0.05 [−0.28, 0.17]) nor their mean versus the serial number (0.10 [−0.08, 0.27]) detected a difference, but both intervals allow differences as large in magnitude as the ranking estimate and neither establishes equivalence. | §4.2 and Table 2 correctly use the two AI contrasts. The pooled-name comparison extends the original pairwise tests. §5 confuses the observed non-significance with the unestablished absence of an effect. One example per name limits interpretation. |

### Verification and boundaries (M2–M8)

- **Reproduction.** The native, unpatched R run covers all 27 computable targets. The 26 printed matches require no extra Monte Carlo allowance. The unresolved 3,648 on p. 1000 conflicts with 578 × 6 and Table 3 on p. 1003. The recode has 25 printed matches, the same count discrepancy and one small framing-test deviation. S8 and S9 distinguish method-identifier mismatches from convergence failure. C1–C4 counts and labels match the saved verdicts.
- **Estimates and exhibits.** I checked both figures against the saved estimates and intervals and compared all 12 Table 2 rows, 27 S9 targets, 30 S10 comparisons across 16 legs and 30 displayed S11 estimate, interval and p-value rows with the outputs. The main displays agree at their precision. Table 1 covers all eight checks with the three primary roles correctly assigned. Figure 2 plots ordinary intervals. All eight adjusted lower limits also exceed zero, the smallest about 0.11. The 1–7 contrasts, latent log odds, F tests and AIC differences stay distinct. Results start on PDF p. 3. No clipping was apparent. Combined PDF page text matches the two standalone PDFs in order.
- **Secondary claims.** The two ML comparisons give +0.32 and +3.01 for adding ranking interactions to different models. The pooled test (F = 0.49, p = .610) leaves equality open. All three human-versus-performance ordering intervals include zero. All three AI performance-minus-ranking intervals remain positive after adjustment. Combined performance exceeds combined status by 1.21 [0.98, 1.45] for the fielded changes. These extend the point comparisons on pp. 1002, 1005–1006 and 1008. The descriptive half-estimate and width rules stay in A. No equivalence margin, Bayes factor or bootstrap was used.
- **Diagnostics and provenance.** The alternative optimiser succeeded for shared-text AI ranking. The ordinal gradient criterion is stated before use and failed for one quadrature and four fallback fits. Its estimates remain diagnostic only. T2-01 is the sole retrospective ticket, identified in B and D, with no change to registered verdicts. The external review was partial, with ten pre-lock candidates, no post-lock candidates and no documented exposure to analysis contents in the external review. Human sign-off remains visibly pending.
- **Audit limits.** This model family wrote the registered analysis code. I relied on the independent Step 4B audit for code correctness and rerun verification. I checked the reporting against saved outputs. All 19 distinct rendered reference DOIs have verified entries in the supplied reference check. The dashboard has no hard failures or scraping alert. The two advisories concern supplementary terminology, with no discrepancy in formal claim labels. The 6A packet excludes report helpers, the access logs and permission correspondence. I cannot independently certify binding implementation, tool-call counts or personal permission from these snapshots.

## 3. Findings

### E01 · HARD · correct · review/editorial/abstract.txt — Abstract

The comparison changes three features at once. In T1-03 the positive, transparent comparison is 1.81 without bias and 0.84 with bias. The negative, opaque pair is 1.43 and 0.46. The matched reduction is 0.97 points. Use one matched pair or attribute the extremes to the full change in conduct. Limit “every model” to models estimating this contrast. The ordinal model, for example, contains only AI.

- Verbatim quote: "Across eight pre-registered reanalyses, named humans stayed more acceptable than unsupervised AI in every model, yet discriminatory bias shrank that lead from 1.81 to 0.46 points on the 7-point acceptability scale."

### E02 · HARD · correct · review/editorial/manuscript.txt — §5, opening paragraph

The three-quarter reduction compares the extremes in Figure 2. The fitted bias interaction is −0.9664 at each fixed outcome and transparency combination. The sign survives even the least favourable case. Preserve that finding and distinguish a change in size from a reversal or disappearance. Treat a stricter fairness standard as a possible explanation. The study measured ratings of deployment.

- Verbatim quote: "When a human discriminates against people with a migration background, respondents penalise the human far more harshly than a biased AI, collapsing the human advantage by almost three-quarters."

### E03 · HARD · correct · review/editorial/manuscript.txt — §5, second paragraph

Non-significance is observed. What remains open is whether the differences are negligible. The AI naming intervals cannot answer the program comparison. Give the program result its own evidential basis, preserving its greater precision under respondent-only errors, and apply the missing margin to both claims.

- Verbatim quote: "Likewise, the absence of significant differences between self-learning AI and simple programs, or across human names and serial numbers, remains unestablished because AI-only naming intervals still admit effects matching the organisational ranking estimate."

### E04 · HARD · correct · review/editorial/manuscript.txt — §4.2, power

Table 3’s human model has 15 slopes. The authors call it slightly underpowered (p. 1001). T1-02 gives .796 for 15 slopes, .770 for a hypothetical 17 and .991 for one. The plan’s X-08 disposition confirms that the original calculation is unavailable. A numerical match cannot identify what the authors ran. Retain the conclusion that the paper supplies no single-contrast equivalence margin. Keep any reconstructed power grid in C.

- Verbatim quote: "Although the authors cited adequate power for f² = 0.02 with human-model power of 0.77 (p. 1001), our check shows that figure reflects an omnibus test of all 17 model slopes (0.770 at n = 945, versus 0.991 for one contrast)."

### E05 · HARD · correct · review/editorial/manuscript.txt — §4.1, shared texts

“Unchanged” follows the 0.19 refit. T1-01 applies CR2 to the original 0.20 fit [−0.10, 0.50]. It is a parallel sensitivity analysis. Attribute the other interval to the profile/deck refit with its degrees-of-freedom change. Neither comparison isolates profile variance alone.

- Verbatim quote: "Computing deck-clustered CR2 standard errors (Pustejovsky & Tipton, 2018) on the unchanged point estimate widened the interval further (p = .174)."

### E06 · HARD · correct · review/editorial/manuscript.txt — §4.5, opening range

The registered HC2 first-vignette sensitivity has lower bound 0.7818 (T1-04, S11), or 0.78 at article precision. The main first-vignette CR2 bound rounds to 0.79. Restrict the stated range to the displayed specifications or drop the universal lower-bound claim. The substantive conclusion holds.

- Verbatim quote: "with lower 95% bounds never falling below 0.79"

### E07 · HARD · correct · review/editorial/manuscript.txt — §3, imputation

Page 1001 reports multiple imputation and checks. The row-level implementation comes from the script (plan T1-06, screened R lines 35–49). T1-06 simultaneously drops all seven control terms and one missing rating. It shows that the conclusions survive dispensing with those controls, without isolating the effect of repairing imputation alone. Keep the actor and the joint change clear. The 559 and 17 counts agree with the per-imputation records.

- Verbatim quote: "Dropping all seven respondent controls on observed data confirmed that this error was immaterial to focal estimates."

### E08 · SOFT · add_minimal · review/editorial/manuscript.txt — §4.3, original evidence

Table 3 already shows separate bias slopes of −1.74 for humans and −0.77 for AI (p. 1003). Credit the visible pattern. The contribution is the common interaction model and its eight adjusted comparisons. Their shared bias decrement follows from the two-way specification, so they do not independently establish a constant penalty across contexts.

- Verbatim quote: "Allowing every vignette dimension to vary by agent reveals a pronounced asymmetry"

### E09 · SOFT · correct · review/editorial/manuscript.txt — §4.2, opening attribution

The authors called the ranking effect highly consistent and preferred the simpler model after two non-significant interactions and the AIC comparison (pp. 1005, 1009). “Identically” strengthens their claim. Preserve the distinction between their consistency interpretation and the stricter equality question tested here.

- Verbatim quote: "organisational ranking operated identically across agent types"

### E10 · SOFT · add_minimal · review/editorial/manuscript.txt — §4.5, first exposure

The authors already examined position interactions and response time (p. 1001). Credit the earlier order check when explaining why restricting to the first rating adds information. It rules out needing a preceding rating for the advantage to appear, without establishing that carryover never contributes later.

- Verbatim quote: "The preference is not an artefact of side-by-side comparison across six vignettes."

### E11 · SOFT · correct · review/editorial/manuscript.txt — §5, design limits

The paper reports cognitive pretests (p. 999), discusses competence and resources (pp. 1006–1007), and considers weak gender attribution (p. 1008). The release lacks the full questionnaire and pretest records. Distinguish checks that are undocumented or unavailable from checks known never to have occurred. Page 998 establishes the surname. Attribute occupational wording to the available examples, without claiming that page documents a professional title in every German text.

- Verbatim quote: "the study lacked manipulation checks to verify whether respondents read third-party rankings as status rather than competence or resources"

### E12 · SOFT · correct · review/editorial/manuscript.txt — Table 2 note

With the prose covered, the last row does not identify its components, and the first-vignette row lacks the name of its estimator. The totals use the all-agent ranking coefficient (0.30), distinct from the AI-only 0.20. Define the signed sums and identify the first-rating OLS comparison in the note. The pooled differences and p-values themselves check out.

- Verbatim quote: "Combined performance minus combined status"

### E13 · SOFT · correct · review/editorial/manuscript.txt — §2, registration disclosure

The planning record already contained data-derived summaries, including rating shares, missingness and the within-person imputation counts (plan T1-05 and T1-06). Distinguish the planners’ access to screened summaries from running analyses on raw observations. The evidence does not show a blinding breach. A pointer here to Supplement E would also cover the only uncited section and locate the partial external review.

- Verbatim quote: "An automated multi-model AI pipeline planned, executed, audited, and drafted this reproduction without viewing study data prior to registration on 2026-12-14"

### E14 · SOFT · correct · review/editorial/supplement.txt — A, Table S4

All eight rows use the registered paraphrases. The source quotations are separate fields in checks.json. Use those quotations with the existing PDF locators to meet the verbatim-claims requirement. Keep the interpretation and combination rule distinct from the authors’ words.

- Verbatim quote: "Table S4: Focal and secondary claims from Schenk et al. (2024), PDF page locations, and combination logic."

### E15 · SOFT · correct · review/editorial/supplement.txt — A, Table S6

The Alternative column reproduces check summaries and leaves B3 and B4 blank despite specified alternatives in checks.json. Use each choice’s own alternative. The B3 shorthand also obscures the male-versus-serial post-hoc test (p. 1002). The missing comparison is the pooled names versus serial number. For B9 clarify that the original experiment was unregistered, whereas T1-07 was registered for this reproduction.

- Verbatim quote: "H3 on anthropomorphic framing tested as serial number against the female name only"

### E16 · SOFT · add_minimal · review/editorial/supplement.txt — C, operational specifications

S5 gives only the short change descriptions despite the claim of a complete verbatim specification. The plan and checks.json contain additional specifications needed to implement them. Supply the common model and reference coding, the two-way interaction formula with the empty human-by-serial term excluded, contrast weights, the ordinal population averaging step, the profile-relative speed calculation and the gate conditions and actions for unused fallbacks. Distinguish the pooled degrees of freedom (109.1 and 37.8) from the per-fit Satterthwaite ranges. These details can sit in one compact specification appendix here.

- Verbatim quote: "Fallbacks F-singular and F-cr2 were not triggered."

### E17 · SOFT · add_minimal · review/editorial/supplement.txt — C, Table S11

S10 covers all decision rows. S11 promises every auxiliary comparison but presents a selection. Complete the record from the existing result fields, grouped by check.

- T1-01/02 lack per-imputation variance summaries and df ranges, the crossed absence intervals with benchmark results and the two additional M1 pairwise framing comparisons.
- T1-03 lacks six intermediate human–program contrasts, the ranking-slope differences with intervals, the original and recoded M5 terms and the eight Bonferroni intervals cited by Figure 2. The lowest adjusted lower bound belongs to the negative, opaque, biased case.
- T1-04 lacks both first-exposure program contrasts. T1-05 lacks category shares by ranking. T1-06 supplies only the 95% absence intervals and totals for within-person variation.
- T1-07 shows separate exclusions only for ranking. The three other contrasts under each exclusion, the screened 90% intervals and benchmark results, and flag counts by deck are missing. T1-08 omits the signed components and the three adjusted human-ordering intervals.

For the 90% comparisons, distinguish an interval extending past a bound from lying wholly outside it. Use the saved fields, keeping the diagnostic estimates separate from eligible results.

- Verbatim quote: "Table S11 reports every auxiliary comparison specified in the registered plan without decision weight"

### E18 · HARD · correct · review/editorial/supplement.txt — D, opening diagnostic

The same p-value is assigned to two tests. T2-01 and S13 give p = .4943 with the authors’ imputations and .4922 with fresh imputations. The paper gives only p > .1 (p. 1002). Retain the retrospective designation and the shared inference. The exact values already have a home in S13.

- Verbatim quote: "0.4719 versus printed 0.4674, both non-significant with p = 0.492"

### E19 · SOFT · add_minimal · review/editorial/supplement.txt — D, Table S13

The T2-01 ticket calls for pooled intervals for both sets of contrasts. Only point estimates appear. Include the paired intervals from native_inputs.terms and recode_inputs.terms, including the male-minus-serial contrast stored separately. Leave the F statistic and p-value on their own scales.

- Verbatim quote: "Table S13: Controlled imputation-input substitution in diagnostic T2-01 holding the independent recode pipeline constant."

### E20 · SOFT · add_minimal · review/editorial/supplement.txt — F, Table S18

Roles include later editorial work, packaging and replay without distinguishing scheduled tasks from completed contributions. Supply the stage statuses from the current provenance record at rendering. The explicit human review placeholders should remain until sign-off.

- Verbatim quote: "Table S18: AI models, providers, effort settings, and CRediT contributions by pipeline role."

## 4. Files opened

Paths are relative to the study unless specified. Section 1 was saved before opening the remaining inputs.

- Instructions and standards — /home/lukas/.config/agent-instructions/common.md, /home/lukas/.config/agent-instructions/box.md, /home/lukas/Documents/Coding/style_guides/academic/wallrich_academic_style_guide.md, ../../scripts/packets.json, ../../rubrics/style_and_editorial.md, ../../rubrics/verdict_calibration.md.
- Snapshots and plan for the article — review/editorial/{abstract.txt,manuscript.txt,supplement.txt,blueprint.md,blueprint_gate.md,round1_review.md}.
- Rendered documents and original evidence — manuscript/rendered/{manuscript.pdf,supplement.pdf,manuscript_with_supplement.pdf}, intake/{paper.pdf,claims.md}.
- Registration and review — protocol/{tier1_plan.md,checks.json,tier2_tickets.md,external_candidates.md,postlock_external_candidates.md}, review/{step4_code_audit.md,verdicts.md,judgements.json,reference_check.json}.
- Outputs — results/{verdicts.json,concordance.json,prose_audit.json}, results/tier1/T1-01.json through T1-08.json, results/tier2/T2-01.json.
- Analysis documentation and targeted source inspection — analysis/run.sh, analysis/01_anchor/{PATCHES.md,export.R,run.sh}, analysis/02_recode/{RECODE_NOTES.md,recode.R,run.sh}, analysis/03_tier1/{PERFORMANCE.md,common.R,run.R,T1-01.R through T1-08.R}, analysis/04_tier2/{concordance_causes.yaml,T2-01.R,methods.py}, analysis/05_figures/contrasts.R. No participant logs or private checkpoints were needed.
- Quote verification — ../../scripts/review_text.py verify, using the current snapshots and HTML integrity check.

## Main-Text Cut Nominations

### E21 · CUT · SOFT · delete · review/editorial/abstract.txt — reproduction sentence

The count mismatch changes no estimate. Keep the explanation in §3 and let the abstract focus on the reproducible results.

- Verbatim quote: "leaving one unresolved printed count discrepancy"

### E22 · CUT · SOFT · delete · review/editorial/manuscript.txt — §1, motivation

The prior search identified none. It cannot establish an exhaustive negative, and the shared-profile design already motivates the review.

- Verbatim quote: "with no published replication, reanalysis, or critique"

### E23 · CUT · SOFT · delete · review/editorial/manuscript.txt — Table 1 note

The Methods paragraph already points to A, and S5 summarises the changes. Remove the duplicate promise.

- Verbatim quote: "Verbatim protocol specifications and identifier mappings appear in Supplement Section A."

### E24 · CUT · SOFT · delete · review/editorial/manuscript.txt — §4.2, ranking interactions

Section 3 already explains this comparison. Retain the distinct full-model comparison and joint test here.

- Verbatim quote: "Under valid maximum-likelihood fits, the printed five-point AIC advantage of the additive model vanishes to 0.32 points"

### E25 · CUT · SOFT · delete · review/editorial/manuscript.txt — §4.5, opening paragraph

Figure 1 and the preceding range already convey this result. Cut the repeated control check.

- Verbatim quote: "Removing the seven row-wise imputed respondent controls produces virtually the same estimate."

STATUS: ok
