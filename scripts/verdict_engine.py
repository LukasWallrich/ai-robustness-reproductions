#!/usr/bin/env python3
"""Compare reported with recomputed values, and compute version 1.0 verdicts.

concordance: intake/original_values.yaml against results/repro_anchor.json and
  results/repro_recode.json, with attributed causes merged from --causes so a rerun never
  erases them. Every label follows the fixed tolerances in rubrics/verdict_calibration.md.
check-results: validate results/tier1 against the locked plan without labelling claims.
verdicts: re-evaluate every executable rule in protocol/checks.json, merge the judgements
  recorded in review/judgements.json, and write results/verdicts.json. With --check, compare
  with the saved file and change nothing.

Studies without protocol/checks.json are historical prototypes and use
archive/legacy_verdicts.py.
"""
import argparse
from decimal import Decimal, InvalidOperation
import math
from pathlib import Path
import re

from reconcile_values import index_values, load_yaml
from update_tasks import read_json, save_json, sha

# Worst-last order used only for the mechanical paper_label.
AXIS_A = ("Exact", "Minor deviation", "Unquantified", "Material discrepancy", "Not reproducible")
EXACT, MINOR, UNQUANTIFIED, MATERIAL, NOT_REPRODUCIBLE = AXIS_A
D = Decimal
STOCHASTIC = {"mcmc", "bootstrap", "resampling", "bridge_sampling", "bayes_factor"}
P_KINDS = ("p", "p_value", "pvalue")
BF_KINDS = ("bf", "bf10", "bayes_factor")
COUNT_KINDS = ("integer", "count", "n", "sample_size", "exclusions")
UNAVAILABLE_CODES = ("external_record", "source_unavailable", "restricted_data")
CAUSE_CODES = (*UNAVAILABLE_CODES, "nonidentified", "failed_diagnostics", "pending")
ANCHOR_MODES = ("native", "translated", "methods_recode")


def normalise(value):
    return re.sub(r"(?<=\d),(?=\d{3}(?:\D|$))", "", str(value).strip().replace("−", "-").replace(" ", " "))


def dec(value):
    try:
        n = D(normalise(value))
    except InvalidOperation as exc:
        raise ValueError(f"expected a finite number, got {value!r}") from exc
    if not n.is_finite():
        raise ValueError("nonfinite numeric input")
    return n


def positive(value, name):
    n = dec(value)
    if n <= 0:
        raise ValueError(f"{name} must be positive")
    return n


def diagnostics(row, method):
    diag = row.get("diagnostics", {})
    if not isinstance(diag, dict):
        return False
    if method in ("mcmc", "bridge_sampling", "bayes_factor") and "rhat" in diag:
        return (0 < dec(diag.get("rhat", 0)) <= D("1.01")
                and min(dec(diag.get("ess_bulk", 0)), dec(diag.get("ess_tail", 0))) >= 400
                and dec(diag.get("divergences", 0)) == 0
                and diag.get("converged", True) is not False)
    return diag.get("valid") is True or diag.get("converged") is True


def mcse_of(row, method, allow_failed_diagnostics=False):
    """Monte Carlo error, or None when a single run carries no usable error estimate."""
    if row.get("diagnostics") and not diagnostics(row, method):
        if not allow_failed_diagnostics:
            raise ValueError("convergence diagnostics failed")
    if row.get("mcse") is None:
        return None
    if not row.get("diagnostics"):
        raise ValueError("missing convergence diagnostics")
    error = dec(row["mcse"])
    if error < 0:
        raise ValueError("MCSE must be nonnegative")
    return error


def combine_mc(left, right):
    return 3 * (left**2 + right**2).sqrt()


INEQUALITY = re.compile(r"(?:(?:p(?:[_ ]?\w+)?|bf_?\d*)\s*)?(<=|>=|<|>|≤|≥)\s*(\d*\.?\d+(?:e[-+]?\d+)?)", re.I)


