#!/usr/bin/env bash
set -euo pipefail

if [[ ! -f "PACKET.json" || ! -f "analysis/02_recode/recode.R" ]]; then
    echo "Run bash analysis/02_recode/run.sh from the study root." >&2
    exit 1
fi

export R_LIBS=
export R_LIBS_SITE=NULL
export R_LIBS_USER="$PWD/env/renv/library"

Rscript --vanilla analysis/02_recode/recode.R
