# Analysis environment

The article's Reporting Summary records Stata 14.2 for the analyses and Excel for the mini-meta-analysis workbook. The pipeline declares `original_lang: stata` and `translated: true`. The analysis runtime is R 4.6.1. `renv.lock` pins the dependency closure from the Posit Package Manager Ubuntu Noble snapshot dated 2026-08-01. The snapshot matches the R 4.6 series used on the reference host. The authors supply no R versions because the source analyses were in Stata.

- `haven` reads the Stata files while preserving their variable and value labels. `readxl` reads the publisher workbook. Its cells serve as reference inputs and outputs. The workbook calculations can be translated into R.
- Base R and `emmeans` cover regression contrasts and pairwise comparisons. `lme4`, `MASS`, and `glmmTMB` supply mixed-effects and count-model tools. `metafor` supplies meta-analysis tools. A translation can implement the released linear KHB residualisation and decomposition in base R and use the pinned count-model tools for the corresponding nonlinear specifications.
- `sandwich`, `clubSandwich`, `lmtest`, and `boot` cover covariance estimators, inference diagnostics, and resampling for planned checks. `jsonlite` supports machine-readable results. The lockfile and `packages.json` list exact versions.

## Host prerequisites

The verified host is Ubuntu 24.04.4 LTS x86-64 with glibc 2.39 and R 4.6.1 at `/usr/bin/R` and `/usr/bin/Rscript`. Use Bash and HTTPS access to the snapshot. R needs its standard and recommended library, plus the host shared libraries used by the Linux binary packages. Restore used snapshot binaries on this host.

| Tool or backend | Reference path | Reference version |
| --- | --- | --- |
| C, C++, and Fortran toolchains for source builds | `/usr/bin/x86_64-linux-gnu-gcc`, `/usr/bin/x86_64-linux-gnu-g++`, `/usr/bin/x86_64-linux-gnu-gfortran` | GCC 13.3.0 |
| GNU Make | `/usr/bin/make` | 4.3 |
| CMake for source builds | `/usr/bin/cmake` | 3.28.3 |
| pkg-config for source builds | `/usr/bin/pkg-config` | 1.8.1 |
| BLAS and LAPACK | `/usr/lib/x86_64-linux-gnu/openblas-pthread/` (R's BLAS and LAPACK backend) | OpenBLAS 0.3.26 |
| Template Model Builder | `env/renv/library/TMB/libs/TMB.so` | TMB 1.9.23 |
| Nonlinear optimiser | `env/renv/library/nloptr/libs/nloptr.so` | nloptr 2.2.1 with bundled NLopt in the snapshot binary |

Source builds of the locked dependencies also use the corresponding development headers, including zlib for haven.

## Restore and run

From the study root, run `bash env/restore.sh`. The script bootstraps the locked version of renv when needed. Run analysis scripts from the study root with this prefix.

```sh
R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library" Rscript --vanilla
```

## Cold restore verification

Started with an absent `env/renv/library`, an empty temporary `RENV_PATHS_ROOT`, and `RENV_CONFIG_CACHE_ENABLED=FALSE`. Restore installed 85 packages. Four pinned recommended packages resolved to the same versions in R's own library. All 89 locked namespaces loaded at their pinned versions in the parent R process and a fresh PSOCK R worker, with only the project and R standard libraries on `.libPaths()`. Smoke checks used an invented two-row Stata round trip, parsed a random-effects formula, evaluated negative-binomial variance functions, and computed a mean-difference input from invented summary data. No model was fit during verification. All dependencies come from the pinned CRAN snapshot.
