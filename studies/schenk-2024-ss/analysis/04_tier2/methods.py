"""Compare in-memory copies only. Preserve both Step 3 files and engine output."""
from collections import Counter
import json
import sys
from pathlib import Path

sys.path.insert(0, "../../scripts")
from verdict_engine import compare_detail, index_values, load_yaml

fits = json.load(sys.stdin)
original = index_values(load_yaml(Path("intake/original_values.yaml"), printed=True))
anchor = index_values(load_yaml(Path("results/repro_anchor.json"), printed=True))
recode = index_values(load_yaml(Path("results/repro_recode.json"), printed=True))
model_ids = {k for k, v in anchor.items() if v["method"] != "closed_form"}
assert model_ids == set(fits["native_inputs"]["targets"]) == set(fits["recode_inputs"]["targets"])
rows = {}
for key in sorted(model_ids):
    config = {k: v for k, v in original[key].items() if k in ("kind", "type", "method", "alpha")}
    left, right = {**config, **anchor[key]}, recode[key]
    before = compare_detail(left, right, machine=True)
    after = compare_detail(left, {**right, "method": left["method"]}, machine=True)
    assert before[1] == "inconsistent estimation methods across runs" and after[1] != before[1]
    native = fits["native_inputs"]["targets"][key]
    independent = fits["recode_inputs"]["targets"][key]
    native_check = compare_detail(left, {**left, "value": native}, machine=True)
    independent_check = compare_detail({**config, **right}, {**right, "value": independent}, machine=True)
    rows[key] = dict(original_label=before[0], common_method_label=after[0],
                     native_refit_label=native_check[0], independent_refit_label=independent_check[0],
                     anchor_method=left["method"], recode_method=right["method"],
                     native_minus_anchor=native - float(left["value"]),
                     independent_minus_recode=independent - float(right["value"]),
                     **after[2])

key = "txt_p14_framing_eq_f"
restored = compare_detail(original[key], {**recode[key], "value": fits["native_inputs"]["targets"][key]})
reproduced = compare_detail(original[key], {**recode[key], "value": fits["recode_inputs"]["targets"][key]})
confirmed = restored[0] == "Exact" and reproduced[0] == "Minor deviation"
ticket = dict(id="T2-01", status="confirmed" if confirmed else "unresolved",
              trigger="Framing test outside its printed interval and incompatible method identifiers",
              question="Does changing only the completed inputs recover the framing test?",
              finding=("The native imputations recover the printed framing test under the recode, and "
                       "matching method identifiers permits numerical comparisons." if confirmed else
                       "The completed inputs do not fully explain the framing discrepancy."),
              model_count=len(rows), comparisons=rows, native_f_label=restored[0],
              counts={k: Counter(row[k] for row in rows.values()) for k in (
                  "common_method_label", "native_refit_label", "independent_refit_label")},
              independent_f_label=reproduced[0], **fits)
path = Path("results/tier2/T2-01.json")
path.parent.mkdir(parents=True, exist_ok=True)
path.write_text(json.dumps(ticket, allow_nan=False, indent=2) + "\n")
