# Proposal memo: Ballinger & Crocker (2020), JPSP

Sources read: `intake/claims.md`, `intake/targets.yaml`, `intake/paper.pdf`, `intake/supplement.pdf`, `intake/prior_knowledge.md`, `dossier/schema_summary.md`, `dossier/code_static/` (all 15 scripts), `env/`, `rubrics/`. Page numbers are PDF pages of `intake/paper.pdf`; "Supp." pages are supplement pages; code lines are upstream line numbers in `dossier/code_static/`. Nothing was run on study data. `intake/prior_knowledge.md` was read, but it did not inform any check below, so every proposal is `outcome_blind`.

## Part 1. Three-level threat scan (before narrowing)

Each item gives the level, the claim, the threat and the evidence.

**Level 1: data processing**

1. **Study 4 "Z" variables are centred but not scaled (C2, C3, C5).** In the Study 4 CSV and in the Study 4 sheet of the pooled "standardized" workbook, the Z-prefixed threat indicators, manipulation checks, inclusion and valuing items, and the moderators LEI, NTB and Conservatism have exactly the same range width as the raw 1–7 items. Examples: ZBECUT runs from −1.19 to 4.81, and ZGD_Valued and ZWhites_Included move in steps of 1.000. Their implied SD is therefore 1.00. In every other study, and for ZCG and ZSI within Study 4, the implied SDs range from 0.5 to 2.1 (schema, Study 4 and "Pooled standardized, Study 4" profiles). The paper says "all dependent measures were standardized" (p. 27) and "standardized within study" (p. 74). The Study 4 single-item SEs in Table 3 (.20, .16, .13 against about .11) and the inflated meta-analytic SEs for Whites included and Whites valued (.10 and .09 at n = 960 and 802, p. 77) fit raw-unit Study 4 rows.
2. **Study 5 and 6 Bayesian models run before the stated exclusions (C2, C3, C4).** The comparison subsets are built before the race and data-quality filters: `WR6_CBMC`/`WR6_MCEMC` at Study 6 lines 51–54, but `Race == 8` at line 82 and `Master_Outlier == 0` at line 103. Study 5 has the same order (lines 47–48 against 71 and 92), and so do 6p and 7. The models use these unfiltered subsets (Study 6 lines 263–301 and 427–465). Supplement Tables S40 and S44 ("all participants") match Table S36 and Table 8 up to MCMC noise. Study 5's all-participant BF01 is 1,446.69 (Supp.), against 1,449.85 in the main text. The printed "N = 277" and "N = 327" analyses (pp. 56, 68) are therefore in effect all-participant analyses. This is mainly an Axis A/B matter. A rerun with the stated exclusions would condition on post-treatment quality checks; failing them predicted manipulation strength (p. 68), so such a rerun is a `changed_estimand` diagnostic at most.
3. **The meta-analysis pools excluded participants silently (C2–C5).** The meta script filters only on `Race == 8` (meta line 71) and never on `Master_Outlier`. N = 1,998 equals the sum of all sheet rows (199 + 258 + 407 + 365 + 324 + 123 + 322; schema). The coworker-race N of 457 is Study 2 plus all of Study 3. Pooling everyone is consistent with intention-to-treat and with the all-participant supplement results, so it is unlikely to flip a claim. It is not proposed.
4. **Multivariate meta models drop incomplete rows (C2).** Study 6p has no performance-expectation indicator (6p script lines 207–213 use three indicators). brms drops rows with any missing response in `mvbind`, so 6p's CB/MC rows are likely absent from the four-indicator meta model (meta line 774). Table 9 nevertheless prints N = 1,417 for three indicators and 1,354 for performance (p. 77). This is a reporting and Axis A issue; one pilot's exclusion is unlikely to flip the claim.
5. **Study 1 population and weights (C1).** The code keeps `Race of respondent == "White"` only (Study 1 line 21). The workbook has no Hispanic-origin field and no survey weight, strata or PSU (schema). The paper's "non-Hispanic White" sample (p. 14) and the GSS's post-2004 nonresponse-subsample weighting therefore cannot be reproduced. **Untestable from the released files.** It could be tested only as a `separate` check from the public GSS file.

**Level 2: analytical good practice**

