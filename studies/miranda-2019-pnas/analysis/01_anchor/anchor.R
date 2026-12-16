library(data.table)
library(survival)
setDTthreads(2)

raw <- "data/raw"
tables <- file.path(raw, "tcga")
target_ids <- names(yaml::read_yaml("intake/targets.yaml")$values)
results <- list(anchor_mode = "methods_recode", original_lang = "none",
                values = setNames(vector("list", length(target_ids)), target_ids),
                row_flow = list(), warnings = list(), diagnostics = list(), seeds = list())
scratch <- tempfile("miranda-anchor-")
dir.create(scratch)
options(warn = 1)

put <- function(ids, value, method = "closed_form", ...) {
    stopifnot(all(ids %in% target_ids), length(value) == 1L, is.finite(value))
    stopifnot(all(vapply(results$values[ids], is.null, FALSE)))
    for (id in ids) results$values[[id]] <<- list(value = unname(value), method = method, ...)
}
missing_targets <- function(ids, code, cause) {
    stopifnot(all(ids %in% target_ids))
    stopifnot(all(vapply(results$values[ids], is.null, FALSE)))
    for (id in ids) results$values[[id]] <<- list(value = NA_real_, cause_code = code, cause = cause)
}
flow <- function(label, ...) {
    results$row_flow[[length(results$row_flow) + 1L]] <<- list(stage = label, ...)
}
diag <- function(label, value) results$diagnostics[[label]] <<- value
count <- function(ids, value) put(ids, value)
person <- function(x) substr(x, 1L, 12L)
vial <- function(x) substr(x, 1L, 16L)
sample_type <- function(x) substr(x, 14L, 15L)
z <- function(x) as.numeric(scale(x))
numeric_text <- function(x) as.numeric(replace(x, !is.na(x) & x %in% c("NaN", "NA", "[Not Available]"), NA))
book <- function(name, ...) {
    path <- file.path(tables, name)
    setDT(readxl::read_excel(path, ..., .name_repair = "unique_quiet"))
}
read_gzip <- function(path, ...) {
    fread(cmd = paste("gzip -dc --", shQuote(path)), ...)
}
median_by_cancer <- function(d, variable) {
    d[, .(stemness = median(stemness), outcome = median(get(variable))), by = cancer]
}
rho_test <- function(x, y) {
    ok <- complete.cases(x, y)
    x <- x[ok]
    y <- y[ok]
    tied <- anyDuplicated(x) > 0L || anyDuplicated(y) > 0L
    fit <- cor.test(x, y, method = "spearman", exact = !tied)
    list(rho = unname(fit$estimate), p = fit$p.value, n = length(x),
         statistic = unname(fit$statistic), ties = tied)
}
export_rho <- function(test, rho_ids, p_ids) {
    put(rho_ids, test$rho, n = test$n)
    put(p_ids, test$p, n = test$n)
}
lm_term <- function(formula, d, term = "stemness") {
    fit <- lm(formula, data = d)
    fit_summary <- summary(fit)
    estimates <- fit_summary$coefficients[term, ]
    residual <- residuals(fit)
    list(estimate = unname(estimates[1]), se = unname(estimates[2]),
         t = unname(estimates[3]), p = unname(estimates[4]), n = nobs(fit),
         excluded = nrow(d) - nobs(fit), residual_df = df.residual(fit),
         rank = fit$rank, columns = length(coef(fit)), r_squared = fit_summary$r.squared,
         residual_quantiles = as.numeric(quantile(residual)),
         max_cooks_distance = max(cooks.distance(fit), na.rm = TRUE),
         absolute_residual_fitted_spearman = cor(abs(residual), fitted(fit), method = "spearman"))
}
p_lm <- function(ids, model) put(ids, model$p, n = model$n, estimate = model$estimate, se = model$se)

