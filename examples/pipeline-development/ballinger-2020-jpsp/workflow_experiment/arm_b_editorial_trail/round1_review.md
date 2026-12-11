# Round 1 independent accuracy and spine audit

## 1. Cold abstract read

I read the abstract alone before writing this section. I understand the comparison to be between Ballinger and Crocker’s account of White Americans’ responses to diversity policies and a reproduction and registered reanalysis of the same survey and vignette data. The abstract says most printed values recur when the scripts are run. It distinguishes three coding corrections from the main change in interpretation. I take that change to concern modestly higher anticipated bias and lower belonging under generic multicultural policies, already visible in the original estimates, alongside a stronger impression that diversity is valued. The abstract also says a Study 4 measure and a political-ideology result bear on that interpretation.

The comparison condition for the two threat estimates is unclear from the abstract alone. Both intervals include effects smaller and larger than the stated 0.179-SD boundary. I can read them as evidence of direction, but cannot infer either practical equivalence or an effect reliably beyond the boundary. I cannot tell whether the ideology sentence describes a difference between policy conditions that changes with conservatism or a relationship within one condition. The abstract leaves pooled White inclusion, White valuing, and unspecified moderator estimates unresolved because of sampling diagnostics.

## 2. What survives for each focal claim

I relied on `review/step4_code_audit.md` for verification of the analysis code, its equivalence checks and independent reruns. I checked the editorial claims against the deposited article, locked decisions, native and recode concordance, and saved comparison-level results. This is a review of the supplied snapshots and their rendered PDFs. The positive result in `results/prose_audit.json` does not adjudicate the meaning of a coefficient or the eligibility of a comparison.

| Claim and registered disposition | Strongest supported account | Fit with the paper’s spine |
|---|---|---|
| C1 · Qualified | In six unweighted waves, White respondents became more supportive of preferential hiring and promotion of Black people (+0.026 SD/year, 95% Kenward–Roger CI [0.008, 0.044]) and less likely to say a White applicant would miss a job or promotion while an equally or less qualified Black applicant got it (−0.013 [−0.023, −0.003]). | §4.5 and Figure 2 give the correct directions. The abstract and Table 2 broaden the items into diversity-policy attitudes. A separate retrospective party-by-time test concerns support only. The extract cannot identify a national non-Hispanic White trend, period versus cohort change, or belief about a corporate vignette. |
| C2 · Fragile | Relative to the colourblind statement, the generic multicultural statement increased anticipated bias and reduced belonging on average. Those directions were published. The registered change concerns inference about absence. Both corrected intervals exclude zero and cross +0.179 SD. The registered rule fails for belonging, weakens for bias, is inconclusive for affect and passes for expected performance in the common-slope model. | The title’s challenge to a null is defensible. The abstract obscures the comparator and the origin of the estimates. §4.1, Table 2 and the Discussion make stronger magnitude, cross-model or absence claims. The omnibus BF still favours the joint null with the original prior. The additional concerns outcome has no vote in this rating. |
| C3-A · Indeterminate | The registered pooled comparisons cannot settle whether the statements reduce perceived inclusion of Whites as a group or perceived valuing of Whites’ differences. The two-stage intervals admit both losses and gains. | Abstract, §4.3 and Table 2 broadly agree. Keep the group and company referents, distinguish failed registered comparisons from native runs, and distinguish two separate ratings from a direct measure of a perceived trade-off. |
| C3-B · Indeterminate | Participants rated the company as valuing group differences substantially more under multicultural wording (corrected pooled 0.74 [0.63, 0.84] SD). The minority-specific result is positive in corrected Study 4 and two-stage pooling, inconclusive in Study 5, and unresolved under the registered pooled Bayesian comparisons. | The general-valuing result in §4.3 is stronger than the joint rating alone suggests. Its mixed-unit historical comparison and the broad abstract summary obscure which part survived. |
| C4 · Untested by a same-estimand core check | In Study 6 the explicitly exclusive statement, compared with the standard multicultural statement, increased bias expectations and reduced belonging. The changed-sample analysis still favours a policy-effect model (BF₁₀ 53.96) and shows lower perceived White inclusion under exclusion. | §4.4 and Table 2 correctly acknowledge post-assignment filtering. The abstract and Discussion need the narrow comparison. These data identify a statement-package contrast, not exclusion as the unique cause or necessary condition for threat. |
| C5 · Indeterminate | The multicultural-minus-colourblind bias-expectation contrast was larger at higher measured conservatism. The article already reported that interaction. Against the registered single-indicator mixture the no-interaction model has BF₀₁ 2.26, well below 10 but still weakly favoured. The registered evidence does not settle invariance over all four moderators. | The title can support a challenge to the inference of invariance. §4.2’s heading, abstract causal verb and Discussion’s suggestion of a hidden interaction obscure the change in **evidence for the null**. The indicator estimates and the omnibus model comparison answer different questions. |

## 3. Findings

Each finding identifies one place for the substantive correction. Other mentions identified in the finding need only agree with it. HARD indicates a change to meaning, evidence, attribution or retrievability. SOFT indicates a clarification that preserves the empirical conclusion.

