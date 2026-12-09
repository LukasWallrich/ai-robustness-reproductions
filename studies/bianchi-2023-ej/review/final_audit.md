# Bianchi et al. (2023) cold audit

I audited release commit `528877c2015ac3520f6c9f714a790ee687fa14e6` (tag `bianchi-2023-ej-release`) on 8 December 2026 from a clean worktree. Commands ran from `studies/bianchi-2023-ej`. The raw data came directly from Zenodo. The worktree began without either R library, a Python virtual environment, or raw inputs.

The host was `openclaw` (Ubuntu 24.04.4 LTS, x86_64, Linux `7.0.0-43-generic`, glibc 2.39, 4 logical CPUs, 15 GiB RAM). Tool versions were R 4.6.1, OpenBLAS 0.3.26, CPython 3.13.15, uv 0.12.17, Quarto 1.10.18, Typst 0.15.1, Poppler 24.02.0, GCC/G++/gfortran 13.3.0, GNU ld 2.42, GNU Make 4.3, pkgconf 1.8.1, and Git 2.43.0.

## 1. Integrity

- `make -n all` exited 0 and printed the verify, restore, analysis, concordance, verdict, figure, and document recipes in order.
- `make verify` exited 0 in 1.073 s, reporting `Lock verify complete for bianchi-2023-ej` and `Manifest and replay coverage verified`. The manifest contains 160 files. I checked this before any deposited file was rewritten.
- PyYAML 6.0.3 parsed `codecheck.yml` and all eight `manifest[].file` paths were present. Both `env/renv.lock` and `env/render/renv.lock` pin R 4.6.1, which matches the README and executable. The root `.python-version` pins Python 3.13, matching the README and the resolved Python 3.13.15. The root `uv.lock` declares Python `>=3.11` and pins the installed PyYAML to 6.0.3.
- I ran the following README block verbatim through `bash -e` in 56.725 s. It reported `data/raw/3 Replication package.zip: OK` and `Verified all 463 raw files against intake/inventory.json`. Counting the actual files under `data/raw/` confirmed exact coverage by the inventory.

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

## 2. Restore

`make restore` exited 0 in 3 min 8.373 s. The report restore built 26 packages from source and reported `Report library ready`. The analysis restore used Noble binaries for 43 packages and reported `Verified 46 locked imports and both Stata readers in R and a clean PSOCK child.`

I used the README's prefixes in separate R 4.6.1 processes. Each probe loaded every package in that runtime's lockfile, then repeated the test in a vanilla PSOCK child. Both probes asserted an identical search path in the parent and child, checked every version against the lockfile, and checked each loaded namespace's path.

```sh
R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/render/library" Rscript --vanilla /tmp/bianchi-cold-audit.u1ZbZzie/probe.R env/render/renv.lock
R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library" Rscript --vanilla /tmp/bianchi-cold-audit.u1ZbZzie/probe.R env/renv.lock
```

- Report parent and child searched `env/render/library` and R's bundled `/usr/lib/R/library`. All 26 locked namespaces resolved from the study library. The versions included renv 1.3.1, knitr 1.52, rmarkdown 2.32, and sass 0.5.0. The probe took 1.373 s.
- Analysis parent and child searched `env/renv/library` and R's bundled `/usr/lib/R/library`. Of 46 locked namespaces, 44 resolved from the study library and two from R's bundled recommended packages, boot 1.3-32 and lattice 0.23-1. The versions included renv 1.3.1, fixest 0.14.2, haven 2.5.5, readstata13 0.11.0, and MatchIt 4.8.2. The probe took 2.055 s.
- The pipeline invocation `uv run --project ../.. --locked python` resolved Python 3.13.15 and PyYAML 6.0.3 from the worktree's root `.venv`, with Python's user site disabled. A subprocess using the same Python executable resolved the same environment.

## 3. Documents

`make check` exited 0 in 34.080 s using the deposited results. The command reported:

```text
Verified 6 output(s) and 712 manuscript numeric tokens
0 hard failures; 0 soft findings
Computed verdicts for bianchi-2023-ej
```

I ran `pdftoppm -r 120 -png "$pdf" "$BIA_AUDIT_SCRATCH/raster/$name/page"` for each of the three PDFs in `manuscript/rendered/` and inspected all 72 rasterised pages, including figures, table continuations, and the transition to the supplement in the combined PDF. Rasterisation took 21.913 s in total. The manuscript had 14 pages, the supplement 22, and the combined PDF 36. Every merged page PNG matched the corresponding standalone page PNG byte for byte in sequence. I saw no blank pages, clipped content, or missing figures or tables. Manuscript page 13 and combined page 13 show the human sign-off placeholders tracked in `SIGNOFF.md`.

