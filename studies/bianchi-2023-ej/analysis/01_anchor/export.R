# Select results by the registered target IDs and derive prose quantities.
target_lines <- grep("^  [[:alnum:]_]+:$", readLines("intake/targets.yaml"), value = TRUE)
ids <- sub("^  (.*):$", "\\1", target_lines)
stopifnot(length(ids) > 0L, !anyDuplicated(ids))
values <- list()
put <- function(id, value, source, ...) {
    stopifnot(id %in% ids, is.null(values[[id]]), is.numeric(value), length(value) == 1L)
    if (!is.finite(value)) stop("Non-finite result for ", id)
    values[[id]] <<- list(value = unname(value), method = "closed_form", source = source, ...)
}
put_null <- function(id, code, cause) {
    stopifnot(id %in% ids, is.null(values[[id]]))
    values[[id]] <<- list(value = NULL, cause_code = code, cause = cause)
}
percentage <- function(b, mean) 100 * b / mean

t5_alias <- c(revlocaltax = "rev_tributi_tot_cap", revtransfers = "rev_trasferimenti_tot_cap",
              pupils = "iscritti_nido_2", ihstpupils = "ihs_iscritti",
              sharebelow3nursery = "share_iscritti_2", sharepopnursery = "iscritti_2_cap",
              localservices = "share_spe_servizi", localdev = "have_econ_dev",
              hasnursery = "have_asilo", nurseryspend = "share_asilo", publicnursery = "strutture_asilo")
t5_term <- setNames(rep(c("layer1_match_post", "layer1_matched_bomb"), c(6, 5)), names(t5_alias))
t5_effect <- function(label, geography = "region_year") {
    fit <- t5[[t5_alias[[label]]]][[geography]]
    fit$b[[t5_term[[label]]]]
}
t5_mean <- function(label) {
    summary <- t5[[t5_alias[[label]]]]$region_year$summary
    if (t5_term[[label]] == "layer1_match_post") summary$pre_mean else summary$mean
}
for (id in grep("^t5_", ids, value = TRUE)) {
    fields <- strsplit(id, "_", fixed = TRUE)[[1]]
    label <- fields[2L]
    if (length(fields) == 3L) {
        put(id, t5_mean(label), "Table 5 region-year estimation sample (pre-LPT in panel B)")
    } else {
        geography <- c(ry = "region_year", py = "province_year")[[fields[3L]]]
        fit <- t5[[t5_alias[[label]]]][[geography]]
        var <- t5_term[[label]]
        value <- switch(fields[4L], b = fit$b[[var]], se = fit$se[[var]], n = fit$n)
        put(id, value, "table_5.do", outcome = t5_alias[[label]], geography = geography)
    }
}

put("txt_p15_n_adjacent", group_counts$adjacent, "figure_2.do, mapped circle2 class 2")
put("txt_p15_n_distant", group_counts$distant, "figure_2.do, mapped circle2 class 3")

for (page in c(22L, 23L)) {
    put(paste0("txt_p", page, "_hasnursery_pp"), 100 * t5_effect("hasnursery"), "Table 5 panel C")
    put(paste0("txt_p", page, "_hasnursery_pct"),
        percentage(t5_effect("hasnursery"), t5_mean("hasnursery")), "Table 5 panel C")
}
put("txt_p22_localservices_pp", t5_effect("localservices"), "Table 5 panel C")
put("txt_p22_localdev_pp", 100 * t5_effect("localdev"), "Table 5 panel C")
put("txt_p22_localdev_pct", percentage(t5_effect("localdev"), t5_mean("localdev")), "Table 5 panel C")
for (label in c("nurseryspend", "publicnursery", "pupils", "sharebelow3nursery", "sharepopnursery")) {
    pages <- switch(label, pupils = c(3, 23, 33), nurseryspend = c(3, 23),
                    publicnursery = c(3, 23), 23)
    for (page in pages) {
        put(paste0("txt_p", page, "_", label, "_pct"), percentage(t5_effect(label), t5_mean(label)),
            "Table 5 region-year coefficient divided by the corresponding outcome mean")
    }
}
for (label in c("publicnursery", "pupils", "ihstpupils")) {
    put(paste0("txt_p23_", label, "_b"), t5_effect(label), "Table 5 region-year coefficient")
}
for (label in c("sharebelow3nursery", "sharepopnursery")) {
    put(paste0("txt_p23_", label, "_pp"), t5_effect(label), "Table 5 panel B")
}