6. **Prior scale drives the multivariate BF01 (C2, and the univariate absence BFs in C3).** Every H1 model puts N(0, 1) on each standardised policy effect (for example meta lines 101–108). The four-indicator BF01 therefore carries a four-fold Occam penalty. Study 4 shows credible increases of .33 SD in bias expectations and in reduced belonging, yet BF01 = 23.36 "strong" for the null (p. 47). In Study 6, all four indicators move in the threat direction (.10–.28, three nearly credible), yet BF01 = 93.04 (Supp. p. 41). The paper defends N(0, 1) by citing the field's average effect, d = 0.43 with SD = 0.30 (p. 28), which implies a much narrower distribution of plausible effects. → **Check 1.**
7. **The same prior issue applies to the interaction BFs (C5).** The interaction coefficients get N(0, 1) (meta lines 238–241 and following). The policy × ideology interaction on bias expectations is credible, βest = .12 [.05, .19], yet BF01 = 1,872.98. The coworker-race BF01 is 92.82 with four wide interaction priors (p. 82). → **Check 4.**
8. **Study 1 ignores wave-level dependence with only six clusters (C1).** Respondent-level OLS of standardised outcomes on year (Study 1 lines 131 and 163) treats 2008–2018 as six fixed waves. Inference on a secular trend has about four degrees of freedom at the wave level. The authors computed year ICCs (lines 124–128) but did not use them. The harm trend, β = −.013 with SE = .004 (p. 16), is the leg most exposed. → **Check 3.**
9. **The BF method in the code differs from the Methods (C2–C5).** Every script calls `brms::bayes_factor` (bridge sampling), but p. 30 states the Savage–Dickey density ratio. Each BF is a single run with no recorded Monte Carlo error. Several seeds exceed R's integer range (e.g. `seed = 7225667447`, meta line 495). This is a reproduction and Axis A matter; it is built into Check 1 as a cross-check rather than run as a separate check.
10. **The meta-analysis has a random intercept and no random slope for policy (C2, C3).** The policy effect is fixed across seven studies (meta line 774), even though the per-study bias effects range from .08 to .33. HDIs for a claim generalised across studies are therefore too narrow. The authors note that their ROPE ignores the study random effect (p. 76 fn. 18). The direction of any change is ambiguous: wider intervals help "not credible" but hurt equivalence. With seven studies, τ is weakly identified. Considered, not proposed.
11. **Release-era default priors differ from the pinned brms (anchor issue, all Bayesian claims).** The paper states student-t(3, 0, 10) for sigma (p. 28), the release-era default. brms 2.22's defaults are data-scaled with scale 2.5, and the default for sd(Study) has changed in the same way. The anchors must set these explicitly or they will not refit the original specification.

**Level 3: alignment of test and theory**

12. **Absence is inferred from a 95% HDI that includes zero (C2, C3).** The paper says: "a null effect … was among the 95% most credible values … This allowed us to reject the exclusion hypothesis" (pp. 29–30). The joint BF01 is then read as "no increase" even where two of four indicators credibly increase (Study 4; meta-analysis .18 and .21, p. 77). The paper's own ROPEs (±.145 to ±.179) are stated but never used as an equivalence rule. → **Check 2.**
13. **A directional hypothesis is tested with a two-sided alternative (C2, C5).** The exclusion hypothesis predicts more threat, but H1 places half its mass (an orthant fraction of 15/16 in four dimensions) on effects that predict less or mixed threat. This inflates BF01 when the observed effects lean toward threat. Changing to a directional hypothesis would be a second, separate change to the alternative, so it is recorded under considered-not-proposed rather than added to Check 1.
14. **Construct drift in the threat composite (C2, C3).** In Studies 2–3, "belonging" is two items about being "included in CCG's definition of diversity" (p. 23), which overlaps with the exclusion measure of C3. Studies 4–5 use Cheryan items (pp. 43, 55), and 6p omits performance expectations. The meta-analysis pools these as one indicator. Measurement invariance cannot be tested with the released composites. **Untestable from the released files** beyond descriptive comparison.
15. **Manipulation strength and sensitivity of the self-report measures (C2, C4).** The colorblind condition was also rated as valuing group differences (Study 2: M = 5.00, SD = 2.26, against 5.88; p. 26). A null on threat may therefore reflect a weak contrast, not nonzero-sum construal. The authors raise this on p. 65, and Study 6 addresses it partly. The C1 abstract also generalises from one preferential-hiring item to "diversity policies" (p. 4). **Not testable as a consequential check from the released files.** The possible sample overlap with the 2018 thesis (`intake/prior_knowledge.md`) bears on the independence of the evidence and is also untestable here.

