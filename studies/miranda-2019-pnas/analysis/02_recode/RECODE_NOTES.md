# Methods Recode Notes — Miranda et al. (2019), PNAS 116(18):9020–9029

All methodological choices below were selected from the Methods text (`intake/paper.pdf`, p. 9 / journal p. 9028; `intake/supplement.pdf`), captions, and input codebook (`intake/codebook/data_layouts.md`, `intake/rights.md`) **prior to running the statistical analyses**, without tuning to printed results.

---

## 1. Pipeline Architecture and Checkpoints

Executed from the study root (`/home/lukas/.cache/ai-repro-packets/miranda-2019-pnas/3B`) via `bash analysis/02_recode/run.sh`, using the isolated R 4.6.1 / Bioconductor 3.23 library restored by `bash env/restore.sh` (`R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library" Rscript --vanilla`):

1. `analysis/02_recode/helpers.R`: shared loaders for Dataset S1A, Reactome IFN $\alpha/\beta$, GENCODE v22/v36 gene mapping, GEO series matrices / GPL annotation tables, highest-mean transcript collapsing, `GSVA::ssgseaParam(..., normalize = FALSE)`, `xCell::rawEnrichmentAnalysis`, and Spearman correlation helper.
2. `analysis/02_recode/01_tcga_scores.R` $\rightarrow$ checkpoint `analysis/02_recode/checkpoints/tcga_scores.rds`: two-pass streaming computation across the 21 Aran-defined solid TCGA cancers (`n = 8,381` samples), computing ssGSEA stemness, ssGSEA Reactome IFN $\alpha/\beta$, and exact global `xCell::rawEnrichmentAnalysis` immune signatures.
3. `analysis/02_recode/02_tcga_analyses.R` $\rightarrow$ checkpoint `analysis/02_recode/checkpoints/tcga_results.rds`: TCGA survival (KM median OS, within-cancer Cox with `cox.zph`, pan-cancer stratified Cox), across-cancer immune, purity-stemness, CIBERSORT, molecular-subtype models (BRCA, UCEC, SKCM), intratumoral heterogeneity (Andor et al. and Thorsson et al.), and TCGA ERV partial redundancy analysis (`vegan::rda`, 1,000 permutations, fixed seed `20190430`).
4. `analysis/02_recode/03_geo_ccle_analyses.R` $\rightarrow$ checkpoint `analysis/02_recode/checkpoints/external_results.rds`: GEO GSE39582 (CRC microarray, $n = 585$), GEO GSE81089 (lung RNA-seq, $n = 199$ tumor samples), CCLE DepMap 18Q1 RNA-seq RPKM ($n = 1,048$ cell lines; 11 ERVs and Type I IFN), and GEO GSE30652 (non-neoplastic stem cells, $n = 239$).
5. `analysis/02_recode/04_export_results.R` $\rightarrow$ `results/repro_recode.json`: assembles all 136 targets from `intake/targets.yaml` (91 computable numeric targets + 45 `restricted_data` targets) conforming to `rubrics/result_contract.md` section 2.

---

## 2. Methodological Choices, Ambiguities, Alternatives, and Software Defaults

