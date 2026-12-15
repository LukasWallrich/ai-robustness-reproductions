# Selection & Exclusion Blueprint: Kiss & Linnell (2024)

## 1. Central Inference
Among habitual listeners performing a monotonous vigilance task, self-selected music reliably lifts mood and alertness and curbs mind-wandering. Once participant-level variation is modelled, however, faster reaction times, heightened external distraction, and causal mediation remain unestablished.

## 2. Original Contribution & Precise Update
Kiss and Linnell (2024) extended laboratory vigilance studies to two at-home crossover experiments (vs silence and office noise), releasing trial workbooks and testing mood-and-arousal mediation. Reanalysis confirms mood, alertness, and mind-wandering gains in both experiments, noise-setting task-focus gains, and most mood-first indirect paths (with cross-lagged ratings favouring mood before alertness). Random slopes and clustered resampling leave reaction-time (RT) speedups, external distraction, quiet-setting task-focus, and four indirect effects uncertain, while RT tails, concurrent ratings, and missing code limit causal and computational conclusions.

## 3. Budgets (3,720 words; Methods + Repro = 950)
Abstract 190; Intro 280; Methods (incl. Table 1) 600; Repro 350; Results (incl. Table 2) 1,600; Discussion 480; Social Impact & Responsibility 220.

## 4. Supplement-Only Exclusions (Forbidden in Main Prose & Tables)
- Multi-agent memo synthesis, culling, dissent, synthetic checks (Supp. A, E, F).
- ReviScope tool-call/quarantine tallies and OSF listing logs (disclose non-data-downloading access in ≤ 1 sentence; Supp. E).
- Non-triggered fallbacks, zero-count categories (invalid draws, bugs, restricted targets), target-table bookkeeping, concordance arithmetic, tolerance splits, sub-print rounding (Supp. B, C).
- Arbitrary `0.5×`/`1.5×` thresholds (no SESOI) and verdict labels; interpret intervals directly (Supp. A, C).
- Internal IDs (`C1`–`C4`, `SC1`–`SC7`, `T1-01`–`T1-09`, `T2-01`–`T2-02`, `B1`–`B7`, `X-`/`PX-`), scoring taxonomies (`Core`, `outcome-blind`, `same-estimand`), redundant Table 2 rows (crosswalk: Supp. A).

## 5. Argument Sketch, Exhibits & Terminology
**Argument sketch (question → evidence → exhibit):**
1. *Code-free replay?* Dual recodes match most mediation products but diverge on binary link, Gaussian df, RT exclusions (333 vs 1,084 printed), Exp 1 task-focus mediation, and Exp 1's alertness–RT sign conflict; retrospective refits isolate binary splits to Gaussian vs logit (*Repro; Supp. B, D*).
2. *RT & low-alertness distraction?* Random slopes widen RT intervals 4–5× across zero (one deletion flips Exp 1) and leave distraction uncertain; Exp 1's intercept-only RT gap sits in >5 s pauses and vanishes on speed; extra distraction peaks at midpoint alertness (*Fig. 1, Table 2*).
3. *Confirmed shifts?* Mood, alertness, and lower mind-wandering hold in both experiments under random slopes, period adjustment, and jackknifes (*Fig. 1*).
4. *Task-focus & carryover?* Exp 2 holds under random slopes; Exp 1 crosses zero; balanced sequences absorb Period-2 slowing, yet negative first-period task-focus (excluding Exp 2's crossover) flags carryover/withdrawal (*Fig. 1, Table 2; Supp. C*).
5. *Simple mediation?* Clustered resampling widens intervals ~3× (4/12 uncertain); task-focus-vs-wandering and most Exp 2 paths survive within-person splitting and categorical ratings (*Fig. 2*).
6. *Serial order?* Five of six mood-first paths survive clustering (6/6 within-person); paired contrasts and cross-lagged ratings favour mood-before-alertness; reverse-order absence is untestable (five unprinted; Exp 1 inverted sign) (*Fig. 2, Table 2*).
7. *Causal timing?* Only 3/12 forward lags exclude zero; reverse task-focus→alertness lags exclude zero in both experiments; retrospective RT decomposition yields wide direct intervals (*Table 2; Supp. C, D*).
8. *Scope:* Enduring gains apply to habitual listeners under unverified playback, concurrent ratings, and post-treatment subsetting (*Discussion, Social Impact*).

**Exhibits:**
- **Table 1 (Methods; name, threat, change, role—*Primary correction*/*Sensitivity*/*Diagnostic*):** *Random music slopes*; *Fixed period term*; *Participant-cluster bootstrap*; *Within-person mediation split*; *Categorical mediators*; *Order contrasts & lagged paths*; *RT tail/trial/speed transforms*; *Joint distraction & low alertness*; *First-period contrast*.
- **Figs. 1–2:** Main (`music-effects.png`) and indirect (`indirect-effects.png`) effects.
- **Table 2 (Results, shifts only):** RT transforms, first-period task-focus/distraction, paired order contrasts, cross-lagged asymmetry, reverse task-focus→alertness lags.
- **Supp. A–F:** A lock/rules/scorecard/crosswalk; B flow/concordance; C 9-check tables/diagnostics/fallbacks; D retrospective/triage; E audit/not-run/dissent; F models/CRediT/runtime.

**Terminology:** Use *self-rated alertness* (note *arousal* once); separate *Gaussian*/*logit* fits; call wide intervals *uncertain* (never absence); call mediation *statistical indirect effects* (probe order reverses causal chain); note *external distraction* may include music; orient exhibits positively.
