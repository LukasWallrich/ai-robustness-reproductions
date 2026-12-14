# Keep the independent recode fixed downstream of completion.
suppressPackageStartupMessages({
  library(mice)
  library(lme4)
  library(broom.mixed)
  library(car)
  library(carEx)
})
source("analysis/03_tier1/common.R")
# Reuse just the recode's constants, variable constructors and formulas,
# without reading checkpoints or executing its main analysis.
use <- c("PRIMARY_SEED", "MI_M", "MI_MAXIT", "RAW_RDS_PATH", "prep_base_data",
         "add_analysis_vars", "build_mi_spec", "FORMULA_M1", "FORMULA_M2")
for (expr in parse("analysis/02_recode/recode.R")) {
  if (is.call(expr) && identical(expr[[1]], as.name("<-")) && is.symbol(expr[[2]]) &&
      as.character(expr[[2]]) %in% use) eval(expr)
}
raw <- readRDS(RAW_RDS_PATH)
base <- prep_base_data(raw)
spec <- build_mi_spec(base)
independent <- mice(spec$data, m = MI_M, maxit = MI_MAXIT, seed = PRIMARY_SEED,
                    method = spec$method, predictorMatrix = spec$predictorMatrix, printFlag = FALSE)
# Original script, lines 59-74. Use the actual pre-transformation imputations,
# then send the same raw columns through the recode's factor construction.
init <- mice(raw, maxit = 0, printFlag = FALSE)
meth <- init$method
meth[c("status_high", "outcome_neg", "transp_yes", "bias_yes")] <- "logreg"
meth[c("country_rec", "situation", "entity", "ant_gender")] <- "polyreg"
set.seed(20)
native <- mice(raw, method = meth, maxit = 10, predictorMatrix = init$predictorMatrix,
               m = 10, printFlag = FALSE)

refit <- function(imp) {
  data <- lapply(seq_len(imp$m), function(i) {
    d <- prep_base_data(mice::complete(imp, i))
    stopifnot(identical(d$rowid, base$rowid))
    for (k in names(spec$data)) {
      observed <- !is.na(base[[k]])
      stopifnot(all(d[[k]][observed] == base[[k]][observed]))
    }
    add_analysis_vars(d)
  })
  m1 <- lapply(data, function(d) lme4::lmer(FORMULA_M1, data = d, REML = TRUE))
  m2 <- lapply(data, function(d) lme4::lmer(FORMULA_M2, data = d[d$entity == "E2", ], REML = TRUE))
  stopifnot(all(vapply(c(m1, m2), function(f) fit_gate(f)$pass, TRUE)))
  lhs <- car::linearHypothesis(mice::as.mira(m2), "ant_genderA2 = ant_genderA1")
  term <- function(fits, L) contrast(list(fits = fits, pass = TRUE), L)
  terms <- list(t3_m1_cp = term(m1, c(entityE1 = 1)), t3_m1_human = term(m1, c(entityE3 = 1)),
                t3_m1_male = term(m1, c(ant_genderA2 = 1)), t3_m1_functional = term(m1, c(ant_genderA1 = 1)),
                t3_m2_male = term(m2, c(ant_genderA2 = 1)), t3_m2_functional = term(m2, c(ant_genderA1 = 1)),
                t3_m2_orgstatus = term(m2, c(status_high1 = 1)))
  vals <- list()
  for (id in names(terms)) {
    vals[[paste0(id, "_b")]] <- terms[[id]]$estimate
    vals[[paste0(id, "_se")]] <- terms[[id]]$se
  }
  vals$t3_m1_human_p <- terms$t3_m1_human$p
  vals$t3_m2_orgstatus_p <- terms$t3_m2_orgstatus$p
  vals$txt_p14_human_b <- vals$t3_m1_human_b
  vals$txt_p17_m2_orgstatus_b <- vals$t3_m2_orgstatus_b
  vals$txt_p14_framing_eq_f <- lhs$F
  vals$txt_p14_framing_eq_p <- lhs[["Pr(>F)"]]
  list(targets = vals, terms = terms, male_minus_serial = term(m2, c(ant_genderA2 = 1, ant_genderA1 = -1)),
       numerator_df = lhs[["num df"]], denominator_df = lhs[["den df"]])
}
out <- list(recode_inputs = refit(independent), native_inputs = refit(native))
cat(jsonlite::toJSON(out, digits = I(17), auto_unbox = TRUE))
