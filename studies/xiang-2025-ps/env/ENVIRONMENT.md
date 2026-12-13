# Analysis environment

The original scripts use native R (`original_lang: r`, `translated: false`).
The OSF release contains neither an R lockfile nor a session or package-version
record. `renv.lock` pins packages from the Posit Package Manager CRAN snapshot
of 5 June 2025, the article's online publication date. The analysis runtime
uses the host’s R 4.5.3 build on Ubuntu 24.04 x86-64.
The newer system R 4.6.1 failed to compile the snapshot’s rlang. Using R
4.5.3 preserves the historical package versions. [OSF
release](https://osf.io/67nsd/), [publication
record](https://pubmed.ncbi.nlm.nih.gov/40472199/),
[package snapshot](https://packagemanager.posit.co/cran/__linux__/noble/2025-06-05)

- The original R workflow imports tidyverse 2.0.0, nortest 1.0-4, brms
  2.22.0, BayesFactor 0.9.12-4.7, patchwork 1.3.0, and boot 1.3-31. Hmisc
  5.2-3 supplies the bootstrap intervals used by the plotting helpers.
- brms selects its default RStan backend. The lock pins rstan 2.32.7,
  StanHeaders 2.32.10, and RcppEigen 0.3.4.0.2. The backend is installed at
  `env/renv/library/rstan` and uses the host C++ compiler.
- The lock includes coin for rank procedures, sandwich and clubSandwich
  for cluster-adjusted inference, posterior and bridgesampling for Bayesian
  diagnostics and comparisons, and jsonlite and yaml for pipeline output.
  `packages.json` lists the complete pinned closure.

## Host prerequisites

R and Rscript are at `/opt/R/4.5.3/bin/R` and
`/opt/R/4.5.3/bin/Rscript`. R uses `/opt/R/4.5.3/lib/R` and the Ubuntu OpenBLAS 0.3.26 library at
`/usr/lib/x86_64-linux-gnu/openblas-pthread/libblas.so.3`.
Network access is needed to reach the pinned HTTPS repository. R uses GCC,
G++, and GFortran 13.3.0 at `/usr/bin/gcc`, `/usr/bin/g++`, and
`/usr/bin/gfortran`. The configured C++17 driver is
`/usr/bin/g++ -std=gnu++17`. Make 4.3 is at
`/usr/bin/make`. Ubuntu package dependencies include Curl 8.5.0, OpenSSL
3.0.13, libxml2 2.9.14, ICU 74.2, TBB 2021.11.0, Fontconfig 2.15.0,
FreeType 2.13.2, HarfBuzz 8.3.0, FriBidi 1.0.13, and libpng 1.6.43. Use
the corresponding development headers if the repository supplies source
builds for the host.

## Restore and run

From this study directory, restore the locked analysis library.

```bash
bash env/restore.sh
```

The script bootstraps pinned renv 1.1.4 and restores into
`env/renv/library`. Set `XIANG_RSCRIPT` if R 4.5.3 is installed at a
different path. Run study scripts from the same directory with this prefix.

```bash
R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library" /opt/R/4.5.3/bin/Rscript --vanilla
```

Use `make restore` for the report and analysis libraries together. For a
cold analysis restore, start with an empty analysis library and set
`RENV_CONFIG_CACHE_ENABLED=FALSE` and `RENV_PATHS_ROOT` to an empty
temporary directory before running `bash env/restore.sh`.

## Cold restore verification

On 13 December 2026, `bash env/restore.sh` completed from an empty analysis
library and empty `RENV_PATHS_ROOT`, with the renv cache disabled. I checked
all 170 package versions against the lock from both a main R process and a
fresh child R process. Both imported the original analysis packages and
robustness helpers from the study library. Synthetic probes exercised table
filtering, a distribution test, a bootstrap summary, a BayesFactor numeric
helper, posterior draw conversion, Stan syntax translation, and a C++17
compile. The probes used no study data or fitted models.
