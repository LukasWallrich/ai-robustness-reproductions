#!/usr/bin/env bash
set -euo pipefail

if [[ ! -f env/renv.lock || ! -f env/packages.json ]]; then
    echo 'Run bash env/restore.sh from the study root.' >&2
    exit 1
fi

export R_LIBS=
export R_LIBS_SITE=NULL
export R_LIBS_USER="$PWD/env/renv/library"
mkdir -p "$R_LIBS_USER"

export RENV_CONFIG_CACHE_ENABLED=FALSE
if [[ ! -v RENV_PATHS_ROOT ]]; then
    RENV_PATHS_ROOT="$(mktemp -d)"
    export RENV_PATHS_ROOT
    trap 'rm -rf -- "$RENV_PATHS_ROOT"' EXIT
fi

"${WALD_RSCRIPT:-/opt/R/4.5.3/bin/Rscript}" --vanilla - <<'RS'
lockfile <- normalizePath("env/renv.lock")
locktext <- paste(readLines(lockfile, warn = FALSE), collapse = "\n")
r_version <- sub('(?s).*?"R"\\s*:\\s*\\{\\s*"Version"\\s*:\\s*"([^"]+)".*',
                 '\\1', locktext, perl = TRUE)
renv_version <- sub('(?s).*?"renv"\\s*:\\s*\\{\\s*"Package"\\s*:\\s*"renv"\\s*,\\s*"Version"\\s*:\\s*"([^"]+)".*',
                    '\\1', locktext, perl = TRUE)
host <- sub('(?s).*?"Name"\\s*:\\s*"Host"\\s*,\\s*"URL"\\s*:\\s*"([^"]+)".*',
            '\\1', locktext, perl = TRUE)
if (!identical(as.character(getRversion()), r_version)) {
    stop("Expected R ", r_version, ", found ", getRversion(), call. = FALSE)
}

library_dir <- normalizePath(Sys.getenv("R_LIBS_USER"))
.libPaths(library_dir, include.site = FALSE)
options(timeout = 200L, Ncpus = 4L)
if (!identical(as.character(suppressWarnings(utils::packageDescription(
    "renv", lib.loc = library_dir, fields = "Version")[1L])), renv_version)) {
    tarball <- tempfile(fileext = ".tar.gz")
    tryCatch({
        download.file(paste0(host, "/src/contrib/renv_", renv_version, ".tar.gz"),
                      tarball, mode = "wb", quiet = TRUE)
        install.packages(tarball, lib = library_dir, repos = NULL, type = "source")
    }, finally = unlink(tarball))
}
stopifnot(identical(as.character(packageVersion("renv")), renv_version))

lock <- renv::lockfile_read(lockfile)
repos <- unlist(lock$R$Repositories, use.names = TRUE)
noble <- file.exists("/etc/os-release") &&
    any(readLines("/etc/os-release") == "VERSION_CODENAME=noble")
if (noble && identical(R.version$arch, "x86_64")) {
    repos <- sub("/cran/", "/cran/__linux__/noble/", repos, fixed = TRUE)
    options(HTTPUserAgent = paste0("R (", getRversion(), " ", R.version$platform,
                                   " ", R.version$arch, " ", R.version$os, ")"))
}
options(repos = repos)
renv::restore(project = normalizePath("env"), lockfile = lockfile, library = library_dir,
              repos = repos, prompt = FALSE, transactional = FALSE)

packages <- jsonlite::fromJSON("env/packages.json")$packages
versions <- vapply(lock$Packages, function(record) record$Version, character(1))
stopifnot(setequal(names(versions), packages$name),
          identical(unname(versions[packages$name]), packages$version))

verify_imports <- function(versions, library_dir) {
    .libPaths(library_dir, include.site = FALSE)
    stopifnot(identical(.libPaths(), c(library_dir, .Library)))
    for (package in names(versions)) {
        namespace <- loadNamespace(package)
        package_library <- dirname(getNamespaceInfo(namespace, "path"))
        bundled <- package_library == .Library &&
            identical(utils::packageDescription(package, lib.loc = .Library, fields = "Priority"),
                      "recommended")
        stopifnot(identical(as.character(getNamespaceVersion(namespace)), versions[[package]]),
                  package_library == library_dir || bundled)
    }
    TRUE
}

stopifnot(verify_imports(versions, library_dir))
worker <- parallel::makePSOCKcluster(1L, rscript_args = "--vanilla")
child <- tryCatch(parallel::clusterCall(worker, verify_imports, versions, library_dir),
                  finally = parallel::stopCluster(worker))
stopifnot(identical(child, list(TRUE)))

fixture <- data.frame(x = c(1, 2, 3, 6, 4, 5, 7, 9),
                      y = c(2, 1, 4, 7, 3, 6, 9, 8),
                      group = factor(rep(c("a", "b"), each = 4)),
                      category = factor(rep(c("yes", "no"), 4)))
stopifnot(sum(plyr::count(fixture, "group")$freq) == nrow(fixture),
          length(car::recode(fixture$x, "1:4=0; else=1")) == nrow(fixture),
          is.finite(suppressWarnings(psych::alpha(fixture[c("x", "y")]))$total$raw_alpha))
# The upstream helpers write their report to the OS clipboard before printing it.
# Capture that write in the synthetic check without changing either namespace.
verify_report <- function(helper, ...) {
    clipboard <- character()
    capture_clipboard <- function(content, ...) {
        clipboard <<- content
        invisible(NULL)
    }
    environment(helper) <- list2env(list(write_clip = capture_clipboard),
                                     parent = environment(helper))
    report <- suppressWarnings(capture.output(helper(...)))
    stopifnot(length(clipboard) == 1L, nzchar(clipboard), any(nzchar(report)))
}
verify_report(bwrappers::wrap.t.ind, fixture$x, fixture$group, var.equal = FALSE)
verify_report(bwrappers::wrap.chi, fixture$category, fixture$group)
cat("Verified", length(versions), "locked imports in R and a clean PSOCK child.\n")
cat("Archived and GitHub helper checks passed on synthetic data.\n")
RS
