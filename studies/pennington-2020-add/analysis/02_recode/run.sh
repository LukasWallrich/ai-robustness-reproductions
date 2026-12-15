#!/usr/bin/env bash
set -euo pipefail

if [[ ! -f PACKET.json && ! -f intake/targets.yaml ]]; then
  echo "Run analysis/02_recode/run.sh from the study root." >&2
  exit 1
fi

mkdir -p results analysis/02_recode
export R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library"

Rscript --vanilla analysis/02_recode/recode.R
