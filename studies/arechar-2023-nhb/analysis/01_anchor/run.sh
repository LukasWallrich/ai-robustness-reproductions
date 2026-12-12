#!/usr/bin/env bash
set -euo pipefail

test -f state/pipeline.json && test -f analysis/01_anchor/anchor.R || {
    echo 'Run bash analysis/01_anchor/run.sh from the study root.' >&2
    exit 1
}
export R_LIBS=
export R_LIBS_SITE=NULL
export R_LIBS_USER="$PWD/env/renv/library"
export LC_COLLATE=C OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 LC_NUMERIC=C
Rscript --vanilla analysis/01_anchor/anchor.R 2>&1 | tee analysis/01_anchor/run.log
