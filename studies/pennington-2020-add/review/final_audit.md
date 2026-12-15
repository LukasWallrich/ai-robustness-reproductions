# Pennington 2020 ADD cold audit

I audited release `pennington-2020-add-release-3` at commit
`02a3a5624de12735c38a9af29c2442ede426a63e` on 2026-12-15 UTC. I ran the
commands from `studies/pennington-2020-add` in a fresh worktree.

## Host and versions

`openclaw` ran Ubuntu 24.04.4 LTS x86-64 with Linux 7.0.0-43-generic,
four logical CPUs, and 15 GiB RAM as displayed by `free -h`. The host
provided R 4.6.1 (2026-06-24), Matrix 1.7-6, MASS 7.3-66, nlme 3.1-171,
boot 1.3-32, ICU 74.2, OpenBLAS 0.3.26 (pthread), and LAPACK 3.12.0.
The pipeline ran with CPython 3.13.15, uv 0.12.17, and PyYAML 6.0.3.
Other observed versions were GCC, G++, and GFortran 13.3.0, GNU Make
4.3, CMake 3.28.3, glibc 2.39, Quarto 1.10.18, Typst 0.15.1 (9dfd3a08),
Poppler 24.02.0, Git 2.43.0, OpenSSL 3.0.13, and Bash 5.2.21.

## Phase 1 — Integrity

The worktree started with no raw data, study R libraries, or pipeline
virtual environment. `time make -n all` exited 0 in 0.004 s and printed
the recipes for verify, restore, analyses, concordance, verdicts,
figures, and check in order. `time make verify` exited 0 in 0.543 s.
It verified the plan lock tag, the 219-file manifest, and replay coverage.
This first invocation also created the local `.venv` from the root lock
and installed PyYAML. uv reported that hardlinking failed and it fell
back to copying the package from its standard download cache.

I parsed `codecheck.yml` with `yaml.safe_load` under
`uv run --project ../.. --locked python -` and confirmed that all 11
manifest paths were files. Both R lockfiles pin 4.6.1 as documented.
The analysis lock contains 103 packages and names the 2026-12-01 Posit
snapshot, which the restore script accesses through the documented
Ubuntu Noble endpoint. The render lock contains 26 packages and includes
all five named report packages. The root `.python-version` pins 3.13
and the running version matched the README's reference build, 3.13.15.
PyYAML matched the 6.0.3 pin in `uv.lock`.

I extracted the third and fourth shell blocks from `README.md` and
ran them verbatim. These commands reproduce the extraction and timing
without retaining the extracted scripts.

```sh
time bash -o pipefail -c 'awk '\''/^\x60\x60\x60sh$/{n++; next} /^\x60\x60\x60$/{if(n==3) exit; next} n==3'\'' README.md | bash'
time bash -o pipefail -c 'awk '\''/^\x60\x60\x60sh$/{n++; next} /^\x60\x60\x60$/{if(n==4) exit; next} n==4'\'' README.md | bash'
```

The retrieval and verification commands both exited 0.

```text
Retrieved/verified 1265 entries (636 unique sources; 0 local-reused, 636 from archive, 0 direct) from https://osf.io/46sn8/
real    2m23.192s

Verified all 1265 files against intake/inventory.json
real    0m0.196s
```

The verified files totalled 55,091,688 bytes. I also checked the raw
directory against the inventory. It contained exactly the 1,263 listed
raw files. `git diff --exit-code` passed before restore.

## Phase 2 — Restore and isolation

`time make restore` exited 0 in 3m42.214s. It installed 26 report
packages and verified the 103 analysis packages, including the pinned
`renv` bootstrap. The restore's child R process confirmed isolated
analysis imports.