ssgsea <- function(x, sets) {
    GSVA::gsva(GSVA::ssgseaParam(x, sets, normalize = FALSE, verbose = FALSE),
               verbose = FALSE)
}
stem_genes <- function() {
    sheet <- readxl::read_excel(file.path(raw, "pnas.1818210116.sd01.xlsx"))
    unique(na.omit(trimws(sheet[[3L]])))
}
ifn_genes <- function() {
    path <- reactome.db::reactomePATHNAME2ID[["Homo sapiens: Interferon alpha/beta signaling"]]
    entrez <- unique(unlist(lapply(path, function(id) reactome.db::reactomePATHID2EXTID[[id]]), use.names = FALSE))
    symbol <- AnnotationDbi::mapIds(org.Hs.eg.db::org.Hs.eg.db, entrez,
                                    keytype = "ENTREZID", column = "SYMBOL")
    unique(na.omit(unname(symbol)))
}
immune_definition <- function() {
    env <- new.env()
    data("xCell.data", package = "xCell", envir = env)
    ref <- env$xCell.data
    signatures <- GSEABase::geneIds(ref$signatures)
    cell_type <- sub("%.*", "", names(signatures))
    keep <- cell_type %in% c("CD8+ T-cells", "NK cells", "B-cells")
    stopifnot(length(unique(cell_type[keep])) == 3L)
    list(signatures = signatures[keep], cell_type = cell_type[keep], genes = ref$genes)
}
immune_scores <- function(x, ref) {
    shared <- intersect(rownames(x), ref$genes)
    stopifnot(length(shared) >= 5000L)
    ranks <- apply(x[shared, , drop = FALSE], 2L, rank)
    scores <- ssgsea(ranks, ref$signatures)
    by_type <- ref$cell_type[match(rownames(scores), names(ref$signatures))]
    means <- rowsum(scores, by_type) / as.numeric(table(by_type)[rownames(rowsum(scores, by_type))])
    t(means)
}
sum_immune <- function(cell) rowSums(apply(cell, 2L, z))
collapse_rows <- function(mat, symbols, means = rowMeans(mat, na.rm = TRUE)) {
    eligible <- which(!is.na(symbols) & nzchar(symbols) & is.finite(means))
    priority <- eligible[order(-means[eligible], eligible)]
    chosen <- sort(priority[!duplicated(symbols[priority])])
    out <- mat[chosen, , drop = FALSE]
    rownames(out) <- symbols[chosen]
    out
}

tcga_expression <- function(stem, immune) {
    cohorts <- strsplit("KICH KIRP LGG PRAD THCA KIRC LIHC LUAD CESC READ COAD BRCA ACC GBM OV BLCA UCEC LUSC HNSC SKCM UCS", " ")[[1]]
    files <- file.path(raw, paste0("TCGA-", cohorts, ".star_fpkm-uq.tsv.gz"))
    purity <- book("ncomms9971-s2.xlsx", skip = 3L, col_types = "text")
    stopifnot(!anyDuplicated(purity[["Sample ID"]]))
    mapping <- fread(file.path(raw, "gencode.v36.annotation.gtf.gene.probemap"))
    headers <- lapply(files, function(path) {
        con <- gzfile(path, open = "rt")
        on.exit(close(con))
        strsplit(readLines(con, n = 1L), "\t", fixed = TRUE)[[1L]][-1L]
    })
    meta <- rbindlist(Map(function(samples, cohort) data.table(sample = samples, cancer = cohort),
                          headers, cohorts))
    meta[, type := sample_type(sample)]
    meta[, participant := person(sample)]
    eligible <- meta[type == "01" | (cancer == "SKCM" & type == "06")]
    single <- eligible[, if (.N == 1L) .SD, by = participant]
    single[, purity := numeric_text(purity$CPE[match(sample, purity[["Sample ID"]])])]
    retained <- single[is.finite(purity)]
    flow("tcga_eligibility", expression = nrow(meta), primary_or_skcm_metastasis = nrow(eligible),
         duplicate_participants = sum(table(eligible$participant) > 1L),
         unique_specimens = nrow(single), eligible_purity = nrow(retained),
         by_cancer = rbindlist(list(meta[, .(expression = .N), by = cancer]))[
             eligible[, .(eligible_type = .N), by = cancer], on = "cancer"][
             single[, .(single = .N), by = cancer], on = "cancer"][
             retained[, .(retained = .N), by = cancer], on = "cancer"])
    feature_ids <- NULL
    abundance_sum <- NULL
    abundance_n <- NULL
    for (i in seq_along(cohorts)) {
        message("Reading TCGA ", cohorts[i])
        samples <- retained[cancer == cohorts[i], sample]
        expr <- read_gzip(files[i])
        ids <- expr[[1L]]
        stopifnot(is.null(feature_ids) || identical(ids, feature_ids))
        feature_ids <- ids
        mat <- as.matrix(expr[, ..samples])
        stopifnot(all(is.finite(mat)))
        if (is.null(abundance_sum)) {
            abundance_sum <- numeric(length(ids))
            abundance_n <- integer(length(ids))
        }
        for (sample in headers[[i]]) {
            abundance <- expr[[sample]]
            observed <- is.finite(abundance)
            abundance_sum[observed] <- abundance_sum[observed] + 2^abundance[observed] - 1
            abundance_n <- abundance_n + observed
        }
        saveRDS(mat, file.path(scratch, cohorts[i]), compress = FALSE)
    }
    symbols <- mapping$gene[match(feature_ids, mapping$id)]
    eligible_rows <- which(!is.na(symbols) & nzchar(symbols) & abundance_n > 0L)
    mean_abundance <- abundance_sum[eligible_rows] / abundance_n[eligible_rows]
    priority <- eligible_rows[order(-mean_abundance, eligible_rows)]
    chosen <- sort(priority[!duplicated(symbols[priority])])
    diag("tcga_expression", list(source_features = length(feature_ids), mapped_features = length(eligible_rows),
                                 unique_symbols = length(chosen),
                                 stemness_members = length(intersect(symbols[chosen], stem))))
    rm(mat, expr)
    scores <- lapply(cohorts, function(cohort) {
        message("Scoring TCGA ", cohort)
        x <- readRDS(file.path(scratch, cohort))[chosen, , drop = FALSE]
        rownames(x) <- symbols[chosen]
        cell <- immune_scores(x, immune)
        score <- ssgsea(x, list(stemness = stem))
        data.table(sample = colnames(x), stem_raw = as.numeric(score[1L, ]), cell)
    })
    scored <- rbindlist(scores)
    immune_columns <- setdiff(names(scored), c("sample", "stem_raw"))
    scored[, stemness := z(stem_raw)]
    scored[, immune := sum_immune(as.matrix(.SD)), .SDcols = immune_columns]
    merge(retained, scored[, .(sample, stemness, immune)], by = "sample")
}