def compare_detail(original, run, machine=False):
    """Return a classification, rule-text explanation, and numeric comparison metrics."""
    if run is None or run.get("value") is None or original.get("value") is None:
        return NOT_REPRODUCIBLE, (run or {}).get("cause") or "value unavailable without a stated cause", {}
    try:
        printed = normalise(original.get("printed", original["value"]))
        kind = str(original.get("kind", original.get("type", ""))).lower()
        reproduced_text = normalise(run["value"])
        if printed.endswith("%"):
            printed = printed[:-1].strip()
        if reproduced_text.endswith("%"):
            reproduced_text = reproduced_text[:-1].strip()
        method = str(run.get("method", original.get("method", "closed_form"))).lower()
        stochastic = method in STOCHASTIC
        match = INEQUALITY.fullmatch(printed)
        if match:
            is_p = kind in P_KINDS or printed.lower().startswith("p")

            def bounds(parsed):
                op, limit = parsed.group(1), dec(parsed.group(2))
                if is_p:
                    if not 0 <= limit <= 1:
                        raise ValueError("invalid p-value inequality")
                    return (D(0), True, limit, op != "<") if op in ("<", "<=", "≤") else (limit, op != ">", D(1), True)
                lo_inf = D(0) if kind in BF_KINDS else D("-Infinity")
                return (lo_inf, lo_inf == D(0), limit, op != "<") if op in ("<", "<=", "≤") else (limit, op != ">", D("Infinity"), False)
            lo, left_closed, hi, right_closed = bounds(match)
            inequality = INEQUALITY.fullmatch(reproduced_text)
            if inequality:
                other_lo, lc, other_hi, rc = bounds(inequality)
                within = (other_lo > lo or other_lo == lo and (left_closed or not lc)) and (
                    other_hi < hi or other_hi == hi and (right_closed or not rc))
                apart = (other_lo > hi or other_hi < lo or other_lo == hi and not (lc and right_closed)
                         or other_hi == lo and not (rc and left_closed))
                label = EXACT if within else MATERIAL if apart else NOT_REPRODUCIBLE
                return label, f"reported {printed}; recomputed {reproduced_text}", {}
            value = dec(reproduced_text)
            if is_p and not 0 <= value <= 1:
                raise ValueError("invalid p value")
            within = (value > lo or left_closed and value == lo) and (value < hi or right_closed and value == hi)
            if within or not stochastic:
                return (EXACT if within else MATERIAL), f"reported inequality {printed}", {}
            diag_failed = bool(run.get("diagnostics") and not diagnostics(run, method))
            error = mcse_of(run, method, allow_failed_diagnostics=True)
            if error is None:
                num_label, num_reason = UNQUANTIFIED, f"outside reported inequality {printed}; single run without Monte Carlo error"
            else:
                near = value + 3 * error > lo and value - 3 * error < hi
                num_label, num_reason = (EXACT if near else MATERIAL), f"reported inequality {printed}, within 3 MCSE: {near}"
            if diag_failed:
                return NOT_REPRODUCIBLE, "convergence diagnostics failed", {
                    "diagnostic_failed": True, "numerical_label": num_label, "numerical_within_printed": False}
            return num_label, num_reason, {}
        value = dec(reproduced_text)
        anchor = dec(printed)
        diff = abs(anchor - value)
        implicit_count = not machine and not kind and "method" not in original and "decimals" not in original and re.fullmatch(r"[+-]?\d+", printed)
        if implicit_count or kind in COUNT_KINDS:
            if anchor != anchor.to_integral_value() or value != value.to_integral_value():
                return MATERIAL, "count is not an integer", {}
            return (EXACT if value == anchor else MATERIAL), "integer counts require exact agreement", {}
        places = original.get("decimals")
        unit = D(10) ** (-int(places) if places is not None else anchor.as_tuple().exponent)
        tol = D(0) if machine else unit / 2
        note = ""
        unquantified = False
        diag_failed = False
        if "method" in original and "method" in run and method != str(original["method"]).lower():
            raise ValueError("inconsistent estimation methods across runs")
        if stochastic:
            if run.get("diagnostics") and not diagnostics(run, method):
                diag_failed = True
            if (machine or original.get("diagnostics")) and original.get("diagnostics") and not diagnostics(original, method):
                diag_failed = True
            right = mcse_of(run, method, allow_failed_diagnostics=True)
            left = mcse_of(original, method, allow_failed_diagnostics=True) if (machine or original.get("diagnostics")) else (
                dec(original["mcse"]) if original.get("mcse") is not None else None)
            if left is not None and left < 0:
                raise ValueError("original MCSE must be nonnegative")
            if right is None or (machine and left is None):
                unquantified = True
                note = "; qualified: single-run Monte Carlo error unknown"
            else:
                if left is None:
                    note = "; qualified: original MCSE unknown"
                tol += combine_mc(left or D(0), right)
        elif machine and method in ("iterative", "optimizer"):
            se = original.get("se", run.get("se"))
            if se is None:
                tol = max(D(".001") * abs(anchor), D("1e-4"))
                note = "; no SE recorded, absolute floor used"
            else:
                se = dec(se)
                if se < 0:
                    raise ValueError("SE must be nonnegative")
                tol = max(D(".001") * abs(anchor), D(".01") * se)
        elif machine and method == "closed_form":
            tol = max(D("1e-10"), D("1e-8") * max(abs(anchor), abs(value)))
        elif method not in ("closed_form", "iterative", "optimizer"):
            raise ValueError(f"unknown estimation method {method}")
        alpha = dec(original.get("alpha", ".05"))
        if not 0 < alpha < 1:
            raise ValueError("alpha must be between zero and one")
        if kind in P_KINDS and not (0 <= anchor <= 1 and 0 <= value <= 1):
            raise ValueError("invalid p value")
        f_diff, f_tol = float(diff), float(tol)
        metrics = {"difference": f_diff, "tolerance": f_tol} if math.isfinite(f_diff) and math.isfinite(f_tol) else {}
        within_printed = (not machine) and (diff <= unit / 2)
        # A value inside the printed rounding interval is what was printed, whatever side of alpha it falls on.
        if diff <= tol:
            num_label, num_reason = EXACT, f"within tolerance{note}"
        elif unquantified:
            num_label, num_reason = UNQUANTIFIED, f"outside tolerance{note}"
        elif machine:
            num_label, num_reason = MATERIAL, f"exceeds rerun tolerance{note}"
        else:
            inference = None
            if kind in P_KINDS:
                inference = (anchor < alpha) != (value < alpha)
            elif "p" in original and "p" in run:
                inference = (dec(original["p"]) < alpha) != (dec(run["p"]) < alpha)
            elif "significant" in original and "significant" in run:
                inference = str(original["significant"]).lower() != str(run["significant"]).lower()
            if anchor * value < 0 or inference:
                num_label, num_reason = MATERIAL, "sign or inferential conclusion changed" + note
            elif diff <= max(abs(anchor) * D(".05"), unit):
                checked = "" if inference is not None else "; inferential conclusion not checked (no companion p value)"
                num_label, num_reason = MINOR, f"outside printed interval; within relative or printed-unit allowance{note}{checked}"
            else:
                num_label, num_reason = MATERIAL, "outside minor-deviation allowance" + note
        if diag_failed:
            return NOT_REPRODUCIBLE, "convergence diagnostics failed", {
                **metrics, "diagnostic_failed": True, "numerical_label": num_label,
                "numerical_within_printed": bool(within_printed)}
        return num_label, num_reason, metrics
    except (ValueError, InvalidOperation, ArithmeticError) as exc:
        return NOT_REPRODUCIBLE, str(exc), {}


