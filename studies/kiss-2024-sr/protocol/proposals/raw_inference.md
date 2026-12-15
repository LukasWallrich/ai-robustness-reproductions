# Design memo: kiss-2024-sr, analytical good practice and inference

Sources: `intake/claims.md`, `intake/targets.yaml`, `intake/paper.pdf` (printed pages), `dossier/schema_summary.md`, `dossier/code_static/SCREENING.md`, `env/ENVIRONMENT.md`, `env/packages.json` and both rubrics. No original analysis code was released, so every check is defined relative to the locked clean-room anchor (`anchor_mode: "methods_recode"`). `intake/prior_knowledge.md` lists an author correction to a URL and acknowledgement, and no critique or reanalysis. None of the checks below draws on it, so all are `outcome_blind`.

Three facts from the paper shape most of the threats:

- **Denominator df.** Every thought-probe model prints df = number of probes − 2 (t(6358) for 6,360 probes in Exp 1; t(4618) for 4,620 in Exp 2; p. 9–10). The attentional-state-category models print N − 4 (t(6356), t(4616); p. 11–13). These are residual df from a fixed part with only an intercept and the music term. They count probes as the replication unit for a within-person treatment.
- **Random effects.** The stated random effects are subject and presentation order (p. 8–12). There is no by-subject random slope for music, although the authors cite Barr's maximal-structure recommendation as their justification (p. 8).
- **Mediation.** Mediation used PROCESS 4.0, "an observed variable ordinary least squares and logistic regression path analysis modelling tool", with 5,000 bootstrap samples (p. 12–14). PROCESS has no cluster option. Its bootstrap resamples rows, which are probes nested in 106 or 77 people.

## Part 1. Three-level threat scan (pre-narrowing)

Each threat gives its level, the claim it bears on, the threat itself and the evidence.

**T1. Analytical: by-subject slope variance is ignored (C1, C2, C3a).** Music is manipulated within person. The models give each subject a random intercept only, so the music effect is tested against probe- or trial-level residual variance (df ≈ N_obs). It should be tested against the between-person variance of the music effect. Evidence: the printed df on p. 9–12 and the stated random-effects lists. The most exposed cells are RT in Exp 1 (t = 1.982, p = .047, b = 7.8 ms) and Exp 2 (p = .030), TF in Exp 1 (t = −2.80) and ED in Exp 2 (t = −3.20).

**T2. Analytical: the mediation bootstrap treats clustered probes as independent (C3b, C4).** PROCESS resamples rows. Mood and arousal ratings, state reports and RTs are repeated 60 times per person and are surely strongly person-clustered. The printed CIs are therefore too narrow. Evidence: p. 12–14 ("observed variable" OLS/logistic) and `claims.md` Shared design ("does not say how clustering … is handled"). The most exposed cells are E1 arousal on MW vs ED (IE 0.018, CI [0.006, 0.035]) and E1 mood on MW vs ED (0.064, [0.019, 0.111]). C3 needs all 12 cells and C4 needs all 6 mood-first cells.

**T3. Test–theory and analytical: the b-path mixes within-person and between-person variation (C3b, C4).** X is purely within-person and balanced (30 vs 30 probes per person). The single-level b-path (M → Y given X) pools within-person (state) and between-person (trait) association. People who are generally happier or more alert may simply report less mind-wandering. That between-person component cannot carry a within-person manipulation, so the pooled indirect effect can overstate the mechanism the claim names. Evidence: p. 12 (PROCESS, no centring mentioned) and the design on p. 3.

**T4. Test–theory: the serial-mediation order is not identified, and a difference in significance is read as precedence (C4).** Mood and arousal are measured at the same probe, with arousal always asked first (p. 6–7). The two serial orders are saturated path models with identical fit. "Mood precedes arousal" (p. 16) rests on one order being significant in 6 of 6 cells and the other in 1 of 6. That is a difference in significance, not a tested difference. Evidence: p. 13–14 and p. 15–16.

