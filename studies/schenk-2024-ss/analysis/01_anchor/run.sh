#!/usr/bin/env bash
set -euo pipefail

root="$PWD"
anchor="$root/analysis/01_anchor"
project_file="Reproduction Package Social Status and AI Schenk Mueller Keiser.Rproj"
source_file="$root/original/code/Social Status and AI Schenk Mueller Keiser.R"
observed="$root/data/raw/data_social_status_AI_schenk_mueller_keiser.rds"
runtime="$root/env/renv/runtime"

test -f "$root/intake/targets.yaml"
test -f "$source_file"
test -f "$observed"
test -x "$runtime/bin/Rscript"

# Give here::here() the original project layout and isolate the script's writes.
umask 077
scratch=$(mktemp -d "$anchor/.run.XXXXXX")
trap 'rm -rf "$scratch"' EXIT
cp "$root/original/$project_file" "$scratch/"
mkdir "$scratch/data" "$scratch/results"
ln -s "$observed" "$scratch/data/"

export PATH="$runtime/bin:$PATH" RHOME="$runtime/lib/R"
export R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$root/env/renv/library"
cd "$scratch"

status=0
Rscript --vanilla "$anchor/export.R" "$source_file" "$root/intake/targets.yaml" \
  "$root/env/renv.lock" > export_run.log 2>&1 || status=$?
mv export_run.log "$anchor/export_run.log"
if (( status != 0 )); then
  tail -n 20 "$anchor/export_run.log" >&2
  exit "$status"
fi
mv repro_anchor.json "$root/results/repro_anchor.json"
