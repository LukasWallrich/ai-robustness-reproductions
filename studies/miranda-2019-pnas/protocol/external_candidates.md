# External candidates

Ideas from a paper-only reviewer that saw no data, code, memo or earlier result. They are unproven hypotheses with no vote and no protection. Severity is the reviewer's opinion.

The review is partial: some stages did not finish, so a missing topic is not a clean one.

## X-01 (major)

- **Blinding status:** outcome-blind
- **Concern:** For melanoma, diagnosis-based survival may begin before the metastatic specimen used to measure stemness, so the reported Cox models may use a future measurement as a baseline predictor.
- **Reasoning:** The manuscript includes melanoma metastases and draws clinical data from Liu et al., whose standard time zero is diagnosis. A patient must survive to acquisition of a later metastasis to enter a cohort defined by that specimen. If the score was entered as a fixed predictor from diagnosis without accounting for delayed entry, the melanoma risk sets and coefficient can be distorted. Melanoma can also contribute to the pooled coefficient despite cancer-type stratification. The manuscript does not report a separate melanoma clock or delayed-entry rule.
- **Counterargument:** Some metastases may have been sampled near diagnosis, and the authors may have used an unreported timing correction or restricted the survival subset. Most cancer types used primary tumors, so the impact on the pooled result is unresolved. The primary-versus-metastatic comparison reported for immune infiltration does not establish how survival risk sets were formed.
- **Suggested remedy:** Specify the survival time origin for each specimen class and show the melanoma and pooled estimates with melanoma restricted to primary specimens. If dates permit a metastatic-specimen analysis, align its risk sets with specimen acquisition.
- **Source (manuscript, p. 9):** “then filtered the expression set to include only primary samples (except for melanoma, for which we included me tastases)”
- **Source (manuscript, p. 9):** “molecular subtypes for TCGA data fro m the pan-cancer curated clinical data of Liu et al. (67).”
- **Source (manuscript, p. 9):** “we stratified Cox models by cancer type.”
- **Source (manuscript, p. 4):** “we observed a substantially higher stemness score in metastatic compared with primary melanoma lesions (Fig. 2 C).”

## X-02 (major)

- **Blinding status:** outcome-blind
- **Concern:** The survival design establishes an association within the sampled cases but leaves open whether the stemness score adds prognostic information beyond the clinical risk at specimen collection.
- **Reasoning:** The reported Cox controls are age and purity, with cancer-specific baselines in the pooled analysis. Any within-cancer differences in stage or grade that are associated with both stemness and survival can contribute to the score’s apparent performance, including its apparent advantage over mRNAsi if the two scores track clinical case mix differently. The supplementary Kaplan–Meier curves pool patients by score categories even though cancer type explains 54% of the reported score variation, so their separation can also reflect different mixtures of cancer types.
- **Counterargument:** The article explicitly qualifies the score comparison as being within its modeling framework. The cancer-specific and stratified Cox models give valid descriptive comparisons under their assumptions and address cancer-type case mix for those estimates. This limits the concern to interpreting the score as a clinically informative predictor or reading the unstandardized curves as evidence of a joint within-cancer prognosis.
- **Suggested remedy:** Describe the current results as prognostic associations in the sampled cohorts. If retaining an added-prediction claim, compare the scores on the same eligible cases using the same cancer-appropriate clinical baseline and assess prediction on held-out data.
- **Source (manuscript, p. 2):** “Cox models control for patient age and tumor purity.”
- **Source (manuscript, p. 2):** “we found ssGSEA-based stemness to be substantially more predictive of survival in this mo deling framework”
- **Source (manuscript, p. 2):** “with cancer type explaining 54% of the variation”
- **Source (supplement, p. 6):** “Kaplan-Meier overall survival curves for evaluable TCGA patients, split by median stemness and immune signatures.”
- **Source (manuscript, p. 9):** “For analyses controlling for purity, purity (as consensus purity estimate from ref. 27) was included as a covariate (main effect) in linear models.”

## X-03 (major)

