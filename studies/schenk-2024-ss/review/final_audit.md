# Schenk et al. (2024) cold audit

Audited release `schenk-2024-ss-release` at `a975a42d3704ae3cad19bf791b723ee8669a1ba3` in a fresh worktree on `openclaw`. The host ran Ubuntu 24.04.4 LTS, Linux 7.0.0-43-generic x86-64, and glibc 2.39, with four CPUs and 15 GiB RAM as reported by `free -h`.

The pipeline ran CPython 3.13.15 via uv 0.12.17 and PyYAML 6.0.3. The host supplied R 4.6.1, GNU Make 4.3, GCC/G++/GFortran 13.3.0, CMake 3.28.3, pkg-config 1.8.1, OpenBLAS 0.3.26, LAPACK 3.12.0, Quarto 1.10.18, bundled Typst 0.15.1 (9dfd3a08), Poppler 24.02.0, Git 2.43.0, and OpenSSL 3.0.13.

## 1. Integrity

All checks below ran from `studies/schenk-2024-ss` before rendering or recomputation.

| Command or check | Result | Wall time |
| --- | --- | --- |
| `git rev-parse HEAD` and `git tag --points-at HEAD` | HEAD and release tag matched the requested commit. The worktree started clean. | |
| `make -n all` | Exit 0. Printed both verification steps, report then analysis restore, analysis and verdict generation, figures, and the nested document checks. | 0.003 s |
| `make verify` | Exit 0. `Lock verify complete for schenk-2024-ss` and `Manifest and replay coverage verified`. uv created a worktree-local virtual environment and fell back to copying from its managed cache when hardlinks were unavailable. | 0.397 s |
| `PYTHONPATH= uv run --project ../.. --locked python -` (YAML and lockfile checks) | PyYAML parsed `codecheck.yml` and all 21 manifest paths existed. README versions matched `env/renv.lock` (R 4.3.0, 165 records, including mice 3.16.0 and nloptr 2.1.1), `env/render/renv.lock` (R 4.6.1, 26 records), and the root `.python-version` (3.13). Python 3.13.15 satisfied the root lock and loaded its pinned PyYAML 6.0.3. | 0.071 s |
| README “Retrieving raw inputs” shell block, executed with `bash -eo pipefail` | Zenodo archive SHA-256 matched `4dab5374f7bbb1073530d430f29f73c6e110d5de29fcad3f5294f8b9c9543c98`. The commands unpacked the ZIP, copied the raw inputs and original scripts, and retrieved both published PDFs. | 3.233 s |
| README “Verifying retrieved inputs” shell block, executed with `bash -eo pipefail` | `Verified all 29 files in intake/inventory.json`. `diff -rq data/raw/upstream original` exited 0 with no output. An additional path check confirmed all 26 files present under `data/raw/` were listed in the inventory. | 0.061 s |

## 2. Restore

`make restore` exited 0 in 6m 53.487s. The report restore printed `Report library ready` after downloading 26 packages. The analysis restore printed `r.deb: OK` for the Posit build, downloaded 155 packages, and completed installation. The Makefile set `RENV_CONFIG_CACHE_ENABLED=FALSE` and a fresh temporary `RENV_PATHS_ROOT` for each restore. The R installs and retrieved inputs came from upstream, using a fresh worktree.

I ran each README `Rscript --vanilla` prefix with an audit probe. The probe checked `Sys.which("Rscript")`, `R.home()`, `.libPaths()`, and the raw DESCRIPTION version and resolved namespace path for every lock record. Each R process changed to a temporary working directory and repeated the checks in a child launched with `system2("Rscript", ...)`. Both probes and the installed-package version checks took 10.121s combined.

| Runtime | Executable and package search path in both processes | Lock coverage |
| --- | --- | --- |
| Analysis R 4.3.0 (2023-04-21) | `env/renv/runtime/bin/Rscript`. Libraries `env/renv/library` and `env/renv/runtime/lib/R/library`. | 165/165 namespaces loaded at the pinned versions. Verified mice 3.16.0, nloptr 2.1.1, and renv 1.0.9. |
| Report R 4.6.1 (2026-06-24) | The documented host `/usr/bin/Rscript`. Libraries `env/render/library` and the host R installation's `/usr/lib/R/library`. | All 26 locked namespaces resolved from `env/render/library` and loaded at the pinned versions, including knitr 1.52, rmarkdown 2.32, and renv 1.3.1. |

