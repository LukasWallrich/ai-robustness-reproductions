# Rubric 2: Verdicts and Calibration (v1.0)

Three questions are answered separately: do the reported values reproduce (A), were contested choices sound (B), and does the claim survive the locked checks (C). A and C are computed by `scripts/verdict_engine.py` and `scripts/claim_rules.py`, except where the plan locks a `judgement` rule; B is a model judgement with reasons and is labelled as one.

## Axis A: reproduction of reported values

| Label | Rule against the printed value |
|---|---|
| Exact | Within the printed rounding interval, or satisfying the printed inequality |
| Minor deviation | Outside it, same sign and inferential conclusion, and within the larger of 5% or one printed unit |
| Unquantified | A single stochastic run outside the interval with no Monte Carlo error recorded |
| Material discrepancy | Larger difference, sign change or changed inferential conclusion |
| Not reproducible | Not computable from the released materials, or failed diagnostics |

Counts need exact agreement. Two deterministic reruns agree within `max(1e-10, 1e-8 × max(|a|,|b|))` for closed-form estimators and `max(1e-3 × |a|, 0.01 × SE)` for iterative ones. Stochastic runs agree within `3 × sqrt(mcse₁² + mcse₂²)`, plus half a printed unit against the paper.

In prose, report exact counts over **computable** targets, name the non-reproducing block, and give restricted/exempted data (`restricted_data`), unavailable source records and unquantified noise separately. Where `anchor_mode == "translated"`, state plainly that original scripts were faithfully translated into R or Python rather than run natively, and attribute any software-level estimator/DOF conventions in `concordance_causes.yaml`. Where `anchor_mode == "methods_recode"`, state plainly that no original analysis code was released and that computational reproduction rests on two independent clean-room reconstructions from the published Methods and open data, attributing any Methods ambiguities or software-default differences in `concordance_causes.yaml`. The mechanical `paper_label` is for audit only.

## Axis B: contested original choices

One position per choice, counted once however many claims it touches: **Error** (demonstrably invalid), **Inferior** (a clearly stronger standard method exists for this design), **Equally defensible**, or **Original preferred**. The plan records a provisional position and what would change it. A position rests on method and design. It does not change because an estimate moved.

## Axis C: check labels

Directional claim, oriented so that the claimed direction is positive, with alternative estimate `b`, interval `[lo, hi]`, rerun anchor interval width `w₀`, and locked margin `δ`:

| Label | Condition |
|---|---|
| `holds` | `lo > 0` and `b ≥ δ` |
| `weakened_smaller` | `lo > 0` and `b < δ` |
| `weakened_uncertain` | interval includes zero, reaches `δ`, and is at most `1.5 × w₀` wide |
| `indeterminate` | interval includes zero, reaches `δ`, and is wider |
| `does_not_hold` | `hi < 0`, or the interval includes zero and excludes `δ` |

Loss of significance alone is never `does_not_hold`. Where `δ` is a fraction of the observed anchor, the margin is descriptive: "below half the estimate in this sample", never "no meaningful effect".

Equivalence claim, fixed margin: `holds` if the whole interval at the locked level lies within it; `does_not_hold` if the interval excludes zero and the estimate is at or beyond the margin; `weakened_uncertain` if it excludes zero with a smaller estimate; otherwise `indeterminate`. Bayes factor for the claimed hypothesis: `holds` at `claimed` or above, `weakened_smaller` from `moderate`, `does_not_hold` at `1/moderate` or below, `indeterminate` between. Bayes factors that do not discriminate are not evidence for either side.

A leg takes the weakest cell label its locked cell logic still needs. An infeasible cell counts as `indeterminate` and is reported with its cause.

## Axis C: claim labels

Only core legs count. First match applies:

1. No core leg, or every core leg infeasible → **Untested**
2. A correction `does_not_hold` → **Not supported**
3. An equally defensible leg `does_not_hold` → **Fragile**
4. A correction is `indeterminate`, or every core leg is → **Indeterminate**
5. Any core leg other than `holds`, or any `unresolved_threats` → **Qualified**
6. Otherwise → **Robust**, to the threats tested

Every label travels with its `scope` sentence, which names the threats tested, what each showed, what could not be tested (including restricted/exempted data components for `partial` or `restricted` claims), and—whenever any core leg has `blinding: "prior_informed"`—an explicit disclosure that it includes prior-critique correction(s) not outcome-blind to prior published results. A `prior_informed` `equally_defensible` leg is always `separate` and never drives a claim label. One check supports "withstood this one threat", not "robust". Untested is not a criticism of the claim (including when restricted administrative data were exempted from public release).

The registered label is always reported. A deviation from the plan is listed under `departures` with its effect. A label is **contested** only when two readings of the registered rule text give different labels; a fresh Opus delegate then applies the registered text to the saved results without seeing the label, and both readings are reported.

**Verified software-bug workarounds.** Substantive analytical changes made after viewing results never alter a registered verdict. However, if a confirmed third-party software bug (such as an internal indexing defect in a statistical package) prevents a registered check from running or distorts its execution while a minimal workaround leaves the data values, model specification, estimand and statistical procedure strictly unchanged, the workaround must be implemented, verified in the Step 4B audit, and recorded as a dated entry in `protocol/amendments.md`. The verified bug-fixed run supplies the primary evaluated result for the registered check (so claims are not left uninformatively `Indeterminate` by a known software defect), while the pre-workaround software failure is reported transparently alongside it.

An interruption never triggers a statistical fallback or a label. Pending work is resumed; if it still cannot run, the study is incomplete.

Stress tests, changed estimands, diagnostics and `prior_informed` equally defensible legs never change the label; report their estimates and scope. Tier 2 findings (including any data-aware `PX-` candidates triaged from `protocol/postlock_external_candidates.md`) are retrospective and never alter a registered claim label. Where one shows that a printed result does not estimate what it says, state that in one sentence marked as found after registration, beside the registered result.

## Writing from verdicts

1. **Finding first.** Say what was compared and what the numbers show; attach the label in the scorecard and where it helps.
2. **Strongest supported sentence.** Over-claiming and under-claiming are both errors. Narrow an overclaim by replacing it with the strongest supported sentence, not by deleting it.
3. **Stay inside the design.** Name the manipulation or measure actually used. Check what each unit was exposed to before reading a variance component as a stable individual difference. A mechanism that could have produced a value is not proof of what the original software did.
4. **Common threshold.** Compare original and revised evidence on one threshold, and separate a changed criterion from a changed estimate. When several components changed, attribute the shift to the combination.
5. **State the preferred analysis** where one is better, and why.
6. **Every hedge has a source**, and every limitation names a mechanism and the conclusion it could change.
7. **Credit the authors' own caveats** with the page, then say what this study adds. Say where a result was already known.
8. **When a claim holds, say so and stop.** Confirmations get the same prominence as changes.
9. **Disagree with choices, not people:** choice, position, evidence, consequence. Report an anomalous recorded value as what was observed and what it changes for a claim; never speculate about how it arose.
10. **The title states the main finding and its scope.**