def compare(original, run, machine=False):
    """Return a classification and a reproducible explanation of its basis."""
    label, reason, _ = compare_detail(original, run, machine=machine)
    return label, reason


def strict_rows(ids, rows, name):
    missing, extra = sorted(ids - rows.keys()), sorted(rows.keys() - ids)
    if missing or extra:
        raise ValueError(f"{name}: missing targets {missing}, unknown targets {extra}")
    for key, row in rows.items():
        if row.get("value") is None:
            code = row.get("cause_code")
            if code not in CAUSE_CODES or not row.get("cause"):
                raise ValueError(f"{name}: {key} is null and needs cause_code and cause")
            if code == "pending":
                raise ValueError(f"{name}: {key} is pending; finish it before comparing")


def tally(comparisons, pair):
    counts = dict.fromkeys(AXIS_A, 0)
    unavailable = []
    for key, item in comparisons.items():
        if key and item[pair].get("unavailable"):
            unavailable.append(key)
        else:
            counts[item[pair]["label"]] += 1
    return {"computable": sum(counts.values()), **counts, "unavailable_source_records": unavailable}


def _printed_decimals(orig):
    places = orig.get("decimals")
    if places is not None:
        return int(places)
    val = normalise(orig.get("printed", orig.get("value", ""))).rstrip("%").strip()
    return len(val.split(".", 1)[1]) if "." in val else 0


