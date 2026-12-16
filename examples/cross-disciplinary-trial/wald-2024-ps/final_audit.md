# Wald et al. (2024) cold audit, attempt 2

I audited release tag `wald-2024-ps-release-2` at commit `bb056bb486a688c748027abbeda6522f36b528ac` on 15 December 2026. I started from a clean worktree with neither study R library, no raw inputs, and no analysis checkpoints. All study commands ran from `studies/wald-2024-ps`.

The host was `openclaw`, running Ubuntu 24.04.4 LTS (Noble), Linux 7.0.0-43-generic, x86-64, and glibc 2.39, with four logical CPUs and 15.5 GiB of RAM. The host provided R 4.5.3 at `/opt/R/4.5.3/bin/Rscript`, R 4.6.1 at `/usr/bin/Rscript`, CPython 3.13.15 via uv 0.12.17, Git 2.43.0, GNU Make 4.3, GCC/G++/GFortran 13.3.0, GNU ld 2.42, pkg-config 1.8.1, Pandoc 3.1.3, Quarto 1.10.18, Typst 0.15.1 (9dfd3a08), Poppler 24.02.0, OpenSSL 3.0.13, and curl 8.5.0. Both R runtimes reported OpenBLAS 0.3.26 and LAPACK 3.12.0.

## 1. Integrity

- `make -n all` exited 0 and expanded the verify, restore, analysis, figures, and document recipes in order.
- `make verify` exited 0 in 0.46 s and printed `Lock verify complete for wald-2024-ps` and `Manifest and replay coverage verified`. The lock tag `wald-2024-ps-tier1-lock` resolves to `1f037ef84cc6b51fd735b7803cf1426df6c4d509`. uv created the worktree's virtual environment and reported that it copied its cached package because hardlinking was unavailable.
- An independent check under `uv run --project ../.. --locked python -` parsed `codecheck.yml` with PyYAML and found all 25 distinct manifest paths. The README matched the analysis and report lockfiles' R versions (4.5.3 and 4.6.1), the 271 analysis packages, the Posit snapshot dates, and the `bwrappers` Git commit. The report lock lists 26 packages. The README and `.python-version` pin Python 3.13. The installed Python 3.13.15 satisfies the Python requirement in `uv.lock`, and the installed PyYAML 6.0.3 matches its locked version.
- I ran the two `uv run --project ../.. --locked python - <<'PY'` blocks under **Inputs and generated outputs** in the README verbatim. Together they took 31.99 s and printed `Retrieved 17 unique OSF files into data/raw/ and original/.` and `Verified all 25 inventory entries and mirrored original/ files.` The second block checked every listed raw file's size and SHA-256 and the mirrored files' SHA-256.

## 2. Restore

`make restore` exited 0 in 319.86 s. It built the report packages from source and restored the analysis packages from the pinned Posit snapshots and source builds. The recipes disabled the host renv cache and used temporary renv roots. The analysis restore printed `Verified 271 locked imports in R and a clean PSOCK child.` and `Archived and GitHub helper checks passed on synthetic data.`

I used the README's isolated invocation prefixes with a scratch R probe, passing `env/renv.lock` to the analysis invocation and `env/render/renv.lock` to the report invocation. The probe checked the ordered `.libPaths()`, loaded all locked namespaces, compared each loaded version and canonical path with the lock and study library, and repeated those checks in a fresh `parallel::makePSOCKcluster(1L, rscript_args = "--vanilla")` child. The parent and child matched in both runtimes.

| R version | Library search order | Verified namespaces | Duration |
| --- | --- | --- | --- |
| Analysis 4.5.3 | `env/renv/library`, `/opt/R/4.5.3/lib/R/library` | 259 study-local and 12 recommended packages bundled with R | 11.58 s |
| Report 4.6.1 | `env/render/library`, `/usr/lib/R/library` | 26 study-local | 1.42 s |

The bundled analysis packages were `boot`, `cluster`, `codetools`, `foreign`, `lattice`, `MASS`, `Matrix`, `mgcv`, `nlme`, `nnet`, `rpart`, and `survival`. All came from the pinned R distribution.

## 3. Documents

`make check` on the deposited results exited 0 in 43.68 s. It printed `Verified 6 output(s) and 364 manuscript numeric tokens`, `0 hard failures; 2 soft findings`, and `Computed verdicts for wald-2024-ps`. The advisories flagged 13 empirical numbers in a 94-word Study 1 results paragraph and 13 in a 61-word table note.

I ran `pdftoppm -r 120 -png "$pdf" "$prefix"` on each of the three rebuilt PDFs (26.97 s) and inspected page-labelled contact sheets of all 132 page rasters (8 manuscript, 58 supplement, and 66 merged). All 66 merged page rasters had the same SHA-256 as their standalone counterparts. The contact sheets and hash checks took 2.92 s to generate. I saw both manuscript figures and found no blank pages, clipping, or overlap. Manuscript page 7 shows the human sign-off placeholders, and the supplement has several sparse table continuations, including the final row of Table S9 on page S35. Before rebuilding, `pdfinfo` printed `Syntax Error: Suspects object is wrong type (boolean)` on the deposited standalone manuscript and supplement while reporting their page counts. The rebuilt PDFs rasterised without a diagnostic.

`git checkout -- .` restored the deposited tracked files. The repeated `make verify` exited 0 in 0.34 s and printed `Lock verify complete for wald-2024-ps` and `Manifest and replay coverage verified`.

## 4. Full recomputation

`uv run --project ../.. --locked python ../../scripts/cold_replay.py snapshot --study . --reference /tmp/wald-2024-ps-reference-2` exited 0 in 0.24 s and printed `Moved 27 generated outputs to /tmp/wald-2024-ps-reference-2`. All three checkpoint directories were absent at the start.

`make reproduce` exited 0 in 2,974.20 s (49 min 34.20 s), without interruption. The original-code stage took about 23 min 6 s and exported 250 of 250 targets. With Stata absent, it used the documented Figure 3 R translation. The independent recode took about 2 min 42 s and exported 250 of 250 targets. The remaining work validated all nine Tier 1 results, wrote all four Tier 2 diagnostics, recomputed concordance and verdicts, regenerated the figures, and ran `make check`. The final document check verified six outputs and 364 manuscript numeric tokens, with zero hard failures and the same two prose advisories. The original Study 1 notebook raised a replacement-length warning during panel preparation, and the locked rebuild emitted `NAs introduced by coercion` warnings. The result validation and the replay comparison both passed. The README commands required no additional setup.

`uv run --project ../.. --locked python ../../scripts/cold_replay.py compare --study . --reference /tmp/wald-2024-ps-reference-2 --save ~/.cache/ai-repro-replay/wald-2024-ps/attempt2` exited 0 in 4.30 s.

```text
Saved regenerated outputs to /home/lukas/.cache/ai-repro-replay/wald-2024-ps/attempt2 (REGENERATED.json sha256: 6f0370aa2e743ac44e324df620ebca57725542ee02ce06750fdb59d4c6df3d79)
27 files, 12242 numbers, 0 failures, 1 ignored
```

### Gates and verdicts

