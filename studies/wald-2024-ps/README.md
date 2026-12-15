# wald-2024-ps: robustness reproduction

Robustness reproduction and pre-registered reanalysis of:

> Wald, K. A., Abraham, M., Pike, B., & Galinsky, A. D. (2024). Gender differences in climbing up the ladder: Why experience closes the ambition gender gap. *Psychological Science*, 35(11), 1287–1307. <https://doi.org/10.1177/09567976241266778>

Original data, code, and materials are archived on the Open Science Framework at <https://osf.io/w8e35/> (with the Study 2 preregistration, AsPredicted #89126, at <https://osf.io/2kewz/>). Study 2 data files reflect the authors' 12/08/26 redaction of identifying fields (`OSF_note_12.08.26.docx`).

This directory contains the complete reproduction package for `wald-2024-ps`: intake records, data dictionaries, rights assessment, and SHA-256 input inventory (`intake/`); the pre-registered analysis plan, machine-readable checks, lock receipt, GitHub release metadata, dated software-workaround amendment, and retrospective diagnostic tickets (`protocol/`, locked under tag `wald-2024-ps-tier1-lock`); pinned R analysis and report environments (`env/`); scripts for the native original-code anchor (including an R translation of the nine-line Study 1 Figure 3 Stata script), independent Methods-only clean-room recode, nine Tier 1 checks, four Tier 2 diagnostics, and figures (`analysis/`); saved result JSONs and figures (`results/`, `manuscript/figures/`); Quarto manuscript and supplement sources and rendered outputs (`manuscript/`); code, verdict, and editorial audit records (`review/`); and release-packaging metadata (`Makefile`, `codecheck.yml`, `replay.json`, `SIGNOFF.md`, `submission/`).

## Requirements

- **Reference host and operating system:** `openclaw`, Ubuntu 24.04.4 LTS (`noble`), Linux 7.0.0-43-generic x86_64, glibc 2.39, 4 CPU cores, 15.5 GiB RAM.
- **Pinned runtimes (must match the lockfiles):**
  - Analysis R runtime (`env/renv.lock`, 271 locked namespaces, Posit Package Manager snapshots `2024-10-11` and `2026-12-01` plus GitHub `bwrappers` commit `1816a7d9d6c2c21a7d096a7863c30a9f528f0877`): **R 4.5.3** at `/opt/R/4.5.3/bin/Rscript` (override with `WALD_RSCRIPT` when calling `env/restore.sh` or individual scripts; `analysis/run.sh` defaults to `/opt/R/4.5.3/bin/Rscript`).
  - Report R runtime (`env/render/renv.lock`, knitr/rmarkdown/jsonlite/yaml/digest): **R 4.6.1** at `/usr/bin/Rscript`.
  - Pipeline Python runtime (repository `.python-version` and `uv.lock`): **Python 3.13** (`3.13.15` on the reference host), invoked via `uv` (`uv 0.12.17`, `/home/lukas/.local/bin/uv`).
- **Compilers, BLAS/LAPACK, and document tools (reference host paths and versions):**
  - Build toolchain: `/usr/bin/gcc`, `/usr/bin/g++`, and `/usr/bin/gfortran` `13.3.0`; `/usr/bin/ld` `2.42`; `/usr/bin/make` `4.3`; `/usr/bin/pkg-config` `1.8.1`; `/usr/bin/pandoc` `3.1.3`.
  - BLAS/LAPACK: OpenBLAS `0.3.26` (`/usr/lib/x86_64-linux-gnu/openblas-pthread/libblas.so.3`, `/usr/lib/x86_64-linux-gnu/openblas-pthread/libopenblasp-r0.3.26.so`), run single-threaded (`OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1`).
  - Document rendering and PDF inspection: Quarto `1.10.18` (`/usr/local/bin/quarto`) with bundled Typst `0.15.1 (9dfd3a08)`; Poppler `24.02.0` (`/usr/bin/pdftotext`, `/usr/bin/pdftoppm`, `/usr/bin/pdfunite`).
  - Stata: no Stata executable was installed on the reference host. When `stata` (or `WALD_STATA`) is absent, `analysis/01_anchor/run.sh` automatically runs the verified R translation (`analysis/01_anchor/figure3.R`) of `original/Study 1/study1_marginsplot_stata_code.do`.
