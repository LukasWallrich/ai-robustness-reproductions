# Native R anchor

Run `bash analysis/01_anchor/run.sh` from the study root after restoring the library described in [env/ENVIRONMENT.md](../../env/ENVIRONMENT.md). The runner executes in R 4.6.1 with the study's isolated library and one OpenBLAS thread. It resumes completed fits from local checkpoints and retains warnings across restarts. The optional stage arguments are `s1`, `s2`, `s3`, `s4`, `s5`, `s6`, and `meta`. `ANCHOR_FIT=0` runs the sample-flow and deterministic portions.

The [complete first-run log](first_run.log) records all 15 unmodified sources attempted in the pinned environment before preparing patches. Each stopped at an unavailable author-specific Dropbox input path or helper path. The line inventory below lists every line changed by [prepare.py](prepare.py) in the local runner copies. Empirical inputs resolve to `data/raw/`. Workspace and CSV outputs resolve to the local checkpoints directory. The power helper resolves to the pinned installation.

[run.R](run.R) evaluates the patched source expressions for the registered targets in source order. It logs isolated expression errors and continues to later expressions, as when running sections interactively. The dispatch skips unrelated Stan fits, fit summaries, trace plots, out-of-scope analyses, and workspace saves. The registered `brm()` calls retain the author formulas, data arguments, priors, iterations, chain counts, controls and seed arguments. The first run includes the auxiliary and supplemental scripts. The focal rerun uses the main Study 6 script for Table S36's colorblind versus multicultural contrast. It uses freshly generated draws, with local checkpoints from the same raw-data execution.

Bridge-sampling output uses the two default `brms::bridge_sampler()` calls in the order specified by the author `bayes_factor()` expression. The two bridge objects yield both the BF01 and the approximate numerical error, calculated by propagating the reported coefficients of variation for the ratio. The runner supplies recorded R seeds at session start, before Stan fits, and for bridge sampling because the source did not fix these separately. Posterior summaries use the same mean, SD and equal-tailed quantiles as `summary(brmsfit)`. The manuscript labels the interval endpoints as HDIs. The source summaries use equal-tailed intervals and the released scripts provide no separate posterior HDI extraction for these rows. MCSEs are calculated for each reported mean, SD and quantile. The export flags convergence when the largest rank-normalized split R-hat is at most 1.01, the smallest bulk and tail effective sample sizes are each at least 400, and the fit has zero divergences. For Bayes factors, the flag covers both fits.

[descriptives.R](descriptives.R) extracts coefficients from the actual author linear fits and uses the author model frames for the Welch and Tukey comparisons. Study 4's `effsize::cohen.d()` magnitude is on the paper's scale. The scripts supply the Study 5 and 6 Tukey comparisons but omit their pairwise Cohen's d. The exporter calculates the absolute mean difference divided by the pooled two-group SD for those paper targets. The Study 6 Methods count is the pre-exclusion size of the named two-condition subset. The meta-analysis total starts from the seven combined input worksheets. The Table 9 and 10 counts use rows observed on the named response and the predictors from its model. Row flow gives the number after the race filter and the joint complete-case sample sizes from the fitted models.

## Substantive code-correctness assessment

### Runtime and dependency behavior

The released scripts use native R. The runtime pins the compatible toolchain and dependencies described in [env/ENVIRONMENT.md](../../env/ENVIRONMENT.md). Under the pinned brms, `save_all_pars` still works and gives a deprecation warning. The multivariate Gaussian fits still default to correlated residuals and warn that this default may change in a later brms release. The runner preserves the source defaults. Some source seeds exceed the range of a signed R integer. The runner retains the supplied value and records the actual chain seeds from RStan, whose fallback can draw a seed from the R session when integer conversion fails.

### Third-party software bugs

The first run established author-specific path failures. During the patched rerun, the runner's shared cache of compiled Stan objects caused RStan to fail when initializing the module pointer for two Study 4 fits. The runner now lets RStan manage compilation and checkpoints the completed fits. The pointer failure concerns module loading. The observed failures provide no evidence of a third-party statistical implementation bug.

### Author scripts and stated methods

