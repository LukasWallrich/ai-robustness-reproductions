#!/usr/bin/env bash
set -euo pipefail
export R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library"
export LC_COLLATE=C OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 LC_NUMERIC=C
case "${1:-}" in
  analyses)
    Rscript --vanilla analysis/01_anchor/anchor.R
    # Omit the independent recode's optional checkpoint exports during replay.
    # Its final write_json call and all calculations run unchanged.
    Rscript --vanilla -e '
      saveRDS <- function(object,file,...) stopifnot(startsWith(file,"analysis/02_recode/checkpoints/"))
      write_csv <- function(x,file,...) stopifnot(startsWith(file,"analysis/02_recode/checkpoints/"))
      source("analysis/02_recode/recode_analysis.R")
    '
    Rscript --vanilla analysis/03_tier1/run.R
    Rscript --vanilla analysis/04_tier2/run.R
    ;;
  figures)
    Rscript --vanilla analysis/05_figures/figures.R
    ;;
  *) echo "Usage: bash analysis/run.sh {analyses|figures}" >&2; exit 2 ;;
esac