cox_term <- function(formula, d) {
    fit <- coxph(formula, d, ties = "efron")
    coefficient <- summary(fit)$coefficients["stemness", ]
    check <- cox.zph(fit)
    ph <- check$table
    if (any(ph[, "p"] < 0.05)) {
        warning("Cox proportional-hazards diagnostic below 0.05 in ",
                if (uniqueN(d$cancer) == 1L) d$cancer[1L] else "pooled fit")
    }
    list(estimate = unname(coefficient["coef"]), se = unname(coefficient["se(coef)"]),
         p = unname(coefficient["Pr(>|z|)"]), n = fit$n, events = fit$nevent, iterations = fit$iter,
         excluded = nrow(d) - fit$n, ci = as.numeric(confint(fit)["stemness", ]),
         ph = as.data.frame(ph), ph_terms = rownames(ph),
         scaled_schoenfeld = if (any(ph[, "p"] < 0.05)) {
             as.data.frame(cbind(km_time = check$x, event_time = check$time, check$y))
         } else NULL)
}
survival_targets <- function(tcga) {
    clinical <- book("TCGA-CDR-SupplementalTableS1.xlsx", sheet = "TCGA-CDR", col_types = "text")
    clinical <- clinical[, .(participant = bcr_patient_barcode, cancer = type,
                             age = numeric_text(age_at_initial_pathologic_diagnosis),
                             event = numeric_text(OS), days = numeric_text(OS.time))]
    stopifnot(!anyDuplicated(clinical$participant))
    d <- merge(tcga, clinical, by = c("participant", "cancer"), all.x = TRUE)
    km_data <- d[complete.cases(event, days)]
    medians <- km_data[, .(median_days = unname(summary(survfit(Surv(days, event) ~ 1))$table["median"]),
                           n = .N, events = sum(event)), by = cancer]
    medians[, rank := rank(replace(median_days, is.na(median_days), Inf))]
    stem_medians <- tcga[, .(stemness = median(stemness)), by = cancer]
    medians <- merge(medians, stem_medians, by = "cancer")
    across <- rho_test(medians$stemness, medians$rank)
    export_rho(across, c("p2_surv_across_rho", "f1b_panel_surv_across_rho"),
               c("p2_surv_across_p", "f1b_cap_surv_across_p"))
    count("p2_surv_across_n", across$n)

    grouped <- split(d, d$cancer)
    within <- lapply(grouped, function(x) cox_term(Surv(days, event) ~ stemness + age + purity, x))
    log_hr <- vapply(within, function(x) x$estimate, 0)
    hazard <- rho_test(log_hr[medians$cancer], medians$stemness)
    export_rho(hazard, c("p2_hazard_trend_rho", "f1c_panel_hazard_trend_rho"),
               c("p2_hazard_trend_p", "f1c_cap_hazard_trend_p"))
    favorable <- sum(vapply(within, function(x) x$estimate < 0 && x$p < 0.05, FALSE))
    count("p2_withincancer_cox_n_favorable", favorable)
    pooled <- cox_term(Surv(days, event) ~ stemness + age + strata(cancer), d)
    purity <- cox_term(Surv(days, event) ~ stemness + age + purity + strata(cancer), d)
    put("p2_pancancer_cox_loghr", pooled$estimate, "iterative", se = pooled$se, n = pooled$n)
    put("p2_pancancer_cox_se", pooled$se, "iterative", n = pooled$n)
    put("p2_pancancer_cox_p", pooled$p, "iterative", n = pooled$n)
    flow("survival", expression = nrow(tcga), endpoint_complete = nrow(km_data),
         age_endpoint_complete = pooled$n, events = pooled$events)
    diag("survival", list(medians = medians, within_cancer = within, pooled = pooled,
                          pooled_with_purity = purity))
}

