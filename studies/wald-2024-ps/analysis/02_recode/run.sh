#!/usr/bin/env bash
set -euo pipefail

if [[ ! -f intake/targets.yaml || ! -f data/raw/gender_study1_cleaned_data.csv ]]; then
    echo "Run bash analysis/02_recode/run.sh from the study root." >&2
    exit 1
fi

export R_LIBS=
export R_LIBS_SITE=NULL
export R_LIBS_USER="$PWD/env/renv/library"

RSCRIPT="${WALD_RSCRIPT:-/opt/R/4.5.3/bin/Rscript}"

"$RSCRIPT" --vanilla analysis/02_recode/01_study1.R
"$RSCRIPT" --vanilla analysis/02_recode/02_study2.R
"$RSCRIPT" --vanilla analysis/02_recode/03_export.R
