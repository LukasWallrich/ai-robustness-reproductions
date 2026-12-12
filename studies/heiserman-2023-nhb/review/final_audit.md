# Cold audit

I audited commit `d12009cc5fed36dfd66018e6191ac16239562ace` (tag
`heiserman-2023-nhb-release-2`) from a clean worktree on 12 December 2026.
All commands below ran from `studies/heiserman-2023-nhb` unless specified.
The audit used the checkout's own environments, direct upstream downloads, and
the deposited outputs at the release commit as its reference.

## Host and versions

- `openclaw`, Ubuntu 24.04.4 LTS, Linux 7.0.0-43-generic x86-64, glibc 2.39,
  4 CPUs, and 15.5 GiB RAM.
- Host R and Rscript 4.6.1, CPython 3.13.15, uv 0.12.17, and PyYAML 6.0.3.
- GCC, G++, and GFortran 13.3.0, GNU Make 4.3, CMake 3.28.3, pkg-config 1.8.1,
  and OpenBLAS 0.3.26 (pthread).
- Quarto 1.10.18 with bundled Typst 0.15.1 (9dfd3a08), Poppler 24.02.0,
  Git 2.43.0, OpenSSL 3.0.13, and curl 8.5.0.

## 1. Integrity

- `make -n all` exited 0 in 0.008 s and printed the verification, restore,
  analysis, verdict, figure, and document commands.
- `make verify` exited 0 in 0.499 s, reporting
  `Lock verify complete for heiserman-2023-nhb` and
  `Manifest and replay coverage verified`. uv created the checkout's root
  virtual environment and used full copies when hardlinking was unavailable.
- Under `uv run --project ../.. --locked python -`, `yaml.safe_load` parsed
  `codecheck.yml` and `Path.is_file()` confirmed all six manifest paths.
  Both R lockfiles pin R 4.6.1, and the analysis lock also pins TMB 1.9.23
  and nloptr 2.2.1. The root `.python-version` pins Python 3.13 and the root
  `uv.lock` permits Python 3.11 and newer. The locked invocation resolved
  3.13.15. The README agrees with these pins.

The README's commands downloaded the four upstream files, created the local
copies, and exited 0 in 5.487 s.

~~~sh
mkdir -p data/raw/upstream original
curl -fL "https://osf.io/download/qjmgb/" -o "data/raw/upstream/combined data OSF.dta"
curl -fL "https://osf.io/download/2upky/" -o "data/raw/upstream/manager survey data OSF.dta"
curl -fL "https://osf.io/download/jgpty/" -o "data/raw/upstream/replication code.do"
curl -fL "https://static-content.springer.com/esm/art%3A10.1038%2Fs41562-023-01703-9/MediaObjects/41562_2023_1703_MOESM4_ESM.xlsx" \
  -o "data/raw/upstream/41562_2023_1703_MOESM4_ESM.xlsx"
