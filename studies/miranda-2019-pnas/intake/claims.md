# Focal claims — Miranda et al. (2019), PNAS 116(18):9020–9029

Page numbers are PDF pages of `intake/paper.pdf` (PDF page 1 = journal page 9020; journal page = PDF page + 9019).

Common design for all TCGA analyses: observational, cross-sectional secondary analysis of bulk RNA-seq from TCGA primary tumours (melanoma also includes metastases), 21 solid cancer types, after excluding patients without a consensus purity estimate (p. 2, p. 9). The exposure in every claim is **stemness**: a z-scored ssGSEA score from a 109-gene set modified from Palmer et al., with an "immune" gene cluster and proliferation markers removed (p. 2). Stemness is an expression-based proxy for a stem-cell-like phenotype, not a direct measure of cancer stem cells. The authors say themselves that it is unclear whether the score reflects rare bona fide CSCs or a population-wide shift (p. 9). z-scores are computed within each dataset (p. 9).

Authors' general decision criterion (p. 9, Quantification and Statistical Analysis): Spearman correlations within cancers or across cancer medians, with "adjusting for multiple tests using the Benjamini–Hochberg method, where appropriate". Linear models across cancers use cancer site or subtype as fixed effects and optionally purity as a covariate. Cox models are stratified by cancer type in pan-cancer analyses. Mixed models (lme4) with patient random effects use likelihood-ratio tests. Significance is read at alpha = 0.05 throughout (Padj = 0.05 dashed lines in Figs. 2B, 5B and 6A; "P < 0.05" for Cox; P = 0.07 described as "did not reach statistical significance", p. 4). No pre-registration or effect-size margin is stated.

Some values are printed in more than one place and the figures differ between locations: text versus figure panel versus caption, for the same analysis in Figs. 3 and 4. Each location has its own target ID and was transcribed separately as printed.

---

## C1 — Stemness is negatively associated with antitumour immune infiltration, within cancers, pervasively across solid cancers

- **Quotes.**
  - Abstract, p. 1: "We found pervasive negative associations between cancer stemness and anticancer immunity."
  - Discussion, p. 6: "Here we report that stemness is associated with suppressed immune response, higher intratumoral heterogeneity, and dramatically worse outcome for the majority of cancers."
  - Results, p. 3: "Consistent with our analyses using single immune cell-type scores (Fig. 2A), the immune signature showed a negative association with stemness within nearly all cancers (Fig. 2B)."
- **Plain language.** Within most cancer types, tumours with a higher stemness score show lower inferred infiltration by antitumour effector immune cells. The association also appears in independent cohorts that measured T cells by immunohistochemistry (IHC).
- **Estimand.** Within-cancer-type association (Spearman ρ) between the stemness score and the "immune signature", estimated separately in each of 21 TCGA cancer types (Fig. 2B). Supporting estimands:
  - linear-model stemness effects controlling for cancer type, subtype and purity (CIBERSORT fractions; BRCA, UCEC and SKCM subtypes);
  - Spearman ρ between stemness and IHC T-cell density in colorectal (n = 33) and lung (n = 35) cohorts, plus transcriptional immune signature in the larger parts of these cohorts;
  - negative-binomial and linear mixed-model stemness effects on CD3+ density and hotspot metrics in a multi-site ovarian cohort.
- **Population.** TCGA primary solid tumours (21 types; 8,290 samples). External cohorts: colorectal cancer (CIT cohort, ref. 29), lung cancer (ref. 30), and high-grade serous ovarian cancer with multiple samples per patient (ref. 15).
- **Design.** Observational and correlational, cross-sectional.
- **Unit and repetition.**
  - TCGA: unit = patient tumour sample; one test per cancer type (21 tests, BH-adjusted).
  - IHC cohorts: unit = patient. In the ovarian cohort, unit = tumour site sample nested in patient (44 samples from 12 patients; patient random effect).
