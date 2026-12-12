#!/usr/bin/env bash
set -euo pipefail

if [[ ! -f env/renv.lock ]]; then
  echo "Run bash env/restore.sh from the study root." >&2
  exit 1
fi

export R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library"
mkdir -p "$R_LIBS_USER"
Rscript --vanilla - <<'RS'
lock <- normalizePath("env/renv.lock")
lib <- normalizePath(Sys.getenv("R_LIBS_USER"))
.libPaths(lib, include.site = FALSE)
lock_text <- paste(readLines(lock), collapse = "\n")
field <- function(pattern) {
  match <- regmatches(lock_text, regexec(pattern, lock_text, perl = TRUE))[[1]]
  if (length(match) != 2L) stop("Invalid analysis lockfile")
  match[[2]]
}
pinned_r <- field('"R":\\s*\\{\\s*"Version":\\s*"([^"]+)"')
pinned_renv <- field('"renv":\\s*\\{\\s*"Package":\\s*"renv",\\s*"Version":\\s*"([^"]+)"')
repo <- field('"URL":\\s*"([^"]+)"')
if (as.character(getRversion()) != pinned_r) {
  stop("Analysis lock requires R ", pinned_r, ", found ", getRversion())
}

restore <- function() {
  renv_version <- tryCatch(as.character(packageVersion("renv", lib.loc = lib)),
                           packageNotFoundError = function(e) "")
  if (renv_version != pinned_renv) {
    bootstrap <- tempfile("renv-bootstrap-")
    dir.create(bootstrap)
    on.exit(unlink(bootstrap, recursive = TRUE))
    tarball <- file.path(bootstrap, paste0("renv_", pinned_renv, ".tar.gz"))
    download.file(paste0(repo, "/src/contrib/", basename(tarball)), tarball,
                  mode = "wb", quiet = TRUE)
    install.packages(tarball, repos = NULL, lib = bootstrap, type = "source", quiet = TRUE)
    loadNamespace("renv", lib.loc = bootstrap)
  }
  renv::restore(project = normalizePath("env"), lockfile = lock,
                library = lib, prompt = FALSE)
}
restore()
RS
