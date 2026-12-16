# Tier 1 plan: wald-2024-ps

Wald, Abraham, Pike & Galinsky (2024), *Psychological Science*, 35(11), 1287–1307. Built from `protocol/shortlist.md` (fixed), the three memos, `protocol/external_candidates.md`, the screened code and the schema. No study data were opened and nothing was run on them. Page numbers are PDF pages of `intake/paper.pdf` (journal page = PDF page + 1286). R1 and R2 are line numbers in `dossier/code_static/study1_code.Rmd` and `study2_code.Rmd`.

## Decisions to review

1. **Nine checks: four core, five separate.** The shortlist's K1–K9 become T1-01 to T1-09. Core: T1-01 and T1-02 (C1), T1-06 (C2), T1-07 (C3).
2. **The free-response check (T1-05) is separate, not core.** The shortlist locked a gate: core only if the free response precedes the manipulation. It follows it. The paper places it last ("Finally, participants reported demographic information … responded to a free-response question", p. 13), and the Qualtrics export lists `free_response` after the demographic fields. A filter on a post-treatment response is a changed estimand under rubric 1, section 2.
3. **C3 is not split.** The factorial mediation (T1-08) stays separate. A split would create a sub-claim for the abstract's gap-closing reading whose only aligned test changes the contrast, so it could have no core leg and would read Untested. That adds nothing to T1-08's separately reported result.
4. **Every claim is capped at Qualified.** Each has a component no released file can test (section a). The reachable labels are in section (c). For C2 the only reachable label is Qualified; T1-06 changes its scope sentence, not its label.
5. **Three external candidates are adopted as reported cells only** (X-03 in T1-04, X-05 in T1-07, X-08 in T1-01). None gets a core role. The other seven are answered in section (e).
6. **T1-03 cell (iv) is a reconstruction.** The prior reanalysis's failing specification is rebuilt from the one-paragraph summary in `intake/prior_knowledge.md`; its code was not consulted.
7. **No leg targets a secondary claim.** The cells that bear on SC1, SC4, SC6 and SC7 are decompositions or absence statements with no executable rule that expresses the secondary claim. They are reported under the focal claim's check.
8. **T1-07's label rests on the normal-theory interval alone.** The shortlist's provisional position (D7) was the weaker of the normal-theory and percentile intervals. Correction standing is argued only for testing the contrast; the interval type is a separate, equally defensible choice (B11). The percentile interval is therefore a reported cell.
9. **T1-02 requires the same eleven cells as T1-01.** C1's logic names the year 1–9 derivative differences, so both C1 core checks test them. Year 9 is the anchor's last significant year, so any wider interval is expected to weaken that cell; C1 is capped at Qualified in any case.
10. **A bootstrap limit that stays within Monte Carlo error of zero is labelled and flagged, not dropped.** In T1-07 the distance-from-zero gate only triggers the 50,000-draw fallback. At 50,000 draws the cell stays eligible and carries a boundary flag.
11. **The restore runs with the `renv` cache off.** `env/restore.sh` itself is outside this packet's write set; the plan locks the invocation.

## (a) Claims, logic, availability and coverage

All three focal claims have `availability: open`. The paper states no data exemption, both studies carry the Open Data badge (p. 17), and the released files cover every focal target (`dossier/schema_summary.md`, "Results with source coverage limits").

| Claim | Plain statement | Logic used for labels | Availability |
|---|---|---|---|
| C1 | Among sitting officeholders, women early in their careers were less likely than men to run for senator or governor, and experience closed the gap (pp. 1, 8, 9, 15) | Holds if, in the cloglog model, the Female coefficient is negative, the Female × Experience coefficient is positive, and the women-minus-men derivative difference is positive in each of years 1–9. All parts are required | open |
| C2 | In the vignette experiment, low experience reduced women's but not men's willingness to run, and there was no gap at high experience (pp. 1, 14) | Holds if the experience × gender interaction on the 1–5 likelihood rating is in the predicted direction. The pooled contrast (low-experience women against the other three cells) cannot carry the claim alone, because two main effects produce it without any interaction | open |
| C3 | Experience closes the gap by raising women's self-expectations more than their beliefs about colleagues' expectations (pp. 1, 15) | Holds if the contrast-code indirect effect through self-expectations is negative and the difference, others minus self, is positive. This logic covers the contrast-code reading in the Results. The abstract's moderated reading is reported by T1-08 and does not enter the label | open |

**Coverage by level.**

| Level | C1 | C2 | C3 |
|---|---|---|---|
| 1. Data processing | T1-04 (imputed start of service, experience clock); leverage cells in T1-02; tail-support cell in T1-03 | T1-05 (free-response screen); 430 → 413 flow reconciliation as an anchor gate | T1-05; scale-construction cells in T1-07 |
| 2. Analytical good practice | T1-01 (office-specific curves), T1-02 (dependence), spline cell in T1-03 | T1-06 (two measures, one claim) | T1-07 (difference between indirect effects, interval type) |
| 3. Test and theory | Probability-scale cells in T1-03 | T1-09 (order); test logic handled in the C2 label rule | T1-08 (factorial mediation), T1-09 (order) |

**What no check can test.** These enter `unresolved_threats` and rule out Robust.

- *C1, name linkage.* Runs and exit from the risk set rest on exact name-and-state matches (R1 636–639, 696–699, 729–735) with no identity key. A missed link for a woman who changed surname adds years of apparent non-entry. An audit needs case-by-case judgement the release cannot support.
- *C1, nomination and survival.* The outcome is a general-election candidacy. There are no primary records, so entry cannot be separated from nomination, and differential survival in the risk pool cannot be tested (the authors note this, p. 16).
- *C1, service dates and earlier candidacies.* Exact appointment dates and candidacies before 1920 are not released (`CandidateData.csv` starts in 1920; the prior-run lookup at R1 729–735 searches only those records). T1-04 bounds the timing rule; it cannot correct it.
- *C1, closure.* "No gap at higher experience" and "not different after year 9" are absence statements. No informed smallest effect of interest or defended prior exists on the cloglog or probability scale, so they are not tested.
- *C2 and C3, upstream exclusions and repeat participation.* The 430-row export has no recruitment or payment log, IP addresses and coordinates are redacted, and platform IDs are empty. Exclusions before export and repeat respondents cannot be checked.
- *C2, parity at high experience.* An absence statement with no informed margin. With about 202 high-experience participants, an equivalence test could not succeed at d = 0.20 in any case.
- *C3, mediator–outcome identification.* Expectations were measured, not manipulated. No design feature rules out a common cause of expectations and choice.
- *C3, the colleague pathway.* "Others' expectations was not a significant mediator" is an absence statement with no informed margin.

