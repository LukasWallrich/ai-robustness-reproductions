# Cold audit of miranda-2019-pnas

I audited release commit `064b85846b3320b8eb44c5f3a7909a0eef93d215` in a fresh worktree on `openclaw` on 16 December 2026. The host ran Ubuntu 24.04.4 LTS, Linux 7.0.0-43-generic (x86_64), glibc 2.39, with 4 CPUs and 15.5 GiB RAM. The host tools were R 4.6.1, uv 0.12.17 with CPython 3.13.15, GNU Make 4.3, GCC/G++/GNU Fortran 13.3.0, CMake 3.28.3, pkg-config 1.8.1, Quarto 1.10.18 with Typst 0.15.1 (9dfd3a08), and Poppler 24.02.0.

## 1. Integrity

I ran the commands from `studies/miranda-2019-pnas` before restoring libraries or regenerating any deposited output.

| Command or check | Result | Elapsed |
| --- | --- | ---: |
| `make -n all` | Exit 0. The dry run listed lock and coverage verification, report and analysis restore, analyses, concordance, verdicts, figures, and the document and prose checks in that order. | 0.003 s |
| `make verify` | Exit 0. `Lock verify complete for miranda-2019-pnas` and `Manifest and replay coverage verified`. uv created the worktree's Python environment from the root lock. Its cross-filesystem hardlink fallback copied the locked package into that environment. | 0.685 s |
| `PYTHONPATH= uv run --project ../.. --locked python -` with PyYAML, JSON and TOML parsing | `codecheck.yml` parsed and all 24 manifest paths existed. The README matched both R lockfiles and the repository's Python pin. | 0.107 s |
| README step 2, raw-input retrieval | The third execution finished with exit 0 after two transient GDC connection resets. | 6 min 52.203 s + 14.761 s + 14.552 s |
| README step 3, SHA-256 verification | Exit 0. The shipped verifier verified all 108 required analytical and supporting-information entries. It skipped both absent optional article PDF entries, as documented for headless replay. | 11.897 s |

Both R lockfiles specify R 4.6.1 and renv 1.3.1. The analysis lock lists 217 packages, Bioconductor 3.23, the 2026-12-15 Posit Package Manager snapshot for Ubuntu Noble, and xCell 1.1.0 at Git commit `20e2919eefd37e15af35f29f4944e30697098a28`. The report lock lists 26 packages and confirms the README's knitr 1.52, rmarkdown 2.32, jsonlite 2.0.0, yaml 2.3.12, and digest 0.6.39. The root `.python-version` selects 3.13. The locked Python environment used PyYAML 6.0.3.

I executed the README's two shell blocks unchanged by extracting them with the following commands.

```sh
set -o pipefail
time awk '/^2\. \*\*All 108 required/{section=1} section && /^\x60\x60\x60sh$/{code=1; next} code && /^\x60\x60\x60$/{exit} code{print}' README.md | bash
time awk '/^3\. \*\*Verify retrieved/{section=1} section && /^\x60\x60\x60sh$/{code=1; next} code && /^\x60\x60\x60$/{exit} code{print}' README.md | bash
```

The first two retrieval runs exited 1. Each stopped at a different GDC URL. The unchanged retrieval script skipped already present files on retry. The first failure left its destination absent and the second retry advanced beyond it. The final digest check also verified both recovered entries. The README gives curl three retries and skips existing files. It does not describe restarting the block if a connection reset aborts it.

```text
curl: (56) Recv failure: Connection reset by peer
Traceback (most recent call last):
  File "<stdin>", line 23, in <module>
  File "/home/lukas/.local/share/uv/python/cpython-3.13.15-linux-x86_64-gnu/lib/python3.13/subprocess.py", line 577, in run
    raise CalledProcessError(retcode, process.args,
                             output=stdout, stderr=stderr)
subprocess.CalledProcessError: Command '['curl', '-fsSL', '--retry', '3', '-o', 'data/raw/tcga/ABSOLUTE_scores.tsv', 'https://api.gdc.cancer.gov/data/0e8831f4-dd7e-4673-8624-b4519c2e0d65']' returned non-zero exit status 56.
```

The second traceback had the same frames and error number, ending in this command.

```text
subprocess.CalledProcessError: Command '['curl', '-fsSL', '--retry', '3', '-o', 'data/raw/tcga/TCGASubtype.20170308.tsv', 'https://api.gdc.cancer.gov/data/0f31b768-7f67-4fc4-abc3-06ac5bd90bf0']' returned non-zero exit status 56.
```