The probes found no user or system site libraries in either runtime's search path.

## 3. Documents

`make check` exited 0 in 31.371s using the deposited results. It reported `Verified 6 output(s) and 336 manuscript numeric tokens`, `0 hard failures; 2 soft findings`, and `Computed verdicts for schenk-2024-ss`. The two prose advisories were the category-like word “Robust” in the supplement source and an unattributed “Untested” in the rendered supplement.

I rasterised each of the three freshly rendered PDFs with `pdftoppm -r 110 -png` and visually inspected every distinct page. This covered manuscript pages 1–8 and supplement pages S1–S32. The 40 merged pages matched the 40 component rasters pixel for pixel in sequence. There were no blank pages or visible clipping. Supplement pages S7 and S28 were sparse table continuations. Human sign-off placeholders were visible in the manuscript Statements section, as expected for this release. Before re-rendering, `pdfinfo` on each deposited standalone PDF emitted `Syntax Error: Suspects object is wrong type (boolean)` and still reported its complete page count. The deposited combined PDF counted 40 pages without that diagnostic. Rasterisation after re-rendering exited 0 in 19.419s.

`git checkout -- .` restored the deposited files. The repeated `make verify` exited 0 in 0.287s with `Lock verify complete for schenk-2024-ss` and `Manifest and replay coverage verified`.

## 4. Full recomputation

`uv run --project ../.. --locked python ../../scripts/cold_replay.py snapshot --study . --reference /tmp/schenk-2024-ss-reference-1` exited 0 in 0.171s. It reported `Moved 23 generated outputs to /tmp/schenk-2024-ss-reference-1`.

`make reproduce` exited 0 in 7m 30.537s. The independent recode ran all 20 imputation replicates from seeds `20260401` through `20260420`. The run completed the original-code anchor, all eight registered checks, the retrospective diagnostic, concordance, verdict generation, and both figures. Its nested `make check` verified the six document outputs and 336 manuscript numeric tokens with the same two prose advisories. R emitted boundary singular-fit messages during model fitting.

`uv run --project ../.. --locked python ../../scripts/cold_replay.py compare --study . --reference /tmp/schenk-2024-ss-reference-1 --save ~/.cache/ai-repro-replay/schenk-2024-ss/attempt1` exited 0 in 2.145s and reported `23 files, 6659 numbers, 0 failures, 1 ignored`.

### Gates and verdicts

All eight Tier 1 executions were complete. All 29 evidence-eligible cells passed their gates. The remaining cell, `T1-05/m2_status_clmm_ame`, again exceeded the locked ordinal gradient limit under both quadrature and Laplace estimation. The deposited infeasible status and `T1-05-C2` label `indeterminate` recurred.

All 50 `label` fields in `results/verdicts.json`, including nested fields, were unchanged, and all 10 choice positions matched. Claim labels were C1 `Qualified`, C2 `Qualified`, C3 `Untested`, and C4 `Untested`. The engine recomputed the executable check labels and aggregate claim labels. The five check labels `indeterminate` from fixed judgements in `review/judgements.json` were `T1-02-C3`, `T1-02-C4`, `T1-03-SC3`, `T1-07-C3`, and `T1-07-C4`. The same file supplied the claim takeaways and the B1–B10 choice positions and rationales.

### Comparison treatment

- `results/render_receipt.json` was the sole ignored comparison under `replay.json`. Its wildcard rule covers the build timestamp and digests of files that embed build metadata. The rendered text was compared separately.
- The six document outputs matched as extracted text after whitespace splitting, the comparator's standard treatment for HTML, DOCX, and PDF. The two HTML files also matched byte for byte. In `manuscript.docx`, the differing archive member was `docProps/core.xml`, specifically the created and modified timestamps. The standalone PDFs differed in build timestamps and file identifiers. The combined PDF differed in its trailer file identifier.
- Both PNGs matched in decoded pixels and bytes. All JSON files apart from the render receipt also matched byte for byte. No special numerical tolerances were declared. The default floating-point tolerance was `max(1e-10, 1e-8 × max(abs(deposited), abs(regenerated)))`. Zero non-identical numeric leaves relied on it.