- **Measure against construct.** "Anticancer immunity" is operationalised as the immune signature: the sum of z-scored xCell raw enrichment scores for CD8+ T cells, NK cells and B cells, i.e., expression-inferred infiltration of effector cells (pp. 3, 9). This is an indirect proxy for immune function. It is validated against IHC CD3+ density in the colorectal cohort (ρ printed on p. 4). CIBERSORT macrophage and CD8+ fractions are an alternative operationalisation. IHC T-cell densities (CD3+, or CD4+ + CD8+ percentage) are the direct infiltration measure in the external cohorts.
- **Direction and scale.** Negative. Spearman ρ < 0 on rank scale; negative regression coefficients of immune measures on stemness.
- **How the parts combine.** A pattern claim: negative association "within nearly all cancers" (majority of the 21 per-cancer tests significantly negative at Padj < 0.05). Supporting parts (CIBERSORT, subtype-adjusted models, IHC cohorts) are corroboration. The authors accept one non-significant IHC cohort (lung T-cell %, P = 0.07) as directionally consistent. The claim is explicitly *within* cancers. Across cancer medians, the authors report no significant association (p. 4) and interpret this as other factors driving between-cancer differences.
- **Authors' criterion.** Per-cancer Spearman tests with BH correction, Padj < 0.05 (Fig. 2B dashed line). Linear models P < 0.05. Mixed models via likelihood-ratio tests, P < 0.05.
- **Per-cancer values.** The 21 per-cancer ρ and Padj values in Fig. 2B are shown only graphically (no printed numbers), so no target IDs exist for them.

## C2 — Stemness is positively associated with intratumoural heterogeneity, across and within cancers

- **Quotes.**
  - Title (p. 1): "Cancer stemness, intratumoral heterogeneity, and immune response across cancers".
  - Abstract, p. 1: "This occurred despite high stemness cancers exhibiting increased mutation load, cancer-testis antigen expression, and intratumoral heterogeneity."
  - Results, p. 2: "We recover pervasive negative associations between antitumor immunity and stemness, and strong positive associations between stemness and intratumoral heterogeneity."
  - Discussion, p. 7: "We recovered a dramatic positive association between stemness and multiple metrics of intratumoral heterogeneity across cancers (Fig. 4), which is especially noteworthy given that these metrics were derived from different data types (i.e., mRNA vs. DNA)."
- **Plain language.** Cancer types with higher median stemness have more tumour clones or higher heterogeneity scores. Within cancer types, patients with higher stemness also have more heterogeneous tumours.
- **Estimands.**
  - (a) Across cancers: Spearman ρ between median stemness and median clone number (Andor et al. data; 11 cancers) and between median stemness and median ITH score (Thorsson et al. data; 21 cancers in text, 20 in Fig. 4C caption).
  - (b) Within cancers: linear-model coefficient of stemness on clone count, and of stemness on the ITH score, controlling for cancer site (fixed effect) and tumour purity, across patients (n = 935 and n = 6,791).
  - Fig. 4B and 4D panels additionally print pooled Spearman ρ across patients.
- **Population.** TCGA patients overlapping the Andor et al. (DNA-based clonality) and Thorsson et al. (ITH score) supplementary data.
- **Design.** Observational and correlational.
- **Unit and repetition.** (a) unit = cancer type (medians); (b) unit = patient, one pooled model per ITH metric.
- **Measure against construct.** Intratumoural heterogeneity is operationalised by two externally derived metrics: the number of clones inferred by Andor et al. (DNA), and the ITH score from Thorsson et al. The paper describes these as derived from different data types.
- **Direction and scale.** Positive (ρ > 0; positive linear-model coefficient). Coefficients themselves are not printed, only P values.
- **How the parts combine.** All four: two metrics × across/within. The authors present each as significant and state the association is "discernible both across and within cancers" (p. 4).
- **Authors' criterion.** P < 0.05, unadjusted, for each test.
- **Note.** The text says the clone-count model controls for "cancer site and tumor purity" (p. 4). The Fig. 4B and 4D captions say "while controlling for cancer type" only.

