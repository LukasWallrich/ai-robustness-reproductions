# Proposal memo: Schenk, Müller & Keiser (2024), Step 2A

Page references give the PDF page of `intake/paper.pdf` and the printed journal page (PDF + 988). Code line numbers refer to `dossier/code_static/Social Status and AI Schenk Mueller Keiser.R`. Table 3 is on PDF p. 15 (p. 1003).

**Blinding.** I read `intake/prior_knowledge.md`. It records no correction, critique, replication or reanalysis of this study, and it informed none of the checks below. Every check is `outcome_blind`. No analysis was run on study data.

**Summary.** The most consequential threat is to C2. The AI organisational-status effect (b = 0.20, SE 0.09, so z ≈ 2.2 and p ≈ 0.03) is estimated from about 44 AI vignette profiles. Each profile is rated by the same 23–28 respondents of one deck, but the model treats those ratings as independent once a respondent intercept is included. The absence claims C3 and C4 rest only on non-significance and a power statement. A planted coding feature (binary dimensions coded 1/2) leaves the focal slopes unchanged but distorts the M5 agent main effects. Separately, the model comparison behind secondary claim SC3 uses REML AICs of models with different fixed effects.

---

## Part 1. Three-level threat scan (before narrowing)

### Level 1: data processing

1. **Unscreened response quality (C3, C4; also C2).** The paper reports no attention, speeding or straightlining screen. The vignette page time has a minimum of 2.874 s and a skewness of 7.06 (schema), against a reported mean of about 80 s for vignettes of 100–130 words (PDF p. 12 / p. 1000). Careless ratings pull every contrast towards zero. That works in favour of the two absence claims. → **Check E.**
2. **Binary dimensions are coded 1/2, not 0/1 (affects M5 reporting; not a focal slope).** Lines 107–109 apply `as.numeric()` to the factors `status_high`, `outcome_neg`, `transp_yes` and `bias_yes`. The schema confirms that factor indices 1/2 stand for the labels 0/1. The main-effect slopes are unaffected, but in the interaction model (lines 192–196) the `ent_hum` and `ent_cp` main effects are evaluated at `status_high = 0`. That status level does not exist in the design. This explains why the M5/"M6" column prints Agent: Human 0.77 (0.22) where M1 prints 1.17 (0.07). The coding does not touch C1–C4. It is handled inside Check D, which recodes the four binaries to 0/1 before fitting.
3. **Imputation ignores the panel structure (all claims, via the controls).** `mice` runs on the long file with the default predictor matrix, which includes `rowid` as a numeric predictor, `deck_nr`, the outcome and the timer (lines 35–49). It imputes respondent-level income row by row, so imputed income varies within 55–56 respondents per slice (schema). The controls are balanced across the randomised dimensions, and income has a coefficient of 0.00. **This is unlikely to flip any focal claim.** Not proposed.
4. **Count discrepancy.** The Methods text gives 3,648 judgments (PDF p. 12 / p. 1000), while Table 3 and the released rows give 3,468. This is a reproduction note, not an inferential threat.
5. **Deck leverage (C2).** There are only 22 decks, and each AI profile appears in exactly one deck, so one deck's AI profiles could carry the C2 estimate. Check A covers this partly through the deck and profile variance. A leave-one-deck-out range would be diagnostic only and has no non-arbitrary threshold, so it is not proposed.

### Level 2: analytical good practice and inference

