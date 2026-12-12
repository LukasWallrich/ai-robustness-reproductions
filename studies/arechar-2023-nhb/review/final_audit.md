# Arechar et al. (2023) cold audit

Audit date 12 December 2026 UTC. The audited release commit was
`9b92b8ddc6255894bce572955f12d5a51c4cf500`
(tag `arechar-2023-nhb-release`). I started from a clean worktree with no
study R libraries, downloaded inputs, reference snapshot, or saved replay.
I ran the commands from `studies/arechar-2023-nhb`.

Host `openclaw` ran Ubuntu 24.04.4 LTS (Noble), Linux 7.0.0-43-generic
on x86-64, glibc 2.39, four logical CPUs, and 15.5 GiB RAM. The tools were
R 4.6.1 (`/usr/lib/R`), GCC and GFortran 13.3.0, OpenBLAS 0.3.26
(`openblas-pthread`), Quarto 1.10.18 with Typst 0.15.1, Poppler 24.02.0,
Git 2.43.0, OpenSSL 3.0.13, GNU Make 4.3, CMake 3.28.3, uv 0.12.17,
and CPython 3.13.15 in the worktree's root uv environment.

## 1. Integrity

- `make -n all` exited 0 (0.003 s). It expanded verification, both
  restores, analyses, concordance, verdicts, figures, rendering, and prose
  audit in sequence.
- `make verify` exited 0 (0.464 s). It printed
  `Lock verify complete for arechar-2023-nhb` and
  `Manifest and replay coverage verified`. uv created the worktree
  virtual environment and fell back to copying its hash-verified
  cached dependency because hardlinking was unavailable.
- An independent YAML parse confirmed all nine `codecheck.yml` manifest
  paths exist. The README records R 4.6.1 for both lockfiles (85 analysis
  packages and 26 report packages) and Python 3.13 as selected by the
  root `.python-version` under `uv run --project ../.. --locked`.
  The root `uv.lock` and `pyproject.toml` both declare the supported Python
  range as `>=3.11`.
- The first README input command (`uv run --project ../.. --locked python -`
  with the OSF retrieval and mirror script) exited 0 (85.283 s) and printed
  `Retrieved 42 files listed in intake/inventory.json`. The second README
  input command, using the same Python invocation with the inventory hash
  script, exited 0 (0.103 s) and printed
  `Verified SHA-256 digests for all 42 files in intake/inventory.json`.
  A separate inventory traversal matched every raw path and byte size and
  confirmed all 41 `original/` mirrors byte for byte.

## 2. Restore and runtime isolation

`make restore` exited 0 (208.612 s). It installed 26 report packages from
source and used the Noble binaries for the analysis package restores after
bootstrapping `renv` 1.3.1. The report build's `sass` compilation took
1.6 minutes. The README's 1–3 minute estimate was short by 29 seconds on
this matching Noble host. No additional installation command was needed.
The analysis restore printed:

```text
Verified 85 locked imports, Stata I/O and legacy ROC helpers in R and a clean PSOCK child.
```

I independently used both README `Rscript --vanilla` prefixes to check
`.libPaths()`, each locked namespace's installed version and resolved
path, and the paths of loaded dependencies in the initial R process and
a clean PSOCK child. The report probe took 1.474 s and resolved all 26
locked packages from `env/render/library`. The analysis probe took
5.636 s and resolved 79 locked packages from `env/renv/library`. The
remaining six were the R 4.6.1 bundled recommended packages `boot`,
`KernSmooth`, `lattice`, `MASS`, `Matrix`, and `nlme`, each matching
its lockfile version. Both search paths contained the respective study
library and `/usr/lib/R/library`. Neither used a site library. The two
runtimes reported the same OpenBLAS and LAPACK backends.

The independent probes used the following invocations with an audit
script in scratch space. The probe read the lock with `jsonlite`, loaded
the namespaces, compared `packageDescription()` versions with
`Packages.*.Version`, and repeated the checks with
`parallel::clusterCall()` on a `--vanilla` PSOCK child.

```sh
R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/render/library" Rscript --vanilla /tmp/arechar-cold-audit.uwO4mbp0/probe.R env/render/renv.lock
R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library" Rscript --vanilla /tmp/arechar-cold-audit.uwO4mbp0/probe.R env/renv.lock
```

The pipeline's documented uv invocation resolved CPython 3.13.15 and
PyYAML 6.0.3 in the root worktree's `.venv`. A subprocess started with
`sys.executable` resolved the same virtual environment and YAML module.

## 3. Documents from deposited results

`make check` exited 0 (37.565 s). Its gate output was:

```text
Verified 6 output(s) and 988 manuscript numeric tokens
0 hard failures; 2 soft findings
Computed verdicts for arechar-2023-nhb
```