Two construct limits are carried into the scope of every Study 2 verdict and are not tests: the manipulation is stated tenure in a vignette, and the outcome is a hypothetical intention (the authors note this, p. 16).

**Restricted or exempted data.** None of the focal claims rests on restricted data. Unreleased components are the redacted IP and coordinate fields in both Study 2 files, the empty contact and platform-linkage fields, the recruitment log, any itemised list of free-text exclusions, and the historical record snapshots and coding decisions behind the Study 1 source tables. Birth year (women only), poll gaps and race outside the House affect secondary analyses (SC1–SC4), not a focal target.

## (b) Checks

### Common settings

- **Runtime.** R 4.5.3 with the pinned library (`env/ENVIRONMENT.md`, `env/packages.json`). Both notebooks are R, so anchors are native reruns. The one translated piece is the Figure 3 route (Stata `cloglog … cluster(id)` and `margins … atmeans`), used in T1-03; its mapping is given there. No package is added, so there is nothing for Sol to pin. Restore from the study root with `RENV_CONFIG_CACHE_ENABLED=FALSE bash env/restore.sh`, the setting under which `env/ENVIRONMENT.md` records the verified cold restore of all 271 locked namespaces. With the host cache enabled, `renv` can load-test `clubSandwich` before `zoo` is installed and the restore stops.
- **Anchor.** Every check refits the original specification in the same script on the same data. Comparisons are with that rerun, never with printed values.
- **Study 1 anchor (Model 1, R1 1126–1134).** `miceadds::glm.cluster(WasCandidateEither ~ Gender*TotalYearsServiceNoEBLD_sq + Gender*TotalYearsServiceNoEBLD + isLtGov + isAG + isSecState + WasHouse + WasLtGov + WasAG + WasSecState + SenEvent + TotalIncumbents + NumberOpportunities + Year + as.factor(State), cluster = "Name", family = binomial(link = "cloglog"))` on `gender_study1_cleaned_data.csv`, 25,646 rows, 6,439 `Name` clusters. House is the reference office, the first sorted state is omitted, experience is uncentred, IRLS defaults (25 iterations, tolerance 1e−8), no weights. Write f, g, h for the coefficients on Female, Female × Experience and Female × Experience². The covariance type and small-sample factors that `glm.cluster` applies are read from the pinned source and recorded before the run.
- **Study 1 anchor notes.** Take coefficients by name; record whether positions 65 and 66 (R1 1658–1659) are the two interaction terms. Derivative differences g + 2e·h use the full covariance and t with n − 1 degrees of freedom, as at R1 1694–1720, without rounding t first. Also report the year-one gap −(f + g + h).
- **Study 2 anchor (R2 38–70).** Read the raw file with first-record names and skip three records. Keep `Finished == 1`, `Status == 0`, non-missing `age` and `male != 2`. Require 413 response IDs identical to the cleaned file, and the flow 430 = 12 unassigned + 4 assigned with both comprehension attempts failed + 1 other-gender + 413. A failed reconciliation is reported and stops the Study 2 checks as `pending` until resolved.
- **Study 2 models.** Rating: `afex::aov_car(run_likelihood ~ condition * male + Error(ResponseId), type = "III")`, sum contrasts, with the interaction contrast L = (high − low among women) − (high − low among men), pooled error, t(N − 4); verify t² against the ANOVA F. Choice: `glm(factor(choice) ~ condition * male, family = "binomial")`, treatment contrasts with high experience and men as reference levels, so its two lower-order coefficients are simple effects. Focal contrast: Welch t on `condition_dummy` (`stats::t.test(var.equal = FALSE)`, the computation inside the notebook's `wrap.t.ind`). Mediation (R2 477–498): `lavaan::sem` with `choice ~ b1*self_comp + b2*other_comp_5 + c*condition_dummy`, `self_comp ~ a1*condition_dummy`, `other_comp_5 ~ a2*condition_dummy`, `self_comp ~~ other_comp_5`, numeric 0/1 choice (a linear probability outcome under normal ML), `se = "bootstrap"`, 5,000 draws, `boot.ci.type = "norm"`.
- **Orientation.** Every cell is stored so that the claimed direction is positive (for example −f, and −indirect through self).
- **Rule.** The directional rule of `rubrics/verdict_calibration.md`. δ is half the rerun anchor estimate, a descriptive benchmark that supports only "below half the estimate in this sample". w₀ is the rerun anchor's 95% interval width. Loss of significance alone is never `does_not_hold`.
- **Seeds and iterations.** `set.seed(89126)` immediately before each bootstrap call, Mersenne-Twister, Inversion, Rejection, serial execution, 5,000 draws. The original sets no seed.
- **Gates.** A completed fit that fails a gate makes its cell `infeasible` with a cause, unless a locked fallback names that gate. An interruption is `pending` and the same specification is rerun. Expected durations below are for scheduling only.
- **Blinding.** All checks are `outcome_blind` except T1-03.

---

### T1-01. Office-specific experience curves (K1)

- **Claim.** C1. Reported cells bear on SC4 and SC7.
- **Origin.** Memos A and C (duplicate proposals); X-08 for one reported cell.
- **Threat.** Women hold a different mix of offices (secretary of state is 24% of women's opportunities and 7% of men's, Table 1), and Model 1 lets offices differ only in level. A steep early rise in an office women hold more often would appear as a gender difference in the experience slope. Footnote 7's office test omits experience (R1 1379–1384), and Table S4 changes the office restriction and the race control together.
- **Assumption.** One experience curve is shared by all four offices.
- **Sample.** The 25,646 anchor rows.
- **Before.** Model 1 as above.
- **After.** Model 1 plus six nuisance terms: `(isLtGov + isAG + isSecState):(TotalYearsServiceNoEBLD + TotalYearsServiceNoEBLD_sq)`. Everything else is unchanged, including `Name` clustering. The added terms cancel in each within-office female-minus-male contrast, so f, g and h keep their meaning.
- **Label cells (all required).** `female_gap` (−f), `fxe` (g), and `deriv_y01` to `deriv_y09` (g + 2e·h for e = 1–9). Intervals as in the anchor: normal Wald for −f and g, t(n − 1) for the derivative differences.
- **Reported cells.** `cum_year`: the same model plus `Year_c:(E + E²)`, with `Year_c = Year − mean(Year)` (memo C). `gender_x_year`: Model 1 plus `Gender:Year_c` alone, with `Year` centred (X-08). `house_no_race` and `house_with_race`: the Table S4 specification on `isHouse == 1` without and with `isMinority` (R1 1315–1327), which separates the two changes confounded in Table S4. Year-one gap, derivative differences for years 10–20, and a table of opportunities, names and events by office, gender and years 1–9 against later.
- **Software.** `miceadds` 3.17-44, `sandwich` 3.1-1, `dplyr` 1.1.4, `readr` 2.1.5. Deterministic; no seed.
- **Gates.** Converged fit; exactly one current office per row; all six added columns and all focal terms estimable; every focal coefficient below 15 in absolute value with a standard error below 10; positive-definite focal covariance.
- **Fallback F1.** The same formula, data and family fitted by `stats::glm(..., family = binomial(link = "cloglog"), control = glm.control(maxit = 100))`, with the covariance from `sandwich::vcovCL(fit, cluster = data$Name, type = "HC0", cadjust = TRUE)`. `miceadds::glm.cluster` accepts no iteration control, and this is the fit and covariance it computes internally. Before the route is used, the backend must reproduce the `glm.cluster` anchor's coefficients and covariance on Model 1 at the default 25 iterations within 1e−8 relative. Fit with `stats::glm` directly, never by passing `glm.cluster(...)$glm_res` to `vcovCL`. Trigger: the completed fit reports non-convergence at 25 iterations.
- **Standing.** `equally_defensible`. Pooling saves coefficients estimated from sparse careers; office-specific curves allow different promotion schedules. No result makes either invalid.
- **Estimand relation.** `same_estimand`. **Role.** Core.
- **Reading.** A leg that fails only at `deriv_y08` or `deriv_y09` is reported as "the stated nine-year range shortens": year 9 is the anchor's last significant year by construction. The result file records the last year whose cell holds.
- **Shared assumptions.** Keeps the quadratic form (T1-03), `Name` clustering (T1-02) and the boundary coding (T1-04).

### T1-02. Dependence beyond the person (K2)

- **Claim.** C1.
- **Origin.** Memos B and C.
- **Threat.** Errors are clustered on `Name` only (R1 1131). The 2,211 state-year cells hold 1–58 rows each (median 9) that face the same races, and each state contributes up to 96 years. F × E has t near 2.4, so about 25% inflation of its standard error crosses .05. `Name` also merges six cross-state homonyms.
- **Assumption.** Errors are independent across persons within a state.
- **Sample.** The 25,646 anchor rows.
- **Before.** Model 1 with the `glm.cluster` covariance clustered on `Name` and a normal reference.
- **After.** The same Model 1 formula fitted by `stats::glm`, with the same point estimates. Covariance: `V = clubSandwich::vcovCR(fit, cluster = State, type = "CR2")`. Coefficients: `coef_test` and `conf_int` under `test = "Satterthwaite"`. Derivative differences: `clubSandwich::linear_contrast(fit, vcov = V, contrasts = Cmat, test = "Satterthwaite")`, where row e of `Cmat` has 1 on Female × Experience and 2e on Female × Experience², located by coefficient name, for e = 1–9. Fifty clusters.
- **Label cells (all required).** `female_gap_state_cr2` (−f), `fxe_state_cr2` (g), and `deriv_y01_state_cr2` to `deriv_y09_state_cr2` (g + 2e·h for e = 1–9), each with its 95% Satterthwaite interval. The anchor for each cell is the matching T1-01 anchor quantity with its `Name`-clustered interval. Because the estimates are unchanged, each cell reduces to whether the new interval excludes zero and how wide it is.
- **Reported cells.** State clustering with the anchor's covariance type and normal reference; two-way `NameState` and state-year (`sandwich::vcovCL`, memo C's primary); `NameState` alone; person-level jackknife (`vcovCL(cluster = ~Name, type = "HC3")`); leave-one-runner-out refits, one per woman with an event, giving the largest change in g and in its anchor-type p value (diagnostic); Table A1 difference standard errors recomputed under each covariance.
- **Software.** `clubSandwich` 0.5.11, `sandwich` 3.1-1, `miceadds` 3.17-44. Deterministic; no seed.
- **Gates.** Converged fit with no aliased focal coefficient; point estimates equal to the anchor's within 1e−10; finite positive CR2 variances and Satterthwaite degrees of freedom for f, g and each of the nine derivative contrasts.
- **Fallback F1.** State clustering with CR1 (`vcovCR(type = "CR1")`) and t(49) critical values, applied to all eleven cells, with each contrast variance c′Vc. Trigger: `vcovCR`, `coef_test` or `linear_contrast` returns an error, or a non-finite or non-positive variance or degrees of freedom, for any label cell on the completed fit.
- **Standing.** `equally_defensible`. State clustering nests person, election-market and serial dependence. Person clustering is defensible because the focal regressors vary within state-year. No consensus makes either invalid for this design.
- **Estimand relation.** `same_estimand`. **Role.** Core.
- **Reading.** The Satterthwaite degrees of freedom are reported for every cell. Where one or two states hold the longest female tenures they can fall to about 1–2; the resulting wide interval is a finding about leverage and is labelled by the rule, with no fallback. A leg whose only cells short of `holds` are `deriv_y08_state_cr2` or `deriv_y09_state_cr2` is reported as "the stated nine-year range is less certain under state clustering", as in T1-01. The result file records the last year whose cell holds.
- **Shared assumptions.** Keeps the functional form (T1-03) and name linkage (untestable).

