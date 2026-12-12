#!/usr/bin/env bash
set -euo pipefail

if [[ ! -f data/raw/CR.csv || ! -d env/renv/library ]]; then
    echo "Run bash analysis/02_recode/run.sh from the study root after bash env/restore.sh." >&2
    exit 1
fi

R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library" \
    Rscript --vanilla analysis/02_recode/recode_analysis.R
