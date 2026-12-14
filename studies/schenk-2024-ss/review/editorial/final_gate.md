# 6D accuracy gate for Schenk et al. (2024)

Two attribution errors in `2951fd8..1c9bd96` need a single prose correction pass. The numerical results and all eight Claims Ledger entries survive.

## Abstract on first reading

Participants rated how acceptable it was for a named person, a simple program or a self-learning AI to make decisions in three settings. The human advantage persisted but roughly halved under bias. The small advantage of a high organisational ranking for AI became uncertain when generalising beyond the texts used. The tests left machine type and naming differences unresolved. Because the scenarios also varied supervision, names and job descriptions, they cannot isolate the effect of agent type.

The revised abstract meets §1.2. It states the question and original conclusions, explains the reproduction and sensitivity checks, gives one matched comparison in scale points and ends with the design limit. Its 219 rendered words fall within the usual range.

## Corrections for 6C

1. **6C · Main Table 3 caption, p. 6, `manuscript/manuscript.qmd:119`.** “Contrasts that Schenk et al. (2024) reported as absent” attributes the pooled human-names versus serial-number contrast to the original authors. They reported pairwise comparisons (original pp. 1002–1003), as §4.4 immediately below the table and the Table S6 note explain. Use “Reanalyses of Schenk et al.’s (2024) claims about machine type and AI naming under two error structures.”
2. **6C · Supplement B opening, p. S8, `manuscript/supplement.qmd:106`.** “All analyses ran the authors’ original R code” extends the unchanged script rerun to the independent recode and new reanalyses. This contradicts §3, Tables S8–S9 and Supplement D. The independent code starts from the raw observations and performs fresh imputation (`analysis/02_recode/recode.R`). Replace the opening with “We ran the authors’ original R code in the study’s pinned R 4.3.0 runtime” and retain the scope and patch details.

## Claims Ledger cross-check

Checked the ledger and 6C verification table against the rendered text, exhibits, Supplement A–F and saved results.

| Entry | Evidence retained |
|---|---|
| #1 | §3 and Tables S7–S9 distinguish the unchanged rerun and all reproduced focal estimates from the unresolved 3,648 versus 3,468 count. The count affects no estimate. The Supplement B attribution above needs narrowing. |
| #2 | §§2, 4.1 and 5 and Figures 1–2 preserve the first-exposure advantage, all eight positive contrasts, the matched 1.81 to 0.84 drop and the separate 0.46 minimum. Supervision, surname and occupation remain confounded with agent type. |
| #3 | §4.3, Figure 1 and Tables S10–S13 distinguish the fielded-text result, including control removal and screening, from the crossed refit with fewer degrees of freedom and parallel deck CR2 on the original fit. The ordinal gradient failure excludes inference. §5 retains the status versus competence or resources ambiguity. |
| #4 | §§2, 4.4 and 5 and Table 3 distinguish widening program intervals from naming intervals already admitting ranking-sized effects. No defensible margin establishes equivalence. Questionnaire, pretest and manipulation-check limits remain. |
| #5 | §2, §5.1, Statements and Supplement A, E and F retain shared-sample sensitivity, screened planning before raw-data analysis, partial outcome-blind review and pending human sign-off. |
| #6 | §3 attributes row-wise imputation to the script. Dropping seven controls and one missing rating leaves the contrasts intact without isolating imputation repair. |
| #7 | §§4.2 and 4.4 and Tables 2 and S11 distinguish unresolved human-over-performance orderings from supported AI and combined orderings for the fielded manipulations. Combined status uses all-agent ranking. “Highly consistent” remains distinct from equality, which neither maximum-likelihood AIC nor the joint Wald test establishes. |
| #8 | §§4.1 and 4.4 credit the original order, timing and stratified slope checks, allow later carryover, explain the common two-way bias shift and distinguish reconstructed power benchmarks in Supplement C from the unavailable script. |

## Bindings and changed pages

The split tables match the T1-08 ordering cells and T1-02 respondent-only and crossed cells. First exposure now binds to T1-04 in §4.1. No broken bindings, missing captions, unresolved references or swapped units surfaced. All six output hashes match the render receipt. The prose audit has zero hard failures and two Supplement terminology advisories. The verdict check passed with C1–C2 Qualified and C3–C4 Untested.

Page text and position comparisons identified changes on pp. 1–7 and S1, S8, S19–S21, S23 and S27. I inspected those pages only. Their rasters matched the corresponding combined PDF pages exactly. No clipping, overlap or typographic break appeared. Temporary PNGs were removed.

GATE: MICRO-FIX (2 items)
