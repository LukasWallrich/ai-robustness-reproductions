source("analysis/03_tier1/data.R")
source("analysis/03_tier1/models.R")
source("analysis/03_tier1/moderation.R")
recode <- jsonlite::read_json("results/repro_recode.json")$values
tier <- function(n) jsonlite::read_json(sprintf("results/tier1/T1-%02d.json",n))
stopifnot(all(vapply(1:9,function(i) tier(i)$execution_status=="complete",logical(1))))
emit <- function(id,trigger,question,finding,results,status="confirmed") {
    save_json(list(id=id,status=status,trigger=trigger,question=question,finding=finding,results=results),
              file.path("results/tier2",paste0(id,".json")))
}
# Form a paired sandwich interval using common municipality score vectors, with
# zero contributions outside a fit's sample. Normalise to each fit's own CR1.
influence <- function(m,d,terms,weights) {
    index <- match(terms,names(m$b))
    inverse <- m$fit$cov.iid / m$fit$sigma2
    score <- drop(m$fit$scores %*% inverse[,index,drop=FALSE] %*% weights)
    by_city <- rowsum(score,d$pro_com[m$rows])
    se <- contrast_at(m,terms,weights)$se
    setNames(drop(by_city) * se/sqrt(sum(by_city^2)), rownames(by_city))
}
paired <- function(a,b,d,at,bt=at,aw=rep(1,length(at)),bw=rep(1,length(bt)),level=95) {
    left <- influence(a,d,at,aw)
    right <- influence(b,d,bt,bw)
    ids <- union(names(left),names(right))
    by_city <- function(v) { x <- v[ids]; x[is.na(x)] <- 0; x }
    se <- sqrt(sum((by_city(right)-by_city(left))^2))
    estimate <- sum(b$b[bt]*bw)-sum(a$b[at]*aw)
    df <- min(a$df,b$df)
    list(estimate=estimate,se=se,df=df,ci=estimate+c(-1,1)*qt((1+level/100)/2,df)*se,ci_level=level)
}
recode_vcov <- function(m) {
    m$v <- vcov(m$fit,vcov=~pro_com,ssc=ssc_stata)
    m
}
# T2-01. Hold the files, treatment and outcome fixed. Include the change
# attributable solely to the independent recode's small-sample convention.
res <- list()
for (p in c("A","B","C")) for (key in names(outcomes[[p]])) for (geo in c("ry","py")) {
    y <- outcomes[[p]][[key]]
    group <- if (geo=="ry") "region_year" else "province_year"
    d <- panel(p)
    x <- terms_x(p)
    fe <- terms_fe(p)
    fe[fe=="region_year"] <- group
    prefix <- paste("t5",table_ids[[key]],geo,sep="_")
    a <- fit_model(paste0(prefix,"/deposited"),d,y,x,fe)
    b <- fit_model(paste0(prefix,"/recode"),d,y,x[1],c(if (p!="C") "pro_com",group,"pop_year","alt_year","rural_year"))
    az <- contrast_at(a,x[1])
    same_cr1 <- contrast_at(b,x[1])
    b <- recode_vcov(b)
    bz <- contrast_at(b,x[1])
    ref <- function(m) {
        v <- d[m$rows]
        if (p %in% c("A","B")) v <- v[post==0]
        mean(v[[y]])
    }
    z <- list(deposited=az,recode=bz,recode_with_deposited_cr1=same_cr1,
              deposited_rows=a$n,recode_rows=b$n,deposited_mean=ref(a),recode_mean=ref(b),
              change=paired(a,b,d,x[1]),target_id=prefix)
    target <- paste0(prefix,"_b")
    if (!is.null(reproduced[[target]])) {
        z$matches_saved_anchor <- abs(az$estimate-reproduced[[target]]$value)<1e-7
        z$matches_saved_recode <- abs(bz$estimate-recode[[target]]$value)<1e-7
    }
    res[[prefix]] <- z
}
emit("T2-01","The nursery coefficients and fitted counts differed across implementations.",
     "Do the deposited and Methods-based control specifications reproduce each set of estimates?",
     "Refitting the two control sets recovers their respective nursery coefficients and identifies the fitted-sample changes.",res)

