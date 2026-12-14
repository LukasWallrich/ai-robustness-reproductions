# From the study root. Optional arguments are check IDs, in any order.
suppressPackageStartupMessages({
  library(mice)
  library(lme4)
  library(lmerTest)
  library(broom.mixed)
  library(car)
  library(carEx)
})
seed <- 20240927L
set.seed(seed)
schedule <- c("T1-01", "T1-05", "T1-06", "T1-02", "T1-03", "T1-04", "T1-07", "T1-08")
requested <- commandArgs(TRUE)
if (length(requested)) {
  stopifnot(all(requested %in% schedule))
  schedule <- intersect(schedule, requested)
}
sha <- digest::digest(file = "protocol/checks.json", algo = "sha256")
dir.create("results/tier1", recursive = TRUE, showWarnings = FALSE)
save_check <- function(id, result = NULL) {
  out <- c(list(id = id, execution_status = if (is.null(result)) "pending" else "complete",
                checks_sha256 = sha, seed = seed), result)
  path <- file.path("results/tier1", paste0(id, ".json"))
  tmp <- tempfile(tmpdir = dirname(path))
  jsonlite::write_json(out, tmp, pretty = TRUE, digits = NA, auto_unbox = TRUE, null = "null")
  stopifnot(file.rename(tmp, path))
}
for (id in schedule) save_check(id)

mi <- readRDS("data/raw/data_social_status_AI_schenk_mueller_keiser_MI.rds")
stopifnot(mi$m == 10)
read_slice <- function(i) {
  d <- mice::complete(mi, i)
  stopifnot(nrow(d) == 3468, length(unique(d$rowid)) == 578, sum(d$ent_ai) == 1262,
            all(table(d$rowid, d$vignette_order) == 1), setequal(d$vignette_order, 1:6),
            nrow(unique(d[c("rowid", "deck_nr")])) == 578)
  d$profile <- with(d, factor(paste(situation, entity, ant_gender, status_high,
                                    outcome_neg, transp_yes, bias_yes, sep = "_")))
  d
}
obs <- read_slice(0)
slices <- lapply(seq_len(mi$m), read_slice)
ai <- function(data) lapply(data, function(d) d[d$ent_ai == 1, ])
sets <- list(M1 = slices, M2 = ai(slices))
m1 <- acceptance ~ ent_hum + ent_cp + agent_male + serialnr + status_high +
  outcome_neg + transp_yes + bias_yes + sit_med + sit_job + gender_male + gender_other +
  education_years + age + hhincome + country_ger + country_swiaut + vignette_order + (1 | rowid)
models <- list(M1 = m1, M2 = update(m1, . ~ . - ent_hum - ent_cp))
no_controls <- function(f) update(f, . ~ . - gender_male - gender_other - education_years -
                                  age - hhincome - country_ger - country_swiaut)
source("analysis/03_tier1/common.R")
# Refit both anchors once per invocation and share unchanged fits across checks.
anchors <- Map(mixed, models, sets)
stopifnot(all(vapply(anchors, function(a) a$pass, TRUE)))
human <- contrast(anchors$M1, c(ent_hum = 1))
status <- contrast(anchors$M2, c(status_high = 1))
for (id in schedule) {
  message("Running ", id)
  source(file.path("analysis/03_tier1", paste0(id, ".R")))
  result <- run_check()
  result$anchor_diagnostics <- lapply(anchors, function(a) a$diagnostics)
  save_check(id, result)
  message("Saved ", id)
}
