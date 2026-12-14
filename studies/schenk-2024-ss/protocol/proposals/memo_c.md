## 1. Three-level threat scan (pre-narrowing)

Pages refer to the paper PDF unless marked otherwise. R lines refer to the screened script. The focal quantities are adjusted differences in mean acceptability on the original 1–7 scale. M1 compares humans (C1) and simple programs (C3) with AI. M2 compares top with bottom rankings for AI (C2). C4 concerns framing in M2 and M1.

1. **Data processing · C1–C4, SC1–SC7.** R 35–49 imputes vignette rows. The schema finds different incomes within 559 of 5,780 completed person–imputation groups and different schooling within 17. Respondent controls can therefore absorb variation between the vignettes rated by one person, particularly consequential for the small C2 estimate.

2. **Data processing · C2, C4, SC2–SC3, SC5, SC7.** Each profile belongs to just one of 22 decks, repeated by 23–28 people (schema). Overall rank balance can hide concentration of the adjusted AI contrast in a few decks. Removing a deck tests leverage of an entire set of profiles.

3. **Data processing · C1–C4, SC1, SC4, SC6.** Nobody saw a human with a serial number (p. 12, schema). R 65–77, 145–148 imposes common framing slopes, so estimates for named humans borrow information from machine-only framing comparisons. Unrestricted human comparisons under serial framing are impossible.

4. **Data processing · C1–C4, SC3, SC6.** The shortest page time is 2.874 seconds and the longest 1,321.06 (schema). A raw linear time interaction (R 233–267) can be driven by long pauses and miss rapid responding. A speed cutoff would select on behaviour after exposure. No validated reading cutoff is supplied.

5. **Data processing · C1–C4, SC1–SC7.** The 1–7 midpoint is 4, despite p. 12 calling 3.5 the midpoint. With 17.91% at 1 and 8.68% at 7 (schema), a strong penalty can compress another contrast at the floor. The overall mean cannot establish discrimination in each performance condition.

6. **Analytical good practice · C1–C4, SC1–SC7.** Page 13 omits the deck random effect because its intraclass correlation (ICC) of .006 is below .05. This says little about dependence in a contrast across respondents seeing identical profiles. R 145–185 includes only a respondent intercept. M2's 0.20 (SE 0.09) is especially exposed.

7. **Analytical good practice · C1, C3, SC1–SC4, SC6–SC7.** M1 assumes additive effects despite bias slopes of −1.74 for humans and −0.77 for AI and opposite diagnosis slopes (p. 15). With only 132 of 384 profiles, omitted interactions can project onto main effects even in an efficient fraction.

8. **Analytical good practice · C2, C4, SC5, SC7.** Bias means fewer placements in hiring and more errors in journalism (supplement S2). A common bias penalty across situations in M2 (R 161–164) can distort rank and framing slopes if those cues track particular situation–bias combinations within AI.

9. **Analytical good practice · C1–C4, SC7.** Situation blocks and order within blocks were randomised (pp. 12–13). A linear position term and its interactions, the latter also conditioning on response time (R 271–306), cannot separate first exposure from comparisons with the preceding agent or performance.

10. **Analytical good practice · SC3, SC2, C2.** R 151–153, 191–201 averages AIC from default REML fits with different fixed effects. Their restricted likelihoods use different residual contrasts. The p. 17 fit argument cannot establish a common rank slope. Status codes 1/2 also put interaction-model agent main effects at an unobserved zero, though the rank increment remains one unit.

11. **Test and theory · C3, C4, SC3.** Non-significant estimates, overlapping intervals and power for generic regression f² = .02 (pp. 13–17) leave substantively different effects possible. The paper uses similarity to weigh explanations for status effects (p. 19). None of these tests establishes similarity.

12. **Test and theory · C4.** H3 concerns human names versus a serial number (p. 7). R 161–168 compares each to Claudia and Paul to serial, without testing the average name contrast. R 156, 168, 179 overwrites the same test object across models. One example per gender also confounds name and gender.

13. **Test and theory · C1, SC1, SC4, SC6.** The claim that humans are preferred irrespective of performance (pp. 18, 21) needs positive contrasts across performance combinations. A large additive human coefficient can coexist with a reversal when performance is poor.

