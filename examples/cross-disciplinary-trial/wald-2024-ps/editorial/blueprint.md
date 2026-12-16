# Selection & Exclusion Blueprint: Wald et al. (2024)

## 1. Central Inference
Early-career U.S. women officeholders ran for higher office less often than men, and in a vignette experiment self-expectations outweighed colleagues' expectations. Whether experience closes the gap, or self-expectations explain it for women specifically, remains uncertain under defensible alternative analyses.

**Counter-evidence:** No focal estimate changes sign; state clustering and joint testing only widen intervals. Yet the strictest state correction leaves even the early gap imprecise. No author coding error affected a focal result.

## 2. Already Known
The authors conceded the observational design, survivorship, and the hypothetical vignette (pp. 1289, 1302) and reported a marginal binary-choice interaction. New: the preregistered factorial mediation the article omitted (preregistration p. 2; article p. 1301).

## 3. Section Budgets
Target **~3,500 words**: Abstract ~190; Introduction ~280 (no results); Methods/Table 1 ~580; Computational Reproduction ~250 (**~830 ≤ 1,000**); Results/Table 2 ~1,500; Discussion ~480; Social Impact ~220.

## 4. Supplement-Only Exclusion List
- **Workflow:** orchestration, synthetic checks, runtimes, review call counts.
- **Non-events and bookkeeping:** failed-draw counts, unused fallbacks, the software workaround, implementation differences, match counts, rounding, translation and rebuild mechanics, House-only decomposition.
- **Scoring apparatus:** `0.5×`/`1.5×` thresholds (interpret intervals directly), verdict labels, internal IDs (`C1`, `T1-xx`, `B1`, `X-`/`PX-`, core/separate, outcome-blind, estimand/standing).

## 5. Argument Sketch (belief-impact order)
1. **Reproduction (Supp. B):** Published numbers reproduce from the authors' R code and an independent re-implementation. Disclose: Figure 3's Stata script translated to R; bootstrap intervals agree within simulation error; text dates the gap's closing from 5 years, data from 6.
2. **Mechanism (Figure 1, Table 2):** Did self-expectations outweigh colleagues' expectations? A direct test the article lacked confirms it for low-experience women versus everyone else; in the factorial model the pathway operates in both genders and their difference spans zero.
3. **Field gap and slope (Figure 2, Table 2):** Do they survive office mix and within-state dependence? Office-specific curves leave both slightly larger. Small-sample state clustering leaves estimates unchanged but every interval spans zero; milder variants and leave-one-candidate-out refits stay positive.
4. **Closure (Table 2):** On the probability scale the early gap persists in every model; yearly narrowing's interval includes zero under a spline, the first 20 years, or the even-year specification that failed for Akhtar and Seri (2026).
5. **Experimental moderation (Table 2):** A joint interval for the two preregistered outcomes just includes zero, estimate unchanged; the interaction is inconclusive among participants who chose before rating expectations.
6. **Unchanged (prose; Supp. C–D):** Free-response screening removed nobody; the pathway appears in either question order; an exploratory repair of the failed registered start-date rebuild leaves estimates slightly larger.
7. **Discussion:** Open with what this changes for the confidence account of the gap, not a results recap. Limits, once each: name linkage; candidacy versus nomination and survival; measured mediators; unauditable exclusions; no equivalence margin, so no parity claim; alternatives tested singly.
8. **Social Impact:** (a) Stakes: organisations acting on "experience closes the gap"; guard against locating the remedy in women's confidence or reading uncertainty as no gap. (b) AI responsibility: over-trust in automated verdicts; qualifications are not author error; reliance on released data; human sign-off.

## 6. Exhibits and Terms
- **Table 1:** nine rows, plain names above; roles *Primary reanalysis*/*Sensitivity analysis*; flag the flexible-curve check as informed by the earlier reanalysis.
- **Methods, one sentence each:** AI authorship and registration; the partial external paper-only review, with one suggestion possibly informed by the authors' repository excluded from planning.
- **Figures by first citation:** 1 `indirect-effects.png`; 2 `experience-slopes.png`.
- **Table 2 (eight rows, reported vs. reanalysis):** early gap and slope difference under small-sample state clustering; yearly narrowing under three flexible models; early gap under the least favourable; rating interaction under the joint interval; self-expectation pathway, pooled versus factorial.
- **Terms:** *early gap*, *slope difference*, *closure*; model versus probability scale; pooled versus factorial pathways (never subtract); estimate shifts versus wider uncertainty; *self-expectations*, not *self-confidence*; intentions, not candidacies; journal pagination.
