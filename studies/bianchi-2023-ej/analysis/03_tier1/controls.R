size_controls <- function() {
    cells <- reported <- list()
    for (key in names(outcomes$C)) {
        y <- outcomes$C[[key]]
        model <- function(tag,d,x) fit_model(paste(key,tag,sep="/"),d,y,x,budget_fe)
        a <- model("anchor",bs,size_x)
        audit_base(a,"C",key)
        old <- bs[a$rows]
        common <- old[!is.na(pop91) & !is.na(area91)]
        loss <- 1-nrow(common)/nrow(old)
        if (loss > .01) stop("Audit census linkage for ",key)
        b <- model("baseline_size",common,baseline_x)
        ac <- model("common_rows",common,size_x)
        missing_repair <- old[!complete.cases(old[,..repair_x]), .(rows=.N), by=.(pro_com,sample_arm)]
        repaired <- if (nrow(missing_repair)) {
            list(status="infeasible",cause="insufficient_data", affected=missing_repair,
                 reason="No valid same-municipality area or population measurement exists for interpolation on every anchor row.")
        } else {
            r <- model("repaired",old,repair_x)
            stopifnot(r$n == a$n)
            contrast_at(r,arm)
        }
        az <- contrast_at(a,arm)
        bz <- contrast_at(b,arm)
        reported[[key]] <- list(anchor=az, alternative=bz, merge_loss_share=loss,
            common_anchor=contrast_at(ac,arm), repaired=repaired,
            impossible=old[, .(population=sum(bad_pop),area=sum(bad_area),both=sum(bad_pop & bad_area)),by=sample_arm],
            with_altitude=contrast_at(model("altitude",common,c(baseline_x,"altitudine_minima")),arm),
            with_baseline_outcomes=contrast_at(model("baseline_outcomes",common,
                c(baseline_x,"pupils91","has_pupils91","spending_pre")),arm))
        if (key %in% c("has_nursery","nursery_spend","public_nursery")) cells[[key]] <- cell(az,bz,merge_loss_share=loss)
    }
    reported$nursery_agreement <- bs[year>=1998, .(rows=.N),
        by=.(sample_arm,year,have_asilo,positive_count=as.integer(strutture_asilo>0))][order(year,sample_arm,have_asilo,positive_count)]
    list(cells=cells,reported=reported)
}
nursery_trends <- function() {
    cells <- reported <- list()
    for (key in names(outcomes$B)) {
        y <- outcomes$B[[key]]
        model <- function(tag,d,extra=NULL) fit_model(paste(key,tag,sep="/"),d,y,post_arm,c(nursery_fe,extra))
        original <- model("original",asc)
        audit_base(original,"B",key)
        d <- asc[original$rows]
        common <- d[complete.cases(d[,..trends])]
        a <- model("common_anchor",common)
        b <- model("all_trends",common,trends)
        loss <- 1-b$n/original$n
        # The common anchor includes the same fitted rows even if the extra
        # effects shed a singleton on this outcome.
        if (!identical(a$rows,b$rows)) a <- model("common_fit_anchor",common[b$rows])
        z <- list(original=contrast_at(original,post_arm), common=contrast_at(a,post_arm),
                  all_trends=contrast_at(b,post_arm), fitted_loss=loss, complete_case_loss=1-nrow(common)/nrow(d))
        for (v in trends) z[[v]] <- contrast_at(model(v,d,v),post_arm)
        baselines <- asc[year==1991 & pro_com %in% d$pro_com,.(pro_com,value=get(y))]
        cuts <- quantile(baselines[value>0,value],(1:9)/10,type=2,names=FALSE)
        baselines[, baseline_bin := fifelse(is.na(value),NA_integer_,0L)]
        baselines[value>0, baseline_bin := 1L+findInterval(value,cuts,left.open=TRUE)]
        join_city(d,baselines[,.(pro_com,baseline_bin)])
        d[, bin_year := .GRP,by=.(baseline_bin,year)]
        d[is.na(baseline_bin),bin_year := NA_integer_]
        z$baseline_bins <- list(positive_cutpoints=cuts, contrast=contrast_at(model("baseline_bins",d,"bin_year"),post_arm))
        if (key=="share_below3") {
            z$over_limit <- sum(d[[y]]>100)
            z$screened <- contrast_at(model("screened",d[get(y)<=100]),post_arm)
            capped <- copy(d)
            capped[get(y)>100,(y):=100]
            z$capped <- contrast_at(model("capped",capped),post_arm)
        }
        reported[[key]] <- z
        if (key!="ihst") cells[[key]] <- cell(z$common,z$all_trends,loss<=.03,"insufficient_data",
            "Adding the registered trend variables exceeds the permitted sample loss.",loss_share=loss)
    }
    rate <- fit_model("per_child",asc[sotto_3>0],"iscritti_nido_2",post_arm,nursery_fe,
                      poisson=TRUE,offset=~log(sotto_3))
    reported$per_child <- list(log_rate_ratio=contrast_at(rate,post_arm),rate_ratio=scale_contrast(contrast_at(rate,post_arm),exp))
    reported$table_a10 <- a10("trends")
    list(cells=cells,reported=reported)
}

