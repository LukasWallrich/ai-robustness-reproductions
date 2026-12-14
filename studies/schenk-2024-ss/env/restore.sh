#!/usr/bin/env bash
set -euo pipefail

test -f env/renv.lock
runtime="$PWD/env/renv/runtime"
build="https://cdn.posit.co/r/ubuntu-2404/pkgs/r-4.3.0_1_amd64.deb"
build_sha256="58203f87e71fc6ad10a8e28140a67b3432edde5daa065e8dfd12319f28a51d66"
if ! test -x "$runtime/bin/Rscript"; then
  mkdir -p "$PWD/env/renv"
  temp_dir=$(mktemp -d "$PWD/env/renv/bootstrap.XXXXXX")
  trap 'rm -rf "$temp_dir"' EXIT
  curl --fail --silent --show-error --location "$build" -o "$temp_dir/r.deb"
  printf '%s  %s\n' "$build_sha256" "$temp_dir/r.deb" | sha256sum --check
  dpkg-deb --extract "$temp_dir/r.deb" "$temp_dir/extracted"
  extracted="$temp_dir/extracted/opt/R/4.3.0"
  # Posit's shell wrappers and build configuration encode the installation prefix.
  python3 - "$extracted" "$runtime" <<'PYTHON'
from pathlib import Path
import sys

source, destination = map(Path, sys.argv[1:])
for directory in ("bin", "lib/R/bin", "lib/R/etc", "lib/pkgconfig", "lib/R/lib/pkgconfig"):
    for path in (source / directory).glob("*"):
        if path.is_file() and not path.is_symlink():
            data = path.read_bytes()
            if b"\0" not in data and b"/opt/R/4.3.0" in data:
                path.write_bytes(data.replace(b"/opt/R/4.3.0", bytes(destination)))
PYTHON
  mv "$extracted" "$runtime"
fi

export PATH="$runtime/bin:$PATH"
export RHOME="$runtime/lib/R"
export R_LIBS=
export R_LIBS_SITE=NULL
export R_LIBS_USER="$PWD/env/renv/library"
export RENV_CONFIG_PAK_ENABLED=FALSE
export RENV_CONFIG_CACHE_ENABLED="${RENV_CONFIG_CACHE_ENABLED:-FALSE}"
export MAKEFLAGS="${MAKEFLAGS:--j2}"
mkdir -p "$R_LIBS_USER"

Rscript --vanilla - <<'RSCRIPT'
lockfile <- normalizePath("env/renv.lock", mustWork = TRUE)
library_dir <- normalizePath(Sys.getenv("R_LIBS_USER"), mustWork = TRUE)
.libPaths(library_dir, include.site = FALSE)
lock_text <- paste(readLines(lockfile), collapse = " ")
r_version <- sub('.*"R": *\\{ *"Version": *"([^"]+)".*', "\\1", lock_text)
if (as.character(getRversion()) != r_version) {
  stop("The analysis lock requires R ", r_version, ".")
}
renv_version <- sub('.*"renv": *\\{ *"Package": *"renv", *"Version": *"([^"]+)".*',
                    "\\1", lock_text)
installed <- installed.packages(lib.loc = library_dir)
if (!"renv" %in% rownames(installed) || installed["renv", "Version"] != renv_version) {
  snapshot <- sub('.*"Name": *"CRAN", *"URL": *"([^"]+)".*', "\\1", lock_text)
  local({
    tarball <- tempfile(fileext = ".tar.gz")
    on.exit(unlink(tarball))
    url <- paste0(snapshot, "/src/contrib/renv_", renv_version, ".tar.gz")
    download.file(url, tarball, mode = "wb")
    install.packages(tarball, lib = library_dir, repos = NULL)
  })
}
renv::restore(project = normalizePath("env"), lockfile = lockfile,
              library = library_dir, prompt = FALSE)
RSCRIPT
