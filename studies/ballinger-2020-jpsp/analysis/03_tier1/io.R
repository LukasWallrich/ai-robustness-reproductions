checks_sha <- digest::digest(file="protocol/checks.json",algo="sha256",serialize=FALSE)
write_json <- function(x,path) {
  tmp <- tempfile(tmpdir=dirname(path))
  on.exit(unlink(tmp))
  jsonlite::write_json(x,tmp,auto_unbox=TRUE,pretty=TRUE,digits=NA,na="null",null="null")
  stopifnot(file.rename(tmp,path))
}
result_path <- function(id) file.path("results/tier1",paste0(id,".json"))
write_run <- function(id,status,cells=list(),...) {
  write_json(c(list(id=id,checks_sha256=checks_sha,execution_status=status,
                    cells=cells),list(...)),result_path(id))
}
gss_data <- function() {
  # Execute the released cleaning assignments. Skip preliminary tests and
  # descriptive output (the two missingness tests precede Year_c in the script).
  src <- Sys.glob("dossier/code_static/Data and Analysis Scripts/Study 1/*.R")
  expressions <- parse(src,keep.source=TRUE)
  e <- new.env(parent=asNamespace("stats"))
  e$GSS <- as.data.frame(readxl::read_excel(Sys.glob("data/raw/GSS*.xls")))
  for (i in seq_along(expressions)) {
    line <- attr(expressions,"srcref")[[i]][1]
    ex <- expressions[[i]]
    if (line>17 && line<183 && is.call(ex) && identical(ex[[1]],as.name("<-")))
      suppressWarnings(eval(ex,e))
  }
  e$GSS
}