# T2-02. Rebuild just the subgroup indicator inside the same regression.
# The independent recode constructs the cutpoint before fitting and includes
# every matched municipality, including provincial capitals, in that population.
universe <- as.data.table(haven::read_dta("data/raw/census_8mila.dta",
    col_select=c("year","pro_com","giovani_con_figli","layer1_matched_bomb","layer1_matched_nobomb")))
raw <- universe[year==1991 & (layer1_matched_bomb==1 | layer1_matched_nobomb==1), .(pro_com,value=giovani_con_figli)]
cutoff <- quantile(raw$value,.75,type=7,na.rm=TRUE,names=FALSE)
raw[, matched_group := as.integer(value>=cutoff)]
d <- copy(c8)
join_city(d,raw[,.(pro_com,matched_group)])
for (yr in years) {
    d[, (paste0("matched_group_",yr)) := matched_group * (year==yr)]
    d[, (paste0("near_matched_group_",yr)) := matched_group * layer1_matched_bomb * (year==yr)]
}
z <- list(matched_cutoff=cutoff,classification=unique(d[,.(pro_com,sample_arm,top4,matched_group)])[
    ,.(municipalities=.N),by=.(sample_arm,top4,matched_group)])
for (y in c("attivi_f","occupati_f")) {
    a <- moderator_fit(y,"top4",d)
    b <- moderator_fit(y,"matched_group",d)
    ref <- mean(d[b$rows][year<=1991][[y]])
    for (yr in years[5:6]) {
        at <- c(paste0(arm,"_",yr),paste0("near_top4_",yr))
        bt <- c(at[1],paste0("near_matched_group_",yr))
        za <- parent_effect(a,"top4",yr)
        zb <- parent_effect(b,"matched_group",yr)
        z[[paste(y,yr,sep="_")]] <- list(author_coding=za,recode_coding=zb,
            author_rows=a$n,recode_rows=b$n,recode_pre_mean=ref,
            recode_percentage=scale_contrast(zb$top,function(value) 100*value/ref),top_effect_change=paired(a,b,d,at,bt,level=90),
            interaction_change=paired(a,b,d,at[2],bt[2],level=90),
            saved_recode_coefficient=if(y=="attivi_f") recode[[paste0("txt_p24_womenlf_topq_",yr,"_b")]]$value)
    }
}
emit("T2-02","The young-parent subgroup effects differed across implementations.",
     "Does changing only membership coding account for the coefficient difference?",
     "Changing the quartile reference population, tie rule and missing-value coding together reproduces the independent subgroup coefficients.",z)

# T2-03. Use published precision when comparing alternate prose mappings.
original <- jsonlite::read_json("results/repro_anchor.json")
z <- list(geographic_counts=original$diagnostics$geographic_counts, workbook=jsonlite::fromJSON(
    system2("uv",c("run","--project","../..","--locked","python","analysis/04_tier2/workbook.py"),stdout=TRUE)))