### 2.1 TCGA Cohort Construction, Gene Mapping, and Duplicate Handling
- **Methods text (p. 9028):** Access RNA-seq as FPKM-UQ across the 21 solid cancer types; merge across cancers; for genes with multiple annotated transcripts select the transcript with highest expression; filter to primary samples (except melanoma, including metastases); remove patients with duplicate samples; remove patients without a consensus purity estimate (CPE) in Aran et al. (2015).
- **Choice:**
  - The 21 solid cancers are the exact 21 cohorts in `data/raw/tcga/ncomms9971-s2.xlsx` (`ACC, BLCA, BRCA, CESC, COAD, GBM, HNSC, KICH, KIRC, KIRP, LGG, LIHC, LUAD, LUSC, OV, PRAD, READ, SKCM, THCA, UCEC, UCS`).
  - Staged UCSC Xena STAR FPKM-UQ matrices (`data/raw/TCGA-*.star_fpkm-uq.tsv.gz`, stored as $\log_2(\text{FPKM-UQ} + 1)$) are back-transformed to linear $\text{FPKM-UQ} = \max(2^x - 1, 0)$ before computing global per-transcript mean expression across all 9,267 raw samples in the 21 cancers (note: within-sample ranks for ssGSEA and xCell are invariant to monotonic $\log_2(x+1)$ vs. linear scaling).
  - Ensembl gene IDs (version-stripped) are mapped to HGNC symbols using `data/raw/tcga/gencode.v22.annotation.gene.probeMap` (matching the historical GDC GENCODE v22 annotation active during the 2018–2019 study, mapping 109/109 stemness genes including `SKIV2L2`, `ZNF788`, `C14orf166`, `RARS`, `IARS`, `GARS`, which were renamed in GENCODE v36), with `data/raw/gencode.v36.annotation.gtf.gene.probemap` as fallback for Ensembl IDs introduced after v22. This collapses 60,660 Ensembl IDs to 58,579 unique HGNC symbols (stemness: 109/109; Reactome IFN $\alpha/\beta$: 57/57; xCell reference genes: 10,804/10,808).
  - Sample type filter: barcode sample code `"01"` for all 20 non-SKCM cancers; `"01"`, `"06"`, and `"07"` (primary + metastatic + additional metastatic) for SKCM (`9,267 -> 8,527`).
  - Duplicate-patient filter: literal reading of "removed patients with duplicate samples" drops all samples belonging to any 12-character patient barcode with $>1$ retained sample (56 patients dropped; `8,527 -> 8,415`).
  - Aran CPE join: exact 16-character specimen barcode (`Sample ID`) join to non-NA `CPE` rows (`8,415 -> 8,381` across 21 cancers).
- **Alternatives:**
  - Retaining one sample per duplicated patient instead of dropping duplicated patients (~56 additional patients).
  - Matching Aran CPE on 15-character sample-type barcode (`8,383`) or 12-character participant barcode (`8,408`) instead of exact 16-character vial barcode.
  - Using GENCODE v36 symbols directly (maps 103/109 stemness genes unless 6 HGNC aliases are mapped).
  - Selecting highest-mean transcript after sample filtering rather than across all merged raw samples, or using median/max expression rather than mean expression.

### 2.2 ssGSEA and xCell Software Defaults
- **Methods text (p. 9028):** GSVA ssGSEA without normalization, then z-scored within each dataset; `xCell::rawEnrichmentAnalysis` omitting `[0,1]` scaling and spillover correction; immune signature = sum of z-scored `CD8+ T-cells`, `NK cells`, and `B-cells`.
- **Choice & software defaults:**
  - `GSVA` v2.6.15 parameter-object API: `GSVA::ssgseaParam(exprData, geneSets, alpha = 0.25, normalize = FALSE)` (default `alpha = 0.25`, `minSize = 1`, `maxSize = Inf`, `checkNA = "auto"`), followed by `GSVA::gsva()`.
  - Because ssGSEA with `normalize = FALSE` and `xCell`'s per-column `rank()` are strictly column-independent, `01_tcga_scores.R` streams per-cancer blocks to keep peak RAM below 1 GB, then performs the exact global `scores - apply(scores, 1, min)` subtraction, cell-type signature averaging (`CD8+ T-cells`, `NK cells`, `B-cells`), and pan-TCGA z-scoring across all 8,381 samples together. This is mathematically identical to running on a single 58,579 $\times$ 8,381 matrix.
  - Immune signature is the un-rescaled sum of the three pan-dataset z-scores (`cd8_z + nk_z + b_z`), matching Methods p. 9028 and Fig. 2C axis scales.
- **Alternatives:** Z-scoring stemness/immune scores within each cancer type separately (ruled out by Fig. 1A showing between-cancer median shifts from $-1$ to $+2$); z-scoring the summed immune signature a second time (invariant for Spearman correlations and linear-model $P$ values).