## Part 2. Proposed checks

Five checks are proposed. Checks 1–4 address analytic and inferential choices; Check 5 addresses the largest data-processing defect. Each check compares against a refit of the original specification on the same data (the anchor), not against the printed numbers.

**Anchor conventions shared by all Bayesian checks:**
- The original brms formulas, subsets and priors are kept.
- sigma and sd(Study) priors are set explicitly to student_t(3, 0, 10), matching p. 28 and the release-era defaults. rescor uses lkj(1).
- `save_all_pars = TRUE` becomes `save_pars = save_pars(all = TRUE)`.
- Sampling uses 4 chains with 10,000 iterations and 5,000 warmup. adapt_delta is 0.99 in the meta-analysis, as in the original, and the brms default (0.8) per study.
- Original seeds are kept where they fit in an R integer; otherwise the seed is 20261209. New fits use seed 20261209.
- MCMC gate: R-hat ≤ 1.01, bulk and tail ESS ≥ 400, and no divergences. If a completed fit fails the gate, it is refitted with adapt_delta 0.95 per study or 0.999 with max_treedepth 15 in the meta-analysis. If it fails again, iterations are doubled (20,000 with 5,000 warmup). If it still fails, the cell is `indeterminate`, with its cause recorded.
- BF gate: log marginal likelihoods come from `bridgesampling::bridge_sampler(fit, method = "normal", repetitions = 10)`, and BF01 uses the median log marginal likelihood of each model. If the range across repetitions spans a category threshold, both models are refitted with 40,000 iterations (5,000 warmup) and the BF is recomputed. If it still spans the threshold, the cell is `indeterminate`.
- BF categories are locked to Jeffreys (1961), whom the paper cites without printing cut-offs: 10^0.5 ≈ 3.16 (moderate/substantial), 10 (strong), 10^1.5 ≈ 31.6 (very strong) and 100 (decisive). A cell's "claimed" threshold is the lower bound of the paper's verbal label for that BF. Where the paper gives no label, it is the Jeffreys grade of the printed value.

### Check 1: Prior-scale sensitivity of the absence Bayes factors (C2, C3)

- **Claims and statistics.**
  - C2: `t1_threat_bf01`/`s2_threat_bf01_text` (Study 2, decisive, ≥100); `t2_threat_bf01`/`s3_threat_bf01_text` (Study 3, "strongly", ≥10); `t3_threat_bf01`/`s4_threat_bf01_text` (Study 4, strong, ≥10); `t5_threat_bf01`/`s5_threat_bf01_text` (Study 5, decisive, ≥100); `ts36_threat_bf01` (Study 6, "strong", ≥10); `t9_threat_bf01`/`meta_threat_bf01_text` (meta-analysis, strong, ≥10).
  - C3 absence parts: `t3_incl_bf01`/`s4_incl_bf01_text` ("moderately", ≥3.16), `t3_wval_bf01`, `t5_incl_bf01`, `t5_wval_bf01`, `t9_incl_bf01`/`meta_incl_bf01_text` ("favored", ≥3.16) and `t9_wval_bf01`. Unlabelled cells take the Jeffreys grade of the printed value.
- **Threat and evidence.** This is item 6 of the scan. Under N(0, 1) on standardised effects, the multivariate BF01 against an alternative that is wide in four dimensions favours the null even when two indicators rise by a third of an SD. Examples are Study 4 (p. 47: .33 and .33, both credible, BF01 = 23.36) and Study 6 (Supp. p. 41: all four positive, BF01 = 93.04). The paper justifies the prior with a field benchmark (p. 28) that implies far smaller effects than N(0, 1). When the data dominate, BF01 scales roughly with σᵏ for k tested effects, so the result is highly sensitive to σ.
- **Single change.** The prior on the policy coefficient(s) changes from N(0, 1) to N(0, 0.524) in every H1 model listed. The value 0.524 is √(0.43² + 0.30²): the zero-centred normal whose mean squared effect equals that of the field distribution the paper cites (Richard, Bond & Stokes-Zoota, 2003, as reported on p. 28).
- **Full effective specification.**
  - **Per study, multivariate:** `brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ Diversity.f, family = gaussian, rescor = TRUE)`. Diversity.f is numeric −0.5/+0.5 on the subset each original script uses: Study 2 line 173, Study 3 line 183, Study 4 line 245, Study 5 line 231 (`WR5_CBMC`) and Study 6 line 269 (`WR6_CBMC`). Priors: b ~ N(0, 0.524) per response, Intercept ~ N(0, 1) per response, sigma ~ student_t(3, 0, 10), rescor ~ lkj(1). H0 has the same specification without Diversity.f.
  - **Meta-analysis:** the same with `+ (1|Study)` on `WR_CBMC` (meta lines 768–774), sd(Study) ~ student_t(3, 0, 10) and adapt_delta 0.99.
  - **C3:** the univariate analogues (Study 4 lines 488–540; Study 5 lines 747 and 803; meta lines 591–692). Only the b prior changes.
  - **Unchanged:** H0 fits are prior-invariant for b, so the anchor H0 fits are reused. Data, subsets, the Study 4 scaling and the unfiltered Study 5–6 subsets are all kept.
