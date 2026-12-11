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

Rscript --vanilla - <<'RS'
lockfile <- normalizePath("env/renv.lock")
text <- paste(readLines(lockfile, warn = FALSE), collapse = "\n")
r_version <- sub('(?s).*?"R"\\s*:\\s*\\{\\s*"Version"\\s*:\\s*"([^"]+)".*',
                 '\\1', text, perl = TRUE)
renv_version <- sub('(?s).*?"renv"\\s*:\\s*\\{\\s*"Package"\\s*:\\s*"renv"\\s*,\\s*"Version"\\s*:\\s*"([^"]+)".*',
                    '\\1', text, perl = TRUE)
repo <- sub('(?s).*?"URL"\\s*:\\s*"([^"]+)".*', '\\1', text, perl = TRUE)
if (!identical(as.character(getRversion()), r_version)) {
    stop("Expected R ", r_version, ", found ", getRversion(), call. = FALSE)
}

library_dir <- normalizePath(Sys.getenv("R_LIBS_USER"))
.libPaths(library_dir, include.site = FALSE)
noble <- file.exists("/etc/os-release") &&
    any(readLines("/etc/os-release") == "VERSION_CODENAME=noble")
if (noble && identical(R.version$arch, "x86_64")) {
    repo <- sub("/cran/", "/cran/__linux__/noble/", repo, fixed = TRUE)
    options(HTTPUserAgent = paste0("R (", getRversion(), " ", R.version$platform,
                                   " ", R.version$arch, " ", R.version$os, ")"))
}
options(repos = c(CRAN = repo), timeout = 300L, Ncpus = 4L)
if (!identical(as.character(suppressWarnings(utils::packageDescription(
    "renv", lib.loc = library_dir, fields = "Version"))[1L]), renv_version)) {
    tarball <- tempfile(fileext = ".tar.gz")
    url <- paste0(repo, "/src/contrib/renv_", renv_version, ".tar.gz")
    tryCatch({
        download.file(url, tarball, mode = "wb", quiet = TRUE)
        install.packages(tarball, lib = library_dir, repos = NULL, type = "source")
    }, finally = unlink(tarball))
}
stopifnot(identical(as.character(packageVersion("renv")), renv_version))

lock <- renv::lockfile_read(lockfile)
renv::restore(project = normalizePath("env"), lockfile = lockfile, library = library_dir,
              repos = getOption("repos"), prompt = FALSE)
packages <- jsonlite::fromJSON("env/packages.json")$packages
locked_versions <- vapply(lock$Packages, function(record) record$Version, character(1))
stopifnot(setequal(names(locked_versions), packages$name),
          identical(unname(locked_versions[packages$name]), packages$version))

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

    input <- tempfile(fileext = ".dta")
    on.exit(unlink(input))
    fixture <- data.frame(code = haven::labelled(c(1, 2, 1), c(first = 1, second = 2)))
    haven::write_dta(fixture, input)
    restored <- haven::read_dta(input)$code
    stopifnot(identical(as.numeric(restored), as.numeric(fixture$code)),
              identical(attr(restored, "labels"), attr(fixture$code, "labels")))

    scores <- c(0.1, 0.2, 0.8, 0.9)
    labels <- c(0L, 0L, 1L, 1L)
    stopifnot(identical(plyr::rdply(2L, data.frame(mark = 1L))$mark, c(1L, 1L)))
    stopifnot(AUC::auc(AUC::roc(scores, factor(labels))) == 1,
              cvAUC::cvAUC(scores, labels, folds = list(c(1, 3), c(2, 4)))$cvAUC == 1)
    TRUE
}

stopifnot(verify_imports(locked_versions, library_dir))
worker <- parallel::makePSOCKcluster(1L, rscript_args = "--vanilla")
child <- tryCatch(parallel::clusterCall(worker, verify_imports, locked_versions, library_dir),
                  finally = parallel::stopCluster(worker))
stopifnot(identical(child, list(TRUE)))
cat("Verified", length(locked_versions), "locked imports, Stata I/O and legacy ROC helpers in R and a clean PSOCK child.\n")
RS
