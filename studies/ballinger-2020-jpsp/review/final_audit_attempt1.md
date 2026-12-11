# Ballinger and Crocker cold reproducibility audit, attempt 1

Audited commit `d96b1e0ca947dc680cc8fa9ffba654d183827330` (tag `ballinger-2020-jpsp-release`) from the fresh worktree on branch `t3/cold-repro-audit-1`. The audit began on 2026-12-10 at 17:02 UTC. Commands below were run from `studies/ballinger-2020-jpsp`. The worktree began without raw files, original scripts, R libraries, a project Python virtual environment, or analysis checkpoints. The R restores disabled the host renv cache, and inputs came from the README's OSF commands.

## Host and versions

`openclaw` ran Ubuntu 24.04.4 LTS, x86-64, Linux 7.0.0-43-generic, glibc 2.39, with 4 CPUs and 15 GiB RAM. System tools were R 4.6.1 at `/usr/bin/R` and `/usr/bin/Rscript` (R home `/usr/lib/R`), GCC/G++/GNU Fortran 13.3.0, GNU Make 4.3, OpenBLAS 0.3.26, JAGS 4.3.2, Quarto 1.10.18, Typst 0.15.1, Poppler 24.02.0, Git 2.43.0, `uv` 0.12.17, and OpenSSL 3.0.13. The project Python was CPython 3.13.15 with PyYAML 6.0.3.

## 1. Integrity

| Command | Result | Wall time |
| --- | --- | --- |
| `make -n all` | Exit 0. Listed verification, both restore recipes, analysis, concordance, verdicts, figures, and the document checks in order. | 0.007 s |
| `make verify` | Exit 0. `Lock verify complete for ballinger-2020-jpsp` and `Manifest and replay coverage verified`. | 0.920 s |
| `uv run --project ../.. --locked python -` with a YAML and lockfile probe | Exit 0. PyYAML parsed `codecheck.yml` and every one of its 10 manifest paths existed. The README matched R 4.6.1 in both locks, 205 analysis packages, and the listed versions of `rstan`, `StanHeaders`, `brms` and `bridgesampling`. The README matched the Python 3.13 pin in `../../.python-version`. The root `uv.lock` accepts Python >=3.11, and `uv` selected 3.13.15. | <1 s |
| README retrieval block, from `uv run --project ../.. --locked python - <<'PY'` to its closing `PY` | Exit 0. `Retrieved OSF deposit and populated original/`. | 20 min 17.078 s |
| README inventory verification block with the same invocation | Exit 0. `Verified 516 files against intake/inventory.json`. | 6.994 s |

Phase 1 passed before any deposited artifact was rewritten.

## 2. Restore and runtime isolation

`make restore` exited 0 in 5 min 33.470 s. It built the 26 report packages from source. It installed 198 analysis packages in addition to bootstrapped `renv` and six recommended packages bundled with R. The analysis restore reported `Verified 205 pinned namespaces and synthetic helper checks in R and a clean PSOCK child.`

Using the README prefixes below, a scratch R probe loaded every namespace in each lockfile in a parent process and a fresh `--vanilla` PSOCK child. It checked each selected version and canonical namespace path. The two processes agreed for both libraries. Each session's library path contained only the chosen study library and R's bundled library, with no site library.

```sh
R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/render/library" Rscript --vanilla /tmp/ballinger-cold-audit-1.HuHDsj/check-r-library.R env/render/renv.lock
R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library" OPENBLAS_NUM_THREADS=1 Rscript --vanilla /tmp/ballinger-cold-audit-1.HuHDsj/check-r-library.R env/renv.lock
uv run --project ../.. --locked python /tmp/ballinger-cold-audit-1.HuHDsj/check-python.py
```

- Report probe, 1.384 s. All 26 locked packages resolved under `env/render/library`, including `renv` 1.3.1, `knitr` 1.52, `rmarkdown` 2.32 and `jsonlite` 2.0.0.
- Analysis probe, 12.346 s. Of 205 locked packages, 199 resolved under `env/renv/library`, including `rstan` 2.32.7, `StanHeaders` 2.39.1.1 (Stan 2.39.0), `brms` 2.22.0, `bridgesampling` 1.2-1 and `rjags` 4-17. R supplied the six locked recommended packages `boot`, `codetools`, `lattice`, `MASS`, `nnet` and `rpart` under `/usr/lib/R/library`. The restore's documented host R runtime accounts for that path.
- Python probe, <1 s. The parent and child used this checkout's root `../../.venv/bin/python` and its only `site-packages` directory. The underlying CPython runtime was the `uv`-managed 3.13.15.

## 3. Documents from deposited results

