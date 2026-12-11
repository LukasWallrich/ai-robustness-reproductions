# ballinger-2020-jpsp: robustness reproduction

Computational reproduction and pre-registered robustness evaluation of Ballinger, T., & Crocker, J. (2021). Understanding Whites' perceptions of multicultural policies: A (non)zero-sum framework? *Journal of Personality and Social Psychology*, 120(5), 1231–1260. https://doi.org/10.1037/pspi0000315 (original open materials at https://osf.io/z4umr/; Study 1 uses public-use General Social Survey data from NORC, https://gss.norc.org). This directory contains the pre-registered analysis plan (`protocol/tier1_plan.md`, `protocol/checks.json`), pinned R restore lockfiles (`env/renv.lock`, `env/render/renv.lock`), original-code runner patches (`analysis/01_anchor/`), independent clean-room recode (`analysis/02_recode/`), nine pre-registered robustness checks (`analysis/03_tier1/`), two retrospective diagnostics (`analysis/04_tier2/`), figure generators (`analysis/05_figures/`), saved results (`results/`), audit and editorial dispositions (`review/`), and Quarto sources plus rendered outputs (`manuscript/`).

## Requirements

Reference host and system tools (recorded in `env/ENVIRONMENT.md` and `state/pipeline.json`):

- **Operating system:** Ubuntu 24.04.4 LTS, x86-64 (`glibc 2.39`, Linux kernel `7.0.0-43-generic`, 4 CPU cores, 15.5 GiB RAM).
- **Pinned R runtime:** R **4.6.1** (`/usr/bin/R`, `/usr/bin/Rscript`, R home `/usr/lib/R`), pinned identically in both `env/renv.lock` (205 analysis packages) and `env/render/renv.lock` (report library).
- **Pinned Python runtime (pipeline tools):** Python **3.13** (pinned in repository `.python-version`; reference host `3.13.15`) managed via `uv` (`uv 0.12.17`) from the repository root `uv.lock`.
- **Compilers and statistical backends:** GNU `/usr/bin/gcc`, `/usr/bin/g++`, and `/usr/bin/gfortran` **13.3.0**; GNU Make **4.3**; `/usr/bin/pkg-config`; OpenBLAS pthread **0.3.26** (`/usr/lib/x86_64-linux-gnu/openblas-pthread/libblas.so.3`); JAGS **4.3.2** (`/usr/bin/jags`, `/usr/lib/x86_64-linux-gnu/libjags.so.4`, headers in `/usr/include/JAGS`). Stan is supplied inside the pinned analysis R library (`rstan 2.32.7`, `StanHeaders 2.39.1.1`, Stan `2.39.0`, `brms 2.22.0`, `bridgesampling 1.2-1`).
- **Document and PDF tools:** Quarto **1.10.18** (with bundled Typst **0.15.1**), Poppler **24.02.0** (`pdftotext`, `pdftoppm`, `pdfunite`), `git 2.43.0`, and OpenSSL **3.0.13**.
- **System headers for source fallback:** development headers for `curl`, OpenSSL, `libxml2`, ICU, `zlib`/`bzip2`/`xz`, GSL, BLAS/LAPACK, `fontconfig`, FreeType, HarfBuzz, FriBidi, PNG, JPEG, and TIFF, plus internet access to Posit Package Manager, CRAN, OSF (`osf.io`), and Google Drive (for Kruschke's `DBDA2E-utilities.R` helper verified by SHA-256 during restore).

Isolated runtime invocation prefixes (run from this study directory):

- **Analysis R scripts:** `R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library" OPENBLAS_NUM_THREADS=1 Rscript --vanilla <script.R>`
- **Report R scripts:** `R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/render/library" Rscript --vanilla <script.R>`
- **Pipeline Python tools:** `uv run --project ../.. --locked python ../../scripts/<tool.py>`

## Commands

Run from this directory (`studies/ballinger-2020-jpsp`).

```sh
make verify     # lock tag, manifest and coverage; read-only, run first
make restore    # pinned report library and analysis runtime
make check      # render all six outputs (including manuscript_with_supplement.pdf) and prose audit
make reproduce  # regenerate every result, label, figure and document
```

**Expected duration and resuming (scheduling only):**

- `make restore`: disables the host `renv` cache (`RENV_CONFIG_CACHE_ENABLED=FALSE`) and restores both `env/render/library` and `env/renv/library` into fresh isolated libraries; expect ~3–8 minutes when Ubuntu Noble binaries are served from Posit Package Manager, or ~25–45 minutes if `rstan`/`StanHeaders`/compiled packages build from source. Pipeline Python tools use `uv` from the repository root lockfile, reusing the hash-verified `uv` cache.
- `make check`: ~40–60 seconds to render all six outputs (`manuscript.{html,pdf,docx}`, `supplement.{html,pdf}`, `manuscript_with_supplement.pdf`), run `audit_prose.py`, and verify `results/verdicts.json`.
- `make reproduce`: runs over 100 Stan/brms MCMC fits and bridge-sampling repetitions across `analysis/01_anchor/`, `analysis/02_recode/`, and `analysis/03_tier1/`, plus frequentist checks, Tier 2 diagnostics, figures, and document rendering. Expect roughly **18–24 hours** wall time on 4 cores (`OPENBLAS_NUM_THREADS=1`): ~9 hours for the original-code anchor stage (`analysis/01_anchor/`) and ~13–14 hours for the clean-room recode, Tier 1, Tier 2, figures, and document rendering.
- **Checkpoints and resuming:** All three Bayesian stages write untracked checkpoints under `analysis/01_anchor/checkpoints/`, `analysis/02_recode/checkpoints/`, and `analysis/03_tier1/checkpoints/` and automatically skip completed fits upon re-running `make reproduce` (or re-running individual stages: `Rscript --vanilla analysis/01_anchor/run.R <stage>`, `bash analysis/02_recode/run.sh`, or `Rscript --vanilla analysis/03_tier1/run.R <check_id>`). To force a clean recomputation from scratch, remove those three `checkpoints/` directories before running `make reproduce`.

## Inputs and generated outputs

`replay.json` lists every generated output (`results/`, `manuscript/figures/`, `manuscript/rendered/`), every retained fixed input (`protocol/`, `review/judgements.json`, `intake/adjudications.yaml`, `results/MANIFEST.sha256`), and every comparison rule that is not exact, with its reason. In `analysis/01_anchor/`, three original-author scripts pass hardcoded seeds exceeding R's 32-bit signed integer limit (`7897389996`, `3555599386`, `7225667447`), causing `rstan` to draw random fallback chain seeds on each run; the 29 affected anchor targets and their propagated outputs are covered by MCSE-justified stochastic roles in `replay.json`. Executable check and claim labels are always recomputed by `scripts/verdict_engine.py`; `review/judgements.json` holds model judgements on contested choices (`B1`–`B12`) and is a fixed input.

`data/raw/` and `original/` are never tracked in Git because the OSF deposit (`https://osf.io/z4umr/`) carries no explicit redistribution licence and contains platform metadata (`intake/rights.md`). No login is required. Retrieve all 516 public OSF files listed in `intake/inventory.json`, populate `original/` from `data/raw/upstream/`, and verify every file's SHA-256 digest against `intake/inventory.json`:

```sh
uv run --project ../.. --locked python - <<'PY'
import hashlib, json, shutil, urllib.request
from pathlib import Path

inv = json.loads(Path("intake/inventory.json").read_text())
for entry in inv["files"]:
    dest = Path(entry["path"])
    if dest.is_file() and hashlib.sha256(dest.read_bytes()).hexdigest() == entry["sha256"]:
        continue
    dest.parent.mkdir(parents=True, exist_ok=True)
    urllib.request.urlretrieve(entry["source"], dest)

upstream = Path("data/raw/upstream")
original = Path("original")
if original.exists():
    shutil.rmtree(original)
shutil.copytree(upstream, original)
print("Retrieved OSF deposit and populated original/")
PY
```

Verify every retrieved file against `intake/inventory.json` (must report 516 verified files and exit 0):

```sh
uv run --project ../.. --locked python - <<'PY'
import hashlib, json
from pathlib import Path

inv = json.loads(Path("intake/inventory.json").read_text())
bad = []
for entry in inv["files"]:
    p = Path(entry["path"])
    if not p.is_file() or hashlib.sha256(p.read_bytes()).hexdigest() != entry["sha256"]:
        bad.append(entry["path"])
assert not bad, f"SHA-256 mismatch or missing files ({len(bad)}): {bad[:5]}"
print("Verified", len(inv["files"]), "files against intake/inventory.json")
PY
```

## Cold replay

```sh
make verify
make restore
make check && git checkout -- .
uv run --project ../.. --locked python ../../scripts/cold_replay.py snapshot --study . --reference /tmp/ballinger-2020-jpsp-reference
# retrieve and verify the raw inputs first (see Inputs and generated outputs)
make reproduce
uv run --project ../.. --locked python ../../scripts/cold_replay.py compare --study . --reference /tmp/ballinger-2020-jpsp-reference
```
