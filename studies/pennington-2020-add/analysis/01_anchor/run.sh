#!/usr/bin/env bash
set -euo pipefail

[[ -f intake/targets.yaml && -d env/renv/library ]] || {
  printf '%s\n' 'Run from the study root after restoring env/renv/library.' >&2
  exit 1
}
export R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library"
export OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1
/usr/bin/Rscript --vanilla analysis/01_anchor/anchor.R 2>&1 | tee analysis/01_anchor/run.log