- Study 1 filters the workbook for White respondents in years 2008 onward. The workbook has no separate Hispanic-origin column, so the anchor gives the actual script's White sample. The script codes hiring-preference support from 1 to 4 and perceived harm to Whites from 1 to 3, with higher values indicating more support and more perceived harm, respectively. It treats nonresponses as missing, standardizes each outcome on the filtered sample, and fits the stated linear and quadratic regressions with year centered at 2008. The two preliminary missingness tests at lines 40 and 66 use `Year_c` before the author initializes it at line 90. The runner logs both errors and reaches the independent regressions.
- Study 2's homogeneity checks at lines 60–93 reference `Diversity.f` before its first assignment at line 100. The Bayesian calls later use the numeric coding defined at lines 120–122. Study 3 filters on `MC2_Check`, `MC3_Check`, `MC4_Check` and `Attention_1` before model fitting. Study 4 applies its recorded race filter and pools across both status-threat conditions in the main policy comparison, subject to model-wise missingness.
- Study 5 creates `WR5_CBMC` at line 47 before the race and `Master_Outlier` filters at lines 71 and 92. The Bayesian comparisons receive all 183 rows from the earlier subset. The manipulation checks use the 327-row parent frame, whose colorblind and multicultural conditions contain 169 rows. Study 6 similarly creates `WR6_MCEMC` at line 53 before the race and outlier filters at lines 82 and 103. The Bayesian comparisons receive all 160 rows from that subset. The filtered parent frame contains 277 rows, including 145 in the two conditions. The focal supplemental colorblind versus multicultural comparison in Study 6 is also given its pre-filter subset of 159 rows, compared with 138 rows in the filtered parent frame. The pre-filter subset assignments leave the stated exclusions unapplied in those Bayesian comparisons.
- Studies 2–6 pass supplied scale columns to the models, including `ZBelong_r` and `ZGPE_r`. Across nine available study-by-measure pairs, every jointly observed original and reversed score sums to 8 within one millionth. Across 19 pairs of raw and standardized threat-score columns, the correlation is 1 to eight significant digits. These checks verify the direction of the supplied transformations. The scripts consume precomputed composites. Their item selection and missing-item rules would require separate scoring code. Study 6 also refers to an absent unstandardized `NegEmot` column in ancillary diagnostics. The fitted response uses `ZNegEmot`.
- The pooled script combines seven supplied study worksheets into 1,998 rows before applying `Race == 8`, which leaves 1,974. The pooled script does not apply the individual-study quality exclusions. The race-filtered Study 3, 5 and 6 worksheets retain 37, 30 and 46 rows, respectively, with `Master_Outlier == 1`. The coworker-race model receives all 258 rows from Study 3, plus 199 from Study 2. The pooled models use study random intercepts, the source's contrast-specific and moderator-specific subsets, and the standardized scores supplied in the worksheets.
- In the pooled main contrast, 1,417 rows have data on bias expectations, belonging and negative affect. Performance expectations are observed for 1,354 rows. The multivariate fit applies joint listwise deletion, so its coefficients for all four outcomes use the common sample of 1,354 rows.

The intake identifies no exempted empirical dataset for the registered target set. Unfinished calculations are recorded with `cause_code: pending`. The locked [prior-knowledge note](../../intake/prior_knowledge.md) already exists.

## Changed source lines

Line numbers refer to the untouched OSF scripts in `original/Data and Analysis Scripts/`. The replacement paths retain the original basenames.

| Runner | Raw input | Helper path | Local output or intermediate path |
| --- | --- | --- | --- |
| Meta-Analysis | 24, 25, 26, 27, 28, 29, 30, 1786, 1813, 1814, 1815, 1816, 1817, 1818, 1819 | — | 1835 |
| Meta-Analysis (Cleaning Script) | 10, 11, 12, 13, 14, 15, 16 | — | 81 |
| Meta-Analysis (ICCs) | 11, 12, 13, 14, 15, 16, 17 | — | — |
| Power Analyses | — | 7, 27, 133, 240, 346, 452, 558, 665, 771, 877, 984, 1091, 1198, 1294, 1306 | 83, 106, 189, 212, 296, 319, 402, 425, 508, 531, 614, 637, 721, 744, 827, 850, 933, 956, 1040, 1063, 1147, 1170, 1254, 1277, 1362, 1385, 1407 |
| Study 1 | 17 | — | 297 |
| Study 2 | 19 | — | 635 |
| Study 3 | 19 | — | 596 |
| Study 3 (Supplemental Analysis Script) | 19 | — | 521 |
| Study 4 | 23 | — | 667 |
| Study 5 | 23 | — | 1062 |
| Study 5 (Supplemental Analysis Script) | 23 | — | 999 |
| Study 6 | 23 | — | 673 |
| Study 6 (Supplemental Analysis Script) | 23 | — | 633, 638 |
| Study 6p | 23 | — | 753 |
| Study 7 | 23 | — | 887 |
