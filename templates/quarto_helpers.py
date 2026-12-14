"""Saved-result lookups and APA formatting for version 1.0 studies (rubrics/result_contract.md).

The Python counterpart of quarto_helpers.R, with the same names and the same tables. The report
reads saved files only and never fits a model. Any missing ID or field stops the render.
"""
import json
import math
from pathlib import Path
import re

import yaml
from IPython.display import Markdown

_bundle = None


def load_repro_bundle(study_root=".."):
    global _bundle
    _bundle = None
    root = Path(study_root)

    def read(name):
        if not (root / name).is_file():
            raise FileNotFoundError(f"Missing input {name}")
        return json.loads((root / name).read_text(encoding="utf-8"))

    def records(folder):
        out = {}
        for path in sorted((root / "results" / folder).glob("*.json")):
            row = json.loads(path.read_text(encoding="utf-8"))
            if row.get("id") != path.stem:
                raise ValueError(f"Result ids in {folder} must equal their file names")
            out[path.stem] = row
        return out

    values = root / "intake/original_values.yaml"
    if not values.is_file():
        raise FileNotFoundError("Missing input intake/original_values.yaml")
    bundle = {  # BaseLoader keeps every printed value exactly as transcribed.
        "original_values": yaml.load(values.read_text(encoding="utf-8"), Loader=yaml.BaseLoader)["values"],
        "anchor": read("results/repro_anchor.json")["values"], "recode": read("results/repro_recode.json")["values"],
        "concordance": read("results/concordance.json"), "verdicts": read("results/verdicts.json"),
        "plan": read("protocol/checks.json"), "state": read("state/pipeline.json"), "packages": read("env/packages.json"),
        "memo_map": read("protocol/proposals/memo_map.json") if (root / "protocol/proposals/memo_map.json").is_file() else None,
        "tier1": records("tier1"), "tier2": records("tier2")}
    if bundle["verdicts"].get("contract") != "1.0":
        raise ValueError("results/verdicts.json is not a version 1.0 ledger")
    _bundle = bundle


def _b():
    if _bundle is None:
        raise RuntimeError("Call load_repro_bundle(study_root) first")
    return _bundle


def _dig(node, *keys, what="value"):
    """Walk keys through nested records; never return None silently."""
    for key in keys:
        node = node.get(key) if isinstance(node, dict) else None
        if node is None:
            raise KeyError(f"Missing {what}: {' > '.join(map(str, keys))}")
    return node


# ---- Lookups ----
def orig_val(id, field="value"):
    out = _dig(_b()["original_values"], id, field, what="original value")
    return re.sub(r"^-(?=[0-9.])", "−", out) if isinstance(out, str) else out


def anchor_val(id, field="value"):
    return _dig(_b()["anchor"], id, field, what="anchor value")


def recode_val(id, field="value"):
    return _dig(_b()["recode"], id, field, what="recode value")


def t1_val(check, *path):
    return _dig(_b()["tier1"], check, "cells", *path, what="Tier 1 result")


def t2_val(ticket, *path):
    return _dig(_b()["tier2"], ticket, *path, what="Tier 2 result")


def t1_status(check, cell):
    return t1_val(check, cell, "evidence_status")


def claim_ids():
    return list(_b()["verdicts"]["claims"])


def claim_field(id, *path):
    return _dig(_b()["verdicts"]["claims"], id, *path, what="claim field")


def check_field(id, *path):
    return _dig(_b()["verdicts"]["checks"], id, *path, what="check field")


def choice_position(id):
    return _dig(_b()["verdicts"]["choices"], id, "position", what="choice")


def verdict_label(id):
    for group in ("claims", "checks"):
        if id in _b()["verdicts"][group]:
            return _dig(_b()["verdicts"][group], id, "label", what="verdict label")
    raise KeyError(f"Missing verdict label for {id}")


def verdict_scope(id):
    """What the claim withstood. Print it wherever a claim label appears without its table."""
    return claim_field(id, "scope")