All nine Tier 1 results had `execution_status: complete`. An independent check found all 41 eligible cells passed their gates. They comprised T1-01 (11), T1-02 (11), T1-03 (8), T1-05 (3), T1-06 (1), T1-07 (1), T1-08 (4), and T1-09 (2). T1-04 reproduced the two infeasible cells, `female_gap_eb0` and `fxe_eb0`, where the locked panel rebuild fails its exact-key gate on a released name containing a nonbreaking space. T2-03 regenerated the corrected-key diagnostic.

T1-03 regenerated byte for byte, including the nested pre-workaround record. T2-04 reported eight failed gates before the documented differentiation workaround, zero afterward, and zero change in locked numerical outputs.

All 57 `label` fields in `results/verdicts.json` matched exactly, including all 43 cell labels. The executable rules gave C1, C2, and C3 the label `Qualified`. The check labels were as follows.

| Label | Checks |
| --- | --- |
| `holds` | T1-01-C1, T1-05-C2, T1-05-C3, T1-07-C3, T1-09-C3 |
| `indeterminate` | T1-02-C1, T1-04-C1 |
| `weakened_uncertain` | T1-03-C1, T1-06-C2, T1-08-C3, T1-09-C2 |

The fixed inputs in `review/judgements.json` supplied the takeaways and caveats for C1–C3 and all 11 Axis B positions. B4 and B8 were `Inferior`, B5 was `Original preferred`, and B1, B2, B3, B6, B7, B9, B10, and B11 were `Equally defensible`. All 11 positions matched the deposit. The judgement file supplied zero check-leg labels. T1-05 used the retained blinded coder classifications as fixed inputs to its executable rule.

### Ignored and toleranced comparisons

- The sole explicit ignore role covered every leaf of `results/render_receipt.json` because the receipt contains timestamps and digests of files that embed build metadata. The renderer outputs were compared independently.
- The extracted word sequences matched for all six rendered documents. The rendered `manuscript.docx`, `manuscript.pdf`, `manuscript_with_supplement.pdf`, and `supplement.pdf` differed at the byte level. The comparator uses extracted text for these formats because they embed build metadata. Both HTML files and both PNG figures matched byte for byte.
- The default numeric rule accepts floating-point rounding differences up to `max(1e-10, 1e-8 * max(abs(deposited), abs(regenerated)))` and requires equality for pairs of integers. The run used zero custom numeric tolerances. The 265 unequal comparisons accepted by the default rule were in `results/concordance.json` (181) and `results/repro_recode.json` (84). The largest absolute difference was `1.7041923427996153e-14` for the Study 1 year-11 derivative-difference p-value, recorded in both files.

<details>
<summary>All 265 numerical differences accepted by the default rule</summary>