14. **Test and theory · SC4–SC6.** The reported human advantage exceeds the outcome penalty by just 0.07 points (p. 14). Ordering coefficients and adding them (pp. 17–20) neglects their joint uncertainty. The authors caution against false precision on p. 20. The ordering could fail even with strong component effects.

15. **Test and theory · C1–C4, SC1–SC3, SC6–SC7.** Machines explicitly lack human supervision, humans get surnames, and diagnosis changes the task and stakes together (pp. 10–11, S2). Rank may signal resources. The design cannot isolate pure status, distinguish perceived categories or infer confirmation bias from these contrasts (p. 19).

## 2. Proposed checks

All five are prospective and `outcome_blind`. The sources are the paper, supplement, codebook, screened script and schema. No check draws on `intake/prior_knowledge.md`, which lists no relevant critique or reanalysis. No study data were analysed.

### Common specification for each comparison

**Targets.** Use the following bundles wherever C1 or C2 is named. Repeated reports of a coefficient count once for the check.

- C1 uses `t3_m1_human_b`, `t3_m1_human_se`, `t3_m1_human_p`, `txt_p14_human_b`. Check counts against `t3_m1_n_vignettes`, `t3_m1_n_resp`, `abs_n_participants`, `txt_p12_n_participants`, `txt_p12_n_judgments`.
- C2 uses `t3_m2_orgstatus_b`, `t3_m2_orgstatus_se`, `t3_m2_orgstatus_p`, `txt_p17_m2_orgstatus_b`, `t3_m2_n_vignettes`, `t3_m2_n_resp`.

**Anchor.** In the same native R 4.3.0 code for each check, complete the deposited `_MI.rds` with `mice::complete` for slices 1–10. Refit the relevant original models on those slices. This holds the published draws fixed. R 35–49 generated them with the initial mice method vector and predictor matrix, logistic and multinomial overrides for complete factors, default predictive mean matching for incomplete numeric fields, seed 20, ten iterations and ten imputations. Use the original slice for missingness masks. Match observed records by respondent and position. Require six unique positions per person, one deck per person, 3,468 rows and 578 people in M1, 1,262 rows and 578 people in M2, no altered observed cells after decoding. Record the 3,648 on p. 12 as a separate count discrepancy. Do not create extra observations.

Use `lmerTest::lmer` with Gaussian identity link, REML, intercept, one independent normal intercept per `rowid`, independent constant-variance residuals, default `lmerControl` (nloptwrap), no weights, priors, standardisation, interactions, timing or deck term. Fit each slice separately. M1 uses all rows. The fixed terms are

```
ent_hum + ent_cp + agent_male + serialnr + status_high +
outcome_neg + transp_yes + bias_yes + sit_med + sit_job +
gender_male + gender_other + education_years + age + hhincome +
country_ger + country_swiaut + vignette_order
```

M2 selects `ent_ai == 1` after completion and omits both entity terms. Use R 65–114, 121–124, 145–168. Reference levels are AI (E2), Claudia (A3), journalism (S3), female respondent and the combined other region (codes 3–4). Use the stored 0/1 dummies. Top rank, negative outcome, transparent and biased are each 2 versus 1 in the completed data. This shift from 1 versus 0 changes the additive intercept only. Keep age and schooling in years, income as `income_ppp / sqrt(hh_groesse)` and order linear from 1 to 6.

**Inference and gates.** Use the pinned `mice` 3.16.0, `lmerTest` 3.1-3, `lme4` 1.1-35.5, `broom.mixed` 0.2.9.5 and base R including stats throughout. Pool fixed effects with `mice::pool` defaults for repeated imputation, including its complete-data residual df from the first fit and Barnard–Rubin adjustment. Record the degrees of freedom (df) and reject a silent large-sample substitution. For a custom linear contrast L use each slice's Lβ and L Var(β) L′ from the full fixed-effect covariance, then `mice::pool.scalar` with n equal to the fitted row count and k equal to n minus those complete-data df. Use Rubin total variance Ū + 1.1B, with B the sample variance of the ten estimates. Report unrounded estimates, SEs, two-sided t tests and 95% t intervals at .05 before display rounding. B = 0 uses the pinned pooling convention. No multiplicity adjustment for distinct focal claims.