Both soft findings were A10 in `manuscript/manuscript.qmd`. The main
prose uses the formal verdict categories “Qualified” and “Indeterminate”.
The audit ran with the Makefile's `--advisory-style` setting.

I rasterised the three rebuilt PDFs using these commands:

```sh
audit_pdf=/tmp/arechar-cold-audit.uwO4mbp0/pdf
pdftoppm -r 72 -png manuscript/rendered/manuscript.pdf "$audit_pdf/manuscript"
pdftoppm -r 72 -png manuscript/rendered/supplement.pdf "$audit_pdf/supplement"
pdftoppm -r 72 -png manuscript/rendered/manuscript_with_supplement.pdf "$audit_pdf/merged"
```

Rasterisation took 2.005 s, 3.329 s, and 5.280 s respectively. The page
check (`python3 /tmp/arechar-cold-audit.uwO4mbp0/pdf-pages.py "$audit_pdf"`,
1.492 s) found 14 manuscript and 30 supplement pages. All 44 merged pages
matched those standalone page rasters pixel for pixel in order. I visually
reviewed every distinct page on contact sheets. Pages, figures, and tables
were present, with no visible clipping, blank pages, or rendering failures.
Manuscript pages 5, 7, and 9 have substantial white space around the
figure placement. The release still displays the marked human sign-off
placeholders on manuscript page 13 and the placeholder preprint DOI in
`codecheck.yml`.

`git checkout -- .` restored the deposited files after rendering.
`make verify` then exited 0 (0.337 s) and repeated the lock, manifest,
and coverage success messages.

## 4. Full recomputation

No prior saved attempt was supplied. I ran:

```sh
uv run --project ../.. --locked python ../../scripts/cold_replay.py snapshot --study . --reference /tmp/arechar-2023-nhb-reference-1
OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 make reproduce
uv run --project ../.. --locked python ../../scripts/cold_replay.py compare --study . --reference /tmp/arechar-2023-nhb-reference-1 --save ~/.cache/ai-repro-replay/arechar-2023-nhb/attempt1
```

The snapshot exited 0 (0.232 s) and reported moving 25 generated
outputs to `/tmp/arechar-2023-nhb-reference-1`. The thread settings
followed the README's scheduling guidance.

`make reproduce` exited 0 (429.210 s, 7 min 9 s) without
interruption. The translated anchor and independent recode each wrote
81 targets. The recode reported 75.63 s. All eight Tier 1 checks
completed, all three Tier 2 diagnostic files were regenerated, and
concordance, verdicts, and figures were rebuilt. The nested `make check`
again verified six outputs and 988 manuscript numeric tokens, with zero
hard failures and the same two advisory prose findings. The anchor warned
that original Stata line 528 refers to undefined `false` and that
lines 546–547 use underscored names after creating names without
underscores. Both unavailable S11 branches are documented in the
manuscript and supplement.

The compare command exited 0 (1.815 s) and printed:

```text
Saved regenerated outputs to /home/lukas/.cache/ai-repro-replay/arechar-2023-nhb/attempt1 (REGENERATED.json sha256: 6fd7b39275cdda942ee378e0830b1fb06ae0e199cfd9a397099ab8a44638972d)
25 files, 20102 numbers, 0 failures, 2 ignored
```

### Gates and verdicts

An independent inspection of the saved outputs confirmed all eight
Tier 1 execution statuses were `complete` and all 142 eligible cell
gates passed. Of those, 141 passed on the primary route. The T1-08
`believe_endpoint_contrast` cell passed via registered fallback
`F1` after the primary fit failed its minimum endpoint-count gate.
The nested verdict check validated the registered results and labels.

I recursively compared `results/verdicts.json` in the snapshot and archive.
All 169 claim, check, and cell label fields and all eight design-choice
positions matched. The verdict engine recomputed all executable labels,
including the nine claim aggregates. It drew two cell labels from the
fixed `review/judgements.json` input, with the corresponding leg labels
aggregated from those cells:

- `T1-07-C3-A`, cell `prompt_raw`, and its leg both retained `holds`.
- `T1-07-C3-B`, cell `tips_raw`, and its leg both retained `holds`.

Both judged legs are separate checks outside the core claim aggregation.
The same input supplies the nine claims' narrative fields and the eight
judged design-choice positions. B1 and B6 retained “Inferior”, B2
retained “Error”, and B3, B4, B5, B7, and B8 retained “Equally defensible”.

### Ignored and toleranced comparisons

- `results/repro_recode.json:/environment/elapsed_seconds` was ignored
  because elapsed wall time varies across runs.
- The whole of `results/render_receipt.json` was ignored because its
  timestamps and output digests reflect build metadata. The comparator
  independently matched the rendered documents' extracted text after
  whitespace normalisation.
