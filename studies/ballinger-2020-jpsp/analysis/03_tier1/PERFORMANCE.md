# Stan performance on openclaw

The reference host has four cores and 15.5 GiB RAM. The Step 2 full-size synthetic benchmark projected 1,986 seconds of sampling and 147 seconds of bridge work for a pooled interaction fit, and 3,000 and 170 seconds for a multivariate random-slope fit. Those timings use four cores per fit. The grid below counts distinct seeded inputs, including the requested delivered-basis comparisons and reporting-only models.

## Synthetic pilots

The manual pilot used the Step 2 synthetic RDS files, four chains, 400 iterations including 200 warm-up, and ten normal bridge repetitions. Each ordinary fit used the brms-generated observation-level likelihood. Each compressed fit used the same parameters, priors, group effects and residual correlations. The compact calculation uses a QR decomposition of the joint design and response matrix within each study. Orthogonal rotation preserves the residual cross-product for every coefficient vector. The normalising constant and log determinant use the original observation count. Bridge sampling therefore sees the complete normalised density.

Compilation is cached by the Stan source digest. Generic response names, data-supplied predictor indices and data-supplied coefficient prior scales permit reuse across outcomes, priors and single-indicator assignments. Each full-fit worker uses two cores across four chains and across bridge evaluations. Two independent workers can run together. During synthetic compilation the first sixteen Study 4 fits and the corrected pooled threat alternative used one worker core each with four sequential chains. Every comparison reuses its unchanged null and any shared source draws. Source fits used only for equivalence skip marginal likelihood estimation. The checkpoints include the locked seed, actual inputs and implementation digest. Sampling interruptions resume the same specification.

Cold compilation took 69.94 seconds for the ordinary scalar null and 72.59 seconds for its compact equivalent. The pooled four-response interaction took 99.88 and 104.61 seconds, respectively. The compile column below includes preparing data and loading the existing DSO when available. Process-tree memory is peak proportional set size sampled every tenth of a second, including compiler children. Timings can include contention from another pilot. Writes below the clock resolution are recorded as zero.

| Synthetic unit | Likelihood | Rows | Compile/load (s) | Sample (s) | Post-process (s) | Write (s) | Peak GiB |
|---|---|---:|---:|---:|---:|---:|---:|
| null | ordinary | 56 | 1.42 | 2.18 | 1.04 | 0.005 | 2.23 |
| null | compressed | 56 | 1.35 | 2.17 | 1.07 | 0.000 | 1.34 |
| one | ordinary | 56 | 1.40 | 2.20 | 1.20 | 0.004 | 2.11 |
| one | compressed | 56 | 2.96 | 4.79 | 3.15 | 0.000 | 1.46 |
| prior_light | ordinary | 40 | 1.45 | 2.07 | 1.16 | 0.004 | 2.13 |
| prior_light | compressed | 40 | 1.55 | 3.11 | 1.53 | 0.000 | 1.36 |
| concerns | ordinary | 56 | 1.82 | 2.88 | 1.39 | 0.004 | 2.20 |
| concerns | compressed | 56 | 1.70 | 2.38 | 1.17 | 0.003 | 1.44 |
| aim_light | ordinary | 30 | 1.40 | 2.14 | 1.12 | 0.004 | 2.03 |
| aim_light | compressed | 30 | 1.44 | 2.30 | 1.14 | 0.001 | 1.43 |
| all_pair | ordinary | 40 | 95.00 | 3.04 | 3.38 | 0.007 | 3.88 |
| all_pair | compressed | 40 | 101.26 | 3.39 | 2.14 | 0.001 | 3.95 |
| documented | ordinary | 33 | 106.46 | 4.82 | 2.53 | 0.003 | 3.91 |
| documented | compressed | 33 | 96.35 | 4.22 | 2.55 | 0.001 | 3.89 |
| aim_heavy | ordinary | 40 | 3.31 | 3.20 | 2.13 | 0.004 | 2.39 |
| aim_heavy | compressed | 40 | 2.74 | 3.08 | 1.86 | 0.000 | 1.43 |
| status_mix | ordinary | 56 | 3.23 | 3.08 | 1.86 | 0.005 | 2.39 |
| status_mix | compressed | 56 | 2.82 | 3.18 | 1.85 | 0.000 | 1.56 |
| pool_one_slope | ordinary | 117 | 99.65 | 3.69 | 2.04 | 0.003 | 4.01 |
| pool_one_slope | compressed | 117 | 106.98 | 5.08 | 3.89 | 0.001 | 4.20 |
| pool_mod | ordinary | 177 | 3.05 | 14.96 | 2.50 | 0.004 | 1.97 |
| pool_mod | compressed | 177 | 3.23 | 8.66 | 3.31 | 0.000 | 1.64 |
| pool_slope | ordinary | 177 | 127.97 | 22.49 | 3.59 | 0.003 | 4.63 |
| pool_slope | compressed | 177 | 124.81 | 13.23 | 3.44 | 0.000 | 4.80 |
| pool_mix | ordinary | 177 | 3.30 | 16.53 | 3.12 | 0.004 | 1.83 |
| pool_mix | compressed | 177 | 3.50 | 8.13 | 2.59 | 0.001 | 1.51 |
| four | ordinary | 56 | 2.65 | 2.96 | 3.92 | 0.006 | 2.21 |
| four | compressed | 56 | 2.60 | 3.11 | 2.00 | 0.000 | 1.56 |
| three | ordinary | 30 | 100.81 | 3.96 | 2.18 | 0.004 | 3.87 |
| three | compressed | 30 | 107.56 | 3.38 | 1.95 | 0.001 | 3.90 |
| pool_one | ordinary | 147 | 89.64 | 3.68 | 2.18 | 0.004 | 3.90 |
| pool_one | compressed | 147 | 101.49 | 3.71 | 1.93 | 0.000 | 3.90 |

