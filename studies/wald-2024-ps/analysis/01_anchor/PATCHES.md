# Native anchor

Run `bash analysis/01_anchor/run.sh` from the study root. The pipeline selects native R. The analysis lock uses R 4.5.3 and `env/renv/library`. The runner stages the notebooks in temporary study directories and links their expected `data/` paths to the working copies in `data/raw/`. The first log records that Study 1 completed, Study 2 stopped at the clipboard call in original lines 219–220, and the shell could not find Stata. The replay writes study-specific logs and `results/repro_anchor.json`.

## Execution-only patch

Study 1 R notebook and the Stata do-file have no changed lines.

The Study 2 working copy is regenerated under `analysis/01_anchor/checkpoints/`. The runner inserts the following two lines after original line 30, `library(bwrappers)`.

```r
wrap.t.ind <- anchor_without_clipboard(bwrappers::wrap.t.ind)
wrap.chi <- anchor_without_clipboard(bwrappers::wrap.chi)
```

The two cloned helpers use the original function bodies and package environment. A child environment replaces their clipboard write with a no-op. Their tests, numerical output and standard-output reporting still execute. The original line 486, the mediation fit, is preceded by one seed line.

```r
set.seed(anchor_bootstrap_seed)
```

The runner supplies seed 20261215 and records the RNG and lavaan's internal bootstrap seed. It enables capture of notebook warnings without altering source chunk options. All other notebook lines are unchanged.

## Target extraction

- Study 1 Table 2 comes from the authors' `miceadds::glm.cluster` fit and clustered covariance matrix. Study 1 counts follow the notebook's distinct-name convention. The Table A1 estimates are exported before the presentation-only rounding. Its significance targets use the two-sided p-value computed from the authors' rounded t statistic and person-year degrees of freedom. The prose cutoffs use the first breakpoint in the notebook's displayed p-value series. Table stars are represented by their underlying p-values.
- The Figure 2 bounds are the observed integer years in the third bin of the authors' `cut` rule. For Figure 3, the notebook regenerates the plot from the authors' stored Stata margins and retains those crossover and interval-overlap diagnostics. The seven Figure 3 targets use the recomputed margins from the auxiliary script. The paper treats overlap of the individual 95% intervals as a graphical indication of significance, and the released script supplies no direct gender-contrast test. The prose uses the descriptive crossover to discuss substantive equality without an equivalence margin. The accompanying Stata output document also describes significant differences through four years, while the stored intervals remain disjoint through five.
- Study 2 ANOVAs, `emmeans` comparisons and standardized effects retain the original type III test and common model residual scale. Contrast signs follow the notebook's order, including men minus women, high minus low and the other three cells minus low-experience women for the Welch comparisons. Binary factorial coefficients use the original treatment references (high experience and men). Unrounded means and SDs use the cells and arithmetic from the notebook. The `bwrappers` output uses a Welch t-test and pooled-SD Cohen's d for the focal continuous contrasts. The JSON exposes both directly from the same inputs and functions.
- The mediation fit retains lavaan's ML linear path model with the observed 0/1 outcome, two simultaneous mediators, and their residual covariance. Its normal bootstrap confidence limits, bootstrap SEs, z statistics and p-values are taken from `parameterEstimates`. Monte Carlo error for the limits, z and p is estimated from twenty disjoint batches of the same bootstrap draws, with no extra fits. The point estimates have zero Monte Carlo error because bootstrap draws only determine uncertainty. The diagnostics record bootstrap failures and inadmissible draws separately from convergence of the fitted model.
- The intake availability assessment identifies no separately exempted analytic dataset. The locked `intake/prior_knowledge.md` was retained.

## Translation & Software Mapping (Figure 3 auxiliary Stata script)

The runner invokes the R translation in `figure3.R` when the Stata executable is unavailable. The translation uses R 4.5.3 and the packages in `env/renv/library`. Both primary notebooks execute in R, so the anchor remains `native` with `original_lang` set to `r`.