cp "data/raw/upstream/combined data OSF.dta" "data/raw/combined data OSF.dta"
cp "data/raw/upstream/manager survey data OSF.dta" "data/raw/manager survey data OSF.dta"
cp data/raw/upstream/* original/
~~~

The README's SHA-256 verification command exited 0 in 0.047 s.

~~~text
OK data/raw/upstream/combined data OSF.dta
OK data/raw/combined data OSF.dta
OK data/raw/upstream/manager survey data OSF.dta
OK data/raw/manager survey data OSF.dta
OK data/raw/upstream/replication code.do
OK data/raw/upstream/41562_2023_1703_MOESM4_ESM.xlsx
OK original/combined data OSF.dta
OK original/manager survey data OSF.dta
OK original/replication code.do
OK original/41562_2023_1703_MOESM4_ESM.xlsx
~~~

## 2. Restore

`make restore` exited 0 in 228.428 s. The report restore built 26 packages
from source, and the analysis restore installed 85 packages. Both restores
ran with the renv cache disabled. I checked the installed `DESCRIPTION`
versions and resolved package paths against each lockfile under the two
README prefixes. Each probe also started a fresh `Rscript --vanilla` child
using the inherited environment and repeated the checks.

~~~sh
R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library" Rscript --vanilla "$probe" env/renv.lock parent
R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/render/library" Rscript --vanilla "$probe" env/render/renv.lock parent
~~~

Here `$probe` is the temporary R diagnostic used for this audit. In both
processes, the report prefix exposed the study's `env/render/library`,
which supplied all 26 locked packages, and the host's standard
`/usr/lib/R/library`. The analysis prefix exposed `env/renv/library` and
the same standard host library. All 89 analysis lock entries matched.
The study library supplied 85. The documented host recommended library
supplied `boot` 1.3-32, `MASS` 7.3-66, `Matrix` 1.7-6, and `mgcv`
1.9-4, each at its locked version. The parent and child loaded TMB 1.9.23
and nloptr 2.2.1 shared objects from the analysis library and OpenBLAS
from `/usr/lib/x86_64-linux-gnu/openblas-pthread/libblas.so.3`.
The analysis and report probes took 2.102 s and 0.514 s, respectively.

The README's locked Python invocation and its child process both used
CPython 3.13.15 with PyYAML 6.0.3 imported from this checkout's root `.venv`.

## 3. Documents from the deposited results

`make check` exited 0 in 39.733 s. It verified six rendered outputs and
1,009 matching manuscript numeric tokens across HTML and DOCX. The prose
audit reported `0 hard failures; 0 soft findings`. The verdict consistency
command reported `Computed verdicts for heiserman-2023-nhb` and exited 0.

I ran `pdfinfo` on each PDF and rasterised every page with
`pdftoppm -r 110 -png` into an external scratch directory. The manuscript
had 13 pages, the supplement had 19, and the combined PDF had 32. I inspected
every manuscript and supplement page for clipping, missing content, and
unintended blank pages. The 32 combined pages matched the corresponding
standalone pages in size and RGB pixel SHA-256, in page order. Rasterisation
and the page comparison took 23.128 s. `pdfinfo` emitted
`Syntax Error: Suspects object is wrong type (boolean)` on the two standalone
Typst PDFs and exited 0 for each. All three PDFs rasterised successfully,
and the visual check found no layout failures. The manuscript retains its
explicit human-sign-off placeholders.

`git checkout -- .` exited 0 in 0.022 s. The second `make verify` exited 0
in 0.396 s, confirming the lock tag, manifest, and replay coverage again.
`git status --porcelain` returned no entries.

## 4. Recompute

I ran a full recomputation. Attempt 1 stopped in Phase 1, and this audit
was commissioned without a saved recomputation to reuse.

~~~sh
uv run --project ../.. --locked python ../../scripts/cold_replay.py snapshot --study . --reference /tmp/heiserman-2023-nhb-reference-2
make reproduce
uv run --project ../.. --locked python ../../scripts/cold_replay.py compare --study . --reference /tmp/heiserman-2023-nhb-reference-2 --save ~/.cache/ai-repro-replay/heiserman-2023-nhb/attempt2
~~~

The snapshot exited 0 in 0.283 s and moved 24 deposited outputs to the
external reference directory.

`make reproduce` exited 0 in 73.833 s without a time limit or restart. It
regenerated the translated anchor, independent recode, all Tier 1 and Tier 2
results, concordance, verdicts, figure, and six documents. Its final
`make check` again verified 1,009 manuscript numeric tokens, reported zero
hard and soft prose findings, and passed the verdict consistency check.

The replay comparison exited 1 in 2.487 s and printed the following.

~~~text
Saved regenerated outputs to /home/lukas/.cache/ai-repro-replay/heiserman-2023-nhb/attempt2 (REGENERATED.json sha256: 14fdc2d7f06555cf00637063614ad81ead08c2e62408dbe47b10115ce0378112)
FAIL manuscript/rendered/manuscript_with_supplement.pdf text differs
FAIL manuscript/rendered/supplement.html text differs
FAIL manuscript/rendered/supplement.pdf text differs
FAIL results/prose_audit.json:/metrics/manuscript/rendered/supplement.html/rendered_words 9260 became 9261 (closed_form)
24 files, 19254 numbers, 4 failures, 2 ignored
~~~

### Finding

The three document differences are the same change in the Stage 7 row of
Supplement Table S21. The deposited text reads `Scheduled (downstream)`,
and the replay reads `Active (current stage)`. For each document I diffed
the full extracted token sequence with `verify_render.extract` and Python
`difflib.SequenceMatcher`. That substitution was the only text difference
in each file, and each ordered numeric-token sequence matched. The added
word raised the prose-audit word count from 9,260 to 9,261.

The deposited supplement and prose audit were last updated at
`65ebe883b3cc74eac293fc731c06fc868a1142c3`, where
`state/pipeline.json` recorded `stages.S7.status = "pending"`. Commit
`b46205430505363b224f72be076a685567259ed2` moved S7 to `"in_progress"`
and carried forward the deposited documents. The audited release records
the same `"in_progress"` status. `tbl_s_models_status()` in
`manuscript/report_helpers.R` uses that tracked state when it renders S21.
The README commands ran through recomputation without additional setup.
The release failed its comparison because the deposited documents and prose
audit reflect an earlier pipeline status.

### Gates, labels, and comparison rules

All eight Tier 1 runs reported `execution_status: complete`. Every one of
the 19 eligible Tier 1 cells reported `gate.pass: true`. The regenerated
render receipt and prose audit each reported `pass: true`. The deposited
and regenerated `results/verdicts.json` files matched byte for byte.

- `holds` for T1-01-C1, T1-01-C2, T1-02-C3, T1-03-C1, T1-03-C2,
  T1-04-C3, T1-05-C3, T1-06-C3, T1-07-C1, and T1-07-C2.
  `weakened_uncertain` for T1-08-C1 and T1-08-C2. All 12 labels were
  recomputed from executable rules.
- C1, C2, and C3 remained `Qualified` under the executable aggregation
  rule and its locked unresolved-threat inputs. C4 remained `Untested`
  because the locked plan has no core check for it.
- The methodological positions depend on the fixed `review/judgements.json`
  input. B1, B2, B3, B5, B6, B7, and B8 remained `Equally defensible`.
  B4 remained `Inferior`. The fixed input supplies claim narratives as
  well, and it contains no judgement-based check legs.

The replay ignored all fields in `results/render_receipt.json` because
they include a timestamp and digests of documents that embed build metadata.
The render gate and the document comparisons still ran. It ignored
`results/repro_anchor.json` at `/environment/blas` because the field is
host-specific provenance. The BLAS path happened to match on this host.

The release declares no per-field numerical tolerances. The comparator's
default passes finite floating-point values within
`max(1e-10, 1e-8 × max(abs(deposited), abs(regenerated)))` to allow for
small numerical rounding differences. Every compared numerical value matched
exactly except the prose-audit word count, for which the comparator requires
integer equality. The PNG comparison checks image headers and decompressed
scanlines, and the HTML, DOCX, and PDF comparisons check the ordered
extracted text with whitespace normalised because these formats can embed
build metadata.

### Saved regenerated outputs

I independently hashed `REGENERATED.json` and all 24 files in
`/home/lukas/.cache/ai-repro-replay/heiserman-2023-nhb/attempt2/`.
The hashes matched the saved manifest and the replay comparison report.
The saved manifest identifies the audited release commit.

~~~text
14fdc2d7f06555cf00637063614ad81ead08c2e62408dbe47b10115ce0378112  REGENERATED.json
ac141f8469fd9d62a56c0e4f8cab02a5bfd77cec046060183de2738296646fb8  manuscript/figures/core_intervals.png
eec6664784c7d918c4af294997d4a17fae7ddcbc6bdfceebe326337e6d82261e  manuscript/rendered/manuscript.docx
cc0b12d727f8c5f1cf94ca235cf264b0210e79c1c02526961cef59112a1bfff8  manuscript/rendered/manuscript.html
246e97c05423115c66a9e8508d7927b210e06c54b856c19eee6ca391d12a7d98  manuscript/rendered/manuscript.pdf
b03ba0f3ab7b3416bee88cef40605b69101056c70ccc1580d9758a19c97a4bd7  manuscript/rendered/manuscript_with_supplement.pdf
e6a1c1ca5cc8d754b739a7fb1308953831430c7905da8440908ac125fe030223  manuscript/rendered/supplement.html
1647c4ce9fa08a2fe6251c520215e21202f215c1f519def35555b9b067e48191  manuscript/rendered/supplement.pdf
f7e829dd583aaa9c2c041a313977fa6e9eff0636a79a9fdac85996300d377fc3  results/concordance.json
530872c8d970720075329064821ebd62c49bb78926d5c9ba9c52a60da343711c  results/prose_audit.json
2b6934ccea83f69505b938f48ae3608d111da630d85791f4a5776ba98e10aa1a  results/render_receipt.json
0a9b3e40abbead0eec9062ddd5a24c8db40f3b0d1e30ad60a2b6a5369ebaa04a  results/repro_anchor.json
87e7fed222afbdda101c3a3f78802dca4b15404c6b19b93716c49a86f5ca49f2  results/repro_recode.json
4e17305d7fd45b65b4c53bb30f4adc440cb70f850c4da13418fc930af65f53ce  results/tier1/T1-01.json
d63de4a807678e0affd4b1c40ae15d36c6cfceeab358e14d7fd36be23ccfdc26  results/tier1/T1-02.json
d7fe24577d3c4643e2e16a5c12aba175bb104261d5d230483f59a7382ce2f83f  results/tier1/T1-03.json
9c26f8efe0b36f049391a2f1c138c0b9fe9e7d227eef02200fea7c9999f14cd8  results/tier1/T1-04.json
e23ecb6de59f5bfbe77ec175dd75863da7668014d2f0236fbfee8f2ca4540929  results/tier1/T1-05.json
3ca35361346b75ad578467b1cf602011bdaa01bb8f2422e67fc162efdaae14c0  results/tier1/T1-06.json
6e94abfb5191bff5790e6c8e97d01dea4ad62b34cf54932cdad1f273f6a9e06f  results/tier1/T1-07.json
13f73e140c50dcbd173f1b28d6821b084b47f29358c5f56dbab698ef86647af0  results/tier1/T1-08.json
b4d57730196b30784709afa7c15eefbe7c49ac8063b5d9e67159c006afff240b  results/tier2/T2-01.json
de35973bc7e87b4a6b232d1db0bfaf9682160b1e950596a3542abcc135650c9f  results/tier2/T2-02.json
cd1faf8313f0c17259ff183e922726ccf3f2c4c1b07e0218b0af768dc6aff3de  results/tier2/T2-03.json
ec33d95381d6f2acaeb038247b8c96218da0d80c22a38a35d70e4a3bcbf4495d  results/verdicts.json
~~~

I restored the tracked study files with `git checkout -- .` before writing
this report. A final `make verify` passed in 0.393 s, and the checkout was
clean before adding this report. I removed
`/tmp/heiserman-2023-nhb-reference-2` and kept the saved replay outside the
repository.

COLD AUDIT: FAIL
