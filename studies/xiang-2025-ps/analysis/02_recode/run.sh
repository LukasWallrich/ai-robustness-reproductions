#!/usr/bin/env bash
set -euo pipefail

if [[ ! -f intake/targets.yaml ]]; then
  echo "Run bash analysis/02_recode/run.sh from the study root." >&2
  exit 1
fi

export R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library"
"${XIANG_RSCRIPT:-/opt/R/4.5.3/bin/Rscript}" --vanilla analysis/02_recode/recode.R