### E01 · HARD · Abstract, opening and final sentences

The comparator is missing and the opening grammatically assigns 1,998 to five experiments. That is the seven-dataset total, including other arms and participants later filtered. The native `repro_anchor.row_flow` gives 1,998 combined, 1,974 after race selection, 1,417 in the two relevant policy arms and 1,354 four-outcome complete cases after dropping Study 6p. The article separates these study sets on PDF pp. 4 and 74–75. The abstract’s umbrella description also loses the original White-inclusion and White-valuing claims. Canonical location: abstract opening. Give the reader the two statements, the correct sample for the headline estimate, and the distinct survey, perception and anticipated-threat outcomes.
- Verbatim quote: "a 2008–2018 U.S. survey and five vignette experiments with White Americans (pooled N = 1,998)"

### E02 · HARD · §4.1, Table 2 C2, abstract and Discussion

The belonging estimate crosses a *decision* threshold at the posterior mean. Its interval does not establish an effect larger than the margin. T1-03 `cells.meta_belong.alternative` is 0.1974 [0.0915, 0.3023], bias 0.1685 [0.0622, 0.2747]. The registered classifications differ because both intervals exclude zero and the means fall on opposite sides of 0.179. T1-05 random slopes give 0.1948 [0.0624, 0.3259] and 0.1633 [0.0262, 0.3000]. The original Table 9 printed .21 and .18, respectively, on the delivered basis, and p. 78 expressly cautioned about practical significance. The abstract attaches the *corrected* numbers to “already-printed increases.” Canonical location: §4.1 first results paragraph. Separate the published direction, the corrected estimates, what the intervals exclude, and the registered rating. Keep 0.179 as design sensitivity.
- Verbatim quote: "multicultural wording credibly increased reduced belonging (0.20, 95% CI [0.09, 0.30] SD) beyond the 0.179 SD boundary."

### E03 · HARD · Discussion opening and §4.1 random-slope paragraph

The discussion groups negative affect with performance as essentially unchanged. Corrected common-slope affect is 0.090 [−0.014, 0.194], crossing zero and the upper margin. Only performance fits within that margin in T1-03. The random-slope and REML performance intervals reach above it (`T1-05.reported.meta_threat_rs.fixed_margin` and `two_stage`). The affect items ask how the respondent expects to feel working with a coworker, and performance is expected group performance. Canonical location: Discussion first paragraph. Keep the two supported directional findings and distinguish unresolved affect from the specification-specific performance bound.
- Verbatim quote: "while leaving expected coworker affect and group performance largely unchanged."

### E04 · HARD · §3 scaling sentence, §4.3 and Table 2 C3-B

The delivered pooled slope combines raw-unit Study 4 outcomes with standardised outcomes from other studies. A difference of 0.32 SD, a ratio or a percentage retained cannot be computed from 1.0582 on that basis and 0.7378 on the corrected SD basis. The same problem applies to the presented original minority-valuing .30 and the original pooled threat slopes when called SD. T1-01 `cells.meta_gdval` supplies the numbers. The eligible corrected random-slope estimate is 0.7338 SD. In contrast, `s4_mval` explicitly converts its single-study raw reference by dividing by 1.292055, permitting a within-study comparison. The locked half-reference classification was executed as written. Its arithmetic on mixed units has no interpretable retained fraction. Canonical location: §4.3 general-valuing result. Report the historical scale accurately and centre the scientific inference on the corrected positive effect.
- Verbatim quote: "Correcting this error shrinks pooled perceived valuing of group differences by 0.32 SD"

### E05 · HARD · §2 final paragraph, §4.4 and Table S9 reference column

The registered delivered-unit refit is called the native rerun. For pooled threat the sequence is printed BF₀₁ 79.27, native script 80.0811, registered delivered-unit reference 87.53, registered corrected reference 104.31, clean-room recode 101.9817. See `concordance.values.t9_threat_bf01` and `T1-01.cells.meta_threat`. For Study 4 the corresponding values are 23.36, 23.204, 23.29, 31.05 and 31.276. In Study 6 the rounded printed exclusive-contrast BF₀₁ .01, native .010249, registered unfiltered BF₁₀ 96.44 and filtered 53.96 are also distinct. Seed overflow is documented but does not isolate the cause of the printed-to-refit differences. Canonical location: §2 statistical baselines. Identify each historical, computational or registered basis by name. An eligible within-check BF comparison survives this correction.
- Verbatim quote: "BF₀₁ = 87.53 is our original-code rerun on raw Study 4 units, differing slightly due to 32-bit seed overflow and Monte Carlo noise."

### E06 · HARD · §4.2, Table 2 C5, abstract and Discussion

