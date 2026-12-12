anchor_dir <- "analysis/01_anchor"
source(file.path(anchor_dir, "estimators.R"))
source(file.path(anchor_dir, "stata_commands.R"))
source(file.path(anchor_dir, "workbook.R"))

lock <- jsonlite::fromJSON("env/renv.lock")
engine <- as.character(getRversion())
stopifnot(identical(engine, lock$R$Version))
package_names <- c("haven", "readxl", "jsonlite", "lme4", "MASS", "numDeriv")
versions <- setNames(lapply(package_names, function(p) packageDescription(p, fields = "Version")), package_names)
stopifnot(all(vapply(package_names, function(p) identical(versions[[p]], lock$Packages[[p]]$Version),
                    logical(1))))
cat("R", engine, "\n")
print(versions)

read_stata <- function(path) {
  d <- as.data.frame(haven::read_dta(path))
  d[] <- lapply(d, function(x) if (is.numeric(x)) as.numeric(x) else x)
  d
}
workers <- read_stata("data/raw/combined data OSF.dta")
managers <- read_stata("data/raw/manager survey data OSF.dta")

stata_lines <- readLines("original/replication code.do", warn = FALSE)
commands <- list()
warnings_seen <- list()
stored <- new.env(parent = emptyenv())
last_fit <- NULL
record_warning <- function(line, message, kind = "warning") {
  warnings_seen[[length(warnings_seen) + 1L]] <<- list(line = line, kind = kind, message = message)
  cat("  ", kind, ": ", message, "\n", sep = "")
}
step <- function(line, expression, model = FALSE) {
  original <- trimws(stata_lines[line])
  cat(sprintf("%3d  %s\n", line, original))
  result <- tryCatch(
    withCallingHandlers(
      expression,
      warning = function(w) {
        record_warning(line, conditionMessage(w))
        invokeRestart("muffleWarning")
      },
      message = function(m) {
        record_warning(line, trimws(conditionMessage(m)), "message")
        invokeRestart("muffleMessage")
      }),
    error = function(e) {
      record_warning(line, conditionMessage(e), "error")
      structure(list(status = "error", message = conditionMessage(e)), class = "anchor_error")
    }
  )
  if (model) {
    last_fit <<- result
    if (!inherits(result, "anchor_error")) result <- summarize_fit(result)
  }
  commands[[as.character(line)]] <<- c(list(source = original), result)
  cat(jsonlite::toJSON(unclass(result), auto_unbox = TRUE, digits = 17, null = "null", na = "null"), "\n")
}
require_estimate <- function(m) {
  if (inherits(m, "anchor_error")) stop("Preceding estimation command did not produce a fit")
}
# A failed source model invalidates its postestimation calls. Continue the next
# source block with its original command and record the failed lines in the log.
source(file.path(anchor_dir, "translated_do.R"))

executables <- which(nzchar(trimws(stata_lines)) & !startsWith(trimws(stata_lines), "*"))
stopifnot(identical(as.integer(names(commands)), executables))

workbook <- translate_workbook("data/raw/upstream/41562_2023_1703_MOESM4_ESM.xlsx")
published_workbook <- workbook[["tokens and ln_numbersearches"]]
meta <- rebuild_meta(workers)
cache_error <- max(vapply(unlist(workbook, recursive = FALSE), function(x) x$cache_max_abs_difference, numeric(1)))
if (cache_error > 1e-6) record_warning(NULL, "At least one workbook block differs from its cached outputs")
print(lapply(meta, function(x) x$pooled))

source(file.path(anchor_dir, "targets.R"))
