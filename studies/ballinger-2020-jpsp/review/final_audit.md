# Ballinger and Crocker cold reproducibility audit, attempt 2

I audited commit `82117904e317f86ebcb40cf4c4f84819950c3431` (tag `ballinger-2020-jpsp-release-2`) on 11 December 2026. I ran the commands from `studies/ballinger-2020-jpsp`. The worktree began with no raw data, original scripts, R libraries, Python virtual environment, or analysis checkpoints. I used the documented downloads and restores to populate the worktree.

## Host and versions

`openclaw` ran Ubuntu 24.04.4 LTS, x86-64, Linux 7.0.0-43-generic, and glibc 2.39, with four CPUs and 15 GiB RAM. I recorded R 4.6.1 (`/usr/bin/R`, `/usr/bin/Rscript`, R home `/usr/lib/R`), GCC/G++/GNU Fortran 13.3.0, GNU Make 4.3, JAGS 4.3.2, OpenBLAS 0.3.26, Quarto 1.10.18, Typst 0.15.1, Poppler 24.02.0, Git 2.43.0, `uv` 0.12.17, OpenSSL 3.0.13, and project CPython 3.13.15 with PyYAML 6.0.3.

## 1. Integrity and raw inputs

| Command | Result | Wall time |
| --- | --- | ---: |
| `make -n all` | Exit 0. Listed verification, report and analysis restore, analyses, concordance, verdicts, figures, all document renders, and prose and verdict checks. | 0.006 s |
| `make verify` | Exit 0. Printed `Lock verify complete for ballinger-2020-jpsp` and `Manifest and replay coverage verified`. | 12.417 s |
| `uv run --project ../.. --locked python -` (YAML and lockfile probe) | Exit 0. PyYAML parsed `codecheck.yml` and all 10 manifest paths existed. Both R lockfiles pin 4.6.1. The analysis lock has 205 packages and pins `rstan` 2.32.7, `StanHeaders` 2.39.1.1, `brms` 2.22.0 and `bridgesampling` 1.2-1, in line with the README. The report lock has 26 packages. The README matches the 3.13 pin in `../../.python-version`. The root `uv.lock` permits Python >=3.11 and `uv` selected 3.13.15. | <1 s |
| README OSF retrieval block (`uv run --project ../.. --locked python - <<'PY'`) | Exit 0. Printed `Retrieved OSF deposit and populated original/`. | 20 min 53.303 s |
| README inventory verification block (same invocation) | Exit 0. Printed `Verified 516 files against intake/inventory.json`. | 6.228 s |

The README copy step populated `original/` with the 506 upstream files. I verified integrity before any deposited file was rewritten.

## 2. Restore and runtime isolation

`make restore` exited 0 in 6 min 10.509 s. It built 26 report packages from source and installed 198 analysis packages, in addition to the analysis bootstrap of `renv` and six R-bundled packages. The restore reported `Verified 205 pinned namespaces and synthetic helper checks in R and a clean PSOCK child.`

I ran these independent probes with the README invocation prefixes. The R probe loaded every locked package in the parent and a fresh `--vanilla` PSOCK child, comparing resolved canonical paths and package versions against the lock. The Python probe compared the parent and a fresh child, including the interpreter, search paths, and the installed PyYAML module.

```sh
R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/render/library" Rscript --vanilla /tmp/ballinger-cold-audit-2.kVrPVw/check-r-library.R env/render/renv.lock
R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library" OPENBLAS_NUM_THREADS=1 Rscript --vanilla /tmp/ballinger-cold-audit-2.kVrPVw/check-r-library.R env/renv.lock
uv run --project ../.. --locked python /tmp/ballinger-cold-audit-2.kVrPVw/check-python.py
```

- Report R (1.318 s). Both processes resolved all 26 locked packages under `env/render/library`, including `renv` 1.3.1, `knitr` 1.52, `rmarkdown` 2.32, and `jsonlite` 2.0.0.
- Analysis R (12.998 s). Both processes resolved 199 of the 205 pinned packages under `env/renv/library`, including `rstan` 2.32.7, `StanHeaders` 2.39.1.1, `brms` 2.22.0, `bridgesampling` 1.2-1, and `rjags` 4-17. The documented host R distribution supplied `boot`, `codetools`, `lattice`, `MASS`, `nnet`, and `rpart` from `/usr/lib/R/library`. Each R process used its selected study library and the bundled R library as its only library paths.
- Python (0.097 s). Both processes used the repository-local `../../.venv/bin/python` and its sole `site-packages` directory. The standard library and base CPython 3.13.15 came from the `uv`-managed runtime.

## 3. Documents from deposited results

`make check` exited 0 in 47.732 s. It printed `Verified 6 output(s) and 738 manuscript numeric tokens`, `0 hard failures; 0 soft findings`, and `Computed verdicts for ballinger-2020-jpsp`.

I ran `pdfinfo` and `pdftoppm -r 100 -png` on `manuscript/rendered/manuscript.pdf`, `supplement.pdf`, and `manuscript_with_supplement.pdf`. The commands exited 0 in 21.668 s. I inspected the contact sheets for all 11 manuscript pages, 37 supplement pages, and 48 combined pages. I saw no blank pages, clipped content, or visible code errors. The manuscript's Statements section on page 10 contains the human sign-off placeholders. A raster comparison found that every page of the combined PDF matched its standalone counterpart pixel for pixel. Poppler's `pdfinfo` printed `Syntax Error: Suspects object is wrong type (boolean)` for both standalone PDFs. Both rasterised in full, and the combined PDF produced no such diagnostic.

I ran `git checkout -- .` and repeated `make verify`. Verification exited 0 in 12.253 s and again printed `Lock verify complete for ballinger-2020-jpsp` and `Manifest and replay coverage verified`.

## 4. Compare-only re-audit

I reused the 25 saved outputs from attempt 1 at `~/.cache/ai-repro-replay/ballinger-2020-jpsp/attempt1/`. The full recomputation ran on commit `d96b1e0ca947dc680cc8fa9ffba654d183827330` and took 22 h 36 min 49 s including restarts. The old comparator reported 883 failures under the original release rules. The committed `review/final_audit_attempt1.md` records the run, comparator output, and each saved file's SHA-256.

