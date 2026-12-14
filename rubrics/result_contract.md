# Result contract (v1.0)

The machine-readable handoffs between steps. `protocol/tier1_plan.md` is the authoritative plan in Markdown; `protocol/checks.json` repeats only what code must read. Paths are relative to the study directory.

## 1. Targets and transcriptions (Step 1)

`intake/targets.yaml` lists every reported value the focal claims rest on, with no values. It is the recode's target list.

```yaml
values:
  t2_exposure_b:            # one ID per printed location; a value printed twice with different figures gets two IDs
    kind: coef              # count | pct | mean | sd | coef | se | ci_lo | ci_hi | df | p | bf10 | stat | other
    page: 7
    claim: C1
    describes: adjusted exposure coefficient on the outcome, full sample   # no digits from the result
    table: "2"              # optional: table, row, column, model, unit, alpha, method
```

`intake/original_values_{a,b}.yaml`: `values: {ID: {value: "<exact printed string>", decimals: <int>}}`. Keep signs, inequalities, percentages and trailing zeros; quote every value. `scripts/reconcile_values.py` compares the two on value and decimals. The merged `intake/original_values.yaml` carries the target fields too. Settled conflicts are in `intake/adjudications.yaml`: `{ID: {value, decimals, reason}}`.

## 2. Reproduction and recode (Step 3)

`results/repro_anchor.json` and `results/repro_recode.json`:

```json
{"anchor_mode": "native", "original_lang": "r",
 "values": {"t2_exposure_b": {"value": 0.2314, "method": "closed_form", "se": 0.051, "p": 0.004},
            "t1_n_screened": {"value": null, "cause_code": "external_record", "cause": "screening log not released"},
            "t3_wage_b": {"value": null, "cause_code": "restricted_data", "cause": "administrative microdata exempted from public release"}},
 "row_flow": [], "warnings": [], "environment": {}}
```

One row for every target, on the printed scale (a printed percentage is exported as a percentage). `repro_anchor.json` sets optional top-level `"anchor_mode": "native" | "translated" | "methods_recode"` (default `"native"`, `"translated"` when `state/pipeline.json` has `translated: true`, or `"methods_recode"` when `original_lang == "none"` / `original_code: false`) and `"original_lang"` (e.g., `"stata"` or `"none"`). `method`: `closed_form` (default), `iterative`, `optimizer`, `mcmc`, `bootstrap`, `resampling`, `bridge_sampling` or `bayes_factor`. Stochastic rows add `mcse` with `diagnostics: {"converged": true}` (MCMC: `rhat`, `ess_bulk`, `ess_tail`, `divergences`). A null `value` needs `cause` and `cause_code`: `external_record`, `source_unavailable`, `restricted_data`, `nonidentified`, `failed_diagnostics` or `pending`. The first three mark a target `unavailable` (excluded from the computable denominator and from `paper_label`); a `pending` row stops the comparison.

## 3. Plan handoff: `protocol/checks.json` (Step 2B)

```json
{"contract": "1.0",
 "claims": [{"id": "C1", "text": "plain-language claim", "quote": "verbatim", "page": 2,
             "logic": "holds if the adjusted coefficient is positive",
             "availability": "open",
             "statistic_ids": ["t2_exposure_b"], "unresolved_threats": [], "untested_reason": null}],
 "secondary_claims": [{"id": "SC1", "text": "optional documented secondary claim", "quote": "verbatim", "page": 6}],
 "choices": [{"id": "B1", "statement": "linear model for a bounded score",
              "alternative": "cumulative-logit or beta regression respecting the scale bounds",
              "claims": ["C1"], "provisional_position": "Equally defensible", "would_change_if": "..."}],
 "checks": [{"id": "T1-01", "origin": ["memo_a", "X-02"], "blinding": "outcome_blind", "threat": "dependence within clusters ignored", "assumption": "independent errors",
             "change": "the single declared change", "choice": "B1", "gates": ["fit converges with finite standard errors"],
             "fallbacks": [{"id": "F1", "spec": "complete alternative specification", "gate": "the completed-fit gate that triggers it"}],
             "legs": [{"claim": "C1", "standing": "correction", "standing_basis": "proof or cited consensus",
                       "estimand_relation": "same_estimand", "role": "core", "cells": ["adjusted"], "cell_logic": "all",
                       "rule": {"type": "directional", "direction": "positive",
                                "margin": {"basis": "external", "value": 0.1, "source": "..."}}}]}],
 "considered_not_run": [{"proposal": "...", "reason": "..."}],
 "dissent": [{"point": "...", "resolution": "..."}]}
```

