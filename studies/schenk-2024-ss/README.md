# schenk-2024-ss: robustness reproduction

Robustness reproduction of Schenk, P., Müller, V. A., & Keiser, L. (2024), “Social Status and the Moral Acceptance of Artificial Intelligence”, *Sociological Science*, 11, 989–1016 (<https://doi.org/10.15195/v11.a36>; article and online supplement at <https://sociologicalscience.com/articles-v11-36-989/>). The original reproduction package is archived on Zenodo under concept DOI `10.5281/zenodo.13850548`, resolving to version 1 (<https://doi.org/10.5281/zenodo.13850549>; Schenk, Müller, Keiser, & Abend, 2024; CC-BY-NC-4.0, used with explicit permission from corresponding author Patrick Schenk; see `intake/rights.md`).

This directory contains the complete reproduction bundle: pre-raw-data registration records and check specifications (`protocol/`), intake claims, targets, original transcribed values, rights, codebook, and checksum inventory (`intake/`), screened static code and schema dossier (`dossier/`), pinned native R analysis and report-rendering environments (`env/`), scripts for the unchanged original-code rerun, independent clean-room recode, eight registered Tier 1 robustness checks, one retrospective Tier 2 diagnostic, and figures (`analysis/`), saved machine-readable results and audit/verdict ledgers (`results/`, `review/`), and the Quarto manuscript, supplement, and rendered HTML/PDF/DOCX outputs (`manuscript/`). Raw inputs (`data/raw/`, `original/`, `intake/paper.pdf`, `intake/supplement.pdf`) are gitignored and retrieved from their upstream sources as documented below.

## Requirements

- **Reference host and OS:** Host `openclaw`, Linux `7.0.0-43-generic` (`x86_64`, Ubuntu 24.04, glibc 2.39), 4 CPU cores, 15.5 GiB RAM.
- **Pinned runtimes:**
  - **Analysis R:** `4.3.0` (pinned in `env/renv.lock`, matching the article's reported R version and `mice 3.16.0` in the deposited imputation object). `env/restore.sh` downloads Posit's SHA-256-verified Ubuntu 24.04 amd64 `.deb` into `env/renv/runtime/` and restores all 165 locked packages into `env/renv/library/`.
  - **Report R:** `4.6.1` (pinned in `env/render/renv.lock`). Host R `4.6.1` (`/usr/bin/Rscript`) restores the knitr/rmarkdown rendering library into `env/render/library/`.
  - **Pipeline Python:** `3.13` (pinned in the repository root `.python-version`, tested with Python `3.13.15` via `uv 0.12.17` from the repository root `uv.lock`).
- **Compilers, numerical backends, and document tools (reference host):**
  - Compilers and build tools: `/usr/bin/gcc`, `/usr/bin/g++`, `/usr/bin/gfortran` (`13.3.0`), `/usr/bin/make` (GNU Make `4.3`), `/usr/bin/cmake` (`3.28.3`), `/usr/bin/pkg-config` (`1.8.1`).
  - Math backends: OpenBLAS `0.3.26` and LAPACK `3.12.0` (`/usr/lib/x86_64-linux-gnu/openblas-pthread/libblas.so.3` and `/usr/lib/x86_64-linux-gnu/openblas-pthread/libopenblasp-r0.3.26.so`); `nloptr 2.1.1` embeds NLopt `2.7.1`.
  - Document rendering and PDF tools: Quarto `1.10.18` (`/usr/local/bin/quarto`) with bundled Typst `0.15.1 (9dfd3a08)`, Poppler `24.02.0` (`/usr/bin/pdftotext`, `/usr/bin/pdftoppm`, `/usr/bin/pdfunite`), Git `2.43.0`, OpenSSL `3.0.13`.
- **Host prerequisites:** Ubuntu 24.04 x86-64 system libraries required by the Posit R 4.3.0 build (ICU 74.2, PCRE2 10.42, OpenBLAS) and development headers for source builds (`libcurl`, OpenSSL, `libxml2`, `fontconfig`, FreeType, HarfBuzz, FriBidi, PNG, TIFF, JPEG), plus `bash`, `curl`, `sha256sum`, `dpkg-deb`, `unzip`, `python3`, `uv`, host R `4.6.1`, Quarto, Typst, Poppler, and network access to Posit Package Manager, CRAN, R-Forge, and Zenodo for initial restore and input retrieval.
- **Isolated runtime invocation prefixes** (run from this study directory):

```sh
# Pinned analysis R (4.3.0)
PATH="$PWD/env/renv/runtime/bin:$PATH" RHOME="$PWD/env/renv/runtime/lib/R" \
  R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library" Rscript --vanilla

# Pinned report R (4.6.1)
R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/render/library" Rscript --vanilla

# Pipeline Python (3.13, repository root lockfile)
PYTHONPATH= uv run --project ../.. --locked python
```

The pipeline tools run with `uv` from the repository root lockfile.

## Commands

Run from this directory.

```sh
make verify     # lock tag, manifest and coverage; read-only, run first
make restore    # pinned report library and analysis runtime
make check      # render all six outputs (including manuscript_with_supplement.pdf) and prose audit
make reproduce  # regenerate every result, label, figure and document
```

**Expected duration (for scheduling only):**

- `make restore`: R `make restore` disables the host `renv` cache (`RENV_CONFIG_CACHE_ENABLED=FALSE` with a temporary `RENV_PATHS_ROOT`) and isolates system site libraries, so a cold restore that downloads Posit R 4.3.0 and installs/compiles all 165 analysis packages plus the `env/render/` report library typically takes ~5–15 minutes depending on network bandwidth and source compilations (subsequent runs with populated libraries finish in seconds). Python pipeline scripts run through `uv run --project ../.. --locked`, reusing the hash-verified `uv` download cache.
- `make reproduce`: On the 4-core reference host, a full cold run takes roughly 3–8 minutes in total: original-code anchor rerun (`01_anchor`, ~15–30 s), clean-room recode (`02_recode`, 20 independent `m = 10`, `maxit = 20` MI replicates from scratch, ~1–3 min, or seconds when verified checkpoints are reused), eight deterministic Tier 1 checks (`03_tier1`, including 4-core `T1-05` `ordinal::clmm`, ~1–3 min), Tier 2 diagnostic (`04_tier2`, ~15–30 s), concordance/verdicts/figures (~10–20 s), and `make check` (~25–45 s).
- `make check`: Rendering all six outputs (`manuscript.{html,pdf,docx}`, `supplement.{html,pdf}`, `manuscript_with_supplement.pdf`), verifying numeric tokens, running the prose audit, and checking verdicts takes ~25–45 s.

**Checkpoints and resuming an interrupted run:**

- `analysis/02_recode/recode.R` checkpoints each of the 20 independent MI replicates to untracked `analysis/02_recode/checkpoints/mi_rep_XX_seed_YYYYYYYY.rds` (seeds `20260401`–`20260420`). Running `recode.R` directly with the isolated analysis R prefix resumes from existing replicate files. Note that `analysis/run.sh analyses` runs in a temporary working directory and only copies existing local checkpoints when their SHA-256 digests match `provenance/packets/4A.json`; a clean replay without checkpoints recomputes all 20 replicates deterministically from the fixed seeds.
- If `analysis/03_tier1/run.R` is interrupted mid-portfolio, resume only the unfinished check IDs using the isolated analysis R prefix with `OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1` (e.g., `... Rscript --vanilla analysis/03_tier1/run.R T1-05 T1-07`; include `T1-01` if `results/tier1/T1-01.json` is absent when rerunning `T1-02`). Then run the remaining tail of `make reproduce`: `analysis/04_tier2/T2-01.R | uv run --project ../.. --locked python -B analysis/04_tier2/methods.py`, `verdict_engine.py concordance --study .`, `verdict_engine.py verdicts --study .`, `bash analysis/run.sh figures`, and `make check`.

## Inputs and generated outputs

`replay.json` lists what is regenerated, what is kept during a replay, and every comparison that is not exact, with its reason. Labels with executable rules are always recomputed. `review/judgements.json` holds model judgements and is a fixed input. `data/raw/` and `original/` are never tracked in Git.

### Retrieving raw inputs

No login is required. Run the following commands from this study directory to download the Zenodo v1 archive, verify its SHA-256 digest, populate `data/raw/`, `data/raw/upstream/`, and `original/`, and fetch the published article and supplement PDFs into `intake/`:

```sh
tmp_zip=$(mktemp -t schenk-2024-ss-zenodo.XXXXXX.zip)
tmp_dir=$(mktemp -d -t schenk-2024-ss-unpack.XXXXXX)
trap 'rm -rf "$tmp_zip" "$tmp_dir"' EXIT

curl --fail --location \
  "https://zenodo.org/api/records/13850549/files/reproduction%20package%20schenk%20mueller%20keiser%20sociological%20science.zip/content" \
  -o "$tmp_zip"
printf '%s  %s\n' \
  "4dab5374f7bbb1073530d430f29f73c6e110d5de29fcad3f5294f8b9c9543c98" "$tmp_zip" \
  | sha256sum --check

unzip -q "$tmp_zip" -d "$tmp_dir"
mkdir -p data/raw/upstream original intake
cp -a "$tmp_dir/reproduction package schenk mueller keiser sociological science/." data/raw/upstream/
cp -a data/raw/upstream/. original/
cp data/raw/upstream/data/data_social_status_AI_schenk_mueller_keiser.csv \
   data/raw/upstream/data/data_social_status_AI_schenk_mueller_keiser.rds \
   data/raw/upstream/data/data_social_status_AI_schenk_mueller_keiser_MI.rds \
   data/raw/

curl --fail --location \
  "https://sociologicalscience.com/download/vol_11/october/SocSci_v11_989to1016.pdf" \
  -o intake/paper.pdf
curl --fail --location \
  "https://sociologicalscience.com/download/vol_11/october/supplemental_materials/SocSci_v11_989to1016_supp.pdf" \
  -o intake/supplement.pdf
```

### Verifying retrieved inputs against `intake/inventory.json`

Check every file listed in `intake/inventory.json` against its recorded SHA-256 digest and verify that `original/` matches `data/raw/upstream/`:

```sh
PYTHONPATH= uv run --project ../.. --locked python - <<'PY'
import hashlib, json
from pathlib import Path

inv = json.loads(Path("intake/inventory.json").read_text())
for entry in inv["files"]:
    p = Path(entry["path"])
    assert p.is_file(), f"missing {p}"
    got = hashlib.sha256(p.read_bytes()).hexdigest()
    assert got == entry["sha256"], f"SHA-256 mismatch for {p}: {got} != {entry['sha256']}"
print(f"Verified all {len(inv['files'])} files in intake/inventory.json")
PY
diff -rq data/raw/upstream original
```

## Cold replay

```sh
make verify
make restore
make check && git checkout -- .
uv run --project ../.. --locked python ../../scripts/cold_replay.py snapshot --study . --reference /tmp/schenk-2024-ss-reference
# retrieve and verify the raw inputs first (see Inputs)
make reproduce
uv run --project ../.. --locked python ../../scripts/cold_replay.py compare --study . --reference /tmp/schenk-2024-ss-reference
```
