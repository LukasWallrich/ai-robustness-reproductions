# Step 02: Run all TCGA statistical analyses:
# - Survival (Fig. 1B, Fig. 1C, pan-cancer stratified Cox)
# - Immune across-cancer, CIBERSORT, Subtypes (BRCA, UCEC, SKCM), Purity (Fig. 2, p. 3-4)
# - Intratumoral heterogeneity: Andor et al. & Thorsson et al. (Fig. 4)
# - ERV partial Redundancy Analysis with fixed-seed permutation test (Fig. 5D)
# Saves checkpoint: analysis/02_recode/checkpoints/tcga_results.rds

suppressPackageStartupMessages({
  library(data.table)
  library(readxl)
  library(survival)
  library(Biobase)
  library(genefilter)
  library(vegan)
})

ckpt_in  <- "analysis/02_recode/checkpoints/tcga_scores.rds"
ckpt_out <- "analysis/02_recode/checkpoints/tcga_results.rds"
stopifnot(file.exists(ckpt_in))

sc <- readRDS(ckpt_in)
meta <- data.table::copy(sc$meta)
cancers_21 <- sort(unique(meta$cancer_type))

results <- list()
diagnostics <- list()
row_flow <- sc$row_flow

# ---------------------------------------------------------------------------
# 1. Core TCGA counts
# ---------------------------------------------------------------------------
results$p2_tcga_n_samples <- nrow(meta)
results$p2_tcga_n_cancer_types <- length(cancers_21)

# ---------------------------------------------------------------------------
# 2. Survival analyses (Liu et al. TCGA-CDR)
# ---------------------------------------------------------------------------
message("[02_tcga_analyses] Running TCGA survival analyses...")
liu_raw <- readxl::read_excel("data/raw/tcga/TCGA-CDR-SupplementalTableS1.xlsx", sheet = "TCGA-CDR")
liu <- data.table::as.data.table(liu_raw)
liu_sub <- liu[, .(
  patient_id = trimws(as.character(bcr_patient_barcode)),
  liu_type   = trimws(as.character(type)),
  age        = suppressWarnings(as.numeric(age_at_initial_pathologic_diagnosis)),
  OS         = suppressWarnings(as.numeric(OS)),
  OS.time    = suppressWarnings(as.numeric(OS.time)),
  redaction  = trimws(as.character(Redaction))
)]
liu_sub <- liu_sub[!duplicated(patient_id)]

surv_dt <- merge(meta, liu_sub, by = "patient_id", all.x = TRUE, sort = FALSE)
surv_valid <- surv_dt[!is.na(OS) & !is.na(OS.time) & OS.time >= 0]
row_flow[[length(row_flow) + 1L]] <- list(step = "tcga_survival_valid_os", n = nrow(surv_valid))

# Per-cancer median stemness, median OS (KM), and within-cancer Cox (age + purity)
per_cancer_list <- lapply(cancers_21, function(ct) {
  sub_all <- meta[cancer_type == ct]
  sub_os  <- surv_valid[cancer_type == ct]
  km <- survival::survfit(survival::Surv(OS.time, OS) ~ 1, data = sub_os)
  med_os <- unname(summary(km)$table["median"])
  # Within-cancer Cox controlling for age and purity (Fig. 1C caption)
  sub_cox <- sub_os[!is.na(age) & !is.na(purity)]
  fit <- survival::coxph(survival::Surv(OS.time, OS) ~ stemness + age + purity, data = sub_cox)
  sfit <- summary(fit)$coefficients
  ci <- confint(fit, level = 0.95)["stemness", ]
  zph <- tryCatch(survival::cox.zph(fit), error = function(e) NULL)
  zph_p_stem <- if (!is.null(zph)) as.numeric(zph$table["stemness", "p"]) else NA_real_
  zph_p_glob <- if (!is.null(zph)) as.numeric(zph$table["GLOBAL", "p"]) else NA_real_
  data.table::data.table(
    cancer_type = ct,
    n_samples = nrow(sub_all),
    n_os = nrow(sub_os),
    n_cox = nrow(sub_cox),
    median_stemness = median(sub_all$stemness, na.rm = TRUE),
    median_immune = median(sub_all$immune_signature, na.rm = TRUE),
    median_os_km = as.numeric(med_os),
    median_os_evaluable = !is.na(med_os),
    median_os_for_rank = ifelse(is.na(med_os), Inf, as.numeric(med_os)),
    cox_loghr = as.numeric(sfit["stemness", "coef"]),
    cox_se = as.numeric(sfit["stemness", "se(coef)"]),
    cox_p = as.numeric(sfit["stemness", "Pr(>|z|)"]),
    cox_ci_lo = as.numeric(ci[1L]),
    cox_ci_hi = as.numeric(ci[2L]),
    cox_zph_stem_p = zph_p_stem,
    cox_zph_global_p = zph_p_glob
  )
})
per_cancer <- data.table::rbindlist(per_cancer_list)
diagnostics$per_cancer_survival <- per_cancer