`make check` exited 0 in 49.083 s. It reported `Verified 6 output(s) and 738 manuscript numeric tokens`, `0 hard failures; 0 soft findings` and `Computed verdicts for ballinger-2020-jpsp`.

I ran `pdfinfo` and `pdftoppm -r 100 -png` on all three rendered PDFs. Rasterization took 21.912 s. I reviewed all 11 manuscript pages, 37 supplement pages and 48 combined pages in contact sheets. The figures, portrait and landscape tables, references and page numbering rendered in order. A pixel comparison of the rasters confirmed that each combined page matched its standalone counterpart. There were no blank content pages, clipped figures or tables, or visible code output errors. The manuscript carries the expected human sign-off placeholders on page 10. Poppler `pdfinfo` printed `Syntax Error: Suspects object is wrong type (boolean)` for both standalone PDFs and exited 0 for both. All pages rasterized and the combined PDF produced no such diagnostic.

After the visual inspection I ran `git checkout -- .` followed by `make verify`. The second verification exited 0 in 0.822 s and again returned `Lock verify complete for ballinger-2020-jpsp` and `Manifest and replay coverage verified`.

## 4. Full recomputation

```sh
uv run --project ../.. --locked python ../../scripts/cold_replay.py snapshot --study . --reference /tmp/ballinger-2020-jpsp-reference-1
make reproduce
uv run --project ../.. --locked python ../../scripts/cold_replay.py compare --study . --reference /tmp/ballinger-2020-jpsp-reference-1 --save ~/.cache/ai-repro-replay/ballinger-2020-jpsp/attempt1
```

The snapshot exited 0 in 0.676 s and reported `Moved 25 generated outputs to /tmp/ballinger-2020-jpsp-reference-1`. `make reproduce` started with empty checkpoints at 17:30:55 UTC.

| Invocation | Outcome | Wall time |
| --- | --- | --- |
| Initial `make reproduce` | The command session exited 143 (`SIGTERM`) during T1-02 on 2026-12-11. The last output was at 09:22:23 UTC. | About 15 h 51 min |
| First README resume, `make reproduce` at 09:23:11 UTC | The command session again exited 143 during T1-02. It loaded 63 recode checkpoints and saved the affected fit's primary chain checkpoint at 09:44:41 UTC. The exit had occurred by the 10:19:33 UTC check. | At most 56 min 22 s |
| Second resume, `make reproduce` at 10:20:06 UTC | A temporary `systemd-run --user` service with `RuntimeMaxSec=infinity` ran the same command from the study directory. It passed the interrupted T1-02 fit, completed T1-07, and exited 2 at 15:49:39 UTC after a T1-08 worker error. | 5 h 29 min 33.549 s |
| Third resume, `make reproduce` at 15:52:59 UTC | A second temporary user service ran the same command and loaded the same worktree's checkpoints. It completed T1-08 and T1-09, built concordance and verdicts, rendered figures and documents, and exited 0 at 16:07:44 UTC. | 14 min 45.673 s |
| `cold_replay.py compare` using the command above | Exit 1. `25 files, 119423 numbers, 883 failures, 1 ignored`. | 6.395 s |

The full rerun took 22 h 36 min 49 s elapsed from the initial start to successful recomputation, including restart intervals. The anchor stage alone took about 9 hours. The README estimates 1.5–3.5 hours for the entire replay. The user services were a workaround for two command-session terminations. Host logs showed no associated out-of-memory kill and did not identify the sender of either signal. Neither temporary service was running at the end of the audit.

The second resume ended after T1-08 worker `fit_51513672d2c7b76e` (seed 522120274, 63 observations) failed to produce a checkpoint. This was the only missing T1-08 fit checkpoint. The parallel wrapper reported the error below, and the third resume regenerated that fit successfully with the same command and settings. The worker's underlying error was not printed.

```text
Error in run_jobs(unique(unlist(groups, use.names = FALSE)), grid$jobs) :
  all(vapply(out, function(p) is.character(p) && length(p) == 1L &&  .... is not TRUE
Calls: run_jobs -> stopifnot
In addition: Warning message:
In parallel::mclapply(keys, function(k) fit_job(jobs[[k]], k), mc.cores = 2L,  :
  1 function calls resulted in an error
Execution halted
Error while shutting down parallel: unable to terminate some child processes
make: *** [Makefile:51: reproduce] Error 1
```

The successful resume printed `Valid: T1-01, T1-02, T1-03, T1-04, T1-05, T1-06, T1-07, T1-08, T1-09`. Its final `make check` verified six outputs and 738 manuscript numeric tokens, found zero hard failures and zero soft findings, and validated the recomputed verdicts.

### Gates and verdict labels

