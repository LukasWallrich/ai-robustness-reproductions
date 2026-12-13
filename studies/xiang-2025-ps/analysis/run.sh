#!/usr/bin/env bash
set -euo pipefail
export R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library"
export XIANG_RSCRIPT="${XIANG_RSCRIPT:-/opt/R/4.5.3/bin/Rscript}"
export OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1
run_r() { "$XIANG_RSCRIPT" --vanilla "$@"; }
case "${1:-}" in
  analyses)
    mkdir -p analysis/03_tier1/checkpoints
    stage=$(mktemp -d "$PWD/analysis/03_tier1/checkpoints/replay.XXXXXXXX")
    export stage NATIVE_CAPTURE="$stage/native.rds"
    trap 'rm -rf -- "$stage"' EXIT
    run_r -e 'source("analysis/03_tier1/common.R"); source("analysis/03_tier1/mapping.R")
      result("T1-01",246,10800)
      saveRDS(backend(),file.path(Sys.getenv("stage"),"backend.rds"))'
    bash analysis/03_tier1/native.sh
    # Keep the recode's intermediate file in the disposable replay stage.
    sed 's|^checkpoint_path <- .*|checkpoint_path <- file.path(Sys.getenv("stage"),"recode.rds")|' \
      analysis/02_recode/recode.R > "$stage/recode.R"
    run_r "$stage/recode.R"
    run_r analysis/03_tier1/checks.R T1-02 T1-03 T1-04 T1-01 T1-05 T1-06 T1-07 T1-08
    run_r analysis/04_tier2/tickets.R
    ;;
  figures) run_r analysis/05_figures/figures.R ;;
  *) echo "Usage: bash analysis/run.sh analyses|figures" >&2; exit 2 ;;
esac
