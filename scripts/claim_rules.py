#!/usr/bin/env python3
"""Executable check and claim rules for version 1.0 studies.

protocol/checks.json holds the locked rules; results/tier1/<check>.json holds saved
estimates. Nothing here reads prose or asks a model: the same files always give the same
labels. Schemas are in rubrics/result_contract.md and meanings in
rubrics/verdict_calibration.md.

  python3 claim_rules.py --checks protocol/checks.json --targets intake/targets.yaml
validates a plan's handoff file.
"""
import argparse
from decimal import Decimal, InvalidOperation
from pathlib import Path
import re

from reconcile_values import index_values, load_yaml
from update_tasks import read_json

D = Decimal
STANDINGS = ("correction", "equally_defensible", "stress_test")
RELATIONS = ("same_estimand", "changed_estimand", "diagnostic")
BLINDINGS = ("outcome_blind", "prior_informed")
AVAILABILITIES = ("open", "partial", "restricted")
CHECK_LABELS = ("holds", "weakened_smaller", "weakened_uncertain", "indeterminate", "does_not_hold")
CLAIM_LABELS = ("Robust", "Qualified", "Fragile", "Not supported", "Indeterminate", "Untested")
POSITIONS = ("Error", "Inferior", "Equally defensible", "Original preferred")
CLAIM_ID = re.compile(r"C\d+(?:-[A-Z])?")
SECONDARY_CLAIM_ID = re.compile(r"SC\d+(?:-[A-Z])?")
CHECK_ID = re.compile(r"T1-\d{2}")
# Elapsed time never decides what evidence is collected, so a plan may not encode a cap.
TIME_CAP = re.compile(r"(?:^|_)(?:minutes|seconds|hours|timeout|time_limit|wall_?clock|max_time|deadline)(?:$|_)", re.I)


def dec(value):
    if isinstance(value, bool):
        raise ValueError("expected a number, got a boolean")
    try:
        n = D(str(value).strip().replace("−", "-"))
    except InvalidOperation as exc:
        raise ValueError(f"expected a finite number, got {value!r}") from exc
    if not n.is_finite():
        raise ValueError("nonfinite numeric input")
    return n


def interval(row, key="ci"):
    ci = row.get(key) if isinstance(row, dict) else None
    if not isinstance(ci, (list, tuple)) or len(ci) != 2:
        raise ValueError(f"expected {key}: [lower, upper]")
    lo, hi = map(dec, ci)
    if lo > hi:
        raise ValueError(f"reversed bounds in {key}")
    return lo, hi


def leg_id(check, leg):
    return f"{check['id']}-{leg['claim']}"


def need(condition, message):
    if not condition:
        raise ValueError(message)


def text(value):
    return isinstance(value, str) and bool(value.strip())


def validate_rule(rule, where):
    need(isinstance(rule, dict), f"{where}: rule must be an object")
    kind = rule.get("type")
    if kind == "directional":
        need(rule.get("direction") in ("positive", "negative"), f"{where}: direction must be positive or negative")
        margin = rule.get("margin")
        need(isinstance(margin, dict), f"{where}: margin must be an object")
        basis = margin.get("basis")
        need(basis in ("paper", "external", "observed_benchmark"), f"{where}: unknown margin basis {basis!r}")
        need(text(margin.get("source")), f"{where}: margin needs a source")
        if basis == "observed_benchmark":
            need(0 < dec(margin.get("fraction", "0.5")) <= 1, f"{where}: margin fraction must lie in (0, 1]")
        else:
            need(dec(margin.get("value")) > 0, f"{where}: margin value must be positive")
    elif kind == "equivalence":
        margin = rule.get("margin")
        need(isinstance(margin, dict), f"{where}: equivalence needs a margin object")
        need(margin.get("basis") in ("paper", "external"), f"{where}: an equivalence margin must come from the paper "
             "or an external source; a margin estimated from the same sample needs a joint contrast tested as "
             "an ordinary directional or equivalence cell against a fixed bound")
        need(text(margin.get("source")), f"{where}: margin needs a source")
        need(dec(margin.get("value")) > 0, f"{where}: equivalence margin must be positive")
        need(50 <= dec(rule.get("interval_level")) < 100, f"{where}: state interval_level, such as 90 for two one-sided 5% tests")
    elif kind == "bayes_factor":
        need(rule.get("claim") in ("alternative", "null"), f"{where}: Bayes factor claim must be alternative or null")
        need(1 < dec(rule.get("moderate", 3)) <= dec(rule.get("claimed", 10)), f"{where}: need 1 < moderate <= claimed")
    elif kind == "judgement":
        need(text(rule.get("text")), f"{where}: a judgement rule needs its locked text")
        need(text(rule.get("why_not_executable")), f"{where}: say why the rule cannot be executed")
    else:
        raise ValueError(f"{where}: unknown rule type {kind!r}")