The original article explicitly described the positive bias-expectations interaction before drawing its joint-model conclusion (PDF pp. 81–82, Table 10 .12 [.05, .19], BF₀₁ 1,872.98). Native BF₀₁ 1,771.71 is convergence-flagged; 3,809.16 belongs to the independent recode. The registered T1-01 delivered-versus-corrected ideology comparison is **ineligible** because its delivered reference failed. Its corrected fit passes, giving BF₀₁ 3,987. That fit becomes an eligible reference for T1-04, whose mixture gives 2.26, and for T1-02, whose narrower prior gives 307.81. The mixture comparison cannot establish how much rescaling changed the historical BF. The new result is the loss of *strong null support*. Component BF₁₀ 1.595 and interaction +0.104 [0.030, 0.178] concern a larger policy contrast per SD higher measured conservatism, not conservatism causing bias or a demonstrated belonging effect among conservatives. The other component BFs favour omitting those interaction terms without establishing equivalence. Canonical location: §4.2 opening. Anchor the update to what the original authors recognised, the eligible comparison and the interaction’s sign.
- Verbatim quote: "requiring conservatism to shift all four outcomes simultaneously hid a reliable interaction on bias expectations."

### E07 · HARD · Table 1 prior and moderation rows, §4.1–4.2

The omnibus alternatives free four coefficients. They neither require four simultaneous effects nor impose a literal fourfold multiplier on a Bayes factor. The unconstrained main-effect alternative also admits negative or mixed slopes. A stress BF₀₁ below 1 favours that unrestricted alternative, while only the separately computed all-positive BF₁₀ tests the specified threat direction. T1-02 `reported.{s4_threat,meta_threat}` gives stress BF₀₁ 0.45/0.75 and directional BF₁₀ 2.97/1.52. T1-04 averages four component BF₁₀ values before inverting to report BF₀₁. These prior and mixture choices were judged equally defensible, not statistical errors in the original model. Canonical location: Table 1 assumption/change cells. Define what each alternative permits and which model each statistic favours.
- Verbatim quote: "Omnibus moderation required a moderator to alter all four threat indicators simultaneously"

### E08 · HARD · §4.1 identity concerns, abstract, Figure 1 and Discussion

The measure was reported. The original authors described all three items, reliability, the construct-validation purpose and correlations with all four indicators (p. 43 n. 12), including r = .82 with bias expectations and −.60 with belonging. They did not report the **policy contrast**. T1-09 estimates that contrast among the same Study 4 respondents, 0.343 [0.147, 0.540] SD and BF₁₀ 34.19. The point estimate exceeds twice .161, but the interval extends below .161. This outcome is neither an independent replication nor a core check. It measures awareness of race and worry about race-based judgement or interaction, rather than experienced devaluation. Canonical location: §4.1 identity-concerns paragraph. Specify the previously missing comparison, the dependence and the limited inferential role.
- Verbatim quote: "An unreported Study 4 identity-concerns scale reinforces this shift"

### E09 · HARD · §4.5 party-by-time paragraph and Table S5 B12

The article says “This effect was not moderated” after discussing curvature and reports the quadratic interaction, β = −.002, p = .068 (PDF p. 16). The released script fitted both terms. The unreported individual **linear interaction was also nonsignificant**, +.00296, p = .820. The auditor’s **joint** two-df test is F(2, 6246) = 16.613, p = 6.37 × 10⁻⁸. Its significance establishes variation in the fitted trajectories, without measuring how large the partisan divergence was or establishing a linear slope difference. B12 was identified before lock, but these calculated numbers are post-registration auditor results. They appear in `review/step4_code_audit.md` §5 and judgement text, not as typed result fields in T1-06 or the two Tier 2 tickets. Canonical location: §4.5 party paragraph. Distinguish the authors’ reported test, the unreported term and the auditor’s retrospective joint test, with traceable typed provenance if the numbers are retained. It did not decide C1.
- Verbatim quote: "reported only the non-significant quadratic term in isolation"

### E10 · HARD · §4.4 explicit-exclusion result

The +1.26 [0.47, 2.06] raw points are **standard multicultural minus exclusive multicultural** in the family-adjusted four-arm inclusion comparison (`T1-07.reported.inclusion`, row “MC - EMC”, p = .000319). The threat model beside it runs the opposite way, exclusive minus standard. Its unrestricted BF₁₀ supports a difference. Direction comes from the filtered bias +0.403 [0.062, 0.737] and reduced-belonging +0.680 [0.346, 1.012] coefficients. Inclusion is the respondent’s perception of whether **Whites as a group** are included. This randomized package also changes employment wording, and the filtered analysis conditions on post-assignment responses. Canonical location: §4.4 Study 6 sentence. Make the two contrast orders, measured referent, and changed-sample status unambiguous.
- Verbatim quote: "alongside lower perceived White inclusion (1.26, 95% CI [0.47, 2.06] raw points, p < .001)."

### E11 · HARD · §4.3 pooled gates and abstract’s “held up” summary

“Every pooled Bayesian model” sweeps in native runs, individual fits and an entire two-part valuing claim. Native inclusion/White-valuing BFs have passing sampler diagnostics (`concordance.values.t9_{incl,wval}_bf01.reproduced.diagnostics`), although the initial metadata gate flagged both. All relevant **registered pooled comparisons** for C3-A failed. For minority valuing T1-01’s paired cell is infeasible. The clean two-stage estimate +0.265 [0.144, 0.386] does not rescue T1-05’s comparison because its benchmark failed. No numerical change attributable to rescaling can be inferred from the ineligible pair. General group valuing has eligible positive pooled effects under both specifications. Study 5 Table 5 printed minority valuing +.23 [−.03, .50], BF₀₁ 1.72, so the abstract’s original “Studies 4–5” shorthand is broader than its own results. Canonical location: §4.3 claim split. Preserve the affirmative group-valuing result and specify exactly which comparisons remain open.
- Verbatim quote: "Every pooled Bayesian model for both outcomes failed convergence with persistent divergences even after high-precision refits."

