#!/usr/bin/env bash
set -euo pipefail
export R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library"
export OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1
case "${1:-}" in
  analyses)
    # Call the anchor directly so replay leaves the historical run log untouched.
    /usr/bin/Rscript --vanilla analysis/01_anchor/anchor.R
    checkpoint=analysis/02_recode/trial_data_checkpoint.rds
    trap 'rm -f -- "$checkpoint"' EXIT
    bash analysis/02_recode/run.sh
    rm -f -- "$checkpoint"
    trap - EXIT
    /usr/bin/Rscript --vanilla analysis/03_tier1/run.R
    /usr/bin/Rscript --vanilla analysis/04_tier2/run.R
    ;;
  figures)
    /usr/bin/Rscript --vanilla analysis/05_figures/reliability.R
    ;;
  *)
    echo 'Run bash analysis/run.sh analyses or bash analysis/run.sh figures from the study root.' >&2
    exit 2
    ;;
esac
