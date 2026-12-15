# Selection & Exclusion Blueprint: Wald et al. (2024)

## 1. Central Inference
Early-career U.S. female officeholders ran for higher office less often than men, and self-confidence outweighed colleagues' expectations in the pooled experimental contrast. Yet state clustering, flexible curves, joint testing, and factorial mediation leave gap closure and gender-specific mediation uncertain.

## 2. Original Contribution & Precise Update
Wald, Abraham, Pike, and Galinsky (2024) paired a 96-year U.S. officeholder panel (Study 1) with a vignette experiment (Study 2), documenting an early-career candidacy gap while noting observational, survivorship, and vignette limits (pp. 1289, 1292, 1302). Focal statistics reproduce natively (249/250 exact), confirming office-specific slopes and the pooled pathway contrast, whereas state clustering makes Study 1 indeterminate, flexible curves weaken narrowing, joint testing shifts Study 2's rating interaction across zero, and factorial mediation leaves gender-specific mediation uncertain.

## 3. Indicative Section Budgets
Target **~3,640 words** (excl. Statements/References): Abstract ~190; Intro ~280; Methods/Table 1 ~580; Comp Repro ~240 (**~820 ≤ 1,000**); Results/Table 2 ~1,650; Discussion ~480; Social Impact ~220.

## 4. Supplement-Only Exclusion List
Supplement A–F only (forbidden in main prose/tables):
- **Workflow & review:** multi-agent choreography, synthetic checks, runtimes/parallelism, ReviScope tool-call/quarantine tallies (773 calls, 50 stages, caps; optional one-clause note on one excluded ambiguous suggestion).
- **Non-events & bookkeeping:** zero failed bootstraps, unused fallbacks, coder hashes/kappa, non-focal code quirks, `marginaleffects` workaround, tag/bootstrap reconciliation, 250-target arithmetic, sub-print rounding, Stata Hessian check, NBSP rebuild mechanics.
- **Thresholds, IDs & redundancy:** arbitrary `0.5×`/`1.5×` rules (no SESOI; interpret CIs directly), internal IDs/taxonomies (`C1`–`C3`, `T1-xx`, `T2-xx`, `B1`–`B11`, `X-`/`PX-`, `Core`/`Separate`, verdicts), identical Table 2 rows.

## 5. Argument Sketch, Exhibits & Terminology

### Argument Sketch (by belief impact)
1. **Reproduction:** Do values reproduce? Native R, translated Stata Figure 3 code, and recode match 96/96 focal targets (249/250; Figure 2 prose: 5 vs. 6; Supp. B/D).
2. **Mediation contrast:** Did self-expectations outweigh colleagues'? Direct testing confirms a positive pooled contrast across interval/scale variants (Fig. 2, Table 2).
3. **Factorial mediation:** Is mediation gender-specific? Unreported preregistered factorial fits show self-expectations mediate experience for both genders; moderated mediation and contrast span zero (Fig. 2, Table 2).
4. **State clustering:** Does Study 1 survive state dependence? CR2/Satterthwaite collapses df (1.17–2.50), widening focal CIs across zero; asymptotic state, two-way, and leave-one-runner-out checks hold (Fig. 1, Table 2).
5. **Flexible probability curves:** Does narrowing survive relaxing the quadratic? Years 1–5 gaps hold under spline, ≤20-year, and even-year FE models (extending Akhtar & Seri, 2026); slopes cross zero (Table 2).
6. **Office-specific curves:** Does office mix confound slopes? Office-specific curves strengthen Study 1's gap/slopes; House-only fits trace Table S4's null to House restriction, not race (Fig. 1, Table 2).
7. **Joint testing:** Does Study 2 survive both outcomes? Simultaneous 95% intervals shift the rating interaction across zero (Table 2).
8. **Screening, start dates, order:** Blinded screening dropped zero responses; exploratory repaired service-start checks uphold Study 1; expectations-first mediation holds, choice-first moderation is inconclusive (prose, Supp. C/D).
9. **Limits:** Name linkage, nomination/survival conflation, observational mediation, redacted logs, absent equivalence margins, and AI oversight bound claims (Discussion/Social Impact).

### Exhibits & Terminology
- **Table 1:** Plain-English names (*Office-specific curves*, *State clustering*, *Probability gap & flexible curves* [prior-informed], *Service-start boundary*, *Blinded screening*, *Joint two-measure inference*, *Direct pathway contrast*, *Factorial moderated mediation*, *Order split*) with threat, change, role.
- **Figures 1–2:** `experience-slopes.png` (Study 1 slopes); `indirect-effects.png` (Study 2 pooled vs. factorial mediation, pp).
- **Table 2:** Informative Original vs. Reanalysis rows by unit (Study 1 cloglog/probability; Study 2 simultaneous/choice-first interactions; pooled vs. factorial mediation incl. gender paths); omit identical screening/rebuild rows.
- **Supplement A–F:** **A** registration, scorecard, ID crosswalk; **B** flows, tolerances, Stata-R map, 250-target ledger; **C** specs, diagnostics, fallbacks; **D** retrospective tickets, post-lock triage; **E** ReviScope audit, considered-not-run, dissent; **F** models, CRediT, runtime.
- **Terminology:** Separate *early gap*, *slope*, *closure* (cloglog vs. probability; no margin proves parity), *pooled* vs. *factorial mediation*, *precision/threshold* vs. *estimate shifts*, *vignette intentions* vs. *candidacies*; note journal/PDF pagination once.