### E12 · HARD · §2 outcomes and §4.5 survey interpretation, Tables S2–S3 C1

The GSS harm item asks about the chances a White person **won’t get** a job or promotion while an equally or less qualified Black person gets one. It does not ask about losing an existing job, personal experienced harm, all diversity policies, or reactions to mission statements. The companion item concerns preferential hiring **and promotion** of Black people. The original abstract offers the broader diversity-policy interpretation, whereas the reproduction estimates measure the two narrower trends (PDF pp. 4, 15; T1-06). Canonical location: §2 measures paragraph. Identify what each respondent was asked and distinguish the published interpretation from the result on the specific items.
- Verbatim quote: "less likely to expect a White person to lose a job or promotion to an equally or less qualified Black person"

### E13 · HARD · Supplement C timing paragraph and §4.2

T1-04 `reported.timing.4.ntb` is a Welch comparison of moderator scores **between policy arms** after exposure. For Study 7, `study7_counterbalance.*.order` compares moderator means under order 2 versus order 1 across arms. The separate `.after` statistic compares policies within the measured-after subset. Neither estimates a policy-by-order interaction. The order estimates are +.046, +.051 and +.10084 SD, with intervals extending roughly from −.17 to +.32 across measures. The last exceeds .10, and the intervals do not establish negligible order effects. Canonical location: Supplement C timing paragraph. State the actual contrasts, direction, and the limits of this timing diagnostic.
- Verbatim quote: "all order differences within 0.10 SD"

### E14 · HARD · §2 planning, AI Authorship statement and Supplement E

The breach is disclosed in the second sentence of Supplement E but contradicted by “PDFs alone” and unqualified paper-only descriptions in the main text. `provenance/reviscope.json` records 918 calls, 95 eligible outcome-blind findings and six data-aware findings from verification-design-1’s OSF listing and reading of the Study 1 script. No shared-stage contamination was recorded. `protocol/postlock_external_candidates.md` and `tier2_tickets.md` identify PX-01 through PX-06 as post-lock scope qualifications only. The audit was partial. The record supports neither an entirely paper-only execution nor a leak of the six items into Tier 1. Canonical location: §2 planning disclosure. Identify the paper-only remit, actual verifier access, quarantine and destination in one account, with the existing supplement for detail.
- Verbatim quote: "on the manuscript and supplement PDFs alone"

### E15 · HARD · §3 computational reproduction and Supplement B

The native runner retained the supplied Stan seed arguments and recorded effective chain seeds. RStan could fall back after integer overflow. It supplied separate reproducibility seeds and dispatched target expressions, and the exporter calculated some printed contrasts/effect sizes that the scripts did not themselves output. The fixed replacement 20261209 is a **Tier 1 reference-refit** rule. `analysis/01_anchor/PATCHES.md` distinguishes source-path patches, runtime dispatch and seed handling; `analysis/03_tier1/data.R` implements the later substitution. This also bounds the statement that every printed value came “directly” from running the scripts and the suggested historical cause of BF differences. Canonical location: §3 native rerun methods sentence. Attribute each action to the script, runner or refit that performed it.
- Verbatim quote: "replacing nine seeds exceeding R’s 32-bit integer limit"

### E16 · HARD · §3 clean-room recode paragraph

The T2-01 near-machine-precision result is **within each reproduced implementation after matching its age convention**, not agreement between the two originally saved adjusted analyses. Including the open-ended oldest category yields 6,233/6,258 adjusted rows (support/harm), versus 6,172/6,195 under exclusion. The 112 is the total number of oldest-category records, not the loss in either model. The maximum absolute recode difference is 3.81639 × 10⁻¹⁷, so “below 3.8e-17” is strictly wrong. More broadly, the independent recode has 130/342 strict paper matches and substantial discrepancies with several choices varying together (`concordance.summary.paper_vs_recode`; S7). Canonical location: §3 recode paragraph. State what the retrospective isolation verified and bound “confirmed the experimental patterns” to the particular patterns checked.
- Verbatim quote: "adjusted-model differences between pipelines vanished to machine precision (below 3.8e-17)"

### E17 · HARD · §2 analytic yardsticks and Table 1 survey row

Respondent-level OLS treated **people within each wave** as independent conditional on the trend. The alternative lets respondents in the same wave share a wave-level departure. The original regression was not simply treating six observations as independent. The model on perceived harm has singular zero wave variance; its small-df Kenward–Roger interval can still widen. T1-06 `reported.*.linear` and `analysis/03_tier1/T1-06.R` distinguish both levels and methods. Canonical location: Table 1 wave row. Name the unit of observation and the source of dependence addressed.
- Verbatim quote: "Respondent-level OLS treated six biennial survey waves as independent observations"

