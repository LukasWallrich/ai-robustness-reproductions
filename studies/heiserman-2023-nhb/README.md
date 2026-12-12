# heiserman-2023-nhb: robustness reproduction

**Original article:** Heiserman, N., & Simpson, B. (2023). Discrimination reduces work effort of those who are disadvantaged and those who are advantaged by it. *Nature Human Behaviour*, *7*(11), 1890–1898. <https://doi.org/10.1038/s41562-023-01703-9>  
**Original materials:** Open Science Framework project WY7NR (<https://doi.org/10.17605/OSF.IO/WY7NR>; Stata datasets and `replication code.do`) and publisher Supplementary Table 1 mini-meta-analysis workbook (`41562_2023_1703_MOESM4_ESM.xlsx`, hosted at Springer Nature).

This directory contains a preregistered computational reproduction, independent clean-room recode, and eight-check robustness reanalysis of Heiserman & Simpson (2023), executed in pinned R 4.6.1 (`anchor_mode = translated`, translating Stata 14.2 and the Excel workbook line-by-line into R; `reproduction_scope = partial` because twelve excluded Study 6 managers were not released on OSF). It holds the locked protocol (`protocol/`), analysis and figure scripts (`analysis/`), saved machine-readable results and verdicts (`results/`), Quarto manuscript and supplement sources plus all six rendered outputs (`manuscript/`), environment lockfiles (`env/`), editorial/audit reviews (`review/`), and release packaging metadata (`codecheck.yml`, `replay.json`, `SIGNOFF.md`, `submission/`).

## Requirements

The reference host is `openclaw` running Ubuntu 24.04.4 LTS x86-64 (`Linux-7.0.0-43-generic-x86_64-with-glibc2.39`, 4 cores, 15.5 GiB RAM). The pipeline tools at the repository root run under **Python 3.13** (pinned in `../../.python-version`; verified with Python `3.13.15` and `uv 0.12.17`). Both the analysis lockfile (`env/renv.lock`) and report-rendering lockfile (`env/render/renv.lock`) pin **R 4.6.1** (`/usr/bin/R`, `/usr/bin/Rscript`), installed from the Posit Package Manager Ubuntu Noble snapshot (`2026-08-01`) and CRAN respectively.

Host prerequisites that must already be provided on the machine:

- **R 4.6.1** with its standard and recommended libraries plus Linux shared libraries required by the locked packages (`zlib` development headers if compiling `haven` from source).
- **Build & numerical backends (reference host):** GCC/G++/GFortran `13.3.0` (`/usr/bin/x86_64-linux-gnu-gcc`, `/usr/bin/x86_64-linux-gnu-g++`, `/usr/bin/x86_64-linux-gnu-gfortran`), GNU Make `4.3` (`/usr/bin/make`), CMake `3.28.3` (`/usr/bin/cmake`), pkg-config `1.8.1` (`/usr/bin/pkg-config`), OpenBLAS `0.3.26` (`/usr/lib/x86_64-linux-gnu/openblas-pthread/`, R's BLAS/LAPACK backend). Locked compiled R backends include `TMB 1.9.23` (`env/renv/library/TMB/libs/TMB.so`) and `nloptr 2.2.1` (`env/renv/library/nloptr/libs/nloptr.so`).
- **Publishing, PDF, and repository tools (reference host):** Quarto `1.10.18`, Typst `0.15.1 (9dfd3a08)`, Poppler `24.02.0` (`pdftotext`, `pdftoppm`, `pdfunite`), `git 2.43.0`, `OpenSSL 3.0.13`, `uv 0.12.17`, and `curl` / `sha256sum` with HTTPS access.

Isolated runtime invocation prefixes (used automatically by `Makefile` and `analysis/run.sh`):

- Analysis runtime (R 4.6.1): `R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library" Rscript --vanilla`
- Report-rendering library (R 4.6.1): `R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/render/library" Rscript --vanilla`
- Pipeline orchestration tools (Python 3.13): `uv run --project ../.. --locked python ../../scripts/<script>.py`

## Commands

Run from this directory (`studies/heiserman-2023-nhb`).

```sh
make verify     # lock tag, manifest and coverage; read-only, run first
make restore    # pinned report library and analysis runtime
make check      # render all six outputs (including manuscript_with_supplement.pdf) and prose audit
make reproduce  # regenerate every result, label, figure and document
```

**Expected duration (for scheduling only):** On the reference 4-core host, `make restore` disables the host `renv` cache and takes roughly **1–3 minutes** when Posit Ubuntu Noble binary packages are available (up to 15–25 minutes if compiling the 89 locked packages from source on another platform); the repository-level Python tools use `uv sync --locked` reusing the hash-verified `uv` download cache (< 10 seconds). `make reproduce` runs in roughly **2–4 minutes** end-to-end (including 30,000 deterministic stratified bootstrap draws across `T1-02`, `T1-04`, and `T1-06` with `OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1`). `make check` renders all six outputs and runs the prose and verdict checks in roughly **35–45 seconds**.

**Checkpoints and resuming:** `analysis/run.sh analyses` executes four self-contained scripts sequentially (`analysis/01_anchor/anchor.R`, `analysis/02_recode/recode.R`, `analysis/03_tier1/run.R`, `analysis/04_tier2/run.R`), each writing deterministic JSON outputs under `results/`. If an execution is interrupted, re-running `make reproduce` (or running the remaining individual script(s) under the analysis runtime prefix above, followed by `verdict_engine.py concordance`, `verdict_engine.py verdicts`, `bash analysis/run.sh figures`, and `make check`) cleanly resumes and regenerates all outputs without leftover partial state.

## Inputs and generated outputs

`replay.json` lists what is regenerated, what is kept during a replay, and every comparison that is not exact, with its reason. Labels with executable rules are always recomputed. `review/judgements.json` holds model judgements and is a fixed input. `data/raw/` and `original/` are never tracked in Git.

Retrieve all four public upstream files (no login required) and populate `data/raw/upstream/`, `data/raw/`, and `original/` from this directory:

```sh
mkdir -p data/raw/upstream original
curl -fL "https://osf.io/download/qjmgb/" -o "data/raw/upstream/combined data OSF.dta"
curl -fL "https://osf.io/download/2upky/" -o "data/raw/upstream/manager survey data OSF.dta"
curl -fL "https://osf.io/download/jgpty/" -o "data/raw/upstream/replication code.do"
curl -fL "https://static-content.springer.com/esm/art%3A10.1038%2Fs41562-023-01703-9/MediaObjects/41562_2023_1703_MOESM4_ESM.xlsx" \
  -o "data/raw/upstream/41562_2023_1703_MOESM4_ESM.xlsx"

cp "data/raw/upstream/combined data OSF.dta" "data/raw/combined data OSF.dta"
cp "data/raw/upstream/manager survey data OSF.dta" "data/raw/manager survey data OSF.dta"
cp data/raw/upstream/* original/
```

Verify every downloaded file against the SHA-256 digests recorded in `intake/inventory.json`:

```sh
uv run --project ../.. --locked python -c '
import hashlib, json
from pathlib import Path
inv = json.loads(Path("intake/inventory.json").read_text())
for entry in inv["files"]:
    p = Path(entry["path"])
    assert p.is_file(), f"Missing {p}"
    got = hashlib.sha256(p.read_bytes()).hexdigest()
    expected = entry["sha256"]
    assert got == expected, f"Digest mismatch for {p}: {got} != {expected}"
    print("OK", p)
for name in ("combined data OSF.dta", "manager survey data OSF.dta", "replication code.do", "41562_2023_1703_MOESM4_ESM.xlsx"):
    src = Path("data/raw/upstream") / name
    dst = Path("original") / name
    assert dst.is_file() and hashlib.sha256(src.read_bytes()).hexdigest() == hashlib.sha256(dst.read_bytes()).hexdigest(), f"Mismatch in {dst}"
    print("OK", dst)
'
```

## Cold replay

```sh
make verify
make restore
make check && git checkout -- .
uv run --project ../.. --locked python ../../scripts/cold_replay.py snapshot --study . --reference /tmp/heiserman-2023-nhb-reference
# retrieve and verify the raw inputs first (see Inputs)
make reproduce
uv run --project ../.. --locked python ../../scripts/cold_replay.py compare --study . --reference /tmp/heiserman-2023-nhb-reference
```