def lock_info(field="tag"):
    if field not in ("tag", "commit", "locked_at", "plan_sha256"):
        raise KeyError(f"Unknown lock field {field}")
    return _dig(_b()["verdicts"]["lock"], field, what="lock field")


def n_checks():
    return len(_b()["plan"]["checks"])


def n_tier2():
    return len(_b()["tier2"])


def repro_count(label="computable", pair="paper_vs_anchor"):
    return _dig(_b()["concordance"]["summary"], pair, label, what="concordance count")


def repro_unavailable(pair="paper_vs_anchor"):
    return len(_dig(_b()["concordance"]["summary"], pair, what="comparison").get("unavailable_source_records") or [])


def anchor_mode():
    return _b()["concordance"].get("anchor_mode") or "native"


def repro_scope():
    return _b()["verdicts"].get("reproduction_scope") or "full"


def _printed_decimals(orig):
    if orig.get("decimals") is not None:
        return int(orig["decimals"])
    val = re.sub(r"[^0-9.-]", "", str(orig.get("value", "")).replace("−", "-"))
    return len(val.split(".", 1)[1]) if "." in val else 0


def repro_exact_printed(pair="paper_vs_anchor"):
    total = 0
    for x in _b()["concordance"]["values"].values():
        row = x.get(pair) or {}
        if row.get("label") != "Exact":
            continue
        diff = row.get("difference")
        if diff is None or float(diff) <= 0.5 * 10 ** (-_printed_decimals(x.get("original") or {})) + 1e-12:
            total += 1
    return total


def repro_exact_mcse(pair="paper_vs_anchor"):
    return int(repro_count("Exact", pair) - repro_exact_printed(pair))


def repro_numerical_exact(pair="paper_vs_anchor"):
    ns = (_b()["concordance"].get("numerical_summary") or {}).get(pair) or {}
    return int(ns["numerical_exact_tolerance"]) if "numerical_exact_tolerance" in ns else int(repro_count("Exact", pair))


def repro_numerical_printed(pair="paper_vs_anchor"):
    ns = (_b()["concordance"].get("numerical_summary") or {}).get(pair) or {}
    return int(ns["numerical_exact_printed"]) if "numerical_exact_printed" in ns else int(repro_exact_printed(pair))


def repro_diagnostic_flagged(pair="paper_vs_anchor"):
    ns = (_b()["concordance"].get("numerical_summary") or {}).get(pair) or {}
    return int(ns.get("diagnostic_flagged", 0))


def repro_diagnostic_flagged_matching(pair="paper_vs_anchor"):
    ns = (_b()["concordance"].get("numerical_summary") or {}).get(pair) or {}
    return int(ns.get("diagnostic_flagged_matching_numerical", 0))


# ---- Formatting ----
def _number(value):
    if isinstance(value, bool) or value is None:
        raise ValueError("Expected one finite number")
    out = float(value)
    if not math.isfinite(out):
        raise ValueError("Expected one finite number")
    return out


def fmt_num(value, digits=2):
    if not isinstance(digits, int) or isinstance(digits, bool) or digits < 0:
        raise ValueError("digits must be a nonnegative integer")
    out = f"{_number(value):.{digits}f}"
    return out.lstrip("-") if float(out) == 0 else re.sub("^-", "−", out)


def fmt_ci(ci, digits=2):
    lo, hi = ci
    if _number(lo) > _number(hi):
        raise ValueError("Expected ordered [lower, upper]")
    return f"[{fmt_num(lo, digits)}, {fmt_num(hi, digits)}]"


def fmt_est_ci(estimate, lo, hi=None, digits=2, level=95):
    if hi is None:
        lo, hi = lo
    if not 0 < level < 100:
        raise ValueError("Invalid confidence level")
    return f"{fmt_num(estimate, digits)}, {level}% CI {fmt_ci((lo, hi), digits)}"


def fmt_p(p):
    if not 0 <= _number(p) <= 1:
        raise ValueError("p must lie in [0, 1]")
    return "< .001" if float(p) < .001 else "= " + re.sub("^0", "", fmt_num(p, 3))


