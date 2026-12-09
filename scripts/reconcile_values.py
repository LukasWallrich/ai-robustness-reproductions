#!/usr/bin/env python3
"""Compare two independent transcriptions of the reported values.

Version 1.0: supply --targets intake/targets.yaml, the value-free list both readers
transcribed from. Only the printed value and its decimals are compared, after normalising
minus signs, spaces and inequality glyphs; locators come from the target list. Any optional
method field in targets.yaml must use the controlled lowercase enum (put prose in
method_detail), and every transcribed value is dry-parsed against verdict_engine.py's numeric
and inequality rules so non-machine-readable strings (e.g. spelled-out words or internal
kerning spaces) surface as conflicts before locking. A missing ID is a conflict; an ID
outside the list is reported and dropped. With --targets alone, only the list is validated.
Without --targets (historical prototypes), free-text locators are compared too. A
reconciliation never chooses a side. Exit 1 means adjudication is needed.
"""
import argparse
from pathlib import Path
import re

import yaml

from update_tasks import atomic, save_json


class UniqueLoader(yaml.SafeLoader):
    def construct_mapping(self, node, deep=False):
        result = super().construct_mapping(node, deep)
        if len(result) != len(node.value):
            raise ValueError(f"duplicate YAML key near line {node.start_mark.line + 1}")
        return result


class PrintedLoader(UniqueLoader):
    """Retain numeric scalar spellings, including trailing zeros and decimal places."""


for scalar in ("int", "float"):
    PrintedLoader.add_constructor("tag:yaml.org,2002:" + scalar, PrintedLoader.construct_scalar)


def load_yaml(path, printed=False):
    try:
        return yaml.load(path.read_text(), Loader=PrintedLoader if printed else UniqueLoader)
    except yaml.YAMLError as exc:
        raise ValueError(f"{path}: {exc}") from exc


def index_values(data):
    if isinstance(data, dict):
        data = data.get("values", data)
    if isinstance(data, list):
        result = {}
        for row in data:
            key = row.get("id", row.get("key")) if isinstance(row, dict) else None
            if not isinstance(key, str) or not key or key in result:
                raise ValueError("every value needs a unique string id")
            result[key] = {k: v for k, v in row.items() if k not in ("id", "key")}
    elif isinstance(data, dict) and all(isinstance(k, str) for k in data):
        result = {k: dict(v) if isinstance(v, dict) else {"value": v} for k, v in data.items()}
    else:
        raise ValueError("expected values keyed by ID or a list with id fields")
    for row in result.values():
        if "value" not in row and "printed" in row:
            row["value"] = row["printed"]
    return result


def location(row):
    return {k: row[k] for k in ("anchor", "location", "page", "table", "figure", "cell", "row", "column")
            if k in row}


KINDS = ("count", "pct", "mean", "sd", "coef", "se", "ci_lo", "ci_hi", "df", "p", "bf10", "stat", "other")
METHODS = ("closed_form", "iterative", "optimizer", "mcmc", "bootstrap", "resampling", "bridge_sampling", "bayes_factor")
VALUE_FIELDS = {"value", "printed", "decimals", "estimate", "normalised"}


def is_machine_readable(value):
    """Match verdict_engine.compare_detail's parser so unparseable strings fail before the lock."""
    from verdict_engine import INEQUALITY, dec, normalise
    if value in (None, ""):
        return False
    text = normalise(value)
    if text.endswith("%"):
        text = text[:-1].strip()
    if INEQUALITY.fullmatch(text):
        return True
    try:
        dec(text)
    except ValueError:
        return False
    return True


def load_targets(path):
    """The value-free target list. Any leaked value makes it unusable by the clean-room recode."""
    targets = index_values(load_yaml(path))
    for key, row in targets.items():
        leaked = VALUE_FIELDS & row.keys()
        if leaked:
            raise ValueError(f"{path.name}: {key} contains {', '.join(sorted(leaked))}; the target list is value-free")
        if row.get("kind") not in KINDS or row.get("page") in (None, "") or not row.get("claim") or not row.get("describes"):
            raise ValueError(f"{path.name}: {key} needs kind (one of {', '.join(KINDS)}), page, claim and describes")
        if row.get("method") is not None and row["method"] not in METHODS:
            raise ValueError(
                f"{path.name}: {key} method {row['method']!r} must be one of {', '.join(METHODS)} "
                f"(move prose notes to method_detail)"
            )
    if not targets:
        raise ValueError(f"{path.name}: no targets")
    return targets


def normalise_print(value):
    text = str(value).replace("−", "-").replace("–", "-").replace("\u00a0", " ").replace("≤", "<=").replace("≥", ">=")
    return re.sub(r"\s+", "", text)


