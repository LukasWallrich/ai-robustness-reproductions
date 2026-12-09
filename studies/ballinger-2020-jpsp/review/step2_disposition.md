# Step 2 disposition: ballinger-2020-jpsp

Answers the two blockers in `review/step2_audit.md`. Both are changed; none is rejected. Nothing was run on study data. The shortlist, claims, legs, cells, rules, standings, blinding and availability are untouched.

## Blocker 1. Script seeds above R's integer limit on two Study 5 anchor models

**Changed.** The audit is correct, and a scan of every released script shows the problem is wider than the two models it names.

- **Evidence.** All 250 `brm()` calls in `dossier/code_static` carry a numeric seed. Nine exceed 2,147,483,647. Four belong to models the plan fits:

  | Seed | Script and lines | Model | Plan cells it anchors |
  |---|---|---|---|
  | 7225667447 | Meta-analysis, 494–495 | `GDValued_CBMC_H1_Model` | T1-01 `meta_gdval` |
  | 7897389996 | Study 4, 493 | `WI_H1_Model` | T1-01 `s4_incl` |
  | 3555599386 | Study 5, 231–232 | `IdentityThreat_CBMC_H1_Model` | T1-02 `s5_threat`, T1-07 `s5_cbmc_documented` |
  | 4522233441 | Study 5, 991–992 | `IdentityThreat_MCAIM_H0_Model` | T1-02 `s5_aim_threat` (anchor and reused null) |

  The other five are in models no check fits: Study 5 supplemental line 579 (`IT_CBMC_H1_Model`), meta-analysis line 935 (`SI_CBMC_H0_Model`), Study 6p line 264 (`PRS_CBMC_H1_Model`), and Study 7 lines 428 (`IT_CBMC_H0_Model`) and 713 (`MinoritiesValued_CBMC_H1_Model`).
- **Plan (`protocol/tier1_plan.md`, shared convention 3).** The two-seed list is replaced by a general rule: every script seed above 2,147,483,647 is replaced by 20261209, in the anchor fit, in any F1 refit of it and in the `set.seed()` call before its bridge sampling. The convention lists the four affected plan models with their cells and the five unaffected ones. The "Seeds" convention now refers to the replacement.
- **Why one replacement value.** The two seeds already replaced in the audited plan used 20261209, and the audit accepts that value. Keeping it leaves those two anchors as audited. The four models differ in formula or data, so a shared seed creates no dependence between them, and 20261209 cannot collide with the plan's own seeds (`20260000 + 100 × check + index`, at most 20260922).
- **Handoff (`protocol/checks.json`).** No change. The contract carries no seed field, and the F1 specification ("the same seed") now resolves to the replaced seed through convention 3.
- **Also fixed in the same sentence.** The line citation for the meta-analysis model now reads 494–495 (audit note 5).

## Blocker 2. `T1-03` lacked the inherited `F1` fallback in `checks.json`

**Changed.** The audit is correct: `scripts/claim_rules.py` (lines 338–351) accepts a non-primary `route` only if the check itself lists that fallback, so an F1 source fit left T1-03 with no valid route.

- **Handoff (`protocol/checks.json`, `T1-03.fallbacks`).** Now holds `F1`: draws from T1-01's F1 refit of the same alternative model (same seed, `adapt_delta = 0.999`, `max_treedepth = 15`, 20,000 iterations with 10,000 warm-up), the same floored equivalence rule, and `infeasible` (`failed_diagnostics`) if the refit fails G-MCMC. Its trigger is "G-MCMC fails on the completed primary source fit".
- **Plan (`protocol/tier1_plan.md`, T1-03 "Gates" and "Fallbacks").** States the same fallback in place of "None beyond those of the source fits".
- **One point the audit's repair left open, now settled.** T1-01's bridge-sampling fallback can also refit a source model under F1's sampler settings. T1-03 uses no marginal likelihood, so that gate does not apply to it: a cell takes its draws from the primary source fit whenever that fit passes G-MCMC (route `primary`), and from the F1 refit only when the primary fit fails G-MCMC. This keeps every T1-03 route consistent with the validator, which requires a fallback route to record a failed primary gate. The four C2 cells share one source fit and one route.

## Left alone

The audit's notes are not blockers and are unchanged: the `brms::bf` masking caution, the expected F1 on some pooled fits, the seed indices of reported-only fits, the generic wording of `T1-05.fallbacks[F1]`, and the runtime projection.

## Validation

`uv run --locked python scripts/claim_rules.py --checks protocol/checks.json --targets intake/targets.yaml` exits 0 after the change ("Plan handoff valid"; the note that C4 has no core check and will read `Untested` is unchanged and intended).