# Fig. 1B: Across-cancer Spearman correlation between median stemness and median OS (unreached = Inf -> tied top rank)
surv_across_ct <- suppressWarnings(
  cor.test(per_cancer$median_stemness, per_cancer$median_os_for_rank, method = "spearman")
)
results$p2_surv_across_rho <- unname(as.numeric(surv_across_ct$estimate))
results$p2_surv_across_p   <- as.numeric(surv_across_ct$p.value)
results$p2_surv_across_n   <- nrow(per_cancer)

# Fig. 1C: Within-cancer Cox favorable count (logHR < 0 and p < 0.05) and hazard trend across cancers
results$p2_withincancer_cox_n_favorable <- sum(per_cancer$cox_loghr < 0 & per_cancer$cox_p < 0.05, na.rm = TRUE)
diagnostics$withincancer_cox_n_adverse  <- sum(per_cancer$cox_loghr > 0 & per_cancer$cox_p < 0.05, na.rm = TRUE)

hazard_trend_ct <- suppressWarnings(
  cor.test(per_cancer$median_stemness, per_cancer$cox_loghr, method = "spearman")
)
results$p2_hazard_trend_rho <- unname(as.numeric(hazard_trend_ct$estimate))
results$p2_hazard_trend_p   <- as.numeric(hazard_trend_ct$p.value)

# Pan-cancer Cox stratified by cancer type (Methods p. 9021, 9028)
pan_cox <- survival::coxph(survival::Surv(OS.time, OS) ~ stemness + strata(cancer_type), data = surv_valid)
pan_cox_sum <- summary(pan_cox)$coefficients["stemness", ]
pan_cox_zph <- tryCatch(survival::cox.zph(pan_cox), error = function(e) NULL)
results$p2_pancancer_cox_loghr <- as.numeric(pan_cox_sum["coef"])
results$p2_pancancer_cox_se    <- as.numeric(pan_cox_sum["se(coef)"])
results$p2_pancancer_cox_p     <- as.numeric(pan_cox_sum["Pr(>|z|)"])

# Sensitivity check: pan-cancer Cox controlling for purity (and age + purity)
pan_cox_pur <- survival::coxph(survival::Surv(OS.time, OS) ~ stemness + purity + strata(cancer_type), data = surv_valid)
diagnostics$pancancer_cox_purity <- list(
  coef = as.numeric(summary(pan_cox_pur)$coefficients["stemness", "coef"]),
  se   = as.numeric(summary(pan_cox_pur)$coefficients["stemness", "se(coef)"]),
  p    = as.numeric(summary(pan_cox_pur)$coefficients["stemness", "Pr(>|z|)"]),
  zph_p = if (!is.null(pan_cox_zph)) as.numeric(pan_cox_zph$table["stemness", "p"]) else NA_real_
)

# ---------------------------------------------------------------------------
# 3. Across-cancer immune & pan-cancer purity-stemness
# ---------------------------------------------------------------------------
message("[02_tcga_analyses] Running immune across-cancer and purity-stemness models...")
immune_across_ct <- suppressWarnings(
  cor.test(per_cancer$median_stemness, per_cancer$median_immune, method = "spearman")
)
results$p4_across_immune_p <- as.numeric(immune_across_ct$p.value)
diagnostics$across_immune_rho <- unname(as.numeric(immune_across_ct$estimate))