<details>
<summary>Peak memory by phase (GiB)</summary>

A dash marks phases that finished between memory samples.

| Synthetic unit | Likelihood | Compile/load | Sample | Post-process | Write |
|---|---|---:|---:|---:|---:|
| null | ordinary | 0.52 | 2.23 | 0.84 | — |
| null | compressed | 0.52 | 1.34 | 0.83 | — |
| one | ordinary | 0.50 | 2.11 | 0.83 | — |
| one | compressed | 0.54 | 1.46 | 0.86 | — |
| prior_light | ordinary | 0.52 | 2.13 | 0.82 | — |
| prior_light | compressed | 0.51 | 1.36 | 0.82 | — |
| concerns | ordinary | 0.50 | 2.20 | 0.83 | — |
| concerns | compressed | 0.53 | 1.44 | 0.86 | — |
| aim_light | ordinary | 0.52 | 2.03 | 0.82 | — |
| aim_light | compressed | 0.51 | 1.43 | 0.82 | — |
| all_pair | ordinary | 3.88 | 2.88 | 1.23 | — |
| all_pair | compressed | 3.95 | 1.88 | 1.26 | — |
| documented | ordinary | 3.91 | 2.78 | 1.17 | — |
| documented | compressed | 3.89 | 2.00 | 1.17 | — |
| aim_heavy | ordinary | 0.55 | 2.39 | 0.98 | — |
| aim_heavy | compressed | 0.54 | 1.43 | 0.95 | — |
| status_mix | ordinary | 0.56 | 2.39 | 0.92 | — |
| status_mix | compressed | 0.54 | 1.56 | 0.95 | — |
| pool_one_slope | ordinary | 4.01 | 2.92 | 1.26 | — |
| pool_one_slope | compressed | 4.20 | 2.07 | 1.42 | — |
| pool_mod | ordinary | 0.57 | 1.97 | 1.04 | — |
| pool_mod | compressed | 0.56 | 1.64 | 1.08 | — |
| pool_slope | ordinary | 4.63 | 1.97 | 1.47 | — |
| pool_slope | compressed | 4.80 | 2.06 | 1.52 | — |
| pool_mix | ordinary | 0.55 | 1.83 | 1.05 | — |
| pool_mix | compressed | 1.06 | 1.51 | 1.06 | — |
| four | ordinary | 0.56 | 2.21 | 0.93 | — |
| four | compressed | 0.54 | 1.56 | 0.95 | — |
| three | ordinary | 3.87 | 2.52 | 1.30 | — |
| three | compressed | 3.90 | 1.92 | 1.24 | — |
| pool_one | ordinary | 3.90 | 2.56 | 1.28 | — |
| pool_one | compressed | 3.90 | 1.95 | 1.32 | — |

</details>

T1-01 spans the scalar null and pooled interaction. T1-02 spans the Study 5 scalar null and pooled interaction. T1-04 spans the Study 4 status comparison and the pooled mixture/interaction models. T1-05 spans the single- and four-response random-slope models. T1-07 spans the documented two-arm subset and all-participant pair. T1-08 includes the pilot-study inclusion outcome and Study 6 multivariate AIM fit. T1-09 compares scalar bias and concern fits. T1-06 uses closed-form and REML analyses. T1-03 reads existing draws, with no additional sampling or bridge estimation.

