# Cold audit of heiserman-2023-nhb

Audited commit `23a27ad5652343a4d9dcb121c44aaa80014a3a29` in a fresh worktree. Commands ran from `studies/heiserman-2023-nhb`. The host was `openclaw` (Ubuntu 24.04.4 LTS, Linux 7.0.0-43-generic, x86-64, glibc 2.39, 4 cores).

Host tools were R 4.6.1, CPython 3.13.15, uv 0.12.17, Quarto 1.10.18, Quarto's Typst 0.15.1 (9dfd3a08), Poppler 24.02.0, Git 2.43.0, OpenSSL 3.0.13, GNU Make 4.3, GCC/G++/GFortran 13.3.0, CMake 3.28.3, pkg-config 1.8.1, and OpenBLAS 0.3.26 (Ubuntu package `0.3.26+ds-1ubuntu0.1`).

## 1. Integrity before rewriting deposited files

- `make -n all` succeeded (0.004 s). It listed `verify`, the report and analysis restores, the analysis, concordance, verdict and figure commands, and `make check`.
- `make verify` succeeded (0.531 s). It printed `Lock verify complete for heiserman-2023-nhb` and `Manifest and replay coverage verified`. The lock tag `heiserman-2023-nhb-tier1-lock` resolves to `a28bea595dd44ca5a7b9e31980dda0db76c55784`.
- A direct `yaml.safe_load` check under `uv run --project ../.. --locked python -` parsed `codecheck.yml` and verified all six manifest file paths. Both `env/renv.lock` and `env/render/renv.lock` pin R 4.6.1, as documented. The root `.python-version` pins 3.13, the root `uv.lock` permits Python >=3.11, and the documented invocation selected 3.13.15.
- The README's four `curl -fL` downloads and copy commands completed in 5.697 s. The README's inventory command took 0.043 s and printed `OK` for all six inventoried raw paths and all four matching copies in `original/`. The following are the four distinct SHA-256 digests.

| File | SHA-256 |
| --- | --- |
| `combined data OSF.dta` | `e1ed13bba5eda6871b048128a84d5e01730d38bda2ea2e34600516fb9b88b4e4` |
| `manager survey data OSF.dta` | `a0bffbd3ea6d424c0b6580ac194a246c3b26993e2cdb78212ea702460576d5b9` |
| `replication code.do` | `f4630ab3443e949bd66d15434f94f53a319d923488f86e3b2a8e6ebfbd7aff6d` |
| `41562_2023_1703_MOESM4_ESM.xlsx` | `9794d25a2c9aebb6b1982c391654a45808c0af702b5ab746b8d019d788c3a7ba` |

## 2. Restore

`make restore` exited 0 in 4 min 0.184 s. It built 26 report packages from source and installed 85 analysis packages from the Posit snapshot binaries. The commands ran with the host `renv` cache disabled. Inputs and R libraries started absent in this worktree.

With each README invocation prefix, I checked `.libPaths()` and resolved the path and exact version of each locked package. Each R process then ran the same probe in a child `Rscript --vanilla`.

| Runtime | Version and library paths in both processes | Locked packages |
| --- | --- | --- |
| Analysis | R 4.6.1, `env/renv/library` and `/usr/lib/R/library` | 89 matched. R's standard library supplied the locked recommended packages `boot`, `MASS`, `Matrix`, and `mgcv`. Study packages included haven 2.5.5, TMB 1.9.23, and nloptr 2.2.1. |
| Report rendering | R 4.6.1, `env/render/library` and `/usr/lib/R/library` | All 26 locked packages resolved from the study library, including knitr 1.52 and rmarkdown 2.32. |
| Pipeline | `uv run --project ../.. --locked python` selected CPython 3.13.15 and PyYAML 6.0.3 from the worktree root's `.venv`. A child `python` resolved the same interpreter and dependency. | PyYAML 6.0.3 |

## 3. Documents from deposited results

`make check` exited 0 in 39.556 s. It printed:

```text
Verified 6 output(s) and 1009 manuscript numeric tokens
0 hard failures; 0 soft findings
Computed verdicts for heiserman-2023-nhb
```