pur_lm <- lm(stemness ~ purity + cancer_type, data = meta)
pur_sum <- summary(pur_lm)$coefficients["purity", ]
results$p4_purity_stemness_p <- as.numeric(pur_sum["Pr(>|t|)"])
diagnostics$purity_stemness <- list(
  coef = as.numeric(pur_sum["Estimate"]),
  se   = as.numeric(pur_sum["Std. Error"]),
  t    = as.numeric(pur_sum["t value"]),
  p    = as.numeric(pur_sum["Pr(>|t|)"]),
  n    = stats::nobs(pur_lm)
)

# ---------------------------------------------------------------------------
# 4. CIBERSORT (Thorsson et al. PanImmune Table S1)
# ---------------------------------------------------------------------------
message("[02_tcga_analyses] Running CIBERSORT macrophage & CD8+ T cell linear models...")
thor_raw <- readxl::read_excel("data/raw/tcga/NIHMS958212-supplement-2.xlsx", sheet = "PanImmune_MS")
thor_names <- names(thor_raw)
# Note: Thorsson Table S1 has duplicate column names for aggregate vs sub-population cells;
# the final column is the aggregate 'Macrophages' fraction and 'T Cells CD8' is unique.
mac_col_idx <- tail(which(thor_names == "Macrophages"), 1L)
cd8_col_idx <- which(thor_names == "T Cells CD8")[1L]
ith_col_idx <- which(thor_names == "Intratumor Heterogeneity")[1L]
pid_col_idx <- which(thor_names == "TCGA Participant Barcode")[1L]
stopifnot(length(mac_col_idx) == 1L, length(cd8_col_idx) == 1L, length(ith_col_idx) == 1L)

thor_dt <- data.table::data.table(
  patient_id  = trimws(as.character(thor_raw[[pid_col_idx]])),
  macrophages = suppressWarnings(as.numeric(thor_raw[[mac_col_idx]])),
  cd8_tcells  = suppressWarnings(as.numeric(thor_raw[[cd8_col_idx]])),
  ith_score   = suppressWarnings(as.numeric(thor_raw[[ith_col_idx]]))
)
thor_dt <- thor_dt[!duplicated(patient_id)]

cib_dt <- merge(meta, thor_dt, by = "patient_id", all = FALSE, sort = FALSE)
cib_mac_fit <- lm(macrophages ~ stemness + cancer_type, data = cib_dt[!is.na(macrophages)])
cib_cd8_fit <- lm(cd8_tcells  ~ stemness + cancer_type, data = cib_dt[!is.na(cd8_tcells)])
mac_sum <- summary(cib_mac_fit)$coefficients["stemness", ]
cd8_sum <- summary(cib_cd8_fit)$coefficients["stemness", ]
# Conservative bound that holds for both cell fractions ("P < 10^-15 for both cell fractions")
results$p3_cibersort_lm_p <- max(as.numeric(mac_sum["Pr(>|t|)"]), as.numeric(cd8_sum["Pr(>|t|)"]))
diagnostics$cibersort <- list(
  macrophages = list(n = stats::nobs(cib_mac_fit), coef = as.numeric(mac_sum["Estimate"]),
                     se = as.numeric(mac_sum["Std. Error"]), p = as.numeric(mac_sum["Pr(>|t|)"])),
  cd8_tcells  = list(n = stats::nobs(cib_cd8_fit), coef = as.numeric(cd8_sum["Estimate"]),
                     se = as.numeric(cd8_sum["Std. Error"]), p = as.numeric(cd8_sum["Pr(>|t|)"]))
)

# ---------------------------------------------------------------------------
# 5. Subtype-adjusted linear models (BRCA, UCEC, SKCM; Fig. 2C & p. 4)
# ---------------------------------------------------------------------------
message("[02_tcga_analyses] Running subtype- and purity-adjusted linear models (BRCA, UCEC, SKCM)...")
sub_raw <- data.table::fread("data/raw/tcga/TCGASubtype.20170308.tsv", data.table = TRUE)
sub_raw[, patient_id := substr(trimws(as.character(pan.samplesID)), 1L, 12L)]
sub_raw <- sub_raw[!duplicated(patient_id)]

# BRCA: 4 molecular subtypes shown in Fig. 2C (Basal, Her2, LumA, LumB)
brca_dt <- merge(meta[cancer_type == "BRCA"], sub_raw[, .(patient_id, subtype = Subtype_mRNA)],
                 by = "patient_id", all = FALSE)