I independently ran an R probe with each documented library prefix and
`Rscript --vanilla`. The probe loaded every pinned namespace, checked
its installed DESCRIPTION version and resolved path against its lock
file, and repeated the checks in a child launched with `system2`.
Both processes for each library found exactly their study library and
`/usr/lib/R/library` on `.libPaths()`. Only base and recommended
packages resolved from the latter. The report library included knitr
1.52, rmarkdown 2.32, jsonlite 2.0.0, yaml 2.3.12, and digest 0.6.39.

A Python probe under `uv run --project ../.. --locked python` repeated
the audit in a child invoked as `python`. Both processes used the
worktree's repository-root `.venv/bin/python` at 3.13.15 and imported
PyYAML 6.0.3 from that environment. The standard library resolved from
uv's base interpreter. The independent isolation probes took 8.861 s.

## Phase 3 — Documents from deposited results

`time make check` exited 0 in 30.332 s. It rendered all six documents,
matched 349 manuscript numeric tokens in the HTML and DOCX, and
confirmed that computed verdicts matched the deposit. The prose audit
reported zero hard failures and one advisory (A10 for a paragraph
containing 11 empirical numbers in 78 words).

I rasterised all three freshly rendered PDFs with `pdftoppm -r 90 -png`.
The standalone manuscript and supplement had 8 and 32 pages
respectively. The combined PDF's 40 rasters matched the standalone
rasters in order, byte for byte. Rasterisation and contact-sheet
generation took 13.108 s, and the visual check took approximately 29 s
including rasterisation. I looked at each of the 40 distinct pages.
Text, figures, and tables appeared within the page margins, and
pagination and the manuscript-to-supplement transition were intact.
Some supplement pages had substantial white space around the tables.
Human sign-off markers remained visible in the manuscript as deposited.
Poppler's `pdfinfo` exited 0 for the deposited PDFs. It reported
`Syntax Error: Suspects object is wrong type (boolean)` for each
standalone PDF. Rasterisation completed for both.

I ran `git checkout -- .` to restore the deposited documents and
receipts. A second `time make verify` exited 0 in 0.406 s and again
verified the lock, manifest, and replay coverage. The worktree was clean
before the reference snapshot.

## Phase 4 — Full recomputation

I ran a full replay with no previous regenerated outputs. The snapshot
command moved 26 generated outputs to the reference directory and
exited 0 in 0.247 s.

```sh
uv run --project ../.. --locked python ../../scripts/cold_replay.py snapshot --study . --reference /tmp/pennington-2020-add-reference-3
make reproduce
uv run --project ../.. --locked python ../../scripts/cold_replay.py compare --study . --reference /tmp/pennington-2020-add-reference-3 --save ~/.cache/ai-repro-replay/pennington-2020-add/attempt3
```

`time make reproduce` exited 0 in 2m46.763s without interruption.
The final render and prose audit reproduced the six documents, 349
manuscript tokens, and one advisory. The R run reproduced the documented
rank-deficient non-alcoholic target-present covariance and the negative
residual variance in its complete-case omega diagnostic.

The comparison exited 0 in 1.724 s and reported 26 files, 3,273
numbers, 0 failures, and 3 ignored comparisons. All 2,935 numbers
under the default rule and all 338 under iterative rules matched
exactly. The render receipt changed as expected. The architecture
fields matched. I checked every saved file against its listed SHA-256
digest, including the comparison command's printed digest for
`REGENERATED.json`.

All eight Tier 1 checks completed. I checked their 17 eligible cells
against the registered gates. Gates passed for every cell on the
primary route, with counts of 2, 1, 2, 1, 5, 1, 1, and 4 in check ID
order. Every verdict label agreed with the deposit, including 4 claim
labels, 13 check labels, and 21 cell labels.

| Claim | Regenerated label |
| --- | --- |
| C1 | Qualified |
| C2 | Qualified |
| C3-A | Fragile |
| C3-B | Qualified |

The executable rules determine all claim, check, and cell labels.
The fixed input `review/judgements.json` supplies the nine choice
positions, B1–B9, and the claim commentary. Of those positions, B3 and
B5 are Inferior and the others are Equally defensible. All nine
positions agreed with the deposit.