- **Cells.** In every model, the anchor (σ = 1, rerun) is compared with the primary cell (σ = 0.524). A stress cell at σ = 0.25, half the primary scale (a "small effects" alternative), is reported but never changes a label. As a cross-check, a Savage–Dickey ratio is computed for each H1 at each σ: the multivariate-normal approximation to the posterior of the b vector, evaluated at 0 with `mvtnorm::dmvnorm`, divided by the prior density at 0. It addresses the Methods statement on p. 30. It shares no approximation with bridge sampling and does not decide labels.
- **Standing: `equally_defensible`.** N(0, 1) is a common weakly informative choice, and the paper argues for it. A prior matched to the field distribution that the paper itself cites is an equally competent alternative. Neither is decisively better, because BF calibration depends on the alternative one wants to test.
- **Estimand relation: `same_estimand`.** The data, model, contrast and scale are unchanged; only the alternative hypothesis's prior differs.
- **Rule** (Bayes factor for the claimed hypothesis, `rubrics/verdict_calibration.md`): `holds` if BF01 ≥ the claimed threshold; `weakened_smaller` if 3.16 ≤ BF01 < claimed; `indeterminate` if 1/3.16 < BF01 < 3.16; `does_not_hold` if BF01 ≤ 1/3.16. No margin is needed beyond the locked categories. The source of the prior is p. 28.
- **Leg logic.** The C2 leg takes the weakest of its six cells, since the claim combines all five studies plus the meta-analysis. The C3 leg takes the weakest of the absence cells listed.
- **Gates and fallbacks.** The shared MCMC and BF gates apply. A cell whose anchor does not reproduce the printed BF01 within its own Monte Carlo spread is still evaluated against the anchor rerun, and the discrepancy is reported under Axis A.
- **Packages.** brms 2.22.0, rstan 2.32.7, bridgesampling 1.2-1, posterior 1.8.1, mvtnorm 1.5-0, haven 2.6.0, readxl 1.6.0, dplyr 1.2.1.
- **What a sceptic concludes.**
  - **holds:** the "no increase" verdicts do not depend on an over-wide alternative, and C2's Bayesian evidence stands as printed.
  - **weakened_smaller:** the data still favour the null, but the "decisive" or "strong" language comes from the prior; the claim should be stated as moderate evidence.
  - **indeterminate:** under a prior calibrated to typical effects, the data do not discriminate, so the five experiments did not show "no increase".
  - **does_not_hold:** a defensible alternative is favoured; for Studies 4 and 6, the data would then be read as a threat increase that the original prior masked.
- **Expected duration** (for scheduling only): about 5 hours, comprising 12 multivariate and 8 univariate H1 refits with bridge sampling. The meta fits take most of the time.

### Check 2: Equivalence test of the absence claims against the paper's own ROPEs (C2, C3)

- **Claims and statistics.**
  - Core: C2 meta-analysis `t9_bias_{b,hdi_lo,hdi_hi}`, `t9_belong_*`, `t9_negaff_*` and `t9_perf_*`; C3 meta-analysis `t9_incl_*` and `t9_wval_*`.
  - Descriptive per-study cells: `t1_*`, `t2_*`, `t3_*` and `t5_*`, using the four threat indicators plus Study 4 and 5 inclusion and Whites-valued.
