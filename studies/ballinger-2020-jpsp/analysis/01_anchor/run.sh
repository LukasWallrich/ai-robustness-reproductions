#!/usr/bin/env bash
set -euo pipefail

anchor=analysis/01_anchor
if [[ ! -f state/pipeline.json || ! -f "$anchor/prepare.py" ]]; then
    echo 'Run bash analysis/01_anchor/run.sh from the study root.' >&2
    exit 1
fi

export R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library"
export OPENBLAS_NUM_THREADS=1
if [[ ! -d "$R_LIBS_USER/brms" ]]; then
    echo 'Restore the pinned analysis library with bash env/restore.sh.' >&2
    exit 1
fi
python3 "$anchor/prepare.py"
stages=(s1 s2 s3 s4 s5 s6 meta)
if (( $# )); then stages=("$@"); fi
for stage in "${stages[@]}"; do
    Rscript --vanilla "$anchor/run.R" "$stage" 2>&1 | tee -a "$anchor/checkpoints/$stage.log"
    Rscript --vanilla "$anchor/export.R"
done
