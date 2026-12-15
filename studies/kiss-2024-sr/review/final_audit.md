# Cold audit of kiss-2024-sr

I audited release commit `0981096b4c8743bdcacab5c30e25be2edd727695` on 15 December 2026 from a fresh worktree. The study’s raw inputs and both R libraries were absent at the start. I obtained the workbooks directly from OSF. No files from another checkout were used.

The host was `openclaw` running Ubuntu 24.04.4 LTS on x86-64, kernel 7.0.0-43-generic, glibc 2.39, and four logical CPUs. The host tools were R 4.6.1, CPython 3.13.15 through uv 0.12.17, Quarto 1.10.18 with Typst 0.15.1 (9dfd3a08) and its Libertinus Serif font, Poppler 24.02.0, GCC/G++/GNU Fortran 13.3.0, GNU Make 4.3, CMake 3.28.3, pthread OpenBLAS 0.3.26, ICU 74.2, Git 2.43.0, cURL 8.5.0, and OpenSSL 3.0.13.

## 1. Integrity

I ran all study commands from `studies/kiss-2024-sr`.

- `make -n all` exited 0 in 0.004 s. It scheduled verify, restore, and reproduce in that order.
- `make verify` exited 0 in 0.533 s, before I regenerated any tracked output. It printed `Lock verify complete for kiss-2024-sr` and `Manifest and replay coverage verified`. The annotated tag `kiss-2024-sr-tier1-lock` resolves to commit `eb0a62ddc9bb1699801a5f2fd374c37bce3ed244`. The manifest has 113 entries. uv created this worktree’s `.venv` and fell back to file copying when a hardlink from its package cache was unavailable.
- `uv run --project ../.. --locked python -` with `yaml.safe_load` and a `Path.is_file()` check parsed `codecheck.yml` and confirmed all 10 manifest paths. The same probe checked the two R locks against the README (R 4.6.1, 81 analysis packages from Posit’s 2026-12-01 snapshot, and 26 report packages), the root `.python-version` (3.13, observed 3.13.15), and the PyYAML version from `uv.lock` (6.0.3). The probe took 0.063 s.
- I ran the README download block verbatim. All four cURL invocations and all four copies succeeded in 6.626 s. The downloads were 1,262,762, 62,275, 897,615, and 26,686 bytes in command order.

```sh
mkdir -p "data/raw/upstream/Experiment 1" "data/raw/upstream/Experiment 2" \
         "data/raw/Experiment 1" "data/raw/Experiment 2"
curl -fL "https://osf.io/download/swcg5/" -o "data/raw/upstream/Experiment 1/Raw data.xlsx"
curl -fL "https://osf.io/download/smwcn/" -o "data/raw/upstream/Experiment 1/Music tracks.xlsx"
curl -fL "https://osf.io/download/m36wf/" -o "data/raw/upstream/Experiment 2/Raw data.xlsx"
curl -fL "https://osf.io/download/yd6r9/" -o "data/raw/upstream/Experiment 2/Music tracks.xlsx"
cp "data/raw/upstream/Experiment 1/Raw data.xlsx" "data/raw/Experiment 1/Raw data.xlsx"
cp "data/raw/upstream/Experiment 1/Music tracks.xlsx" "data/raw/Experiment 1/Music tracks.xlsx"
cp "data/raw/upstream/Experiment 2/Raw data.xlsx" "data/raw/Experiment 2/Raw data.xlsx"
cp "data/raw/upstream/Experiment 2/Music tracks.xlsx" "data/raw/Experiment 2/Music tracks.xlsx"
```

- The README inventory check (the `uv run --project ../.. --locked python -c` block) exited 0 in 0.065 s and printed `Verified 8 files against intake/inventory.json`. It matched both byte count and SHA-256 for each upstream and working copy.

## 2. Restore and runtime isolation

`make restore` exited 0 in 3 min 32.501 s. The report restore built 26 packages from source and printed `Report library ready`. The analysis restore printed `Verified 81 locked imports in R and a clean PSOCK child.` The restore disabled the shared renv cache.

I ran independent namespace checks with the README prefixes. The probe loaded every package pinned in the specified lockfile and checked its version and resolved path against the lock and library. It repeated the assertions in a PSOCK worker launched with `--vanilla`, using the worker's inherited library search path.

```sh
R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library" OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 Rscript --vanilla /tmp/kiss-2024-sr-audit.8sSDJ7/check-libraries.R env/renv.lock
R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/render/library" Rscript --vanilla /tmp/kiss-2024-sr-audit.8sSDJ7/check-libraries.R env/render/renv.lock
```

