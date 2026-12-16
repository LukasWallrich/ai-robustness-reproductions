# kiss-2024-sr: robustness reproduction

Robustness reproduction of Kiss, L., & Linnell, K. J. (2024), *The role of mood and arousal in the effect of background music on attentional state and performance during a sustained attention task*, *Scientific Reports*, *14*(1), 9485 (https://doi.org/10.1038/s41598-024-60218-z; author correction: *Scientific Reports*, *14*(1), 10892, https://doi.org/10.1038/s41598-024-61470-z), using the original open data deposit on OSF (https://doi.org/10.17605/OSF.IO/8U6BM; https://osf.io/8u6bm/). No original analysis scripts were released by the authors. This directory contains the intake and rights records (`intake/`, `dossier/`), the pre-registered analysis plan and lock receipt (`protocol/`, locked under Git tag `kiss-2024-sr-tier1-lock`), pinned R analysis and rendering environments (`env/`), two independent clean-room Methods-based reconstructions (`analysis/01_anchor/`, `analysis/02_recode/`), nine registered Tier 1 checks and two retrospective Tier 2 diagnostics (`analysis/03_tier1/`, `analysis/04_tier2/`), figure scripts (`analysis/05_figures/`), saved JSON results (`results/`), audit and editorial review records (`review/`), submission checklists (`submission/`), and Quarto manuscript and supplement sources and rendered outputs (`manuscript/`).

## Requirements

Verified reference host:

- **Host and OS:** `openclaw`, Ubuntu 24.04.4 LTS (Noble Numbat), x86-64, Linux kernel `7.0.0-43-generic`, glibc `2.39`, 4 CPU cores, 15.5 GiB RAM.
- **R runtime (pinned in `env/renv.lock` and `env/render/renv.lock`):** R `4.6.1` (`/usr/bin/R`, `/usr/bin/Rscript`) with its recommended packages. The analysis lockfile pins 81 packages from the `2026-12-01` Posit Package Manager CRAN snapshot; the report lockfile pins 26 packages for Quarto/knitr rendering.
- **Python runtime (pinned in repository `../../.python-version`):** Python `3.13` (verified `3.13.15`), invoked through `uv 0.12.17` (`/home/lukas/.local/bin/uv`) against the repository root `uv.lock`.
- **Compilers, build tools, and numerical backends:** GCC, G++, and GNU Fortran `13.3.0` (`/usr/bin/gcc`, `/usr/bin/g++`, `/usr/bin/gfortran`), GNU Make `4.3` (`/usr/bin/make`), CMake `3.28.3` (`/usr/bin/cmake`), pthread OpenBLAS `0.3.26` (`/usr/lib/x86_64-linux-gnu/openblas-pthread/libblas.so.3`; analyses export `OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1`), and system ICU `74.2` (`/usr/lib/x86_64-linux-gnu/`, linked by `stringi`). The pinned `nloptr` package bundles NLopt `2.10.0`.
- **Quarto, Typst, and Poppler:** Quarto `1.10.18` (`/usr/local/bin/quarto`) with bundled Typst `0.15.1` (`9dfd3a08`), Libertinus Serif fonts, and Poppler `24.02.0` (`pdftotext`, `pdftoppm`, `pdfunite` at `/usr/bin/pdftotext`, `/usr/bin/pdftoppm`, `/usr/bin/pdfunite`).
- **Utilities:** Bash, `git 2.43.0`, OpenSSL `3.0.13`, `curl`, and `sha256sum`.

The host must already provide R `4.6.1` (with recommended packages), `uv`, Quarto `1.10.18` (with Typst), Poppler, Libertinus Serif fonts, the C/C++/Fortran toolchain (`gcc`, `g++`, `gfortran`, `make`, `cmake`), OpenBLAS and ICU libraries, `curl`, `git`, and HTTPS access to Posit Package Manager (`packagemanager.posit.co`), CRAN (`cloud.r-project.org`), and OSF (`osf.io`). The pipeline tools run with `uv` from the repository root lockfile.

Isolated runtime invocation prefixes (run from this study directory):

- **Analysis R:** `R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library" OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 Rscript --vanilla <script.R>`
- **Report R:** `R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/render/library" Rscript --vanilla <script.R>`
- **Pipeline Python:** `uv run --project ../.. --locked python ../../scripts/<script.py>`

## Commands

Run from this directory.

```sh
make verify     # lock tag, manifest and coverage; read-only, run first
make restore    # pinned report library and analysis runtime
make check      # render all six outputs (including manuscript_with_supplement.pdf) and prose audit
make reproduce  # regenerate every result, label, figure and document
```

Expected duration for scheduling (4 CPU cores, 15.5 GiB RAM, single-threaded OpenBLAS/OpenMP; peak memory under ~3 GiB across parent and 4 worker processes):

- `make restore`: ~1–3 minutes on Ubuntu 24.04 x86-64 when Posit Package Manager binaries are used, or ~15–25 minutes if R packages must compile from source. R `make restore` disables the host `renv` cache (`RENV_CONFIG_CACHE_ENABLED=FALSE` with a temporary `RENV_PATHS_ROOT`) and isolates site/user libraries, so initial source builds can be long; Python pipeline tools use `uv` with the hash-verified repository `uv.lock` and download cache.
- `make check`: ~15–30 seconds (renders all six manuscript/supplement outputs, verifies HTML/DOCX numeric parity, runs the prose audit, and checks verdicts).
- `make reproduce`: ~18–25 minutes total (~4–6 minutes for `analysis/01_anchor/anchor.R` and `analysis/02_recode/recode.R --force`; ~5–8 minutes for `analysis/03_tier1/mixed_checks.R` across 4 workers; ~9–12 minutes for `analysis/03_tier1/path_checks.R` across 4 workers including the 20,000-draw Monte Carlo extension for Experiment 2 in `T1-09`; ~1–2 minutes for `analysis/03_tier1/separate.R`, `analysis/04_tier2/diagnostics.R`, concordance/verdicts, `analysis/05_figures/figures.R`, and `make check`).

Checkpoints and resuming an interrupted run:

- Official replays via `make reproduce` unset `TIER1_CACHE` and invoke `analysis/02_recode/recode.R --force` in a clean temporary scratch directory so every output is recomputed from scratch and checkpoints are never read.
- For manual recovery after an interrupted long run (with unchanged inputs and code), `analysis/02_recode/recode.R` caches completed fits in `analysis/02_recode/checkpoints/*.rds` when run without `--force`, and `analysis/03_tier1/mixed_checks.R` and `analysis/03_tier1/path_checks.R` cache completed 64-deletion blocks (`mixed-*.rds`) and bootstrap draw chunks (`*.rds`) when `TIER1_CACHE` is set to an untracked directory (for example `TIER1_CACHE="$PWD/analysis/03_tier1/checkpoints/manual"`). Re-running the interrupted script with the same `TIER1_CACHE` resumes from finished blocks. Delete any manual checkpoint directories before running a clean `make reproduce`.

## Inputs and generated outputs

`replay.json` lists what is regenerated, what is kept during a replay, and every comparison that is not exact, with its reason. Labels with executable rules are always recomputed. `review/judgements.json` holds model judgements and is a fixed input. `data/raw/` and `original/` are never tracked in Git (`intake/rights.md` records that the OSF project has `node_license: null`, so raw workbooks are retrieved directly from OSF rather than redistributed). No login is required.

Retrieve the four OSF workbooks (into both the `upstream` archive paths and working paths recorded in `intake/inventory.json`):

```sh
mkdir -p "data/raw/upstream/Experiment 1" "data/raw/upstream/Experiment 2" \
         "data/raw/Experiment 1" "data/raw/Experiment 2"
curl -fL "https://osf.io/download/swcg5/" -o "data/raw/upstream/Experiment 1/Raw data.xlsx"
curl -fL "https://osf.io/download/smwcn/" -o "data/raw/upstream/Experiment 1/Music tracks.xlsx"
curl -fL "https://osf.io/download/m36wf/" -o "data/raw/upstream/Experiment 2/Raw data.xlsx"
curl -fL "https://osf.io/download/yd6r9/" -o "data/raw/upstream/Experiment 2/Music tracks.xlsx"
cp "data/raw/upstream/Experiment 1/Raw data.xlsx" "data/raw/Experiment 1/Raw data.xlsx"
cp "data/raw/upstream/Experiment 1/Music tracks.xlsx" "data/raw/Experiment 1/Music tracks.xlsx"
cp "data/raw/upstream/Experiment 2/Raw data.xlsx" "data/raw/Experiment 2/Raw data.xlsx"
cp "data/raw/upstream/Experiment 2/Music tracks.xlsx" "data/raw/Experiment 2/Music tracks.xlsx"
```

Verify every downloaded file's byte size and SHA-256 digest against `intake/inventory.json`:

```sh
uv run --project ../.. --locked python -c '
import hashlib, json
from pathlib import Path
inv = json.loads(Path("intake/inventory.json").read_text())["files"]
for item in inv:
    p = Path(item["path"])
    assert p.is_file(), f"Missing {p}"
    data = p.read_bytes()
    exp_size, exp_sha = item["size"], item["sha256"]
    assert len(data) == exp_size, f"Size mismatch for {p}: {len(data)} != {exp_size}"
    digest = hashlib.sha256(data).hexdigest()
    assert digest == exp_sha, f"SHA-256 mismatch for {p}: {digest} != {exp_sha}"
print(f"Verified {len(inv)} files against intake/inventory.json")
'
```

## Cold replay

```sh
make verify
make restore
make check && git checkout -- .
uv run --project ../.. --locked python ../../scripts/cold_replay.py snapshot --study . --reference /tmp/kiss-2024-sr-reference
# retrieve and verify the raw inputs first (see Inputs)
make reproduce
uv run --project ../.. --locked python ../../scripts/cold_replay.py compare --study . --reference /tmp/kiss-2024-sr-reference
```