### 2.3 Reactome Type I IFN Pathway Gene Set
- **Methods text (p. 9025, 9027):** "reactome IFN $\alpha/\beta$ pathway gene set".
- **Choice:** Extracted offline from locked `reactome.db` v1.96.0 (`R-HSA-909733`, `"Homo sapiens: Interferon alpha/beta signaling"`) mapped from Entrez Gene IDs to official HGNC symbols via locked `org.Hs.eg.db` v3.23.1 (57 unique symbols; overlap 57/57 in TCGA and CCLE, 49/57 in GSE30652).
- **Alternatives:** Historical MSigDB `REACTOME_INTERFERON_ALPHA_BETA_SIGNALING` GMT snapshot (not staged in `data/raw/`).

### 2.4 TCGA Survival Analyses (Fig. 1B–C and Pan-Cancer Cox)
- **Methods text (p. 9021, 9028):** Liu et al. (2018) `TCGA-CDR-SupplementalTableS1.xlsx` (`OS`, `OS.time`, `age_at_initial_pathologic_diagnosis`); within-cancer Cox controlling for patient age and tumor purity (Fig. 1C caption); pan-cancer Cox stratified by cancer type; 95% CIs; `cox.zph` diagnostics.
- **Choice & software defaults:**
  - Patients joined on 12-character `bcr_patient_barcode`, retaining `OS` and `OS.time >= 0` non-missing (`n = 8,334` across 21 cancers; `Redaction` rows retained because Methods do not specify redaction exclusions).
  - **Across-cancer median OS correlation (Fig. 1B, `n = 21`):** Kaplan-Meier median OS via `survival::survfit(Surv(OS.time, OS) ~ 1)` is not reached (`NA`) in 6 cancers (`KICH, KIRP, PRAD, READ, THCA, UCEC`). Because unreached medians are right-censored above all observed finite medians—and Fig. 1B plots gray points tied at the top of the median survival rank axis with $n = 21$—unreached medians are coded as `Inf` so `cor.test(..., method = "spearman")` assigns them tied top ranks.
  - **Within-cancer Cox (Fig. 1C):** `survival::coxph(Surv(OS.time, OS) ~ stemness + age + purity)` per cancer (default Efron tie handling, `survival` v3.8-13). Favorable count = number of cancers with $\log\text{HR} < 0$ and $P < 0.05$ (`0`; adverse count with $\log\text{HR} > 0$ and $P < 0.05$ is `10`). Hazard trend = Spearman correlation of per-cancer stemness $\log\text{HR}$ vs. per-cancer median stemness across all 21 cancers.
  - **Pan-cancer stratified Cox:** `survival::coxph(Surv(OS.time, OS) ~ stemness + strata(cancer_type))` (without purity, since the text states the primary stratified coefficient and then notes "This relationship held when controlling for tumor purity"). Sensitivity check adding `+ purity` gives $\log\text{HR} = 0.2268 \pm 0.0262$, $P = 4.95 \times 10^{-18}$ (nearly identical to primary $0.2283 \pm 0.0262$, $P = 2.85 \times 10^{-18}$).
  - **`cox.zph` PH diagnostics:** Significant stemness PH test ($P < 0.05$) occurred in 9 of 21 within-cancer models (`BLCA`, `BRCA`, `CESC`, `GBM`, `KICH`, `KIRP`, `LGG`, `LIHC`—global $P < 0.05$ in `BLCA, KIRP, LGG, LIHC, OV`) and in the pan-cancer stratified model ($P = 6.91 \times 10^{-6}$). Consistent with Methods p. 9028, PH violations were inspected/recorded without altering the Cox specification.
- **Alternatives:** Excluding cancers with unreached KM median OS ($n = 15$ instead of $n = 21$); excluding `OS.time == 0` or `Redaction == "Redacted"` rows; adding `age` and `purity` to the primary pan-cancer stratified Cox model.

### 2.5 CIBERSORT, Subtypes, and Purity (Fig. 2, pp. 3–4)
- **CIBERSORT (`p3_cibersort_lm_p`):**
  - **Choice:** Extracted `Macrophages` (aggregate monocyte + M0 + M1 + M2 fraction) and `T Cells CD8` from Thorsson et al. (ref. 26) `NIHMS958212-supplement-2.xlsx` (`PanImmune_MS`), fitting `lm(fraction ~ stemness + cancer_type)` (`n = 7,980`). Both associations are strongly significant in the reported directions: Macrophages $\hat{\beta} = +0.0437$ ($SE = 0.00187$, $P = 4.16 \times 10^{-117}$); CD8+ T cells $\hat{\beta} = -0.0140$ ($SE = 0.00109$, $P = 1.14 \times 10^{-37}$). Exported `max(p_mac, p_cd8) = 1.14e-37` as the single conservative bound holding for both fractions.
  - **Alternatives:** Summing `Macrophages.M0 + Macrophages.M1 + Macrophages.M2` (excluding Monocytes) from `TCGA.Kallisto.fullIDs.cibersort.relative.tsv` and matching on full barcode.
