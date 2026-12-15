#!/usr/bin/env bash
set -euo pipefail

if [[ ! -f analysis/01_anchor/anchor.R || ! -d env/renv/library ]]; then
    echo 'Run from the study root with the library restored by bash env/restore.sh.' >&2
    exit 1
fi

export R_LIBS=
export R_LIBS_SITE=NULL
export R_LIBS_USER="$PWD/env/renv/library"
export OPENBLAS_NUM_THREADS=1
export OMP_NUM_THREADS=1
Rscript --vanilla analysis/01_anchor/anchor.R