**T5. Analytical: no period effect in the crossover (C1, C2, C3a).** The design is AB/BA (51/55 and 38/39 sequences; schema). Order enters as a 2-level random intercept, which is confounded with the subject intercept and so removes nothing from the within-person contrast. A period effect (fatigue or practice across the halves, separated by a 10-minute break, p. 7) is not modelled. With unequal sequence groups it biases the music estimate by about 0.04 × the period effect and inflates residual variance. Evidence: p. 8 ("presentation order … as a random effect"). This matters most for the marginal E1 RT cell.

**T6. Test–theory: mediator and outcome are concurrent self-reports, so mediation is not identified (C3, C4).** Mood, arousal and state are reported at the same probe. The state report plausibly drives the alertness rating, as in "non-alert, or my mind is blank" (p. 6). Common-method variance is also likely. Sequential ignorability cannot hold by design. The released probe sequence allows only a partial lag diagnostic; the core threat cannot be tested.

**T7. Data processing: RT units, the exclusion count and the tail (C2).** The release stores RT apparently in seconds, with a maximum of 243.9 s and no unit label. The paper reports 1,084 exclusions under the 100 ms / 5000 ms rule (p. 10), while the unconditional range check flags 345 cells. The handling of blank RTs and no-go RTs is unstated (schema). The 5000 ms ceiling is far above the PVT lapse convention (≥ 500 ms), so an 8 ms mean difference may live in a few long lapses. Evidence: schema "Domain and key checks" and p. 10. Reconciling the exclusion rule belongs to reproduction. The tail and functional-form question is listed under "considered" below.

**T8. Data processing: which RT is paired with which probe in the RT mediations (C3b, C4 RT cells).** Mediators exist only at probe trials, while RT exists on every go trial. The paper does not say whether Y is the RT of the trial immediately preceding the probe (as in the state–RT model, p. 10), nor how no-go or excluded trials before a probe were handled. Evidence: p. 10 and p. 12. This is a reproduction ambiguity, resolved by the anchor rather than by a check.

**T9. Code versus Methods: the time-on-task covariate (C1–C3a).** The covariate is said to be included (p. 3, p. 8), but the probe-model df (N − 2) imply a fixed part with only the intercept and music. The covariate is balanced across conditions (trials 1–170 in each), so including or omitting it cannot bias the music contrast materially. Unlikely to flip any claim; the anchor resolves it.

**T10. Analytical: functional form of the 1–5 mood and arousal ratings (C3a, C2 "low-arousal").** The ratings are modelled as Gaussian. Endpoint shares are 6–15% (schema), so they are bounded but not piled up. An ordinal CLMM is equally defensible. With |t| ≥ 6.2 for the music effects and ≥ 23 for the TF vs ED arousal contrast, a flip is implausible.

**T11. Test–theory: "low-arousal external distraction" (C2c).** The TF vs ED arousal contrast pools across conditions and across people. People who report ED often may be lower in arousal in general. ED is also higher in arousal than MW, so "low" is relative. With t = −26.1 and −23.3 (p. 12–13), even a within-person version is very unlikely to reverse. This is a wording and scope point for the claim rather than a check.

**T12. Data processing: response quality (C1, C3).** Participants were unsupervised online and music playback was unchecked (p. 7). Some may give invariant mood or arousal answers or one-category probe answers, and the release has no screening flags. Any screen would condition on post-treatment responses, so it can only be a diagnostic. Its flip potential is low given the effect sizes, so it is not proposed.

**T13. Test–theory: manipulation, expectancy and population (all claims).** Participants were self-selected music users who started their own playlist, were not blinded, and gave self-reported outcomes. Compliance was not recorded (p. 7, p. 16). Demand or expectancy effects on self-reports cannot be separated from music effects. This cannot be tested from the released files (no playback records and no playlist-to-trial crosswalk).

**T14. Test–theory: a cross-study difference in significance (C2 "Unlike in previous laboratory studies").** A null lab RT effect is contrasted with p = .047 / .030 here. That is a difference in significance across studies, and no lab data are released, so it cannot be tested here. It is a scope note.