- **Blinding status:** outcome-blind
- **Concern:** Higher predicted antigen burden and cancer-testis transcript expression do not exclude lower effective antigen presentation or recognition as an explanation for the immune-cell findings.
- **Reasoning:** Nonsynonymous mutation count, predicted peptide–HLA binding, and cancer-testis transcripts quantify different sources of potential antigens. The analyses do not establish that those peptides are displayed on the relevant tumor cells, shared across clones, or recognized by the infiltrating lymphocytes. A tumor with more candidate peptides could present fewer of them if it loses an HLA allele or has impaired presentation. The observed burden associations therefore do not by themselves shift the explanation to a separate suppressive pathway.
- **Counterargument:** The authors accurately report higher values of several potential-antigen measures and explicitly refer to low antigen load in the Discussion. Those comparisons argue against a shortage of candidate antigens. The uncertainty remains for the broader inference about antigenicity and the strength of the evidence for other mechanisms.
- **Suggested remedy:** Limit the conclusion to mutation burden, predicted binders, and cancer-testis transcript scores. Keep altered presentation and recognition among the explanations consistent with the results.
- **Source (supplement, p. 11):** “based on neoantigens predicted by Thorsson et al. (2018).”
- **Source (manuscript, p. 8):** “and immune response is not readily attributable to low neoantigen or CT antigen load, strongly implicating the involvement of other mechanisms.”
- **Source (manuscript, p. 5):** “Using a set of 201 CT genes curated by the CTdatabase ( Dataset S2) (36), we generated an ssGSEA CT antigen score”

## X-04 (major)

- **Blinding status:** outcome-blind
- **Concern:** The TCGA molecular analyses use differently selected overlaps, leaving it unclear whether the reported covariation describes a common set of tumors or partly reflects assay-specific case selection.
- **Reasoning:** The manuscript filters all expression samples on availability of a purity estimate and then joins assay-specific data. Relative to the reported expression cohort of 8,290, the counts 6,682 for mutations, 6,791 for Thorsson heterogeneity, and 4,252 for ERVs represent 80.6%, 81.9%, and 51.3%, respectively. These are coverage proportions, not estimates of unexplained loss from each assay’s eligible denominator. The ERV source explicitly excluded lymph-node metastases and neoadjuvantly treated patients. The manuscript’s expression cohort includes melanoma metastases, so the ERV overlap can remove a particular specimen class with distinct immune composition and stemness.
- **Counterargument:** The authors identify the overlapping datasets and condition the ERV analysis on cancer type. The individual associations can be valid in their eligible assay cohorts, and the cell-line results provide additional support for parts of the ERV and IFN observations. Cancer-type conditioning cannot recover excluded specimen classes or show that case mix is comparable across outcomes within a cancer type.
- **Suggested remedy:** Report eligibility, matching, and final counts by cancer and relevant specimen class for the molecular analyses. Check whether the core associations used together in the biological interpretation persist in a common eligible subset, or state clearly which sampled populations support each link.
- **Source (manuscript, p. 9):** “removed any patients without a consensus purity score in Aran et al. (27) to enable purity corrections in analyses.”
- **Source (manuscript, p. 4):** “analyzing TCGA samples with available mutation calls ( n = 6,682).”
- **Source (manuscript, p. 5):** “samples that overlapped with our stemness and immune signature analysis.”
- **Source (manuscript, p. 4):** “which was again significant across all samples when controlling for cancer site and tumor purity in a linear model”
- **Source (manuscript, p. 9):** “filtered the expression set to include only primary samples (except for”

## X-05 (major)

- **Blinding status:** outcome-blind
- **Concern:** Figure 4 and the Results give incompatible or unreconciled counts of the cancer-type units in the external heterogeneity comparisons.
- **Reasoning:** The rendered Figure 4A shows ten identifiable cancer labels and Figure 4B’s legend lists ten, while the text and Figure 4A caption report 11. Figure 4C shows 21 identifiable labels, and Figure 4D’s legend also lists 21, but the Figure 4C caption reports 20. From the reported rounded ρ = 0.64, the approximate two-sided P is 0.00237 with 20 and 0.00178 with 21, so the printed P = 0.002 does not settle which units entered the test. A change or discrepancy in the cancer-type units affects the scope and reproducibility of both between-type associations.
- **Counterargument:** A label could be omitted or obscured, and the 20 versus 21 difference could be a caption error or reflect different eligibility for cancer-type medians and patient-level models. The patient-level association might remain unchanged. The stated membership of the cancer-type comparisons still cannot be recovered consistently.
- **Suggested remedy:** List the cancer types entering each median correlation and reconcile the figure, caption, and Results against those analytic sets.
- **Source (manuscript, p. 4):** “tients across 11 cancers; ρ = 0.75; P = 0.008) (Fig. 4 A).”
- **Source (manuscript, p. 4):** “(ρ = 0.64; P = 0.002; n = 6,791 samples across 21 cancers) (Fig. 4C),”
- **Source (manuscript, p. 6):** “are strongly correlated across cancers ( n = 20; P = 0.002).”
- **Source (manuscript, p. 6):** “(32)] are strongly correlated across cancers ( n = 11; P = 0.008).”