`git checkout -- .` succeeded. A second `make verify` exited 0 in 0.949 s and reported `Lock verify complete for bianchi-2023-ej` and `Manifest and replay coverage verified`.

## 4. Full recomputation

```sh
uv run --project ../.. --locked python ../../scripts/cold_replay.py snapshot --study . --reference /tmp/bianchi-2023-ej-reference-1
make reproduce
uv run --project ../.. --locked python ../../scripts/cold_replay.py compare --study . --reference /tmp/bianchi-2023-ej-reference-1 --save ~/.cache/ai-repro-replay/bianchi-2023-ej/attempt1
```

The snapshot exited 0 in 0.873 s and moved 25 generated outputs to the reference directory.

`make reproduce` exited 0 in 1 min 47.705 s. It regenerated the anchor, independent recode, concordance, all nine Tier 1 checks, three Tier 2 diagnostics, figure, verdicts, and six documents. Each anchor and recode result covered 112 targets, with 11 restricted. The nested `make check` verified six outputs and 712 manuscript numeric tokens, found zero hard failures and zero soft findings, and passed the verdict check.

All nine Tier 1 runs completed and all 56 required cell gates passed. Gate counts for T1-01 through T1-09 were 11, 3, 11, 11, 3, 6, 2, 5, and 4.

`compare` exited 0 in 2.032 s and reported `25 files, 40717 numbers, 0 failures, 4 ignored`. I independently compared the deposited and saved verdicts recursively. All 74 labels matched, comprising 56 cell labels, 13 check-leg labels, and five claim labels. C1, C2-A, C2-B, and C4 remained `Qualified`, and C3 remained `Untested` under the registered restriction on data availability.

The 13 directional check legs used executable rules. All five claim labels used the locked aggregation rules. `review/judgements.json` supplied zero check or claim labels. It supplied the interpretations, limits, departures and contested readings for C1, C2-A, C2-B, C3, and C4, and the final choice positions shown below. All ten final and all ten provisional choice positions matched the deposit.

| Fixed final choice positions | Position |
| --- | --- |
| B1, B7, B8 | Inferior |
| B2 | Error |
| B3, B4, B5, B6, B9, B10 | Equally defensible |

### Comparison rules and observed differences

| JSON file | Ignored value | Reason |
| --- | --- | --- |
| `results/render_receipt.json` | Whole file | Timestamps and digests of outputs with build metadata. The comparator checks the rendered text of those documents directly. |
| `results/repro_anchor.json` | `/environment/BLAS` | Host-specific BLAS path. The recorded values matched on this host. |
| `results/repro_anchor.json` | `/environment/platform` | Host-specific platform identifier. The values matched. |
| `results/repro_recode.json` | `/environment/platform` | Host-specific platform identifier. The values matched. |

The default floating-point bound is `max(1e-10, 1e-8 × max(abs(deposited), abs(regenerated)))` for deterministic numerical comparisons. The iterative bound is `max(1e-8, 1e-3 × abs(deposited))` for estimates and derived quantities from the iterative `fixest::fepois` PPML solver, whose convergence tolerance is `1e-8`. The table gives all iterative patterns in `replay.json` and the number of numeric leaves assigned to each by the comparator's first-match order. All 40,717 numeric values compared were equal, including the 321 assigned to the iterative bound.

| File under `results/tier1/` | Iterative pattern | Numeric leaves |
| --- | --- | ---: |
| `T1-05.json` | `/reported/per_child/rate_ratio/*` | 9 |
| `T1-05.json` | `/fits/per_child/*` | 4 |
| `T1-05.json` | `/reported/per_child/log_rate_ratio/*` | 10 |
| `T1-06.json` | `/cells/*/alternative/*` | 36 |
| `T1-06.json` | `/fits/*/poisson/*` | 16 |
| `T1-06.json` | `/reported/*/log_effect/*` | 70 |
| `T1-06.json` | `/reported/*/proportional/*` | 54 |
| `T1-06.json` | `/reported/lf_pre_log/*` | 40 |
| `T1-06.json` | `/reported/emp_pre_log/*` | 40 |
| `T1-06.json` | `/reported/other_interval_levels/*` | 36 |
| `T1-06.json` | `/reported/*/treated_fitted_sum` | 6 |
| `T1-06.json` | `/reported/ihst/log_effect/*` | 0, matched by the earlier log-effect pattern |

The comparator checks extracted text after splitting on whitespace for HTML, DOCX, and PDF because these formats may embed build metadata. Extracted text matched in all six documents. Both HTML files were byte-identical. The three PDFs and the DOCX differed at byte level. In the DOCX, the only changed uncompressed ZIP entry was `docProps/core.xml`, which holds document metadata. The labour-force PNG matched in both pixel content and file bytes.