Require all ten fits per cell, full fixed-effect rank, unchanged intended rows, optimizer code zero, no convergence or Hessian failure, finite estimates and covariance, positive contrast variance and valid positive df. Record scale warnings. A sole boundary warning with `isSingular(tol=1e-4)` for the single intercept is admissible if all other checks pass. Report the fitted intercept variance and flag a boundary fit. No statistical fallback. Report failed cells as infeasible and `indeterminate` with cause. A failed anchor prevents comparison. Interruptions remain pending and resume unchanged. Never drop a slice or cell to finish.

**Directional rule for checks 1–3.** Compare against each refitted anchor, with human minus AI and top minus bottom positive. Use δ = half the absolute rerun coefficient, the rubric's descriptive half-estimate benchmark, and w₀ the width of its 95% interval. This only describes attenuation in this sample. When the lower bound is positive, label the cell `holds` if the point estimate is at least δ and `weakened_smaller` otherwise. An interval containing zero that reaches δ gives `weakened_uncertain` up to 1.5w₀ wide and `indeterminate` above that. A negative upper bound or a zero-containing interval falling short of δ gives `does_not_hold`. Thus a sceptic can distinguish support of similar size, smaller positive evidence, ordinary uncertainty, inadequate precision and evidence against the benchmark. Report any anchor failure to reproduce the paper's direction or significance separately. Only core checks enter Axis C.

### 1. Impute each respondent's schooling and household income once per completion

**C1 and C2, core, `correction`, `same_estimand`.** Compare one repaired M1 cell and one repaired M2 cell to their respective anchors. Codebook p. 2 defines both variables for one respondent at one survey occasion. The schema shows 56 people missing income, two missing schooling and just one missing rating. R 35–49 permits the same household to have six different incomes in one completion. A valid draw of one missing scalar repeated six times must have zero within-person variance. The observed violations prove an error even if treatment slopes barely move. Reconsider that judgement only if the variables were separately elicited for each vignette.

**Change.** Replace only the draw procedure for the two respondent fields. For each slice retain all six ratings including the deposited draw for the lone missing rating. Collapse to one record per person in increasing ID order using the observed respondent fields. Require disjoint whole-person missing masks and constant observed personal attributes. Use the 520 people observed on both fields as the donor pool for both draws. The other field is observed for each recipient. Include recipients for the target field only alongside donors in each imputation call. Use no outcome or response-quality exclusions in the analysis.

For slice j = 1,…,10, set seed 24000 + j with R 4.3.0 default RNG. In order, call `mice::mice.impute.pmm` once for raw PPP income and once for years of education. Use observed target values for donors, missing for recipients, `ry` marking donors and `wy` recipients. Supply a numeric predictor matrix without intercept, with linear age, household size, the other respondent field, mean of the six ratings and mean of the six page times, plus treatment indicators for gender, country and deck (references 1, 1 and 1). Use the package intercept, five donors, matchtype 1, ridge 1e-5 and default matcher. Deck captures the assigned set of profiles. Position averages are constant. ID serves only as a key. These are direct conditional draws with no chain to iterate. Using complete pairs as donors and summarising repeated predictors are part of the person-level specification. It assumes exchangeable donors conditional on these predictors.

Copy each draw to all six rows, recompute equivalised income and only then subset for M2. Require full-rank donor matrices including intercept, donor support for every categorical level used, no residual missingness, observed values preserved and zero within-person disagreements on all three fields. Report between-imputation variability and MCSE of each pooled estimate as √(B/10). Keep the common gates and directional rule, one required cell per claim.

**Reading.** A hold shows that the impossible within-person changes were immaterial to that conclusion at this benchmark. A smaller or uncertain effect qualifies it. A clear failure removes support under coherent imputation. Poor precision leaves the issue unresolved. No result identifies nonresponse depending on unreported income. Deck dependence and additivity remain as published.

### 2. Measure the leverage of each assigned deck on the AI ranking estimate

**C2, separate, `stress_test`, `diagnostic`.** Compare full M2 with exactly 22 leave-one-deck-out M2 fits. In this fraction, deleting one deck removes every copy of six distinct profiles across agents (p. 12, schema). Similar respondent counts cannot guarantee similar influence on the adjusted rank slope. There is no presumption that any deck was invalid.

