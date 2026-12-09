# Optional power-analysis helper. Evaluate only the function used by the study.
restore_dbda <- function(library_dir) {
    helper_dir <- file.path(library_dir, ".helpers")
    dir.create(helper_dir, showWarnings = FALSE)
    output <- file.path(helper_dir, "DBDA2E-utilities.R")
    archive <- tempfile(fileext = ".zip")
    scratch <- tempfile("dbda-")
    dir.create(scratch)
    on.exit(unlink(c(archive, scratch), recursive = TRUE))
    url <- paste0("https://drive.usercontent.google.com/download?",
                  "id=1ffNLt3CeFcuyXgyfsayU8kefrOAOTYNc&export=download&confirm=t")
    download.file(url, archive, mode = "wb", quiet = TRUE)
    member <- "DBDA2Eprograms/DBDA2E-utilities.R"
    unzip(archive, files = member, exdir = scratch)
    path <- file.path(scratch, member)
    stopifnot(digest::digest(file = path, algo = "sha256") ==
              "6e292eb1acab7cee2b0dba769caee4ceb80e0e509423e83ec9d84275a7c79c89")
    expressions <- as.list(parse(path))
    is_hdi <- function(x) {
        is.call(x) && identical(x[[1]], as.name("=")) && length(x) == 3L &&
            identical(x[[2]], as.name("HDIofICDF"))
    }
    definition <- Filter(is_hdi, expressions)
    stopifnot(length(definition) == 1L)
    writeLines(deparse(definition[[1L]]), output)
    output
}

smoke_helpers <- function(dbda) {
    fixture <- c(1, 3, 6, 10)
    stopifnot(brms::brmsfamily("poisson")$family == "poisson",
              is.finite(effsize::cohen.d(fixture, fixture + 2)$estimate),
              is.finite(lsr::cohensD(fixture, fixture + 2)),
              psych::describe(fixture)$n == length(fixture))
    prepared <- emmeans::emmobj(bhat = c(0.2, 0.9), V = diag(c(0.1, 0.2)),
                                levels = list(label = c("a", "b")), linfct = diag(2),
                                df = 5)
    stopifnot(inherits(prepared, "emmGrid"))
    draws <- coda::mcmc(matrix(fixture, ncol = 1, dimnames = list(NULL, "draw")))
    stopifnot(nrow(ggmcmc::ggs(draws)) == length(fixture),
              inherits(BayesCombo::pph(0.2, 0.3), "PPH"),
              identical(reghelper:::.offset_point(fixture, 0), mean(fixture)),
              as.character(rjags::jags.version()) == "4.3.2")
    # Exercise the archived metacor entry point up to input arithmetic, before estimation.
    invalid <- tryCatch(metacor::metacor.DSL(list(0.2), 20, "a", plot = FALSE),
                        error = identity)
    stopifnot(inherits(invalid, "error"),
              grepl("non-numeric", conditionMessage(invalid), fixed = TRUE))
    stopifnot(is.function(meta::metacor), is.finite(meta::ci(TE = 0.15, seTE = 0.2)$lower))

    counts <- data.frame(tally = c(1L, 3L, 2L, 4L), exposure = c(1, 2, 3, 4),
                         tag = factor(c("a", "a", "b", "b")))
    code <- brms::make_stancode(tally ~ offset(log(exposure)) + tag,
                                data = counts, family = poisson())
    stopifnot(isTRUE(rstan::stanc(model_code = code)$status))
    helper <- new.env(parent = baseenv())
    helper$optimize <- stats::optimize
    sys.source(dbda, envir = helper)
    interval <- helper$HDIofICDF(stats::qnorm, credMass = 0.8)
    stopifnot(isTRUE(all.equal(unname(interval), qnorm(c(0.1, 0.9)), tolerance = 1e-6)))
    TRUE
}