- **Isolated runtime invocation prefixes:**
  - Analysis R: `R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library" /opt/R/4.5.3/bin/Rscript --vanilla`
  - Report R: `R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/render/library" Rscript --vanilla`
  - Pipeline Python: `PYTHONPATH= uv run --project ../.. --locked python`
- **Host prerequisites:** the host must already provide R 4.5.3 (`/opt/R/4.5.3/bin/Rscript`), R 4.6.1 (`Rscript` in `PATH`), `uv`, `git` (`2.43.0`), `make` (`4.3`), `openssl` (`3.0.13`), `curl`, `sha256sum`, `quarto` (with Typst), Poppler (`pdftotext`, `pdftoppm`, `pdfunite`), and HTTPS access to Posit Package Manager, CRAN, GitHub, and OSF. Source compilation of archived/GitHub R packages (or non-Ubuntu-Noble hosts) also requires the C/C++/Fortran toolchain and system development libraries for curl, OpenSSL, XML, Git, ICU, GSL, Cairo, and font/image rendering (see `env/ENVIRONMENT.md`). The pipeline tools run with `uv` from the repository root lockfile.

## Commands

Run from this directory.

```sh
make verify     # lock tag, manifest and coverage; read-only, run first
make restore    # pinned report library and analysis runtime
make check      # render all six outputs (including manuscript_with_supplement.pdf) and prose audit
make reproduce  # regenerate every result, label, figure and document
```

**Expected duration (for scheduling only; no step has a time limit):**