def validate_logic(logic, size, where):
    if logic in ("all", "any"):
        return
    need(isinstance(logic, dict) and set(logic) == {"min"} and isinstance(logic["min"], int)
         and 1 <= logic["min"] <= size, f"{where}: cell_logic must be all, any or {{\"min\": k}}")


def find_caps(node, path=""):
    if isinstance(node, dict):
        for key, value in node.items():
            if TIME_CAP.search(key):
                yield f"{path}.{key}"
            yield from find_caps(value, f"{path}.{key}")
    elif isinstance(node, list):
        for i, value in enumerate(node):
            yield from find_caps(value, f"{path}[{i}]")


def validate(plan, target_ids=None):
    """Raise ValueError on the first contract breach; return advisory notes."""
    notes = []
    need(isinstance(plan, dict) and plan.get("contract") == "1.0", 'checks.json needs "contract": "1.0"')
    caps = list(find_caps(plan))
    need(not caps, f"remove elapsed-time fields: {', '.join(caps)}")
    claims = {}
    need(isinstance(plan.get("claims"), list) and plan["claims"], "list at least one claim")
    for claim in plan["claims"]:
        cid = claim.get("id", "")
        need(bool(CLAIM_ID.fullmatch(cid)) and cid not in claims, f"bad or duplicate claim ID {cid!r}")
        for field in ("text", "quote", "logic"):
            need(text(claim.get(field)), f"{cid}: missing {field}")
        need(claim.get("page") not in (None, ""), f"{cid}: missing page")
        stats = claim.get("statistic_ids")
        need(isinstance(stats, list) and stats, f"{cid}: statistic_ids must list the reported values the claim rests on")
        if target_ids is not None:
            unknown = sorted(set(stats) - set(target_ids))
            need(not unknown, f"{cid}: statistic IDs absent from targets.yaml: {', '.join(unknown)}")
        unresolved = claim.get("unresolved_threats", [])
        need(isinstance(unresolved, list) and all(text(x) for x in unresolved), f"{cid}: unresolved_threats must be a list of sentences")
        availability = claim.get("availability", "open")
        need(availability in AVAILABILITIES, f"{cid}: availability must be one of {AVAILABILITIES}")
        if availability == "partial":
            need(bool(unresolved), f"{cid}: partial availability requires unresolved_threats naming the restricted or unreleased component")
        if availability == "restricted":
            need(text(claim.get("untested_reason")), f"{cid}: restricted availability requires untested_reason")
        claims[cid] = claim
    secondary = {}
    raw_secondary = plan.get("secondary_claims", [])
    need(isinstance(raw_secondary, list), "secondary_claims must be a list")
    for item in raw_secondary:
        need(isinstance(item, dict), "each secondary claim must be an object")
        sid = item.get("id", "")
        need(isinstance(sid, str) and bool(SECONDARY_CLAIM_ID.fullmatch(sid)) and sid not in secondary and sid not in claims,
             f"bad or duplicate secondary claim ID {sid!r}")
        for field in ("text", "quote"):
            need(text(item.get(field)), f"{sid}: missing {field}")
        need(item.get("page") not in (None, ""), f"{sid}: missing page")
        secondary[sid] = item
    all_claims = {**claims, **secondary}
    choices = {}
    for choice in plan.get("choices", []):
        key = choice.get("id", "")
        need(re.fullmatch(r"B\d+", key) and key not in choices, f"bad or duplicate choice ID {key!r}")
        need(text(choice.get("statement")) and text(choice.get("would_change_if")), f"{key}: give statement and would_change_if")
        need(choice.get("provisional_position") in POSITIONS, f"{key}: provisional_position must be one of {POSITIONS}")
        need(isinstance(choice.get("claims"), list) and choice["claims"] and set(choice["claims"]) <= set(all_claims), f"{key}: unknown claims")
        choices[key] = choice
    checks = plan.get("checks")
    need(isinstance(checks, list), "checks must be a list (it may be empty)")
    need(len(checks) <= 8 or text(plan.get("portfolio_reason")), "more than eight checks needs portfolio_reason")
    seen, core_by_claim, drivers, used_secondary = set(), {c: [] for c in claims}, set(), set()
    for check in checks:
        key = check.get("id", "")
        need(bool(CHECK_ID.fullmatch(key)) and key not in seen, f"bad or duplicate check ID {key!r}")
        seen.add(key)
        for field in ("threat", "assumption", "change"):
            need(text(check.get(field)), f"{key}: missing {field}")
        origin = check.get("origin")
        need(isinstance(origin, list) and origin and all(isinstance(o, str) and re.fullmatch(r"memo_[abc]|X-\d{2}|prior_knowledge", o) for o in origin),
             f"{key}: origin must list memo_a, memo_b, memo_c, prior_knowledge or external candidate IDs")
        blinding = check.get("blinding", "outcome_blind")
        need(blinding in BLINDINGS, f"{key}: blinding must be one of {BLINDINGS}")
        if "prior_knowledge" in origin:
            need(blinding == "prior_informed", f"{key}: checks originating from prior_knowledge must declare blinding 'prior_informed'")
        need(isinstance(check.get("gates"), list), f"{key}: gates must be a list (empty if none apply)")
        fallbacks = check.get("fallbacks", [])
        need(all(text(f.get("id")) and text(f.get("spec")) and text(f.get("gate")) for f in fallbacks),
             f"{key}: each fallback needs id, spec and the gate whose failure triggers it")
        need(check.get("choice") is None or check["choice"] in choices, f"{key}: unknown choice")
        need(isinstance(check.get("legs"), list) and check["legs"], f"{key}: needs at least one leg")
        for leg in check["legs"]:
            target = leg.get("claim")
            need(target in all_claims, f"{key}: leg names an unknown claim")
            where = leg_id(check, leg)
            need(where not in seen, f"duplicate leg {where}")
            seen.add(where)
            need(leg.get("standing") in STANDINGS, f"{where}: unknown standing")
            need(leg.get("estimand_relation") in RELATIONS, f"{where}: unknown estimand_relation")
            need(leg.get("role") in ("core", "separate"), f"{where}: role must be core or separate")
            need(text(leg.get("standing_basis")), f"{where}: missing standing_basis")
            cells = leg.get("cells")
            need(isinstance(cells, list) and cells and len(set(cells)) == len(cells) and all(map(text, cells)),
                 f"{where}: list unique cell names")
            validate_logic(leg.get("cell_logic"), len(cells), where)
            validate_rule(leg.get("rule"), where)
            is_secondary = target in secondary
            if is_secondary:
                used_secondary.add(target)
                need(leg["role"] == "separate", f"{where}: secondary-claim legs must have role 'separate'")
            eligible = (not is_secondary) and leg["estimand_relation"] == "same_estimand" and leg["standing"] != "stress_test"
            if blinding == "prior_informed" and leg["standing"] == "equally_defensible":
                need(leg["role"] == "separate", f"{where}: prior_informed equally_defensible legs must have role 'separate' so prior data peeking cannot downgrade an outcome-blind claim verdict")
                eligible = False
            need(leg["role"] != "core" or eligible, f"{where}: only same-estimand corrections and equally defensible checks are core")
            need(leg["role"] == "core" or not eligible or text(leg.get("separate_reason")),
                 f"{where}: an eligible leg kept out of the claim verdict needs separate_reason")
            if leg["role"] == "core":
                core_by_claim[leg["claim"]].append(where)
                if leg["standing"] == "equally_defensible":
                    driver = (leg["claim"], check["assumption"].strip().casefold())
                    need(driver not in drivers, f"{where}: one equally defensible check per assumption may drive a claim")
                    drivers.add(driver)
    unused_secondary = sorted(set(secondary) - used_secondary)
    need(not unused_secondary, f"secondary_claims without any check leg: {', '.join(unused_secondary)}")
    for cid, core in core_by_claim.items():
        if claims[cid].get("availability", "open") == "restricted":
            need(not core, f"{cid}: restricted-data claim cannot have core checks")
        if not core:
            need(text(claims[cid].get("untested_reason")), f"{cid}: no core check, so state untested_reason")
            notes.append(f"{cid} has no core check and will read Untested")
    for field in ("considered_not_run", "dissent"):
        need(isinstance(plan.get(field), list), f"{field} must be a list (it may be empty)")
    need(all(text(r.get("proposal")) and text(r.get("reason")) for r in plan["considered_not_run"]),
         "considered_not_run rows need proposal and reason")
    return notes


