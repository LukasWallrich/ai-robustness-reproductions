both_arms <- function(d) {
    d[!is.na(pro_com_bombed_layer_match), .(both = uniqueN(layer1_matched_bomb) == 2L),
      by = pro_com_bombed_layer_match][, sum(both)]
}
seed_summary <- function(d) {
    sizes <- d[, .N, by = seed_id]$N
    list(groups = length(sizes), size_distribution = as.data.frame(table_rows(sizes)),
         largest_share = max(sizes)/sum(sizes), missing_pair_rows = sum(is.na(d[[pair]])),
         dual_arm_rows = sum(d[[arm]] == 1 & d$layer1_matched_nobomb == 1, na.rm=TRUE),
         dual_arm_municipalities = uniqueN(d$pro_com[which(d[[arm]] == 1 & d$layer1_matched_nobomb == 1)]))
}
table_rows <- function(x) data.table(size = x)[, .(groups = .N), by = size][order(size)]
geography <- function(check, wanted) {
    cells <- reported <- list()
    for (p in names(outcomes)) for (key in names(outcomes[[p]])) {
        y <- outcomes[[p]][[key]]
        d <- panel(p)
        x <- terms_x(p)
        fe <- terms_fe(p)
        model <- function(tag, absorb = fe, data = d) fit_model(paste(key,tag,sep="/"), data, y, x, absorb)
        a <- model("anchor")
        audit_base(a,p,key)
        az <- estimates(a,p,key)
        labelled <- intersect(names(az), wanted)
        route <- "primary"
        primary <- NULL
        ok <- TRUE
        details <- list(anchor = az)
        if (check == "T1-01") {
            alt <- recluster(a,d,"seed_id")
            s <- seed_summary(d[a$rows])
            if (s$groups < 300 || s$groups > 700) stop("Audit assignment identifiers in ",key)
            ok <- s$groups >= 50
            details$seed <- s
            if (length(labelled)) {
                for (v in list(pair, "cod_pro", c("cod_pro",pair))) {
                    z <- recluster(a,d,v)
                    details[[paste(v,collapse="_and_")]] <- estimates(z,p,key)[labelled]
                }
                located <- complete.cases(d[a$rows, .(lat,lng)])
                details$coordinate_missing_share <- mean(!located)
                spatial <- if (all(located)) a else model("located", data = d[a$rows[located]])
                for (radius in c(50,100,250,1000)) {
                    z <- spatial
                    adjusted <- FALSE
                    z$v <- withCallingHandlers(
                        vcov_conley(z$fit,lat="lat",lon="lng",cutoff=radius,ssc=ssc_stata),
                        warning=function(w) {
                            if (grepl("not positive definite",conditionMessage(w),fixed=TRUE)) adjusted <<- TRUE
                        })
                    details[[paste0("conley_",radius)]] <- list(cutoff_km=radius,
                        covariance_eigenvalue_adjustment=adjusted, contrasts=estimates(z,p,key)[labelled])
                }
            }
        } else if (check == "T1-03") {
            fe_alt <- replace(fe, fe == "region_year", "province_year")
            alt <- model("province_year", fe_alt)
            audit_base(alt,p,key,"py")
            support <- d[alt$rows, .(arms=uniqueN(layer1_matched_bomb), treated=sum(layer1_matched_bomb)), by=province_year]
            details$one_arm_province_years <- sum(support$arms == 1)
            details$treated_share_in_one_arm <- support[arms==1,sum(treated)]/sum(support$treated)
        } else {
            pair_fe <- if (p %in% c("B","L")) "bombed_match_year" else "pair_year"
            alt <- model("pair_year", c(fe,pair_fe))
            support <- both_arms(d[alt$rows])
            details$primary_support <- support
            if (p == "C" && (support < 267L || !arm %in% names(alt$b))) {
                details$primary <- estimates(alt,p,key)
                route <- "F1"
                primary <- list(fit_completed=TRUE,pass=FALSE,observed="Matched-pair support or coefficient estimability failed.",
                                pairs=support, treatment_retained=arm %in% names(alt$b))
                alt <- model("additive_pair", c(fe,pair))
            }
            details$contributing_pairs <- both_arms(d[alt$rows])
            ok <- details$contributing_pairs >= 267L
            details$pair_cluster <- estimates(recluster(alt,d,pair),p,key)
            # The design-subset comparison keeps the baseline trends.
            sub <- model("direct_match", fe, d[layer1_matched_layer1 == 1])
            details$direct_match <- estimates(sub,p,key)
        }
        bz <- estimates(alt,p,key)
        details$alternative <- bz
        if (p == "L") {
            details$anchor_joint_pre <- pretest(a)
            details$alternative_joint_pre <- pretest(alt)
        }
        reported[[key]] <- details
        for (id in labelled) cells[[id]] <- cell(az[[id]], bz[[id]], ok,
            cause=if (ok) "nonidentified" else "insufficient_data",
            reason=if (ok) "The fitted contrast lacks a finite positive variance." else "The fitted sample lacks the required cluster or pair support.",
            route=route, primary=primary)
    }
    if (check == "T1-01") {
        for (y in c("cap_attivi_f","cap_occupati_f")) {
            m <- fit_model(y,c8,y,events,city_fe)
            reported[[y]] <- list(anchor=estimates(m,"L",y), seed=estimates(recluster(m,c8,"seed_id"),"L",y))
        }
        reported$young_parents <- subgroup_covariance()
        reported$mayoral_terms <- tenure_covariance()
        reported$table_a10 <- a10("seed")
    }
    list(cells=cells,reported=reported)
}

