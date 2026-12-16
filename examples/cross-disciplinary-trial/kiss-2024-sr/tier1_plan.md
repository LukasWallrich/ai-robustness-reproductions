# Tier 1 plan: kiss-2024-sr

Kiss & Linnell (2024), *Scientific Reports* 14:9485. Built from the fixed `protocol/shortlist.md` (S1–S8), `protocol/external_candidates.md` (X-01 to X-06), `intake/claims.md`, `intake/targets.yaml`, the paper, `dossier/schema_summary.md`, `dossier/code_static/SCREENING.md`, `env/ENVIRONMENT.md`, `env/packages.json` and both rubrics. No study data were opened.

Abbreviations: MW mind-wandering, TF task-focus, ED external distraction, RT reaction time, IE indirect effect (a product of path coefficients). "Music effect" means music present versus music absent within a person.

## Decisions to review

1. **Nine checks, not eight.** The eight shortlisted checks are kept as fixed. One external candidate, X-06, is adopted as a ninth check (T1-09), because it supplies the single defensible alternative that the shortlist recorded as missing for a high-consequence uncovered threat: the 1–5 ratings enter every path model as equally spaced scores, while the paper's own theory makes the arousal–performance relation non-linear (p. 2). It is a core, equally defensible check on C3.
2. **No claim reaches `Robust`.** Every focal claim carries at least one necessary test that the released files cannot support (section a.4), so the best available label is `Qualified`.
3. **Anchor without time-on-task.** The reconstructed original models contain the music term only. The per-model descriptions (pp. 9–12) list no covariate and the printed degrees of freedom for the thought-probe models equal the number of probes minus two, which leaves room for an intercept and one slope. Memo A included the covariate (section f, point 11).
4. **C4 is not split.** Its core legs test the six mood-first serial products. The "mostly confined to mood first" half is an absence and precedence statement with no defensible margin; it is listed as untestable and examined only by the separate check T1-05.
5. **S1 is a `correction`, S4 is `equally_defensible`.** Both were disputed among the memos (section f, points 1 and 6).
6. **Three separate checks use `judgement` rules** (T1-05, T1-07, T1-08). Their alternatives have no counterpart in the original specification or sit on a different scale, so the executable rule's benchmark is undefined. Every core leg is executable.

No package is added. Nothing needs a decision before the lock.

## (a) Claims, logic, availability and coverage

### a.1 Frame

- **Anchor.** No analysis code was released (`dossier/code_static/SCREENING.md`). `anchor_mode: "methods_recode"`, `original_lang: "none"`. Every check refits the reconstructed original specification of section b.0 in the same code on the same rows and compares against that rerun, not against the printed number. No original script is translated, so no estimator mapping from another language applies; section b.0 states how each described procedure is rendered in R.
- **Blinding.** All nine checks are `outcome_blind`. `intake/prior_knowledge.md` reports an author correction to a URL and an acknowledgement, and no critique, replication or reanalysis. It informed no check, threshold or prior, so `prior_knowledge` appears in no `origin`. All six external candidates are audited `outcome-blind`.
- **Margin.** The paper states no smallest effect of interest and none is defensible on these scales. Every directional rule uses half of the rerun anchor estimate as a descriptive benchmark (`observed_benchmark`, fraction 0.5). It supports the sentence "below half the estimate in this sample" and nothing about absence or equivalence.

### a.2 Focal claims

| ID | Claim (page) | Logic: the claim holds if | Availability |
|---|---|---|---|
| C1 | In both experiments, music decreased mind-wandering and increased task-focus (p. 1) | all four cells {MW, TF} × {Exp 1, Exp 2} show the stated direction | `open` |
| C2 | In both experiments music led to faster RT while increasing low-arousal ED states (p. 1) | RT is lower and ED more frequent with music in both experiments (four cells), and ED probes carry lower alertness ratings than TF probes in each experiment (two qualifier cells) | `open` |
| C3 | Mood and arousal increased with music and each separately mediated its effects on attentional state and RT, in both experiments (p. 1, p. 15) | mood and arousal are higher with music in both experiments (four cells) and all 12 simple indirect effects lie in the claimed direction with a 95% interval excluding zero | `open` |
| C4 | Serial mediation was mostly confined to models with mood first and arousal second (p. 1, pp. 15–16) | all six mood-first serial products lie in the claimed direction with an interval excluding zero, and the arousal-first products are mostly not distinguishable from zero | `open` |

The trial workbooks behind every focal claim are public and complete (36,040 and 26,180 trial rows; 106 and 77 participants). No focal claim rests on restricted or exempted data, so none is `partial` or `restricted`.

### a.3 Coverage by level

| Level | Covered by | Not covered |
|---|---|---|
| Data processing | T1-06 (RT tail, trial type, scale); T1-01's leave-one-participant-out report (participant leverage) | Attrition and screening history; meaning of blank RT cells; the printed count of 1,084 exclusions |
| Analytical good practice | T1-01 (dependence in the music-effect models), T1-02 (period), T1-03 (bootstrap unit), T1-04 (within- versus between-person paths), T1-09 (scoring of the ratings in the paths) | Multiplicity needs no check: every focal claim is a conjunction, which a correction would not weaken |
| Alignment of test and theory | T1-05 (order of the path variables), T1-07 (low-arousal ED), T1-08 (first-period contrast), all diagnostic | Identification of mediation from concurrent self-reports; the ED construct; compliance and demand; carryover |

The two "low-arousal" qualifier cells of C2 (`e{1,2}_arousal_tf_vs_ed_*`) are under no core check. No memo found a threat that could plausibly move a contrast with |t| of 23 to 26 (pp. 12–13); the gap between that pooled state contrast and the claim's wording is examined by T1-07, and T1-01's leave-one-participant-out report includes both cells without a vote.

### a.4 What no check can test

**Necessary tests the released files cannot support** (entered as `unresolved_threats`; any entry rules out `Robust`):

| Threat | Claims | Why untestable |
|---|---|---|
| Differential carryover and treatment × period interaction, including withdrawal when habitual listeners lose their music in the second half | C1, C2, C3 | Aliased with each other in a two-period crossover; T1-08 informs but cannot identify it |
| Playback compliance and expectancy | C1, C2, C3 | No playback or compliance record was released (p. 7); participants were unblinded, chose their own music and self-reported the outcomes |
| ED option covers sounds and bodily sensations, possibly the music itself | C2 | The probe wording (p. 6) does not separate hearing the music from being distracted by the surroundings; no item distinguishes them |
| Analysed RT sample cannot be reconstructed | C2 | The paper reports 1,084 exclusions (p. 10); the stated cutoffs flag 345 recorded times; no exclusion flag, unit guide or response-event log was released |
| Mediator and outcome are concurrent self-reports, and RT and the state report precede both ratings within a probe (pp. 6–7) | C3, C4 | Reverse causation and shared method variance cannot be separated from mediation; T1-05 narrows this, no check identifies it |
| Path models are fitted on rows selected by the outcome (MW or TF; MW or ED; valid RT) | C3, C4 | Music changes which state is reported, so the selection is post-treatment; the only proposed repair (memo A check 2) estimates an effect for no population |
| Arousal-first serial products "mostly" null, and mood preceding arousal | C4 | An absence statement with no informed margin or defended prior; five of the six arousal-first estimates are not printed; the order of two concurrent ratings is not identified |
| Linear scoring of the ratings inside the serial chain | C4 | T1-09 relaxes it for the simple products only; no single defensible serial product with categorical mediators was proposed |