def tally_numerical(comparisons, pair):
    """Separate pure numerical closeness from diagnostic/convergence flags."""
    counts = dict.fromkeys(AXIS_A, 0)
    printed_exact = 0
    diag_flagged = 0
    diag_flagged_matching = 0
    for key, item in comparisons.items():
        row = item[pair]
        if key and row.get("unavailable"):
            continue
        if row.get("diagnostic_failed"):
            diag_flagged += 1
            num_label = row.get("numerical_label", NOT_REPRODUCIBLE)
            counts[num_label] += 1
            if num_label == EXACT:
                diag_flagged_matching += 1
            if row.get("numerical_within_printed"):
                printed_exact += 1
        else:
            lbl = row["label"]
            counts[lbl] += 1
            if lbl == EXACT:
                diff = row.get("difference")
                if diff is None or float(diff) <= 0.5 * 10 ** (-_printed_decimals(item.get("original") or {})) + 1e-12:
                    printed_exact += 1
    return {
        "computable": sum(counts.values()),
        "numerical_exact_printed": printed_exact,
        "numerical_exact_tolerance": counts[EXACT],
        "numerical_minor": counts[MINOR],
        "numerical_unquantified": counts[UNQUANTIFIED],
        "numerical_material": counts[MATERIAL],
        "numerical_not_reproducible": counts[NOT_REPRODUCIBLE],
        "diagnostic_flagged": diag_flagged,
        "diagnostic_flagged_matching_numerical": diag_flagged_matching,
    }


def _finite_or_printed(typed, printed):
    if isinstance(typed, dict):
        src = printed if isinstance(printed, dict) else {}
        return {k: _finite_or_printed(v, src.get(k)) for k, v in typed.items()}
    if isinstance(typed, list):
        src = printed if isinstance(printed, list) else []
        return [_finite_or_printed(v, src[i] if i < len(src) else None) for i, v in enumerate(typed)]
    if isinstance(typed, float) and not math.isfinite(typed):
        return printed if printed is not None else str(typed)
    return typed


def load_typed(path, printed=None):
    """Preserve JSON numeric types for stored copies while keeping non-finite values JSON-safe."""
    rows = index_values(read_json(path) if path.suffix.lower() == ".json" else load_yaml(path, printed=False))
    return _finite_or_printed(rows, printed or {})


