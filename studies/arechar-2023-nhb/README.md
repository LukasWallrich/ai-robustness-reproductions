# arechar-2023-nhb: robustness reproduction

Robustness reproduction of Arechar, A. A., Allen, J., Berinsky, A. J., Cole, R., Epstein, Z., Garimella, K., Gully, A., Lu, J. G., Ross, R. M., Stagnaro, M. N., Zhang, Y., Pennycook, G., & Rand, D. G. (2023), *Understanding and combatting misinformation across 16 countries on six continents*, *Nature Human Behaviour*, 7(9), 1502–1513 (`doi:10.1038/s41562-023-01641-6`; Author Correction: `doi:10.1038/s41562-023-01676-9`). Original data, author scripts, codebook, and survey instruments are hosted on OSF at `https://osf.io/g65qu/`. This directory contains the pre-registered robustness plan (`protocol/`), translated Stata-to-R original-script rerun, independent blind R recode, eight pre-registered robustness checks, three retrospective diagnostics, figures (`analysis/`), saved machine-readable results and formal verdicts (`results/`), audit and editorial dispositions (`review/`), pinned R runtime definitions (`env/`), and the Quarto manuscript and supplement (`manuscript/`).

## Requirements

- **Reference host:** Ubuntu 24.04.4 LTS (Noble), Linux x86-64 (`glibc 2.39`), 4 CPU cores, 15.5 GiB RAM.
- **Pinned runtime versions:**
  - Analysis runtime (`env/renv.lock`, 85 packages from the 1 December 2026 Posit Package Manager CRAN snapshot): **R 4.6.1**.
  - Report-rendering runtime (`env/render/renv.lock`): **R 4.6.1**.
  - Pipeline tools (repository root `.python-version` and `uv.lock`): **Python 3.13**, invoked via `uv` (`uv 0.12.17`).
- **Host tools and backends:** Bash, Git (`2.43.0`), OpenSSL (`3.0.13`), GNU Make `4.3` (`/usr/bin/make`), CMake `3.28.3` (`/usr/bin/cmake`), R `4.6.1` (`/usr/lib/R`, `/usr/bin/Rscript`) configured with GCC `13.3.0` (`/usr/bin/x86_64-linux-gnu-gcc`, `/usr/bin/x86_64-linux-gnu-g++`, `/usr/bin/x86_64-linux-gnu-gfortran`) and OpenBLAS `0.3.26` (`/usr/lib/x86_64-linux-gnu/openblas-pthread/libblas.so.3`, `/usr/lib/x86_64-linux-gnu/openblas-pthread/libopenblasp-r0.3.26.so`), Quarto `1.10.18` (with bundled Typst `0.15.1`), Poppler `24.02.0` (`pdftotext`, `pdftoppm`, `pdfunite`), and `uv` (`0.12.17`). Stata 15 is not required because `230412 CR.do` is faithfully translated to R (`analysis/01_anchor/stata.R`).
- **Isolated runtime invocation prefixes:**
  - Analysis scripts: `R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library" Rscript --vanilla`
  - Report rendering: `R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/render/library" Rscript --vanilla`
  - Pipeline scripts: `uv run --project ../.. --locked python ../../scripts/<script>.py` (uses the repository root lockfile and hash-verified `uv` cache).

## Commands

Run from this directory (`studies/arechar-2023-nhb`):

```sh
make verify     # lock tag, manifest and coverage; read-only, run first
make restore    # pinned report library and analysis runtime
make check      # render all six outputs (including manuscript_with_supplement.pdf) and prose audit
make reproduce  # regenerate every result, label, figure and document
```

**Expected duration and resuming (scheduling guidance only):**
- `make restore`: ~1–3 minutes on Ubuntu 24.04 x86-64 using Posit Package Manager Noble binaries (disables the host `renv` cache and system site libraries via `RENV_CONFIG_CACHE_ENABLED=FALSE`, so compiling from source on non-Noble platforms can take 10–20 minutes). Python pipeline tools use `uv` with the hash-verified download cache.
- `make reproduce`: ~4–8 minutes total on 4 cores (`OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1`), comprising the translated anchor rerun (~1 min), independent blind recode (~1.5 min), Tier 1 checks (~2 min), Tier 2 diagnostics (~0.5 min), figures (~5 s), and Quarto rendering + prose audit (~40 s).
- `make check`: ~40 seconds (renders all six HTML, Typst PDF, DOCX, and merged PDF outputs and runs `audit_prose.py` and `verdict_engine.py --check`).
- **Checkpoints and resuming:** Each script in `analysis/run.sh` (`analysis/01_anchor/anchor.R`, `analysis/02_recode/recode_analysis.R`, `analysis/03_tier1/run.R`, `analysis/04_tier2/run.R`, `analysis/05_figures/figures.R`) writes complete JSON or PNG outputs independently. During `make reproduce`, optional intermediate RDS/CSV checkpoints from `analysis/02_recode/` are suppressed. If a run is interrupted, re-run `make reproduce` or resume from the interrupted script using the isolated analysis prefix above, then finish with `verdict_engine.py concordance`, `verdict_engine.py verdicts`, `bash analysis/run.sh figures`, and `make check`.

## Inputs and generated outputs

`replay.json` lists every regenerated output, every retained file, and every non-exact comparison role with its reason. Labels with executable rules are always recomputed. `review/judgements.json` holds recorded model judgements and is a fixed input. `data/raw/` and `original/` are never tracked in Git because the OSF deposit (`https://osf.io/g65qu/`) specifies no reuse licence (`intake/rights.md`).

**Retrieve original inputs from OSF and mirror `original/` (no login required):**

```sh
uv run --project ../.. --locked python - <<'PY'
import json, shutil, urllib.request
from pathlib import Path

inv = json.loads(Path("intake/inventory.json").read_text())
for entry in inv["files"]:
    dest = Path(entry["path"])
    dest.parent.mkdir(parents=True, exist_ok=True)
    if not dest.is_file():
        urllib.request.urlretrieve(entry["source"], dest)
    if entry["path"].startswith("data/raw/upstream/"):
        orig = Path("original") / entry["path"].removeprefix("data/raw/upstream/")
        orig.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(dest, orig)
print(f"Retrieved {len(inv['files'])} files listed in intake/inventory.json")
PY
```

**Verify every retrieved file against the SHA-256 digests in `intake/inventory.json`:**

```sh
uv run --project ../.. --locked python - <<'PY'
import hashlib, json
from pathlib import Path

inv = json.loads(Path("intake/inventory.json").read_text())
bad = []
for entry in inv["files"]:
    p = Path(entry["path"])
    if not p.is_file():
        bad.append(f"MISSING {p}")
        continue
    digest = hashlib.sha256(p.read_bytes()).hexdigest()
    if digest != entry["sha256"]:
        bad.append(f"MISMATCH {p}: {digest} != {entry['sha256']}")
if bad:
    raise SystemExit("\n".join(bad))
print(f"Verified SHA-256 digests for all {len(inv['files'])} files in intake/inventory.json")
PY
```

## Cold replay

```sh
make verify
make restore
make check && git checkout -- .
uv run --project ../.. --locked python ../../scripts/cold_replay.py snapshot --study . --reference /tmp/arechar-2023-nhb-reference
# retrieve and verify the raw inputs first (see Inputs)
make reproduce
uv run --project ../.. --locked python ../../scripts/cold_replay.py compare --study . --reference /tmp/arechar-2023-nhb-reference
```