The regenerated outputs are preserved outside the worktree at
`/home/lukas/.cache/ai-repro-replay/pennington-2020-add/attempt3`.

### Comparison rules

The comparator uses exact matches for integer counts, JSON structure and nonnumeric values. For closed-form floating-point results it allows the larger of `1e-10` absolute or `1e-8` relative to the larger magnitude, to account for numerical rounding. Iterative comparisons allow the larger of `1e-8` absolute or `1e-3` relative to the reference magnitude, to accommodate rounding in iterative estimates. The comparator tests figure scanlines for pixel equivalence. It compares extracted PDF, DOCX, and HTML text after splitting on whitespace because these document formats embed build metadata.

| Output | JSON path | Rule | Reason |
| --- | --- | --- | --- |
| `results/render_receipt.json` | `*` | ignore | timestamps and digests of rendered documents that embed build metadata; rendered text is compared instead |
| `results/repro_anchor.json` | `/environment/platform` | ignore | host architecture triplet recorded as build metadata |
| `results/repro_recode.json` | `/environment/platform` | ignore | host architecture triplet recorded as build metadata |
| `results/repro_anchor.json` | `/values/t1_*_omega/*` | iterative | iterative 1-factor minimum-residual factor analysis (psych::fa, fm = 'minres') and its uniqueness/eigenvalue diagnostics |
| `results/repro_anchor.json` | `/diagnostics/reliability/*/omega` | iterative | iterative 1-factor minimum-residual factor analysis (psych::fa, fm = 'minres') |
| `results/repro_anchor.json` | `/diagnostics/reliability/*/diagnostics/*` | iterative | uniqueness and covariance eigenvalue diagnostics from iterative 1-factor minres factor analysis |
| `results/repro_recode.json` | `/values/t1_*_omega/*` | iterative | iterative 1-factor maximum-likelihood factor analysis (stats::factanal) and its eigenvalue diagnostics |
| `results/concordance.json` | `/values/t1_*_omega/*` | iterative | copies iterative minres and ML McDonald's omega estimates, differences, and diagnostics from repro_anchor.json and repro_recode.json |
| `results/tier1/T1-02.json` | `/cells/mm_ks2014/alternative/*` | iterative | iterative MM-type robust regression (robustbase::lmrob, setting = 'KS2014', fixed seed 20200131) |
| `results/tier1/T1-06.json` | `/cells/display_random_target/alternative/*` | iterative | iterative REML linear mixed-effects optimization (lmerTest::lmer, bobyqa) with Satterthwaite degrees of freedom |
| `results/tier1/T1-06.json` | `/diagnostics/attempts/primary/target/*` | iterative | iterative REML mixed-effects fixed-effect summary (lmerTest::lmer, bobyqa) |
| `results/tier1/T1-06.json` | `/diagnostics/attempts/primary/variance/*` | iterative | iterative REML mixed-effects variance components (lmerTest::lmer, bobyqa) |
| `results/tier1/T1-06.json` | `/diagnostics/variants/*/target/*` | iterative | iterative REML mixed-effects variant fixed-effect summaries (lmerTest::lmer, bobyqa) |
| `results/tier1/T1-06.json` | `/diagnostics/variants/*/variance/*` | iterative | iterative REML mixed-effects variant variance components (lmerTest::lmer, bobyqa) |
| `results/tier2/T2-03.json` | `/reconstruction/*/*_minres/*` | iterative | iterative 1-factor minimum-residual factor analysis (psych::fa, fm = 'minres') |
| `results/tier2/T2-03.json` | `/reconstruction/*/pairwise_ml/*` | iterative | iterative 1-factor maximum-likelihood factor analysis (stats::factanal) |

The three ignored comparisons were the render receipt as a whole and the two analysis architecture fields.


### SHA-256 of saved generated outputs

