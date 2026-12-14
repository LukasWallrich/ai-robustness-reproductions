# Step 2 disposition: Schenk, Müller & Keiser (2024)

Answers to `review/step2_audit.md`. All five blockers are accepted and changed in `protocol/tier1_plan.md` and `protocol/checks.json`. The handoff validates (`Plan handoff valid`, with the expected notes that C3 and C4 have no core check and will read `Untested`). Nothing was run on study data; the only computation was noncentral-F power from the paper's stated inputs.

## Decisions to review

1. **C3 and C4 now read `Untested`.** Withdrawing the f² = 0.02 margin leaves no defensible fixed margin, so neither absence claim has a core check. This follows rubric 1, section 4, and adopts memo C's position over memo B's (f² = 0.02 per contrast) and memo A's (0.10 SD).
2. **T1-02 and the C3 and C4 legs of T1-07 are kept as separate legs with a judgement rule.** They can read `does_not_hold` or `indeterminate`, never `holds`, and never change a claim label.
3. **`ucminf` is the locked optimiser of T1-05's primary fit**, not an added fallback ahead of `F-laplace`.

## Blockers

| # | Blocker | Disposition | What changed |
|---|---|---|---|
| 1 | Equivalence margin f² = 0.02 mis-sourced in T1-02 and T1-07 | Changed | Margin withdrawn. C3 and C4 have `untested_reason` and no core leg. T1-02 and T1-07's C3 and C4 legs are separate judgement legs. |
| 2 | `carEx::linearHypothesis` does not exist | Changed | `F-wald` calls `car::linearHypothesis` with `carEx` attached; `car` 3.1-2 added to T1-03's software. |
| 3 | `clmm` default optimiser fails the gradient gate | Changed | T1-05 locks `ordinal::clmm.control(method = "ucminf")` for the primary fit and for `F-laplace`. |
| 4 | Pre-fit gates wired as fallbacks | Changed | `F-cr2`, `F-controls` and `F-straightline` trigger only on a completed primary fit failing its gate; `F-singular` states its failure outcome. |
| 5 | T1-08 Markdown rule contradicts the executable rule | Changed | The unreachable `does_not_hold` clause is deleted. |

### 1. Equivalence margin

**Evidence checked.** The audit's power figures were recomputed from the paper's inputs (α = 0.05, f² = 0.02, N = 945, noncentrality N × f², denominator df N − u − 1):

| Tested slopes u | Power |
|---|---|
| 1 | 0.991 |
| 11 | 0.850 |
| 15 | 0.796 |
| 17 | 0.770 |

The paper prints β = 0.77 for the human model and calls an 11-parameter version sufficiently powered (p. 1001 [13]; note 2, p. 1010 [22]). Both statements fit a joint test of all slopes. Neither fits a single contrast, whose power is 0.99 and does not depend on the number of controls. The same computation gives 0.91 for the AI and program models and above 0.99 for the pooled model, which matches "only the model for the human agent is very slightly underpowered". The condition that section (d) of the earlier plan named for withdrawing the margin is therefore met.

**Changes.**
- `claims` C3 and C4: `logic` reworded, `untested_reason` added, no core leg. C4's unresolved threat no longer refers to "a passed equivalence test".
- T1-02: retitled "Intervals for the absence claims, without an equivalence verdict". The scale factor s_c, the f scale and the X′X gate are removed. The three cells, the pooled-name H3 contrast, the 90% and 95% intervals and the ±0.20-point and ±0.10 SD descriptive lines are kept. Legs are `correction`, `diagnostic`, `separate` with a `separate_reason`, under a judgement rule: `does_not_hold` if the pooled 95% interval excludes zero, otherwise `indeterminate`. `memo_c` is added to `origin`.
- T1-07: the C3 and C4 legs use the same judgement rule on the screened contrasts. The C2 leg is unchanged.
- T1-06: its descriptive T1-02 contrasts are reported with intervals on the rating scale.
- Plan sections: decision 2, the focal-claims table, coverage, aggregation (c), choice B2 and the contested-decision paragraph (d), considered-not-run and the X-08 answer (e), and dissent (f). Memo C's position is adopted; memo B's margin is now the recorded dissent.
- X-08 stays "already covered by a memo". Its power figures are now recorded as verified.

**One departure from the suggested repair.** The audit offered two options for T1-07's C3 and C4 legs. The legs are kept with the judgement rule, because diluted contrasts under careless responding are the reason the check was shortlisted for these claims.

