# Post-lock diagnostics

Registered after baseline concordance, before any diagnostic runs. All four tickets address differences between the reconstructions. None enters a focal label.

## T2-01 · TCGA scores and survival

The two implementations give different median survival and hazard correlations, pooled Cox coefficients, and immune and purity results. On matched specimens, does exchanging the computed score vectors reproduce the differences? For the pooled Cox model, cross this change with inclusion of age. Retain site-level discovery counts and intervals for the fitted log hazards. This can isolate score dependence and the contribution of adjustment. The score exchange bundles annotation and feature ordering and cannot recover the historical signature implementation.

## T2-02 · Public expression cohorts

The colorectal reconstructions differ in inclusion of non-tumour mucosa, and the lung reconstructions differ in recognition of two tumour identifiers with suffixes. Does the stemness–immune correlation survive restriction to primary colorectal tumours and correction of the lung selection? Hold the scoring pipeline fixed within each cohort and report uncertainty for paired changes. This can test sensitivity to membership. It cannot recover the private staining cohorts or explain the origin of the records.

## T2-03 · CCLE feature order and ERV eligibility

The implementations disagree on IFN and ERVK3-1 statistics and the number of expressed ERVs. Does ordering the same retained features by decreasing mean abundance instead of source order explain the score differences? Separately, does switching the median RPKM threshold from zero to one explain the discovery counts? Use identical column-derived tissue labels for this concordance exercise. It can identify sensitivity to order and filtering, but cannot identify the authors’ threshold, resolve the ERVK13 name, or replace the registered annotation join.

## T2-04 · Andor source membership

The anchor uses the Figure 5 workbook and the recode uses Figure 2 clone rows. Their patient totals differ. Do the tabulated sources account for the membership difference and does the adjusted slope survive the switch with scores fixed? Check agreement on the overlap and report intervals for the change. This can separate coverage from score differences. It cannot identify the authors’ historical patient list or validate a caller against true diversity.

## Other leads

The partial external review routed no PX items. The prior-knowledge digest identifies no direct correction or replication. Other signatures, proliferation, treatment prediction, and mechanistic studies supply no additional data anomaly or software diagnostic. The unreleased staining and cell crosswalks prevent a diagnostic of conflicting printed values. The locked tests already address caller choice, rank completion, multiplicity, tissue adjustment, and ERV direction.
