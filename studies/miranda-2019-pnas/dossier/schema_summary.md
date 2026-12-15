# Input schema

This profiles the released inputs before any cohort joins, filtering, scoring, or modelling. Missing counts use empty cells, common NA tokens, and documented placeholders. Numeric entries show the observed minimum and maximum, population moment skew, and the percentage of observed values at each extreme. Matrix statistics pool the numeric entries of each deposited matrix. Duplicate counts are extra occurrences of otherwise populated keys. Read field units and identifiers alongside the [input codebook](../intake/codebook/data_layouts.md) and [file inventory](../intake/inventory.json).

## Observation structure and field units

- **TCGA expression.** Each matrix is one GDC project with rows keyed by versioned Ensembl gene ID and columns keyed by sample-vial barcode. The values are continuous log2(FPKM-UQ + 1). The participant barcode is the first three segments. Sample-type codes describe specimen material, including primary tumour (01), metastasis (06), and solid normal tissue (11). Multiple specimens from a participant are clustered observations. The phenotype table supplies specimen and participant keys. The v36 probe map gives gene symbols and base-pair coordinates for STAR. The v22 map provides legacy identifiers.
- **TCGA curated inputs.** Liu's clinical endpoints are participant-level, with binary event flags and durations in days. Competing-risk flags also use a second event code. PanImmune S1 uses one row per participant. Its numeric columns include dimensionless enrichment and diversity scores, proportions, a percentage-scale TIL regional measure, integer antigen counts, and mutation rates per megabase. Purity uses the sample barcode and fraction-scale estimates. Malta's scores use full sample barcodes and dimensionless indices between zero and one. CIBERSORT has full aliquot-level barcodes and dimensionless relative fractions. Subtype annotations can repeat when a participant has more than one row. Firehose tables describe variants and effective coverage at the sample level. The combined COADREAD file overlaps the separate colon and rectal releases. Mutation-load summary rates are per megabase.
- **GEO.** GSM accessions key the series metadata. Platform probe IDs key microarray features. GPL14120 is a comparative genomic hybridisation array with log-ratio values in GSE31257. The corresponding expression release uses GPL570. GSE81089's series matrix supplies specimen metadata and its supplementary Cufflinks matrix supplies FPKM by Ensembl gene ID. GSE15192 contains sorted breast epithelial fractions. GSE30652 contains stem-cell lines, differentiated derivatives, and tissue samples. GSE31257 contains sorted colonic epithelial fractions and repeated donor material. GSE76009 contains multiple sorted fractions from AML specimens, with separate technologies. GSE39582 and GSE81089 have tumour and other specimen records. The deposited sample descriptors identify grouping where available.
- **ArrayExpress.** E-MTAB-6149 is an observational series with 45 SDRF records. They describe 19 distinct sources/assays across five public individual labels. The 19 assay IDs occur twice for 12 IDs and three times for seven IDs. The deposited CellView expression matrix uses an Ensembl feature key and a cell barcode. Its t-SNE coordinates use embedding units. Multiple library, biopsy, and cell records are nested technical and biological observations. The separate cell-type and patient-code mapping used by Miranda is unavailable.
- **CCLE and gene lists.** The CCLE GCT has a feature ID, gene description, and RPKM columns keyed by cell line. Cell line is the observation. The DepMap annotation provides several identifiers and tissue and histology labels. PNAS S1A, S1B, and S2 are column-wise lists of gene symbols. Blank cells outside the populated span of a list are structural. Workbook rows do not pair entries across lists.

## Unavailable source records

- Figure 3A uses author-supplied CD3 counts and the exact expression crosswalk for 33 colorectal cases. Figure 3B uses author-supplied CD4/CD8 measures and the crosswalk for 35 lung cases. The corresponding public GEO expression files cover broader cohorts.
- Figures 3C–D use 44 tumour sites from 12 HGSC patients. The linked count, hotspot and FCI measurements, matched expression records and linkage fields are absent from the Miranda release.
- Figure 6B and SI Figure S7 use the Lambrechts author-supplied cell-type assignments and anonymized patient codes for the study's 52,698 cells from five patients. Public computational clusters do not establish that crosswalk.
- The published eligibility counts and point-level results derive from author joins and computations. The release contains the article, appendix, and gene lists, with no frozen analysis-ready joins or historical TCGA download manifest. [Scope and evidence](../intake/rights.md)

## Expression matrices

| File | Features × specimens | Extra feature IDs / extra specimen IDs | Missing entries | Range / skew / minimum share / maximum share | Repetitions and sample codes |
|---|---:|---:|---:|---|---|
| TCGA-ACC.star_fpkm-uq.tsv.gz | 60660 × 79 | 0 / 0 | 0 | 0 to 19.4217 / 2.621 / 51.801% / 2.0867504e-05% / 0 below zero / 51.801% zero | 79 participants, 0 with multiple specimens, codes 01 (79) |
| TCGA-BLCA.star_fpkm-uq.tsv.gz | 60660 × 428 | 0 / 0 | 0 | 0 to 18.0288 / 2.517 / 48.503% / 3.8517122e-06% / 0 below zero / 48.503% zero | 406 participants, 21 with multiple specimens, codes 01 (409), 11 (19) |
| TCGA-BRCA.star_fpkm-uq.tsv.gz | 60660 × 1226 | 0 / 0 | 0 | 0 to 19.0627 / 2.414 / 46.081% / 1.3446434e-06% / 0 below zero / 46.081% zero | 1095 participants, 124 with multiple specimens, codes 01 (1106), 06 (7), 11 (113) |
| TCGA-CESC.star_fpkm-uq.tsv.gz | 60660 × 309 | 0 / 0 | 0 | 0 to 16.7575 / 2.508 / 47.984% / 5.3350576e-06% / 0 below zero / 47.984% zero | 304 participants, 5 with multiple specimens, codes 01 (304), 06 (2), 11 (3) |
| TCGA-CHOL.star_fpkm-uq.tsv.gz | 60660 × 44 | 0 / 0 | 0 | 0 to 17.0877 / 2.564 / 50.510% / 3.7466655e-05% / 0 below zero / 50.510% zero | 36 participants, 8 with multiple specimens, codes 01 (35), 11 (9) |
| TCGA-COAD.star_fpkm-uq.tsv.gz | 60660 × 514 | 0 / 0 | 0 | 0 to 17.1569 / 2.493 / 50.738% / 3.2072623e-06% / 0 below zero / 50.738% zero | 458 participants, 53 with multiple specimens, codes 01 (471), 02 (1), 06 (1), 11 (41) |
| TCGA-DLBC.star_fpkm-uq.tsv.gz | 60660 × 48 | 0 / 0 | 0 | 0 to 15.321 / 2.638 / 49.139% / 3.4344433e-05% / 0 below zero / 49.139% zero | 48 participants, 0 with multiple specimens, codes 01 (48) |
| TCGA-ESCA.star_fpkm-uq.tsv.gz | 60660 × 198 | 0 / 0 | 0 | 0 to 17.6042 / 2.351 / 34.923% / 8.3259233e-06% / 0 below zero / 34.923% zero | 184 participants, 14 with multiple specimens, codes 01 (184), 06 (1), 11 (13) |
| TCGA-GBM.star_fpkm-uq.tsv.gz | 60660 × 175 | 0 / 0 | 0 | 0 to 14.7531 / 2.328 / 43.580% / 9.4201875e-06% / 0 below zero / 43.580% zero | 168 participants, 6 with multiple specimens, codes 01 (157), 02 (13), 11 (5) |
| TCGA-HNSC.star_fpkm-uq.tsv.gz | 60660 × 566 | 0 / 0 | 0 | 0 to 17.0097 / 2.589 / 48.450% / 2.9126021e-06% / 0 below zero / 48.450% zero | 521 participants, 45 with multiple specimens, codes 01 (520), 06 (2), 11 (44) |
| TCGA-KICH.star_fpkm-uq.tsv.gz | 60660 × 91 | 0 / 0 | 0 | 0 to 18.237 / 2.541 / 48.173% / 1.8115745e-05% / 0 below zero / 48.173% zero | 66 participants, 25 with multiple specimens, codes 01 (66), 11 (25) |
| TCGA-KIRC.star_fpkm-uq.tsv.gz | 60660 × 610 | 0 / 0 | 0 | 0 to 17.8097 / 2.417 / 43.589% / 2.7025128e-06% / 0 below zero / 43.589% zero | 533 participants, 77 with multiple specimens, codes 01 (537), 05 (1), 11 (72) |
| TCGA-KIRP.star_fpkm-uq.tsv.gz | 60660 × 323 | 0 / 0 | 0 | 0 to 17.5477 / 2.473 / 47.638% / 5.1038167e-06% / 0 below zero / 47.638% zero | 290 participants, 33 with multiple specimens, codes 01 (290), 05 (1), 11 (32) |
| TCGA-LAML.star_fpkm-uq.tsv.gz | 60660 × 151 | 0 / 0 | 0 | 0 to 16.3396 / 1.951 / 37.797% / 1.0917436e-05% / 0 below zero / 37.797% zero | 151 participants, 0 with multiple specimens, codes 03 (151) |
| TCGA-LGG.star_fpkm-uq.tsv.gz | 60660 × 534 | 0 / 0 | 0 | 0 to 16.2256 / 2.346 / 44.246% / 3.0871401e-06% / 0 below zero / 44.246% zero | 516 participants, 14 with multiple specimens, codes 01 (516), 02 (18) |
| TCGA-LIHC.star_fpkm-uq.tsv.gz | 60660 × 424 | 0 / 0 | 0 | 0 to 17.1672 / 2.782 / 53.511% / 3.8880491e-06% / 0 below zero / 53.511% zero | 371 participants, 52 with multiple specimens, codes 01 (371), 02 (3), 11 (50) |
| TCGA-LUAD.star_fpkm-uq.tsv.gz | 60660 × 589 | 0 / 0 | 0 | 0 to 18.6354 / 2.398 / 45.740% / 2.7988672e-06% / 0 below zero / 45.740% zero | 517 participants, 66 with multiple specimens, codes 01 (528), 02 (2), 11 (59) |
| TCGA-LUSC.star_fpkm-uq.tsv.gz | 60660 × 552 | 0 / 0 | 0 | 0 to 17.74 / 2.429 / 44.550% / 2.9864725e-06% / 0 below zero / 44.550% zero | 501 participants, 51 with multiple specimens, codes 01 (501), 11 (51) |
| TCGA-MESO.star_fpkm-uq.tsv.gz | 60660 × 87 | 0 / 0 | 0 | 0 to 15.9838 / 2.52 / 48.127% / 1.8948653e-05% / 0 below zero / 48.127% zero | 87 participants, 0 with multiple specimens, codes 01 (87) |
| TCGA-OV.star_fpkm-uq.tsv.gz | 60660 × 429 | 0 / 0 | 0 | 0 to 16.2828 / 2.424 / 40.687% / 3.8427338e-06% / 0 below zero / 40.687% zero | 422 participants, 7 with multiple specimens, codes 01 (422), 02 (7) |
| TCGA-PAAD.star_fpkm-uq.tsv.gz | 60660 × 183 | 0 / 0 | 0 | 0 to 17.9448 / 2.419 / 46.357% / 9.008376e-06% / 0 below zero / 46.357% zero | 178 participants, 5 with multiple specimens, codes 01 (178), 06 (1), 11 (4) |
| TCGA-PCPG.star_fpkm-uq.tsv.gz | 60660 × 187 | 0 / 0 | 0 | 0 to 17.9095 / 2.5 / 49.000% / 8.8156835e-06% / 0 below zero / 49.000% zero | 179 participants, 7 with multiple specimens, codes 01 (179), 05 (3), 06 (2), 11 (3) |
| TCGA-PRAD.star_fpkm-uq.tsv.gz | 60660 × 554 | 0 / 0 | 0 | 0 to 18.4967 / 2.447 / 46.848% / 2.975691e-06% / 0 below zero / 46.848% zero | 497 participants, 55 with multiple specimens, codes 01 (501), 06 (1), 11 (52) |
| TCGA-READ.star_fpkm-uq.tsv.gz | 60660 × 177 | 0 / 0 | 0 | 0 to 16.6908 / 2.517 / 50.876% / 9.3137447e-06% / 0 below zero / 50.876% zero | 167 participants, 10 with multiple specimens, codes 01 (166), 02 (1), 11 (10) |
| TCGA-SARC.star_fpkm-uq.tsv.gz | 60660 × 265 | 0 / 0 | 0 | 0 to 16.3866 / 2.513 / 49.517% / 6.2208785e-06% / 0 below zero / 49.517% zero | 259 participants, 6 with multiple specimens, codes 01 (259), 02 (3), 06 (1), 11 (2) |
| TCGA-SKCM.star_fpkm-uq.tsv.gz | 60660 × 473 | 0 / 0 | 0 | 0 to 17.4394 / 2.564 / 49.025% / 3.4852702e-06% / 0 below zero / 49.025% zero | 469 participants, 4 with multiple specimens, codes 01 (103), 06 (368), 07 (1), 11 (1) |
| TCGA-STAD.star_fpkm-uq.tsv.gz | 60660 × 448 | 0 / 0 | 0 | 0 to 17.66 / 2.388 / 36.595% / 3.6797607e-06% / 0 below zero / 36.595% zero | 415 participants, 33 with multiple specimens, codes 01 (412), 11 (36) |
| TCGA-TGCT.star_fpkm-uq.tsv.gz | 60660 × 156 | 0 / 0 | 0 | 0 to 17.0175 / 2.369 / 43.879% / 1.0567518e-05% / 0 below zero / 43.879% zero | 150 participants, 6 with multiple specimens, codes 01 (150), 05 (6) |
| TCGA-THCA.star_fpkm-uq.tsv.gz | 60660 × 572 | 0 / 0 | 0 | 0 to 18.2659 / 2.452 / 46.993% / 2.8820504e-06% / 0 below zero / 46.993% zero | 505 participants, 67 with multiple specimens, codes 01 (505), 06 (8), 11 (59) |
| TCGA-THYM.star_fpkm-uq.tsv.gz | 60660 × 122 | 0 / 0 | 0 | 0 to 16.7754 / 2.407 / 46.686% / 1.3512564e-05% / 0 below zero / 46.686% zero | 120 participants, 2 with multiple specimens, codes 01 (120), 11 (2) |
| TCGA-UCEC.star_fpkm-uq.tsv.gz | 60660 × 585 | 0 / 0 | 0 | 0 to 18.3766 / 2.471 / 48.636% / 2.8180048e-06% / 0 below zero / 48.636% zero | 557 participants, 27 with multiple specimens, codes 01 (549), 02 (1), 11 (35) |
| TCGA-UCS.star_fpkm-uq.tsv.gz | 60660 × 57 | 0 / 0 | 0 | 0 to 15.2821 / 2.41 / 45.858% / 2.8921628e-05% / 0 below zero / 45.858% zero | 57 participants, 0 with multiple specimens, codes 01 (57) |
| TCGA-UVM.star_fpkm-uq.tsv.gz | 60660 × 80 | 0 / 0 | 0 | 0 to 17.4842 / 2.796 / 55.355% / 2.060666e-05% / 0 below zero / 55.355% zero | 80 participants, 0 with multiple specimens, codes 01 (80) |
| CCLE_DepMap_18Q1_RNAseq_RPKM_20180214.gct.gz | 56,318 × 1,048 | 0 / 0 | 0 | 0 to 123838 / 225.5 / 49.225% / 0.000% / 0 below zero / 49.225% zero |  |
| GSE15192_series_matrix.txt.gz | 54,675 × 8 | 0 / 0 | 0 | 0.165225 to 114938 / 7.663 / 0.000% / 0.000% |  |
| GSE30652_series_matrix.txt.gz | 27,818 × 239 | 0 / 0 | 0 | 17.3344 to 53233.9 / 7.006 / 0.000% / 0.000% |  |
| GSE31257-GPL14120_series_matrix.txt.gz | 389,155 × 4 | 0 / 0 | 0 | -3.04618 to 5.87765 / 2.395 / 0.000% / 0.000% |  |
| GSE31257-GPL570_series_matrix.txt.gz | 54,675 × 11 | 0 / 0 | 0 | 0.741625 to 13.954 / 0.571 / 0.000% / 0.000% |  |
| GSE39582_series_matrix.txt.gz | 54,675 × 585 | 0 / 0 | 0 | -0.398697 to 16.1115 / 0.8861 / 0.000% / 0.000% |  |
| GSE76009-GPL10558_series_matrix.txt.gz | 43,999 × 227 | 0 / 0 | 0 | 5.40052 to 15.6378 / 2.314 / 0.002% / 0.002% |  |
| GSE76009-GPL21241_series_matrix.txt.gz | 31 × 307 | 0 / 0 | 0 | -0.0986537 to 15.3885 / 0.3498 / 0.084% / 0.011% |  |
| GSE81089_FPKM_cufflinks.tsv.gz | 63,130 × 218 | 0 / 0 | 1 | -1 to 205221 / 242.3 / 0.008% / 0.000% / 1,124 below zero / 56.511% zero |  |
| GSE81089_series_matrix.txt.gz | 0 × 218 | 0 / 0 | 0 | No expression rows |  |

## Domain and key checks

- GSE81089 Cufflinks FPKM contains 1,124 negative entries, which are outside the physical range of FPKM, and one nonfinite entry. The negative values are retained as delivered.
- PanImmune S1 has one negative leukocyte fraction (approximately −0.000093). TCR evenness exceeds its unit-scale ceiling in 1,600 entries by at most 2.41 × 10⁻¹². The TIL regional values are on a percentage scale.
- The CIBERSORT file has 61 additional occurrences of its full SampleID. These need a documented key rule before row-level joins. Multiple TCGA samples from one participant are distinct specimens and appear in the project matrix repetition counts.
- Source gene lists are independent columns. Extra symbol occurrences are counted within each list before any deduplication. Structural padding is included in the workbook missing-cell counts.
- All 33 STAR matrices have unique gene and sample-vial keys, no missing entries, and no negative values. No event code outside the defined binary range was found in the main Liu clinical table.

## Clinical, annotation, and other source tables

#### Andor supplementary PDF, Table 1.4