def concordance(root, reproduced, recode, causes=None):
    original = index_values(load_yaml(root / "intake/original_values.yaml", printed=True))
    raw_primary = load_yaml(reproduced, printed=True)
    primary = index_values(raw_primary)
    primary_stored = load_typed(reproduced, primary)
    independent = index_values(load_yaml(recode, printed=True)) if recode else {}
    independent_stored = load_typed(recode, independent) if recode else {}
    if not original:
        raise ValueError("no original values")
    state = read_json(root / "state/pipeline.json") if (root / "state/pipeline.json").is_file() else {}
    raw_meta = raw_primary if isinstance(raw_primary, dict) else {}
    if raw_meta.get("anchor_mode") is not None and raw_meta["anchor_mode"] not in ANCHOR_MODES:
        raise ValueError(f"anchor_mode must be one of {ANCHOR_MODES}, got {raw_meta['anchor_mode']!r}")
    default_anchor = state.get("anchor_mode") or (
        "methods_recode" if (state.get("original_lang") == "none" or state.get("original_code") is False)
        else ("translated" if state.get("translated") else "native")
    )
    anchor_mode = raw_meta.get("anchor_mode") or default_anchor
    original_lang = raw_meta.get("original_lang") or state.get("original_lang") or state.get("lang")
    v1 = (root / "protocol/checks.json").is_file()
    if v1:
        strict_rows(original.keys(), primary, "anchor")
        if recode:
            strict_rows(original.keys(), independent, "recode")
    attributions = (load_yaml(causes) or {}) if causes else {}
    unknown = sorted(set(attributions) - set(original))
    if unknown:
        raise ValueError(f"causes name unknown targets: {unknown}")
    comparisons = {}
    for key, source in original.items():
        row = primary.get(key)
        label, reason, metrics = compare_detail(source, row)
        external = (row or {}).get("cause_code") in UNAVAILABLE_CODES
        item = {"label": label, "reason": reason, **metrics, "cause": (row or {}).get("cause"),
                "original": source, "reproduced": primary_stored.get(key)}
        item["paper_vs_anchor"] = {"label": label, "reason": reason, **metrics,
                                   **({"unavailable": True, "cause_code": row.get("cause_code")} if external else {})}
        if recode:
            other = independent.get(key)
            paper_label, paper_reason, paper_metrics = compare_detail(source, other)
            config = {k: v for k, v in source.items() if k in ("kind", "type", "method", "alpha")}
            run_label, run_reason, run_metrics = compare_detail({**config, **(row or {})}, other, machine=True)
            other_external = (other or {}).get("cause_code") in UNAVAILABLE_CODES
            item.update(recode=independent_stored.get(key),
                        paper_vs_recode={"label": paper_label, "reason": paper_reason, **paper_metrics,
                                         **({"unavailable": True, "cause_code": other.get("cause_code")} if other_external else {})})
            unavail_code = (row or {}).get("cause_code") if external else (other or {}).get("cause_code") if other_external else None
            item["anchor_vs_recode" if v1 else "rerun"] = {
                "label": run_label, "reason": run_reason, **run_metrics,
                **({"unavailable": True, "cause_code": unavail_code} if external or other_external else {})}
        for pair, why in (attributions.get(key) or {}).items():
            if pair not in item or not isinstance(why, dict) or not why.get("cause") or not why.get("evidence"):
                raise ValueError(f"cause for {key}.{pair} needs a known comparison, cause and evidence")
            item[pair]["attribution"] = {"cause": why["cause"], "evidence": why["evidence"]}
        comparisons[key] = item
    labels = [x["label"] for x in comparisons.values() if not (v1 and x["paper_vs_anchor"].get("unavailable"))]
    paper = max(labels, key=AXIS_A.index) if labels else NOT_REPRODUCIBLE
    paper_rule = (
        ("mechanical worst primary-recode label over computable targets" if anchor_mode == "methods_recode"
         else "mechanical worst original-code label over computable targets")
        if v1 else "worst per-value original-code classification"
    )
    result = {"paper_label": paper, "paper_rule": paper_rule, "values": comparisons}
    if v1:
        pairs = ("paper_vs_anchor", *(("paper_vs_recode", "anchor_vs_recode") if recode else ()))
        result["summary"] = {pair: tally(comparisons, pair) for pair in pairs}
        result["numerical_summary"] = {pair: tally_numerical(comparisons, pair) for pair in pairs}
        result["anchor_mode"] = anchor_mode
        if original_lang:
            result["original_lang"] = original_lang
        result["reproduction_scope"] = "partial" if result["summary"]["paper_vs_anchor"]["unavailable_source_records"] else "full"
        result["unattributed"] = sorted(
            f"{key}.{pair}" for key, item in comparisons.items() for pair in pairs
            if item[pair]["label"] != EXACT and not item[pair].get("unavailable") and "attribution" not in item[pair])
    return result


def load_runs(root):
    runs = {}
    for path in sorted((root / "results/tier1").glob("*.json")):
        run = read_json(path)
        key = run.get("id")
        if key in runs or key != path.stem:
            raise ValueError(f"{path.name}: the id field must equal the file name and be unique")
        runs[key] = run
    return runs


def v1_plan(root):
    import claim_rules
    path = root / "protocol/checks.json"
    plan = read_json(path)
    claim_rules.validate(plan, index_values(load_yaml(root / "intake/targets.yaml")))
    return claim_rules, plan, sha(path)


def check_results(root):
    rules, plan, digest = v1_plan(root)
    runs = load_runs(root)
    if set(runs) != {c["id"] for c in plan["checks"]}:
        raise ValueError(f"results/tier1 holds {sorted(runs)}; the plan locks {[c['id'] for c in plan['checks']]}")
    for check in plan["checks"]:
        rules.validate_result(check, runs[check["id"]], digest)
    return {"checks": sorted(runs)}


