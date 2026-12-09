# Step 2C Recheck Audit: ballinger-2020-jpsp

Recheck of `/home/lukas/.cache/ai-repro-packets/ballinger-2020-jpsp/2C-recheck` against the two blockers in the initial Step 2C audit and the repairs recorded in `review/step2_disposition.md`. Per recheck instructions, only the blockers and their repairs were audited.

## Blockers

None. Both blockers from the initial Step 2C audit are resolved.

## Notes

1. **Blocker 1 resolved — 32-bit integer seed overflows (`protocol/tier1_plan.md`, shared convention #3 and "Seeds").**
   - An exhaustive scan of all 15 R scripts in `dossier/code_static/` confirms 250 `brm()` calls with 250 numeric seed arguments (0 non-numeric) and exactly 9 seeds exceeding R's 32-bit signed integer limit (`2,147,483,647`).
   - All 4 affected anchor models required by the plan are explicitly listed in convention #3 (lines 75–79) with exact script line numbers and anchored cells: Meta-Analysis lines 494–495 (`7225667447`, `GDValued_CBMC_H1_Model`, `T1-01.meta_gdval`—also resolving the minor line-citation offset from initial Note 5), Study 4 line 493 (`7897389996`, `WI_H1_Model`, `T1-01.s4_incl`), Study 5 lines 231–232 (`3555599386`, `IdentityThreat_CBMC_H1_Model`, `T1-02.s5_threat` and `T1-07.s5_cbmc_documented`), and Study 5 lines 991–992 (`4522233441`, `IdentityThreat_MCAIM_H0_Model`, `T1-02.s5_aim_threat`). All 5 non-plan models (Study 5 supplemental line 579, Meta-Analysis line 935, Study 6p line 264, Study 7 lines 428 and 713) are also cited and covered by the general rule.
   - Replacing every overflowing seed with `20261209` across anchor fits, `F1` refits, and pre-`bridge_sampler()` `set.seed()` calls is valid in R (`set.seed(20261209)` verified; `as.integer(20261209) == 20261209`), cannot collide with check-generated seeds (`20260000 + 100 * check + index`, at most `20260922`), and is consistent with the "Seeds" convention (line 87) and `protocol/checks.json` (which stores no literal seed fields).

2. **Blocker 2 resolved — inherited `F1` fallback on `T1-03` (`protocol/checks.json` lines 831–840; `protocol/tier1_plan.md` lines 189–190).**
   - `T1-03.fallbacks` in `protocol/checks.json` now declares `F1` (inherited from `T1-01`'s source fits, triggered when `G-MCMC fails on the completed primary source fit`, with identical `F1` sampler settings, the same floored equivalence rule, and `infeasible` / `failed_diagnostics` if the `F1` refit fails `G-MCMC`), matching `protocol/tier1_plan.md` lines 189–190.
   - The disposition cleanly resolves the `G-BRIDGE` interaction: because `T1-03` uses no marginal likelihood, a cell draws from the primary source fit (`route: "primary"`) whenever that fit passes `G-MCMC` regardless of `T1-01`'s bridge-sampling gate, and uses `route: "F1"` only when the primary source fit fails `G-MCMC` (with the four `C2` cells sharing one source fit and one route). This ensures `primary_gate` requirements in `scripts/claim_rules.py` (lines 349–354) are always satisfied.

3. **Validator verification.**
   - `uv run --locked python scripts/claim_rules.py --checks protocol/checks.json --targets intake/targets.yaml` exits 0 (`Plan handoff valid`; expected note `C4 has no core check and will read Untested`).
   - Programmatic tests against `claim_rules.validate_result()` and `claim_rules.label_leg()` confirm that `T1-03` validates and labels cleanly across `route: "primary"`, `route: "F1"` (with failed `primary_gate`), and `evidence_status: "infeasible"` (`cause: "failed_diagnostics"`).

4. **Carried-forward context.**
   - All non-blocking notes from the initial Step 2C audit (standing/rules/blinding/availability verification, synthetic execution cautions including `brms::bf` masking, host full-grid runtime projection of ~32.1 h no-fallback / ~138.7 h all-fallbacks, and three-level coverage) remain unchanged.

LOCK: PASS