I rasterised `manuscript.pdf`, `supplement.pdf`, and `manuscript_with_supplement.pdf` with `pdftoppm -r 82 -png <pdf> <output-prefix>` for the deposited and re-rendered versions (10.991 s and 10.598 s). I inspected the 32 distinct pages (13 manuscript and 19 supplement), including the landscape tables, both figures, and the boundary between the manuscript and supplement. I found no blank or clipped pages. The standalone PDFs matched the corresponding combined pages pixel for pixel in both versions, and every re-rendered page matched its deposited page (3.244 s for the pixel checks and contact-sheet generation).

An additional `pdfinfo` probe emitted `Syntax Error: Suspects object is wrong type (boolean)` for the manuscript and supplement standalone PDFs on both versions. The probe returned 0 and `pdftoppm` rasterised all pages successfully. The combined PDF produced no such diagnostic. The in-document human sign-off placeholders were visible on manuscript page 12.

After `git checkout -- .`, `make verify` again printed `Lock verify complete for heiserman-2023-nhb` and `Manifest and replay coverage verified` (0.487 s).

## 4. Full recomputation and comparison

The snapshot moved 24 deposited outputs to the reference directory (0.292 s). The full replay completed on its first run (1 min 8.885 s) and again verified six renders, 1,009 manuscript numeric tokens, zero hard prose failures, and zero soft prose findings. The comparison took 1.859 s and printed `24 files, 19254 numbers, 0 failures, 2 ignored`.

```sh
uv run --project ../.. --locked python ../../scripts/cold_replay.py snapshot --study . --reference /tmp/heiserman-2023-nhb-reference-3
make reproduce
uv run --project ../.. --locked python ../../scripts/cold_replay.py compare --study . --reference /tmp/heiserman-2023-nhb-reference-3 --save ~/.cache/ai-repro-replay/heiserman-2023-nhb/attempt3
```

All eight Tier 1 checks reported `execution_status: complete`. All 19 eligible cell gates passed on the primary route. T1-02, T1-04, and T1-06 completed 5,000, 20,000, and 5,000 bootstrap draws, respectively, with zero failed draws. The replay logged boundary singular fits for zero estimated study variance and recorded the excluded blank Study 1 row.

`cmp` confirmed that the regenerated and deposited `results/verdicts.json` were byte-identical. This covers all four claim labels, 12 check-leg labels, 19 cell labels, and all methodological positions. C1, C2, and C3 were `Qualified`. C4 was `Untested`. T1-08-C1 and T1-08-C2 had the leg label `weakened_uncertain`, including the `adv_ctrl` and `dis_adv` cells respectively. The other leg and cell labels were `holds`. Every claim, leg, and cell label was computed. The B1–B8 methodological positions come from the fixed `review/judgements.json`. B4 was `Inferior`, and B1–B3 and B5–B8 were `Equally defensible`. Fixed judgements also supply claim narrative fields.

### Comparison rules and observed differences

| Comparison | Rule and reason |
| --- | --- |
| `results/render_receipt.json` (entire file) | Ignored under `replay.json` because it contains timestamps and digests for documents that embed build metadata. The rendered content is compared separately. Its raw SHA-256 differed. |
| `results/repro_anchor.json`, `/environment/blas` | Ignored under `replay.json` because the BLAS provenance path is host-specific. The raw file nevertheless matched. |
| Numeric result leaves | The default closed-form rule requires exact integer equality and allows finite floating-point differences up to `max(1e-10, 1e-8 * max(abs(reference), abs(regenerated)))` for numerical roundoff. There were no observed numeric differences in compared leaves and no explicit iterative or tolerance roles. |
| `manuscript/figures/core_intervals.png` | Compare decoded image data so PNG encoding metadata does not affect the comparison. The file also matched byte for byte. |
| `manuscript.html`, `supplement.html`, `manuscript.docx`, `manuscript.pdf`, `supplement.pdf`, and `manuscript_with_supplement.pdf` under `manuscript/rendered/` | Compare extracted text token for token, ignoring whitespace and container build metadata. Both HTML files also matched byte for byte. The DOCX and three PDFs had different raw SHA-256 digests. |

I also rasterised the three regenerated PDFs with `pdftoppm -r 82 -png` (9.924 s). All 64 page rasters, including the pages repeated in the combined PDF, matched the deposit. The README commands were sufficient on this host.

