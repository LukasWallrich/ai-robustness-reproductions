# Bianchi, Giorcelli and Martino (2023), CC BY 4.0 Zenodo replication package.
# R translation of the statistical commands behind the declared anchor targets.
library(data.table)
options(warn = 1)
source("analysis/01_anchor/stata.R")

pipeline <- jsonlite::fromJSON("state/pipeline.json")
lock <- jsonlite::fromJSON("env/renv.lock")
versions <- vapply(c("data.table", "fixest", "haven", "jsonlite"), function(pkg) {
    actual <- as.character(utils::packageVersion(pkg))
    stopifnot(identical(actual, lock$Packages[[pkg]]$Version))
    actual
}, character(1))
stopifnot(identical(as.character(getRversion()), lock$R$Version),
          identical(pipeline$translated, TRUE), identical(pipeline$original_lang, "stata"))
print(sessionInfo())

banks <- load_dta("balance_sheets")
asc <- load_dta("census_asc")
census <- load_dta("census_8mila")
maps <- load_dta("data_maps")
trends <- c("alt_year", "rural_year", "pop_year")
census_pre_terms <- var_range(census, "layer1_matched_bomb_1951", "layer1_matched_bomb_1981")
census_post_terms <- var_range(census, "layer1_matched_bomb_2001", "layer1_matched_bomb_2011")
census_events <- c(census_pre_terms, census_post_terms)
census_fes <- c("region_year", "pro_com", trends)
pre_census_fes <- c("region_year", "pro_com", "year", trends)
labour_outcomes <- c("attivi_f", "occupati_f", "attivi_m", "occupati_m",
                     "diff_m_f_attivi", "diff_m_f_occupati")

# figure_2.do lines 4–21. Counts from the mapped classes as labelled in Figure 2(b).
maps[, circle2 := circle]
maps[circle %in% c(4, 5), circle2 := -1]
group_counts <- list(adjacent = maps[circle2 == 2, uniqueN(`_ID`)],
                     distant = maps[circle2 == 3, uniqueN(`_ID`)])
census_municipalities <- list(
    adjacent = census[layer1_matched_bomb == 1, uniqueN(pro_com)],
    distant = census[layer1_matched_nobomb == 1, uniqueN(pro_com)])
record_flow("figure_2b", nrow(maps), sum(unlist(group_counts)), "map classes 2 and 3")

# table_2.do lines 5–42. Journal Table 3, balance-sheet columns.
bs_trend <- pre_reform(banks, "table_2_balance")
bs_trend <- drop_capital(bs_trend, "table_2_balance")
bs_trend[, linear := year - 1990]
bs_trend[, layer1_match_linear := layer1_matched_bomb * linear]
bs_trend <- keep_matched(bs_trend, "table_2_balance", 2007)
budget_outcomes <- c("rev_tributi_tot_cap", "rev_trasferimenti_tot_cap", "rev_tot_cap", "spe_tot_cap")
bs_pre_events <- paste0("layer1_matched_bomb_", c(1990, 1991))
for (y in budget_outcomes) {
    id <- paste("table_2", "linear", y, sep = "/")
    fit <- reghdfe(id, bs_trend, y, "layer1_match_linear", census_fes)
    last_bs_summary <- fit$summary
}
for (y in budget_outcomes) {
    id <- paste("table_2", "nonlinear", y, sep = "/")
    fit <- reghdfe(id, bs_trend, y, bs_pre_events, census_fes)
    fits[[id]]$testparm <- testparm(fit, bs_pre_events)
    fits[[id]]$outreg2_reused_summary <- last_bs_summary
}

# table_2.do lines 45–79. The nonlinear outreg2 reuses the last linear loop's locals.
census_trend <- pre_reform(census, "table_2_census")
census_trend <- drop_capital(census_trend, "table_2_census")
census_trend[, linear := year - 1951]
census_trend[, layer1_match_linear := layer1_matched_bomb * linear]
census_trend <- keep_matched(census_trend, "table_2_census")
linear <- nonlinear <- list()
for (y in labour_outcomes) {
    id <- paste("table_2", "linear", y, sep = "/")
    linear[[y]] <- reghdfe(id, census_trend, y, "layer1_match_linear", pre_census_fes)
}
for (y in labour_outcomes) {
    id <- paste("table_2", "nonlinear", y, sep = "/")
    fit <- reghdfe(id, census_trend, y, census_pre_terms, pre_census_fes)
    fit$testparm <- testparm(fit, census_pre_terms)
    fits[[id]]$testparm <- fit$testparm
    fits[[id]]$outreg2_reused_summary <- linear[["diff_m_f_occupati"]]$summary
    nonlinear[[y]] <- fit
}