# ---- Cell rules -----------------------------------------------------------------------

def directional(rule, cell):
    alt = cell["alternative"]
    b1 = dec(alt.get("estimate"))
    lo, hi = interval(alt)
    sign = 1 if rule["direction"] == "positive" else -1
    margin = rule["margin"]
    descriptive = margin["basis"] == "observed_benchmark"
    anchor = cell.get("anchor") or {}
    b0 = sign * dec(anchor.get("estimate"))
    alo, ahi = interval(anchor)
    if sign < 0:
        b1, lo, hi = -b1, -hi, -lo
    if descriptive:
        if b0 <= 0:
            return "indeterminate", {"reason": "the rerun anchor does not lie in the claimed direction, so no benchmark exists"}
        delta = dec(margin.get("fraction", "0.5")) * b0
    else:
        delta = dec(margin["value"])
    detail = {"margin": float(delta), "margin_scope": "descriptive benchmark" if descriptive else "fixed margin"}
    if hi < 0:
        return "does_not_hold", {**detail, "basis": "interval lies wholly in the opposite direction"}
    if lo > 0:
        return ("holds" if b1 >= delta else "weakened_smaller"), detail
    excluded = hi < delta
    if descriptive and "benchmark_difference_ci" in alt:
        # Joint interval for (alternative - fraction x anchor), on the reported scale.
        jlo, jhi = interval(alt, "benchmark_difference_ci")
        excluded = (jhi if sign > 0 else -jlo) < 0
        detail["margin_scope"] = "joint uncertainty modelled"
    if excluded:
        return "does_not_hold", {**detail, "basis": "interval includes zero and excludes the stated margin"}
    return ("weakened_uncertain" if hi - lo <= D("1.5") * (ahi - alo) else "indeterminate"), detail