6. **Clustering by vignette profile and deck is ignored (C2 most; C1).** All respondents in a deck see the same six profiles (schema: each of the 132 profiles appears in one deck, with 23–28 respondents per deck). The model has only `(1|rowid)` (lines 145–148, 161–164). Any profile-specific deviation is shared by about 26 ratings. That deviation includes interactions not in the model, which the paper itself documents: the situation effects reverse sign between AI and human (Table 3). For contrasts between profiles, the respondent-only standard error is too small by a factor of about √(1 + 25ρ_profile). The authors justify dropping the deck level with an ICC of 0.006 and a rule of thumb that the ICC should exceed 0.05 (PDF p. 13 / p. 1001). That rule concerns deck intercepts, not profiles, and it ignores cluster size: about 158 rows per deck gives a design effect near 1.9 even at an ICC of 0.006. With 44 AI profiles, a profile variance of about 0.1 would raise the C2 SE from 0.09 to about 0.13. → **Check A.**
7. **Absence inferred from non-significance (C3, C4).** H2, H3 and H4 are declared "not corroborated" or "rejected" because p > 0.05. The only support offered for these nulls is the statement that the study had power to detect f² = 0.02 (PDF p. 13 / p. 1001). No equivalence test is reported. → **Check B.**
8. **AIC comparison uses REML fits with different fixed effects (secondary claim SC3).** `lmer` defaults to REML, and `aic_m1` and `aic_m5` average `glanced$AIC` over the imputations (lines 153, 201). REML likelihoods are not comparable across fixed-effect specifications. In addition, M5 forces all other dimension effects to be equal across agents, although M2–M4 show they are not (for example, bias −1.74 for humans against −0.77 for AI). Under 1/2 coding M5 implies a human status slope of 0.20 + 0.26 = 0.46, whereas M4 estimates 0.22. → **Check D, SC3 leg.**
9. **Functional form: a single 7-point item analysed as interval (C2).** 17.9% of ratings sit at the floor (schema). Under randomisation, the OLS mean difference stays consistent for the mean-rating estimand. An ordinal model would change efficiency and the scale of the estimand, not validity. Next to threat 6 it is unlikely to decide C2. Recorded as considered and not run.
10. **No random slopes for within-respondent manipulations (C1, C2).** There are 578 respondents with six ratings each. Respondent-level slope variance τ² adds about τ²/578 to the sampling variance, which is negligible next to the profile clustering in threat 6. Treated as low value here. Not proposed.
11. **Multiplicity (C2).** C2 is one of five hypothesis tests, its p is about 0.03, and the study was not preregistered. However, H5 is tested by one designated coefficient in M2 ("of special interest", PDF p. 14 / p. 1002), not chosen from several results. A Holm correction across distinct hypotheses would at most be equally defensible, and Check A already stress-tests C2's inference. Not proposed.

### Level 3: alignment of test and theory

