#!/usr/bin/env bash
set -euo pipefail
root=$PWD
test -f "$root/protocol/checks.json"
export PATH="$root/env/renv/runtime/bin:$PATH" RHOME="$root/env/renv/runtime/lib/R"
export R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$root/env/renv/library"
export OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1
test -x "$root/env/renv/runtime/bin/Rscript"

case "${1:-}" in
  analyses)
    # Keep upstream logs and recode checkpoints private and temporary. The
    # packet-only wrapper checks for PACKET.json, so invoke its R entry directly.
    umask 077
    mkdir -p results
    work=$(mktemp -d "$root/analysis/01_anchor/.run.XXXXXX")
    trap 'rm -rf "$work"' EXIT
    mkdir -p "$work/analysis/01_anchor" "$work/analysis/02_recode"
    ln -s "$root"/{env,original,data,intake,results} "$work/"
    cp analysis/01_anchor/{export.R,run.sh} "$work/analysis/01_anchor/"
    # Reuse the recode's original private checkpoints only if the input
    # manifest verifies them, the raw data and the script. A clean replay
    # without the local checkpoints recomputes all replicates.
    if [[ -d analysis/02_recode/checkpoints && -f provenance/packets/4A.json ]]; then
      uv run --project ../.. --locked python - "$work" <<'PYTHON'
from pathlib import Path
import hashlib, json, shutil, sys
inputs = json.loads(Path("provenance/packets/4A.json").read_text())["inputs"]
cache = Path("analysis/02_recode/checkpoints")
files = [Path("analysis/02_recode/recode.R"), Path("data/raw/data_social_status_AI_schenk_mueller_keiser.rds")]
files.extend(cache.glob("mi_rep_*.rds"))
if all(hashlib.sha256(p.read_bytes()).hexdigest() == inputs.get(str(p)) for p in files):
    dest = Path(sys.argv[1]) / cache
    dest.mkdir()
    for path in files[2:]:
        shutil.copyfile(path, dest / path.name)
PYTHON
    fi
    (
      cd "$work"
      bash analysis/01_anchor/run.sh
      Rscript --vanilla "$root/analysis/02_recode/recode.R"
    )
    Rscript --vanilla analysis/03_tier1/run.R
    Rscript --vanilla analysis/04_tier2/T2-01.R |
      uv run --project ../.. --locked python -B analysis/04_tier2/methods.py
    uv run --project ../.. --locked python ../../scripts/verdict_engine.py concordance --study .
    ;;
  figures)
    Rscript --vanilla analysis/05_figures/contrasts.R
    ;;
  *) echo "Usage: bash analysis/run.sh {analyses|figures}" >&2; exit 2 ;;
esac
