#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
export R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library"
export OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1
case "${1:-}" in
    analyses)
        mkdir -p results/tier1 results/tier2
        Rscript --vanilla analysis/01_anchor/anchor.R
        Rscript --vanilla analysis/02_recode/recode.R
        uv run --project ../.. --locked python ../../scripts/verdict_engine.py concordance --study .
        Rscript --vanilla analysis/03_tier1/run.R
        Rscript --vanilla analysis/04_tier2/run.R
        ;;
    figures)
        Rscript --vanilla analysis/05_figures/labour_force.R
        ;;
    *) echo 'Usage: bash analysis/run.sh {analyses|figures}' >&2; exit 2 ;;
esac

