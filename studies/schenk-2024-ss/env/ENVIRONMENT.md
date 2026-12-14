# Native R analysis environment

The original script is R and the analysis uses native R (`original_lang: r`, `translated: false`). Article p. 1002 records R 4.3.0 and the released `mids` object records `mice` 3.16.0. Both are pinned here. The release has no package lock or session information for the other packages. The lock uses the 2024-09-27 Posit Package Manager snapshot, the deposit date, for those versions. It records the recommended packages shipped with the R build where applicable.

`Matrix` 1.6-5 comes from the CRAN archive, since the snapshot's Matrix 1.7-0 requires R 4.4 or later. `carEx` 0.2-0 comes from R-Forge revision 605, as identified by the source archive's DESCRIPTION and the R-Forge package index. It provides the `linearHypothesis.mira` method used by the original script. The lock also includes `clubSandwich`, `sandwich`, `ordinal` and `emmeans` for likely robustness analyses. `packages.json` lists all pinned packages and versions.

## Restore and run

From the study root, run `bash env/restore.sh`. The script verifies the SHA-256 of the Posit Ubuntu 24.04 amd64 R 4.3.0 build and extracts it under `env/renv/runtime/`. The package restore uses `env/renv/library/`. The original package downloads prefer the matching R 4.3 Ubuntu 24.04 binaries where Posit serves them. Source builds cover packages such as archived Matrix and R-Forge carEx.

Use this prefix from the study root to run analysis scripts or checks with the pinned R. The runtime and library environment variables also apply to subprocesses.

```bash
PATH="$PWD/env/renv/runtime/bin:$PATH" RHOME="$PWD/env/renv/runtime/lib/R" \
  R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library" Rscript --vanilla
```

The source build uses the Ubuntu 24.04 x86-64 system toolchain. On the tested host, GCC, G++ and GFortran live at `/usr/bin/gcc`, `/usr/bin/g++` and `/usr/bin/gfortran` (13.3.0). GNU Make is `/usr/bin/make` (4.3), CMake is `/usr/bin/cmake` (3.28.3), and pkg-config is `/usr/bin/pkg-config` (1.8.1). The bootstrap requires Bash, curl, sha256sum, dpkg-deb, Python 3 and network access to Posit, CRAN and R-Forge. The Posit build requires its Ubuntu system libraries, including ICU 74.2, PCRE2 10.42, and OpenBLAS. Source fallbacks for the tidyverse require development headers for libcurl, OpenSSL, libxml2, fontconfig, FreeType, HarfBuzz, FriBidi, PNG, TIFF and JPEG.

BLAS and LAPACK use `/usr/lib/x86_64-linux-gnu/openblas-pthread/libblas.so.3` and `/usr/lib/x86_64-linux-gnu/openblas-pthread/libopenblasp-r0.3.26.so` (OpenBLAS 0.3.26, LAPACK 3.12.0).

The tested `nloptr` 2.1.1 binary embeds NLopt 2.7.1 in `env/renv/library/nloptr/libs/nloptr.so`.

The report environment is separately pinned in `env/render/`.

## Cold restore verification

The restore completed with an empty `RENV_PATHS_ROOT`, no existing `env/renv/runtime/` or `env/renv/library/`, and `RENV_CONFIG_CACHE_ENABLED=FALSE`. Fresh parent and child R processes loaded all 165 namespaces at their locked versions, resolving packages only from the study library and the pinned R build's library. Synthetic checks exercised `mice::as.mids()`, `dplyr::filter()` on a `mids` object, `mice::complete()`, and the R-Forge `carEx` method dispatched by `car::linearHypothesis()`. The contrast used hand-constructed coefficient and covariance objects. No study model was fitted.
