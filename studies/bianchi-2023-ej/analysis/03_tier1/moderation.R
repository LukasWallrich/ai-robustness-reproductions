moderator_fit <- function(y, v, d = c8) {
    main <- paste0(v, "_", years)
    interactions <- paste0("near_", main)
    nuisance <- if (v == "mean_term") c("numero_confinanti_post","l1_numero_confinanti_post","contr_15_all_post","l1_contr_15_all_post")
    fit_model(paste(y,v,sep="/"), d, y, c(interactions,events,main,nuisance), city_fe)
}
parent_effect <- function(m, v, year) {
    base <- paste0(arm,"_",year)
    interaction <- paste0("near_",v,"_",year)
    list(other=contrast_at(m,base,level=90),top=contrast_at(m,c(base,interaction),level=90),
         difference=contrast_at(m,interaction,level=90))
}
subgroup_covariance <- function() {
    m <- moderator_fit("attivi_f","top4")
    s <- recluster(m,c8,"seed_id")
    lapply(years,function(yr) list(year=yr,anchor=parent_effect(m,"top4",yr),seed=parent_effect(s,"top4",yr)))
}
parents <- function() {
    cells <- reported <- adjusted <- list()
    d <- c8[year <= 1991]
    d[, pre_trend := layer1_matched_bomb * (year-1951)]
    pre <- fit_model("table3/pre",d,"attivi_f","pre_trend",c(nursery_fe,trends))
    refs <- d[pre$rows, .(pooled=mean(attivi_f), top=mean(attivi_f[top4==1]))]
    reported$pre_means <- refs
    reported$missing_municipalities <- c8[is.na(missing_parent) | missing_parent==TRUE,
        .(municipalities=uniqueN(pro_com)),by=sample_arm]
    percentages <- top_percentages <- numeric()
    for (v in c("top2","top3","top4")) {
        m <- moderator_fit("attivi_f",v)
        s <- recluster(m,c8,"seed_id")
        for (yr in years[5:6]) {
            id <- paste(v,yr,sep="_")
            a <- parent_effect(m,v,yr)
            z <- parent_effect(s,v,yr)
            term <- paste0("near_",v,"_",yr)
            adjusted[[id]] <- contrast_at(m,term,level=100*(1-.10/6))
            reported[[id]] <- list(municipality=a,seed=z)
            if (v == "top4") {
                cells[[paste0("diff_",yr)]] <- cell(a$top,a$difference)
                audit_target(paste0("txt_p24_womenlf_topq_",yr,"_b"),a$top$estimate)
                target <- published[[paste0("txt_p24_womenlf_topq_",yr,"_pct")]]$original$value
                pct <- scale_contrast(a$top,function(b) 100*b/refs$pooled)
                percentages <- c(percentages,pct$estimate)
                reported[[id]]$pooled_percent <- pct
                reported[[id]]$top_percent <- scale_contrast(a$top,function(b) 100*b/refs$top)
                top_percentages <- c(top_percentages,reported[[id]]$top_percent$estimate)
                reported[[id]]$top_matches_printed_tenth <- round(tail(top_percentages,1),1) == as.numeric(sub("%","",target))
                reported[[id]]$matches_printed_tenth <- round(pct$estimate,1) == as.numeric(sub("%","",target))
            }
        }
    }
    reported$top_max_rounds_to_headline <- round(max(top_percentages)) == 20
    reported$max_rounds_to_headline <- round(max(percentages)) == 20
    holm <- p.adjust(vapply(adjusted,function(z) z$p,numeric(1)),"holm")
    for (id in names(adjusted)) adjusted[[id]]$holm_p <- holm[[id]]
    reported$family <- adjusted
    m <- moderator_fit("occupati_f","top4")
    reported$employment <- lapply(years[5:6],function(yr) list(year=yr,effects=parent_effect(m,"top4",yr)))
    list(cells=cells,reported=reported)
}

