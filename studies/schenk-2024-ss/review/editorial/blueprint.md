# Blueprint: Schenk, Müller & Keiser (2024)

## 1. Central Inference
Respondents strongly prefer named humans over unsupervised AI in these vignettes, though bias sharply narrows that gap. AI ranking gains turn statistically uncertain once profile clustering is modelled, and claimed nulls for framing and simple programs remain unestablished.

## 2. Original Contribution & Update
Schenk, Müller, and Keiser (2024) fielded an open, reproducible factorial survey showing German-speaking respondents prefer humans over AI or simple programs and weigh performance above organisational ranking for AI. Native R reproduction confirms all focal estimates (barring an inconsequential text typo) and human preference across models; however, bias sharply narrows that gap, profile/deck clustering renders AI ranking uncertain beyond these texts, and claimed nulls lack equivalence support. Joint contrasts leave human-versus-performance orderings unestablished, while bundled cues and absent manipulation checks bound attribution.

## 3. Indicative Section Budgets (≤ 3,800 Words)
Abstract ~190; Introduction ~280; Methods + Table 1 ~620; Computational Reproduction ~220 *(840 ≤ 1,000)*; Results + Table 2 ~1,650; Discussion ~480; Social Impact & Responsibility ~220. **Total ~3,660** (excl. Statements, References).

## 4. Supplement-Only Exclusion List
Strictly Supplement A–F (forbidden in main prose):
- Multi-agent memo synthesis, shortlist culling, synthetic-data checks, dissent (A, E, F).
- ReviScope tool-call/quarantine tallies, candidate caps, zero post-lock candidates (E).
- Non-triggered fallbacks, zero software-bug claims, zero-count diagnostic/schema categories, per-slice logs (B, C).
- Target-table bookkeeping, sub-print rounding, method-tag mismatches, full concordance (B, D).
- Arbitrary `0.5×`/`1.5×` mechanical thresholds (no SESOI) and verdict labels in prose (A, C).
- Internal IDs (`C1`–`C4`, `SC3`–`SC6`, `T1-01`–`T1-08`, `T2-01`, `B1`–`B10`, `X-01`–`X-10`) and pipeline jargon (`core`, `separate`, `outcome-blind`, `same-estimand`, `anchor`, `legs`, `cells`, `gates`) in main prose/tables (A).
- Redundant identical-column rows duplicating Figures 1–2 (C).

## 5. Argument Sketch & Exhibit Plan
1. **Reproducibility:** Native R reproduces 26/27 focal values (Methods prints 3,648 vs. 3,468 in Table 3/data; no model effect); recode confirms estimates (Supp B, D).
2. **AI ranking & scope:** Crossed profile/deck intercepts and deck-clustered errors move 95% CIs across zero, leaving ranking uncertain beyond these texts (**Figure 1**).
3. **Ordinal & hygiene checks:** Removing flawed imputed controls and screening careless respondents keep AI ranking positive; the ordinal model failed convergence tolerance, leaving functional form unresolved despite a similar diagnostic marginal effect (**Figure 1**, **Table 2**, Supp C).
4. **Absence claims:** Non-significance plus omnibus power cannot prove single-contrast equivalence; AI framing intervals (incl. pooled names vs. serial) span effects larger than AI ranking (**Table 2**).
5. **Human advantage—stability:** Human preference stays large across clustering, control removal, and first-exposure subsets (**Figure 1**, **Table 2**).
6. **Human advantage—scope:** Agent-specific slopes reveal steeper human bias penalties, narrowing the gap under negative biased outcomes yet remaining positive in all eight cells (**Figure 2**).
7. **Importance orderings:** Joint contrasts confirm performance exceeds AI ranking and combined status, not human advantage over outcome, bias, or twice transparency (**Table 2**).
8. **Ranking consistency:** ML refits erase the invalid REML AIC gap; Wald tests show no heterogeneity, yet consistency remains untested without an equivalence margin (Supp C).
9. **Design limits:** Bundled unsupervised-machine/title cues, absent manipulation checks, and sample/task scope bound attribution (Discussion).

**Exhibits:**
- **Table 1 (Methods; plain English):** *Profile/deck clustering*; *Absence intervals & pooled naming*; *Agent-specific slopes & ML AIC*; *First-exposure isolation*; *Ordinal check*; *No-control observed-data model*; *Speeder/straightliner screen*; *Joint ordering contrasts* (Reanalysis, Assumption, Change, Role: *Primary*/*Sensitivity*).
- **Figures 1–2 (`dependence.png`, `performance.png`):** Human vs. AI and AI ranking across models; human vs. AI across eight performance cells.
- **Table 2 (Results; rating-point rows):** Original vs. Reanalysis 95% CIs for absence contrasts (original vs. crossed), first-exposure human vs. AI, screened/ordinal AI ranking, ordering gaps.
- **Supplement A–F:** A (registration, rules, scorecard, crosswalk); B (sample flow, concordance); C (checks, diagnostics, ML AIC/Wald, fallbacks); D (imputation check); E (blinding audit, rejections, dissent); F (models, CRediT, runtime).

**Terminology watch:** *Deployment acceptability* vs. *moral standing*; *ranking* vs. *status*; *bundled vignette* vs. *agent type*; *unestablished absence* vs. *null evidence*; *fixed-text* vs. *stimulus-generalised* inference.