brca_dt <- brca_dt[subtype %in% c("Basal", "Her2", "LumA", "LumB")]
brca_fit <- lm(immune_signature ~ stemness + subtype + purity, data = brca_dt)
brca_sum <- summary(brca_fit)$coefficients["stemness", ]

# UCEC: 4 molecular subtypes shown in Fig. 2C (CN_HIGH, CN_LOW, MSI, POLE)
ucec_dt <- merge(meta[cancer_type == "UCEC"], sub_raw[, .(patient_id, subtype = Subtype_Selected)],
                 by = "patient_id", all = FALSE)
ucec_dt <- ucec_dt[subtype %in% c("UCEC.CN_HIGH", "UCEC.CN_LOW", "UCEC.MSI", "UCEC.POLE")]
ucec_fit <- lm(immune_signature ~ stemness + subtype + purity, data = ucec_dt)
ucec_sum <- summary(ucec_fit)$coefficients["stemness", ]

# SKCM: primary (01) vs metastatic (06, 07)
skcm_dt <- data.table::copy(meta[cancer_type == "SKCM"])
skcm_dt[, subtype := ifelse(sample_code == "01", "primary", "metastatic")]
skcm_fit <- lm(immune_signature ~ stemness + subtype + purity, data = skcm_dt)
skcm_sum <- summary(skcm_fit)$coefficients["stemness", ]

sub_p_raw <- c(
  BRCA = as.numeric(brca_sum["Pr(>|t|)"]),
  UCEC = as.numeric(ucec_sum["Pr(>|t|)"]),
  SKCM = as.numeric(skcm_sum["Pr(>|t|)"])
)
sub_p_adj <- p.adjust(sub_p_raw, method = "BH")
results$p4_subtype_lm_p      <- max(sub_p_raw)
results$f2c_cap_subtype_padj <- max(sub_p_adj)
diagnostics$subtypes <- list(
  BRCA = list(n = nrow(brca_dt), coef = as.numeric(brca_sum["Estimate"]),
              se = as.numeric(brca_sum["Std. Error"]), p = sub_p_raw[["BRCA"]], padj = sub_p_adj[["BRCA"]]),
  UCEC = list(n = nrow(ucec_dt), coef = as.numeric(ucec_sum["Estimate"]),
              se = as.numeric(ucec_sum["Std. Error"]), p = sub_p_raw[["UCEC"]], padj = sub_p_adj[["UCEC"]]),
  SKCM = list(n = nrow(skcm_dt), coef = as.numeric(skcm_sum["Estimate"]),
              se = as.numeric(skcm_sum["Std. Error"]), p = sub_p_raw[["SKCM"]], padj = sub_p_adj[["SKCM"]])
)

# ---------------------------------------------------------------------------
# 6. Intratumoral Heterogeneity: Andor et al. (Fig. 4A-B) & Thorsson et al. (Fig. 4C-D)
# ---------------------------------------------------------------------------
message("[02_tcga_analyses] Running intratumoral heterogeneity analyses (Andor & Thorsson)...")
andor_raw <- readxl::read_excel("data/raw/tcga/41591_2016_BFnm3984_MOESM9_ESM.xlsx", sheet = "e,g")
andor_dt <- data.table::as.data.table(andor_raw)
data.table::setnames(andor_dt, c("patient_id", "andor_cancer", "clone_size"))
andor_dt[, patient_id := trimws(as.character(patient_id))]
andor_clones <- andor_dt[!is.na(patient_id) & nzchar(patient_id), .(n_clones = .N), by = patient_id]

andor_m <- merge(meta, andor_clones, by = "patient_id", all = FALSE, sort = FALSE)
row_flow[[length(row_flow) + 1L]] <- list(step = "tcga_ith_andor_overlap", n = nrow(andor_m),
                                          n_cancers = length(unique(andor_m$cancer_type)))

andor_by_ct <- andor_m[, .(
  n = .N,
  median_stemness = median(stemness, na.rm = TRUE),
  median_clones   = median(n_clones, na.rm = TRUE)
), by = cancer_type][order(cancer_type)]

andor_across_ct <- suppressWarnings(
  cor.test(andor_by_ct$median_stemness, andor_by_ct$median_clones, method = "spearman")
)
andor_pat_ct <- suppressWarnings(
  cor.test(andor_m$stemness, andor_m$n_clones, method = "spearman")
)
andor_lm_pur <- lm(n_clones ~ stemness + cancer_type + purity, data = andor_m)
andor_lm_nop <- lm(n_clones ~ stemness + cancer_type, data = andor_m)
andor_lm_pur_sum <- summary(andor_lm_pur)$coefficients["stemness", ]
andor_lm_nop_sum <- summary(andor_lm_nop)$coefficients["stemness", ]