for (label in c("womenlf", "empwomen", "gapemp")) {
    y <- c(womenlf = "attivi_f", empwomen = "occupati_f", gapemp = "diff_m_f_occupati")[[label]]
    test <- nonlinear[[y]]$testparm
    put(paste0("t3_", label, "_F"), test$f, "table_2.do lines 68–78",
        df_num = test$df_num, df_den = test$df_den)
    put(paste0("t3_", label, "_p"), test$p, "table_2.do lines 68–78")
}
put("t3_census_n", nonlinear$attivi_f$n, "table_2.do lines 68–78")
pre_mean_women <- linear$attivi_f$summary$mean
pre_mean_men <- linear$attivi_m$summary$mean
prelinear <- linear$attivi_f$b[["layer1_match_linear"]]
put("txt_p15_womenlf_prelinear_b", prelinear, "table_2.do lines 49–65")
put("txt_p15_womenlf_prelinear_pct", percentage(prelinear, pre_mean_women), "Journal Table 3 panel A")
pre_max <- max(abs(f3$attivi_f$b[census_pre_terms]))
put("txt_p15_womenlf_prenonlinear_max_b", pre_max, "Largest absolute pre-LPT coefficient in Figure 3(a)")
put("txt_p15_womenlf_prenonlinear_max_pct", percentage(pre_max, pre_mean_women),
    "Figure 3(a) and Journal Table 3 panel A")

top <- f_a4[["figure_a4/giovani_con_figli/qua"]]
rate_mean <- f_a6$cap_occupati_f$summary$mean
for (year in c(2001, 2011)) {
    term <- paste0("layer1_matched_bomb_", year)
    b <- f3$attivi_f$b[[term]]
    put(paste0("txt_p24_womenlf_", year, "_b"), b, "Figure 3(a)")
    put(paste0("txt_p24_womenlf_", year, "_pct"), percentage(b, pre_mean_women),
        "Figure 3(a) and journal Table 3 panel A")
    b <- top[[as.character(year)]]$b
    put(paste0("txt_p24_womenlf_topq_", year, "_b"), b, "Figure A4(c) top-quartile contrast")
    put(paste0("txt_p24_womenlf_topq_", year, "_pct"), percentage(b, pre_mean_women),
        "Figure A4(c) and pooled pre-LPT mean from journal Table 3 panel A")
    b <- f_a6$cap_occupati_f$b[[term]]
    put(paste0("txt_p25_shareempwomen_", year, "_pp"), b, "Figure A6(b)")
    put(paste0("txt_p25_shareempwomen_", year, "_pct"), percentage(b, rate_mean),
        "Figure A6(b), using the mean of its estimation sample")
}

men_post <- f3$attivi_m$b[census_post_terms]
put("txt_p24_menlf_post_b", mean(men_post), "Equal-year mean of the two Figure 3(c) post-LPT coefficients")
put("txt_p24_menlf_post_pct", percentage(mean(men_post), pre_mean_men),
    "Equal-year mean of the Figure 3(c) post-LPT coefficients over the journal Table 3 pre-LPT mean")
put("txt_p3_womenlf_upto_pct", percentage(max(top[["2001"]]$b, top[["2011"]]$b), pre_mean_women),
    "Maximum of the two post-LPT Figure A4(c) contrasts over the journal Table 3 pre-LPT mean")