# figure_3.do lines 4–148. Event coefficients, regsave 90% intervals and base row.
plot_event <- function(fit, terms, years, base_year, level = .90) {
    points <- Map(function(term, year) {
        c(list(year = year), contrast(fit, term, level, zero_as_missing = TRUE))
    }, terms, years)
    points <- c(unname(points), list(list(year = base_year, b = 0, se = NA_real_,
                                   ci_lo = NA_real_, ci_hi = NA_real_)))
    points[order(vapply(points, function(point) point$year, numeric(1)))]
}

event_years <- c(1951, 1961, 1971, 1981, 2001, 2011)
census_noncapital <- drop_capital(census, "figure_3")
census_did <- keep_matched(census_noncapital, "figure_3")
f3 <- list()
for (y in labour_outcomes[c(1, 2, 5, 6, 3, 4)]) {
    id <- paste("figure_3", y, sep = "/")
    f3[[y]] <- reghdfe(id, census_did, y, census_events, census_fes)
    fits[[id]]$plot <- plot_event(f3[[y]], census_events, event_years, 1991)
}

# table_5.do lines 5–69. Both region-year and province-year columns.
bs <- drop_capital(banks, "table_5_balance")
bs <- keep_matched(bs, "table_5_balance", 2010)
c5 <- drop_capital(asc, "table_5_census")
c5 <- keep_matched(c5, "table_5_census")
bs_controls <- c("layer1_matched_bomb", "popolazione_residente", "rural", "superficie_ha", "litorale")
t5_outcomes <- list(
    A = c(budget_outcomes, "deficit_cap"),
    B = c("iscritti_nido_2", "ihs_iscritti", "share_iscritti_2", "iscritti_2_cap",
          "sotto_3_cap", "tra_4_5_cap", "tra_4_9_cap", "pop_straniera"),
    C = c("have_infraction", "share_spe_servizi", "rev_gestione_addetto", "have_econ_dev",
          "have_asilo", "share_asilo", "strutture_asilo"))
t5 <- list()
for (panel in names(t5_outcomes)) {
    for (y in t5_outcomes[[panel]]) {
        t5[[y]] <- list()
        for (geography in c("region_year", "province_year")) {
            id <- paste("table_5", panel, y, geography, sep = "/")
            fit <- switch(panel,
                A = reghdfe(id, bs, y, "layer1_match_post", c(geography, "pro_com", "year", trends)),
                B = reghdfe(id, c5, y, "layer1_match_post", c(geography, "pro_com", "year")),
                C = reghdfe(id, bs, y, bs_controls, c(geography, "year")))
            t5[[y]][[geography]] <- fit
        }
    }
}
for (geography in c("region_year", "province_year")) {
    reghdfe(paste("table_5/private", geography, sep = "/"), c5, "iscritti_nido_privato_2",
            c("layer1_matched_bomb", "pop_residente", "rural", "litorale", "superficie_census"),
            c(geography, "year"))
}

# table_a7.do lines 5–28. The province column carries the region sample's summary.
a7 <- keep_matched(drop_capital(banks, "table_a7"), "table_a7", 2010)
a7_outcomes <- c("share_gestione", "share_giustizia", "share_polizia", "share_istruzione",
                 "share_cultura", "share_sport", "share_turismo", "share_trasporti",
                 "share_ambiente", "share_sociale", "share_sviluppo")
a7_region <- list()
for (y in a7_outcomes) {
    a7_region[[y]] <- reghdfe(paste("table_a7", y, "region_year", sep = "/"), a7,
                             y, bs_controls, c("region_year", "year"))
    id <- paste("table_a7", y, "province_year", sep = "/")
    reghdfe(id, a7, y, bs_controls, c("province_year", "year"))
    fits[[id]]$outreg2_reused_summary <- a7_region[[y]]$summary
}

# figure_a3.do lines 4–64. Drop 1992 from the regressors, retain it in the sample.
a3 <- keep_matched(drop_capital(banks, "figure_a3"), "figure_a3", 2010)
a3_terms <- c(bs_pre_events, var_range(banks, "layer1_matched_bomb_1993", "layer1_matched_bomb_2010"))
f_a3 <- list()
for (y in budget_outcomes[1:2]) {
    id <- paste("figure_a3", y, sep = "/")
    f_a3[[y]] <- reghdfe(id, a3, y, a3_terms, pre_census_fes)
    fits[[id]]$plot <- plot_event(f_a3[[y]], a3_terms, c(1990:1991, 1993:2010), 1992)
}

# figure_a4.do lines 6–362 and 371–728. xtile, within-city min, year products, lincomest.
# lincomest displays 90%; the next parmest call writes the plotted min95/max95.
tile_groups <- c(med = "above_median_proprieta", ter = "top_tert_proprieta",
                 qua = "top_quart_proprieta")
