# Run with the isolated Rscript prefix in ENVIRONMENT.md.
library_dir <- normalizePath("env/renv/library", mustWork = TRUE)
stopifnot(identical(normalizePath(.libPaths()[1L]), library_dir))
packages <- jsonlite::read_json("env/packages.json", simplifyVector = TRUE)$packages
stopifnot(nrow(packages) > 0L, !anyDuplicated(packages$name))

for (i in seq_len(nrow(packages))) {
  name <- packages$name[[i]]
  expected <- packages$version[[i]]
  location <- if (dir.exists(file.path(library_dir, name))) library_dir else .Library
  if (identical(location, .Library)) {
    priority <- packageDescription(name, lib.loc = .Library, fields = "Priority")
    if (!identical(priority, "recommended")) stop(name, " is missing from the study library")
  }
  actual <- as.character(packageVersion(name, lib.loc = location))
  if (!identical(actual, as.character(package_version(expected)))) {
    stop(name, " has version ", actual, ", expected ", expected)
  }
  loadNamespace(name, lib.loc = c(library_dir, .Library))
}

# Check the offline annotation with a fixed public identifier, independent of study inputs.
annotation <- suppressMessages(AnnotationDbi::select(
  org.Hs.eg.db::org.Hs.eg.db, keys = "7157", columns = "SYMBOL", keytype = "ENTREZID"
))
stopifnot(identical(annotation$ENTREZID, "7157"), identical(annotation$SYMBOL, "TP53"))

if ("--child" %in% commandArgs(trailingOnly = TRUE)) {
  cat("Verified", nrow(packages), "pinned imports and the annotation fixture in the child R process.\n")
  quit(save = "no")
}

# BH is header-only. The version check and BiocParallel's IPC worker exercise
# the binary compiled against those headers.
stopifnot(identical(
  BiocParallel::bplapply(1:2, identity,
                       BPPARAM = BiocParallel::SnowParam(2L, progressbar = FALSE)),
  as.list(1:2)
))

genes <- paste0("synthetic_", seq_len(5000L))
order <- seq_along(genes)
expression <- cbind(first = order, second = rev(order))
rownames(expression) <- genes
signatures <- list("test%set%1" = genes[1:25], "other%set%1" = genes[26:50])
scores <- xCell::rawEnrichmentAnalysis(expression, signatures, genes, parallel.sz = 1L)
stopifnot(identical(dim(scores), c(2L, 2L)), all(is.finite(as.matrix(scores))))

# Standalone Rscript children must also resolve the study library and load every pin.
rc <- system2(file.path(R.home("bin"), "Rscript"),
              c("--vanilla", "env/verify.R", "--child"))
stopifnot(rc == 0L)
cat("Verified", nrow(packages), "pinned imports and synthetic helpers in the main R process.\n")
