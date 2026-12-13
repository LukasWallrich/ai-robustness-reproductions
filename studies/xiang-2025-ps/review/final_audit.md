# Xiang et al. (2025) cold audit

Audited commit `3b1755798e4774f267a331247206d2b3f5d0baf0` (`xiang-2025-ps-release`) on 13 December 2026 from a fresh worktree. The analysis library failed the study-local resolution requirement for five locked packages. Each resolved to the pinned version in the R installation’s recommended library, including in a child process.

## Host and tools

`openclaw`, Ubuntu 24.04.4 LTS, Linux 7.0.0-43-generic x86_64, glibc 2.39, four logical CPUs, and approximately 15 GiB RAM. Analysis used R 4.5.3 at `/opt/R/4.5.3/bin/Rscript` and reports used R 4.6.1 at `/usr/bin/Rscript`. The pipeline ran CPython 3.13.15 with uv 0.12.17 and PyYAML 6.0.3. GCC, G++, and GFortran were 13.3.0. OpenBLAS was 0.3.26. Make was 4.3, Git 2.43.0, and OpenSSL 3.0.13. Quarto 1.10.18 provided Typst 0.15.1 (`9dfd3a08`), whose font listing included Libertinus Serif. Poppler was 24.02.0.

## 1. Integrity

- `make -n all` exited 0 in 0.003 s. It expanded the verification, both runtime restores, analyses, concordance, verdicts, figures, rendering, and prose audit.
- `make verify` exited 0 in 0.429 s. It printed `Lock verify complete for xiang-2025-ps` and `Manifest and replay coverage verified`. The lock tag `xiang-2025-ps-tier1-lock` resolves to `36212ca23869f6a50e6e19a126f32292847711d3`, and the deposited manifest contains 137 entries. uv created a worktree-local virtual environment and reported that it copied from its package cache after hardlinking failed.
- With `uv run --project ../.. --locked python -`, `yaml.safe_load` parsed `codecheck.yml` and `Path.is_file()` confirmed all 10 distinct `manifest[].file` paths (0.052 s).
- The same Python invocation checked the README against `env/renv.lock`, `env/render/renv.lock`, `../../.python-version`, and `../../uv.lock` (0.051 s). The analysis lock pins R 4.5.3, 170 packages, renv 1.1.4, the Posit snapshot dated 2025-06-05, brms 2.22.0, rstan 2.32.7, StanHeaders 2.32.10, and RcppEigen 0.3.4.0.2. The reporting lock pins R 4.6.1 and 26 packages, including renv 1.3.1. The repository’s interpreter pin is 3.13, compatible with the Python `>=3.11` range in `uv.lock`.
- Both R library directories and both raw input directories were absent at the start. The two `uv run --project ../.. --locked python -` blocks under **Inputs and generated outputs** in the README ran verbatim. The retrieval block exited 0 in 39.403 s. The SHA-256 block exited 0 in 0.046 s and printed `Verified all 26 files in intake/inventory.json and original/`.

## 2. Restore and runtime isolation

`make restore` exited 0 in 5 min 33.852 s. It built the report packages from source and installed the analysis packages from the Posit snapshot, printing `Report library ready:` followed by the study’s `env/render/library` path.

The isolation check read all package names and versions from the lockfiles. For each package, it checked the canonical directory from `find.package()` and the version from `packageDescription()`. Each runtime launched its own child `Rscript --vanilla` with the same environment and repeated the resolution check.

The report command ran with `R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/render/library" Rscript --vanilla`. The parent and child both reported R 4.6.1 and resolved all 26 locked packages at the pinned versions from `env/render/library`. Their only other search path was R’s bundled `/usr/lib/R/library`. The probe took 0.404 s.

The analysis check used these commands from the study directory. `check-r.R` asserted the exact directory of every locked package. `diagnose-r.R` printed the package paths in both the parent and child, and checked the pinned versions.

