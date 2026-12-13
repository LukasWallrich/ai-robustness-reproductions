#!/usr/bin/env bash
set -euo pipefail

if [[ ! -f env/renv.lock ]]; then
  echo "Run bash env/restore.sh from the study root." >&2
  exit 1
fi

export R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library"
unset RENV_CONFIG_REPOS_OVERRIDE
mkdir -p "$R_LIBS_USER"

"${XIANG_RSCRIPT:-/opt/R/4.5.3/bin/Rscript}" --vanilla - <<'RS'
library_dir <- Sys.getenv("R_LIBS_USER")
lock <- normalizePath("env/renv.lock")
lock_text <- paste(readLines(lock, warn = FALSE), collapse = " ")
pinned_r <- sub('.*"R":\\s*\\{\\s*"Version":\\s*"([^"]+)".*', "\\1", lock_text, perl = TRUE)
pinned_renv <- sub('.*"renv":\\s*\\{\\s*"Package":\\s*"renv",\\s*"Version":\\s*"([^"]+)".*',
                   "\\1", lock_text, perl = TRUE)
repo <- sub('.*"URL":\\s*"([^"]+)".*', "\\1", lock_text, perl = TRUE)
stopifnot(identical(as.character(getRversion()), pinned_r))
options(repos = c(CRAN = repo), Ncpus = 3)
Sys.setenv(RENV_CONFIG_PAK_ENABLED = "FALSE")
.libPaths(library_dir, include.site = FALSE)

if (!requireNamespace("renv", quietly = TRUE) ||
    as.character(utils::packageVersion("renv")) != pinned_renv) {
  tarball <- tempfile(fileext = ".tar.gz")
  url <- sprintf("%s/src/contrib/renv_%s.tar.gz", repo, pinned_renv)
  utils::download.file(url, tarball, quiet = TRUE, mode = "wb")
  utils::install.packages(tarball, lib = library_dir, repos = NULL, type = "source")
  unlink(tarball)
  if ("renv" %in% loadedNamespaces()) unloadNamespace("renv")
}
renv::restore(project = normalizePath("env"), lockfile = lock, library = library_dir,
              prompt = FALSE)
RS