All nine Tier 1 outputs were complete. All 36 eligible cells passed their required gates. The same 19 cells were infeasible. Every Tier 1 JSON file matched its deposited bytes, as did `results/repro_recode.json`, `results/verdicts.json`, `results/prose_audit.json` and both figures.

I compared all 20 check labels, six claim labels and 12 contested-choice positions in the deposited and regenerated verdict files. All matched. The 20 check labels and the six claim labels came from executable rules. The claim labels were C1 Qualified, C2 Fragile, C3-A Indeterminate, C3-B Indeterminate, C4 Untested, and C5 Indeterminate. The fixed judgements in `review/judgements.json` supplied the contested-choice positions below and the narrative fields for the six claims. That file contains no check-leg judgements.

| Fixed positions | Choice IDs |
| --- | --- |
| Error | B1, B7, B8 |
| Equally defensible | B2, B3, B4, B5, B6, B9, B10, B11 |
| Inferior | B12 |

### Failed comparisons

| Output | Failed comparisons | Observed change |
| --- | ---: | --- |
| `results/repro_anchor.json` | 565 | Actual chain seeds, point and interval estimates, Monte Carlo diagnostics, and warning records differed. Twenty-nine of 342 target entries differed in value or metadata. |
| `results/concordance.json` | 296 | Anchor changes propagated to concordance entries. The anchor-versus-recode tally changed from 128 to 129 Exact and from 107 to 106 Material discrepancy. The top-level paper-versus-anchor and paper-versus-recode tallies matched. |
| `results/tier2/T2-02.json` | 16 | Anchor-derived estimates and comparisons differed. For example, the Study 4 inclusion Bayes factor changed from 5.002361488856006 to 4.993263864399513. |
| All six rendered documents | 6 | Extracted text differed. In the standalone manuscript formats, the exact matches within printed precision changed from 233 to 232, and the matches within three Monte Carlo standard errors changed from 36 to 37. The supplement also showed changed concordance entries and tallies. |

The released original-code runner requests three seeds above R's signed 32-bit integer limit of 2,147,483,647. The run logged `NAs introduced by coercion to integer range` for these fits. The installed `rstan 2.32.7` implementation of `check_seed` coerces numeric seeds to integers and uses `sample.int` if coercion yields `NA`. The retained seed records identify the resulting chain-seed differences.

| Anchor model | Requested seed | Deposited chain seeds | Regenerated chain seeds |
| --- | ---: | --- | --- |
| `s4.WI_H1_Model` | 7897389996 | 1211886264, 2097011034, 932686270, 1308386193 | 1363629215, 2071275979, 1824678590, 1212397842 |
| `s5.IdentityThreat_CBMC_H1_Model` | 3555599386 | 449297189, 836768360, 1794464666, 1802431109 | 1899604120, 1437201415, 1638845369, 1772789620 |
| `meta.GDValued_CBMC_H1_Model` | 7225667447 | 574704088, 1742235802, 204440244, 427122907 | 679308295, 1487801024, 1491716848, 34711819 |

The regenerated anchor retained all 193 deposited warning records and included 11 additional records. The replay comparison counts a changed list length and position-by-position differences in that list. The report's total therefore includes propagated and repeated differences as well as changes in model estimates.

### Ignored and toleranced comparisons

- `results/render_receipt.json`, whole file. This is the only explicit replay exclusion. It records timestamps and digests of documents that embed build metadata.
- The comparator uses extracted text for the six documents because their formats embed build metadata. All six failed the text comparison. The two PNGs were compared by decoded raster and matched byte for byte.
- The default numeric rule requires exact closed-form integers and allows finite floating-point differences up to `max(1e-10, 1e-8 * max(abs(deposited), abs(regenerated)))`. The six non-identical values accepted by this rule all used its `1e-10` absolute floor. They were the same tiny Bayes factor and its Monte Carlo standard error represented in three files.

| File | Accepted JSON pointers |
| --- | --- |
| `results/repro_anchor.json` | `/values/t9_gdval_bf01/value`, `/values/t9_gdval_bf01/mcse` |
| `results/concordance.json` | `/values/t9_gdval_bf01/reproduced/value`, `/values/t9_gdval_bf01/reproduced/mcse` |
| `results/tier2/T2-02.json` | `/targets/t9_gdval_bf01/paper_vs_anchor/estimate`, `/targets/t9_gdval_bf01/paper_vs_anchor/mcse` |

The Bayes factor changed from `8.080283647663426e-42` to `8.139112391715721e-42`. Its Monte Carlo standard error changed from `2.083487897707275e-43` to `2.0972116748156307e-43`. The associated diagnostics were subject to the same default comparison and some failed it. No replay role was added or loosened.

### Regenerated archive

