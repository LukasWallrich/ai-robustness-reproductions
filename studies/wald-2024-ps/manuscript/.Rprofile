# Use only the pinned report library (env/render/library) plus base R.
local({
  library_dir <- file.path("..", "env", "render", "library")
  if (!dir.exists(library_dir))
    stop("Report library missing. From the study root run: Rscript --vanilla env/render/restore.R", call. = FALSE)
  .libPaths(normalizePath(library_dir), include.site = FALSE)
})