### Saved regenerated outputs

The comparator saved the outputs under `~/.cache/ai-repro-replay/bianchi-2023-ej/attempt1/`. I independently hashed the saved manifest and each file and verified the saved tree's file list against the manifest.

```text
0e05c30b5dc3288f2ab7d0019db8f6faa569948b536d718fad50963296157ddb  REGENERATED.json
f3e8c64665cc3ee1d427d380ab83c59cdbecc650af2a8820ed596f629206ecfa  manuscript/figures/labour_force.png
85feba737026eb96c70ee69f72548733f9c1d7958c7a10199aff49cd50235743  manuscript/rendered/manuscript.docx
e4244d3fb87e452d951337c73896384e8c48a691a363fd1cf954232505093205  manuscript/rendered/manuscript.html
1184cc82645233ff5388c2464f8a95885581df45d163a1410659b81117299547  manuscript/rendered/manuscript.pdf
1b063723b925457ff1e6fcdef294ee836d1d764b7bf9af66d104b3480b32399d  manuscript/rendered/manuscript_with_supplement.pdf
ef8c502d07a19542c1cad80efdd3b1d6f4d8c879e234543c98806a7bb3a8a475  manuscript/rendered/supplement.html
ab3c6cd1766e1fb1b4a3d40858c63b6c7e8830a5060627b24e7bbf30e5d31d2f  manuscript/rendered/supplement.pdf
16f993849ec2fd6a504f7234f1a66e3396865d070a8b08b2fdfeabf06b8b8032  results/concordance.json
139ab002b4a6ca80f7612aebe4220cc85e63075975badbdd41bbc6eb4c6ecedb  results/prose_audit.json
04ab95f88134f32db3673aa62fbdab4cb0835d2a7e7b9d6f8062802425fa4e2b  results/render_receipt.json
d8c550925848c82ed6fbca2dca84899abf45e4efce7723f2046131ac05d54cbf  results/repro_anchor.json
95ef1b3b40e22dfc9ef8a7f33e1e2ff0719af7f8c10ac74f0da9bcc5332e8189  results/repro_recode.json
df61fee52c72abde3a30e72701748de33c84340499ea1cf760e058b81ac83cb0  results/tier1/T1-01.json
095054340b2ee72c62758b61e7f6d5ccd42b934d75c91dde5706ad9eb12ec3c4  results/tier1/T1-02.json
92ed985fb307313de80980f8b9abcc764ec9a36e7860df63b23044b3109fe0f6  results/tier1/T1-03.json
d53ccd1e00bd5964a2a3ed339979698b5f98f8bbceb4df7078db14d2811fac05  results/tier1/T1-04.json
292ecb390ba66e69d3526c245247d6b973d84779c9659f2f1ad70baab3cce16a  results/tier1/T1-05.json
d6c04dff2954f60ffe856a6c41975e87263754cb85b41d382ef2acc3125ba1b8  results/tier1/T1-06.json
c133e042b0020fd66c4b6ba0650b70529332aae36c9e89355930e41026f1f9b7  results/tier1/T1-07.json
29c19d563790ec3b4446d504fce62d214471d32fa24685bce89b437a90cd4a0d  results/tier1/T1-08.json
4dbc7dbc115ea6eee49b23f7025411c6d01e7cc4b1f4c4a3e52d79c4817dbf91  results/tier1/T1-09.json
9ebe6b9975bd779854999b4d46f8eab73d08f2755331c0029489ae152580ccf7  results/tier2/T2-01.json
f4f3c2aad3aa0ec40d62919bf56591f6164edfa31ed0a0438d0f3e0cc4d4293e  results/tier2/T2-02.json
6af3796d8e5a973597a099d691002fed56e499cf480fd927837794e79954dade  results/tier2/T2-03.json
b34d3ab1e71c9cd8804e7dbd9a07be8f2bece45aed5dab07bb5374ca36c23060  results/verdicts.json
```

After restoring the tracked files with `git checkout -- .`, `make verify` again confirmed the lock, manifest, and replay coverage in 0.956 s.

### Findings

- The README omits HTTPS access to `cloud.r-project.org` for the report restore. Its runtime estimates also do not explicitly account for the report library building from source on Noble. The written command worked with ordinary network access.
- On the deposited standalone manuscript and supplement PDFs, `pdfinfo` 24.02.0 emitted `Syntax Error: Suspects object is wrong type (boolean)` and exited 0. The combined PDF produced no such diagnostic. Text extraction, rasterisation, and visual inspection passed.
- After T1-05, the Tier 1 batch output gave a warning count only, `There were 12 warnings (use warnings() to see them)`.

COLD AUDIT: PASS
