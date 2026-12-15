# Blueprint: Pennington et al. (2020)

## 1. Central Inference

Mostly heavy-drinking students responded faster to tested alcoholic bottles than matched soft drinks, with a small unadjusted link to drinking severity. High bias-score reliability remains unestablished: target-present responses are less consistent than reported, and block order may inflate consistency.

## 2. Original Contribution & Precise Update

Pennington et al. (2020) matched alcoholic bottles with soft-drink controls in visual search, shared trial data, printed the covariate-adjusted AUDIT slope (Table 3) and noted questionnaire-first and student-sample limits (p. 16). Scripts were not released, so we rebuilt the analyses twice, independently, from the Methods. The update concerns measurement.

**Strongest counter-evidence (keep):** consistent target-absent responses, a registered bias-score interval reaching .79, and the exploratory status of order inflation.

## 3. Section Budgets

Abstract ~190; Introduction ~280; Methods/Table 1 ~500; Computational Reproduction ~320 *(820 ≤ 1,000)*; Results/exhibits ~1,500; Discussion ~480; Social Impact ~230. **Total ~3,500** (excl. Statements/References).

## 4. Supplement-Only Exclusion List

- Workflow (A, E, F): agent planning, memos, dissent, synthetic checks, tool-call tallies. The external reviewer's access to the blocked OSF archive gets one plain Methods sentence.
- Bookkeeping (B–C): unused fallbacks, zero-failure declarations, full concordance, tolerances, raw paths; `0.5×`/`1.5×` benchmarks (interpret intervals directly).
- Internal labels (crosswalk, A): IDs (`C1`, `SC5`, `T1/T2/PX-xx`, `B1`); `Qualified`, `Fragile`, `core`, `outcome-blind`, `anchor`, `clean-room`.
- Inconsequential detail (B–D): ω diagnostics, comparator-test tallies, rounding gaps, tipping bounds, the participant meeting the preregistered removal rule, judgements on the authors' choices.

## 5. Argument Sketch & Exhibit Plan

**Argument (by belief shift):**
1. *Reproduction (Computational Reproduction):* sample flow, descriptives, ANOVA and unadjusted regression recovered. Partial coverage: Table 1 settings unreleased; the "outperformed 69%" claim uncheckable beyond the authors' summary file. Four corrections, none reversing a headline: `.06%` explained variance is about 6%; the harmful-drinking share needs AUDIT ≥ 8, not > 8; Table 3's Step 2–3 ΔR² are adjusted $R^2$; Coping and Conformity data columns are exchanged (Supp. B).
2. *Condition consistency:* target-absent trials exceed .79 under every estimator; target-present split-half and pairwise α fall short (only the alcoholic split-half interval wholly); complete-case α nears printed values using 33 and 7 of 99 participants (**Fig. 1**).
3. *Bias-score reliability:* the registered split-half interval spans .70 and reaches .79 (uncertain, not refuted); exploratory within-order centring puts it below .79; the present-trial bias score is weak (**Fig. 1**, Supp. D).
4. *Speed advantage:* holds across order adjustment, outlier handling, medians, random display effects and the wider sample, with higher accuracy; the log-time interval touches zero (**Table 2**).
5. *Task structure:* the advantage appears in one block order only (practice), so the pooled estimate relies on counterbalancing; display variation doubles its standard error (**Table 2**).
6. *AUDIT slope:* the unadjusted slope survives order adjustment, robust regression, outlier handling and log-ratio rescaling; intervals include zero after adjusting for craving and motives (as the authors' Table 3 shows), with medians and in the wider sample (**Table 2**).
7. *Discussion:* opens with interpretation (a robust group difference is not a reliable individual measure), then redesign; limits once: two bottle pairs, pooled engagement and disengagement, authors' caveats, Methods-based reconstruction.
8. *Social Impact:* stakes for using the task to assess individuals or evaluate interventions; AI-reproduction responsibility (human sign-off, errors are not misconduct, dependence on released materials, the reviewer access breach).

**Exhibits:**
- **Table 1:** plain name, assumption tested, change, role (*Primary reanalysis*/*Sensitivity analysis*): block order; robust regression; outliers and medians; craving-and-motives adjustment; split-half reliability; random display effects; log-ratio score; wider sample.
- **Fig. 1 (opens Results):** split-half reliabilities against .70 and .79.
- **Table 2:** one unit per panel, rows against matching baselines. Speed advantage: by block order; random display effects; wider sample. AUDIT slope: craving-and-motives adjustment; medians; wider sample. Stable checks stay in prose.

**Guardrails:** define .70 (conventional minimum) and .79 (abstract's bound) before Results; "detection" only for target-present trials; separate condition consistency from bias-score reliability; label post-registration analyses exploratory; never read zero-spanning intervals as absence.
