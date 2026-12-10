# One group per paper comparison, with the exact OSF model object stem.
group <- function(table, model, outcomes, duplicate_bf = character(), moderator = "") {
  list(table = table, model = model, outcomes = outcomes,
       duplicate_bf = duplicate_bf, moderator = moderator)
}
threat <- c(bias = "ZBECUT", belong = "ZBelongr", negaff = "ZNegEmot", perf = "ZGPEr")
single <- c(incl = "ZWhites_Included", wval = "ZWhites_Valued",
            mval = "ZMinorities_Valued", gdval = "ZGD_Valued")
groups <- list(
  s1 = list(),
  s2 = list(group("t1", "IdentityThreat", threat, "s2_threat_bf01_text")),
  s3 = list(group("t2", "IdentityThreat", threat, "s3_threat_bf01_text")),
  s4 = list(group("t3", "IdentityThreat", threat, "s4_threat_bf01_text"),
            group("t3", "WI", single["incl"], "s4_incl_bf01_text"),
            group("t3", "WDV", single["wval"]), group("t3", "MDV", single["mval"])),
  s5 = list(group("t5", "IdentityThreat_CBMC", threat, "s5_threat_bf01_text"),
            group("t5", "WhitesIncluded_CBMC", single["incl"]),
            group("t5", "WhitesValued_CBMC", single["wval"]),
            group("t5", "MinoritiesValued_CBMC", single["mval"])),
  s6 = list(group("t8", "IdentityThreat_MCEMC", threat, "s6_threat_bf01_text"),
            group("ts36", "IdentityThreat_CBMC", threat)),
  meta = list(group("t9", "IdentityThreat_CBMC", threat, "meta_threat_bf01_text"),
              group("t9", "WhitesIncluded_CBMC", single["incl"], "meta_incl_bf01_text"),
              group("t9", "WhitesValued_CBMC", single["wval"]),
              group("t9", "MinoritiesValued_CBMC", single["mval"]),
              group("t9", "GDValued_CBMC", single["gdval"]),
              group("t10_ethid", "IdentityThreat_CBMCxLEI", threat, moderator = "ZLEI"),
              group("t10_ntb", "IdentityThreat_CBMCxNTB", threat, moderator = "ZNTB"),
              group("t10_pol", "IdentityThreat_CBMCxConservative", threat,
                    moderator = "ZConservatism"),
              group("t10_cow", "IdentityThreat_CBMCxCoworkerRace", threat,
                    moderator = "CoworkerRace.f"))
)

bf_ids <- function(g) {
  stem <- if (length(g$outcomes) == 1L) names(g$outcomes) else
    if (startsWith(g$table, "t10_")) NULL else "threat"
  c(paste(c(g$table, stem, "bf01"), collapse = "_"), g$duplicate_bf)
}

fit_name <- function(g, hypothesis) paste0(g$model, "_H", hypothesis, "_Model")