- **Threat and evidence.** This is item 12 of the scan. The paper treats an interval containing zero as rejecting the exclusion hypothesis (pp. 29–30). It also lets a joint BF01 override credible per-indicator increases: the meta-analysis shows bias .18 [.07, .29] and belonging .21 [.10, .32] (p. 77), which the authors themselves call "credible" (p. 78). An interval containing zero is not evidence of absence. The paper does state fixed regions of practical equivalence: ±.145 for Study 2 (p. 20), ±.150 for Study 3 (p. 33), ±.161 for Study 4 (p. 42), ±.144 for Study 5 (p. 53) and ±.179 for the meta-analysis (p. 75), "if the multicultural policy increased Whites' perceptions of exclusion and expectations of identity threat".
- **Single change.** The decision rule changes from "the 95% interval includes zero, and/or BF01 > 1" to a one-sided equivalence (non-inferiority) test of the claimed-absent direction against the paper's stated ROPE, applied per indicator.
- **Full effective specification.** No refit is needed. The check uses the posterior draws of the anchor reruns of meta line 774 (the multivariate H1) and lines 591–692 (univariate C3 H1s), with exactly the anchor specification.
- **Interval.**
  - **Primary:** the 95% equal-tailed interval that `summary.brmsfit` prints. This is what the code produced, although the paper calls it an HDI.
  - **Secondary:** a 95% HDI via `ggdist::hdi`, reported beside it. If the two intervals give different labels, both are reported and the primary decides.
  - **Orientation:** the claimed-absent direction is positive for the threat indicators (more threat), negative for Whites included (less inclusion) and negative for Whites' differences valued (devaluation).
- **Cells.** In the core cells, the six meta-analytic indicators are each compared with δ = .179. The descriptive cells are the per-study indicators against their own study's δ; the per-study designs cannot reach equivalence at these margins by construction (SE ≈ .14), so the per-study cells are reported without a label. Study 6 CB vs MC has no stated ROPE (±.144 on p. 67 belongs to the MC vs exclusive comparison), so it has no cell. Study 4 cells are noted as raw-unit (see Check 5). A stress cell uses Kruschke's (2018, *Advances in Methods and Practices in Psychological Science*, 1, 270–280) conventional negligible standardised effect of ±0.1; it is reported only.
- **Standing: `equally_defensible`.** The paper relies on a joint BF, while the rubric admits an informed equivalence margin as the alternative route to an absence claim. The margin is stated in the paper and is therefore fixed. Competent analysts could adopt either route. The interval-includes-zero component of the original rule is an error, but the BF component remains defensible, so the check as a whole is not a `correction`.
- **Estimand relation: `same_estimand`.** The same fitted model, population, contrast and SD scale are used; only the inferential criterion changes.
- **Rule** (equivalence claim with a fixed margin, `rubrics/verdict_calibration.md`, mapped to one-sided form). Let u be the interval bound in the claimed-absent direction, l the opposite bound and b the posterior mean, all oriented.
  - `holds` if u < δ.
  - `does_not_hold` if l > 0 and b ≥ δ.
  - `weakened_uncertain` if l > 0 and b < δ.
  - otherwise `indeterminate` (the interval includes zero and reaches δ).
  - **Margin source:** p. 75 for the meta-analysis and pp. 20, 33, 42 and 53 for the descriptive cells.
- **Leg logic.** The C2 leg is the weakest of the four meta-analytic threat cells; "did not increase identity threat" fails if any indicator meaningfully increases. The C3 leg is the weakest of the Whites-included and Whites-valued cells. The core legs sit on the meta-analysis because it is the authors' highest-precision test and the one they say "supported these conclusions" (p. 4). The one-sided mapping is flagged for review at the cull.
- **Gates.** The anchor must pass the MCMC gate. If the anchor's printed estimate falls within .005 of δ, the label is also computed at the third decimal of the posterior mean, and both readings are reported.
- **Packages.** brms 2.22.0, posterior 1.8.1, ggdist 3.3.3.
- **What a sceptic concludes.**
  - **holds:** even the upper plausible threat effects are below the authors' own margin, so "no increase" is supported as practical equivalence.
  - **weakened_uncertain:** a real but sub-margin increase, so "no meaningful increase" rather than "no increase".
  - **indeterminate:** the data cannot exclude increases the authors' own design was built to detect, so "no increase" is unsupported rather than refuted.
  - **does_not_hold:** a credible increase at or above the authors' own margin, so the meta-analysis contradicts the claim as worded.