**Change.** In each deposited completion remove all respondents assigned to deck d for d = 1,…,22 in turn, keeping all other M2 rows and draws fixed. Refit all parameters. Use the remaining row count and residual df for each fit. Verify the omitted IDs, report AI profiles and respondents removed by rank, require both ranks and 21 retained decks, and apply the common gates. No trimming, reimputation, sequential exclusions or selection by p-value.

**Reading.** Report all 22 directional labels with the same full M2 benchmark, slope range, largest absolute shift and every deck attaining it. Require all 22 holds for stability to any one deletion. Flag any sign reversal and any `does_not_hold` by deck. Otherwise identify smaller positives, zero-crossings and imprecise or infeasible cells separately. A single decisive loss would identify an influential deck, leaving its profiles and its respondents as competing explanations. A wider interval alone would leave its importance uncertain. Changed profile and respondent composition makes this evidence about influence only. No deletion changes C2's label.

### 3. Allow ratings from the same deck to share residual variation

**C1 and C2, core, `equally_defensible`, `same_estimand`.** Compare one deck-adjusted uncertainty estimate per coefficient with its M1 or M2 anchor. The .006 deck ICC on p. 13 measures similarity in average ratings. Two profiles in a deck can each have shared errors of opposite signs, cancelling in a deck mean while adding in a rank contrast. All respondents are nested in decks (schema). Conditional independence given the exact texts is defensible, as is allowing residual dependence within each assigned set. The ICC alone cannot select between them.

**Change.** Keep the original point fits and all rows. In each slice use pinned `clubSandwich` 0.5.11, `vcovCR` on the fitted mixed model with type CR2, cluster equal to the 22-level deck factor aligned to fitted rows, default fitted marginal covariance target, inverse-variance weighting convention for that model and sandwich output. Use `coef_test` with that covariance and Satterthwaite test for each focal coefficient. Use its CR2 diagonal for within-slice variance. Pool by the common scalar rule with complete-data df set to the minimum of the ten coefficient-specific Satterthwaite df, a conservative common choice when the estimated working covariance varies. Keep fractional df. The df adjustment accompanies the variance change because there are only 22 independent sets under this assumption.

Verify one deck per ID, 22 clusters represented, finite positive CR2 variances and Satterthwaite df in every slice, and unchanged estimates within the rubric's deterministic tolerance. Apply the common gates and directional rule per claim. No substitution of respondent clustering or normal critical values.

**Reading.** A hold preserves the positive inference under within-deck dependence. With a positive replicated anchor the point estimate cannot shrink here. Losing precision while retaining the benchmark weakens or leaves inference indeterminate according to width. It cannot by itself refute the effect. This check retains the original imputations and mean model. It provides no random sample of new texts or situations.

### 4. Check the human advantage in each performance combination

**C1 and secondary SC1, separate, `equally_defensible`, `changed_estimand`.** Compare the M1 human coefficient and M1 human minus program contrast (R 145–155) to the corresponding differences within combinations of outcome, transparency and bias. The authors' “irrespective” wording (pp. 18, 21) is stronger than a positive adjusted mean. The agent-specific bias penalties on p. 15 make a loss of advantage under poor performance plausible. Additivity saves precision for the overall comparison. Conditional contrasts directly address the stronger claim.

**Change.** Replace only the two entity and three performance terms of M1 with one treatment-coded factor for the observed joint cells of entity × negative outcome × transparency × bias. Decode binary indices by subtracting one. Use AI, positive, opaque, unbiased as reference if present, otherwise the first observed tuple in AI, program, human order and binary ascending order. Include all observed cells, with no other interaction. Retain the common framing, situation, rank, respondent, position and random terms. For each of the eight binary triples subtract fitted fixed-effect design rows for human minus AI and human minus program at identical other predictors, using Claudia, journalism, bottom rank, female respondent, other region, position 1 and the within-slice means for continuous personal controls. Those nuisance terms cancel exactly.

