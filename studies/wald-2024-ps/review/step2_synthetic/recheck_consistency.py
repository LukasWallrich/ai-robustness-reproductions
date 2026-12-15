#!/usr/bin/env python3
"""Verify Markdown/JSON alignment for Blockers 1-5 repairs and claim_rules.py evaluation on F2 boundary."""
import json
import sys
from pathlib import Path

ROOT = Path("/home/lukas/.cache/ai-repro-packets/wald-2024-ps/2C-recheck")
sys.path.insert(0, str(ROOT / "scripts"))

import claim_rules
from reconcile_values import index_values, load_yaml

checks = json.loads((ROOT / "protocol/checks.json").read_text())
targets = index_values(load_yaml(ROOT / "intake/targets.yaml"))
plan_md = (ROOT / "protocol/tier1_plan.md").read_text()

# 1. Validate plan
notes = claim_rules.validate(checks, targets)
print("claim_rules.validate notes:", notes)

by_id = {c["id"]: c for c in checks["checks"]}
choices = {b["id"]: b for b in checks["choices"]}

# 2. Check Blocker 2 (T1-01 F1)
t101 = by_id["T1-01"]
assert len(t101["fallbacks"]) == 1 and t101["fallbacks"][0]["id"] == "F1"
spec1 = t101["fallbacks"][0]["spec"]
for token in ("stats::glm", "cloglog", "maxit = 100", "sandwich::vcovCL", 'type = "HC0"', "cadjust = TRUE", "1e-8"):
    assert token in spec1, f"Missing {token!r} in T1-01 F1 spec"
assert "stats::glm" in plan_md and "maxit = 100" in plan_md and "sandwich::vcovCL" in plan_md
print("Blocker 2 JSON/MD checks OK")

# 3. Check Blocker 3 (T1-07 single-change & standing)
t107 = by_id["T1-07"]
assert t107["choice"] == "B8"
assert t107["legs"][0]["standing"] == "correction"
assert t107["legs"][0]["role"] == "core"
assert t107["legs"][0]["cells"] == ["diff_norm"], f"Unexpected T1-07 cells: {t107['legs'][0]['cells']}"
assert "diff_perc" in t107["reported_cells"]
assert choices["B11"]["provisional_position"] == "Equally defensible"
assert any("B11" in x["proposal"] for x in checks["considered_not_run"])
assert any(d["point"].startswith("D7.") and "normal-theory interval" in d["resolution"] for d in checks["dissent"])
print("Blocker 3 JSON/MD checks OK")

# 4. Check Blocker 4 (T1-02 11 cells, gates, F1, D10)
t102 = by_id["T1-02"]
expected_t102_cells = ["female_gap_state_cr2", "fxe_state_cr2"] + [f"deriv_y{e:02d}_state_cr2" for e in range(1, 10)]
assert t102["legs"][0]["cells"] == expected_t102_cells, f"Unexpected T1-02 cells: {t102['legs'][0]['cells']}"
assert t102["legs"][0]["cell_logic"] == "all"
assert "year 1 to 9 derivative" in t102["gates"][2]
assert "linear_contrast" in t102["fallbacks"][0]["gate"]
assert "all nine derivative" in t102["fallbacks"][0]["spec"]
assert any(d["point"].startswith("D10.") and "T1-01 and T1-02" in d["resolution"] for d in checks["dissent"])
print("Blocker 4 JSON/MD checks OK")

# 5. Check Blocker 5 (T1-07 gates 4 & 5, F1 & F2, and claim_rules.validate_result on F2 boundary)
assert len(t107["gates"]) == 5
assert "89126 and 2024" in t107["gates"][3]
assert "fewer than 50,000 draws only" in t107["gates"][4]
assert "seed 2024" in t107["fallbacks"][0]["spec"] and "10,000" in t107["fallbacks"][0]["spec"]
assert "seed 2024" in t107["fallbacks"][1]["spec"] and "50,000" in t107["fallbacks"][1]["spec"]
assert "mc_boundary_sensitive" in t107["fallbacks"][1]["spec"]
assert "eligible" in t107["fallbacks"][1]["spec"]

# Test claim_rules.validate_result & label_leg on a mock F2 boundary-sensitive T1-07 run
mock_run = {
    "id": "T1-07",
    "execution_status": "complete",
    "checks_sha256": "dummy",
    "seed": 89126,
    "n_rows": 413,
    "cells": {
        "diff_norm": {
            "evidence_status": "eligible",
            "route": "F2",
            "gate": {"pass": True},
            "primary_gate": {
                "fit_completed": True,
                "pass": False,
                "observed": "diff_norm lower endpoint within 3 MCSE of zero at 5,000 draws"
            },
            "mc_boundary_sensitive": True,
            "seed_2024_same_side_of_zero": False,
            "anchor": {"estimate": 0.06, "ci": [0.02, 0.10]},
            "alternative": {"estimate": 0.06, "ci": [0.0005, 0.1195], "ci_level": 95}
        }
    }
}
claim_rules.validate_result(t107, mock_run, checks_sha="dummy")
leg_out = claim_rules.label_leg(t107, t107["legs"][0], mock_run, None)
assert leg_out["evidence"] == "eligible" and leg_out["label"] == "holds", f"Unexpected leg_out: {leg_out}"
print("Blocker 5 JSON/MD & mock F2 evaluation OK:", leg_out["label"], leg_out["evidence"])
