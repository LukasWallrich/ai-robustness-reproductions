# Xiang et al. (2025) cold audit, attempt 2

Audited commit `522fce6c14a0d09c6f445db2eeb4b34c50062931` on 13 December 2026 from a fresh worktree. Both R libraries, both raw-input directories, and the pipeline virtual environment were absent at the start. The README's locked uv invocation used uv's hash-verified package cache. The R restores disabled renv's host cache.

## Host and versions

`openclaw` ran Ubuntu 24.04.4 LTS, Linux 7.0.0-43-generic x86-64, and glibc 2.39 with four logical CPUs and about 15 GiB RAM. The analysis runtime was R 4.5.3 (2026-03-11) at `/opt/R/4.5.3/bin/Rscript`. The report runtime was R 4.6.1 (2026-06-24) at `/usr/bin/Rscript`. The pipeline used CPython 3.13.15, uv 0.12.17, and PyYAML 6.0.3. GCC, G++, and GFortran were 13.3.0. The installed OpenBLAS package was 0.3.26. Make was 4.3, Git 2.43.0, OpenSSL 3.0.13, and Poppler 24.02.0. Quarto 1.10.18 provided Typst 0.15.1 (`9dfd3a08`), whose font listing included Libertinus Serif.

## 1. Integrity

Commands ran from `studies/xiang-2025-ps`. Elapsed times are wall-clock.

- `make -n all` exited 0 in 0.003 s. It listed verification, both runtime restores, analysis, concordance, verdicts, figures, rendering, and prose audit, in that order.
- `make verify` exited 0 in 0.388 s and printed `Lock verify complete for xiang-2025-ps` and `Manifest and replay coverage verified`. The annotated tag `xiang-2025-ps-tier1-lock` peeled to `36212ca23869f6a50e6e19a126f32292847711d3`. The deposited manifest covered 137 files. uv created the worktree-local virtual environment and used a full file copy after a cache hardlink was unavailable.
- An independent `uv run --project ../.. --locked python -` probe loaded `codecheck.yml` with `yaml.safe_load` and used `Path.is_file()` to confirm all 10 distinct manifest paths. It checked the README against both `renv.lock` files, the root `.python-version`, and `uv.lock` in 0.071 s. The analysis lock specifies R 4.5.3, 170 packages, renv 1.1.4, brms 2.22.0, rstan 2.32.7, StanHeaders 2.32.10, RcppEigen 0.3.4.0.2, and the 2025-06-05 Posit CRAN snapshot. The reporting lock specifies R 4.6.1 and 26 packages, including renv 1.3.1. The root interpreter pin of Python 3.13 is within `uv.lock`'s `>=3.11` range.
- The README's two raw-input Python blocks ran verbatim. The retrieval block exited 0 in 41.729 s. The digest block exited 0 in 0.050 s and printed `Verified all 26 files in intake/inventory.json and original/`.

## 2. Runtime restore and isolation

`make restore` exited 0 in 5 min 39.517 s. The report packages built from source. The analysis restore installed packages from the Posit snapshot, including explicit local installs of MASS, codetools, nlme, nnet, and rpart.

The audit extracted each lockfile's package names and version strings with `jq -r '.Packages|to_entries[]|[.key,.value.Version]|@tsv'`. The probe checked `.libPaths()`, the canonical package directory from `find.package()`, and the verbatim `Version` field of `packageDescription()`. The parent launched the child via the same runtime's `Rscript --vanilla` and inherited library environment. The exact invocations used the README's R prefixes.

```sh
audit_tmp=/tmp/xiang-2025-ps-audit-2.7o03ArRA
time R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library" /opt/R/4.5.3/bin/Rscript --vanilla "$audit_tmp/check-r.R" 4.5.3 "$audit_tmp/analysis-pins.tsv"
time R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/render/library" Rscript --vanilla "$audit_tmp/check-r.R" 4.6.1 "$audit_tmp/render-pins.tsv"
```

The analysis probe exited 0 in 0.569 s. Both processes reported R 4.5.3 and verified all 170 locked packages in `env/renv/library`. The report probe exited 0 in 0.415 s. Both processes reported R 4.6.1 and verified all 26 locked packages in `env/render/library`. Each runtime exposed only its study library and its own bundled R library. The first audit probe compared `packageVersion()` strings verbatim and flagged R's normalisation of hyphens to periods. Reading the DESCRIPTION version field corrected those false mismatches.

## 3. Documents from deposited results

`make check` exited 0 in 30.610 s.