- Analysis (5.748 s): R 4.6.1 resolved all 81 locked versions in the parent and child, with 76 from `env/renv/library` and five bundled recommended packages from `/usr/lib/R/library`. The only two R search roots were those directories. R loaded the expected OpenBLAS backend. During namespace loading, R printed S3 method registration notices for RcppEigen and clubSandwich and the checks passed.
- Reports (1.394 s): R 4.6.1 resolved all 26 locked versions from `env/render/library` in the parent and child. The only other search root was `/usr/lib/R/library`, from which R loaded bundled packages.
- Pipeline Python (0.109 s): `uv run --project ../.. --locked python -` verified the same CPython 3.13.15, worktree-root `.venv`, and PyYAML 6.0.3 module location in the parent and a subprocess launched via `sys.executable`. The worktree’s `.venv/lib/python3.13/site-packages` was the only site-packages directory and user-site imports were disabled. The interpreter and standard library came from the host’s uv-managed Python.

## 3. Documents from the deposited results

`make check` exited 0 in 40.008 s. It printed:

```text
Verified 6 output(s) and 446 manuscript numeric tokens
0 hard failures; 10 soft findings
Computed verdicts for kiss-2024-sr
```

The manuscript's 446 numeric tokens matched between HTML and DOCX. All 10 prose advisories flagged the word “mixed” (two in the manuscript and eight in the supplement).

I used `pdftoppm -r 100 -png` on each of `manuscript/rendered/manuscript.pdf`, `manuscript/rendered/supplement.pdf`, and `manuscript/rendered/manuscript_with_supplement.pdf`, writing the images to a temporary directory. The three files rasterised to 9, 51, and 60 pages, respectively (24.057 s including contact-sheet creation and page matching). I visually inspected all nine manuscript pages and all 51 supplement pages. Each page of the combined PDF had an identical PNG digest to its corresponding visually inspected standalone page. Figures, table continuations, and page numbers were visible throughout. Some supplement tables span page breaks with only one or two rows on the continuation page (for example, S39 and S42). The manuscript retains the human-sign-off placeholders documented in `SIGNOFF.md`. Poppler's `pdfinfo` printed `Syntax Error: Suspects object is wrong type (boolean)` on the standalone deposited PDFs when I checked their page counts. It still reported 9 and 51 pages, and rasterisation of the newly rendered PDFs completed without an error.

`git checkout -- .` restored the deposited outputs in 0.012 s. The second `make verify` exited 0 in 0.334 s and again printed `Lock verify complete for kiss-2024-sr` and `Manifest and replay coverage verified`. The tracked worktree was clean before the snapshot.

## 4. Full recomputation

```sh
uv run --project ../.. --locked python ../../scripts/cold_replay.py snapshot --study . --reference /tmp/kiss-2024-sr-reference-1
make reproduce
uv run --project ../.. --locked python ../../scripts/cold_replay.py compare --study . --reference /tmp/kiss-2024-sr-reference-1 --save ~/.cache/ai-repro-replay/kiss-2024-sr/attempt1
```

The snapshot exited 0 in 0.224 s and moved 25 generated files to the reference directory. I started a fresh `make reproduce` at 12:22:01 UTC with no time limit. Both Methods-based reconstructions exported 130 targets. Their JSON files were byte-identical to the deposit. The anchor finished about 5 min 4 s after start and the independent recode followed about 4 min 36 s later. The singular-fit messages and the anchor's Experiment 2 reaction-time negative-eigenvalue warning are present in the deposited diagnostics.

`make reproduce` exited 0 in 26 min 22.607 s at 12:48:23 UTC. It completed all 1,281 leave-one-participant-out fits and all nine Tier 1 checks. The T1-09 precision rule triggered the extension from 5,000 to 20,000 draws in Experiment 2 for `e2_arousal_rt`. The command regenerated the two Tier 2 diagnostics, concordance, verdicts, and figures, then passed `make check`. The repeat check verified six outputs and 446 manuscript numeric tokens, with zero hard prose failures and the same 10 advisories. The documented commands worked with the documented inputs and host prerequisites.

The compare command exited 0 in 1.982 s and printed `25 files, 17545 numbers, 0 failures, 1 ignored`. The sole ignore rule is `results/render_receipt.json` with leaf `*`, because the receipt records render timestamps and digests of files containing build metadata. The two HTML files, the DOCX, and the three PDFs had identical extracted text after whitespace tokenisation. That is the comparator's standard treatment of documents that embed build metadata. Both figure PNGs were byte-identical. The default JSON float comparison allows the larger of an absolute difference of 1e-10 and a relative difference of 1e-8 against the larger magnitude, to accommodate numerical round-off. No compared numeric value differed, and the replay specifies no additional numeric tolerances.

An independent check of the archived outputs confirmed that all nine registered Tier 1 result files were complete and all 124 eligible cells passed their required gate on the primary route. It compared all four claim labels, 18 check-leg labels, 124 cell labels, and 14 final and provisional methodological positions in `results/verdicts.json`. All 160 fields were unchanged.