The comparator saved all 25 regenerated outputs to `~/.cache/ai-repro-replay/ballinger-2020-jpsp/attempt1/`. Its printed `REGENERATED.json` SHA-256 was `dc84f8fd601ded504f7be5c6851573df7c4fa46352cc22f9fd962eda717330bb`. I independently rehashed that manifest and all 25 files. Every digest matched.

| Saved path | SHA-256 |
| --- | --- |
| `manuscript/figures/pooled-threat.png` | `1ff8956cff381c9667f5e3ef11459e99df3ce1d214219fcf6246a842c73a2ac7` |
| `manuscript/figures/survey-trends.png` | `91dc1f6b2d91c7ac70d458e02f337ed77e9e24475e7dbf1fcba5a18e50eb73b8` |
| `manuscript/rendered/manuscript.docx` | `dea3c0baccf1ee5b9c172406f18d713296688aa0047988295dfa5a73df109c77` |
| `manuscript/rendered/manuscript.html` | `ec4f68ca06fbef9cf1e71c1eb1a9f145246b15be904e9d15a53c2d6e5fdbc90d` |
| `manuscript/rendered/manuscript.pdf` | `7dff1a21dd1223cf1b852135e8a93905a2c83520d7b0c3a7cf8e0135adfccfbe` |
| `manuscript/rendered/manuscript_with_supplement.pdf` | `b2635d3f60d6acb839c49248142aa1e5faf66744c374f0a6cc41f19c1a3711ac` |
| `manuscript/rendered/supplement.html` | `726eed3d9f2c8039b767c7d675a8ace98c6b90fcf4375f603f224ad3dfdc3fdd` |
| `manuscript/rendered/supplement.pdf` | `5d42b5e2c42cda8127f6dfc4a641d8a657569c6c33fdbdbf8823a36ee503a192` |
| `results/concordance.json` | `d5c11c84bdea06360d018c73db70d183c8d6bbc4f1908c144e768145a74f8bc5` |
| `results/prose_audit.json` | `6701b821006e9ac34fedbc2c449255aef8c4fdcf26a0b8daea9b28cc376223c7` |
| `results/render_receipt.json` | `0894c0ab70a41f3c4d3c1fa6707b8e14223b86b56199ad5465f886d0122c43bd` |
| `results/repro_anchor.json` | `3378071cd039aee038127431bb2e33d21e8771c82699b1c4272df1298d7d7024` |
| `results/repro_recode.json` | `78a8b38bd58a3919716b06a88936034c068c77f26ecb7f65b279d761fbc6658e` |
| `results/tier1/T1-01.json` | `f118fe6bbbf27dbc1df997f8c130b8aae4f1ffeaef3d526174d7e6a3be1c499b` |
| `results/tier1/T1-02.json` | `57277d17eed45e872a5f0ea96894a645c3e3c19450516a49b34be31086348c52` |
| `results/tier1/T1-03.json` | `51b9e62f58b6f30ccfe0379556d68da5ad5551e618d19a8cb8f53826284264d5` |
| `results/tier1/T1-04.json` | `a202b514a8d4097ae4d1e0293f703106381ec9328743b38deac007f633c35139` |
| `results/tier1/T1-05.json` | `ebab98baba1ef155cc7962abd8db21734f9197b8c853850e9fb045dcb184118d` |
| `results/tier1/T1-06.json` | `08d26fa70b395e68591e75f2c88c972df27e05bb64df6923223908d1bc3ab8ba` |
| `results/tier1/T1-07.json` | `e6b71739fc707ffdb84251b8d795ab9942c753768ee9595e1bd312a182e1a10a` |
| `results/tier1/T1-08.json` | `e2fa7faa601a7874b4741439b0e5ca9a77d4cb1f013f857b7d8b1bc5e1b327f5` |
| `results/tier1/T1-09.json` | `0a3577881f9ee3860304bc64a6ea0bafec98a4694cc8638ff16ab82c4ba8c76a` |
| `results/tier2/T2-01.json` | `6df19f999ead9ed99164fc1d32ad1b8aa781c655880ca99b5f5b98414a78d7f2` |
| `results/tier2/T2-02.json` | `b221ef0b6a72417668431256bd89e59b8c7f7bcdfbe3d464ad5de62919ad4de2` |
| `results/verdicts.json` | `782811e74490a9d9ef9e5b12fe78d506d9f3dd8e2834dfe988e3f2cfd5d64e83` |

After saving the regenerated archive I ran `git checkout -- .` and `make verify` again. The lock tag, deposited manifest and replay coverage all passed. I removed the temporary reference tree at `/tmp/ballinger-2020-jpsp-reference-1`.

COLD AUDIT: FAIL