def equivalence(rule, cell):
    """A claim of absence needs an interval inside the margin; including zero is not enough."""
    alt = cell["alternative"]
    lo, hi = interval(alt)
    if "ci_level" not in alt or dec(alt["ci_level"]) != dec(rule["interval_level"]):
        raise ValueError("equivalence cells must report ci_level equal to the locked interval_level")
    delta = dec(rule["margin"]["value"])
    if lo >= -delta and hi <= delta:
        return "holds", {"margin": float(delta)}
    if lo > 0 or hi < 0:
        beyond = abs(dec(alt.get("estimate"))) >= delta
        return ("does_not_hold" if beyond else "weakened_uncertain"), {"margin": float(delta)}
    return "indeterminate", {"margin": float(delta), "reason": "interval includes zero and reaches beyond the margin"}


def bayes_factor(rule, cell):
    bf = dec(cell["alternative"].get("bf10"))
    if bf <= 0:
        raise ValueError("bf10 must be positive")
    support = 1 / bf if rule["claim"] == "null" else bf
    moderate = dec(rule.get("moderate", 3))
    if support >= dec(rule.get("claimed", 10)):
        return "holds", {}
    if support >= moderate:
        return "weakened_smaller", {}
    if support > 1 / moderate:
        return "indeterminate", {"reason": "the Bayes factor does not discriminate between the hypotheses"}
    return "does_not_hold", {}


CELL_RULES = {"directional": directional, "equivalence": equivalence, "bayes_factor": bayes_factor}


def combine(labels, logic):
    """Weakest label still needed to satisfy the locked cell logic."""
    needed = len(labels) if logic == "all" else 1 if logic == "any" else logic["min"]
    for level in CHECK_LABELS:
        needed -= labels.count(level)
        if needed <= 0:
            return level
    raise ValueError("invalid cell logic")


# ---- Results --------------------------------------------------------------------------

class Incomplete(ValueError):
    """Required computation is unfinished; no label may be produced."""


