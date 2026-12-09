# Execution profile

The locked checks use fixed-effects least squares, Poisson pseudo-maximum likelihood, analytic covariance matrices and linear contrasts. They draw no samples and perform no resampling or simulation. Poisson iteration is deterministic. The stochastic pilot requirement does not apply to any of the nine checks.

The study runner uses the pinned R library on the host recorded in `state/pipeline.json`. It reads each of the three analysis panels once per tier and reuses fitted coefficients for contrasts, cluster changes and spatial covariance matrices on common rows. A spatial comparison with incomplete coordinates refits on located rows. Each completed check has its own result file. To resume an interrupted check, pass its locked identifier to `analysis/03_tier1/run.R` with the R prefix in `env/ENVIRONMENT.md`.

The pre-lock synthetic execution and timing records are in `review/step2_synthetic/`. These records are separate from the study-data results.