**T15. Analytical: multiplicity (all claims).** Every focal claim is a conjunction across cells: C1 needs 4 cells, C3 needs 12. Under the intersection–union principle a conjunction needs no correction, so multiplicity does not inflate these claims. The mediation outcomes (MW vs ED) were chosen after the main-effect results (p. 8), which is a mild selection with no consequence for the conjunction. Unlikely to flip.

**Coverage by level.**
- *Data processing:* consequential threats exist (T7, T8), but they are reproduction and anchor-definition questions rather than discretionary choices with a single defensible alternative. The tail threat is listed under "considered". The response-quality threat (T12) is post-treatment and unlikely to flip.
- *Analytical good practice:* this is where the largest testable threats sit (T1, T2, T5), alongside T3.
- *Test–theory alignment:* T3 is testable on the released data, and T4 partly so through a temporal diagnostic. T6, T13 and T14 cannot be tested from the released files.

**Absence claims.** Three absence statements appear:
- The arousal-first serial nulls (C4, 5 of 6 cells, with no estimates printed).
- No music effect on mind-blanking in Exp 2 (SC5).
- No musical-training interaction (SC6, with training data unreleased).

The paper gives no smallest effect size of interest (SESOI), and none of these constructs (a logit-scale serial indirect effect, a binary state probability) has a well-cited field benchmark. No equivalence or Bayes-factor check is proposed. The C4 nulls are handled instead by a direct difference contrast (K2, diagnostic cells).

## Part 2. Proposed checks

**Conventions shared by K1 to K4.**
- **Orientation.** Each cell estimate is oriented so that the claimed direction is positive. Oriented estimate = (music-present − music-absent) × s, with s = +1 for TF, ED, mood and arousal, and s = −1 for MW and RT. Mediation indirect effects are oriented so that the anchor rerun's sign is positive; the printed sign depends on the unstated X and Y coding.
- **Margin δ.** δ = 0.5 × the oriented anchor-rerun estimate for that cell. This margin comes from the sample, so it is descriptive. It supports only the sentence "below half the anchor estimate in this sample", never "no meaningful effect". The paper states no SESOI and none is defensible for these scales.
- **Width reference.** w₀ is the width of the anchor rerun's 95% interval for the same cell.
- **Cell and leg labels.** Cell labels follow the Axis C directional table in `rubrics/verdict_calibration.md`. A claim's leg takes the weakest cell label its cell logic needs. An infeasible cell counts as `indeterminate`.
- **Environment and packages.** R 4.6.1, using packages from `env/packages.json` only: `readxl`, `dplyr`, `tidyr`, `lme4`, `lmerTest`, `stats`, `boot` (or a hand-written resampling loop in base R), `parallel` and `jsonlite`.

### K1. Add a by-subject random slope for music to every music P/A model

- **Claims and statistics.**
  - C1: `e1_tf_music_*`, `e1_mw_music_*`, `e2_tf_music_*`, `e2_mw_music_*`.
  - C2(a, b): `e1_rt_music_*`, `e2_rt_music_*`, `e1_ed_music_*`, `e2_ed_music_*`.
  - C3(a): `e1_mood_music_*`, `e2_mood_music_*`, `e1_arousal_music_*`, `e2_arousal_music_*`.
