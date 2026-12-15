#!/usr/bin/env bash
set -euo pipefail
test -d env/renv/library && test -f protocol/checks.json || {
  echo 'Run from the study root after bash env/restore.sh.' >&2
  exit 1
}
export R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library"
export OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1
unset TIER1_CACHE

case "$1" in
  analyses)
    mkdir -p results/tier1 results/tier2
    Rscript --vanilla analysis/01_anchor/anchor.R
    # Run the packet recode unmodified. Its hard-coded checkpoint paths live
    # in a fresh scratch directory, with the real inputs and output linked.
    (
      mkdir -p analysis/03_tier1/checkpoints
      root=$PWD
      work=$(mktemp -d "$root/analysis/03_tier1/checkpoints/recode.XXXXXXXX")
      trap 'rm -rf -- "$work"' EXIT
      ln -s "$root/data" "$root/intake" "$root/results" "$work/"
      cd "$work"
      Rscript --vanilla "$root/analysis/02_recode/recode.R" --force
    )
    Rscript --vanilla analysis/03_tier1/mixed_checks.R
    Rscript --vanilla analysis/03_tier1/path_checks.R
    Rscript --vanilla analysis/03_tier1/separate.R
    Rscript --vanilla analysis/04_tier2/diagnostics.R
    ;;
  figures)
    mkdir -p manuscript/figures
    Rscript --vanilla analysis/05_figures/figures.R
    ;;
  *) echo 'Use analyses or figures.' >&2; exit 2 ;;
esac