- **Molecular subtypes (`p4_subtype_lm_p`, `f2c_cap_subtype_padj`):**
  - **Choice:** `TCGASubtype.20170308.tsv` joined on 12-char participant ID: BRCA `Subtype_mRNA` in `{Basal, Her2, LumA, LumB}` (`n = 1,009`, excluding `Normal` to match the 4 molecular subtypes in Fig. 2C); UCEC `Subtype_Selected` in `{UCEC.CN_HIGH, UCEC.CN_LOW, UCEC.MSI, UCEC.POLE}` (`n = 502`); SKCM sample type from TCGA barcode (`primary` `"01"` vs. `metastatic` `"06"/"07"`, `n = 465`). Fitted `lm(immune_signature ~ stemness + subtype + purity)` in each cancer: BRCA $\hat{\beta} = -1.032$ ($P = 2.24 \times 10^{-30}$, $P_{\text{adj}} = 6.72 \times 10^{-30}$), UCEC $\hat{\beta} = -0.460$ ($P = 1.37 \times 10^{-6}$, $P_{\text{adj}} = 1.37 \times 10^{-6}$), SKCM $\hat{\beta} = -0.858$ ($P = 1.51 \times 10^{-11}$, $P_{\text{adj}} = 2.27 \times 10^{-11}$). Exported `max(p)` for `p4_subtype_lm_p` and `max(BH padj across the 3 cancers)` for `f2c_cap_subtype_padj`.
  - **Alternatives:** Including `Normal` in BRCA PAM50; omitting `purity` in Fig. 2C; computing separate within-subtype Spearman tests and BH-adjusting across all 10 subtype strata.
- **Purity vs. stemness (`p4_purity_stemness_p`):** `lm(stemness ~ purity + cancer_type)` across all 8,381 samples ($\hat{\beta} = 0.0229$, $SE = 0.0695$, $t = 0.329$, $P = 0.742$; mathematically identical $t$ and $P$ to `lm(purity ~ stemness + cancer_type)`).

### 2.6 Intratumoral Heterogeneity (Fig. 4)
- **Andor et al. (`p4_ith_andor_*`, `f4a_*`, `f4b_*`):**
  - **Choice:** Raw EXPANDS clone counts per patient from `41591_2016_BFnm3984_MOESM9_ESM.xlsx` (sheet `e,g`, row count per `TCGA ID`), joined to our TCGA cohort (`n = 945` patients across 11 cancers). Raw clone counts were chosen over `MOESM14_ESM.xlsx` (`CloneNumber(PurityNormalized)`) because Methods explicitly control for tumor purity in the linear model. Per-cancer medians for Fig. 4A are computed on the overlapping Andor cohort. Primary within-cancer linear model includes purity (`lm(n_clones ~ stemness + cancer_type + purity)`: $\hat{\beta} = 0.302$, $SE = 0.110$, $P = 0.00604$) for both `p4_ith_andor_lm_p` and `f4b_cap_p`, treating the Fig. 4B caption as a concise summary of the p. 4 text model.
  - **Alternatives:** Using `MOESM12_ESM.xlsx` (`a-e`, identical clone counts on 1,157 overlapping patients, 4 fewer non-STAD patients), using `MOESM14_ESM.xlsx` purity-normalized counts, using PyClone counts (`MOESM9` sheet `f,h`), using full-TCGA per-cancer median stemness in Fig. 4A, or omitting purity in `f4b_cap_p` ($\hat{\beta} = 0.194$, $SE = 0.116$, $P = 0.0951$).