a10 <- function(variant) {
    out <- list()
    for (file in c("balance","census")) {
        budget <- file == "balance"
        if (budget && variant == "trends") next
        d <- if (budget) bs else asc
        ys <- if (budget) c("have_infraction","share_sociale") else c("pop_straniera","iscritti_nido_2","share_sotto_3")
        for (y in ys) for (v in c("runoff","term")) {
            mod <- if (budget) v else if (v == "runoff") "tot_runoff_post" else "mean_term_post"
            interaction <- if (budget) paste0(mod,"_l1") else paste0("l1_",mod)
            fe <- if (budget) budget_fe else c("region_year","pro_com")
            controls <- if (budget) c("superficie_ha","litorale","urban","popolazione_residente")
            nuisance <- if (budget) c("numero_confinanti","numero_confinanti_l1","contr_15_all","contr_15_all_l1") else
                c("numero_confinanti_post","l1_numero_confinanti_post","contr_15_all_post","l1_contr_15_all_post")
            x <- c(if (budget) arm else post_arm,mod,interaction,nuisance)
            id <- paste("A10",file,y,v,sep="/")
            fit <- function(label,xx,ff=fe,data=d) fit_model(paste(id,label,sep="/"),data,y,xx,ff)
            anchor <- fit("anchor",c(x,controls))
            z <- list(anchor=contrast_at(anchor,interaction))
            if (variant == "seed") z$seed <- contrast_at(recluster(anchor,d,"seed_id"),interaction)
            if (variant == "trends") z$trends <- contrast_at(fit("trends",x,c(fe,trends)),interaction)
            if (variant == "controls") {
                if (budget) z$census_size <- contrast_at(fit("baseline_size",c(x,"area91","litorale","urban","pop91"),data=d[anchor$rows]),interaction)
                if (v=="runoff") {
                    threshold <- if (budget) c("above_threshold","threshold_near") else c("threshold_post","threshold_near_post")
                    z$threshold <- contrast_at(fit("threshold",c(x,controls,threshold)),interaction)
                }
            }
            out[[id]] <- z
        }
    }
    out
}
tenure_effect <- function(m,yr) {
    base <- paste0(arm,"_",yr)
    interaction <- paste0("near_mean_term_",yr)
    list(per_term=contrast_at(m,interaction,-1,90),
         at_zero=contrast_at(m,base,level=90),at_three=contrast_at(m,c(base,interaction),c(1,3),90),
         at_one=contrast_at(m,c(base,interaction),c(1,1),90),at_two=contrast_at(m,c(base,interaction),c(1,2),90))
}
tenure_covariance <- function() {
    out <- list()
    for (key in c("lf","emp")) {
        m <- moderator_fit(outcomes$L[[key]],"mean_term")
        s <- recluster(m,c8,"seed_id")
        for (yr in years[5:6]) out[[paste(key,yr,sep="_")]] <- list(municipality=tenure_effect(m,yr),seed=tenure_effect(s,yr))
        out[[paste0(key,"_support")]] <- unique(c8[m$rows,.(sample_arm,pro_com,mean_term)])[
            , .(municipalities=.N),by=.(sample_arm,mean_term)][order(sample_arm,mean_term)]
    }
    out
}
mayors <- function() {
    reported <- tenure_covariance()
    cells <- list()
    for (key in c("lf","emp")) {
        support <- reported[[paste0(key,"_support")]][,.(low=any(mean_term<=1),high=any(mean_term>=2)),by=sample_arm]
        for (yr in years[5:6]) {
            id <- paste(key,yr,sep="_")
            z <- reported[[id]]$municipality$per_term
            cells[[id]] <- cell(z,z,nrow(support)==2 && all(support$low & support$high),
                "insufficient_data","The fitted arms do not both span the registered tenure contrast.")
        }
    }
    reported$table_a10 <- a10("controls")
    for (v in c("runoff","term")) {
        m <- fit_model(paste0("moderator/",v), bs, v, size_x, budget_fe)
        reported[[paste0("moderator_",v)]] <- contrast_at(m,arm)
    }
    # Census moderators describe one post-reform electoral history per city.
    # Check within-city variation before estimating the Figure 3 specification.
    runoff <- unique(asc[post==1 & !is.na(tot_runoff_post), .(pro_com,runoff_history=tot_runoff_post)])
    d <- copy(c8)
    join_city(d,runoff)
    for (v in c("mean_term","runoff_history")) {
        fields <- c(v,events,city_fe)
        usable <- d[complete.cases(d[,..fields])]
        varying <- usable[,.(varies=uniqueN(get(v))>1L),by=pro_com][,sum(varies)]
        if (varying) {
            m <- fit_model(paste0("moderator/",v),d,v,events,city_fe)
            reported[[paste0("moderator_",v)]] <- estimates(m,"L",v)
        } else {
            reported[[paste0("moderator_",v)]] <- list(status="nonidentified", outcome=v,
                municipalities=uniqueN(usable$pro_com), municipalities_varying=varying,
                reason="The moderator is constant within municipality and absorbed by the municipality effects.")
        }
    }
    list(cells=cells,reported=reported)
}