### E18 · HARD · Table S9 reference and status columns

The reference header changes meaning down the table. T1-01 starts on delivered units (single-study minority valuing converted to SD), T1-02/04/05 often start from corrected fits, T1-03 reuses the very same posterior with a different criterion, T1-07 changes sample, T1-08 changes coding on fixed samples, and T1-09 compares a **bias outcome** reference with the **concerns outcome**. Its 0.14 and .029 are both null-numerator BFs for different outcomes, not before/after BFs for identity concerns. A number on one side of an infeasible pair can be individually eligible (`T1-01.mod_pol`). T1-05 F2 minority-valuing has a successful frequentist alternative and failed benchmark. The two values in such rows are not an eligible change estimate. Canonical location: Table S9 reference heading and key. Make each row type’s reference, numerator, outcome, sample and comparison eligibility identifiable without reconstructing them from the prose.
- Verbatim quote: "Original rerun"

### E19 · HARD · Table S9 thresholds and interval columns

The numerical cells use several conventions that the generic table note cannot recover. T1-03 C3-A reverses natural signs so positive means **less** perceived White inclusion/valuing. T1-06 shows harm reduction as a positive slope in SD/year, with frequentist CIs, whereas Figure 2 and Table 2 use natural negative direction. T1-03 and Bayesian directional rows show equal-tailed posterior intervals; F2 is Knapp–Hartung. “95% CI ≤ 0.179 SD” describes only the pass boundary. It does not explain why two intervals crossing that boundary receive different labels (E02). A single positive threshold also cannot be read as a substantive half-effect retention test on T1-01 mixed units (E04). Canonical location: Table S9 metric key. Specify sign, units and interval family by row type, and identify the point-estimate rule that separates the two positive non-equivalent rows.
- Verbatim quote: "95% CI ≤ 0.179 SD"

### E20 · HARD · Table 1/S4, full-output pointer in §4, and Transparency Statement

S4 has seven specification fields but no decision thresholds, cell-specific gates, fallback definitions or seeds. S9 presents 55 deciding comparisons, not “full comparison-level outputs” for all auxiliary calculations. For example, the §4.1 stress and directional BFs, §4.2 component intervals, and §4.4 documented inclusion contrast do not each have a corresponding S9 row. S10 contains only REML results; S1 is a figure for bias and belonging only. S6 correctly reconciles four arm pairs in **Studies 5 and 6 only**. It cannot reconcile the GSS, Study 2–4 or seven-dataset flow. Canonical location: the Transparency Statement’s sample-flow sentence. Limit its promise to the four arm pairs S6 actually reconciles. The plan and auxiliary-result pointers have their own destinations in the exhibit check below.
- Verbatim quote: "Complete audited sample flows for Studies 1–6 and the internal meta-analysis are reported in Section 2 and reconciled in Supplement Table S6."

### E21 · HARD · Supplement A introduction to Table S3

Table S3 lists the six focal claims and the two *registered secondary check targets* SC1 and SC3. The intake inventory also records SC2, SC4, SC5 and SC6. Canonical location: the Supplement A paragraph introducing S3–S5. Identify S3’s selected secondary scope there. The distinct missing cells in S5 are recorded in E31.
- Verbatim quote: "Table S3 lists all focal and secondary claims with their source locations"

### E22 · HARD · Supplement A Table S5, B1 range

T1-01 `reported.unit_gate.study4.csv.*.all.sd` runs from 0.8692 (reverse performance) to 2.2868 (acknowledging differences) over the 13 columns. 1.15–1.98 is not their range. The gate demonstrates original composite **units** after an additive shift, not that the delivered values themselves all lie between 1 and 7 or which historical expression generated them. Canonical location: Table S5, B1 evidence cell. Give the range for the 13 columns, preserve the additive-shift qualification and describe the inferred historical explanation as a hypothesis. The separate S2 ceiling range is covered in E32.
- Verbatim quote: "raw 1-7 units with SDs 1.15-1.98 and slope 1.000 against raw CSV composites"

### E23 · SOFT · Abstract and §3 reproduction counts

The **counts are correct** when the five printed inequalities are evaluated as inequalities. Of 342 native comparisons, 270 agree at the stated precision/inequality, 63 more within Monte Carlo tolerance, four have minor numerical deviations and five are different counts. Of the 333 numerical matches, 40 also fail the zero-divergence gate (17 coworker, 17 need to belong, one ideology, five minority valuing). Strict pre-harmonisation = 269 exact, 3 minor, 5 material, 65 not reproducible. T2-02 changes the metadata classification only: 24/29 to exact, one to minor, four still flagged; strict exact becomes 293. The numerical definition and gate intersection already read clearly in §3/Supplement B. The adjective “minor” in the abstract could be read as judgement of negligible diagnostic consequences. The magnitude of the funnel’s causal contribution was also not isolated experimentally. Canonical location: abstract reproduction sentence. Identify what was flagged without implying its inferential effect was measured.
- Verbatim quote: "with 40 flagged for minor sampler divergences."

### E24 · SOFT · §4.5 survey time course