- **Thorsson et al. (`p4_ith_thorsson_*`, `f4c_*`, `f4d_*`):**
  - **Choice:** `Intratumor Heterogeneity` from `NIHMS958212-supplement-2.xlsx` joined on 12-character participant ID (`n = 7,524` across 21 cancers). Primary linear model `lm(ith_score ~ stemness + cancer_type + purity)` ($\hat{\beta} = 0.0232$, $SE = 0.00206$, $P = 2.03 \times 10^{-29}$); without-purity sensitivity yields $P = 1.76 \times 10^{-28}$.

### 2.7 TCGA ERV Partial Redundancy Analysis (Fig. 5D) — Stochastic Step & Diagnostics
- **Methods text (p. 9024, 9026, 9028):** Rooney et al. (ref. 42) ERV-specific read mappings (`NIHMS717941-supplement-Table_S5.xlsx`, sheet `S5B_ERVExpressionRPM`); variance-filter above median IQR with `genefilter`; partial RDA with `vegan` (Euclidean distance) conditioned on cancer type; permutation test with $n = 1,000$ permutations.
- **Choice & software defaults:**
  - Filtered `Provenance == "TCGA"`, extracted 16-character TCGA sample IDs, dropped 2 duplicate 16-character sample IDs (consistent with duplicate exclusion), and joined to our TCGA cohort (`n = 4,787` samples, 66 ERV columns).
  - Transformed RPM with $\log_2(\text{RPM} + 1)$ (per Methods p. 9028), then variance-filtered using `genefilter::varFilter(ExpressionSet, var.func = stats::IQR, var.cutoff = 0.5, filterByQuantile = TRUE)` $\rightarrow$ **33 ERVs** retained.
  - Partial RDA: `vegan::rda(erv_filt ~ stemness + immune_signature + Condition(cancer_type))` (default `scale = FALSE`, Euclidean distance on $\log_2(\text{RPM}+1)$).
  - Permutation test (`vegan::anova.cca(rda_fit, by = "margin", permutations = 1000)`):
    - **Fixed seed:** `20190430L`
    - **Result:** stemness marginal $F = 202.19$, $P = (0 + 1)/(1000 + 1) = 0.000999001$ ($< 0.001$); immune signature marginal $F = 51.44$, $P = 0.000999001$.
    - **Monte Carlo SE:** $\text{MCSE} = \sqrt{\hat{p}(1-\hat{p})/1000} = 0.0009990$.
    - **Convergence / stability diagnostic:** Independent second seed (`20190431L`, 1,000 permutations) reproduced exact $P = 0.000999001$ (`converged = TRUE`).
- **Alternatives:** Variance-filtering on raw RPM prior to $\log_2(x+1)$ transformation; `scale = TRUE` in `vegan::rda`; `by = "terms"` instead of `by = "margin"` in `anova.cca`; joining Rooney barcodes on 12-character patient ID (`4,804` samples).

### 2.8 External Microarray/RNA-seq Cohorts (GSE39582, GSE81089, CCLE, GSE30652)
- **Microarray probe mapping (GSE39582 & GSE30652):**
  - **Choice:** Offline platform annotation files bundled in `data/raw/` (`GPL570.annot.gz` for GSE39582, `GPL6947.annot.gz` for GSE30652) rather than live Ensembl `biomaRt` queries, retaining unambiguous single-gene probes (excluding `///` multi-gene probes; preserves 109/109 stemness genes on GPL570 and 106/109 on GPL6947) and keeping the probe with highest mean expression per symbol. All 585 samples of GSE39582 and all 239 samples of GSE30652 were analyzed.
  - **Alternatives:** Live `biomaRt` mapping; splitting `///` multi-gene probes; restricting GSE39582 to the 566 tumor samples (excluding 19 non-tumoral mucosa samples, though p. 4 explicitly specifies $n = 585$).
- **Lung RNA-seq (GSE81089):**
  - **Choice:** Filtered `GSE81089_FPKM_cufflinks.tsv.gz` to the 199 tumor samples (excluding 19 matched non-malignant columns ending in `N`; note `L608T_2122` and `L771T_1` correspond to tumor titles `L608T` and `L771T` in `GSE81089_series_matrix.txt.gz`). Mapped Ensembl IDs via GENCODE v22 (v36 fallback; 109/109 stemness genes) and collapsed by highest mean FPKM.