```text
4a020a14641e50ea582ada3de1f2d8f7e9eeaa834c709cf41af4abc466432454  REGENERATED.json
ffa2682f754316f4bc47e2276996a239d98d8ca1b33e61dace3b7fbff301a230 manuscript/figures/reliability.png
c82cbc5dacecda759580ab6f879675e946832bdf1896a8e4da7cdb9f24042933 manuscript/rendered/manuscript.docx
9522dbac5e9e54750cda295405fb527ef08e44871f9b0a839ace53f5045a9542 manuscript/rendered/manuscript.html
a26eb6525605ef22b8ec9097b29b5b89039e13915cf8d44c57da2886c9028822 manuscript/rendered/manuscript.pdf
c5fcab7a3dbb3fc7a09f1e2b5ea4edc7fe9f0fa3e69a51a2b2e4fc663400f8eb manuscript/rendered/manuscript_with_supplement.pdf
c7be58e186fa53d68cb8db3bae732f1006b440ee12c2cba1791ce5a0bf3df319 manuscript/rendered/supplement.html
9dd48526b08565c70a2aa6e6cc7d61fe9a451a5e4e1035cbb5ec5bde36654523 manuscript/rendered/supplement.pdf
7b5af6491826942083a09fc909578ebffda3b223c7c1ee5533391e8cc70d0083 results/concordance.json
aa456ea5bd92d1149a2e7ea32598f5439f60aebccfb3893da07e189f7e1453d3 results/prose_audit.json
2f4fe60c75ccd4428f97da7cd1913b7abf7fbf806492989d7fa52a9575512d0b results/render_receipt.json
c8039483a46482753aa844233cfd26b4e770aa32c3a705027ed191029c14beb7 results/repro_anchor.json
9d2ef9dda4fe5aca1190dc36222033c3f3fd9b3a0f7b0dd7d2dcf2ed62fc649b results/repro_recode.json
fb82adaf0b6badc57fdb77f0131851c444a380f4397e4b5b9d90c2a10be3f28a results/tier1/T1-01.json
2ddc3676423ce07d700025f113a772daf49740306d7237e8eee7982f0385c274 results/tier1/T1-02.json
bd4ef3e42f81ce9f6d1468593ae60029dafa342566865536257a808165cea260 results/tier1/T1-03.json
e4bb31e2cdeda096be859c8063f34e819e5cf0d94cf261adbc56b78cb8e00eaa results/tier1/T1-04.json
b0b96ab07f6fafb2b445d444e50f68af6f3eb3944d22c8062646b025a81bdbd9 results/tier1/T1-05.json
b9fbf3d31acc123d2c9ca1fd549c8345ae1994a5c1cf6da63a7e87fc4407e6cb results/tier1/T1-06.json
369583fcd431f5680ec62754f8c34962980cf3b7742508ae893b4716f902db7c results/tier1/T1-07.json
c8e5d45fc0442ceb25acf9eb7fe7a52eafc459fb36d469d3e2bad266d6e1773f results/tier1/T1-08.json
0aeb932e3679a909f0b321814530cdd645a4a8e2bf6f431475c6c6072189cec6 results/tier2/T2-01.json
aafd4eeb5b844b455fc2dbfc098903b206476304908aab88c747a047306de84b results/tier2/T2-02.json
2a0b950100eb9e0499175f02d212cb2a893694f81acb18f84d0ec8000f2b6180 results/tier2/T2-03.json
54fbc73ed1bd776f726d170c8478527cbefb42fad01dc7b91a6befa11ad7bb41 results/tier2/T2-04.json
d175b00b81e6778628e9d7d7a278dfd25bac840bf3f021c80b2ea69297f957e7 results/tier2/T2-05.json
bd0bd0ba325cbc400c23a518b28c24e1ca3956879316e096ddab501c7d910849 results/verdicts.json
```

I restored the deposited files with `git checkout -- .` and ran
`make verify` successfully before committing this report. I removed
the temporary reference snapshot.

COLD AUDIT: PASS