- **Threat and evidence (T1).** The music effect is within-person. The anchor tests it against probe- or trial-level residual variation, as the printed df show (t(6358), t(4618), and Satterthwaite-type df of 916–7531 for the continuous outcomes; p. 9–12). Any person-to-person variation in the music effect is absorbed into the residual and treated as replication. The authors justify their random-effects choice by Barr's maximal-structure recommendation (p. 8). That recommendation's central case is exactly this one: a by-subject slope for a within-subject treatment (Barr, Levy, Scheepers & Tily, 2013, *J. Mem. Lang.* 68:255–278). Omitting the slope inflates the Type I error of the fixed effect when slope variance is non-zero (Barr et al., 2013; Schielzeth & Forstmeier, 2009, *Behav. Ecol.* 20:416–420).
- **The single change.** Replace `(1 | ID)` with `(1 + music | ID)`, with music as a numeric 0/1 dummy in the anchor's coding, keeping the correlated random intercept and slope.
- **Unchanged from the anchor.** The fixed part, including time-on-task if and only if the anchor includes it. The order term exactly as the anchor has it (a random intercept). The link (logit for the binary state outcomes if that is what the anchor reproduces; Gaussian for RT, mood and arousal). The analysis sample, including the anchor's RT exclusions.
- **Full effective specification.**
  - *Binary outcomes:* `glmer(state ~ music [+ tot] + (1 + music | ID) + (1 | order), family = binomial("logit"), control = glmerControl(optimizer = "bobyqa", optCtrl = list(maxfun = 2e5)))`, with Laplace approximation (nAGQ = 1) and a Wald z test and 95% Wald CI. The anchor's t on N − 2 df is numerically the same as z at these df, so the inference method is unchanged.
  - *Gaussian outcomes:* `lmerTest::lmer(y ~ music [+ tot] + (1 + music | ID) + (1 | order), REML = TRUE)`, with a Satterthwaite t test and a 95% CI on Satterthwaite df. If the anchor turns out to use residual df (N − p) for a Gaussian model, the check uses Satterthwaite instead, because residual df cannot reflect a slope variance. That is recorded as a change inseparable from the declared one.
- **Cells compared.** 12 cells: {TF, MW, ED, RT, mood, arousal} × {Exp 1, Exp 2}. Each is compared with the anchor rerun for the same cell. Legs:
  - C1: the four TF and MW cells.
  - C2: the four RT and ED cells. The "low-arousal" contrast is not part of K1 (see T11).
  - C3: the four mood and arousal cells, forming the C3(a) part of the C3 leg. Cell logic for C3 is given under K2.
- **Standing: `correction`.** The original choice tests a within-person effect against the wrong error term. The methodological consensus the authors themselves invoke covers this design: one within-subject treatment and many observations per person. Matuschek et al. (2017, *J. Mem. Lang.* 94:305–315) argue for parsimony in random-effects structure. Their argument concerns dropping slopes the data do not support; it does not license omitting the single treatment slope without estimating it. A singular fit with zero slope variance is accepted as a valid result: the estimate then reverts towards the anchor and the claim survives.
- **Estimand relation: `same_estimand`.** The population, contrast and scale are the same: the subject-conditional difference in log-odds, or in ms or rating points. For the logit cells, adding a slope variance alters the conditional scale only through the random-effects distribution. Common practice treats that as the same estimand, and the claim is directional.
- **Rule.** Directional cell labels, with δ and w₀ as defined in the conventions.
  - The leg for each claim is the weakest of its cells.
  - Because the standing is `correction`: any cell `does_not_hold` makes the claim Not supported, and any cell `indeterminate` makes it Indeterminate (claim rules 2 and 4).
- **Gates and fallbacks.**
  - *Convergence gate:* optimiser return code 0, and either no lme4 convergence warning or max |scaled gradient| < 0.002.
  - *First trigger:* if the gate fails, refit with `lme4::allFit`. Accept the bobyqa fit if all converged optimisers agree on the music estimate within 1e-3 × |estimate| and on its SE within 1%. This is numerically equivalent, so it is not a fallback.
  - *Fallback trigger:* if no optimiser passes the gate, fall back to the uncorrelated structure `(1 + music || ID)`, using the same gates.
  - *If that also fails:* the cell is infeasible (`indeterminate`). A participant-level paired comparison is then reported beside it as a `diagnostic` (per-person condition means or proportions, paired t on 105/76 df), clearly marked as a different scale for the binary cells.
  - *Singular fits* pass the gate and are reported with their variance components.
- **What a sceptic concludes.**
  - *Every cell holds:* the claimed effects do not depend on treating probes or trials as independent replications.
  - *RT cells become weakened_uncertain or indeterminate:* the "faster RT in both experiments" part of C2 rests on an error term that ignores person-to-person variation in the music effect. A few-ms average effect then cannot be distinguished from heterogeneity across 106/77 people. C1, C3(a) and the ED cells are likely to hold given their |t|.
  - *Any C1 cell does_not_hold:* this would be surprising, and would mean the attentional-state claim is carried by a minority of participants.