A supplemental inventory scan found 107 files under `data/raw/`, all listed in `intake/inventory.json`. The 108th verified entry was `intake/supplement.pdf`. I also compared the three files under `original/` byte-for-byte with their verified copies under `data/raw/upstream/`.

The verification output was as follows.

```text
SKIP optional article PDF (not required by make reproduce): data/raw/upstream/pnas.1818210116.pdf
SKIP optional article PDF (not required by make reproduce): intake/paper.pdf
Verified 108 required analytical/SI entries and 0 optional article PDF entries against intake/inventory.json (2 optional article PDF entries skipped)
```

## 2. Restore and runtime isolation

`make restore` exited 0 in 12 min 44.073 s from empty study R libraries. renv reported 26 report packages installed in 140 s and 211 analysis packages installed in 540 s. The restore recipes disabled the host renv cache and used temporary renv roots.

```sh
R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library" OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 Rscript --vanilla env/verify.R
R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library" OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 Rscript --vanilla /tmp/miranda-cold-064b858.wM6yyZ/runtime.R env/renv.lock
R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/render/library" Rscript --vanilla /tmp/miranda-cold-064b858.wM6yyZ/runtime.R env/render/renv.lock
```

The repository's verification script exited 0 in 31.005 s and printed the following results. The parent also exercised BiocParallel workers and the synthetic xCell fixture. R repeated the two namespace import replacement warnings and the clubSandwich S3 registration message documented in `env/ENVIRONMENT.md`.

```text
Verified 217 pinned imports and the annotation fixture in the child R process.
Verified 217 pinned imports and synthetic helpers in the main R process.
```

The supplementary scratch check read each lockfile with jsonlite, loaded every pinned namespace, compared its normalized R package version to the pin, checked the resolved namespace path and `.libPaths()`, and repeated those assertions with an inherited-environment `Rscript --vanilla` child. It also checked the paths of loaded dependency namespaces. The analysis and report checks exited 0 in 28.527 s and 1.414 s, respectively. Both processes used R 4.6.1 and system OpenBLAS 0.3.26. Each R search path contained the corresponding study library and the R distribution's `/usr/lib/R/library`. The analysis resolved 213 pins from `env/renv/library` and four matching R-recommended pins from the bundled library (MASS 7.3-66, boot 1.3-32, codetools 0.2-20, and lattice 0.23-1). The report resolved all 26 pins from `env/render/library`. Site libraries and the other study library were absent from each search path.

## 3. Documents from deposited results

`make check` exited 0 in 41.102 s. It verified six outputs and 416 manuscript numeric tokens, reported zero hard prose failures and three soft findings, and checked the recomputed verdicts against the deposited verdict file. The soft findings flagged two Results paragraphs with dense numbers (11 in 95 words and 12 in 102 words) and treated the technical term “colorectal” as US spelling.

```sh
audit_tmp=/tmp/miranda-cold-064b858.wM6yyZ
for file in manuscript/rendered/*.pdf; do
  name="${file##*/}"
  pdftoppm -r 85 -png "$file" "$audit_tmp/${name%.pdf}"
done
python3 "$audit_tmp/pages.py"
git checkout -- .
make verify
```

I inspected every page at the page-layout level using labelled sheets from the 85 dpi rasters.

| PDF | Pages inspected |
| --- | ---: |
| `manuscript.pdf` | 10 |
| `supplement.pdf` | 47 |
| `manuscript_with_supplement.pdf` | 57 |

The raster runs finished in 14.348 s. The scratch sheet generator also compared each merged-page raster with its matching standalone raster, in order. All 57 matched pixel-for-pixel (3.700 s including sheet generation). I saw no blank pages, missing figures, or clipped page content at inspection scale. Table S16 leaves a single continuation row on supplement page S32 (merged PDF page 42). The render retains the manuscript's bracketed human sign-off fields on pages 8–9.

After `git checkout -- .` restored the deposited files (0.019 s), `make verify` exited 0 again (0.631 s). It printed `Lock verify complete for miranda-2019-pnas` and `Manifest and replay coverage verified`.

## 4. Full recomputation

No earlier saved directory was supplied. The snapshot command below verified the release and moved 26 generated outputs out of the study in 0.467 s. The snapshot left the deposited manifest in place.

```sh
uv run --project ../.. --locked python ../../scripts/cold_replay.py snapshot --study . --reference /tmp/miranda-2019-pnas-reference-1
make reproduce
uv run --project ../.. --locked python ../../scripts/cold_replay.py compare --study . --reference /tmp/miranda-2019-pnas-reference-1 --save ~/.cache/ai-repro-replay/miranda-2019-pnas/attempt1
```