### 2. `F-wald`

**Evidence checked.** The original script attaches `carEx` and calls the bare generic `linearHypothesis(fit, ...)` (R 22, 155–156). `env/ENVIRONMENT.md` states that `carEx` provides the `linearHypothesis.mira` method "dispatched by `car::linearHypothesis()`". `env/packages.json` pins `car` 3.1-2 and `carEx` 0.2-0.

**Changes.** `F-wald` is `car::linearHypothesis(fit, c("ent_hum:status01 = 0", "ent_cp:status01 = 0"))` with `carEx` attached, in the plan and in `checks.json`. `car` 3.1-2 is listed in T1-03's software. No package is added to the environment.

### 3. T1-05 optimiser

**Evidence checked.** `ucminf` 1.2.2 is in `env/packages.json`. The convergence behaviour could not be rerun from this packet, which holds no restored runtime; the change rests on the audit's synthetic fits.

**Changes.**
- The primary fit and `F-laplace` both use `control = ordinal::clmm.control(method = "ucminf")`.
- The convergence gate names the accepted codes (1, 2, 4) and states that `max.grad` and `cond.H` are formatted strings converted with `as.numeric`.
- The delta method names the 23 parameters of `vcov(fit)`, with the respondent-intercept SD on the log scale; `k = 23` in `pool.scalar`.
- `ucminf` 1.2.2 is listed in T1-05's software.

**Remaining risk.** On the audit's synthetic fits `ucminf` cleared the 1e-4 gradient gate by a factor of 1.3 to 3.7. If a real slice stops above the gate under both `nAGQ = 10` and `nAGQ = 1`, the core C2 cell is infeasible (`failed_diagnostics`) and the leg reads `indeterminate`. No further fallback is added, because none was tested.

### 4. Fallback triggers

**Changes.**
- A new convention, "Gates and fallbacks", states that every acceptance gate is evaluated on a completed fit, that a fallback needs a completed primary fit failing a locked gate, that a fit the data prevent from completing makes the cell infeasible, and how two failed gates on one cell are recorded.
- T1-01: the structure gate is evaluated on the fitted `profile` factor of the completed crossed fits; `F-cr2` triggers on that failure and has its own acceptance gate. `F-singular` gives `infeasible (failed_diagnostics)` if `G-fit` or the df gate still fails after the refit, and also when the df gate fails without a boundary deck variance.
- T1-04: the rank gate is read from the completed `lm` fit, which completes on a rank-deficient design; `F-controls` triggers on that failure and gives `infeasible (nonidentified)` if the refit is still rank-deficient. The count gate gives `infeasible (insufficient_data)`.
- T1-07: the timer gate is evaluated on the completed union-exclusion fits; `F-straightline` triggers on that failure. The schema shows no missing or zero page time, so the union fits can always be completed.

### 5. T1-08 rule text

**Evidence checked.** In `scripts/claim_rules.py` (lines 254–273) a directional cell whose anchor and alternative share the estimate can return `holds`, `weakened_uncertain` or, when the rerun gap is not positive, `indeterminate`. `does_not_hold` is unreachable.

**Change.** The plan now reads: `holds` if the lower bound is above zero, otherwise `weakened_uncertain`; `does_not_hold` cannot occur; a rerun gap in the wrong direction returns `indeterminate` and is reported under reproduction. `checks.json` is unchanged for T1-08. A judgement rule was not adopted: every printed gap is positive, so a reversed ordering could arise only from a failure to reproduce.

## Notes

| Note | Action |
|---|---|
| 1. `B3` and `B4` cannot be linked from `checks[*].choice` | None. The schema stores one choice per check; the plan names both choices in T1-02 and T1-03. |
| 2. Straightliner code should handle the one missing rating | Clarified in T1-07: a straightliner has six observed ratings, all identical, and both flags are computed once on the observed slice. |
| 3. Wall-time projection | The scheduling sentence now gives the audit's projection (about six minutes without fallbacks, about ten with all). |
| 4. Moderation of C2 by situation or performance | None. It stays in considered-not-run for the reason the audit accepts. |
| 5. T1-06 drops all seven controls, not only the two imputed fields | None. The audit judges it benign. |

Everything else in the plan and handoff is unchanged. `protocol/checks.json` was rewritten with uniform indentation, so its line layout differs from the audited version beyond the content changes listed here.
