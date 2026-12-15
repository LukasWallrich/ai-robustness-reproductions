# Step 4B Independent Code & Results Audit: wald-2024-ps

Audited in `/home/lukas/.t3/worktrees/ai-repro-trial/study-wald-2024-ps-570d2f1e7630c475/studies/wald-2024-ps` against the locked protocol (`protocol/tier1_plan.md`, `protocol/checks.json`, `protocol/lock_receipt.json`), `rubrics/verdict_calibration.md`, and `rubrics/result_contract.md`. All analysis scripts, raw data, and result JSON files were treated as strictly read-only.

## Defects

None. No blocking or non-blocking defects were found in the locked-plan implementation, anchor reproduction, blind clean-room recode, Tier 1/Tier 2 execution, verified third-party software workaround (`T2-04` / `protocol/amendments.md`), figure generation, or concordance attribution.

---

## 1. Lock Integrity and Contract Verification

- **Lock receipt SHA-256 verification:** Every file listed under `files` (16 study files) and `standards` (5 rubric/script files) in `protocol/lock_receipt.json` matches its locked SHA-256 digest on disk (`protocol/checks.json` = `4613fee811b6dcbc5dde0776d522957c87e1139d55cb178cd1915a002f814539`).
- **Result contract checks:** `verdict_engine.py check-results --study .` passed across all nine checks (`Valid: T1-01, T1-02, T1-03, T1-04, T1-05, T1-06, T1-07, T1-08, T1-09`). Every Tier 1 JSON has `execution_status: "complete"`, matching `checks_sha256`, and expected `seed` (`89126` for `T1-05`, `T1-07`, `T1-08`, `T1-09`; `null` for deterministic checks).
- **Typed JSON numeric hygiene:** Automated string scan across all `results/tier1/*.json` and `results/tier2/*.json` confirmed zero embedded computed numbers inside free-text string fields.

## 2. Anchor Reproduction, Translation, and Clean-Room Recode (Axis A)