panimmune <- function() book("NIHMS958212-supplement-2.xlsx", col_types = "text")

immune_targets <- function(tcga) {
    across <- median_by_cancer(tcga, "immune")
    test <- rho_test(across$stemness, across$outcome)
    put("p4_across_immune_p", test$p, n = test$n)
    subtype <- fread(file.path(tables, "TCGASubtype.20170308.tsv"),
                     na.strings = c("", "NA", "UCEC.NA"))
    breast <- subtype[cancer.type == "BRCA" & sample_type(pan.samplesID) == "01",
                      .(sample = vial(pan.samplesID), subtype = Subtype_Selected)]
    uterine <- subtype[cancer.type == "UCEC" & Subtype_Selected != "UCEC.NA",
                       .(participant = pan.samplesID, subtype = Subtype_Selected)]
    stopifnot(!anyDuplicated(breast$sample), !anyDuplicated(uterine$participant))
    d <- rbindlist(list(merge(tcga[cancer == "BRCA"], breast, by = "sample", all.x = TRUE),
                        merge(tcga[cancer == "UCEC"], uterine, by = "participant", all.x = TRUE),
                        tcga[cancer == "SKCM"][, subtype := type]), use.names = TRUE)
    by_type <- split(d, d$cancer)
    fig <- lapply(by_type, function(x) lm_term(immune ~ stemness + factor(subtype), x))
    adj <- lapply(by_type, function(x) lm_term(immune ~ stemness + factor(subtype) + purity, x))
    bh <- p.adjust(vapply(fig, function(x) x$p, 0), method = "BH")
    put("f2c_cap_subtype_padj", max(bh))
    put("p4_subtype_lm_p", max(vapply(adj, function(x) x$p, 0)))
    purity <- lm_term(stemness ~ purity + factor(cancer), tcga, "purity")
    p_lm("p4_purity_stemness_p", purity)
    fractions <- fread(file.path(tables, "TCGA.Kallisto.fullIDs.cibersort.relative.tsv"))
    cell <- fractions[, .(sample = vial(gsub(".", "-", SampleID, fixed = TRUE)),
                          cancer = CancerType, macrophages = Macrophages.M0 + Macrophages.M1 + Macrophages.M2,
                          cd8 = T.cells.CD8)]
    overlap <- cell[tcga, on = .(sample, cancer), nomatch = NULL, .(sample, cancer, macrophages, cd8)]
    single <- overlap[, if (.N == 1L) .SD, by = .(sample, cancer)]
    d <- merge(tcga, single, by = c("sample", "cancer"), all.x = TRUE)
    models <- list(macrophages = lm_term(macrophages ~ stemness + factor(cancer), d),
                   cd8 = lm_term(cd8 ~ stemness + factor(cancer), d))
    put("p3_cibersort_lm_p", max(vapply(models, function(x) x$p, 0)))
    flow("immune", tcga = nrow(tcga), subtype_complete_by_cancer = lapply(adj, function(x) x$n),
         cibersort_source_rows = nrow(cell), cibersort_matched_rows = nrow(overlap),
         cibersort_unique_specimens = nrow(single),
         macrophage_complete = models$macrophages$n, cd8_complete = models$cd8$n)
    diag("immune", list(across_cancer = test, subtype = fig, subtype_bh = as.list(bh),
                        subtype_purity = adj, purity = purity, cibersort = models))
}