- **Expected duration.** About 10–20 minutes for 12 fits plus `allFit` where needed.

### K2. Resample participants, not probes, in the PROCESS bootstrap

- **Claims and statistics.**
  - C3(b): `e{1,2}_med_mood_{mwtf,mwed,rt}_*`, `e{1,2}_med_arousal_{mwtf,mwed,rt}_*` (12 cells).
  - C4: `e{1,2}_ser_ma_{mwtf,mwed,rt}_*` (6 mood-first cells). Also the 6 arousal-first serial effects: `e1_ser_am_mwtf_*` plus the five models with no printed estimates.
- **Threat and evidence (T2).** The paper names PROCESS 4.0 and describes it as an observed-variable OLS and logistic path tool with 5,000 bootstrap samples (p. 12–14). PROCESS draws rows independently. Here a row is a probe, and every person contributes about 60 probes in which mood, arousal and state are strongly person-dependent. Resampling dependent observations as if independent understates sampling variance. The valid nonparametric bootstrap for two-level data resamples the top-level units (Davison & Hinkley, 1997, *Bootstrap Methods and their Application*, §3.8; Field & Welsh, 2007, *JRSS B* 69:369–390; Ren et al., 2010, *J. Appl. Stat.* 37:1487–1498).
- **The single change.** Resample participants with replacement, carrying all of each participant's rows into the resample, instead of rows.
- **Unchanged from the anchor.** The point estimator, path equations and coding of X, M and Y. The analysed subset for each outcome: MW vs TF probes, MW vs ED probes, or the anchor's RT–probe pairing. OLS for the mediator equations and logistic regression (or OLS for RT) for the Y equation. The unstandardised indirect effect (a × b for PROCESS model 4; a₁ × d₂₁ × b₂ for model 6). B = 5,000 resamples. Percentile 95% intervals, which is the PROCESS default. No covariates beyond those in the anchor's PROCESS reconstruction.
- **Full effective specification.**
  - *Simple model (PROCESS model 4):* `M ~ X` (lm) and `Y ~ X + M` (glm binomial-logit, or lm for RT).
  - *Serial model (PROCESS model 6):* `M1 ~ X`, `M2 ~ X + M1`, `Y ~ X + M1 + M2`.
  - *Resampling:* the resampling unit is ID, unstratified, with seed 9485 and RNG `"L'Ecuyer-CMRG"` for parallel streams.
  - *Output:* each IE is computed on each resample. The point estimate is the full-sample estimate, which is identical to the anchor rerun.
- **Cells compared.** Each cell compares the anchor rerun's row bootstrap with the cluster bootstrap, for:
  - 12 simple IEs (C3b).
  - 6 mood-first serial IEs (C4 leg).
  - 6 arousal-first serial IEs (descriptive).
  - 6 `diagnostic` difference cells: mood-first IE − arousal-first IE, computed from the same resamples for each outcome × experiment. These address the C4 "precedence" reading (T4) as a direct contrast, not a difference in significance.
- **Standing: `correction`.** The bootstrap must resample independent units. Row resampling of person-clustered data is invalid for this design by the cited consensus.
- **Estimand relation: `same_estimand`.** The point estimate is unchanged; only the interval changes.
- **Rule.** Directional cell labels. Because the point estimate equals the anchor's, b ≥ δ always holds. A cell is therefore `holds` if the cluster-bootstrap lower limit is above 0. Otherwise it is `weakened_uncertain` if its width is at most 1.5 w₀, where w₀ is the anchor row-bootstrap width, and `indeterminate` if wider.
  - *C3 leg:* the weakest of the 12 simple-IE cells, combined with the K1 C3(a) cells in that check's leg.
  - *C4 leg:* the weakest of the 6 mood-first cells. The "arousal-first mostly non-significant" half of C4 is an absence statement with no defensible SESOI. It is reported descriptively and through the difference cells, not labelled.
  - *Difference cells* are `diagnostic` and never change a label.
