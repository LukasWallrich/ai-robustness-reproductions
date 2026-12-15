# Analysis environment

The Methods-based recodes use R 4.6.1 from /usr/bin/Rscript on Ubuntu 24.04 x86-64. The study state records original_lang as none, original_code as false, and translated as false. Package versions target the recodes and robustness analyses and come from the 2026-12-01 Posit Package Manager CRAN snapshot. The lock and package inventory record exact versions. The recommended R libraries shipped with the host supply Matrix 1.7-6, MASS 7.3-66, nlme 3.1-171, and boot 1.3-32.

- readxl and R.matlab read the Excel and Level-5 MATLAB releases. dplyr, tidyr, and jsonlite support reshaping and output.
- afex, emmeans, and effectsize provide repeated-measures ANOVA, contrasts, and effect sizes. Base R provides hierarchical regression, paired tests, and rank-based alternatives. psych and cocron cover internal consistency and comparisons of alpha coefficients.
- BayesFactor provides Bayesian ANOVA and tests. lme4 and lmerTest support mixed models. WRS2, robustbase, sandwich, lmtest, clubSandwich, and boot support robustness options including trimmed means, robust regression, cluster-robust inference, and resampling.

Run from the study root to restore:

    bash env/restore.sh

Run scripts from the study root with this prefix:

    R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library" Rscript --vanilla

The restore needs Bash, HTTPS access to the snapshot and its binary CDN, and R 4.6.1 with its recommended packages. The host uses glibc 2.39, OpenBLAS 0.3.26 at /usr/lib/x86_64-linux-gnu/openblas-pthread/libopenblasp-r0.3.26.so, and LAPACK 3.12.0 through R. Source compilation on this host uses GNU 13.3.0 compilers at /usr/bin/gcc, /usr/bin/g++, and /usr/bin/gfortran, GNU Make 4.3 at /usr/bin/make, CMake 3.28.3 at /usr/bin/cmake, and ICU 74.2. R.matlab reads these files independently of MATLAB and Cogent.

A cold restore from an absent analysis library used an empty RENV_PATHS_ROOT and RENV_CONFIG_CACHE_ENABLED=FALSE. It verified all 103 locked package versions and loaded all direct analysis namespaces in both the main and a separate R process. A synthetic MATLAB round trip and an independent-group comparison using synthetic alpha and sample-size values exercised the reader and Cocron helper.
