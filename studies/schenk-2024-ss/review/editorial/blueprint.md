# Blueprint: Schenk et al. (2024)

## 1. Central Inference
Respondents rated a named human as more acceptable than an unsupervised AI under every model, though far less so when agents were biased. The ranking benefit for AI is uncertain beyond the fielded vignettes, and reported null effects remain unestablished.

## 2. Section Budgets
Abstract ~190; Introduction ~280; Methods + Table 1 ~600; Computational Reproduction ~260 *(860 ≤ 1,000)*; Results + Table 2 ~1,600; Discussion ~480; Social Impact ~220. **Total ~3,630.**

## 3. Supplement-Only Exclusion List
- **Workflow:** planning memos, synthetic-data checks, blinding audit, tool-call tallies (A, E, F); E states the external review was incomplete.
- **Non-events, bookkeeping:** untriggered fallbacks, full concordance, sub-print rounding, sample-flow tables (B, C).
- **Mechanical scoring:** half-estimate and `1.5×` width benchmarks, ±0.20 lines, verdict labels (A, C).
- **Vocabulary:** internal IDs (`C1`, `T1-xx`, `B1`, `X-xx`) and labels (`core`, `Core/Sensitivity`, `outcome-blind`, `same-estimand`, `anchor`, `native`, `recode`, `cells`, `verification layers`, `sample-flow bridge`); crosswalk in A.

## 4. Argument Sketch
1. **Introduction.** Status claims and several "no effect" statements rest on one unreplicated, uncritiqued vignette experiment. Scope preview; no results.
2. **Reproduction.** Unchanged author code and full data reproduce 26 of 27 focal values; Methods prints 3,648 judgements, data and Table 3 hold 3,468 (unresolved; estimates unaffected). Independent re-implementation agrees (Supp B, D). Two analysis errors, with page locators: respondent controls imputed per vignette row (immaterial); AIC compared across REML fits (bullet 4).
3. **AI ranking effect secure?** Estimate barely moves; intervals include zero once shared vignette texts are modelled. Both models are defensible: secure for the fielded texts, uncertain for vignettes like them. Still positive without controls or careless respondents. Ordinal model missed its pre-registered convergence tolerance: uninformative, estimate in Supp C (**Figure 1**).
4. **Absences established?** No: non-significance plus a whole-model power statement cannot show a contrast is negligible; no defensible margin exists. Program–AI difference: small, narrow interval. AI-only naming intervals admit effects as large as the ranking effect. Equal ranking effects across agents: printed AIC advantage vanishes under maximum likelihood; no difference detected, equality not shown (**Table 2**, Supp C).
5. **Human advantage irrespective of performance?** In sign only: bias is penalised more in humans, so the gap stays positive in all eight combinations but shrinks from 1.8 to 0.5 (**Figure 2**).
6. **Who versus how?** Joint tests cannot rank the human advantage above outcome, bias, or twice transparency; for AI, performance outweighs ranking; combined performance outweighs combined status (**Table 2**).
7. **Human advantage robust?** 1.1–1.2 rating points with shared vignette texts and decks modelled, controls dropped, or first vignettes only (**Figure 1**, **Table 2**).
8. **Discussion.** Interpretation first, no recap: a robust but conduct-dependent preference for human over unsupervised machine decision-makers; weaker support for prestige transferring to AI. Limits: only machine vignettes say "without human supervision", humans carry title and surname; no manipulation checks; authors' caveats; released-data dependence.
9. **Social Impact.** (a) Organisations and regulators could wrongly infer that prestige legitimises AI, naming is harmless, or people reject AI whatever its conduct. (b) Automated reproduction: over-trusted verdicts, errors misread as misconduct, dependence on released data and pre-set rules, human sign-off.

**Exhibits**
- **Table 1 (Methods):** *Shared vignette texts and decks*; *Respondent controls removed*; *Ordinal model*; *Intervals for claimed absences*; *Effects varying by agent*; *First vignette only*; *Careless respondents excluded*; *Joint tests of effect ordering*. Role: *Primary reanalysis* (first three) or *Sensitivity*.
- **Figures 1–2:** `dependence.png`, `performance.png`.
- **Table 2 (rating points, 95% CIs; no figure duplicates):** authors' versus shared-texts model for program minus AI, male minus female name, names minus serial number; first-vignette human minus AI; three human-advantage ordering gaps, smallest performance-minus-ranking gap, combined performance minus status. Rest: Supp C.

**Terminology:** *acceptability of using an agent*, not moral standing; *ranking* (manipulated) versus *status* (interpretation); *named human versus unsupervised AI*, not agent type; *not established*, never *no effect*; *these vignette texts* versus *vignettes like them*. Title: update is certainty and scope, not direction.