T1-06 `reported.support_linear.waves` gives −0.106, −0.084, −0.024 and −0.069 SD from 2008 through 2014 before the larger 2016 and 2018 means. The figure describes wave means. Neither formal constancy in 2008–14 nor a statistically identified jump date was tested. The 2018-minus-2008 endpoint difference and the all-wave linear trend have defined uncertainty and support the broad update. Canonical location: §4.5 Figure 2 interpretation. Distinguish a visual description from a tested trajectory.
- Verbatim quote: "preferential-hiring support remained flat from −0.11 SD in 2008 to −0.07 SD in 2014 before jumping to 0.10 SD in 2016"

### E25 · SOFT · Figure 1 and Supplement Figure S1

Figure 1 distinguishes the Study 4-only concerns marker visually, but its one dashed line is the **pooled** .179 margin. The Study 4 sensitivity value discussed in §4.1 is .161. S1 also displays .179 beside study-specific points, some from markedly different analysis samples (Study 3 n = 258 in the pool vs 221 in the individual study). The six plotted sample sizes 199/258/393/180/158/166 sum to 1,354. The open dots give directions, not six individually established effects. S1 contains confidence intervals for only two of Figure 1’s four pooled indicators. Canonical location: Figure 1 note. Identify the scope of the reference line, the single-study outcome and what S1 supplies.
- Verbatim quote: "The dashed vertical line marks the authors’ 0.179 SD design-sensitivity ROPE (p. 75)."

### E26 · SOFT · Statements and §2 AI oversight sentence

The draft positively asserts human oversight and sign-off, but the human responsibility, conflicts, funding, repository DOI and file-drawer fields remain explicit placeholders. S15 describes AI roles and cannot establish that a human signed. Canonical location: Statements. Keep outstanding human attestations identifiable as pending until supplied; do not infer them from a workflow-role entry.
- Verbatim quote: "with human oversight limited to repository sponsorship and sign-off"

### E27 · HARD · §2 convergence rules

Sampler failure can trigger the high-precision refit. A bridge-spread failure first triggers ten warp-3 repetitions on the same draws, then F1 if needed. T1-03 inherits the source posterior’s sampler route and requires no bridge test; T1-05 permits the two-stage fallback in its specified directional cells. The sentence treating every failure identically misstates registration and makes S9’s F2 status hard to interpret. The 0.174 bridge versus Savage–Dickey agreement reported in §3 is specifically across **eligible T1-02 cells**, not all Bayesian analyses. Canonical location: §2 convergence-rule sentence. Give the correct scope of a gate and refer readers to the registered fallback sequence.
- Verbatim quote: "Any failure triggers one pre-registered high-precision refit"

### E28 · SOFT · §3 numerical deviations

The label “minor” for the pooled general-valuing BF describes the comparator’s tolerance and unchanged evidential direction. Printed BF₀₁ = 10⁻⁷; native BF₀₁ = 8.08 × 10⁻⁴² (`concordance.values.t9_gdval_bf01` and T2-02). Both overwhelmingly favour an effect but are many orders of magnitude apart. This is qualitatively different from the small df, d and slope deviations listed alongside it. Likewise, original MC uncertainty is unavailable. Canonical location: §3 sentence listing the four deviations. Distinguish numerical magnitude from unchanged inference.
- Verbatim quote: "Only 4 values showed minor numerical deviations"

### E29 · HARD · §2 outcome definitions and discussion of affect

“Negative affect towards a coworker” can be read as hostility directed at the coworker. The items concern how working alongside the coworker would make the **respondent** feel (e.g., awkward or nervous, PDF p. 23). Expected performance concerns the group’s anticipated performance. The original paper distinguishes affect from separate prejudice measures. C3-A positive-valuing and C3-B ratings likewise run in their natural positive direction except where T1-03 deliberately reverses the null-claim coefficients. Canonical location: §2 four-indicator definition. Preserve the experiencer, imagined setting and sign in subsequent interpretation.
- Verbatim quote: "negative affect towards a coworker"

### E30 · SOFT · §4.4 and abstract coding-error summary

The AIM error affects specific single-study **supplemental** all-inclusive-versus-standard analyses. In T1-08 the same-sample comparison gives null BF₀₁ 703.80→5.95 (140), 218.51→1.76 (167) and about 1,127→29.42 (63 in the three-indicator pilot). The pooled AIM coding was already correct and its registered prior check was infeasible; Study 5’s 55.54 is a different prior check. The original pooled AIM result (printed 22.06 on p. 80) was not overturned by the Study 6 repair. “Weakened only” is also too sweeping across all outcomes or BF magnitudes: §4.4’s documented exclusion BF₁₀ falls from 96.44 to 53.96 while retaining strong support, and several pooled scaling comparisons never cleared the gate. Canonical location: §4.4 AIM paragraph. State which supplemental evidence was revised and the limits of the “only” claim.
- Verbatim quote: "sharply revising one secondary claim."

### E31 · HARD · Table S5, B9/B11/B12