def fmt_bf(bf10, digits=2):
    if _number(bf10) < 0:
        raise ValueError("BF10 must be nonnegative")
    return f"BF₁₀ = {fmt_num(bf10, digits)}"


def fmt_int(value):
    return f"{round(_number(value)):,}"


def fmt_pct(proportion, digits=1):
    return fmt_num(100 * _number(proportion), digits) + "%"


# ---- Tables (lists of records; print with show_table) ----
def show_table(rows):
    def cell(value):
        return re.sub(r"[\r\n]+", " ", str(value)).replace("|", "&#124;")
    names = list(rows[0])
    lines = [names, [":---"] * len(names), *([row[n] for n in names] for row in rows)]
    return Markdown("\n".join("|" + "|".join(cell(v) for v in line) + "|" for line in lines))


def _empty(text):
    return [{"Entry": text}]


def _words(text):
    return text.replace("_", " ")


def _page(value):
    return "p. " + ", ".join(map(str, value if isinstance(value, list) else [value]))


def _distinct(values):
    return list(dict.fromkeys(values))


def tbl_lock():
    return [{"Field": label, "Value": lock_info(key)} for label, key in
            (("Tag", "tag"), ("Commit", "commit"), ("Locked (UTC)", "locked_at"), ("Plan digest", "plan_sha256"))]


def tbl_claims():
    focal = [{"Claim": x["id"], "What was claimed": x["text"], "Location": _page(x["page"]), "How its parts combine": x["logic"]}
             for x in _b()["plan"]["claims"]]
    secondary = [{"Claim": x["id"], "What was claimed": x["text"], "Location": _page(x["page"]),
                  "How its parts combine": "Secondary claim; diagnostic only, no verdict"}
                 for x in _b()["plan"].get("secondary_claims") or []]
    return (focal + secondary) or _empty("No claims")


def tbl_checks():
    return [{"Check": x["id"], "Claims": ", ".join(leg["claim"] for leg in x["legs"]), "Threat": x["threat"], "Change": x["change"],
             "Standing": "; ".join(_distinct(_words(leg["standing"]) for leg in x["legs"])),
             "Estimand": "; ".join(_distinct(_words(leg["estimand_relation"]) for leg in x["legs"])),
             "Blinding": _words(x.get("blinding") or "outcome_blind")}
            for x in _b()["plan"]["checks"]] or _empty("No eligible check was registered.")


def tbl_registered_checks():
    rows = []
    for x in _b()["plan"]["checks"]:
        roles = _distinct("Primary reanalysis" if leg["role"] == "core" else "Sensitivity" for leg in x["legs"])
        rows.append({"Assumption or threat tested": x["threat"],
                     "Analytical change": x["change"], "Role": " / ".join(roles)})
    return rows or _empty("No eligible check was registered.")


def _memo_author(tag):
    if str(tag) == "prior_knowledge":
        return "Prior published critique"
    m = re.fullmatch(r"memo_([a-z])", str(tag))
    mm = _b().get("memo_map") or {}
    memos = mm.get("memos") if isinstance(mm, dict) else None
    if m and isinstance(memos, dict) and m.group(1) in memos:
        alias = memos[m.group(1)].get("alias", "")
        model = (_b()["state"].get("models") or {}).get(f"2A-{alias}", {}).get("model")
        letter = m.group(1).upper()
        return f"Memo {letter} ({model}, {alias})" if model else f"Memo {letter} ({alias})"
    return _words(tag)


def tbl_origin():
    return [{"Check": x["id"], "Proposed in": "; ".join(map(_memo_author, x["origin"])),
             "Blinding": _words(x.get("blinding") or "outcome_blind")}
            for x in _b()["plan"]["checks"]] or _empty("No eligible check was registered.")


def tbl_scorecard():
    rows = []
    for n, x in _b()["verdicts"]["claims"].items():
        own = [f"{k}: {v['position']}" for k, v in _b()["verdicts"]["choices"].items() if n in v["claims"]]
        a = x["axis_a"]
        n_unavail = len(a.get("unavailable_source_records") or [])
        if a["computable"] == 0 and n_unavail:
            repro = f"Not computable from released records ({n_unavail} restricted/unavailable)"
        else:
            repro = f"{a['Exact']} of {a['computable']} exact"
            if n_unavail:
                repro += f"; {n_unavail} not computable from released records"
        rows.append({"Claim": n, "What was claimed": x["text"], "Reported values reproduced": repro,
                     "Original choices": "; ".join(own) or "None contested", "Verdict": x["label"], "What was tested": x["scope"]})
    return rows or _empty("No claims")