make_group_terms <- function(d, moderator) {
    bins <- c(med = 10L, ter = 3L, qua = 4L)
    thresholds <- c(med = 5L, ter = 2L, qua = 3L)
    d <- copy(d)
    cutoffs <- list()
    for (g in names(tile_groups)) {
        group <- tile_groups[[g]]
        tiles <- top_tiles(d, moderator, bins[[g]], thresholds[[g]])
        d[, (group) := tiles$top]
        cutoffs[[g]] <- tiles$cutoffs
    }
    for (g in names(tile_groups)) {
        group <- d[[tile_groups[[g]]]]
        d[, (paste0("layer1_post_", g, "_propr")) := layer1_match_post * group]
        d[, (paste0(g, "_propr_post")) := group * post]
    }
    d[, (var_range(d, "layer1_matched_bomb_1951", "layer1_matched_bomb_2011")) := NULL]
    years <- seq.int(1951, 2011, by = 10)
    for (i in seq_along(years)) {
        yd <- d[[paste0("yd", i)]]
        yy <- sprintf("%02d", years[i] %% 100)
        base <- d$layer1_matched_bomb * yd
        d[, (paste0("layer1_matched_bomb_", yy)) := base]
        for (g in names(tile_groups)) {
            group <- tile_groups[[g]]
            d[, (paste0("layer1_matched_bomb_", g, "_", yy)) := base * get(group)]
            d[, (paste0(group, "_", years[i])) := yd * get(group)]
        }
    }
    list(d = d, cutoffs = cutoffs)
}
yy <- sprintf("%02d", event_years %% 100)
base_terms <- paste0("layer1_matched_bomb_", yy)
f_a4 <- list()
moderator_cutoffs <- list()
for (moderator in c("giovani_con_figli", "govani_monogenitori")) {
    id <- paste("figure_a4", moderator, sep = "/")
    a4 <- make_group_terms(drop_capital(census, id), moderator)
    moderator_cutoffs[[moderator]] <- a4$cutoffs
    d <- keep_matched(a4$d, id)
    for (g in c("qua", "ter", "med")) {
        model_id <- paste(id, g, sep = "/")
        interactions <- paste0("layer1_matched_bomb_", g, "_", yy)
        group_terms <- paste0(tile_groups[[g]], "_", event_years)
        fit <- reghdfe(model_id, d, "attivi_f", c(interactions, base_terms, group_terms), census_fes)
        top <- Map(function(base, interaction, year) {
            c(list(year = year, plot_x = year + .3), contrast(fit, c(base, interaction), .95))
        }, base_terms, interactions, event_years)
        bottom <- Map(function(base, year) {
            c(list(year = year, plot_x = year), contrast(fit, base, .95))
        }, base_terms, event_years)
        reference <- list(year = 1991, plot_x = 1991, b = 0, ci_lo = 0, ci_hi = 0)
        top_reference <- modifyList(reference, list(plot_x = 1991.3))
        fits[[model_id]]$plot <- list(level = .95,
                                     bottom = append(unname(bottom), list(reference), after = 4),
                                     top = append(unname(top), list(top_reference), after = 4))
        f_a4[[model_id]] <- setNames(top, event_years)
    }
}

# figure_a6.do lines 6–77, 82–200 and 207–325. Both subgroup blocks use
# above_median_proprieta==1 and the first repeats region_year and pro_com in absorb().
a6 <- keep_matched(drop_capital(census, "figure_a6"), "figure_a6")
f_a6 <- list()
for (y in c("cap_attivi_f", "cap_occupati_f")) {
    id <- paste("figure_a6", y, sep = "/")
    f_a6[[y]] <- reghdfe(id, a6, y, census_events, census_fes)
    fits[[id]]$plot <- plot_event(f_a6[[y]], census_events, event_years, 1991)
}
for (moderator in c("giovani_con_figli", "govani_monogenitori")) {
    id <- paste("figure_a6", moderator, sep = "/")
    a6_group <- make_group_terms(drop_capital(census, id), moderator)
    d <- keep_matched(a6_group$d, id)
    d <- keep_rows(d, d$above_median_proprieta == 1L, id, "above_median_proprieta==1")
    absorb <- if (moderator == "giovani_con_figli") {
        c("region_year", "pro_com", "region_year", "pro_com", trends)
    } else census_fes
    for (y in c("cap_attivi_f", "cap_occupati_f")) {
        model_id <- paste(id, y, sep = "/")
        fit <- reghdfe(model_id, d, y, base_terms, absorb)
        fits[[model_id]]$plot <- plot_event(fit, base_terms, event_years, 1991)
    }
}

source("analysis/01_anchor/export.R")