**Other limits carried into scope, not into the labels.** The sample is restricted to habitual music listeners among psychology undergraduates (authors' own caveat, p. 16). Alertness is a single self-rated item that the authors call exploratory (p. 6). Recruitment and screening records, practice trials, demographics, musical training, Qualtrics items and physiological measures are absent from the release, and gaps in the ID ranges (1–120 for 106 people; 1–100 for 77) cannot be explained. Musical training and playlist features (SC6, SC7) are untested: training is unreleased and only 41 of 106 and 20 of 77 playlists are deposited, with no verified link to the task records. The contrast with the laboratory RT null ("unlike in previous laboratory studies") is a difference in significance across studies whose other half is not in the release.

## (b) Checks

### b.0 Common specification

**Software.** R 4.6.1 with the pinned library of `env/packages.json`: `readxl` 1.6.0, `dplyr` 1.2.1, `tidyr` 1.3.2, `lme4` 2.1-0, `lmerTest` 3.2-1, `jsonlite` 2.0.0, and base `stats` and `parallel`. No package is added.

**Rows.** Read the `raw data` sheet of each `Raw data.xlsx`, trim header whitespace and align column case across experiments. Structural gates, each of which stops the affected cells if it fails: unique `ID × music-present × block × trial` keys; 106 and 77 participants; two periods per participant with one transition in row order that agrees with the sequence flag (`TRUE` = music first); five blocks of 34 trials per period; three `TRUE` no-go flags per block and blanks elsewhere; six valid state reports per block with alertness and mood ratings on the same rows. A go trial is a row with a blank no-go flag. Period is 1 when `music-present` equals `presentation order`, otherwise 2. No participant is dropped to repair a failed gate.

**RT.** Recorded times are treated as seconds and multiplied by 1,000 without rounding. Import gate: the unconditional counts below 100 ms and above 5,000 ms equal the schema's 167 and 101 (Experiment 1) and 64 and 13 (Experiment 2). The anchor RT sample is go trials with a recorded time from 100 to 5,000 ms inclusive. The trial-type rule comes from the Methods, which define RT as the time to stop an upward-counting clock and score no-go responses separately as false alarms (pp. 6, 10); it is not chosen by closeness to print.

**Anchor mixed models** (the paper's "linear mixed model", pp. 9–12), one experiment at a time. `absent` is 1 for music absent and 0 for music present, matching the paper's sign convention.

| Outcome | Anchor fit | Interval |
|---|---|---|
| MW, TF, ED (each state against all others, every probe) | `lme4::glmer(y ~ absent + (1 \| ID) + (1 \| order), family = binomial("logit"), nAGQ = 1)` | Wald, estimate ± 1.96 SE (the printed t on probes − 2 df is numerically z) |
| RT (anchor RT sample), mood, alertness (every probe) | `lmerTest::lmer(y ~ absent + (1 \| ID) + (1 \| order), REML = TRUE)` | Satterthwaite t, 95% |
| Alertness by state (C2 qualifier) | `lmerTest::lmer(arousal ~ state + (1 \| ID), REML = TRUE)`, TF as reference | Satterthwaite t, 95% |

The logit link is inferred: the paper names none, and the printed coefficients for the binary outcomes are on a log-odds scale given the proportions in Fig. 3. The fixed part has no time-on-task term (Decisions to review 3). `order` is the two-level sequence flag, entered as a random intercept as the paper states (p. 8); its variance may be estimated as zero.

**Mixed-model gate (G-MM).** Optimiser return code 0; no `lme4` convergence warning other than a singular-fit message; finite coefficients; a positive finite standard error; for Gaussian fits a positive finite Satterthwaite df. A singular fit passes and is reported with its variance components. Optimiser ladder for the identical model: `bobyqa` (maxfun 2e5), then `nloptwrap`, then `Nelder_Mead` (maxfun 5e5); the first fit that passes is used. This is the same specification on a locked equivalent backend, not a fallback. A cell whose anchor rerun fails G-MM on all three is infeasible (`failed_diagnostics`) in every check that uses it.

**Anchor path models** (the paper's PROCESS 4.0 models, pp. 12–14), one experiment and outcome at a time. X is 1 for music present and 0 for absent. Mediators are the raw 1–5 ratings.

| Outcome | Rows | Y |
|---|---|---|
| `mwtf` | probes reporting MW or TF | 1 = TF, 0 = MW; logistic regression |
| `mwed` | probes reporting MW or ED | 1 = ED, 0 = MW; logistic regression |
| `rt` | probe rows that are go trials with a time in the anchor RT sample, any state | RT in ms on the same row; OLS |

- Simple model (PROCESS model 4): `M ~ X` by OLS gives a; `Y ~ X + M` gives b; IE = a × b.
- Serial model (PROCESS model 6), mood first: `mood ~ X` gives a₁; `arousal ~ X + mood` gives d; `Y ~ X + mood + arousal` gives b₂ (the alertness coefficient); IE_MA = a₁ × d × b₂. Arousal first swaps the two ratings and gives IE_AM.
- Every equation has an intercept and no other term, weight or standardisation. OLS by QR; logistic regression by `stats::glm` with `epsilon = 1e-8`, `maxit = 25`, refitted once at `maxit = 100` if iterations run out.
- Interval: 5,000 bootstrap draws of rows with replacement within the analysed rows, shared across mediators and orders for an outcome; 95% percentile limits (R quantile type 7), the PROCESS default. The paper does not state the resampling unit; rows are the reconstruction (T1-03 tests this).

**Path gate (G-PATH).** In the full sample: both levels of X and, for binary outcomes, both outcome values; full rank; converged logistic fit; no fitted probability numerically 0 or 1; finite coefficients. A full-sample failure makes the cell infeasible (`failed_diagnostics`). Within a bootstrap draw the same conditions define a valid draw. Invalid draws are dropped and counted, never redrawn; more than 1% invalid (over 50 of 5,000) makes the cell infeasible (`failed_diagnostics`).

**Resampling.** RNG `Mersenne-Twister`, `Inversion`, `Rejection`. All draws are generated serially from one stream before any fitting and stored as index matrices, so results do not depend on the number of cores.

| Draws | Seed | Used by |
|---|---|---|
| Participants, Experiment 1: 5,000 × 106 draws from the sorted IDs | 20260601 | T1-03, T1-04, T1-05, T1-09 |
| Participants, Experiment 2: 5,000 × 77 | 20260602 | same |
| Rows, Experiment 1, outcomes `mwtf`, `mwed`, `rt` | 20260611, 20260612, 20260613 | anchor |
| Rows, Experiment 2, same order | 20260621, 20260622, 20260623 | anchor |

A drawn participant brings all of their rows; a participant drawn twice counts as two people. Outcome restrictions are applied after the draw, and a participant with no eligible row contributes none. Draws are unstratified. The same participant draws serve every outcome, mediator, order and check, so contrasts between products are paired.

**Monte Carlo rule.** The Monte Carlo standard error of each percentile limit is the standard deviation of that limit across 20 consecutive batches of 250 draws, divided by √20. If the limit nearer zero of any voting cell lies within two such errors of zero, all cells of that experiment in that check are recomputed on 20,000 draws: the original 5,000 plus 15,000 from seed + 100. The extended result stands whatever it shows. This is a precision rule triggered by a completed run, never by elapsed time.

**Orientation.** Every cell is exported with the claimed direction positive, and every rule uses `direction: "positive"`. Music-effect cells: the `absent` coefficient for MW and RT, its negative for TF, ED, mood and alertness. Path cells: the product for `mwtf` and `mwed`, its negative for `rt` (limits reversed). Unoriented values are stored beside them for reproduction. Orientation follows the claim and is fixed before any result.

**Cell rule for directional legs** (`rubrics/verdict_calibration.md`, Axis C, as implemented in `scripts/claim_rules.py`). With oriented alternative estimate b and interval [lo, hi], rerun anchor estimate b₀ and interval width w₀, and δ = 0.5 × b₀: `holds` if lo > 0 and b ≥ δ; `weakened_smaller` if lo > 0 and b < δ; `does_not_hold` if hi < 0, or the interval includes zero and excludes δ; otherwise `weakened_uncertain` if the width is at most 1.5 × w₀ and `indeterminate` if wider. If the rerun anchor estimate is not in the claimed direction no benchmark exists and the cell is `indeterminate`. An infeasible cell counts as `indeterminate`. Where a check supplies `benchmark_difference_ci`, "excludes δ" is judged on a joint interval for the alternative minus half the anchor.

**Interruption.** An interrupted run is `execution_status: pending` and is resumed or rerun with the same specification. No rule here depends on elapsed time.

### T1-01. By-participant random slope for music (S1)

- **Claims.** C1 (4 cells), C2 (4 cells), C3 main effects (4 cells).
- **Threat.** Music is applied to a whole period, once per person. A model with a participant intercept only treats 30 probes or about 155 go trials from one continuous exposure as independent replications of the music effect, so person-to-person variation in that effect is counted as precision. The stated random effects are subject and presentation order (pp. 8–12), and the printed df count probes (6,358; 4,618). The most exposed cells are RT (p = .047 and .030), Experiment 1 TF and Experiment 2 ED.
- **Anchor.** `methods_recode`; the anchor mixed models of b.0. No translation mapping applies.
- **Sample.** Unchanged: every probe for MW, TF, ED, mood and alertness; the anchor RT sample for RT.
- **Before.** `(1 | ID) + (1 | order)` beside the fixed `absent` term.
- **After.** `(1 + absent | ID) + (1 | order)`, with a correlated intercept and slope. Everything else is the anchor: fixed part, link, estimation (`glmer` Laplace, `lmer` REML), optimiser ladder, sample. With an unstructured 2 × 2 covariance the fit does not depend on how `absent` is coded.
- **Changes inseparable from the declared one.** For Gaussian cells the Satterthwaite df fall to about the number of participants. For binary cells a slope variance moves the participant-conditional log-odds scale; the coefficient is still read as the same conditional contrast.
- **Contrasts and intervals.** The oriented music coefficient; Wald 95% for binary cells, Satterthwaite t 95% for Gaussian cells, the same method on both sides.
- **Seeds, iterations.** Deterministic; none.
- **Gates.** G-MM. A singular fit with zero slope variance is a valid result that returns the anchor.
- **Fallback F1.** Trigger: the random-slope model fails G-MM with all three optimisers on completed fits. Specification: uncorrelated intercept and slope, `(1 | ID) + (0 + absent_c | ID) + (1 | order)` with `absent_c = absent − 0.5`, same gates and ladder. If F1 also fails, the cell is infeasible (`failed_diagnostics`).
- **Cross-check, no vote.** Leave-one-participant-out jackknife of the anchor model (memo A check 4): refit without each participant in turn; SE = √[(N − 1)/N × Σ(bᵢ − b̄)²], t reference with N − 1 df, centred on the full estimate. It reaches a participant-level standard error without the covariance model at risk. Reported with it: the range of leave-one-out estimates, the largest single shift and whether any deletion reverses the sign. It also covers the two alertness-by-state cells of C2.
- **Standing.** `correction`. The authors justify their random effects by Barr's maximal-structure recommendation (p. 8, ref. 88). Its central case is a by-subject slope for a within-subject treatment, and omitting it inflates the false-positive rate of the fixed effect whenever the slope varies (Barr, Levy, Scheepers & Tily 2013, *J. Mem. Lang.* 68:255–278; Schielzeth & Forstmeier 2009, *Behav. Ecol.* 20:416–420). The parsimony argument of Matuschek et al. (2017, *J. Mem. Lang.* 94:305–315) concerns dropping slopes the data do not support after estimating them, which the gate already allows. The standing applies to the random-effects structure as the paper states it.
- **Blinding.** `outcome_blind`. **Estimand relation.** `same_estimand`. **Role.** Core.
- **Cells.** C1: `e1_mw`, `e1_tf`, `e2_mw`, `e2_tf`. C2: `e1_rt`, `e1_ed`, `e2_rt`, `e2_ed`. C3: `e1_mood`, `e1_arousal`, `e2_mood`, `e2_arousal`. Cell logic `all` in each leg.
- **Rule.** Directional, positive, `observed_benchmark` 0.5. Because this is a correction, a `does_not_hold` cell makes its claim Not supported and an `indeterminate` cell makes it Indeterminate.
- **Shared assumptions.** Keeps the anchor's omission of a period term (T1-02) and the anchor's RT sample and scale (T1-06).

### T1-02. Fixed period term in the crossover (S2)

- **Claims.** C1, C2, C3 main effects; the same 12 cells as T1-01.
- **Threat.** The design is a two-period crossover with sequences of 51 and 55 (Experiment 1) and 38 and 39 (Experiment 2). Presentation order enters only as a two-level random intercept (p. 8), which is constant within a person and so removes nothing from the within-person contrast. A fatigue or practice difference between the halves, which the ten-minute break (p. 7) need not remove, is therefore left in the music estimate in proportion to the sequence imbalance and in the residual in full.
- **Anchor.** `methods_recode`; the anchor mixed models of b.0.
- **Sample.** Unchanged.
- **Before.** Fixed part `absent`.
- **After.** Fixed part `absent + period_c`, with `period_c` = −0.5 in the first half and +0.5 in the second. Random effects, link, estimation and intervals as the anchor. Standard crossover analysis includes this term (Jones & Kenward 2014, *Design and Analysis of Cross-Over Trials*, 3rd ed.; Senn 2002, *Cross-over Trials in Clinical Research*, 2nd ed.).
- **Contrasts and intervals.** The oriented music coefficient; intervals as in the anchor. The period coefficient and its interval are reported in every cell.
- **Seeds, iterations.** None.
- **Gates.** G-MM. **Fallbacks.** None; a cell failing G-MM on all three optimisers is infeasible.
- **Descriptive output, no vote.** The music coefficient from the anchor model within each sequence group; and the 12 cells refitted with both the T1-01 slope and the period term, reported beside the cells because that fit combines two changes.
- **Standing.** `equally_defensible`. Crossover convention favours a period term, but with near-balanced sequences the unadjusted within-person contrast is close to the adjusted one and is not invalid.
- **Blinding.** `outcome_blind`. **Estimand relation.** `same_estimand`. **Role.** Core.
- **Cells and rule.** As T1-01. A `does_not_hold` cell makes its claim Fragile.
- **Shared assumptions.** Keeps the participant-intercept-only structure that T1-01 corrects, so its intervals are conditional on that structure. Assumes no differential carryover, which no check can identify (a.4).

### T1-03. Resample participants, not probes, for every path product (S3)

- **Claims.** C3 (12 simple products), C4 (6 mood-first serial products).
- **Threat.** The paper reports 5,000 bootstrap samples from PROCESS (pp. 12–14) and no adjustment for repeated measures. Each person supplies up to 60 probes, in which ratings, state reports and RT are person-dependent and X is paired within the person. Drawing rows independently sets the within-person covariance of the path estimates to zero and makes the intervals too narrow. C3 needs all 12 intervals to exclude zero and C4 all six.
- **Anchor.** `methods_recode`; the anchor path models of b.0 with the row bootstrap.
- **Sample.** Unchanged; outcome-specific rows for every equation.
- **Before.** Resampling unit: row.
- **After.** Resampling unit: participant, from the common participant draws. Point estimator, equations, coding, rows, 5,000 draws and the percentile convention are unchanged, so the estimate in each cell equals the anchor's.
- **Contrasts.** The oriented product in each cell with its participant-bootstrap 95% percentile interval, against the anchor's row-bootstrap interval.
- **Seeds, iterations.** Participant seeds 20260601 and 20260602; row seeds as in b.0; 5,000 draws; Monte Carlo rule.
- **Gates.** G-PATH on the full sample and per draw. **Fallbacks.** None.
- **Cross-check, no vote.** Leave-one-participant-out jackknife standard error of each product with a normal-approximation interval; it involves no resampling.
- **Descriptive output, no vote.** The six arousal-first serial products with participant-bootstrap intervals; rows and participants by condition in each outcome subset; and the music-to-rating slope on the outcome subset beside the same slope on all probes (kept from the cut memo A check 2).
- **Standing.** `correction`. A nonparametric bootstrap must resample the independent units; for repeated measures those are the participants (Davison & Hinkley 1997, *Bootstrap Methods and their Application*, section 3.8; Field & Welsh 2007, *J. R. Stat. Soc. B* 69:369–390; Ren et al. 2010, *J. Appl. Stat.* 37:1487–1498). The standing applies to the row procedure as reconstructed. The paper does not print its resampling unit; if reproduction showed that participants were already resampled, there would be no original choice to correct.
- **Blinding.** `outcome_blind`. **Estimand relation.** `same_estimand`. **Role.** Core.
- **Cells.** C3: `e{1,2}_{mood,arousal}_{mwtf,mwed,rt}` (12). C4: `e{1,2}_ser_ma_{mwtf,mwed,rt}` (6). Cell logic `all`.
- **Rule.** Directional, positive, `observed_benchmark` 0.5. With an unchanged estimate a cell `holds` when the participant interval excludes zero; otherwise it is `weakened_uncertain` up to 1.5 times the row-bootstrap width and `indeterminate` beyond it, which makes the claim Indeterminate.
- **Shared assumptions.** Keeps pooled single-level paths (T1-04), equally spaced ratings (T1-09), outcome-selected rows and concurrent measurement (a.4).

### T1-04. Within-person paths in the mediation models (S4)

- **Claims.** C3 (12 simple products), C4 (6 mood-first serial products).
- **Threat.** X varies only within a person. The pooled coefficient of a rating in the outcome equation mixes two associations: a person feeling better than usual and reporting less mind-wandering, and people who generally feel better reporting less mind-wandering. Only the first can carry the effect of a within-person manipulation, and the claimed mechanism is momentary (pp. 2–3, 15–16). The paper reports no centring (p. 12). The printed RT indirect effects (about −8 to −13 ms) are also as large as or larger than the total RT effect (about 8 ms).
- **Anchor.** `methods_recode`; the anchor path models with the row bootstrap.
- **Sample.** Unchanged.
- **Before.** Raw X and raw mediators in every equation.
- **After.** Within the analysed rows of each cell, X and each mediator are split into the participant's mean (`_B`) and the deviation from it (`_W`).
  - Simple: `M ~ X_W + X_B` gives a_W; `Y ~ X_W + X_B + M_W + M_B` gives b_W; IE_W = a_W × b_W.
  - Serial, mood first: `mood ~ X_W + X_B` gives a₁; `arousal ~ X_W + X_B + mood_W + mood_B` gives d (the `mood_W` coefficient); `Y ~ X_W + X_B + mood_W + mood_B + arousal_W + arousal_B` gives b₂ (the `arousal_W` coefficient).
  - Participant means come from the analysed rows, not all probes, because the outcome subsets break the 30/30 balance of X within a person and only means taken on the estimation rows make the `_W` coefficients purely within-person. X is split for the same reason.
  - Intervals: the participant bootstrap of T1-03. No period term (tested alone in T1-02). A term aliased with the intercept is dropped by pivoting and recorded.
- **Two changes, declared.** Relative to the anchor this check changes the bootstrap unit and the decomposition. It inherits T1-03's correction; its own change is the decomposition. Each cell is reported against both the anchor rerun and the T1-03 cell.
- **Contrasts.** Oriented IE_W with its participant-bootstrap interval. Each cell also stores `benchmark_difference_ci`: the percentile interval, over the same participant draws, of IE_W minus half the pooled product, so that "excludes δ" reflects the joint uncertainty of both estimates.
- **Seeds, iterations.** As T1-03.
- **Gates.** G-PATH. A participant with no within-person variation in a variable contributes zero deviations, is retained and is counted. **Fallbacks.** None.
- **Descriptive output, no vote.** The between-person product a_W × b_B in every cell.
- **Standing.** `equally_defensible`. The multilevel-mediation literature treats the pooled coefficient as conflated when X, M and Y all vary within person (Zhang, Zyphur & Preacher 2009, *Organ. Res. Methods* 12:695–719; Preacher, Zyphur & Zhang 2010, *Psychol. Methods* 15:209–233). The argument for `correction` is incomplete here: the claim does not name its level, the decomposed estimator rests on observed participant means taken from few rows in the smaller subsets, and for binary outcomes the split inside a pooled logistic model is an approximation to a within-person estimator.
- **Blinding.** `outcome_blind`. **Estimand relation.** `same_estimand`: the indirect effect of music through the rating on the same outcome scale, population and contrast; the estimator changes. **Role.** Core.
- **Cells.** As T1-03. Cell logic `all`.
- **Rule.** Directional, positive, `observed_benchmark` 0.5, with `benchmark_difference_ci`. A `does_not_hold` cell makes its claim Fragile. The width comparison is against the row-bootstrap anchor and so reflects both changes; it decides only between `weakened_uncertain` and `indeterminate`.
- **Shared assumptions.** As T1-03, except the pooling of levels.

### T1-05. Order of the path variables (S5)

- **Claims.** C4 (order of mood and alertness) and C3 (order of rating and outcome). Separate; never enters a label.
- **Threat.** The two serial orders are fitted to the same concurrent ratings and fit identically. "The effects of mood precede those of arousal" (p. 16) rests on one order giving an interval that excludes zero in six of six cells and the other in one of six, which is a difference in significance and not a tested difference. Within a probe, RT comes first, the state report second, alertness third and mood last (pp. 6–7), the reverse of the claimed chain.
- **Anchor.** `methods_recode`. Family (a) has an anchor counterpart, the same contrast under the row bootstrap, reported beside each cell. Families (b) and (c) have no counterpart in the original analysis.
- **Sample.** Family (a): the anchor path rows. Families (b) and (c): pairs of consecutive probes (k − 1, k) within the same block and period, ordered by trial; five pairs per block, up to 50 per participant; no pair spans a block boundary, because breaks between blocks were optional and untimed.
- **Family (a): paired order contrast.** For each outcome and experiment, oriented IE_MA minus oriented IE_AM, from the T1-03 specification, with a participant-bootstrap percentile interval over the common draws. Beside it: how many of the six arousal-first intervals exclude zero and with which sign, and the same contrast under the T1-04 specification.
- **Family (b): cross-lagged ratings.** Each rating is centred on the participant's mean over all probes and divided by the pooled within-person SD of that rating in the experiment. OLS: `arousal_k ~ arousal_{k−1} + mood_{k−1} + X + period` gives γ_MA (the `mood_{k−1}` coefficient); `mood_k ~ mood_{k−1} + arousal_{k−1} + X + period` gives γ_AM. Contrast Δ = γ_MA − γ_AM. Unstandardised coefficients are reported too. A within-person lagged model with about 50 pairs per person biases the autoregressive terms slightly downward in both equations alike; this is reported, not corrected.
- **Family (c): forward and reverse lags.** For each mediator M and outcome Y of the simple models, with M centred on the participant's all-probe mean:
  - Forward: Y at probe k on `M_{k−1}`, the state reported at k − 1 (four-level factor; for `rt` the RT at k − 1), X and period. Logistic for `mwtf` and `mwed` on pairs whose probe k reports one of the two states; OLS for `rt`.
  - Reverse: M at probe k on Y at k − 1, `M_{k−1}`, X and period, by OLS, on pairs whose probe k − 1 is in the outcome's rows.
  - Forward coefficients are oriented like the b path. The two directions sit on different scales and are compared by sign and interval only.
- **Intervals.** Participant-bootstrap 95% percentile intervals from the common draws for every quantity.
- **Seeds, iterations.** As T1-03.
- **Gates.** G-PATH for every fit and draw. **Fallbacks.** None.
- **Standing.** `equally_defensible`. A direct contrast is the stronger basis for a statement about order than a difference in significance (Gelman & Stern 2006, *Am. Stat.* 60:328–331), but the lagged families carry a contestable assumption of their own: a lag of about 50 s would attenuate any fast process.
- **Blinding.** `outcome_blind`. **Estimand relation.** `diagnostic`. **Role.** Separate.
- **Cells.** C4 leg: `e{1,2}_order_{mwtf,mwed,rt}` (6) and `e{1,2}_crosslag` (2). C3 leg: `e{1,2}_lag_{mood,arousal}_{mwtf,mwed,rt}` (12). Cell logic `all`.
- **Rule: `judgement`**, with this locked text.
  - *Order cell:* `holds` if the interval of the oriented contrast lies wholly above zero; `does_not_hold` if wholly below; otherwise `indeterminate`.
  - *Cross-lag cell:* `holds` if the intervals of γ_MA and of Δ both lie wholly above zero; `does_not_hold` if the interval of Δ lies wholly below zero; otherwise `indeterminate`.
  - *Lag cell:* `holds` if the forward interval lies wholly on the claimed side of zero; `does_not_hold` if it lies wholly on the other side; otherwise `indeterminate`. State beside the label whether the reverse interval excludes zero.
  - *Reading.* `holds` means the stated order is not contradicted at this lag. `indeterminate` means the data do not order the variables, so the order rests on a difference in significance. No label here establishes causation or absence.
  - *Why not executable.* The lagged families have no counterpart in the original specification, so the executable directional rule has no rerun anchor or benchmark, and one leg cannot carry two rule types.

### T1-06. RT tail, trial type and scale (S6)

- **Claim.** C2, RT part. Separate.
- **Threat.** The RT effect is about 8 ms with p = .047 and .030 (p. 10). Go trials have no timeout (p. 6), recorded times reach 244 and 265 s with skew of 70 and 123 (schema), and the 5,000 ms ceiling is taken from the revolution time of a different, analogue clock (p. 10). A difference in arithmetic means of this size can sit in a few long lapses. The paper's own reference for the false-start convention (ref. 89: Basner & Dinges 2011, *Sleep* 34:581–591) recommends response speed, 1/RT, as a primary outcome for this task. The paper does not say whether timed responses on no-go trials entered the RT models.
- **Anchor.** `methods_recode`; the anchor RT model of b.0. The same anchor estimate and interval serve all six cells of an experiment.
- **Estimator.** The anchor mixed model throughout; one change per cell.

| Cell | Change from the anchor RT sample or scale |
|---|---|
| `cap5000` | Go responses above 5,000 ms are kept and set to 5,000 instead of deleted |
| `cut3000` | Upper cutoff 3,000 ms |
| `cut2000` | Upper cutoff 2,000 ms |
| `log` | Outcome log(RT in ms) |
| `speed` | Outcome 1000/RT (responses per second) |
| `allresp` | Timed responses on no-go trials within 100–5,000 ms are added to the go trials |

- **Common scale.** The `log` and `speed` estimates and both interval limits are converted to milliseconds by exact monotone transforms, so that every cell can be read against the same anchor. With θ the oriented model coefficient: for `log`, G₀ × (1 − exp(−θ)), where G₀ is the geometric mean RT of music-absent trials in the anchor sample; for `speed`, H₀ − 1000/(1000/H₀ + θ), where H₀ is the harmonic mean RT of the same trials. G₀ and H₀ are treated as constants. Both give the shortening, in ms, of a response at the typical music-absent RT.
- **Seeds, iterations.** None.
- **Gates.** G-MM; every participant keeps at least one retained go trial in each period, otherwise the cell is infeasible (`insufficient_data`). **Fallbacks.** None.
- **Descriptive output, no vote.** Recorded times tabulated as blank, below 100 ms, 100 to under 200 ms, 200 to 5,000 ms and above 5,000 ms, by experiment, condition, trial type and probe status, set against the printed 1,084; the number of participants contributing times above 5,000 ms and the largest single share; and the share of go responses at or above 500 ms by condition. The tabulation shows no-go trials with a recorded time by condition, which is the reconstructed false-alarm count (X-04), and near-floor presses by condition (X-05).
- **Standing.** `equally_defensible`. The arithmetic mean within 100–5,000 ms is a legitimate summary if multi-second pauses count as performance; capping, tighter ceilings, log RT and response speed are each defensible summaries of "faster".
- **Blinding.** `outcome_blind`. **Estimand relation.** `changed_estimand` (sample or scale differs in every cell). **Role.** Separate.
- **Cells.** `e{1,2}_rt_{cap5000,cut3000,cut2000,log,speed,allresp}` (12). Cell logic `all`.
- **Rule.** Directional, positive, `observed_benchmark` 0.5, on the millisecond scale. Labels are descriptive and are never called a contradiction of the arithmetic-mean estimand.
- **Reading.** If the transformed and trimmed cells hold, music shortens typical responses. If they fall below half the anchor while `cap5000` and the anchor hold, the mean difference sits in the long tail. Response speed gives extra weight to very fast responses, so the `speed` cell is read with the near-floor tabulation.
- **Shared assumptions.** Keeps the anchor's participant-intercept-only structure (T1-01) and omits period (T1-02); its intervals are conditional on both.

### T1-07. Where on the alertness scale the extra ED sits (S7)

- **Claim.** C2, the "low-arousal" qualifier (with SC4 as context). Separate.
- **Threat.** Pages 1 and 15 tie the *increase* in ED to low alertness. The results supply a total ED shift (p. 10) and a pooled contrast of alertness between ED and TF probes (pp. 12–13). The contrast could be large even if every additional ED report came at high alertness.
- **Anchor.** `methods_recode`; the anchor ED model and alertness-by-state model are rerun and reported beside the cells. They are on a different scale and do not enter the rule.
- **Sample.** Every probe; 30 per participant and condition.
- **Before.** Outcome "ED versus all other states", and separately mean alertness by state pooled over conditions.
- **After.** Joint outcome: at every probe, 1 if the state is ED and alertness ≤ k, else 0, for k = 1, …, 5. For each participant, the proportion over the 30 probes of each condition and the music-minus-absent difference; the estimate is the mean difference across participants. k = 5 is total ED and serves as the matched control for the change of scale and estimator. Disjoint contributions by rating level are reported and must sum to the k = 5 total. Never divided by the number of ED reports. No time, order or other term.
- **Interval.** SD of the participant differences over √N, t with N − 1 df, two-sided Bonferroni limits at level 1 − .05/10 across five cutpoints and two experiments.
- **Seeds, iterations.** None. **Gates.** The structural probe gates of b.0; a contrast with zero sample variance is infeasible (`insufficient_data`). **Fallbacks.** None.
- **Standing.** `equally_defensible`. The published contrasts answer the components of C2 as registered; the joint frequency addresses the stronger wording without assuming an optimal arousal level.
- **Blinding.** `outcome_blind`. **Estimand relation.** `diagnostic`. **Role.** Separate.
- **Cells.** `e{1,2}_ed_le{1,2,3,4}` (8). Cell logic `all`.
- **Rule: `judgement`**, with this locked text.
  - *Cell:* `holds` if the Bonferroni lower limit is above zero; `does_not_hold` if the upper limit is below zero while the k = 5 total in that experiment has a lower limit above zero; otherwise `indeterminate`.
  - *Reading.* The wording is supported independently of the cutpoint only if all eight cells hold. Only k = 1 is labelled "not alert at all" (p. 6). An increase at k = 5 alone does not establish the wording. No cutpoint is selected after the fact; mixed results limit the statement to the cutpoints that hold.
  - *Why not executable.* The outcome is a joint frequency on the probability scale with simultaneous limits and has no counterpart in the original specification, so no rerun anchor or benchmark exists.
- **Limit.** Even a clear increase cannot say why those participants were distracted, or isolate the people whom music moved into ED.

### T1-08. First-period between-participant contrast (S8)

- **Claims.** C1, C2, C3 main effects; 12 cells. Separate.
- **Threat.** The within-person contrast is unbiased only without differential carryover or a period-specific reaction such as withdrawal when habitual listeners lose their music in the second half, or demand created by experiencing both conditions. The first period alone is a between-participant comparison free of all three.
- **Anchor.** `methods_recode`; the anchor rerun for each cell is reported beside it. The comparison used in the rule is the crossover estimate on the participant scale (below).
- **Sample.** First-period rows only: 51 music and 55 absent participants in Experiment 1; 38 and 39 in Experiment 2.
- **Before.** Within-person contrast over both periods.
- **After.** For each participant, the first-period proportion of MW, TF and ED over 30 probes, the mean go RT in the anchor RT sample, and the mean mood and alertness. Music-first group against absent-first group by Welch's two-sample t, oriented to the claimed direction, 95% interval. Beside it, the crossover estimate on the same scale: the mean within-person difference of the two period summaries with a paired-t interval.
- **Seeds, iterations.** None. **Gates.** Structural gates of b.0; both groups non-empty with non-zero variance. **Fallbacks.** None.
- **Standing.** `equally_defensible`. A first-period analysis is not a replacement for a randomised crossover: it discards half the data and pays between-person variance (Senn 2002). Inspecting it is standard practice for reading a crossover.
- **Blinding.** `outcome_blind`. **Estimand relation.** `diagnostic` (a between-participant, first-period contrast). **Role.** Separate.
- **Cells.** C1 leg: `e{1,2}_p1_{mw,tf}`. C2 leg: `e{1,2}_p1_{rt,ed}`. C3 leg: `e{1,2}_p1_{mood,arousal}`. Cell logic `all`.
- **Rule: `judgement`**, with this locked text.
  - *Cell:* `holds` if the Welch interval lies wholly on the claimed side of zero; `does_not_hold` if wholly on the other side; otherwise `indeterminate`. State beside the label whether the first-period estimate has the same sign as the crossover participant-scale estimate and whether its interval contains that estimate.
  - *Reading.* Low power is expected and stated in advance: an interval that includes zero is no evidence for or against the claim. A reversed sign, or an interval that excludes the crossover estimate, flags a possible carryover, withdrawal or demand contribution and nothing more.
  - *Why not executable.* The alternative is on the participant scale (a probability difference for the binary cells) while the rerun anchor is a conditional log-odds or trial-level coefficient, so the executable rule's benchmark and width comparison are undefined.

### T1-09. Rating categories instead of equally spaced scores in the simple paths (X-06)

- **Claim.** C3, the 12 simple products.
- **Threat.** Every path model enters the 1–5 mood and alertness ratings as numbers with equal steps and one linear slope. A shift in the mean rating can come from movement between low and middle categories while the top category empties, and the product a × b then depends on the scoring. For alertness the paper's own account makes the relation to performance non-linear, an inverted U (p. 2). The schema shows that all five levels of both ratings are used (endpoint shares of 5% to 14%), so the categories can be modelled.
- **Anchor.** `methods_recode`; the anchor path models with the row bootstrap.
- **Sample.** Unchanged.
- **Before.** `M ~ X` and `Y ~ X + M`, M numeric; IE = a × b.
- **After.** The mediator enters as its observed categories. For each rating level k, a_k is the music effect on the probability of that level (OLS of the level indicator on X). The outcome equation is `Y ~ X + factor(M)`, giving b_k for each level against a reference. IE_cat = Σ_k a_k × b_k. Because the a_k sum to zero, the result does not depend on the reference level, and it equals a × b exactly whenever the b_k are linear in k. This is the total indirect effect through the level indicators treated as parallel mediators.
  - *Sparse levels.* Before fitting, within the analysed rows of a cell, a level with fewer than 50 rows, or for binary outcomes fewer than 10 rows in either outcome class, is merged with the adjacent level towards the middle of the scale, repeated until none is sparse. Merges depend on counts only and are recorded.
  - *Intervals.* The participant bootstrap of T1-03; levels and merges are fixed from the full sample.
- **Two changes, declared.** As in T1-04, the check inherits T1-03's bootstrap unit; its own change is the coding of the mediator. Each cell is reported against the anchor rerun and the T1-03 cell.
- **Contrasts.** Oriented IE_cat with its participant-bootstrap interval, and `benchmark_difference_ci`: the percentile interval of IE_cat minus half the linear product over the same draws.
- **Seeds, iterations.** As T1-03. **Gates.** G-PATH. **Fallbacks.** None.
- **Descriptive output, no vote.** Rating frequencies by condition, and the level coefficients b_k, in every cell.
- **Standing.** `equally_defensible`. Treating a five-point rating as interval-scaled is common and defensible; coding its categories is equally so and assumes less. The candidate came from a paper-only reviewer and has no independent support from a memo.
- **Blinding.** `outcome_blind` (X-06 is audited outcome-blind). **Estimand relation.** `same_estimand`: the indirect effect of music through the rating on the same outcome scale, with an exact mapping to a × b under the anchor's own linearity assumption. **Role.** Core.
- **Cells.** `e{1,2}_{mood,arousal}_{mwtf,mwed,rt}` (12). Cell logic `all`.
- **Rule.** Directional, positive, `observed_benchmark` 0.5, with `benchmark_difference_ci`. A `does_not_hold` cell makes C3 Fragile.
- **Shared assumptions.** Keeps pooled levels (T1-04). The serial products of C4 keep linear scoring (a.4).

## (c) How labels aggregate

A leg takes the weakest cell label its cell logic needs; every leg here uses `all`. Only core legs count towards a claim. First match applies: no feasible core leg → Untested; a correction `does_not_hold` → Not supported; an equally defensible leg `does_not_hold` → Fragile; a correction `indeterminate`, or every core leg `indeterminate` → Indeterminate; any core leg other than `holds`, or any unresolved threat → Qualified; otherwise Robust.

| Claim | Core legs (standing) | Separate legs | Unresolved threats | Best available label |
|---|---|---|---|---|
| C1 | T1-01 (correction), T1-02 (equally defensible) | T1-08 | 2 | Qualified |
| C2 | T1-01 (correction), T1-02 (equally defensible) | T1-06, T1-07, T1-08 | 4 | Qualified |
| C3 | T1-01, T1-03 (corrections); T1-02, T1-04, T1-09 (equally defensible) | T1-05, T1-08 | 4 | Qualified |
| C4 | T1-03 (correction), T1-04 (equally defensible) | T1-05 | 4 | Qualified |

- Experiments are never pooled and one cell never rescues another.
- The three equally defensible legs on C3 challenge different assumptions (period, level of the paths, scoring of the ratings), so each may drive the label.
- Separate legs are reported with their estimates and scope and never change a label.
- The margin is descriptive in every leg. The scope sentence says so.

## (d) Contested choices

| ID | Original choice | Alternative | Claims | Provisional position | What would change it |
|---|---|---|---|---|---|
| B1 | Participant and order random intercepts only for a within-person treatment | By-participant random slope for music (T1-01) | C1, C2, C3 | Inferior | Evidence from reproduction that the stated structure is not what was fitted, for example printed df or standard errors that a participant-intercept-only model cannot produce; the position would then be withheld as not attributable |
| B2 | Presentation order as a two-level random intercept and no period term | Fixed period term (T1-02); first-period contrast (T1-08) | C1, C2, C3 | Equally defensible | A design fact that makes period matter by construction, such as materially unequal sequences or unequal period content, would move it to Inferior |
| B3 | Bootstrap that resamples probes | Bootstrap that resamples participants (T1-03) | C3, C4 | Error | Evidence that the original resampling already drew participants or otherwise preserved the pairing; there would then be no choice to fault |
| B4 | Single-level paths that pool within- and between-person association | Paths split into within- and between-person parts (T1-04) | C3, C4 | Equally defensible | A showing that the claim is stated at the within-person level in terms that exclude the pooled reading, together with an agreed estimator for binary outcomes on outcome-selected rows, would move it to Inferior |
| B5 | Order of mood and alertness read from which of two equivalent concurrent models gives an interval excluding zero | Direct contrast of the two serial products; lagged models (T1-05) | C4, C3 | Inferior | A measured temporal order of the two ratings in the design; none exists, since both are rated at the same probe with alertness first |
| B6 | RT summarised as the arithmetic mean of go responses within 100–5,000 ms | Capping, tighter ceilings, log RT, response speed, all timed responses (T1-06) | C2 | Equally defensible | Documentation that responses above 5,000 ms are recording artefacts would favour the original; documentation that they are genuine lapses on an untimed clock would favour capping |
| B7 | Ratings entered in the path models as equally spaced scores | Rating categories (T1-09) | C3 | Equally defensible | Psychometric evidence that the item steps are equal would favour the original; a design commitment to a non-monotone arousal effect would favour the categories |

Positions rest on method and design and do not move because an estimate moved.

## (e) Considered, not run

### External candidates

| ID | Blinding | Answer |
|---|---|---|
| X-01 | outcome-blind | **A limit the data cannot test.** The probe wording (p. 6) cannot separate hearing the music from distraction by the surroundings, or performance monitoring from task-focus, and no released item distinguishes them. Memo A's scan raised the same point for ED. Carried as an unresolved threat on C2 and as scope wording for C1: the effects are changes in endorsement of the named categories. |
| X-02 | outcome-blind | **Already covered by the memos.** The resampling unit is T1-03, the mixing of within- and between-person association is T1-04, and selection of rows by the outcome is memo A's check 2, cut by the shortlist and carried as an unresolved threat on C3 and C4. The outcome coding and rows are fixed prospectively in b.0. T1-03 reports rows and participants by condition for every outcome subset. A redefinition of the outcome over all probes would change the estimand and is not adopted. |
| X-03 | outcome-blind | **Already covered by the memos.** T1-06 contains the long-lapse, ceiling, scale and trial-type cells and the exclusion tabulation (memo A check 1, memo C check 5). Which RT is paired with a probe is fixed in b.0. |
| X-04 | outcome-blind | **Cut.** The Experiment 2 false-alarm means and SDs belong to a secondary claim (SC1), are not targets, and their mismatch with a binary outcome would not change belief in any focal claim, so the check fails the flip test. The release stores no response or withhold event; T1-06's tabulation shows no-go trials with a recorded time by condition, without a verdict. |
| X-05 | outcome-blind | **Cut as a check.** The lower cutoff is a real discretionary choice and recorded times below 100 ms exist (167 and 64), but the candidate names no alternative floor, nothing in the paper or schema fixes one, and the shortlist cut a 150 ms floor for that reason. Display onset and key timestamps are not released, so the timing-lag argument cannot be examined. T1-06's tabulation reports responses from 100 to under 200 ms by condition, which shows any differential rate of near-floor presses. |
| X-06 | outcome-blind | **Adopted as T1-09**, `equally_defensible`, core on C3. The schema shows all five rating levels in use, the paper's own account makes the arousal relation non-linear (p. 2), and the candidate yields one defined product that reduces exactly to the anchor's under linearity. It passes both screens: a product that vanished once the equal-step assumption was relaxed would change a sceptic's reading of C3, and the scoring is an untested assumption of the original paths. |

Three further candidates were routed to post-lock review and are not in this packet. The external review is partial, so a topic it did not raise is not thereby clean.

### Proposals from the memos (shortlist section 5)

- **Memo A check 2, all-probe mediator equations.** The hybrid product takes one path from all probes and the other from an outcome-selected subset, so it is an indirect effect for no population. Threat carried as unresolved; a table of subset against all-probe music-to-rating slopes is kept in T1-03.
- **Memo C check 2, differential-carryover pre-test.** A low-powered between-participant test whose non-significance would be read as absence without a margin; carryover is aliased with treatment × period in two periods (Freeman 1989, *Stat. Med.* 8:1421–1432).
- **Memo C check 1, fixed sequence term.** Constant within a person and absorbed by the participant intercept.
- **Memo C check 1, marginal risk-difference scale for binary cells.** Changes the comparison scale on both sides and adds a simulation layer for a directional claim printed as conditional coefficients.
- **Memo C check 4, lag-2 serial products and cross-block lags.** A product of three lagged slopes over about 100 s is expected near zero under either account; cross-block lags span breaks of unknown length.
- **Memo C check 5, 150 ms floor and maximal-model companion fits.** No evidence singles out 150 ms; the companion fits combine two changes.
- **Ordinal models for the main effects of the ratings, a multinomial state model, response-quality screens.** With |t| of at least 6.2 and endpoint shares of 5% to 15% a flip is implausible; any response-quality screen conditions on post-treatment answers.
- **Equivalence or Bayes-factor tests for the arousal-first serial nulls, Experiment 1 false alarms, Experiment 2 mind-blanking and the training interaction.** No informed smallest effect or defended prior exists on these scales, so these absence statements stay untested.
- **Experiment × music test for false alarms (SC1).** Bears on a secondary claim; the cohorts differ in eligibility, so a pooled interaction would not identify moderation by noise.
- **Time-on-task covariate as a check.** The covariate is balanced across conditions by design, so it cannot move the contrast materially; the variant is reported under reproduction.

## (f) Dissent

1. **Standing of T1-01.** Memos B and C: `correction`. Memo A: `equally_defensible`, because the paper does not document the full covariance specification. Resolved as `correction`, scoped to the structure the paper states; B1 says what reproduction evidence would withdraw the position.
2. **Scale of T1-01's binary cells.** Memo B: conditional log-odds. Memo C: marginal risk differences, because of non-collapsibility. Resolved for conditional log-odds, with the scale shift recorded as inseparable from the declared change.
3. **T1-01 when the slope model fails its gate.** Memo B: uncorrelated slopes, then infeasible. Memo C: promote a participant-period paired regression. Resolved for memo B; the paired regression changes the scale of the binary cells. A singular fit is a result, not a gate failure.
4. **Standing of T1-02.** Memo B: `equally_defensible`. Memo C: `correction`, as part of a bundle. Resolved as `equally_defensible`.
5. **Whether the row bootstrap was the original procedure (T1-03).** All three give `correction`; memo A scopes it to the reconstruction because the unit is not printed. Resolved with memo A's scope.
6. **Standing and relation of T1-04.** Memo C: `correction`, core. Memo B: `correction` proposed, with `equally_defensible` or `changed_estimand` as alternatives. Memo A: an untested limit. Resolved as `equally_defensible`, `same_estimand`, core.
7. **Logic of C4.** Memo C puts a positive order contrast in the core C4 leg. Memos A and B keep the core leg to the six mood-first products. Resolved for memos A and B: the registered logic is the significance pattern, and the order contrast is diagnostic (T1-05).
8. **Orientation of path products.** Memo A: by the claimed direction. Memo B: so that the anchor rerun is positive. Resolved for the claimed direction, fixed before any result.
9. **Margin when the rerun anchor is not in the claimed direction.** Memo A: margin zero, flagged. Resolved by the executable rule: no benchmark exists and the cell is `indeterminate`. This matters for Experiment 1 alertness → RT, whose printed estimate has the opposite sign to its own printed interval (p. 13).
10. **Invalid bootstrap draws.** Memo A: all 5,000 valid, no redraws. Memos B and C: up to 1% dropped and counted. Resolved for 1%, never redrawn.
11. **Time-on-task in the anchor.** Memo A includes it, following pp. 3 and 8. Memos B and C omit it, following the per-model descriptions and the printed df. Resolved for omission; reproduction reports the variant.
12. **Bootstrap stratified by sequence.** Memo C stratifies; memos A and B do not. Resolved unstratified: the path models contain no sequence or period term.
13. **A ninth check from an external candidate.** X-06 has no memo behind it and takes the portfolio past eight. Adopted because the shortlist itself lists linear scoring as a high-consequence uncovered item for want of a single defensible product, which X-06 supplies. It could have been kept separate; it is core because it is outcome-blind, same-estimand and addresses an assumption no other check touches.
14. **A floor cell for RT (X-05, memo C).** Cut twice for want of a defensible threshold. The reviewer rates it major; the tabulation in T1-06 is the only response.
