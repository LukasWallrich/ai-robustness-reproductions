multiplicative <- function() {
    cells <- reported <- list()
    for (p in c("B","C","L")) {
        keys <- switch(p,B="pupils",C="public_nursery",L=names(outcomes$L))
        for (key in keys) {
            y <- outcomes[[p]][[key]]
            d <- panel(p)
            x <- terms_x(p)
            fe <- terms_fe(p)
            model <- function(tag, data=d, rhs=x, poisson=FALSE) fit_model(paste(key,tag,sep="/"),data,y,rhs,fe,poisson)
            a <- model("anchor")
            audit_base(a,p,key)
            if (key!="public_nursery") {
                fitted_cities <- unique(d[a$rows,.(pro_com,pop91)])
                cutoff <- as.numeric(quantile(fitted_cities$pop91,.99,type=7,na.rm=TRUE))
                sub <- model("leverage",d[a$rows][!is.na(pop91) & pop91<=cutoff])
                reported[[paste0(key,"_leverage")]] <- list(cutoff=cutoff,
                    municipalities_missing=sum(is.na(fitted_cities$pop91)), municipalities_above=sum(fitted_cities$pop91>cutoff,na.rm=TRUE),
                    anchor=estimates(a,p,key), alternative=estimates(sub,p,key))
            }
            if (startsWith(key,"gap")) next
            b <- model("poisson",poisson=TRUE)
            route <- "primary"
            primary <- NULL
            if (key=="public_nursery" && !isTRUE(b$fit$convStatus)) {
                primary <- list(fit_completed=TRUE,pass=FALSE,observed="The primary Poisson fit did not converge.",
                    iterations=b$fit$iterations)
                reported$primary_public_nursery <- list(anchor=contrast_at(a,arm),log_effect=contrast_at(b,arm),gate=primary)
                route <- "F1"
                missing <- d[a$rows][!complete.cases(d[a$rows, ..repair_x])]
                if (nrow(missing)) {
                    az <- contrast_at(a,arm)
                    unavailable <- list(estimate=NA_real_,ci=c(NA_real_,NA_real_),ci_level=95,
                                        other_ci=c(NA_real_,NA_real_),other_ci_level=90)
                    cells[[key]] <- cell(az,unavailable,FALSE,"failed_diagnostics",
                        "The failed primary cannot be repaired on every anchor row because a municipality has no valid neighbouring measurement.",
                        route=route,primary=primary,unrepairable_rows=nrow(missing))
                    next
                }
                a <- model("repaired_anchor",rhs=repair_x)
                b <- model("repaired_poisson",rhs=repair_x,poisson=TRUE)
            }
            removed <- setdiff(a$rows,b$rows)
            reported[[paste0(key,"_removed")]] <- d[removed,.(rows=.N,zero=sum(get(y)==0),
                nonzero=sum(get(y)!=0)),by=sample_arm]
            time_ids <- if (p=="L") 5:6 else 1L
            for (i in time_ids) {
                term <- if (p=="L") events[i] else x[1]
                level <- if (p=="L") 90 else 95
                id <- if (p=="L") paste(key,years[i],sep="_") else key
                indicator <- d[[term]] == 1
                rows <- a$rows[which(indicator[a$rows])]
                ybar <- mean(d[[y]][rows])
                log_effect <- contrast_at(b,term,level=level)
                mapped <- scale_contrast(log_effect,function(beta) -expm1(-beta)*ybar)
                fitted_sum <- sum(fitted(b$fit)[which(indicator[b$rows])])
                reported[[id]] <- list(log_effect=log_effect, proportional=scale_contrast(log_effect,expm1),
                    treated_anchor_mean=ybar, treated_anchor_rows=length(rows),
                    treated_observed_sum=sum(d[[y]][rows]), treated_fitted_sum=fitted_sum)
                cells[[id]] <- cell(contrast_at(a,term,level=level), mapped, isTRUE(b$fit$convStatus),
                    cause=if (isTRUE(b$fit$convStatus)) "nonidentified" else "failed_diagnostics",
                    reason=if (isTRUE(b$fit$convStatus)) "The mapped contrast lacks positive finite variance." else "The registered Poisson fit did not converge.",
                    route=route,primary=primary,converged=isTRUE(b$fit$convStatus))
            }
            if (p=="L") reported[[paste0(key,"_pre_log")]] <- estimates(b,p,key)[1:4]
            if (key=="pupils") {
                ihs <- fit_model("ihst/anchor",d,"ihs_iscritti",x,fe)
                reported$ihst <- list(ihst=contrast_at(ihs,post_arm), log_effect=contrast_at(b,post_arm),
                                      anchor_zeros=sum(d[[y]][a$rows]==0))
            }
        }
    }
    list(cells=cells,reported=reported)
}
continued_trend <- function() {
    cells <- reported <- list()
    slope_weights <- c(-20,-10,0,10)/1000
    for (key in names(outcomes$L)) {
        m <- fit_model(key,c8,outcomes$L[[key]],events,city_fe)
        audit_base(m,"L",key)
        ok <- all(events[1:4] %in% names(m$b))
        z <- list(slope=contrast_at(m,events[1:4],slope_weights,90),anchor=estimates(m,"L",key))
        for (i in 5:6) {
            id <- paste(key,years[i],sep="_")
            adjusted <- contrast_at(m,c(events[i],events[1:4]),c(1,-(years[i]-1991)*slope_weights),90)
            z[[id]] <- adjusted
            if (key %in% c("lf","emp")) cells[[id]] <- cell(z$anchor[[id]],adjusted,ok)
        }
        if (key=="gap_emp") {
            adjusted <- contrast_at(m,c(events[5:6],events[1:4]),c(-.5,-.5,15*slope_weights),90)
            cells$gap_emp_post <- cell(z$anchor$gap_emp_post,adjusted,ok)
        }
        reported[[key]] <- z
    }
    list(cells=cells,reported=reported)
}

