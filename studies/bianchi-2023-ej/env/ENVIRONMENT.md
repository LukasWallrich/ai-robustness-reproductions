# Analysis environment

The original release uses **Stata 17**, with SSC add-ons dated 26 October 2022 and separately installed spatial HAC routines (replication README, “Computational requirements”). The study state specifies a **Stata-to-R translation**. Run the translation with **R 4.6.1** from the study root.

```sh
bash env/restore.sh
R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library" Rscript --vanilla path/to/script.R
```

`renv.lock` pins the translation packages and required dependencies to the 2026-12-01 Posit Public Package Manager snapshot. This date supports the host R version and current translation tools. The Stata workflow provides no R package versions to match. The restore uses the Noble binary endpoint on Ubuntu 24.04 x86_64 and the snapshot source endpoint on other platforms. `packages.json` records every locked package and version. The namespace checks require the study library or an exact-version recommended package bundled with R.

| Task | R packages |
| --- | --- |
| Read Stata data, value labels, dates and missing codes | `haven`, `readstata13` |
| Joins and panel data manipulation | `data.table` |
| High-dimensional fixed effects, interactions, clustered and spatial covariance, and IV if needed | `fixest` |
| Propensity-score comparisons and matching diagnostics | `MatchIt` |
| Covariance and inference checks, including cluster-robust small-sample corrections and resampling | `sandwich`, `clubSandwich`, `lmtest`, `boot` |
| Machine-readable handoffs and package verification | `jsonlite`, `renv` |

Match the Stata code’s sample, absorption, treatment definitions, finite-sample corrections, matching rules, and spatial covariance settings explicitly when translating. These options can differ across software. The lock contains repository packages and R-bundled recommended packages.

## Host and restore check

The verification host uses Ubuntu 24.04.4 LTS, x86_64, and glibc 2.39. R runs through `/usr/bin/Rscript`. R links to OpenBLAS 0.3.26 for BLAS and LAPACK (`/usr/lib/x86_64-linux-gnu/openblas-pthread/libblas.so.3` and `/usr/lib/x86_64-linux-gnu/openblas-pthread/libopenblasp-r0.3.26.so`). Source builds use the host build toolchain, with GCC, G++, and gfortran 13.3.0 under `/usr/bin/`, GNU ld 2.42, GNU Make 4.3, and pkgconf 1.8.1. HTTPS access to the snapshot and working base R tools are required. Source builds also require R development headers, a C/C++/Fortran toolchain, and system libraries expected by that R build.

The cold restore succeeded with an absent `env/renv/library`, a fresh temporary `RENV_PATHS_ROOT`, and `RENV_CONFIG_CACHE_ENABLED=FALSE`. The restore verified all 46 pinned imports and their versions in the main R process and a clean PSOCK child. Both Stata readers read a three-row labelled file constructed in each process.