def reconcile_to_targets(targets, left, right, rulings=None):
    merged, conflicts = {}, {}
    rulings = rulings or {}
    for key, row in rulings.items():
        if key not in targets or row.get("value") in (None, "") or not row.get("reason"):
            raise ValueError(f"adjudication {key} needs a listed target, value and reason")
        if not is_machine_readable(row["value"]):
            raise ValueError(f"adjudication {key} value {row['value']!r} is not machine-readable")
    for key in sorted(targets):
        a, b, issues = left.get(key), right.get(key), []
        if a is None or b is None:
            issues.append("missing transcription")
        elif a.get("value") in (None, "") or b.get("value") in (None, ""):
            issues.append("empty value")
        else:
            if normalise_print(a["value"]) != normalise_print(b["value"]):
                issues.append("printed values differ")
            if str(a.get("decimals")) != str(b.get("decimals")):
                issues.append("decimals differ")
            if not (is_machine_readable(a["value"]) and is_machine_readable(b["value"])):
                issues.append("value not machine-readable")
        if issues and key in rulings:
            merged[key] = {**targets[key], "value": rulings[key]["value"], "decimals": rulings[key].get("decimals"),
                           "adjudicated": rulings[key]["reason"]}
        elif issues:
            conflicts[key] = {"issues": issues, "a": a, "b": b}
            merged[key] = {"conflict": conflicts[key]}
        else:
            merged[key] = {**targets[key], "value": a["value"], "decimals": a.get("decimals")}
    return merged, conflicts


def read_extracts(paths):
    """Join the files of one reader; an ID may appear once."""
    joined = {}
    for path in paths:
        rows = index_values(load_yaml(path, printed=True))
        if repeated := sorted(joined.keys() & rows.keys()):
            raise ValueError(f"{path.name} repeats {', '.join(repeated)}")
        joined.update(rows)
    return joined


def anchored(loc):
    if isinstance(loc, dict):
        return any(anchored(v) for v in loc.values())
    return isinstance(loc, (int, str)) and bool(str(loc).strip())


def reconcile_strict(left, right):
    merged, conflicts = {}, {}
    for key in sorted(left.keys() | right.keys()):
        a, b = left.get(key), right.get(key)
        issues = []
        if a is None or b is None:
            issues.append("missing transcription")
        else:
            if a.get("value") in (None, "") or b.get("value") in (None, "") or a["value"] != b["value"]:
                issues.append("printed values differ or are missing")
            loc = location(a)
            if not any(anchored(loc.get(k)) for k in ("page", "table", "figure", "anchor", "location")) or loc != location(b):
                issues.append("source anchors differ or are missing")
            for field in sorted((a.keys() | b.keys()) - {"value", *location(a), *location(b)}):
                if a.get(field) != b.get(field):
                    issues.append(f"{field} differs")
        if issues:
            conflicts[key] = {"issues": issues, "a": a, "b": b}
            merged[key] = {"conflict": conflicts[key]}
        else:
            merged[key] = a
    return merged, conflicts


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for key in ("a", "b"):
        parser.add_argument("--" + key, type=Path, action="append", default=[],
                            help="Independent YAML/JSON transcription (repeat for a supplementary file)")
    parser.add_argument("--out", type=Path, help="Report JSON path")
    parser.add_argument("--targets", type=Path, help="Value-free target list (version 1.0 studies)")
    parser.add_argument("--adjudications", type=Path, help="{id: {value, decimals, reason}} settled against the PDF")
    parser.add_argument("--merged", type=Path, help="Merged YAML draft (default: <out>.merged.yaml)")
    args = parser.parse_args()
    try:
        if args.targets and not (args.a or args.b or args.out):
            print(f"{len(load_targets(args.targets))} value-free targets")
            return 0
        if not (args.a and args.b and args.out):
            parser.error("supply --a, --b and --out, or --targets alone")
        merged_path = args.merged or args.out.with_suffix(".merged.yaml")
        paths = (*args.a, *args.b, args.out, merged_path)
        if len({p.resolve() for p in paths}) != len(paths):
            raise ValueError("supply distinct input, report and draft paths")
        left, right = read_extracts(args.a), read_extracts(args.b)
        if not (left or right):
            raise ValueError("empty transcriptions")
        unlisted = []
        if args.targets:
            targets = load_targets(args.targets)
            unlisted = sorted((left.keys() | right.keys()) - targets.keys())
            merged, conflicts = reconcile_to_targets(
                targets, left, right,
                index_values(load_yaml(args.adjudications, printed=True)) if args.adjudications else None)
        else:
            merged, conflicts = reconcile_strict(left, right)
        atomic(merged_path, yaml.safe_dump({"values": merged}, sort_keys=False, allow_unicode=True))
        save_json(args.out, {"agreed": sorted(merged.keys() - conflicts.keys()), "conflicts": conflicts,
                             "unlisted": unlisted, "merged": str(merged_path), "pass": not conflicts})
    except (OSError, ValueError) as exc:
        parser.exit(2, f"Reconciliation failed: {exc}\n")
    print(f"{len(merged) - len(conflicts)} agreed, {len(conflicts)} require adjudication")
    return int(bool(conflicts))


if __name__ == "__main__":
    raise SystemExit(main())