- The four computed claim labels, C1–C4, were all `Indeterminate`. Twelve Tier 1 legs covering 84 cells were recomputed from executable rules.
- Six Tier 1 legs covering 40 cells use the fixed cell labels in `review/judgements.json`. They are `T1-05-C4`, `T1-05-C3`, `T1-07-C2`, `T1-08-C1`, `T1-08-C2`, and `T1-08-C3`. All six leg labels remained `indeterminate`. These diagnostic legs are outside the core claim aggregation.
- The fixed methodological positions in `review/judgements.json` were B1 and B5 `Inferior`, B3 `Error`, and B2, B4, B6, and B7 `Equally defensible`. Claim takeaways and limits also come from that file.

### Saved regenerated output digests

The archive is `~/.cache/ai-repro-replay/kiss-2024-sr/attempt1/`. I recalculated every SHA-256 directly from the saved file and matched it against the archive inventory. The `REGENERATED.json` digest also matched the value printed by the compare command.

```text
176c75d4acd328bf3b8445cc84653414e772bbd93d05b079bce964110161c081  REGENERATED.json
510ca9bd75c47c0b5e6a26d00765e61d08b9e834196c2772b9c0677d09cf393b  manuscript/figures/indirect-effects.png
3dc04f7d98156aa060960f58710abc0d4388d538cb0ff5cb7120fa75ea5b77e4  manuscript/figures/music-effects.png
d147413ff79c20ccfd51a7106921ad000bf343385f229d3ba2c12d17443cd928  manuscript/rendered/manuscript.docx
30f1e81dcf2cf5d4245341890363a6ce9938c05a3c471468c106cede7f5978d5  manuscript/rendered/manuscript.html
8449974f0a81c957302cd9ce5df26fba9fef082ef64a6a5a60e12261c065cca8  manuscript/rendered/manuscript.pdf
3249562fadcef4813bf4345967b097df6835f3bdcb83782bcd33a37f299b7913  manuscript/rendered/manuscript_with_supplement.pdf
5dbf1329af20b85ebeb08156b84673e98a9e19299a23cfbbc40f80fc08656dcf  manuscript/rendered/supplement.html
ec27421b6ec16e057a4ac832ddd3a6b518426d78543a6acd4bdd85e90a72f512  manuscript/rendered/supplement.pdf
6d7b271a85d85436af0b891734c014a1a8473aae6b3f670b315cc7c7f577b8aa  results/concordance.json
a5792c72dcdf41bb24bc1c84a2b0a2e49e780ee4f374d2e7418a6094ceeadf7b  results/prose_audit.json
add53854d2ba6fc8be98f8a9a205bfa0940207da5f81208c6e82764039b3646d  results/render_receipt.json
fbfafa393e96dd4aac09fc8ab40cb0fa58554ada75108287a7008f234a1057b2  results/repro_anchor.json
2cbe05a8f0bb8f0b410303e8106afa094bafe298e006efd45d5116c46b61c230  results/repro_recode.json
fd8ca00dc0fa772c940238ab3caa95eefbcc16ba87b74983683ea9608e042fcb  results/tier1/T1-01.json
effb960d6ef9fd8652e02f8913308f9544b7a517aa511254188d65694e3bc304  results/tier1/T1-02.json
6a7671cbe3092ad6088eaa006bc2bb6ebb065fbdee3553d1b123d94ff7261f45  results/tier1/T1-03.json
b6d2887f4ad73eaf936f0f4613eb7a64f5ecac9deb7ce04cce9eb18d328100e5  results/tier1/T1-04.json
a59bf278eef9b6f0c1b5f848772a7f25264c709a328f615c76426a5925d9fae5  results/tier1/T1-05.json
6607c373be732c5132a80ba8d2b3f32697fd8a733a7377c798f4fd2b847fbb3f  results/tier1/T1-06.json
861be991919258dedc4ed0b8689a3c612c88298f93e67f94624bfded5c6365d9  results/tier1/T1-07.json
e5cc2396c711228bc6ff78acb7160e358a7bb4423eb2201e22ee3521f24eb80c  results/tier1/T1-08.json
8f31d1c459e7edc21bcd351b0dce8c4541c99bc71076593e69dde7df60d80a8d  results/tier1/T1-09.json
66095c7d15e2ce9ff1ff7b3acd57dd89efb18bf35adb99e5b43ee3d3bf409570  results/tier2/T2-01.json
74ccfe0a038e21a61524c6273ca19fd13a956870ec2660f93d992e94b77b2a4f  results/tier2/T2-02.json
4896c372cc058ba6e76525e4bb9e8cdce851c30b33a6ae33c8bba4be00495e19  results/verdicts.json
```

I restored the deposited outputs with `git checkout -- .` and ran `make verify` again. The lock, manifest, and replay coverage passed.

COLD AUDIT: PASS
