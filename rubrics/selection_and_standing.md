# Rubric 1: Check Selection, Standing and Plan Discipline (v1.0)

## 1. Start from the claim

Trace every candidate along one chain: `claim → estimand and construct → identifying and design assumptions → statistical and measurement assumptions → decisions made in the code`. A check earns a place only by testing a consequential link where the original analysis used real discretion or relied on a contestable assumption. If the measure or manipulation does not match the construct the claim names, carry that limit into the plan; do not invent a model to repair it.

Audit threats across **three levels** before narrowing:

1. **Data processing:** raw-to-analytic cleaning, inclusion and exclusion cutoffs, participant or cluster leverage and outliers, missingness and attrition, variable and scale construction, bounded or floor/ceiling distributions, and weighting.
2. **Analytical good practice:** dependence and clustering, estimator, likelihood and functional form, priors and regularisation, variance and degrees-of-freedom estimators, multiplicity, convergence and resampling or simulation adequacy, and code-versus-Methods discrepancies.
3. **Alignment of test and theory:** construct-to-operationalisation fit, test-to-claim logic (absence/equivalence, conjunction, interaction, moderation, subgroup heterogeneity), causal identification (order, period, carryover, comparator), theoretical mechanism or mediation, and effect-size scale and scope of generalisation.

These three levels are a **coverage audit, not a proposal quota**. Do not invent weak checks to fill a level; record when a level has no testable consequential threat, or when the threat is untestable from the released files and belongs in `unresolved_threats`.

## 2. Two screens

1. **Flip test.** If the check went against the claim, would a knowledgeable sceptic change their belief in it? If not, cut it.
2. **Degree-of-freedom / vulnerable-assumption test.** Did the original analysis exercise discretion, or rely on a vulnerable assumption, at this point? If not, cut it. Implicit modelling and data-quality assumptions count as vulnerable assumptions when the schema, design, code or paper shows the condition under which they could bite (for example, few clusters, a large floor or ceiling share, observed subgroup moderation, or unscreened response-quality/coherence risks), even when the paper states no explicit rule — do not cut a check solely because the original authors omitted a rule (keeping any filter that conditions on post-treatment variables `diagnostic` or `changed_estimand` rather than a core `correction`).

**Often consequential:** ignored dependence (clusters, repeated measures, items, series); period, order or carryover effects; a difference in significance presented as a significant difference; within-unit and between-unit variation mixed; mediation without identification; discretionary exclusions, completion cutoffs and differential attrition; influential clusters or observations in small samples; conditioning on post-treatment variables; floors, ceilings and bounded scales where they distort inference; prior sensitivity of Bayes factors; outcome construction, dichotomisation and unexplained departures from a preregistration; multiplicity where the claim depends on one of several results.

**Usually theatre unless the paper gives a specific reason:** HC variants in large unclustered samples; logit versus probit; winsorising without extreme values or leverage; standalone normality or VIF tests; dropping an arbitrary covariate from a balanced randomised trial; undirected multiverses. A targeted multiverse of at most 64 equally defensible specifications counts as one check, with its specification-level rule locked.

A departure from a preregistration makes a check eligible; the check is a `correction` only if the departure is also invalid or clearly inferior on its merits.

## 3. Standing and estimand relation

| Standing | Meaning | If it does not hold |
|---|---|---|
| `correction` | The original choice is invalid or clearly inferior for this claim, by proof or cited methodological consensus that covers this design | Not supported |
| `equally_defensible` | Competent analysts could choose either; no decisive winner | Fragile |
| `stress_test` | A deliberately harsh bound | Never changes the claim label |

Standing is argued, not inferred from how the result might look. Where the argument is incomplete, the check is `equally_defensible`. **One equally defensible check per assumption and claim** may be core; variants of the same choice belong in one check's cells or in `considered_not_run`.

| Estimand relation | Meaning |
|---|---|
| `same_estimand` | Same population, contrast and scale, or a scale with a stated exact mapping. Only these are core. |
| `changed_estimand` | Different population, weighting, time window or scale. Reported beside the claim; never called a contradiction. |
| `diagnostic` | Isolates a mechanism, anomaly or assumption. Reported separately. |

**Blinding status (`outcome_blind` vs. `prior_informed`).** In default scientific mode (`blind_to_prior: false`), published critiques and reanalyses compiled in `intake/prior_knowledge.md` during Step 1 (and `prior-informed` candidates from the external paper-only review) may inform pre-lock checks. Any such check must declare `"blinding": "prior_informed"` (and include `"prior_knowledge"` in `origin` when derived from `intake/prior_knowledge.md`). A `prior_informed` check with `standing: "correction"` may have `role: "core"`, because a verifiable methodological defect remains a defect regardless of who found it, and the claim's `scope` sentence and origin tables explicitly disclose that the core check is not outcome-blind to prior published results. By contrast, a `prior_informed` check with `standing: "equally_defensible"` must have `role: "separate"` so that a prior critic's data-peeking cannot downgrade an outcome-blind claim verdict to `Fragile`. Benchmark runs (`init_study.py --blind-to-prior`) withhold both `intake/prior_knowledge.md` and `prior_informed` external candidates mechanically until after the lock.