def validate_result(check, run, checks_sha=None):
    key = check["id"]
    need(run.get("id") == key, f"{key}: result id {run.get('id')!r} differs from the plan")
    if run.get("execution_status") != "complete":
        raise Incomplete(f"{key}: execution_status is {run.get('execution_status')!r}; resume it before labelling")
    if checks_sha:
        need(run.get("checks_sha256") == checks_sha, f"{key}: checks_sha256 differs from the locked checks.json")
    cells = run.get("cells")
    need(isinstance(cells, dict), f"{key}: cells must be an object")
    wanted = {c for leg in check["legs"] for c in leg["cells"]}
    missing = sorted(wanted - set(cells))
    if missing:
        raise Incomplete(f"{key}: missing cells {', '.join(missing)}")
    fallbacks = {f["id"]: f for f in check.get("fallbacks", [])}
    for name in sorted(wanted):
        cell, where = cells[name], f"{key}.{name}"
        need(cell.get("evidence_status") in ("eligible", "infeasible"), f"{where}: evidence_status must be eligible or infeasible")
        if cell["evidence_status"] == "infeasible":
            need(cell.get("cause") in ("nonidentified", "insufficient_data", "unavailable_inputs", "failed_diagnostics"),
                 f"{where}: infeasible needs an evidence cause")
            need(text(cell.get("reason")), f"{where}: infeasible needs a concrete reason")
            continue
        need(isinstance(cell.get("gate"), dict) and cell["gate"].get("pass") is True,
             f"{where}: an eligible cell must have passed its locked acceptance gate")
        route = cell.get("route")
        if route != "primary":
            need(route in fallbacks, f"{where}: route {route!r} is not a locked fallback")
            failed = cell.get("primary_gate", {})
            need(failed.get("fit_completed") is True and failed.get("pass") is False and text(failed.get("observed")),
                 f"{where}: a fallback needs the completed primary fit and the gate it failed; an interruption is not a gate failure")


def label_leg(check, leg, run, judged):
    """Return the recorded leg with its executable label, or the judged label where locked as such."""
    key = leg_id(check, leg)
    cells, labels = {}, []
    for name in leg["cells"]:
        cell = run["cells"][name]
        if cell["evidence_status"] == "infeasible":
            result = ("indeterminate", {"reason": cell["reason"], "cause": cell["cause"]})
        elif leg["rule"]["type"] == "judgement":
            result = (judged["cells"][name], {})
            need(result[0] in CHECK_LABELS, f"{key}.{name}: unknown judged label")
        else:
            result = CELL_RULES[leg["rule"]["type"]](leg["rule"], cell)
        labels.append(result[0])
        cells[name] = {"label": result[0], "evidence_status": cell["evidence_status"], "route": cell.get("route"), **result[1]}
    eligible = sum(c["evidence_status"] == "eligible" for c in cells.values())
    return {"check": check["id"], "claim": leg["claim"], "result": f"results/tier1/{check['id']}.json",
            "threat": check["threat"], "change": check["change"], "standing": leg["standing"],
            "blinding": check.get("blinding", "outcome_blind"),
            "estimand_relation": leg["estimand_relation"], "role": leg["role"], "choice": check.get("choice"),
            "rule": leg["rule"]["type"], "basis": "judgement" if leg["rule"]["type"] == "judgement" else "computed",
            "evidence": "eligible" if eligible == len(cells) else "partial" if eligible else "infeasible",
            "label": combine(labels, leg["cell_logic"]), "cells": cells}


def aggregate(legs, unresolved_threats=()):
    """Claim label from its core legs. Any unresolved necessary test rules out Robust."""
    core = [leg for leg in legs if leg["role"] == "core"]
    tested = [leg for leg in core if leg["evidence"] != "infeasible"]
    if not tested:
        return "Untested"
    labels = {s: [leg["label"] for leg in core if leg["standing"] == s] for s in ("correction", "equally_defensible")}
    if "does_not_hold" in labels["correction"]:
        return "Not supported"
    if "does_not_hold" in labels["equally_defensible"]:
        return "Fragile"
    if "indeterminate" in labels["correction"]:
        return "Indeterminate"
    every = labels["correction"] + labels["equally_defensible"]
    if all(label == "indeterminate" for label in every):
        return "Indeterminate"
    if any(label != "holds" for label in every) or unresolved_threats:
        return "Qualified"
    return "Robust"