- **Expected duration:** under 15 minutes after the anchors are run.

### Check 3: Study 1 trends with wave-level variance and small-sample degrees of freedom (C1)

- **Claims and statistics.**
  - Core: `s1_aa_lin_{b,se,p,ci_lo,ci_hi}` (support) and `s1_zs_lin_*` (perceived harm).
  - Reported cells: `s1_aa_quad_ctrl_*` and `s1_zs_lin_ctrl_*`.
- **Threat and evidence.** This is item 8 of the scan. With six biennial waves, respondent-level OLS (Study 1 lines 131 and 163) assumes that wave means deviate from the linear trend only by sampling error. Any wave-level shock (fieldwork, question context or period events) makes the respondent-level SE too small. The few-clusters condition applies, since there are 6 waves. The authors computed year ICCs (lines 124–128). The harm trend, −.013 (SE .004), has the least headroom.
- **Single change.** A random intercept for survey wave is added, and the year coefficient is tested with Kenward–Roger degrees of freedom.
- **Full effective specification.**
  - **Data:** the same import, `Year >= 2008` and `Race == "White"` filter, recoding, nonresponse-to-NA rules and full-sample standardisation as Study 1 lines 13–121.
  - **Model:** `lme4::lmer(AA_Attitudes_z ~ Year_c + (1 | factor(Year)), REML = TRUE)`, and likewise for `AA_WhitesHurt_z`.
  - **Inference:** the SE comes from `pbkrtest::vcovAdj`, the denominator df from `pbkrtest::KRmodcomp(full, model without Year_c)`, and the CI is b ± t(0.975, df_KR) × SE_KR.
  - **Controlled cells:** the original covariate formulas (lines 158 and 189) plus `(1 | factor(Year))`.
  - **No weights,** as in the original; the workbook has none.
- **Cells.** The anchor OLS (rerun) is compared with the random-wave model with KR inference. As a cross-check, OLS with `clubSandwich` CR2 SEs clustered by wave and Satterthwaite df is computed. It shares no approximation with KR and does not decide.
- **Standing: `equally_defensible`.** Respondent-level OLS of pooled cross-sections is common practice. Treating waves as random draws around a secular trend is the stricter and equally competent reading of a "10-year trend" claim. No consensus makes either invalid here.
- **Estimand relation: `same_estimand`.** The linear yearly change, in SD units of the same standardised outcome, in the same population. The GLS weighting is nearly equal because wave ns are similar.
- **Rule** (directional, `rubrics/verdict_calibration.md`; oriented so that support > 0 and harm < 0 are positive). δ = 0.5 × |anchor estimate|, a descriptive margin ("below half the estimate in this sample"), and w₀ is the anchor OLS 95% CI width.
  - `holds` if lo > 0 and b ≥ δ.
  - `weakened_smaller` if lo > 0 and b < δ.
  - `weakened_uncertain` or `indeterminate` if the interval includes zero and reaches δ, split by width at 1.5 × w₀.
  - `does_not_hold` if hi < 0, or if the interval includes zero and excludes δ.
- **Leg logic.** The weakest of the two linear cells, since the claim requires both.
- **Gates and fallbacks.** A singular fit (wave variance estimated at 0) is a valid result and not a failure. If a completed non-singular fit gives a convergence warning, it is refitted with `control = lmerControl(optimizer = "bobyqa")`. If the warning persists, the fallback is a two-stage regression of the six wave means on Year_c, weighted by wave n, with a t(4) interval. It is reported as such.
- **Packages.** lme4 2.1-0, pbkrtest 0.5.5, clubSandwich 0.7.1, readxl 1.6.0, dplyr 1.2.1.
- **What a sceptic concludes.**
  - **holds:** the trends survive wave-level variability, and C1 stands for the unweighted all-White sample.
  - **weakened_uncertain or indeterminate:** the significance came from treating six waves as if they had no wave-level noise; a "10-year trend" is not established at conventional confidence.
  - **does_not_hold:** the trend direction is not supported.
- **Untested here.** Survey weights and the non-Hispanic restriction (scan item 5).
- **Expected duration:** under 10 minutes.

### Check 4: Prior-scale sensitivity of the moderation Bayes factors (C5)

