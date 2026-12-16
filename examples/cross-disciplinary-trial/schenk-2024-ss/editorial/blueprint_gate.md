# Blueprint Gate (5B): Schenk, Müller & Keiser (2024)

Checked against `rubrics/style_and_editorial.md` Parts 1–3, `results/verdicts.json`, `review/verdicts.md`, `intake/paper.pdf` and the two saved figures. `review/editorial/blueprint.md` was edited directly.

## Limits

| Requirement | Before | After |
|---|---|---|
| Blueprint length (≤ 650 words, `wc -w`) | 648 | 648 |
| Central inference (≤ 40 words, no numbers) | 40 | 40 |
| Main-text budget (≤ 3,800) | ~3,660 | ~3,630 |
| Methods + Computational Reproduction (≤ 1,000) | 840 | 860 |
| Argument bullets (8–12) | 9 | 9 |

Computational Reproduction rose from ~220 to ~260 words so that it can carry the count discrepancy and both analysis errors. Methods fell to ~600 and Results to ~1,600.

## Selection and flow

- **Merged checks that answer one question.** The ranking-under-clustering bullet and the "ordinal and hygiene" bullet are now one question: is the ranking effect for AI secure? The ranking-consistency bullet moved into the absence-claims bullet, since both concern effects reported as absent or equal.
- **Kept Results ordered by how far each finding should move a reader.** Ranking for AI, then the absence claims, then the two findings on performance (the human advantage under bias; who acts versus how), then the confirmation that the human advantage is robust.
- **Added three missing section plans.** The Introduction bullet bars a results recap. The Discussion bullet opens with interpretation. Social Impact had a budget and no plan; it now names both the substantive misreadings and the risks of an automated reproduction.
- **Cut the "Original Contribution & Update" paragraph.** It repeated the central inference and the argument sketch. One instruction survives under Terminology: the update concerns certainty and scope, not direction.
- **Table 2 trimmed to informative rows.** Removed the careless-respondent row (0.21 against 0.20, the same conclusion) and the ordinal row. Limited the first-exposure comparison to one first-vignette row. Of seven ordering gaps, kept the three that overturn a printed ordering, the smallest performance-minus-ranking gap and the combined gap. Rows that Figure 1 already shows are excluded.
- **Table 1 keeps eight rows**, one per registered reanalysis, with plain names.

## Pipeline vocabulary

- Replaced in the sketch and exhibit plan: "Native R", "recode", "crossed profile/deck intercepts", "hygiene checks", "flawed imputed controls", "diagnostic marginal effect", "eight cells", "ML refits erase the invalid REML AIC gap", "first-exposure isolation", "no-control observed-data model", "speeder/straightliner screen", "fixed-text versus stimulus-generalised inference".
- Exclusion list regrouped into workflow, non-events and bookkeeping, mechanical scoring, and vocabulary. Added `Core/Sensitivity`, `native`, `recode`, `verification layers`, `sample-flow bridge`, the half-estimate benchmark and the ±0.20 descriptive lines.
- Table 1 roles are *Primary reanalysis* (the three reanalyses that estimate the same quantity as the original) or *Sensitivity*.

## Substantive fairness

- **Central inference matches the verdicts.** The human-versus-AI claim and the AI ranking claim are both qualified, and the two absence claims are untested. The inference states each without claiming the ranking effect is absent.
- **Counter-evidence added for the ranking claim.** The estimate barely moves (0.200 to 0.188), the respondent-only model is equally defensible, and the effect stays positive without controls or careless respondents. The blueprint now says the effect is secure for the fielded texts and uncertain beyond them.
- **Counter-evidence added for the absence claims.** The program-minus-AI difference is small with a narrow interval. Only the AI-only naming intervals admit effects as large as the ranking effect.
- **"Inconsequential text typo" corrected.** The source of 3,648 against 3,468 judgements is unresolved, so the blueprint no longer asserts a cause.
- **Ordinal model.** It missed its pre-registered convergence tolerance. The earlier draft leaned on its "similar" estimate and placed it in Table 2; the estimate now stays in Supplement C and the main text reports the check as uninformative.
- **Analysis errors.** Row-wise imputation of respondent controls (no effect on estimates) and the AIC comparison across REML fits (the printed advantage disappears) are both planned for Computational Reproduction with page locators.
- **Nothing to disclose on access or coverage.** The reproduction ran the authors' R code unchanged on the full open data, and no external-review breach is recorded. The external review was incomplete; Supplement E must say so and the main text must not describe it as complete.
- **Human advantage.** Positive in all eight performance combinations and falling from about 1.8 to 0.5 rating points under bias, as in the saved results. The bundled vignette wording stays as the main Discussion limit.

## For the 5C writer

- No required analytical result is missing.
- Ranking the three reanalyses as *Primary* follows the registered plan; the writer should not relabel them.

BLUEPRINT: PASS
