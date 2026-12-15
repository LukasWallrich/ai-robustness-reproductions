"""Repeat the engine's pairwise comparison in memory, changing one tag only."""
import json
from pathlib import Path
import sys

sys.path.insert(0, str(Path("../../scripts").resolve()))
from verdict_engine import compare_detail

values = json.loads(Path("results/concordance.json").read_text())["values"]
path = Path("results/tier2/T2-02.json")
result = json.loads(path.read_text())
for mediator in ("self", "other"):
    row = values[f"s2m_{mediator}_b"]
    original = {"kind": row["original"]["kind"], **row["reproduced"]}
    recode = row["recode"]
    before = compare_detail(original, recode, machine=True)
    after = compare_detail(dict(original, method=recode["method"]), recode, machine=True)
    assert before[0] == row["anchor_vs_recode"]["label"]
    assert before[1] == "inconsistent estimation methods across runs" and after[0] == "Exact"
    result[mediator]["method_only"] = {
        "original_tag": original["method"],
        "common_tag": recode["method"],
        "before": before[0],
        "after": after[0],
        **after[2],
    }
path.write_text(json.dumps(result, indent=2, allow_nan=False) + "\n")