- `make verify`: under 5 seconds (read-only).
- `make restore`: R restores disable the host `renv` cache (`RENV_CONFIG_CACHE_ENABLED=FALSE`) and install into `env/render/library` and `env/renv/library` (271 locked namespaces). On Ubuntu Noble x86_64 with Posit binary packages (plus source builds for archived `plyr` 1.8.4 and GitHub `bwrappers`), a fresh restore takes roughly 5–15 minutes; on platforms compiling all packages from source, allow 30+ minutes. Re-running `make restore` when both libraries are already populated completes in under 1 minute (namespace and fixture verification). Pipeline Python commands use `uv run --project ../.. --locked`, reusing uv's hash-verified download cache.
- `make check`: roughly 40 seconds on a 4-core / 15.5 GiB reference host (re-renders all six Quarto/Typst/DOCX/merged PDF outputs, runs the prose audit, and verifies verdicts).
- `make reproduce`: roughly 50 minutes on a 4-core / 15.5 GiB reference host starting without cached checkpoints (~23 minutes for `analysis/01_anchor/run.sh` including Study 1's unvectorized panel reshaping and Figure 3 R translation, ~3 minutes for `analysis/02_recode/run.sh`, and ~24 minutes for Tier 1 `field.R` and `survey.R` across four forked workers with serial 5,000-draw `lavaan` bootstraps, Tier 2 diagnostics, concordance, verdicts, figures, and `make check`; see `analysis/03_tier1/PERFORMANCE.md`).

**Checkpoints and resuming an interrupted run:**

- Untracked checkpoints are written under `analysis/01_anchor/checkpoints/` (temporary staged run directory and patched Study 2 notebook), `analysis/02_recode/checkpoints/` (`study1_results.rds`, `study2_mediation_boot.rds`, `study2_results.rds`), and `analysis/03_tier1/checkpoints/` (content-addressed `.rds` caches for completed `lavaan` bootstrap fits keyed by SHA-256 of model, data, group, draw count, seed, `protocol/checks.json`, `env/renv.lock`, and `fit_sem` body, written atomically via temp file + rename).
- If `make reproduce` is interrupted, re-run `make reproduce` from this directory (or invoke the remaining steps in `analysis/run.sh`). Completed `lavaan` bootstrap fits in `analysis/03_tier1/checkpoints/` are reused automatically with identical results; `analysis/04_tier2/diagnostics.R` reads `analysis/02_recode/checkpoints/study2_mediation_boot.rds`, which `analysis/02_recode/run.sh` produces. For a strictly cache-free cold replay, remove `analysis/01_anchor/checkpoints`, `analysis/02_recode/checkpoints`, and `analysis/03_tier1/checkpoints` before running `make reproduce`.

## Inputs and generated outputs

`replay.json` lists what is regenerated, what is kept during a replay, and every comparison that is not exact, with its reason. Labels with executable rules are always recomputed. `review/judgements.json` holds model judgements and is a fixed input; `analysis/03_tier1/coding/` holds the pre-analysis blinded Study 2 free-response classifications (`coder1.txt`, `coder2.txt`, `SHA256SUMS`) verified and retained during replay. `data/raw/` and `original/` are never tracked in Git (see `intake/rights.md` regarding redistribution terms; the OSF deposit has `node_license: null`).

All 17 unique upstream files are publicly downloadable without a login from <https://osf.io/w8e35/> via the direct OSF URLs in `intake/inventory.json`. Retrieve all 25 inventory paths (`data/raw/` working copies and `data/raw/upstream/` byte-for-byte OSF mirror) and populate `original/` from `data/raw/upstream/`:

```sh
uv run --project ../.. --locked python - <<'PY'
import hashlib, json, shutil, urllib.request
from pathlib import Path

inv = json.loads(Path("intake/inventory.json").read_text())["files"]
by_url = {}
for item in inv:
    by_url.setdefault(item["source"], []).append(item)

for url, items in by_url.items():
    first = Path(items[0]["path"])
    first.parent.mkdir(parents=True, exist_ok=True)
    if not first.is_file() or hashlib.sha256(first.read_bytes()).hexdigest() != items[0]["sha256"]:
        req = urllib.request.Request(url, headers={"User-Agent": "wald-2024-ps-repro/1.0"})
        with urllib.request.urlopen(req) as resp, first.open("wb") as out:
            shutil.copyfileobj(resp, out)
    for item in items[1:]:
        dest = Path(item["path"])
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(first, dest)

upstream = Path("data/raw/upstream")
original = Path("original")
for src in sorted(upstream.rglob("*")):
    if src.is_file():
        dst = original / src.relative_to(upstream)
        dst.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(src, dst)
print(f"Retrieved {len(by_url)} unique OSF files into data/raw/ and original/.")
PY
```

Verify every retrieved file against the SHA-256 digests and byte counts in `intake/inventory.json`, and confirm `original/` matches `data/raw/upstream/` byte for byte:

```sh
uv run --project ../.. --locked python - <<'PY'
import hashlib, json
from pathlib import Path

inv = json.loads(Path("intake/inventory.json").read_text())["files"]
errors = []
for item in inv:
    p = Path(item["path"])
    if not p.is_file():
        errors.append(f"MISSING {p}")
        continue
    data = p.read_bytes()
    if len(data) != item["size"]:
        errors.append(f"SIZE {p}: got {len(data)}, expected {item['size']}")
    digest = hashlib.sha256(data).hexdigest()
    if digest != item["sha256"]:
        errors.append(f"SHA256 {p}: got {digest}, expected {item['sha256']}")
    if p.parts[:3] == ("data", "raw", "upstream"):
        orig = Path("original", *p.parts[3:])
        if not orig.is_file() or hashlib.sha256(orig.read_bytes()).hexdigest() != item["sha256"]:
            errors.append(f"ORIGINAL MISMATCH {orig}")
if errors:
    raise SystemExit("\n".join(errors))
print(f"Verified all {len(inv)} inventory entries and mirrored original/ files.")
PY
```

Reference PDFs (`intake/paper.pdf`, `intake/supplement.pdf`, `intake/preregistration.pdf`) are untracked and are not read by `make check` or `make reproduce`; the published article is available via DOI `10.1177/09567976241266778`, and `intake/preregistration.pdf` is identical by SHA-256 to `data/raw/upstream/Study 2/gender_experience_experiment_prereg.pdf`.

## Cold replay

```sh
make verify
make restore
make check && git checkout -- .
uv run --project ../.. --locked python ../../scripts/cold_replay.py snapshot --study . --reference /tmp/wald-2024-ps-reference
# retrieve and verify the raw inputs first (see Inputs and generated outputs)
make reproduce
uv run --project ../.. --locked python ../../scripts/cold_replay.py compare --study . --reference /tmp/wald-2024-ps-reference
```