12. **Carryover and joint evaluation (C1).** Each respondent rates AI, computer-program and human agents doing the same tasks, so the human advantage may partly come from side-by-side contrast or from respondents guessing the hypothesis. The authors tested only linear order × agent interactions (lines 272–278; PDF p. 13 / p. 1001), not first exposure. → **Check C.**
13. **The scope "irrespective of the outcome and the compliance with ethical standards" (C1, SC4) was never tested.** M2 and M4 show a larger human penalty for bias (−1.74 against −0.77) and for negative outcomes (−1.36 against −1.12). The human advantage therefore narrows exactly where performance is worst. The Discussion's "more important who does the task than how" (PDF p. 18 / p. 1006) depends on it not disappearing there. → **Check D, C1-scope leg.**
14. **The H3 test does not match the hypothesis (C4).** H3 concerns anthropomorphic framing (any name) against functional framing. The paper tests functional against the *female* reference, and male against functional. It never tests functional against the pooled named conditions, which is the more direct and more powerful test. → **inside Check B.**
15. **Construct threats that the released files cannot test.**
    - The AI and computer-program vignettes state "without human supervision" (PDF p. 11 / p. 999), so for C1 agent type is confounded with absent oversight.
    - In German, "die künstliche Intelligenz" takes a feminine pronoun. Even "Paul" is followed by "She" in Figure 1 (PDF p. 10 / p. 998), which dilutes the male-name manipulation for H4 (C4). The null gender effect for humans (M4) weakens this as a full explanation.
    - There are no manipulation checks for the AI–computer-program distinction (C3) or for status (C2).
    - A top ranking may signal competence rather than status; the authors acknowledge this on PDF p. 18 / p. 1006.
    - The sample is from Prolific and only three situations were used (authors' caveats, PDF p. 21 / p. 1009).
    - The German vignette texts and the design-generation records are absent (schema).

---

## Part 2. Proposed checks

**Shared conventions for all checks.**
- **Data.** Every check uses the same multiply imputed `mids` object as the anchor rerun: lines 48–49 (seed 20, m = 10, maxit = 10), then the recodes in lines 59–114.
- **Anchor.** Each check is compared with the anchor rerun of the original specification in the same code, not with the printed value.
- **Pooling.** Pooling uses Rubin's rules via `mice::pool` (anchor) or `mice::pool.scalar` (checks). Whenever the complete-data degrees of freedom differ from the anchor's, I also report the anchor pooled with the same df, so the df change is separated from the substantive change.
- **Packages.** All packages come from `env/packages.json`: `mice` 3.16.0, `lme4` 1.1-35.5, `lmerTest` 3.1-3, `broom.mixed` 0.2.9.5, `car` 3.1-2, `carEx` 0.2-0, `nlme` 3.1-162, `clubSandwich` 0.5.11, `dplyr` 1.1.4, `readr` 2.1.5 and `here` 1.0.1.
- **Margins for directional claims.** No external smallest effect size of interest (SESOI) exists for C1 or C2, so δ = 0.5 × the rerun anchor estimate. This margin is descriptive: it supports "below half the estimate in this sample", never "no meaningful effect".
- **Fitting failures.** An interruption is resumed with the same specification and never triggers a fallback.

### Check A: dependence by vignette profile and deck (C1, C2; core)

- **Claims and statistics.** C2: `t3_m2_orgstatus_b` and `t3_m2_orgstatus_se` (M2, `status_high`). C1: `t3_m1_human_b` and `t3_m1_human_se` (M1, `ent_hum`).
- **Threat and evidence.** This is scan threat 6.
  - Profiles are nested in decks, and each is rated by every respondent of that deck (schema: 132 profiles, one deck each, 23–28 respondents per deck).
  - The models have only `(1|rowid)` (lines 145–148, 161–164).
  - The authors justify omitting the deck level by an ICC rule of thumb (PDF p. 13 / p. 1001).
  - Table 3 documents interactions that the model leaves out, for example the situation effect of AI against human.
- **Single change.** The random-effects structure is changed to match the clustered assignment in the design: `(1|rowid) + (1|deck_nr) + (1|profile_id)`. `profile_id` is the concatenation of the coded `situation`, `entity`, `ant_gender`, `status_high`, `outcome_neg`, `transp_yes` and `bias_yes`. Inference uses Satterthwaite df.
- **Full effective specification.** Everything else stays as in the original:
  - M2 formula from lines 161–164 on `filter(MI_data, ent_ai == 1)`, and M1 formula from lines 145–148 on the full data.
  - The same fixed effects, controls, `vignette_order`, the 1/2 coding of the binaries (slopes unaffected), REML and the default `lmerControl`.
  - For each imputation, take the estimate, SE and Satterthwaite df from `lmerTest`. Pool with `mice::pool.scalar(Q, U, n = ν̄ + 1, k = 1)`, where ν̄ is the mean Satterthwaite df across imputations, which gives Barnard–Rubin df. Report the 95% CI.
  - The point estimate can move slightly because the GLS weights change. That is inseparable from the change and is recorded.
- **Cells.**
  - A0: anchor rerun (mice default pooling).
  - A0s: anchor with Satterthwaite pooling, to separate the df convention.
  - A1 (primary): crossed random intercepts, as above.
  - A2 (cross-check that does not share the normal random-effects approximation): `nlme::lme(fixed = same, random = ~1|rowid, method = "REML")` with the `clubSandwich::vcovCR(type = "CR2", cluster = deck_nr)` variance and `coef_test(test = "Satterthwaite")`, pooled the same way. Deck is the unit of clustered assignment, with 22 clusters, hence CR2 with Satterthwaite df.
- **Cell logic.** The leg label comes from A1. A2 is reported next to it; if A2 disagrees with A1 on lo > 0, both are reported and the label is unchanged.
- **Standing: `correction`.**
  - When profile-level variance is positive, the respondent-only SE is biased downwards for contrasts between profiles. Treating repeated stimuli as fixed is a recognised error (Judd, Westfall & Kenny 2012, *JPSP* 103:54–69). With clustered assignment the SE must reflect the clusters (Abadie, Athey, Imbens & Wooldridge 2023, *QJE* 138:1–35).
  - The corrected model nests the original (σ²_profile = σ²_deck = 0), so it costs nothing when the dependence is absent.
  - The authors' ICC argument does not address profiles.
  - The strongest counter-argument is that inference conditional on the 132 fixed profiles is legitimate. But the paper generalises to "using AI" in high-status organisations, beyond these vignettes, and the D-efficient fraction identifies main effects only under no interactions, which the paper's own results contradict. If a reviewer judges this argument incomplete, the fallback standing is `equally_defensible`.
- **Estimand relation.** `same_estimand`: same population, contrast and scale; only the variance model changes.
- **Rule.** Directional, from `verdict_calibration.md`. δ = 0.5 × the A0 estimate (descriptive); w₀ = the A0 95% CI width.
- **Gates and fallbacks.**
  - G1: exactly 132 distinct `profile_id` values in the full data, each in exactly one `deck_nr`, with 23–28 ratings each. If G1 fails, A2 becomes the primary cell.
  - G2: no lme4 convergence warning in any imputation. If one appears, refit that imputation with `optimizer = "bobyqa"`, then `"Nelder_Mead"`. If warnings remain, run `lme4::allFit` and accept the fit if the focal estimates agree within 1e-3 across converged optimisers; otherwise the cell is infeasible and counts as `indeterminate`.
  - A singular fit, with σ²_deck or σ²_profile at 0, is a valid result, not a failure. Variance components are reported.
- **Expected outcomes.**
  - C2 `holds`: the status effect survives honest clustering.
  - C2 `weakened_uncertain`: the claim rests on treating about 26 ratings of the same vignette as independent, so H5 is suggestive, not established.
  - `does_not_hold` is very unlikely, given the estimate. Because the standing is a correction, it would make C2 Not supported.
  - C1 is expected to hold: b = 1.17 against SE 0.07. That confirms the main result is not an artefact of the variance model.
- **Duration.** About 10 minutes.

### Check B: equivalence tests for the absence claims, at the paper's own stated effect size (C3, C4; core)

- **Claims and statistics.**
  - C3: `t3_m1_cp_b` and `t3_m1_cp_se`.
  - C4: `t3_m2_male_b/_se`, `t3_m2_functional_b/_se`, `txt_p14_framing_eq_f/_p` (the male − functional contrast in M2) and `t3_m1_male_b/_se`, `t3_m1_functional_b/_se`.
- **Threat and evidence.** Scan threats 7 and 14. The nulls are judged by p > 0.05 (PDF pp. 14, 19–20 / pp. 1002, 1007–1008) and backed by "sufficient power to detect even very small effects of f² = 0.02" (PDF p. 13 / p. 1001). H3 is tested only against the female-name reference.
- **Single change.** The decision rule changes from non-significance to two one-sided tests (TOST, α = 0.05 per side, equivalent to a 90% CI) against a fixed margin. The model is the unchanged anchor M1 and M2 (lines 145–148, 161–164): REML, `(1|rowid)`, mice default pooling and dfcom as recorded from the anchor's `pool()`.
- **Contrasts.** Linear combinations c′β are computed per imputation as c′β̂ with variance c′V̂c and pooled with `pool.scalar(n = dfcom_anchor + 1, k = 1)`. The coded β uses female framing as the reference.
- **Margin.** The paper states f² = 0.02 as the smallest effect it is powered to detect, and uses that statement to support the nulls. The margin is fixed in f² units from the paper and mapped to the raw 1–7 scale for each contrast by a locked formula: b_Δ = √(0.02 · σ̂² · n · c′(X′X)⁻¹c).
  - σ̂² = σ̂²_u + σ̂²_e from the anchor model (M1 for M1 cells, M2 for M2 cells), averaged over imputations.
  - X is that model's fixed-effects design matrix with intercept, n is its number of rows, and the term is averaged over imputations.
  - For a single dummy, this reduces to f² = b² · Var_partial(x) / σ².
  - Expected margins are about 0.45–0.55 scale points.
  - The conversion uses sample variance components only as a scale mapping. The margin is computed from the anchor before any check result is seen and is then fixed.
  - Descriptive benchmark only: I also report whether each 90% CI excludes ±0.20, the printed AI status effect that the paper treats as meaningful. Because that value is estimated from the same sample, this supports a sentence about this sample and not an equivalence verdict.
- **Cells (all M2 unless marked).**
  - B-H4: male − female, coefficient `agent_male`.
  - B-H3: serial number − mean of the two names, c: `serialnr` − ½·`agent_male`.
  - B-tab: serial number − female, coefficient `serialnr`.
  - B-F: male − serial number.
  - B-C3 (M1): `ent_cp`.
  - Reported but outside the logic: M1 male and M1 functional.
  - B2: every cell rerun under Check A's random-effects structure. This is reported only; it shows the shared assumption that B keeps and A challenges.
- **Cell logic.**
  - C3 leg = B-C3.
  - C4 leg = the weakest label among B-H4, B-H3, B-tab and B-F. The claim is a conjunction: "neither anthropomorphic nor gender framing had an effect" for the AI the hypotheses concern.
- **Standing: `correction`.** A non-significant test does not establish absence (Altman & Bland 1995, *BMJ* 311:485). An equivalence test against a fixed margin is the established test of an absence claim (Lakens, Scheel & Isager 2018, *AMPPS* 1:259–269). The margin comes from the paper's own power claim, which is the argument the authors offer for these nulls.
- **Estimand relation.** `same_estimand`.
- **Rule.** Equivalence claim with a fixed margin, from `verdict_calibration.md`, applied at the 90% level:
  - `holds` if the whole interval lies within ±b_Δ;
  - `does_not_hold` if the interval excludes zero and |estimate| ≥ b_Δ;
  - `weakened_uncertain` if it excludes zero with a smaller estimate;
  - otherwise `indeterminate`.
- **Gates.** The anchor model fits must pass the convergence gate of Check A G2. X′X must be non-singular. If `pool.scalar` returns a non-finite df, the cell is infeasible and counts as `indeterminate`.
- **Expected outcomes.**
  - `holds`: the absence claims are supported, but only in the sense of no difference as large as the paper's own minimal detectable effect (about 0.5 points). The descriptive ±0.20 line shows whether smaller but theoretically relevant differences are excluded.
  - `indeterminate`: the data cannot distinguish "no effect" from an effect of the size the authors call detectable, so "no differences were found" overstates the evidence.
  - `does_not_hold` or `weakened_uncertain`: the framing or computer-program contrast is real, and the abstract's null sentence is wrong.
  - B-H3 adds the better-aligned anthropomorphism test.
- **Duration.** About 5 minutes.

### Check C: first-exposure (between-subjects) agent contrast (C1; separate)

- **Claim and statistic.** C1, the human − AI contrast (`ent_hum`).
- **Threat and evidence.** Scan threat 12. Respondents rate all agent types for the same tasks. Carryover was probed only by linear order × agent interactions (lines 272–278; PDF p. 13 / p. 1001).
- **Single change.** The analysis is restricted to `vignette_order == 1`: one rating per respondent (578 rows), presented before any comparison was possible.
- **Full effective specification.**
  - OLS (`lm`) with the M1 fixed effects: `ent_hum`, `ent_cp`, `agent_male`, `serialnr`, the four binaries, `sit_med`, `sit_job`, `gender_male`, `gender_other`, `education_years`, `age`, `hhincome`, `country_ger` and `country_swiaut`.
  - There is no random intercept, because each respondent has one row, and no `vignette_order` term, because it is constant.
  - Variance: `clubSandwich::vcovCR(type = "CR2", cluster = deck_nr)` with Satterthwaite df, because first-position profiles repeat within decks.
  - Pooling across the 10 imputations uses `pool.scalar` with ν̄ = mean Satterthwaite df. The anchor cell is the M1 rerun.
- **Cells.**
  - C0: M1 anchor.
  - C1 (primary): first exposure.
  - Reported descriptively: the CP − AI contrast at first exposure (low power, no label).
- **Standing.** `equally_defensible`. Separate evaluation is a defensible estimand for "using AI is judged less acceptable", but within-subject designs are also standard.
- **Estimand relation.** `changed_estimand`: the population of first exposures, with the effect under separate rather than joint evaluation. It never contradicts C1.
- **Rule.** Directional, with δ = 0.5 × the M1 anchor `ent_hum` estimate (descriptive), using 95% CIs. The label is reported beside C1 and does not change it.
- **Gates and fallbacks.**
  - The design matrix must have full column rank, and the first position must contain at least 100 AI rows and at least 100 human rows.
  - If the rank is deficient, drop the respondent controls. This is valid under randomisation and is reported as such.
  - If the agent counts fail, the cell is infeasible.
- **Expected outcomes.**
  - `holds`: the human advantage exists without side-by-side comparison, so it is not a joint-evaluation artefact.
  - `weakened_smaller`: side-by-side contrast inflates the within-subject 1.17.
  - `does_not_hold`: C1 is a product of the within-person design and does not describe separate judgments.
- **Duration.** About 2 minutes.

### Check D: agent-specific coefficients for every dimension (C1 scope and SC3; separate)

- **Claims and statistics.**
  - Leg D1: secondary claim SC3, "the effect of organizational ranking is highly consistent across human agents, AI, and simple computer programs" (PDF p. 21 / p. 1009). Its support is the M5 interaction terms and AIC 13,131 against 13,136 (PDF p. 17 / p. 1005).
  - Leg D2: C1's scope, "irrespective of the outcome and the compliance with ethical standards" (PDF p. 18 / p. 1006), together with SC4.
- **Threat and evidence.** Scan threats 2, 8 and 13.
  - The AIC comparison uses REML fits (lines 153, 201).
  - M5 restricts all non-status effects to be common across agents, although Table 3 shows they differ.
  - The 1/2 coding (lines 107–109) makes the M5 agent main effects refer to a non-existent status level.
  - Agent-specific penalties for bias and outcome are visible in M2 and M4 but were never tested.
- **Single change.** Every vignette dimension is allowed to differ by agent within one pooled model.
- **Full effective specification.**
  - Recode `status_high`, `outcome_neg`, `transp_yes` and `bias_yes` to 0/1 (x − 1). This is an exact reparameterisation.
  - Gate: M1 refitted on the recoded data must reproduce every A0 slope within 1e-8 relative.
  - Fit `acceptance ~ (ent_hum + ent_cp) * (status01 + agent_male + outcome01 + transp01 + bias01 + sit_med + sit_job) + serialnr + ent_cp:serialnr + gender_male + gender_other + education_years + age + hhincome + country_ger + country_swiaut + vignette_order + (1|rowid)`, with REML. The `ent_hum:serialnr` term is structurally empty and omitted.
  - The respondent controls, order term and random intercept are common to all agents, as in M1.
  - Linear contrasts are pooled per imputation with `pool.scalar`, using the anchor's dfcom.
  - Joint tests use `carEx::linearHypothesis` on the `mira` object, the same pooled-Wald machinery the authors used (lines 155–156).
  - For AIC, refit with `REML = FALSE` and average over imputations as the authors did.
- **D1 cells (SC3).**
  - Agent-specific status effects with 95% CIs: AI = `status01`; CP = `status01 + ent_cp:status01`; human = `status01 + ent_hum:status01`.
  - The joint 2-df test of `ent_hum:status01 = ent_cp:status01 = 0`.
  - ML-based AIC: (i) M1 against M5, the authors' pair; (ii) the full model with and without the two status × agent terms.
  - Cross-reference: the M5 agent main effects after 0/1 recoding.
- **D2 cells (C1 scope).**
  - Primary: the human − AI predicted difference in the least favourable performance cell (negative outcome, biased, opaque). It is averaged with equal weights over the three situations, the two name framings and the two status levels; the controls cancel.
  - Also reported: the gap within biased vignettes only and within negative-outcome vignettes only, each averaged over the remaining dimensions.
- **Standing.**
  - D1: the corrected test is a `correction` of the REML-AIC comparison. REML likelihoods are not comparable across fixed-effect structures (Pinheiro & Bates 2000, *Mixed-Effects Models in S and S-PLUS*), and lme4's `anova` refits with ML for this reason. The leg is `diagnostic` because it targets a secondary claim.
  - D2: `equally_defensible` model, `changed_estimand` (a sub-region of the vignette universe).
- **Rule.**
  - D1: no claim label. SC3 is an absence-of-heterogeneity claim with no defensible SESOI, so no equivalence verdict is possible. Report the estimates, the intervals, the joint test and the ML-AIC difference.
  - D2: directional rule with δ = 0.5 × the M1 anchor `ent_hum` (descriptive) and 95% CIs, reported beside C1.
- **Gates and fallbacks.**
  - Recode gate as above. If it fails, stop and report a coding error.
  - The full fixed-effect matrix must have full column rank in every imputation, judged by lme4's "rank deficient … dropping" message. If terms are dropped, contrasts that do not involve them are still computed and those that do are infeasible.
  - Convergence follows Check A G2.
- **Expected outcomes.**
  - D1. If the agent-specific status effects are similar, the CIs of their differences are narrow, and the ML-AIC favours the common slope, then SC3's reading survives a correctly specified comparison. If the human status effect differs or the AIC preference reverses, the theoretical argument loses its empirical support. That argument favours confirmation bias over AI-specific uncertainty (PDF p. 19 / p. 1007) and holds that "theories of organizational status are equally applicable" (p. 1009). Either way, the printed AIC comparison is not valid evidence.
  - D2 `holds`: humans keep a clear advantage even when they perform worst.
  - D2 `weakened_smaller` or `does_not_hold`: the "irrespective of performance" wording and the "who rather than how" conclusion need narrowing to typical or favourable performance.
- **Duration.** About 10 minutes.

### Check E: excluding speeders and straightliners (C3, C4, with C2 reported; separate)

- **Claims and statistics.** C3 and C4: the same cells as Check B. C2: `t3_m2_orgstatus_b`.
- **Threat and evidence.** Scan threat 1: no quality screen (PDF pp. 12–13), a timer minimum of 2.874 s and a skewness of 7.06 (schema). Random responding biases contrasts towards zero, which favours the absence claims.
- **Single change.** Respondents flagged as low quality are excluded with all six of their rows. The models, contrasts, pooling and margins are otherwise exactly those of Check B (for C3 and C4) and of the M2 anchor (for C2).
- **Cells.**
  - E1 (primary), speeding. A row's relative speed is the median `timer_page_submit` over all ratings of the same `profile_id`, divided by the row's time. The respondent index is the median of their six relative speeds, and a respondent is flagged if the index is 2.0 or higher, that is, typically answering in under half the time others needed for the same vignette. This adapts the page-relative speed index of Leiner (2019, *Survey Research Methods* 13:229–248). The cutoff of 2.0 is a locked judgement.
  - E2, straightlining: the six ratings are identical even though outcome and bias vary across the respondent's vignettes.
  - E3: the union of E1 and E2.
- **Standing.** Excluding on behaviour recorded during the vignettes conditions on post-treatment information, so the check is `changed_estimand`, role separate. It is never a correction.
- **Rule.**
  - C3 and C4: the equivalence rule of Check B with Check B's fixed margins.
  - C2: the directional rule with δ = 0.5 × the A0 M2 estimate.
  - All labels are reported beside the claims and never change them.
- **Gates.**
  - Timer validity: the codebook says "Umfrage refers to the introduction page". If 90% or more of respondents have an identical `timer_page_submit` on all six rows, the field is not a per-vignette time, so E1 and E3 are infeasible and only E2 runs.
  - If fewer than 6 respondents (1%) are flagged in a cell, the cell is reported as unable to change anything; it is still run.
  - Convergence follows Check A G2.
- **Expected outcomes.**
  - Unchanged equivalence labels: the absence claims are not produced by inattentive respondents.
  - A computer-program or framing contrast that leaves the equivalence region among attentive respondents: the nulls were partly diluted by noise.
  - C2 is expected to stay or strengthen. A loss would suggest that the status effect is carried by fast, shallow responding.
- **Duration.** About 5 minutes.

### Shared assumptions and coverage

- Checks B, C, D and E keep the respondent-only variance structure that Check A challenges, except where noted. Their intervals are conditional on it, and B2 shows the effect for the absence claims.
- Check A keeps the main-effects mean structure that Check D relaxes.
- Each open focal claim has at least one core leg: C1 (A), C2 (A), C3 (B) and C4 (B).

### Threats the released data cannot test

These go to `unresolved_threats`:
- For C1, the confound of agent type with "without human supervision".
- The German grammatical gender of "die künstliche Intelligenz", which undercuts the male-name framing for C4.
- The absence of manipulation checks for the AI–computer-program distinction (C3) and for status (C2).
- Whether a top ranking manipulates status or perceived competence (C2).
- Generalisation beyond German-speaking Prolific respondents and the three situations.
- The German vignette wording, cognitive pretests and design-generation records, which are not released, so the D-efficiency and the profile balance behind the fraction cannot be verified independently.

### Considered and not run

- Ordinal CLMM (threat 9): it changes efficiency and estimand scale, not validity under randomisation.
- Respondent random slopes (threat 10): their variance contribution is negligible with 578 respondents.
- Holm correction across hypotheses (threat 11): H5 has one designated test.
- Leave-one-deck-out (threat 5): diagnostic only, with no threshold.
- Imputation respecification (threat 3): the controls are orthogonal to the randomised dimensions.
- Dropping the controls: theatre in a randomised design.

STATUS: ok