results$p4_ith_andor_n_patients <- nrow(andor_m)
results$p4_ith_andor_n_cancers  <- nrow(andor_by_ct)
results$p4_ith_andor_across_rho <- unname(as.numeric(andor_across_ct$estimate))
results$p4_ith_andor_across_p   <- as.numeric(andor_across_ct$p.value)
results$p4_ith_andor_lm_p       <- as.numeric(andor_lm_pur_sum["Pr(>|t|)"])
results$f4b_panel_rho           <- unname(as.numeric(andor_pat_ct$estimate))
results$f4b_panel_p             <- as.numeric(andor_pat_ct$p.value)
diagnostics$andor <- list(
  per_cancer = andor_by_ct,
  lm_with_purity = list(coef = as.numeric(andor_lm_pur_sum["Estimate"]),
                        se = as.numeric(andor_lm_pur_sum["Std. Error"]),
                        p = as.numeric(andor_lm_pur_sum["Pr(>|t|)"])),
  lm_without_purity = list(coef = as.numeric(andor_lm_nop_sum["Estimate"]),
                           se = as.numeric(andor_lm_nop_sum["Std. Error"]),
                           p = as.numeric(andor_lm_nop_sum["Pr(>|t|)"]))
)

# Thorsson ITH
thor_ith_m <- merge(meta, thor_dt[!is.na(ith_score), .(patient_id, ith_score)],
                    by = "patient_id", all = FALSE, sort = FALSE)
row_flow[[length(row_flow) + 1L]] <- list(step = "tcga_ith_thorsson_overlap", n = nrow(thor_ith_m),
                                          n_cancers = length(unique(thor_ith_m$cancer_type)))

thor_by_ct <- thor_ith_m[, .(
  n = .N,
  median_stemness = median(stemness, na.rm = TRUE),
  median_ith      = median(ith_score, na.rm = TRUE)
), by = cancer_type][order(cancer_type)]

thor_across_ct <- suppressWarnings(
  cor.test(thor_by_ct$median_stemness, thor_by_ct$median_ith, method = "spearman")
)
thor_pat_ct <- suppressWarnings(
  cor.test(thor_ith_m$stemness, thor_ith_m$ith_score, method = "spearman")
)
thor_lm_pur <- lm(ith_score ~ stemness + cancer_type + purity, data = thor_ith_m)
thor_lm_nop <- lm(ith_score ~ stemness + cancer_type, data = thor_ith_m)
thor_lm_pur_sum <- summary(thor_lm_pur)$coefficients["stemness", ]
thor_lm_nop_sum <- summary(thor_lm_nop)$coefficients["stemness", ]

results$p4_ith_thorsson_n_samples  <- nrow(thor_ith_m)
results$p4_ith_thorsson_n_cancers  <- nrow(thor_by_ct)
results$p4_ith_thorsson_across_rho <- unname(as.numeric(thor_across_ct$estimate))
results$p4_ith_thorsson_across_p   <- as.numeric(thor_across_ct$p.value)
results$p4_ith_thorsson_lm_p       <- as.numeric(thor_lm_pur_sum["Pr(>|t|)"])
results$f4d_panel_rho              <- unname(as.numeric(thor_pat_ct$estimate))
results$f4d_panel_p                <- as.numeric(thor_pat_ct$p.value)
diagnostics$thorsson_ith <- list(
  per_cancer = thor_by_ct,
  lm_with_purity = list(coef = as.numeric(thor_lm_pur_sum["Estimate"]),
                        se = as.numeric(thor_lm_pur_sum["Std. Error"]),
                        p = as.numeric(thor_lm_pur_sum["Pr(>|t|)"])),
  lm_without_purity = list(coef = as.numeric(thor_lm_nop_sum["Estimate"]),
                           se = as.numeric(thor_lm_nop_sum["Std. Error"]),
                           p = as.numeric(thor_lm_nop_sum["Pr(>|t|)"]))
)