### Comparison rules

| Ignored path | Reason recorded in `replay.json` |
| --- | --- |
| `results/repro_recode.json` at `/environment/timestamp_utc` | Recode export UTC timestamp varies with each replay run. |
| `results/render_receipt.json`, entire file | Render timestamp and byte digests of rendered outputs that embed build metadata. Extracted document text is compared. |

The deposited `replay.json` declares no output-specific numeric tolerance. The comparator requires exact JSON integer matches and uses the default closed-form limit of `max(1e-10, 1e-8 * max(abs(reference), abs(regenerated)))` when either value is a floating-point number. This allows floating-point rounding differences. It compares JSON structure and other values exactly, decodes PNGs for pixel comparisons, and compares the extracted text of PDFs, HTML, and DOCX as whitespace-separated tokens because these formats embed build metadata.

### Which verdicts depend on fixed judgements

The registered executable rules are on `T1-02-C2` (EXPANDS and Thorsson slopes) and `T1-06-C4` (the tissue-adjusted non-haematopoietic CCLE slope). `review/judgements.json` supplies the following fixed cell labels for the other six legs. The engine combines each leg's cells under the protocol's locked logic.

| Check leg | Cells and fixed labels |
| --- | --- |
| `T1-01-C1` | `ihc_partial` holds. |
| `T1-03-C2` | `andor_site_medians` weakened_uncertain, `andor_adjusted_slope` holds. |
| `T1-04-C3` | `median_order_bounds` holds. |
| `T1-05-C3` | `adverse_majority` weakened_uncertain, `zero_protective` holds. |
| `T1-07-C4` | `erv_negative_breadth` holds. |
| `T1-08-C4` | All six pooled versus within-group cells are indeterminate (`cd276`, `pvr`, `tgfb1` in CCLE and TCGA). |

At claim level, C3 is marked judgement-based because its core leg is `T1-05-C3`. The computed C1 is Untested because it has no eligible core check. C2 and C4 combine their executable core check with protocol-recorded unresolved threats. The claim narratives and the eight Axis B positions are also fixed judgements. B7 is Error, and B1–B6 and B8 are Equally defensible.

### Execution and comparison results

`make reproduce` exited 0 in 25 min 48.770 s without interruption. The primary reconstruction and independent recode each exported 136 target records. The Tier 1 validator reported all eight checks valid. The run completed all four Tier 2 diagnostics, concordance, verdict generation, both figures, and the final `make check`, which again verified six documents and 416 manuscript numeric tokens with zero hard prose failures and three soft findings. The primary reconstruction emitted Cox proportional-hazards diagnostic warnings for GBM, HNSC, LGG, READ, and two pooled fits. These diagnostics are distinct from the registered execution gates.

The comparison exited 0 in 3.988 s and printed `26 files, 36834 numbers, 0 failures, 2 ignored`. The result confirmed both ignored entries listed above. Six unequal numeric leaves passed the default closed-form tolerance. Each stores the same recode ERV partial-RDA stemness F statistic, which changed from `202.19349827919` to `202.193498279189`. The absolute difference was approximately `1e-12` against a limit of `2.02193498e-6`. These were the six tolerated leaves.

```text
results/concordance.json:/values/f5d_cap_erv_p/recode/diagnostics/stemness_F
results/concordance.json:/values/f5d_panel_erv_p/recode/diagnostics/stemness_F
results/concordance.json:/values/p5_erv_rda_p/recode/diagnostics/stemness_F
results/repro_recode.json:/values/f5d_cap_erv_p/diagnostics/stemness_F
results/repro_recode.json:/values/f5d_panel_erv_p/diagnostics/stemness_F
results/repro_recode.json:/values/p5_erv_rda_p/diagnostics/stemness_F
```

I independently compared all label fields in `results/verdicts.json` and all Axis B records. Four claim labels, eight check-leg labels, and 16 cell labels matched the deposited values, as did all eight Axis B records. C1 remained Untested and C2–C4 remained Qualified. Every Tier 1 output reported `execution_status: complete`. All 16 cells were eligible, used the primary route, and had `gate.pass: true`.

| Tier 1 check | Required gates passed |
| --- | ---: |
| T1-01 | 1/1 |
| T1-02 | 2/2 |
| T1-03 | 2/2 |
| T1-04 | 1/1 |
| T1-05 | 2/2 |
| T1-06 | 1/1 |
| T1-07 | 1/1 |
| T1-08 | 6/6 |

