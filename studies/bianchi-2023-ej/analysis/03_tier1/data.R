library(data.table)
library(fixest)
source("analysis/01_anchor/stata.R", local = TRUE)
setDTthreads(1)
setFixest_nthreads(1)
setFixest_notes(FALSE)
seed <- 20261208L
set.seed(seed)
trends <- c("alt_year", "rural_year", "pop_year")
arm <- "layer1_matched_bomb"
post_arm <- "layer1_match_post"
pair <- "pro_com_bombed_layer_match"
years <- c(1951, 1961, 1971, 1981, 2001, 2011)
events <- paste0(arm, "_", years)
city_fe <- c("region_year", "pro_com", trends)
nursery_fe <- c("region_year", "pro_com", "year")
budget_fe <- c("region_year", "year")
size_x <- c(arm, "popolazione_residente", "rural", "superficie_ha", "litorale")
baseline_x <- c(arm, "pop91", "rural", "area91", "litorale")
repair_x <- c(arm, "pop_repaired", "rural", "area_repaired", "litorale")
outcomes <- list(A = c(tax = "rev_tributi_tot_cap", transfers = "rev_trasferimenti_tot_cap"),
    B = c(pupils = "iscritti_nido_2", share_below3 = "share_iscritti_2", share_pop = "iscritti_2_cap", ihst = "ihs_iscritti"),
    C = c(has_nursery = "have_asilo", nursery_spend = "share_asilo", public_nursery = "strutture_asilo",
          local_services = "share_spe_servizi", local_dev = "have_econ_dev"),
    L = c(lf = "attivi_f", emp = "occupati_f", gap_lf = "diff_m_f_attivi", gap_emp = "diff_m_f_occupati"))
raw_counts <- sample_counts <- list()
load_panel <- function(file) {
    d <- as.data.table(haven::read_dta(file.path("data/raw", paste0(file, ".dta"))))
    d[, source_file := file]
    d[, sample_arm := fcase(layer1_matched_bomb == 1, "treated", layer1_matched_nobomb == 1, "control", default = "outside")]
    raw_counts[[file]] <<- d[, .(read = .N), by = .(sample_arm, year)]
    d <- d[is.na(capoluogo) | capoluogo != 1]
    if (file == "census_8mila") {
        for (k in c(2,3,4)) d[, (paste0("top", k)) := top_tiles(d, "giovani_con_figli", k, k-1)$top]
    }
    d <- d[sample_arm != "outside"]
    if (file == "balance_sheets") d <- d[year <= 2010]
    sample_counts[[file]] <<- d[, .(after_rules = .N), by = .(sample_arm, year)]
    d[, seed_id := fifelse(is.na(pro_com_bombed_layer_match), -as.numeric(pro_com)-1,
                          2 * as.numeric(pro_com_bombed_layer_match) + layer1_matched_bomb)]
    d[, pair_year := .GRP, by = .(pro_com_bombed_layer_match, year)]
    d[is.na(pro_com_bombed_layer_match), pair_year := NA_integer_]
    d
}
bs <- load_panel("balance_sheets")
asc <- load_panel("census_asc")
c8 <- load_panel("census_8mila")
join_city <- function(d, lookup) {
    stopifnot(!anyDuplicated(lookup$pro_com))
    fields <- setdiff(names(lookup), "pro_com")
    d[lookup, on = "pro_com", (fields) := mget(paste0("i.", fields))]
}
base <- asc[year == 1991, .(pro_com, pop91 = pop_residente, area91 = superficie_census,
                             pupils91 = iscritti_nido_2, has_pupils91 = as.integer(iscritti_nido_2 > 0))]
geo <- unique(c8[, .(pro_com, lat, lng, layer1_matched_layer1)])
for (d in list(bs, asc, c8)) join_city(d, base)
for (d in list(bs, asc)) join_city(d, geo)
join_city(bs, bs[year %in% 1990:1992, .(spending_pre = mean(spe_tot_cap, na.rm = TRUE)), by = pro_com])
bs[, bad_pop := popolazione_residente <= 0 | popolazione_residente > 3000000]
bs[, bad_area := superficie_ha <= 0 | superficie_ha > 200000]
repair <- function(value, year, bad) {
    bad <- which(bad)
    if (!length(bad)) return(value)
    valid <- which(!is.na(value) & !seq_along(value) %in% bad)
    if (!length(valid)) value[bad] <- NA_real_ else if (length(valid) == 1L) value[bad] <- value[valid]
    else value[bad] <- approx(year[valid], value[valid], year[bad], rule = 2)$y
    value
}
bs[, pop_repaired := repair(popolazione_residente, year, bad_pop), by = pro_com]
bs[, area_repaired := repair(superficie_ha, year, bad_area), by = pro_com]
for (d in list(bs, asc)) {
    d[, above_threshold := as.integer(pop91 > 15000)]
    d[, threshold_near := above_threshold * layer1_matched_bomb]
}
asc[, threshold_post := above_threshold * post]
asc[, threshold_near_post := above_threshold * layer1_match_post]
join_city(c8, c8[year == 1991, .(pro_com, missing_parent = is.na(giovani_con_figli))])
for (v in c("numero_confinanti", "contr_15_all")) {
    c8[, (paste0(v, "_post")) := get(v) * post]
    c8[, (paste0("l1_", v, "_post")) := get(v) * layer1_match_post]
}
for (v in c("top2", "top3", "top4", "mean_term")) {
    for (i in seq_along(years)) {
        yd <- paste0("yd", match(years[i], seq(1951,2011,10)))
        c8[, (paste0(v, "_", years[i])) := get(v) * get(yd)]
        c8[, (paste0("near_", v, "_", years[i])) := get(v) * layer1_matched_bomb * get(yd)]
    }
}
panel <- function(p) switch(p, A = bs, B = asc, C = bs, L = c8)
terms_x <- function(p) switch(p, A = post_arm, B = post_arm, C = size_x, L = events)
terms_fe <- function(p) switch(p, A = c(nursery_fe, trends), B = nursery_fe, C = budget_fe, L = city_fe)