## C3 — Higher stemness predicts worse overall survival, across cancer types and within the majority of cancers

- **Quotes.**
  - Discussion, p. 6: "Here we report that stemness is associated with suppressed immune response, higher intratumoral heterogeneity, and dramatically worse outcome for the majority of cancers."
  - Results, p. 2: "we found a strong negative relationship between median stemness and median overall survival across cancer types (Fig. 1B) (ρ = −0.60; P = 0.004; n = 21 cancers). Within cancer types, Cox regression likewise showed stemness to be significantly negatively prognostic for overall survival in the majority of cancers (Cox proportional hazards; P < 0.05), and significantly positively prognostic for none (Fig. 1C)"
  - p. 2: "Using pan-cancer Cox regressions stratified by cancer, we found ssGSEA-based stemness to be substantially more predictive of survival in this modeling framework [log hazard ratio = 0.23 ± 0.03 (coefficient ± SE); P < 10−15 vs. not significant for mRNA stemness index (mRNAsi)]"
- **Plain language.** Cancer types with higher median stemness have shorter median survival. Within most cancer types, and pooled across all patients with stratification by cancer type, higher stemness predicts higher hazard of death.
- **Estimands.**
  - (a) Across cancers: Spearman ρ between median stemness and median overall survival (plotted as rank, Fig. 1B). Gray points are cancers whose median OS was not evaluable; the printed n is 21 cancers.
  - (b) Within cancers: Cox log hazard ratio per unit (z-scored) stemness for overall survival, adjusted for age and purity, one model per cancer type (Fig. 1C).
  - (c) Pooled: Cox log HR for stemness, stratified by cancer type.
  - (d) Secondary: Spearman ρ between per-cancer log HR and median stemness (hazard attenuation).
- **Population.** TCGA patients (21 solid cancer types) with overall survival from the Liu et al. curated clinical resource.
- **Design.** Observational prognostic (retrospective cohort).
- **Unit and repetition.** Patient. One Cox model per cancer type (21) plus one stratified pan-cancer model. Across-cancer unit = cancer type.
- **Measure against construct.** "Outcome" is overall survival. Stemness is the z-scored ssGSEA score (per SD within dataset).
- **Direction and scale.**
  - (a) negative ρ;
  - (b, c) positive log HR, i.e., higher hazard. The authors call this "negatively prognostic".
  - (d) negative ρ between median stemness and log HR.
- **How the parts combine.** (a) significant negative across cancers, and (b) significantly positive log HR in the majority (> 10 of 21) of cancers with none significantly protective, and (c) pooled positive log HR. "Majority" is not given as a printed count. It must be read from Fig. 1C CIs.
- **Authors' criterion.** P < 0.05 per Cox model (no multiplicity adjustment stated for Fig. 1C; 95% CIs on log HR). Cox assumptions were checked with cox.zph, and violations were inspected but not corrected (p. 9).

## C4 — Stemness is associated with cell-intrinsic suppression of ERVs and type I IFN signalling, and with higher expression of immunosuppressive genes

- **Quotes.**
  - Abstract, p. 1: "Stemness was also strongly associated with cellintrinsic suppression of endogenous retroviruses and type I IFN signaling, and increased expression of multiple therapeutically accessible immunosuppressive pathways."
  - Discussion, p. 8: "We found a strong negative association between stemness and ERV expression in both TCGA (Fig. 5D) and cancer cell line data (SI Appendix, Fig. S10)" … "We identified a negative correlation between stemness and type I IFN signaling in the TCGA (Fig. 6A), CCLE (SI Appendix, Fig. S11A), and scRNA-seq datasets (Fig. 6B)."
  - p. 9: "Using CCLE data, we found a clear association between stemness and the expression of several immunosuppressive genes, including CD276, PVR, and TGFB1 (Fig. 6C)."