ith_targets <- function(tcga, pi) {
    andor <- book("41591_2016_BFnm3984_MOESM12_ESM.xlsx")
    values <- list(andor = andor[, .(participant = get("TCGA ID"), outcome = CloneNumber)],
                   thorsson = pi[, .(participant = get("TCGA Participant Barcode"),
                                     cancer = get("TCGA Study"), outcome = numeric_text(get("Intratumor Heterogeneity")))])
    keys <- list(andor = "participant", thorsson = c("participant", "cancer"))
    panels <- list(andor = c("a", "b"), thorsson = c("c", "d"))
    for (source in names(values)) {
        p <- paste0("p4_ith_", source, "_")
        a <- paste0("f4", panels[[source]][1L])
        b <- paste0("f4", panels[[source]][2L])
        handles <- if (source == "andor") "n_patients" else "n_samples"
        available <- values[[source]][is.finite(outcome)]
        stopifnot(!anyDuplicated(available$participant))
        d <- merge(tcga, available, by = keys[[source]])
        across <- median_by_cancer(d, "outcome")
        agg <- rho_test(across$stemness, across$outcome)
        individual <- rho_test(d$stemness, d$outcome)
        adjusted <- lm_term(outcome ~ stemness + factor(cancer) + purity, d)
        count(c(paste0(p, handles), paste0(b, "_cap_n")), nrow(d))
        count(c(paste0(p, "n_cancers"), paste0(a, "_cap_n")), nrow(across))
        export_rho(agg, c(paste0(p, "across_rho"), paste0(a, "_panel_rho")),
                   c(paste0(p, "across_p"), paste0(a, "_panel_p"), paste0(a, "_cap_p")))
        export_rho(individual, paste0(b, "_panel_rho"), paste0(b, "_panel_p"))
        p_lm(c(paste0(p, "lm_p"), paste0(b, "_cap_p")), adjusted)
        flow(paste0("ith_", source), source_rows = nrow(values[[source]]),
             source_with_outcome = nrow(available), expression_overlap = nrow(d),
             by_cancer = as.list(table(d$cancer)))
        diag(paste0("ith_", source), list(across = agg, medians = across, individual = individual,
                                        adjusted = adjusted))
    }
}