- **Claims and statistics.** `t10_ethid_bf01`, `t10_ntb_bf01`, `t10_pol_bf01` and `t10_cow_bf01`, each claimed "strongly supported" (≥10, p. 81). The `t10_*_{b,se,hdi_lo,hdi_hi}` rows are reported.
- **Threat and evidence.** This is item 7 of the scan. The interaction models put N(0, 1) on each of four interaction coefficients (meta lines 184–199, 226–241, 268–283 and 360–363). The resulting BF01s (7.86 × 10⁴, 6,407.93, 1,872.98 and 92.82) are dominated by the Occam penalty. The ideology × policy effect on bias expectations is itself credible (p. 82).
- **Single change.** The prior on the four interaction coefficients changes from N(0, 1) to N(0, 0.524), with the same derivation as Check 1. Main-effect and moderator-slope priors stay N(0, 1). This is conservative, because interactions are usually smaller than main effects.
- **Full effective specification.** `brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f * M + (1|Study), rescor = TRUE)` for M in {ZLEI on `WR_CBMCxLEI` (excluding 6p, line 1363); ZNTB on `WR_CBMCxNTB` (excluding Studies 3 and 6p, line 1419); ZConservatism on `WR_CBMC`; CoworkerRace.f on Studies 2–3}. H0 is the main-effects model, which is reused from the anchor because it is prior-invariant for the interaction terms. Other priors, settings and gates follow the shared conventions; adapt_delta is 0.99.
- **Cells.** The anchor (σ = 1) is compared with the primary cell (σ = 0.524). A stress cell at σ = 0.262 is reported only; it reflects the heuristic that interactions are about half the size of main effects (Gelman, Hill & Vehtari, 2020, *Regression and Other Stories*, ch. 16). The Savage–Dickey cross-check from Check 1 is applied to the interaction vector.
- **Standing: `equally_defensible`,** as for Check 1.
- **Estimand relation: `same_estimand`.**
- **Rule.** The Bayes factor rule for the claimed hypothesis, as in Check 1, with the claimed threshold at 10.
- **Leg logic.** The weakest of the four moderators, since the claim requires all four.
- **Packages.** As in Check 1.
- **What a sceptic concludes.**
  - **holds:** the absence of moderation is not an artefact of wide interaction priors.
  - **weakened_smaller:** moderate rather than strong evidence against moderation, so the abstract's sentence should be softened.
  - **indeterminate:** the meta-analysis cannot tell whether the effect depends on that moderator. This outcome is most plausible for coworker race (N = 457) and for ideology, given its credible bias interaction.
  - **does_not_hold:** moderation is favoured, contradicting the abstract.
- **Expected duration:** about 4 hours, for 4 interaction refits at each of 2 new scales with bridge sampling.

### Check 5: Within-study standardisation of Study 4 (C2, C3, C5)

- **Claims and statistics.**
  - C2: Study 4 `t3_{bias,belong,negaff,perf}_*` and `t3_threat_bf01`/`s4_threat_bf01_text`; meta-analysis `t9_{bias,belong,negaff,perf}_*` and `t9_threat_bf01`.
  - C3: `t3_{incl,wval,mval}*`, `t9_{incl,wval,mval,gdval}*` and `meta_incl_bf01_text`.
  - C5: `t10_ethid_*`, `t10_ntb_*` and `t10_pol_*`. The coworker-race cell uses Studies 2–3 only and is unaffected.