```sh
git diff --name-status d96b1e0ca947dc680cc8fa9ffba654d183827330 HEAD
uv run --project ../.. --locked python ../../scripts/cold_replay.py recompare --study . --saved ~/.cache/ai-repro-replay/ballinger-2020-jpsp/attempt1
uv run --project ../.. --locked python ../../scripts/verdict_engine.py check-results --study .
```

The SHA-256 of `REGENERATED.json` was `dc84f8fd601ded504f7be5c6851573df7c4fa46352cc22f9fd962eda717330bb`, which appears in `review/final_audit_attempt1.md` at the audited HEAD. The replay tool verified the archive against the manifest and I independently rehashed all 25 files. The diff comprised `README.md`, `replay.json`, `results/MANIFEST.sha256`, and the unlisted `provenance/log.jsonl`, `provenance/packets/6D-replay-packaging.json`, and `review/final_audit_attempt1.md`. All four README command blocks were identical. The JSON diff was confined to `roles`, with 111 roles added and zero existing roles edited or removed. The Makefile, study code, data, environments, protocol, substantive results, manuscript, pipeline scripts, rubrics, templates, and root lockfiles had no changes.

`recompare` exited 0 in 27.014 s and printed `25 files, 119216 numbers, 0 failures, 15 ignored (reused d96b1e0ca947)`. The comparison used the certified attempt 1 outputs throughout. The point estimates, Monte Carlo errors, and diagnostics from three anchor models with overflowing seeds explain the numerical differences. Their anchor, concordance and Tier 2 values were accepted under the explicit rules below. Both PNG figures matched by decoded raster.

### Required gates and verdicts

`check-results` exited 0 in 0.345 s and printed `Valid: T1-01, T1-02, T1-03, T1-04, T1-05, T1-06, T1-07, T1-08, T1-09`. All nine saved Tier 1 results matched the deposited files byte for byte and had `execution_status: complete`. All 36 eligible cells passed their required gates. The same 19 cells were infeasible.

The two `results/verdicts.json` files matched byte for byte. I independently passed the saved Tier 1 results and locked plan to the executable evaluator using `uv run --project ../.. --locked python -` (0.287 s). All 20 check labels and six claim labels matched. The claim labels were C1 Qualified, C2 Fragile, C3-A Indeterminate, C3-B Indeterminate, C4 Untested, and C5 Indeterminate.

The fixed input `review/judgements.json` supplied the 12 contested-choice positions below and the claim narratives. There were no check-leg judgements. These positions matched the fixed input and both copies of the verdict file.

| Fixed position | Choices |
| --- | --- |
| Error | B1, B7, B8 |
| Equally defensible | B2, B3, B4, B5, B6, B9, B10, B11 |
| Inferior | B12 |

### Ignored and toleranced comparisons

The 15 ignored comparisons were the render receipt, three actual seed arrays, the anchor warning list, the label and reason for `t5_belong_se` in the anchor-versus-recode contrast, two summary counts for that contrast, and all six rendered document comparisons. The rule table below records why each was ignored. The explicit numeric roles accepted 462 differences. The default rule requires exact closed-form integers and accepts finite floating-point differences up to `max(1e-10, 1e-8 * max(abs(deposited), abs(regenerated)))`. No differing values used that default. Iterative roles without an explicit bound use `max(1e-3 * abs(deposited), 1e-8)`.

I extracted and diffed the text of all six deposited and saved documents in 13.175 s together with the digest, role, and gate checks. The comparison found two changed numbers in each standalone manuscript, corresponding to the split between Exact within printed precision and Exact within three Monte Carlo standard errors. The supplements had 27 numeric changes and a `Material` to `Exact` change, reflecting the anchor-derived values and the concordance tally. The combined PDF contained the same changes as its constituent documents.

| Rendered output | Numeric tokens in each version | Changed numeric tokens |
| --- | ---: | ---: |
| `manuscript.docx` | 738 | 2 |
| `manuscript.html` | 738 | 2 |
| `manuscript.pdf` | 749 | 2 |
| `manuscript_with_supplement.pdf` | 5935 | 29 |
| `supplement.html` | 5136 | 27 |
| `supplement.pdf` | 5186 | 27 |

The document rule checks only the numeric token count when extracted text differs. It can therefore accept other text or value changes that preserve that count. The independent text diff confirmed that the observed changes in this saved run were the expected propagated anchor and concordance changes. All documented workflow commands ran without extra setup beyond the stated prerequisites. The three overflowing original-author seeds still introduce stochastic variation on a fresh run. This audit tested one certified recomputation against the release-2 rules.

The table lists every replay role, its tolerance where applicable, and the reason recorded in the release. The first row is the existing render-receipt exclusion. All subsequent rows were added in release 2. Counts refer to matched comparisons under first-match precedence, with an ignored JSON subtree counted once.