geo_series <- function(path) {
    con <- gzfile(path, open = "rt")
    on.exit(close(con))
    header <- character()
    repeat {
        line <- readLines(con, n = 1L)
        if (!length(line)) stop("GEO expression table not found: ", path)
        if (line == "!series_matrix_table_begin") break
        header <- c(header, line)
    }
    expression <- read_gzip(path, skip = length(header) + 1L, na.strings = c("null", "NA"), fill = TRUE)
    expression <- expression[!startsWith(ID_REF, "!")]
    metadata <- function(key) {
        entry <- header[startsWith(header, paste0("!Sample_", key, "\t"))]
        vapply(strsplit(entry, "\t", fixed = TRUE)[[1L]][-1L], function(x) gsub('"', "", x), "")
    }
    list(expression = expression, metadata = metadata)
}
array_expression <- function(geo, platform, primary_only = FALSE) {
    anno <- read_gzip(file.path(raw, paste0(platform, ".annot.gz")), skip = "ID\tGene title",
                  select = c("ID", "Gene symbol"), colClasses = "character", quote = "")
    source <- geo$metadata("source_name_ch1")
    ids <- geo$metadata("geo_accession")
    selected <- if (primary_only) ids[grepl("primary colorectal", source, ignore.case = TRUE)] else ids
    symbols <- trimws(anno[["Gene symbol"]][match(geo$expression$ID_REF, anno$ID)])
    symbols[grepl("///|;| / ", symbols)] <- NA_character_
    mat <- as.matrix(geo$expression[, ..selected])
    collapse_rows(mat, symbols)
}
expression_rho <- function(x, stem, immune = NULL, ifn = NULL) {
    sets <- list(stemness = stem)
    if (!is.null(ifn)) sets$ifn <- ifn
    score <- ssgsea(x, sets)
    response <- if (is.null(ifn)) sum_immune(immune_scores(x, immune)) else z(score["ifn", ])
    rho_test(z(score["stemness", ]), response)
}
geo_targets <- function(stem, immune, ifn) {
    geo <- file.path(raw, "geo")
    message("Scoring GSE39582 colorectal expression")
    crc <- geo_series(file.path(geo, "GSE39582_series_matrix.txt.gz"))
    x <- array_expression(crc, "GPL570", primary_only = TRUE)
    test <- expression_rho(x, stem, immune = immune)
    count("p4_crc_full_n", test$n)
    export_rho(test, "p4_crc_full_rho", "p4_crc_full_p")
    flow("colorectal_expression", deposited = ncol(crc$expression) - 1L, primary_tumor = ncol(x),
         matched_scores = test$n, symbols = nrow(x))
    rm(crc, x)
    gc()

    message("Scoring GSE81089 lung expression")
    lung <- read_gzip(file.path(geo, "GSE81089_FPKM_cufflinks.tsv.gz"), fill = TRUE)
    samples <- grep("T$", names(lung), value = TRUE)
    probe <- fread(file.path(tables, "gencode.v22.annotation.gene.probeMap"))
    symbols <- probe$gene[match(sub("\\..*$", "", lung[[1L]]), sub("\\..*$", "", probe$id))]
    x <- collapse_rows(as.matrix(lung[, ..samples]), symbols)
    test <- expression_rho(x, stem, immune = immune)
    count("p4_lung_rnaseq_n", test$n)
    export_rho(test, "p4_lung_rnaseq_rho", "p4_lung_rnaseq_p")
    flow("lung_expression", deposited = sum(grepl("^[Ll][0-9]+[NT]$", names(lung))),
         tumor = length(samples), matched_scores = test$n, symbols = nrow(x))
    rm(lung, x)
    gc()

    message("Scoring GSE30652 stem cell expression")
    esc <- geo_series(file.path(geo, "GSE30652_series_matrix.txt.gz"))
    x <- array_expression(esc, "GPL6947")
    test <- expression_rho(x, stem, ifn = ifn)
    export_rho(test, c("p6_esc_ifn_rho", "s11b_panel_esc_ifn_rho"),
               c("p6_esc_ifn_p", "s11b_panel_esc_ifn_p", "s11b_cap_esc_ifn_p"))
    flow("gse30652", deposited = ncol(esc$expression) - 1L, matched_scores = test$n,
         symbols = nrow(x), ifn_members = sum(rownames(x) %in% ifn))
}
erv_targets <- function(tcga) {
    workbook <- book("NIHMS717941-supplement-Table_S5.xlsx", sheet = "S5B_ERVExpressionRPM")
    dataset <- names(workbook)[grepl("^ERV", names(workbook))]
    workbook[, sample := vial(workbook[[1L]])]
    matched <- workbook[sample %in% tcga$sample]
    single <- matched[!(duplicated(sample) | duplicated(sample, fromLast = TRUE))]
    joined <- merge(tcga, single[, c("sample", dataset), with = FALSE], by = "sample")
    expression <- as.matrix(joined[, ..dataset])
    stopifnot(all(is.finite(expression)))
    dispersion <- apply(expression, 2L, IQR)
    y <- log2(expression[, dispersion > median(dispersion), drop = FALSE] + 1)
    fit <- vegan::rda(y ~ stemness + immune + Condition(cancer), data = joined)
    replicates <- 1000L
    seed <- 181821011L
    RNGkind("Mersenne-Twister", "Inversion", "Rejection")
    set.seed(seed)
    results$seeds$tcga_erv_rda <<- seed
    perm <- permute::shuffleSet(nrow(joined), nset = replicates)
    test <- anova(fit, by = "margin", model = "reduced", permutations = perm)
    probability <- test["stemness", "Pr(>F)"]
    exceedances <- round(probability * (nrow(perm) + 1) - 1)
    smoothed_rate <- (exceedances + 0.5) / (nrow(perm) + 1)
    mcse <- sqrt(nrow(perm) * smoothed_rate * (1 - smoothed_rate)) / (nrow(perm) + 1)
    convergence <- list(converged = is.finite(test["stemness", "F"]), permutations = nrow(perm),
                        exceedances = exceedances, f = test["stemness", "F"], seed = seed)
    put(c("p5_erv_rda_p", "f5d_panel_erv_p", "f5d_cap_erv_p"), probability, "resampling",
        mcse = mcse, diagnostics = convergence, n = nrow(joined))
    count(c("p5_erv_n_samples", "f5d_cap_n_samples"), nrow(joined))
    count("f5d_cap_n_ervs", ncol(y))
    count("p9_erv_rda_n_permutations", nrow(perm))
    flow("tcga_erv", workbook_rows = nrow(workbook), specimen_overlap = nrow(matched),
         unique_overlap = nrow(joined), input_features = length(dataset), retained_features = ncol(y))
    diag("tcga_erv", list(iqr = as.list(dispersion), retained = colnames(y), test = as.data.frame(test),
                         test_terms = rownames(test), mcse = mcse, permutation = convergence))
}
ccle_targets <- function(stem, ifn) {
    ccle <- read_gzip(list.files(raw, "^CCLE.*gct.gz$", full.names = TRUE), skip = 2L)
    features <- ccle$Description
    ccle[, c("Name", "Description") := NULL]
    x <- collapse_rows(as.matrix(ccle), features)
    score <- ssgsea(x, list(stemness = stem, ifn = ifn))
    d <- data.table(line = colnames(x), stemness = z(score["stemness", ]),
                    ifn = z(score["ifn", ]), tissue = sub("^[^_]*_", "", colnames(x)))
    eligible <- d[, .SD[.N > 10L], by = tissue]
    nonheme <- eligible[tissue != "HAEMATOPOIETIC_AND_LYMPHOID_TISSUE"]
    test <- rho_test(eligible$stemness, eligible$ifn)
    export_rho(test, c("p6_ccle_ifn_rho", "s11a_panel_ccle_ifn_rho"),
               c("p6_ccle_ifn_p", "s11a_panel_ccle_ifn_p", "s11a_cap_ccle_ifn_p"))
    adjusted <- lm_term(ifn ~ stemness + factor(tissue), eligible)
    nonheme_fit <- lm_term(ifn ~ stemness + factor(tissue), nonheme)
    p_lm("p6_ccle_ifn_tissue_p", adjusted)
    p_lm("p6_ccle_ifn_nonheme_p", nonheme_fit)
    count("p5_ccle_n_lines", nrow(d))
    flow("ccle", deposited_lines = nrow(d), deposited_features = nrow(ccle), mapped_symbols = nrow(x),
         tissue_eligible = nrow(eligible), nonhematopoietic = nrow(nonheme))
    diag("ccle_ifn", list(spearman = test, tissue = adjusted, nonheme = nonheme_fit,
                         n_by_tissue = as.list(table(d$tissue)), ifn_members = sum(rownames(x) %in% ifn)))

    erv <- x[grepl("^ERV", rownames(x)), , drop = FALSE]
    dispersion <- data.table(symbol = rownames(erv), median = apply(erv, 1L, median),
                             iqr = apply(erv, 1L, IQR))
    evaluable <- dispersion[median > 0, symbol]
    fit_gene <- function(symbol) {
        d[, response := log2(as.numeric(erv[symbol, ]) + 1)]
        list(unadjusted = lm_term(response ~ stemness, d),
             tissue = lm_term(response ~ stemness + factor(tissue), d))
    }
    named <- c("ERVK3-1", "ERV3-1", "ERVK13-1")
    tested <- union(evaluable, intersect(named, rownames(erv)))
    fits <- setNames(lapply(tested, fit_gene), tested)
    unadj <- vapply(fits[evaluable], function(fit) fit$unadjusted$p, 0)
    adj <- vapply(fits[evaluable], function(fit) fit$tissue$p, 0)
    unadj_bh <- p.adjust(unadj, "BH")
    adj_bh <- p.adjust(adj, "BH")
    negative <- evaluable[unadj_bh < 0.05 & vapply(fits[evaluable], function(fit) fit$unadjusted$estimate < 0, FALSE)]
    still_negative <- intersect(negative, evaluable[adj_bh < 0.05 &
        vapply(fits[evaluable], function(fit) fit$tissue$estimate < 0, FALSE)])
    count("p6_ccle_n_ervs", nrow(erv))
    count("p6_ccle_erv_n_expressed", length(evaluable))
    count("p6_ccle_erv_n_neg_sig", length(negative))
    count("p6_ccle_erv_n_sig_tissue", length(still_negative))
    for (symbol in named) {
        prefix <- paste0("s10_", gsub("-", "_", tolower(symbol)))
        ids <- paste0(prefix, c("_p_tissue", "_p_unadjusted"))
        if (symbol %in% names(fits)) {
            p_lm(ids[1L], fits[[symbol]]$tissue)
            p_lm(ids[2L], fits[[symbol]]$unadjusted)
        } else {
            missing_targets(ids, "source_unavailable", paste("18Q1 CCLE lacks panel-named feature", symbol))
        }
    }
    diag("ccle_erv", list(expression_filter = dispersion, models = fits,
                         unadjusted_bh = as.list(unadj_bh), tissue_bh = as.list(adj_bh)))
}