### Saved regenerated outputs

The comparator saved the 26 regenerated outputs at `~/.cache/ai-repro-replay/miranda-2019-pnas/attempt1/`. The printed `REGENERATED.json` SHA-256 was `4b75fda98d11ebf942f5ac833d82cfd77cd1dedf3fa024e0045e97e2b8d49030`. I rehashed the metadata and all 26 saved files independently and confirmed the file set and every digest against the metadata.

```text
25279b3ceccc23f17cbfef7a44346633c588ae29f25eb7a756f378fa9001fa35  manuscript/figures/erv-slopes.png
80ca4e6c5f271af624ee54c4db1ac67478ee475797e16f6585ac7f2ef8038a96  manuscript/figures/site-associations.png
d765478a80d9b9f3f7e72e40c974f984ea5de0f110fc236c0fa82d3305929372  manuscript/rendered/manuscript.docx
872471590b84271fa158a1ff4a9264c80e433c4034a18b126ce2b924cd1a2731  manuscript/rendered/manuscript.html
df73815f2b9f0db515efdd1e0eb9da20f22a7b4805757ce70fab9a6a8e3bb5c7  manuscript/rendered/manuscript.pdf
2c189aeb338edb5ba815d8b81c277327fcedd193450140e72a36da4af2506639  manuscript/rendered/manuscript_with_supplement.pdf
d466c616cb9bae96c1c68dae77b0f36a8d6c9e56681f81ab6208d61f533cd9a0  manuscript/rendered/supplement.html
01ef1c187e3a674530c12da8efda60681a00ae7246b738a3cf185084ff622a78  manuscript/rendered/supplement.pdf
63026436d73d7fa35aa453b13cca1d042f509b42fa2c0bb51b5aefd9538a139d  results/concordance.json
73c6ddb436679e895e26efbbae2c4cc1974a2657085c32ca30415dc3e23bbf0b  results/prose_audit.json
396f806a4e171a30acf8e81aed2bbeb40207f3595235a371f7c5910b397561b0  results/render_receipt.json
bdf7da5fc212a244fc764fc3ebfe51478df9656ea9d4d5525b3d86e7f79fd8b1  results/repro_anchor.json
27f3ccc0fc85c6932e925c1f7c0122803958672e9ccf4affd1397ab16d3e5099  results/repro_recode.json
280ccd9e26e7d3e9b3fe08733861d1d5a7e0875f76986260b83a6aedcc5ae6bb  results/tier1/T1-01.json
918fdaafbaa07b5197fb596cb575d031ee75d299dadebc934891514014b3f91d  results/tier1/T1-02.json
13beb8c67efc6c13b285c6a6974ff990c14828ba3432fc353a77537bdf1e7b24  results/tier1/T1-03.json
8aedce28d351e21300f400039775e87aadbe50c844473fd33ac3d1f67bdb2278  results/tier1/T1-04.json
25f8dfc31695092f4b993b8140cccbe159173400b5309a7a17aee7b01706677d  results/tier1/T1-05.json
8b4c928df2c51e14150171cd9b88ef40f0fa76eb25878d33de07f0067eadecc9  results/tier1/T1-06.json
de870fcfc93e226ffde161c0cd54f804d64f5a182c7b6afe37ea1559767c440d  results/tier1/T1-07.json
2c11026e31b0c71bb6258f25bd6974e7a4cca6a62caf565820a0e1717d62c17c  results/tier1/T1-08.json
a195e0ec3a5f5fb607c77db5dd7678584199438a15d353e77a645a30b48569e4  results/tier2/T2-01.json
8bfb041a384ac71e737638c8e105ba6e32bb72226691a22630f643a78c967b03  results/tier2/T2-02.json
c3cea98524fd7d973840088bdf139e0bcce52e1ef6334c30aaa151b830275612  results/tier2/T2-03.json
567f4c5986e45890fbabd660b413ff25f0ac70b1868d4425e5e3255ea4b2efeb  results/tier2/T2-04.json
ad18e835b0a58b602e86fca257f16c0a018333f301b13c11f7189adbc2259207  results/verdicts.json
```

After saving and hashing the regenerated outputs, I restored the deposited files with `git checkout -- .` and reran `make verify`. It passed the lock, manifest, and replay coverage checks. I removed `/tmp/miranda-2019-pnas-reference-1`. The saved regenerated files remain outside the repository.

COLD AUDIT: PASS
