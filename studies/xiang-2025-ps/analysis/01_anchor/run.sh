#!/usr/bin/env bash
set -euo pipefail

if [[ ! -f env/renv.lock || ! -f intake/targets.yaml ]]; then
  echo "Run analysis/01_anchor/run.sh from the study root." >&2
  exit 1
fi

root=$PWD
anchor="$root/analysis/01_anchor"
rscript=${XIANG_RSCRIPT:-/opt/R/4.5.3/bin/Rscript}
export R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$root/env/renv/library"

stage=$(mktemp -d "${TMPDIR:-/tmp}/xiang-anchor.XXXXXXXX")
trap 'rm -rf -- "$stage"' EXIT
mkdir "$stage/Code" "$stage/Figures"
ln -s "$root/data/raw" "$stage/Data"
for script in statistical_analysis.R plot_figures.R helper.R; do
  ln -s "$root/original/Code/$script" "$stage/Code/$script"
done
mkdir -p "$root/results"

cd "$stage/Code"
{
  "$rscript" --vanilla "$anchor/export.R" plot_figures.R "$root"
  "$rscript" --vanilla "$anchor/export.R" statistical_analysis.R "$root"
} 2>&1 | tee "$anchor/run.log"