### T1-03. Experience shape, tail support and probability scale (K3)

- **Claim.** C1. Cell (iii) bears on SC1.
- **Origin.** Memo C's proposal, scan items from memos A and B, and `intake/prior_knowledge.md`.
- **Threat.** Men reach 60 years of experience, women 36, and no woman ran after year 20 (p. 6), yet one quadratic spans the range. Table A1 differentiates the cloglog linear predictor, and Figure 3 reads closure from overlapping at-means bands.
- **Assumption.** A global quadratic on the link scale describes both genders and supports statements about probabilities.
- **Quantities, on the probability scale.** G is the men-minus-women gap in the predicted probability of running, averaged over years 1–5. S is the women-minus-men difference in the one-year change P(e + 1) − P(e), averaged over e = 1–9; it equals one ninth of the narrowing of the gap between years 1 and 10. Both are averaged over the rows used in each fit, with Gender, E, E² and any experience indicator set jointly and other covariates as observed. Standard errors by the delta method with the analytic cloglog gradient. Every cell in this check uses the `Name`-clustered covariance in the Stata-mapped form given below, so the covariance type is constant within the check. Year-by-year gaps for years 1–20 are reported.
- **Label cells (all required; the label is reported only).**
  - (i) `gap_m1_ame`, `slope_m1_ame`. Before: G and S from Model 1 evaluated at covariate means, the Figure 3 route. After: the same quantities averaged over the observed rows. Model 1 is unchanged.
  - (ii) `gap_spline`, `slope_spline`. Before: cell (i)'s row-averaged quantities. After: Model 1 with `Gender * splines::ns(TotalYearsServiceNoEBLD, df = 4)` (default interior knots at the quartiles, boundary knots at 1 and 60) replacing the two quadratic interactions.
  - (iii) `gap_le20`, `slope_le20`. Before: as (ii). After: Model 1 refitted on `TotalYearsServiceNoEBLD <= 20`.
  - (iv) `gap_evenfe`, `slope_evenfe`. Before: as (ii). After: Model 1 on `even1odd0 == 1` with `as.factor(Year)` replacing `Year` and `as.factor(pmin(TotalYearsServiceNoEBLD, 21))` replacing the two experience main effects; `Gender`, `Gender:E` and `Gender:E²` are kept. This reconstructs the one specification the prior reanalysis reported as failing.