The “Alternative” cells are em dashes although `protocol/checks.json.choices[].alternative` specifies the Savage–Dickey density ratio, highest-density intervals, and a joint linear/quadratic interaction test, respectively. Readers cannot recover the paired choice from the labelled columns. Canonical location: Table S5 alternative column. Identify the comparison for each judgement, including the retrospective status of B12’s calculated result (E09).
- Verbatim quote: "Bayes factors computed by bridge sampling while the Methods name the Savage-Dickey density ratio (p. 30)"

### E32 · SOFT · Table S2 C3-A ceiling qualification

The 42%–62% range comes from the planning rationale. T1-03 `reported.ceilings` on the colourblind and multicultural analysis arms gives 43.0%–64.4% for White- and minority-valuing responses in Studies 4–5, as correctly detailed in Supplement C. Canonical location: Table S2 C3-A qualification. Distinguish an intake-era description from the executed arm-specific diagnostic.
- Verbatim quote: "Between 42% and 62% of responses on the valuing items sit at the scale maximum"

### E33 · HARD · §2 experiment measure coverage

The grammar assigns all four inclusion/valuing measures to Studies 4–6 collectively without indicating availability. Study 6 measured White inclusion, not the White- and minority-valuing outcomes in those models. The corresponding pooled subsets are 4/5/6/6p/7 for inclusion, 4/5/6p/7 for the two group-specific valuing measures, and all seven for general group valuing (`T1-05.reported.*.two_stage.*.studies`; original Table 9). Canonical location: §2 sentence introducing those measures. Make the outcome-specific study coverage and group referent explicit enough to interpret Table 2.
- Verbatim quote: "Studies 4–6 also measured single-item White inclusion, single-item valuing of Whites’ differences, a three-item valuing of minorities’ differences composite"

### E34 · SOFT · §4 first paragraph directing readers to the supplement

S9 contains all 55 **deciding** cells. Neither S9 nor S10 nor Figure S1 contains the entire auxiliary grid. For example, the stress BF and all-positive BF for each study are in `T1-02.reported`, and the single-indicator coefficients and BFs are in `T1-04.cells`. Similarly S4 is a human-readable specification summary, while the complete machine-readable specification is `protocol/checks.json`. Canonical location: the §4 opening pointer. Distinguish the exhibits from the full numerical record so a reader can find each auxiliary result without duplicating it in the paper.
- Verbatim quote: "Full comparison-level outputs across all 9 checks appear in Supplement Section C"

## 4. Exhibit and pointer checks

| Exhibit | Evidence and coverage |
|---|---|
| Main Table 1 | All nine planned changes appear. T1-01–06 contribute core legs, T1-02 and 04 include secondary legs, T1-07 and 09 change estimand, and T1-08 is same-estimand but secondary. Role names do not replace the hypothesis, unit or comparator. See E07, E17 and E20. |
| Main Table 2 | All six labels match `verdicts.claims.*.label`. C1 uses natural signs and unweighted OLS versus wave-aware confidence intervals; C2 places the registered mean rule beside the published joint BF; C3-A uses natural-sign REML and **printed** BFs 8.09/11.26; C3-B mixes historical scales with corrected SD estimates; C4 uses **registered unfiltered**, not printed, BF₁₀; C5 uses the **corrected** omnibus reference. E02, E04–06, E10–11. |
| Figures 1, 2 and S1 | Figure 1’s common-slope and random-slope series agree with T1-03 and T1-05. The red square is one Study 4 estimate from T1-09. Figure 2’s means, 6,472/6,515 outcome-specific Ns and natural directions match T1-06’s wave summaries; descriptive wave bars use t intervals. S1 plots six study OLS estimates and pooled Knapp–Hartung intervals for two indicators. Positive points across six studies describe estimates. E24–25. |
| S1–S5 | S1 tag, commit, time, digest and release match `verdicts.lock` and `registration_release.json`. S2’s six strict reproduction fractions (37/37, 106/117, 28/37, 28/39, 26/28, 44/84) use pre-harmonisation status and differ by design from the numerical headline. S3 gives source and combination logic, S4 standing and estimand, S5 pre-/post-result judgements. Three errors, eight equally defensible choices and one inferior reporting choice match the decision record. Scope, range and missing alternatives are identified in E09, E20–22, E31–32. |
| S6–S8 | S6 is ordered printed / scripted all / race-filtered / documented. Rows are 183/183/180/169, 159/159/158/138, 167/167/167/140 and 160/160/160/145; all agree with `T1-07.reported.pair_counts`. S7 supplies attribution keys. Both status columns across all 342 S8 rows match the stored **paper vs native** and **paper vs recode** classifications. The second is not a native-vs-recode comparison. Counts, descriptive statistics, posterior means, SDs, interval bounds, inequalities, classical test statistics and BFs retain distinct target IDs. The HDI labels name the paper’s presentation; native quantiles are equal-tailed. |
| S9 | Checked the displayed reference and alternative values against each of the 55 saved cells, including inversions to null-numerator BFs. All displayed numeric cells agree at presentation precision. All 55 comparison labels and the 36 eligible/19 infeasible split agree with the decision record. T1-01–05 account for 5/6/2/3/3 infeasible cells. A dash, failed pair, successfully refitted pair and completed F2 with a failed benchmark have different meanings. The main remaining problems are interpretation and labelling (E04–06, E18–19, E27). |
| S10 | Eight rows agree with T1-05 two-stage estimates, interval widths and tau at displayed precision. Four threat outcomes each pool six studies. Inclusion pools five, White and minority valuing four apiece, general valuing seven. Knapp–Hartung 95% confidence intervals use natural outcome directions. The minority row supplies a positive auxiliary estimate without an eligible paired Bayesian test. |
| S11–S14 | S11 correctly separates the two retrospective tickets from the verdicts. S12 traces nine checks to blinded proposals, including X-07 for T1-09. S13 and S14 inventory omitted proposals and disagreements from the plan. The six PX items belong to retrospective scope qualifications; none became a registered check. E09, E14, E16. |
| S15–S16 | S15 supplies the promised role/provider/model/effort and contribution fields, including separate external reviewer and verifier roles. The paper-only wording needs E14’s qualification. All 205 S16 package/version entries match `env/packages.json`. These records support the local environment and role descriptions, not the outstanding human attestations. |

