args <- commandArgs(trailingOnly = TRUE)
study <- args[[1]]
root <- args[[2]]
work <- args[[3]]
anchor <- file.path(root, "analysis/01_anchor")
lock <- jsonlite::fromJSON(file.path(root, "env/renv.lock"), simplifyVector = FALSE)
stopifnot(identical(as.character(getRversion()), lock$R$Version))
.libPaths(Sys.getenv("R_LIBS_USER"), include.site = FALSE)

targets <- yaml::read_yaml(file.path(root, "intake/targets.yaml"))$values

if (study == "assemble") {
  source(file.path(anchor, "assemble.R"), local = TRUE)
} else {
  setwd(work)
  seed <- if (study == "2") 20261215L else NULL
  scope <- new.env()
  scope$anchor_without_clipboard <- function(helper) {
    environment(helper) <- list2env(list(write_clip = function(...) invisible(NULL)),
                                     parent = environment(helper))
    helper
  }
  scope$anchor_bootstrap_seed <- seed
  warnings <- character()
  format <- rmarkdown::html_document(toc = TRUE)
  format$knitr$knit_hooks$warning <- function(x, options) {
    warnings <<- c(warnings, paste0(options$label, ": ", trimws(x)))
    message(warnings[[length(warnings)]])
    ""
  }
  knitr::opts_hooks$set(warning = function(options) {
    options$warning <- TRUE
    options
  })
  notebook <- sprintf("study%s_code.Rmd", study)
  error <- tryCatch({
    withCallingHandlers(
      rmarkdown::render(notebook, output_format = format, envir = scope, quiet = FALSE),
      warning = function(w) warnings <<- c(warnings, conditionMessage(w))
    )
    NULL
  }, error = function(e) conditionMessage(e))

  source(file.path(anchor, "export.R"), local = TRUE)
  result <- if (study == "1") {
    export_study1(scope)
  } else {
    export_study2(scope)
  }
  result$warnings <- unique(warnings)
  result["error"] <- list(error)
  result$packages <- setNames(lapply(loadedNamespaces(), function(pkg) {
    version <- as.character(getNamespaceVersion(pkg))
    pinned <- lock$Packages[[pkg]]$Version
    if (!is.null(pinned) && !identical(version, pinned)) {
      stop(pkg, " version ", version, " differs from the lock (", pinned, ").")
    }
    version
  }), loadedNamespaces())
  result$seed <- seed
  result$rng <- RNGkind()
  cat(capture.output(sessionInfo()), sep = "\n")
  saveRDS(result, file.path(work, "result.rds"))
  if (!is.null(error)) stop(error, call. = FALSE)
}