- **Reported cells.** Link-scale −f and g for cells (ii)–(iv) where defined; the joint Wald test of the gender-by-spline terms.
- **Translation mapping for cell (i).** No Stata is on the host. Stata `cloglog y …, cluster(id)` maps to `glm(family = binomial("cloglog"))` with the cluster covariance scaled by G/(G − 1) only (`sandwich::vcovCL(type = "HC0", cadjust = TRUE)`). `margins, at(TotalYearsServiceNoEBLD = (1(1)22) Gender = (0 1)) atmeans` maps to response-scale predictions with every other covariate, state indicators included, at its sample mean, E² set to e², and delta-method intervals. `anchor_mode: translated` applies to this cell alone.
- **Software.** Base `stats` and `splines`, `sandwich` 3.1-1, `miceadds` 3.17-44. `marginaleffects` 0.23.0 is the cross-check. Deterministic; no seed.
- **Gates.** Converged fits; focal and spline terms estimable with standard errors below 10; delta-method results agree with `marginaleffects::avg_predictions` on the same counterfactual rows and covariance within 1e−6 relative.
- **Fallback F1.** `ns(…, df = 3)`. Trigger: the completed df = 4 fit fails convergence or the standard-error gate on a spline term.
- **Standing.** `equally_defensible`. **Estimand relation.** `changed_estimand`: the probability scale has no exact mapping from the link-scale contrast, and cells (iii) and (iv) change the sample.
- **Blinding.** `prior_informed` for the whole check. The spline and cell (iv) draw on `intake/prior_knowledge.md`.
- **Role.** Separate, on both grounds. It never alters the C1 label.

### T1-04. Imputed start of service (K4)

- **Claim.** C1. Bears on SC1.
- **Origin.** Memo A; memo C's scan; X-03 for one reported cell.
- **Threat.** Eligibility and experience both rest on imputed early-bird and lame-duck boundaries (R1 422–498, 527–536, 863–865). The supplement (pp. 6–7) concedes that some appointees may be misclassified. The rule applies only to state executive offices, where women are concentrated.
- **Assumption.** The imputed boundaries place first opportunities and the experience clock correctly.
- **Rebuild gate.** Rebuild the panel from the four source tables by R1 39–940. Require exact agreement with the released panel on keys and every model field: 25,646 rows, 6,439 names, one row per `NameState` and year.
- **Before.** Model 1 on the rebuilt panel, which equals the anchor.
- **After.** Set the remaining `EarlyBird` flags to zero after R1 498, recompute service, and rebuild the election panel and its squares. `PriorRuns` stays tied to the candidate history. Require unique keys, unchanged outcomes on common keys, no lost anchor keys, and non-decreasing service on those keys. Then fit Model 1.
- **Label cells (both required; the label is reported only).** `female_gap_eb0` (−f) and `fxe_eb0` (g).
- **Reported cells.** Derivative differences for years 1–20 and the year-one gap. Counts of restored opportunities, events and shifted rows by gender and office, including moves across years 1, 5 and 9. `clock_all_service` (X-03): on the original 25,646 keys, replace the experience clock with `TotalYearsOfService`, which counts early-bird and lame-duck years (R1 529–531; carried into the panel as `TotalYearsService`, R1 628 and 688), and its square; report −f and g.
- **Software.** `plyr` 1.8.4, `stringr` 1.5.1, `dplyr` 1.1.4, `readr` 2.1.5, `miceadds` 3.17-44. Deterministic; no seed.
- **Gates.** The rebuild gate; the convergence and estimability gates of T1-01. A failed rebuild gate makes every cell `infeasible` (`failed_diagnostics`). It is not a finding about the claim.
- **Fallbacks.** None.
- **Standing.** `stress_test`: a uniform recoding that admits some ineligible years. **Estimand relation.** `changed_estimand`. **Role.** Separate.

### T1-05. Free-response quality exclusion (K5)