```tsv
File	JSON path	Deposited	Regenerated	Absolute difference	Allowed difference	Role
results/concordance.json	/values/s1_text_fxe2_p/anchor_vs_recode/difference	2.5e-17	3.825e-15	3.7999999999999994e-15	1e-10	closed_form
results/concordance.json	/values/s1_text_fxe2_p/paper_vs_recode/difference	0.0001370336322089	0.0001370336322051	3.799993089290132e-15	1e-10	closed_form
results/concordance.json	/values/s1_text_fxe2_p/recode/value	0.0708629663677911	0.0708629663677949	3.802513859341161e-15	7.086296636779491e-10	closed_form
results/concordance.json	/values/s1_text_fxe_p/anchor_vs_recode/difference	5.7e-17	9.57e-16	9e-16	1e-10	closed_form
results/concordance.json	/values/s1_text_fxe_p/paper_vs_recode/difference	0.0003467014249807	0.0003467014249816	8.999962233802172e-16	1e-10	closed_form
results/concordance.json	/values/s1_text_fxe_p/recode/value	0.0123467014249807	0.0123467014249816	9.003214840319629e-16	1.23467014249816e-10	closed_form
results/concordance.json	/values/t2_m1_exp2_b/anchor_vs_recode/difference	6.1e-18	3.9e-18	2.2e-18	1e-10	closed_form
results/concordance.json	/values/t2_m1_exp2_b/paper_vs_recode/difference	9.603172117859e-05	9.603172117858e-05	9.98821251402271e-18	1e-10	closed_form
results/concordance.json	/values/t2_m1_exp2_b/recode/p	4.25249598577003e-06	4.25249598576925e-06	7.801173444212106e-19	1e-10	closed_form
results/concordance.json	/values/t2_m1_exp2_b/recode/se	0.00176052584292875	0.00176052584292873	1.9949319973733282e-17	1e-10	closed_form
results/concordance.json	/values/t2_m1_exp2_b/recode/value	-0.00809603172117859	-0.00809603172117858	1.0408340855860843e-17	1e-10	closed_form
results/concordance.json	/values/t2_m1_exp2_se/anchor_vs_recode/difference	2.6e-17	6e-18	2e-17	1e-10	closed_form
results/concordance.json	/values/t2_m1_exp2_se/paper_vs_recode/difference	0.00023947415707125	0.00023947415707127	1.997642502804542e-17	1e-10	closed_form
results/concordance.json	/values/t2_m1_exp2_se/recode/value	0.00176052584292875	0.00176052584292873	1.9949319973733282e-17	1e-10	closed_form
results/concordance.json	/values/t2_m1_exp_b/recode/p	7.94283058721978e-07	7.9428305872192e-07	5.802175688691957e-20	1e-10	closed_form
results/concordance.json	/values/t2_m1_exp_b/recode/se	0.0341539249324122	0.0341539249324121	9.71445146547012e-17	3.41539249324122e-10	closed_form
results/concordance.json	/values/t2_m1_exp_se/anchor_vs_recode/difference	3.42e-16	2.42e-16	1e-16	1e-10	closed_form
results/concordance.json	/values/t2_m1_exp_se/paper_vs_recode/difference	0.0041539249324122	0.0041539249324121	1.0061396160665481e-16	1e-10	closed_form
results/concordance.json	/values/t2_m1_exp_se/recode/value	0.0341539249324122	0.0341539249324121	9.71445146547012e-17	3.41539249324122e-10	closed_form
results/concordance.json	/values/t2_m1_female_b/recode/p	0.00058145062879116	0.000581450628791232	7.19910242530375e-17	1e-10	closed_form
results/concordance.json	/values/t2_m1_female_b/recode/se	0.430194326056724	0.43019432605673	6.050715484207103e-15	4.3019432605673005e-09	closed_form
results/concordance.json	/values/t2_m1_female_pstar/anchor_vs_recode/difference	1.216e-16	1.936e-16	7.200000000000001e-17	1e-10	closed_form
results/concordance.json	/values/t2_m1_female_pstar/recode/value	0.00058145062879116	0.000581450628791232	7.19910242530375e-17	1e-10	closed_form
results/concordance.json	/values/t2_m1_female_se/anchor_vs_recode/difference	7.35e-15	1.335e-14	6e-15	1e-10	closed_form
results/concordance.json	/values/t2_m1_female_se/paper_vs_recode/difference	0.000194326056724	0.00019432605673	6.000001927589094e-15	1e-10	closed_form
results/concordance.json	/values/t2_m1_female_se/recode/value	0.430194326056724	0.43019432605673	6.050715484207103e-15	4.3019432605673005e-09	closed_form
results/concordance.json	/values/t2_m1_fxe2_b/recode/p	0.0708629663677911	0.0708629663677949	3.802513859341161e-15	7.086296636779491e-10	closed_form
results/concordance.json	/values/t2_m1_fxe2_b/recode/se	0.00564631341531564	0.00564631341531572	7.979727989493313e-17	1e-10	closed_form
results/concordance.json	/values/t2_m1_fxe2_se/anchor_vs_recode/difference	8.3e-18	8.83e-17	7.999999999999999e-17	1e-10	closed_form
results/concordance.json	/values/t2_m1_fxe2_se/paper_vs_recode/difference	0.00035368658468436	0.00035368658468428	7.995991022080595e-17	1e-10	closed_form
results/concordance.json	/values/t2_m1_fxe2_se/recode/value	0.00564631341531564	0.00564631341531572	7.979727989493313e-17	1e-10	closed_form
results/concordance.json	/values/t2_m1_fxe_b/recode/p	0.0123467014249807	0.0123467014249816	9.003214840319629e-16	1.23467014249816e-10	closed_form
results/concordance.json	/values/t2_m1_fxe_b/recode/se	0.105351064716677	0.105351064716678	9.992007221626409e-16	1.05351064716678e-09	closed_form
results/concordance.json	/values/t2_m1_fxe_pstar/anchor_vs_recode/difference	5.7e-17	9.57e-16	9e-16	1e-10	closed_form
results/concordance.json	/values/t2_m1_fxe_pstar/recode/value	0.0123467014249807	0.0123467014249816	9.003214840319629e-16	1.23467014249816e-10	closed_form
results/concordance.json	/values/t2_m1_fxe_se/anchor_vs_recode/difference	5.1e-16	1.51e-15	1e-15	1e-10	closed_form
results/concordance.json	/values/t2_m1_fxe_se/paper_vs_recode/difference	0.004648935283323	0.004648935283322	1.0000680839006293e-15	1e-10	closed_form
results/concordance.json	/values/t2_m1_fxe_se/recode/value	0.105351064716677	0.105351064716678	9.992007221626409e-16	1.05351064716678e-09	closed_form
results/concordance.json	/values/ta1_y01_diff_se/anchor_vs_recode/difference	1.61e-16	1.261e-15	1.1e-15	1e-10	closed_form
results/concordance.json	/values/ta1_y01_diff_se/paper_vs_recode/difference	0.0045855023241163	0.0045855023241174	1.0998146837692957e-15	1e-10	closed_form
results/concordance.json	/values/ta1_y01_diff_se/recode/p	0.0101570021909206	0.0101570021909215	8.98586760555986e-16	1.0157002190921499e-10	closed_form
results/concordance.json	/values/ta1_y01_diff_se/recode/value	0.0945855023241163	0.0945855023241174	1.096345236817342e-15	9.45855023241174e-10	closed_form
results/concordance.json	/values/ta1_y01_fem_deriv/anchor_vs_recode/difference	2e-17	9.8e-16	9.6e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y01_fem_deriv/paper_vs_recode/difference	0.004384093086154	0.004384093086153	1.0000680839006293e-15	1e-10	closed_form
results/concordance.json	/values/ta1_y01_fem_deriv/recode/value	0.395615906913846	0.395615906913847	9.992007221626409e-16	3.956159069138471e-09	closed_form
results/concordance.json	/values/ta1_y01_pstar/anchor_vs_recode/difference	1.8443232936775e-05	1.8443232935875e-05	8.999996115120062e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y01_pstar/recode/value	0.0101570021909206	0.0101570021909215	8.98586760555986e-16	1.0157002190921499e-10	closed_form
results/concordance.json	/values/ta1_y02_diff_se/anchor_vs_recode/difference	7.6e-17	1.176e-15	1.1e-15	1e-10	closed_form
results/concordance.json	/values/ta1_y02_diff_se/paper_vs_recode/difference	0.0039585284789175	0.0039585284789186	1.1006820455072841e-15	1e-10	closed_form
results/concordance.json	/values/ta1_y02_diff_se/recode/p	0.00798136566940444	0.00798136566940519	7.494005416219807e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y02_diff_se/recode/value	0.0839585284789175	0.0839585284789186	1.1102230246251565e-15	8.395852847891861e-10	closed_form
results/concordance.json	/values/ta1_y02_pstar/anchor_vs_recode/difference	7.27496780853094e-05	7.27496780845594e-05	7.499968528168477e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y02_pstar/recode/value	0.00798136566940444	0.00798136566940519	7.494005416219807e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y03_diff_se/anchor_vs_recode/difference	5.8e-17	1.058e-15	1e-15	1e-10	closed_form
results/concordance.json	/values/ta1_y03_diff_se/paper_vs_recode/difference	0.0035302563592484	0.0035302563592494	1.0000680839006293e-15	1e-10	closed_form
results/concordance.json	/values/ta1_y03_diff_se/recode/p	0.0059285697521539	0.0059285697521545	6.002143226879753e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y03_diff_se/recode/value	0.0735302563592484	0.0735302563592494	9.992007221626409e-16	7.35302563592494e-10	closed_form
results/concordance.json	/values/ta1_y03_pstar/anchor_vs_recode/difference	3.51321863252582e-05	3.51321863246582e-05	6.000042585170562e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y03_pstar/recode/value	0.0059285697521539	0.0059285697521545	6.002143226879753e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y04_diff_se/anchor_vs_recode/difference	3.4e-17	9.34e-16	9e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y04_diff_se/paper_vs_recode/difference	0.0033988133772247	0.0033988133772256	8.998878031629687e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y04_diff_se/recode/p	0.00410826686823315	0.00410826686823363	4.805184028455756e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y04_diff_se/recode/value	0.0633988133772247	0.0633988133772256	9.020562075079397e-16	6.33988133772256e-10	closed_form
results/concordance.json	/values/ta1_y04_pstar/anchor_vs_recode/difference	1.934049465991e-07	1.934049470791e-07	4.800000186818559e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y04_pstar/recode/value	0.00410826686823315	0.00410826686823363	4.805184028455756e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y05_diff_se/anchor_vs_recode/difference	2.4e-17	8.24e-16	8e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y05_diff_se/paper_vs_recode/difference	0.003732367493861	0.0037323674938618	7.997075224253081e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y05_diff_se/recode/p	0.00264359911946403	0.00264359911946441	3.7990444123892075e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y05_diff_se/recode/value	0.053732367493861	0.0537323674938618	8.049116928532385e-16	5.37323674938618e-10	closed_form
results/concordance.json	/values/ta1_y05_male_deriv/anchor_vs_recode/difference	3.2e-17	6.8e-17	3.5999999999999993e-17	1e-10	closed_form
results/concordance.json	/values/ta1_y05_male_deriv/paper_vs_recode/difference	0.0023503506544017	0.0023503506544018	9.974659986866641e-17	1e-10	closed_form
results/concordance.json	/values/ta1_y05_male_deriv/recode/value	0.0876496493455983	0.0876496493455982	9.71445146547012e-17	8.764964934559829e-10	closed_form
results/concordance.json	/values/ta1_y05_pstar/anchor_vs_recode/difference	2.85825172028694e-05	2.85825172032494e-05	3.7999930892901324e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y05_pstar/recode/value	0.00264359911946403	0.00264359911946441	3.7990444123892075e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y06_diff_se/anchor_vs_recode/difference	3.7e-17	7.63e-16	7.26e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y06_diff_se/paper_vs_recode/difference	0.0048327105674225	0.0048327105674233	7.997075224253081e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y06_diff_se/recode/p	0.00164236733047372	0.00164236733047402	2.9989032090949053e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y06_diff_se/recode/value	0.0448327105674225	0.0448327105674233	7.979727989493313e-16	4.48327105674233e-10	closed_form
results/concordance.json	/values/ta1_y06_pstar/anchor_vs_recode/difference	7.7876763373116e-06	7.7876763376116e-06	2.999987411267391e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y06_pstar/recode/value	0.00164236733047372	0.00164236733047402	2.9989032090949053e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y07_diff_se/anchor_vs_recode/difference	9.7e-17	9.03e-16	8.060000000000001e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y07_diff_se/paper_vs_recode/difference	0.0027464981696887	0.0027464981696877	1.0000680839006293e-15	1e-10	closed_form
results/concordance.json	/values/ta1_y07_diff_se/recode/p	0.0011894870149324	0.00118948701493273	3.3003114130458755e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y07_diff_se/recode/value	0.0372535018303113	0.0372535018303123	9.992007221626409e-16	3.72535018303123e-10	closed_form
results/concordance.json	/values/ta1_y07_pstar/anchor_vs_recode/difference	7.3328652486971e-06	7.3328652483671e-06	3.300006481184864e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y07_pstar/recode/value	0.0011894870149324	0.00118948701493273	3.3003114130458755e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y08_diff_se/anchor_vs_recode/difference	8e-18	8.92e-16	8.840000000000001e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y08_diff_se/paper_vs_recode/difference	0.0019487355288365	0.0019487355288374	8.998878031629687e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y08_diff_se/recode/p	0.00168098205690312	0.00168098205690365	5.299580219109146e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y08_diff_se/recode/value	0.0319487355288365	0.0319487355288374	9.020562075079397e-16	3.1948735528837404e-10	closed_form
results/concordance.json	/values/ta1_y08_pstar/anchor_vs_recode/difference	1.04139654571566e-05	1.04139654566266e-05	5.300003735582773e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y08_pstar/recode/value	0.00168098205690312	0.00168098205690365	5.299580219109146e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y09_diff_se/anchor_vs_recode/difference	1.56e-16	1.044e-15	8.88e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y09_diff_se/paper_vs_recode/difference	0.0001441013572116	0.0001441013572128	1.1999949645069563e-15	1e-10	closed_form
results/concordance.json	/values/ta1_y09_diff_se/recode/p	0.00796794620167105	0.00796794620167339	2.3401419690927128e-15	1e-10	closed_form
results/concordance.json	/values/ta1_y09_diff_se/recode/value	0.0301441013572116	0.0301441013572128	1.2004286453759505e-15	3.0144101357212803e-10	closed_form
results/concordance.json	/values/ta1_y09_male_deriv/anchor_vs_recode/difference	1.11e-16	1.1e-17	1e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y09_male_deriv/paper_vs_recode/difference	0.0028813955761695	0.0028813955761696	1.0018028073766061e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y09_male_deriv/recode/value	0.0228813955761695	0.0228813955761696	1.0061396160665481e-16	2.28813955761696e-10	closed_form
results/concordance.json	/values/ta1_y09_pstar/anchor_vs_recode/difference	8.61691458186994e-05	8.61691458163594e-05	2.339992891293996e-15	1e-10	closed_form
results/concordance.json	/values/ta1_y09_pstar/recode/value	0.00796794620167105	0.00796794620167339	2.3401419690927128e-15	1e-10	closed_form
results/concordance.json	/values/ta1_y10_diff_se/anchor_vs_recode/difference	1.52e-16	1.248e-15	1.096e-15	1e-10	closed_form
results/concordance.json	/values/ta1_y10_diff_se/paper_vs_recode/difference	0.0024292897370254	0.0024292897370268	1.3999218451132833e-15	1e-10	closed_form
results/concordance.json	/values/ta1_y10_diff_se/recode/p	0.0660785910851219	0.066078591085133	1.1102230246251565e-14	6.607859108513301e-10	closed_form
results/concordance.json	/values/ta1_y10_diff_se/recode/value	0.0324292897370254	0.0324292897370268	1.4016565685892601e-15	3.24292897370268e-10	closed_form
results/concordance.json	/values/ta1_y10_fem_deriv/anchor_vs_recode/difference	2e-17	1.2e-16	1e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y10_fem_deriv/paper_vs_recode/difference	0.0036990611191009	0.0036990611191008	1.0018028073766061e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y10_fem_deriv/recode/value	0.0663009388808991	0.0663009388808992	1.1102230246251565e-16	6.630093888089921e-10	closed_form
results/concordance.json	/values/ta1_y10_male_deriv/anchor_vs_recode/difference	8.56e-17	2.56e-17	6e-17	1e-10	closed_form
results/concordance.json	/values/ta1_y10_male_deriv/paper_vs_recode/difference	0.00331066786618766	0.0033106678661876	5.984795992119984e-17	1e-10	closed_form
results/concordance.json	/values/ta1_y10_male_deriv/recode/value	0.00668933213381234	0.0066893321338124	5.984795992119984e-17	1e-10	closed_form
results/concordance.json	/values/ta1_y11_diff_se/anchor_vs_recode/difference	9.4e-17	1.306e-15	1.212e-15	1e-10	closed_form
results/concordance.json	/values/ta1_y11_diff_se/paper_vs_recode/difference	0.0019251045893252	0.0019251045893238	1.3999218451132833e-15	1e-10	closed_form
results/concordance.json	/values/ta1_y11_diff_se/recode/p	0.303098310819804	0.303098310819821	1.7041923427996153e-14	3.03098310819821e-09	closed_form
results/concordance.json	/values/ta1_y11_diff_se/recode/value	0.0380748954106748	0.0380748954106762	1.4016565685892601e-15	3.80748954106762e-10	closed_form
results/concordance.json	/values/ta1_y11_fem_deriv/anchor_vs_recode/difference	8.7e-17	1.3e-17	7.4e-17	1e-10	closed_form
results/concordance.json	/values/ta1_y11_fem_deriv/paper_vs_recode/difference	0.0002896131227618	0.0002896131227617	1.0001765041178778e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y11_fem_deriv/recode/value	0.0297103868772382	0.0297103868772383	1.0061396160665481e-16	2.97103868772383e-10	closed_form
results/concordance.json	/values/ta1_y11_male_deriv/anchor_vs_recode/difference	1.082e-16	2.82e-17	7.999999999999999e-17	1e-10	closed_form
results/concordance.json	/values/ta1_y11_male_deriv/paper_vs_recode/difference	0.00049726869145516	0.00049726869145524	8.001412032943023e-17	1e-10	closed_form
results/concordance.json	/values/ta1_y11_male_deriv/recode/value	-0.00950273130854484	-0.00950273130854476	7.979727989493313e-17	1e-10	closed_form
results/concordance.json	/values/ta1_y12_diff_se/anchor_vs_recode/difference	0.0	1.4e-15	1.4e-15	1e-10	closed_form
results/concordance.json	/values/ta1_y12_diff_se/paper_vs_recode/difference	0.004143884489727	0.0041438844897256	1.3999218451132833e-15	1e-10	closed_form
results/concordance.json	/values/ta1_y12_diff_se/recode/p	0.68160169769256	0.681601697692569	8.992806499463768e-15	6.816016976925689e-09	closed_form
results/concordance.json	/values/ta1_y12_diff_se/recode/value	0.045856115510273	0.0458561155102744	1.4016565685892601e-15	4.5856115510274404e-10	closed_form
results/concordance.json	/values/ta1_y12_fem_deriv/anchor_vs_recode/difference	1.905e-16	3.05e-17	1.5999999999999999e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y12_fem_deriv/paper_vs_recode/difference	0.00311983487357736	0.00311983487357752	1.6002824065886045e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y12_fem_deriv/recode/value	-0.00688016512642264	-0.00688016512642248	1.6046192152785466e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y12_male_deriv/anchor_vs_recode/difference	1.11e-16	1.1e-17	1e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y12_male_deriv/paper_vs_recode/difference	0.004305205249098	0.0043052052490981	9.974659986866641e-17	1e-10	closed_form
results/concordance.json	/values/ta1_y12_male_deriv/recode/value	-0.025694794750902	-0.0256947947509019	1.0061396160665481e-16	2.5694794750902003e-10	closed_form
results/concordance.json	/values/ta1_y13_diff_se/anchor_vs_recode/difference	2e-18	1.598e-15	1.596e-15	1e-10	closed_form
results/concordance.json	/values/ta1_y13_diff_se/paper_vs_recode/difference	0.0048718128033051	0.0048718128033067	1.6002824065886045e-15	1e-10	closed_form
results/concordance.json	/values/ta1_y13_diff_se/recode/p	0.976973386300358	0.97697338630036	1.9984014443252818e-15	9.7697338630036e-09	closed_form
results/concordance.json	/values/ta1_y13_diff_se/recode/value	0.0548718128033051	0.0548718128033067	1.5959455978986625e-15	5.48718128033067e-10	closed_form
results/concordance.json	/values/ta1_y13_fem_deriv/anchor_vs_recode/difference	1.58e-16	5.8e-17	1e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y13_fem_deriv/paper_vs_recode/difference	0.0034707171300834	0.0034707171300833	1.0018028073766061e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y13_fem_deriv/recode/value	-0.0434707171300834	-0.0434707171300833	1.0408340855860843e-16	4.34707171300834e-10	closed_form
results/concordance.json	/values/ta1_y13_male_deriv/anchor_vs_recode/difference	1.26e-16	2.6e-17	1e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y13_male_deriv/paper_vs_recode/difference	0.0018868581932592	0.0018868581932591	9.996344030316351e-17	1e-10	closed_form
results/concordance.json	/values/ta1_y13_male_deriv/recode/value	-0.0418868581932592	-0.0418868581932591	9.71445146547012e-17	4.18868581932592e-10	closed_form
results/concordance.json	/values/ta1_y14_diff_se/anchor_vs_recode/difference	1.47e-16	1.747e-15	1.6e-15	1e-10	closed_form
results/concordance.json	/values/ta1_y14_diff_se/paper_vs_recode/difference	0.0046072379259647	0.0046072379259663	1.6002824065886045e-15	1e-10	closed_form
results/concordance.json	/values/ta1_y14_diff_se/recode/p	0.733682459018518	0.733682459018526	7.993605777301127e-15	7.336824590185261e-09	closed_form
results/concordance.json	/values/ta1_y14_diff_se/recode/value	0.0646072379259647	0.0646072379259663	1.5959455978986625e-15	6.46072379259663e-10	closed_form
results/concordance.json	/values/ta1_y14_male_deriv/anchor_vs_recode/difference	1.68e-16	6.8e-17	1e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y14_male_deriv/paper_vs_recode/difference	0.0019210783643836	0.0019210783643837	9.996344030316351e-17	1e-10	closed_form
results/concordance.json	/values/ta1_y14_male_deriv/recode/value	-0.0580789216356164	-0.0580789216356163	9.71445146547012e-17	5.80789216356164e-10	closed_form
results/concordance.json	/values/ta1_y15_diff_se/anchor_vs_recode/difference	1.2e-16	1.82e-15	1.7e-15	1e-10	closed_form
results/concordance.json	/values/ta1_y15_diff_se/paper_vs_recode/difference	0.0047818252384578	0.0047818252384595	1.700029006457271e-15	1e-10	closed_form
results/concordance.json	/values/ta1_y15_diff_se/recode/p	0.570919824875547	0.570919824875556	8.992806499463768e-15	5.709198248755561e-09	closed_form
results/concordance.json	/values/ta1_y15_diff_se/recode/value	0.0747818252384578	0.0747818252384595	1.6930901125533637e-15	7.47818252384595e-10	closed_form
results/concordance.json	/values/ta1_y15_male_deriv/anchor_vs_recode/difference	1.83e-16	1.7e-17	1.6599999999999999e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y15_male_deriv/paper_vs_recode/difference	0.0042709850779736	0.0042709850779734	2.0036056147532122e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y15_male_deriv/recode/value	-0.0742709850779736	-0.0742709850779734	1.942890293094024e-16	7.42709850779736e-10	closed_form
results/concordance.json	/values/ta1_y16_diff_se/anchor_vs_recode/difference	9.6e-17	1.996e-15	1.9e-15	1e-10	closed_form
results/concordance.json	/values/ta1_y16_diff_se/paper_vs_recode/difference	0.0047615437666774	0.0047615437666755	1.900389567932592e-15	1e-10	closed_form
results/concordance.json	/values/ta1_y16_diff_se/recode/p	0.461444727668763	0.461444727668773	9.992007221626409e-15	4.6144472766877296e-09	closed_form
results/concordance.json	/values/ta1_y16_diff_se/recode/value	0.0852384562333226	0.0852384562333245	1.9012569296705806e-15	8.523845623332451e-10	closed_form
results/concordance.json	/values/ta1_y16_male_deriv/anchor_vs_recode/difference	1.25e-16	2.5e-17	1.0000000000000001e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y16_male_deriv/paper_vs_recode/difference	0.0004630485203307	0.0004630485203306	1.0001765041178778e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y16_male_deriv/recode/value	-0.0904630485203307	-0.0904630485203306	9.71445146547012e-17	9.04630485203307e-10	closed_form
results/concordance.json	/values/ta1_y17_diff_se/anchor_vs_recode/difference	1.28e-16	2.128e-15	1.9999999999999998e-15	1e-10	closed_form
results/concordance.json	/values/ta1_y17_diff_se/paper_vs_recode/difference	0.0041150986987176	0.0041150986987156	1.99926880606327e-15	1e-10	closed_form
results/concordance.json	/values/ta1_y17_diff_se/recode/p	0.385713801669926	0.385713801669936	9.992007221626409e-15	3.85713801669936e-09	closed_form
results/concordance.json	/values/ta1_y17_diff_se/recode/value	0.0958849013012824	0.0958849013012844	1.9984014443252818e-15	9.58849013012844e-10	closed_form
results/concordance.json	/values/ta1_y18_diff_se/anchor_vs_recode/difference	2.8e-16	2.72e-15	2.4400000000000002e-15	1e-10	closed_form
results/concordance.json	/values/ta1_y18_diff_se/paper_vs_recode/difference	0.003335661931717	0.003335661931714	3.000204251701888e-15	1e-10	closed_form
results/concordance.json	/values/ta1_y18_diff_se/recode/p	0.331560345000152	0.331560345000161	8.992806499463768e-15	3.3156034500016104e-09	closed_form
results/concordance.json	/values/ta1_y18_diff_se/recode/value	0.106664338068283	0.106664338068286	2.9976021664879227e-15	1.06664338068286e-09	closed_form
results/concordance.json	/values/ta1_y18_fem_deriv/anchor_vs_recode/difference	9.1e-16	9e-17	8.2e-16	1e-10	closed_form
results/concordance.json	/values/ta1_y18_fem_deriv/paper_vs_recode/difference	0.003576522851612	0.003576522851613	1.0000680839006293e-15	1e-10	closed_form
results/concordance.json	/values/ta1_y18_fem_deriv/recode/value	-0.226423477148388	-0.226423477148387	9.992007221626409e-16	2.2642347714838802e-09	closed_form
results/concordance.json	/values/ta1_y19_diff_se/anchor_vs_recode/difference	1.5e-16	2.85e-15	2.7e-15	1e-10	closed_form
results/concordance.json	/values/ta1_y19_diff_se/paper_vs_recode/difference	0.002459817190013	0.00245981719001	3.000204251701888e-15	1e-10	closed_form
results/concordance.json	/values/ta1_y19_diff_se/recode/p	0.291582050531016	0.291582050531025	8.992806499463768e-15	2.91582050531025e-09	closed_form
results/concordance.json	/values/ta1_y19_diff_se/recode/value	0.117540182809987	0.11754018280999	2.9976021664879227e-15	1.1754018280999e-09	closed_form
results/concordance.json	/values/ta1_y20_diff_se/anchor_vs_recode/difference	2.6e-16	2.26e-15	2e-15	1e-10	closed_form
results/concordance.json	/values/ta1_y20_diff_se/paper_vs_recode/difference	0.001512043459563	0.001512043459561	2.0001361678012586e-15	1e-10	closed_form
results/concordance.json	/values/ta1_y20_diff_se/recode/p	0.261210743147376	0.261210743147386	9.992007221626409e-15	2.6121074314738604e-09	closed_form
results/concordance.json	/values/ta1_y20_diff_se/recode/value	0.128487956540437	0.128487956540439	2.0261570199409107e-15	1.2848795654043902e-09	closed_form
results/repro_recode.json	/values/s1_text_fxe2_p/value	0.0708629663677911	0.0708629663677949	3.802513859341161e-15	7.086296636779491e-10	closed_form
results/repro_recode.json	/values/s1_text_fxe_p/value	0.0123467014249807	0.0123467014249816	9.003214840319629e-16	1.23467014249816e-10	closed_form
results/repro_recode.json	/values/t2_m1_exp2_b/p	4.25249598577003e-06	4.25249598576925e-06	7.801173444212106e-19	1e-10	closed_form
results/repro_recode.json	/values/t2_m1_exp2_b/se	0.00176052584292875	0.00176052584292873	1.9949319973733282e-17	1e-10	closed_form
results/repro_recode.json	/values/t2_m1_exp2_b/value	-0.00809603172117859	-0.00809603172117858	1.0408340855860843e-17	1e-10	closed_form
results/repro_recode.json	/values/t2_m1_exp2_se/value	0.00176052584292875	0.00176052584292873	1.9949319973733282e-17	1e-10	closed_form
results/repro_recode.json	/values/t2_m1_exp_b/p	7.94283058721978e-07	7.9428305872192e-07	5.802175688691957e-20	1e-10	closed_form
results/repro_recode.json	/values/t2_m1_exp_b/se	0.0341539249324122	0.0341539249324121	9.71445146547012e-17	3.41539249324122e-10	closed_form
results/repro_recode.json	/values/t2_m1_exp_se/value	0.0341539249324122	0.0341539249324121	9.71445146547012e-17	3.41539249324122e-10	closed_form
results/repro_recode.json	/values/t2_m1_female_b/p	0.00058145062879116	0.000581450628791232	7.19910242530375e-17	1e-10	closed_form
results/repro_recode.json	/values/t2_m1_female_b/se	0.430194326056724	0.43019432605673	6.050715484207103e-15	4.3019432605673005e-09	closed_form
results/repro_recode.json	/values/t2_m1_female_pstar/value	0.00058145062879116	0.000581450628791232	7.19910242530375e-17	1e-10	closed_form
results/repro_recode.json	/values/t2_m1_female_se/value	0.430194326056724	0.43019432605673	6.050715484207103e-15	4.3019432605673005e-09	closed_form
results/repro_recode.json	/values/t2_m1_fxe2_b/p	0.0708629663677911	0.0708629663677949	3.802513859341161e-15	7.086296636779491e-10	closed_form
results/repro_recode.json	/values/t2_m1_fxe2_b/se	0.00564631341531564	0.00564631341531572	7.979727989493313e-17	1e-10	closed_form
results/repro_recode.json	/values/t2_m1_fxe2_se/value	0.00564631341531564	0.00564631341531572	7.979727989493313e-17	1e-10	closed_form
results/repro_recode.json	/values/t2_m1_fxe_b/p	0.0123467014249807	0.0123467014249816	9.003214840319629e-16	1.23467014249816e-10	closed_form
results/repro_recode.json	/values/t2_m1_fxe_b/se	0.105351064716677	0.105351064716678	9.992007221626409e-16	1.05351064716678e-09	closed_form
results/repro_recode.json	/values/t2_m1_fxe_pstar/value	0.0123467014249807	0.0123467014249816	9.003214840319629e-16	1.23467014249816e-10	closed_form
results/repro_recode.json	/values/t2_m1_fxe_se/value	0.105351064716677	0.105351064716678	9.992007221626409e-16	1.05351064716678e-09	closed_form
results/repro_recode.json	/values/ta1_y01_diff_se/p	0.0101570021909206	0.0101570021909215	8.98586760555986e-16	1.0157002190921499e-10	closed_form
results/repro_recode.json	/values/ta1_y01_diff_se/value	0.0945855023241163	0.0945855023241174	1.096345236817342e-15	9.45855023241174e-10	closed_form
results/repro_recode.json	/values/ta1_y01_fem_deriv/value	0.395615906913846	0.395615906913847	9.992007221626409e-16	3.956159069138471e-09	closed_form
results/repro_recode.json	/values/ta1_y01_pstar/value	0.0101570021909206	0.0101570021909215	8.98586760555986e-16	1.0157002190921499e-10	closed_form
results/repro_recode.json	/values/ta1_y02_diff_se/p	0.00798136566940444	0.00798136566940519	7.494005416219807e-16	1e-10	closed_form
results/repro_recode.json	/values/ta1_y02_diff_se/value	0.0839585284789175	0.0839585284789186	1.1102230246251565e-15	8.395852847891861e-10	closed_form
results/repro_recode.json	/values/ta1_y02_pstar/value	0.00798136566940444	0.00798136566940519	7.494005416219807e-16	1e-10	closed_form
results/repro_recode.json	/values/ta1_y03_diff_se/p	0.0059285697521539	0.0059285697521545	6.002143226879753e-16	1e-10	closed_form
results/repro_recode.json	/values/ta1_y03_diff_se/value	0.0735302563592484	0.0735302563592494	9.992007221626409e-16	7.35302563592494e-10	closed_form
results/repro_recode.json	/values/ta1_y03_pstar/value	0.0059285697521539	0.0059285697521545	6.002143226879753e-16	1e-10	closed_form
results/repro_recode.json	/values/ta1_y04_diff_se/p	0.00410826686823315	0.00410826686823363	4.805184028455756e-16	1e-10	closed_form
results/repro_recode.json	/values/ta1_y04_diff_se/value	0.0633988133772247	0.0633988133772256	9.020562075079397e-16	6.33988133772256e-10	closed_form
results/repro_recode.json	/values/ta1_y04_pstar/value	0.00410826686823315	0.00410826686823363	4.805184028455756e-16	1e-10	closed_form
results/repro_recode.json	/values/ta1_y05_diff_se/p	0.00264359911946403	0.00264359911946441	3.7990444123892075e-16	1e-10	closed_form
results/repro_recode.json	/values/ta1_y05_diff_se/value	0.053732367493861	0.0537323674938618	8.049116928532385e-16	5.37323674938618e-10	closed_form
results/repro_recode.json	/values/ta1_y05_male_deriv/value	0.0876496493455983	0.0876496493455982	9.71445146547012e-17	8.764964934559829e-10	closed_form
results/repro_recode.json	/values/ta1_y05_pstar/value	0.00264359911946403	0.00264359911946441	3.7990444123892075e-16	1e-10	closed_form
results/repro_recode.json	/values/ta1_y06_diff_se/p	0.00164236733047372	0.00164236733047402	2.9989032090949053e-16	1e-10	closed_form
results/repro_recode.json	/values/ta1_y06_diff_se/value	0.0448327105674225	0.0448327105674233	7.979727989493313e-16	4.48327105674233e-10	closed_form
results/repro_recode.json	/values/ta1_y06_pstar/value	0.00164236733047372	0.00164236733047402	2.9989032090949053e-16	1e-10	closed_form
results/repro_recode.json	/values/ta1_y07_diff_se/p	0.0011894870149324	0.00118948701493273	3.3003114130458755e-16	1e-10	closed_form
results/repro_recode.json	/values/ta1_y07_diff_se/value	0.0372535018303113	0.0372535018303123	9.992007221626409e-16	3.72535018303123e-10	closed_form
results/repro_recode.json	/values/ta1_y07_pstar/value	0.0011894870149324	0.00118948701493273	3.3003114130458755e-16	1e-10	closed_form
results/repro_recode.json	/values/ta1_y08_diff_se/p	0.00168098205690312	0.00168098205690365	5.299580219109146e-16	1e-10	closed_form
results/repro_recode.json	/values/ta1_y08_diff_se/value	0.0319487355288365	0.0319487355288374	9.020562075079397e-16	3.1948735528837404e-10	closed_form
results/repro_recode.json	/values/ta1_y08_pstar/value	0.00168098205690312	0.00168098205690365	5.299580219109146e-16	1e-10	closed_form
results/repro_recode.json	/values/ta1_y09_diff_se/p	0.00796794620167105	0.00796794620167339	2.3401419690927128e-15	1e-10	closed_form
results/repro_recode.json	/values/ta1_y09_diff_se/value	0.0301441013572116	0.0301441013572128	1.2004286453759505e-15	3.0144101357212803e-10	closed_form
results/repro_recode.json	/values/ta1_y09_male_deriv/value	0.0228813955761695	0.0228813955761696	1.0061396160665481e-16	2.28813955761696e-10	closed_form
results/repro_recode.json	/values/ta1_y09_pstar/value	0.00796794620167105	0.00796794620167339	2.3401419690927128e-15	1e-10	closed_form
results/repro_recode.json	/values/ta1_y10_diff_se/p	0.0660785910851219	0.066078591085133	1.1102230246251565e-14	6.607859108513301e-10	closed_form
results/repro_recode.json	/values/ta1_y10_diff_se/value	0.0324292897370254	0.0324292897370268	1.4016565685892601e-15	3.24292897370268e-10	closed_form
results/repro_recode.json	/values/ta1_y10_fem_deriv/value	0.0663009388808991	0.0663009388808992	1.1102230246251565e-16	6.630093888089921e-10	closed_form
results/repro_recode.json	/values/ta1_y10_male_deriv/value	0.00668933213381234	0.0066893321338124	5.984795992119984e-17	1e-10	closed_form
results/repro_recode.json	/values/ta1_y11_diff_se/p	0.303098310819804	0.303098310819821	1.7041923427996153e-14	3.03098310819821e-09	closed_form
results/repro_recode.json	/values/ta1_y11_diff_se/value	0.0380748954106748	0.0380748954106762	1.4016565685892601e-15	3.80748954106762e-10	closed_form
results/repro_recode.json	/values/ta1_y11_fem_deriv/value	0.0297103868772382	0.0297103868772383	1.0061396160665481e-16	2.97103868772383e-10	closed_form
results/repro_recode.json	/values/ta1_y11_male_deriv/value	-0.00950273130854484	-0.00950273130854476	7.979727989493313e-17	1e-10	closed_form
results/repro_recode.json	/values/ta1_y12_diff_se/p	0.68160169769256	0.681601697692569	8.992806499463768e-15	6.816016976925689e-09	closed_form
results/repro_recode.json	/values/ta1_y12_diff_se/value	0.045856115510273	0.0458561155102744	1.4016565685892601e-15	4.5856115510274404e-10	closed_form
results/repro_recode.json	/values/ta1_y12_fem_deriv/value	-0.00688016512642264	-0.00688016512642248	1.6046192152785466e-16	1e-10	closed_form
results/repro_recode.json	/values/ta1_y12_male_deriv/value	-0.025694794750902	-0.0256947947509019	1.0061396160665481e-16	2.5694794750902003e-10	closed_form
results/repro_recode.json	/values/ta1_y13_diff_se/p	0.976973386300358	0.97697338630036	1.9984014443252818e-15	9.7697338630036e-09	closed_form
results/repro_recode.json	/values/ta1_y13_diff_se/value	0.0548718128033051	0.0548718128033067	1.5959455978986625e-15	5.48718128033067e-10	closed_form
results/repro_recode.json	/values/ta1_y13_fem_deriv/value	-0.0434707171300834	-0.0434707171300833	1.0408340855860843e-16	4.34707171300834e-10	closed_form
results/repro_recode.json	/values/ta1_y13_male_deriv/value	-0.0418868581932592	-0.0418868581932591	9.71445146547012e-17	4.18868581932592e-10	closed_form
results/repro_recode.json	/values/ta1_y14_diff_se/p	0.733682459018518	0.733682459018526	7.993605777301127e-15	7.336824590185261e-09	closed_form
results/repro_recode.json	/values/ta1_y14_diff_se/value	0.0646072379259647	0.0646072379259663	1.5959455978986625e-15	6.46072379259663e-10	closed_form
results/repro_recode.json	/values/ta1_y14_male_deriv/value	-0.0580789216356164	-0.0580789216356163	9.71445146547012e-17	5.80789216356164e-10	closed_form
results/repro_recode.json	/values/ta1_y15_diff_se/p	0.570919824875547	0.570919824875556	8.992806499463768e-15	5.709198248755561e-09	closed_form
results/repro_recode.json	/values/ta1_y15_diff_se/value	0.0747818252384578	0.0747818252384595	1.6930901125533637e-15	7.47818252384595e-10	closed_form
results/repro_recode.json	/values/ta1_y15_male_deriv/value	-0.0742709850779736	-0.0742709850779734	1.942890293094024e-16	7.42709850779736e-10	closed_form
results/repro_recode.json	/values/ta1_y16_diff_se/p	0.461444727668763	0.461444727668773	9.992007221626409e-15	4.6144472766877296e-09	closed_form
results/repro_recode.json	/values/ta1_y16_diff_se/value	0.0852384562333226	0.0852384562333245	1.9012569296705806e-15	8.523845623332451e-10	closed_form
results/repro_recode.json	/values/ta1_y16_male_deriv/value	-0.0904630485203307	-0.0904630485203306	9.71445146547012e-17	9.04630485203307e-10	closed_form
results/repro_recode.json	/values/ta1_y17_diff_se/p	0.385713801669926	0.385713801669936	9.992007221626409e-15	3.85713801669936e-09	closed_form
results/repro_recode.json	/values/ta1_y17_diff_se/value	0.0958849013012824	0.0958849013012844	1.9984014443252818e-15	9.58849013012844e-10	closed_form
results/repro_recode.json	/values/ta1_y18_diff_se/p	0.331560345000152	0.331560345000161	8.992806499463768e-15	3.3156034500016104e-09	closed_form
results/repro_recode.json	/values/ta1_y18_diff_se/value	0.106664338068283	0.106664338068286	2.9976021664879227e-15	1.06664338068286e-09	closed_form
results/repro_recode.json	/values/ta1_y18_fem_deriv/value	-0.226423477148388	-0.226423477148387	9.992007221626409e-16	2.2642347714838802e-09	closed_form
results/repro_recode.json	/values/ta1_y19_diff_se/p	0.291582050531016	0.291582050531025	8.992806499463768e-15	2.91582050531025e-09	closed_form
results/repro_recode.json	/values/ta1_y19_diff_se/value	0.117540182809987	0.11754018280999	2.9976021664879227e-15	1.1754018280999e-09	closed_form
results/repro_recode.json	/values/ta1_y20_diff_se/p	0.261210743147376	0.261210743147386	9.992007221626409e-15	2.6121074314738604e-09	closed_form
results/repro_recode.json	/values/ta1_y20_diff_se/value	0.128487956540437	0.128487956540439	2.0261570199409107e-15	1.2848795654043902e-09	closed_form
```