- **CCLE ERVs and IFN (Fig. 6, Fig. S10, Fig. S11A):**
  - **Choice:** `CCLE_DepMap_18Q1_RNAseq_RPKM_20180214.gct.gz` ($n = 1,048$ cell lines across 26 tissues parsed from `CELLLINE_TISSUE` column suffixes, matching the 26-tissue legend of Fig. S10 and the 20-tissue $>10$-line legend of Fig. S11A). Collapsed duplicate gene symbols by highest mean RPKM (109/109 stemness, 57/57 IFN).
  - **CCLE ERVs:** 11 mapped `^ERV` genes. Non-negligible expression threshold `median RPKM > 1` cleanly separates the 3 expressed ERVs (`ERVK3-1` median 18.25, `ERV3-1` median 1.96, `ERVK13-1` median 1.79) from the other 8 ERVs (all median $\le 0.11$). Fitted `lm(log2(RPKM + 1) ~ stemness)` and `lm(log2(RPKM + 1) ~ stemness + tissue)` across all 1,048 lines; BH-adjusted across the 3 expressed ERVs for `p6_ccle_erv_n_neg_sig` (`3`) and `p6_ccle_erv_n_sig_tissue` (`2`), while exporting raw main-effect $P$ values for the six Fig. S10 panel labels (note Fig. S10 caption typo "ERVK13-5" refers to `ERVK13-1` titled on the panel).
  - **CCLE IFN:** Filtered to the 20 tissues with $>10$ cell lines (`n = 1,018`, per Fig. S11A caption). Fitted Spearman correlation, `lm(ifn_score ~ stemness + tissue)`, and `lm(ifn_score ~ stemness + tissue)` excluding `HAEMATOPOIETIC_AND_LYMPHOID_TISSUE` (`n = 840`; unadjusted non-heme sensitivity gives $P = 1.72 \times 10^{-15}$).
- **Spearman $P$-value numerical underflow guard:** R's `stats::cor.test(..., method = "spearman")` default (`exact = NULL`) uses Algorithm AS 89 when $n < 1290$ with no ties, which underflows to exact `0` below $\sim 2.2 \times 10^{-16}$. In `spearman_test_safe()`, when AS 89 returns exact `0`, we fall back to R's standard asymptotic $t$-approximation (`exact = FALSE`), preserving exact $\rho$ and yielding finite positive double-precision $P$ values (`p6_ccle_ifn_p`, `p6_esc_ifn_p`).

### 2.9 Restricted / Author-Provided Targets (45 Targets Exported as `restricted_data`)
- **IHC cohorts (31 targets: `p4_ihc_n_cohorts`, CRC IHC `p4_crc_*`/`f3a_*`, Lung IHC `p4_lung_*`/`f3b_*`, Ovarian IHC & hotspot `p4_ov_*`/`f3c_*`/`f3d_*`):** Author-provided IHC T-cell counts, Getis-Ord $G_i^*$ hotspot metrics, and patient-matching crosswalks are absent from `data/raw/` (Methods p. 9028; `intake/rights.md` Scope & availability boundary).
- **Lung scRNA-seq per-patient IFN (14 targets: `p6_sc_n_patients*`, `f6b_*`):** `data/raw/AllSamplesCelllview.R` contains 52,698 cells with 24 integer library suffixes (`_1`..`_24`) and 8 cluster labels (`tumor`: 7,447 cells), while `E-MTAB-6149.sdrf.txt` lists 19 source assays across 5 individuals without a crosswalk from the 24 CellView suffixes to anonymized patient IDs 1–5. Methods p. 9028 and `intake/rights.md` confirm that the anonymized patient codes and Miranda cell-type annotations were author-provided and are absent from `data/raw/`.

---

## 3. Complete List of Files and Web Pages Opened

