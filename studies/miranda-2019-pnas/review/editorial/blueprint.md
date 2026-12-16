# Blueprint — Miranda et al. (2019), *PNAS*

## 1. Central Inference

In public tumour and cell-line transcriptomes, higher stemness tracks lower inferred immunity, higher heterogeneity, poorer survival, and lower retrovirus and interferon expression. Yet unreleased staining and single-cell data, weaker external cohorts, and uneven tissue patterns narrow those conclusions.

## 2. Original Contribution & Precise Update

Miranda et al. (2019) linked transcriptomic stemness across 21 solid cancers, cell lines, and external cohorts to lower lymphocyte infiltration, higher intratumoural heterogeneity, worse survival, suppressed endogenous retroviruses (ERVs) and type I interferon (IFN) signalling, and higher immunosuppressive genes. Without original code or contributor staining/single-cell crosswalks, dual clean-room reconstructions confirm open TCGA/CCLE directions—including negative ERV slopes after correcting an unsigned test—and purity/lineage stability, while narrowing external validation, survival breadth (10/21), caller robustness, and within-group uniformity.

## 3. Indicative Section Budgets

Target **~3,540 words** (3,000–3,800, excl. Statements/References; **Methods + Computational Reproduction ~840 ≤ 1,000**): Abstract ~190; Introduction ~260; Methods incl. Table 1 ~520; Computational Reproduction ~320; Results incl. Table 2 ~1,550; Discussion ~480; Social Impact ~220.

## 4. Supplement-Only Exclusion List

Forbidden from main prose/tables; route to Supplement A–F:
- Multi-agent choreography, model rosters, synthetic/pilot timings (A, F).
- ReviScope tool-call/quarantine tallies, blinding logs, zero post-lock candidates (E).
- Non-triggered fallbacks, zero-count diagnostics, zero-bug declarations (B, C).
- Target-table bookkeeping, concordance arithmetic, boundary flags, sub-print rounding, machine tolerances (B).
- Arbitrary `0.5×`/`1.5×` thresholds (no author SESOI; interpret intervals directly; A, C).
- Internal IDs (`C1`–`C4`, `T1-xx`, `T2-xx`, `B1`–`B8`, `X-xx`, `SC1`–`SC6`) and verdict/scoring labels (`Untested`, `Qualified`, `Core`, `Separate`, `outcome_blind`) (A).
- Identical-column rows (unchanged 0/21 protective, 10/21 adverse Cox) and per-site/gene dumps (C, D).

## 5. Argument Sketch, Exhibits & Terminology

1. **Open-data scope (what reproduces?):** Dual reconstructions confirm TCGA/CCLE directions, but unreleased IHC/single-cell crosswalks block nearly a third of targets; public colorectal (near-null excluding mucosa, exploratory) and lung correlations weaken (Supp B, D).
2. **ERV direction (does unsigned RDA prove suppression?):** No (sign-invariant error); signed locus regressions with HC3 Bonferroni bounds confirm 32/33 negative TCGA slopes (≥30 simultaneously negative; Fig. 2).
3. **Survival breadth (adverse in most cancers?):** Pan-cancer hazard reproduces, censoring bounds stay negative, and zero sites are protective, yet adverse Cox discoveries reach 10/21 nominally and under BH, with proportional-hazards violations (Fig. 1 right; Table 2).
4. **Immune purity (dilution artefact?):** IHC-purity residualisation lifts BH-negative TCGA sites from 11/21 to 12/21, matching consensus purity (Fig. 1 left).
5. **Heterogeneity (purity/caller dependence?):** Cubic purity splines preserve EXPANDS and Thorsson slopes; paired PyClone halves the adjusted slope and removes nominal across-cancer significance (Table 2).
6. **Cell-intrinsic IFN (lineage confounding?):** Non-haematopoietic CCLE IFN repression survives tissue adjustment (attenuated over two-fifths, still negative); missing single-cell crosswalks leave tumours unverified (Table 2).
7. **Immunosuppressive genes (uniform within groups?):** Stratified `CD276`, `PVR`, and `TGFB1` profiles mix signs everywhere, splitting evenly for CCLE `CD276` and TCGA `TGFB1` (Table 2).
8. **Exploratory sensitivity & stakes:** Swaps isolate TCGA annotation, CCLE ssGSEA tie order, and ERV thresholds (Supp D). Therapeutic claims outpace partial observational data; AI audits require provenance, non-accusatory framing, and human sign-off (Discussion; Social Impact; Supp F).

**Exhibits:** **Table 1** (*Pathology-purity immune adjustment* [Diagnostic]; *Nonlinear purity splines* [Primary]; *Clone-caller substitution* [Sensitivity]; *Unreached-median survival bounds* [Stress test]; *Multiplicity-adjusted survival discoveries* [Primary]; *Tissue-adjusted non-haematopoietic IFN* [Primary]; *Signed ERV slopes* [Correction]; *Stratified immunosuppressive profiles* [Diagnostic]). **Fig. 1** (`site-associations.png`: immune shift + Cox HRs). **Fig. 2** (`erv-slopes.png`: 33 ERV slopes). **Table 2** (informative shifts only: heterogeneity splines, EXPANDS vs PyClone, survival bounds, CCLE IFN slope, stratified `CD276`/`PVR`/`TGFB1`; omit unchanged rows and Fig. 1–2 duplicates).

**Supplement A–F:** A (registration, rules, scorecard, crosswalk); B (flows, reconstructions, concordance); C (full checks, diagnostics); D (exploratory swaps); E (ReviScope audit, exclusions, dissent); F (AI provenance, CRediT, runtime).

**Terminology guards:** *stemness* (expression score, not CSCs); *immunity* (inferred enrichment, not killing/IHC); *purity* (IHC vs RNA-based CPE); *heterogeneity* (inferred DNA scores, not clonality); *cell-intrinsic* (cell-line/correlational, not mediation); *clean-room reconstruction* (no original code; modern TCGA).