- IDs: focal claims `C1` or, where the plan splits a claim, `C1-A`; optional secondary claims `SC1` (documented in `intake/claims.md`, no `targets.yaml` IDs required, omitted or `[]` when unused); choices `B1`; checks `T1-01`. A check with legs on two claims counts as one check. A leg is named `T1-01-C1` or `T1-06-SC1`.
- `origin`: the memos (`memo_a`, `memo_b`, `memo_c`), `prior_knowledge` (when informed by `intake/prior_knowledge.md`), and external candidates (`X-01` to `X-10`) that proposed the check. `tier1_plan.md` must mention every candidate in `protocol/external_candidates.md`. Post-lock candidates in `protocol/postlock_external_candidates.md` (`PX-01` to `PX-10`) are forbidden from Step 2 packets and never enter `checks.json`; Step 4A triages them as retrospective Tier 2 tickets only.
- `blinding`: `"outcome_blind"` (default when omitted) or `"prior_informed"`. Any check with `"prior_knowledge"` in `origin` or adopted from a `prior-informed` external candidate must set `"blinding": "prior_informed"`. A `prior_informed` check with `standing: "correction"` may have `role: "core"` (with an automatic scope-sentence disclosure); a `prior_informed` check with `standing: "equally_defensible"` must have `role: "separate"` so prior data peeking cannot downgrade an outcome-blind claim verdict to `Fragile`.
- `standing`: `correction`, `equally_defensible` or `stress_test`. `estimand_relation`: `same_estimand`, `changed_estimand` or `diagnostic`. `role` is `core` only for a focal-claim same-estimand correction or (outcome-blind) equally defensible leg; an eligible focal leg kept `separate` needs `separate_reason`. Secondary-claim legs must have `role: "separate"` (they appear in `verdicts.json` under `checks`, never under `claims`, and never change a focal claim label), and every entry in `secondary_claims` must be targeted by at least one leg. At most one equally defensible core leg per claim and assumption.
- `cells` are the named comparisons in the leg. `cell_logic`: `all`, `any` or `{"min": k}`, taken from the claim's own logic.
- `availability`: `"open"` (default when omitted), `"partial"`, or `"restricted"`. `"partial"` requires non-empty `unresolved_threats` naming the restricted/unreleased component (so partial coverage cannot read `Robust`); `"restricted"` requires `untested_reason` and forbids `core` legs (reading `Untested`).
- `unresolved_threats`: sentences naming necessary tests that the released data cannot support (including restricted/exempted components). Any entry rules out Robust. `untested_reason` is required for a claim with no core leg.
- More than eight checks needs `portfolio_reason`. Fields that cap elapsed time are rejected.
- Validate: `uv run --locked python scripts/claim_rules.py --checks protocol/checks.json --targets intake/targets.yaml` from the packet.

Rules, evaluated by `scripts/claim_rules.py` (meanings in `verdict_calibration.md`):

| `type` | Fields |
|---|---|
| `directional` | `direction`; `margin.basis` `paper` or `external` with `value`, or `observed_benchmark` with `fraction` (default 0.5); `margin.source` |
| `equivalence` | `margin.basis` `paper` or `external`, `value`, `source`; `interval_level` |
| `bayes_factor` | `claim` `alternative` or `null`; `claimed` (default 10), `moderate` (default 3) |
| `judgement` | `text`, `why_not_executable`; the Step 4B auditor judges each cell against the locked text, and the result is reported as a judgement |

Write a rule as `judgement` only when no executable rule expresses it. A multi-part claim is normally expressed by cells and `cell_logic`.

## 4. Tier 1 results: `results/tier1/T1-01.json` (Step 4A)

```json
{"id": "T1-01", "execution_status": "complete", "checks_sha256": "<SHA-256 of protocol/checks.json>",
 "seed": 20260101, "n_rows": 412,
 "cells": {"adjusted": {"evidence_status": "eligible", "route": "primary", "gate": {"pass": true},
   "anchor": {"estimate": 0.23, "ci": [0.13, 0.33]},
   "alternative": {"estimate": 0.17, "ci": [0.02, 0.32], "ci_level": 95}}}}
```