### Local Files Opened (all strictly within `/home/lukas/.cache/ai-repro-packets/miranda-2019-pnas/3B`)
- `PACKET.json`
- `intake/targets.yaml`
- `intake/claims.md`
- `intake/rights.md`
- `intake/paper.pdf`
- `intake/supplement.pdf`
- `intake/codebook/data_layouts.md`
- `intake/codebook/Liu-TCGA-CDR_Notes.tsv`
- `intake/codebook/Liu-ExtraEndpoints_Notes.tsv`
- `rubrics/result_contract.md`
- `env/ENVIRONMENT.md`
- `env/packages.json`
- `env/renv.lock`
- `env/restore.sh`
- `env/restore.R`
- `env/verify.R`
- `data/raw/pnas.1818210116.sd01.xlsx`
- `data/raw/pnas.1818210116.sd02.xlsx`
- `data/raw/gencode.v36.annotation.gtf.gene.probemap`
- `data/raw/tcga/gencode.v22.annotation.gene.probeMap`
- `data/raw/tcga/ncomms9971-s2.xlsx`
- `data/raw/tcga/TCGA-CDR-SupplementalTableS1.xlsx`
- `data/raw/tcga/TCGASubtype.20170308.tsv`
- `data/raw/tcga/NIHMS958212-supplement-2.xlsx`
- `data/raw/tcga/TCGA.Kallisto.fullIDs.cibersort.relative.tsv`
- `data/raw/tcga/41591_2016_BFnm3984_MOESM9_ESM.xlsx`
- `data/raw/tcga/41591_2016_BFnm3984_MOESM12_ESM.xlsx`
- `data/raw/tcga/41591_2016_BFnm3984_MOESM14_ESM.xlsx`
- `data/raw/tcga/NIHMS717941-supplement-Table_S5.xlsx`
- `data/raw/TCGA-ACC.star_fpkm-uq.tsv.gz`
- `data/raw/TCGA-BLCA.star_fpkm-uq.tsv.gz`
- `data/raw/TCGA-BRCA.star_fpkm-uq.tsv.gz`
- `data/raw/TCGA-CESC.star_fpkm-uq.tsv.gz`
- `data/raw/TCGA-COAD.star_fpkm-uq.tsv.gz`
- `data/raw/TCGA-GBM.star_fpkm-uq.tsv.gz`
- `data/raw/TCGA-HNSC.star_fpkm-uq.tsv.gz`
- `data/raw/TCGA-KICH.star_fpkm-uq.tsv.gz`
- `data/raw/TCGA-KIRC.star_fpkm-uq.tsv.gz`
- `data/raw/TCGA-KIRP.star_fpkm-uq.tsv.gz`
- `data/raw/TCGA-LGG.star_fpkm-uq.tsv.gz`
- `data/raw/TCGA-LIHC.star_fpkm-uq.tsv.gz`
- `data/raw/TCGA-LUAD.star_fpkm-uq.tsv.gz`
- `data/raw/TCGA-LUSC.star_fpkm-uq.tsv.gz`
- `data/raw/TCGA-OV.star_fpkm-uq.tsv.gz`
- `data/raw/TCGA-PRAD.star_fpkm-uq.tsv.gz`
- `data/raw/TCGA-READ.star_fpkm-uq.tsv.gz`
- `data/raw/TCGA-SKCM.star_fpkm-uq.tsv.gz`
- `data/raw/TCGA-THCA.star_fpkm-uq.tsv.gz`
- `data/raw/TCGA-UCEC.star_fpkm-uq.tsv.gz`
- `data/raw/TCGA-UCS.star_fpkm-uq.tsv.gz`
- `data/raw/geo/GSE39582_series_matrix.txt.gz`
- `data/raw/GPL570.annot.gz`
- `data/raw/geo/GSE81089_series_matrix.txt.gz`
- `data/raw/geo/GSE81089_FPKM_cufflinks.tsv.gz`
- `data/raw/geo/GSE30652_series_matrix.txt.gz`
- `data/raw/GPL6947.annot.gz`
- `data/raw/CCLE_DepMap_18Q1_RNAseq_RPKM_20180214.gct.gz`
- `data/raw/ccle/Cell_lines_annotations_20181226.txt`
- `data/raw/arrayexpress/E-MTAB-6149.idf.txt`
- `data/raw/arrayexpress/E-MTAB-6149.sdrf.txt`
- `data/raw/AllSamplesCelllview.R`

### Web Pages Opened
- None. (Only automated R package downloads executed by `bash env/restore.sh` from the repositories pinned in `env/renv.lock`.)
