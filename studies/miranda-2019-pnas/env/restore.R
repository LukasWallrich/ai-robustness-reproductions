# Invoked through restore.sh to inherit the isolated package library.
lockfile <- normalizePath("env/renv.lock", mustWork = TRUE)
library_dir <- normalizePath(Sys.getenv("R_LIBS_USER"), mustWork = TRUE)
.libPaths(library_dir, include.site = FALSE)

lock_text <- paste(readLines(lockfile, warn = FALSE), collapse = " ")
extract <- function(pattern) {
  value <- regmatches(lock_text, regexec(pattern, lock_text, perl = TRUE))[[1L]]
  if (length(value) != 2L) stop("Required pin is missing from ", lockfile)
  value[[2L]]
}
r_version <- extract('"R":\\s*\\{\\s*"Version":\\s*"([^"]+)"')
renv_version <- extract('"renv":\\s*\\{\\s*"Package":\\s*"renv",\\s*"Version":\\s*"([^"]+)"')
cran <- extract('"Name":\\s*"CRAN",\\s*"URL":\\s*"([^"]+)"')
if (as.character(getRversion()) != r_version)
  stop("R ", r_version, " is required. Found R ", getRversion())

options(repos = c(CRAN = cran), timeout = 900)
if (!requireNamespace("renv", lib.loc = library_dir, quietly = TRUE) ||
    as.character(packageVersion("renv", lib.loc = library_dir)) != renv_version) {
  filename <- paste0("renv_", renv_version, ".tar.gz")
  tarball <- tempfile(fileext = ".tar.gz")
  on.exit(unlink(tarball), add = TRUE)
  urls <- paste0(c("https://cloud.r-project.org/src/contrib/",
                   "https://cloud.r-project.org/src/contrib/Archive/renv/"), filename)
  fetched <- FALSE
  for (url in urls) {
    status <- suppressWarnings(tryCatch(download.file(url, tarball, quiet = TRUE),
                                        error = function(e) 1L))
    if (identical(status, 0L)) {
      fetched <- TRUE
      break
    }
  }
  if (!fetched) stop("Cannot download renv ", renv_version)
  install.packages(tarball, lib = library_dir, repos = NULL, type = "source")
  if (isNamespaceLoaded("renv")) unloadNamespace("renv")
}
renv::restore(project = normalizePath("env"), lockfile = lockfile,
              library = library_dir, prompt = FALSE)