## X-06 (major)

- **Blinding status:** outcome-blind
- **Concern:** The benchmarks support a stem-like expression score, but they do not establish that differences between cancer-type medians measure the same amount of malignant-cell stemness or imply a biological threshold.
- **Reasoning:** The pluripotency benchmark separates reference cell classes, and the functional AML benchmark compares xenograft-positive and negative fractions in a single malignancy. Neither establishes that the score has the same baseline or response to dedifferentiation in different solid-tumor lineages. A single pooled TCGA z-transformation is affine and preserves the raw ranks. It cannot remove lineage-dependent baseline expression. Cancer type accounts for 54% of score variation, and the comparator correlations in Fig. S2 are pooled, so shared lineage differences could contribute to agreement. A correlation of type-specific hazards with type medians also allows different linear effects by lineage, even when there is no saturation within any cancer.
- **Counterargument:** Palmer's parent signature tracked differentiation and grade across multiple tissues. The manuscript also finds within-cancer survival associations and cross-signature concordance. These observations support use of the score as a transcriptional index. They leave open whether the absolute score location has a common biological interpretation across tissues.
- **Suggested remedy:** Interpret the cross-cancer medians as ranks of transcriptional enrichment in the analyzed specimens. If the biological threshold is retained, test the proposed nonlinearity within cancers on a justified common calibration.
- **Source (manuscript, p. 2):** “cancer type explaining 54% of the variation”
- **Source (manuscript, p. 2):** “pointing to a potential threshold effect with a s aturating hazard in cancers with higher average stemness.”
- **Source (supplement, p. 5):** “Stemness scores for validation cohort of Malta et al. 2018 (GSE30652)”
- **Source (manuscript, p. 2):** “cancer types are ordered by median stemness score”
- **Source (supplement, p. 4):** “LSC+ leukemia stem cells positive fraction, n=138; LSC- negative fraction, n=89. (data from GSE76009)”

## X-07 (major)

- **Blinding status:** outcome-blind
- **Concern:** The central immune outcome supports an association with selected lymphocyte enrichment and, in some cohorts, T-cell abundance. It does not by itself establish reduced antitumor immune function or spatial exclusion across cancers.
- **Reasoning:** The three-component score pools predicted CD8 T-cell, NK-cell and B-cell enrichment. Neither transcript enrichment nor the available CD3 and CD4/CD8 staining identifies tumor-reactive cells, measures killing, or distinguishes poor recruitment from retention outside malignant nests. The colorectal correlation with CD3 supports a T-cell abundance interpretation in that cohort and does not separately validate NK or B cells. CIBERSORT contributes a relative leukocyte-composition contrast. For example, the calculated CD8 fraction halves from 0.50 to 0.25 if absolute CD8 is held at 10 and other leukocytes rise from 10 to 30.
- **Counterargument:** The components were selected for biological relevance, several were individually associated with stemness, and the survival and direct staining associations provide convergent evidence. The study also reports a spatial outcome in ovarian cancer. These observations strengthen the narrower abundance interpretation, with a separate spatial result in one setting.
- **Suggested remedy:** Use lymphocyte-enrichment and T-cell-infiltration language for the measured associations. Qualify functional suppression and widespread spatial exclusion as hypotheses unless directly supported by the relevant measurements.
- **Source (manuscript, p. 3):** “To generate a robust single score for antitumor immunity”
- **Source (manuscript, p. 1):** “immune cell exclusion is widely associated with the presence of a stem cell-like phenotype in tumors”
- **Source (manuscript, p. 4):** “signature was strongly correlated with infiltrating CD3+ cells”
- **Source (manuscript, p. 1):** “cancer will promote T cell infiltration and render tumors more”
- **Source (manuscript, p. 9):** “we summed z-scored signatures of cell types of interest (CD8 + T cells, NK cells, B cells).”

## X-08 (major)