- **Threat and evidence.** This is item 1 of the scan. Schema range widths show that the Study 4 Z columns equal the raw score minus its mean. The paper states within-study standardisation (pp. 27, 74) and labels the Table 3 effects as standardised.
- **Single change.** Study 4's centred Z columns are divided by their SD so that they become z-scores. This applies to ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r, ZGD_Valued, ZGD_Acknowledged, ZWhites_Included, ZWhites_Valued, ZMinorities_Valued, ZPRS, ZLEI, ZNTB and ZConservatism, in both the Study 4 CSV and the Study 4 sheet of the pooled standardized workbook. All other data, subsets, models and priors stay exactly as in the anchor (Study 4 lines 239–245 and 488–540; meta lines 591–774 and 1372–1490). In particular, the N(0, 1) priors are kept, so the effective prior is the one the paper describes on the SD scale.
- **Gates.** First, the centring sample is identified as the row set on which each Z column has mean 0 within 1e-6; the candidates are all non-missing rows of the sheet and the `Race == 8` rows. The SD is computed on that same set. If no set has mean 0, all non-missing rows of the sheet are used and this is recorded. Second, only columns whose SD over the centring sample differs from 1 by more than 0.02 are rescaled; this leaves ZCG, ZSI, ZAge and ZSES alone. The shared MCMC and BF gates also apply.
- **Cells.** The anchor rerun on the delivered columns is compared with the rerun on rescaled columns. The per-study Study 4 cells and the meta-analytic cells are listed above.
- **Standing: `correction`.** The executed analysis departs from the stated method. In the pooled models it also places Study 4 on a different scale and residual variance from the other six studies, under one common sigma and one common slope. This mixes units within a single coefficient, so the original choice is invalid for the stated estimand (an effect in within-study SD units).
- **Estimand relation: `same_estimand`.** The exact mapping is z = (x − m)/s, and this restores the scale the paper reports.
- **Rules** (`rubrics/verdict_calibration.md`).
  - BF cells: the Bayes factor rule as in Check 1, with claimed thresholds Study 4 threat ≥ 10, meta-analysis threat ≥ 10, Study 4 inclusion ≥ 3.16, meta-analysis inclusion ≥ 3.16, other unlabelled cells the Jeffreys grade of the printed value, and C5 ≥ 10.
  - Positive C3 parts (`t9_mval`, `t9_gdval`, `t3_mval`): the directional rule with δ = 0.5 × |anchor estimate| (descriptive) and w₀ from the anchor interval.
  - **Leg logic:** for each claim, the weakest of its affected cells.
- **Packages.** brms 2.22.0, rstan 2.32.7, bridgesampling 1.2-1, posterior 1.8.1, readxl 1.6.0, dplyr 1.2.1.
- **What a sceptic concludes.**
  - **holds:** the scaling error did not change any conclusion; only the printed Study 4 and meta-analytic magnitudes need restating in SD units.
  - **weakened_smaller or weakened_uncertain:** the correct scale weakens the evidence, and the paper's verbal grades overstate it.
  - **indeterminate or does_not_hold:** because this is a correction, the claim's printed support rested on a processing error. The claim would then read as **Indeterminate** or **Not supported** for that component.
- **Expected duration:** about 6 hours (8 Study 4 fits and 14 meta fits with bridge sampling).

## Shared assumptions, untestable threats and items considered but not proposed

**Shared assumptions.** Checks 1, 2 and 4 keep the delivered Study 4 scaling, which Check 5 challenges. Their conclusions are conditional on that scaling, and they should be reread if Check 5 moves the Study 4 or meta-analytic values materially. Every Bayesian check keeps the unfiltered Study 5 and 6 subsets and the unfiltered meta-analytic pool (scan items 2–3), as the code does. Check 5 keeps N(0, 1), which Check 1 challenges. Check 3 keeps the unweighted all-White GSS sample.

**Untestable from the released files** (they belong in `unresolved_threats`):
- GSS survey weights and the non-Hispanic restriction (C1, scan item 5).
- Measurement invariance of the threat composite across item versions (C2 and C3, scan item 14).
- Manipulation strength and the sensitivity of self-report measures to subtle threat (C2, scan item 15).
- Pre-export screening and recruitment counts (schema: no source log).
- Independence from the 2018 thesis samples.

**Considered and not proposed.**
- Applying the stated exclusions to the Study 5 and 6 models (scan item 2). It conditions on post-treatment checks, so it is at most a `changed_estimand` diagnostic; it is better handled as an Axis A and B note on the N mismatch.
- A random policy slope by study in the meta-analysis (scan item 10). The direction of its effect on the claims is ambiguous, and τ is weakly identified with seven studies.
- A directional (orthant) alternative for the exclusion hypothesis (scan item 13). It is a second change to H1; it could be added as a separate check if the cull wants a stronger test of the exclusion hypothesis as worded.
- An ordinal model for Study 1 (functional form). A shift in the mean of a 3- or 4-point item is unlikely to change sign, so it fails the flip test.
- A window other than 2008–2018 for Study 1. The claim names "the past 10 years", so another window would be a `changed_estimand` with no flip value.

**Decisions to review at the cull.**
- The prior scale of 0.524 is derived from the field benchmark the paper cites, not from domain-specific prior studies.
- Check 2 maps the rubric's two-sided equivalence rule to a one-sided form for directional absence claims, and places its core leg on the meta-analysis only.
- The anchors lock the release-era sigma and sd priors to student_t(3, 0, 10).

STATUS: ok
