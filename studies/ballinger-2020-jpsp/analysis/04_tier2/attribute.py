"""Attribute each non-exact comparison in the engine output, then rerun the engine."""
from pathlib import Path
import json
import yaml

def load(path):
    return json.loads(Path(path).read_text())

base = load("results/concordance.json")["values"]
age = load("results/tier2/T2-01.json")
methods = load("results/tier2/T2-02.json")
causes = {}
for key, row in base.items():
    for pair in ("paper_vs_anchor", "paper_vs_recode", "anchor_vs_recode"):
        rec = row[pair]
        if rec["label"] == "Exact":
            continue
        reason = rec["reason"]
        evidence = "results/repro_anchor.json; results/repro_recode.json"
        if reason == "inconsistent estimation methods across runs" and key in methods["targets"]:
            cause = ("The original and rerun method labels differ. Matching the labels removes "
                     "the comparator's method-mismatch gate. Any remaining numerical difference is unresolved.")
            evidence = "results/tier2/T2-02.json"
        elif reason == "convergence diagnostics failed":
            cause = ("The saved diagnostics fail the comparator's convergence gate. "
                     "The numerical source of any point-estimate difference remains unresolved.")
        elif "_ctrl_" in key and key.startswith("s1_") and age["status"] == "confirmed":
            cause = ("Retaining the top-coded oldest respondents at the lower age bound gives the independent recode. "
                     "Excluding those respondents recovers the script's estimates and uncertainty.")
            evidence = "results/tier2/T2-01.json"
        elif key in {"s4_gdval_df2", "s5_gdval_d"}:
            cause = "Unresolved. The two independent calculations agree and differ slightly from the printed value."
        elif reason.startswith("integer counts"):
            if key.startswith("t10_pol_"):
                cause = ("Unresolved. Both implementations count records observed on the individual outcome, "
                         "policy and ideology and recover the same denominator. The paper reports a different count.")
            elif key in {"t9_mval_n", "t9_wval_n"}:
                cause = ("Unresolved. Both implementations recover the same valid count for the individual "
                         "valuing outcome in its registered study subset. The paper reports a different count.")
            else:
                cause = "Unresolved. The count in the paper differs from the count on the available analysis frame."
            evidence += "; analysis/01_anchor/PATCHES.md"
        else:
            family = key.split("_", 1)[0]
            if pair == "paper_vs_anchor":
                cause = ("Unresolved. The release does not supply the historical Monte Carlo errors for this "
                         "printed summary. A difference between draws or historical software settings remains possible.")
            elif family in {"s4", "t3"}:
                cause = ("Unresolved numerical attribution. The recode rescales raw Study 4 measures on its analysis "
                         "frame. The anchor fits the delivered scores. Nuisance priors and draws also differ.")
            elif family in {"s5", "s6", "t5", "t8", "ts36"}:
                cause = ("Unresolved numerical attribution. The script creates the arm pair before the quality "
                         "filter. The recode uses the filtered sample and recomputes its standard scores. "
                         "The reproduction comparison varies both choices.")
            elif family in {"t9", "t10", "meta"}:
                cause = ("Unresolved numerical attribution. The recode recomputes within-study scales from "
                         "the unstandardised pooled workbook after the race restriction. The anchor uses the "
                         "delivered scales. The fitted priors and Monte Carlo draws also differ.")
            else:
                cause = ("Unresolved numerical attribution. The recode and script use independently generated "
                         "draws and different nuisance-prior conventions. The recode also recomputes scale scores.")
            evidence += "; analysis/02_recode/RECODE_NOTES.md"
        causes.setdefault(key, {})[pair] = dict(cause=cause, evidence=evidence)
Path("analysis/04_tier2/concordance_causes.yaml").write_text(
    yaml.safe_dump(causes, sort_keys=False, width=105))