The main pointers to S1 registration, S2 formal ratings, S6 **Study 5/6** pairs, S7–S8 concordance, S11 metadata harmonisation, S5’s B12 judgement, S10 REML, and S15 contributions land on the indicated material. Supplement C contains the ceiling percentages and adjusted wave curvature; D contains the age and metadata diagnostics; E documents the verifier’s access. Two qualifications matter when following those links. S5 B12 does not give the missing individual linear statistic or a typed record of the auditor’s test (E09). The main environment/patch sentence points to B, which gives the path patches; package versions are in C/F, while the runner-versus-refit seed distinction belongs to E15. The broad promises about full comparison outputs, full specifications and all sample flows exceed those destinations (E20, E34).

Additional numerical checks on the prose:

- T1-02’s corrected reference → calibrated BF₀₁ is 31.05 → 3.11 in Study 4 and 104.31 → 8.96 pooled. The Study 2/3/5/6 calibrated values are 58.67, 116.68, 126.37 and 10.07. The last only just clears 10. The separate directional results and stress alternatives are distinguished in E07.
- T1-04’s corrected Study 4 status-threat omnibus BF₀₁ 850.40 and mixture 5.64 are an eligible secondary comparison. The original article’s BF₀₁ was 632.34 (p. 48); the delivered-unit registered refit was 633.79 (`reported.s4_status.anchor`). These names must stay attached to those numbers. This check does not alter the focal ideology rating.
- T1-07’s registered unfiltered → documented CB/MC BF₀₁ values are 1,450 → 1,992 in Study 5 and 93.48 → 477.73 in Study 6. For exclusive vs standard the **alternative** is the numerator, 96.44 → 53.96; race-only is 96.29. These are distinct from the native and printed values and do not establish what exclusion would have done on an unchanged causal estimand.
- T1-06’s two CR2 intervals correspond to natural-sign trends of +0.026 [0.009, 0.043] and −0.013 [−0.018, −0.007] SD/year. The 2018-minus-2008 **wave-mean differences** are +0.26 [0.17, 0.35] and −0.13 [−0.21, −0.04] SD. The adjusted curvature p = .137 is a quadratic-term result and does not reverse either unadjusted linear trend.

## 5. Files opened

Paths below are relative to the isolated study copy, except for the two explicitly permitted rubrics. I used the rendered PDFs to check the exhibit pages as well as their text, and used the accepted manuscript’s **PDF page** numbering for source claims.

- Editorial snapshots: `review/editorial/abstract.txt` (opened first), `review/editorial/manuscript.txt`, `review/editorial/supplement.txt`. Output read back for validation: `review/editorial/round1_review.md`.
- Rendered reports: `manuscript/rendered/manuscript.pdf`, `manuscript/rendered/supplement.pdf`.
- Intake: `intake/paper.pdf`, `intake/claims.md`, `intake/original_values.yaml`, `intake/prior_knowledge.md`.
- Protocol: `protocol/tier1_plan.md`, `protocol/checks.json`, `protocol/tier2_tickets.md`, `protocol/external_candidates.md`, `protocol/postlock_external_candidates.md`, `protocol/registration_release.json`.
- Results: `results/verdicts.json`, `results/concordance.json`, `results/prose_audit.json`, `results/repro_anchor.json`, `results/repro_recode.json`, `results/render_receipt.json`; all nine `results/tier1/T1-01.json` through `T1-09.json`; both `results/tier2/T2-01.json` and `T2-02.json`.
- Review and provenance: `review/step4_code_audit.md`, `review/verdicts.md`, `review/judgements.json`, `review/reference_check.json`, `provenance/reviscope.json`, `provenance/log.jsonl`, `env/packages.json`.
- Analysis files consulted for implementation terminology and provenance: `analysis/01_anchor/PATCHES.md`, `analysis/02_recode/RECODE_NOTES.md`, `analysis/03_tier1/data.R`, `analysis/03_tier1/report.R`, `analysis/03_tier1/T1-06.R`.
- Permitted worktree rubrics: `rubrics/style_and_editorial.md` and `rubrics/verdict_calibration.md`.

STATUS: ok