| Path | JSON pointer glob | Rule | Compared or ignored / differed | Reason |
| --- | --- | --- | ---: | --- |
| `results/render_receipt.json` | `*` | ignore | 1 / 1 | timestamps and digests of files that embed build metadata. rendered text is compared instead |
| `results/repro_anchor.json` | `/seeds/s4.WI_H1_Model.actual*` | ignore | 1 / 1 | original-author script requests seed 7897389996 (>32-bit signed integer limit). rstan::check_seed() coerces to NA and draws fresh random chain seeds on each run |
| `results/repro_anchor.json` | `/seeds/s5.IdentityThreat_CBMC_H1_Model.actual*` | ignore | 1 / 1 | original-author script requests seed 3555599386 (>32-bit signed integer limit). rstan::check_seed() coerces to NA and draws fresh random chain seeds on each run |
| `results/repro_anchor.json` | `/seeds/meta.GDValued_CBMC_H1_Model.actual*` | ignore | 1 / 1 | original-author script requests seed 7225667447 (>32-bit signed integer limit). rstan::check_seed() coerces to NA and draws fresh random chain seeds on each run |
| `results/repro_anchor.json` | `/warnings*` | ignore | 1 / 1 | warning capture count and ordering depend on checkpoint-resume stage order, not statistical outputs |
| `results/repro_anchor.json` | `/values/[st][34]_incl_bf01*/value` | tolerance 0.012 | 2 / 2 | two-run 3\*sqrt(2)\*MCSE (~0.0114) for s4.WI_H1_Model BF01 (t3_incl_bf01, s4_incl_bf01_text. MCSE ~0.00269) under rstan fallback seeds from >32-bit seed 7897389996 |
| `results/repro_anchor.json` | `/values/[st][34]_incl_bf01*/mcse` | tolerance 0.001 | 2 / 2 | Monte Carlo spread of bridge-sampling MCSE estimator for s4.WI_H1_Model BF01 (t3_incl_bf01, s4_incl_bf01_text. MCSE ~0.00269) under rstan fallback seeds |
| `results/repro_anchor.json` | `/values/[st][34]_incl_bf01*/diagnostics/alternative/rhat` | iterative (default) | 2 / 2 | MCMC split-Rhat for s4.WI_H1_Model (t3_incl_bf01, s4_incl_bf01_text) under rstan fallback seeds from >32-bit seed 7897389996 |
| `results/repro_anchor.json` | `/values/[st][34]_incl_bf01*/diagnostics/alternative/ess_*` | iterative 1500 | 4 / 4 | MCMC bulk/tail ESS spread across independent fallback seeds for s4.WI_H1_Model (t3_incl_bf01, s4_incl_bf01_text. ESS ~10,000-13,000) |
| `results/repro_anchor.json` | `/values/[st][34]_incl_bf01*/diagnostics/bridge_cv/1` | iterative 0.0005 | 2 / 2 | bridge-sampling CV for alternative model s4.WI_H1_Model (t3_incl_bf01, s4_incl_bf01_text) under rstan fallback seeds |
| `results/repro_anchor.json` | `/values/t3_incl_*/value` | tolerance 0.02 | 4 / 4 | two-run 3\*sqrt(2)\*max(MCSE) (~0.0190) across s4.WI_H1_Model posterior summaries (t3_incl_{b,se,hdi_lo,hdi_hi}. max MCSE 0.00447) under rstan fallback seeds from >32-bit seed 7897389996 |
| `results/repro_anchor.json` | `/values/t3_incl_*/mcse` | tolerance 0.002 | 4 / 4 | Monte Carlo spread of posterior MCSE across s4.WI_H1_Model summaries (t3_incl_{b,se,hdi_lo,hdi_hi}) under rstan fallback seeds |
| `results/repro_anchor.json` | `/values/t3_incl_*/diagnostics/rhat` | iterative (default) | 4 / 4 | MCMC split-Rhat for s4.WI_H1_Model posterior summaries (t3_incl_{b,se,hdi_lo,hdi_hi}) under rstan fallback seeds |
| `results/repro_anchor.json` | `/values/t3_incl_*/diagnostics/ess_*` | iterative 2500 | 8 / 8 | MCMC bulk/tail ESS spread across independent fallback seeds for s4.WI_H1_Model (t3_incl_{b,se,hdi_lo,hdi_hi}. ESS ~15,600-22,400) |
| `results/repro_anchor.json` | `/values/[st]5_threat_bf01*/value` | tolerance 20 | 2 / 2 | two-run 3\*sqrt(2)\*MCSE (~19.66) for s5.IdentityThreat_CBMC_H1_Model BF01 (t5_threat_bf01, s5_threat_bf01_text. MCSE ~4.63) under rstan fallback seeds from >32-bit seed 3555599386 |
| `results/repro_anchor.json` | `/values/[st]5_threat_bf01*/mcse` | tolerance 0.5 | 2 / 2 | Monte Carlo spread of bridge-sampling MCSE estimator for s5.IdentityThreat_CBMC_H1_Model BF01 (t5_threat_bf01, s5_threat_bf01_text. MCSE ~4.63) under rstan fallback seeds |
| `results/repro_anchor.json` | `/values/[st]5_threat_bf01*/diagnostics/alternative/rhat` | iterative (default) | 2 / 2 | MCMC split-Rhat for s5.IdentityThreat_CBMC_H1_Model (t5_threat_bf01, s5_threat_bf01_text) under rstan fallback seeds from >32-bit seed 3555599386 |
| `results/repro_anchor.json` | `/values/[st]5_threat_bf01*/diagnostics/alternative/ess_*` | iterative 1500 | 4 / 4 | MCMC bulk/tail ESS spread across independent fallback seeds for s5.IdentityThreat_CBMC_H1_Model (t5_threat_bf01, s5_threat_bf01_text. ESS ~8,000-13,300) |
| `results/repro_anchor.json` | `/values/[st]5_threat_bf01*/diagnostics/bridge_cv/1` | iterative 0.0005 | 2 / 2 | bridge-sampling CV for alternative model s5.IdentityThreat_CBMC_H1_Model (t5_threat_bf01, s5_threat_bf01_text) under rstan fallback seeds |
| `results/repro_anchor.json` | `/values/t5_[bnp]*/value` | tolerance 0.02 | 16 / 16 | two-run 3\*sqrt(2)\*max(MCSE) (~0.0182) across s5.IdentityThreat_CBMC_H1_Model posterior summaries (t5_{belong,bias,negaff,perf}_{b,se,hdi_lo,hdi_hi}. max MCSE 0.00428) under rstan fallback seeds from >32-bit seed 3555599386 |
| `results/repro_anchor.json` | `/values/t5_[bnp]*/mcse` | tolerance 0.004 | 16 / 16 | Monte Carlo spread of posterior/quantile MCSE across s5.IdentityThreat_CBMC_H1_Model summaries (t5_{belong,bias,negaff,perf}_{b,se,hdi_lo,hdi_hi}) under rstan fallback seeds |
| `results/repro_anchor.json` | `/values/t5_[bnp]*/diagnostics/rhat` | iterative (default) | 16 / 16 | MCMC split-Rhat for s5.IdentityThreat_CBMC_H1_Model posterior summaries (t5_{belong,bias,negaff,perf}_{b,se,hdi_lo,hdi_hi}) under rstan fallback seeds |
| `results/repro_anchor.json` | `/values/t5_[bnp]*/diagnostics/ess_*` | iterative 2500 | 32 / 32 | MCMC bulk/tail ESS spread across independent fallback seeds for s5.IdentityThreat_CBMC_H1_Model (t5_{belong,bias,negaff,perf}_{b,se,hdi_lo,hdi_hi}. ESS ~15,000-20,600) |
| `results/repro_anchor.json` | `/values/t9_gdval_bf01/value` | tolerance 1e-42 | 1 / 1 | two-run 3\*sqrt(2)\*MCSE (~8.90e-43) for meta.GDValued_CBMC_H1_Model BF01 (t9_gdval_bf01. MCSE ~2.10e-43) under rstan fallback seeds from >32-bit seed 7225667447 |
| `results/repro_anchor.json` | `/values/t9_gdval_bf01/mcse` | tolerance 1e-43 | 1 / 1 | Monte Carlo spread of bridge-sampling MCSE estimator for meta.GDValued_CBMC_H1_Model BF01 (t9_gdval_bf01. MCSE ~2.10e-43) under rstan fallback seeds |
| `results/repro_anchor.json` | `/values/t9_gdval_bf01/diagnostics/alternative/rhat` | iterative (default) | 1 / 1 | MCMC split-Rhat for meta.GDValued_CBMC_H1_Model (t9_gdval_bf01) under rstan fallback seeds from >32-bit seed 7225667447 |
| `results/repro_anchor.json` | `/values/t9_gdval_bf01/diagnostics/alternative/ess_*` | iterative 1500 | 2 / 2 | MCMC bulk/tail ESS spread across independent fallback seeds for meta.GDValued_CBMC_H1_Model (t9_gdval_bf01. ESS ~3,000-5,100) |
| `results/repro_anchor.json` | `/values/t9_gdval_bf01/diagnostics/bridge_cv/1` | iterative 0.0005 | 1 / 1 | bridge-sampling CV for alternative model meta.GDValued_CBMC_H1_Model (t9_gdval_bf01) under rstan fallback seeds |
| `results/repro_anchor.json` | `/values/t9_gdval_[bsh]*/value` | tolerance 0.01 | 4 / 4 | two-run 3\*sqrt(2)\*max(MCSE) (~0.00815) across meta.GDValued_CBMC_H1_Model posterior summaries (t9_gdval_{b,se,hdi_lo,hdi_hi}. max MCSE 0.00192) under rstan fallback seeds from >32-bit seed 7225667447 |
| `results/repro_anchor.json` | `/values/t9_gdval_[bsh]*/mcse` | tolerance 0.001 | 4 / 4 | Monte Carlo spread of posterior MCSE across meta.GDValued_CBMC_H1_Model summaries (t9_gdval_{b,se,hdi_lo,hdi_hi}) under rstan fallback seeds |
| `results/repro_anchor.json` | `/values/t9_gdval_[bsh]*/diagnostics/rhat` | iterative (default) | 4 / 4 | MCMC split-Rhat for meta.GDValued_CBMC_H1_Model posterior summaries (t9_gdval_{b,se,hdi_lo,hdi_hi}) under rstan fallback seeds |
| `results/repro_anchor.json` | `/values/t9_gdval_[bsh]*/diagnostics/ess_*` | iterative 2500 | 8 / 8 | MCMC bulk/tail ESS spread across independent fallback seeds for meta.GDValued_CBMC_H1_Model (t9_gdval_{b,se,hdi_lo,hdi_hi}. ESS ~11,000-12,600) |
| `results/concordance.json` | `/values/t5_belong_se/anchor_vs_recode/label` | ignore | 1 / 1 | single anchor_vs_recode boundary crossing on t5_belong_se (1.60\*MCSE anchor shift under >32-bit seed 3555599386 moves \|anchor-recode\| across 3\*sqrt(mcse_a^2+mcse_r^2) threshold. no claim or check verdict affected) |
| `results/concordance.json` | `/values/t5_belong_se/anchor_vs_recode/reason` | ignore | 1 / 1 | single anchor_vs_recode boundary crossing reason string on t5_belong_se under >32-bit seed 3555599386 |
| `results/concordance.json` | `/summary/anchor_vs_recode/Exact` | ignore | 1 / 1 | anchor_vs_recode Exact tally shifts by 1 (128 vs 129) solely from the single t5_belong_se boundary crossing under >32-bit seed 3555599386 |
| `results/concordance.json` | `/summary/anchor_vs_recode/Material discrepancy` | ignore | 1 / 1 | anchor_vs_recode Material discrepancy tally shifts by 1 (107 vs 106) solely from the single t5_belong_se boundary crossing under >32-bit seed 3555599386 |
| `results/concordance.json` | `/values/[st][34]_incl_bf01*/reproduced/value` | tolerance 0.012 | 2 / 2 | propagated two-run 3\*sqrt(2)\*MCSE (~0.0114) for s4.WI_H1_Model BF01 (t3_incl_bf01, s4_incl_bf01_text. MCSE ~0.00269) |
| `results/concordance.json` | `/values/[st][34]_incl_bf01*/anchor_vs_recode/difference` | tolerance 0.012 | 2 / 2 | propagated two-run 3\*sqrt(2)\*MCSE (~0.0114) on anchor_vs_recode difference for s4.WI_H1_Model BF01 (t3_incl_bf01, s4_incl_bf01_text) |
| `results/concordance.json` | `/values/[st][34]_incl_bf01*/reproduced/mcse` | tolerance 0.001 | 2 / 2 | propagated bridge-sampling MCSE spread for s4.WI_H1_Model BF01 (t3_incl_bf01, s4_incl_bf01_text) |
| `results/concordance.json` | `/values/[st][34]_incl_bf01*/anchor_vs_recode/tolerance` | tolerance 0.001 | 2 / 2 | propagated 3\*Delta(MCSE) spread on anchor_vs_recode tolerance for s4.WI_H1_Model BF01 (t3_incl_bf01, s4_incl_bf01_text) |
| `results/concordance.json` | `/values/[st][34]_incl_bf01*/reproduced/diagnostics/alternative/rhat` | iterative (default) | 2 / 2 | propagated MCMC split-Rhat for s4.WI_H1_Model (t3_incl_bf01, s4_incl_bf01_text) |
| `results/concordance.json` | `/values/[st][34]_incl_bf01*/reproduced/diagnostics/alternative/ess_*` | iterative 1500 | 4 / 4 | propagated MCMC bulk/tail ESS spread for s4.WI_H1_Model (t3_incl_bf01, s4_incl_bf01_text) |
| `results/concordance.json` | `/values/[st][34]_incl_bf01*/reproduced/diagnostics/bridge_cv/1` | iterative 0.0005 | 2 / 2 | propagated bridge-sampling CV for alternative model s4.WI_H1_Model (t3_incl_bf01, s4_incl_bf01_text) |
| `results/concordance.json` | `/values/t3_incl_*/reproduced/value` | tolerance 0.02 | 4 / 4 | propagated two-run 3\*sqrt(2)\*max(MCSE) (~0.0190) across s4.WI_H1_Model posterior summaries (t3_incl_{b,se,hdi_lo,hdi_hi}) |
| `results/concordance.json` | `/values/t3_incl_b/difference` | tolerance 0.02 | 1 / 1 | propagated two-run 3\*sqrt(2)\*max(MCSE) (~0.0190) on top-level paper_vs_anchor difference for s4.WI_H1_Model (t3_incl_b) |
| `results/concordance.json` | `/values/t3_incl_se/difference` | tolerance 0.02 | 1 / 1 | propagated two-run 3\*sqrt(2)\*max(MCSE) (~0.0190) on top-level paper_vs_anchor difference for s4.WI_H1_Model (t3_incl_se) |
| `results/concordance.json` | `/values/t3_incl_hdi_??/difference` | tolerance 0.02 | 2 / 2 | propagated two-run 3\*sqrt(2)\*max(MCSE) (~0.0190) on top-level paper_vs_anchor difference for s4.WI_H1_Model (t3_incl_hdi_lo, t3_incl_hdi_hi) |
| `results/concordance.json` | `/values/t3_incl_*/paper_vs_anchor/difference` | tolerance 0.02 | 4 / 4 | propagated two-run 3\*sqrt(2)\*max(MCSE) (~0.0190) on paper_vs_anchor difference across s4.WI_H1_Model summaries (t3_incl_{b,se,hdi_lo,hdi_hi}) |
| `results/concordance.json` | `/values/t3_incl_*/anchor_vs_recode/difference` | tolerance 0.02 | 4 / 4 | propagated two-run 3\*sqrt(2)\*max(MCSE) (~0.0190) on anchor_vs_recode difference across s4.WI_H1_Model summaries (t3_incl_{b,se,hdi_lo,hdi_hi}) |
| `results/concordance.json` | `/values/t3_incl_*/reproduced/mcse` | tolerance 0.002 | 4 / 4 | propagated posterior MCSE spread across s4.WI_H1_Model summaries (t3_incl_{b,se,hdi_lo,hdi_hi}) |
| `results/concordance.json` | `/values/t3_incl_b/tolerance` | tolerance 0.002 | 1 / 1 | propagated 3\*Delta(MCSE) spread on top-level paper_vs_anchor tolerance for s4.WI_H1_Model (t3_incl_b) |
| `results/concordance.json` | `/values/t3_incl_se/tolerance` | tolerance 0.002 | 1 / 1 | propagated 3\*Delta(MCSE) spread on top-level paper_vs_anchor tolerance for s4.WI_H1_Model (t3_incl_se) |
| `results/concordance.json` | `/values/t3_incl_hdi_??/tolerance` | tolerance 0.002 | 2 / 2 | propagated 3\*Delta(MCSE) spread on top-level paper_vs_anchor tolerance for s4.WI_H1_Model (t3_incl_hdi_lo, t3_incl_hdi_hi) |
| `results/concordance.json` | `/values/t3_incl_*/paper_vs_anchor/tolerance` | tolerance 0.002 | 4 / 4 | propagated 3\*Delta(MCSE) spread on paper_vs_anchor tolerance across s4.WI_H1_Model summaries (t3_incl_{b,se,hdi_lo,hdi_hi}) |
| `results/concordance.json` | `/values/t3_incl_*/anchor_vs_recode/tolerance` | tolerance 0.002 | 4 / 4 | propagated 3\*Delta(MCSE) spread on anchor_vs_recode tolerance across s4.WI_H1_Model summaries (t3_incl_{b,se,hdi_lo,hdi_hi}) |
| `results/concordance.json` | `/values/t3_incl_*/reproduced/diagnostics/rhat` | iterative (default) | 4 / 4 | propagated MCMC split-Rhat for s4.WI_H1_Model posterior summaries (t3_incl_{b,se,hdi_lo,hdi_hi}) |
| `results/concordance.json` | `/values/t3_incl_*/reproduced/diagnostics/ess_*` | iterative 2500 | 8 / 8 | propagated MCMC bulk/tail ESS spread for s4.WI_H1_Model posterior summaries (t3_incl_{b,se,hdi_lo,hdi_hi}) |
| `results/concordance.json` | `/values/[st]5_threat_bf01*/reproduced/value` | tolerance 20 | 2 / 2 | propagated two-run 3\*sqrt(2)\*MCSE (~19.66) for s5.IdentityThreat_CBMC_H1_Model BF01 (t5_threat_bf01, s5_threat_bf01_text. MCSE ~4.63) |
| `results/concordance.json` | `/values/[st]5_threat_bf01*/anchor_vs_recode/difference` | tolerance 20 | 2 / 2 | propagated two-run 3\*sqrt(2)\*MCSE (~19.66) on anchor_vs_recode difference for s5.IdentityThreat_CBMC_H1_Model BF01 (t5_threat_bf01, s5_threat_bf01_text) |
| `results/concordance.json` | `/values/[st]5_threat_bf01*/reproduced/mcse` | tolerance 0.5 | 2 / 2 | propagated bridge-sampling MCSE spread for s5.IdentityThreat_CBMC_H1_Model BF01 (t5_threat_bf01, s5_threat_bf01_text) |
| `results/concordance.json` | `/values/[st]5_threat_bf01*/anchor_vs_recode/tolerance` | tolerance 0.5 | 2 / 2 | propagated 3\*Delta(MCSE) spread on anchor_vs_recode tolerance for s5.IdentityThreat_CBMC_H1_Model BF01 (t5_threat_bf01, s5_threat_bf01_text) |
| `results/concordance.json` | `/values/[st]5_threat_bf01*/reproduced/diagnostics/alternative/rhat` | iterative (default) | 2 / 2 | propagated MCMC split-Rhat for s5.IdentityThreat_CBMC_H1_Model (t5_threat_bf01, s5_threat_bf01_text) |
| `results/concordance.json` | `/values/[st]5_threat_bf01*/reproduced/diagnostics/alternative/ess_*` | iterative 1500 | 4 / 4 | propagated MCMC bulk/tail ESS spread for s5.IdentityThreat_CBMC_H1_Model (t5_threat_bf01, s5_threat_bf01_text) |
| `results/concordance.json` | `/values/[st]5_threat_bf01*/reproduced/diagnostics/bridge_cv/1` | iterative 0.0005 | 2 / 2 | propagated bridge-sampling CV for alternative model s5.IdentityThreat_CBMC_H1_Model (t5_threat_bf01, s5_threat_bf01_text) |
| `results/concordance.json` | `/values/t5_[bnp]*/reproduced/value` | tolerance 0.02 | 16 / 16 | propagated two-run 3\*sqrt(2)\*max(MCSE) (~0.0182) across s5.IdentityThreat_CBMC_H1_Model posterior summaries (t5_{belong,bias,negaff,perf}_{b,se,hdi_lo,hdi_hi}) |
| `results/concordance.json` | `/values/t5_[bp]???_b/difference` | tolerance 0.02 | 2 / 2 | propagated two-run 3\*sqrt(2)\*max(MCSE) (~0.0182) on top-level paper_vs_anchor difference for s5.IdentityThreat_CBMC_H1_Model (t5_bias_b, t5_perf_b) |
| `results/concordance.json` | `/values/t5_[bp]???_se/difference` | tolerance 0.02 | 2 / 2 | propagated two-run 3\*sqrt(2)\*max(MCSE) (~0.0182) on top-level paper_vs_anchor difference for s5.IdentityThreat_CBMC_H1_Model (t5_bias_se, t5_perf_se) |
| `results/concordance.json` | `/values/t5_[bp]???_hdi_??/difference` | tolerance 0.02 | 4 / 4 | propagated two-run 3\*sqrt(2)\*max(MCSE) (~0.0182) on top-level paper_vs_anchor difference for s5.IdentityThreat_CBMC_H1_Model (t5_{bias,perf}_hdi_{lo,hi}) |
| `results/concordance.json` | `/values/t5_[bn]?????_b/difference` | tolerance 0.02 | 2 / 2 | propagated two-run 3\*sqrt(2)\*max(MCSE) (~0.0182) on top-level paper_vs_anchor difference for s5.IdentityThreat_CBMC_H1_Model (t5_belong_b, t5_negaff_b) |
| `results/concordance.json` | `/values/t5_[bn]?????_se/difference` | tolerance 0.02 | 2 / 2 | propagated two-run 3\*sqrt(2)\*max(MCSE) (~0.0182) on top-level paper_vs_anchor difference for s5.IdentityThreat_CBMC_H1_Model (t5_belong_se, t5_negaff_se) |
| `results/concordance.json` | `/values/t5_[bn]?????_hdi_??/difference` | tolerance 0.02 | 4 / 4 | propagated two-run 3\*sqrt(2)\*max(MCSE) (~0.0182) on top-level paper_vs_anchor difference for s5.IdentityThreat_CBMC_H1_Model (t5_{belong,negaff}_hdi_{lo,hi}) |
| `results/concordance.json` | `/values/t5_[bnp]*/paper_vs_anchor/difference` | tolerance 0.02 | 16 / 16 | propagated two-run 3\*sqrt(2)\*max(MCSE) (~0.0182) on paper_vs_anchor difference across s5.IdentityThreat_CBMC_H1_Model summaries (t5_{belong,bias,negaff,perf}_{b,se,hdi_lo,hdi_hi}) |
| `results/concordance.json` | `/values/t5_[bnp]*/anchor_vs_recode/difference` | tolerance 0.02 | 16 / 16 | propagated two-run 3\*sqrt(2)\*max(MCSE) (~0.0182) on anchor_vs_recode difference across s5.IdentityThreat_CBMC_H1_Model summaries (t5_{belong,bias,negaff,perf}_{b,se,hdi_lo,hdi_hi}) |
| `results/concordance.json` | `/values/t5_[bnp]*/reproduced/mcse` | tolerance 0.004 | 16 / 16 | propagated posterior/quantile MCSE spread across s5.IdentityThreat_CBMC_H1_Model summaries (t5_{belong,bias,negaff,perf}_{b,se,hdi_lo,hdi_hi}) |
| `results/concordance.json` | `/values/t5_[bp]???_b/tolerance` | tolerance 0.008 | 2 / 2 | propagated 3\*Delta(MCSE) spread on top-level paper_vs_anchor tolerance for s5.IdentityThreat_CBMC_H1_Model (t5_bias_b, t5_perf_b) |
| `results/concordance.json` | `/values/t5_[bp]???_se/tolerance` | tolerance 0.008 | 2 / 2 | propagated 3\*Delta(MCSE) spread on top-level paper_vs_anchor tolerance for s5.IdentityThreat_CBMC_H1_Model (t5_bias_se, t5_perf_se) |
| `results/concordance.json` | `/values/t5_[bp]???_hdi_??/tolerance` | tolerance 0.008 | 4 / 4 | propagated 3\*Delta(MCSE) spread on top-level paper_vs_anchor tolerance for s5.IdentityThreat_CBMC_H1_Model (t5_{bias,perf}_hdi_{lo,hi}) |
| `results/concordance.json` | `/values/t5_[bn]?????_b/tolerance` | tolerance 0.008 | 2 / 2 | propagated 3\*Delta(MCSE) spread on top-level paper_vs_anchor tolerance for s5.IdentityThreat_CBMC_H1_Model (t5_belong_b, t5_negaff_b) |
| `results/concordance.json` | `/values/t5_[bn]?????_se/tolerance` | tolerance 0.008 | 2 / 2 | propagated 3\*Delta(MCSE) spread on top-level paper_vs_anchor tolerance for s5.IdentityThreat_CBMC_H1_Model (t5_belong_se, t5_negaff_se) |
| `results/concordance.json` | `/values/t5_[bn]?????_hdi_??/tolerance` | tolerance 0.008 | 4 / 4 | propagated 3\*Delta(MCSE) spread on top-level paper_vs_anchor tolerance for s5.IdentityThreat_CBMC_H1_Model (t5_{belong,negaff}_hdi_{lo,hi}) |
| `results/concordance.json` | `/values/t5_[bnp]*/paper_vs_anchor/tolerance` | tolerance 0.008 | 16 / 16 | propagated 3\*Delta(MCSE) spread on paper_vs_anchor tolerance across s5.IdentityThreat_CBMC_H1_Model summaries (t5_{belong,bias,negaff,perf}_{b,se,hdi_lo,hdi_hi}) |
| `results/concordance.json` | `/values/t5_[bnp]*/anchor_vs_recode/tolerance` | tolerance 0.008 | 16 / 16 | propagated 3\*Delta(MCSE) spread on anchor_vs_recode tolerance across s5.IdentityThreat_CBMC_H1_Model summaries (t5_{belong,bias,negaff,perf}_{b,se,hdi_lo,hdi_hi}) |
| `results/concordance.json` | `/values/t5_[bnp]*/reproduced/diagnostics/rhat` | iterative (default) | 16 / 16 | propagated MCMC split-Rhat for s5.IdentityThreat_CBMC_H1_Model posterior summaries (t5_{belong,bias,negaff,perf}_{b,se,hdi_lo,hdi_hi}) |
| `results/concordance.json` | `/values/t5_[bnp]*/reproduced/diagnostics/ess_*` | iterative 2500 | 32 / 32 | propagated MCMC bulk/tail ESS spread for s5.IdentityThreat_CBMC_H1_Model posterior summaries (t5_{belong,bias,negaff,perf}_{b,se,hdi_lo,hdi_hi}) |
| `results/concordance.json` | `/values/t9_gdval_bf01/reproduced/value` | tolerance 1e-42 | 1 / 1 | propagated two-run 3\*sqrt(2)\*MCSE (~8.90e-43) for meta.GDValued_CBMC_H1_Model BF01 (t9_gdval_bf01. MCSE ~2.10e-43) |
| `results/concordance.json` | `/values/t9_gdval_bf01/reproduced/mcse` | tolerance 1e-43 | 1 / 1 | propagated bridge-sampling MCSE spread for meta.GDValued_CBMC_H1_Model BF01 (t9_gdval_bf01. MCSE ~2.10e-43) |
| `results/concordance.json` | `/values/t9_gdval_bf01/reproduced/diagnostics/alternative/rhat` | iterative (default) | 1 / 1 | propagated MCMC split-Rhat for meta.GDValued_CBMC_H1_Model (t9_gdval_bf01) |
| `results/concordance.json` | `/values/t9_gdval_bf01/reproduced/diagnostics/alternative/ess_*` | iterative 1500 | 2 / 2 | propagated MCMC bulk/tail ESS spread for meta.GDValued_CBMC_H1_Model (t9_gdval_bf01) |
| `results/concordance.json` | `/values/t9_gdval_bf01/reproduced/diagnostics/bridge_cv/1` | iterative 0.0005 | 1 / 1 | propagated bridge-sampling CV for alternative model meta.GDValued_CBMC_H1_Model (t9_gdval_bf01) |
| `results/concordance.json` | `/values/t9_gdval_[bsh]*/reproduced/value` | tolerance 0.01 | 4 / 4 | propagated two-run 3\*sqrt(2)\*max(MCSE) (~0.00815) across meta.GDValued_CBMC_H1_Model posterior summaries (t9_gdval_{b,se,hdi_lo,hdi_hi}) |
| `results/concordance.json` | `/values/t9_gdval_b/difference` | tolerance 0.01 | 1 / 1 | propagated two-run 3\*sqrt(2)\*max(MCSE) (~0.00815) on top-level paper_vs_anchor difference for meta.GDValued_CBMC_H1_Model (t9_gdval_b) |
| `results/concordance.json` | `/values/t9_gdval_se/difference` | tolerance 0.01 | 1 / 1 | propagated two-run 3\*sqrt(2)\*max(MCSE) (~0.00815) on top-level paper_vs_anchor difference for meta.GDValued_CBMC_H1_Model (t9_gdval_se) |
| `results/concordance.json` | `/values/t9_gdval_hdi_??/difference` | tolerance 0.01 | 2 / 2 | propagated two-run 3\*sqrt(2)\*max(MCSE) (~0.00815) on top-level paper_vs_anchor difference for meta.GDValued_CBMC_H1_Model (t9_gdval_hdi_lo, t9_gdval_hdi_hi) |
| `results/concordance.json` | `/values/t9_gdval_[bsh]*/paper_vs_anchor/difference` | tolerance 0.01 | 4 / 4 | propagated two-run 3\*sqrt(2)\*max(MCSE) (~0.00815) on paper_vs_anchor difference across meta.GDValued_CBMC_H1_Model summaries (t9_gdval_{b,se,hdi_lo,hdi_hi}) |
| `results/concordance.json` | `/values/t9_gdval_[bsh]*/reproduced/mcse` | tolerance 0.001 | 4 / 4 | propagated posterior MCSE spread across meta.GDValued_CBMC_H1_Model summaries (t9_gdval_{b,se,hdi_lo,hdi_hi}) |
| `results/concordance.json` | `/values/t9_gdval_b/tolerance` | tolerance 0.002 | 1 / 1 | propagated 3\*Delta(MCSE) spread on top-level paper_vs_anchor tolerance for meta.GDValued_CBMC_H1_Model (t9_gdval_b) |
| `results/concordance.json` | `/values/t9_gdval_se/tolerance` | tolerance 0.002 | 1 / 1 | propagated 3\*Delta(MCSE) spread on top-level paper_vs_anchor tolerance for meta.GDValued_CBMC_H1_Model (t9_gdval_se) |
| `results/concordance.json` | `/values/t9_gdval_hdi_??/tolerance` | tolerance 0.002 | 2 / 2 | propagated 3\*Delta(MCSE) spread on top-level paper_vs_anchor tolerance for meta.GDValued_CBMC_H1_Model (t9_gdval_hdi_lo, t9_gdval_hdi_hi) |
| `results/concordance.json` | `/values/t9_gdval_[bsh]*/paper_vs_anchor/tolerance` | tolerance 0.002 | 4 / 4 | propagated 3\*Delta(MCSE) spread on paper_vs_anchor tolerance across meta.GDValued_CBMC_H1_Model summaries (t9_gdval_{b,se,hdi_lo,hdi_hi}) |
| `results/concordance.json` | `/values/t9_gdval_[bsh]*/reproduced/diagnostics/rhat` | iterative (default) | 4 / 4 | propagated MCMC split-Rhat for meta.GDValued_CBMC_H1_Model posterior summaries (t9_gdval_{b,se,hdi_lo,hdi_hi}) |
| `results/concordance.json` | `/values/t9_gdval_[bsh]*/reproduced/diagnostics/ess_*` | iterative 2500 | 8 / 8 | propagated MCMC bulk/tail ESS spread for meta.GDValued_CBMC_H1_Model posterior summaries (t9_gdval_{b,se,hdi_lo,hdi_hi}) |
| `results/tier2/T2-02.json` | `/targets/[st][34]_incl_bf01*/paper_vs_anchor/estimate` | tolerance 0.012 | 2 / 2 | propagated two-run 3\*sqrt(2)\*MCSE (~0.0114) for s4.WI_H1_Model BF01 (t3_incl_bf01, s4_incl_bf01_text. MCSE ~0.00269) |
| `results/tier2/T2-02.json` | `/targets/[st][34]_incl_bf01*/paper_vs_anchor/difference` | tolerance 0.012 | 2 / 2 | propagated two-run 3\*sqrt(2)\*MCSE (~0.0114) on paper_vs_anchor difference for s4.WI_H1_Model BF01 (t3_incl_bf01, s4_incl_bf01_text) |
| `results/tier2/T2-02.json` | `/targets/[st][34]_incl_bf01*/paper_vs_anchor/mcse` | tolerance 0.001 | 2 / 2 | propagated bridge-sampling MCSE spread for s4.WI_H1_Model BF01 (t3_incl_bf01, s4_incl_bf01_text) |
| `results/tier2/T2-02.json` | `/targets/[st][34]_incl_bf01*/paper_vs_anchor/tolerance` | tolerance 0.001 | 2 / 2 | propagated 3\*Delta(MCSE) spread on paper_vs_anchor tolerance for s4.WI_H1_Model BF01 (t3_incl_bf01, s4_incl_bf01_text) |
| `results/tier2/T2-02.json` | `/targets/[st]5_threat_bf01*/paper_vs_anchor/estimate` | tolerance 20 | 2 / 2 | propagated two-run 3\*sqrt(2)\*MCSE (~19.66) for s5.IdentityThreat_CBMC_H1_Model BF01 (t5_threat_bf01, s5_threat_bf01_text. MCSE ~4.63) |
| `results/tier2/T2-02.json` | `/targets/[st]5_threat_bf01*/paper_vs_anchor/difference` | tolerance 20 | 2 / 2 | propagated two-run 3\*sqrt(2)\*MCSE (~19.66) on paper_vs_anchor difference for s5.IdentityThreat_CBMC_H1_Model BF01 (t5_threat_bf01, s5_threat_bf01_text) |
| `results/tier2/T2-02.json` | `/targets/[st]5_threat_bf01*/paper_vs_anchor/mcse` | tolerance 0.5 | 2 / 2 | propagated bridge-sampling MCSE spread for s5.IdentityThreat_CBMC_H1_Model BF01 (t5_threat_bf01, s5_threat_bf01_text) |
| `results/tier2/T2-02.json` | `/targets/[st]5_threat_bf01*/paper_vs_anchor/tolerance` | tolerance 0.5 | 2 / 2 | propagated 3\*Delta(MCSE) spread on paper_vs_anchor tolerance for s5.IdentityThreat_CBMC_H1_Model BF01 (t5_threat_bf01, s5_threat_bf01_text) |
| `results/tier2/T2-02.json` | `/targets/t9_gdval_bf01/paper_vs_anchor/estimate` | tolerance 1e-42 | 1 / 1 | propagated two-run 3\*sqrt(2)\*MCSE (~8.90e-43) for meta.GDValued_CBMC_H1_Model BF01 (t9_gdval_bf01. MCSE ~2.10e-43) |
| `results/tier2/T2-02.json` | `/targets/t9_gdval_bf01/paper_vs_anchor/mcse` | tolerance 1e-43 | 1 / 1 | propagated bridge-sampling MCSE spread for meta.GDValued_CBMC_H1_Model BF01 (t9_gdval_bf01. MCSE ~2.10e-43) |
| `manuscript/rendered/*` | `*` | ignore | 6 / 6 | rendered documents still enforce identical numeric token counts under cold_replay.py while allowing propagated overflowing-seed anchor digits, the 233/36 vs. 232/37 printed-vs-MCSE Exact split, and the 128/107 vs. 129/106 anchor_vs_recode count |

COLD AUDIT: PASS
