# xiang-2025-ps: robustness reproduction

Robustness reproduction of Xiang, Y., Dorst, K., & Gershman, S. J. (2025). On the robustness and provenance of the gambler's fallacy. *Psychological Science*, *36*(6), 451–464. https://doi.org/10.1177/09567976251344570. Original data, R scripts, task HTML files, and figures come from the authors' OSF repository (https://osf.io/67nsd/, preserved at https://doi.org/10.17605/OSF.IO/VRU6Y under CC0 1.0 Universal), including the third-party Study 2A file `RH2023_study2A.csv` from Rao & Hastie (2023; https://doi.org/10.1111/cogs.13211, source project https://osf.io/2d93t/).

This directory contains the complete reproduction archive: intake specifications, rights, and file inventory (`intake/`), static code and schema dossier (`dossier/`), pre-registered Tier 1 protocol and machine-readable check definitions locked prior to opening the raw data under Git tag `xiang-2025-ps-tier1-lock` (`protocol/`), pinned R analysis and report-rendering environments (`env/`), native anchor, clean-room recode, Tier 1, Tier 2, and figure scripts (`analysis/`), saved results, concordance, verdicts, and prose-audit outputs (`results/`), audit and editorial records (`review/`), Quarto manuscript and supplement sources and six rendered outputs (`manuscript/`), and release-packaging metadata (`codecheck.yml`, `replay.json`, `SIGNOFF.md`, `submission/`).

## Requirements

**Reference host and operating system:** Linux `openclaw` (`Linux-7.0.0-43-generic-x86_64-with-glibc2.39`, Ubuntu 24.04.4 LTS x86-64, 4 CPU cores, 15.5 GiB RAM).

**Pinned runtimes:**

- **Analysis R runtime (`env/renv.lock`):** R **4.5.3** (`2026-03-11`) at `/opt/R/4.5.3/bin/R` and `/opt/R/4.5.3/bin/Rscript` (override with `XIANG_RSCRIPT` if installed elsewhere), with 170 packages pinned to the 5 June 2025 Posit Package Manager CRAN snapshot (`https://packagemanager.posit.co/cran/__linux__/noble/2025-06-05`; `renv 1.1.4`). System R 4.6.1 could not compile the snapshot's `rlang`, so R 4.5.3 preserves the historical package versions.
- **Report-rendering R runtime (`env/render/renv.lock`):** R **4.6.1** (`2026-06-24`) at `/usr/bin/Rscript` (on `PATH`), restoring the isolated `knitr` / `rmarkdown` / `jsonlite` / `yaml` / `digest` library into `env/render/library`.
- **Pipeline Python runtime (repository `.python-version` and `uv.lock`):** Python **3.13** (reference host: Python **3.13.15** managed by `uv 0.12.17` at `/home/lukas/.local/bin/uv`).

**Compilers, backends, and host tools (reference host paths and versions):**

- C, C++, and Fortran compilers: GCC, G++, and GFortran **13.3.0** (`/usr/bin/gcc`, `/usr/bin/g++`, `/usr/bin/gfortran`; configured C++17 driver `/usr/bin/g++ -std=gnu++17`).
- Bayesian backend: `brms 2.22.0` with `rstan 2.32.7`, `StanHeaders 2.32.10`, and `RcppEigen 0.3.4.0.2` (installed inside `env/renv/library/rstan`).
- Linear algebra: Ubuntu OpenBLAS 0.3.26 (`/usr/lib/x86_64-linux-gnu/openblas-pthread/libblas.so.3`); `analysis/run.sh` exports `OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1`.
- Build and version-control tools: GNU Make **4.3** (`/usr/bin/make`), Git **2.43.0**, OpenSSL **3.0.13**.
- Document rendering and PDF utilities: Quarto **1.10.18** (`/usr/local/bin/quarto`), bundled Typst **0.15.1** (`typst 0.15.1 (9dfd3a08)`), Poppler **24.02.0** (`pdftotext`, `pdfinfo`, `pdftoppm`, `pdfunite` in `/usr/bin/`), and the Libertinus Serif font for Typst PDF builds.
- System libraries (plus `-dev` headers when compiling R source packages): libcurl 8.5.0, OpenSSL 3.0.13, libxml2 2.9.14, ICU 74.2, TBB 2021.11.0, Fontconfig 2.15.0, FreeType 2.13.2, HarfBuzz 8.3.0, FriBidi 1.0.13, and libpng 1.6.43.

**What the host must already provide:** R 4.5.3 (at `/opt/R/4.5.3/bin/Rscript` or via `XIANG_RSCRIPT`), R 4.6.1 on `PATH` as `Rscript`, `uv` (able to provision Python 3.13 from the repository lockfile), GCC/G++/GFortran 13.3.0, GNU Make 4.3, Quarto 1.10.18 (with Typst 0.15.1), Poppler 24.02.0, Libertinus Serif, the Ubuntu shared libraries above, and network access for initial package restore and OSF input retrieval.

**Isolated runtime invocation prefixes (run from this directory):**

```sh
# Analysis R runtime (R 4.5.3)
R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library" /opt/R/4.5.3/bin/Rscript --vanilla

# Report-rendering R runtime (R 4.6.1)
R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/render/library" Rscript --vanilla

# Pipeline Python tools (Python 3.13 via repository root lockfile)
uv run --project ../.. --locked python ../../scripts/<script>.py
```

The pipeline tools run with `uv` from the repository root lockfile. See `env/ENVIRONMENT.md` and `env/packages.json` for full package provenance.

## Commands

Run from this directory.

```sh
make verify     # lock tag, manifest and coverage; read-only, run first
make restore    # pinned report library and analysis runtime
make check      # render all six outputs (including manuscript_with_supplement.pdf) and prose audit
make reproduce  # regenerate every result, label, figure and document
```

**Expected duration (scheduling guidance only; no step enforces a time limit):**

- `make verify`: < 5 seconds.
- `make restore`: R restores disable the host `renv` cache (`RENV_CONFIG_CACHE_ENABLED=FALSE` with a temporary `RENV_PATHS_ROOT`), so a cold restore from empty libraries takes roughly **10–25 minutes** depending on network speed and whether Posit Package Manager serves Ubuntu noble binaries or source compilations (`rstan`, `StanHeaders`, `brms`, `Hmisc`, `V8`). Re-running `make restore` when `env/renv/library` and `env/render/library` are already populated finishes in under 1 minute. (The pipeline Python environment uses `uv run --project ../.. --locked`, reusing uv's hash-verified cache.)
- `make check`: ~30–60 seconds (renders all six Quarto outputs and runs `audit_prose.py` plus `verdict_engine.py verdicts --check`).
- `make reproduce`: roughly **15–25 minutes** on the reference 4-core host (allow up to ~9 GiB RAM for Stan compilation and 4-chain `brms` sampling):
  - Native anchor (`analysis/03_tier1/native.sh`, including cold Stan compilation and two serial `brms` fits): ~8–12 minutes.
  - Independent recode (`analysis/02_recode/recode.R`): ~1–2 minutes.
  - Tier 1 checks (`T1-01`–`T1-08`): ~6–10 minutes (`T1-01` ~2 min, `T1-05` ~1 min, `T1-06` ~2 min, `T1-07` ~3–5 min reusing the anchor's compiled Stan model; `T1-02`, `T1-03`, `T1-04`, `T1-08` < 5 s each).
  - Tier 2 diagnostics (`T2-01`–`T2-04`), concordance, verdicts, figures, and `make check`: ~1–2 minutes.

**Checkpoints and resuming an interrupted run:** `analysis/run.sh analyses` creates a disposable stage directory under `analysis/03_tier1/checkpoints/replay.XXXXXXXX` (removed on exit) holding `backend.rds`, `native.rds`, `compiled.rds`, `recode.rds`, and per-knot `T1-07` summaries (`knot-<k>-<fallback>.rds`). After an interruption, re-running `make reproduce` starts cleanly from scratch. To resume a manual run without repeating finished stages, point `stage` and `NATIVE_CAPTURE="$stage/native.rds"` at a persistent directory under `analysis/03_tier1/checkpoints/` (gitignored; never commit checkpoint files), run `analysis/03_tier1/checks.R` with only the remaining Tier 1 IDs whose `results/tier1/T1-*.json` does not yet have `"execution_status": "complete"` (completed `T1-07` knots in `$stage/knot-*.rds` are reused automatically), and finish with `analysis/04_tier2/tickets.R`, `verdict_engine.py concordance --study .`, `verdict_engine.py verdicts --study .`, `bash analysis/run.sh figures`, and `make check`.

## Inputs and generated outputs

`replay.json` lists what is regenerated, what is kept during a replay, and every comparison that is not exact, with its reason. Labels with executable rules are always recomputed. `review/judgements.json` holds model judgements and is a fixed input. `data/raw/` and `original/` are never tracked in Git. All 26 files in `intake/inventory.json` are publicly downloadable from OSF without authentication (CC0 1.0 Universal on the Xiang project; `RH2023_study2A.csv` is retrieved from the deposited Xiang OSF copy with credit to Rao & Hastie, 2023; see `intake/rights.md`).

**Retrieve all raw inputs and populate `original/` (run from this directory):**

```sh
uv run --project ../.. --locked python - <<'PY'
import json, pathlib, shutil, urllib.request
inv = json.loads(pathlib.Path("intake/inventory.json").read_text())
for entry in inv["files"]:
    dest = pathlib.Path(entry["path"])
    dest.parent.mkdir(parents=True, exist_ok=True)
    with urllib.request.urlopen(entry["source"]) as r, dest.open("wb") as f:
        shutil.copyfileobj(r, f)
shutil.copytree("data/raw/upstream", "original", dirs_exist_ok=True)
PY
```

**Verify every retrieved file and `original/` copy against SHA-256 digests in `intake/inventory.json`:**

```sh
uv run --project ../.. --locked python - <<'PY'
import hashlib, json, pathlib
inv = json.loads(pathlib.Path("intake/inventory.json").read_text())
for entry in inv["files"]:
    p = pathlib.Path(entry["path"])
    got = hashlib.sha256(p.read_bytes()).hexdigest()
    assert got == entry["sha256"], f"SHA-256 mismatch for {p}: {got} != {entry['sha256']}"
    if entry["path"].startswith("data/raw/upstream/"):
        orig = pathlib.Path("original") / entry["path"].removeprefix("data/raw/upstream/")
        got_orig = hashlib.sha256(orig.read_bytes()).hexdigest()
        assert got_orig == entry["sha256"], f"SHA-256 mismatch for {orig}"
print(f"Verified all {len(inv['files'])} files in intake/inventory.json and original/")
PY
```

## Cold replay

```sh
make verify
make restore
make check && git checkout -- .
uv run --project ../.. --locked python ../../scripts/cold_replay.py snapshot --study . --reference /tmp/xiang-2025-ps-reference
# retrieve and verify the raw inputs first (see Inputs)
make reproduce
uv run --project ../.. --locked python ../../scripts/cold_replay.py compare --study . --reference /tmp/xiang-2025-ps-reference
```
