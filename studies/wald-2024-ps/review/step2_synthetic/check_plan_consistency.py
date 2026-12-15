#!/usr/bin/env python3
"""Programmatic consistency check between protocol/checks.json, protocol/tier1_plan.md,
protocol/external_candidates.md, and intake/targets.yaml."""
import json
import re
from pathlib import Path
import yaml

root = Path(".")
checks = json.loads((root / "protocol/checks.json").read_text())
plan_md = (root / "protocol/tier1_plan.md").read_text()
ext_md = (root / "protocol/external_candidates.md").read_text()
targets = yaml.safe_load((root / "intake/targets.yaml").read_text())["values"]

# 1. Check all X-01..X-10 mentioned in tier1_plan.md
x_ids = re.findall(r"^## (X-\d{2})\b", ext_md, re.M)
missing_x_plan = [x for x in x_ids if x not in plan_md]
print("External candidates in external_candidates.md:", x_ids)
print("Missing from tier1_plan.md:", missing_x_plan)

# Check X- candidates in checks.json (either origin or considered_not_run)
x_in_origin = {o for c in checks["checks"] for o in c["origin"] if o.startswith("X-")}
x_in_cnr = {m.group(0) for r in checks["considered_not_run"]
            for m in re.finditer(r"X-\d{2}", r["proposal"] + " " + r["reason"])}
print("X- in checks.json origin:", sorted(x_in_origin))
print("X- in checks.json considered_not_run:", sorted(x_in_cnr))
print("X- missing from checks.json altogether:", sorted(set(x_ids) - x_in_origin - x_in_cnr))

# 2. Check all choices B1..B11 in checks.json vs tier1_plan.md
b_json = [b["id"] for b in checks["choices"]]
b_md = re.findall(r"^\| (B\d+) \|", plan_md, re.M)
b_used = [c["choice"] for c in checks["checks"] if c.get("choice")]
print("Choices in checks.json:", b_json)
print("Choices in tier1_plan.md:", b_md)
print("Choices referenced by check.choice:", b_used)
print("Choices NOT referenced by any check.choice:", sorted(set(b_json) - set(b_used)))

# 3. Check all cells and reported_cells in checks.json appear in tier1_plan.md
for c in checks["checks"]:
    cid = c["id"]
    leg_cells = [cell for leg in c["legs"] for cell in leg["cells"]]
    missing_lc = [cell for cell in leg_cells if cell not in plan_md]
    rep_cells = c.get("reported_cells", [])
    missing_rc = [cell for cell in rep_cells if cell not in plan_md]
    print(f"{cid}: role={[l['role'] for l in c['legs']]} standing={[l['standing'] for l in c['legs']]} "
          f"blinding={c['blinding']} missing_leg_cells_in_md={missing_lc} missing_rep_cells_in_md={missing_rc}")

# 4. Check all statistic_ids exist in targets.yaml and match claim
for cl in checks["claims"]:
    bad_claim = [s for s in cl["statistic_ids"] if targets[s]["claim"] != cl["id"]]
    print(f"Claim {cl['id']}: {len(cl['statistic_ids'])} statistic_ids, wrong_claim={bad_claim}, "
          f"availability={cl['availability']}, unresolved={len(cl['unresolved_threats'])}")

# 5. Check blinding of all external candidates
ext_blinding = re.findall(r"^## (X-\d{2}).*?\n.*?\*\*Blinding status:\*\* (\S+)", ext_md, re.M | re.S)
print("External candidate blinding:", ext_blinding)
