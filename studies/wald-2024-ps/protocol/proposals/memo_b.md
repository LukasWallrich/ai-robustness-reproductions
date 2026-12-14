# Proposal memo: wald-2024-ps (2A)

Sources read: `PACKET.json` inputs only. Page references give the PDF page of `intake/paper.pdf` with the journal page in brackets. Code lines refer to `dossier/code_static/`. `intake/prior_knowledge.md` was read before drafting. It informs two scan items (T3 and T9), both marked `prior_informed` and neither proposed. None of the five proposed checks is derived from it.

## Part 1. Three-level threat scan (pre-narrowing)

**T1 · Level 1 (data processing) · C1.** The outcome and the first-run filter rest on exact matches of normalised name strings within state and year. `WasCandidate` is set at `study1_code.Rmd` lines 636–639, and `PriorRuns` at lines 731–733, with no fuzzy or ID linkage. A woman who ran under a changed surname would be recorded as not running, or would keep contributing person-years after her first run. That error would differ by gender. Footnote 11 (p. 18 [1304]) acknowledges only same-name collisions. A diagnostic is possible from the released files: run a fuzzy match of female candidates in `CandidateData.csv` that matched nobody against female risk-pool members in office in the same state and year. It is not proposed because linkage needs case-by-case judgement and the direction of any effect on the experience gradient is unclear. It is a candidate for promotion if another memo proposes linkage work.

**T2 · Level 1 · C2, C3.** The Methods (p. 12 [1298]) and the preregistration (item 6) exclude participants who gave nonsensical or bot-like free responses. The code filter at `study2_code.Rmd` line 47 is `Finished == 1, Status == 0, !is.na(age), male != 2`. In the schema, `Finished` and `Status` are constant, 16 rows lack `age` (12 attention and 4 comprehension failures) and one row has `male = 2`. That gives 430 − 17 = 413, so no free-response exclusion was applied. The cleaned file has 412 distinct texts in 413 rows, and the minimum duration is 73 s for a survey advertised at about 8 minutes. → **Check P4.**

**T3 · Level 1 / 2 · C1.** Experience leverage at the tail: men reach 60 years and women 36, and no woman ran after 20 years (p. 6 [1292]). A single quadratic in experience, interacted with gender, is fitted over the whole range. The ≤36-year model (SC1) addresses only part of this. Flexible experience coding is already covered by the prior reanalysis (`prior_informed`), which found one failing specification (even years with indicator coding of experience and year). The check is left to others and recorded here so the cull can weigh it.

**T4 · Level 1 / 2 · C1.** Rare events among women. About 0.03 × 1,787 ≈ 54 first runs among 539 women (Table 1, p. 6 [1292]) identify Female, F × E and F × E². One woman or a few influential women who ran could drive F × E, and with leverage concentrated this way CR1 sandwich errors can be anti-conservative (MacKinnon, Nielsen & Webb, 2023). → Folded into **Check P2** as a reported jackknife cell and a leave-one-runner-out diagnostic.

**T5 · Level 3 (alignment of test and theory) · C1.** The DV counts only general-election candidacies (p. 4 [1290]). If low-experience women enter primaries and lose more often, a nomination gap would be read as an ambition gap. This cannot be tested: the release contains no primary-election records.

**T6 · Level 2 (analytical good practice) · C3.** The comparative claim that self-expectations matter "more than" others' expectations (p. 15 [1301], General Discussion) rests on one indirect effect being significant and the other not. No contrast between the two specific indirect effects is reported (Gelman & Stern, 2006). → **Check P1.**

**T7 · Level 2 · C3.** The bootstrap CIs for the indirect effects use `boot.ci.type = "norm"` (`study2_code.Rmd` line 495). This gives estimate ± 1.96 × bootstrap SE and assumes a symmetric sampling distribution for products of coefficients. The percentile interval is the usual recommendation (Hayes & Scharkow, 2013). The interval type is unlikely to change the self-expectations result (z = −4.33), and a change for the others' effect would not license the absence claim. → Added as a cell in **P1**, **P3** and **P5**, not a separate check.

