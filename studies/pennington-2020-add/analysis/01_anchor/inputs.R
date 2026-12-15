normal_id <- function(x) sub("^0+(?=[0-9])", "", toupper(trimws(x)), perl = TRUE)
normal_stim <- function(x) tolower(trimws(sub("^.*[/\\\\]", "", x)))
folder <- "data/raw/Raw MATLAB Data"
workbook <- "data/raw/Analysis Data [aggregate]/OSF Data Predictors of Alcohol-related AB.xlsx"
read_sheet <- function(sheet) {
  x <- as.data.frame(readxl::read_excel(workbook, sheet))
  x$ID <- normal_id(x$ID)
  stopifnot(!anyNA(x$ID), !anyDuplicated(x$ID))
  rownames(x) <- x$ID
  x
}
load_mat <- function(path) R.matlab::readMat(path, fixNames = FALSE)

read_trials <- function(path, boxes) {
  x <- load_mat(path)
  n <- 128L
  picture <- normal_stim(unlist(x[paste0("stim_b", x$block)], use.names = FALSE))
  expected <- unname(boxes[picture])
  if (length(picture) != n || anyNA(expected)) {
    stop("Incomplete or unknown stimulus in acquisition")
  }
  beverage <- sub("t(present|absent)_.*", "", picture)
  presence <- ifelse(grepl("tpresent_", picture), "present", "absent")
  target <- ifelse(beverage %in% c("beer", "wine"), "alc", "nonalc")
  correct <- as.vector(x$response_box) == expected
  rt <- as.vector(x$onset + x$response_time)
  stopifnot(length(correct) == n, !anyNA(correct), all(is.finite(rt)), all(rt > 0))
  data.frame(id = normal_id(x$subID)[1], picture, beverage, presence,
             cell = paste(target, presence, sep = "_"), correct, rt)
}

read_mat_items <- function(suffix, field, n_items) {
  paths <- Sys.glob(file.path(folder, paste0("*_", suffix, ".mat")))
  records <- lapply(paths, load_mat)
  ids <- vapply(records, function(m) normal_id(m$subID)[1], character(1))
  scores <- t(vapply(records, function(m) as.vector(m[[field]]), numeric(n_items)))
  stopifnot(!anyDuplicated(ids))
  rownames(scores) <- ids
  scores
}
