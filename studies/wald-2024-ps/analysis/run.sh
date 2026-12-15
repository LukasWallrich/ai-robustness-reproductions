#!/usr/bin/env bash
set -euo pipefail
test -f protocol/checks.json && test -f env/renv.lock || {
  echo 'Run from the study root.' >&2
  exit 1
}
export R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library"
export WALD_RSCRIPT=/opt/R/4.5.3/bin/Rscript OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1
study_r() { "$WALD_RSCRIPT" --vanilla "$@"; }
pipeline() { uv run --project ../.. --locked python "$@"; }
run_anchor() (
  # The notebook harness always writes logs beside its scripts. Stage them
  # in ignored scratch space so replay leaves the deposited logs untouched.
  mkdir -p analysis/01_anchor/checkpoints
  stage=$(mktemp -d "$PWD/analysis/01_anchor/checkpoints/replay.XXXXXX")
  trap 'rm -rf -- "$stage"' EXIT
  mkdir -p "$stage/analysis/01_anchor"
  cp analysis/01_anchor/{*.R,run.sh} "$stage/analysis/01_anchor/"
  for dir in env original data intake results; do
    ln -s "$PWD/$dir" "$stage/$dir"
  done
  cd "$stage"
  if ! bash analysis/01_anchor/run.sh; then
    tail -n 40 analysis/01_anchor/*.log >&2
    exit 1
  fi
)
case "${1:-}" in
  analyses)
    mkdir -p results/{tier1,tier2}
    run_anchor
    bash analysis/02_recode/run.sh
    study_r analysis/03_tier1/field.R core
    study_r analysis/03_tier1/survey.R core
    study_r analysis/03_tier1/field.R separate
    study_r analysis/03_tier1/survey.R separate
    pipeline ../../scripts/verdict_engine.py concordance --study .
    study_r analysis/04_tier2/diagnostics.R
    pipeline analysis/04_tier2/method_tags.py
    study_r analysis/04_tier2/keys.R
    study_r analysis/04_tier2/derivative.R
    pipeline ../../scripts/verdict_engine.py check-results --study .
    ;;
  figures)
    study_r analysis/05_figures/figures.R
    ;;
  *) echo 'Usage: bash analysis/run.sh analyses|figures' >&2; exit 2 ;;
esac
