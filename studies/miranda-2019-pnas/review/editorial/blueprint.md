# Blueprint — Miranda et al. (2019), *PNAS*

## Central inference

Within solid cancer types, tumours with higher expression-based stemness generally have lower inferred lymphocyte infiltration after accounting for tumour purity. Weaker external correlations and unavailable validation data limit what this pattern establishes about immune exclusion.

## Indicative main-text budgets

**3,540 whitespace words** including main tables, excluding Statements and References. Abstract 190, Introduction 260, Methods with Table 1 (520), Computational Reproduction 320, Results with Table 2 (1,550), Discussion 480, Social Impact and Responsibility 220. Methods and Computational Reproduction total **840**.

## Argument sketch

1. **Title and abstract.** Lead with what purity adjustment adds to Miranda et al.’s immune finding. Briefly convey reconstruction and external validation limits.
2. **Introduction.** Motivate checking expression-based evidence for immune exclusion. Note Zhang et al.’s different signature and overlapping TCGA data. Preview the study scope.
3. **Methods.** Summarise cohorts, measures, and models. Introduce AI authorship and preregistration. Present planned reanalyses in Table 1.
4. **Computational Reproduction.** Two independent implementations of published methods recover the main TCGA and CCLE directions. Original scripts were unavailable. Newer TCGA data yielded larger samples. Unreleased matched T-cell staining data and lung single-cell annotations and patient identifiers preclude reproducing Figs. 3A–D and 6B. Public colorectal and lung expression correlations are weaker than reported. The near-zero colorectal estimate excluding non-tumour mucosa is exploratory (Supp. B, D).
5. **Does purity explain the immune pattern?** Within-cancer associations persist after adjustment for pathology-estimated purity on matched samples. Median scores show no clear relationship across cancers (Fig. 1, Supp. C).
6. **How broad is the survival association?** The stratified Cox estimate reproduces. Adverse associations reach significance in 10 of 21 cancers before and after multiple-testing adjustment, with no significant protective associations. Flag proportional-hazards violations. The median survival association remains negative across feasible orderings of unreached medians (Fig. 1, Supp. C).
7. **Does the heterogeneity association depend on measurement?** Patient-level associations persist with flexible purity adjustment. On matched patients, PyClone yields a smaller positive slope and a weaker, uncertain correlation across cancer medians (Table 2, Supp. C).
8. **What supports the proposed immune mechanism?** The original multivariate test (*P* < .001) detects association without determining direction (Fig. 5D, p. 9024). In bulk tumours, 32 of 33 retained retrovirus slopes are negative, with at least 30 negative at simultaneous 95% confidence (Fig. 2). The inverse type I interferon association persists at reduced magnitude after tissue adjustment (Table 2). Positive pooled gene correlations conceal mixed directions, especially for CD276 across cell-line tissues and TGFB1 across cancers (Supp. C).
9. **Discussion.** Open by interpreting stemness as a marker of immune context within cancer types. Explain why bulk and cultured-cell data leave the proposed retrovirus–interferon mechanism unresolved, an uncertainty the original authors acknowledged.
10. **Social Impact and Responsibility.** Address how clinicians might read prognostic claims and researchers might prioritise immunotherapy targets. Cover reliance on released data, overconfidence in automated judgements, and reputational harm from implying misconduct. Require human sign-off.

## Exhibits and terms

**Table 1.** Group by question and identify primary analyses, alternatives, and the directional correction. Cover pathology purity adjustment, flexible purity models and alternative clone estimates, survival with multiplicity and unreached medians, signed retrovirus estimates, tissue-adjusted interferon, and gene associations within groups.

**Figures 1–2.** Cancer-specific immune correlations and log hazard ratios, then locus-specific retrovirus slopes.

**Table 2.** Three rows. EXPANDS versus PyClone on matched patients for adjusted slopes and across-cancer rank correlations. Interferon slopes before and after tissue adjustment in the same non-haematopoietic lines. Name comparators and units.

**Terms.** Stemness denotes a gene-expression score. Immune scores estimate lymphocyte enrichment. Heterogeneity denotes inferred genomic diversity.

## Supplement-Only Exclusion List

- Registration details, internal IDs, ratings, and scoring thresholds (A).
- Sample accounting, rounding discrepancies, unchanged comparisons, full estimates, and unused contingencies (B–C).
- Exploratory implementation details (D).
- Access logs, attempted retrievals, agent coordination, and model and runtime records (E–F).
