"""Isolate the effect of Bayes-factor method labels in the official comparator."""
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path("../../scripts").resolve()))
from verdict_engine import compare_detail

def read(path):
    return json.loads(Path(path).read_text())

rows = {}
for target, item in read("results/concordance.json")["values"].items():
    if item["original"].get("method") != "bayes_factor":
        continue
    pairs = {}
    for name, field in [("paper_vs_anchor", "reproduced"), ("paper_vs_recode", "recode")]:
        old_label, old_reason, _ = compare_detail(item["original"], item[field])
        if old_label != item[name]["label"]:
            raise ValueError(f"Comparator differs from baseline for {target}")
        changed = dict(item["original"], method=item[field]["method"])
        label, reason, metrics = compare_detail(changed, item[field])
        pairs[name] = dict(baseline=old_label, harmonised=label, gate_reason=reason,
                           estimate=item[field]["value"], mcse=item[field].get("mcse"), **metrics)
    rows[target] = pairs
changes = sum(c["baseline"] != c["harmonised"] for r in rows.values() for c in r.values())
result = dict(id="T2-02", status="confirmed" if changes else "not_confirmed",
              trigger="Paper and rerun metadata name the Bayes-factor method differently.",
              question="Does the method label itself change the comparison?",
              finding="Harmonising the method label changes the classification for some comparisons." if changes else
                      "Harmonising the method label leaves every classification unchanged.",
              comparisons_changed=changes, targets=rows)
Path("results/tier2/T2-02.json").write_text(json.dumps(result, indent=2, allow_nan=False) + "\n")