z$pretrend <- list()
pre <- c8[year<=1991]
for (key in c("lf","emp","gap_emp")) {
    y <- outcomes$L[[key]]
    m <- fit_model(paste0("pre/",key),pre,y,events[1:4],c(nursery_fe,trends))
    m2 <- fit_model(paste0("pre/recode/",key),pre,y,events[1:4],c("pro_com","region_year","pop_year","alt_year","rural_year"))
    wt <- wald(m2$fit,keep="layer1_matched_bomb_",vcov=~pro_com,ssc=ssc_stata, print=FALSE)
    same <- m
    same$v <- vcov(m$fit,vcov=~pro_com,ssc=ssc_stata)
    z$pretrend[[key]] <- list(deposit_wald=testparm(m,events[1:4]), recode_cr1_only=testparm(same,events[1:4]), recode_wald=as.list(wt[c("stat","p","df1","df2")]))
    if (key=="lf") {
        full <- fit_model("full/lf",c8,y,events,city_fe)
        for (label in c("pre_only","full")) {
            q <- if (label=="pre_only") m else full
            coefs <- q$b[events[1:4]]
            term <- names(which.max(abs(coefs)))
            est <- contrast_at(q,term,level=90)
            ref <- mean(pre$attivi_f[m$rows])
            z$pretrend[[label]] <- list(term=term,selected_event=est,max_absolute=abs(est$estimate),
                percent_of_pre_mean=100*abs(est$estimate)/ref,pre_mean=ref,
                interval_scope="Pointwise interval for the selected event.")
        }
    }
}
for (y in c("attivi_f","attivi_m")) {
    m <- fit_model(paste0("labour_mean/",y),c8,y,events,city_fe)
    pre[, pre_trend := layer1_matched_bomb * (year-1951)]
    pre_fit <- fit_model(paste0("pre_mean/",y),pre,y,"pre_trend",c(nursery_fe,trends))
    z[[paste0(y,"_denominators")]] <- list(table_pre_mean=mean(pre[[y]][pre_fit$rows]),
        event_pre_mean=c8[m$rows][year<=1991,mean(get(y))],
        post_coefficients=as.list(unname(m$b[events[5:6]])))
}
for (key in names(outcomes$A)) {
    y <- outcomes$A[[key]]
    pterms <- paste0(arm,"_",1993:2010)
    m <- fit_model(paste0(key,"/events"),bs,y,c(paste0(arm,"_",1990:1991),pterms),terms_fe("A"))
    b <- fit_model(paste0(key,"/pooled"),bs,y,post_arm,terms_fe("A"))
    weights <- rep(1/length(pterms),length(pterms))
    z[[key]] <- list(pooled=contrast_at(b,post_arm),equal_year=contrast_at(m,pterms,weights),
                     pooled_minus_equal_year=paired(m,b,bs,pterms,post_arm,weights,1))
}
for (y in c("share_sociale","share_istruzione","share_polizia")) {
    a <- fit_model(paste0(y,"/deposited"),bs,y,size_x,budget_fe)
    b <- fit_model(paste0(y,"/recode"),bs,y,arm,c("region_year","pop_year","alt_year","rural_year"))
    z[[y]] <- list()
    for (label in c("deposited","recode")) {
        m <- if(label=="deposited") a else b
        spread <- sd(bs[[y]][m$rows])
        z[[y]][[label]] <- list(outcome_sd=spread,standardized=scale_contrast(contrast_at(m,arm),function(x) x/spread))
    }
}
z$subgroup_percent <- list()
parent <- tier(7)$reported
for (yr in years[5:6]) {
    q <- parent[[paste0("top4_",yr)]]
    mean_pre <- parent$pre_means[[1]]$pooled
    numerator <- q$municipality$top$estimate
    z$subgroup_percent[[as.character(yr)]] <- list(effect=numerator,pre_mean=mean_pre,
        percentage=100*numerator/mean_pre,using_rounded_count=100*round(numerator)/mean_pre)
}
m <- fit_model("employment_rate",c8,"cap_occupati_f",events,city_fe)
d <- c8[m$rows]
for (i in 5:6) {
    est <- contrast_at(m,events[i],level=90)
    z[[paste0("employment_rate_",years[i])]] <- list(change_pp=est,
        full_mean=mean(d$cap_occupati_f),pre_mean=d[year<=1991,mean(cap_occupati_f)],
        percent_full=scale_contrast(est,function(x) 100*x/mean(d$cap_occupati_f)),
        percent_pre=scale_contrast(est,function(x) 100*x/d[year<=1991,mean(cap_occupati_f)]))
}
emit("T2-03","Printed prose summaries and pupils standard errors disagreed with the translated anchor.",
     "Which deposited outputs and reporting calculations reproduce the discrepant targets?",
     "The deposited pupils standard errors agree with the translation, and pooled fiscal coefficients reproduce the printed fiscal changes at their stated precision.",z)