## 4. Plan discipline

- **Full effective specification.** Compare before and after, including defaults, contrasts, standardisation, degrees of freedom, nuisance terms and priors. Record changes that cannot be separated from the declared one.
- **Anchor, translation & Methods-only recodes.** Every check refits the original specification in the same code on the same data. The comparison is with that rerun, not with the printed number. Where the original release was written in unavailable software (e.g., Stata `.do`, SAS, SPSS, MATLAB), the anchor is the faithful line-by-line translation into the pinned R/Python runtime (`anchor_mode: "translated"`), keeping every sample filter, weighting, clustering and coding decision from `original/` intact. Where careful verification confirms no original analysis code was released (`original_lang: "none"`, `anchor_mode: "methods_recode"`), the anchor is the primary independent clean-room reconstruction of the paper's Methods specification on the open data (cross-checked against a second independent recode in Step 3B).
- **Margins.** Say where each comes from. A margin stated in the paper or sourced externally is fixed. A margin estimated from the same sample is a descriptive benchmark: it supports a sentence about this sample's estimate and nothing about equivalence or absence, unless the joint uncertainty of both estimates is in the contrast. An equivalence claim needs a fixed margin. With no defensible margin, use the benchmark and say so.
- **Absence claims.** An interval that includes zero, or a Bayes factor near one, is not evidence of no effect. Test consequential absence claims (including documented secondary absence claims where central to the paper's narrative) **only** against an informed SESOI (smallest effect size of interest) or a Bayes factor with a defended prior. Cited field-specific benchmarks (e.g., established small-effect or practically meaningful benchmarks in the subfield) are acceptable when explicitly justified for the construct and scale; never invent an arbitrary margin. When no informed SESOI or prior can be defended, leave the absence claim untested and state why.
- **Coverage & partial releases.** Each focal claim has `availability` (`"open"`, `"partial"`, or `"restricted"`). An open claim has at least one core check, or `untested_reason`. A restricted-data claim (`availability: "restricted"`) has no core check and states `untested_reason` citing the data exemption (reading `Untested`). A partially covered claim (`availability: "partial"`) lists the restricted/unreleased component in `unresolved_threats` (ruling out `Robust`), or is split into open and restricted sub-claims (`C1-A`, `C1-B`) before the lock. A necessary test that the released data cannot support goes in `unresolved_threats`.
- **Shared assumptions.** Note where one check keeps an assumption that another challenges, and state the conditional scope.
- **Cross-checks.** A second route to the same number must not share the approximation at risk.
- **Gates and fallbacks.** Lock seeds, iterations, convergence gates (default for MCMC: R-hat ≤ 1.01, bulk and tail ESS ≥ 400, no divergences) and any fallback with its exact trigger. The trigger is a locked gate failing on a completed fit.
- **Interruption.** An interruption never triggers a statistical fallback. Record `execution_status: pending` and resume or rerun the same specification. A numerically equivalent backend may replace another only if the plan locks it. If the specification still cannot run, the study is incomplete.
- **Time.** Expected duration is for scheduling only. A plan may not stop, drop or reinterpret evidence because of elapsed time.
- **Optional checks.** A check is optional only if omitting it could not change the interpretation.
- **Data not analysed by the paper.** Deposited but unreported outcomes or samples are eligible only as separate checks.

## 5. Cull

Judge each proposal on plausibility, consequence, discriminating power and feasibility. Read both the full proposals and the three-level threat scans in the three memos; a high-consequence threat crowded out of a memo's top proposals may be promoted into the shortlist if it passes both screens. Keep a high-consequence minority proposal unless it has a factual, logical or feasibility defect. Keep one specification, keep two as separate checks, or cut; do not average them. Up to eight checks is the normal size. Record every serious rejected proposal with a scientific or feasibility reason, and every unresolved disagreement.

A claim may be split (`C1-A`, `C1-B`) only before the lock and only along parts the paper itself asserts. A `separate` check may target a documented secondary claim (`SC1`, ...) from `intake/claims.md` when testing it bears materially on the paper's theoretical interpretation; it never has a core leg and never alters any focal claim label. Packages may be added only before the lock, if the pinned environment is updated and restores cold.

External candidates come from an online paper-only reviewer audited through its recorded stage tool calls. Eligible findings audited as `outcome_blind` or (in default mode) `prior_informed` enter `protocol/external_candidates.md` (`X-01`..`X-10`) after `protocol/shortlist.md` is fixed from the three memos: they need evidence in the code or schema, pass the same screens, carry no vote and no protection, and retain their blinding status (`prior_informed` candidates follow the standing/role rule above). Agreement between a candidate and a memo is not independent support. Every `X-` candidate gets an answer in the plan. Eligible findings audited as `data_aware`, `ambiguous`, or (in `--blind-to-prior` mode) `prior_informed` are routed to `protocol/postlock_external_candidates.md` (`PX-01`..`PX-10`), kept out of Step 2 packets, and triaged post-lock in Step 4A strictly as retrospective Tier 2 diagnostic candidates.