**T8 · Level 2 · C1.** Dependence. Errors are clustered by person only (line 1131). Footnote 9 (p. 18 [1304]) and the schema show 2,211 state-year election cells with 1–58 person-years each (median 9) that share the same races. The panel also spans 96 years within each of the 50 states, where open-seat dynamics and party dominance persist. The printed F × E has t ≈ 2.4 (0.26/0.11, p = .012), so SE inflation of about 25% would move it across .05. → **Check P2.**

**T9 · Level 2 · C1.** The region claim (women's derivatives larger "during the first 9 years", p. 9 [1295]) comes from 20 pointwise two-sided tests (lines 1694–1720). Simultaneous inference would be the matching procedure (Esarey & Sumner, 2018). Printed Table A1 ratios are about 2.7–3.5 for years 2–9, and a sup-t critical value over this one-parameter curve would be about 2.3–2.4. The years with significant differences would therefore shrink by little, so the flip potential is low. The prior reanalysis's joint test of the two interaction coefficients is closely related (`prior_informed`). Not proposed.

**T10 · Level 3 / 2 · C1.** Experience is uncentred and starts at 1. "Female" is therefore the gap at experience 0, and F × E is the slope difference at experience 0, although the text calls it the effect "on average" (p. 8 [1294]). From printed values, the gap at experience 1 is about −1.48 + 0.26 − 0.01 = −1.23. The slope difference at women's mean experience (7.2) is about 0.26 − 0.02 × 7.2 ≈ 0.12, which Table A1 reports as significant. The threat concerns interpretation and is unlikely to flip (a) or (b). Not proposed. A related reproduction note: the derivative code takes coefficients by position (`[65]`, `[66]`, lines 1658–1659 and 1694). The anchor rerun should confirm by name that these are the gender × experience terms.

**T11 · Level 2 · C2.** Multiplicity across the two preregistered choice DVs. The interaction gives p = .032 on the continuous DV and p = .064 on the binary DV (p. 14 [1300]). The replication claim relies on the significant one, which makes it a disjunction (Rubin, 2021). Holm on the printed values gives .064 for both, so this needs one reporting sentence, not a data check. Not proposed.

**T12 · Level 2 · C2.** A single 1–5 item is analysed by ANOVA, and interactions can depend on the scale. Men show no experience effect (d = 0.20, p = .130) while women rise, so no monotone transformation can remove the interaction. Cell SDs (1.07–1.26) are similar, so heteroscedasticity-consistent variants would be theatre. Unlikely to flip. Not proposed.

**T13 · Level 3 · C1.** Within a woman's career, calendar time and experience move together, so a gender-specific secular trend could load onto F × E. This is covered by year fixed effects (Supplement Table S2), the Gender × Gallup model (SC1 and SC2; Opinion is close to monotone in time) and the prior reanalysis's calendar-time variants (`prior_informed`). Unlikely to flip. Not proposed.

**T14 · Level 3 · C3.** The mediation IV is the contrast code (low-experience women = 1 against the other three cells). It mixes measured gender with randomised experience, and two additive main effects alone would make it significant. The abstract's claim is that "increased self-confidence of experienced women … reduced the gender gap" (p. 1 [1287]). That is a moderated-mediation claim. The preregistration (item 5) specified exactly this model (experience as IV, gender as moderator), but it is not reported. The a-path interaction on self-expectations is itself non-significant (F = 2.64, p = .105, p. 15 [1301]). → **Check P3.**

**T15 · Level 3 · C3.** Mediator–outcome identification. The mediators are measured, not manipulated. `Choice_order` randomly placed the decision before the expectation pages for about half the sample (p. 13 [1299]; schema), so in that half the "mediators" were reported after the outcome. `DV_order` also randomised whether self- or others'-expectations came first. The mediation code (lines 477–486) ignores both orders. → **Check P5** (diagnostic).

**Coverage by level.** All three levels contain testable, consequential threats (Level 1: T2; Level 2: T6 and T8; Level 3: T14 and T15). Two claim-by-level cells have none. For C2 at Level 2, the candidate analytic threats are unlikely to flip the claim (T11, T12). For C1 at Level 3, the central threats cannot be tested from the released files (T5, demand-side barriers and survivorship; see the list of untestable threats below).

## Part 2. Proposed checks

General conventions. Each check refits the original specification in the original R code on the released data, and comparisons are with that rerun (the anchor), not with printed numbers. Study 1 uses `gender_study1_cleaned_data.csv` and the main-model call at `study1_code.Rmd` lines 1126–1134. Study 2 uses the cleaned frame built at `study2_code.Rmd` lines 40–75. For a directional leg, the estimate is oriented so the claimed direction is positive. No field-specific SESOI exists for these scales, so δ = 0.5 × the rerun anchor estimate wherever a δ is needed. It is a descriptive margin and supports only "below half the estimate in this sample". The width w₀ is the rerun anchor's 95% interval width for the named statistic.

---

### P1. Contrast of the two specific indirect effects (C3)

- **Claim and statistics.** C3, comparative component ("self-expectations more than others' expectations"). `s2m_self_b`, `s2m_self_ci_lo`, `s2m_self_ci_hi`, `s2m_other_b`, `s2m_other_ci_lo`, `s2m_other_ci_hi`.
- **Level.** 2 (analytical good practice: inference).
- **Threat and evidence.** The paper reports self-expectations b = −0.16, 95% CI [−0.23, −0.09], and others' expectations b = −0.03, [−0.06, 0.01] (p. 15 [1301]). It then concludes that self-expectations drove decisions "more than" others' expectations (General Discussion, p. 15 [1301]). No test of the difference was run (`study2_code.Rmd` lines 477–497 define only `indirect1`, `indirect2` and `total`). The two composites share item stems, so their indirect effects are likely negatively correlated in the bootstrap. In that case the SE of the difference exceeds what the two separate intervals suggest.
- **Single change.** Add one defined parameter, `diff := a2*b2 - a1*b1` (others minus self), to the unchanged lavaan model.
- **Full effective specification, anchor and check.** The model is `lavaan::sem` with `choice ~ b1*self_comp + b2*other_comp_5 + c*condition_dummy`, `self_comp ~ a1*condition_dummy`, `other_comp_5 ~ a2*condition_dummy` and `self_comp ~~ other_comp_5`. `choice` is numeric 0/1 (a linear probability model under normal-theory ML), estimator ML by default, no covariates, N = 413, and `se = "bootstrap"` with 5,000 nonparametric resamples. The anchor has no seed, so the check locks `set.seed(89126)` before `sem()` and reruns the anchor under the same seed. A second run with seed 2024 records Monte Carlo error.
- **Cells.** (i) normal-theory bootstrap CI (`boot.ci.type = "norm"`, the anchor's type); (ii) percentile bootstrap CI (`"perc"`). Both are reported for `diff`, `indirect1` and `indirect2`.
- **Standing.** `correction`. A claim that one specific indirect effect exceeds another needs a test of their contrast. Preacher and Hayes (2008) give this contrast for parallel multiple-mediator models, and Gelman and Stern (2006) show that a significant/non-significant pair is not evidence of a difference. The paper offers no other test of the comparative wording.
- **Estimand relation.** `same_estimand`: same model, contrast code, population and scale (indirect effect on the probability of choosing to run), for the comparative component of C3.
- **Role and blinding.** Core for C3 · `outcome_blind`.
- **Rule.** Directional rule from `rubrics/verdict_calibration.md`, on D = `diff`, oriented positive. w₀ is the rerun width of the `indirect1` CI. The leg takes the weaker label of cells (i) and (ii). Gate: if the rerun anchor `indirect1` is not negative, report that the comparison is moot and do not label the leg.
- **Gates and fallbacks.** The fit must converge. If lavaan reports more than 1% failed bootstrap draws, rerun with B = 10,000 at the same seed; this is the only fallback, and its trigger is the failure count on the completed run. The two seeds must agree within 3 × √(mcse₁² + mcse₂²).
- **Packages.** `lavaan` 0.6-19, `dplyr` 1.1.4, `readr` 2.1.5.
- **Sceptic's reading.**
  - `holds`: the comparative wording is supported in this model.
  - `weakened_uncertain` or `indeterminate`: the data show a significant indirect path through self-expectations, but they do not distinguish its size from the path through others' expectations. "More than" should become "self-expectations carried a significant indirect effect; others' expectations did not, and the two were not reliably different".
  - `does_not_hold` (interval excludes D ≥ δ or reverses): the comparative claim is contradicted.
- **Shared assumptions.** Keeps the contrast-code IV that P3 challenges, and the order-blind measurement that P5 probes.
- **Duration.** About 10 minutes.

### P2. Dependence structure and small-sample variance for the Study 1 interaction (C1)

- **Claim and statistics.** C1, parts (a) and (b). `t2_m1_female_b`, `t2_m1_female_se`, `t2_m1_female_pstar`, `t2_m1_fxe_b`, `t2_m1_fxe_se`, `t2_m1_fxe_pstar`, `s1_text_fxe_p`. Reported cells also cover `ta1_y01_diff_se` … `ta1_y20_diff_se`.
- **Level.** 2 (dependence and variance estimator).
- **Threat and evidence.** Errors are clustered on `Name` only (`study1_code.Rmd` line 1131; p. 5 [1291]). Person-years in the same state and year face the same races: 2,211 state-year cells of up to 58 rows, median 9 (footnote 9; schema). State outcomes are also serially correlated across 96 years, the classic state-panel problem (Bertrand, Duflo & Mullainathan, 2004). Every source of dependence (person, state-year, state over time) nests within state, and persons nest within states: `NameState` has 6,445 levels against 6,439 for `Name`, so only six names span two states. F × E has t ≈ 2.4.
- **Single change.** Cluster on `State` instead of `Name`. With G = 50 clusters, good practice requires the small-sample CR2 correction and Satterthwaite degrees of freedom (Imbens & Kolesár, 2016; Pustejovsky & Tipton, 2018), so the primary cell combines both. Cell (ii) isolates the cluster-level change alone.
- **Full effective specification.**
  - Model, unchanged: `glm(WasCandidateEither ~ Gender*TotalYearsServiceNoEBLD_sq + Gender*TotalYearsServiceNoEBLD + isLtGov + isAG + isSecState + WasHouse + WasLtGov + WasAG + WasSecState + SenEvent + TotalIncumbents + NumberOpportunities + Year + as.factor(State), family = binomial(link = "cloglog"))`, on 25,646 rows with 50 state fixed effects and uncentred experience. Point estimates are identical to the anchor's.
  - Anchor variance: `miceadds::glm.cluster` calls `sandwich::vcovCL(cluster = Name)` with its defaults. Verify these from the pinned source; they are expected to be HC0 with the G/(G−1) adjustment. Inference uses the normal reference, and Table A1 uses t with n − 1 df.
- **Cells.**
  - (i) **Primary:** cluster `State`; `clubSandwich::vcovCR(type = "CR2")`; `coef_test(test = "Satterthwaite")`; 95% CI with `conf_int(test = "Satterthwaite")`.
  - (ii) Cluster `State` with the anchor's `vcovCL` type and normal reference. Reported; isolates the effect of the clustering level.
  - (iii) Two-way clustering on `Name` and `StateYear = paste(State, Year)` (Cameron, Gelbach & Miller, 2011), via `sandwich::vcovCL(cluster = ~ Name + StateYear)` with the anchor type. Reported.
  - (iv) Person-level jackknife: `sandwich::vcovCL(cluster = ~ Name, type = "HC3")` (CV3; MacKinnon, Nielsen & Webb, 2023). Reported.
  - (v) Leave-one-runner-out diagnostic: refit the anchor once per woman with `WasCandidateEither == 1`, dropping all of her rows. Report the largest change in F × E and in its anchor-type p-value, and whether any single deletion moves p across .05. Diagnostic only, never a label.
  - Cells (i) to (iv) also recompute the Table A1 difference SEs, Var(β_FxE + 2e·β_FxE2) for e = 1 to 20, as reported values.
- **Standing.** `equally_defensible`. State clustering nests every plausible source of dependence and is the conservative choice when G = 50 is adequate (Cameron & Miller, 2015). Person-level clustering is a defensible reading of a design in which the key regressors vary within person (Abadie, Athey, Imbens & Wooldridge, 2023). There is no decisive winner. Cells (iii) and (iv) are variants of the same variance-estimator choice and do not drive the label.
- **Estimand relation.** `same_estimand`: the coefficients are unchanged and only the inference changes.
- **Role and blinding.** Core for C1 · `outcome_blind`. The prior reanalysis did not vary clustering.
- **Rule.** Directional rule on two legs: (a) −β_Female and (b) β_FxE, each from cell (i). δ is descriptive and w₀ is the anchor's 95% width. The C1 leg takes the weaker of (a) and (b), because the claim needs both.
- **Gates and fallbacks.** CR2 must return finite, positive variances for both target coefficients. The locked trigger is a `vcovCR` error, or a non-finite or non-positive variance on the completed fit, which can happen when state fixed effects nested in clusters make I − H_gg singular. If triggered, cell (i) becomes CR1 state clustering with t(G − 1 = 49) critical values (Cameron & Miller, 2015). The anchor glm must converge with no aliased target coefficients.
- **Packages.** `clubSandwich` 0.5.11, `sandwich` 3.1-1, `miceadds` 3.17-44, `dplyr` 1.1.4, `readr` 2.1.5.
- **Sceptic's reading.**
  - `holds` on both legs: C1's inference does not depend on the person-only dependence assumption.
  - (b) `weakened_uncertain` while (a) holds: the low-experience gap is robust, but the evidence that experience closes it rests on assuming no within-state dependence. Read cells (iii) to (v) to see whether common shocks or a few influential women drive this.
  - `does_not_hold` is unlikely, because b is unchanged.
- **Shared assumptions.** Keeps the quadratic functional form (T3) and the name-based linkage (T1).
- **Duration.** About 30 to 60 minutes, mainly CR2 on large state blocks and about 54 refits.

### P3. Preregistered moderated mediation: experience as IV, gender as moderator (C3)

- **Claim and statistics.** C3, the mechanism wording in the abstract. Related: SC6 and the a-path interaction `s2s_int_f` and `s2s_int_p`. This is a new estimand with no printed target. `s2m_self_b` is the reference anchor.
- **Level.** 3 (test-to-claim logic, moderation). It also addresses an unreported preregistered analysis.
- **Threat and evidence.** See T14. Preregistration item 5 first lists "experience manipulation as the IV, participant gender as the moderator, self-beliefs as the mediator", then the same with others' beliefs, then both mediators together. The paper reports only the contrast-code model. The self-expectations a-path interaction is non-significant (p = .105), and SC6 states that experience changed both genders' expectations.
- **Single change.** Replace the contrast-code IV with randomised experience. Gender moderates the X → M and X → Y paths, as in Hayes's model 8, with the M → Y path unmoderated. Everything else is held: the LPM outcome, ML estimation and 5,000 bootstrap draws.
- **Full effective specification.** `Low` = 1 for the low-experience condition, `Fem` = 1 for female, and `LowFem` = `Low` × `Fem`. Mediator equations take the form `M ~ a1*Low + a2*Fem + a3*LowFem`, and the outcome equation is `choice ~ b*M + c1*Low + c2*Fem + c3*LowFem`. The index of moderated mediation is IMM = a3 × b (Hayes, 2015). Conditional indirect effects of low experience are a1·b for men and (a1 + a3)·b for women. The seed is locked at 89126 and B = 5,000.
- **Cells.** (i) **Primary:** single-mediator model with `self_comp`, which the preregistration lists first; (ii) single mediator `other_comp_5`; (iii) both mediators together, with `self_comp ~~ other_comp_5`, reporting IMM_self, IMM_other and their difference. Each cell is reported with norm and percentile intervals.
- **Standing.** `equally_defensible`. Both models were preregistered. The argument that this model matches the abstract's wording more closely is strong (Hayes, 2015), but it does not make the contrast-code model invalid for the narrower reading.
- **Estimand relation.** `changed_estimand`: different contrast (the effect of experience within gender instead of low-experience women against the rest).
- **Role and blinding.** Separate; never alters the C3 label · `outcome_blind`. Note for the cull: the abstract asserts the moderated reading. Before the lock, the cull may split C3 into C3-A (low-experience women's deficit is carried by self-expectations; contrast-code model) and C3-B (experience closed the gap through women's self-confidence). This check would then be the aligned analysis for C3-B.
- **Rule.** Directional rule on −IMM_self (cell i). δ = 0.5 × |rerun anchor contrast-code `indirect1`|, descriptive and on the same probability scale. w₀ is the rerun anchor's `indirect1` CI width. The label is reported only.
- **Gates and fallbacks.** As for P1 (convergence and the bootstrap-failure trigger, B = 10,000).
- **Packages.** `lavaan` 0.6-19, `dplyr` 1.1.4.
- **Sceptic's reading.**
  - IMM_self negative with a CI excluding 0: the gender-specific gap-closing pathway through self-confidence is supported, which strengthens the abstract.
  - CI includes 0 while both conditional indirect effects are negative: experience works through self-expectations for both genders. The data then support "low-experience women's lower willingness co-occurs with lower self-expectations", not "experience closed the gap by raising women's self-confidence".
  - IMM positive: contradicts the mechanism wording.

### P4. Preregistered free-response quality exclusion (C2; C3 legs)

- **Claim and statistics.**
  - C2: `s2c_int_f`, `s2c_int_p`, `s2c_con_t`, `s2c_con_p`, `s2c_low_gdiff_t`, `s2c_low_gdiff_p`, `s2c_high_gdiff_t`, `s2c_high_gdiff_p`, `s2b_int_b`, `s2b_int_p`, `s2b_con_b`, `s2b_con_p`, `s2_n_final`.
  - C3: `s2m_self_b`, `s2m_self_ci_lo`, `s2m_self_ci_hi`, `s2m_other_b`.
- **Level.** 1 (exclusions; code against Methods).
- **Threat and evidence.** See T2. The paper says such responses were excluded (p. 12 [1298]), the preregistration requires it (item 6) and the survey warned respondents (metadata, `free_response` prompt). The released code and counts show no such exclusion. The sample is a 2022 MTurk sample, a period with documented declines in data quality that changed study results (Chmielewski & Kucker, 2020). The continuous interaction sits at p = .032.
- **Single change.** Apply the free-response exclusion before every Study 2 analysis. The original code is otherwise unchanged: `aov_car` Type III ANOVA, emmeans pairwise tests, the Welch t-test for the focal contrast, logistic regression for the binary DV, and the lavaan contrast-code mediation with seed 89126 and B = 5,000. Coding happens before any outcome is recomputed.
- **Coding protocol, locked.**
  - Coders: two independent coders (people or language models). They see only `ResponseId` and `free_response` for all 413 retained rows, in random order, and never see condition, gender, any DV or each other's codes.
  - Category A, nonsensical or bot-like: unintelligible text; text unrelated to the prompt (for example, copied question or consent text, or a generic description of the study); or a fragment that states nothing the respondent likes (for example, "good" or "yes").
  - Category B, instruction not followed: intelligible text that names something liked but gives no reason, or does not express liking at all. Wording variants of "I like … because …" ("I love X since …") count as following the instruction.
  - Adjudication: a third coder resolves disagreements. Report Cohen's κ for A.
- **Cells.** (i) **Primary:** exclude A (the exclusion the Methods say was applied). (ii) Exclude A or B (the fuller preregistration wording). Reported as an equally defensible variant.
- **Standing.** Cell (i) is a `correction`. The reported analysis departs from both the preregistration and the paper's own Methods. Keeping responses that fail a stated bot and attention screen in an online panel is inferior on its merits. Cell (ii) is `equally_defensible`, because its stricter, judgement-heavy reading is one the paper does not claim to have applied.
- **Estimand relation.** `same_estimand`: the population as defined by the paper's Methods, with the same contrasts and scales.
- **Role and blinding.** Core for C2 and C3, with the label from cell (i) · `outcome_blind`.
- **Rule.** Directional rule from `rubrics/verdict_calibration.md`. δ is descriptive and w₀ comes from the anchor.
  - C2 legs: (a) the continuous interaction on the mean scale, as the `lm` coefficient (low − high among women) − (low − high among men), oriented so a larger experience effect for women is positive, with t = √F; (b) the focal contrast, as the Welch mean difference with its CI. The C2 leg takes the weaker of (a) and (b), matching the paper's combination rule.
  - C3 leg: −`indirect1`.
  - Binary-DV results are reported without a label, because the paper already calls that interaction marginal.
- **Gates and fallbacks.**
  - If A = 0 after adjudication, analyses are identical to the anchor and the legs `hold` by identity. Report this as "Methods wording, no data consequence".
  - If κ < .70, the third coder adjudicates every item, not only disagreements. This is locked, and the check still runs.
  - If exclusions leave a cell with fewer than 50 participants, report the counts. The analysis is unchanged.
- **Packages.** `afex` 1.4-1, `emmeans` 1.10.4, `lavaan` 0.6-19, `effsize` 0.8.1, `dplyr` 1.1.4. The coding step uses no package.
- **Sceptic's reading.**
  - Few exclusions with legs holding: the discrepancy does not affect the claim.
  - (a) `weakened_uncertain` with (b) holding: the replication of the interaction depends on keeping responses that the stated screen would have removed. C2 becomes Indeterminate or Qualified under the claim rules.
  - `does_not_hold` (correction): the claimed pattern is not supported in the sample the Methods describe.
  - A large share of category A responses (for example, more than 10%) is itself a data-quality finding for both C2 and C3.
- **Shared assumptions.** Keeps the ANOVA and LPM mediation (T12, T7) and does not address measurement order (P5).
- **Duration.** About 1 to 2 hours for coding and adjudication, plus 15 minutes for reanalysis.

### P5. Measurement-order diagnostic for the mediation (C3)

- **Claim and statistics.** C3: `s2m_self_b`, `s2m_other_b`, and the D defined in P1.
- **Level.** 3 (mechanism and temporal order).
- **Threat and evidence.** See T15. The randomised `Choice_order` (first or last) and `DV_order` (self first or others first) are in the data (schema). The paper reports counterbalancing (p. 13 [1299]), but the mediation model pools both orders (`study2_code.Rmd` lines 477–486).
- **Single change.** Fit the anchor's simultaneous contrast-code model as a two-group lavaan model by order, with all parameters free across groups. Everything else is as in P1: seed 89126, B = 5,000 with the bootstrap stratified within groups, norm and percentile intervals.
- **Cells.**
  - (i) **Primary:** groups by `Choice_order`. Report `indirect1` and `indirect2` per group, b1 per group, and Δ = `indirect1`[first] − `indirect1`[last].
  - (ii) Groups by `DV_order`. Report D (others minus self) per group and its between-group difference, to test whether the self > others comparison depends on which expectations page came first.
- **Standing.** `stress_test`. It diagnoses one assumption, temporal ordering of mediator and outcome, and cannot change a label.
- **Estimand relation.** `diagnostic`.
- **Role and blinding.** Separate · `outcome_blind`.
- **Rule.** Locked interpretation:
  - "Order-dependent" if the 95% percentile CI for Δ excludes 0.
  - "Consistent" if `indirect1` in the choice-last group is negative with a CI excluding 0 and the CI for Δ includes 0.
  - "Indeterminate" otherwise.
  - Cell (ii) is read the same way, on D.
- **Gates and fallbacks.** Each group must converge. The bootstrap-failure trigger is as in P1.
- **Packages.** `lavaan` 0.6-19, `dplyr` 1.1.4.
- **Sceptic's reading.**
  - Consistent: the self-expectations pathway does not depend on reporting expectations after the decision, which removes one alternative to mediation.
  - Order-dependent, with the effect larger when choice came first: the indirect effect partly reflects post-decision consistency, and the mechanism claim should be qualified.
  - Cell (ii) order-dependent: the self-versus-others comparison reflects page order.
  - Indeterminate: about 206 participants per group cannot settle the question.
- **Duration.** About 15 minutes.

---

## Threats the data cannot test

- C1 primary-election entry (T5). There are no records.
- Gender-by-career-stage demand-side barriers such as party recruitment and funding (p. 11 [1297]). Not observed.
- Survivorship and differential exit from the risk pool (p. 16 [1302]). Any conditioning on future tenure conditions on later outcomes.
- Errors in the historical source records behind the released strings. Original snapshots are absent (schema).
- Repeat Study 2 participants. IP and platform IDs are redacted.
- Generalisation from a hypothetical vignette to behaviour (p. 16 [1302]).
- Absence claims, all untested because no informed SESOI or defended prior exists for these scales. A default JZS prior is not defended for these constructs.
  - C2: no gap at high experience.
  - C3: others' expectations not a mediator.
  - C1: derivative differences not significant after year 9.
  - SC2: Gender × Gallup, p = .591.
  - SC7: gender × office, ps > .379.

## Considered, not proposed

- Simultaneous band for Table A1 (T9): low flip potential, and `prior_informed`.
- Holm across the two choice DVs (T11): determined by printed values.
- Ordinal model for the run-likelihood item (T12): the interaction is not removable.
- Gender × calendar-time and flexible experience coding (T3, T13): covered by SC1, SC2, Supplement Table S2 and the prior reanalysis.
- Speeding filter on `Duration`: not preregistered, and it conditions on behaviour after treatment.
- Imai–Keele–Tingley ρ sensitivity: `mediation::medsens` handles one mediator and needs a probit refit, and ρ has no external benchmark here, so it would not discriminate.
- Probability-scale second difference for the binary DV (Mize, 2019): it can only strengthen a component the paper already calls marginal.

## References cited for standing

- Abadie, A., Athey, S., Imbens, G. W., & Wooldridge, J. M. (2023). *Quarterly Journal of Economics*, 138(1), 1–35.
- Bertrand, M., Duflo, E., & Mullainathan, S. (2004). *Quarterly Journal of Economics*, 119(1), 249–275.
- Cameron, A. C., Gelbach, J. B., & Miller, D. L. (2011). *Journal of Business & Economic Statistics*, 29(2), 238–249.
- Cameron, A. C., & Miller, D. L. (2015). *Journal of Human Resources*, 50(2), 317–372.
- Chmielewski, M., & Kucker, S. C. (2020). *Social Psychological and Personality Science*, 11(4), 464–473.
- Esarey, J., & Sumner, J. L. (2018). *Comparative Political Studies*, 51(9), 1144–1176.
- Gelman, A., & Stern, H. (2006). *The American Statistician*, 60(4), 328–331.
- Hayes, A. F. (2015). *Multivariate Behavioral Research*, 50(1), 1–22.
- Hayes, A. F., & Scharkow, M. (2013). *Psychological Science*, 24(10), 1918–1927.
- Imbens, G. W., & Kolesár, M. (2016). *Review of Economics and Statistics*, 98(4), 701–712.
- MacKinnon, J. G., Nielsen, M. Ø., & Webb, M. D. (2023). *Journal of Econometrics*, 232(2), 272–299.
- Mize, T. D. (2019). *Sociological Science*, 6, 81–117.
- Preacher, K. J., & Hayes, A. F. (2008). *Behavior Research Methods*, 40(3), 879–891.
- Pustejovsky, J. E., & Tipton, E. (2018). *Journal of Business & Economic Statistics*, 36(4), 672–683.
- Rubin, M. (2021). *Synthese*, 199, 10969–11000.

STATUS: ok
