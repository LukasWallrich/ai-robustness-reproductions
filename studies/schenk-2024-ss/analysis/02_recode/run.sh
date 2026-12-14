#!/usr/bin/env bash
set -euo pipefail

# Must be run from the study root directory
if [ ! -f "PACKET.json" ]; then
  echo "Error: run analysis/02_recode/run.sh from the study root directory." >&2
  exit 1
fi

export PATH="$PWD/env/renv/runtime/bin:$PATH"
export RHOME="$PWD/env/renv/runtime/lib/R"
export R_LIBS=
export R_LIBS_SITE=NULL
export R_LIBS_USER="$PWD/env/renv/library"

Rscript --vanilla analysis/02_recode/recode.R