```sh
audit_tmp=/tmp/xiang-2025-ps-audit.nM0zfuLl
jq -r '.Packages|to_entries[]|[.key,.value.Version]|@tsv' env/renv.lock > "$audit_tmp/analysis-pins.tsv"
time R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library" /opt/R/4.5.3/bin/Rscript --vanilla "$audit_tmp/check-r.R" 4.5.3 "$audit_tmp/analysis-pins.tsv"
time R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library" /opt/R/4.5.3/bin/Rscript --vanilla "$audit_tmp/diagnose-r.R" "$audit_tmp/analysis-pins.tsv" | tee "$audit_tmp/diagnose-r.log"
```

The strict path assertion exited 1 in 0.177 s.

```text
Error: identical(path, file.path(expected, package)) is not TRUE
Execution halted
```

The 0.598 s diagnostic identified these five exceptions in both processes. R reported `Priority: recommended` for each, and the other 165 locked packages resolved from the study library.

```text
R version 4.5.3 (2026-03-11)
Library paths: /home/lukas/.t3/worktrees/ai-repro-trial/t3-3cb5cbc2-fdcce415c0f2d1c2/studies/xiang-2025-ps/env/renv/library, /opt/R/4.5.3/lib/R/library
MASS 7.3-65 recommended /opt/R/4.5.3/lib/R/library/MASS
codetools 0.2-20 recommended /opt/R/4.5.3/lib/R/library/codetools
nlme 3.1-168 recommended /opt/R/4.5.3/lib/R/library/nlme
nnet 7.3-20 recommended /opt/R/4.5.3/lib/R/library/nnet
rpart 4.1.24 recommended /opt/R/4.5.3/lib/R/library/rpart
165 of 170 locked packages resolve to the study library
Child Rscript:
R version 4.5.3 (2026-03-11)
Library paths: /home/lukas/.t3/worktrees/ai-repro-trial/t3-3cb5cbc2-fdcce415c0f2d1c2/studies/xiang-2025-ps/env/renv/library, /opt/R/4.5.3/lib/R/library
MASS 7.3-65 recommended /opt/R/4.5.3/lib/R/library/MASS
codetools 0.2-20 recommended /opt/R/4.5.3/lib/R/library/codetools
nlme 3.1-168 recommended /opt/R/4.5.3/lib/R/library/nlme
nnet 7.3-20 recommended /opt/R/4.5.3/lib/R/library/nnet
rpart 4.1.24 recommended /opt/R/4.5.3/lib/R/library/rpart
165 of 170 locked packages resolve to the study library
```

The README’s documented prefix disables R site libraries. It still includes the pinned R distribution’s default library, from which the restore leaves these five locked packages to resolve. The failure concerns package location. The diagnostic verified all 170 analysis versions against `env/renv.lock`.

## 3. Documents from deposited results

`make check` exited 0 in 30.662 s. It reported the following results.

```text
Verified 6 output(s) and 418 manuscript numeric tokens
0 hard failures; 2 soft findings
Computed verdicts for xiang-2025-ps
```

The advisory prose findings were A5 for the word “Robust” in `manuscript/supplement.qmd` and A10 for a paragraph with 15 empirical numbers in 86 words in the manuscript HTML. The verdict check evaluated the executable rules against the deposited results.

```sh
audit_tmp=/tmp/xiang-2025-ps-audit.nM0zfuLl
mkdir "$audit_tmp/pdf"
time for name in manuscript supplement manuscript_with_supplement; do
  pdfinfo "manuscript/rendered/$name.pdf" > "$audit_tmp/pdf/$name.info"
  pdftoppm -r 120 -png "manuscript/rendered/$name.pdf" "$audit_tmp/pdf/$name-p" || exit
done
```

Rasterisation took 20.978 s and produced 84 pages across the 8-page manuscript, 34-page supplement, and 42-page combined PDF. I inspected every page, including the portrait-to-landscape transitions, continued tables, and both manuscript figures. The pages showed no visible clipping, overlaps, or blank pages. The manuscript still displays the human sign-off placeholders. All 42 combined pages matched their corresponding component pages pixel for pixel, in order. That pixel check and the preparation of the contact sheets took 3.889 s.

