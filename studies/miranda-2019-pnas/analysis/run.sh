#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
export R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library"
export OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1
run_r() { Rscript --vanilla "$@"; }
engine() { uv run --project ../.. --locked python ../../scripts/verdict_engine.py "$1" --study .; }
case "${1:-}" in
  analyses)
    mkdir -p results/tier1 results/tier2
    # Invoke the anchor directly to preserve the archived launch log.
    run_r analysis/01_anchor/anchor.R
    bash analysis/02_recode/run.sh
    # A stopped run leaves pending markers until each result replaces its own.
    run_r -e 'source("analysis/03_tier1/common.R"); for (check in jsonlite::read_json("protocol/checks.json")$checks) write_result(list(id=check$id,execution_status="pending"),file.path("results/tier1",paste0(check$id,".json")))'
    for script in tcga ith survival ccle immune callers order erv profiles; do
      run_r "analysis/03_tier1/$script.R"
    done
    engine check-results
    for script in tcga geo ccle andor; do
      run_r "analysis/04_tier2/$script.R"
    done
    engine concordance
    ;;
  figures)
    mkdir -p manuscript/figures
    run_r analysis/05_figures/figures.R
    ;;
  *) echo "Usage: bash analysis/run.sh {analyses|figures}" >&2; exit 2 ;;
esac