- The four documents with differing file bytes were `manuscript.docx`,
  `manuscript.pdf`, `supplement.pdf`, and
  `manuscript_with_supplement.pdf`. The text comparison excludes
  build metadata embedded by their formats. Both HTML files were
  byte-identical, and both standalone figure rasters matched.
- `replay.json` declares no numeric tolerance overrides. The default
  floating-point allowance is
  `max(1e-10, 1e-8 * max(abs(reference), abs(regenerated)))`
  for machine-level rounding. Every compared number was numerically
  identical, so no comparison depended on the allowance.

### Saved output SHA-256 digests

I independently recalculated the archive metadata hash and all 25
hashes listed in it. The archive remains in
`~/.cache/ai-repro-replay/arechar-2023-nhb/attempt1/`.

```text
6fd7b39275cdda942ee378e0830b1fb06ae0e199cfd9a397099ab8a44638972d  REGENERATED.json
3b8a167cca3324eed3974bc9971de778bb33a0b594a50bd8951bae7bd7ecfec7  manuscript/figures/country-associations.png
2449e8a02c33f1a3f3c1e0fd970c51342094d5279b4f36967489b5666a8b33f1  manuscript/figures/crowd-accuracy.png
22e8843cfbd3a8585dd8d078896c61319175eca5a0d1f21ea208055e8eb3316b  manuscript/rendered/manuscript.docx
6e4743bfcf0333169ba5defe894f9e95b356a27767a4fe46ca5357c3a7a304f6  manuscript/rendered/manuscript.html
c23e4d330578be1fab735dea7a5cad31e486bc5370cb805ed72e8051703b7897  manuscript/rendered/manuscript.pdf
08b7cb159f7140a6b7712eba37f274781b934bfe931d23d929fdfa3532196a40  manuscript/rendered/manuscript_with_supplement.pdf
d373b6b70caa5a81638396a7abe54acc140da594b7ad26ecf690cda26fd711a1  manuscript/rendered/supplement.html
64069df564fcefa68977f3e9fcd94c511a3702ba16be1c51be6d142aa9e578ee  manuscript/rendered/supplement.pdf
a31dea74073dbbd8fa8765b60e8a6afab89806bf77281d6d9f18c11bc34b7549  results/concordance.json
df262c9679ee39f0ef95516dc2eaa331741a7e0a03ac990bde2408b64720c720  results/prose_audit.json
f121f744706ba0ab96d9ccd02fa6e41cac55e97bc7f83f4931dd5cf9643656dc  results/render_receipt.json
93783abd01f679bc421b36eae3d1b4b44b06f0d1700fe081588efef85e3300ce  results/repro_anchor.json
ce18bdfe51cb9946a8ba86a4b80dd18f3dfe64c981dc68cad425e98145176b00  results/repro_recode.json
7078a7b75df6120a2da98cfc793eaea761ce468eaf1cd21638d47c5768f594ad  results/tier1/T1-01.json
7674b9fff3ac21fcf33060d00fa5d5e266cf2bcadd061a3aba8a096b17868e0f  results/tier1/T1-02.json
5455421b6999cafa5022f66302024bac434b3a579d94f3b33f9420641c33c0a7  results/tier1/T1-03.json
950ced30a10e88b0382c84dc60b3ce8b98d6cae3281ac8c241ec4c88fce39e51  results/tier1/T1-04.json
a89b62ab84506d02bd6fa7136f3e27eaa1411eaefa477a06f643e87a448200a9  results/tier1/T1-05.json
3021bd58a40aa2e55566b454e48d73237e1b46d38b7f442d4bf1bcc8d8f0ef2c  results/tier1/T1-06.json
82f985ad6d30644c2fc0702c7c303b5a763b12f60a1c1407b17a425aee5bcbc1  results/tier1/T1-07.json
bd7ed2b942008c0f9706681e24c022ef865f47df01768f3222b49b982079c984  results/tier1/T1-08.json
167671e68e312de0d10ced95fc090f4da6c8a0fec60b59522a07b8850a5a1cd7  results/tier2/T2-01.json
95297c4175feab2fa4e7277f3a50e687bbb5a46868aee8c001292e39a9cd0600  results/tier2/T2-02.json
922e069039f8697eb13befa3c48b98843b7d5b440ef8c8fff942b690592a2a23  results/tier2/T2-03.json
b8c1be83483b81adf8bc95ed45d90d752e87a905af1ca3af928b35cfab921672  results/verdicts.json
```

Every required README command ran without an undocumented setup step.
The restore took longer than the README's Ubuntu estimate. Document
findings were advisory prose flags, figure-placement white space, and
the marked human sign-off fields.

COLD AUDIT: PASS