def scope_sentence(claim, label, legs):
    """Name what was tested, so a label never travels without its coverage."""
    core = [leg for leg in legs if leg["role"] == "core"]
    if label == "Untested":
        return "No eligible check tested this claim: " + (
            claim.get("untested_reason") or "every planned core check was infeasible") + "."
    held = [leg for leg in core if leg["label"] == "holds"]
    other = [leg for leg in core if leg["label"] != "holds"]
    parts = []
    if held:
        threats = "; ".join(leg["threat"].rstrip(".") for leg in held)
        parts.append(f"Withstood {len(held)} of {len(core)} core check{'s' if len(core) != 1 else ''}: {threats}.")
    else:
        parts.append(f"Withstood 0 of {len(core)} core check{'s' if len(core) != 1 else ''}.")
    if other:
        words = {"weakened_smaller": "smaller estimate", "weakened_uncertain": "less certain estimate",
                 "indeterminate": "unresolved", "does_not_hold": "did not hold"}
        parts.append("Others: " + "; ".join(f"{leg['threat'].rstrip('.')} ({words[leg['label']]})" for leg in other) + ".")
    if claim.get("unresolved_threats"):
        parts.append("Not testable here: " + "; ".join(t.rstrip(".") for t in claim["unresolved_threats"]) + ".")
    prior_core = [leg for leg in core if leg.get("blinding") == "prior_informed"]
    if prior_core:
        parts.append(f"Includes {len(prior_core)} prior-critique correction{'s' if len(prior_core) != 1 else ''} (not outcome-blind to prior published results).")
    return " ".join(parts)


def evaluate(plan, runs, judgements, checks_sha=None):
    """Compute every leg and claim. Raises Incomplete rather than labelling unfinished work."""
    need(set(runs) == {c["id"] for c in plan["checks"]}, "Tier 1 result IDs differ from the locked plan: "
         f"missing {sorted({c['id'] for c in plan['checks']} - set(runs))}, extra {sorted(set(runs) - {c['id'] for c in plan['checks']})}")
    legs = {}
    for check in plan["checks"]:
        run = runs[check["id"]]
        validate_result(check, run, checks_sha)
        for leg in check["legs"]:
            key = leg_id(check, leg)
            judged = judgements.get("legs", {}).get(key)
            if leg["rule"]["type"] == "judgement":
                need(isinstance(judged, dict) and text(judged.get("rationale")), f"{key}: locked as a judgement; judgements.json needs cells and rationale")
            else:
                need(judged is None, f"{key}: this leg has an executable rule and may not be judged")
            legs[key] = label_leg(check, leg, run, judged)
            if judged:
                legs[key]["rationale"] = judged["rationale"]
    claims = {}
    for claim in plan["claims"]:
        own = {k: v for k, v in legs.items() if v["claim"] == claim["id"]}
        label = aggregate(list(own.values()), claim.get("unresolved_threats", []))
        core = [k for k, v in own.items() if v["role"] == "core"]
        scopes = sorted({c["margin_scope"] for k in core for c in own[k]["cells"].values() if "margin_scope" in c})
        scope = scope_sentence(claim, label, list(own.values()))
        if "descriptive benchmark" in scopes:
            scope += " Effect size was judged against a fraction of this sample's own estimate, which is descriptive."
        claims[claim["id"]] = {
            "text": claim["text"], "label": label, "scope": scope,
            "availability": claim.get("availability", "open"),
            "basis": "judgement" if any(own[k]["basis"] == "judgement" for k in core) else "computed",
            "core_checks": core, "separate_checks": [k for k in own if k not in core],
            "unresolved": [k for k in core if own[k]["label"] == "indeterminate"] + claim.get("unresolved_threats", []),
            "margin_scope": scopes}
    return legs, claims


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--checks", required=True, type=Path)
    parser.add_argument("--targets", type=Path, help="intake/targets.yaml, to resolve statistic IDs")
    args = parser.parse_args()
    try:
        ids = index_values(load_yaml(args.targets)) if args.targets else None
        notes = validate(read_json(args.checks), ids)
    except (OSError, KeyError, TypeError, AttributeError, ValueError, ArithmeticError) as exc:
        parser.exit(1, f"Plan handoff rejected: {exc}\n")
    for note in notes:
        print("note:", note)
    print("Plan handoff valid")


if __name__ == "__main__":
    main()
