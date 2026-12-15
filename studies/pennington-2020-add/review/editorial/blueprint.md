# Blueprint: Pennington et al. (2020)

## 1. Central Inference

Heavy social drinkers responded faster to tested alcoholic bottles than matched soft drinks, and drinking severity modestly tracked this advantage. Yet the task lacks high reliability for individual bias: target-present trials are noisy and order practice inflates consistency.

## 2. Original Contribution & Precise Update

Pennington et al. (2020) paired alcoholic bottles with matched soft-drink controls in visual search, shared trial data, showed faster alcoholic responses and a small AUDIT slope, and noted questionnaire-first and sample limits (p. 16). Dual Methods reconstructions (no original scripts) reproduce core ANOVA/OLS outputs and confirm the speed advantage, while exposing weak target-present reliability, order-inflated bias consistency (exploratory), imprecise AUDIT slopes under covariates/medians/expanded sampling, and reporting errors.

## 3. Section Budgets

Abstract ~190; Intro ~280; Methods/Table 1 ~520; Comp. Repro. ~310 *(~830 ≤ 1,000)*; Results/Fig. 1/Table 2 ~1,600; Discussion ~470; Social Impact ~230. **Total ~3,600 words** (excl. Statements/References).

## 4. Supplement-Only Exclusion List

Forbidden in main prose/tables (Supplement A–F):
- Multi-agent memo synthesis choreography, dissent, synthetic checks (A/E/F); ReviScope tool-call/quarantine tallies and breach logs (state the OSF breach in one Methods sentence; E).
- Non-triggered fallbacks, zero-bug declarations, zero failed bootstraps, zero-count concordance/diagnostic categories, target-table bookkeeping, full concordance, tolerance partitions, sub-print rounding, raw paths, variable codes (B–D).
- Arbitrary `0.5×`/`1.5×` thresholds without an author SESOI—interpret CIs directly (scorecard in A/C).
- Internal IDs (`C1`–`C3-B`, `SC5`, `T1/T2/PX-xx`, `B1`–`B9`), pipeline/verdict terms (`core`/`separate`, `outcome-blind`, `Robust`/`Qualified`/`Fragile`, `anchor`, `legs`, `cells`, `gates`; crosswalk in A), and redundant Table 2 rows (near-identical checks, duplicate `floor64`/`nofloor`, Fig. 1 repeats).

## 5. Argument Sketch & Exhibit Plan

**Argument (by belief shift):**
1. *Condition reliability:* Absent trials exceed .79, but split-half/pairwise α miss .79 on present trials (alcoholic-present CI excludes .79); 69% superiority rests on unverifiable File S2 summaries (**Fig. 1**, Supp. B–C).
2. *Bias reliability:* Registered split-half is moderate (CI spans .70); exploratory within-order centring shows order-inflated consistency, and present-only reliability is weak (**Fig. 1**, Supp. C–D).
3. *Speed advantage:* Faster alcoholic responding holds across order, outlier, display-intercept (with target position), median, and expanded-sample checks, plus higher accuracy (**Table 2**, Supp. C).
4. *Task structure:* Mirror orders invert the contrast via late-block speedup; display variance doubles the Target SE (**Table 2**, Supp. C).
5. *AUDIT slope:* Zero-order slopes hold across order, robust, outlier, and log-ratio checks, but CIs cross zero under covariates, expanded sampling, and medians, with stronger absent slopes (**Table 2**, Supp. C).
6. *Exclusions & outliers:* Filtering ran per beverage × presence cell (19 unscorable, 8 scorable excluded); one winsorised case met preregistered removal without shifting estimates (**Table 2**, Supp. B–C).
7. *Reproduction errors:* Dual reconstructions match ANOVA/OLS while correcting `AUDIT ≥ 8`, `.06%` vs `6.3%`, Table 3 `ΔR²`/adjusted $R^2$, swapped Coping/Conformity, absent $p = .011$, and complete-case Heywood ω (Supp. B/D).
8. *Scope & stakes:* Two bottle pairs, pooled engagement/disengagement, and questionnaire-first order (p. 16) cap inference; Discussion covers redesign; Social Impact pairs alcohol stakes with AI-reproduction limits.

**Exhibits:**
- **Table 1 (Methods):** Plain checks (*Block-order adjustment*, *Robust regression*, *Outlier restoration & medians*, *Preregistered simultaneous regression*, *Condition & bias split-half reliability*, *Display random-effects*, *Proportional log-ratio bias*, *Expanded accuracy sample*), threat, change, role (*Primary reanalysis*, *Sensitivity*, *Stress test*).
- **Fig. 1 (Results):** `reliability.png`—split-half reliabilities (4 conditions, bias index, exploratory within-order) vs .70 and .79.
- **Table 2 (Results):** Informative *Original vs Reanalysis* rows: Target contrast (order-adjusted, display random-effects, expanded sample) and AUDIT slope (order-adjusted, simultaneous, log-ratio β, medians, expanded sample); note stable checks in prose.
- **Supplement A–F:** A: registration, rules, scorecard, crosswalk; B: flow, tolerances, concordance; C: registered outputs, diagnostics, fallbacks; D: exploratory diagnostics, post-lock triage; E: ReviScope audit, excluded proposals, dissent; F: models, CRediT, runtime.

**Guardrails:** State dual Methods reconstructions (no scripts); reserve "detection" for present trials; separate condition-RT from bias reliability; keep two-pair scope explicit; define .70 (minimum) and .79 (abstract bound) before Results; label post-registration checks exploratory; never read zero-spanning CIs as absence.
