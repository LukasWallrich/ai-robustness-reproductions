#!/usr/bin/env bash
set -euo pipefail

if [[ ! -f intake/targets.yaml || ! -d env/renv/library ]]; then
  echo "Run bash analysis/02_recode/run.sh from the study root after bash env/restore.sh." >&2
  exit 1
fi

export R_LIBS=
export R_LIBS_SITE=NULL
export R_LIBS_USER="$PWD/env/renv/library"

R_CMD=(Rscript --vanilla)

"${R_CMD[@]}" analysis/02_recode/01_tcga_scores.R
"${R_CMD[@]}" analysis/02_recode/02_tcga_analyses.R
"${R_CMD[@]}" analysis/02_recode/03_geo_ccle_analyses.R
"${R_CMD[@]}" analysis/02_recode/04_export_results.R
