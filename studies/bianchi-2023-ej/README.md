# bianchi-2023-ej: robustness reproduction

Robustness reproduction of Nicola Bianchi, Michela Giorcelli, and Enrica Maria Martino (2023), *"The Effects of Fiscal Decentralisation on Publicly Provided Services and Labour Markets"*, *The Economic Journal*, 133(653), 1738–1772, [https://doi.org/10.1093/ej/uead022](https://doi.org/10.1093/ej/uead022). Original replication package: [https://doi.org/10.5281/zenodo.7668245](https://doi.org/10.5281/zenodo.7668245) (CC BY 4.0). Because Stata was unavailable in the sandboxed runtime and confidential INPS worker records (`social_security.dta`) were exempted from public deposit (p. 1738), this directory contains a verified Stata-to-R translation covering the targeted open scripts (`analysis/01_anchor/`), an independent clean-room R recode (`analysis/02_recode/`), nine pre-registered robustness checks (`analysis/03_tier1/`), three post-registration concordance diagnostics (`analysis/04_tier2/`), figure generation (`analysis/05_figures/`), pinned R lockfiles (`env/`), saved machine-readable results (`results/`), and Quarto sources plus rendered outputs (`manuscript/`).

## Requirements

**Reference host and operating system.** Verified on Ubuntu 24.04.4 LTS (`x86_64`, `glibc 2.39`, Linux kernel `7.0.0-43-generic`, 4 CPU cores, 15.5 GiB RAM).

**Pinned runtimes and host tools.**
- **R `4.6.1`** (`/usr/bin/Rscript`, pinned in both `env/renv.lock` and `env/render/renv.lock`), linked against OpenBLAS `0.3.26` (`/usr/lib/x86_64-linux-gnu/openblas-pthread/libblas.so.3`, `libopenblasp-r0.3.26.so`).
- **Python `3.13`** (verified with `3.13.15`, pinned in repository root `.python-version`) managed via **`uv` `0.12.17`** from the repository root `uv.lock`.
- **Report rendering and PDF tools:** Quarto `1.10.18`, Typst `0.15.1`, Poppler `24.02.0` (`pdftotext`, `pdftoppm`, `pdfunite`).
- **Build toolchain (needed for R source builds on non-Ubuntu-24.04 hosts):** GCC, G++, and gfortran `13.3.0` (`/usr/bin/`), GNU `ld` `2.42`, GNU Make `4.3`, `pkgconf` `1.8.1`, `curl`, `unzip`, `sha256sum`, and `git` `2.43.0`.
- **Network access:** HTTPS access to Posit Public Package Manager (2026-12-01 snapshot) for `make restore` and to Zenodo (`zenodo.org`) for retrieving the raw replication archive.

**Isolated runtime invocation prefixes.**
- Analysis R runtime: `R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library" Rscript --vanilla ...`
- Report-rendering R runtime: `R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/render/library" Rscript --vanilla ...`
- Pipeline Python tools: `uv run --project ../.. --locked python ../../scripts/<script>.py ...`

The pipeline tools run with `uv` from the repository root lockfile.

## Commands

Run from this directory (`studies/bianchi-2023-ej`).

```sh
make verify     # lock tag, manifest and coverage; read-only, run first
make restore    # pinned report library (env/render/library) and analysis runtime (env/renv/library)
make check      # render all six outputs (including manuscript_with_supplement.pdf), prose audit, and verdict check
make reproduce  # regenerate every result, concordance, verdict, figure and document
```

**Expected duration and resuming.** On Ubuntu 24.04 `x86_64` using Posit Package Manager Noble binaries, `make restore` takes roughly 1–3 minutes (source compilation on other platforms can take 10–25 minutes because R `make restore` disables the host `renv` cache and system site libraries to guarantee clean-room isolation; Python tools use `uv` with its hash-verified download cache). A full `make reproduce` takes roughly 3–5 minutes on 4 cores (`OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1` set in `analysis/run.sh` for deterministic numerical output): `anchor.R` (~30 s), `recode.R` (~20 s), `03_tier1/run.R` (~90 s), `04_tier2/run.R` (~20 s), `05_figures/labour_force.R` (~5 s), and Quarto rendering of all six outputs (~35 s). No checkpoints are needed because every stage is fast and idempotent; if interrupted, re-run `make reproduce` or invoke the remaining script(s) in `analysis/run.sh` in order (`01_anchor/anchor.R`, `02_recode/recode.R`, `verdict_engine.py concordance`, `03_tier1/run.R`, `04_tier2/run.R`, `verdict_engine.py verdicts`, `05_figures/labour_force.R`, `make check`).

## Inputs and generated outputs

`replay.json` lists every generated output, retained file (`results/MANIFEST.sha256`), and non-exact comparison role with its reason (host-path/build metadata ignores and iterative PPML solver leaves). Labels with executable rules are always recomputed by `scripts/verdict_engine.py`. `review/judgements.json` holds pre-locked and audited model judgements and is a fixed input.

**Retrieving and verifying raw data (not tracked in Git).** `data/raw/` and `original/` are intentionally gitignored because the upstream archive contains a 189 MB CSV (`comunicoord.csv`) and third-party datasets (Bank of Italy SHIW and European Social Survey) subject to their original source terms (see `intake/rights.md`). All 11 INPS targets depend on restricted `social_security.dta`, which is exempted from the public Zenodo deposit (p. 1738). In a fresh worktree, run the following commands literally from `studies/bianchi-2023-ej` before `make reproduce` to download `3 Replication package.zip` from Zenodo (`209,254,218` bytes; SHA-256 `0c229c7317041b63632b081238f54e598fdb57f9ebf41f73fe2b74910340edb2`), unpack it into `data/raw/upstream/` and `original/`, populate `data/raw/`, and verify all 463 raw file SHA-256 digests against `intake/inventory.json`:

```sh
mkdir -p data/raw/upstream original
curl -fL "https://zenodo.org/api/records/7668245/files/3%20Replication%20package.zip/content" \
  -o "data/raw/3 Replication package.zip"
echo "0c229c7317041b63632b081238f54e598fdb57f9ebf41f73fe2b74910340edb2  data/raw/3 Replication package.zip" | sha256sum -c -
unzip -q -o "data/raw/3 Replication package.zip" -d data/raw/upstream
unzip -q -o "data/raw/3 Replication package.zip" -d original
cp -a "data/raw/upstream/3 Replication package/data/." data/raw/
rm -f "data/raw/3 Replication package.zip"
uv run --project ../.. --locked python -c '
import hashlib, json, pathlib, sys
inv = json.loads(pathlib.Path("intake/inventory.json").read_text())
bad = []
for entry in inv["files"]:
    p = pathlib.Path(entry["path"])
    if not p.is_file() or hashlib.sha256(p.read_bytes()).hexdigest() != entry["sha256"]:
        bad.append(entry["path"])
if bad:
    sys.exit(f"SHA-256 verification failed for {len(bad)} files: {bad[:5]}")
print("Verified all", len(inv["files"]), "raw files against intake/inventory.json")
'
```

## Cold replay

In a fresh worktree, first retrieve and verify the raw data with the block above, then run:

```sh
make verify
make restore
make check && git checkout -- .
uv run --project ../.. --locked python ../../scripts/cold_replay.py snapshot --study . --reference /tmp/bianchi-2023-ej-reference
make reproduce
uv run --project ../.. --locked python ../../scripts/cold_replay.py compare --study . --reference /tmp/bianchi-2023-ej-reference
```