The synthetic T1-03 timings give the number of indicators, draws per indicator, post-processing seconds and write seconds. The process used 1.20 GiB maximum resident memory including both source fits.

- one 1 800 0.024 0 
- pool_mod 4 800 0.073 0.004 

## Numerical agreement

For each unit the ordinary and compact programs evaluate eight identical unconstrained parameter vectors. The first two differences include prior, transformation and Gaussian normalisation terms. The posterior column reports the largest absolute coefficient-mean difference in combined Monte Carlo standard errors across coefficients and intercepts. Bridge gaps are absolute differences between median log marginal likelihoods on these short pilots.

| Unit | Max log-density difference | Max gradient difference | Max posterior difference (MCSE) | Log bridge gap |
|---|---:|---:|---:|---:|
| null | 2.3e-13 | 8e-13 | 0.34 | 0.005 |
| one | 2.3e-13 | 5.7e-13 | 0.23 | 0.005 |
| prior_light | 1.4e-14 | 1.4e-14 | 0.00 | 0.000 |
| concerns | 2.8e-14 | 5.7e-14 | 0.66 | 0.000 |
| aim_light | 1.4e-14 | 2.1e-14 | 0.21 | 0.013 |
| all_pair | 5.7e-14 | 7.1e-14 | 1.79 | 0.018 |
| documented | 5.7e-14 | 4.3e-14 | 2.42 | 0.004 |
| aim_heavy | 5.7e-14 | 7.1e-14 | 1.79 | 0.021 |
| status_mix | 1.1e-13 | 1.4e-13 | 1.80 | 0.031 |
| pool_one_slope | 1.1e-13 | 2.3e-13 | 0.30 | 0.081 |
| pool_mod | 1.4e-12 | 6.8e-13 | 1.60 | 0.083 |
| pool_slope | 4.5e-13 | 6.3e-13 | 0.93 | 0.277 |
| pool_mix | 1.1e-12 | 1.3e-12 | 1.68 | 0.363 |
| four | 2.3e-13 | 2e-13 | 1.10 | 0.060 |
| three | 2.8e-14 | 2.8e-14 | 3.10 | 0.046 |
| pool_one | 5.7e-14 | 1.1e-13 | 0.00 | 0.000 |

The paired bridge check reuses the same ordinary posterior draws, normal proposals and bridge seed, changing only the evaluator of the normalised log density. Each row gives the largest absolute difference across all ten corresponding log marginal likelihoods. This isolates the likelihood calculation from differences between finite MCMC samples.

| Paired synthetic unit | Maximum absolute difference |
|---|---:|
| pool_mod | 2.3e-13 |
| pool_mix | 2.3e-13 |
| pool_slope | 2.3e-13 |

## Reporting-only seed assignments

For delivered-basis sensitivity fits without a separately numbered seed, the run reuses the corrected-basis seed for the same comparison. The reported narrower-prior concerns alternative uses the first unassigned T1-09 index, 20260905. The deciding fits use the locked script seeds and replacement rule.

## Full-run projection

Before starting empirical T1-01 fits, the scalar and four-response interaction pilots bounded a simple scheduling estimate. Using 5 to 12 seconds per short fit for sampling plus post-processing, 48 distinct primary fits, a factor of 25 for the iteration count, and two concurrent units gives approximately 0.8 to 2.0 hours for T1-01 before cold compilation and fallbacks. The detailed schedule below uses additional shape-specific pilots.

Hours below use the measured compressed sample and post-processing time multiplied by 25 for 10,000 iterations, divided across two concurrent independent fits. Compilation and output are additional. Sample and bridge setup costs are included in the scaled quantity. Full-size geometry, convergence-triggered refits and warp-3 costs introduce uncertainty. The earlier full-size benchmark put the F1 sampling cost for pooled intercept models near four times primary sampling. Only completed fits determine the registered gates.

| Check | Additional distinct fitted inputs | Projected primary hours |
|---|---:|---:|
| T1-01 | 48 | 1.28 |
| T1-02 | 63 | 1.71 |
| T1-03 | 4 | 0.10 |
| T1-04 | 40 | 1.25 |
| T1-05 | 12 | 0.48 |
| T1-07 | 14 | 0.25 |
| T1-08 | 18 | 0.36 |
| T1-09 | 5 | 0.11 |

Manual measurement scripts are pilot.R, pilot_memory.py, pilot_draws.R, pilot_bridge.R and performance.R under analysis/03_tier1. Their scratch outputs are under the ignored checkpoints directory.