- **Claims.** C2 and C3.
- **Origin.** Memo B; memo C's scan.
- **Threat.** The Methods (p. 12) and preregistration item 6 exclude nonsensical or bot-like free responses. The code filter (R2 47) removes 17 of 430 rows on age and gender alone, the 413 rows hold 412 distinct texts, and the shortest completion is 73 seconds. The rating interaction sits at p = .032.
- **Assumption.** The analysed 413 contain no response the stated screen would remove.
- **Coding, completed and hashed before any outcome in this check is computed.** Two independent coders, either people or fresh language-model instances from two different model families, see only `ResponseId` and `free_response` for the 413 rows, each in its own random order. Category A, nonsensical or bot-like: unintelligible text; text unrelated to the prompt, such as copied question or consent text; or a fragment that states nothing the respondent likes. Category B, instruction not followed: intelligible text that names something liked without a reason, or expresses no liking. Wording variants of "I like … because …" count as following the instruction. A third coder resolves disagreements. Report Cohen's κ for category A, computed in base R.
- **Before.** The Study 2 anchor analyses on 413.
- **After.** The same analyses after excluding category A.
- **Label cells (reported only).** C2, both required: `int_rating_exA` (L, t(N − 4) interval) and `contrast_rating_exA` (rest minus low-experience women, Welch interval). C3: `ind_self_exA` (−indirect through self, normal-theory bootstrap interval).
- **Reported cells.** The same quantities excluding A or B; the choice interaction and contrast; counts excluded by cell.
- **Software.** `afex` 1.4-1, `emmeans` 1.10.4, `lavaan` 0.6-19, `dplyr` 1.1.4. Seed 89126, 5,000 draws.
- **Gates.** Coding files hashed before analysis. If no row is in category A, the cells equal the anchor and are recorded as holding by identity. Model gates as in the Study 2 anchor.
- **Fallback F1.** The adjudicator codes every item. Trigger: κ for category A below .70 on the completed double coding.
- **Fallback F2.** 10,000 draws at the same seed. Trigger: more than 1% of bootstrap draws fail on the completed run.
- **Standing.** `equally_defensible` (dissent D2). **Estimand relation.** `changed_estimand`: the free response follows the manipulation, so the filter conditions on a post-treatment response. **Role.** Separate, by the shortlist's locked gate.

### T1-06. Two decision measures, one moderation claim (K6)

- **Claim.** C2.
- **Origin.** Memo A.
- **Threat.** Preregistration items 2–5 give the rating and the binary choice equal status. The paper leads with the rating (p = .032) and calls the choice result (p = .064) parallel (p. 14). Either measure could have carried the replication statement.
- **Assumption.** Each interaction test can be read at its own 5% level.
- **Sample.** The 413 anchor rows.
- **Before.** The rating interaction contrast L with its marginal 95% interval, t(409).
- **After.** The same estimate and standard error with a simultaneous 95% interval for the family of two interaction tests. Estimate the correlation ρ of the two signed statistics from paired influence contributions: within cell j of size nⱼ with sign sⱼ, sⱼ(Y − Ȳⱼ)/nⱼ for the rating and sⱼ(B − pⱼ)/[nⱼ pⱼ(1 − pⱼ)] for the choice; ρ is their cross-product over the product of norms. Solve Pr(max(|Z₁|, |Z₂|) ≤ c) = .95 for a standard bivariate normal with correlation ρ, by bisection on [1.95, 2.25] to width 1e−8, using `mvtnorm` lower-tail evaluations (`TVPACK`). The rating interval uses `qt(pnorm(c), N − 4)`; the choice interval uses c.
- **Label cell.** `int_rating_simul`.
- **Reported cells.** `int_choice_simul`, the logit interaction with its simultaneous interval; ρ and c.
- **Software.** `afex` 1.4-1, `emmeans` 1.10.4, `mvtnorm` 1.3-1. Deterministic; no seed.
- **Gates.** Both outcomes of choice present in every cell; converged fits with finite positive standard errors; t² equal to the ANOVA F; finite non-zero norms and a valid ρ; final probability error below 1e−6.
- **Fallback F1.** Two-sided 97.5% Bonferroni intervals for both tests. Trigger: the probability-error gate fails, or c is not finite, after valid model fits.
- **Standing.** `equally_defensible`. Separate tests are reasonable for distinct outcomes; family control is reasonable when either could carry the claim.
- **Estimand relation.** `same_estimand`. **Role.** Core.
- **Reading.** The estimate does not move, so a change is one of criterion and is reported as such.

### T1-07. Difference between the two indirect effects (K7)

