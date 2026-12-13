# Blueprint: Xiang, Dorst, and Gershman (2025)

## 1. Central Inference
Probability judgements show a small gambler's fallacy under asymmetric odds once colour preference cancels, alongside a larger choice fallacy. Equal-odds absence, sequence sensitivity, and a decision-stage origin remain unresolved under informed priors, consistent tests, and cohort confounds.

## 2. Original Contribution & Update
Xiang, Dorst, and Gershman (2025) released natively reproducible data and R code showing a choice fallacy, a U-shaped streak curve, and sampling-rule failures while noting elicitation and mapping limits. Separating colour preference (confirming van den Berg et al., 2026; Choi & DeKay, 2026) overturns 60/40 judgement absence and confirms 60/40 choices without eight-ball streaks; outcome-blind checks leave equal-odds absence and Exp 3 versus 1a inconclusive, while the 50% limit confirms sampling mismatch without isolating a decision-stage origin.

## 3. Section Budgets (~3,450 words; target 3,000–3,800)
Abstract ~190; Intro ~280; Methods/Table 1 ~540; Comp. Repro. ~230 *(combined ~770 ≤1,000)*; Results/Table 2/Figs. 1–2 ~1,530; Discussion ~460; Social Impact & Responsibility ~220.

## 4. Supplement-Only Exclusions (Forbidden in Main Text/Tables)
- Multi-agent memo synthesis, excluded proposals, synthetic-data checks, AI rosters, external-review tool-call/quarantine tallies or caps (Supp. A, E, F; disclose breach and quarantine in one Methods sentence).
- Non-triggered fallbacks, zero-count diagnostics, zero-bug declarations, runtime equivalence, target-table bookkeeping, concordance ledgers, sub-print rounding (Supp. B, C; note only exact native match, absent recruitment logs, one recode MCMC shift, Table 1 sign typo).
- Mechanical `0.5×`/`1.5×` thresholds (no SESOI), verdict strings, internal IDs, standing/blinding taxonomies, redundant/figure-duplicating Table 2 rows (Supp. A, C, D).

## 5. Argument Sketch, Exhibits & Terminology

### Argument Sketch (question, decisive evidence, exhibit)
1. **Reproduction:** Do values reproduce? Computable targets match natively; absent recruitment logs, minor recode MCMC shift, Table 1 sign typo (Supp. B).
2. **Exp 2a judgements:** Fallacy without colour preference? Averaging 60%/40% deviations removes compression, revealing decisive reversal, stronger on streaks ≥2 (prior-informed; Fig. 1, Table 2).
3. **Exp 2b choices:** Fallacy without maximising? Yes; maximising—not three eight-ball trials (exploratory removal barely shifts mean)—drives the 60%/40% split (Fig. 1, Table 2, Supp. D).
4. **Exp 3 vs. 1a:** Sensitive to sequence type? Bayesian *t* test is inconclusive; streak reweighting enlarges shift, exact shared sequences shrink it near zero amid cohort confounding (Table 2).
5. **Exp 1a judgements:** Evidence of absence? Rao–Hastie replication prior leaves null inconclusive alongside unreleased attention logs and unincentivised sliders (Table 2).
6. **Sampling reconstruction:** Does the family fit? Corrected 50% limit and replicated ties confirm mismatch across 11 eligible settings (flipping Exp 2's 40%/60% fit at *k*≥5); Monte Carlo tail noise fails Exp 2 *k*=5 (fresh seeds verify), while cohorts and unexamined mappings block decision-stage claims (Fig. 2, Supp. C–D).
7. **Exp 1b U-shape:** Non-monotonic curve? Two-lines slopes at streak 5 oppose in sign, with sparse upper-arm trials and knot-4 sensitivity (prior-informed; Table 2).
8. **Exp 1b/3 & format gap:** Exp 1b holds on median/streaks ≥2; Exp 3 median nears 50% with inconclusive streaks ≥2 (Table 2); exploratory format gaps are non-causal (Supp. D).

### Exhibit Plan
- **Table 1 (Methods):** Plain names (*Sampling-family multiverse*, *Informed replication prior*, *Colour-preference cancellation*, *Bayesian sequence-type contrast*, *Streak-mix reweighting*, *Exact median intervals*, *Two-lines U-shape test*, *Streaks-only sensitivity*), threat, change, role (flag prior-informed).
- **Figs. 1–2:** `colour-components.png` (Exp 2a/2b decomposition); `sampling-family.png` (mismatch BFs across *k*, marking failed Exp 2 *k*=5).
- **Table 2 (Results):** Shifted rows only—Exp 2a/2b colour-cancelled means/BFs, Exp 1a replication BF, Exp 3 vs. 1a Bayesian *t* test and reweighted/exact shifts, Exp 3 median vs. pseudomedian, streaks ≥2 shifts, Exp 1b two-lines slopes.
- **Supplement A–F:** A: registration, rules, scorecard, crosswalk; B: sample flow, concordance; C: check outputs, fallbacks, specs; D: exploratory diagnostics, triage; E: external-review audit, routing, dissent; F: AI models, CRediT, runtime.

### Terminology Guardrails
Distinguish *reversal* vs. *colour preference*; *pseudomedian* vs. *literal median*; *50% limit* vs. *ground-truth cutoff*; *sampling mismatch* vs. *decision-stage origin*; *outcome-blind* vs. *prior-informed* vs. *exploratory*; label Bayes factors consistently (`BF01` absence, `BF10` presence/mismatch).
