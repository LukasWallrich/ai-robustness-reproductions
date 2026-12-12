#!/usr/bin/env bash
set -euo pipefail

if [[ ! -f env/renv.lock || ! -f "original/replication code.do" ]]; then
  echo "Run bash analysis/01_anchor/run.sh from the study root with the original materials in place." >&2
  exit 1
fi

export R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library"
export OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1
Rscript --vanilla analysis/01_anchor/anchor.R 2>&1 | tee analysis/01_anchor/anchor.log