Report respondent, profile and deck counts by joint cell. Require both agents represented for each contrast, full rank and common gates. Mark missing pairs infeasible without predicting empty cells. Pool custom contrasts as above. For the two anchor contrasts and their respective alternatives use the same two-sided Bonferroni critical value t at 1 − .05/(2 × 16) with each contrast's pooled df. This protects against selecting one reversal among 16. Also show ordinary 95% intervals for reference.

**Reading.** Use a separate `judgement` rule for each comparator. The directional boundary is zero from the claim of superiority. All eight simultaneous lower bounds above zero support preference across these performance combinations. Any upper bound below zero contradicts the universal wording. Otherwise the universal claim remains unresolved, including missing cells unless another cell establishes a reversal. Distinguish negative point estimates from supported reversals. This does not test equality of slopes or overturn the pooled C1 estimate. The results still assume common framing and situation shifts and use the published imputations and covariance.

### 5. Compare status with performance using joint uncertainty

**Secondary SC4, SC5 and SC6, separate, `equally_defensible`, `diagnostic`.** Pages 14, 17–18 and 20 use the ordering of estimates to interpret relative importance. R 145–168 tests other coefficient differences but leaves these gaps untested. The point comparisons describe this sample. Generalising the ordering requires accounting for sampling error in both terms, especially where 1.17 is compared with 1.10.

**Change.** Refit M1 and M2 unchanged. Compare the component estimates and implied point orderings with direct linear contrasts using the common covariance and scalar pooling rule. Let H denote the M1 human coefficient. Within the indicated model set R = β(status_high), O = −β(outcome_neg), B = −β(bias_yes) and T = β(transp_yes). Here B denotes the bias penalty only in these contrasts. Use signed, favourable changes, never absolute values chosen after fitting. Show each component and its sign. If a component reverses its assumed direction, flag that premise as failed and do not translate a signed gap into an absolute ordering.

- SC4 requires M1 gaps H − O, H − B and H − 2T. The multiplier comes from “more than twice” on p. 14.
- SC5 requires M2 gaps O − R, B − R and T − R. These address the ordering only. There is no calibrated threshold for “substantially”.
- SC6 requires the M1 gap (O + B + T) − (H + R). Also report both sums with their own pooled SEs and ordinary 95% intervals. This is the additive comparison on p. 20.

Use two-sided simultaneous intervals for the seven gaps with t at 1 − .05/(2 × 7) and the respective pooled df. Require all contributing coefficients and full covariances, the common gates and positive pooled variance for each gap. No independent-SE approximation or fallback to comparing stars.

**Reading.** Apply a separate `judgement` rule per secondary claim with zero as the exact ordering boundary. All required lower bounds positive with component signs as claimed support that ordering. An upper bound below zero supports the opposite ordering for that component. Otherwise the ordering is unresolved. A failure of the assumed signs precludes endorsing the magnitude reading. Comparable component sizes alone cannot establish which matters more. The gaps concern these particular vignette changes and retain M1/M2 additivity, imputation and uncertainty assumptions. They have no focal verdict weight.

### Limits and exclusions

**Untested absence claims.** C3 and C4 are open but have no core check here. The same limitation applies to SC3 and the framing consistency argument. No supplied source justifies a smallest consequential rating difference, interaction difference or alternative prior for these manipulations. The power value on p. 13 is no practical threshold on this scale. The observed ranking effect and the half-anchor benchmark cannot supply one. Report estimates and compatible intervals, with no equivalence or Bayes-factor verdict. For reproduction retain the distinct M1, M2 and M3 framing tests before the variable is overwritten, identifying M2 by its paragraph on p. 14. Neither a corrected likelihood comparison nor the simpler human model selected on significant controls (p. 22, S3) establishes absence.

**Unresolved threats.** Recruitment and screening logs, the full German texts, pretest records, design-generation records and original currency inputs are unavailable (schema). The release cannot identify selective entry or attrition, verify every cue as delivered, recover the unexplained Methods count, reconstruct original PPP conversions or establish representativeness. The authors acknowledge self-selection and limits of the sample and three situations on pp. 12 and 21. Timing cannot establish comprehension. There is no independent manipulation of supervision or surname, no human serial-number condition and no measured competence expectations, trust or attention process to discriminate explanations (p. 19). Keep causal interpretation to the assigned descriptions. Situation-specific performance and carryover remain possible even if every proposed check holds.

STATUS: ok
