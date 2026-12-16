# Blueprint Gate (5B): Wald et al. (2024)

## Decisions to review
- **Figures renumbered by first citation.** Results keep the belief-impact order of `review/verdicts.md`, so the mediation figure (`indirect-effects.png`) is cited first and becomes Figure 1; `experience-slopes.png` becomes Figure 2. The 5A sketch cited "Fig. 2" before "Fig. 1".
- **Possible external-review exposure is now a required Methods sentence**, not an optional clause. One suggestion (post-lock candidate `PX-01`) may have been informed by the authors' OSF repository and concerns the factorial mediation, the second-ranked finding. The registered check was planned independently; tallies stay in Supplement E.

## Length and selection
- Blueprint: 650 words (limit 650). Central inference: 39 words, no numbers.
- Budgets: 3,500 words in total (limit 3,800); Methods plus Computational Reproduction 830 (limit 1,000). Results cut from 1,650 to 1,500 because findings were merged; Computational Reproduction raised from 240 to 250 to sit inside the rubric range.
- Nine sketch bullets became eight. The pathway contrast and factorial mediation now form one mechanism question. Office-specific curves and state clustering now form one question about the field gap and slope. Screening, start dates, and question order form one short "unchanged" paragraph.
- Removed the 5A "Original Contribution" paragraph, which listed every result a second time. A short "Already Known" note replaces it.
- Removed the Supplement A–F inventory; rubric §2.4 already defines it.
- Demoted the House-only decomposition of Table S4 to the supplement.
- Table 2 is fixed at eight rows: early gap and slope difference under small-sample state clustering (2); yearly narrowing under spline, first 20 years, and even-year fixed effects (3); early gap under the least favourable flexible model (1); rating interaction under the joint interval (1); self-expectation pathway, pooled versus factorial gender difference (1). Dropped: office-specific rows (Figure 2 shows them), the choice-first interaction and gender-specific paths (prose), and the pathway-difference row (Figure 1).

## Vocabulary
Replaced in the sketch, concept names, and table plans: "natively", "recode", "focal targets", "249/250" and "96/96", "CR2/Satterthwaite collapses df", "[prior-informed]", "role", "blinded screening", "retrospective tickets", "post-lock triage", "250-target ledger". Internal IDs and scoring labels now appear only on the exclusion list.

## Fairness against `results/verdicts.json` and `review/verdicts.md`
- The central inference matches the three qualified claims. A new counter-evidence line states both directions: no focal estimate changes sign and state clustering and joint testing only widen intervals, yet the strictest state correction leaves even the early gap imprecise. The 5A text presented the early gap as unconditional.
- Translation is disclosed (the Stata script for Figure 3). Coverage is full. No author coding error affects a focal result, and the blueprint says so. The one reporting discrepancy (5 versus 6 years) is disclosed as inconsequential.
- Bootstrap targets matched within tolerance with the original seed unknown, so the writer must not call them exact.
- The claim that factorial mediation was omitted is supported: preregistration p. 2 plans it, the article reports only the pooled contrast (p. 1301), and the original supplement contains no mediation analysis.
- The registered start-date rebuild failed; its repair is labelled exploratory.
- Social Impact now plans both substantive stakes and AI-reproduction responsibility. The 5A text planned only the latter.

## Notes for the writer (cut from the blueprint for space)
- Introduction: Akhtar and Seri (2026) found the Study 1 interaction in 15 of 16 specifications.
- Mechanism prose: give the separate self-expectation pathways for men and women once; they explain why the gender difference is uncertain.
- The authors already reported the binary-choice interaction as marginal (p = .064); the joint interval is the new element.

BLUEPRINT: PASS
