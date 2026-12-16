# Analysis environment

The pipeline uses a Methods-based R recode (`original_lang: none`, `original_code: false`, `translated: false`). Miranda et al. used R newer than 3.4.2. This lock pins R 4.6.1, Bioconductor 3.23, and the 2026-12-15 CRAN snapshot on Posit Package Manager for Ubuntu Noble. It uses the pinned xCell Git commit with the current GSVA parameter-object API. BH 1.87.0-1 matches the Boost interprocess header patch shipped by BiocParallel 1.46.0.

The lock includes the Methods packages TCGAbiolinks, GSVA, xCell, biomaRt, survival, lme4, ReactomePA, limma, genefilter, and vegan. GEOquery, readxl, openxlsx, and data.table cover source access and rectangular data. BiocParallel, matrixStats, sandwich, clubSandwich, boot, and metafor support the analysis runtime and possible robustness work. Circos is an independent plotting program mentioned in the appendix. The current lock covers the R analysis runtime. No analysis or plotting backend outside R is needed for the intake checks.

Tier 1 check T1-06 uses org.Hs.eg.db 3.23.1 from Bioconductor 3.23 for offline mapping from Entrez IDs to official human gene symbols. This uses the pinned AnnotationDbi 1.74.0.

## Host prerequisites

- Ubuntu 24.04.4 LTS x86_64 with glibc 2.39 and R 4.6.1 at `/usr/bin/R` and `/usr/bin/Rscript`.
- GCC, G++, and GNU Fortran 13.3.0 at `/usr/bin/gcc`, `/usr/bin/g++`, and `/usr/bin/gfortran`. GNU Make 4.3, pkg-config 1.8.1, and CMake 3.28.3 are in `/usr/bin`. R uses OpenBLAS 0.3.26 at `/usr/lib/x86_64-linux-gnu/openblas-pthread/libopenblasp-r0.3.26.so`.
- A C/C++ and Fortran build toolchain, Perl, Bash, CA certificates, and the system development libraries for curl/OpenSSL, XML2, ICU, zlib/bzip2/xz, GSL, graphics (FreeType, HarfBuzz, FriBidi, Cairo, PNG, JPEG, TIFF), and X11. Rhdf5lib builds its own HDF5 backend. The runtime needs network access to CRAN, Posit Package Manager, Bioconductor, and GitHub during restore.

## Restore and run

From the study root, restore the analysis library with `bash env/restore.sh` or restore both the report and analysis libraries with `make restore`. The restore script requires the R version in the lock and installs its pinned renv into the isolated study library. For a cold analysis restore, start with an empty `env/renv/library` and run with `RENV_CONFIG_CACHE_ENABLED=FALSE` and an empty temporary `RENV_PATHS_ROOT`. The study's `make restore` recipe sets both renv options. Source builds such as Rhdf5lib can dominate elapsed time.

Run analysis scripts with this prefix. Child Rscript processes inherit the library settings. The R distribution may provide a recommended package, such as MASS, boot, codetools, or lattice, when its bundled version matches the lock. Site libraries are excluded.

```sh
R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library" Rscript --vanilla
```

```sh
R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library" Rscript --vanilla env/verify.R
```

The check compares installed versions and loads every namespace in the main and child processes. Both processes check the org.Hs.eg.db Entrez-to-symbol mapping with a one-row annotation fixture. The main process also exercises BiocParallel with an identity function and xCell's GitHub-only raw-enrichment function with two synthetic columns and 5,000 synthetic feature identifiers, the minimum the helper accepts.

## Verification on the reference host

On 16 December 2026, `make restore` started with an empty analysis library and temporary renv root, with the renv cache disabled. The report library was already synchronized. The analysis restore installed 211 packages after bootstrap in 590 seconds. All 217 pinned namespaces loaded at their pinned versions in both R processes. The annotation fixture passed in both processes, and the BiocParallel and xCell checks passed in the main process. R reported two namespace import replacement warnings from SummarizedExperiment and HDF5Array and an S3 registration message from clubSandwich.