- **Blinding status:** outcome-blind
- **Concern:** The ovarian CD3 result gives incompatible P values and leaves open whether the model used cell counts with sampled area as exposure or the plotted density itself.
- **Reasoning:** The Results and the rendered Fig. 3C panel give P = 0.0028, whereas the printed caption gives P = 0.028. The panel axis is CD3-positive cells per square millimeter. The Results call the model negative binomial and the general Methods describe linear mixed-effects models. Modeling integer counts with an area offset and modeling density directly have different sampling models and can weight sites differently when evaluable area varies.
- **Counterargument:** The caption may contain a decimal typo, and the model may have used count and area while displaying density. Both stated P values support the same nominal direction and significance.
- **Suggested remedy:** State the modeled response, link, area offset or normalization, and test used for Fig. 3C, then reconcile the P values.
- **Source (manuscript, p. 4):** “CD3+ T cells (negative binomial mixed effects model; P = 0.0028) (Fig. 3 C).”
- **Source (manuscript, p. 5):** “cancer (P = 0.028; n = 44 samples from 12 patients; data from ref. 15).”
- **Source (manuscript, p. 9):** “the same patient, we modeled patient as a random effect in linear mixed- effects models implemented in lme4 in R”

## X-09 (major)

- **Blinding status:** outcome-blind
- **Concern:** The number of cancer types entering the Thorsson median correlation and the definition of the Andor clone-count outcome are underspecified for reproducing the two heterogeneity comparisons.
- **Reasoning:** The Results attach 21 cancers to the Thorsson result, while the rendered Fig. 4C caption specifies 20 cancer-type medians. The 6,791 sample total can coexist with 20 usable medians only if the analyses had different eligibility rules or the two reported counts refer to different sets. A t approximation from the rounded ρ = 0.64 produces two-sided P = 0.00178 at n = 21 and P = 0.00237 at n = 20, both compatible with the printed P = 0.002 after rounding. Andor reports two clone callers with different count distributions, while the manuscript names the source without specifying the column or combination used.
- **Counterargument:** The 21 may refer to individual-level coverage and 20 to the median-level analysis. The Andor supplement may contain a natural preferred estimate. These are plausible reconciliations, but the reported statistics cannot identify the eligible groups or source variable.
- **Suggested remedy:** Name the clone-count field or caller and list the cancer types and sample counts used for each of the median and participant-level comparisons.
- **Source (manuscript, p. 4):** “(ρ = 0.64; P = 0.002; n = 6,791 samples across 21 cancers)”
- **Source (manuscript, p. 6):** “are strongly correlated across cancers ( n = 20; P = 0.002).”
- **Source (manuscript, p. 4):** “median number of clones in a cancer”
- **Source (manuscript, p. 9):** “were accessed by extracting the relevant data for overlapping samples from the respective supplemental materials.”

## X-10 (major)

- **Blinding status:** outcome-blind
- **Concern:** The lung single-cell analysis does not establish that the higher score in malignant cells, or its within-malignant-cell relation with interferon enrichment, is robust to differences in gene detection.
- **Reasoning:** The single-cell analysis uses 61 of the stated 109 genes, or 56.0% by shell calculation, after an average-expression filter. This changes both the target set and the background gene ranks, unlike an affine rescaling of the bulk score. Detected-gene counts and tied zero ranks can differ between malignant and nonmalignant cells and among individual malignant cells. An independent benchmark demonstrated this vulnerability for bulk ssGSEA applied to cancer single-cell data. The cell-type ANOVA also pools cells across five patients. The reported very small P value does not establish that each donor contributes comparable malignant-versus-normal evidence. The within-patient interferon correlations address donor pooling for that contrast but do not address cellular detection effects.
- **Counterargument:** Removing low-average-expression genes may reduce dropouts and the interferon direction recurs in cell lines, where single-cell detection is irrelevant. Four of five patients show the reported within-malignant pattern, which is stronger than a single pooled comparison. The observed sensitivity to scoring and coverage in other datasets does not demonstrate an artifact in these data.
- **Suggested remedy:** Show per-patient contrasts and check robustness to detected-gene counts or a single-cell-aware rank score using the mapped features. Qualify extrapolation from this lung dataset to the origin of the full bulk score across cancers.
- **Source (manuscript, p. 9):** “this left representation for 61 of 109 of the genes in the stemness signature.”
- **Source (manuscript, p. 4):** “supporting the notion that the stemness signature largely ema- nates from cancer cells rather than stromal or other cell types”
- **Source (supplement, p. 10):** “one-way ANOVA with pairwise Tukey tests”
- **Source (manuscript, p. 8):** “in tumor cells from four of five lung cancer patients”
- **Source (manuscript, p. 9):** “For ssGSEA calculations on scRNA-seq, we first omitted genes below the median of av- erage expression across samples”
