# miranda-2019-pnas: robustness reproduction

Robustness reproduction of Miranda, A., Hamilton, P. T., Zhang, A. W., Pattnaik, S., Becht, E., Mezheyeuski, A., Bruun, J., Micke, P., de Reynies, A., & Nelson, B. H. (2019). Cancer stemness, intratumoral heterogeneity, and immune response across cancers. *Proceedings of the National Academy of Sciences*, *116*(18), 9020–9029. [https://doi.org/10.1073/pnas.1818210116](https://doi.org/10.1073/pnas.1818210116). The publisher's supporting-information release is archived at BioStudies under accession `S-EPMC6500180` ([https://www.ebi.ac.uk/biostudies/studies/S-EPMC6500180](https://www.ebi.ac.uk/biostudies/studies/S-EPMC6500180), comprising the SI appendix PDF and Datasets S1–S2); no original analysis scripts were released by the authors (`anchor_mode: methods_recode`, `original_lang: none`).

This directory contains the complete open-data reproduction and robustness package: intake records, rights assessment, and SHA-256 input inventory (`intake/`, `dossier/`); the pre-data registered robustness protocol and lock receipt (`protocol/`); pinned R analysis and report lockfiles (`env/`); two independent clean-room Methods reconstructions (`analysis/01_anchor/`, `analysis/02_recode/`), eight registered Tier 1 checks (`analysis/03_tier1/`), four retrospective Tier 2 concordance diagnostics (`analysis/04_tier2/`), and figure scripts (`analysis/05_figures/`); saved results, concordance tables, verdicts, and prose/render audits (`results/`); independent code, accuracy, and editorial review records (`review/`); the Quarto manuscript, supplement, and six rendered outputs (`manuscript/`); and release packaging (`Makefile`, `codecheck.yml`, `replay.json`, `SIGNOFF.md`, `submission/`).

## Requirements

- **Reference host and OS:** `openclaw`, Ubuntu 24.04.4 LTS (`x86_64`, `Linux-7.0.0-43-generic-x86_64-with-glibc2.39`, glibc 2.39, 4 CPU cores, 15.5 GiB RAM).
- **Pinned R runtime (`env/renv.lock` and `env/render/renv.lock`):** R `4.6.1` at `/usr/bin/R` and `/usr/bin/Rscript`. The analysis lockfile (`env/renv.lock`, `renv` 1.3.1) pins 217 namespaces on Bioconductor 3.23, the 2026-12-15 CRAN snapshot on Posit Package Manager for Ubuntu Noble, and the pinned GitHub commit of `xCell` 1.1.0. The report lockfile (`env/render/renv.lock`, `renv` 1.3.1) pins CRAN packages for Quarto/knitr rendering (`knitr` 1.52, `rmarkdown` 2.32, `jsonlite` 2.0.0, `yaml` 2.3.12, `digest` 0.6.39).
- **Pinned Python pipeline runtime (repository `.python-version` and `../../uv.lock`):** Python `3.13` (reference host: `3.13.15`) managed by `uv 0.12.17` (`/home/lukas/.local/bin/uv`). The pipeline tools run with `uv` from the repository root lockfile.
- **Compilers, BLAS, and system libraries:** GCC, G++, and GNU Fortran `13.3.0` (`/usr/bin/gcc`, `/usr/bin/g++`, `/usr/bin/gfortran`), GNU Make `4.3` (`/usr/bin/make`), `pkg-config 1.8.1` (`/usr/bin/pkg-config`), CMake `3.28.3` (`/usr/bin/cmake`), and OpenBLAS `0.3.26` (`/usr/lib/x86_64-linux-gnu/openblas-pthread/libopenblasp-r0.3.26.so`; LAPACK 3.12.0), invoked single-threaded (`OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1`). System prerequisites also include Perl, Bash, CA certificates, `curl`, `gzip`, `sha256sum`, OpenSSL 3.0.13, libxml2, ICU, zlib/bzip2/xz, GSL, graphics libraries (Cairo, FreeType, HarfBuzz, FriBidi, PNG, JPEG, TIFF), and X11 (`Rhdf5lib` builds its own HDF5 backend; see `env/ENVIRONMENT.md`).
- **Document rendering tools:** Quarto `1.10.18` (`/usr/local/bin/quarto`) with bundled Typst `0.15.1 (9dfd3a08)`, and Poppler `24.02.0` (`/usr/bin/pdftotext`, `/usr/bin/pdftoppm`, `/usr/bin/pdfunite`).
- **Host prerequisites:** The host must already provide Linux `x86_64` with R `4.6.1`, the C/C++/Fortran toolchain and system development headers listed above, GNU Make, Quarto (with Typst), Poppler, `uv`, `curl`, and `gzip`, plus outbound HTTPS access to CRAN, Posit Package Manager, Bioconductor, GitHub, and public data archives during `make restore` and raw-data retrieval.
- **Isolated runtime invocation prefixes (run from this study directory):**
  - Analysis R runtime: `R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library" OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 Rscript --vanilla`
  - Report R runtime: `R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/render/library" Rscript --vanilla`
  - Pipeline Python tools: `PYTHONPATH= uv run --project ../.. --locked python ../../scripts/<script>.py`

## Commands

Run from this directory.

```sh
make verify     # lock tag, manifest and coverage; read-only, run first
make restore    # pinned report library and analysis runtime
make check      # render all six outputs (including manuscript_with_supplement.pdf) and prose audit
make reproduce  # regenerate every result, label, figure and document
```

**Expected duration (for scheduling only, on the 4-core / 15.5 GiB reference host):**

- `make verify`: < 5 seconds (read-only lock, manifest, and coverage checks).
- `make restore`: ~10–12 minutes from empty libraries (observed 590 seconds to install 211 analysis packages in `env/ENVIRONMENT.md` because R `make restore` disables the host `renv` cache and uses a temporary `renv` root, so source compilations such as `Rhdf5lib` build from scratch; `env/render/library` adds ~1–2 minutes cold). On already-synchronised libraries, `make restore` finishes in < 10 seconds. Pipeline Python tools use `uv` against the repository root `uv.lock`, reusing its hash-verified download cache.
- `make check`: ~20–40 seconds (renders all six manuscript/supplement outputs, merges `manuscript_with_supplement.pdf`, runs `audit_prose.py`, and verifies `results/verdicts.json`).
- `make reproduce`: ~15–25 minutes total (primary reconstruction `analysis/01_anchor/anchor.R`, independent recode `analysis/02_recode/run.sh`, shared TCGA/CCLE scoring and all eight Tier 1 checks in `analysis/03_tier1/`, four Tier 2 diagnostics in `analysis/04_tier2/`, figures in `analysis/05_figures/figures.R`, concordance/verdict generation, and `make check`). The sole stochastic Tier 1 check (`T1-07`, 1,000 permutations) runs in ~10 seconds and < 1 GiB RAM (`analysis/03_tier1/PERFORMANCE.md`). Peak RAM stays within 15.5 GiB via per-cancer TCGA streaming.

**Checkpoints and resuming an interrupted run:**

`analysis/run.sh analyses` writes untracked intermediate `.rds` checkpoints to `analysis/02_recode/checkpoints/` (`tcga_scores.rds`, `tcga_results.rds`, `external_results.rds`) and `analysis/03_tier1/checkpoints/` (`stem.rds`, `tcga.rds`, `expands.rds`, `os.rds`, `ccle.rds`, `permutations.rds`). Before launching Tier 1 scripts, `analysis/run.sh` writes `execution_status: "pending"` markers to `results/tier1/T1-*.json`; each script atomically replaces its own file with `execution_status: "complete"`, verified by `verdict_engine.py check-results`. If a run stops mid-way:

1. Check which outputs are missing or still marked `"pending"` (`results/repro_anchor.json`, `results/repro_recode.json`, `results/tier1/T1-*.json`, `results/tier2/T2-*.json`).
2. Either re-run `make reproduce` from scratch (which cleanly overwrites checkpoints and results), or resume from the last completed checkpoint by running the remaining scripts in `analysis/run.sh` order under the isolated analysis R prefix, then running:
   ```sh
   uv run --project ../.. --locked python ../../scripts/verdict_engine.py check-results --study .
   uv run --project ../.. --locked python ../../scripts/verdict_engine.py concordance --study .
   uv run --project ../.. --locked python ../../scripts/verdict_engine.py verdicts --study .
   bash analysis/run.sh figures
   make check
   ```
3. Never commit files under `*/checkpoints/` (`cold_replay.py` rejects tracked checkpoint files).

## Inputs and generated outputs

`replay.json` lists what is regenerated, what is kept during a replay, and every comparison that is not exact, with its reason. Labels with executable rules are always recomputed. `review/judgements.json` holds model judgements and is a fixed input. `data/raw/`, `original/`, `intake/paper.pdf`, and `intake/supplement.pdf` are never tracked in Git (see `intake/rights.md` for source terms and the availability boundary: privately contributed IHC records for Fig. 3A–D and lung single-cell annotations/patient codes for Fig. 6B are unavailable publicly).

**Retrieving raw inputs (~3.6 GiB total across 110 entries in `intake/inventory.json`: 108 open data and supporting-information files required by `make reproduce`, plus 2 optional manually staged PNAS Version of Record article PDF entries):**

- **108 open data and supporting-information files required by `make reproduce`:** Fetched automatically by Step 2 from public ungated HTTPS URLs (all analytical datasets, BioStudies `S-EPMC6500180` supporting-information appendix PDF and Datasets S1–S2, and their documented `copy_of` paths).
- **2 manually staged PNAS Version of Record article PDF entries (`data/raw/upstream/pnas.1818210116.pdf` and its copy `intake/paper.pdf`):** Not read by `make reproduce` or `make check`. Because the publisher DOI gateway blocks automated non-browser HTTP clients, headless cold replays skip downloading the article PDF.

1. **PNAS Version of Record PDF (optional manual step, not required by `make reproduce` or `make check`):** If you want the article PDF staged locally alongside the analytical inputs, download it in a browser from [https://doi.org/10.1073/pnas.1818210116](https://doi.org/10.1073/pnas.1818210116) and save it to `data/raw/upstream/pnas.1818210116.pdf` (no login is required for open-access PNAS articles, but the publisher DOI gateway blocks automated non-browser HTTP clients, so headless cold replays skip this step).
2. **All 108 required open public datasets and supporting-information files (no login required):** Run from this study directory to fetch every required file automatically from the public ungated HTTPS URLs recorded in `intake/inventory.json`, locally gzip the Broad CCLE 18Q1 GCT matrix (`CCLE_DepMap_18Q1_RNAseq_RPKM_20180214.gct` -> `.gct.gz`), populate the documented `copy_of` paths (`data/raw/pnas.1818210116.sd01.xlsx`, `sd02.xlsx`, `intake/supplement.pdf`, and `intake/paper.pdf` if the article PDF was staged in Step 1), and copy the available PNAS release files from `data/raw/upstream/` into `original/`:

```sh
uv run --project ../.. --locked python - <<'PY'
import json, shutil, subprocess
from pathlib import Path

inv = json.loads(Path("intake/inventory.json").read_text())["files"]
copies = []
for entry in inv:
    dst = Path(entry["path"])
    if "copy_of" in entry:
        copies.append((Path(entry["copy_of"]), dst))
        continue
    if entry["path"] == "data/raw/upstream/pnas.1818210116.pdf":
        continue
    dst.parent.mkdir(parents=True, exist_ok=True)
    if dst.is_file():
        continue
    if entry["path"] == "data/raw/CCLE_DepMap_18Q1_RNAseq_RPKM_20180214.gct.gz":
        raw_gct = dst.with_suffix("")
        subprocess.run(["curl", "-fsSL", "--retry", "3", "-o", str(raw_gct), entry["source"]], check=True)
        with dst.open("wb") as out:
            subprocess.run(["gzip", "-cn", str(raw_gct)], stdout=out, check=True)
        raw_gct.unlink()
    else:
        subprocess.run(["curl", "-fsSL", "--retry", "3", "-o", str(dst), entry["source"]], check=True)

for src, dst in copies:
    if src.is_file() and not dst.is_file():
        dst.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(src, dst)

Path("original").mkdir(exist_ok=True)
for src in Path("data/raw/upstream").glob("pnas.1818210116.*"):
    dst = Path("original") / src.name
    if not dst.is_file():
        shutil.copy2(src, dst)
PY
```

3. **Verify retrieved files against `intake/inventory.json` SHA-256 digests** (strictly requires and verifies all 108 analytical/SI entries; for the locally gzipped CCLE GCT, accepts an exact match on `sha256` or on `uncompressed_sha256` after decompression; for the 2 optional manually staged article PDF entries `data/raw/upstream/pnas.1818210116.pdf` and `intake/paper.pdf`, strictly verifies their SHA-256 if present and reports them as skipped if absent without failing):

```sh
uv run --project ../.. --locked python - <<'PY'
import gzip, hashlib, json
from pathlib import Path

OPTIONAL_ARTICLE_PDFS = {
    "data/raw/upstream/pnas.1818210116.pdf",
    "intake/paper.pdf",
}

def sha256_file(path, decompress=False):
    h = hashlib.sha256()
    opener = gzip.open if decompress else open
    with opener(path, "rb") as fh:
        for chunk in iter(lambda: fh.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()

inv = json.loads(Path("intake/inventory.json").read_text())["files"]
failures = []
verified_required = 0
verified_optional = 0
skipped_optional = []
for entry in inv:
    rel = entry["path"]
    p = Path(rel)
    is_optional = rel in OPTIONAL_ARTICLE_PDFS
    if not p.is_file():
        if is_optional:
            skipped_optional.append(rel)
            print(f"SKIP optional article PDF (not required by make reproduce): {rel}")
        else:
            failures.append(f"MISSING {p}")
        continue
    digest = sha256_file(p)
    if digest != entry["sha256"]:
        if "uncompressed_sha256" in entry and sha256_file(p, decompress=True) == entry["uncompressed_sha256"]:
            pass
        else:
            failures.append(f"MISMATCH {p}: got {digest}, expected {entry['sha256']}")
            continue
    if is_optional:
        verified_optional += 1
    else:
        verified_required += 1

if failures:
    raise SystemExit("\n".join(failures))
print(
    f"Verified {verified_required} required analytical/SI entries and "
    f"{verified_optional} optional article PDF entries against intake/inventory.json "
    f"({len(skipped_optional)} optional article PDF entries skipped)"
)
PY
```

## Cold replay

```sh
make verify
make restore
make check && git checkout -- .
uv run --project ../.. --locked python ../../scripts/cold_replay.py snapshot --study . --reference /tmp/miranda-2019-pnas-reference
# retrieve and verify the raw inputs first (see Inputs)
make reproduce
uv run --project ../.. --locked python ../../scripts/cold_replay.py compare --study . --reference /tmp/miranda-2019-pnas-reference
```
