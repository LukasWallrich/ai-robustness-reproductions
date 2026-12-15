# Analysis environment

This study uses the original R notebooks for both studies. The paper reports R 4.3.1 (p. 1291). Study 1’s notebook header also records an earlier R 3.5.1 setup and five package versions. The release provides no full lockfile or session inventory. The date for unrecorded CRAN versions is 11 October 2024, the publication date. The runtime uses the host’s R 4.5.3 build, which has compatible Ubuntu Noble binaries for that snapshot.

Run from the study root.

```sh
bash env/restore.sh
R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library" /opt/R/4.5.3/bin/Rscript --vanilla path/to/script.R
```

The restore accepts `WALD_RSCRIPT` for another installation of R 4.5.3. It disables the renv package cache and, when `RENV_PATHS_ROOT` is unset, creates a temporary renv root and removes it on exit.

| Package or group | Pinning decision |
| --- | --- |
| `plyr` | Use the exact notebook version, 1.8.4, from the CRAN archive. |
| `psych` | Use the release-date pin 2.4.6.26. The recorded version 1.8.10 loads but its `alpha()` fails on current R when testing a matrix class. |
| `stringr`, `ggplot2` | Use 1.5.1 and 3.5.1 from the release-date snapshot. The older notebook pins (1.3.1 and 3.1.0) are below the requirements of `tidyverse` and `ggsurvfit` in that snapshot. |
| `car` | Use the release-date pin 3.1-3. The notebook’s 3.0-2 requires archived `maptools`, whose C source failed to build on this R runtime because it calls the removed `Calloc` and `Free` API. |
| `bwrappers` | GitHub-only author dependency. Pin the full commit `1816a7d9d6c2c21a7d096a7863c30a9f528f0877`. The released Study 2 notebook calls its reporting helpers, `wrap.t.ind` and `wrap.chi`. Both call the OS clipboard backend. To run those calls directly on Linux, the session needs a display and a clipboard utility such as `xclip`. |
| `renv` and R-recommended packages | Bootstrap `renv` 1.3.1 from the 1 December 2026 snapshot. Use the exact versions shipped with the R 4.5.3 runtime for recommended packages used by the lock. |
| Study methods and plausible robustness checks | `miceadds`, `plm`, `survival`, `ggsurvfit`, and `survminer` cover clustered and event-history code. `afex`, `emmeans`, `lavaan`, `mediation`, and `boot` cover factor contrasts and mediation. `fixest`, `sandwich`, `clubSandwich`, `lmtest`, and `marginaleffects` support fixed-effect, covariance, and marginal contrast checks. `haven` and `readstata13` read the released Stata input. `renv.lock` and `packages.json` list all exact versions. |

## Host and external tools

The verification host is Ubuntu 24.04.4 LTS, x86_64, with glibc 2.39. R is at `/opt/R/4.5.3/bin/Rscript`. The source builds use `/usr/bin/gcc`, `/usr/bin/g++`, and `/usr/bin/gfortran` 13.3.0, `/usr/bin/ld` 2.42, `/usr/bin/make` 4.3, and `/usr/bin/pkg-config` 1.8.1. BLAS and LAPACK use OpenBLAS 0.3.26 via `/usr/lib/x86_64-linux-gnu/openblas-pthread/libblas.so.3` and `/usr/lib/x86_64-linux-gnu/openblas-pthread/libopenblasp-r0.3.26.so`. The restore needs HTTPS access to Posit Package Manager and GitHub. It uses compatible Posit binaries on Ubuntu Noble x86_64, with source builds for archived packages or platforms lacking compatible binaries. Source-only installs may require development libraries for curl, OpenSSL, XML, Git, ICU, GSL, Cairo, and font and image support.

The source route for Study 1 Figure 3 uses Stata’s `cloglog`, `margins`, and `marginsplot` on the released DTA. The Stata script and deposit do not specify a Stata version. No Stata executable was found in the host PATH. The source specification and data are available for a later reconstruction. Notebook rendering can use `/usr/bin/pandoc` 3.1.3. The existing `env/render/` is the report environment.

## Restore verification

Running `bash env/restore.sh` with an absent `env/renv/library` verifies all 271 locked namespace versions and library origins in the main R process and a clean PSOCK child. It also exercises both GitHub helpers and the archived `plyr` pin on a synthetic fixture. The fixture captures the helpers’ clipboard output in memory so the test works in a headless session. A separate synthetic run verified both unmodified helpers with `/usr/bin/Xvfb` (21.1.12) and a temporary extraction of the Ubuntu `xclip` 0.13-3 package.