paper_constants_and_restrictions <- function() {
    put(c("p2_withincancer_cox_p_threshold", "f2b_cap_immune_padj_threshold",
          "p6_ccle_erv_padj_threshold", "f6a_cap_ifn_padj_threshold",
          "f6cd_cap_immunosuppressive_padj_threshold"), 0.05)
    count(c("f1c_cap_cox_ci_level", "p9_cox_ci_level"), 95)
    count(c("f6cd_cap_ccle_tissue_n_threshold", "s11a_cap_ccle_tissue_n_threshold"), 10)
    count("p4_ihc_n_cohorts", length(c("colorectal", "lung", "ovarian")))
    ihc_ids <- grep("^f3[abcd]_|^p4_crc_(ihc_|cd3_|immsig_cd3_)|^p4_lung_(ihc_|tcell_)|^p4_ov_",
                    target_ids, value = TRUE)
    missing_targets(ihc_ids, "restricted_data",
        paste0("Miranda et al. (2019), doi:10.1073/pnas.1818210116, p. 9028, Data Acquisition and Processing: ",
               "“For correlations between stemness scores and IHC-based immune cell counts, immune cell ",
               "infiltration data were provided by the authors of the respective studies (29).” ",
               "Matched contributor records are absent from data/raw/."))
    sc_ids <- grep("^f6b_|^p6_sc_", target_ids, value = TRUE)
    missing_targets(sc_ids, "restricted_data",
        paste0("Miranda et al. (2019), doi:10.1073/pnas.1818210116, p. 9028, Data Acquisition and Processing: ",
               "“We accessed the scRNA-seq data and tSNE embeddings in Lambrechts et al. (28) from EBI ",
               "(E-MTAB-6149), while cell type annotations and anonymized patient codes were provided by the authors.” ",
               "The author-provided annotations and patient crosswalk are absent from data/raw/."))
}
main <- function() {
    on.exit(unlink(scratch, recursive = TRUE))
    lock <- jsonlite::read_json("env/renv.lock")
    stopifnot(as.character(getRversion()) == lock$R$Version)
    packages <- c("data.table", "yaml", "jsonlite", "readxl", "GSVA", "xCell", "GSEABase",
                  "survival", "vegan", "permute", "reactome.db", "org.Hs.eg.db", "AnnotationDbi")
    versions <- setNames(vapply(packages, function(p) as.character(packageVersion(p)), ""), packages)
    expected <- vapply(lock$Packages[packages], function(p) p$Version, "")
    stopifnot(identical(unname(versions), as.character(package_version(expected))))
    results$environment <<- list(r = as.character(getRversion()), packages = as.list(versions),
                                 platform = R.version$platform, rng = RNGkind())
    paper_constants_and_restrictions()
    stem <- stem_genes()
    immune <- immune_definition()
    ifn <- ifn_genes()
    diag("signatures", list(stemness = length(stem), ifn = length(ifn),
                            xcell = as.list(table(immune$cell_type))))
    stages <- list(geo = function() geo_targets(stem, immune, ifn),
                   ccle = function() ccle_targets(stem, ifn),
                   tcga = function() tcga_expression(stem, immune))
    for (label in names(stages)) {
        message("Starting ", label)
        if (label == "tcga") tcga <- stages[[label]]() else stages[[label]]()
    }
    count("p2_tcga_n_samples", nrow(tcga))
    count("p2_tcga_n_cancer_types", uniqueN(tcga$cancer))
    pi <- panimmune()
    message("Fitting TCGA survival, immune, heterogeneity and ERV models")
    survival_targets(tcga)
    immune_targets(tcga)
    ith_targets(tcga, pi)
    erv_targets(tcga)
    stopifnot(!any(vapply(results$values, is.null, FALSE)))
    path <- tempfile("anchor-", tmpdir = "results", fileext = ".json")
    on.exit(unlink(path), add = TRUE)
    jsonlite::write_json(results, path, digits = I(17L), auto_unbox = TRUE, pretty = TRUE, na = "null")
    exported <- jsonlite::read_json(path)
    stopifnot(identical(names(exported$values), target_ids))
    for (id in target_ids) {
        value <- results$values[[id]]$value
        roundtrip <- exported$values[[id]]$value
        stopifnot(if (is.na(value)) is.null(roundtrip) else identical(as.double(value), as.double(roundtrip)))
    }
    stopifnot(file.rename(path, "results/repro_anchor.json"))
    message("Exported ", length(target_ids), " targets")
}
withCallingHandlers(main(), warning = function(w) {
    results$warnings[[length(results$warnings) + 1L]] <<- conditionMessage(w)
})
