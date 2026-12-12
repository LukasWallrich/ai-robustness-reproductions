#!/usr/bin/env bash
set -euo pipefail
export R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library"
export OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1
case "${1:-}" in
  analyses)
    # Invoke the scripts directly so the packet guard and the anchor's
    # separate development log are not part of a replay.
    Rscript --vanilla analysis/01_anchor/anchor.R
    Rscript --vanilla analysis/02_recode/recode.R
    Rscript --vanilla analysis/03_tier1/run.R
    Rscript --vanilla analysis/04_tier2/run.R
    ;;
  figures)
    Rscript --vanilla analysis/05_figures/core.R
    ;;
  *)
    echo 'Run bash analysis/run.sh analyses or bash analysis/run.sh figures from the study root.' >&2
    exit 2
    ;;
esac