- **Claim.** C3.
- **Origin.** All three memos; X-05 for one reported cell.
- **Threat.** "More than" rests on one significant and one non-significant indirect effect. The model defines no contrast between them (R2 477–497).
- **Assumption.** A significant and a non-significant indirect effect differ from each other.
- **Sample.** The 413 anchor rows.
- **Before.** The mediation model as released, rerun under seed 89126.
- **After.** The same model with one added defined parameter, `diff := a2*b2 - a1*b1` (others minus self). No estimate changes, and the interval type stays the anchor's.
- **Label cell.** `diff_norm` (normal-theory bootstrap interval, the anchor's type). Anchor: the rerun point estimate of the difference, with the rerun normal-theory interval of −indirect through self supplying w₀.
- **Reported cells.** `diff_perc`: the percentile interval for the same difference, from the same draws (choice B11). `diff_4item`: the difference with the four-item colleague composite `other_comp` in place of `other_comp_5`, which parallels the self scale. `diff_noskills` (X-05): the difference and −indirect through self with `self_skills` and `other_skills` removed from their composites. Both indirect effects under each interval type.
- **Software.** `lavaan` 0.6-19, `dplyr` 1.1.4, `readr` 2.1.5. Seed 89126, 5,000 draws. On every route a replicate of the main model under seed 2024, with the route's number of draws, measures Monte Carlo error and labels nothing. Monte Carlo standard errors of interval endpoints by delete-one-block jackknife over 20 consecutive equal blocks of the completed draws (250 draws each at 5,000). Standard errors and seed-2024 endpoints are recorded for `diff_perc` and both indirect effects as well; only `diff_norm` is gated.
- **Gates.**
  1. Converged admissible fit.
  2. The rerun indirect effect through self is negative; otherwise the comparison has no direction and the cell is `infeasible` (`nonidentified`).
  3. At most 1% failed draws.
  4. *Seed agreement.* The `diff_norm` endpoints from the two seeds agree within three combined Monte Carlo standard errors, 3 × √(mcse₁² + mcse₂²). The gate applies on every route to the two runs of that route.
  5. *Monte Carlo resolution.* No `diff_norm` endpoint lies within three Monte Carlo standard errors of zero. The gate applies to runs of fewer than 50,000 draws, and its only consequence is to trigger F2.
- **Fallback F1.** 10,000 draws at seed 89126, with a 10,000-draw replicate at seed 2024. Trigger: more than 1% failed draws on the completed 5,000-draw run.
- **Fallback F2.** 50,000 draws at seed 89126, which supply the label, and a 50,000-draw replicate at seed 2024; blocks of 2,500 draws. Trigger: the completed runs on the current route (5,000 draws, or 10,000 under F1) fail gate 4 or gate 5. On F2, gate 4 is evaluated on the two 50,000-draw runs, and a failure makes the cell `infeasible` (`failed_diagnostics`). Gate 5 is not applied: if an endpoint still lies within three Monte Carlo standard errors of zero, the cell stays `eligible`, the label is computed from the seed-89126 interval as it stands, and the result file sets `mc_boundary_sensitive: true` and records whether the seed-2024 interval falls on the same side of zero. F2 covers the main model only; the `diff_4item` and `diff_noskills` fits stay at 5,000 draws.
- **Standing.** `correction`. A claim that one indirect effect exceeds another needs a test of their contrast (Preacher & Hayes, 2008); a significant and a non-significant result are not evidence of a difference (Gelman & Stern, 2006). The correction is the contrast alone. The interval type is a separate choice (B11, equally defensible), so the leg keeps the anchor's type and the added parameter is the only change.
- **Estimand relation.** `same_estimand`. **Role.** Core.
- **Reading.** If `diff_norm` and `diff_perc` disagree on excluding zero, or the result carries `mc_boundary_sensitive`, the C3 scope sentence states that the difference sits at the boundary and depends on the interval type or the bootstrap seed. The label is unchanged.
- **Shared assumptions.** Keeps the contrast-code predictor (T1-08) and pooled measurement order (T1-09).

### T1-08. Factorial (four-cell) mediation (K8)

- **Claim.** C3. A reported cell bears on SC6.
- **Origin.** All three memos.
- **Threat.** Preregistration item 5 lists first the model with experience as predictor and gender as moderator. Only the contrast-code model is reported. The experience × gender interaction on self-expectations is F = 2.64, p = .105, against F = 39.85 for the experience main effect, and the abstract states the moderated reading.
- **Assumption.** The contrast-code indirect effect reflects a gender-specific pathway, not the pooled effect of experience.
- **Sample.** The 413 anchor rows.
- **Before.** The contrast-code mediation model as released.
- **After.** `Low` = 1 in the low-experience condition, `Fem` = 1 for women, `LowFem` their product. `self_comp ~ a1s*Low + a2s*Fem + a3s*LowFem`; `other_comp_5` likewise with a1o, a2o, a3o; `choice ~ b1*self_comp + b2*other_comp_5 + c1*Low + c2*Fem + c3*LowFem`; `self_comp ~~ other_comp_5`. Index of moderated mediation: IMM_self = a3s·b1 and IMM_other = a3o·b2. Conditional indirect effects for men (a1·b) and women ((a1 + a3)·b). The outcome, estimator and bootstrap are unchanged.
- **Label cells (all required; the label is reported only).** `imm_self_norm` and `imm_self_perc` (−IMM_self); `imm_diff_norm` and `imm_diff_perc` (IMM_other − IMM_self). Benchmarks come from the rerun contrast-code model: −indirect through self for the first pair, the difference for the second, with w₀ as in T1-07. They compare different contrasts and are descriptive only.
- **Reported cells.** Single-mediator models for each composite, which the preregistration lists first. Memo A's bridging quantity: the original contrast in each mediator (low-experience women minus the person-weighted rest) times the within-cell slope b from this fit, with shares recomputed in each draw. Second-stage moderation, adding `self_comp:Fem` and `other_comp_5:Fem` to the choice equation (SC6, diagnostic).
- **Software.** `lavaan` 0.6-19. The bridging cell uses equation-by-equation least squares with explicit index draws (`sample.int(n, n, replace = TRUE)` per draw). Seed 89126, 5,000 draws.
- **Gates.** Converged admissible fits. Each first-stage interaction equals the difference-in-differences of raw cell means, and its squared pooled-error t equals the matching ANOVA F. Full-sample least-squares coefficients equal the `lavaan` estimates within the iterative tolerance. At most 1% failed draws.
- **Fallback F1.** 10,000 draws at seed 89126. Trigger: more than 1% failed draws on the completed run.
- **Standing.** `equally_defensible`: both models were registered. **Estimand relation.** `changed_estimand`: the effect of experience within gender replaces low-experience women against the rest. **Role.** Separate.

### T1-09. Measurement-order diagnostic (K9)

- **Claims.** C2 and C3.
- **Origin.** Memos B and C.
- **Threat.** `Choice_order` and `DV_order` were randomised and coded (R2 52–53) and never analysed. In the choice-first half the mediators were reported after the outcome; in the choice-last half nine confidence items preceded the decision.
- **Assumption.** The pooled estimates do not depend on which page came first.
- **Before.** The Study 2 anchor analyses on 413.
- **After, C3.** The anchor mediation model as a two-group `lavaan` model by `Choice_order`, all parameters free across groups, bootstrap within groups.
- **After, C2.** The anchor rating and choice models fitted within each `Choice_order` arm.
- **Label cells (reported only).** C3: `ind_self_choice_last`, −indirect through self in the arm where expectations preceded the choice, normal-theory interval, against the full-sample anchor. C2: `int_rating_choice_first`, L in the arm where the decision preceded the expectation items, against the full-sample anchor.
- **Reported cells.** C3: indirect effects per arm; Δ = indirect through self (choice first) minus (choice last) with its percentile interval, read as order-dependent if the interval excludes zero; the T1-07 difference by `DV_order` arm and its between-arm difference. C2: the condition × gender × order interaction on both decision measures; the other arm's interactions.
- **Software.** `lavaan` 0.6-19, `afex` 1.4-1, `emmeans` 1.10.4. Seed 89126, 5,000 draws.
- **Gates.** Each of the eight condition × gender × order cells has at least 15 rows; each group converges; at most 1% failed draws.
- **Fallback F1.** 10,000 draws at seed 89126. Trigger: more than 1% failed draws on the completed run.
- **Standing.** `stress_test`. **Estimand relation.** `diagnostic`. **Role.** Separate.
- **Reading.** Halving the sample widens intervals by about 1.41, inside the rule's 1.5 width allowance, so a weakened label here can reflect lost power alone. That is why the check never alters a label.

## (c) How labels aggregate

Only core legs count. Each leg takes the weakest label among its required cells.

| Claim | Core legs | Unresolved threats | Reachable labels |
|---|---|---|---|
| C1 | T1-01 (`equally_defensible`, shared office curve) and T1-02 (`equally_defensible`, independence within state) | Linkage; nomination and survival; service dates; closure | Fragile if T1-01 does not hold. Indeterminate if both legs are indeterminate. Otherwise Qualified |
| C2 | T1-06 (`equally_defensible`) | Upstream exclusions; parity at high experience | Qualified. The estimate does not move in T1-06, so the leg can only hold or be less certain |
| C3 | T1-07 (`correction`) | Mediator identification; colleague pathway; upstream exclusions | Qualified if the leg holds or is less certain. Indeterminate if the leg is indeterminate. Untested if the leg is infeasible: the rerun self effect is not negative, or a gate fails with no fallback left |

T1-02 and T1-07 leave point estimates unchanged, so neither can return `does_not_hold`. The two C1 legs test different assumptions, so both may be core, and each requires the same eleven cells that C1's logic names. A near-zero bootstrap limit in T1-07 does not make the leg infeasible; it is labelled and flagged. The scope sentence for each claim names what each core check showed and the untestable components. Benchmarks are fractions of this sample's estimates, so any statement about size is descriptive.

Separate legs (T1-03, T1-04, T1-05, T1-08, T1-09) are reported beside the claims with their own labels and never change a claim label.

## (d) Contested choices

| ID | Original choice | Alternative | Claims | Provisional position | Would change if |
|---|---|---|---|---|---|
| B1 | One experience curve for all four offices | Office-specific curves | C1 | Equally defensible | Evidence that the four offices share promotion schedules favours the original; a cited standard requiring stratified baselines for offices with different term structures makes it Inferior |
| B2 | Standard errors clustered on person | State clustering with a small-sample correction | C1 | Equally defensible | A design argument that the focal regressors are assigned at state level, or cited consensus for clustering on shared election markets in this design, makes it Inferior |
| B3 | A single quadratic in experience over 1–60 years | Natural spline, or the window with female events | C1 | Equally defensible | Cited consensus that polynomial duration terms are unacceptable where one group has no events over part of the range makes it Inferior |
| B4 | Closure read from link-scale derivatives and overlapping at-means intervals | A test of the probability difference itself | C1 | Inferior | It becomes Equally defensible only if the paper is read as making no statement about when the probability gap closes |
| B5 | Early-bird and lame-duck years dropped from eligibility and from the experience clock | Count flagged executive starts as service | C1 | Original preferred | Released appointment dates showing that most flagged years were served before the election |
| B6 | No free-response screen in the released filter | Apply the stated screen | C2, C3 | Equally defensible | Inferior if blind coding finds nonsensical responses among the 413, because the Methods' stated screen was then not applied to the analysed file |
| B7 | Two registered decision measures tested at separate 5% levels | Simultaneous inference for the pair | C2 | Equally defensible | A registered primary measure favours the original; evidence that the replication statement was to rest on whichever measure succeeded makes it Inferior |
| B8 | "More than" inferred from one significant and one non-significant indirect effect | A test of the difference | C3 | Inferior | It becomes Equally defensible only if the paper is read as making no comparative claim |
| B9 | Contrast-code predictor in the mediation | The registered factorial model | C3 | Equally defensible | Inferior if the claim is fixed as the abstract's gap-closing reading |
| B10 | Mediation pooled over counterbalanced page orders | Arm-specific estimates | C2, C3 | Equally defensible | Inferior if the mediation is presented as a temporal sequence from expectation to choice |
| B11 | Normal-theory bootstrap intervals for products of coefficients | Percentile intervals | C3 | Equally defensible | Cited consensus that normal-theory limits are unacceptable for products at this sample size makes it Inferior. Not tied to a check; the percentile cells are reported in T1-07 and T1-08 |

## (e) Considered, not run

**From the memos.**

| Proposal | Reason |
|---|---|
| Bound for the four comprehension failures (A3) | The exclusion is registered and four records are involved. A worst-case bound on a p = .032 result moves in a known direction and could not change a label. Its flow reconciliation is kept as the Study 2 anchor gate |
| Within-cell mediator slopes as a core check (A5) | Experience explains about 9% of self-expectation variance, so the pooled slope is already mostly within-cell. The quantity is a reported cell of T1-08 |
| Logistic g-computation and WLSMV for the mediation (C4) | A linear probability outcome with a two-level contrast is defensible, so the swap is an estimator change without a specific reason |
| Mediation on the rating (C4) | The registered mediation outcome is the choice |
| Core roles for the order restriction (C5) | Halving the sample makes the width rule label lost power as weakening; pooling a counterbalanced design is defensible. Kept as T1-09 |
| `exec_only` and `modern_1970plus` subsamples (C1) | Sparse female events; the interaction cells answer the same question on the full sample |
| `fixest` cross-check of clustered errors (C3) | It shares the formula it would be checking |
| Simultaneous band for Table A1 (B-T9; X-07) | The printed ratios for years 2–9 exceed a sup-t critical value near 2.4, so few years would change, and it is close to the prior reanalysis's joint test |
| Holm correction on printed p values (B-T11) | Replaced by T1-06, which uses the dependence the data give |
| Ordinal model for the rating (B-T12, C-s9) | Men show no experience effect while women rise, so no monotone transformation removes the interaction |
| Open-seat coding and the multi-election collapse (C-s2) | No gender-specific mechanism is shown |
| Excluding retry passers and fast completions (C-s4) | Two records, and a filter on behaviour after treatment |
| Age and race adjustment of measured gender (C-s14) | Arbitrary covariates with no stated mechanism |
| Figure 1 survival call on person-year rows (A-s6, C-s7) | Descriptive only; outside the focal targets |
| Fuzzy name-linkage audit (A-s2, B-T1) | Needs case-by-case judgement with no identity key; the direction of bias is unclear. Recorded as unresolved |
| Equivalence tests for the absence statements | No informed smallest effect of interest or defended prior exists on these scales |
| Mediation sensitivity analysis (Imai, Keele & Tingley) | Handles one mediator, needs a probit refit, and its sensitivity parameter has no external benchmark here |
| Percentile interval as a required label cell of T1-07, or a separate check on the interval type (B1, C4; choice B11) | The interval type is an equally defensible choice and cannot share the correction standing argued for the contrast. A separate check would add nothing to the reported `diff_perc` cell: when the two types disagree on excluding zero, the estimate sits at the boundary under either, and the report says so beside the label |

**External candidates.** All ten were audited as outcome-blind. None has a vote.

| ID | Answer | Reason |
|---|---|---|
| X-01 | A limit the data cannot test; the timing part is covered by T1-04 | The prior-run lookup (R1 729–735) searches candidate records that begin in 1920, so earlier candidacies cannot be seen. Office records are annual, so no earlier cutoff date can be applied. Recorded under C1's unresolved threats |
| X-02 | Already covered by memo A | The flow 430 = 12 + 4 + 1 + 413 is reconciled by arm as the Study 2 anchor gate. A bound for the four post-assignment losses was proposed (A3) and cut for the reason above. Flow before the export is unreleased and recorded as unresolved for C2 and C3 |
| X-03 | Adopted as a reported cell of T1-04; otherwise covered by memo A | The code answers the question: the clock counts only years that are neither early-bird nor lame-duck (R1 533–536), so an excluded first year does not count. The same block computes the alternative clock `TotalYearsOfService`. Reported, not core: it depends on the rebuild gate and changes the moderator's scale |
| X-04 | Covered by T1-01 for the testable part; the rest is a limit | Different tenure curves by feeder office are T1-01. Experience outside the four offices and mode of entry are not in the release. The comparison is indexed to feeder-office tenure, and the scope says so |
| X-05 | Adopted as a reported cell of T1-07 | The self composite includes the "enough skills and experience" item (R2 48), which restates the manipulation. With α = .94 a three-item composite cannot plausibly reverse the result, so the cell is diagnostic. That the manipulation is stated tenure, not accumulated success, is a construct limit in the scope |
| X-06 | A limit the data cannot test | Both outcomes are hypothetical intentions; no behaviour was recorded. Carried into the scope of C2 and C3; the authors note it on p. 16 |
| X-07 | Already covered by memo B | Memo B's scan item T9 raised the pointwise boundary and it was not promoted (first table above). "Not different after year 9" is treated as an untested absence statement, and T1-01 reports a failure confined to years 8–9 as a shorter range |
| X-08 | Adopted as a reported cell of T1-01 | Year and gender are in the panel, and Model 1 has no gender-specific trend. Not core: the paper's own Gender × Opinion model, with opinion nearly monotone in time, already retains the interaction (SC1), and memo B's scan judged a reversal unlikely |
| X-09 | Cut | The coding is confirmed: `glm(factor(choice) ~ condition * male)` uses treatment contrasts, so the experience and gender coefficients are simple effects at the reference cells. No focal or documented secondary claim rests on a main effect in the binary model, so no result could change belief in C2. The report labels the two coefficients as simple effects |
| X-10 | Cut | A sensitivity calculation cannot go against a claim. Its figures support leaving the equality statements untested, and T1-08 reports the omitted moderated mediation |

## (f) Dissent

| Point | Resolution |
|---|---|
| D1. Memo C: two-way person and state-year clustering as a core `correction`. Memo B: state clustering, `equally_defensible` | State clustering, `equally_defensible`. The focal regressors vary within state-year, so no consensus makes person clustering invalid. Memo C's cell is reported in T1-02 |
| D2. Memo B: the free-response screen was not applied, so applying it is a `correction`. Memo C: the 430-row file may already be screened | `equally_defensible`. The role question is settled independently: the free response follows the manipulation, so the check is separate with a changed estimand |
| D3. Memo C: factorial mediation as a core `correction` with the same estimand. Memo B: separate, with an option to split C3. Memo A: diagnostic | Separate on an unsplit C3. The contrast changes, so the leg cannot be core, and a split would leave the new sub-claim Untested. C3's logic states that its label covers the contrast-code reading only |
| D4. Memo C: the choice-last arm as a core `correction` for C3. Memos A and B: diagnostic | Diagnostic. With half the sample, a true effect of the rerun's size would still miss zero-exclusion about one time in seven |
| D5. Memo C: the probability scale as a core `correction` | Separate. The link-scale contrast is a legitimate estimand for the tabled claims, and closure-year statements are absence statements. The closure reading is recorded as choice B4 |
| D6. Memo C labels the spline outcome-blind while citing the prior reanalysis | `prior_informed` for the whole of T1-03 |
| D7. Memo C: percentile interval alone for the indirect-effect difference. Memo B and the shortlist: the weaker of normal-theory and percentile | The normal-theory interval, the anchor's type, is the only label cell; the percentile interval is reported. Correction standing is argued for the contrast (B8) only. The interval type (B11) is equally defensible, so requiring both would let an unargued choice lower a correction leg |
| D8. Memo C: the office-plus-year cell as label-driving | Reported only; single-change discipline |
| D9. Memo B: the two-measure question is settled by Holm on printed values | Not accepted. With t near 2.15, the dependence-adjusted critical value lies between 1.96 and 2.24 according to a correlation only the data give |
| D10. Requiring every year 1–9 derivative cell in the two C1 core checks puts the anchor's boundary year into the label | Kept in both T1-01 and T1-02, because the paper states the nine-year range and C1's logic requires it. A leg weakened only at years 8–9 is reported as a shorter or less certain range |