- **Gates.**
  - *Failed resamples:* a resample fails if the logistic fit gives a glm.fit non-convergence or separation warning. Failures must be ≤ 1% of resamples per cell and are dropped and counted. Above 1%, the cell is infeasible (`indeterminate`) and the cause is reported.
  - *Monte Carlo precision:* compute the MCSE of the percentile limit nearest zero by the binomial order-statistic method. If that limit lies within 2 MCSE of zero, rerun that cell with B = 20,000 and seed 9486. This trigger is locked and depends on a completed run, not on elapsed time.
  - No other fallback.
- **What a sceptic concludes.**
  - *All 12 simple and 6 mood-first cells hold:* the mediation intervals did not depend on treating probes as independent. The C3 and C4 statistical claims stand, subject to the identification limits under "untestable".
  - *Any cell becomes indeterminate:* the "separately … in both experiments" conjunction is not established at the person level. The small E1 MW-vs-ED cells are the likely casualties.
  - *Difference cells with intervals including zero:* the data do not distinguish the two serial orders. "Mood precedes arousal" then rests only on a difference in significance.
- **Expected duration.** About 30 cell-models × 5,000 resamples, each of 2–3 regressions on 2,500–6,400 rows. This takes about 40–60 minutes on 8 cores.

### K3. Separate the within-person b-path from the between-person b-path in the simple mediations

- **Claims and statistics.** C3(b): the same 12 simple-IE targets as K2. C4 is not included, to keep the change single.
- **Threat and evidence (T3).** X is within-person and exactly balanced per person (5 blocks × 6 probes in each condition; schema: 340 trials and 60 probes per person). The single-level Y equation's coefficient on M is a mix of two parts. One is the within-person association: a better mood than usual goes with less mind-wandering. The other is the between-person association: people with generally better mood report less mind-wandering. A within-person manipulation can transmit its effect only through the within-person component. In 1-1-1 designs the conflated coefficient is interpretable as neither (Zhang, Zyphur & Preacher, 2009, *Organ. Res. Methods* 12:695–719; Preacher, Zyphur & Zhang, 2010, *Psychol. Methods* 15:209–233). The paper reports no centring (p. 12). Its theoretical claim, music → momentary mood and arousal → momentary state, is a within-person mechanism (p. 2–3, 15–16).
- **The single change.** In the Y equation, replace M with two terms: M_w = M − m̄_i and m̄_i. Here m̄_i is participant i's mean rating over all of that participant's probes in the experiment, both conditions, computed before any outcome-based subsetting so that it is balanced with respect to X. The indirect effect becomes a × b_w.
- **Effect on the a-path.** It is unchanged. With X exactly balanced within person, the pooled OLS a-path equals the within-person a-path. A rerun asserts this equality to 1e-8 as a gate.
- **Unchanged from the K2 specification.** Path models, coding, subsets, link, percentile 95% CI, and the 5,000-resample cluster bootstrap with seed 9485. The comparison is made against both the anchor rerun and the K2 cell for the same IE. K3 therefore inherits K2's correction, which is a shared assumption stated explicitly here. Its own change is the b-path decomposition.
- **Cells compared.** 12 cells: {mood, arousal} × {MW vs TF, MW vs ED, RT} × {Exp 1, Exp 2}. Each cell reports a × b_w (labelled) and a × b_between (descriptive).
- **Standing: proposed `correction`.** The claim names a within-person mechanism. For that claim the conflated coefficient is biased by any stable between-person confounding of M and Y, and the cited multilevel-mediation literature treats the decomposition as required in 1-1-1 designs. If the lead judges this argument incomplete, the check should run as `equally_defensible`. It stays core either way, because the estimand relation is the same (see the next point).
- **Estimand relation: argued `same_estimand`.** The causal quantity is unchanged: the indirect effect of X through M on the same Y scale, in the same population and contrast. Only the estimator changes, removing a known contamination of b. If the lead reads the claim's estimand as the pooled PROCESS coefficient itself, reclassify the check as `changed_estimand`, `separate`.
- **Rule.** Directional cell labels as in K1, against δ = 0.5 × the oriented anchor IE and w₀ = the anchor CI width.
  - *If `correction`:* a `does_not_hold` cell makes C3 Not supported, and an `indeterminate` cell makes it Indeterminate.
  - *If `equally_defensible`:* a `does_not_hold` cell makes C3 Fragile.
