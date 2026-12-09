lockfile <- normalizePath("env/renv.lock")
lock_text <- paste(readLines(lockfile, warn = FALSE), collapse = "\n")
lock_version <- function(name) {
    pattern <- paste0('(?s).*?"', name, '"\\s*:\\s*\\{\\s*',
                      if (name != "R") '"Package"\\s*:\\s*"renv",\\s*',
                      '"Version"\\s*:\\s*"([^"]+)".*')
    sub(pattern, "\\1", lock_text, perl = TRUE)
}
stopifnot(as.character(getRversion()) == lock_version("R"))
library_dir <- normalizePath(Sys.getenv("R_LIBS_USER"))
.libPaths(library_dir, include.site = FALSE)

use_posit_binaries <- identical(R.version$arch, "x86_64") &&
    file.exists("/etc/os-release") &&
    "VERSION_CODENAME=noble" %in% readLines("/etc/os-release")
snapshot_url <- function(url) {
    if (use_posit_binaries)
        sub("/cran/", "/cran/__linux__/noble/", url, fixed = TRUE)
    else
        url
}
options(timeout = 300L, Ncpus = 4L,
        HTTPUserAgent = paste0("R (", getRversion(), " ", R.version$platform,
                              " ", R.version$arch, " ", R.version$os, ")"))

bootstrap <- function() {
    version <- lock_version("renv")
    installed <- utils::installed.packages(lib.loc = library_dir)
    if ("renv" %in% rownames(installed) && installed["renv", "Version"] == version)
        return(invisible(NULL))
    repo <- sub('(?s).*?"URL"\\s*:\\s*"([^"]+)".*', "\\1", lock_text, perl = TRUE)
    artifact <- tempfile(fileext = ".tar.gz")
    on.exit(unlink(artifact))
    download.file(paste0(snapshot_url(repo), "/src/contrib/renv_", version, ".tar.gz"),
                  artifact, mode = "wb", quiet = TRUE)
    install.packages(artifact, lib = library_dir, repos = NULL, type = "source")
}
bootstrap()
stopifnot(as.character(packageVersion("renv")) == lock_version("renv"))
lock <- renv::lockfile_read(lockfile)
repos <- vapply(lock$R$Repositories, snapshot_url, character(1))
options(repos = repos)
renv::restore(project = normalizePath("env"), lockfile = lockfile, library = library_dir,
              repos = repos, prompt = FALSE)

locked <- vapply(lock$Packages, function(record) record$Version, character(1))
inventory <- jsonlite::fromJSON("env/packages.json")$packages
stopifnot(setequal(names(locked), inventory$name),
          identical(unname(locked[inventory$name]), inventory$version))

verify_imports <- function(versions, library_dir) {
    stopifnot(identical(.libPaths(), c(library_dir, .Library)))
    for (package in names(versions)) {
        namespace <- loadNamespace(package)
        path <- dirname(getNamespaceInfo(namespace, "path"))
        bundled <- identical(path, .Library) &&
            identical(packageDescription(package, lib.loc = .Library, fields = "Priority"),
                      "recommended")
        stopifnot(as.character(getNamespaceVersion(namespace)) == versions[[package]],
                  path == library_dir || bundled)
    }
    TRUE
}
source("env/smoke.R")
dbda <- restore_dbda(library_dir)
stopifnot(verify_imports(locked, library_dir), smoke_helpers(dbda))
worker <- parallel::makePSOCKcluster(1L, rscript_args = "--vanilla")
tryCatch({
    stopifnot(identical(parallel::clusterCall(worker, verify_imports, locked, library_dir),
                        list(TRUE)),
              identical(parallel::clusterCall(worker, smoke_helpers, dbda), list(TRUE)))
}, finally = parallel::stopCluster(worker))
cat("Verified", length(locked), "pinned namespaces and synthetic helper checks in R and a clean PSOCK child.\n")
