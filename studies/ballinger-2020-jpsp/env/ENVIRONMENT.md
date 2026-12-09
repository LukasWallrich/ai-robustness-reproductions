# Analysis runtime

The author scripts are native R and the pipeline records `original_lang: r` and `translated: false`. The OSF release dates to June 2020. Its scripts and the manuscript name packages and methods without a lockfile or session-version listing. The July 30, 2020 Posit Package Manager snapshot matches the article’s online publication date and supplies the historical analysis packages, including emmeans 1.4.8, lsr 0.5, psych 2.0.7 and reghelper 0.3.6. The lockfile records the snapshot for each dependency.

The host uses R 4.6.1. The December 8, 2026 snapshot supplies R 4.6-compatible dependencies and data readers, the compiled Stan stack, and prospective robustness packages such as survey, sandwich, clubSandwich, estimatr, loo, posterior and metafor. The Stan backend is rstan 2.32.7 with StanHeaders 2.39.1.1 and Stan 2.39.0. brms 2.22.0 comes from the October 10, 2024 snapshot. Earlier brms source checked `is.atomic(NULL)` during design-matrix construction, which fails on the host R. ggmcmc 1.5.1.2 replaces the release-era ggmcmc 1.4.1, whose draw converter calls the removed `dplyr::tbl_df()`. The host deployment has JAGS 4, so the September 1, 2025 snapshot supplies rjags 4-17. The release-era rjags 4-10 fails to build under the host compiler’s format-security flags. The current rjags requires JAGS 5.

The meta-analysis script attaches `metacor` but calls the distinct `meta::metacor` function. Both packages are pinned, with `meta` from the release-date snapshot. The power script calls `HDIofICDF` from John Kruschke’s separately distributed `DBDA2E-utilities.R`. The restore fetches the author’s archive, verifies the utility member’s SHA-256, and installs that one function at `env/renv/library/.helpers/DBDA2E-utilities.R`. The function is exercised on a standard normal inverse CDF. The temporary download and the extracted upstream utility are removed after restore. The published helper version used by the original authors is unrecorded. [Kruschke’s software page](https://sites.google.com/site/doingbayesiandataanalysis/software-installation)

## Reference host

- Ubuntu 24.04.4 LTS, x86-64 with glibc 2.39, running `/usr/bin/R` and `/usr/bin/Rscript` 4.6.1. R home is `/usr/lib/R`.
- GNU `/usr/bin/gcc`, `/usr/bin/g++` and `/usr/bin/gfortran` 13.3.0, GNU Make 4.3 and `/usr/bin/pkg-config`. R uses the distribution compiler configuration under `/usr/lib/R/etc/Makeconf`. The host's OpenBLAS pthread library is 0.3.26 at `/usr/lib/x86_64-linux-gnu/openblas-pthread/libblas.so.3`.
- `/usr/bin/jags` 4.3.2, with library `/usr/lib/x86_64-linux-gnu/libjags.so.4`, pkg-config metadata and headers in `/usr/include/JAGS`. Stan is supplied by R packages in the analysis library.
- Internet access to Posit Package Manager and Google Drive. The restore requests Ubuntu Noble binaries when available. Source fallback on the reference host has development headers for curl, OpenSSL, libxml2, ICU, zlib/bzip2/xz, GSL, BLAS/LAPACK, fontconfig, FreeType, HarfBuzz, FriBidi, PNG, JPEG and TIFF.

## Restore and run

Run from the study root.

```sh
bash env/restore.sh
R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library" Rscript --vanilla path/to/script.R
```

The restore checks the pinned versions and namespace locations in the isolated main R session and a fresh PSOCK child. Smoke checks use only synthetic inputs and the JAGS version query. The Stan check generates and parses a small unrelated Poisson program without fitting it. A cache-disabled restore uses an empty `env/renv/library` and a fresh `RENV_PATHS_ROOT` with `RENV_CONFIG_CACHE_ENABLED=FALSE`. The render library has its own lock and restore target.

On 9 December 2026, a restore from an empty analysis library and a new renv root with caching disabled completed successfully. It verified all 205 pinned namespaces and the synthetic helper checks in both R processes.