- **Plain language.** Higher stemness goes with lower expression of endogenous retroviruses and lower type I interferon pathway activity. The association holds in tumours, in cancer cell lines grown without immune cells, and in individual tumour cells, so it reflects the cancer cells themselves. Higher stemness also goes with higher expression of some immunosuppressive genes.
- **Estimands.**
  - (a) ERV: partial redundancy analysis of variance-filtered ERV expression (33 ERVs, 4,252 TCGA samples) constrained by stemness and immune signature, conditioned on cancer type, with a permutation test of the stemness term. In CCLE (1,048 cell lines): linear-model associations of stemness with each of 11 mapped ERVs, with and without tissue of origin, BH-adjusted.
  - (b) IFN: Spearman ρ between stemness and reactome IFN α/β ssGSEA score in CCLE, plus linear models adding tissue of origin or excluding haematopoietic lines. Per-patient Spearman ρ in lung-cancer scRNA-seq tumour cells (5 patients). Spearman ρ in the GSE30652 non-neoplastic stem-cell dataset. Per-cancer ρ in TCGA (Fig. 6A, graphical only).
  - (c) Immunosuppressive genes: Spearman ρ between stemness and expression of curated genes, by tissue and overall, in CCLE and TCGA (Fig. 6C and D heatmaps, BH-adjusted, no numbers printed).
- **Population.** TCGA tumours; CCLE cancer cell lines; scRNA-seq lung tumour cells from 5 patients (Lambrechts et al.); GSE30652 stem-cell and differentiated-tissue samples.
- **Design.** Observational and correlational. "Cell-intrinsic" rests on cell-line and single-cell data, not on experiment.
- **Unit and repetition.** Sample, cell line, or single cell (within patient).
- **Measure against construct.** ERV expression is measured with ERV-specific read mappings (ref. 42). Type I IFN signalling is the ssGSEA of the reactome IFN α/β gene set (pathway expression, not measured IFN activity). Immunosuppressive pathways are mRNA expression of individual genes.
- **Direction and scale.** ERV: negative. IFN: negative ρ. Immunosuppressive genes (CD276, PVR, TGFB1): positive ρ.
- **How the parts combine.**
  - ERV: TCGA RDA significant and CCLE ERVs negative.
  - IFN: negative in CCLE (robust to tissue and to excluding haematopoietic lines), in four of five scRNA-seq patients, and in GSE30652.
  - Immunosuppressive genes: positive significant associations for a set of named genes.
  - The abstract joins all three parts with "and".
- **Authors' criterion.** P < 0.05; BH-adjusted Padj < 0.05 for multi-gene and multi-ERV tests; RDA permutation test (1,000 permutations).

---

## Secondary claims (no targets required)

- **SC1: mutation load.** Median mutation load correlates positively with median stemness across cancers. Within cancers the associations are generally positive (Fig. 5A–B, p. 5): "Across cancers, median mutation load showed a positive association with median stemness (ρ = 0.52; P = 0.015, n = 21) (Fig. 5A). Similarly, within cancers, we generally found positive associations between mutation load and stemness (Fig. 5B)." (p. 5)
- **SC2: CT antigens.** CT antigen ssGSEA correlates positively with stemness within cancers. CT antigen score correlates negatively with immune signature (p. 5): "we generated an ssGSEA CT antigen score and found strong positive associations with stemness within cancers (Fig. 5C)."
- **SC3: stemness signature validity.** The signature classifies stem-cell samples (multiclass AUC) about as well as Malta et al.'s signature and correlates with three published stemness signatures (p. 2): "revealed similarly high classification accuracy for our signature compared with theirs [multiclass area under the curve (AUC) 0.92 vs. 0.91, respectively]".
- **SC4: purity is not a confound.** Stemness is not associated with tumour purity, and in scRNA-seq the stemness score is highest in cancer cells (p. 4): "we found that the association between tumor purity and stemness was negligible and failed to reach significance in a pan-cancer linear model controlling for cancer type (P = 0.23)." The purity P value is also listed as a C1 target because it underpins C1's interpretation.
- **SC5: stemness varies by cancer type and subtype** (p. 2): "we found that stemness varied strongly across TCGA samples, with cancer type explaining 54% of the variation (ANOVA; adjusted R2) (Fig. 1A)." Subtype differences (BRCA adjusted R² = 0.26; UCEC Tukey P = 0.003) are on p. 4.
- **SC6: mechanistic and therapeutic interpretation** (Discussion, p. 6): "we propose that the stemness phenotype found in cancer cells, similar to that in normal stem cells, involves the expression of immunosuppressive factors that engender the formation of immune-privileged microenvironments in which tumor clone diversification can occur." This is a hypothesis, not tested.