The README commands completed without an undocumented workaround. The second restore of the tracked files used `git checkout -- .` after the comparison. The temporary reference was removed and the archived outputs were kept outside the repository.

### Saved regenerated outputs

The comparison printed SHA-256 `c8080e57c1182c8f79bcc0bb4e0328b06b2e8b2af4513afddedb1353fad223cc` for `REGENERATED.json`. I independently rehashed that manifest and every file it lists under `~/.cache/ai-repro-replay/schenk-2024-ss/attempt1/`. All matched.

```text
154d4a88dc988be2d7b68255361f0a07b568363b74531ce00995cd430cc53085  manuscript/figures/dependence.png
b232a6e13c1071a5a9b619f9f35c3ebbf77191a375437a4a986b3e9297f8a5dd  manuscript/figures/performance.png
c968b498d890e829b075218fc15032bc99be9170d046e16db366be8b1ae299b3  manuscript/rendered/manuscript.docx
ab832fbe1b9aaaf32b58c9e26eb8a32da754b94c284db068b3991f695573ae1b  manuscript/rendered/manuscript.html
dd5a79434081a00ef17684f36df4c937076a9b61979d59fd4931a612f5c131d4  manuscript/rendered/manuscript.pdf
f6096747583dbd3eb1d46d67186934cd6ba3fe24623b1e2dfdb4f360bf88ce00  manuscript/rendered/manuscript_with_supplement.pdf
06b29f57c95b6577a462fc2900c724d1e5d6d36ffa0ffb78f15acedb74ef3e5e  manuscript/rendered/supplement.html
a9380c6fb52032fe76f5ea1c05bdf65dc2c4841aef9bf76c26c9f8641428a629  manuscript/rendered/supplement.pdf
2c71e05ed1b3d4280a4c741cadebb442f737085cf8b50f1a8e86dae1a7d4020d  results/concordance.json
a43c03f783ba962e79d849e12bfbbad53b8fe9f297b75ceafeb7c545305505c0  results/prose_audit.json
0fe049845618433cf2e97b36e734c63cda74ea585892bac18e000e33b671d1db  results/render_receipt.json
60ef98ba7fa1f4fa66979e813a62574ee140d0c0ff23076cedb3797510c6ae37  results/repro_anchor.json
7a46cf021096aef334c8be1d6edb4c5c8dbdb98d822f23defe8d1e65684ee231  results/repro_recode.json
1209284703034a39690386ba680a2adeb2f76c5ef7e32360d1fbd4021087f5ae  results/tier1/T1-01.json
aba98fd3fe6673000a8e32e577b486346ad215db2d2dd8509430bc65079d1c3a  results/tier1/T1-02.json
e54631e14ab0ebc9176249ae155b8c668682f539d90b8a76367c356544e128ae  results/tier1/T1-03.json
24e1e5238bc65b95932d59866aaa9c94892a7416a2e290a79c7127352ef871c3  results/tier1/T1-04.json
e7d78c9940a5b9c285ec019d0b71f5d10cb167aa482065885b0ea2dd2b3ccc63  results/tier1/T1-05.json
7a594f61b2d08aa4ec16118130c8d8c1f1269ad971ff647d3d47cde2d1c316b7  results/tier1/T1-06.json
dc719226acb0b9222b9b096abd86083e288883a15f32a885cdce200ce87dac6c  results/tier1/T1-07.json
7fa48997184c2d641d1479750bff7760f08ca9c10db9336296e69081047d2b92  results/tier1/T1-08.json
799235ba5fbe21ae21baaa432f5e5fd6ce610c43ea2026c29668cdaa387bb9af  results/tier2/T2-01.json
630bcf3fcafedf9e38289469932bd8fafc84a9e204187262b00ed6e6297df845  results/verdicts.json
```

COLD AUDIT: PASS