def tbl_summary():
    rows = []
    for n, x in _b()["verdicts"]["claims"].items():
        a = x["axis_a"]
        n_unavail = len(a.get("unavailable_source_records") or [])
        if a["computable"] == 0 and n_unavail:
            repro = f"Unavailable ({n_unavail})"
        else:
            repro = f"{a['Exact']} / {a['computable']}"
            if n_unavail:
                repro += f" (+{n_unavail} unavailable)"
        rows.append({"Claim": n, "Original claim": x["text"], "Reproduced": repro,
                     "Verdict": x["label"], "What was tested": x["scope"]})
    return rows or _empty("No claims")


def _choice_alt(choice_id, x):
    if x.get("alternative"):
        return str(x["alternative"])
    linked = _distinct(ch["change"] for ch in _b()["plan"].get("checks") or [] if ch.get("choice") == choice_id and ch.get("change"))
    return "; ".join(linked) if linked else "—"


def tbl_choices():
    return [{"Choice": n, "Original choice": x["statement"], "Alternative": _choice_alt(n, x), "Claims": ", ".join(x["claims"]),
             "Position before results": x["provisional_position"], "Final position": x["position"], "Basis": x["basis"]}
            for n, x in _b()["verdicts"]["choices"].items()] or _empty("No contested choices")


def _cell_value(value):
    if isinstance(value, str):
        return value
    if isinstance(value, bool) or not isinstance(value, (int, float)) or not math.isfinite(value):
        return "—"
    if isinstance(value, int):
        return str(value)
    return fmt_num(value, 3) if value == 0 or abs(value) >= .001 else f"{value:.2e}"


def tbl_concordance():
    rows = []
    mode = anchor_mode()
    col_anchor = "Primary recode" if mode == "methods_recode" else ("Translated code" if mode == "translated" else "Original code")
    col_vs_anchor = "Reported vs primary recode" if mode == "methods_recode" else ("Reported vs translated code" if mode == "translated" else "Reported vs original code")
    col_recode = "Independent recode" if mode == "methods_recode" else "Recode"
    col_vs_recode = "Reported vs independent recode" if mode == "methods_recode" else "Reported vs recode"
    for n, x in _b()["concordance"]["values"].items():
        def why(pair):
            row = x.get(pair) or {}
            if row.get("unavailable") is True:
                return "restricted data" if row.get("cause_code") == "restricted_data" else "source record unavailable"
            return row.get("label", "—")
        causes = _distinct(((x.get(p) or {}).get("attribution") or {}).get("cause") for p in
                           ("paper_vs_anchor", "paper_vs_recode", "anchor_vs_recode"))
        describes = (x.get("original") or {}).get("describes")
        rows.append({"Value": n + (f": {describes}" if describes else ""), "Reported": orig_val(n),
                     col_anchor: _cell_value((x.get("reproduced") or {}).get("value")),
                     col_recode: _cell_value((x.get("recode") or {}).get("value")),
                     col_vs_anchor: why("paper_vs_anchor"), col_vs_recode: why("paper_vs_recode"),
                     "Attributed cause": "; ".join(c for c in causes if c) or "—"})
    return rows or _empty("No values")


def _estimate(side):
    if not side:
        return "—"
    if side.get("bf10") is not None:
        return fmt_bf(side["bf10"])
    if side.get("estimate") is None:
        return "—"
    return f"{fmt_num(side['estimate'])} {fmt_ci(side['ci'])}"