1,165 records × 9 fields. Key participant has 1,165 distinct populated values, 0 extra repetitions and 0 records with a missing key. 348 missing cells (3.319%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| participant | text/category | 0 | 1,165 distinct | — |
| cancer | text/category | 0 | 12 distinct (BLCA, CESC, GBM, HNSC, KIRC, LGG, LUAD, LUSC, PRAD, SKCM, STAD, THCA) | — |
| OS.time | integer | 8 | 0 to 1825 / 0.9321 / 1.037% / 8.557% | 0 |
| OS censored | integer | 8 | 0 to 1 / -0.8778 / 29.905% / 70.095% | — |
| PFS.time | integer | 8 | 0 to 1825 / 1.11 / 1.037% / 7.087% | 0 |
| PFS censored | integer | 8 | 0 to 1 / -0.4706 / 38.548% / 61.452% | — |
| stage | integer | 316 | 1 to 4 / 0.353 / 36.631% / 20.141% | — |
| chemotherapy | integer | 0 | 0 to 1 / 0.7879 / 68.326% / 31.674% | — |
| radiotherapy | integer | 0 | 0 to 1 / 0.6201 / 64.807% / 35.193% | — |

#### GPL10558.annot.gz

48,107 records × 22 fields. Key ID has 48,107 distinct populated values, 0 extra repetitions and 0 records with a missing key. 545,657 missing cells (51.557%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| ID | text/category | 0 | 48,107 distinct | — |
| Gene title | text/category | 16,841 | 20,753 distinct | — |
| Gene symbol | text/category | 16,841 | 20,762 distinct | — |
| Gene ID | text/category | 16,841 | 20,762 distinct | — |
| UniGene title | text/category | 45,623 | 415 distinct | — |
| UniGene symbol | text/category | 47,854 | 221 distinct | — |
| UniGene ID | text/category | 45,623 | 2,450 distinct | — |
| Nucleotide Title | text/category | 14,327 | 26,661 distinct | — |
| GI | integer | 14,327 | 36748 to 1.04723e+09 / 1.333 / 0.003% / 0.003% | — |
| GenBank Accession | text/category | 14,327 | 26,663 distinct | — |
| Platform_CLONEID | empty | 48,107 | — | — |
| Platform_ORF | empty | 48,107 | — | — |
| Platform_SPOTID | empty | 48,107 | — | — |
| Chromosome location | text/category | 17,132 | 1,817 distinct | — |
| Chromosome annotation | text/category | 16,844 | 20,694 distinct | — |
| GO:Function | text/category | 22,883 | 9,889 distinct | — |
| GO:Process | text/category | 23,058 | 12,724 distinct | — |
| GO:Component | text/category | 21,437 | 9,675 distinct | — |
| GO:Function ID | text/category | 22,883 | 9,889 distinct | — |
| GO:Process ID | text/category | 23,058 | 12,724 distinct | — |
| GO:Component ID | text/category | 21,437 | 9,675 distinct | — |
| Platform_SEQUENCE | text/category | 0 | 48,107 distinct | — |

#### GPL14120_family.soft.gz

389,155 records × 7 fields. Key ID has 389,155 distinct populated values, 0 extra repetitions and 0 records with a missing key. 392,495 missing cells (14.408%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| ID | text/category | 0 | 389,155 distinct | — |
| CHROMOSOME | text/category | 3,340 | 24 distinct | — |
| RANGE_GB | text/category | 3,340 | 24 distinct | — |
| POSITION | integer | 0 | 0 to 2.47179e+08 / 0.7006 / 0.858% / 0.000% | — |
| LENGTH | integer | 0 | 56 to 56 / — / 100.000% / 100.000% | — |
| SEQUENCE | text/category | 0 | 388,902 distinct | — |
| SPOT_ID | text/category | 385,815 | 1 distinct (--RANDOM) | — |

- GPL16791_family.soft.gz documents the Illumina sequencing instrument. GEO provides no platform-level probe table. Family SOFT also contains sample records from other series, outside the study input.

#### GPL21241_family.soft.gz

40 records × 4 fields. Key ID has 40 distinct populated values, 0 extra repetitions and 0 records with a missing key. 54 missing cells (33.750%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| ID | text/category | 0 | 40 distinct | — |
| ORF | text/category | 14 | 26 distinct | — |
| Entrez_ID | text/category | 14 | 26 distinct | — |
| SPOT_ID | text/category | 26 | 1 distinct (CONTROL) | — |

#### GPL570.annot.gz

54,675 records × 21 fields. Key ID has 54,675 distinct populated values, 0 extra repetitions and 0 records with a missing key. 498,499 missing cells (43.417%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| ID | text/category | 0 | 54,675 distinct | — |
| Gene title | text/category | 9,557 | 22,183 distinct | — |
| Gene symbol | text/category | 9,557 | 22,189 distinct | — |
| Gene ID | text/category | 9,557 | 22,189 distinct | — |
| UniGene title | text/category | 48,472 | 3,075 distinct | — |
| UniGene symbol | text/category | 54,359 | 289 distinct | — |
| UniGene ID | text/category | 48,472 | 5,539 distinct | — |
| Nucleotide Title | text/category | 8,016 | 43,728 distinct | — |
| GI | integer | 8,016 | 22940 to 1.04675e+09 / 3.249 / 0.002% / 0.002% | — |
| GenBank Accession | text/category | 8,016 | 43,813 distinct | — |
| Platform_CLONEID | empty | 54,675 | — | — |
| Platform_ORF | empty | 54,675 | — | — |
| Platform_SPOTID | text/category | 54,613 | 1 distinct (--Control) | — |
| Chromosome location | text/category | 10,990 | 2,618 distinct | — |
| Chromosome annotation | text/category | 9,574 | 21,721 distinct | — |
| GO:Function | text/category | 18,802 | 10,143 distinct | — |
| GO:Process | text/category | 19,033 | 12,924 distinct | — |
| GO:Component | text/category | 17,140 | 9,983 distinct | — |
| GO:Function ID | text/category | 18,802 | 10,143 distinct | — |
| GO:Process ID | text/category | 19,033 | 12,924 distinct | — |
| GO:Component ID | text/category | 17,140 | 9,983 distinct | — |

#### GPL6947.annot.gz

49,576 records × 22 fields. Key ID has 49,576 distinct populated values, 0 extra repetitions and 0 records with a missing key. 556,309 missing cells (51.006%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| ID | text/category | 0 | 49,576 distinct | — |
| Gene title | text/category | 20,300 | 19,613 distinct | — |
| Gene symbol | text/category | 20,300 | 19,613 distinct | — |
| Gene ID | text/category | 20,300 | 19,613 distinct | — |
| UniGene title | text/category | 39,191 | 1,123 distinct | — |
| UniGene symbol | text/category | 49,026 | 498 distinct | — |
| UniGene ID | text/category | 39,191 | 10,322 distinct | — |
| Nucleotide Title | text/category | 9,796 | 33,569 distinct | — |
| GI | integer | 9,796 | 32511 to 1.04723e+09 / 1.532 / 0.003% / 0.003% | — |
| GenBank Accession | text/category | 9,796 | 33,573 distinct | — |
| Platform_CLONEID | empty | 49,576 | — | — |
| Platform_ORF | empty | 49,576 | — | — |
| Platform_SPOTID | empty | 49,576 | — | — |
| Chromosome location | text/category | 20,756 | 1,817 distinct | — |
| Chromosome annotation | text/category | 20,303 | 19,484 distinct | — |
| GO:Function | text/category | 25,191 | 9,785 distinct | — |
| GO:Process | text/category | 25,352 | 12,579 distinct | — |
| GO:Component | text/category | 23,870 | 9,582 distinct | — |
| GO:Function ID | text/category | 25,191 | 9,785 distinct | — |
| GO:Process ID | text/category | 25,352 | 12,579 distinct | — |
| GO:Component ID | text/category | 23,870 | 9,582 distinct | — |
| Platform_SEQUENCE | text/category | 0 | 49,575 distinct | — |

- E-MTAB-6149.idf.txt contains 68 MAGE-TAB metadata rows with up to 6 values per row. Metadata keys include study title, experiment design, protocols, authors, and links to assay tables.

#### E-MTAB-6149.sdrf.txt

45 records × 65 fields. 24 missing cells (0.821%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| Source Name | text/category | 0 | 19 distinct | — |
| Characteristics[organism] | text/category | 0 | 1 distinct (Homo sapiens) | — |
| Characteristics[individual] | integer | 0 | 1 to 5 / 0.1894 / 20.000% / 17.778% | — |
| Characteristics[disease] | text/category | 0 | 1 distinct (lung carcinoma) | — |
| Characteristics[biopsy site] | text/category | 0 | 4 distinct (normal tissue adjacent to tumour, tumor core, tumor edge, tumor middle (in between core and edge sample)) | — |
| Characteristics[organism part] | text/category | 0 | 1 distinct (lung) | — |
| Characteristics[age] | integer | 0 | 60 to 86 / 0.6559 / 17.778% / 26.667% | — |
| Unit[time unit] | text/category | 0 | 1 distinct (year) | — |
| Term Source REF | text/category | 0 | 1 distinct (EFO) | — |
| Term Accession Number | text/category | 0 | 1 distinct (UO_0000036) | — |
| Characteristics[sex] | text/category | 0 | 2 distinct (female, male) | — |
| Comment[single cell isolation] | text/category | 0 | 1 distinct (10x) | — |
| Comment[library construction] | text/category | 0 | 2 distinct (10xV1a, 10xV2) | — |
| Comment[input molecule] | text/category | 0 | 1 distinct (polyA RNA) | — |
| Comment[primer] | text/category | 0 | 1 distinct (oligo-dT) | — |
| Comment[end bias] | text/category | 0 | 1 distinct (3 prime tag) | — |
| Comment[cell barcode read] | text/category | 0 | 2 distinct (index1, read1) | — |
| Comment[cell barcode offset] | integer | 0 | 0 to 0 / — / 100.000% / 100.000% | — |
| Comment[cell barcode size] | integer | 0 | 14 to 14 / — / 100.000% / 100.000% | — |
| Comment[umi barcode read] | text/category | 0 | 2 distinct (read1, read2) | — |
| Comment[umi barcode offset] | integer | 0 | 0 to 14 / -0.1336 / 46.667% / 53.333% | — |
| Comment[umi barcode size] | integer | 0 | 10 to 10 / — / 100.000% / 100.000% | — |
| Comment[cDNA read] | text/category | 0 | 2 distinct (read1, read2) | — |
| Comment[cDNA offset] | integer | 0 | 0 to 0 / — / 100.000% / 100.000% | — |
| Comment[cDNA size] | integer | 0 | 88 to 115 / 0.1336 / 53.333% / 46.667% | — |
| Comment[read1 file] | text/category | 0 | 19 distinct | — |
| Comment[read2 file] | text/category | 0 | 19 distinct | — |
| Comment[index1 file] | text/category | 24 | 7 distinct (1249.R2.fastq.gz, BT1249.R2.fastq.gz, BT1A.R2.fastq.gz, BT1B.R2.fastq.gz, BT1C.R2.fastq.gz, BT2A.R2.fastq.gz, BT2B.R2.fastq.gz) | — |
| Material Type | text/category | 0 | 1 distinct (cell) | — |
| Protocol REF | text/category | 0 | 1 distinct (P-MTAB-69136) | — |
| Protocol REF | text/category | 0 | 1 distinct (P-MTAB-69137) | — |
| Protocol REF | text/category | 0 | 1 distinct (P-MTAB-69138) | — |
| Extract Name | text/category | 0 | 19 distinct | — |
| Comment[LIBRARY_LAYOUT] | text/category | 0 | 1 distinct (PAIRED) | — |
| Comment[LIBRARY_SELECTION] | text/category | 0 | 1 distinct (Oligo-dT) | — |
| Comment[LIBRARY_SOURCE] | text/category | 0 | 1 distinct (TRANSCRIPTOMIC SINGLE CELL) | — |
| Comment[LIBRARY_STRAND] | text/category | 0 | 1 distinct (not applicable) | — |
| Comment[LIBRARY_STRATEGY] | text/category | 0 | 1 distinct (RNA-Seq) | — |
| Comment[NOMINAL_LENGTH] | integer | 0 | 88 to 125 / 0.1336 / 53.333% / 46.667% | — |
| Comment[NOMINAL_SDEV] | integer | 0 | 0 to 0 / — / 100.000% / 100.000% | — |
| Comment[ORIENTATION] | text/category | 0 | 1 distinct (5'-3'-3'-5') | — |
| Protocol REF | text/category | 0 | 1 distinct (P-MTAB-69139) | — |
| Performer | text/category | 0 | 1 distinct (VIB-CCB) | — |
| Assay Name | text/category | 0 | 19 distinct | — |
| Comment[RUN] | text/category | 0 | 19 distinct | — |
| Technology Type | text/category | 0 | 1 distinct (sequencing assay) | — |
| Array Data File | text/category | 0 | 45 distinct | — |
| Comment[ArrayExpress FTP file] | text/category | 0 | 45 distinct | — |
| Comment[MD5] | text/category | 0 | 45 distinct | — |
| Protocol REF | text/category | 0 | 1 distinct (P-MTAB-72934) | — |
| Derived Array Data File | text/category | 0 | 1 distinct (AllSamplesCelllview.R) | — |
| Derived Array Data File | text/category | 0 | 1 distinct (B_cell.Cellview.Rds) | — |
| Comment [Derived ArrayExpress FTP file] | text/category | 0 | 1 distinct (ftp://ftp.ebi.ac.uk/pub/databases/microarray/data/experiment/MTAB/E-MTAB-6149/E-MTAB-6149.processed.2.zip) | — |
| Derived Array Data File | text/category | 0 | 1 distinct (Fibro.Cellview.Rds) | — |
| Comment [Derived ArrayExpress FTP file] | text/category | 0 | 1 distinct (ftp://ftp.ebi.ac.uk/pub/databases/microarray/data/experiment/MTAB/E-MTAB-6149/E-MTAB-6149.processed.1.zip) | — |
| Derived Array Data File | text/category | 0 | 1 distinct (Alveolar.Cellview.Rds) | — |
| Comment [Derived ArrayExpress FTP file] | text/category | 0 | 1 distinct (ftp://ftp.ebi.ac.uk/pub/databases/microarray/data/experiment/MTAB/E-MTAB-6149/E-MTAB-6149.processed.7.zip) | — |
| Derived Array Data File | text/category | 0 | 1 distinct (EC.Cellview.Rds) | — |
| Comment [Derived ArrayExpress FTP file] | text/category | 0 | 1 distinct (ftp://ftp.ebi.ac.uk/pub/databases/microarray/data/experiment/MTAB/E-MTAB-6149/E-MTAB-6149.processed.6.zip) | — |
| Derived Array Data File | text/category | 0 | 1 distinct (Myeloid.Cellview.Rds) | — |
| Comment [Derived ArrayExpress FTP file] | text/category | 0 | 1 distinct (ftp://ftp.ebi.ac.uk/pub/databases/microarray/data/experiment/MTAB/E-MTAB-6149/E-MTAB-6149.processed.5.zip) | — |
| Derived Array Data File | text/category | 0 | 1 distinct (T_cell.Cellview.Rds) | — |
| Comment [Derived ArrayExpress FTP file] | text/category | 0 | 1 distinct (ftp://ftp.ebi.ac.uk/pub/databases/microarray/data/experiment/MTAB/E-MTAB-6149/E-MTAB-6149.processed.4.zip) | — |
| Factor Value[individual] | integer | 0 | 1 to 5 / 0.1894 / 20.000% / 17.778% | — |
| Factor Value[biopsy site] | text/category | 0 | 4 distinct (normal tissue adjacent to tumour, tumor core, tumor edge, tumor middle (in between core and edge sample)) | — |

#### Cell_lines_annotations_20181226.txt

1,461 records × 33 fields. Key CCLE_ID has 1,461 distinct populated values, 0 extra repetitions and 0 records with a missing key. 20,306 missing cells (42.117%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| CCLE_ID | text/category | 0 | 1,461 distinct | — |
| depMapID | text/category | 4 | 1,457 distinct | — |
| Name | text/category | 400 | 1,061 distinct | — |
| Pathology | text/category | 441 | 4 distinct (benign_neoplasia, metastasis, normal, primary) | — |
| Site_Primary | text/category | 400 | 24 distinct | — |
| Site_Subtype1 | text/category | 400 | 37 distinct | — |
| Site_Subtype2 | text/category | 400 | 16 distinct | — |
| Site_Subtype3 | text/category | 400 | 1 distinct (NS) | — |
| Histology | text/category | 401 | 23 distinct | — |
| Hist_Subtype1 | text/category | 401 | 69 distinct | — |
| Hist_Subtype2 | text/category | 401 | 17 distinct | — |
| Hist_Subtype3 | text/category | 401 | 1 distinct (NS) | — |
| Gender | text/category | 546 | 2 distinct (female, male) | — |
| Life_Stage | text/category | 1,451 | 2 distinct (adult, pediatric) | — |
| Age | number | 662 | 0.25 to 92 / -0.7964 / 0.250% / 0.125% | — |
| Race | text/category | 882 | 8 distinct (african, african_american, american_indian, asian, caucasian, east_indian, north_african, turkish) | — |
| Geo_Loc | text/category | 1,366 | 9 distinct (argentina, canada, chinese, europe, france, japan, korea, sweden, taiwan) | — |
| inferred_ethnicity | text/category | 424 | 3 distinct (African_american, Asian, Caucasian) | — |
| Site_Of_Finding | text/category | 1,175 | 32 distinct | — |
| Disease | text/category | 1,129 | 99 distinct | — |
| Annotation_Source | text/category | 400 | 5 distinct (ACHILLES, CCLE, COSMIC, COSMIC_MINT, collaborator) | — |
| Original.Source.of.Cell.Line | text/category | 549 | 25 distinct | — |
| Characteristics | text/category | 768 | 285 distinct | — |
| Growth.Medium | text/category | 735 | 221 distinct | — |
| Supplements | text/category | 1,281 | 68 distinct | — |
| Freezing.Medium | text/category | 907 | 10 distinct (0.05, 10% DMSO, 10%DMSO, 5, 5 % DMSO, 5% DMSO, 5%DMSO, 5%DMSo, 5-7.5%DMSO, ?) | — |
| Doubling.Time.from.Vendor | text/category | 1,279 | 111 distinct | — |
| Doubling.Time.Calculated.hrs | number | 918 | 17.4 to 979 / 3.964 / 0.184% / 0.184% | — |
| type | text/category | 402 | 38 distinct | — |
| type_refined | text/category | 104 | 41 distinct | — |
| PATHOLOGIST_ANNOTATION | text/category | 538 | 50 distinct | — |
| mutRate | number | 497 | 53.2488 to 3119.62 / 5.992 / 0.104% / 0.104% | — |
| tcga_code | text/category | 244 | 32 distinct | — |

#### gencode.v36.annotation.gtf.gene.probemap

60,660 records × 6 fields. Key id has 60,660 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| id | text/category | 0 | 60,660 distinct | — |
| gene | text/category | 0 | 59,427 distinct | — |
| chrom | text/category | 0 | 25 distinct | — |
| chromStart | integer | 0 | 577 to 2.48937e+08 / 0.8678 / 0.002% / 0.002% | — |
| chromEnd | integer | 0 | 647 to 2.48937e+08 / 0.8677 / 0.002% / 0.002% | — |
| strand | text/category | 0 | 2 distinct (+, -) | — |

#### pnas.1818210116.sd01.xlsx / S1A Curated stemness signature

1,035 records × 3 fields. 1,774 missing cells (57.134%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| Stem cell gene set (Palmer et al. 2012) | text/category | 848 | 187 distinct | 0 extra repeated symbols |
| Proliferative genes (Ben-Porath et al. 2008) | text/category | 0 | 926 distinct | 109 extra repeated symbols |
| Curated  (withouth immune and proliferative genes, annotated in TCGA) | text/category | 926 | 109 distinct | 0 extra repeated symbols |

#### pnas.1818210116.sd01.xlsx / S1B Stemness gene signatures

379 records × 9 fields. 1,644 missing cells (48.197%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| Benporath_ES1 | text/category | 0 | 361 distinct | 18 extra repeated symbols |
| Benporath_ES2 | text/category | 339 | 40 distinct | 0 extra repeated symbols |
| Bhattacharya_hESC | text/category | 291 | 88 distinct | 0 extra repeated symbols |
| Shats_iPSC | text/category | 293 | 71 distinct | 15 extra repeated symbols |
| Shats_Consensus | text/category | 299 | 80 distinct | 0 extra repeated symbols |
| Benporath_Nanog | text/category | 19 | 360 distinct | 0 extra repeated symbols |
| Benporath_Sox2 | text/category | 19 | 360 distinct | 0 extra repeated symbols |
| Kim_Myc | text/category | 54 | 325 distinct | 0 extra repeated symbols |
| Smith_Human Epithelial ASC | text/category | 330 | 49 distinct | 0 extra repeated symbols |

#### pnas.1818210116.sd02.xlsx / S2 Cancer testis genes

201 records × 1 fields. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| Cancer Testis Antigens | text/category | 0 | 201 distinct | 0 extra repeated symbols |

#### ABSOLUTE_scores.tsv

10,522 records × 5 fields. Key unnamed column 1 has 10,522 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| unnamed column 1 | text/category | 0 | 10,522 distinct | — |
| AS | integer | 0 | 0 to 39 / 0.6481 / 11.661% / 0.057% | — |
| ASprime | integer | 0 | 0 to 79 / 1.435 / 9.513% / 0.029% | — |
| LOH_n_seg | integer | 0 | 0 to 634 / 2.891 / 2.576% / 0.010% | 0 |
| LOH_frac_altered | number | 0 | 0 to 0.994437 / 1.179 / 2.576% / 0.010% | 0 |

- DNAmethylation and RNAexpression Stemness Signatures.xlsx / mDNAsi has a 221 × 26 used rectangle. It contains source signature weights or probe annotations.

#### Malta source signature / mDNAsi

220 records × 26 fields. Key Comprehensive DNA methylation stem cell signatures (219 probes). Union of the other 3 DNA methylation signatures has 220 distinct populated values, 0 extra repetitions and 0 records with a missing key. 5,280 missing cells (92.308%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| Comprehensive DNA methylation stem cell signatures (219 probes). Union of the other 3 DNA methylation signatures | text/category | 0 | 220 distinct | — |
| unnamed column 2 | text/category | 0 | 220 distinct | — |
| unnamed column 3 | empty | 220 | — | — |
| unnamed column 4 | empty | 220 | — | — |
| unnamed column 5 | empty | 220 | — | — |
| unnamed column 6 | empty | 220 | — | — |
| unnamed column 7 | empty | 220 | — | — |
| unnamed column 8 | empty | 220 | — | — |
| unnamed column 9 | empty | 220 | — | — |
| unnamed column 10 | empty | 220 | — | — |
| unnamed column 11 | empty | 220 | — | — |
| unnamed column 12 | empty | 220 | — | — |
| unnamed column 13 | empty | 220 | — | — |
| unnamed column 14 | empty | 220 | — | — |
| unnamed column 15 | empty | 220 | — | — |
| unnamed column 16 | empty | 220 | — | — |
| unnamed column 17 | empty | 220 | — | — |
| unnamed column 18 | empty | 220 | — | — |
| unnamed column 19 | empty | 220 | — | — |
| unnamed column 20 | empty | 220 | — | — |
| unnamed column 21 | empty | 220 | — | — |
| unnamed column 22 | empty | 220 | — | — |
| unnamed column 23 | empty | 220 | — | — |
| unnamed column 24 | empty | 220 | — | — |
| unnamed column 25 | empty | 220 | — | — |
| unnamed column 26 | empty | 220 | — | — |

- DNAmethylation and RNAexpression Stemness Signatures.xlsx / mRNAsi has a 12,946 × 5 used rectangle. It contains source signature weights or probe annotations.

#### Malta source signature / mRNAsi

12,945 records × 5 fields. Key ENSEMBL has 12,945 distinct populated values, 0 extra repetitions and 0 records with a missing key. 25,890 missing cells (40.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| ENSEMBL | text/category | 0 | 12,945 distinct | — |
| HUGO | text/category | 0 | 12,945 distinct | — |
| Weight | number | 0 | -0.0101756 to 0.0162663 / -0.02882 / 0.008% / 0.008% | — |
| unnamed column 4 | empty | 12,945 | — | — |
| unnamed column 5 | empty | 12,945 | — | — |

- DNAmethylation and RNAexpression Stemness Signatures.xlsx / EREG-mDNAsi has a 89 × 26 used rectangle. It contains source signature weights or probe annotations.

#### Malta source signature / EREG-mDNAsi

88 records × 26 fields. Key DNA methylation-based Epigenetically regulated probe signature (87 probes) has 88 distinct populated values, 0 extra repetitions and 0 records with a missing key. 2,112 missing cells (92.308%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| DNA methylation-based Epigenetically regulated probe signature (87 probes) | text/category | 0 | 88 distinct | — |
| unnamed column 2 | text/category | 0 | 88 distinct | — |
| unnamed column 3 | empty | 88 | — | — |
| unnamed column 4 | empty | 88 | — | — |
| unnamed column 5 | empty | 88 | — | — |
| unnamed column 6 | empty | 88 | — | — |
| unnamed column 7 | empty | 88 | — | — |
| unnamed column 8 | empty | 88 | — | — |
| unnamed column 9 | empty | 88 | — | — |
| unnamed column 10 | empty | 88 | — | — |
| unnamed column 11 | empty | 88 | — | — |
| unnamed column 12 | empty | 88 | — | — |
| unnamed column 13 | empty | 88 | — | — |
| unnamed column 14 | empty | 88 | — | — |
| unnamed column 15 | empty | 88 | — | — |
| unnamed column 16 | empty | 88 | — | — |
| unnamed column 17 | empty | 88 | — | — |
| unnamed column 18 | empty | 88 | — | — |
| unnamed column 19 | empty | 88 | — | — |
| unnamed column 20 | empty | 88 | — | — |
| unnamed column 21 | empty | 88 | — | — |
| unnamed column 22 | empty | 88 | — | — |
| unnamed column 23 | empty | 88 | — | — |
| unnamed column 24 | empty | 88 | — | — |
| unnamed column 25 | empty | 88 | — | — |
| unnamed column 26 | empty | 88 | — | — |

- DNAmethylation and RNAexpression Stemness Signatures.xlsx / DMPsi has a 64 × 26 used rectangle. It contains source signature weights or probe annotations.

#### Malta source signature / DMPsi

63 records × 26 fields. Key Differentially methylated probes stem cell signature (62 probes) has 63 distinct populated values, 0 extra repetitions and 0 records with a missing key. 1,512 missing cells (92.308%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| Differentially methylated probes stem cell signature (62 probes) | text/category | 0 | 63 distinct | — |
| unnamed column 2 | text/category | 0 | 63 distinct | — |
| unnamed column 3 | empty | 63 | — | — |
| unnamed column 4 | empty | 63 | — | — |
| unnamed column 5 | empty | 63 | — | — |
| unnamed column 6 | empty | 63 | — | — |
| unnamed column 7 | empty | 63 | — | — |
| unnamed column 8 | empty | 63 | — | — |
| unnamed column 9 | empty | 63 | — | — |
| unnamed column 10 | empty | 63 | — | — |
| unnamed column 11 | empty | 63 | — | — |
| unnamed column 12 | empty | 63 | — | — |
| unnamed column 13 | empty | 63 | — | — |
| unnamed column 14 | empty | 63 | — | — |
| unnamed column 15 | empty | 63 | — | — |
| unnamed column 16 | empty | 63 | — | — |
| unnamed column 17 | empty | 63 | — | — |
| unnamed column 18 | empty | 63 | — | — |
| unnamed column 19 | empty | 63 | — | — |
| unnamed column 20 | empty | 63 | — | — |
| unnamed column 21 | empty | 63 | — | — |
| unnamed column 22 | empty | 63 | — | — |
| unnamed column 23 | empty | 63 | — | — |
| unnamed column 24 | empty | 63 | — | — |
| unnamed column 25 | empty | 63 | — | — |
| unnamed column 26 | empty | 63 | — | — |

- DNAmethylation and RNAexpression Stemness Signatures.xlsx / ENHsi has a 84 × 26 used rectangle. It contains source signature weights or probe annotations.

#### Malta source signature / ENHsi

83 records × 26 fields. Key DNA methylation-based pluripotent stem cell enhancer signature (82 probes) has 83 distinct populated values, 0 extra repetitions and 0 records with a missing key. 1,992 missing cells (92.308%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| DNA methylation-based pluripotent stem cell enhancer signature (82 probes) | text/category | 0 | 83 distinct | — |
| unnamed column 2 | text/category | 0 | 83 distinct | — |
| unnamed column 3 | empty | 83 | — | — |
| unnamed column 4 | empty | 83 | — | — |
| unnamed column 5 | empty | 83 | — | — |
| unnamed column 6 | empty | 83 | — | — |
| unnamed column 7 | empty | 83 | — | — |
| unnamed column 8 | empty | 83 | — | — |
| unnamed column 9 | empty | 83 | — | — |
| unnamed column 10 | empty | 83 | — | — |
| unnamed column 11 | empty | 83 | — | — |
| unnamed column 12 | empty | 83 | — | — |
| unnamed column 13 | empty | 83 | — | — |
| unnamed column 14 | empty | 83 | — | — |
| unnamed column 15 | empty | 83 | — | — |
| unnamed column 16 | empty | 83 | — | — |
| unnamed column 17 | empty | 83 | — | — |
| unnamed column 18 | empty | 83 | — | — |
| unnamed column 19 | empty | 83 | — | — |
| unnamed column 20 | empty | 83 | — | — |
| unnamed column 21 | empty | 83 | — | — |
| unnamed column 22 | empty | 83 | — | — |
| unnamed column 23 | empty | 83 | — | — |
| unnamed column 24 | empty | 83 | — | — |
| unnamed column 25 | empty | 83 | — | — |
| unnamed column 26 | empty | 83 | — | — |

- DNAmethylation and RNAexpression Stemness Signatures.xlsx / EREG-mRNAsi has a 105 × 26 used rectangle. It contains source signature weights or probe annotations.

#### Malta source signature / EREG-mRNAsi

104 records × 26 fields. Key RNA expression-based Epigenetically regulated gene signature (103 genes) has 104 distinct populated values, 0 extra repetitions and 0 records with a missing key. 2,392 missing cells (88.462%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| RNA expression-based Epigenetically regulated gene signature (103 genes) | text/category | 0 | 104 distinct | — |
| unnamed column 2 | text/category | 0 | 104 distinct | — |
| unnamed column 3 | text/category | 0 | 104 distinct | — |
| unnamed column 4 | empty | 104 | — | — |
| unnamed column 5 | empty | 104 | — | — |
| unnamed column 6 | empty | 104 | — | — |
| unnamed column 7 | empty | 104 | — | — |
| unnamed column 8 | empty | 104 | — | — |
| unnamed column 9 | empty | 104 | — | — |
| unnamed column 10 | empty | 104 | — | — |
| unnamed column 11 | empty | 104 | — | — |
| unnamed column 12 | empty | 104 | — | — |
| unnamed column 13 | empty | 104 | — | — |
| unnamed column 14 | empty | 104 | — | — |
| unnamed column 15 | empty | 104 | — | — |
| unnamed column 16 | empty | 104 | — | — |
| unnamed column 17 | empty | 104 | — | — |
| unnamed column 18 | empty | 104 | — | — |
| unnamed column 19 | empty | 104 | — | — |
| unnamed column 20 | empty | 104 | — | — |
| unnamed column 21 | empty | 104 | — | — |
| unnamed column 22 | empty | 104 | — | — |
| unnamed column 23 | empty | 104 | — | — |
| unnamed column 24 | empty | 104 | — | — |
| unnamed column 25 | empty | 104 | — | — |
| unnamed column 26 | empty | 104 | — | — |

#### GDC-PANCAN.basic_phenotype.tsv

19,188 records × 7 fields. Key sample has 19,188 distinct populated values, 0 extra repetitions and 0 records with a missing key. 1,266 missing cells (0.943%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| sample | text/category | 0 | 19,188 distinct | — |
| program | text/category | 0 | 2 distinct (TARGET, TCGA) | — |
| sample_type_id | text/category | 0 | 17 distinct | — |
| sample_type | text/category | 71 | 15 distinct | — |
| project_id | text/category | 234 | 40 distinct | — |
| Age at Diagnosis in Years | number | 511 | 0 to 90 / -0.5431 / 0.005% / 0.321% | 0 |
| Gender | text/category | 450 | 4 distinct (Female, Male, Unknown, not reported) | — |

#### NIHMS953262-supplement-8.xlsx / StemnessScores_RNAexp

10,885 records × 5 fields. Key TCGAlong.id has 10,885 distinct populated values, 0 extra repetitions and 0 records with a missing key. 33 missing cells (0.061%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| TCGAlong.id | text/category | 0 | 10,885 distinct | — |
| cancer.type | text/category | 33 | 33 distinct | — |
| sample.type | integer | 0 | 1 to 11 / 2.942 / 87.745% / 6.523% | — |
| mRNAsi | number | 0 | 0 to 1 / 0.4286 / 0.009% / 0.009% | 0 |
| EREG-mRNAsi | number | 0 | 0 to 1 / -0.1497 / 0.009% / 0.009% | 0 |

#### NIHMS953262-supplement-8.xlsx / StemnessScores_DNAmeth

9,627 records × 7 fields. Key TCGAlong.id has 9,627 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| TCGAlong.id | text/category | 0 | 9,627 distinct | — |
| cancer.type | text/category | 0 | 33 distinct | — |
| sample.type | integer | 0 | 1 to 11 / 2.684 / 85.863% / 7.489% | — |
| mDNAsi | number | 0 | 0 to 1 / 2.602 / 0.010% / 0.010% | 0 |
| EREG-mDNAsi | number | 0 | 0 to 1 / 1.564 / 0.010% / 0.010% | 0 |
| DMPsi | number | 0 | 0 to 1 / 4.496 / 0.010% / 0.010% | 0 |
| ENHsi | number | 0 | 0 to 1 / 1.987 / 0.010% / 0.010% | 0 |

#### NIHMS958212-supplement-2.xlsx / PanImmune_MS

11,080 records × 64 fields. Key TCGA Participant Barcode has 11,080 distinct populated values, 0 extra repetitions and 0 records with a missing key. 106,186 missing cells (14.974%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| TCGA Participant Barcode | text/category | 0 | 11,080 distinct | — |
| TCGA Study | text/category | 0 | 33 distinct | — |
| Immune Subtype | text/category | 1,954 | 6 distinct (C1, C2, C3, C4, C5, C6) | — |
| TCGA Subtype | text/category | 3,555 | 98 distinct | — |
| Leukocyte Fraction | number | 632 | -9.29722e-05 to 0.9642 / 1.092 / 0.010% / 0.010% | 1 |
| Stromal Fraction | number | 1,300 | 0 to 0.92 / 0.2861 / 1.155% / 0.020% | 0 |
| Intratumor Heterogeneity | number | 1,300 | 0 to 0.99 / 1.545 / 18.681% / 0.031% | — |
| TIL Regional Fraction | number | 6,468 | 0 to 63.6486 / 1.977 / 1.041% / 0.022% | 0 |
| Proliferation | number | 1,420 | -2.8565 to 1.5898 / -0.5638 / 0.010% / 0.010% | — |
| Wound Healing | number | 1,420 | -0.762 to 0.912 / 0.04812 / 0.010% / 0.010% | — |
| Macrophage Regulation | number | 1,420 | -2.8156 to 2.3769 / -0.07899 / 0.010% / 0.010% | — |
| Lymphocyte Infiltration Signature Score | number | 1,420 | -3.4861 to 4.1743 / 0.09809 / 0.010% / 0.010% | — |
| IFN-gamma Response | number | 1,420 | -3.0325 to 3.0649 / 0.2637 / 0.010% / 0.010% | — |
| TGF-beta Response | number | 1,420 | -1.9033 to 1.3826 / -0.3786 / 0.010% / 0.010% | — |
| SNV Neoantigens | integer | 2,534 | 0 to 11244 / 13.42 / 0.480% / 0.012% | 0 |
| Indel Neoantigens | integer | 4,517 | 0 to 6721 / 9.149 / 12.677% / 0.015% | 0 |
| Silent Mutation Rate | number | 1,022 | 0 to 259.003 / 15.56 / 4.066% / 0.010% | 0 |
| Nonsilent Mutation Rate | number | 1,022 | 0 to 733.234 / 13.92 / 2.555% / 0.010% | 0 |
| Number of Segments | integer | 367 | 23 to 1966 / 3.527 / 0.009% / 0.009% | 0 |
| Fraction Altered | number | 367 | 0 to 1 / 0.3385 / 0.009% / 0.084% | 0 |
| Aneuploidy Score | integer | 620 | 0 to 34 / 0.6484 / 12.992% / 0.067% | — |
| Homologous Recombination Defects | integer | 605 | 0 to 101 / 1.219 / 12.019% / 0.010% | — |
| BCR Evenness | number | 6,014 | 0.0351995 to 1 / -1.868 / 0.020% / 0.099% | 0 |
| BCR Shannon | number | 5,332 | 0 to 7.21192 / -0.03516 / 11.865% / 0.017% | — |
| BCR Richness | integer | 5,332 | 1 to 3565 / 8.638 / 11.865% / 0.017% | — |
| TCR Shannon | number | 2,937 | 0 to 7.4696 / 0.07489 / 7.516% / 0.012% | — |
| TCR Richness | integer | 2,024 | 0 to 1783 / 9.015 / 10.082% / 0.011% | — |
| TCR Evenness | number | 3,549 | 0.0793377 to 1 / -5.642 / 0.013% / 1.275% | 1,600 (rounding) |
| CTA Score | number | 2,096 | -0.110657 to 8.22125 / 1.058 / 0.011% / 0.011% | — |
| Th1 Cells | number | 1,420 | -3150.65 to 3324.76 / -0.09299 / 0.010% / 0.010% | — |
| Th2 Cells | number | 1,420 | -2837.23 to 2583.76 / -0.2061 / 0.010% / 0.010% | — |
| Th17 Cells | number | 1,420 | -5847.01 to 6037.32 / -0.008957 / 0.010% / 0.010% | — |
| OS | integer | 132 | 0 to 1 / 0.7438 / 67.428% / 32.572% | 0 |
| OS Time | integer | 187 | 0 to 11252 / 2.456 / 0.982% / 0.009% | 0 |
| PFI | integer | 330 | 0 to 1 / 0.5549 / 63.367% / 36.633% | 0 |
| PFI Time | integer | 374 | 0 to 11217 / 2.598 / 0.953% / 0.009% | 0 |
| B Cells Memory | number | 1,387 | 0 to 0.672458 / 4.4 / 49.613% / 0.010% | — |
| B Cells Naive | number | 1,387 | 0 to 0.511754 / 2.326 / 28.670% / 0.010% | — |
| Dendritic Cells Activated | number | 1,387 | 0 to 0.377549 / 4.206 / 56.577% / 0.010% | — |
| Dendritic Cells Resting | number | 1,387 | 0 to 0.351374 / 4.04 / 52.069% / 0.010% | — |
| Eosinophils | number | 1,387 | 0 to 0.127283 / 7.909 / 89.126% / 0.010% | — |
| Macrophages M0 | number | 1,387 | 0 to 0.761021 / 2.048 / 32.663% / 0.010% | — |
| Macrophages M1 | number | 1,387 | 0 to 0.33893 / 1.239 / 12.762% / 0.010% | — |
| Macrophages M2 | number | 1,387 | 0 to 0.833071 / 0.6942 / 0.743% / 0.010% | — |
| Mast Cells Activated | number | 1,387 | 0 to 0.584511 / 3.219 / 63.004% / 0.010% | — |
| Mast Cells Resting | number | 1,387 | 0 to 0.636157 / 2.212 / 32.714% / 0.010% | — |
| Monocytes | number | 1,387 | 0 to 0.45203 / 2.893 / 16.187% / 0.010% | — |
| Neutrophils | number | 1,387 | 0 to 0.412824 / 7.32 / 60.332% / 0.010% | — |
| NK Cells Activated | number | 1,387 | 0 to 0.380696 / 1.444 / 21.995% / 0.010% | — |
| NK Cells Resting | number | 1,387 | 0 to 0.228418 / 2.603 / 59.930% / 0.010% | — |
| Plasma Cells | number | 1,387 | 0 to 0.543292 / 2.256 / 19.963% / 0.010% | — |
| T Cells CD4 Memory Activated | number | 1,387 | 0 to 0.198551 / 4.505 / 79.439% / 0.010% | — |
| T Cells CD4 Memory Resting | number | 1,387 | 0 to 0.538911 / 0.644 / 16.692% / 0.010% | — |
| T Cells CD4 Naive | number | 1,387 | 0 to 0.440635 / 6.741 / 90.746% / 0.010% | — |
| T Cells CD8 | number | 1,387 | 0 to 0.613594 / 1.249 / 2.063% / 0.010% | — |
| T Cells Follicular Helper | number | 1,387 | 0 to 0.362197 / 1.201 / 6.345% / 0.010% | — |
| T Cells gamma delta | number | 1,387 | 0 to 0.154494 / 8.393 / 92.851% / 0.010% | — |
| T Cells Regulatory Tregs | number | 1,387 | 0 to 0.280889 / 1.746 / 27.639% / 0.010% | — |
| Lymphocytes | number | 1,387 | 0.0304999 to 0.942571 / 0.007862 / 0.010% / 0.010% | — |
| Neutrophils | number | 1,387 | 0 to 0.412824 / 7.321 / 60.363% / 0.010% | — |
| Eosinophils | number | 1,387 | 0 to 0.127283 / 7.897 / 89.136% / 0.010% | — |
| Mast Cells | number | 1,387 | 0 to 0.636157 / 1.855 / 2.868% / 0.010% | — |
| Dendritic Cells | number | 1,387 | 0 to 0.421289 / 2.946 / 26.762% / 0.010% | — |
| Macrophages | number | 1,387 | 0.0120184 to 0.940687 / 0.279 / 0.010% / 0.010% | — |

#### TCGA-CDR-SupplementalTableS1.xlsx / TCGA-CDR

11,160 records × 34 fields. Key bcr_patient_barcode has 11,160 distinct populated values, 0 extra repetitions and 0 records with a missing key. 139,259 missing cells (36.701%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| unnamed column 1 | integer | 0 | 1 to 11160 / 0 / 0.009% / 0.009% | — |
| bcr_patient_barcode | text/category | 0 | 11,160 distinct | — |
| type | text/category | 0 | 33 distinct | — |
| age_at_initial_pathologic_diagnosis | integer | 51 | 10 to 90 / -0.4383 / 0.009% / 0.414% | 0 |
| gender | text/category | 0 | 2 distinct (FEMALE, MALE) | — |
| race | text/category | 1,170 | 6 distinct (AMERICAN INDIAN OR ALASKA NATIVE, ASIAN, BLACK OR AFRICAN AMERICAN, NATIVE HAWAIIAN OR OTHER PACIFIC ISLANDER, WHITE, [Not Evaluated]) | — |
| ajcc_pathologic_tumor_stage | text/category | 4,202 | 19 distinct | — |
| clinical_stage | text/category | 8,526 | 31 distinct | — |
| histological_type | text/category | 689 | 142 distinct | — |
| histological_grade | text/category | 6,519 | 8 distinct (G1, G2, G3, G4, GB, GX, High Grade, Low Grade) | — |
| initial_pathologic_dx_year | integer | 130 | 1978 to 2013 / -1.436 / 0.009% / 8.033% | — |
| menopause_status | text/category | 9,333 | 5 distinct (Indeterminate (neither Pre or Postmenopausal), Peri (6-12 months since last menstrual period), Post (prior bilateral ovariectomy OR >12 mo since LMP with no prior hysterectomy), Pre (<6 months since LMP AND no prior bilateral ovariectomy AND not on estrogen replacement), [Not Evaluated]) | — |
| birth_days_to | integer | 119 | -32918 to -3982 / 0.4404 / 0.009% / 0.009% | — |
| vital_status | text/category | 5 | 2 distinct (Alive, Dead) | — |
| tumor_status | text/category | 932 | 2 distinct (TUMOR FREE, WITH TUMOR) | — |
| last_contact_days_to | integer | 2,906 | -64 to 11252 / 2.271 / 0.012% / 0.012% | — |
| death_days_to | integer | 7,563 | 0 to 10870 / 3.063 / 0.528% / 0.028% | — |
| cause_of_death | text/category | 10,955 | 10 distinct (Cervical Cancer, Metastatic Uveal Melanoma, Other malignancy, Other, non-malignant disease, Other, specify, Pancreatic Cancer, Prostate Cancer, Stomach Cancer, Surgical Complications, Testicular Germ Cell Tumor (TGCT)) | — |
| new_tumor_event_type | text/category | 8,610 | 34 distinct | — |
| new_tumor_event_site | text/category | 9,836 | 59 distinct | — |
| new_tumor_event_site_other | text/category | 10,668 | 365 distinct | — |
| new_tumor_event_dx_days_to | integer | 7,814 | -359 to 10334 / 4.256 / 0.030% / 0.030% | — |
| treatment_outcome_first_course | text/category | 5,678 | 8 distinct (Complete Remission/Response, No Measureable Tumor or Tumor Markers, Normalization of Tumor Markers, but Residual Tumor Mass, Partial Remission/Response, Persistent Disease, Progressive Disease, Stable Disease, [Not Evaluated]) | — |
| margin_status | text/category | 9,919 | 3 distinct (Close, Negative, Positive) | — |
| residual_tumor | text/category | 9,964 | 4 distinct (R0, R1, R2, RX) | — |
| OS | integer | 9 | 0 to 1 / 0.7482 / 67.519% / 32.481% | 0 |
| OS.time | integer | 66 | 0 to 11252 / 2.443 / 0.973% / 0.009% | 0 |
| DSS | integer | 512 | 0 to 1 / 1.252 / 76.531% / 23.469% | 0 |
| DSS.time | integer | 252 | 0 to 11252 / 2.437 / 0.871% / 0.009% | 0 |
| DFI | integer | 5,629 | 0 to 1 / 1.483 / 79.787% / 20.213% | 0 |
| DFI.time | integer | 5,639 | 0 to 8556 / 2.194 / 0.453% / 0.018% | 0 |
| PFI | integer | 207 | 0 to 1 / 0.5616 / 63.517% / 36.483% | 0 |
| PFI.time | integer | 253 | 0 to 11217 / 2.579 / 0.944% / 0.009% | 0 |
| Redaction | text/category | 11,103 | 1 distinct (Redacted) | — |

- TCGA-CDR-SupplementalTableS1.xlsx / TCGA-CDR_Notes has a 34 × 3 used rectangle of field notes, site lookup or published diagnostics.

#### TCGA-CDR-SupplementalTableS1.xlsx / ExtraEndpoints

11,160 records × 19 fields. Key bcr_patient_barcode has 11,160 distinct populated values, 0 extra repetitions and 0 records with a missing key. 17,980 missing cells (8.480%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| unnamed column 1 | integer | 0 | 1 to 11160 / 0 / 0.009% / 0.009% | — |
| bcr_patient_barcode | text/category | 0 | 11,160 distinct | — |
| type | text/category | 0 | 33 distinct | — |
| PFI.1 | integer | 207 | 0 to 1 / 0.6141 / 64.676% / 35.324% | 0 |
| PFI.time.1 | integer | 253 | 0 to 11217 / 2.567 / 0.935% / 0.009% | 0 |
| PFI.2 | integer | 1,004 | 0 to 1 / 0.86 / 69.752% / 30.248% | 0 |
| PFI.time.2 | integer | 1,047 | 0 to 11217 / 2.48 / 0.969% / 0.010% | 0 |
| PFS | integer | 207 | 0 to 1 / 0.2359 / 55.857% / 44.143% | 0 |
| PFS.time | integer | 253 | 0 to 11217 / 2.579 / 0.944% / 0.009% | 0 |
| DSS_cr | integer | 512 | 0 to 2 / 1.457 / 70.680% / 5.851% | — |
| DSS.time.cr | integer | 252 | 0 to 11252 / 2.437 / 0.871% / 0.009% | — |
| DFI.cr | integer | 5,629 | 0 to 2 / 1.614 / 73.441% / 6.346% | — |
| DFI.time.cr | integer | 5,639 | 0 to 8556 / 2.194 / 0.453% / 0.018% | — |
| PFI.cr | integer | 209 | 0 to 2 / 0.8308 / 55.849% / 7.661% | — |
| PFI.time.cr | integer | 253 | 0 to 11217 / 2.579 / 0.944% / 0.009% | — |
| PFI.1.cr | integer | 209 | 0 to 2 / 0.8665 / 56.725% / 7.944% | — |
| PFI.time.1.cr | integer | 253 | 0 to 11217 / 2.567 / 0.935% / 0.009% | — |
| PFI.2.cr | integer | 1,006 | 0 to 2 / 1.039 / 61.178% / 8.568% | — |
| PFI.time.2.cr | integer | 1,047 | 0 to 11217 / 2.48 / 0.969% / 0.010% | — |

- TCGA-CDR-SupplementalTableS1.xlsx / ExtraEndpoints_Notes has a 22 × 3 used rectangle of field notes, site lookup or published diagnostics.

- TCGA-CDR-SupplementalTableS1.xlsx / Table4_PHAssumptionTests has a 31 × 10 used rectangle of field notes, site lookup or published diagnostics.

- TCGA-CDR-SupplementalTableS1.xlsx / Table5_PHAssumptionTests has a 44 × 20 used rectangle of field notes, site lookup or published diagnostics.

- TCGA-CDR-SupplementalTableS1.xlsx / TSS_Info has a 833 × 3 used rectangle of field notes, site lookup or published diagnostics.

- TCGA-CDR-SupplementalTableS1.xlsx / Fig2EFG_AdditionalInfo has a 22 × 34 used rectangle of field notes, site lookup or published diagnostics.

#### TCGA.Kallisto.fullIDs.cibersort.relative.tsv

11,373 records × 27 fields. Key SampleID has 11,312 distinct populated values, 61 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| SampleID | text/category | 0 | 11,312 distinct | — |
| CancerType | text/category | 0 | 33 distinct | — |
| B.cells.naive | number | 0 | 0 to 0.511754 / 2.231 / 27.724% / 0.009% | 0 |
| B.cells.memory | number | 0 | 0 to 0.672458 / 4.106 / 49.916% / 0.009% | 0 |
| Plasma.cells | number | 0 | 0 to 0.543292 / 2.192 / 19.590% / 0.009% | 0 |
| T.cells.CD8 | number | 0 | 0 to 0.613594 / 1.244 / 2.471% / 0.009% | 0 |
| T.cells.CD4.naive | number | 0 | 0 to 0.440635 / 6.745 / 90.460% / 0.009% | 0 |
| T.cells.CD4.memory.resting | number | 0 | 0 to 0.538911 / 0.6455 / 15.387% / 0.009% | 0 |
| T.cells.CD4.memory.activated | number | 0 | 0 to 0.198551 / 4.612 / 80.111% / 0.009% | 0 |
| T.cells.follicular.helper | number | 0 | 0 to 0.362197 / 1.194 / 8.432% / 0.009% | 0 |
| T.cells.regulatory..Tregs. | number | 0 | 0 to 0.280889 / 1.797 / 31.355% / 0.009% | 0 |
| T.cells.gamma.delta | number | 0 | 0 to 0.154494 / 8.402 / 92.720% / 0.009% | 0 |
| NK.cells.resting | number | 0 | 0 to 0.361349 / 2.701 / 59.360% / 0.009% | 0 |
| NK.cells.activated | number | 0 | 0 to 0.380696 / 1.439 / 22.703% / 0.009% | 0 |
| Monocytes | number | 0 | 0 to 0.887324 / 4.899 / 14.877% / 0.009% | — |
| Macrophages.M0 | number | 0 | 0 to 0.761021 / 2.145 / 35.760% / 0.009% | 0 |
| Macrophages.M1 | number | 0 | 0 to 0.33893 / 1.309 / 13.972% / 0.009% | 0 |
| Macrophages.M2 | number | 0 | 0 to 0.833071 / 0.6681 / 0.906% / 0.009% | 0 |
| Dendritic.cells.resting | number | 0 | 0 to 0.351374 / 4.142 / 54.172% / 0.009% | 0 |
| Dendritic.cells.activated | number | 0 | 0 to 0.377549 / 4.125 / 55.227% / 0.009% | 0 |
| Mast.cells.resting | number | 0 | 0 to 0.785456 / 2.382 / 32.102% / 0.009% | 0 |
| Mast.cells.activated | number | 0 | 0 to 0.584511 / 3.208 / 62.631% / 0.009% | 0 |
| Eosinophils | number | 0 | 0 to 0.351772 / 12.52 / 87.664% / 0.009% | — |
| Neutrophils | number | 0 | 0 to 0.412824 / 6.866 / 60.600% / 0.009% | — |
| P.value | number | 0 | 0 to 0.998 / 2.603 / 6.823% / 0.097% | — |
| Correlation | number | 0 | -0.0774779 to 0.791585 / 0.8848 / 0.009% / 0.009% | — |
| RMSE | number | 0 | 0.614695 to 1.17358 / -1.229 / 0.009% / 0.009% | — |

#### TCGASubtype.20170308.tsv

7,734 records × 10 fields. Key pan.samplesID has 7,734 distinct populated values, 0 extra repetitions and 0 records with a missing key. 32,884 missing cells (42.519%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| pan.samplesID | text/category | 0 | 7,734 distinct | — |
| cancer.type | text/category | 0 | 24 distinct | — |
| Subtype_mRNA | text/category | 1,660 | 42 distinct | — |
| Subtype_DNAmeth | text/category | 4,571 | 29 distinct | — |
| Subtype_protein | text/category | 5,803 | 14 distinct | — |
| Subtype_miRNA | text/category | 5,092 | 21 distinct | — |
| Subtype_CNA | text/category | 5,651 | 16 distinct | — |
| Subtype_Integrative | text/category | 6,378 | 21 distinct | — |
| Subtype_other | text/category | 3,729 | 47 distinct | — |
| Subtype_Selected | text/category | 0 | 99 distinct | — |

#### ACC-TP.patients.counts_and_rates.txt

90 records × 13 fields. Key name has 90 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| name | text/category | 0 | 90 distinct | — |
| nmut | integer | 0 | 53 to 2622 / 5.7 / 1.111% / 1.111% | 0 |
| n_coding | integer | 0 | 52 to 2557 / 5.704 / 1.111% / 1.111% | 0 |
| n_flank | integer | 0 | 1 to 65 / 5.068 / 6.667% / 1.111% | 0 |
| n_coding_nonsilent | integer | 0 | 35 to 1942 / 5.765 / 1.111% / 1.111% | 0 |
| fracflank | number | 0 | 0.00485437 to 0.0655738 / 0.2757 / 1.111% / 2.222% | 0 |
| callscheme | text/category | 0 | 2 distinct (0, 1) | — |
| callscheme_name | text/category | 0 | 2 distinct (coding only, exome+100bp flanks) | — |
| N_tot | integer | 0 | 3.4834e+07 to 3.4834e+07 / — / 100.000% / 100.000% | 0 |
| nsil_tot | integer | 0 | 8 to 565 / 5.317 / 1.111% / 1.111% | 0 |
| nnon_tot | integer | 0 | 31 to 1797 / 5.754 / 1.111% / 1.111% | 0 |
| rate_sil | number | 0 | 2.2966e-07 to 1.62198e-05 / 5.317 / 1.111% / 1.111% | 0 |
| rate_non | number | 0 | 8.89935e-07 to 5.15875e-05 / 5.754 / 1.111% / 1.111% | 0 |

#### BLCA-TP.patients.counts_and_rates.txt

395 records × 13 fields. Key name has 395 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| name | text/category | 0 | 395 distinct | — |
| nmut | integer | 0 | 1 to 4670 / 5.699 / 0.253% / 0.253% | 0 |
| n_coding | integer | 0 | 1 to 4449 / 5.647 / 0.253% / 0.253% | 0 |
| n_flank | integer | 0 | 0 to 221 / 6.321 / 0.759% / 0.253% | 0 |
| n_coding_nonsilent | integer | 0 | 0 to 3543 / 6.242 / 0.253% / 0.253% | 0 |
| fracflank | number | 0 | 0 to 0.207547 / 1.961 / 0.759% / 0.253% | 0 |
| callscheme | text/category | 0 | 2 distinct (0, 1) | — |
| callscheme_name | text/category | 0 | 2 distinct (coding only, exome+100bp flanks) | — |
| N_tot | integer | 0 | 3.4834e+07 to 3.4834e+07 / — / 100.000% / 100.000% | 0 |
| nsil_tot | integer | 0 | 0 to 842 / 3.955 / 0.253% / 0.253% | 0 |
| nnon_tot | integer | 0 | 0 to 3331 / 6.219 / 0.253% / 0.253% | 0 |
| rate_sil | number | 0 | 0 to 2.41718e-05 / 3.955 / 0.253% / 0.253% | 0 |
| rate_non | number | 0 | 0 to 9.56249e-05 / 6.219 / 0.253% / 0.253% | 0 |

#### BRCA-TP.patients.counts_and_rates.txt

988 records × 13 fields. Key name has 988 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| name | text/category | 0 | 988 distinct | — |
| nmut | integer | 0 | 1 to 5700 / 14.13 / 0.304% / 0.101% | 0 |
| n_coding | integer | 0 | 0 to 5314 / 14.32 / 0.101% / 0.101% | 0 |
| n_flank | integer | 0 | 0 to 386 / 10.15 / 12.652% / 0.101% | 0 |
| n_coding_nonsilent | integer | 0 | 0 to 4352 / 15 / 0.202% / 0.101% | 0 |
| fracflank | number | 0 | 0 to 1 / 3.472 / 12.652% / 0.101% | 0 |
| callscheme | text/category | 0 | 3 distinct (0, 1, 2) | — |
| callscheme_name | text/category | 0 | 3 distinct (all capture (no interval list), coding only, exome+100bp flanks) | — |
| N_tot | integer | 0 | 3.4834e+07 to 6.55054e+07 / 12.72 / 99.393% / 0.607% | 0 |
| nsil_tot | integer | 0 | 0 to 1004 / 12.82 / 1.518% / 0.101% | 0 |
| nnon_tot | integer | 0 | 0 to 4017 / 14.95 / 0.304% / 0.101% | 0 |
| rate_sil | number | 0 | 0 to 2.88224e-05 / 12.83 / 1.518% / 0.101% | 0 |
| rate_non | number | 0 | 0 to 0.000115318 / 14.95 / 0.304% / 0.101% | 0 |

#### CESC-TP.patients.counts_and_rates.txt

194 records × 13 fields. Key name has 194 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| name | text/category | 0 | 194 distinct | — |
| nmut | integer | 0 | 3 to 2724 / 4.074 / 1.031% / 0.515% | 0 |
| n_coding | integer | 0 | 2 to 2296 / 4.045 / 1.546% / 0.515% | 0 |
| n_flank | integer | 0 | 0 to 428 / 3.757 / 1.031% / 0.515% | 0 |
| n_coding_nonsilent | integer | 0 | 1 to 1821 / 4.243 / 0.515% / 0.515% | 0 |
| fracflank | number | 0 | 0 to 0.602649 / 1.894 / 1.031% / 0.515% | 0 |
| callscheme | text/category | 0 | 2 distinct (1, 2) | — |
| callscheme_name | text/category | 0 | 2 distinct (all capture (no interval list), exome+100bp flanks) | — |
| N_tot | integer | 0 | 3.4834e+07 to 6.55054e+07 / 3.638 / 93.814% / 6.186% | 0 |
| nsil_tot | integer | 0 | 0 to 498 / 3.693 / 2.577% / 0.515% | 0 |
| nnon_tot | integer | 0 | 1 to 1662 / 4.249 / 1.031% / 0.515% | 0 |
| rate_sil | number | 0 | 0 to 1.42964e-05 / 3.682 / 2.577% / 0.515% | 0 |
| rate_non | number | 0 | 2.87076e-08 to 4.7712e-05 / 4.237 / 1.031% / 0.515% | 0 |

#### CHOL-TP.patients.counts_and_rates.txt

35 records × 13 fields. Key name has 35 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| name | text/category | 0 | 35 distinct | — |
| nmut | integer | 0 | 94 to 1122 / 5.08 / 2.857% / 2.857% | 0 |
| n_coding | integer | 0 | 84 to 944 / 5.065 / 5.714% / 2.857% | 0 |
| n_flank | integer | 0 | 6 to 178 / 4.833 / 2.857% / 2.857% | 0 |
| n_coding_nonsilent | integer | 0 | 59 to 738 / 5.071 / 2.857% / 2.857% | 0 |
| fracflank | number | 0 | 0.0504202 to 0.225989 / -0.1029 / 2.857% / 2.857% | 0 |
| callscheme | text/category | 0 | 1 distinct (1) | — |
| callscheme_name | text/category | 0 | 1 distinct (exome+100bp flanks) | — |
| N_tot | integer | 0 | 3.4834e+07 to 3.4834e+07 / — / 100.000% / 100.000% | 0 |
| nsil_tot | integer | 0 | 14 to 188 / 4.753 / 2.857% / 2.857% | 0 |
| nnon_tot | integer | 0 | 56 to 696 / 5.06 / 2.857% / 2.857% | 0 |
| rate_sil | number | 0 | 4.01906e-07 to 5.39702e-06 / 4.753 / 2.857% / 2.857% | 0 |
| rate_non | number | 0 | 1.60762e-06 to 1.99805e-05 / 5.06 / 2.857% / 2.857% | 0 |

#### COAD-TP.patients.counts_and_rates.txt

367 records × 13 fields. Key name has 367 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| name | text/category | 0 | 367 distinct | — |
| nmut | integer | 0 | 27 to 8485 / 4.842 / 0.272% / 0.272% | 0 |
| n_coding | integer | 0 | 27 to 8321 / 4.836 / 0.545% / 0.272% | 0 |
| n_flank | integer | 0 | 0 to 184 / 5.105 / 14.441% / 0.272% | 0 |
| n_coding_nonsilent | integer | 0 | 19 to 6754 / 5.1 / 0.272% / 0.272% | 0 |
| fracflank | number | 0 | 0 to 0.0689655 / 1.078 / 14.441% / 0.272% | 0 |
| callscheme | text/category | 0 | 2 distinct (0, 1) | — |
| callscheme_name | text/category | 0 | 2 distinct (coding only, exome+100bp flanks) | — |
| N_tot | integer | 0 | 3.4834e+07 to 3.4834e+07 / — / 100.000% / 100.000% | 0 |
| nsil_tot | integer | 0 | 4 to 1468 / 3.911 / 0.272% / 0.272% | 0 |
| nnon_tot | integer | 0 | 18 to 6256 / 5.07 / 0.272% / 0.272% | 0 |
| rate_sil | number | 0 | 1.1483e-07 to 4.21427e-05 / 3.911 / 0.272% / 0.272% | 0 |
| rate_non | number | 0 | 5.16736e-07 to 0.000179594 / 5.07 / 0.272% / 0.272% | 0 |

#### COADREAD-TP.patients.counts_and_rates.txt

489 records × 13 fields. Key name has 489 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| name | text/category | 0 | 489 distinct | — |
| nmut | integer | 0 | 26 to 12386 / 6.832 / 0.204% / 0.204% | 0 |
| n_coding | integer | 0 | 26 to 12171 / 6.843 / 0.204% / 0.204% | 0 |
| n_flank | integer | 0 | 0 to 215 / 6.287 / 16.155% / 0.204% | 0 |
| n_coding_nonsilent | integer | 0 | 19 to 9761 / 7.113 / 0.204% / 0.204% | 0 |
| fracflank | number | 0 | 0 to 0.0689655 / 0.9225 / 16.155% / 0.204% | 0 |
| callscheme | text/category | 0 | 2 distinct (0, 1) | — |
| callscheme_name | text/category | 0 | 2 distinct (coding only, exome+100bp flanks) | — |
| N_tot | integer | 0 | 3.4834e+07 to 3.4834e+07 / — / 100.000% / 100.000% | 0 |
| nsil_tot | integer | 0 | 3 to 2294 / 5.83 / 0.204% / 0.204% | 0 |
| nnon_tot | integer | 0 | 18 to 9214 / 7.129 / 0.204% / 0.204% | 0 |
| rate_sil | number | 0 | 8.61227e-08 to 6.58551e-05 / 5.83 / 0.204% / 0.204% | 0 |
| rate_non | number | 0 | 5.16736e-07 to 0.000264511 / 7.129 / 0.204% / 0.204% | 0 |

#### DLBC-TP.patients.counts_and_rates.txt

48 records × 13 fields. Key name has 48 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| name | text/category | 0 | 48 distinct | — |
| nmut | integer | 0 | 25 to 4755 / 5.267 / 2.083% / 2.083% | 0 |
| n_coding | integer | 0 | 24 to 4597 / 5.24 / 2.083% / 2.083% | 0 |
| n_flank | integer | 0 | 0 to 158 / 5.923 / 6.250% / 2.083% | 0 |
| n_coding_nonsilent | integer | 0 | 16 to 2384 / 4.689 / 2.083% / 2.083% | 0 |
| fracflank | number | 0 | 0 to 0.0652174 / 0.9618 / 6.250% / 2.083% | 0 |
| callscheme | text/category | 0 | 2 distinct (0, 1) | — |
| callscheme_name | text/category | 0 | 2 distinct (coding only, exome+100bp flanks) | — |
| N_tot | integer | 0 | 3.4834e+07 to 3.4834e+07 / — / 100.000% / 100.000% | 0 |
| nsil_tot | integer | 0 | 6 to 2045 / 5.773 / 2.083% / 2.083% | 0 |
| nnon_tot | integer | 0 | 14 to 2146 / 4.612 / 2.083% / 2.083% | 0 |
| rate_sil | number | 0 | 1.72245e-07 to 5.8707e-05 / 5.773 / 2.083% / 2.083% | 0 |
| rate_non | number | 0 | 4.01906e-07 to 6.16064e-05 / 4.612 / 2.083% / 2.083% | 0 |

#### ESCA-TP.patients.counts_and_rates.txt

185 records × 13 fields. Key name has 185 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| name | text/category | 0 | 185 distinct | — |
| nmut | integer | 0 | 5 to 3034 / 6.925 / 0.541% / 0.541% | 0 |
| n_coding | integer | 0 | 2 to 2363 / 6.562 / 0.541% / 0.541% | 0 |
| n_flank | integer | 0 | 3 to 671 / 7.961 / 0.541% / 0.541% | 0 |
| n_coding_nonsilent | integer | 0 | 2 to 1859 / 6.522 / 0.541% / 0.541% | 0 |
| fracflank | number | 0 | 0.0508475 to 0.6 / 4.581 / 0.541% / 0.541% | 0 |
| callscheme | text/category | 0 | 1 distinct (1) | — |
| callscheme_name | text/category | 0 | 1 distinct (exome+100bp flanks) | — |
| N_tot | integer | 0 | 3.4834e+07 to 3.4834e+07 / — / 100.000% / 100.000% | 0 |
| nsil_tot | integer | 0 | 0 to 466 / 6.56 / 0.541% / 0.541% | 0 |
| nnon_tot | integer | 0 | 2 to 1717 / 6.564 / 0.541% / 0.541% | 0 |
| rate_sil | number | 0 | 0 to 1.33777e-05 / 6.56 / 0.541% / 0.541% | 0 |
| rate_non | number | 0 | 5.74151e-08 to 4.92909e-05 / 6.564 / 0.541% / 0.541% | 0 |

#### GBM-TP.patients.counts_and_rates.txt

283 records × 13 fields. Key name has 283 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| name | text/category | 0 | 283 distinct | — |
| nmut | integer | 0 | 3 to 264 / 1.437 / 0.353% / 0.353% | 0 |
| n_coding | integer | 0 | 2 to 259 / 1.47 / 0.353% / 0.353% | 0 |
| n_flank | integer | 0 | 0 to 9 / 1.012 / 16.254% / 0.353% | 0 |
| n_coding_nonsilent | integer | 0 | 2 to 174 / 1.155 / 0.353% / 0.353% | 0 |
| fracflank | number | 0 | 0 to 0.333333 / 5.506 / 16.254% / 0.353% | 0 |
| callscheme | text/category | 0 | 2 distinct (0, 1) | — |
| callscheme_name | text/category | 0 | 2 distinct (coding only, exome+100bp flanks) | — |
| N_tot | integer | 0 | 3.4834e+07 to 3.4834e+07 / — / 100.000% / 100.000% | 0 |
| nsil_tot | integer | 0 | 0 to 84 / 2.279 / 0.707% / 0.353% | 0 |
| nnon_tot | integer | 0 | 2 to 164 / 1.134 / 0.353% / 0.353% | 0 |
| rate_sil | number | 0 | 0 to 2.41143e-06 / 2.279 / 0.707% / 0.353% | 0 |
| rate_non | number | 0 | 5.74151e-08 to 4.70804e-06 / 1.134 / 0.353% / 0.353% | 0 |

#### HNSC-TP.patients.counts_and_rates.txt

511 records × 13 fields. Key name has 511 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| name | text/category | 0 | 511 distinct | — |
| nmut | integer | 0 | 5 to 4352 / 8.776 / 0.196% / 0.196% | 0 |
| n_coding | integer | 0 | 4 to 4166 / 8.82 / 0.196% / 0.196% | 0 |
| n_flank | integer | 0 | 0 to 186 / 7.067 / 0.783% / 0.196% | 0 |
| n_coding_nonsilent | integer | 0 | 3 to 3096 / 8.74 / 0.196% / 0.196% | 0 |
| fracflank | number | 0 | 0 to 0.210526 / 1.57 / 0.783% / 0.391% | 0 |
| callscheme | text/category | 0 | 2 distinct (0, 1) | — |
| callscheme_name | text/category | 0 | 2 distinct (coding only, exome+100bp flanks) | — |
| N_tot | integer | 0 | 3.4834e+07 to 3.4834e+07 / — / 100.000% / 100.000% | 0 |
| nsil_tot | integer | 0 | 1 to 1003 / 9.123 / 0.196% / 0.196% | 0 |
| nnon_tot | integer | 0 | 3 to 2931 / 8.751 / 0.196% / 0.196% | 0 |
| rate_sil | number | 0 | 2.87076e-08 to 2.87937e-05 / 9.123 / 0.196% / 0.196% | 0 |
| rate_non | number | 0 | 8.61227e-08 to 8.41419e-05 / 8.751 / 0.196% / 0.196% | 0 |

#### KICH-TP.patients.counts_and_rates.txt

66 records × 13 fields. Key name has 66 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| name | text/category | 0 | 66 distinct | — |
| nmut | integer | 0 | 50 to 1162 / 7.185 / 1.515% / 1.515% | 0 |
| n_coding | integer | 0 | 50 to 1121 / 7.193 / 3.030% / 1.515% | 0 |
| n_flank | integer | 0 | 0 to 41 / 5.076 / 4.545% / 1.515% | 0 |
| n_coding_nonsilent | integer | 0 | 35 to 793 / 7.176 / 1.515% / 1.515% | 0 |
| fracflank | number | 0 | 0 to 0.139535 / 1.302 / 4.545% / 1.515% | 0 |
| callscheme | text/category | 0 | 2 distinct (0, 1) | — |
| callscheme_name | text/category | 0 | 2 distinct (coding only, exome+100bp flanks) | — |
| N_tot | integer | 0 | 3.4834e+07 to 3.4834e+07 / — / 100.000% / 100.000% | 0 |
| nsil_tot | integer | 0 | 8 to 306 / 7.057 / 3.030% / 1.515% | 0 |
| nnon_tot | integer | 0 | 31 to 738 / 7.174 / 1.515% / 1.515% | 0 |
| rate_sil | number | 0 | 2.2966e-07 to 8.78451e-06 / 7.057 / 3.030% / 1.515% | 0 |
| rate_non | number | 0 | 8.89935e-07 to 2.11862e-05 / 7.174 / 1.515% / 1.515% | 0 |

#### KIRC-TP.patients.counts_and_rates.txt

499 records × 13 fields. Key name has 499 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| name | text/category | 0 | 499 distinct | — |
| nmut | integer | 0 | 1 to 1197 / 6.311 / 11.824% / 0.200% | 0 |
| n_coding | integer | 0 | 1 to 1134 / 6.368 / 11.824% / 0.200% | 0 |
| n_flank | integer | 0 | 0 to 63 / 4.682 / 24.649% / 0.200% | 0 |
| n_coding_nonsilent | integer | 0 | 1 to 1029 / 6.685 / 11.824% / 0.200% | 0 |
| fracflank | number | 0 | 0 to 0.4 / 1.882 / 24.649% / 0.200% | 0 |
| callscheme | text/category | 0 | 2 distinct (0, 1) | — |
| callscheme_name | text/category | 0 | 2 distinct (coding only, exome+100bp flanks) | — |
| N_tot | integer | 0 | 3.4834e+07 to 3.4834e+07 / — / 100.000% / 100.000% | 0 |
| nsil_tot | integer | 0 | 0 to 174 / 5.76 / 13.427% / 0.200% | 0 |
| nnon_tot | integer | 0 | 0 to 967 / 6.7 / 0.200% / 0.200% | 0 |
| rate_sil | number | 0 | 0 to 4.99512e-06 / 5.76 / 13.427% / 0.200% | 0 |
| rate_non | number | 0 | 0 to 2.77602e-05 / 6.7 / 0.200% / 0.200% | 0 |

#### KIRP-TP.patients.counts_and_rates.txt

282 records × 13 fields. Key name has 282 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| name | text/category | 0 | 282 distinct | — |
| nmut | integer | 0 | 6 to 160 / 0.338 / 0.355% / 0.355% | 0 |
| n_coding | integer | 0 | 6 to 159 / 0.3395 / 0.355% / 0.355% | 0 |
| n_flank | integer | 0 | 0 to 8 / 1.308 / 27.305% / 0.355% | 0 |
| n_coding_nonsilent | integer | 0 | 5 to 123 / 0.3766 / 0.355% / 0.355% | 0 |
| fracflank | number | 0 | 0 to 0.111111 / 1.54 / 27.305% / 0.355% | 0 |
| callscheme | text/category | 0 | 2 distinct (0, 1) | — |
| callscheme_name | text/category | 0 | 2 distinct (coding only, exome+100bp flanks) | — |
| N_tot | integer | 0 | 3.4834e+07 to 3.4834e+07 / — / 100.000% / 100.000% | 0 |
| nsil_tot | integer | 0 | 0 to 35 / 0.365 / 0.709% / 0.355% | 0 |
| nnon_tot | integer | 0 | 5 to 114 / 0.3984 / 0.355% / 0.355% | 0 |
| rate_sil | number | 0 | 0 to 1.00476e-06 / 0.365 / 0.709% / 0.355% | 0 |
| rate_non | number | 0 | 1.43538e-07 to 3.27266e-06 / 0.3984 / 0.355% / 0.355% | 0 |

#### LGG-TP.patients.counts_and_rates.txt

516 records × 13 fields. Key name has 516 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| name | text/category | 0 | 516 distinct | — |
| nmut | integer | 0 | 3 to 17160 / 22.57 / 0.194% / 0.194% | 0 |
| n_coding | integer | 0 | 2 to 16598 / 22.57 / 0.194% / 0.194% | 0 |
| n_flank | integer | 0 | 0 to 562 / 22.16 / 2.519% / 0.194% | 0 |
| n_coding_nonsilent | integer | 0 | 1 to 12452 / 22.58 / 0.194% / 0.194% | 0 |
| fracflank | number | 0 | 0 to 0.4 / 1.609 / 2.519% / 0.194% | 0 |
| callscheme | text/category | 0 | 2 distinct (0, 1) | — |
| callscheme_name | text/category | 0 | 2 distinct (coding only, exome+100bp flanks) | — |
| N_tot | integer | 0 | 3.4834e+07 to 3.4834e+07 / — / 100.000% / 100.000% | 0 |
| nsil_tot | integer | 0 | 0 to 3914 / 22.54 / 1.357% / 0.194% | 0 |
| nnon_tot | integer | 0 | 1 to 11796 / 22.58 / 0.194% / 0.194% | 0 |
| rate_sil | number | 0 | 0 to 0.000112361 / 22.54 / 1.357% / 0.194% | 0 |
| rate_non | number | 0 | 2.87076e-08 to 0.000338634 / 22.58 / 0.194% / 0.194% | 0 |

#### LIHC-TP.patients.counts_and_rates.txt

373 records × 13 fields. Key name has 373 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| name | text/category | 0 | 373 distinct | — |
| nmut | integer | 0 | 3 to 1450 / 4.418 / 0.536% / 0.268% | 0 |
| n_coding | integer | 0 | 3 to 1436 / 4.403 / 0.536% / 0.268% | 0 |
| n_flank | integer | 0 | 0 to 47 / 5.303 / 17.158% / 0.268% | 0 |
| n_coding_nonsilent | integer | 0 | 3 to 1264 / 4.789 / 0.536% / 0.268% | 0 |
| fracflank | number | 0 | 0 to 0.0810811 / 0.8196 / 17.158% / 0.268% | 0 |
| callscheme | text/category | 0 | 2 distinct (0, 1) | — |
| callscheme_name | text/category | 0 | 2 distinct (coding only, exome+100bp flanks) | — |
| N_tot | integer | 0 | 3.4834e+07 to 3.4834e+07 / — / 100.000% / 100.000% | 0 |
| nsil_tot | integer | 0 | 0 to 319 / 4.421 / 0.536% / 0.268% | 0 |
| nnon_tot | integer | 0 | 2 to 1193 / 4.804 / 0.268% / 0.268% | 0 |
| rate_sil | number | 0 | 0 to 9.15771e-06 / 4.421 / 0.536% / 0.268% | 0 |
| rate_non | number | 0 | 5.74151e-08 to 3.42481e-05 / 4.804 / 0.268% / 0.268% | 0 |

#### LUAD-TP.patients.counts_and_rates.txt

563 records × 13 fields. Key name has 563 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| name | text/category | 0 | 563 distinct | — |
| nmut | integer | 0 | 5 to 3191 / 2.415 / 0.178% / 0.178% | 0 |
| n_coding | integer | 0 | 3 to 2582 / 2.261 / 0.178% / 0.178% | 0 |
| n_flank | integer | 0 | 0 to 609 / 4.663 / 0.533% / 0.178% | 0 |
| n_coding_nonsilent | integer | 0 | 1 to 2033 / 2.286 / 0.178% / 0.178% | 0 |
| fracflank | number | 0 | 0 to 0.973485 / 4.223 / 0.533% / 0.178% | 0 |
| callscheme | text/category | 0 | 3 distinct (0, 1, 2) | — |
| callscheme_name | text/category | 0 | 3 distinct (all capture (no interval list), coding only, exome+100bp flanks) | — |
| N_tot | integer | 0 | 3.4834e+07 to 6.55054e+07 / 4.142 / 95.027% / 4.973% | 0 |
| nsil_tot | integer | 0 | 1 to 523 / 2.177 / 0.710% / 0.178% | 0 |
| nnon_tot | integer | 0 | 1 to 1914 / 2.283 / 0.178% / 0.178% | 0 |
| rate_sil | number | 0 | 2.87076e-08 to 1.50141e-05 / 2.174 / 0.710% / 0.178% | 0 |
| rate_non | number | 0 | 2.87076e-08 to 5.49463e-05 / 2.279 / 0.178% / 0.178% | 0 |

#### LUSC-TP.patients.counts_and_rates.txt

178 records × 13 fields. Key name has 178 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| name | text/category | 0 | 178 distinct | — |
| nmut | integer | 0 | 1 to 3731 / 6.489 / 0.562% / 0.562% | 0 |
| n_coding | integer | 0 | 1 to 3647 / 6.467 / 0.562% / 0.562% | 0 |
| n_flank | integer | 0 | 0 to 84 / 6.153 / 1.124% / 0.562% | 0 |
| n_coding_nonsilent | integer | 0 | 1 to 2448 / 5.531 / 1.124% / 0.562% | 0 |
| fracflank | number | 0 | 0 to 0.078125 / 1.194 / 1.124% / 0.562% | 0 |
| callscheme | text/category | 0 | 2 distinct (0, 1) | — |
| callscheme_name | text/category | 0 | 2 distinct (coding only, exome+100bp flanks) | — |
| N_tot | integer | 0 | 3.4834e+07 to 3.4834e+07 / — / 100.000% / 100.000% | 0 |
| nsil_tot | integer | 0 | 0 to 1144 / 8.825 / 0.562% / 0.562% | 0 |
| nnon_tot | integer | 0 | 0 to 2329 / 5.526 / 0.562% / 0.562% | 0 |
| rate_sil | number | 0 | 0 to 3.28414e-05 / 8.825 / 0.562% / 0.562% | 0 |
| rate_non | number | 0 | 0 to 6.68599e-05 / 5.526 / 0.562% / 0.562% | 0 |

#### OV-TP.patients.counts_and_rates.txt

467 records × 13 fields. Key name has 467 distinct populated values, 0 extra repetitions and 0 records with a missing key. 1 missing cells (0.016%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| name | text/category | 0 | 467 distinct | — |
| nmut | integer | 0 | 0 to 208 / 1.159 / 0.214% / 0.214% | 0 |
| n_coding | integer | 0 | 0 to 189 / 1.138 / 0.214% / 0.214% | 0 |
| n_flank | integer | 0 | 0 to 26 / 1.249 / 31.692% / 0.214% | 0 |
| n_coding_nonsilent | integer | 0 | 0 to 155 / 1.156 / 0.428% / 0.214% | 0 |
| fracflank | number | 1 | 0 to 0.423077 / 0.9491 / 31.545% / 0.215% | 0 |
| callscheme | text/category | 0 | 2 distinct (0, 1) | — |
| callscheme_name | text/category | 0 | 2 distinct (coding only, exome+100bp flanks) | — |
| N_tot | integer | 0 | 3.4834e+07 to 3.4834e+07 / — / 100.000% / 100.000% | 0 |
| nsil_tot | integer | 0 | 0 to 48 / 1.117 / 3.640% / 0.214% | 0 |
| nnon_tot | integer | 0 | 0 to 144 / 1.122 / 0.428% / 0.214% | 0 |
| rate_sil | number | 0 | 0 to 1.37796e-06 / 1.117 / 3.640% / 0.214% | 0 |
| rate_non | number | 0 | 0 to 4.13389e-06 / 1.122 / 0.428% / 0.214% | 0 |

#### PAAD-TP.patients.counts_and_rates.txt

184 records × 13 fields. Key name has 184 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| name | text/category | 0 | 184 distinct | — |
| nmut | integer | 0 | 57 to 22388 / 13.42 / 0.543% / 0.543% | 0 |
| n_coding | integer | 0 | 43 to 21514 / 13.42 / 0.543% / 0.543% | 0 |
| n_flank | integer | 0 | 7 to 874 / 12.78 / 1.087% / 0.543% | 0 |
| n_coding_nonsilent | integer | 0 | 36 to 15973 / 13.41 / 0.543% / 0.543% | 0 |
| fracflank | number | 0 | 0.0390388 to 0.295082 / 0.6112 / 0.543% / 0.543% | 0 |
| callscheme | text/category | 0 | 1 distinct (1) | — |
| callscheme_name | text/category | 0 | 1 distinct (exome+100bp flanks) | — |
| N_tot | integer | 0 | 3.4834e+07 to 3.4834e+07 / — / 100.000% / 100.000% | 0 |
| nsil_tot | integer | 0 | 0 to 5270 / 13.42 / 1.630% / 0.543% | 0 |
| nnon_tot | integer | 0 | 35 to 15134 / 13.42 / 0.543% / 0.543% | 0 |
| rate_sil | number | 0 | 0 to 0.000151289 / 13.42 / 1.630% / 0.543% | 0 |
| rate_non | number | 0 | 1.00476e-06 to 0.00043446 / 13.42 / 0.543% / 0.543% | 0 |

#### PCPG-TP.patients.counts_and_rates.txt

179 records × 13 fields. Key name has 179 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| name | text/category | 0 | 179 distinct | — |
| nmut | integer | 0 | 6 to 49 / 0.8576 / 0.559% / 0.559% | 0 |
| n_coding | integer | 0 | 6 to 46 / 0.8443 / 3.352% / 0.559% | 0 |
| n_flank | integer | 0 | 0 to 9 / 0.7541 / 7.263% / 0.559% | 0 |
| n_coding_nonsilent | integer | 0 | 3 to 39 / 0.8867 / 0.559% / 0.559% | 0 |
| fracflank | number | 0 | 0 to 0.470588 / 0.5811 / 7.263% / 0.559% | 0 |
| callscheme | text/category | 0 | 1 distinct (1) | — |
| callscheme_name | text/category | 0 | 1 distinct (exome+100bp flanks) | — |
| N_tot | integer | 0 | 3.4834e+07 to 3.4834e+07 / — / 100.000% / 100.000% | 0 |
| nsil_tot | integer | 0 | 0 to 11 / 0.7517 / 4.469% / 0.559% | 0 |
| nnon_tot | integer | 0 | 3 to 35 / 0.8159 / 1.117% / 0.559% | 0 |
| rate_sil | number | 0 | 0 to 3.15783e-07 / 0.7517 / 4.469% / 0.559% | 0 |
| rate_non | number | 0 | 8.61227e-08 to 1.00476e-06 / 0.8159 / 1.117% / 0.559% | 0 |

#### PRAD-TP.patients.counts_and_rates.txt

498 records × 13 fields. Key name has 498 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| name | text/category | 0 | 498 distinct | — |
| nmut | integer | 0 | 3 to 9483 / 21.5 / 0.201% / 0.201% | 0 |
| n_coding | integer | 0 | 1 to 9108 / 21.51 / 0.201% / 0.201% | 0 |
| n_flank | integer | 0 | 0 to 375 / 20.66 / 3.815% / 0.201% | 0 |
| n_coding_nonsilent | integer | 0 | 1 to 6450 / 21.46 / 0.201% / 0.201% | 0 |
| fracflank | number | 0 | 0 to 0.875 / 4.863 / 3.815% / 0.201% | 0 |
| callscheme | text/category | 0 | 2 distinct (0, 1) | — |
| callscheme_name | text/category | 0 | 2 distinct (coding only, exome+100bp flanks) | — |
| N_tot | integer | 0 | 3.4834e+07 to 3.4834e+07 / — / 100.000% / 100.000% | 0 |
| nsil_tot | integer | 0 | 0 to 2508 / 21.59 / 0.402% / 0.201% | 0 |
| nnon_tot | integer | 0 | 0 to 6079 / 21.46 / 0.201% / 0.201% | 0 |
| rate_sil | number | 0 | 0 to 7.19986e-05 / 21.59 / 0.402% / 0.201% | 0 |
| rate_non | number | 0 | 0 to 0.000174513 / 21.46 / 0.201% / 0.201% | 0 |

#### READ-TP.patients.counts_and_rates.txt

122 records × 13 fields. Key name has 122 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| name | text/category | 0 | 122 distinct | — |
| nmut | integer | 0 | 26 to 12386 / 10.24 / 0.820% / 0.820% | 0 |
| n_coding | integer | 0 | 26 to 12171 / 10.24 / 0.820% / 0.820% | 0 |
| n_flank | integer | 0 | 0 to 215 / 9.964 / 21.311% / 0.820% | 0 |
| n_coding_nonsilent | integer | 0 | 20 to 9761 / 10.25 / 0.820% / 0.820% | 0 |
| fracflank | number | 0 | 0 to 0.0512821 / 0.5546 / 21.311% / 0.820% | 0 |
| callscheme | text/category | 0 | 2 distinct (0, 1) | — |
| callscheme_name | text/category | 0 | 2 distinct (coding only, exome+100bp flanks) | — |
| N_tot | integer | 0 | 3.4834e+07 to 3.4834e+07 / — / 100.000% / 100.000% | 0 |
| nsil_tot | integer | 0 | 3 to 2294 / 10.15 / 0.820% / 0.820% | 0 |
| nnon_tot | integer | 0 | 19 to 9214 / 10.25 / 0.820% / 0.820% | 0 |
| rate_sil | number | 0 | 8.61227e-08 to 6.58551e-05 / 10.15 / 0.820% / 0.820% | 0 |
| rate_non | number | 0 | 5.45444e-07 to 0.000264511 / 10.25 / 0.820% / 0.820% | 0 |

#### SARC-TP.patients.counts_and_rates.txt

247 records × 13 fields. Key name has 247 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| name | text/category | 0 | 247 distinct | — |
| nmut | integer | 0 | 5 to 2819 / 10.67 / 0.405% / 0.405% | 0 |
| n_coding | integer | 0 | 3 to 2415 / 10.69 / 0.405% / 0.405% | 0 |
| n_flank | integer | 0 | 0 to 404 / 10.35 / 0.810% / 0.405% | 0 |
| n_coding_nonsilent | integer | 0 | 2 to 1667 / 10.67 / 0.405% / 0.405% | 0 |
| fracflank | number | 0 | 0 to 0.590909 / 1.381 / 0.810% / 0.405% | 0 |
| callscheme | text/category | 0 | 1 distinct (1) | — |
| callscheme_name | text/category | 0 | 1 distinct (exome+100bp flanks) | — |
| N_tot | integer | 0 | 3.4834e+07 to 3.4834e+07 / — / 100.000% / 100.000% | 0 |
| nsil_tot | integer | 0 | 0 to 686 / 10.58 / 1.215% / 0.405% | 0 |
| nnon_tot | integer | 0 | 2 to 1536 / 10.73 / 0.405% / 0.405% | 0 |
| rate_sil | number | 0 | 0 to 1.96934e-05 / 10.58 / 1.215% / 0.405% | 0 |
| rate_non | number | 0 | 5.74151e-08 to 4.40948e-05 / 10.73 / 0.405% / 0.405% | 0 |

#### SKCM-TM.patients.counts_and_rates.txt

290 records × 13 fields. Key name has 290 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| name | text/category | 0 | 290 distinct | — |
| nmut | integer | 0 | 4 to 25922 / 10.43 / 0.345% / 0.345% | 0 |
| n_coding | integer | 0 | 4 to 24699 / 10.41 / 0.345% / 0.345% | 0 |
| n_flank | integer | 0 | 0 to 1223 / 10.69 / 0.690% / 0.345% | 0 |
| n_coding_nonsilent | integer | 0 | 4 to 15718 / 10.17 / 0.345% / 0.345% | 0 |
| fracflank | number | 0 | 0 to 0.818182 / 8.336 / 0.690% / 0.345% | 0 |
| callscheme | text/category | 0 | 3 distinct (0, 1, 2) | — |
| callscheme_name | text/category | 0 | 3 distinct (all capture (no interval list), coding only, exome+100bp flanks) | — |
| N_tot | integer | 0 | 3.4834e+07 to 6.55054e+07 / 16.94 / 99.655% / 0.345% | 0 |
| nsil_tot | integer | 0 | 0 to 8537 / 10.8 / 0.345% / 0.345% | 0 |
| nnon_tot | integer | 0 | 3 to 14893 / 10.16 / 0.345% / 0.345% | 0 |
| rate_sil | number | 0 | 0 to 0.000245077 / 10.8 / 0.345% / 0.345% | 0 |
| rate_non | number | 0 | 8.61227e-08 to 0.000427542 / 10.16 / 0.345% / 0.345% | 0 |

#### STAD-TP.patients.counts_and_rates.txt

395 records × 13 fields. Key name has 395 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| name | text/category | 0 | 395 distinct | — |
| nmut | integer | 0 | 5 to 8694 / 4.933 / 0.253% / 0.253% | 0 |
| n_coding | integer | 0 | 5 to 8207 / 5.071 / 0.759% / 0.253% | 0 |
| n_flank | integer | 0 | 0 to 631 / 3.952 / 1.013% / 0.253% | 0 |
| n_coding_nonsilent | integer | 0 | 4 to 6353 / 5.047 / 1.013% / 0.253% | 0 |
| fracflank | number | 0 | 0 to 0.416667 / 2.459 / 1.013% / 0.253% | 0 |
| callscheme | text/category | 0 | 2 distinct (0, 1) | — |
| callscheme_name | text/category | 0 | 2 distinct (coding only, exome+100bp flanks) | — |
| N_tot | integer | 0 | 3.4834e+07 to 3.4834e+07 / — / 100.000% / 100.000% | 0 |
| nsil_tot | integer | 0 | 1 to 1865 / 5.213 / 1.013% / 0.253% | 0 |
| nnon_tot | integer | 0 | 2 to 6019 / 5.063 / 0.253% / 0.253% | 0 |
| rate_sil | number | 0 | 2.87076e-08 to 5.35396e-05 / 5.213 / 1.013% / 0.253% | 0 |
| rate_non | number | 0 | 5.74151e-08 to 0.000172791 / 5.063 / 0.253% / 0.253% | 0 |

#### TGCT-TP.patients.counts_and_rates.txt

149 records × 13 fields. Key name has 149 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| name | text/category | 0 | 149 distinct | — |
| nmut | integer | 0 | 42 to 572 / 6.123 / 0.671% / 0.671% | 0 |
| n_coding | integer | 0 | 20 to 541 / 9.283 / 0.671% / 0.671% | 0 |
| n_flank | integer | 0 | 4 to 338 / 7.21 / 0.671% / 0.671% | 0 |
| n_coding_nonsilent | integer | 0 | 13 to 428 / 9.323 / 0.671% / 0.671% | 0 |
| fracflank | number | 0 | 0.0520833 to 0.752187 / 3.911 / 0.671% / 0.671% | 0 |
| callscheme | text/category | 0 | 2 distinct (1, 2) | — |
| callscheme_name | text/category | 0 | 2 distinct (all capture (no interval list), exome+100bp flanks) | — |
| N_tot | integer | 0 | 3.4834e+07 to 6.55054e+07 / 5.855 / 97.315% / 2.685% | 0 |
| nsil_tot | integer | 0 | 3 to 107 / 6.593 / 0.671% / 0.671% | 0 |
| nnon_tot | integer | 0 | 12 to 400 / 9.383 / 0.671% / 0.671% | 0 |
| rate_sil | number | 0 | 8.61227e-08 to 3.07171e-06 / 6.343 / 0.671% / 0.671% | 0 |
| rate_non | number | 0 | 3.44491e-07 to 1.1483e-05 / 9.194 / 0.671% / 0.671% | 0 |

#### THCA-TP.patients.counts_and_rates.txt

496 records × 13 fields. Key name has 496 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| name | text/category | 0 | 496 distinct | — |
| nmut | integer | 0 | 5 to 102 / 2.149 / 0.202% / 0.202% | 0 |
| n_coding | integer | 0 | 3 to 97 / 2.228 / 0.202% / 0.202% | 0 |
| n_flank | integer | 0 | 0 to 13 / 0.9334 / 5.847% / 0.202% | 0 |
| n_coding_nonsilent | integer | 0 | 0 to 70 / 2.031 / 0.202% / 0.202% | 0 |
| fracflank | number | 0 | 0 to 0.684211 / 1.203 / 5.847% / 0.202% | 0 |
| callscheme | text/category | 0 | 1 distinct (1) | — |
| callscheme_name | text/category | 0 | 1 distinct (exome+100bp flanks) | — |
| N_tot | integer | 0 | 3.4834e+07 to 3.4834e+07 / — / 100.000% / 100.000% | 0 |
| nsil_tot | integer | 0 | 0 to 25 / 2.01 / 4.032% / 0.202% | 0 |
| nnon_tot | integer | 0 | 0 to 66 / 2.1 / 0.202% / 0.202% | 0 |
| rate_sil | number | 0 | 0 to 7.17689e-07 / 2.01 / 4.032% / 0.202% | 0 |
| rate_non | number | 0 | 0 to 1.8947e-06 / 2.1 / 0.202% / 0.202% | 0 |

#### THYM-TP.patients.counts_and_rates.txt

123 records × 13 fields. Key name has 123 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| name | text/category | 0 | 123 distinct | — |
| nmut | integer | 0 | 1 to 901 / 10.43 / 0.813% / 0.813% | 0 |
| n_coding | integer | 0 | 0 to 768 / 10.38 / 1.626% / 0.813% | 0 |
| n_flank | integer | 0 | 0 to 133 / 10.35 / 10.569% / 0.813% | 0 |
| n_coding_nonsilent | integer | 0 | 0 to 610 / 10.38 / 1.626% / 0.813% | 0 |
| fracflank | number | 0 | 0 to 1 / 1.781 / 10.569% / 1.626% | 0 |
| callscheme | text/category | 0 | 1 distinct (1) | — |
| callscheme_name | text/category | 0 | 1 distinct (exome+100bp flanks) | — |
| N_tot | integer | 0 | 3.4834e+07 to 3.4834e+07 / — / 100.000% / 100.000% | 0 |
| nsil_tot | integer | 0 | 0 to 143 / 10.05 / 18.699% / 0.813% | 0 |
| nnon_tot | integer | 0 | 0 to 560 / 10.38 / 4.065% / 0.813% | 0 |
| rate_sil | number | 0 | 0 to 4.10518e-06 / 10.05 / 18.699% / 0.813% | 0 |
| rate_non | number | 0 | 0 to 1.60762e-05 / 10.38 / 4.065% / 0.813% | 0 |

#### UCEC-TP.patients.counts_and_rates.txt

248 records × 13 fields. Key name has 248 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| name | text/category | 0 | 248 distinct | — |
| nmut | integer | 0 | 1 to 14639 / 4.25 / 0.403% / 0.403% | 0 |
| n_coding | integer | 0 | 1 to 13935 / 4.257 / 0.403% / 0.403% | 0 |
| n_flank | integer | 0 | 0 to 704 / 4.17 / 2.419% / 0.403% | 0 |
| n_coding_nonsilent | integer | 0 | 1 to 10368 / 4.217 / 0.403% / 0.403% | 0 |
| fracflank | number | 0 | 0 to 0.157895 / 0.7626 / 2.419% / 0.403% | 0 |
| callscheme | text/category | 0 | 2 distinct (0, 1) | — |
| callscheme_name | text/category | 0 | 2 distinct (coding only, exome+100bp flanks) | — |
| N_tot | integer | 0 | 3.4834e+07 to 3.4834e+07 / — / 100.000% / 100.000% | 0 |
| nsil_tot | integer | 0 | 0 to 3359 / 4.539 / 0.403% / 0.403% | 0 |
| nnon_tot | integer | 0 | 1 to 9618 / 4.21 / 0.403% / 0.403% | 0 |
| rate_sil | number | 0 | 0 to 9.64287e-05 / 4.539 / 0.403% / 0.403% | 0 |
| rate_non | number | 0 | 2.87076e-08 to 0.000276109 / 4.21 / 0.403% / 0.403% | 0 |

#### UCS-TP.patients.counts_and_rates.txt

57 records × 13 fields. Key name has 57 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| name | text/category | 0 | 57 distinct | — |
| nmut | integer | 0 | 45 to 4921 / 6.978 / 1.754% / 1.754% | 0 |
| n_coding | integer | 0 | 40 to 4696 / 6.991 / 1.754% / 1.754% | 0 |
| n_flank | integer | 0 | 3 to 225 / 5.969 / 5.263% / 1.754% | 0 |
| n_coding_nonsilent | integer | 0 | 30 to 3839 / 7.028 / 3.509% / 1.754% | 0 |
| fracflank | number | 0 | 0.0365854 to 0.487179 / 1.435 / 1.754% / 1.754% | 0 |
| callscheme | text/category | 0 | 2 distinct (1, 2) | — |
| callscheme_name | text/category | 0 | 2 distinct (all capture (no interval list), exome+100bp flanks) | — |
| N_tot | integer | 0 | 3.4834e+07 to 6.55054e+07 / 7.35 / 98.246% / 1.754% | 0 |
| nsil_tot | integer | 0 | 4 to 812 / 6.774 / 1.754% / 1.754% | 0 |
| nnon_tot | integer | 0 | 27 to 3627 / 7.04 / 1.754% / 1.754% | 0 |
| rate_sil | number | 0 | 1.1483e-07 to 2.33105e-05 / 6.772 / 1.754% / 1.754% | 0 |
| rate_non | number | 0 | 7.75104e-07 to 0.000104122 / 7.039 / 1.754% / 1.754% | 0 |

#### UVM-TP.patients.counts_and_rates.txt

80 records × 13 fields. Key name has 80 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| name | text/category | 0 | 80 distinct | — |
| nmut | integer | 0 | 10 to 580 / 8.677 / 2.500% / 1.250% | 0 |
| n_coding | integer | 0 | 9 to 563 / 8.667 / 1.250% / 1.250% | 0 |
| n_flank | integer | 0 | 0 to 17 / 6.013 / 31.250% / 1.250% | 0 |
| n_coding_nonsilent | integer | 0 | 7 to 396 / 8.623 / 1.250% / 1.250% | 0 |
| fracflank | number | 0 | 0 to 0.333333 / 1.769 / 31.250% / 1.250% | 0 |
| callscheme | text/category | 0 | 2 distinct (0, 1) | — |
| callscheme_name | text/category | 0 | 2 distinct (coding only, exome+100bp flanks) | — |
| N_tot | integer | 0 | 3.4834e+07 to 3.4834e+07 / — / 100.000% / 100.000% | 0 |
| nsil_tot | integer | 0 | 0 to 161 / 8.574 / 2.500% / 1.250% | 0 |
| nnon_tot | integer | 0 | 6 to 376 / 8.624 / 1.250% / 1.250% | 0 |
| rate_sil | number | 0 | 0 to 4.62192e-06 / 8.574 / 2.500% / 1.250% | 0 |
| rate_non | number | 0 | 1.72245e-07 to 1.0794e-05 / 8.624 / 1.250% / 1.250% | 0 |

#### gencode.v22.annotation.gene.probeMap

60,483 records × 6 fields. Key id has 60,483 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| id | text/category | 0 | 60,483 distinct | — |
| gene | text/category | 0 | 58,387 distinct | — |
| chrom | text/category | 0 | 25 distinct | — |
| chromStart | integer | 0 | 577 to 2.48937e+08 / 0.8714 / 0.002% / 0.002% | — |
| chromEnd | integer | 0 | 647 to 2.48937e+08 / 0.8713 / 0.002% / 0.002% | — |
| strand | text/category | 0 | 2 distinct (+, -) | — |

#### mutation-load_updated.txt

10,123 records × 5 fields. Key Tumor_Sample_ID has 10,123 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| Cohort | text/category | 0 | 33 distinct | — |
| Patient_ID | text/category | 0 | 10,058 distinct | — |
| Tumor_Sample_ID | text/category | 0 | 10,123 distinct | — |
| Silent per Mb | number | 0 | 0 to 259.003 / 15.6 / 4.682% / 0.010% | 0 |
| Non-silent per Mb | number | 0 | 0 to 733.234 / 13.96 / 3.181% / 0.010% | 0 |

#### ncomms9971-s2.xlsx / Supp Data 1

9,364 records × 8 fields. Key Sample ID has 9,364 distinct populated values, 0 extra repetitions and 0 records with a missing key. 18,890 missing cells (25.216%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| Sample ID | text/category | 0 | 9,364 distinct | — |
| Cancer type | text/category | 0 | 21 distinct | — |
| ESTIMATE | number | 1,627 | 0.2152 to 1 / -0.9992 / 0.013% / 0.013% | 0 |
| ABSOLUTE | number | 4,966 | 0.15 to 0.99 / -0.2701 / 0.023% / 0.273% | 0 |
| LUMP | number | 2,688 | 0.0651 to 1 / -0.4842 / 0.015% / 4.449% | 0 |
| IHC | number | 37 | 0 to 1 / -0.6776 / 0.064% / 3.174% | 0 |
| CPE | number | 220 | 0.0765 to 1 / -0.8715 / 0.022% / 0.492% | 0 |
| unnamed column 8 | number | 9,352 | 0.5275 to 0.8978 / 0.177 / 8.333% / 8.333% | — |

### Andor publisher source workbooks

#### Figure 2 source, sheet a,c (one record per participant)

1,165 records × 3 fields. Key TCGA ID has 1,165 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| TCGA ID | text/category | 0 | 1,165 distinct | — |
| CancerType | text/category | 0 | 12 distinct (BLCA, CESC, GBM, HNSC, KIRC, LGG, LUAD, LUSC, PRAD, SKCM, STAD, THCA) | — |
| CloneNumber | integer | 0 | 1 to 18 / 1.15 / 13.906% / 0.172% | — |

#### Figure 2 source, sheet e,g (one record per inferred clone)

5,423 records × 3 fields. Key TCGA ID has 1,165 distinct populated values, 4,258 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| TCGA ID | text/category | 0 | 1,165 distinct | — |
| CancerType | text/category | 0 | 12 distinct (BLCA, CESC, GBM, HNSC, KIRC, LGG, LUAD, LUSC, PRAD, SKCM, STAD, THCA) | — |
| CloneSize_EXPANDS | number | 0 | 0.09153 to 1 / -0.1796 / 0.018% / 21.483% | — |

#### Figure 2 source, sheet b,d (one record per participant)

1,107 records × 3 fields. Key TCGA ID has 1,107 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| TCGA ID | text/category | 0 | 1,107 distinct | — |
| CancerType | text/category | 0 | 12 distinct (BLCA, CESC, GBM, HNSC, KIRC, LGG, LUAD, LUSC, PRAD, SKCM, STAD, THCA) | — |
| CloneNumber | integer | 0 | 1 to 12 / 1.147 / 19.603% / 0.361% | — |

#### Figure 2 source, sheet f,h (one record per inferred clone)

3,643 records × 3 fields. Key TCGA ID has 1,107 distinct populated values, 2,536 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| TCGA ID | text/category | 0 | 1,107 distinct | — |
| CancerType | text/category | 0 | 12 distinct (BLCA, CESC, GBM, HNSC, KIRC, LGG, LUAD, LUSC, PRAD, SKCM, STAD, THCA) | — |
| CloneSize_PyClone | number | 0 | 0.23799 to 1 / -0.553 / 0.027% / 30.387% | — |

#### Figure 5 source / a-e

1,157 records × 8 fields. Key TCGA ID has 1,157 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| TCGA ID | text/category | 0 | 1,157 distinct | — |
| Chemotherapy | integer | 0 | 0 to 1 / 0.7899 / 68.366% / 31.634% | — |
| Radiotherapy | integer | 0 | 0 to 1 / 0.6248 / 64.909% / 35.091% | — |
| CloneNumber | integer | 0 | 1 to 18 / 1.152 / 14.002% / 0.173% | — |
| lowORhigh_cnvAbundance | number | 0 | -7.4428 to -0.6161 / -1.93 / 0.086% / 0.691% | — |
| cnvAbundance | number | 0 | 0 to 0.9081 / -0.3402 / 0.691% / 0.086% | — |
| OverallSurvival | integer | 0 | 0 to 1825 / 0.9321 / 1.124% / 8.557% | — |
| Censored | integer | 0 | 0 to 1 / -0.8778 / 29.905% / 70.095% | — |

#### Table 1 source / Sheet1

1,157 records × 9 fields. Key TCGA ID has 1,157 distinct populated values, 0 extra repetitions and 0 records with a missing key. 620 missing cells (5.954%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| TCGA ID | text/category | 0 | 1,157 distinct | — |
| CloneNumber(PurityNormalized) | integer | 0 | 1 to 19 / 1.092 / 3.976% / 0.173% | — |
| lowORhigh_cnvAbundance | number | 0 | -7.4428 to -0.6161 / -1.93 / 0.086% / 0.691% | — |
| AgeAtDiagnosis | number | 0 | 0.21111 to 1 / -0.482 / 0.086% / 0.259% | — |
| PathologicStage | integer | 314 | 1 to 4 / 0.3471 / 36.418% / 20.166% | — |
| MKI67_mRNAexpression | number | 305 | 0.95935 to 9.54296 / -0.7875 / 0.117% / 0.117% | — |
| PercentLymphocytes | integer | 1 | 0 to 75 / 4.085 / 66.090% / 0.087% | — |
| OverallSurvival | integer | 0 | 0 to 5546 / 2.427 / 1.124% / 0.086% | — |
| Censored | integer | 0 | 0 to 1 / -0.8778 / 29.905% / 70.095% | — |

### Rooney ERV workbook

The Rooney workbook includes two published summary tables (S5A and S5C). S5B contains specimen-level expression in reads per million (RPM).

#### Rooney et al. Table S5B / S5B_ERVExpressionRPM

7,348 records × 68 fields. Key RNA specimen barcode has 7,348 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| RNA specimen barcode | text/category | 0 | 7,348 distinct | — |
| ERV18-1 | number | 0 | 0 to 45.1483 / 10.52 / 9.649% / 0.014% | — |
| ERV3-1 | number | 0 | 0.150853 to 400.066 / 5.985 / 0.014% / 0.014% | — |
| ERV3-2 | number | 0 | 0 to 404.172 / 7.338 / 0.054% / 0.014% | — |
| ERV9-1 | number | 0 | 1.61805 to 840.329 / 11.9 / 0.014% / 0.014% | — |
| ERVE-1 | number | 0 | 0.0911469 to 526.206 / 4.399 / 0.014% / 0.014% | — |
| ERVE-2 | number | 0 | 0 to 161.568 / 2.41 / 0.014% / 0.014% | — |
| ERVE-3 | number | 0 | 0.0341801 to 109.557 / 2.233 / 0.014% / 0.014% | — |
| ERVE-4 | number | 0 | 0 to 281.916 / 26.24 / 0.599% / 0.014% | — |
| ERVFC1-1 | number | 0 | 0 to 98.5183 / 15.4 / 0.259% / 0.014% | — |
| ERVFH21-1 | number | 0 | 19.3871 to 2079.33 / 7.756 / 0.014% / 0.014% | — |
| ERVFRD-1 | number | 0 | 0 to 189.973 / 52 / 3.470% / 0.014% | — |
| ERVFRD-2 | number | 0 | 14.9283 to 1881.4 / 1.123 / 0.014% / 0.014% | — |
| ERVH-1 | number | 0 | 2.13913 to 1132.9 / 8.667 / 0.014% / 0.014% | — |
| ERVH-2 | number | 0 | 0.0637917 to 2714.06 / 13.15 / 0.014% / 0.014% | — |
| ERVH-3 | number | 0 | 0 to 154.518 / 41.51 / 1.320% / 0.014% | — |
| ERVH-4 | number | 0 | 0.104445 to 309.72 / 10.62 / 0.014% / 0.014% | — |
| ERVH48-1 | number | 0 | 0 to 413.235 / 22.86 / 0.286% / 0.014% | — |
| ERVH-5 | number | 0 | 0 to 46.7808 / 8.728 / 1.102% / 0.014% | — |
| ERVH-6 | number | 0 | 0 to 44.7968 / 10.46 / 0.068% / 0.014% | — |
| ERVH-7 | number | 0 | 0 to 166.986 / 30.72 / 0.014% / 0.014% | — |
| ERVI-1 | number | 0 | 0 to 1078.43 / 16.15 / 0.313% / 0.014% | — |
| ERVK-1 | number | 0 | 0.692009 to 45.0999 / 1.62 / 0.014% / 0.014% | — |
| ERVK-10 | number | 0 | 0 to 51.6189 / 6.346 / 0.041% / 0.014% | — |
| ERVK-11 | number | 0 | 0 to 28.9493 / 6.265 / 0.272% / 0.014% | — |
| ERVK-12 | number | 0 | 0 to 7.06329 / 12.78 / 17.624% / 0.014% | — |
| ERVK-13 | number | 0 | 0 to 1.32414 / 4.246 / 17.025% / 0.014% | — |
| ERVK-14 | number | 0 | 0 to 2.89411 / 20.15 / 27.327% / 0.014% | — |
| ERVK-15 | number | 0 | 0 to 10.2848 / 11.19 / 6.478% / 0.014% | — |
| ERVK-16 | number | 0 | 0 to 5.05771 / 3.569 / 2.191% / 0.014% | — |
| ERVK-17 | number | 0 | 0 to 16.8161 / 4.795 / 0.504% / 0.014% | — |
| ERVK-18 | number | 0 | 0 to 0.758163 / 7.961 / 43.168% / 0.014% | — |
| ERVK-19 | number | 0 | 0 to 1.31846 / 4.904 / 16.004% / 0.014% | — |
| ERVK-2 | number | 0 | 0 to 6.41541 / 7.216 / 3.947% / 0.014% | — |
| ERVK-20 | number | 0 | 0 to 0.835404 / 5.403 / 27.545% / 0.014% | — |
| ERVK-21 | number | 0 | 0 to 30.3227 / 3.069 / 0.014% / 0.014% | — |
| ERVK-22 | number | 0 | 0 to 62.9375 / 3.678 / 0.014% / 0.014% | — |
| ERVK-23 | number | 0 | 0 to 5.26248 / 4.589 / 2.028% / 0.014% | — |
| ERVK-24 | number | 0 | 0 to 74.1757 / 7.196 / 0.068% / 0.014% | — |
| ERVK-25 | number | 0 | 0 to 41.5202 / 18.61 / 0.082% / 0.014% | — |
| ERVK-3 | number | 0 | 0 to 2.97222 / 7.619 / 14.616% / 0.014% | — |
| ERVK3-1 | number | 0 | 1.32533 to 1621.98 / 50.24 / 0.014% / 0.014% | — |
| ERVK3-2 | number | 0 | 0 to 131.423 / 16.48 / 0.054% / 0.014% | — |
| ERVK3-3 | number | 0 | 0 to 2.61693 / 23.51 / 28.538% / 0.014% | — |
| ERVK3-4 | number | 0 | 0 to 0.882167 / 9.151 / 46.108% / 0.014% | — |
| ERVK3-5 | number | 0 | 0 to 0.712916 / 4.253 / 29.192% / 0.014% | — |
| ERVK3-6 | number | 0 | 0 to 1.59108 / 4.078 / 28.933% / 0.014% | — |
| ERVK3-7 | number | 0 | 0 to 0.249983 / 9.89 / 78.416% / 0.014% | — |
| ERVK3-8 | number | 0 | 0 to 0.136593 / 10.55 / 87.738% / 0.014% | — |
| ERVK-4 | number | 0 | 0 to 0.926332 / 3.102 / 18.685% / 0.014% | — |
| ERVK-5 | number | 0 | 0 to 281.561 / 12.67 / 0.014% / 0.014% | — |
| ERVK-6 | number | 0 | 5.22986 to 477.401 / 2.392 / 0.014% / 0.014% | — |
| ERVK-7 | number | 0 | 0 to 77.3396 / 5.472 / 0.014% / 0.014% | — |
| ERVK-8 | number | 0 | 0 to 4.12019 / 9.485 / 11.595% / 0.014% | — |
| ERVK-9 | number | 0 | 0 to 26.6306 / 7.019 / 0.082% / 0.014% | — |
| ERVMER61-1 | number | 0 | 0 to 13.6484 / 11.34 / 3.048% / 0.014% | — |
| ERVPABLB-1 | number | 0 | 0 to 0.560306 / 17.35 / 93.781% / 0.014% | — |
| ERVS71-1 | number | 0 | 0 to 472.702 / 12.52 / 0.435% / 0.014% | — |
| ERVS71-2 | number | 0 | 0 to 4.69807 / 16.52 / 12.765% / 0.014% | — |
| ERVV-1 | number | 0 | 27.9783 to 1742.37 / 2.395 / 0.014% / 0.014% | — |
| ERVV-2 | number | 0 | 2.27385 to 210.625 / 1.672 / 0.014% / 0.014% | — |
| ERVW-1 | number | 0 | 0 to 48.0262 / 10.05 / 0.014% / 0.014% | — |
| ERVW-2 | number | 0 | 0 to 11.9863 / 3.878 / 0.218% / 0.014% | — |
| ERVW-3 | number | 0 | 0 to 0.479118 / 5.365 / 43.549% / 0.014% | — |
| ERVW-4 | number | 0 | 0 to 10.8928 / 6.719 / 0.218% / 0.014% | — |
| ERVW-5 | number | 0 | 0 to 9.67479 / 6.46 / 0.463% / 0.014% | — |
| ERVW-6 | number | 0 | 0.296589 to 812.281 / 6.764 / 0.014% / 0.014% | — |
| Provenance | text/category | 0 | 2 distinct (GTEx, TCGA) | — |

The TCGA and GTEx specimen identifiers in S5B identify 5,227 participants overall. 725 have more than one specimen. No RPM values are negative.

## GEO series sample metadata


#### GSE15192_series_matrix.txt.gz sample metadata

8 records × 34 fields. Key !Sample_geo_accession has 8 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| !Sample_title | text/category | 0 | 8 distinct (CD44+/CD24- cells rep 1, CD44+/CD24- cells rep 2, CD44+/CD24- cells rep 3, CD44+/CD24- cells rep 4, CD44-/CD24+ cells rep 1, CD44-/CD24+ cells rep 2, CD44-/CD24+ cells rep 3, CD44-/CD24+ cells rep 4) | — |
| !Sample_geo_accession | text/category | 0 | 8 distinct (GSM379269, GSM379270, GSM379271, GSM379272, GSM379273, GSM379274, GSM379275, GSM379276) | — |
| !Sample_status | text/category | 0 | 1 distinct (Public on Mar 01 2010) | — |
| !Sample_submission_date | text/category | 0 | 1 distinct (Mar 11 2009) | — |
| !Sample_last_update_date | text/category | 0 | 1 distinct (Mar 11 2009) | — |
| !Sample_type | text/category | 0 | 1 distinct (RNA) | — |
| !Sample_channel_count | integer | 0 | 1 to 1 / — / 100.000% / 100.000% | — |
| !Sample_source_name_ch1 | text/category | 0 | 1 distinct (immortalized breast epithelial cell line) | — |
| !Sample_organism_ch1 | text/category | 0 | 1 distinct (Homo sapiens) | — |
| !Sample_characteristics_ch1 | text/category | 0 | 1 distinct (tissue: Breast epithelial immortalized cell line) | — |
| !Sample_characteristics_ch1 [2] | text/category | 0 | 2 distinct (cell surface markers: CD44 negative, CD24 positive, cell surface markers: CD44 positive, CD24 negative) | — |
| !Sample_treatment_protocol_ch1 | text/category | 0 | 1 distinct (Cells were stained with CD44-FITC and CD24-PE antibodies and CD44+/CD24- and CD44-/CD24+ cells were collected by flow cytometry sorting. Sorted cells were plated and grown for 4 days) | — |
| !Sample_growth_protocol_ch1 | text/category | 0 | 1 distinct (Cells were maintained in DMEM/F12 with 5% horse serum, 10 microgram/ml Insulin, 20 ng/ml epidermal growth factor, 100 ng/ml cholera toxin, 0.5 microgram/ml hydrocortisone.) | — |
| !Sample_molecule_ch1 | text/category | 0 | 1 distinct (total RNA) | — |
| !Sample_extract_protocol_ch1 | text/category | 0 | 1 distinct (Qiagen Rneasy) | — |
| !Sample_label_ch1 | text/category | 0 | 1 distinct (biotin) | — |
| !Sample_label_protocol_ch1 | text/category | 0 | 1 distinct (Biotinylated cRNA were prepared according to the Affymetrix standard single cycle 3' IVT protocol from 5 ug total RNA (Expression Analysis Technical Manual, 2001, Affymetrix).) | — |
| !Sample_taxid_ch1 | integer | 0 | 9606 to 9606 / — / 100.000% / 100.000% | — |
| !Sample_hyb_protocol | text/category | 0 | 1 distinct (Following fragmentation, 10 ug of cRNA were hybridized for 17 hr at 45C onto Human HGU133 plus 2.0 array. GeneChips were washed and stained in the Affymetrix Fluidics Station 400.) | — |
| !Sample_scan_protocol | text/category | 0 | 1 distinct (Scanned using Affymetrix GeneChip® Scanner 3000 7G) | — |
| !Sample_description | text/category | 0 | 8 distinct (CD44+/CD24- cells rep 1, CD44+/CD24- cells rep 2, CD44+/CD24- cells rep 3, CD44+/CD24- cells rep 4, CD44-/CD24+ cells rep 1, CD44-/CD24+ cells rep 2, CD44-/CD24+ cells rep 3, CD44-/CD24+ cells rep 4) | — |
| !Sample_data_processing | text/category | 0 | 1 distinct (The data were analyzed with Microarray Suite version 5.0 (MAS 5.0) using Affymetrix default analysis settings and global scaling as normalization method. The trimmed mean target intensity of each array was arbitrarily set to 1000.) | — |
| !Sample_platform_id | text/category | 0 | 1 distinct (GPL570) | — |
| !Sample_contact_name | text/category | 0 | 1 distinct (Harikrishna,,Nakshatri) | — |
| !Sample_contact_department | text/category | 0 | 1 distinct (General Surgery) | — |
| !Sample_contact_institute | text/category | 0 | 1 distinct (Indiana University School of Medicine) | — |
| !Sample_contact_address | text/category | 0 | 1 distinct (980 W. Walnut St. R3C218C) | — |
| !Sample_contact_city | text/category | 0 | 1 distinct (Indianapolis) | — |
| !Sample_contact_state | text/category | 0 | 1 distinct (IN) | — |
| !Sample_contact_zip/postal_code | integer | 0 | 46202 to 46202 / — / 100.000% / 100.000% | — |
| !Sample_contact_country | text/category | 0 | 1 distinct (USA) | — |
| !Sample_supplementary_file | text/category | 0 | 8 distinct (ftp://ftp.ncbi.nlm.nih.gov/geo/samples/GSM379nnn/GSM379269/suppl/GSM379269.CEL.gz, ftp://ftp.ncbi.nlm.nih.gov/geo/samples/GSM379nnn/GSM379270/suppl/GSM379270.CEL.gz, ftp://ftp.ncbi.nlm.nih.gov/geo/samples/GSM379nnn/GSM379271/suppl/GSM379271.CEL.gz, ftp://ftp.ncbi.nlm.nih.gov/geo/samples/GSM379nnn/GSM379272/suppl/GSM379272.CEL.gz, ftp://ftp.ncbi.nlm.nih.gov/geo/samples/GSM379nnn/GSM379273/suppl/GSM379273.CEL.gz, ftp://ftp.ncbi.nlm.nih.gov/geo/samples/GSM379nnn/GSM379274/suppl/GSM379274.CEL.gz, ftp://ftp.ncbi.nlm.nih.gov/geo/samples/GSM379nnn/GSM379275/suppl/GSM379275.CEL.gz, ftp://ftp.ncbi.nlm.nih.gov/geo/samples/GSM379nnn/GSM379276/suppl/GSM379276.CEL.gz) | — |
| !Sample_supplementary_file [2] | text/category | 0 | 8 distinct (ftp://ftp.ncbi.nlm.nih.gov/geo/samples/GSM379nnn/GSM379269/suppl/GSM379269.CHP.gz, ftp://ftp.ncbi.nlm.nih.gov/geo/samples/GSM379nnn/GSM379270/suppl/GSM379270.CHP.gz, ftp://ftp.ncbi.nlm.nih.gov/geo/samples/GSM379nnn/GSM379271/suppl/GSM379271.CHP.gz, ftp://ftp.ncbi.nlm.nih.gov/geo/samples/GSM379nnn/GSM379272/suppl/GSM379272.CHP.gz, ftp://ftp.ncbi.nlm.nih.gov/geo/samples/GSM379nnn/GSM379273/suppl/GSM379273.CHP.gz, ftp://ftp.ncbi.nlm.nih.gov/geo/samples/GSM379nnn/GSM379274/suppl/GSM379274.CHP.gz, ftp://ftp.ncbi.nlm.nih.gov/geo/samples/GSM379nnn/GSM379275/suppl/GSM379275.CHP.gz, ftp://ftp.ncbi.nlm.nih.gov/geo/samples/GSM379nnn/GSM379276/suppl/GSM379276.CHP.gz) | — |
| !Sample_data_row_count | integer | 0 | 54675 to 54675 / — / 100.000% / 100.000% | — |

#### GSE30652_series_matrix.txt.gz sample metadata

239 records × 39 fields. Key !Sample_geo_accession has 239 distinct populated values, 0 extra repetitions and 0 records with a missing key. 475 missing cells (5.096%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| !Sample_title | text/category | 0 | 239 distinct | — |
| !Sample_geo_accession | text/category | 0 | 239 distinct | — |
| !Sample_status | text/category | 0 | 1 distinct (Public on May 14 2012) | — |
| !Sample_submission_date | text/category | 0 | 1 distinct (Jul 13 2011) | — |
| !Sample_last_update_date | text/category | 0 | 1 distinct (Apr 03 2013) | — |
| !Sample_type | text/category | 0 | 1 distinct (RNA) | — |
| !Sample_channel_count | integer | 0 | 1 to 1 / — / 100.000% / 100.000% | — |
| !Sample_source_name_ch1 | text/category | 0 | 239 distinct | — |
| !Sample_organism_ch1 | text/category | 0 | 1 distinct (Homo sapiens) | — |
| !Sample_characteristics_ch1 | text/category | 0 | 239 distinct | — |
| !Sample_characteristics_ch1 [2] | text/category | 0 | 1 distinct (loring pipeline stem cell matrix version: stem cell matrix version 342) | — |
| !Sample_characteristics_ch1 [3] | text/category | 0 | 5 distinct (cell type: Somatic.Primary, cell type: Somatic.Tissue, cell type: embryonic stem cell, undifferentiated, cell type: induced pluripotent stem cell, undifferentiated, cell type: parthenogentic embryonic stem cell, undifferentiated) | — |
| !Sample_characteristics_ch1 [4] | text/category | 0 | 156 distinct | — |
| !Sample_characteristics_ch1 [5] | text/category | 0 | 72 distinct | — |
| !Sample_characteristics_ch1 [6] | text/category | 41 | 6 distinct (gender: Female, gender: Male, gestational age: 14wk, gestational age: 15wk, patient id: Patient1, patient id: Patient2) | — |
| !Sample_characteristics_ch1 [7] | text/category | 207 | 5 distinct (gender: Female, gender: Male, patient id: Patient26, patient id: Patient30, patient id: Patient32) | — |
| !Sample_characteristics_ch1 [8] | text/category | 227 | 2 distinct (gender: Female, gender: Male) | — |
| !Sample_molecule_ch1 | text/category | 0 | 1 distinct (total RNA) | — |
| !Sample_extract_protocol_ch1 | text/category | 0 | 1 distinct (Total RNA was purified using the MirVana RNA extraction kit (Ambion), quantified using the Ribogreen reagent (Lifetech, Inc.), and quality-controlled on a Bioanalyzer (Agilent). Two hundred nanograms of input total RNA was amplified and labeled using the TotalPrep kit (Ambion). The labeled product was then hybridized to Illumina HT12 arrays and scanned on a BeadArray Reader (Illumina, Inc.) according to the manufacturer’s instructions.) | — |
| !Sample_label_ch1 | text/category | 0 | 1 distinct (biotin) | — |
| !Sample_label_protocol_ch1 | text/category | 0 | 1 distinct (Biotinylated cRNA were prepared with the Ambion MessageAmp kit for Illumina arrays) | — |
| !Sample_taxid_ch1 | integer | 0 | 9606 to 9606 / — / 100.000% / 100.000% | — |
| !Sample_hyb_protocol | text/category | 0 | 1 distinct (Standard Illumina hybridization protocol) | — |
| !Sample_scan_protocol | text/category | 0 | 1 distinct (Standard Illumina scanning protocol) | — |
| !Sample_description | text/category | 0 | 239 distinct | — |
| !Sample_data_processing | text/category | 0 | 1 distinct (The data were normalized by RSN normalization using LUMI package in R. Some probes excluded because of probe failure/poor performance.) | — |
| !Sample_platform_id | text/category | 0 | 1 distinct (GPL6947) | — |
| !Sample_contact_name | text/category | 0 | 1 distinct (Kristopher,L.,Nazor) | — |
| !Sample_contact_email | text/category | 0 | 1 distinct (kristopher.nazor@gmail.com) | — |
| !Sample_contact_laboratory | text/category | 0 | 1 distinct (Loring) | — |
| !Sample_contact_department | text/category | 0 | 1 distinct (Regenerative Medicine) | — |
| !Sample_contact_institute | text/category | 0 | 1 distinct (The Scripps Research Institute) | — |
| !Sample_contact_address | text/category | 0 | 1 distinct (10550 North Torrey Pines Road) | — |
| !Sample_contact_city | text/category | 0 | 1 distinct (La Jolla) | — |
| !Sample_contact_state | text/category | 0 | 1 distinct (CA) | — |
| !Sample_contact_zip/postal_code | integer | 0 | 92037 to 92037 / — / 100.000% / 100.000% | — |
| !Sample_contact_country | text/category | 0 | 1 distinct (USA) | — |
| !Sample_supplementary_file | text/category | 0 | 1 distinct (NONE) | — |
| !Sample_data_row_count | integer | 0 | 27818 to 27818 / — / 100.000% / 100.000% | — |

#### GSE31257-GPL14120_series_matrix.txt.gz sample metadata

4 records × 49 fields. Key !Sample_geo_accession has 4 distinct populated values, 0 extra repetitions and 0 records with a missing key. 2 missing cells (1.020%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| !Sample_title | text/category | 0 | 4 distinct (Blood male versus female, Mucosa complete, Spheres 2 weeks, Spheres 6 weeks) | — |
| !Sample_geo_accession | text/category | 0 | 4 distinct (GSM774706, GSM774707, GSM774708, GSM774709) | — |
| !Sample_status | text/category | 0 | 1 distinct (Public on Nov 22 2011) | — |
| !Sample_submission_date | text/category | 0 | 1 distinct (Aug 08 2011) | — |
| !Sample_last_update_date | text/category | 0 | 1 distinct (Nov 23 2011) | — |
| !Sample_type | text/category | 0 | 1 distinct (genomic) | — |
| !Sample_channel_count | integer | 0 | 2 to 2 / — / 100.000% / 100.000% | — |
| !Sample_source_name_ch1 | text/category | 0 | 3 distinct (Human colon mucosa genomic DNA, Human colonic organoid genomic DNA, Human white blood cell DNA) | — |
| !Sample_organism_ch1 | text/category | 0 | 1 distinct (Homo sapiens) | — |
| !Sample_characteristics_ch1 | text/category | 0 | 2 distinct (gender: female, gender: male) | — |
| !Sample_characteristics_ch1 [2] | text/category | 0 | 3 distinct (tissue: In vitro human colon organoids, tissue: human colonic mucosa, tissue: white blood cells) | — |
| !Sample_treatment_protocol_ch1 | text/category | 0 | 3 distinct (In vitro tissue culture, Isolation of epithelial tissue and tissue disaggregation, white blood cell isolation) | — |
| !Sample_growth_protocol_ch1 | text/category | 2 | 2 distinct (Organoids embedded in matrigel were cultured for 14 days in the presence of Wnt3a, EGF1, Noggin, R-Spondin1, Gastrin, Nicotinamide, N-Acetylcystein, SB202190, and  LY2157299, Organoids embedded in matrigel were cultured for 6 weeks in the presence of Wnt3a, EGF1, Noggin, R-Spondin1, Gastrin, Nicotinamide, N-Acetylcystein, SB202190, and  LY2157299) | — |
| !Sample_molecule_ch1 | text/category | 0 | 1 distinct (genomic DNA) | — |
| !Sample_extract_protocol_ch1 | text/category | 0 | 1 distinct (Genomic DNA of human white blood cell fraction and human colonic tissue was isolated using the GenEluteTM Mammalian Genomic DNA MiniPrep Kit (Sigma-Aldrich)) | — |
| !Sample_label_ch1 | text/category | 0 | 1 distinct (Cy3) | — |
| !Sample_label_protocol_ch1 | text/category | 0 | 1 distinct (500 ng genomic DNA was labeled with either Cy3 (Test sample) or Cy5 (Reference sample) according to NimbleGen Array User Guide for CGH and CNV Arrays (Roche NimbleGen, http://www.nimblegen.com/products/lit/lit.html)) | — |
| !Sample_taxid_ch1 | integer | 0 | 9606 to 9606 / — / 100.000% / 100.000% | — |
| !Sample_source_name_ch2 | text/category | 0 | 1 distinct (Human white blood cell DNA) | — |
| !Sample_organism_ch2 | text/category | 0 | 1 distinct (Homo sapiens) | — |
| !Sample_characteristics_ch2 | text/category | 0 | 1 distinct (gender: female) | — |
| !Sample_characteristics_ch2 [2] | text/category | 0 | 1 distinct (tissue: white blood cells) | — |
| !Sample_treatment_protocol_ch2 | text/category | 0 | 1 distinct (white blood cell isolation) | — |
| !Sample_molecule_ch2 | text/category | 0 | 1 distinct (genomic DNA) | — |
| !Sample_extract_protocol_ch2 | text/category | 0 | 1 distinct (Genomic DNA of human white blood cell fraction and human colonic tissue was isolated using the GenEluteTM Mammalian Genomic DNA MiniPrep Kit (Sigma-Aldrich)) | — |
| !Sample_label_ch2 | text/category | 0 | 1 distinct (Cy5) | — |
| !Sample_label_protocol_ch2 | text/category | 0 | 1 distinct (500 ng genomic DNA was labeled with either Cy3 (Test sample) or Cy5 (Reference sample) according to NimbleGen Array User Guide for CGH and CNV Arrays (Roche NimbleGen, http://www.nimblegen.com/products/lit/lit.html)) | — |
| !Sample_taxid_ch2 | integer | 0 | 9606 to 9606 / — / 100.000% / 100.000% | — |
| !Sample_hyb_protocol | text/category | 0 | 1 distinct (6 µg labeled DNA of test sample and reference sample were hybridized per microarray for 16 hours of hybridization at 42ºC; hybridization and washing was performed according to NimbleGen Array User Guide for CGH and CNV Arrays (Roche NimbleGen, http://www.nimblegen.com/products/lit/lit.html)) | — |
| !Sample_scan_protocol | text/category | 0 | 1 distinct (Microarrays were scanned in a GenePix 4000B scanner (Molecular Devices)) | — |
| !Sample_description | text/category | 0 | 3 distinct (Comparison of human colonic mucosa-derived genomic DNA and white blood cell DNA from the same individual, Comparison of human colonic organoid-derived genomic DNA and white blood cell DNA from the same individual, Reference experiment comparing male and female human white blood cell genomic DNA) | — |
| !Sample_data_processing | text/category | 0 | 1 distinct (Arrays were processed using Nimblegen's standard protocol for Nimblescan software for CGH-DNACopy Analysis.) | — |
| !Sample_platform_id | text/category | 0 | 1 distinct (GPL14120) | — |
| !Sample_contact_name | text/category | 0 | 1 distinct (Eduard,,Batlle) | — |
| !Sample_contact_email | text/category | 0 | 1 distinct (eduard.batlle@irbbarcelona.org) | — |
| !Sample_contact_phone | text/category | 0 | 1 distinct (0034 934039008) | — |
| !Sample_contact_fax | text/category | 0 | 1 distinct (0034 934039008) | — |
| !Sample_contact_laboratory | text/category | 0 | 1 distinct (Colorectal Cancer Laboratory) | — |
| !Sample_contact_department | text/category | 0 | 1 distinct (Oncology) | — |
| !Sample_contact_institute | text/category | 0 | 1 distinct (Institute for Research in Biomedicine Barcelona) | — |
| !Sample_contact_address | text/category | 0 | 1 distinct (Baldiri i Reixac 10) | — |
| !Sample_contact_city | text/category | 0 | 1 distinct (Barcelona) | — |
| !Sample_contact_state | text/category | 0 | 1 distinct (Barcelona) | — |
| !Sample_contact_zip/postal_code | integer | 0 | 8028 to 8028 / — / 100.000% / 100.000% | — |
| !Sample_contact_country | text/category | 0 | 1 distinct (Spain) | — |
| !Sample_contact_web_link | text/category | 0 | 1 distinct (www.irbbarcelona.org) | — |
| !Sample_supplementary_file | text/category | 0 | 4 distinct (ftp://ftp.ncbi.nlm.nih.gov/geo/samples/GSM774nnn/GSM774706/suppl/GSM774706_417088_spheresvsblood_532.pair.gz, ftp://ftp.ncbi.nlm.nih.gov/geo/samples/GSM774nnn/GSM774707/suppl/GSM774707_417111_mucosavsblood_532.pair.gz, ftp://ftp.ncbi.nlm.nih.gov/geo/samples/GSM774nnn/GSM774708/suppl/GSM774708_417094_BloodMvsBloodF_532gridded.pair.gz, ftp://ftp.ncbi.nlm.nih.gov/geo/samples/GSM774nnn/GSM774709/suppl/GSM774709_417108_Spheres2vsBloodF_532gridded.pair.gz) | — |
| !Sample_supplementary_file [2] | text/category | 0 | 4 distinct (ftp://ftp.ncbi.nlm.nih.gov/geo/samples/GSM774nnn/GSM774706/suppl/GSM774706_417088_spheresvsblood_635.pair.gz, ftp://ftp.ncbi.nlm.nih.gov/geo/samples/GSM774nnn/GSM774707/suppl/GSM774707_417111_mucosavsblood_635.pair.gz, ftp://ftp.ncbi.nlm.nih.gov/geo/samples/GSM774nnn/GSM774708/suppl/GSM774708_417094_BloodMvsBloodF_635gridded.pair.gz, ftp://ftp.ncbi.nlm.nih.gov/geo/samples/GSM774nnn/GSM774709/suppl/GSM774709_417108_Spheres2vsBloodF_635gridded.pair.gz) | — |
| !Sample_data_row_count | integer | 0 | 389155 to 389155 / — / 100.000% / 100.000% | — |

#### GSE31257-GPL570_series_matrix.txt.gz sample metadata

11 records × 40 fields. Key !Sample_geo_accession has 11 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| !Sample_title | text/category | 0 | 11 distinct (Human colonic mucosa-EPHB2 high replicate 1, Human colonic mucosa-EPHB2 high replicate 2, Human colonic mucosa-EPHB2 high replicate 3, Human colonic mucosa-EPHB2 low replicate 1, Human colonic mucosa-EPHB2 low replicate 2, Human colonic mucosa-EPHB2 low replicate 3, Human colonic mucosa-EPHB2 medium replicate 1, Human colonic mucosa-EPHB2 medium replicate 2, Human colonic mucosa-EPHB2 medium replicate 3, Human colonic mucosa-EPHB2 neg replicate 1, Human colonic mucosa-EPHB2 neg replicate 2) | — |
| !Sample_geo_accession | text/category | 0 | 11 distinct (GSM774695, GSM774696, GSM774697, GSM774698, GSM774699, GSM774700, GSM774701, GSM774702, GSM774703, GSM774704, GSM774705) | — |
| !Sample_status | text/category | 0 | 1 distinct (Public on Nov 22 2011) | — |
| !Sample_submission_date | text/category | 0 | 1 distinct (Aug 08 2011) | — |
| !Sample_last_update_date | text/category | 0 | 1 distinct (Nov 23 2011) | — |
| !Sample_type | text/category | 0 | 1 distinct (RNA) | — |
| !Sample_channel_count | integer | 0 | 1 to 1 / — / 100.000% / 100.000% | — |
| !Sample_source_name_ch1 | text/category | 0 | 4 distinct (EPHB2 high, EPHB2 low, EPHB2 medium, EPHB2 neg) | — |
| !Sample_organism_ch1 | text/category | 0 | 1 distinct (Homo sapiens) | — |
| !Sample_characteristics_ch1 | text/category | 0 | 1 distinct (tissue: Normal human mucosa) | — |
| !Sample_characteristics_ch1 [2] | text/category | 0 | 3 distinct (patient id: 1, patient id: 2, patient id: 3) | — |
| !Sample_characteristics_ch1 [3] | text/category | 0 | 4 distinct (ephb2 surface abundance: EPHB2 high, ephb2 surface abundance: EPHB2 low, ephb2 surface abundance: EPHB2 medium, ephb2 surface abundance: EPHB2 neg) | — |
| !Sample_treatment_protocol_ch1 | text/category | 0 | 1 distinct (Intestinal single cell suspensions were sorted in a FACS Aria 2.0 (BD) according to high, medium, low, or negative EPHB2 levels (anti-EphB2 Mab 2H9 -Genentech, coupled to APC fluorophor, 2 ug/ml)) | — |
| !Sample_growth_protocol_ch1 | text/category | 0 | 1 distinct (Intestinal epithelial single cell suspensions were obtained from human colonic mucosa after shaking in PBS containing 8mM EDTA followed by enzyme treatment with 0.2mg/mL Dispase, 0.8U/µL DNAse I.) | — |
| !Sample_molecule_ch1 | text/category | 0 | 1 distinct (total RNA) | — |
| !Sample_extract_protocol_ch1 | text/category | 0 | 1 distinct (RNA from sorted cells was extracted using Trizol Reagent and purified using the Qiagen RNeasy MiniKit using the manufacturer's protocols) | — |
| !Sample_label_ch1 | text/category | 0 | 1 distinct (biotin) | — |
| !Sample_label_protocol_ch1 | text/category | 0 | 1 distinct (25 ng total RNA per sample was processed using isothermal amplification SPIA Biotin System (NuGEN Technologies, Inc.)) | — |
| !Sample_taxid_ch1 | integer | 0 | 9606 to 9606 / — / 100.000% / 100.000% | — |
| !Sample_hyb_protocol | text/category | 0 | 1 distinct (3.75 µg of cDNA was hybridized per Affymetrix GeneChip Human Genome U133 Plus 2.0 Array for 16 hours of hybridization at 45C, washing and staining of microarrays was performed using a Fluidics Station 450 (Affymetrix, Santa Clara, CA) according to the manufacturer’s instructions (http://www.affymetrix.com).) | — |
| !Sample_scan_protocol | text/category | 0 | 1 distinct (GeneChips were scanned using the Affymetrix GeneChip@ Scanner 3000.) | — |
| !Sample_description | text/category | 0 | 11 distinct (AMSep09--763-2009--89, AMSep09--764-2009--90, AMSep09--765-2009--91, AMSep09--766-2009--92, AMSep09--793-2009--93, AMSep09--794-2009--94, AMSep09--795-2009--95, AMSep09--796-2009--96, AMSep09--801-2009--105, AMSep09--802-2009--106, AMSep09--803-2009--107) | — |
| !Sample_description [2] | text/category | 0 | 4 distinct (Gene expression data from EPHB2-high sorted human mucosa cells, Gene expression data from EPHB2-low sorted human mucosa cells, Gene expression data from EPHB2-medium sorted human mucosa cells, Gene expression data from EPHB2-negative sorted human mucosa cells) | — |
| !Sample_data_processing | text/category | 0 | 1 distinct (RMA background correction, quantile normalization and RMA summarization.) | — |
| !Sample_platform_id | text/category | 0 | 1 distinct (GPL570) | — |
| !Sample_contact_name | text/category | 0 | 1 distinct (Eduard,,Batlle) | — |
| !Sample_contact_email | text/category | 0 | 1 distinct (eduard.batlle@irbbarcelona.org) | — |
| !Sample_contact_phone | text/category | 0 | 1 distinct (0034 934039008) | — |
| !Sample_contact_fax | text/category | 0 | 1 distinct (0034 934039008) | — |
| !Sample_contact_laboratory | text/category | 0 | 1 distinct (Colorectal Cancer Laboratory) | — |
| !Sample_contact_department | text/category | 0 | 1 distinct (Oncology) | — |
| !Sample_contact_institute | text/category | 0 | 1 distinct (Institute for Research in Biomedicine Barcelona) | — |
| !Sample_contact_address | text/category | 0 | 1 distinct (Baldiri i Reixac 10) | — |
| !Sample_contact_city | text/category | 0 | 1 distinct (Barcelona) | — |
| !Sample_contact_state | text/category | 0 | 1 distinct (Barcelona) | — |
| !Sample_contact_zip/postal_code | integer | 0 | 8028 to 8028 / — / 100.000% / 100.000% | — |
| !Sample_contact_country | text/category | 0 | 1 distinct (Spain) | — |
| !Sample_contact_web_link | text/category | 0 | 1 distinct (www.irbbarcelona.org) | — |
| !Sample_supplementary_file | text/category | 0 | 11 distinct (ftp://ftp.ncbi.nlm.nih.gov/geo/samples/GSM774nnn/GSM774695/suppl/GSM774695_AMSep09--763-2009--89.CEL.gz, ftp://ftp.ncbi.nlm.nih.gov/geo/samples/GSM774nnn/GSM774696/suppl/GSM774696_AMSep09--764-2009--90.CEL.gz, ftp://ftp.ncbi.nlm.nih.gov/geo/samples/GSM774nnn/GSM774697/suppl/GSM774697_AMSep09--765-2009--91.CEL.gz, ftp://ftp.ncbi.nlm.nih.gov/geo/samples/GSM774nnn/GSM774698/suppl/GSM774698_AMSep09--766-2009--92.CEL.gz, ftp://ftp.ncbi.nlm.nih.gov/geo/samples/GSM774nnn/GSM774699/suppl/GSM774699_AMSep09--793-2009--93.CEL.gz, ftp://ftp.ncbi.nlm.nih.gov/geo/samples/GSM774nnn/GSM774700/suppl/GSM774700_AMSep09--794-2009--94.CEL.gz, ftp://ftp.ncbi.nlm.nih.gov/geo/samples/GSM774nnn/GSM774701/suppl/GSM774701_AMSep09--795-2009--95.CEL.gz, ftp://ftp.ncbi.nlm.nih.gov/geo/samples/GSM774nnn/GSM774702/suppl/GSM774702_AMSep09--796-2009--96.CEL.gz, ftp://ftp.ncbi.nlm.nih.gov/geo/samples/GSM774nnn/GSM774703/suppl/GSM774703_AMSep09--801-2009--105.CEL.gz, ftp://ftp.ncbi.nlm.nih.gov/geo/samples/GSM774nnn/GSM774704/suppl/GSM774704_AMSep09--802-2009--106.CEL.gz, ftp://ftp.ncbi.nlm.nih.gov/geo/samples/GSM774nnn/GSM774705/suppl/GSM774705_AMSep09--803-2009--107.CEL.gz) | — |
| !Sample_data_row_count | integer | 0 | 54675 to 54675 / — / 100.000% / 100.000% | — |

#### GSE39582_series_matrix.txt.gz sample metadata

585 records × 79 fields. Key !Sample_geo_accession has 585 distinct populated values, 0 extra repetitions and 0 records with a missing key. 3,683 missing cells (7.969%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| !Sample_title | text/category | 0 | 585 distinct | — |
| !Sample_geo_accession | text/category | 0 | 585 distinct | — |
| !Sample_status | text/category | 0 | 2 distinct (Public on May 12 2015, Public on May 22 2013) | — |
| !Sample_submission_date | text/category | 0 | 2 distinct (Jul 23 2012, May 12 2015) | — |
| !Sample_last_update_date | text/category | 0 | 1 distinct (Jun 18 2021) | — |
| !Sample_type | text/category | 0 | 1 distinct (RNA) | — |
| !Sample_channel_count | integer | 0 | 1 to 1 / — / 100.000% / 100.000% | — |
| !Sample_source_name_ch1 | text/category | 0 | 3 distinct (Frozen tissue of non tumoral colorectal mucosa, Frozen tissue of primary colorectal Adenocarcinoma (discovery), Frozen tissue of primary colorectal Adenocarcinoma (validation)) | — |
| !Sample_organism_ch1 | text/category | 0 | 1 distinct (Homo sapiens) | — |
| !Sample_characteristics_ch1 | text/category | 0 | 1 distinct (organism: Homo sapiens) | — |
| !Sample_characteristics_ch1 [2] | text/category | 0 | 3 distinct (dataset: Non Tumoral, dataset: discovery, dataset: validation) | — |
| !Sample_characteristics_ch1 [3] | text/category | 0 | 2 distinct (Sex: Female, Sex: Male) | — |
| !Sample_characteristics_ch1 [4] | text/category | 0 | 115 distinct | — |
| !Sample_characteristics_ch1 [5] | text/category | 0 | 6 distinct (tnm.stage: 0, tnm.stage: 1, tnm.stage: 2, tnm.stage: 3, tnm.stage: 4, tnm.stage: N/A) | — |
| !Sample_characteristics_ch1 [6] | text/category | 0 | 7 distinct (tnm.t: N/A, tnm.t: T0, tnm.t: T1, tnm.t: T2, tnm.t: T3, tnm.t: T4, tnm.t: Tis) | — |
| !Sample_characteristics_ch1 [7] | text/category | 0 | 6 distinct (tnm.n: N+, tnm.n: N/A, tnm.n: N0, tnm.n: N1, tnm.n: N2, tnm.n: N3) | — |
| !Sample_characteristics_ch1 [8] | text/category | 0 | 4 distinct (tnm.m: M0, tnm.m: M1, tnm.m: MX, tnm.m: N/A) | — |
| !Sample_characteristics_ch1 [9] | text/category | 0 | 3 distinct (tumor.location: N/A, tumor.location: distal, tumor.location: proximal) | — |
| !Sample_characteristics_ch1 [10] | text/category | 0 | 3 distinct (chemotherapy.adjuvant: N, chemotherapy.adjuvant: N/A, chemotherapy.adjuvant: Y) | — |
| !Sample_characteristics_ch1 [11] | text/category | 0 | 6 distinct (chemotherapy.adjuvant.type: 5FU, chemotherapy.adjuvant.type: FOLFIRI, chemotherapy.adjuvant.type: FOLFOX, chemotherapy.adjuvant.type: FUFOL, chemotherapy.adjuvant.type: N/A, chemotherapy.adjuvant.type: other) | — |
| !Sample_characteristics_ch1 [12] | text/category | 0 | 3 distinct (rfs.event: 0, rfs.event: 1, rfs.event: N/A) | — |
| !Sample_characteristics_ch1 [13] | text/category | 0 | 140 distinct | — |
| !Sample_characteristics_ch1 [14] | text/category | 0 | 3 distinct (os.event: 0, os.event: 1, os.event: N/A) | — |
| !Sample_characteristics_ch1 [15] | text/category | 0 | 147 distinct | — |
| !Sample_characteristics_ch1 [16] | text/category | 0 | 3 distinct (mmr.status: N/A, mmr.status: dMMR, mmr.status: pMMR) | — |
| !Sample_characteristics_ch1 [17] | text/category | 0 | 3 distinct (cimp.status: +, cimp.status: -, cimp.status: N/A) | — |
| !Sample_characteristics_ch1 [18] | text/category | 0 | 3 distinct (cin.status: +, cin.status: -, cin.status: N/A) | — |
| !Sample_characteristics_ch1 [19] | text/category | 0 | 3 distinct (tp53.mutation: M, tp53.mutation: N/A, tp53.mutation: WT) | — |
| !Sample_characteristics_ch1 [20] | text/category | 0 | 49 distinct | — |
| !Sample_characteristics_ch1 [21] | text/category | 0 | 49 distinct | — |
| !Sample_characteristics_ch1 [22] | text/category | 0 | 48 distinct | — |
| !Sample_characteristics_ch1 [23] | text/category | 0 | 3 distinct (kras.mutation: M, kras.mutation: N/A, kras.mutation: WT) | — |
| !Sample_characteristics_ch1 [24] | text/category | 0 | 27 distinct | — |
| !Sample_characteristics_ch1 [25] | text/category | 0 | 27 distinct | — |
| !Sample_characteristics_ch1 [26] | text/category | 0 | 15 distinct | — |
| !Sample_characteristics_ch1 [27] | text/category | 0 | 3 distinct (braf.mutation: M, braf.mutation: N/A, braf.mutation: WT) | — |
| !Sample_characteristics_ch1 [28] | text/category | 0 | 2 distinct (braf.mutation.dna: N/A, braf.mutation.dna: c.1799T>A) | — |
| !Sample_characteristics_ch1 [29] | text/category | 0 | 2 distinct (braf.mutation.exon.number: N/A, braf.mutation.exon.number: c.1799T>A) | — |
| !Sample_characteristics_ch1 [30] | text/category | 0 | 2 distinct (braf.mutation.protein: N/A, braf.mutation.protein: p.V600E) | — |
| !Sample_characteristics_ch1 [31] | text/category | 0 | 7 distinct (cit.molecularsubtype: C1, cit.molecularsubtype: C2, cit.molecularsubtype: C3, cit.molecularsubtype: C4, cit.molecularsubtype: C5, cit.molecularsubtype: C6, cit.molecularsubtype: N/A) | — |
| !Sample_characteristics_ch1 [32] | text/category | 0 | 18 distinct | — |
| !Sample_characteristics_ch1 [33] | text/category | 2 | 7 distinct (rna.extraction.method: E3, rna.extraction.method: Manual-Cesium Chloride, rna.extraction.method: Manual-Rneasy Micro (Qiagen), rna.extraction.method: Manual-Rneasy Mini (Qiagen), rna.extraction.method: Manual-Trizol, rna.extraction.method: RNA NOW, rna.extraction.method: TriReagent & Manual-Rneasy Mini (Qiagen)) | — |
| !Sample_treatment_protocol_ch1 | text/category | 0 | 1 distinct (Total RNA was performed according to the manufacturer's instructions.) | — |
| !Sample_growth_protocol_ch1 | text/category | 0 | 1 distinct (Samples stored at -80 C) | — |
| !Sample_molecule_ch1 | text/category | 0 | 1 distinct (total RNA) | — |
| !Sample_extract_protocol_ch1 | text/category | 0 | 2 distinct (E1: total RNA was extracted using Trizol (Invitrogen, Carlsbad, CA), E2: total RNA was extracted using Manual-Cesium Chloride, E3: total RNA was extracted using  Manual-Rneasy Micro (Qiagen), E4: total RNA was extracted using Manual-Rneasy Mini (Qiagen), E5: total RNA was extracted using RNA NOW, E6: total RNA was extracted using  TriReagent & Manual-Rneasy Mini (Qiagen), E3: total RNA was extracted using  Manual-Rneasy Micro (Qiagen)) | — |
| !Sample_label_ch1 | text/category | 0 | 1 distinct (biotin) | — |
| !Sample_label_protocol_ch1 | text/category | 0 | 1 distinct (Biotinylated cRNA targets were prepared from 3.0 mg of total RNA, according to the GeneChip Expression Analysis Technical Manual : One-Cycle Target Labeling Assay (P/N 701021 Rev.5, Affymetrix, Santa Clara, USA).) | — |
| !Sample_taxid_ch1 | integer | 0 | 9606 to 9606 / — / 100.000% / 100.000% | — |
| !Sample_hyb_protocol | text/category | 0 | 1 distinct (Following fragmentation, 10 μg of cRNAs were hybridized for 16 hours at 45°C, 60 rpm on Human GeneChip HG-U133 Plus 2.0 arrays (Affymetrix).  The chips were washed and stained in the GeneChip Fluidics Station 450 (Affymetrix) using the EukGE-WS2v5_450.) | — |
| !Sample_scan_protocol | text/category | 0 | 1 distinct (Scanner GeneChip 3000 7G ; Wavelenght : 570 nm, size pixel: 1.56 µm ; each chip is scanned once; Http://www.affymetrix.com/support/technical/manual/expression_manual.affx) | — |
| !Sample_description | empty | 585 | — | — |
| !Sample_description [2] | text/category | 19 | 1 distinct (################) | — |
| !Sample_description [3] | text/category | 19 | 1 distinct (Mutation Details) | — |
| !Sample_description [4] | text/category | 19 | 1 distinct (################) | — |
| !Sample_description [5] | empty | 585 | — | — |
| !Sample_description [6] | text/category | 19 | 1 distinct (ND: not determined) | — |
| !Sample_description [7] | text/category | 19 | 1 distinct (NA: Not applicable) | — |
| !Sample_description [8] | empty | 585 | — | — |
| !Sample_description [9] | text/category | 19 | 1 distinct (When gene.mutation=M (mutated), than we have details in exon, protein and DNA.) | — |
| !Sample_description [10] | empty | 585 | — | — |
| !Sample_description [11] | text/category | 19 | 1 distinct (gene.mutation=WT (wild type), the exon, protein and DNA columns are NA (not applicable).) | — |
| !Sample_description [12] | empty | 585 | — | — |
| !Sample_description [13] | text/category | 19 | 1 distinct (BRAF.mutation.DNA means the CDS Mutation (http://cancer.sanger.ac.uk/cosmic/mutation/overview?id=521)) | — |
| !Sample_description [14] | text/category | 19 | 1 distinct (And BRAF.mutation.Protein means the AA Mutation (http://cancer.sanger.ac.uk/cosmic/mutation/overview?id=521)) | — |
| !Sample_description [15] | empty | 585 | — | — |
| !Sample_data_processing | text/category | 0 | 1 distinct (RMA normalisation (Bioconductor R affy package) + ComBat (R sva package )) | — |
| !Sample_platform_id | text/category | 0 | 1 distinct (GPL570) | — |
| !Sample_contact_name | text/category | 0 | 1 distinct (Nabila,,Elarouci) | — |
| !Sample_contact_email | text/category | 0 | 1 distinct (Nabila.Elarouci@ligue-cancer.net) | — |
| !Sample_contact_laboratory | text/category | 0 | 1 distinct (Carte d'identité des tumeurs) | — |
| !Sample_contact_department | text/category | 0 | 1 distinct (Recherche) | — |
| !Sample_contact_institute | text/category | 0 | 1 distinct (Ligue Nationale contre le Cancer) | — |
| !Sample_contact_address | text/category | 0 | 1 distinct (14 rue Corvisart) | — |
| !Sample_contact_city | text/category | 0 | 1 distinct (Paris) | — |
| !Sample_contact_zip/postal_code | text/category | 0 | 1 distinct (75 013) | — |
| !Sample_contact_country | text/category | 0 | 1 distinct (France) | — |
| !Sample_supplementary_file | text/category | 0 | 585 distinct | — |
| !Sample_data_row_count | integer | 0 | 54675 to 54675 / — / 100.000% / 100.000% | — |

#### GSE76009-GPL10558_series_matrix.txt.gz sample metadata

227 records × 32 fields. Key !Sample_geo_accession has 227 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| !Sample_title | text/category | 0 | 227 distinct | — |
| !Sample_geo_accession | text/category | 0 | 227 distinct | — |
| !Sample_status | text/category | 0 | 1 distinct (Public on Dec 02 2016) | — |
| !Sample_submission_date | text/category | 0 | 1 distinct (Dec 15 2015) | — |
| !Sample_last_update_date | text/category | 0 | 1 distinct (Aug 23 2017) | — |
| !Sample_type | text/category | 0 | 1 distinct (RNA) | — |
| !Sample_channel_count | integer | 0 | 1 to 1 / — / 100.000% / 100.000% | — |
| !Sample_source_name_ch1 | text/category | 0 | 1 distinct (Human acute myeloid leukemia cells) | — |
| !Sample_organism_ch1 | text/category | 0 | 1 distinct (Homo sapiens) | — |
| !Sample_characteristics_ch1 | text/category | 0 | 4 distinct (cd34/cd38 expression: +/+, cd34/cd38 expression: +/-, cd34/cd38 expression: -/+, cd34/cd38 expression: -/-) | — |
| !Sample_characteristics_ch1 [2] | text/category | 0 | 2 distinct (lsc content: LSC+, lsc content: LSC-) | — |
| !Sample_treatment_protocol_ch1 | text/category | 0 | 1 distinct (T-cell depleted mononuclear cells from primary acute myeloid leukemia patients were thawed and flow-sorted according to expression of CD34 and CD38.) | — |
| !Sample_molecule_ch1 | text/category | 0 | 1 distinct (total RNA) | — |
| !Sample_extract_protocol_ch1 | text/category | 0 | 1 distinct (RNA was extracted from sorted cells with RNeasy kit or Trizol reagent.) | — |
| !Sample_label_ch1 | text/category | 0 | 1 distinct (biotin) | — |
| !Sample_label_protocol_ch1 | text/category | 0 | 1 distinct (Biotin.) | — |
| !Sample_taxid_ch1 | integer | 0 | 9606 to 9606 / — / 100.000% / 100.000% | — |
| !Sample_hyb_protocol | text/category | 0 | 1 distinct (Standard Illumina hybridization protocol.) | — |
| !Sample_scan_protocol | text/category | 0 | 1 distinct (Scanned on a BeadArray™ Reader using BeadScan software (v3.2).) | — |
| !Sample_description | text/category | 0 | 227 distinct | — |
| !Sample_data_processing | text/category | 0 | 1 distinct (The data were normalized with variance stabilization and quantile normalization using the lumi (v2.16.0) package in R (v3.1.0).) | — |
| !Sample_platform_id | text/category | 0 | 1 distinct (GPL10558) | — |
| !Sample_contact_name | text/category | 0 | 1 distinct (Stanley,,Ng) | — |
| !Sample_contact_email | text/category | 0 | 1 distinct (stanleywk.ng@mail.utoronto.ca) | — |
| !Sample_contact_institute | text/category | 0 | 1 distinct (Univerity of Toronto) | — |
| !Sample_contact_address | text/category | 0 | 1 distinct (160 College Street) | — |
| !Sample_contact_city | text/category | 0 | 1 distinct (Toronto) | — |
| !Sample_contact_state | text/category | 0 | 1 distinct (Ontario) | — |
| !Sample_contact_zip/postal_code | text/category | 0 | 1 distinct (M5S 3E1) | — |
| !Sample_contact_country | text/category | 0 | 1 distinct (Canada) | — |
| !Sample_supplementary_file | text/category | 0 | 1 distinct (NONE) | — |
| !Sample_data_row_count | integer | 0 | 43999 to 43999 / — / 100.000% / 100.000% | — |

#### GSE76009-GPL21241_series_matrix.txt.gz sample metadata

307 records × 43 fields. Key !Sample_geo_accession has 307 distinct populated values, 0 extra repetitions and 0 records with a missing key. 0 missing cells (0.000%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| !Sample_title | text/category | 0 | 307 distinct | — |
| !Sample_geo_accession | text/category | 0 | 307 distinct | — |
| !Sample_status | text/category | 0 | 1 distinct (Public on Dec 02 2016) | — |
| !Sample_submission_date | text/category | 0 | 1 distinct (Dec 14 2015) | — |
| !Sample_last_update_date | text/category | 0 | 1 distinct (Dec 02 2016) | — |
| !Sample_type | text/category | 0 | 1 distinct (RNA) | — |
| !Sample_channel_count | integer | 0 | 1 to 1 / — / 100.000% / 100.000% | — |
| !Sample_source_name_ch1 | text/category | 0 | 1 distinct (Human acute myeloid leukemia cells) | — |
| !Sample_organism_ch1 | text/category | 0 | 1 distinct (Homo sapiens) | — |
| !Sample_characteristics_ch1 | text/category | 0 | 2 distinct (Sex: Female, Sex: Male) | — |
| !Sample_characteristics_ch1 [2] | text/category | 0 | 62 distinct | — |
| !Sample_characteristics_ch1 [3] | text/category | 0 | 3 distinct (aml type: de novo, aml type: secondary, aml type: therapy-related) | — |
| !Sample_characteristics_ch1 [4] | text/category | 0 | 14 distinct | — |
| !Sample_characteristics_ch1 [5] | text/category | 0 | 227 distinct | — |
| !Sample_characteristics_ch1 [6] | text/category | 0 | 50 distinct | — |
| !Sample_characteristics_ch1 [7] | text/category | 0 | 160 distinct | — |
| !Sample_characteristics_ch1 [8] | text/category | 0 | 4 distinct (cytogenetic risk: NA, cytogenetic risk: adverse, cytogenetic risk: favorable, cytogenetic risk: intermediate) | — |
| !Sample_characteristics_ch1 [9] | text/category | 0 | 3 distinct (npm1c: NA, npm1c: negative, npm1c: positive) | — |
| !Sample_characteristics_ch1 [10] | text/category | 0 | 3 distinct (flt3-itd: NA, flt3-itd: negative, flt3-itd: positive) | — |
| !Sample_characteristics_ch1 [11] | text/category | 0 | 3 distinct (flt3-tkd: NA, flt3-tkd: negative, flt3-tkd: positive) | — |
| !Sample_characteristics_ch1 [12] | text/category | 0 | 286 distinct | — |
| !Sample_characteristics_ch1 [13] | text/category | 0 | 2 distinct (os event (as of june 8 2015): Alive, os event (as of june 8 2015): Deceased) | — |
| !Sample_treatment_protocol_ch1 | text/category | 0 | 1 distinct (Mononuclear cells from primary acute myeloid leukemia patients were thawed.) | — |
| !Sample_molecule_ch1 | text/category | 0 | 1 distinct (total RNA) | — |
| !Sample_extract_protocol_ch1 | text/category | 0 | 1 distinct (Total RNA was extracted from patient cells with RNeasy kits.) | — |
| !Sample_label_ch1 | text/category | 0 | 1 distinct (Capture and reporter probe mix from manufacturer) | — |
| !Sample_label_protocol_ch1 | text/category | 0 | 1 distinct (20μL of reporter probe and 5μL of capture probe mix that was provided by NanoString Technologies for the custom codeset.) | — |
| !Sample_taxid_ch1 | integer | 0 | 9606 to 9606 / — / 100.000% / 100.000% | — |
| !Sample_hyb_protocol | text/category | 0 | 1 distinct (Total RNA (5μL) was incubated with reporter and capture probe mix at 65°C for 16 to 24 hours.) | — |
| !Sample_scan_protocol | text/category | 0 | 1 distinct (The reaction was processed on the nCounter Prep Station (Version 4.0.11.1), while excess probes were washed out using a 2-step magnetic bead-based purification strategy. Purified target/probe complexes are eluted off the beads and immobilized on the NanoString cartridge for data collection. Subsequently, transcript counts were determined using the nCounter Digital Analyzer (Version 2.1.2.3) at the high-resolution setting. Specifically, digital images were processed with final barcode counts tabulated in reporter code count (RCC) output files containing comma-separated values (CSV).) | — |
| !Sample_description | text/category | 0 | 307 distinct | — |
| !Sample_data_processing | text/category | 0 | 1 distinct (Normalized signal intensity for mRNAs were computed by normalizing raw counts data to the spike-in positive, negative controls, and reference genes using the nSolver software (version 2.0.72) from Nanostring Technologies. The output files from nSolver were read into R to access background and to minimize inter-cartridge gene expression variability using control lanes containing synethic oligonucleotides. Normalized expression values were log2 transformed.) | — |
| !Sample_platform_id | text/category | 0 | 1 distinct (GPL21241) | — |
| !Sample_contact_name | text/category | 0 | 1 distinct (Stanley,,Ng) | — |
| !Sample_contact_email | text/category | 0 | 1 distinct (stanleywk.ng@mail.utoronto.ca) | — |
| !Sample_contact_institute | text/category | 0 | 1 distinct (Univerity of Toronto) | — |
| !Sample_contact_address | text/category | 0 | 1 distinct (160 College Street) | — |
| !Sample_contact_city | text/category | 0 | 1 distinct (Toronto) | — |
| !Sample_contact_state | text/category | 0 | 1 distinct (Ontario) | — |
| !Sample_contact_zip/postal_code | text/category | 0 | 1 distinct (M5S 3E1) | — |
| !Sample_contact_country | text/category | 0 | 1 distinct (Canada) | — |
| !Sample_supplementary_file | text/category | 0 | 1 distinct (NONE) | — |
| !Sample_data_row_count | integer | 0 | 31 to 31 / — / 100.000% / 100.000% | — |

#### GSE81089_series_matrix.txt.gz sample metadata

218 records × 47 fields. Key !Sample_geo_accession has 218 distinct populated values, 0 extra repetitions and 0 records with a missing key. 171 missing cells (1.669%).

| Field | Type | Missing | Levels or range / skew / minimum share / maximum share | Domain exceptions |
|---|---|---:|---|---|
| !Sample_title | text/category | 0 | 218 distinct | — |
| !Sample_geo_accession | text/category | 0 | 218 distinct | — |
| !Sample_status | text/category | 0 | 1 distinct (Public on Jun 01 2016) | — |
| !Sample_submission_date | text/category | 0 | 1 distinct (May 04 2016) | — |
| !Sample_last_update_date | text/category | 0 | 1 distinct (May 15 2019) | — |
| !Sample_type | text/category | 0 | 1 distinct (SRA) | — |
| !Sample_channel_count | integer | 0 | 1 to 1 / — / 100.000% / 100.000% | — |
| !Sample_source_name_ch1 | text/category | 0 | 2 distinct (Human NSCLC tissue, Human non-malignant tissue) | — |
| !Sample_organism_ch1 | text/category | 0 | 1 distinct (Homo sapiens) | — |
| !Sample_characteristics_ch1 | text/category | 0 | 218 distinct | — |
| !Sample_characteristics_ch1 [2] | text/category | 19 | 6 distinct (stage tnm: 1, stage tnm: 2, stage tnm: 3, stage tnm: 4, stage tnm: 5, stage tnm: 7) | — |
| !Sample_characteristics_ch1 [3] | text/category | 19 | 3 distinct (histology: 1, histology: 2, histology: 3) | — |
| !Sample_characteristics_ch1 [4] | text/category | 19 | 192 distinct | — |
| !Sample_characteristics_ch1 [5] | text/category | 19 | 37 distinct | — |
| !Sample_characteristics_ch1 [6] | text/category | 19 | 2 distinct (gender: female, gender: male) | — |
| !Sample_characteristics_ch1 [7] | text/category | 19 | 95 distinct | — |
| !Sample_characteristics_ch1 [8] | text/category | 19 | 3 distinct (dead: 0, dead: 1, dead: n/a) | — |
| !Sample_characteristics_ch1 [9] | text/category | 19 | 3 distinct (smoking: 1, smoking: 2, smoking: 3) | — |
| !Sample_characteristics_ch1 [10] | text/category | 19 | 3 distinct (ps who: 0, ps who: 1, ps who: 2) | — |
| !Sample_treatment_protocol_ch1 | text/category | 0 | 1 distinct (Freshly frozen tumor tissues were embedded in Optimal Cutting Temperature compound and stored at -80°C.) | — |
| !Sample_molecule_ch1 | text/category | 0 | 1 distinct (total RNA) | — |
| !Sample_extract_protocol_ch1 | text/category | 0 | 1 distinct (Tissue was cut in sections (10uM) using a cryostat. five sections (10 µm) were cut and used for RNA extraction. The five sections were transferred to RLT buffer using the RNeasy Mini Kit (Qiagen, Hilden, Germany) according to the manufacturer’s instructions. Samples were prepared for sequencing using Illumina TruSeq RNA Sample Prep Kit v2, using polyA selection. The sequencing was performed multiplexed with five samples per lane on Illumina HiSeq2500 machines (Illumina, San Diego, CA, USA) using the standard Illumina RNAseq protocol with a read length of 2 x 100 bases.) | — |
| !Sample_extract_protocol_ch1 [2] | text/category | 0 | 1 distinct (Libraries were prepared according to Illumina´s TruSeq strand-specific RNA kit.) | — |
| !Sample_taxid_ch1 | integer | 0 | 9606 to 9606 / — / 100.000% / 100.000% | — |
| !Sample_data_processing | text/category | 0 | 1 distinct (Mapping of reads to GRCh37 reference genome using TopHat 2.0.8b with Bowtie 2.1.0. Default settings) | — |
| !Sample_data_processing [2] | text/category | 0 | 1 distinct (Abundance estiamtion (FPKM) using Cufflinks 2.1.1 with transcript annotation from Ensembl v73, Homo_sapiens.GRCh37.73.gtf Non-default settings: --max-bundle-frags 10000000 --max-bundle-length 10000000) | — |
| !Sample_data_processing [3] | text/category | 0 | 1 distinct (Raw read count estimation using featureCounts 1.4.0p1 with same GTF as above, Settings: -g gene_id -t exon) | — |
| !Sample_data_processing [4] | text/category | 0 | 1 distinct (Genome_build: GRCh37) | — |
| !Sample_data_processing [5] | text/category | 0 | 1 distinct (Supplementary_files_format_and_content: Tab-separated matrices with FPKM and read counts, respectively) | — |
| !Sample_platform_id | text/category | 0 | 1 distinct (GPL16791) | — |
| !Sample_contact_name | text/category | 0 | 1 distinct (Björn,M,Hallström) | — |
| !Sample_contact_email | text/category | 0 | 1 distinct (bjorn.hallstrom@scilifelab.se) | — |
| !Sample_contact_department | text/category | 0 | 1 distinct (Science for Life Laboratory) | — |
| !Sample_contact_institute | text/category | 0 | 1 distinct (Royal Institute of Technology, Stockholm) | — |
| !Sample_contact_address | text/category | 0 | 1 distinct (Tomtebodavägen 23A) | — |
| !Sample_contact_city | text/category | 0 | 1 distinct (Solna) | — |
| !Sample_contact_state | text/category | 0 | 1 distinct (Stockholm) | — |
| !Sample_contact_zip/postal_code | integer | 0 | 17165 to 17165 / — / 100.000% / 100.000% | — |
| !Sample_contact_country | text/category | 0 | 1 distinct (Sweden) | — |
| !Sample_data_row_count | integer | 0 | 0 to 0 / — / 100.000% / 100.000% | — |
| !Sample_instrument_model | text/category | 0 | 1 distinct (Illumina HiSeq 2500) | — |
| !Sample_library_selection | text/category | 0 | 1 distinct (cDNA) | — |
| !Sample_library_source | text/category | 0 | 1 distinct (transcriptomic) | — |
| !Sample_library_strategy | text/category | 0 | 1 distinct (RNA-Seq) | — |
| !Sample_relation | text/category | 0 | 218 distinct | — |
| !Sample_relation [2] | text/category | 0 | 218 distinct | — |
| !Sample_supplementary_file_1 | text/category | 0 | 1 distinct (NONE) | — |

### Lambrechts CellView workspace

The workspace has 52,698 cells, 22,180 expression features, 55,457 feature annotation rows, and 52,698 t-SNE rows.

Expression feature IDs, cell IDs, and t-SNE row IDs each have zero repetitions.

The cell barcodes have 24 distinct suffixes. All 52,698 expression column IDs occur among the t-SNE row IDs.

- Description is text, with 19,350 empty values and 34,329 distinct nonempty values.
- Chromosome.Name character 0 missing, 26 distinct observed entries (1, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 2, 20, 21, 22, 3, 4, 5, 6, 7, 8, 9, HG1592_PATCH, MT, X, Y).
- Gene.Start..bp. integer 0 missing, range 1 to 2.4923e+08, skew 0.869, 0.002% at minimum, 0.002% at maximum.
- Gene.End..bp. integer 0 missing, range 1 to 2.4923e+08, skew 0.869, 0.002% at minimum, 0.002% at maximum.
- Associated.Gene.Name character 0 missing, 53532 distinct observed entries.
- Gene.Biotype character 0 missing, 31 distinct observed entries (3prime_overlapping_ncrna, antisense, genes, IG_C_gene, IG_C_pseudogene, IG_D_gene, IG_J_gene, IG_J_pseudogene, IG_V_gene, IG_V_pseudogene, lincRNA, miRNA, misc_RNA, Mt_rRNA, Mt_tRNA, polymorphic_pseudogene, processed_transcript, protein_coding, pseudogene, rRNA, sense_intronic, sense_overlapping, snoRNA, snRNA, TR_C_gene, TR_D_gene, TR_J_gene, TR_J_pseudogene, TR_V_gene, TR_V_pseudogene, umis).
- V1 numeric 0 missing, range -38.69 to 35.689, skew -0.116, 0.002% at minimum, 0.002% at maximum.
- V2 numeric 0 missing, range -40.936 to 41.312, skew 0.019, 0.002% at minimum, 0.002% at maximum.
- V3 is text with a literal NA in all 52,698 rows.
- dbCluster is text, with no missing values and eight deposited labels (Alveolar, B_cell, EC, Epi, Fibro, Myeloid, T_cell, tumor).

The pooled log2 CPM expression range is 0 to 9.08108, with skew 6.1. Of finite entries, 95.046% are at the minimum and 0.0000000856% at the maximum. The 1,168,841,640 expression entries have zero nonfinite or negative values.