# ---------------------------------------------------------------------------
# 7. ERV Partial Redundancy Analysis (Rooney et al. Table S5B; Fig. 5D)
# ---------------------------------------------------------------------------
message("[02_tcga_analyses] Running TCGA ERV partial Redundancy Analysis (1,000 permutations)...")
rooney_raw <- readxl::read_excel("data/raw/tcga/NIHMS717941-supplement-Table_S5.xlsx",
                                 sheet = "S5B_ERVExpressionRPM")
rooney_dt <- data.table::as.data.table(rooney_raw)
id_col <- names(rooney_dt)[1L]
erv_cols <- setdiff(names(rooney_dt), c(id_col, "Provenance"))
rooney_tcga <- rooney_dt[Provenance == "TCGA"]
rooney_tcga[, sample_id := substr(trimws(as.character(get(id_col))), 1L, 16L)]
# Drop duplicate 16-char sample IDs consistently with Methods duplicate exclusion
dup_erv_sids <- rooney_tcga[, .N, by = sample_id][N > 1L, sample_id]
rooney_tcga <- rooney_tcga[!(sample_id %in% dup_erv_sids)]

erv_m <- merge(meta[, .(sample_id, cancer_type, stemness, immune_signature)],
               rooney_tcga[, c("sample_id", erv_cols), with = FALSE],
               by = "sample_id", all = FALSE, sort = FALSE)
row_flow[[length(row_flow) + 1L]] <- list(step = "tcga_erv_rooney_overlap", n = nrow(erv_m),
                                          n_ervs_raw = length(erv_cols),
                                          dropped_dup_rooney_samples = length(dup_erv_sids))

erv_mat <- as.matrix(erv_m[, erv_cols, with = FALSE])
storage.mode(erv_mat) <- "numeric"
erv_log <- log2(erv_mat + 1)
# genefilter::varFilter operates on ExpressionSet (features x samples)
erv_eset <- Biobase::ExpressionSet(assayData = t(erv_log))
erv_filt_eset <- genefilter::varFilter(erv_eset, var.func = stats::IQR, var.cutoff = 0.5, filterByQuantile = TRUE)
erv_filt <- t(Biobase::exprs(erv_filt_eset))
n_ervs_filt <- ncol(erv_filt)
message(sprintf("[02_tcga_analyses] Variance-filtered ERVs: %d of %d across %d samples.",
                n_ervs_filt, length(erv_cols), nrow(erv_filt)))

rda_fit <- vegan::rda(erv_filt ~ stemness + immune_signature + Condition(cancer_type), data = erv_m)
rda_seed <- 20190430L
n_perm <- 1000L
set.seed(rda_seed)
rda_anova <- vegan::anova.cca(rda_fit, by = "margin", permutations = n_perm)
p_erv_stem <- as.numeric(rda_anova["stemness", "Pr(>F)"])
f_erv_stem <- as.numeric(rda_anova["stemness", "F"])
mcse_erv   <- sqrt(p_erv_stem * (1 - p_erv_stem) / n_perm)

# Stability diagnostic with a second independent seed
set.seed(20190431L)
rda_anova_check <- vegan::anova.cca(rda_fit, by = "margin", permutations = n_perm)
p_erv_stem_check <- as.numeric(rda_anova_check["stemness", "Pr(>F)"])

results$p5_erv_n_samples <- nrow(erv_m)
results$f5d_cap_n_ervs   <- n_ervs_filt
results$p5_erv_rda_p     <- p_erv_stem
results$p5_erv_rda_mcse  <- mcse_erv
diagnostics$erv_rda <- list(
  seed = rda_seed,
  n_permutations = n_perm,
  n_samples = nrow(erv_m),
  n_ervs_selected = n_ervs_filt,
  selected_ervs = colnames(erv_filt),
  stemness_F = f_erv_stem,
  stemness_p = p_erv_stem,
  stemness_mcse = mcse_erv,
  stemness_p_seed2 = p_erv_stem_check,
  immune_F = as.numeric(rda_anova["immune_signature", "F"]),
  immune_p = as.numeric(rda_anova["immune_signature", "Pr(>F)"]),
  converged = TRUE
)

out <- list(
  results = results,
  diagnostics = diagnostics,
  row_flow = row_flow
)
saveRDS(out, ckpt_out)
message("[02_tcga_analyses] Saved checkpoint to ", ckpt_out)
