#!/usr/bin/env bash
set -euo pipefail

if [[ ! -f env/renv.lock ]]; then
  echo "Run bash env/restore.sh from the study root." >&2
  exit 1
fi

mkdir -p env/renv/library
export R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library"
export RENV_CONFIG_CACHE_ENABLED="${RENV_CONFIG_CACHE_ENABLED:-FALSE}"

Rscript --vanilla - <<'RS'
lockfile <- "env/renv.lock"
lock_text <- paste(readLines(lockfile), collapse = " ")
pin <- function(pattern) {
  match <- regmatches(lock_text, regexec(pattern, lock_text, perl = TRUE))[[1]]
  if (length(match) != 2L) stop("Cannot read required version from ", lockfile)
  match[[2]]
}
r_version <- pin('"R"\\s*:\\s*\\{\\s*"Version"\\s*:\\s*"([^"]+)"')
renv_version <- pin('"renv"\\s*:\\s*\\{\\s*"Package"\\s*:\\s*"renv"\\s*,\\s*"Version"\\s*:\\s*"([^"]+)"')
if (!identical(as.character(getRversion()), r_version)) stop("Use R ", r_version)

repository <- "https://packagemanager.posit.co/cran/__linux__/noble/2026-12-01"
library_dir <- normalizePath(Sys.getenv("R_LIBS_USER"), mustWork = TRUE)
.libPaths(library_dir, include.site = FALSE)
options(repos = c(CRAN = repository), timeout = 180L,
        HTTPUserAgent = sprintf("R/%s R (%s %s %s %s)", getRversion(), getRversion(),
                                R.version$platform, R.version$arch, R.version$os))
bootstrap_version <- tryCatch(as.character(packageVersion("renv", lib.loc = library_dir)),
                              error = function(e) NA_character_)
if (!identical(bootstrap_version, renv_version)) {
  url <- sprintf("%s/src/contrib/renv_%s.tar.gz", repository, renv_version)
  install.packages(url, lib = library_dir, repos = NULL, type = "source")
}
stopifnot(as.character(packageVersion("renv", lib.loc = library_dir)) == renv_version)
renv::restore(project = "env", library = library_dir, lockfile = lockfile,
              repos = c(CRAN = repository), prompt = FALSE)

lock <- renv::lockfile_read(lockfile)
installed <- installed.packages(lib.loc = library_dir)
for (package in names(lock$Packages)) {
  stopifnot(package %in% rownames(installed),
            installed[package, "Version"] == lock$Packages[[package]]$Version)
}
packages <- c("readxl", "R.matlab", "afex", "emmeans", "effectsize", "BayesFactor",
              "lme4", "lmerTest", "psych", "cocron", "WRS2", "robustbase", "sandwich",
              "lmtest", "clubSandwich", "dplyr", "tidyr", "jsonlite")
for (package in packages) loadNamespace(package, lib.loc = library_dir)

synthetic <- tempfile(fileext = ".mat")
R.matlab::writeMat(synthetic, sample = matrix(1:4, ncol = 2))
stopifnot(identical(as.integer(R.matlab::readMat(synthetic)$sample), 1:4))
unlink(synthetic)
alpha_test <- cocron::cocron.two.coefficients(alpha = c(.72, .65), n = c(40, 35))
stopifnot(is.finite(alpha_test@p.value))

child <- tempfile(fileext = ".R")
writeLines(c(paste0("packages <- ", paste(deparse(packages), collapse = "\n")),
             "lib <- normalizePath(Sys.getenv('R_LIBS_USER'))",
             "stopifnot(identical(.libPaths(), c(lib, .Library)))",
             "for (package in packages) loadNamespace(package, lib.loc = lib)",
             "cat('Child R process verified isolated namespace imports.\\n')"), child)
status <- system2(file.path(R.home("bin"), "Rscript"), c("--vanilla", shQuote(child)))
unlink(child)
stopifnot(status == 0L)
cat("Analysis library ready:", nrow(installed), "packages verified.\n")
RS
