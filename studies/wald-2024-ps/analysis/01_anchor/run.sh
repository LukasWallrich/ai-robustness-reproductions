#!/usr/bin/env bash
set -euo pipefail

root="$PWD"
anchor="$root/analysis/01_anchor"
rscript="${WALD_RSCRIPT:-/opt/R/4.5.3/bin/Rscript}"
test -f "$root/env/renv.lock"
test -f "$anchor/execute.R"

export R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$root/env/renv/library"
export OPENBLAS_NUM_THREADS=1
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT

run_notebook() {
    local study="$1" work="$scratch/Study $1" notebook="study${1}_code.Rmd"
    local file
    shift
    mkdir -p "$work/data"
    touch "$work/.here"
    for file in "$@"; do
        ln -s "$root/data/raw/$file" "$work/data/$file"
    done
    if [[ "$study" == 2 ]]; then
        mkdir -p "$anchor/checkpoints"
        sed -e '/^library(bwrappers)$/a\wrap.t.ind <- anchor_without_clipboard(bwrappers::wrap.t.ind)\nwrap.chi <- anchor_without_clipboard(bwrappers::wrap.chi)' \
            -e '/^fit <- sem(model = multipleMediation/i\set.seed(anchor_bootstrap_seed)' \
            "$root/original/Study 2/$notebook" > "$anchor/checkpoints/$notebook"
        cp "$anchor/checkpoints/$notebook" "$work/$notebook"
    else
        cp "$root/original/Study 1/$notebook" "$work/$notebook"
    fi
    "$rscript" --vanilla "$anchor/execute.R" "$study" "$root" "$work" \
        > "$anchor/study${study}_run.log" 2>&1
}

status=0
run_notebook 2 gender_study2_raw_data.csv || status=1
run_notebook 1 RiskPoolData.csv RoleNames.csv CandidateData.csv Polls.csv || status=1

mkdir -p "$scratch/stata"
ln -s "$root/data/raw/gender_study1_cleaned_data.dta" "$scratch/stata/"
stata="${WALD_STATA:-stata}"
if command -v "$stata" >/dev/null; then
    figure3_mode=stata
    (
        cd "$scratch/stata"
        "$stata" -b do "$root/original/Study 1/study1_marginsplot_stata_code.do"
        cat study1_marginsplot_stata_code.log
    ) > "$anchor/stata_run.log" 2>&1 || status=1
else
    figure3_mode=r
    printf '%s\n' 'Stata executable unavailable. Running the Figure 3 R translation during assembly.' \
        > "$anchor/stata_run.log"
fi

WALD_FIGURE3_MODE="$figure3_mode" "$rscript" --vanilla "$anchor/execute.R" assemble "$root" "$scratch"
exit "$status"