- **Gates.**
  - The a-path equality assertion must pass, and K2's resample-failure and MCSE gates apply.
  - A participant whose mediator has zero within-person variance contributes M_w = 0. That participant is retained and counted.
  - No fallback.
- **What a sceptic concludes.**
  - *a × b_w holds in all 12 cells:* the mediation pattern is carried by momentary, within-person covariation and is not an artefact of trait differences. C3's statistical support is then as strong as concurrent self-reports allow.
  - *Within-person IEs shrink below half the anchor IE (`weakened_smaller`), or the CI excludes δ while including zero (`does_not_hold`):* much of the printed "mediation" reflects who reports good mood or alertness, not what music changes in the moment. The RT cells are the ones most likely to shrink.
- **Expected duration.** About 20–30 minutes on 8 cores.

### K4. Model the crossover period effect

- **Claims and statistics.** The same 12 cells as K1 (C1; C2(a, b); C3(a)).
- **Threat and evidence (T5).** The design is a two-period AB/BA crossover with unequal sequence groups: 51/55 in Exp 1 (p. 3) and 38/39 in Exp 2 (schema). The 10-minute break between halves (p. 7) does not remove practice or fatigue differences between periods. The anchor "controls" order only through a 2-level random intercept (p. 8). That intercept is between-person, so it is absorbed by the subject intercepts and does nothing for the within-person contrast. Standard crossover analysis includes a fixed period effect (Jones & Kenward, 2014, *Design and Analysis of Cross-Over Trials*, 3rd ed., ch. 2; Senn, 2002, *Cross-over Trials in Clinical Research*, 2nd ed.). Without it, the music estimate absorbs (n₂ − n₁)/N × period effect, about 0.04 × the period effect in Exp 1, and residual variance is inflated.
- **The single change.** Add a fixed period term (first half = −0.5, second half = +0.5), derived from the trial order and the sequence flag (schema: one transition per participant). Period equals the music × order interaction, so this is the standard period adjustment and is not a second change.
- **Unchanged from the anchor.** Everything else, including the random-intercept-only structure, the order random intercept, time-on-task as the anchor has it, the links, the df method and the sample.
- **Cells compared.** 12 cells against the anchor rerun. A further cell family runs K1's random-slope specification plus period. It is reported beside the core cells and is not core, because it combines two changes.
- **Standing: `equally_defensible`.** Crossover convention favours modelling period. However, with near-balanced sequences the unadjusted within-person contrast is close to the adjusted one and is not invalid. Competent analysts could omit period when sequences are balanced.
- **Estimand relation: `same_estimand`.** The music effect is averaged over periods, in the same population and on the same scale.
- **Rule.** Directional cell labels as in K1. A `does_not_hold` cell makes the claim Fragile (claim rule 3). Other non-holds make it Qualified.
- **Gates.** As in K1 for convergence, with no slope fallback because there is no slope. The period coefficient and its CI are reported in every cell.
- **What a sceptic concludes.**
  - *All cells hold:* the counterbalancing worked as intended and period effects do not drive any claim.
  - *The E1 RT cell loses its lower bound (`weakened_uncertain`) or falls to `does_not_hold`:* the p = .047 RT effect is within the range a practice or fatigue difference between halves can produce. The "faster RTs in both experiments" claim is then fragile on that design choice alone.
- **Expected duration.** About 5–10 minutes.

### K5. Temporal-precedence diagnostic for "mood precedes arousal"

