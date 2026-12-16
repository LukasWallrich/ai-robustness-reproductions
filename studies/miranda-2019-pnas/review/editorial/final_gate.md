# Step 6D accuracy gate

Four prose changes need correction in the 6B to 6C diff (`8a740b4` to `c67aeea`). All four are in `manuscript/manuscript.qmd`.

## Abstract on first reading

Two independent reconstructions from public data tested Miranda et al.’s findings across 21 solid cancer types. Within cancers, tumours with higher expression-based stemness still show lower inferred lymphocyte enrichment after adjustment for estimated purity. Unreleased validation records limit coverage, and bulk observational data cannot establish whether stem-like cells exclude lymphocytes. The revised abstract conveys the question, result and limits on one reading. Its claim about dilution exceeds the evidence under §1.2.

## Targeted corrections

1. **6C · Abstract, line 21 · Ledger #2.** “so dilution of cancer transcripts by non-malignant tissue cannot be its sole source” rules out an explanation that adjustment for estimated purity only makes less likely. Match §4.1 and §5 by changing “cannot be” to “is unlikely to be”.
2. **6C · §3 ¶2, line 53 · Ledger #1.** “For the remaining 92 values, both reconstructions recover” assigns the primary reconstruction’s denominator to both. Table S7 and the concordance record show 92 computable values in the primary reconstruction and 91 in the independent recode, which lacks the IHC cohort count. Start with “Both reconstructions recover” and attach the bound 42 of 92 to the primary reconstruction alone. The recode count can stay in S7.
3. **6C · §3 ¶2, line 53 · Ledger #8.** “gene annotation, feature ordering, and the CCLE ERV expression cutoff shift” attributes a separate effect to annotation. T2-01 exchanged complete TCGA scores, changing annotation and ordering together (Table S19 and `protocol/tier2_tickets.md`, T2-01). Replace the list with “exchanging TCGA scores, reordering CCLE features, and varying the CCLE ERV cutoff”. Keep the retrospective label.
4. **6C · §4.2 ¶1, line 80 · Ledger #3.** “adverse within-cancer associations fall just short of a strict majority” loses the significance qualifier. In Figure 1 and Table S12, 16 of 21 Cox estimates point in the adverse direction. Only 10 reach significance both nominally and after adjustment (Table S11 and `results/tier1/T1-05.json`). Insert “significant” before “adverse”.

## Remaining checks

The matched immune results and external validation limits in §4.1, the pooled hazard, feasible survival rankings and design limits in §4.2, and the observational caveats and open sign-offs remain intact. Ledger #4–#6 agree with §§4.3–4.4, Figure 2, Table 2 and Tables S11–S18 on the paired caller comparison, signed ERV slopes, tissue-adjusted type I interferon pathway score and mixed gene-level results. Ledger #7 moved with its uncertainty to Supplement D and Table S20, separate from matched purity adjustment. The colorectal restriction remains labelled exploratory.

All six output hashes match the render receipt. The moved bindings, table captions, cohort sizes and units check out. The prose audit has zero hard failures and three advisories. Verdicts are unchanged. I inspected all changed pages identified by comparing PDF text and positions, main pp. 1–10 and Supplement pp. S27, S35–S36. The merged PDF matches the component layouts. No clipping, overlap or typographic break appeared. Temporary PNGs were removed.

GATE: MICRO-FIX (4 items)