</details>

### Saved regenerated outputs

The archive is at `~/.cache/ai-repro-replay/wald-2024-ps/attempt2/`. I independently calculated the manifest SHA-256 and verified all 27 archived file digests against it.

```text
6f0370aa2e743ac44e324df620ebca57725542ee02ce06750fdb59d4c6df3d79  REGENERATED.json
ebc88697e27f8f244163227b2251e8b11753b990e93609c50c44c7185094565e  manuscript/figures/experience-slopes.png
0446ae8a9f384bb547f219ba7aebe71b44b54c22ed90eca5b61e4ec789be514e  manuscript/figures/indirect-effects.png
3fdf63259cfb23be4543869cc959805d934459cd2a956123ef83e1df2d44058b  manuscript/rendered/manuscript.docx
cb816bbeaed94df867592057c1f8ca852318e19d961edaf8523347f62bdf189d  manuscript/rendered/manuscript.html
b09c41187da8044cd4681d254729d681c032ba905aa1eda8e4e480871063ffe3  manuscript/rendered/manuscript.pdf
33ad5f0cde2c82558b2bc1c23d53d2cf9b713b83d1e888a07208e028ad4055f9  manuscript/rendered/manuscript_with_supplement.pdf
f98766a1da7d4fbb70fdb877e4cafba6c25f413b910fda59b51dd868227f52af  manuscript/rendered/supplement.html
93e6ff45c1a0b9921e75c9991056960f70b0999d934b066594d79edf6fea359d  manuscript/rendered/supplement.pdf
b85feab7f98288c5532882bfd80327b2cbc4f13dbf6c7ca64f9247bf132b3e99  results/concordance.json
3a1a46db2d6c2b7bf9bfd7dfe62811d4401bcc21950bd1ebe83be1f7c9a81ab9  results/prose_audit.json
0b66b4825ba6cccb44c1a9a18dd36e8eba3c2c9d6a67f34d3ea41b486f8bc3c0  results/render_receipt.json
4b868c7dab4c6c64e6e0d26f51473a69979b6e81ccfdb04639cc9788aca46eb3  results/repro_anchor.json
0d02bca21634825d7ceae02309ad27988dc0b13ff5a854e423ca5351b19efd25  results/repro_recode.json
af830dcf1d6e1a85222930ab685773e2fae8a1ce9dc68e4c04da3a09e46957ae  results/tier1/T1-01.json
adf287ea888f62690a85a6d2df358766fe5e39aea3a2e3161624b5bc4c3ddcf9  results/tier1/T1-02.json
42245a4c124ffbfd57b20999b6e0b8c26ae7df5680f1ba524d10a1efa286e303  results/tier1/T1-03.json
0fd7d0c9baf76f37fa48d14430ad4a6d11c0a7a0af2fe3b980346ce5d9123a3f  results/tier1/T1-04.json
cb4649f0ab24f47331e9de5cb36775a2152f4e4e11411956b966db6a22ab7d3b  results/tier1/T1-05.json
e7014ea5885863bc3274ebd30b06476c9d2327aa488b98dbac646f7c0219dae0  results/tier1/T1-06.json
5caf2d519e72cf0fe998b7a58c63ccebf1d8b682432d17521cfa1cd3de7129a5  results/tier1/T1-07.json
6d8b2e349a078814d1ad6eb1cf47256d40be42428bab7090618574361754cb3c  results/tier1/T1-08.json
c75498a6c56544a92fb3eb0128ef1263add90bf81567fb514bd8e2430a69643d  results/tier1/T1-09.json
0d4068334d6c145bcb6e1bb8185e5ed7a2dfe4a990d6da42045e472cc0519374  results/tier2/T2-01.json
187da465872c86e12e89bd1a28d7d4147682ce37dcfab4b572b42bc7a6fb78d6  results/tier2/T2-02.json
5cba7eb60b3e6ed6566e7482c47e6f2fc6d1e4f6e56161452862f065dc10d37d  results/tier2/T2-03.json
c1a5d434b00be29897ece8249281a614b841094d9ac65a38e29107a35f5878c3  results/tier2/T2-04.json
af5bdb9de304bf766a1ef4c6bb17cfe68ff6e7ace6d61d68cbc683d361e82d74  results/verdicts.json
```

## Worktree cleanup

I restored the deposited files with `git checkout -- .` and reran `make verify` successfully. I removed `/tmp/wald-2024-ps-reference-2` and retained the regenerated archive outside the repository.

COLD AUDIT: PASS