def verdicts(root):
    from lock_plan import lock_metadata
    rules, plan, digest = v1_plan(root)
    judgements = read_json(root / "review/judgements.json")
    legs, claims = rules.evaluate(plan, load_runs(root), judgements, digest)
    unknown = set(judgements.get("legs", {})) - set(legs)
    if unknown:
        raise ValueError(f"judgements.json names unknown legs: {sorted(unknown)}")
    conc = read_json(root / "results/concordance.json")
    if conc.get("unattributed"):
        raise ValueError(f"concordance values without an attributed cause or explicit unresolved status: {conc['unattributed'][:10]}")
    for plan_claim in plan["claims"]:
        cid = plan_claim["id"]
        judged = judgements.get("claims", {}).get(cid)
        if not isinstance(judged, dict) or not str(judged.get("takeaway", "")).strip():
            raise ValueError(f"judgements.json needs claims.{cid}.takeaway")
        rows = {k: conc["values"][k] for k in plan_claim["statistic_ids"]}
        claims[cid].update(takeaway=judged["takeaway"], limits=judged.get("limits", []), departures=judged.get("departures", []),
                           contested=judged.get("contested"), known_result=judged.get("known_result"),
                           axis_a=tally(rows, "paper_vs_anchor"))
    choices = {}
    for choice in plan.get("choices", []):
        judged = judgements.get("choices", {}).get(choice["id"])
        if not isinstance(judged, dict) or judged.get("position") not in rules.POSITIONS or not judged.get("basis"):
            raise ValueError(f"judgements.json needs choices.{choice['id']} with position and basis")
        if judged["position"] != choice["provisional_position"] and not judged.get("change_reason"):
            raise ValueError(f"{choice['id']}: a changed position needs change_reason")
        choices[choice["id"]] = {"statement": choice["statement"], "claims": choice["claims"],
                                 "provisional_position": choice["provisional_position"], "judged": True, **judged}
    for group, known in (("claims", claims), ("choices", choices)):
        extra = set(judgements.get(group, {})) - set(known)
        if extra:
            raise ValueError(f"judgements.json names unknown {group}: {sorted(extra)}")
    partial = conc.get("reproduction_scope") == "partial" or any(c.get("availability", "open") != "open" for c in claims.values())
    out = {"contract": "1.0", "study": root.name, "anchor_mode": conc.get("anchor_mode", "native"),
           "reproduction_scope": "partial" if partial else "full",
           "lock": lock_metadata(root), "claims": claims, "checks": legs, "choices": choices}
    if conc.get("original_lang"):
        out["original_lang"] = conc["original_lang"]
    return out


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = parser.add_subparsers(dest="action", required=True)
    for name in ("concordance", "check-results", "verdicts"):
        command = sub.add_parser(name)
        command.add_argument("--study", required=True, type=Path)
        command.add_argument("--out", type=Path, help="Override results/<subcommand>.json")
        if name == "concordance":
            command.add_argument("--reproduced", type=Path, help="Default results/repro_anchor.json")
            command.add_argument("--recode", type=Path, help="Default results/repro_recode.json when present")
            command.add_argument("--causes", type=Path, help="Attributed causes YAML (default analysis/04_tier2/concordance_causes.yaml when present)")
        if name == "verdicts":
            command.add_argument("--check", action="store_true", help="Compare with the saved file without writing")
    args = parser.parse_args()
    root = args.study.resolve()
    v1 = (root / "protocol/checks.json").is_file()
    try:
        from blind_seal import verify_tier1_lock
        verify_tier1_lock(root)
        if args.action == "concordance":
            default = lambda given, rel: given or ((root / rel) if v1 and (root / rel).is_file() else None)
            reproduced = default(args.reproduced, "results/repro_anchor.json")
            if reproduced is None:
                raise ValueError("no recomputed values: supply --reproduced")
            result = concordance(root, reproduced, default(args.recode, "results/repro_recode.json"),
                                 default(args.causes, "analysis/04_tier2/concordance_causes.yaml"))
        elif args.action == "check-results":
            result = check_results(root)
            print(f"Valid: {', '.join(result['checks']) or 'no Tier 1 checks'}")
            return
        elif v1:
            result = verdicts(root)
        else:
            from archive.legacy_verdicts import verdicts as legacy
            result = legacy(root)
        out = args.out or root / f"results/{args.action}.json"
        if getattr(args, "check", False):
            if read_json(out) != result:
                raise ValueError(f"{out.name} differs from a fresh evaluation")
        else:
            save_json(out, result)
    except (OSError, KeyError, TypeError, AttributeError, ValueError, ArithmeticError) as exc:
        parser.exit(1, f"{args.action} failed: {exc}\n")
    print(f"Computed {args.action} for {root.name}")


if __name__ == "__main__":
    main()
