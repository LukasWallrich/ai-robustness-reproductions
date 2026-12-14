# Restore the pinned report library. Run from the study root:
#   Rscript --vanilla env/render/restore.R
# (an argument names another directory holding renv.lock, used for the pipeline tests)
# Reports only read saved JSON and YAML, so every study uses this library whatever
# language its analyses are written in. It stays separate from the analysis runtime.
args <- commandArgs(trailingOnly = TRUE)
root <- if (length(args)) args[[1]] else "env/render"
lock <- file.path(root, "renv.lock")
if (!file.exists(lock)) stop("Run from the study root: ", lock, " not found", call. = FALSE)
lock_text <- paste(readLines(lock, warn = FALSE), collapse = " ")
pinned <- sub('.*"R":\\s*\\{\\s*"Version":\\s*"([^"]+)".*', "\\1", lock_text, perl = TRUE)
if (!identical(pinned, as.character(getRversion())))
  stop("The lockfile pins R ", pinned, "; this is R ", getRversion(), call. = FALSE)
pinned_renv <- sub('.*"renv":\\s*\\{\\s*"Package":\\s*"renv",\\s*"Version":\\s*"([^"]+)".*', "\\1", lock_text, perl = TRUE)
library_dir <- file.path(root, "library")
dir.create(library_dir, showWarnings = FALSE, recursive = TRUE)
library_dir <- normalizePath(library_dir)
.libPaths(library_dir, include.site = FALSE)
has_renv <- requireNamespace("renv", lib.loc = library_dir, quietly = TRUE) &&
  (identical(pinned_renv, lock_text) || as.character(packageVersion("renv", lib.loc = library_dir)) == pinned_renv)
if (!has_renv) {
  bootstrap <- tempfile("renv-bootstrap-")
  dir.create(bootstrap)
  if (!identical(pinned_renv, lock_text)) {
    filename <- paste0("renv_", pinned_renv, ".tar.gz")
    urls <- paste("https://cloud.r-project.org/src/contrib", c(filename, file.path("Archive/renv", filename)), sep = "/")
    tarball <- tempfile(fileext = ".tar.gz")
    on.exit(unlink(tarball), add = TRUE)
    fetched <- FALSE
    for (url in urls) {
      if (identical(suppressWarnings(tryCatch(download.file(url, tarball, quiet = TRUE), error = function(e) 1L)), 0L)) {
        install.packages(tarball, lib = bootstrap, repos = NULL, type = "source")
        fetched <- TRUE
        break
      }
    }
    if (!fetched) stop("Cannot download pinned renv ", pinned_renv, call. = FALSE)
  } else {
    install.packages("renv", lib = bootstrap, repos = "https://cloud.r-project.org")
  }
  loadNamespace("renv", lib.loc = bootstrap)
}
renv::restore(project = normalizePath(root), lockfile = normalizePath(lock),
              library = library_dir, prompt = FALSE)
for (package in c("knitr", "rmarkdown", "jsonlite", "yaml", "digest"))
  loadNamespace(package, lib.loc = library_dir)
cat("Report library ready:", library_dir, "\n")
