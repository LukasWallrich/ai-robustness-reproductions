# Blueprint: Xiang et al. (2025)

## 1. Central Inference
With unequal odds, probability judgements show a small gambler's fallacy once stable colour preference is separated out, so the bias is not confined to choices. Its absence at equal odds and its decision-stage origin remain unresolved.

**Counter-evidence:** default-prior tests favour no fallacy at equal odds and in Experiment 2a's 40% colour alone; no sampling rule reproduces choices; colour averaging follows published critiques and changes the question if the claim concerns per-colour calibration.

## 2. Budgets (~3,450 words, tables included)
Abstract 190; Introduction 280; Methods 540; Computational Reproduction 250 (together 790); Results 1,510; Discussion 460; Social Impact 220.

## 3. Supplement Only
- **AI workflow:** memos, unrun proposals, synthetic-data tests, model rosters, external-review tallies (A, E, F).
- **Bookkeeping and scoring:** unused fallbacks, zero-count diagnostics, runtime, full concordance, sub-print rounding, 0.5×/1.5× benchmarks, verdict labels, internal identifiers, simulation-precision arithmetic (A–C).
- **Low-yield results:** cross-cohort format gap; streak-restricted estimates; Experiment 1b/2b medians; trial-level corroborations (C, D).

## 4. Argument Sketch
1. **Introduction.** Belief or choice bias? Three commentaries motivate a reproduction; scope in two sentences; no results.
2. **Methods.** Design, measures, authors' caveats (p. 12); AI authorship and registration briefly. One plain sentence: the paper-only external AI review retrieved released code and data, so its suggestions were used only after registration, as exploratory.
3. **Computational Reproduction.** Authors' R code ran unmodified; all computable values matched as printed. Partial coverage: three recruitment counts uncheckable without logs. One sign typo in its Table 1.
4. **Experiment 2: fallacy without colour preference?** Averaging across both colours cancels stable preference: a small fallacy in judgements (overturning "no consistent fallacy"), a larger one in choices (confirmed). Maximising, not eight-ball streaks (exploratory), explains the choice asymmetry. Credit van den Berg et al. (2026); Choi and DeKay (2026). Figure 1, Table 2.
5. **Experiment 1a: is absence established?** A prior centred on Rao and Hastie's effect makes moderate evidence for absence inconclusive; neither shows a fallacy. Unreleased attention records and unincentivised sliders limit both. Table 2.
6. **Experiment 3: sensitivity to designed sequences?** The effect reproduces, but its sample median sits near 50%. Its contrast with Experiment 1a is inconclusive under the paper's own Bayesian test: streak matching enlarges it, identical sequences shrink it towards zero, cohorts differ. Table 2.
7. **Can choices be rebuilt from judgements?** Not under any sampling setting. Correcting the infinite-sample limit to a 50% cutoff (not the paper's ground-truth cutoff, p. 4) reverses which Experiment 2 colour misfits. One setting, with only moderate misfit, narrowly missed the registered simulation-precision check, leaving the registered conclusion formally unresolved. Misfit across separate cohorts cannot locate the bias at the decision stage. Figure 2.
8. **Experiment 1b: fallacy and U-shape?** Both hold; two-lines slopes oppose in sign, though the rising arm is sparse and breakpoint-sensitive. Prose only. Close on streaks of two or more: estimates grow, yet Experiments 1a and 3 stay inconclusive.
9. **Discussion.** Open with interpretation: a judgement fallacy at unequal odds keeps belief-based theories in play; "decision stage only" is unestablished, not refuted. Then limits of original and reanalysis.
10. **Social Impact.** Stakes: theorists and debiasing designers assuming unbiased probability beliefs; errors are not misconduct. AI responsibility: rule-bound verdicts, the reviewer breach, reliance on released materials, pending human sign-off.

## 5. Exhibits
- **Table 1.** *Primary*: sampling settings; informed prior; colour averaging†; Bayesian Experiment 3 contrast. *Sensitivity*: streak matching; sample median†; two-lines test†; longer streaks†. († critique-informed.)
- **Figures 1–2:** Experiment 2 components; misfit by sampling setting.
- **Table 2** (six rows): Experiment 2a judgements; 2b choices; 1a evidence for absence; Experiment 3 contrast (*p* vs. Bayes factor) and shift (raw vs. streak-matched); Experiment 3 pseudomedian vs. sample median.

## 6. Terminology
Negative = below base rate. Distinguish *fallacy component* vs. *colour preference*; *pseudomedian* vs. *sample median*; *50% cutoff* vs. *ground-truth cutoff*; *registered*, *critique-informed*, *exploratory*. Label Bayes factors (BF01 absence; BF10 fallacy or misfit).