- `execution_status` is `complete` or `pending`. A pending check blocks every label; nothing is computed around it.
- Every cell carries the rerun anchor (the original specification fitted by this code on the same data) and the alternative. `equivalence` cells need `ci_level` equal to the locked `interval_level`. `bayes_factor` cells give `{"bf10": ...}` on both sides. A directional cell may add `alternative.benchmark_difference_ci`: a joint interval for the alternative minus the locked fraction of the anchor.
- `route` is `primary` or a locked fallback ID. A fallback also records `primary_gate: {"fit_completed": true, "pass": false, "observed": "..."}`.
- `evidence_status: "infeasible"` needs `cause` (`nonidentified`, `insufficient_data`, `unavailable_inputs`, `failed_diagnostics`) and `reason`. Infeasibility is a statement about evidence, never about time, memory or a dropped session.
- Further fields (full coefficient tables, diagnostics, variance components) are welcome under other names.
- Generated JSON stores every computed number as a JSON number. Strings carry labels, statuses, identifiers and rule text; a computed number never appears inside a string, and report helpers or manuscript chunks must never regex-parse numeric values out of free-text prose fields (`rationale`, `basis`, `takeaway`, `finding`, `judgements`). Any retrospective or audit-computed number reported in the manuscript must be stored as a typed JSON field (e.g., in `results/tier2/`).

## 5. Tier 2 results: `results/tier2/T2-01.json`

`id`, `status` (`confirmed`, `not_confirmed`, `unresolved`), `trigger`, `question`, `finding` (one plain sentence), then the numbers behind it. Generated JSON stores every computed number as a JSON number; strings carry labels, statuses, identifiers and rule text, never embedded computed numbers. A directory with no files means no ticket was opened.

## 6. Concordance (Step 4A)

`analysis/04_tier2/concordance_causes.yaml` attributes every non-exact comparison, as a supported cause or explicitly unresolved:

```yaml
t2_exposure_b:
  paper_vs_anchor: {cause: "unresolved: rounding of inputs is one candidate", evidence: "analysis/04_tier2/T2_01.log"}
```

`verdict_engine.py concordance` merges it into `results/concordance.json` (comparisons `paper_vs_anchor`, `paper_vs_recode`, `anchor_vs_recode`). Never edit that JSON by hand. A cause is stated as confirmed only when a run that changes nothing else shows it; a mechanism that could have produced the value is a candidate.

When a stochastic recomputation returns a finite numeric value whose convergence diagnostics fail (e.g., non-zero MCMC divergences or R-hat > 1.01), `verdict_engine.py concordance` still classifies `label` as `"Not reproducible"` (`reason: "convergence diagnostics failed"`), while also recording typed numerical-closeness fields on that comparison (`diagnostic_failed: true`, `numerical_label`, `numerical_within_printed`, plus `difference` and `tolerance`) and emitting a top-level `numerical_summary` alongside `summary` for each comparison pair (`computable`, `numerical_exact_printed`, `numerical_exact_tolerance`, `numerical_minor`, `numerical_unquantified`, `numerical_material`, `numerical_not_reproducible`, `diagnostic_flagged`, `diagnostic_flagged_matching_numerical`). Reports use `numerical_summary` (via the report helpers) to separate numerical agreement from diagnostic/convergence flags cleanly.

## 7. Judgements and verdicts (Step 4B)

`review/judgements.json`:

```json
{"legs": {"T1-03-C2": {"cells": {"cell": "holds"}, "rationale": "..."}},
 "claims": {"C1": {"takeaway": "...", "limits": [], "departures": [], "contested": null, "known_result": null}},
 "choices": {"B1": {"position": "Inferior", "basis": "...", "change_reason": "..."}}}
```

`legs` holds entries only for `judgement` rules; a judged label for an executable rule is rejected. `departures` records any deviation from the locked plan or its execution and its effect on the label. The locked label is always the reported label. `contested` is null, or names two readings of the locked rule text that would give different labels. Axis B positions are judgements; one that differs from the plan needs `change_reason`, and a moved estimate is not a reason.

`verdict_engine.py verdicts` recomputes every label and writes `results/verdicts.json`: `anchor_mode`, `original_lang`, `reproduction_scope` (`full` or `partial`), `lock`, `claims.<id>` (`label`, `availability`, `scope`—which appends an explicit disclosure whenever any core leg is `prior_informed`—`basis` computed or judgement, `core_checks`, `separate_checks`, `unresolved`, `margin_scope`, `axis_a`, judgements), `checks.<leg>` (including `blinding`) and `choices.<id>`. `--check` compares without writing.