### Saved regenerated outputs

The archive is `~/.cache/ai-repro-replay/heiserman-2023-nhb/attempt3/`. I independently verified the printed `REGENERATED.json` SHA-256 and each saved file digest.

| File | SHA-256 |
| --- | --- |
| `REGENERATED.json` | `b8b120903b12371d1971f86ebaa1245bbb50b40d693515b2063e4af64b7464f8` |
| `manuscript/figures/core_intervals.png` | `ac141f8469fd9d62a56c0e4f8cab02a5bfd77cec046060183de2738296646fb8` |
| `manuscript/rendered/manuscript.docx` | `1629917dd97dd5addbc3c530c3c7fb4c11aad4d930f17aecde23471ee649ee34` |
| `manuscript/rendered/manuscript.html` | `cc0b12d727f8c5f1cf94ca235cf264b0210e79c1c02526961cef59112a1bfff8` |
| `manuscript/rendered/manuscript.pdf` | `aeea44a22a9e8b6759c51f984d8ea40472f2c7c67602cedbf4bfd4f5862044c2` |
| `manuscript/rendered/manuscript_with_supplement.pdf` | `64b96e5978124f71673e6cdbf20f13862baab9b84d4f4cf3fff52612624e406d` |
| `manuscript/rendered/supplement.html` | `18f771527e018bba6f1420625056214e83471fd75da391ae6f8c3faba67edfbc` |
| `manuscript/rendered/supplement.pdf` | `5326f4f474041ddab58dfe0918d5a985f6e7b01219e306b0120ad6e6ee15d86f` |
| `results/concordance.json` | `f7e829dd583aaa9c2c041a313977fa6e9eff0636a79a9fdac85996300d377fc3` |
| `results/prose_audit.json` | `43309904c83e339370a1d77d15e0eb947dc3a7c12b7f211cd1da4cdc992fcc8e` |
| `results/render_receipt.json` | `492b30b0f59f8fcf5171d165632c7eb5bc2fdf1870b3cbca39c460a24ec50a68` |
| `results/repro_anchor.json` | `0a9b3e40abbead0eec9062ddd5a24c8db40f3b0d1e30ad60a2b6a5369ebaa04a` |
| `results/repro_recode.json` | `87e7fed222afbdda101c3a3f78802dca4b15404c6b19b93716c49a86f5ca49f2` |
| `results/tier1/T1-01.json` | `4e17305d7fd45b65b4c53bb30f4adc440cb70f850c4da13418fc930af65f53ce` |
| `results/tier1/T1-02.json` | `d63de4a807678e0affd4b1c40ae15d36c6cfceeab358e14d7fd36be23ccfdc26` |
| `results/tier1/T1-03.json` | `d7fe24577d3c4643e2e16a5c12aba175bb104261d5d230483f59a7382ce2f83f` |
| `results/tier1/T1-04.json` | `9c26f8efe0b36f049391a2f1c138c0b9fe9e7d227eef02200fea7c9999f14cd8` |
| `results/tier1/T1-05.json` | `e23ecb6de59f5bfbe77ec175dd75863da7668014d2f0236fbfee8f2ca4540929` |
| `results/tier1/T1-06.json` | `3ca35361346b75ad578467b1cf602011bdaa01bb8f2422e67fc162efdaae14c0` |
| `results/tier1/T1-07.json` | `6e94abfb5191bff5790e6c8e97d01dea4ad62b34cf54932cdad1f273f6a9e06f` |
| `results/tier1/T1-08.json` | `13f73e140c50dcbd173f1b28d6821b084b47f29358c5f56dbab698ef86647af0` |
| `results/tier2/T2-01.json` | `b4d57730196b30784709afa7c15eefbe7c49ac8063b5d9e67159c006afff240b` |
| `results/tier2/T2-02.json` | `de35973bc7e87b4a6b232d1db0bfaf9682160b1e950596a3542abcc135650c9f` |
| `results/tier2/T2-03.json` | `cd1faf8313f0c17259ff183e922726ccf3f2c4c1b07e0218b0af768dc6aff3de` |
| `results/verdicts.json` | `ec33d95381d6f2acaeb038247b8c96218da0d80c22a38a35d70e4a3bcbf4495d` |

COLD AUDIT: PASS