def tbl_tier1():
    rows = []
    col_anchor = "Primary recode anchor" if anchor_mode() == "methods_recode" else "Original analysis rerun"
    for k, leg in _b()["verdicts"]["checks"].items():
        run = _dig(_b()["tier1"], leg["check"], "cells", what="Tier 1 result")
        for name, cell in leg["cells"].items():
            infeasible = cell.get("evidence_status") == "infeasible"
            rows.append({"Check": k, "Comparison": _words(name), col_anchor: _estimate(run.get(name, {}).get("anchor")),
                         "Alternative": _estimate(run.get(name, {}).get("alternative")),
                         "Evidence": cell["reason"] if infeasible else cell["route"], "Label": cell["label"], "Basis": leg["basis"]})
    return rows or _empty("No eligible check was locked.")


def tbl_tier2():
    return [{"Ticket": n, "Trigger": x["trigger"], "Question": x["question"], "Status": x["status"], "Finding": x["finding"]}
            for n, x in _b()["tier2"].items()] or _empty("No retrospective diagnostic was opened.")


def tbl_considered():
    return [{"Proposal": x["proposal"], "Reason not run": x["reason"]} for x in _b()["plan"]["considered_not_run"]] or _empty("None")


def tbl_dissent():
    return [{"Disagreement": x["point"], "Resolution": x["resolution"]} if isinstance(x, dict) else {"Disagreement": x, "Resolution": ""}
            for x in _b()["plan"]["dissent"]] or _empty("None recorded")


def _credit_for_role(role):
    if role == "3A":
        mode = anchor_mode()
        if mode == "methods_recode":
            return "Formal analysis (primary Methods-based recode)"
        if mode == "translated":
            return "Formal analysis (translated original-code rerun)"
    return _CREDIT_MAP.get(role, f"Pipeline role: {role}")


def tbl_models():
    return [{"Role": n, "Provider": x["provider"], "Model": x["model"], "Effort": ", ".join(map(str, x["options"].values())),
             "CRediT contribution": _credit_for_role(n)}
            for n, x in _b()["state"]["models"].items()] or _empty("None recorded")


_CREDIT_MAP = {
    "coordinator": "Project administration, Supervision",
    "1A": "Data curation, Software (environment)",
    "1B": "Conceptualization (claims and targets)",
    "2A-design": "Methodology (design and theory threats)",
    "2A-data": "Methodology (data-processing threats)",
    "2A-inference": "Methodology (inference threats)",
    "2B": "Methodology (plan synthesis and registration)",
    "2C": "Validation (pre-registration audit)",
    "3A": "Formal analysis (original-code rerun)",
    "3B": "Software, Validation (independent recode)",
    "4A": "Formal analysis, Software, Visualization",
    "4B": "Validation (independent analysis audit)",
    "5": "Writing – original draft",
    "5A": "Writing – original draft (pre-draft blueprint)",
    "5B": "Writing – review & editing (blueprint gate)",
    "5C": "Writing – original draft",
    "6A": "Writing – review & editing (accuracy & spine audit)",
    "6B": "Writing – review & editing (accuracy revision & Claims Ledger)",
    "6C": "Writing – review & editing (direct subtractive editorial polish)",
    "6D": "Validation (diff-scoped accuracy & Claims-Ledger gate)",
    "6E": "Data curation (release packaging)",
    "6F": "Validation (legacy final gate)",
    "7": "Validation (cold clean-room replay)",
    "reviscope-reviewer": "Methodology (independent paper-only review)",
    "reviscope-verifier": "Validation (external review verification)",
}


def tbl_credit():
    by_model = {}
    for role, info in _b()["state"]["models"].items():
        model = info["model"]
        contrib = _credit_for_role(role)
        by_model.setdefault(model, []).append(f"{contrib} [{role}]")
    return [{"Model": m, "CRediT contributions (pipeline roles)": "; ".join(_distinct(cs))} for m, cs in by_model.items()] or _empty("None recorded")


def tbl_packages():
    p = _b()["packages"]
    p = p.get("packages", p) if isinstance(p, dict) else p
    rows = [{"Package": x["name"], "Version": x["version"]} for x in p] if isinstance(p, list) else [
        {"Package": n, "Version": v} for n, v in p.items()]
    return rows or _empty("Base runtime only")
