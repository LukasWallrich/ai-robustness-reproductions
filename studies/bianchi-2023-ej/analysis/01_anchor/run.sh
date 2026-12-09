#!/usr/bin/env bash
set -euo pipefail

if [[ ! -f state/pipeline.json || ! -f analysis/01_anchor/anchor.R ]]; then
    echo 'Run analysis/01_anchor/run.sh from the study root.' >&2
    exit 1
fi

export R_LIBS=
export R_LIBS_SITE=NULL
export R_LIBS_USER="$PWD/env/renv/library"
export OPENBLAS_NUM_THREADS=1
export OMP_NUM_THREADS=1
Rscript --vanilla analysis/01_anchor/anchor.R 2>&1 | tee analysis/01_anchor/run.log
