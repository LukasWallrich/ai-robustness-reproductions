source("analysis/01_anchor/stata.R")
source("analysis/01_anchor/crowd.R")

# jsonlite caps ordinary double output at 15 significant digits. Encode
# finite doubles as round-trip decimal tokens before writing the JSON.
write_full_precision <- function(report, path) {
  mark_doubles <- function(x) {
    if (is.data.frame(x)) {
      x[] <- lapply(x, mark_doubles)
      return(x)
    }
    if (is.list(x)) return(lapply(x, mark_doubles))
    if (!is.double(x)) return(x)
    ifelse(is.finite(x), paste0("__anchor_double_", sprintf("%.17g", x)), NA_character_)
  }
  encoded <- jsonlite::toJSON(mark_doubles(report), auto_unbox = TRUE, pretty = TRUE, na = "null", null = "null")
  writeLines(gsub('"__anchor_double_([-+0-9.e]+)"', "\\1", encoded), path, useBytes = TRUE)
}

anchor <- function() {
  lock <- jsonlite::fromJSON("env/renv.lock")
  stopifnot(identical(as.character(getRversion()), lock$R$Version))
  packages <- c("readr", "dplyr", "tidyr", "tidyselect", "metafor", "plyr", "AUC", "jsonlite")
  versions <- vapply(packages, function(name) utils::packageDescription(name, fields = "Version"), character(1))
  locked_versions <- vapply(lock$Packages[packages], function(record) record$Version, character(1))
  stopifnot(identical(versions, locked_versions))
  print(R.version.string)
  print(versions)

  warnings <- character()
  result <- withCallingHandlers({
    raw <- readr::read_csv("data/raw/CR.csv", col_types = readr::cols(
      .default = readr::col_double(), Country = readr::col_character(),
      StartDate = readr::col_character(), trdislike = readr::col_character()
    ), num_threads = 1)
    stopifnot(nrow(readr::problems(raw)) == 0, !anyNA(raw$id), anyDuplicated(raw$id) == 0)
    input <- prepare_stata(raw)
    wide <- input$wide
    long <- input$long
    models <- stata_models(wide, long, input$indices)
    crowd <- run_crowd(raw)
    list(wide = wide, long = long, ratings = input$ratings, models = models, crowd = crowd)
  }, warning = function(w) {
    warnings <<- unique(c(warnings, conditionMessage(w)))
    message("Warning: ", conditionMessage(w))
    invokeRestart("muffleWarning")
  })
  wide <- result$wide
  long <- result$long
  models <- result$models
  crowd <- result$crowd
  values <- list()
  add <- function(id, value, ...) {
    stopifnot(length(value) == 1L, is.finite(value), is.null(values[[id]]))
    values[[id]] <<- list(value = unname(value), ...)
  }
  add_missing <- function(id, code, cause) {
    stopifnot(is.null(values[[id]]))
    values[[id]] <<- list(value = NULL, cause_code = code, cause = cause)
  }
  aliases <- list(
    znfc = c("p3_pref_thinking", "s7_pref_thinking"),
    zcrt = c("p3_crt", "s7_thinking_perf"),
    zimp_acc = c("p4_imp_accuracy", "s7_imp_accuracy"),
    zcues = c("p4_evidence_cues", "s7_evidence_cues"),
    zwvs250 = c("p4_democracy", "s7_democracy"),
    zwvs108 = c("p4_ind_resp", "s7_ind_resp")
  )
  pool <- function(prefix, meta, fields) {
    for (field in fields) {
      add(paste0(prefix, "_", field), meta[[field]], method = "closed_form",
          se = meta$se, p = meta$p, studies = nrow(meta$countries))
    }
  }
  for (measure in names(aliases)) {
    meta <- models$fig3[[measure]]
    pool(aliases[[measure]][1], meta, c("b", "z", "p", "ci_lo", "ci_hi"))
    pool(aliases[[measure]][2], meta, c("b", "p"))
  }
  for (arm in c("prompt", "tips")) {
    pool(paste0("p5_", arm), models$fig5[[arm]],
         c("b", "z", "p", "ci_lo", "ci_hi", "het_chi2", "het_p", "i2", "i2_ci_lo", "i2_ci_hi"))
  }

  participant_count <- sum(wide$tookpart)
  rating_count <- nrow(long)
  for (id in c("p1_abstract_n", "p2_intro_n", "p7_fig5_n_participants", "p10_n_analysed")) {
    add(id, participant_count)
  }
  for (id in c("p1_abstract_obs", "p2_intro_obs", "p7_fig5_n_ratings", "p10_obs")) {
    add(id, rating_count)
  }
  accuracy <- long[long$condition == 3, ]
  add("p4_fig3_n_participants", length(unique(accuracy$id)))
  add("p4_fig3_n_ratings", nrow(accuracy))
  add("p9_began", nrow(wide))
  add("p9_screened_out", sum(is.na(wide$pass_attention1)))
  add("p10_no_ratings", sum(!is.na(wide$pass_attention1) & !wide$tookpart))
  add("p10_n_complete", sum(wide$complete))
  add("p10_min_country_complete", min(table(wide$country[wide$complete])))

  # The paper reports AUC at two fixed grid indices. "All" is the minimum
  # of country means. "Almost all" does not define an order statistic.
  all_countries <- crowd[crowd$n == 10L, ]
  most_countries <- crowd[crowd$n == 15L, ]
  least <- all_countries[which.min(all_countries$auc), ]
  add("p8_crowd_k_all", unique(all_countries$n), method = "closed_form", role = "crowd_grid_index",
      mcse = 0, diagnostics = list(converged = TRUE))
  add("p8_crowd_k_most", unique(most_countries$n), method = "closed_form", role = "crowd_grid_index",
      mcse = 0, diagnostics = list(converged = TRUE))
  add("p8_crowd_auc_all", 100 * least$auc, method = "bootstrap", mcse = 100 * least$mcse,
      diagnostics = list(converged = all(all_countries$iterations == 1000L),
                         bottleneck_country = least$country, iterations = least$iterations))
  add_missing("p8_crowd_auc_most", "nonidentified",
              "The paper does not define a country count for almost all. The count above 90% at k = 15 and all country means are exported in diagnostics.")

  # The contract uses a flat YAML key at indentation two for each target.
  target_lines <- grep("^  [a-z][a-z0-9_]+:$", readLines("intake/targets.yaml"), value = TRUE)
  targets <- sub("^  (.*):$", "\\1", target_lines)
  stopifnot(!anyDuplicated(targets), setequal(names(values), targets))
  row_flow <- list(
    list(stage = "csv", participants = nrow(wide)),
    list(stage = "pass_attention1_missing", participants = sum(is.na(wide$pass_attention1))),
    list(stage = "pass_attention1_observed", participants = sum(!is.na(wide$pass_attention1))),
    list(stage = "pass_attention1_observed_and_no_rating",
         participants = sum(!is.na(wide$pass_attention1) & !wide$tookpart)),
    list(stage = "tookpart", participants = participant_count, ratings = rating_count),
    list(stage = "complete_20", participants = sum(wide$complete)),
    list(stage = "accuracy_ratings", participants = length(unique(accuracy$id)), ratings = nrow(accuracy)),
    list(stage = "fig5_country_models", participants = participant_count, ratings = rating_count)
  )
  row_counts <- aggregate(list(ratings = rep(1L, nrow(long))),
                           long[c("country", "condition")], sum)
  row_counts$participants <- aggregate(list(participants = long$id),
                                        long[c("country", "condition")],
                                        function(ids) length(unique(ids)))$participants
  print(row_counts, row.names = FALSE)
  for (arm in c("prompt", "tips")) {
    print(unlist(models$fig5[[arm]][c("b", "z", "het_chi2", "i2", "i2_ci_lo", "i2_ci_hi")]))
  }
  fig5_country_models <- lapply(models$fig5_country_models, function(fit) {
    fit$b <- as.list(fit$b)
    fit$se <- as.list(fit$se)
    fit
  })
  report <- list(
    anchor_mode = "translated", original_lang = "stata", values = values[targets],
    row_flow = row_flow, warnings = as.list(warnings),
    environment = list(R = as.character(getRversion()), platform = R.version$platform,
                       packages = as.list(versions), rng_kind = as.list(RNGkind()),
                       input_md5 = unname(tools::md5sum("data/raw/CR.csv"))),
    seeds = list(crowd = 3456L),
    diagnostics = list(
      country_by_arm_flow = row_counts,
      complete_by_country = as.list(table(wide$country[wide$complete])),
      kept_with_missing_attention_flag = sum(is.na(wide$pass_attention1) & wide$tookpart),
      kept_with_failed_attention_flag = sum(wide$pass_attention1 == 0 & wide$tookpart, na.rm = TRUE),
      fig3 = models$fig3, fig5 = models$fig5, fig5_country_models = fig5_country_models,
      crowd = list(summary = crowd, countries_above_80_at_10 = sum(all_countries$auc > .80),
                   countries_above_90_at_15 = sum(most_countries$auc > .90),
                   total_countries = nrow(all_countries))
    )
  )
  path <- "results/repro_anchor.json"
  temporary <- tempfile(".repro_anchor-", tmpdir = dirname(path))
  on.exit(unlink(temporary), add = TRUE)
  write_full_precision(report, temporary)
  round_trip <- jsonlite::fromJSON(temporary, simplifyVector = FALSE)$values
  stopifnot(all(vapply(names(values), function(id) {
    isTRUE(all.equal(values[[id]]$value, round_trip[[id]]$value, tolerance = 0))
  }, logical(1))))
  stopifnot(file.rename(temporary, path))
  cat("Exported", length(targets), "targets to", path, "\n")
}

anchor()
