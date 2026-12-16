#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
export R_LIBS=
export R_LIBS_SITE=NULL
export R_LIBS_USER="$PWD/env/renv/library"
export OPENBLAS_NUM_THREADS=1
export OMP_NUM_THREADS=1
mkdir -p results
Rscript --vanilla analysis/01_anchor/anchor.R 2>&1 | tee analysis/01_anchor/run.log