```text
Verified 6 output(s) and 418 manuscript numeric tokens
0 hard failures; 2 soft findings
Computed verdicts for xiang-2025-ps
```

The prose advisories were the word “Robust” in the supplement source (A5) and a paragraph with 15 empirical numbers in 86 words in the manuscript HTML (A10).

```sh
for pdf in manuscript/rendered/*.pdf; do
    stem=$(basename "$pdf" .pdf)
    pdftoppm -r 100 -png "$pdf" "$audit_tmp/pages/$stem"
done
```

Rasterisation of all 84 pages exited 0 in 15.159 s. I visually inspected every distinct page in the 8-page manuscript and 34-page supplement from contact sheets. All 42 combined-PDF page rasters matched the corresponding standalone page rasters pixel for pixel. The pages, figures, tables, and continuations rendered without visible clipping, overlap, or blank pages. Manuscript page 7 retains the human sign-off placeholders. A separate `pdfinfo` probe on the deposited standalone PDFs emitted `Syntax Error: Suspects object is wrong type (boolean)` while returning their page counts. The rerendered PDFs rasterised successfully.

`git checkout -- .` restored the deposited results in 0.026 s. The repeat `make verify` exited 0 in 0.281 s and reported a valid lock, manifest, and replay coverage. The tracked worktree was clean immediately before the snapshot.

## 4. Cold recomputation

No prior saved run was supplied. I ran the full recomputation using these commands.

```sh
uv run --project ../.. --locked python ../../scripts/cold_replay.py snapshot --study . --reference /tmp/xiang-2025-ps-reference-2
make reproduce
uv run --project ../.. --locked python ../../scripts/cold_replay.py compare --study . --reference /tmp/xiang-2025-ps-reference-2 --save ~/.cache/ai-repro-replay/xiang-2025-ps/attempt2
```

The snapshot moved 26 deposited outputs into the reference directory and exited 0 in 0.174 s. `make reproduce` exited 0 in 13 min 33.288 s without interruption. It completed the native anchor, independent recode, eight Tier 1 checks, four Tier 2 diagnostics, concordance, verdicts, figures, and the six-document check. The nested `make check` verified 418 manuscript numeric tokens, reported the same two prose advisories and zero hard failures, and verified the regenerated verdicts. The analysis runtime reported `/usr/lib/x86_64-linux-gnu/openblas-pthread/libblas.so.3` for BLAS.

The comparator exited 0 in 4.524 s.

```text
Saved regenerated outputs to /home/lukas/.cache/ai-repro-replay/xiang-2025-ps/attempt2 (REGENERATED.json sha256: 762a5cc031225cb15270ad12b5d054777c82c634f5dea7b8e071ec5b48bbef74)
26 files, 7237 numbers, 0 failures, 1 ignored
```

### Gates and labels

All 8 Tier 1 checks completed. All 26 eligible cells passed their required gates. The one infeasible cell, `T1-01:exp2_k5`, reproduced its deposited gate outcome. The locked minority-colour simulated mean differed from the integrated expectation by 0.08623 percentage points, or 3.014 Monte Carlo standard errors, exceeding the locked three-MCSE criterion. The bootstrap precision criterion passed.

A separate recursive comparison checked 60 label and choice-position fields in each copy of `results/verdicts.json`, including nested check-cell labels. All matched. The executable check rules and their claim labels were recomputed. The judgement input supplied `T1-07-SC1` and its `two_lines` cell label, both `holds`. It also supplied these choice positions.

| Position | Choice IDs |
| --- | --- |
| Equally defensible | B1, B4, B6, B7, B8, B10 |
| Error | B2 |
| Inferior | B3, B5, B9 |

### Comparison allowances

- The sole ignored comparison was all of `results/render_receipt.json`, as specified in `replay.json`. It contains build timestamps and hashes of files whose build metadata can change. The rendered text was compared separately.
- The comparator matched extracted, whitespace-tokenised text across all six rendered documents because PDF, DOCX, and HTML can embed build metadata. Both HTML files were also byte-identical in this run. For the manuscript and supplement PDFs, the byte differences were confined to metadata and PDF IDs. The combined PDF differed in its PDF IDs, and the DOCX ZIP member changes were confined to `docProps/core.xml`.
- The comparator matched decoded pixels in both PNG figures. Both files were also byte-identical.
- The comparator read JSON structurally. `results/repro_anchor.json` differed only in line wrapping of the `rng_kind` array. The default closed-form floating-point comparison allows absolute difference up to the larger of `1e-10` and `1e-8 * max(abs(reference), abs(regenerated))` to accommodate numerical round-off. All 7,237 compared numeric values matched by equality, so none needed that allowance. The replay declared no iterative or per-field numeric tolerances.

