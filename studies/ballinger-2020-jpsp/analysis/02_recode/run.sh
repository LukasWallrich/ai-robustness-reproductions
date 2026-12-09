#!/usr/bin/env bash
set -euo pipefail

if [[ ! -f intake/targets.yaml || ! -f env/renv.lock ]]; then
    echo "Run analysis/02_recode/run.sh from the study root." >&2
    exit 1
fi

export R_LIBS=
export R_LIBS_SITE=NULL
export R_LIBS_USER="$PWD/env/renv/library"

Rscript --vanilla analysis/02_recode/01_study1.R
Rscript --vanilla analysis/02_recode/02_experiments.R
Rscript --vanilla analysis/02_recode/03_meta_analysis.R
Rscript --vanilla analysis/02_recode/04_export.R