- **Anchor mode and data availability:** `anchor_mode == "native"`, `original_lang == "r"`, `reproduction_scope == "full"`. All 250/250 targets in `intake/targets.yaml` are computable (`0` `restricted_data`, `0` `external_record`, `0` `source_unavailable`, `0` `pending`) in both `results/repro_anchor.json` and `results/repro_recode.json`.
- **Faithfulness of `analysis/01_anchor/`:**
  - `original/Study 1/study1_code.Rmd` was executed untouched.
  - `diff -u "original/Study 2/study2_code.Rmd" "analysis/01_anchor/checkpoints/study2_code.Rmd"` confirmed only the two execution-only patches documented in `analysis/01_anchor/PATCHES.md`: wrapping `bwrappers::wrap.t.ind` and `bwrappers::wrap.chi` with a no-op `write_clip` for headless execution, and inserting `set.seed(anchor_bootstrap_seed)` (`20261215`) immediately before `lavaan::sem`. No substantive author code was altered or silently repaired.
  - **Figure 3 auxiliary Stata script (`original/Study 1/study1_marginsplot_stata_code.do`):** Because Stata is not installed on the host, the 9-line do-file was faithfully translated to R in `analysis/01_anchor/figure3.R` (`haven::read_dta`, radix-sorted `encode` for `Name` and `State`, `glm(..., family = binomial("cloglog"))` with `Gender * TotalYearsServiceNoEBLD + Gender * I(TotalYearsServiceNoEBLD^2)` matching Stata's `Gender##c.TotalYearsServiceNoEBLD##c.TotalYearsServiceNoEBLD`, `sandwich::vcovCL(type = "HC0", cadjust = TRUE)`, and response-scale delta-method margins at estimation-sample design means). `PATCHES.md` documents the sensitivity check substituting Stata's observed likelihood Hessian (max probability SE difference `0.000105`, identical 7 target years). In `T1-03`, `anchor_mode: "translated"` is set solely on cell (i) (`gap_m1_ame`, `slope_m1_ame`), matching the locked plan.
- **Concordance summary and cause attribution (`analysis/04_tier2/concordance_causes.yaml`):**
  - `paper_vs_anchor`: `249/250` Exact, `1` Material discrepancy (`s1_fig2_close_exp_lo`: printed `5` vs reproduced `6`).
  - `paper_vs_recode`: `249/250` Exact, `1` Material discrepancy (`s1_fig2_close_exp_lo`: printed `5` vs recode `6`).
  - `anchor_vs_recode`: `246/250` Exact, `2` Not reproducible (`s2m_self_b`, `s2m_other_b` due to `bootstrap` vs `iterative` method tag mismatch), `2` Material discrepancy (`s2m_self_ci_hi`, `s2m_other_ci_lo` due to `norm` vs `perc` bootstrap CI type).
  - `unattributed: []`. Every non-exact comparison is backed by single-change controlled evidence in `results/tier2/T2-01.json` and `results/tier2/T2-02.json`:
    - `T2-01` confirms `cut(TotalYearsServiceNoEBLD, breaks = c(1, 2, 5, 8, 14, 60), include.lowest = TRUE)` matches `quintile_exper2` on all 25,646 rows, placing year 5 in quintile 2 (`[3, 5]`) and quintile 3 at `[6, 8]`, and properly leaves why the prose wrote the lower cut point (`5`) as unresolved.
    - `T2-02` + `analysis/04_tier2/method_tags.py` confirm that harmonizing only the method tag (`bootstrap` -> `iterative`) reclassifies both point estimates (`diff <= 2.18e-9`) as Exact, and switching only `boot.ci.type` (`perc` -> `norm`) on the saved recode draws brings both flagged CI endpoints inside both the original and matched-normal tolerances, while properly leaving the residual cross-seed numerical difference as unresolved.

## 3. Executed Code vs. Locked Plan Audit (T1-01 to T1-09)

All nine checks were audited line-by-line across `analysis/03_tier1/*.R`, `analysis/04_tier2/*`, and `results/tier1/T1-01.json`–`T1-09.json` against `protocol/tier1_plan.md` and `protocol/checks.json`:

| Check | Sample & Filters | Signs, Contrasts & Reference Levels | Model Terms, Defaults & Seeds | Gates, Fallbacks & Status | Verdict |
|---|---|---|---|---|---|
| **T1-01** (`panel.R`) | 25,646 rows, 6,439 `Name` clusters (`house_*` = 19,587) | `-f`, `g`, `g + 2e·h` (`e = 1..9`), `-(f + g + h)`; House & AL omitted; `t(n-1)` for derivatives, normal Wald for `-f, g` | Model 1 + `(isLtGov + isAG + isSecState):(E + E^2)`; `miceadds::glm.cluster`; all 7 reported cells present (`cum_year`, `gender_x_year`, `house_no_race`, `house_with_race`, `year1_gap`, `deriv_y10..20`, `support_by_office_gender`); deterministic | Primary converged; all 7 diagnostics pass (`backend_relative_errors = [0, 0]`, `interaction_positions_correct = TRUE`); `route = "primary"`, `last_year_holds = 9` | Exact match |
| **T1-02** (`panel.R`) | 25,646 rows, 50 `State` clusters | Same 11 oriented quantities; `conf_int` & `linear_contrast` CIs verified within `1e-9` | `stats::glm` + `clubSandwich::vcovCR(cluster = State, type = "CR2")` + `Satterthwaite` df (`1.17`–`2.50`); all 6 reported items present (including 57 leave-one-runner-out refits); deterministic | `max_abs_difference = 0 <= 1e-10`; finite positive CR2 SEs and Satterthwaite dfs; low df labelled by rule with no fallback per plan (`route = "primary"`, `last_year_holds = null`) | Exact match |
| **T1-03** (`probabilities.R`, `derivative.R`) | 25,646 (`m1_ame`, `spline`), 23,561 (`le20`), 24,031 (`evenfe`) | `G` = men minus women averaged over `e = 1..5`; `S` = `(G(1) - G(10))/9` (exact telescoping of women-minus-men 1-year change over `e = 1..9`) | Analytic cloglog gradient `exp(eta - exp(eta)) * X`; Stata-mapped `vcovCL(type="HC0", cadjust=TRUE)`; `ns(df=4)` -> `F1: ns(df=3)`; `evenfe` with `as.factor(pmin(E, 21))` + `as.factor(Year)`; `anchor_mode = "translated"` on cell (i) only; deterministic | `primary_spline` converged with `SE = 13.598 >= 10` on `Gender:ns(..., 4)4`, properly triggering `F1` (`df = 3`, `max_se = 8.631`); `T2-04` workaround audited separately below; all 8 cells eligible post-workaround | Exact match (with verified `T2-04` workaround) |
| **T1-04** (`rebuild.R`) | Source rebuild: 25,646 rows, 6,439 names | `-f`, `g` (`eb0`, `clock_all_service`), plus `deriv_y01..20`, `year1_gap`, movement table | Vectorized R1 39–940 rebuild reusing exact notebook code slices for role dictionary, manual corrections, and collapse; deterministic | Strict rebuild gate failed on 3 rows of 1 name (`John\u00a0Bohlinger`, NBSP stripped by R 4.5.3 `gsub("[[:punct:]]", ...)`); both cells properly marked `infeasible` (`failed_diagnostics`) with no fallback; `T2-03` tests sensitivity separately | Exact match |
| **T1-05** (`blind.R`, `screen.R`, `separate.R`) | Study 2 flow `430 = 12 + 4 + 1 + 413`, exact ID match with cleaned CSV | Rating `L` (`t(N-4)`), Welch contrast (`other 3 - low-exp women`), `-indirect1` (normal bootstrap); positive in claimed direction | Two independent blind coders (`coder1.txt`, `coder2.txt`) in distinct random orders; `SHA256SUMS` recorded before analysis; `exclude_A_or_B` (`n = 402`) and choice cells reported; `set.seed(89126)`, 5,000 serial draws | 0 Category A (`11` B, `402` C, 100% agreement; `kappa = NaN`, `fallback = FALSE`); cells equal anchor (`holds_by_identity = TRUE`), `route = "primary"` | Exact match |
| **T1-06** (`decisions.R`) | 413 rows, both choice outcomes present in all 4 cells | `L` = `(high - low | women) - (high - low | men)` and `-coef[4]` from logit (`high`, `male` ref); identical cell signs `s` | Paired influence functions `u`, `v` match plan formula; `rho = 0.8020`; bisection on `[1.95, 2.25]` to width `1e-8` via `mvtnorm::pmvnorm(TVPACK)`; `qt(pnorm(c), 409)` for rating, `c` for choice; deterministic | `abs(t^2 - F) < 1e-8`, `probability_error = 3.60e-10 < 1e-6`, `route = "primary"`; `int_rating_simul` CI `[-0.001112, 1.019670]` crosses 0 | Exact match |
| **T1-07** (`contrast.R`, `mc.R`) | 413 rows | `diff := a2*b2 - a1*b1` (others minus self); benchmark = rerun `diff` estimate with `-indirect1` normal CI width `w0` | `lavaan::sem` ML + 5,000 serial draws (`seed = 89126`, replicate `2024`); 20-block delete-one-block jackknife MCSE (`sqrt(19/20 * SS)`) verified `< 1e-10` against `lavaan` endpoints; `diff_perc`, `diff_4item`, `diff_noskills` reported | `0` failed draws, `indirect1 < 0`, seed agreement and MC resolution gates both passed (`agree = TRUE`, `resolved = TRUE`); `route = "primary"`, `mc_boundary_sensitive = FALSE`, `interval_disagreement = FALSE` | Exact match |
| **T1-08** (`models.R`, `separate.R`) | 413 rows | `Low = 1` (low exp), `Fem = 1` (women), `LowFem`; `-imm_self`, `imm_diff` (`a3o*b2 - a3s*b1`) for `norm` and `perc` against anchor benchmarks | 4-cell simultaneous `lavaan::sem` plus single-mediator models, OLS-resampled bridge (`sample.int`, `seed = 89126`), and second-stage moderation (`self_Fem`, `other_Fem`); 5,000 serial draws | First-stage DiD & `t^2 == F` gates pass (`< 1e-15`), choice OLS vs `lavaan` max error `2.75e-10`, `0` failed draws; `route = "primary"` | Exact match |
| **T1-09** (`models.R`, `separate.R`) | 413 rows (min cell count `40 >= 15`) | `group.label` explicitly pinned to `c("first", "last")` (`choice_order`) and `c("self_first", "other_first")` (`DV_order`); `ind_self_choice_last` = `-a12*b12`; `delta_self` = `first - last`; 3-way coefficient verified against `first - last` | Two-group `lavaan::sem` with all parameters free across groups + within-arm `afex`/`glm` + 3-way interaction; `set.seed(89126)`, 5,000 serial draws | All 8 cells `>= 15` (`40`–`72`), all fits converge, `0` failed draws; `route = "primary"` | Exact match |

## 4. Audit of Verified Software-Bug Workaround (`T2-04` / `protocol/amendments.md`)

Per `rubrics/verdict_calibration.md` ("Verified software-bug workarounds") and `protocol/amendments.md`, the `T1-03` numerical-verification workaround was audited directly against the pinned R 4.5.3 library:

1. **Bug confirmation in installed package:** Inspecting `formals(marginaleffects::avg_predictions)` and `body(marginaleffects::avg_predictions)` in `marginaleffects 0.23.0` confirmed that `avg_predictions` declares `numderiv` in its formal argument list (so `numderiv` does not enter `...`), yet omits `numderiv = numderiv` in its internal call to `predictions(...)`. Consequently, `avg_predictions(..., numderiv = list("fdcenter", eps = 1e-4))` silently executed default forward differences (`fdforward`), causing the numerical cross-check to miss the locked `1e-6` relative tolerance (`max_relative_error = 4.09e-5`, 8 cells failing).
2. **Minimal isolated fix:** `analysis/04_tier2/derivative.R` verifies the AST structure of `avg_predictions`, inserts `numderiv = numderiv` into a local copy only (leaving the installed package untouched), and validates on a deterministic fixture that the unpatched wrapper matches `fdforward` (`diff = 0`) and differs from centred differences (`2.46e-9`), while the local wrapper matches `marginaleffects::predictions(..., numderiv = list("fdcenter", eps = 1e-4))` identically (`diff = 0`).
3. **Strict invariance of evaluated outputs:** Direct comparison of `results/tier1/T1-03.json` against its retained `pre_workaround` object confirmed `max_abs_diff = 0` across all anchor and alternative estimates, standard errors, confidence limits, and p-values for all 8 cells. Only the independent numerical cross-check changed (`max_relative_error` fell from `4.09e-5` to `7.38e-9 <= 1e-6`, passing all 8 cells). The amendment is dated and logged in `protocol/amendments.md`, `T2-04` was registered in git prior to execution, and `T1-03` remains `separate` (never driving C1's label). **Workaround approved.**

## 5. Independent Core Reruns

Independent R 4.5.3 scripts (written from scratch without sourcing `analysis/03_tier1/`) were run for every focal claim's core comparisons plus key separate checks:

- **C1 / T1-01 (office-specific curves):** Independent `stats::glm` + `sandwich::vcovCL(type = "HC0", cadjust = TRUE)` across all 11 cells (`female_gap`, `fxe`, `deriv_y01`–`deriv_y09`) matched `results/tier1/T1-01.json` with maximum absolute difference `0` (estimates and CI endpoints).
- **C1 / T1-02 (state CR2 + Satterthwaite):** Independent `stats::glm` + `clubSandwich::vcovCR(cluster = State, type = "CR2")` + `conf_int` + `linear_contrast` across all 11 cells matched `results/tier1/T1-02.json` with maximum absolute difference `0`.
- **C1 / T1-03 (`spline` F1 & `evenfe`):** Independent `predict.glm(..., type = "response")` counterfactual averaging confirmed `gap_spline`, `slope_spline`, `gap_evenfe`, and `slope_evenfe` point estimates match `results/tier1/T1-03.json` with maximum absolute difference `0` (verifying `model.matrix` preserved `splines::ns` `predvars` knots and `as.factor(pmin(E, 21))` levels).
- **C1 / T1-04 (NBSP mechanism):** Confirmed directly that 1 released name (`John\u00a0Bohlinger`, 3 rows: 2006, 2008, 2012) contains UTF-8 `c2 a0`, which R 4.5.3 `gsub("[[:punct:]]", "", ...)` strips while `str_trim` and `gsub(" ", ...)` leave intact.
- **C2 / T1-06 (simultaneous two-measure inference):** Independent `lm` + `glm(binomial)` + paired influence functions + `uniroot` (`tol = 1e-12`) with `mvtnorm::pmvnorm(TVPACK)` matched `results/tier1/T1-06.json` with `rho` diff `0`, `c` diff `3.00e-9` (within the locked `1e-8` bisection width), `int_rating_simul` est/CI max diff `7.15e-10` (`CI = [-0.001112, 1.019670]`), and `int_choice_simul` est/CI max diff `1.24e-9`.
- **C3 / T1-07 (indirect-effect difference):** Independent 5,000-draw `lavaan::sem` bootstrap (`RNGkind("Mersenne-Twister", "Inversion", "Rejection")`, `set.seed(89126L)`) matched `results/tier1/T1-07.json` with maximum absolute difference `0` for `diff_norm` (`0.129788 [0.042159, 0.218061]`, `SE = 0.044874`) and `diff_perc` (`[0.050669, 0.224012]`).
- **T1-05 (blind coding integrity):** Verified SHA-256 hashes of `coder1.txt` and `coder2.txt` match `analysis/03_tier1/coding/SHA256SUMS` identically, and un-permuted alignments under `set.seed(89126)` agree 100% (`0` A, `11` B, `402` C).

## 6. Hand-Recomputed Check and Claim Labels

Every directional cell was evaluated by hand from the saved numbers using `delta = 0.5 * anchor.estimate`, `w0 = anchor.ci[2] - anchor.ci[1]`, `w = alt.ci[2] - alt.ci[1]`:

| Leg | Role / Standing / Blinding | Cells Summary | Hand Leg Label |
|---|---|---|---|
| `T1-01-C1` | core / `equally_defensible` / `outcome_blind` | All 11 cells `lo > 0` and `b >= delta` (e.g., `female_gap` `1.599 [0.741, 2.457]` vs `delta = 0.740`; `fxe` `0.284 [0.081, 0.488]` vs `0.132`; `deriv_y09` `0.091 [0.031, 0.151]` vs `0.040`) | `holds` |
| `T1-02-C1` | core / `equally_defensible` / `outcome_blind` | All 11 cells include `0`, reach `delta`, and have `w/w0 > 1.5` (`1.676` for `fxe` to `4.812` for `deriv_y09`) | `indeterminate` |
| `T1-03-C1` | separate / `equally_defensible` / `prior_informed` | All 4 `gap_*` cells and `slope_m1_ame` `holds`; `slope_spline` (`w/w0 = 0.857`), `slope_le20` (`1.053`), `slope_evenfe` (`0.853`) include `0`, reach `delta`, and `w/w0 <= 1.5` -> `weakened_uncertain` | `weakened_uncertain` |
| `T1-04-C1` | separate / `stress_test` / `outcome_blind` | Both cells `infeasible` (`failed_diagnostics`: rebuild key gate) -> `indeterminate` | `indeterminate` |
| `T1-05-C2` | separate / `equally_defensible` / `outcome_blind` | Both cells identical to anchor (`0` Category A excluded), `lo > 0`, `b >= delta` | `holds` |
| `T1-05-C3` | separate / `equally_defensible` / `outcome_blind` | Identical to anchor (`0` Category A excluded), `lo > 0`, `b >= delta` | `holds` |
| `T1-06-C2` | core / `equally_defensible` / `outcome_blind` | `int_rating_simul`: `0.509 [-0.0011, 1.020]`, includes `0`, reaches `delta = 0.255`, `w/w0 = 1.098 <= 1.5` | `weakened_uncertain` |
| `T1-07-C3` | core / `correction` / `outcome_blind` | `diff_norm`: `0.130 [0.042, 0.218]`, `lo > 0`, `b >= delta = 0.065` | `holds` |
| `T1-08-C3` | separate / `equally_defensible` / `outcome_blind` | All 4 cells (`imm_self_{norm,perc}`, `imm_diff_{norm,perc}`) include `0`, reach `delta`, and `w/w0` in `[1.238, 1.405] <= 1.5` | `weakened_uncertain` |
| `T1-09-C2` | separate / `stress_test` / `outcome_blind` | `int_rating_choice_first`: `0.342 [-0.304, 0.989]`, includes `0`, reaches `delta = 0.255`, `w/w0 = 1.392 <= 1.5` | `weakened_uncertain` |
| `T1-09-C3` | separate / `stress_test` / `outcome_blind` | `ind_self_choice_last`: `0.181 [0.069, 0.294]`, `lo > 0`, `b >= delta = 0.078` | `holds` |

**Hand claim labels (core legs only):**
- **C1:** **Qualified** (`T1-01-C1` `holds`, `T1-02-C1` `indeterminate`, 4 `unresolved_threats`; neither core leg is `does_not_hold`, neither is a `correction`, and not all core legs are `indeterminate`).
- **C2:** **Qualified** (`T1-06-C2` `weakened_uncertain`, 2 `unresolved_threats`).
- **C3:** **Qualified** (`T1-07-C3` `holds`, 3 `unresolved_threats`).

## 7. Tickets, Post-Lock Candidates, Figures, Performance Evidence, and Cross-Checks

- **Commit-time audit of Tier 2 tickets and coding hashes:**
  - `T1-05` blind coding files (`coder2.txt` `03:06:43Z`, `coder1.txt` `03:06:46Z`) and `SHA256SUMS` (`03:07:21Z`) preceded `results/tier1/T1-05.json` (`03:31:54Z`).
  - `T2-01` & `T2-02` registered in commit `6113c70` (`03:07:21Z`) before `T2-01.json` / `T2-02.json` (`03:28:10Z`).
  - `T2-03` registered in commit `223470f` (`03:19:45Z`) before `T2-03.json` (`03:32:12Z`).
  - `T2-04` registered in commit `8678f99` (`03:30:16Z`) before post-workaround `T1-03.json` and `T2-04.json` (`03:34:51Z`).
- **Post-lock external candidates (`protocol/postlock_external_candidates.md`):** `PX-01` was handled solely as a post-lock Tier 2 triage entry in `protocol/tier2_tickets.md` ("Candidate review"), never promoted to Tier 1; its requested single-mediator and joint factorial binary-choice mediation models are already supplied by independently locked `T1-08`.
- **Figures against results (`analysis/05_figures/figures.R`):** Both `manuscript/figures/experience-slopes.png` and `manuscript/figures/indirect-effects.png` were visually inspected and verified against code and JSON results. Every plotted point and interval comes directly from completed Tier 1 JSONs (`T1-01`, `T1-02`, `T1-07`, `T1-08`), with accurate axis labels, natural-scale orientation in `indirect-effects.png` (percentage points = `100 ×` linear probability effect), and matching zero reference lines.
- **Equivalence evidence (`analysis/03_tier1/PERFORMANCE.md` and `pilot.R`):** Parallelism is restricted strictly to independent analysis units via `parallel::mclapply(mc.set.seed = FALSE)`, preserving serial execution and explicit `set.seed()` immediately before every `lavaan` bootstrap call; `pilot.R` confirmed exact `identical()` equality between uncached serial and cached parallel runs across all summaries and raw bootstrap draw matrices, plus exact `mc.R` endpoint reconstruction (`< 1e-10`). No locked setting was changed.
- **Shared-weakness audit of cross-checks:**
  - `T1-01` F1 backend check (`miceadds::glm.cluster` vs `stats::glm` + `sandwich::vcovCL`): both execute `stats::glm` and `sandwich::vcovCL(HC0, cadjust = TRUE)` internally, so this validates wrapper equivalence rather than independent GLM/sandwich implementations.
  - `T1-03` analytic delta method vs `marginaleffects::avg_predictions`: both share the same fitted cloglog coefficients (`max|eta diff| < 1e-8` across the scaled expanded design) and the same `Name`-clustered `vcovCL` matrix; the check independently verifies response-scale averaging and Jacobian differentiation (`max rel error 7.38e-9` after `T2-04`), not the upstream GLM/sandwich covariance.
  - `T1-06` `afex::aov_car` `F` vs `emmeans` contrast `t^2`: both operate on the same OLS factorial fit, checking contrast orientation and Type III alignment.
  - `T1-08` `lavaan` ML vs OLS checks: both solve normal-theory least squares on the saturated/recursive path equations, confirming path coding rather than validating the linear-probability distributional form.
  - `T1-07` `mc.R` jackknife vs `lavaan`: uses `lavaan`'s saved bootstrap draws, checking endpoint reconstruction (`< 1e-10`) and Monte Carlo stability across two independent seeds (`89126` and `2024`).

## 8. Assumptions Remaining Inside Each Reference Model

- **C1 (Study 1 discrete-time cloglog models — T1-01, T1-02, T1-03, T1-04):**
  - Exact name-and-state linkage without a person identity key (untested; surname changes can create false non-entry years).
  - General-election candidacy outcome conflates decision to run with party nomination and primary survival; no differential risk-pool exit/survival model.
  - No appointment dates or pre-1920 candidacy records (boundary timing bounded by `T1-04`/`T2-03`, not directly observed).
  - Unmeasured time-varying and state-varying confounders correlated with both gender and career stage (observational design; proportional complementary log-log hazards conditional on controls).
  - Single-change isolation: `T1-01` keeps `Name` clustering and the global quadratic; `T1-02` keeps shared office curves and the global quadratic; `T1-03` keeps `Name` clustering and shared office curves (the joint combination of office-specific curves plus state clustering was not run).
  - Absence statements ("no gap at higher experience", "no slope difference after year 9") remain untested because no informed equivalence margin exists.
- **C2 (Study 2 vignette experiment — T1-05, T1-06, T1-09):**
  - Hypothetical vignette manipulation (stated 3 vs. 12 years tenure) and stated intention outcome rather than real career decisions.
  - Measured (non-randomized) participant gender, so gender differences may reflect correlated traits or selection into MTurk.
  - Unverifiable upstream screening and repeat participation before the 430-row export (redacted IPs/coordinates, empty platform IDs, no recruitment log).
  - Homoscedastic normal linear model for the bounded 1–5 rating scale (anchored to the preregistered ANOVA; monotone transformations cannot remove a crossover/null-for-men interaction, and binary choice is checked separately).
  - Absence of a gender gap at high experience remains untested without an informed smallest effect of interest.
- **C3 (Study 2 simultaneous mediation — T1-05, T1-07, T1-08, T1-09):**
  - Sequential ignorability / no unmeasured mediator–outcome confounding: both expectation composites were measured, not manipulated, and correlated with each other and with choice.
  - Linear probability model (normal ML in `lavaan`) for binary `choice` and linear additive mediator effects (second-stage gender interactions were checked diagnostically in `T1-08` and found near zero, but nonlinear link functions were not core checks).
  - Contrast-code predictor in core check `T1-07` pools gender and experience differences (the preregistered factorial moderated-mediation estimand is reported separately in `T1-08`).
  - Shared Study 2 upstream exclusion, repeat-participation, and hypothetical-vignette limits; absence of an indirect effect via others' expectations remains untested without an equivalence margin.

AUDIT: PASS

---

## Step 7 Attempt 1 Recheck

Targeted recheck of the Step 4A-repair fix (`5a63130`) addressing the `results/tier1/T1-03.json:/pre_workaround` JSON key-set mismatch reported in `review/final_audit_attempt1.md`:

- **Diff scope (`git diff 60a835b 5a63130 -- analysis/ results/`):** Confirmed that ONLY lines 122–128 of `analysis/03_tier1/probabilities.R` changed (building `args` conditionally and calling `do.call(save_check, args)`). All data loading, statistical models, contrasts, gates, fallbacks, seeds, and `T2-04` workaround logic are strictly unchanged, and `results/tier1/T1-03.json` (`sha256: 42245a4c124ffbfd57b20999b6e0b8c26ae7df5680f1ba524d10a1efa286e303`), `results/tier2/T2-04.json` (`sha256: c1a5d434b00be29897ece8249281a614b841094d9ac65a38e29107a35f5878c3`), and `results/verdicts.json` (`sha256: af5bdb9de304bf766a1ef4c6bb17cfe68ff6e7ace6d61d68cbc683d361e82d74`) are byte-identical to release commit `60a835b`.
- **Key-emission verification (`probabilities.R` / `common.R` / `derivative.R`):** Confirmed by code inspection and isolated R 4.5.3 execution that on a clean initial `T1-03` run (`pre_workaround = NULL`, invoked from `analysis/03_tier1/field.R`), `args` omits `pre_workaround`, `workaround`, and `requires_step4b_audit` so only the 9 base keys (`id`, `execution_status`, `checks_sha256`, `seed`, `n_rows`, `cells`, `atmeans`, `models`, `primary_spline`) are written. On the post-workaround `T2-04` run (`analysis/04_tier2/derivative.R`), `pre_workaround`, `workaround: "T2-04"`, and `requires_step4b_audit: true` are written cleanly at top level while `pre_workaround` retains exactly those 9 base keys without pollution, matching deposited `results/tier1/T1-03.json`.
- **Contract and verdict checks:** `verdict_engine.py check-results --study .` passed (`Valid: T1-01, T1-02, T1-03, T1-04, T1-05, T1-06, T1-07, T1-08, T1-09`) and `verdict_engine.py verdicts --study . --check` passed (`Computed verdicts for wald-2024-ps`). Because all numbers and labels are identical, `review/judgements.json`, `review/verdicts.md`, and `results/verdicts.json` were left unchanged.

AUDIT: PASS