- **Claim.** C4, the precedence interpretation (p. 1, p. 16). This is a `separate` diagnostic and never alters a label.
- **Threat and evidence (T4).** The serial models are fitted on concurrent ratings. Both orders are saturated, so the data cannot prefer one order through those models. The authors nonetheless conclude "the effects of mood precede those of arousal" (p. 16). The released probe sequence does give the data a temporal dimension: six probes per block at known trial positions (schema: the time-on-task index 34 × (block − 1) + trial). That allows a cross-lagged check of whether mood leads arousal or arousal leads mood.
- **Specification.**
  - *Data:* within each experiment, order probes by participant, period, block and trial. Use lagged values only within the same block (5 lagged pairs per block, about 50 per participant), which avoids spanning the optional between-block breaks.
  - *Centring:* centre mood and arousal within person (person mean over all probes), so the lags carry within-person dynamics only (Hamaker, Kuiper & Grasman, 2015, *Psychol. Methods* 20:102–116, on separating within from between).
  - *Models:* two `lmer` models (REML, Satterthwaite) of the form `arousal_k ~ mood_w[k−1] + arousal_w[k−1] + music + period + (1 | ID)` and `mood_k ~ arousal_w[k−1] + mood_w[k−1] + music + period + (1 | ID)`.
  - *Quantities:* β_MA (lagged mood → arousal), β_AM (lagged arousal → mood), and the difference Δ = β_MA − β_AM. Both ratings are on the same 1–5 scale; standardised versions using within-person SDs are also reported.
  - *Inference:* cluster-bootstrap 95% percentile CI for Δ, resampling participants, with 5,000 resamples and seed 9487.
- **Cells.** Δ, β_MA and β_AM, in each experiment.
- **Standing:** `diagnostic`. **Estimand relation:** `diagnostic`, since it isolates the ordering assumption behind C4's interpretation.
- **Rule.** Reported separately and never labelled. Pre-stated readings:
  - Δ > 0 with the CI excluding 0 in both experiments: consistent with mood leading arousal at the probe timescale.
  - The CI includes 0: the data do not order the two.
  - Δ < 0 with the CI excluding 0: the reverse of the stated precedence.
- **Gates.** The convergence gate is as in K1. The model uses no fallback. Nickell-type bias in within-centred lagged models with T ≈ 50 is about −(1 + ρ)/(T − 1) on the autoregressive terms. That is small and of similar size in both equations, so it is reported rather than corrected.
- **What a sceptic concludes.**
  - *Consistent result:* precedence is at least not contradicted at a ~50-second lag.
  - *Null or reversed result:* the C4 interpretation rests only on the asymmetric significance of two equivalent models, and the abstract's "consistent with the mood-arousal account" overstates what was shown.
  - *Either way:* this check cannot establish causation, because shared momentary causes remain.
- **Expected duration.** About 30–40 minutes for the bootstrap, on 8 cores.

### Considered but not proposed

- **RT functional form and tail (T7).** Mean response speed (1/RT), the PVT metric recommended by Basner & Dinges (2011, *Sleep* 34:581–591), would test whether "faster" holds outside the long-lapse tail. It changes the scale, so it would be a `changed_estimand`, `separate` check. It is worth adding if the lead has room, because a sceptic would read a speed null with a mean-RT effect as "fewer long lapses" rather than "faster responding". It was ranked below K1 to K4 because K1 and K4 already target the marginal RT cells on the same scale.
- **Ordinal mood and arousal models (T10)** and **a multinomial joint model of the four states:** equally defensible, but cannot plausibly flip claims with |t| ≥ 6.
- **Response-quality screens (T12)** and **leave-one-participant-out influence:** post-treatment filters or low flip potential at N = 106/77.
- **Equivalence tests for the C4 arousal-first nulls, SC5 and SC6:** no informed SESOI or defended prior exists, and SC6 has no released data.

### Threats the released data cannot test

- **Identification of mediation (T6).** The mediators and outcome are concurrent self-reports, with possible reverse causation from state to rated alertness and common-method variance. K3 and K5 only narrow this.
- **Compliance and expectancy (T13).** Playback was not recorded, participants were unblinded and self-selected music users, and outcomes were self-reported.
- **Playlist-feature and musical-training moderation (SC6, SC7).** There is no playlist-to-trial crosswalk and no training records.
- **The cross-study contrast with the laboratory RT null (T14).**
- **Differential carryover in the AB/BA crossover.** It is aliased with the treatment × period interaction, so it is not separately estimable (Freeman, 1989, *Stat. Med.* 8:1421–1432).
- **The printed exclusion count of 1,084.** This depends on undocumented unit and trial handling and belongs to reproduction.

STATUS: ok