| Line | Released Stata step | R mapping |
| --- | --- | --- |
| 1 | `use gender_study1_cleaned_data.dta` | Load `data/raw/gender_study1_cleaned_data.dta` with `haven::read_dta()`. |
| 2 | Blank | No operation. |
| 3 | `encode (Name), gen (id)` | Assign integer codes starting at 1 in radix-sorted string order. Rows sharing a name share a cluster. |
| 4 | `encode State, gen (Stateid)` | Assign state codes in the same order. The lowest state code (Alabama) is the treatment reference. |
| 5 | Blank | No operation. |
| 6 | `cloglog ..., cluster (id)` | Fit the binomial complementary log-log model with `stats::glm()`, both gender-by-experience interactions, all original controls and `factor(Stateid)`. Use `sandwich::vcovCL(fit, cluster = ~ id, type = "HC0", cadjust = TRUE)`. |
| 7 | Blank | No operation. |
| 8 | `margins, at(TotalYearsServiceNoEBLD = (1(1)22) Gender = (0 1)) atmeans` | Evaluate both genders at each year from 1 through 22. Apply the inverse cloglog link and compute delta-method standard errors and pointwise 95% normal intervals. |
| 9 | `marginsplot` | Draw both series and their pointwise intervals in a temporary PDF. Pass years 1–20 to `figure3_summary()` for the seven paper targets. |

The model uses 25,646 rows and 6,439 name clusters. The margins start at the estimation-sample means of the fitted design columns, including the state indicator proportions. At each grid point, the five terms involving gender or experience are set to `g`, `e`, `e^2`, `g*e`, and `g*e^2`. For linear predictor `eta`, the probability is `1 - exp(-exp(eta))` and the gradient is the design row multiplied by `exp(eta - exp(eta))`. The interval is the probability plus or minus `qnorm(0.975)` times the delta-method standard error. Across all 44 points, an independent `marginaleffects::predictions(type = "response")` check agreed within 3.2e-9 on the probability scale for the estimates, standard errors and interval limits. [Stata margins manual](https://www.stata.com/manuals/rmargins.pdf)

The requested R covariance uses the GLM expected-information matrix and the `G/(G-1)` cluster multiplier. Stata documents an observed likelihood Hessian for its maximum-likelihood sandwich. Substituting the observed Hessian in a check on the same fit changed the probability-scale standard errors by at most 0.000105 and yielded the same seven target years. The exported margins use the requested R covariance and are stored at full precision in `diagnostics.figure3_translated_output.margins_pct`. They are computed from the released `.dta`. [Stata cloglog manual](https://www.stata.com/manuals/rcloglog.pdf) · [Stata robust variance manual](https://www.stata.com/manuals/p_robust.pdf)

## Substantive code-correctness assessment

**Runtime and dependencies.** The analysis library follows the study's lock, which already documents package bit-rot and historical version substitutions. A headless clipboard failure affects Study 2 reporting. Stata is unavailable on this host. The runner can use a native Stata executable supplied through `WALD_STATA`, and the margins-table reader was checked against the archived output format.

**Third-party software.** The observed clipboard dependency is an execution constraint of the reporting backend. No numerical third-party bug was established.

**Author code.** Study 1 implements the stated eligible-office, event, incumbency, early-bird/lame-duck, missing-gender and first-run restrictions in the code that builds the person-year sample. Prior candidacies are looked up by normalized name within state. Observations are collapsed by name and state, and the fitted covariance clusters by normalized name alone. Table A1 refers to coefficients and covariance entries by position and uses the authors' early test-statistic rounding. The race-code assignment at original line 249 produces a replacement-length warning when a person-state has multiple distinct values. The main model does not include this variable. At line 922, `na.rm = TRUE` creates a separate summary variable instead of removing missing values inside the incumbent sums. At lines 939–940 the age assignment clears all available male ages, as used by the notebook's women-only age analyses. These lines were retained.

In Study 2 the executable exclusions are `Finished == 1`, `Status == 0`, nonmissing age and exclusion of code 2 for gender. The notebook does not separately apply the paper's recruitment, attention/comprehension, or free-text criteria. Recruitment and survey routing occur upstream, and the audit lacks a person-level free-text exclusion log and the identifiers for repeating the original IP duplicate check. The notebook labels raw gender 0 as female and 1 as male before setting the male reference. All expectation items point in the same direction, and the notebook averages the four self items and five other items with no reverse scoring. The retained response IDs and the four- and five-item scores agree with the released cleaned CSV. The notebook fits the reported factorial and focal comparisons. The published mediation identifies the outcome as binary, and the released estimator treats the 0/1 response as numeric on a linear scale.
