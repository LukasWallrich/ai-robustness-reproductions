# Analysis environment

R 4.6.1 on Ubuntu 24.04 (Noble), x86-64, is the verified runtime. Run these commands from the study root.

```sh
bash env/restore.sh
R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library" Rscript --vanilla
```

Append a script path and its arguments to the second command. Restoration needs Bash, R with its recommended packages, HTTPS access to Posit Package Manager, and write access to `env/renv/library`. For R package source builds, the verified host has GCC, G++, and GNU Fortran 13.3.0 at `/usr/bin/gcc`, `/usr/bin/g++`, and `/usr/bin/gfortran`, GNU Make 4.3 at `/usr/bin/make`, and CMake 3.28.3 at `/usr/bin/cmake`. R and Rscript are at `/usr/bin/R` and `/usr/bin/Rscript`. R links against the pthread OpenBLAS 0.3.26 BLAS/LAPACK backend under `/usr/lib/x86_64-linux-gnu/openblas-pthread/`. The pinned `nloptr` source bundles NLopt 2.10.0, and the installed binary has no shared NLopt dependency. The verified `stringi` binary links to system ICU 74.2 under `/usr/lib/x86_64-linux-gnu/`. Ubuntu Noble x86-64 uses Posit's matching binary repository where available and uses source packages where needed.

The OSF release contains data and coding sheets. The paper describes mixed models and PROCESS 4.0 mediation (ordinary least squares and logistic paths with bootstrap intervals). The analysis will use independent R implementations from those descriptions. No author R environment was released. The 2026-12-01 Posit CRAN snapshot pins packages compatible with the host's R 4.6.1 and the planned recoding tooling, using current releases in that snapshot:

| Purpose | Packages |
| --- | --- |
| Excel cell and sheet import, data preparation | `readxl`, `dplyr`, `tidyr` |
| Mixed models, degrees of freedom, contrasts | `lme4`, `lmerTest`, `nlme`, `emmeans`, `pbkrtest` |
| OLS/logistic paths and nonparametric resampling | R `stats`, `boot`, R `parallel` |
| Candidate robustness analyses | `clubSandwich` (cluster-robust inference), `geepack` (GEE), `ordinal` and `nnet` (ordinal and nominal models), `lavaan` (path analysis) |
| Restoration and machine-readable outputs | `renv`, `jsonlite` |

The lock and package manifest contain the full required dependency closure. Every external package is available in the dated CRAN snapshot. No archived or GitHub-only helpers are required. R ships several of the locked recommended packages at the same versions, which the verification accepts from R's own library. User and site libraries are isolated.

Cold verification used an empty analysis library, an empty temporary `RENV_PATHS_ROOT`, and `RENV_CONFIG_CACHE_ENABLED=FALSE`. All 81 pinned versions loaded in the main process and in an independent PSOCK child started with `--vanilla`.