Poppler’s `pdfinfo` printed `Syntax Error: Suspects object is wrong type (boolean)` for the standalone manuscript and supplement, both before and after rendering. Both commands reported page counts and `pdftoppm` rasterised all pages. The standalone PDFs are tagged. The combined PDF is untagged.

`git checkout -- . && make verify` restored the deposited outputs. The verification exited 0 in 0.279 s and again printed `Lock verify complete for xiang-2025-ps` and `Manifest and replay coverage verified`. `git status --short` was empty.

## 4. Recompute

The analysis isolation failure stopped the audit before snapshot, recomputation, and comparison. The requested reference and save paths were absent. There is no regenerated digest or result evidence for the replay gates or label matching.

The fixed judgement is `T1-07-SC1` (`two_lines` and the leg both labelled `holds`). It is a separate check, and no claim-level label depends on it. The final choice positions for B1–B10 and the seven claim takeaways also come from `review/judgements.json`. The other check and claim labels are computed by the verdict engine.

No replay comparison exceptions were exercised. The release’s only explicit replay exception ignores `results/render_receipt.json` because it contains timestamps and digests of files with build metadata. The comparator instead checks whitespace-tokenised reader-visible text for HTML, DOCX, and PDF and raster data for PNGs. Its default finite floating-point tolerance is `max(1e-10, 1e-8 × max(abs(deposited), abs(regenerated)))`.

<details>
<summary>Runtime probe source</summary>

`check-r.R`

```r
args <- commandArgs(trailingOnly = TRUE)
expected <- normalizePath(Sys.getenv("R_LIBS_USER"))
stopifnot(identical(as.character(getRversion()), args[[1]]))
stopifnot(identical(.libPaths(), c(expected, normalizePath(.Library))))
pins <- read.delim(args[[2]], header = FALSE, col.names = c("package", "version"),
                   colClasses = "character")
for (i in seq_len(nrow(pins))) {
  package <- pins$package[[i]]
  path <- normalizePath(find.package(package))
  stopifnot(identical(path, file.path(expected, package)))
  stopifnot(identical(packageDescription(package, lib.loc = expected)$Version, pins$version[[i]]))
}
cat(R.version.string, "\n", sep = "")
cat("Library paths: ", paste(.libPaths(), collapse = ", "), "\n", sep = "")
cat(nrow(pins), " locked packages resolve to the study library at their pinned versions\n", sep = "")
if (length(args) == 2L) {
  script <- normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)))
  child <- system2(file.path(R.home("bin"), "Rscript"),
                   c("--vanilla", shQuote(script), shQuote(args), "child"),
                   stdout = TRUE, stderr = TRUE)
  cat("Child Rscript:\n", paste(child, collapse = "\n"), "\n", sep = "")
  stopifnot(is.null(attr(child, "status")))
}
```

`diagnose-r.R`

```r
args <- commandArgs(trailingOnly = TRUE)
expected <- normalizePath(Sys.getenv("R_LIBS_USER"))
stopifnot(identical(.libPaths(), c(expected, normalizePath(.Library))))
pins <- read.delim(args[[1]], header = FALSE, col.names = c("package", "version"),
                   colClasses = "character")
cat(R.version.string, "\n", sep = "")
cat("Library paths: ", paste(.libPaths(), collapse = ", "), "\n", sep = "")
local_count <- 0L
for (i in seq_len(nrow(pins))) {
  package <- pins$package[[i]]
  path <- normalizePath(find.package(package))
  desc <- packageDescription(package)
  stopifnot(identical(desc$Version, pins$version[[i]]))
  if (identical(path, file.path(expected, package))) {
    local_count <- local_count + 1L
  } else {
    cat(package, desc$Version, desc$Priority, path, "\n")
  }
}
cat(local_count, "of", nrow(pins), "locked packages resolve to the study library\n")
if (length(args) == 1L) {
  script <- normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)))
  cat("Child Rscript:\n")
  stopifnot(system2(file.path(R.home("bin"), "Rscript"),
                   c("--vanilla", shQuote(script), shQuote(args), "child")) == 0L)
}
```

</details>

COLD AUDIT: FAIL