### Saved output SHA-256 digests

I independently hashed `REGENERATED.json` and each of its 26 listed outputs in `~/.cache/ai-repro-replay/xiang-2025-ps/attempt2/`. The manifest hash matched the comparator output and each file hash matched its entry.

```text
ff0eeb8ad5c3b1de2b484511b3af27b15821c5bafbbb6eaf0a2d7828072d0736  manuscript/figures/colour-components.png
eee65b6fe9d96a342f7a3b8a51f2dbec0b4c058061738031c32d5b74061d7151  manuscript/figures/sampling-family.png
caeda6662898c440a8b46103337f0861c8a93cfa3c43a1d6eef7fa7cf8473aab  manuscript/rendered/manuscript.docx
c131ec5df2e8e7a67165638c96e111a9d0700eb0715e1d61ca5183e7191c301e  manuscript/rendered/manuscript.html
5427bc51bd840d48bc0f6aa485084a3e284b9346726f8044a9fb9a3a8b87ec49  manuscript/rendered/manuscript.pdf
c7d9bef5ba39d133b04b44e7422908555ff19738ef68fa3dce32050081f1dc85  manuscript/rendered/manuscript_with_supplement.pdf
0d68688bf243bfad5900ce9f7899a8c0b47496ba412ba7354abb48cac8dcea50  manuscript/rendered/supplement.html
5f80be089f0404f1f3c3afc76c385f9668fe2ee4ea49ce03913fa5375e40ad63  manuscript/rendered/supplement.pdf
d175b1a067acdc5d4819e6a4ae2cff7b31e015ae1591f02a2461809e7793ac27  results/concordance.json
d64a11d990fcdbbbefb3544f2dfaf837c75b0cdb997409bcb2c822172da2f3f5  results/prose_audit.json
f085c73361c59974697ecce77f88fc4740448166d48f0b2f619dc10d70e78b7d  results/render_receipt.json
3bede000ab3ab7c4b8940706d7860e98281afa5d3be3040b0004939ca372dc17  results/repro_anchor.json
8474d386034cbb98037283cab7dcb4d765e7ee9f85f1a5efd22e99eec017ab2c  results/repro_recode.json
ddd3abd22dabed46128f9601b9b2998f62e8eae26853d5b6293da8d866e5762f  results/tier1/T1-01.json
800977273ca176dbff7bdc2ea86e933fb4ce20a49822f3ce2fe7190278c7ef94  results/tier1/T1-02.json
2dd143c4f3765c0850d5fa4f71f2a1e30c8f3ecff95c66611576e0f417fb1136  results/tier1/T1-03.json
601b3287c7799d235cda55bd993d968a0b9d42eb36cf41473c80f08ff8465786  results/tier1/T1-04.json
9afcde189acacea47b38091b01dd8f168ccfdaf352d01231664f89959bd3e443  results/tier1/T1-05.json
affb64660deaa06d58e13c340c88681e572906806ab73d3ebf65a81a858d7f0a  results/tier1/T1-06.json
c52e9ee8499d21145903ca259266ce56dbb8604653a83f95ceb93992feda2c2a  results/tier1/T1-07.json
1b873f8357c1d8d2be25c45a1049b57d2e33b7e0e516fb04498bea7a838ff8be  results/tier1/T1-08.json
86169435f7179ed014528502b846845bf8ed9449b6a098da32c6ee335b79d4a1  results/tier2/T2-01.json
f17ee99174ab36fd1d1a326eba3de5cb3cb08627f19568486bed5ee15ec7734f  results/tier2/T2-02.json
093cdfce8bbc23c5ed5bd6b2745cadb033d6aadf96e3abcd9d600f58854e8fef  results/tier2/T2-03.json
bd8fb1dd704654bed4b23c92a5e360b353d740aff8e56e4c1abd5f7eb1f35ceb  results/tier2/T2-04.json
dac008751170d6da5656b96b76c786085b0e7ddb07aa767ea98feb5795e60431  results/verdicts.json
```

The README commands completed on the documented host without extra setup. The findings were the two prose advisories, the PDF metadata diagnostic, and the visible human sign-off placeholders. The replayed comparison and all required gates passed. The deposited tracked outputs were restored and the temporary reference directory was removed. The regenerated archive remains outside the repository.

COLD AUDIT: PASS
