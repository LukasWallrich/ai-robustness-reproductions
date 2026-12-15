#!/usr/bin/env bash
set -euo pipefail

if [[ ! -f env/renv.lock ]]; then
  echo "Run bash env/restore.sh from the study root." >&2
  exit 1
fi

export R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library"
mkdir -p "$R_LIBS_USER"
Rscript --vanilla env/restore.R