## Authors' stated limitations

- p. 6: "Although correlative analyses such as ours do not reveal causality, we propose that …"
- p. 7: "As mentioned, it is also possible that an immune cell signature in the tumor microenvironment could negatively correlate with transcriptional signatures from cancer cells simply through dilution of cancer-specific transcripts by infiltrating immune cells. We took numerous precautions to ensure this was not driving our results."
- p. 9: "Although it remains unclear if stemness metrics derived from bulk tumor samples represent rare populations of bona fide CSCs or a wholesale shift of the cancer cell population toward a higher stemness phenotype, our findings provide rationale for therapeutic targeting of the stemness phenotype itself."
- p. 8: "Whether ERV suppression underlies the low intrinsic IFN signaling in high stemness cancer cells awaits experimental investigation."
- p. 9: "Because z-scoring of ssGSEA scores was done within each dataset, these scores should not be directly compared across datasets."
- p. 3: "Additional cell types, such as CD4+ T cells, Tregs, and neutrophils, showed more variable associations with stemness, indicating this relationship does not apply to all infiltrating immune cell populations in all cancers (Fig. 2A)."
- p. 4: "Although we observed a negative association between the stemness score and the percent of infiltrating T cells, this did not reach statistical significance (ρ = −0.32; P = 0.07) (Fig. 3B)."
- p. 4: "Unexpectedly, we found no significant association between median immune signature and median stemness score across cancers (P = 0.82)." Here the C1 association is confined to within cancer types.
- p. 9 (Cox): "We found that for the few instances in which model assumptions were violated, this was attributable to higher than predicted survival for some long-term survivors."

## Data availability and exemptions

The paper contains no data-availability statement and claims no formal exemption. Sources named in Materials and Methods (p. 9):

- **Public.** TCGA via TCGAbiolinks. Firebrowse mutation calls. Supplementary data of Aran et al., Malta et al., Andor et al., Thorsson et al. and Liu et al. GEO GSE39582, GSE81089, GSE30652, GSE15192, GSE31257, GSE76009. EBI E-MTAB-6149 (scRNA-seq).
- **Provided by authors, not public.** p. 9:
  - "immune cell infiltration data were provided by the authors of the respective studies (29)";
  - "We obtained matching expression data (microarray or RNA-sequencing) from the Gene Expression Omnibus (GEO: GSE39582, GSE81089), or from the authors (15, 29, 30)";
  - for the scRNA-seq, "cell type annotations and anonymized patient codes were provided by the authors".

  The IHC validation cohorts (colorectal, lung, ovarian; parts of C1) and the scRNA-seq per-patient analysis (part of C4) therefore depend on data that were obtained privately from other groups.
- No code availability is stated. ERV read mappings come from ref. 42; the CCLE source is ref. 44 (access route not stated).

## Transcription notes

- Fig. 6B table (p. 8): the P values for patients 1, 2, 4 and 5 are printed as "< 2.2" with a superscript "-16" and no "× 10". This is R's `< 2.2e-16` floor, and they are transcribed as `< 2.2e-16`.
- Values printed as "P < 10−k" are transcribed as `< 1e-k` with `decimals: 0`. Counts printed with thousands separators or spelled out ("three of three", "four of five") are transcribed as integer numerals.
