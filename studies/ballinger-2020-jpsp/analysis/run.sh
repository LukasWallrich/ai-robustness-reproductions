#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
export R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library"
export OPENBLAS_NUM_THREADS=1
py=(uv run --project ../.. --locked python)
case "${1:-}" in
  analyses)
    "${py[@]}" analysis/01_anchor/prepare.py
    for stage in s1 s2 s3 s4 s5 s6 meta; do
      Rscript --vanilla analysis/01_anchor/run.R "$stage"
      Rscript --vanilla analysis/01_anchor/export.R
    done
    bash analysis/02_recode/run.sh
    Rscript --vanilla analysis/03_tier1/T1-06.R
    Rscript --vanilla analysis/03_tier1/run.R
    "${py[@]}" ../../scripts/verdict_engine.py concordance --study .
    Rscript --vanilla analysis/04_tier2/T2-01.R
    "${py[@]}" analysis/04_tier2/T2-02.py
    "${py[@]}" ../../scripts/verdict_engine.py concordance --study .
    "${py[@]}" ../../scripts/verdict_engine.py check-results --study .
    ;;
  figures)
    Rscript --vanilla analysis/05_figures/waves.R
    Rscript --vanilla analysis/05_figures/threat.R
    ;;
  *) echo 'Usage: bash analysis/run.sh {analyses|figures}' >&2; exit 2 ;;
esac
