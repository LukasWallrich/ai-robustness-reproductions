# Step 6D accuracy gate

All four corrections hold in the rendered manuscript. I checked the full manuscript diff from 6B (`8a740b4`) through 6C (`c67aeea`) and the targeted correction (`9da96a5`). No release blocker remains in that scope.

## Abstract on first reading

Two independent reconstructions used open data to compare Miranda et al.’s reported findings with what the published methods recover across 21 solid cancer types. Within cancers, tumours with more stem-cell-like expression still show lower inferred lymphocyte enrichment after adjustment for estimated purity. This makes dilution alone less likely. Bulk observational data cannot establish whether stem-like cells exclude lymphocytes, and missing validation records limit independent confirmation. The abstract meets §1.2.

## Claims Ledger and corrections

| Item | Evidence in the rendered package |
|---|---|
| #1 | Section 3 and Tables S7–S10 distinguish the primary reconstruction’s 42 exact matches among 92 computable values from the recode’s 42 among 91. The 44 unavailable primary values cover staining and lung single-cell results. Both public validation correlations are weaker than published. |
| #2 | The abstract now says “is unlikely to be its sole source”. Section 4.1, Figure 1 and Tables S11–S12 agree on 18 of 21 negative correlations before and after adjustment in matched tumours. The changed contrast, composition and spatial limits, and untested external staining remain clear. |
| #3 | Section 4.2 now distinguishes significant adverse associations from direction alone. Of 16 adverse estimates, 10 reach significance both nominally and after adjustment, with no protective discoveries. Figure 1 and Tables S11–S14 support the counts and negative median-survival association across feasible rankings. The adverse pooled estimate, individual and pooled hazard violations, and missing melanoma biopsy dates remain explicit. |
| #4 | Section 4.3, Table 2 and Tables S11–S13 preserve positive spline-adjusted slopes and the weaker PyClone results on the same 888 patients. Neither caller has ground-truth validation. The original caller remains unknown. |
| #5 | Section 4.4, Figure 2 and Tables 2, S11 and S15 distinguish the unsigned test from signed ERV expression slopes on stemness. Of 33 slopes, 32 are negative, with simultaneous bounds of 30–33. The type I interferon pathway-score slope remains negative after tissue adjustment in non-haematopoietic lines. Single-cell corroboration, ERV origin and mediation remain unresolved. |
| #6 | Sections 4.4 and 5 and Tables S16–S18 retain mixed within-group signs for the named genes. No negative CCLE CD276 association survives adjustment, whereas three negative TCGA TGFB1 associations do. Pooled expression cannot establish uniform positivity or protein-level suppression. |
| #7 | Supplement D and Table S20 keep the full-cohort median correlation separate from matched purity adjustment. The interval around ρ = .04 spans both signs. The primary P = .863 and diagnostic P = .862 follow the distinct Spearman calculations documented in T2-01. |
| #8 | Section 3 labels the score exchange, feature ordering and cutoff checks retrospective and the colorectal restriction exploratory. Tables S19–S20 support the revised wording without isolating an annotation effect. The original authors’ caveats retain page locators, causal limits remain clear and human sign-offs stay open. |

## Rendering and checks

All six output hashes match the render receipt. The moved bindings, cohort sizes, units, captions and cross-references check out. The prose audit reports zero hard failures and three advisories. Verdicts are unchanged from 6B.

I inspected the changed pages identified by comparing PDF text and positions against 6B, covering main pp. 1–10 and Supplement pp. S27 and S35–S36. Only main pp. 1, 3 and 4 changed in the targeted correction. The merged PDF matches the component layouts. I found no clipping, overlap or typographic break and removed the temporary PNGs.

GATE: PASS