put_null("txt_p33_femaleemp_upto_pct", "source_unavailable",
         "Journal p. 1770 describes female employment, but the up-to-20% result in Figure A4 and the Introduction uses the number of women in the labour force. The release contains no corresponding top-quartile employment estimate.")
for (label in c("revlocaltax", "revtransfers")) {
    post <- f_a3[[t5_alias[[label]]]]$b[a3_terms[-c(1L, 2L)]]
    put(paste0("txt_p18_", label, "_eur"), mean(post),
        "Unweighted mean of 1993–2010 yearly coefficients in Figure A3")
}
a7_standardized <- vapply(a7_region[c("share_sociale", "share_istruzione", "share_polizia")],
                          function(fit) fit$b[["layer1_matched_bomb"]] / fit$summary$sd, numeric(1))
put("txt_p21_welfare_education_police_lo_sd", min(a7_standardized),
    "Minimum of region-year coefficient/estimation-sample SD for social, education and police spending in Table A7")
put("txt_p21_welfare_education_police_hi_sd", max(a7_standardized),
    "Maximum of region-year coefficient/estimation-sample SD for social, education and police spending in Table A7")

restricted_ids <- c("t1_inps_newentry_n", "t1_inps_reentry_n", "txt_p29_newentry_2528_pct",
                    paste0("txt_p31_", c("reentry_3040_lo_pct", "reentry_3040_hi_pct",
                    "wage_lo_eur", "wage_hi_eur", "wage_lo_pct", "wage_hi_pct", "days_pct", "outprov_pct")))
stopifnot(!file.exists("data/raw/social_security.dta"))
exemption <- paste(
    "Bianchi, Giorcelli and Martino (2023), The Economic Journal 133(653), p. 1738",
    "(https://doi.org/10.1093/ej/uead022): “The authors were granted an exemption to publish parts",
    "of their data because access to these data is restricted.” Replication README p. 4, item 10:",
    "“The data is confidential, is not available online, and cannot be redistributed for replication",
    "purposes.” The do-files require social_security.dta."
)
for (id in restricted_ids) put_null(id, "restricted_data", exemption)

remaining <- setdiff(ids, names(values))
for (id in remaining) put_null(id, "pending", "Target has no completed anchor mapping.")
warn <- c(notes,
          "Figure 2(b) and the released census flags each identify 1,057 control municipalities. The article states 1,058.",
          "Figure A4 calls lincomest at 90%, then plots the 95% limits saved by parmest.",
          "The published Table 5 nursery-pupil standard errors differ from the deposited Stata workbook in both geography specifications.",
          "Table 5 does not code its mean column. The export reconstructs it within the region-year estimation samples from the paper's pre-LPT descriptions for panel B and the available post-LPT period for panel C.",
          "Prose summaries of figures and percentages use the documented source mappings and may not use the authors' unstated reporting arithmetic.")
diagnostics <- list(fits = fits, geographic_counts = list(map = group_counts, census = census_municipalities),
                    xtile_cutoffs = moderator_cutoffs, welfare_education_police_sd = as.list(a7_standardized))
result <- list(anchor_mode = "translated", original_lang = "stata", values = values[ids],
               row_flow = flow, warnings = as.list(warn), diagnostics = diagnostics,
               seed = NULL, seeds = list(), environment = list(
                   R = as.character(getRversion()), platform = R.version$platform,
                   BLAS = extSoftVersion()[["BLAS"]], packages = as.list(versions),
                   lock_md5 = unname(tools::md5sum("env/renv.lock"))))
temporary <- tempfile(pattern = ".anchor-", tmpdir = "results")
jsonlite::write_json(result, temporary, auto_unbox = TRUE, digits = 17, pretty = TRUE,
                     null = "null", na = "null")
stopifnot(file.rename(temporary, "results/repro_anchor.json"))
cat(sprintf("Exported %d targets (%d restricted, %d pending).\n",
            length(ids), length(restricted_ids), length(remaining)))
