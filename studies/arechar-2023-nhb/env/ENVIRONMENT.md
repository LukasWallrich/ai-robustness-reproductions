# Analysis environment

`state/pipeline.json` records a translated Stata anchor. The paper (p. 1511) reports Stata 15 for the original analyses alongside R 3.6.1 and RStudio 2022.07.0+548. The release supplies the core Stata specifications and a separate R notebook and helpers for crowd AUC. The production translation targets **R 4.6.1** on Linux. It can read the released CSV directly. The old Stata installation, RStudio and Excel are unnecessary for this runtime.

The lock pins the 1 December 2026 Posit Package Manager CRAN snapshot for the target runtime, with selected R-recommended packages pinned to the distribution bundled with R 4.6.1. The snapshot provides binaries matching the host and its package ABI. It does not represent the versions on the authors’ machines. The release did not supply an R package lock or session record.

| Task | Pinned packages |
| --- | --- |
| Read the released CSV and handle Stata files where needed | `readr`, `haven` |
| Recode and reshape inputs | `dplyr`, `tidyr`, `purrr` |
| Regression, two-way clustered covariance and small-sample alternatives | `fixest`, `sandwich`, `clubSandwich` |
| Random-effects pooling and sensitivity models | `metafor`, `lme4`, `ordinal` |
| Crowd resampling and ROC summaries | `purrr`, `foreach`, `doParallel`, `pROC`, `AUC`, `cvAUC`, `plyr` |
| Figures and machine-readable outputs | `ggplot2`, `jsonlite` |

The analysis pins support translation. The screened source is for inspection and still refers to author-side paths and ancillary imports for unused helper branches or formatted rendering. The manuscript environment lives separately under `env/render/`.

## Host and restore

The verified host was Ubuntu 24.04.4 LTS (Noble), x86-64, with glibc 2.39. Use Bash, a network connection to the snapshot, and R 4.6.1. The restore uses the Noble binary repository on that platform and bootstraps `renv` from the pinned source tarball. On this host R lives in `/usr/lib/R` with `/usr/bin/Rscript`. R’s configured compilers are `/usr/bin/x86_64-linux-gnu-gcc`, `/usr/bin/x86_64-linux-gnu-g++` and `/usr/bin/x86_64-linux-gnu-gfortran`, all GCC 13.3.0. Make is GNU Make 4.3 at `/usr/bin/make`. The host has CMake 3.28.3 at `/usr/bin/cmake` for source builds that need it. R reports OpenBLAS 0.3.26 for BLAS and LAPACK, backed by `/usr/lib/x86_64-linux-gnu/openblas-pthread/libblas.so.3` and `/usr/lib/x86_64-linux-gnu/openblas-pthread/libopenblasp-r0.3.26.so`. The lock includes the `nloptr` optimisation backend used by `lme4`.

From the study root, restore the analysis library with `bash env/restore.sh`. Run a study script with this exact prefix followed by its path and arguments.

```bash
R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library" Rscript --vanilla
```

On 11 December 2026 the restore succeeded from an absent analysis library, an empty temporary `RENV_PATHS_ROOT` and `RENV_CONFIG_CACHE_ENABLED=FALSE`. It checked that each of the 85 packages matched the lock and loaded from the isolated library or R’s recommended library. Both the main R process and a clean PSOCK child round-tripped a labelled synthetic Stata file and exercised the older `plyr::rdply`, `AUC::roc` / `AUC::auc` and `cvAUC::cvAUC` helpers on small synthetic inputs. No study model was fitted.
