#!/usr/bin/env python3
"""Version 1.0 workflow on a fresh synthetic study, and boundaries of the claim rules.

The render part uses the report library in R_LIBS (README.md); without it that test is skipped.
"""
import copy
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import time
import unittest

import yaml

REPO = Path(__file__).resolve().parents[1]
SCRIPTS = REPO / "scripts"
sys.path.insert(0, str(SCRIPTS))
import claim_rules as rules
from init_study import MODELS
from reviscope_track import select
from update_tasks import sha
from verdict_engine import compare


def write(path, content):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(content if isinstance(content, str) else json.dumps(content, indent=1))


def read(path):
    return json.loads(path.read_text())


def est(b, lo, hi, **extra):
    return {"estimate": b, "ci": [lo, hi], **extra}


DIRECTIONAL = {"type": "directional", "direction": "positive", "margin": {"basis": "external", "value": 0.1, "source": "a cited benchmark"}}


def make_plan():
    def leg(claim, rule, **extra):
        return {"claim": claim, "standing": "equally_defensible", "standing_basis": "either is defensible", "estimand_relation": "same_estimand",
                "role": "core", "cells": ["main"], "cell_logic": "all", "rule": rule, **extra}

    def claim(cid, stats, **extra):
        return {"id": cid, "text": f"Plain claim {cid}", "quote": "verbatim", "page": 2, "logic": "one contrast", "statistic_ids": stats, **extra}
    return copy.deepcopy({"contract": "1.0",
            "claims": [claim("C1", ["b1"]), claim("C2", ["b1"], unresolved_threats=["Selection into the sample cannot be examined"]),
                       claim("C3", ["n1"], untested_reason="no eligible check passed the screens")],
            "choices": [{"id": "B1", "statement": "independent errors", "claims": ["C1", "C2"], "provisional_position": "Inferior",
                         "would_change_if": "there were no clusters"}],
            "checks": [{"id": "T1-01", "origin": ["memo_a"], "threat": "dependence within clusters", "assumption": "independence",
                        "change": "cluster-level inference", "gates": ["fit completes"], "fallbacks": [{"id": "F1", "spec": "cluster bootstrap", "gate": "singular fit"}], "choice": "B1",
                        "legs": [leg("C1", DIRECTIONAL, standing="correction"), leg("C2", DIRECTIONAL)]},
                       {"id": "T1-02", "origin": ["memo_b", "X-01"], "threat": "prior width", "assumption": "default prior",
                        "change": "wider prior", "gates": [],
                        "legs": [leg("C1", {"type": "bayes_factor", "claim": "alternative"}, standing="stress_test", role="separate")]}],
            "considered_not_run": [{"proposal": "Normality test", "reason": "would not change belief"}], "dissent": []})


class RuleTest(unittest.TestCase):
    def directional(self, alt, basis="external", **extra):
        rule = copy.deepcopy(DIRECTIONAL)
        rule["margin"] = {"basis": basis, "source": "s", **({"value": 1} if basis != "observed_benchmark" else {})}
        return rules.directional(rule, {"anchor": est(2, 1, 3), "alternative": alt, **extra})

    def test_directional(self):
        for alt, wanted in ((est(1, .2, 3), "holds"), (est(.9, .01, 2), "weakened_smaller"), (est(.5, 0, 1), "weakened_uncertain"),
                            (est(.5, -2.01, 1), "indeterminate"), (est(.2, 0, .99), "does_not_hold"), (est(-2, -3, -1), "does_not_hold")):
            self.assertEqual(self.directional(alt)[0], wanted)
            label, detail = self.directional(alt, "observed_benchmark")
            self.assertEqual((label, detail["margin_scope"]), (wanted, "descriptive benchmark"))
        joint = self.directional(est(.2, -.1, .99, benchmark_difference_ci=[-2, .1]), "observed_benchmark")
        self.assertEqual((joint[0], joint[1]["margin_scope"]), ("weakened_uncertain", "joint uncertainty modelled"))

    def test_absence_needs_evidence(self):
        rule = {"type": "equivalence", "interval_level": 90, "margin": {"basis": "external", "value": 1, "source": "s"}}
        label = lambda *ci, b=0: rules.equivalence(rule, {"alternative": est(b, *ci, ci_level=90)})[0]
        self.assertEqual([label(-.5, .5), label(-3, 3), label(1.1, 3, b=2), label(.1, 1.5, b=.8)],
                         ["holds", "indeterminate", "does_not_hold", "weakened_uncertain"])
        with self.assertRaises(ValueError):
            rules.equivalence(rule, {"alternative": est(0, -.5, .5, ci_level=95)})
        with self.assertRaises(ValueError):
            rules.validate_rule({**rule, "margin": {"basis": "observed_benchmark", "source": "same sample"}}, "x")
        bf = lambda value, claim="null": rules.bayes_factor({"claim": claim}, {"alternative": {"bf10": value}})[0]
        self.assertEqual([bf(.05), bf(.2), bf(.9), bf(1.1), bf(5)], ["holds", "weakened_smaller", "indeterminate", "indeterminate", "does_not_hold"])

    def test_claim_labels(self):
        def leg(label, standing="equally_defensible", role="core", evidence="eligible"):
            return {"label": label, "standing": standing, "role": role, "evidence": evidence}
        held = leg("holds")
        for legs, threats, wanted in (
                ([], [], "Untested"), ([leg("holds", "stress_test", "separate")], [], "Untested"),
                ([leg("indeterminate", evidence="infeasible")], [], "Untested"),
                ([leg("does_not_hold"), leg("does_not_hold", "correction")], [], "Not supported"),
                ([leg("does_not_hold"), leg("indeterminate", "correction")], [], "Fragile"),
                ([held, leg("indeterminate", "correction")], [], "Indeterminate"), ([leg("indeterminate")], [], "Indeterminate"),
                ([held, leg("indeterminate", evidence="infeasible")], [], "Qualified"), ([held, leg("weakened_smaller")], [], "Qualified"),
                ([held], ["a necessary test is impossible"], "Qualified"),
                ([held, leg("does_not_hold", "stress_test", "separate")], [], "Robust")):
            self.assertEqual(rules.aggregate(legs, threats), wanted)
        claim = {"unresolved_threats": []}
        one = {**held, "threat": "dependence within clusters"}
        self.assertEqual(rules.scope_sentence(claim, "Robust", [one]), "Withstood 1 of 1 core check: dependence within clusters.")
        self.assertIn("No eligible check", rules.scope_sentence(claim, "Untested", []))

    def test_cell_logic(self):
        labels = ["holds", "weakened_smaller", "does_not_hold"]
        self.assertEqual([rules.combine(labels, x) for x in ("all", "any", {"min": 2})], ["does_not_hold", "holds", "weakened_smaller"])

    def test_plan_rejections(self):
        self.assertEqual(rules.validate(make_plan(), {"b1", "n1"}), ["C3 has no core check and will read Untested"])

        def broken(change):
            plan = make_plan()
            change(plan)
            with self.assertRaises(ValueError):
                rules.validate(plan, {"b1", "n1"})
        broken(lambda p: p["checks"][0].update(timeout_minutes=30))
        broken(lambda p: p["claims"][0].update(statistic_ids=["absent"]))
        broken(lambda p: p["claims"][2].pop("untested_reason"))
        broken(lambda p: p["checks"][1]["legs"][0].update(role="core"))
        broken(lambda p: p["checks"][0]["legs"][0]["rule"].pop("margin"))
        broken(lambda p: p["checks"].append(copy.deepcopy(p["checks"][0])))

    def test_interruptions_produce_no_label(self):
        check = make_plan()["checks"][0]
        cell = {"evidence_status": "eligible", "route": "primary", "gate": {"pass": True}, "anchor": est(1, .5, 1.5), "alternative": est(1, .5, 1.5)}
        run = {"id": "T1-01", "execution_status": "complete", "cells": {"main": cell}}
        rules.validate_result(check, run)
        with self.assertRaises(rules.Incomplete):
            rules.validate_result(check, {**run, "execution_status": "pending"})
        fallback = {**cell, "route": "F1"}
        for primary in ({}, {"fit_completed": False, "pass": False, "observed": "session ended"}):
            with self.assertRaises(ValueError):
                rules.validate_result(check, {**run, "cells": {"main": {**fallback, "primary_gate": primary}}})
        rules.validate_result(check, {**run, "cells": {"main": {**fallback, "primary_gate": {"fit_completed": True, "pass": False, "observed": "singular"}}}})
        with self.assertRaises(ValueError):
            rules.validate_result(check, {**run, "cells": {"main": {"evidence_status": "infeasible", "cause": "timeout", "reason": "slow"}}})

    def test_axis_a_rounding_and_single_stochastic_run(self):
        self.assertEqual(compare({"value": ".050", "kind": "p"}, {"value": ".0499"})[0], "Exact")
        self.assertEqual(compare({"value": "4.20", "kind": "bf10", "method": "bridge_sampling"}, {"value": 4.6})[0], "Unquantified")

    def test_secondary_claim_checks(self):
        plan = make_plan()
        plan["secondary_claims"] = [{"id": "SC1", "text": "No indirect mediation pathway", "quote": "independent of sleep", "page": 6}]
        plan["choices"].append({"id": "B2", "statement": "within-unit mediation bootstrap", "claims": ["SC1"],
                                "provisional_position": "Error", "would_change_if": "bootstrap resampled clusters"})
        sec_check = {
            "id": "T1-03", "origin": ["memo_c"], "threat": "broken mediation bootstrap", "assumption": "resampling within cluster",
            "change": "cluster bootstrap", "choice": "B2", "gates": ["fit completes"], "fallbacks": [],
            "legs": [{"claim": "SC1", "standing": "correction", "standing_basis": "invalid within-unit resample",
                      "estimand_relation": "diagnostic", "role": "separate", "cells": ["indirect"], "cell_logic": "all",
                      "rule": {"type": "judgement", "text": "holds if CI includes zero", "why_not_executable": "diagnostic CI width"}}],
        }
        plan["checks"].append(sec_check)
        self.assertEqual(rules.validate(plan, {"b1", "n1"}), ["C3 has no core check and will read Untested"])

        # Core role, unused secondary claim, malformed/duplicate secondary claim ID, and non-list secondary_claims must fail.
        bad_core = copy.deepcopy(plan)
        bad_core["checks"][-1]["legs"][0]["role"] = "core"
        with self.assertRaisesRegex(ValueError, "secondary-claim legs must have role 'separate'"):
            rules.validate(bad_core, {"b1", "n1"})

        bad_unused = copy.deepcopy(plan)
        bad_unused["secondary_claims"].append({"id": "SC2", "text": "Unused", "quote": "q", "page": 7})
        with self.assertRaisesRegex(ValueError, "without any check leg"):
            rules.validate(bad_unused, {"b1", "n1"})

        bad_id = copy.deepcopy(plan)
        bad_id["secondary_claims"][0]["id"] = "S1"
        with self.assertRaisesRegex(ValueError, "bad or duplicate secondary claim ID"):
            rules.validate(bad_id, {"b1", "n1"})

        dup_id = copy.deepcopy(plan)
        dup_id["secondary_claims"].append({"id": "SC1", "text": "Duplicate", "quote": "q", "page": 7})
        with self.assertRaisesRegex(ValueError, "bad or duplicate secondary claim ID"):
            rules.validate(dup_id, {"b1", "n1"})

        non_list = copy.deepcopy(plan)
        non_list["secondary_claims"] = {"id": "SC1"}
        with self.assertRaisesRegex(ValueError, "secondary_claims must be a list"):
            rules.validate(non_list, {"b1", "n1"})

        # Evaluation produces checks["T1-03-SC1"] without adding SC1 to focal claims or altering focal verdicts.
        cell = {"evidence_status": "eligible", "route": "primary", "gate": {"pass": True}}
        runs = {
            "T1-01": {"id": "T1-01", "execution_status": "complete", "cells": {"main": {**cell, "anchor": est(.5, .3, .7), "alternative": est(.4, .1, .7)}}},
            "T1-02": {"id": "T1-02", "execution_status": "complete", "cells": {"main": {**cell, "anchor": {"bf10": 12}, "alternative": {"bf10": 2}}}},
            "T1-03": {"id": "T1-03", "execution_status": "complete", "cells": {"indirect": {**cell, "anchor": est(0, -.1, .1), "alternative": est(.2, .05, .35)}}},
        }
        judged = {"legs": {"T1-03-SC1": {"cells": {"indirect": "does_not_hold"}, "rationale": "CI excludes zero"}}}
        legs, claims = rules.evaluate(plan, runs, judged)
        self.assertEqual(legs["T1-03-SC1"]["label"], "does_not_hold")
        self.assertNotIn("SC1", claims)
        self.assertEqual({k: v["label"] for k, v in claims.items()}, {"C1": "Robust", "C2": "Qualified", "C3": "Untested"})

        # audit_prose recognises SC1 and T1-03-SC1: natural prose mentioning SC1 beside check words passes,
        # while SC1 never shields focal-claim verdicts, never accepts a focal claim verdict, mismatched
        # T1-03-SC1 labels fail A4, and verdict_label("SC1") still fails A4.
        import audit_prose
        with tempfile.TemporaryDirectory(prefix="scratch-sec-prose-") as td:
            ms, qmd = Path(td) / "ms.qmd", Path(td) / "supp.qmd"
            ms.write_text("# Results\n\nC1 was Robust.\n")
            qmd.write_text(
                "# Results\n\n"
                "The secondary claim SC1 holds only within weeks.\n\n"
                "SC1 holds that effects are direct, but T1-03-SC1 does_not_hold.\n\n"
                "## SC1: mediation\n\n"
                "T1-03-SC1 does_not_hold.\n"
            )
            verdicts = {"claims": claims, "checks": legs}
            hard = [f for f in audit_prose.audit([ms, qmd], [], verdicts)["hard_failures"] if f["file"].endswith("supp.qmd")]
            self.assertEqual(hard, [])
            qmd.write_text("# Results\n\nFor SC1, diagnostic T1-03-SC1 holds.\n")
            hard_bad = [f for f in audit_prose.audit([ms, qmd], [], verdicts)["hard_failures"] if f["file"].endswith("supp.qmd")]
            self.assertEqual({f["check"] for f in hard_bad}, {"A4"})
            qmd.write_text("# Results\n\nBad `r verdict_label('SC1')`.\n")
            hard_call = [f for f in audit_prose.audit([ms, qmd], [], verdicts)["hard_failures"] if f["file"].endswith("supp.qmd")]
            self.assertEqual({f["check"] for f in hard_call}, {"A4"})

            # Single-claim verdicts with C1 = Fragile: SC1 must NOT shield wrong focal-claim labels or carry a verdict.
            single_verdicts = {"claims": {"C1": {"label": "Fragile"}}, "checks": legs}
            for bad_prose in (
                "# Results\n\nSC1 concerns mediation. The claim is Robust overall.\n",
                "# Results\n\n## SC1: mediation\n\nThe claim is Robust overall.\n",
                "# Results\n\nThe secondary claim SC1 is Robust.\n",
                "# Results\n\n## C1: main\n\nC1 is Fragile.\n\n## SC1: mediation\n\nThe claim is Robust overall.\n",
            ):
                qmd.write_text(bad_prose)
                found = [f for f in audit_prose.audit([ms, qmd], [], single_verdicts)["hard_failures"]
                         if f["file"].endswith("supp.qmd") and f["check"] == "A4"]
                self.assertTrue(found, f"expected hard A4 failure for: {bad_prose!r}")

    def test_blinding_and_prior_knowledge_rules(self):
        # 1. origin=['prior_knowledge'] without blinding='prior_informed' must fail.
        bad_origin = make_plan()
        bad_origin["checks"][0]["origin"] = ["prior_knowledge"]
        with self.assertRaisesRegex(ValueError, "must declare blinding 'prior_informed'"):
            rules.validate(bad_origin, {"b1", "n1"})

        # 2. Invalid blinding enum must fail.
        bad_enum = make_plan()
        bad_enum["checks"][0]["blinding"] = "data_aware"
        with self.assertRaisesRegex(ValueError, "blinding must be one of"):
            rules.validate(bad_enum, {"b1", "n1"})

        # 3. prior_informed + equally_defensible + role='core' must fail (C2 leg in T1-01 is equally_defensible/core).
        bad_core_ed = make_plan()
        bad_core_ed["checks"][0]["origin"] = ["prior_knowledge"]
        bad_core_ed["checks"][0]["blinding"] = "prior_informed"
        with self.assertRaisesRegex(ValueError, "prior_informed equally_defensible legs must have role 'separate'"):
            rules.validate(bad_core_ed, {"b1", "n1"})

        # 4. prior_informed + correction (core on C1) and prior_informed + equally_defensible (separate on C2) pass.
        plan = make_plan()
        plan["checks"][0]["origin"] = ["prior_knowledge", "X-01"]
        plan["checks"][0]["blinding"] = "prior_informed"
        plan["checks"][0]["legs"][1]["role"] = "separate"  # C2 leg: equally_defensible -> separate
        # Add an outcome-blind core check on C2 so C2 remains tested.
        plan["checks"].append({
            "id": "T1-03", "origin": ["memo_c"], "blinding": "outcome_blind",
            "threat": "functional form", "assumption": "linearity", "change": "spline",
            "gates": ["fit completes"], "fallbacks": [], "choice": None,
            "legs": [{"claim": "C2", "standing": "equally_defensible", "standing_basis": "either defensible",
                      "estimand_relation": "same_estimand", "role": "core", "cells": ["main"], "cell_logic": "all",
                      "rule": copy.deepcopy(DIRECTIONAL)}],
        })
        self.assertEqual(rules.validate(plan, {"b1", "n1"}), ["C3 has no core check and will read Untested"])

        # Evaluate: T1-01 fails (does_not_hold) on both C1 (core prior_informed correction) and C2 (separate prior_informed ED).
        # C1 becomes Not supported WITH prior-critique disclosure in scope; C2 stays Qualified (not Fragile!) because
        # its prior_informed equally_defensible leg is separate while its outcome-blind core leg holds!
        cell = {"evidence_status": "eligible", "route": "primary", "gate": {"pass": True}}
        runs = {
            "T1-01": {"id": "T1-01", "execution_status": "complete",
                      "cells": {"main": {**cell, "anchor": est(.5, .3, .7), "alternative": est(-.2, -.4, -.05)}}},
            "T1-02": {"id": "T1-02", "execution_status": "complete",
                      "cells": {"main": {**cell, "anchor": {"bf10": 12}, "alternative": {"bf10": 15}}}},
            "T1-03": {"id": "T1-03", "execution_status": "complete",
                      "cells": {"main": {**cell, "anchor": est(.5, .3, .7), "alternative": est(.45, .2, .7)}}},
        }
        legs, claims = rules.evaluate(plan, runs, {})
        self.assertEqual(legs["T1-01-C1"]["blinding"], "prior_informed")
        self.assertEqual(legs["T1-01-C2"]["blinding"], "prior_informed")
        self.assertEqual(legs["T1-03-C2"]["blinding"], "outcome_blind")
        self.assertEqual(claims["C1"]["label"], "Not supported")
        self.assertIn("Includes 1 prior-critique correction (not outcome-blind to prior published results).", claims["C1"]["scope"])
        self.assertEqual(claims["C2"]["label"], "Qualified")
        self.assertNotIn("prior-critique", claims["C2"]["scope"])

    def test_partial_reproduction_availability_rules(self):
        # 1. Invalid availability rejected.
        bad_avail = make_plan()
        bad_avail["claims"][0]["availability"] = "secret"
        with self.assertRaisesRegex(ValueError, "availability must be one of"):
            rules.validate(bad_avail, {"b1", "n1"})

        # 2. availability='partial' without unresolved_threats rejected.
        bad_partial = make_plan()
        bad_partial["claims"][0]["availability"] = "partial"
        with self.assertRaisesRegex(ValueError, "partial availability requires unresolved_threats"):
            rules.validate(bad_partial, {"b1", "n1"})

        # 3. availability='restricted' with a core check rejected.
        bad_restricted_core = make_plan()
        bad_restricted_core["claims"][0]["availability"] = "restricted"
        bad_restricted_core["claims"][0]["untested_reason"] = "Restricted INPS data."
        with self.assertRaisesRegex(ValueError, "restricted-data claim cannot have core checks"):
            rules.validate(bad_restricted_core, {"b1", "n1"})

        # 4. availability='restricted' without untested_reason rejected.
        bad_restricted_no_reason = make_plan()
        bad_restricted_no_reason["claims"][2]["availability"] = "restricted"
        bad_restricted_no_reason["claims"][2].pop("untested_reason")
        with self.assertRaisesRegex(ValueError, "restricted availability requires untested_reason"):
            rules.validate(bad_restricted_no_reason, {"b1", "n1"})

        # 5. Valid mixed open / partial / restricted plan passes and evaluates cleanly.
        plan = make_plan()
        plan["claims"][0]["availability"] = "open"
        plan["claims"][1]["availability"] = "partial"  # C2 already has unresolved_threats
        plan["claims"][2]["availability"] = "restricted"  # C3 has no core check + untested_reason
        self.assertEqual(rules.validate(plan, {"b1", "n1"}), ["C3 has no core check and will read Untested"])
        cell = {"evidence_status": "eligible", "route": "primary", "gate": {"pass": True}}
        runs = {
            "T1-01": {"id": "T1-01", "execution_status": "complete",
                      "cells": {"main": {**cell, "anchor": est(.5, .3, .7), "alternative": est(.45, .2, .7)}}},
            "T1-02": {"id": "T1-02", "execution_status": "complete",
                      "cells": {"main": {**cell, "anchor": {"bf10": 12}, "alternative": {"bf10": 15}}}},
        }
        _, claims = rules.evaluate(plan, runs, {})
        self.assertEqual({k: (v["availability"], v["label"]) for k, v in claims.items()},
                         {"C1": ("open", "Robust"), "C2": ("partial", "Qualified"), "C3": ("restricted", "Untested")})


class GuidanceTest(unittest.TestCase):
    def test_briefs_match_the_roles(self):
        text = (REPO / "BRIEFS.md").read_text()
        blocks = re.split(r"^## ", text, flags=re.M)[1:]
        roles = [re.match(r"Step (\w+) — ", b) for b in blocks[1:]]
        self.assertTrue(blocks[0].startswith("Coordinator brief\n"))
        self.assertEqual([m.group(1) for m in roles], ["1A", "1B", "2A", "2B", "2C", "3A", "3B", "4A", "4B", "5A", "5B", "5C", "6A", "6B", "6C", "6D", "6E", "7"])
        for block in blocks:
            body = [line for line in block.splitlines()[1:] if line.strip() and line != "---"]
            self.assertTrue(all(line.startswith("> ") for line in body), block[:40])
            spans = len(re.findall(r"^> .*(?:\n>.*)*", block, re.M))
            self.assertEqual(spans, 1, block[:40])
        packets = read(SCRIPTS / "packets.json")
        self.assertEqual({k for k in packets if not k.startswith("_")}, {m.group(1) for m in roles})
        for block, match in zip(blocks[1:], roles):
            model = re.findall(r"`((?:gpt|gemini|claude)[\w.-]+)`", block.splitlines()[0])
            bound = {v["model"] for k, v in MODELS.items() if k.split("-")[0] == match.group(1)}
            self.assertEqual(set(model), bound, match.group(1))
        for name in re.findall(r"TOOL/(\w+\.py)|scripts/(\w+\.(?:py|json))", text):
            self.assertTrue((SCRIPTS / next(filter(None, name))).is_file(), name)

    def test_links_resolve(self):
        for name in ("README.md", "PIPELINE.md", "BRIEFS.md"):
            for link in re.findall(r"\]\((?!https?://)([^)#]+)\)", (REPO / name).read_text()):
                self.assertTrue((REPO / link).exists(), f"{name}: {link}")
                self.assertNotIn("studies/", link)


class WorkflowTest(unittest.TestCase):
    lang, inline = "r", "r"

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="scratch-v1-tests-")
        self.addCleanup(self.temp.cleanup)
        self.base = Path(self.temp.name).resolve()
        self.repo, self.study = self.base / "repo", self.base / "repo/studies/demo"
        self.env = {**os.environ, "PYTHONDONTWRITEBYTECODE": "1", "R2_KEY_DIR": str(self.base / "keys"),
                    "R2_PACKET_ROOT": str(self.base / "packets"), "GIT_CONFIG_GLOBAL": "/dev/null",
                    **{f"GIT_{who}_{what}": value for who in ("AUTHOR", "COMMITTER")
                       for what, value in (("NAME", "Test"), ("EMAIL", "test@example.invalid"))}}
        self.repo.mkdir()
        shutil.copyfile(REPO / ".gitignore", self.repo / ".gitignore")
        self.git("init", "-q")
        write(self.base / "paper.pdf", "stand-in")
        self.fake_reviscope()
        self.script("init_study", "demo", "--studies-dir", self.repo / "studies", "--pdf", self.base / "paper.pdf", "--repo", "synthetic",
                    "--lang", self.lang)
        self.commit("init")

    def fake_reviscope(self):
        """Stand-ins for the command, its audit and the subscription logins; see test_reviscope_track."""
        tools = self.base / "coarse"
        self.review, self.audit = tools / "review.json", tools / "audit.json"
        for name, body in {
                "bin/codex": "echo Logged in using ChatGPT", "bin/claude": "echo '{\"authMethod\": \"claude.ai\"}'",
                ".venv/bin/python": f'exec "{sys.executable}" "$@"',
                ".venv/bin/reviscope": f'''[ "$1" = profiles ] && {{ echo quantitative_social_science; exit 0; }}
[ -n "$ANTHROPIC_API_KEY" ] && exit 9
echo "$@" >> calls.txt
mkdir -p out && [ -f "{self.review}" ] && cp "{self.review}" out/review.json
exit $(cat "{tools}/code")'''}.items():
            write(tools / name, "#!/bin/sh\n" + body + "\n")
            (tools / name).chmod(0o755)
        write(tools / "code", "0")
        write(tools / "eval/audit_tool_use.py", f"import shutil, sys\nshutil.copyfile('{self.audit}', sys.argv[sys.argv.index('--json') + 1])\n")
        write(self.audit, [{"verdict": "clean", "reasons": [], "tool_calls": 3}])
        self.findings(self.finding("design:0:a"))
        self.env.update(REVISCOPE_BIN=str(tools / ".venv/bin/reviscope"), PATH=f"{tools}/bin:{os.environ['PATH']}", ANTHROPIC_API_KEY="unused")

    def finding(self, key, **extra):
        return {"id": key, "module": key.split(":")[0], "claim": f"Concern {key}", "rationale": "why", "counterargument": "but",
                "remedy": "do", "severity": "major", "status": "llm_supported", "editorial_disposition": "publish", "merged_into": None,
                "external_dependency": "optional", "external_evidence": [],
                "evidence": [{"source_id": "manuscript-1", "quote": "Exact\nwords", "page": 4}], **extra}

    def findings(self, *rows):
        write(self.review, {"metadata": {"engine_version": "test"}, "sources": [{"sha256": sha(self.base / "paper.pdf")}], "findings": list(rows)})

    def reviscope(self, *args, ok=True):
        return self.tool("reviscope_track", *args, ok=ok)

    def wait_reviscope(self):
        for _ in range(100):
            if (now := self.reviscope("status").strip()) != "running":
                return now
            time.sleep(.1)
        self.fail("stand-in never finished")

    def call(self, *args, ok=True, cwd=None):
        proc = subprocess.run([str(a) for a in args], capture_output=True, text=True, cwd=cwd or self.repo, env=self.env)
        if (proc.returncode == 0) != ok:
            raise AssertionError(f"{args} exited {proc.returncode}\n{proc.stdout}\n{proc.stderr}")
        return proc.stdout + proc.stderr

    def script(self, name, *args, ok=True):
        return self.call(sys.executable, SCRIPTS / f"{name}.py", *args, ok=ok)

    def tool(self, name, *args, ok=True):
        return self.script(name, *args, "--study", self.study, ok=ok)

    def git(self, *args, ok=True):
        return self.call("git", *args, ok=ok)

    def commit(self, message):
        self.git("add", ".")
        self.git("commit", "-qm", message)

    def packet(self, role, label=None):
        extra = ["--label", label] if label else []
        out = Path(self.tool("build_packet", "build", "--role", role, *extra).strip())
        return out, lambda *a, ok=True: self.tool("build_packet", "collect", "--role", role, *extra, *a, ok=ok)

    def intake(self):
        s = self.study
        self.reviscope("start", "--title", "A Synthetic Paper", "--block", "10.1234/x")
        self.tool("build_packet", "check", "--role", "1A")
        one, collect = self.packet("1B")
        self.assertEqual({p.relative_to(one).as_posix() for p in one.rglob("*") if p.is_file()},
                         {"PACKET.json", "intake/paper.pdf", "rubrics/result_contract.md"})
        write(one / "intake/claims.md", "# C1\n")
        targets = {"values": {"b1": {"kind": "coef", "page": 2, "claim": "C1", "describes": "slope"},
                              "n1": {"kind": "count", "page": 1, "claim": "C3", "describes": "sample"}}}
        write(one / "intake/targets.yaml", yaml.safe_dump(targets))
        write(one / "intake/original_values_b.yaml", 'values:\n  b1: {value: "−0.50", decimals: 2}\n  n1: {value: "1,200", decimals: 0}\n')
        collect("--only", "intake/claims.md", "--only", "intake/targets.yaml")
        self.assertFalse((s / "intake/original_values_b.yaml").exists())
        self.assertIn("2 value-free targets", self.script("reconcile_values", "--targets", s / "intake/targets.yaml"))
        self.tool("build_packet", "check", "--role", "1A", "--label", "1A-extract")
        self.assertIn("intake/targets.yaml", read(s / "provenance/packets/1A-extract.json")["inputs"])
        write(s / "data/raw/upstream/code.R", "print(1)")
        write(s / "data/raw/data.csv", "x,y\n1,2\n")
        write(s / "intake/inventory.json", {})
        write(s / "intake/rights.md", "CC BY")
        write(s / "env/packages.json", {"packages": [{"name": "stats", "version": "4.6.1"}]})
        write(s / "env/ENVIRONMENT.md", "R")
        write(s / "dossier/schema_summary.md", "x, y")
        write(s / "dossier/code_static/code.R", "print(1)")
        write(s / "intake/original_values_a.yaml", 'values:\n  b1: {value: "-0.50", decimals: 2}\n  n1: {value: "1,201", decimals: 0}\n  extra: {value: "3", decimals: 0}\n')
        collect()
        args = ["--a", s / "intake/original_values_a.yaml", "--b", s / "intake/original_values_b.yaml", "--targets", s / "intake/targets.yaml",
                "--out", s / "intake/reconcile_report.json", "--merged", s / "intake/original_values.yaml"]
        self.script("reconcile_values", *args, ok=False)
        report = read(s / "intake/reconcile_report.json")
        self.assertEqual((list(report["conflicts"]), report["unlisted"]), (["n1"], ["extra"]))
        write(s / "intake/adjudications.yaml", 'n1: {value: "1,200", decimals: 0, reason: "PDF page 1"}\n')
        self.script("reconcile_values", *args, "--adjudications", s / "intake/adjudications.yaml")
        self.tool("blind_seal", "seal", "--key", self.base / "keys/demo.key")
        self.assertFalse((s / "data/raw").exists())
        self.commit("intake")

    def plan(self):
        s, memos = self.study, []
        lens_text = {
            "2A-design": "Design, identification and test–theory alignment",
            "2A-data": "Data processing, variable coding and missingness",
            "2A-inference": "Analytical good practice and inference",
        }
        for label in ("2A-design", "2A-data", "2A-inference"):
            folder, _ = self.packet("2A", label)
            names = [p.relative_to(folder).as_posix() for p in folder.rglob("*") if p.is_file()]
            self.assertFalse([n for n in names if n.startswith(("data/", "original/", "results/")) or "original_values" in n])
            write(folder / "protocol/proposals/memo.md",
                  f"My assigned lens is {label}.\nMy assigned focus is {lens_text[label]}.\n"
                  f"Topic: {lens_text[label]}.\nThe paper's primary focus is sleep.\nI am Claude Opus 5.5.\n"
                  "## Three-level threat scan\nData processing; Analytical good practice; Alignment of test and theory.\nCheck clusters.\n")
            memos += ["--memo", f"{label}={folder}/protocol/proposals/memo.md"]
        self.tool("anonymize_memos", *memos)
        for letter in "abc":
            body = (s / f"protocol/proposals/memo_{letter}.md").read_text()
            self.assertEqual(body.count("Claude"), 0)
            self.assertNotIn("assigned focus", body.lower())
            self.assertIn("The paper's primary focus is sleep.", body)
            for phrase in lens_text.values():
                self.assertNotIn(phrase, body)
            self.assertIn("Data processing; Analytical good practice; Alignment of test and theory.", body)
        self.tool("anonymize_memos", "--reveal", ok=False)
        self.assertFalse(list((s / "protocol/proposals").glob("raw_*")))
        self.assertIn("shortlist", self.reviscope("collect", ok=False))
        folder, collect = self.packet("2B", "2B-shortlist")
        write(folder / "protocol/shortlist.md", "keep")
        collect()
        self.assertIn("first fixes", self.tool("build_packet", "build", "--role", "2B", ok=False))
        self.assertEqual(self.wait_reviscope(), "complete")
        self.assertIn("1 candidate(s)", self.reviscope("collect"))
        text = (s / "protocol/external_candidates.md").read_text()
        self.assertIn("X-01 (major)", text)
        self.assertIn("“Exact words”", text)
        self.assertFalse(re.search("llm|gpt|claude|reviscope", text, re.I))
        folder, collect = self.packet("2B")
        write(folder / "protocol/tier1_plan.md", "C1 C2 C3 B1 T1-01 T1-02")
        write(folder / "protocol/checks.json", make_plan())
        self.call(sys.executable, "scripts/claim_rules.py", "--checks", "protocol/checks.json", "--targets", "intake/targets.yaml", cwd=folder)
        paper = folder / "intake/paper.pdf"
        paper.write_text("changed")
        collect(ok=False)
        paper.write_text("stand-in")
        collect()
        folder, collect = self.packet("2C")
        self.assertTrue((folder / "protocol/external_candidates.md").is_file())
        write(folder / "review/step2_audit.md", "One blocker.\nLOCK: BLOCKED (1 item)\n")
        collect()
        self.commit("plan")
        self.tool("lock_plan", "receipt", ok=False)
        write(s / "review/step2_audit.md", "Resolved.\nLOCK: PASS\n")
        self.assertIn("never mentions X-01", self.tool("lock_plan", "receipt", ok=False))
        write(s / "protocol/tier1_plan.md", "C1 C2 C3 B1 T1-01 T1-02, and X-01 considered")
        self.tool("lock_plan", "receipt")
        self.tool("lock_plan", "tag", ok=False)
        self.commit("lock")
        self.tool("blind_seal", "unseal", "--key", self.base / "keys/demo.key", ok=False)
        self.tool("lock_plan", "tag")
        self.tool("blind_seal", "unseal", "--key", self.base / "keys/demo.key")
        self.assertTrue((s / "data/raw/upstream/code.R").is_file())
        self.tool("anonymize_memos", "--reveal")
        shutil.copytree(s / "data/raw/upstream", s / "original")
        self.commit("unsealed")
        self.assertNotIn("data/raw", self.git("ls-files"))

    def analyse(self):
        s = self.study
        folder, _ = self.packet("3B")
        names = [p.relative_to(folder).as_posix() for p in folder.rglob("*") if p.is_file()]
        self.assertIn("data/raw/data.csv", names)
        self.assertFalse([n for n in names if "upstream" in n or n.startswith("original/") or "original_values" in n])
        rows = {"b1": {"value": -0.5}, "n1": {"value": None, "cause_code": "pending", "cause": "still running"}}
        for name in ("anchor", "recode"):
            write(s / f"results/repro_{name}.json", {"values": rows})
        self.assertIn("pending", self.tool("verdict_engine", "concordance", ok=False))
        rows["n1"] = {"value": 1200}
        write(s / "results/repro_anchor.json", {"values": {**rows, "b1": {"value": -0.52}}})
        write(s / "results/repro_recode.json", {"values": rows})
        self.tool("verdict_engine", "concordance")
        conc = read(s / "results/concordance.json")
        self.assertEqual(conc["summary"]["paper_vs_anchor"]["Exact"], 1)
        self.assertEqual(conc["unattributed"], ["b1.anchor_vs_recode", "b1.paper_vs_anchor"])
        why = {"cause": "unresolved", "evidence": "log"}
        write(s / "analysis/04_tier2/concordance_causes.yaml", yaml.safe_dump({"b1": {p: why for p in ("paper_vs_anchor", "anchor_vs_recode")}}))
        self.tool("verdict_engine", "concordance")
        self.assertEqual(read(s / "results/concordance.json")["unattributed"], [])
        cell = {"evidence_status": "eligible", "route": "primary", "gate": {"pass": True}}
        base = {"execution_status": "complete", "checks_sha256": sha(s / "protocol/checks.json"), "seed": 1, "n_rows": 1200}
        main = {**cell, "anchor": est(.5, .3, .7), "alternative": est(.4, .1, .7)}
        write(s / "results/tier1/T1-01.json", {"id": "T1-01", **base, "execution_status": "pending", "cells": {}})
        write(s / "results/tier1/T1-02.json", {"id": "T1-02", **base, "cells": {"main": {**cell, "anchor": {"bf10": 12}, "alternative": {"bf10": 2}}}})
        self.assertIn("pending", self.tool("verdict_engine", "check-results", ok=False))
        write(s / "results/tier1/T1-01.json", {"id": "T1-01", **base, "cells": {"main": main}})
        self.tool("verdict_engine", "check-results")
        claims = {c: {"takeaway": f"Takeaway {c}"} for c in ("C1", "C2", "C3")}
        judged = {"legs": {"T1-01-C1": {"cells": {"main": "holds"}, "rationale": "x"}}, "claims": claims,
                  "choices": {"B1": {"position": "Error", "basis": "design"}}}
        write(s / "review/judgements.json", judged)
        self.assertIn("may not be judged", self.tool("verdict_engine", "verdicts", ok=False))
        judged["legs"] = {}
        write(s / "review/judgements.json", judged)
        self.assertIn("change_reason", self.tool("verdict_engine", "verdicts", ok=False))
        judged["choices"]["B1"]["position"] = "Inferior"
        write(s / "review/judgements.json", judged)
        self.tool("verdict_engine", "verdicts")
        self.tool("verdict_engine", "verdicts", "--check")
        ledger = read(s / "results/verdicts.json")
        self.assertEqual({k: v["label"] for k, v in ledger["claims"].items()}, {"C1": "Robust", "C2": "Qualified", "C3": "Untested"})
        self.assertIn("dependence within clusters", ledger["claims"]["C1"]["scope"])
        self.assertEqual(ledger["checks"]["T1-02-C1"]["label"], "indeterminate")
        ledger["claims"]["C1"]["label"] = "Fragile"
        write(s / "results/verdicts.json", ledger)
        self.tool("verdict_engine", "verdicts", "--check", ok=False)
        self.tool("verdict_engine", "verdicts")
        self.commit("results")

    def test_full_path(self):
        self.intake()
        self.plan()
        self.analyse()
        s = self.study
        plan = s / "protocol/tier1_plan.md"
        text = plan.read_text()
        plan.write_text(text + "edited")
        self.tool("lock_plan", "verify", ok=False)
        self.tool("verdict_engine", "verdicts", ok=False)
        plan.write_text(text)
        self.tool("update_tasks", "--stage", "S2", "--status", "completed", "--receipt", "protocol/lock_receipt.json", ok=False)
        self.tool("update_tasks", "--stage", "S1", "--status", "completed", "--receipt", "intake/reconcile_report.json")
        write(s / "review/BLOCKER.md", "blocked")
        self.tool("update_tasks", "--stage", "S2", "--status", "completed", "--receipt", "protocol/lock_receipt.json", ok=False)
        (s / "review/BLOCKER.md").unlink()
        self.tool("update_tasks", "--stage", "S2", "--status", "completed", "--receipt", "protocol/lock_receipt.json")
        for role in ("4A", "4B"):
            for name in ("protocol/tier2_tickets.md", *(f"analysis/{d}/x" for d in ("01_anchor", "02_recode", "03_tier1", "04_tier2"))):
                write(s / name, "none\n")
            self.tool("build_packet", "check", "--role", role)

        if self.lang == "r":
            library, link = os.environ.get("R_LIBS", "").split(":")[0], s / "env/render/library"
        else:
            library, link = REPO / "templates/render_env_py/.venv", s / "env/render/.venv"
            library = str(library) if library.is_dir() else ""
        if not library:
            self.skipTest("the pinned report environment is not installed (README.md)")
        self.assertIn("make restore-report", self.tool("verify_render", ok=False))
        link.symlink_to(library, target_is_directory=True)
        self.tool("verify_render")
        outputs = read(s / "results/render_receipt.json")["outputs"]
        self.assertEqual(len(outputs), 6)
        self.assertIn("manuscript_with_supplement.pdf", outputs)
        audit = [s / "manuscript/manuscript.qmd", s / "manuscript/supplement.qmd", "--verdicts", s / "results/verdicts.json",
                 "--advisory-style", "--out", s / "results/prose_audit.json"]
        self.script("audit_prose", *audit, ok=False)
        left = read(s / "results/prose_audit.json")["hard_failures"]
        self.assertEqual({f["check"] for f in left}, {"A11"}, left)
        self.assertTrue(all("[[TO DRAFT" in f["detail"] for f in left), left)
        for name in ("manuscript", "supplement"):
            path = s / f"manuscript/{name}.qmd"
            path.write_text(re.sub(r"\[\[TO DRAFT:[^\]]*\]\]", "Drafted text about the original study in plain words for readers of this synthetic "
                                   "report, long enough to be found again later.", path.read_text()))
        self.tool("verify_render")
        rendered = (s / "manuscript/rendered/manuscript.html").read_text()
        for wanted in ("dependence within clusters", "CRediT contributions", "AI Robustness Reproduction Team"):
            self.assertIn(wanted, rendered)
        supp_rendered = (s / "manuscript/rendered/supplement.html").read_text()
        for wanted in ("Untested", "No eligible check tested this claim", "Not testable here"):
            self.assertIn(wanted, supp_rendered)
        self.assertIn("1200", supp_rendered)
        self.assertNotIn("1200.000", supp_rendered)
        self.script("audit_prose", *audit, "--rendered", s / "manuscript/rendered/manuscript.html",
                    "--rendered", s / "manuscript/rendered/supplement.html")
        self.tool("review_text", "extract")
        write(s / "review/editorial/round1_review.md", '- Verbatim quote: "Drafted text about the original study"\n')
        self.tool("review_text", "verify")
        write(s / "review/editorial/round1_review.md", '- Verbatim quote: "Never written"\n')
        self.tool("review_text", "verify", ok=False)
        # A missing result must stop the render, not print an empty value.
        qmd = s / "manuscript/manuscript.qmd"
        good = qmd.read_text()
        qmd.write_text(good + f'\nBad `{self.inline} verdict_label("C9")`.\n')
        self.tool("verify_render", "--html-only", "--out", self.base / "fail.json", ok=False)
        qmd.write_text(good)
        link.unlink()
        self.commit("draft")
        self.assertIn("README.md does not record runtime version", self.tool("cold_replay", "manifest", ok=False))
        readme = s / "README.md"
        readme.write_text(readme.read_text() + "\nRuntime versions: R 4.6.1 and Python 3.13.15.\n")
        self.commit("readme")
        self.tool("cold_replay", "manifest")
        self.commit("manifest")
        self.tool("cold_replay", "verify")
        ref = self.base / "reference"
        self.tool("cold_replay", "snapshot", "--reference", ref)
        self.assertFalse((s / "results/verdicts.json").exists())
        self.git("checkout", "--", ".")
        self.tool("cold_replay", "compare", "--reference", ref)
        row = read(s / "results/repro_anchor.json")
        row["values"]["b1"]["value"] = -0.5200001
        write(s / "results/repro_anchor.json", row)
        self.tool("cold_replay", "compare", "--reference", ref, ok=False)
        self.git("checkout", "--", ".")

    def test_preflight_reports_each_failure(self):
        out = self.tool("preflight", "--allow-dirty", ok=False)
        for line in ("ok   study board", "ok   paper", "ok   model bindings", "ok   coordinator effort", "ok   pyyaml",
                     "FAIL report library loads", "ok   no earlier study",
                     "ok   ReviScope and its subscription logins"):
            self.assertIn(re.sub(r"\s+", " ", line), re.sub(r" +", " ", out))
        self.script("init_study", "again", "--studies-dir", self.repo / "studies", "--pdf", self.base / "paper.pdf", "--repo", "elsewhere")
        self.assertIn("FAIL no earlier study of this paper in the checkout - ['again']", self.tool("preflight", "--allow-dirty", ok=False))
        self.assertTrue(read(self.study / "state/pipeline.json")["host"]["tools"]["python"])

    def test_reviscope_track(self):
        s = self.study
        self.assertIn("not started", self.reviscope("status"))
        write(s / "protocol/shortlist.md", "keep")
        self.assertIn("not started", self.reviscope("collect", ok=False))
        start = ("start", "--title", "A Synthetic Paper", "--block", "10.1234/x")
        write(self.base / "coarse/bin/claude", "#!/bin/sh\necho '{\"authMethod\": \"api_key\"}'\n")
        self.assertIn("claude is not signed in", self.reviscope(*start, ok=False))
        write(self.base / "coarse/bin/claude", "#!/bin/sh\necho '{\"authMethod\": \"claude.ai\"}'\n")
        # A run that stops early is resumed once, then its supported findings are used and the gap is stated.
        write(self.base / "coarse/code", "2")
        self.reviscope(*start)
        self.assertEqual(self.wait_reviscope(), "partial")
        self.assertIn("start once more", self.reviscope("collect", ok=False))
        rows = [self.finding("design:1:ok"), self.finding("statistical_inference:2:top", severity="critical"),
                self.finding("design:0:minor", severity="minor"), self.finding("design:0:merged", merged_into="x"),
                self.finding("measurement:0:flag"), self.finding("design:0:doubt", status="unresolved"),
                self.finding("contribution:0:prose"), self.finding("overview:0:web", external_evidence=[{"url": "https://example.org"}]),
                *(self.finding(f"consistency:{i}:many") for i in range(10))]
        self.findings(*rows)
        write(self.audit, [{"verdict": "flagged", "tool_calls": 9, "reasons": [
            "verification-measurement-1-tables#3: fetched review/commentary site: https://pubpeer.com/x", "study_map#1: call never finished"]}])
        self.reviscope(*start)
        self.wait_reviscope()
        self.assertIn("10 candidate(s)", self.reviscope("collect"))
        data, text = read(s / "provenance/reviscope.json"), (s / "protocol/external_candidates.md").read_text()
        self.assertEqual((data["status"], data["attempts"], data["audit"]["verdict"]), ("partial", 2, "flagged"))
        self.assertIn("The review is partial", text)
        self.assertEqual([data["candidates"][f"X-0{i}"] for i in (1, 2, 3)], ["statistical_inference:2:top", "design:1:ok", "overview:0:web"])
        self.assertEqual(sorted(k for k, v in data["excluded"].items() if not v.startswith("beyond")),
                         ["contribution:0:prose", "design:0:doubt", "measurement:0:flag"])
        self.assertIn("--no-metacheck", data["command"])
        self.assertFalse(Path(data["run"]).is_relative_to(self.repo))
        self.assertIn("already collected", self.reviscope(*start, ok=False))

    def test_reviscope_failure_is_recorded(self):
        write(self.base / "coarse/code", "1")
        self.review.unlink()
        write(self.study / "protocol/shortlist.md", "keep")
        for _ in range(2):
            self.reviscope("start", "--title", "A Synthetic Paper", "--block", "10.1234/x")
            self.assertEqual(self.wait_reviscope(), "failed")
        self.assertIn("failed: 0 candidate(s)", self.reviscope("collect"))
        self.assertIn("did not finish after two attempts", (self.study / "protocol/external_candidates.md").read_text())

    def test_reviscope_flag_in_a_shared_stage_passes_nothing(self):
        kept, dropped = select({"findings": [self.finding("design:0:a")]}, {"reasons": ["study_map#2: search for reviews of this paper: 'x'"]})
        self.assertEqual((kept, list(dropped)), ([], ["design:0:a"]))


class ColdReplayGateTest(WorkflowTest):
    """Fast tests for numeric concordance stability, pre-release coverage gates, and compare-only re-audits."""
    test_full_path = test_preflight_reports_each_failure = None
    test_reviscope_track = test_reviscope_failure_is_recorded = test_reviscope_flag_in_a_shared_stage_passes_nothing = None

    def _prepare_minimal_release(self):
        self.intake()
        self.plan()
        self.analyse()
        s = self.study
        # Create minimal rendered placeholders matching codecheck.yml and replay.json without invoking Quarto.
        write(s / "manuscript/rendered/manuscript.html", "<html><body><main><p>Report 1</p></main></body></html>")
        write(s / "manuscript/rendered/supplement.html", "<html><body><main><p>Supplement 1</p></main></body></html>")
        (s / "manuscript/rendered/manuscript_with_supplement.pdf").write_bytes(_minimal_pdf("Combined 1"))
        write(s / "results/prose_audit.json", {"hard_failures": [], "soft_findings": []})
        write(s / "results/render_receipt.json", {"pass": True, "timestamp": "2026-12-04T19:25:35.176405+00:00"})
        readme = s / "README.md"
        readme.write_text(readme.read_text() + "\nRuntime versions: R 4.6.1 and Python 3.13.15.\n")
        self.commit("release-files")

    def test_concordance_numeric_copies_and_ulp_perturbation_replay(self):
        self._prepare_minimal_release()
        s = self.study
        # Exact printed-spelling boundary math is preserved (0.525 is exact half-unit for 0.52).
        self.assertEqual(compare({"value": "0.52"}, {"value": "0.525"})[0], "Exact")
        self.assertEqual(compare({"value": "0.52"}, {"value": "0.5250000000000001"})[0], "Minor deviation")

        # Non-finite values in JSON or YAML must label Not reproducible instead of crashing save_json(allow_nan=False).
        nan_json = self.base / "nan_repro.json"
        nan_json.write_text('{"values": {"b1": {"value": NaN}, "n1": {"value": 1200}}}')
        nan_out = self.base / "nan_conc.json"
        self.tool("verdict_engine", "concordance", "--reproduced", nan_json, "--out", nan_out)
        self.assertEqual(read(nan_out)["values"]["b1"]["label"], "Not reproducible")
        nan_yaml = self.base / "nan_repro.yaml"
        nan_yaml.write_text("values:\n  b1: {value: .nan}\n  n1: {value: 1200}\n")
        self.tool("verdict_engine", "concordance", "--reproduced", nan_yaml, "--out", nan_out)
        self.assertEqual(read(nan_out)["values"]["b1"]["label"], "Not reproducible")

        conc = read(s / "results/concordance.json")
        b1 = conc["values"]["b1"]
        self.assertIsInstance(b1["reproduced"]["value"], float)
        self.assertIsInstance(b1["recode"]["value"], float)
        self.assertIsInstance(conc["values"]["n1"]["reproduced"]["value"], int)
        self.assertIsInstance(b1["paper_vs_anchor"]["difference"], float)
        self.assertIsInstance(b1["paper_vs_anchor"]["tolerance"], float)
        self.assertIsInstance(b1["anchor_vs_recode"]["difference"], float)
        self.assertIsInstance(b1["anchor_vs_recode"]["tolerance"], float)
        self.assertNotRegex(b1["anchor_vs_recode"]["reason"], r"\d+\.\d{5,}")
        self.assertNotRegex(b1["paper_vs_recode"]["reason"], r"\d+\.\d{5,}")

        self.tool("cold_replay", "manifest")
        self.commit("manifest")
        ref = self.base / "ulp-ref"
        self.tool("cold_replay", "snapshot", "--reference", ref)
        self.git("checkout", "--", ".")
        # Perturb numeric leaves of repro_anchor.json and repro_recode.json by ~1e-12 relative,
        # regenerate concordance and verdicts, and confirm cold_replay compare passes with no ignore rules.
        for fname in ("results/repro_anchor.json", "results/repro_recode.json"):
            data = read(s / fname)
            data["values"]["b1"]["value"] = data["values"]["b1"]["value"] * (1.0 + 1e-12)
            write(s / fname, data)
        self.tool("verdict_engine", "concordance")
        self.tool("verdict_engine", "verdicts")
        self.tool("cold_replay", "compare", "--reference", ref)

    def test_coverage_gates_precision_codecheck_and_readme_versions(self):
        self._prepare_minimal_release()
        s = self.study
        # Baseline passes manifest and verify.
        self.tool("cold_replay", "manifest")
        self.commit("manifest-ok")
        self.tool("cold_replay", "verify")

        # 1. Precision check: fails on >=7-sig-digit decimal (including before a sentence period) or exponent
        # in non-ignored string leaf, even when covered by an iterative/tolerance role, and passes on ignore role,
        # timestamps, DOIs, package/environment metadata, and retained original copies.
        t1_path = s / "results/tier1/T1-01.json"
        t1_orig = read(t1_path)
        write(t1_path, {**t1_orig, "note": "raw float 0.1234567."})
        self.commit("bad-precision")
        out = self.tool("cold_replay", "manifest", ok=False)
        self.assertIn("results/tier1/T1-01.json:/note", out)

        # Scientific notation with >=7 sig digits also fails.
        write(t1_path, {**t1_orig, "note": "jitter 1.234567e-12 observed"})
        self.commit("bad-exp")
        self.assertIn("results/tier1/T1-01.json:/note", self.tool("cold_replay", "manifest", ok=False))

        # Iterative role does NOT exempt string leaves (walk still compares strings exactly).
        replay_orig = read(s / "replay.json")
        write(s / "replay.json", {**replay_orig, "roles": [*replay_orig["roles"],
              {"path": "results/tier1/T1-01.json", "leaf": "*", "role": "iterative", "reason": "iterative model"}]})
        self.commit("iterative-not-enough")
        self.assertIn("results/tier1/T1-01.json:/note", self.tool("cold_replay", "manifest", ok=False))

        # Explicit ignore role DOES exempt the string leaf.
        write(s / "replay.json", {**replay_orig, "roles": [*replay_orig["roles"],
              {"path": "results/tier1/T1-01.json", "leaf": "/note", "role": "ignore", "reason": "diagnostic note"}]})
        self.commit("ignore-exempt")
        self.tool("cold_replay", "manifest")

        # Safe tokens pass without ignore: ISO timestamp, PsyArXiv/OSF DOIs, 6-sig-digit float, 1e-10, integer seed,
        # dotted version, calendar package version under environment/packages or version key, and /values/*/original/*.
        write(s / "replay.json", replay_orig)
        write(t1_path, {**t1_orig,
                        "note": "at 2026-12-04T19:25:35.176405+00:00 doi 10.31234/osf.io/abcde and 10.17605/OSF.IO/xyz "
                                "val 0.123456 tol 1e-10 seed 20261203 pkg 2.39.1.1",
                        "pkg_version": "4052.112"})
        anchor_orig = read(s / "results/repro_anchor.json")
        write(s / "results/repro_anchor.json", {**anchor_orig, "environment": {"packages": {"timeDate": "4052.112"}}})
        conc_orig = read(s / "results/concordance.json")
        conc_high_orig = copy.deepcopy(conc_orig)
        conc_high_orig["values"]["b1"]["original"]["value"] = "12345.67"
        write(s / "results/concordance.json", conc_high_orig)
        self.commit("safe-tokens")
        self.tool("cold_replay", "manifest")
        # Keys like conversion_rate must NOT be skipped as version metadata.
        write(t1_path, {**t1_orig, "conversion_rate": "0.1234567"})
        self.commit("conversion-rate-hit")
        self.assertIn("results/tier1/T1-01.json:/conversion_rate", self.tool("cold_replay", "manifest", ok=False))
        write(t1_path, t1_orig)
        write(s / "results/concordance.json", conc_orig)
        write(s / "results/repro_anchor.json", anchor_orig)
        self.commit("restore-safe-tokens")

        # 2. codecheck.yml parse & manifest path checks.
        cc_orig = (s / "codecheck.yml").read_text()
        write(s / "codecheck.yml", "manifest: [\n")
        self.commit("bad-codecheck-yaml")
        self.assertIn("codecheck.yml failed to parse", self.tool("cold_replay", "manifest", ok=False))
        write(s / "codecheck.yml", cc_orig + "  - file: results/does_not_exist.json\n    comment: missing\n")
        self.commit("bad-codecheck-path")
        self.assertIn("does_not_exist.json", self.tool("cold_replay", "manifest", ok=False))
        write(s / "codecheck.yml", cc_orig)
        self.commit("good-codecheck")
        self.tool("cold_replay", "manifest")

        # 3. README runtime version checks (R lock, Python lock, full uv-style .python-version, malformed renv.lock).
        readme_orig = (s / "README.md").read_text()
        write(s / "env/uv.lock", 'version = 1\nrequires-python = "==3.12.*"\n')
        write(s / "env/.python-version", "cpython-3.12.8-linux-x86_64-gnu\n")
        write(s / "README.md", readme_orig.replace("4.6.1", "4.5.0").replace("3.13.15", "2.3.13") + "\nPython 3.12 only.\n")
        self.commit("bad-readme-versions")
        out = self.tool("cold_replay", "manifest", ok=False)
        self.assertIn("4.6.1", out)
        self.assertIn("3.12.8", out)
        self.assertIn("3.13", out)
        write(s / "env/renv-bad.lock", "[]\n")
        self.commit("bad-renv-list")
        self.assertIn("expected a JSON object", self.tool("cold_replay", "manifest", ok=False))
        (s / "env/renv-bad.lock").unlink()
        write(s / "README.md", readme_orig + "\nAnalysis Python 3.12.8.\n")
        self.commit("good-readme-versions")
        self.tool("cold_replay", "manifest")

    def test_compare_save_and_recompare_eligibility(self):
        self._prepare_minimal_release()
        s = self.study
        self.tool("cold_replay", "manifest")
        self.commit("release-1")

        # Attempt 1: snapshot, simulate small iterative drift in T1-01 that fails closed_form, and save regenerated outputs.
        ref = self.base / "attempt1-ref"
        saved = self.base / "replay-cache/demo/attempt1"
        self.tool("cold_replay", "snapshot", "--reference", ref)
        self.git("checkout", "--", ".")
        t1 = read(s / "results/tier1/T1-01.json")
        t1["cells"]["main"]["alternative"]["estimate"] = 0.4002
        write(s / "results/tier1/T1-01.json", t1)
        cmp_out = self.tool("cold_replay", "compare", "--reference", ref, "--save", saved, ok=False)
        self.assertIn("results/tier1/T1-01.json:/cells/main/alternative/estimate", cmp_out)
        self.assertIn("REGENERATED.json sha256:", cmp_out)
        meta_sha = sha(saved / "REGENERATED.json")
        self.assertIn(meta_sha, cmp_out)
        self.git("checkout", "--", ".")

        # Packaging-only fix WITHOUT committing REGENERATED.json sha256 in review/final_audit_attempt*.md MUST fail
        # (even if written into review/final_audit.md, so an audit cannot self-certify).
        replay = read(s / "replay.json")
        replay["roles"].append({"path": "results/tier1/T1-01.json", "leaf": "/cells/main/alternative/estimate",
                                "role": "iterative", "reason": "iterative estimator tolerance"})
        write(s / "replay.json", replay)
        write(s / "review/final_audit.md", f"self-certified attempt\nREGENERATED.json sha256: {meta_sha}\n")
        write(s / "review/final_audit_attempt1.md", "COLD AUDIT: FAIL (digest omitted)\n")
        readme_path = s / "README.md"
        readme_base = readme_path.read_text()
        readme_path.write_text(readme_base + "\nPackaging note outside command blocks.\n")
        self.commit("fix-roles-uncertified")
        self.tool("cold_replay", "manifest")
        self.commit("release-2-uncertified")
        self.assertIn("not recorded in any committed review/final_audit_attempt*.md",
                      self.tool("cold_replay", "recompare", "--saved", saved, ok=False))
        (s / "review/final_audit.md").unlink()

        # Recording REGENERATED.json sha256 in committed review/final_audit_attempt1.md -> recompare PASSES.
        write(s / "review/final_audit_attempt1.md", f"COLD AUDIT: FAIL\nREGENERATED.json sha256: {meta_sha}\n")
        self.commit("release-2")

        recompare_out = self.base / "recompare.json"
        out = self.tool("cold_replay", "recompare", "--saved", saved, "--out", recompare_out)
        self.assertIn("ADDED ROLE results/tier1/T1-01.json:/cells/main/alternative/estimate", out)
        rep = read(recompare_out)
        self.assertTrue(rep["pass"])
        self.assertEqual(len(rep["added_roles"]), 1)
        self.assertEqual(rep["certified_by"], ["review/final_audit_attempt1.md"])

        # Dirty worktree outside review/final_audit*.md disqualifies recompare.
        write(s / "untracked_stray.txt", "stray\n")
        self.assertIn("uncommitted changes", self.tool("cold_replay", "recompare", "--saved", saved, ok=False))
        (s / "untracked_stray.txt").unlink()

        # Ineligible 1: editing a fenced OR indented command block in README.md disqualifies recompare.
        readme_path.write_text(readme_base.replace("make reproduce", "make reproduce # edited", 1))
        self.commit("edit-cmd-block")
        self.tool("cold_replay", "manifest")
        self.commit("release-bad-readme")
        self.assertIn("command blocks changed", self.tool("cold_replay", "recompare", "--saved", saved, ok=False))
        readme_path.write_text(readme_base + "\n    indented command\n")
        self.commit("edit-indented-block")
        self.tool("cold_replay", "manifest")
        self.commit("release-bad-indented")
        self.assertIn("command blocks changed", self.tool("cold_replay", "recompare", "--saved", saved, ok=False))
        readme_path.write_text(readme_base + "\nPackaging note outside command blocks.\n")
        self.commit("restore-readme")
        self.tool("cold_replay", "manifest")
        self.commit("release-readme-fixed")
        self.tool("cold_replay", "recompare", "--saved", saved)

        # Ineligible 2: editing Makefile disqualifies recompare.
        mk = s / "Makefile"
        mk_orig = mk.read_text()
        mk.write_text(mk_orig + "\n# touch\n")
        self.commit("edit-makefile")
        self.tool("cold_replay", "manifest")
        self.commit("release-bad-makefile")
        self.assertIn("Makefile changed", self.tool("cold_replay", "recompare", "--saved", saved, ok=False))
        mk.write_text(mk_orig)
        self.commit("restore-makefile")
        self.tool("cold_replay", "manifest")
        self.commit("release-makefile-fixed")

        # Ineligible 3: changing replay.json outside roles disqualifies recompare.
        replay_bad = copy.deepcopy(replay)
        replay_bad["extra_key"] = True
        write(s / "replay.json", replay_bad)
        self.commit("edit-outside-roles")
        self.tool("cold_replay", "manifest")
        self.commit("release-bad-replay")
        self.assertIn("changed outside roles", self.tool("cold_replay", "recompare", "--saved", saved, ok=False))
        write(s / "replay.json", replay)
        self.commit("restore-replay")
        self.tool("cold_replay", "manifest")
        self.commit("release-replay-fixed")

        # Ineligible 4: changing pipeline infrastructure (scripts/) disqualifies recompare,
        # while an unrelated study directory does not.
        write(self.repo / "studies/other-study/README.md", "other study\n")
        self.commit("other-study-change")
        self.tool("cold_replay", "recompare", "--saved", saved)
        write(self.repo / "scripts/helper.py", "# changed\n")
        self.commit("pipeline-script-change")
        self.assertIn("pipeline source scripts/helper.py changed",
                      self.tool("cold_replay", "recompare", "--saved", saved, ok=False))
        (self.repo / "scripts/helper.py").unlink()
        self.commit("revert-pipeline-script")

        # Non-ancestor prior commit fails recompare.
        saved_other = self.base / "replay-cache/demo/non-ancestor"
        shutil.copytree(saved, saved_other)
        meta_other_path = saved_other / "REGENERATED.json"
        meta_other = read(meta_other_path)
        meta_other["commit"] = "0" * 40
        meta_other_path.chmod(0o644)
        write(meta_other_path, meta_other)
        self.assertIn("not an ancestor of HEAD", self.tool("cold_replay", "recompare", "--saved", saved_other, ok=False))

        # Tampered saved output fails digest check.
        saved_file = saved / "results/tier1/T1-01.json"
        saved_file.chmod(0o644)
        saved_file.write_text(saved_file.read_text() + " ")
        self.assertIn("failed digest check", self.tool("cold_replay", "recompare", "--saved", saved, ok=False))

        # Direct label & gate guards apply in BOTH full compare and recompare, even if replay.json ignores those files.
        saved2 = self.base / "replay-cache/demo/attempt2"
        ref2 = self.base / "attempt2-ref"
        replay_ignore_all = copy.deepcopy(replay)
        replay_ignore_all["roles"].extend([
            {"path": "results/verdicts.json", "leaf": "*", "role": "ignore", "reason": "attempt to hide label flip"},
            {"path": "results/tier1/T1-01.json", "leaf": "*", "role": "ignore", "reason": "attempt to hide gate fail"},
        ])
        write(s / "replay.json", replay_ignore_all)
        self.commit("ignore-verdicts-and-t1")
        self.tool("cold_replay", "manifest")
        self.commit("release-ignore-all")
        self.tool("cold_replay", "snapshot", "--reference", ref2)
        self.git("checkout", "--", ".")
        v_changed = read(s / "results/verdicts.json")
        v_changed["claims"]["C1"]["label"] = "Fragile"
        write(s / "results/verdicts.json", v_changed)
        t1_bad = read(s / "results/tier1/T1-01.json")
        t1_bad["execution_status"] = "pending"
        t1_bad["cells"]["main"]["gate"]["pass"] = False
        write(s / "results/tier1/T1-01.json", t1_bad)
        cmp2 = self.tool("cold_replay", "compare", "--reference", ref2, "--save", saved2, ok=False)
        self.assertIn("labels differ", cmp2)
        self.assertIn("execution_status is 'pending'", cmp2)
        self.assertIn("gate did not pass", cmp2)
        self.git("checkout", "--", ".")
        meta2_sha = sha(saved2 / "REGENERATED.json")
        write(s / "review/final_audit_attempt2.md", f"COLD AUDIT: FAIL\nREGENERATED.json sha256: {meta2_sha}\n")
        self.commit("record-attempt2-digest")
        recmp2 = self.tool("cold_replay", "recompare", "--saved", saved2, ok=False)
        self.assertIn("labels differ", recmp2)
        self.assertIn("execution_status is 'pending'", recmp2)
        self.assertIn("gate did not pass", recmp2)

    def test_secondary_claim_lock_and_report_tables(self):
        self.intake()
        s = self.study
        # Build a locked plan including a secondary claim SC1 + choice B2 + separate check T1-03.
        write(s / "protocol/proposals/memo_a.md", "a\n")
        write(s / "protocol/shortlist.md", "keep\n")
        self.wait_reviscope()
        self.reviscope("collect")
        plan = make_plan()
        plan["secondary_claims"] = [{"id": "SC1", "text": "No indirect mediation pathway", "quote": "independent", "page": 6}]
        plan["choices"].append({"id": "B2", "statement": "within-unit bootstrap", "claims": ["SC1"],
                                "provisional_position": "Error", "would_change_if": "cluster bootstrap"})
        plan["checks"].append({
            "id": "T1-03", "origin": ["memo_a"], "threat": "broken mediation bootstrap", "assumption": "resampling within cluster",
            "change": "cluster bootstrap", "choice": "B2", "gates": ["fit completes"], "fallbacks": [],
            "legs": [{"claim": "SC1", "standing": "correction", "standing_basis": "invalid within-unit resample",
                      "estimand_relation": "diagnostic", "role": "separate", "cells": ["indirect"], "cell_logic": "all",
                      "rule": {"type": "judgement", "text": "holds if CI includes zero", "why_not_executable": "diagnostic CI width"}}],
        })
        write(s / "protocol/checks.json", plan)
        write(s / "review/step2_audit.md", "Resolved.\nLOCK: PASS\n")
        # lock_plan receipt must fail while SC1 is omitted from tier1_plan.md.
        write(s / "protocol/tier1_plan.md", "C1 C2 C3 B1 B2 T1-01 T1-02 T1-03 X-01")
        self.assertIn("never mentions SC1", self.tool("lock_plan", "receipt", ok=False))
        write(s / "protocol/tier1_plan.md", "C1 C2 C3 SC1 B1 B2 T1-01 T1-02 T1-03 X-01")
        self.tool("lock_plan", "receipt")
        self.commit("lock-sec")
        self.tool("lock_plan", "tag")
        self.tool("blind_seal", "unseal", "--key", self.base / "keys/demo.key")
        shutil.copytree(s / "data/raw/upstream", s / "original")

        # Produce minimal results & verdicts, then verify R and Python report helpers include SC1 in tbl_claims and tbl_checks.
        rows = {"b1": {"value": -0.5}, "n1": {"value": 1200}}
        write(s / "results/repro_anchor.json", {"values": rows})
        write(s / "results/repro_recode.json", {"values": rows})
        self.tool("verdict_engine", "concordance")
        cell = {"evidence_status": "eligible", "route": "primary", "gate": {"pass": True}}
        base = {"execution_status": "complete", "checks_sha256": sha(s / "protocol/checks.json"), "seed": 1, "n_rows": 1200}
        write(s / "results/tier1/T1-01.json", {"id": "T1-01", **base, "cells": {"main": {**cell, "anchor": est(.5, .3, .7), "alternative": est(.4, .1, .7)}}})
        write(s / "results/tier1/T1-02.json", {"id": "T1-02", **base, "cells": {"main": {**cell, "anchor": {"bf10": 12}, "alternative": {"bf10": 2}}}})
        write(s / "results/tier1/T1-03.json", {"id": "T1-03", **base, "cells": {"indirect": {**cell, "anchor": est(0, -.1, .1), "alternative": est(.2, .05, .35)}}})
        self.tool("verdict_engine", "check-results")
        write(s / "review/judgements.json", {
            "legs": {"T1-03-SC1": {"cells": {"indirect": "does_not_hold"}, "rationale": "CI excludes zero"}},
            "claims": {c: {"takeaway": f"Takeaway {c}"} for c in ("C1", "C2", "C3")},
            "choices": {"B1": {"position": "Inferior", "basis": "design"}, "B2": {"position": "Error", "basis": "cluster resample"}},
        })
        self.tool("verdict_engine", "verdicts")
        self.tool("verdict_engine", "verdicts", "--check")
        ledger = read(s / "results/verdicts.json")
        self.assertNotIn("SC1", ledger["claims"])
        self.assertEqual(ledger["checks"]["T1-03-SC1"]["label"], "does_not_hold")

        # Verify R and Python report helpers include SC1 in tbl_claims and tbl_checks (keeping tbl_scorecard focal-only).
        r_lib = os.environ.get("R_LIBS", "").split(":")[0] or (
            str(REPO / "templates/render_env/library") if (REPO / "templates/render_env/library").is_dir() else "")
        if r_lib:
            r_check = """
args <- commandArgs(TRUE)
.libPaths(c(args[3], .libPaths()))
source(args[1])
load_repro_bundle(args[2])
tc <- tbl_claims()
stopifnot("SC1" %in% tc$Claim, any(grepl("Secondary claim", tc[["How its parts combine"]])))
stopifnot("SC1" %in% tbl_checks()$Claims, !("SC1" %in% tbl_scorecard()$Claim), !("SC1" %in% tbl_summary()$Claim), "T1-03-SC1" %in% tbl_tier1()$Check)
stopifnot(nrow(tbl_registered_checks()) == 3L, nrow(tbl_credit()) >= 1L)
stopifnot(repro_exact_printed() == 2L, repro_exact_mcse() == 0L)
"""
            self.call("Rscript", "--vanilla", "-e", r_check, REPO / "templates/quarto_helpers.R", s, r_lib)
        py_bin = REPO / "templates/render_env_py/.venv/bin/python"
        if py_bin.is_file():
            py_check = """
import sys
sys.path.insert(0, sys.argv[1])
import quarto_helpers as q
q.load_repro_bundle(sys.argv[2])
tc = q.tbl_claims()
assert any(r["Claim"] == "SC1" and "Secondary claim" in r["How its parts combine"] for r in tc)
assert any("SC1" in r["Claims"] for r in q.tbl_checks())
assert not any(r["Claim"] == "SC1" for r in q.tbl_scorecard())
assert not any(r["Claim"] == "SC1" for r in q.tbl_summary())
assert any(r["Check"] == "T1-03-SC1" for r in q.tbl_tier1())
assert len(q.tbl_registered_checks()) == 3 and len(q.tbl_credit()) >= 1
assert q.repro_exact_printed() == 2 and q.repro_exact_mcse() == 0
"""
            self.call(py_bin, "-c", py_check, REPO / "templates", s)


class PythonReportTest(WorkflowTest):
    """The same study with Python (Jupyter) report starters."""
    lang, inline = "python", "{python}"
    test_reviscope_track = test_reviscope_failure_is_recorded = test_reviscope_flag_in_a_shared_stage_passes_nothing = None

    def test_helpers_match_the_r_names(self):
        text = [(REPO / f"templates/quarto_helpers.{e}").read_text() for e in ("R", "py")]
        names = [set(re.findall(pattern, body, re.M)) for pattern, body in zip((r"^([a-z]\w+) <- function", r"^def ([a-z]\w+)"), text)]
        self.assertEqual(*names)


def _minimal_pdf(label):
    """Return bytes of a valid 1-page PDF suitable for pdfunite."""
    stream = f"BT /F1 12 Tf 72 720 Td ({label}) Tj ET\n".encode("ascii")
    objs = [
        b"1 0 obj << /Type /Catalog /Pages 2 0 R >> endobj\n",
        b"2 0 obj << /Type /Pages /Kids [3 0 R] /Count 1 >> endobj\n",
        b"3 0 obj << /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Contents 4 0 R /Resources << /Font << /F1 5 0 R >> >> >> endobj\n",
        b"4 0 obj << /Length " + str(len(stream)).encode() + b" >> stream\n" + stream + b"endstream endobj\n",
        b"5 0 obj << /Type /Font /Subtype /Type1 /BaseFont /Helvetica >> endobj\n",
    ]
    out = bytearray(b"%PDF-1.4\n")
    offsets = []
    for obj in objs:
        offsets.append(len(out))
        out.extend(obj)
    xref = len(out)
    out.extend(f"xref\n0 {len(objs) + 1}\n0000000000 65535 f \n".encode("ascii"))
    for off in offsets:
        out.extend(f"{off:010d} 00000 n \n".encode("ascii"))
    out.extend(f"trailer << /Size {len(objs) + 1} /Root 1 0 R >>\nstartxref\n{xref}\n%%EOF\n".encode("ascii"))
    return bytes(out)


class PipelineHardeningTest(unittest.TestCase):
    def test_reconcile_method_enum_matches_verdict_engine(self):
        import reconcile_values as rv
        import verdict_engine as ve
        self.assertEqual(set(rv.METHODS), ve.STOCHASTIC | {"closed_form", "iterative", "optimizer"})

    def test_reconcile_rejects_bad_target_method_and_unparseable_values(self):
        import reconcile_values as rv
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            # Free-text method and uppercase method are rejected at target load.
            for bad_method in ("bias-corrected bootstrap, 5,000 resamples", "Bootstrap"):
                tpath = root / "bad_targets.yaml"
                tpath.write_text(yaml.safe_dump({"values": {
                    "b1": {"kind": "ci_lo", "page": 2, "claim": "C1", "describes": "lower bound", "method": bad_method}
                }}))
                with self.assertRaises(ValueError):
                    rv.load_targets(tpath)

            # Controlled lowercase method + prose method_detail passes.
            tpath = root / "targets.yaml"
            tpath.write_text(yaml.safe_dump({"values": {
                "b1": {"kind": "ci_lo", "page": 2, "claim": "C1", "describes": "lower bound",
                       "method": "bootstrap", "method_detail": "bias-corrected bootstrap, 5,000 resamples"},
                "n1": {"kind": "count", "page": 1, "claim": "C1", "describes": "sample size"},
                "p1": {"kind": "p", "page": 3, "claim": "C1", "describes": "p value"},
                "bf1": {"kind": "bf10", "page": 3, "claim": "C1", "describes": "bayes factor"},
                "pct1": {"kind": "pct", "page": 3, "claim": "C1", "describes": "share"},
                "sci1": {"kind": "coef", "page": 3, "claim": "C1", "describes": "tiny coef"},
                "dash1": {"kind": "coef", "page": 3, "claim": "C1", "describes": "en-dash coef"},
            }}))
            targets = rv.load_targets(tpath)
            a = {
                "b1": {"value": "0. 01", "decimals": "2"},          # kerning space -> fails dry-parse
                "n1": {"value": "Two hundred", "decimals": "0"},    # spelled-out -> fails even though A==B
                "p1": {"value": "< .001", "decimals": "3"},         # valid inequality
                "bf1": {"value": "BF10 > 100", "decimals": "0"},    # valid BF inequality
                "pct1": {"value": "45.2%", "decimals": "1"},        # valid percentage
                "sci1": {"value": "1.2e-5", "decimals": "6"},       # valid scientific notation
                "dash1": {"value": "–0.23", "decimals": "2"},       # en-dash -> fails dry-parse
            }
            b = {**a, "b1": {"value": "0.01", "decimals": "2"}}
            _, conflicts = rv.reconcile_to_targets(targets, a, b)
            self.assertEqual(set(conflicts), {"b1", "n1", "dash1"})
            for k in ("b1", "n1", "dash1"):
                self.assertIn("value not machine-readable", conflicts[k]["issues"])

            # Unparseable adjudication raises ValueError.
            with self.assertRaises(ValueError):
                rv.reconcile_to_targets(targets, a, b, {"n1": {"value": "Two hundred", "decimals": 0, "reason": "p. 1"}})

            # Valid adjudications resolve cleanly.
            merged, conflicts = rv.reconcile_to_targets(targets, a, b, {
                "b1": {"value": "0.01", "decimals": 2, "reason": "p. 2"},
                "n1": {"value": "200", "decimals": 0, "reason": "p. 1"},
                "dash1": {"value": "-0.23", "decimals": 2, "reason": "p. 3"},
            })
            self.assertEqual(conflicts, {})
            self.assertEqual(merged["n1"]["value"], "200")

    def test_cold_replay_flags_tracked_checkpoints(self):
        import cold_replay as cr
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            subprocess.run(["git", "-C", str(root), "init", "-q"], check=True)
            subprocess.run(["git", "-C", str(root), "config", "user.email", "t@example.com"], check=True)
            subprocess.run(["git", "-C", str(root), "config", "user.name", "Test"], check=True)
            write(root / "results/out.json", {"x": 1})
            write(root / "analysis/02_recode/checkpoints/state.pkl", "stub")
            write(root / "codecheck.yml", "manifest:\n  - file: results/out.json\n")
            write(root / "README.md", "Python 3.13\n")
            spec = {"generated": ["results/out.json"], "retained": [], "roles": []}
            subprocess.run(["git", "-C", str(root), "add", "-f", "."], check=True)
            problems = cr.coverage(root, spec)
            self.assertTrue(any("checkpoints/" in p and "state.pkl" in p for p in problems), problems)

    def test_cold_replay_manifest_refuses_tracked_raw_inputs(self):
        import cold_replay as cr
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            subprocess.run(["git", "-C", str(root), "init", "-q"], check=True)
            subprocess.run(["git", "-C", str(root), "config", "user.email", "t@example.com"], check=True)
            subprocess.run(["git", "-C", str(root), "config", "user.name", "Test"], check=True)
            write(root / "results/out.json", {"x": 1})
            write(root / "data/raw/x.csv", "a,b\n1,2\n")
            write(root / "data/raw/upstream/sub.csv", "a\n1\n")
            write(root / "original/code.R", "1 + 1\n")
            write(root / "codecheck.yml", "manifest:\n  - file: results/out.json\n")
            write(root / "README.md", "Python 3.13\n")
            write(root / "replay.json", {"generated": ["results/out.json"], "retained": [], "roles": []})
            subprocess.run(["git", "-C", str(root), "add", "-f", "."], check=True)
            problems = cr.raw_input_problems(root)
            self.assertEqual(len(problems), 3, problems)
            self.assertTrue(any("data/raw/x.csv" in p for p in problems), problems)
            self.assertTrue(any("data/raw/upstream/sub.csv" in p for p in problems), problems)
            self.assertTrue(any("original/code.R" in p for p in problems), problems)
            self.assertFalse(any("results/out.json" in p for p in problems), problems)
            # coverage() alone does not reject legacy studies that already tracked raw inputs.
            self.assertEqual(cr.coverage(root, cr.spec_of(root)), [])
            # CLI manifest refuses to write a manifest when raw inputs are tracked.
            proc = subprocess.run(
                [sys.executable, str(SCRIPTS / "cold_replay.py"), "manifest", "--study", str(root)],
                capture_output=True, text=True,
            )
            self.assertNotEqual(proc.returncode, 0)
            self.assertIn("data/raw/x.csv", proc.stderr)
            self.assertFalse((root / "results/MANIFEST.sha256").exists())

    @unittest.skipUnless(shutil.which("pdfunite"), "pdfunite not installed")
    def test_init_study_multi_supplement_and_python_templates(self):
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp)
            pdf = base / "paper.pdf"
            s1 = base / "S1_items.pdf"
            s2 = base / "S2_analyses.pdf"
            pdf.write_bytes(_minimal_pdf("Paper"))
            s1.write_bytes(_minimal_pdf("Supplement 1"))
            s2.write_bytes(_minimal_pdf("Supplement 2"))
            studies = base / "studies"
            proc = subprocess.run([
                sys.executable, str(SCRIPTS / "init_study.py"), "py-multi",
                "--pdf", str(pdf), "--supplement", str(s1), "--supplement", str(s2),
                "--repo", "https://example.org/repo", "--lang", "python",
                "--studies-dir", str(studies),
            ], capture_output=True, text=True)
            self.assertEqual(proc.returncode, 0, proc.stderr)
            study = studies / "py-multi"
            merged = study / "intake/supplement.pdf"
            self.assertTrue(merged.is_file())
            if shutil.which("pdfinfo"):
                info = subprocess.run(["pdfinfo", str(merged)], capture_output=True, text=True, check=True).stdout
                self.assertIn("Pages:           2", info)
            events = [json.loads(line) for line in (study / "provenance/log.jsonl").read_text().splitlines()]
            init_ev = events[0]
            self.assertEqual(set(init_ev["input_hashes"]), {"supplement:S1_items.pdf", "supplement:S2_analyses.pdf"})
            self.assertTrue(all("/" not in k for k in init_ev["input_hashes"]))
            self.assertEqual(init_ev["output_hashes"]["intake/supplement.pdf"], sha(merged))
            # Check Python Makefile isolation, SIGNOFF.md placeholder, and packets.json 4B figures read.
            makefile = (study / "Makefile").read_text()
            self.assertIn("PYTHONPATH= uv sync --project env/render --locked", makefile)
            self.assertIn("$(CURDIR)/env/render/library", makefile)
            self.assertIn("Release tag: [[PENDING STEP 7]]", (study / "SIGNOFF.md").read_text())
            packets = read(SCRIPTS / "packets.json")
            self.assertIn("?manuscript/figures/", packets["4B"]["read"])

    def test_concordance_separates_numerical_agreement_from_diagnostic_flags(self):
        import verdict_engine as ve
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            write(root / "protocol/checks.json", {"contract": "1.0"})
            write(root / "intake/original_values.yaml", yaml.safe_dump({"values": {
                "bf_ok": {"value": "10.50", "decimals": 2, "kind": "bf10", "method": "bridge_sampling"},
                "bf_div": {"value": "104.31", "decimals": 2, "kind": "bf10", "method": "bridge_sampling"},
                "bf_bad": {"value": "5.00", "decimals": 2, "kind": "bf10", "method": "bridge_sampling"},
            }}))
            write(root / "results/repro_anchor.json", {"values": {
                "bf_ok": {"value": 10.50, "method": "bridge_sampling", "mcse": 0.05,
                          "diagnostics": {"rhat": 1.000, "ess_bulk": 4000, "ess_tail": 4000, "divergences": 0, "converged": True}},
                "bf_div": {"value": 104.312, "method": "bridge_sampling", "mcse": 0.4,
                           "diagnostics": {"rhat": 1.0004, "ess_bulk": 5000, "ess_tail": 4500, "divergences": 2, "converged": True}},
                "bf_bad": {"value": 2.00, "method": "bridge_sampling", "mcse": 0.05,
                           "diagnostics": {"rhat": 1.000, "ess_bulk": 4000, "ess_tail": 4000, "divergences": 1, "converged": True}},
            }})
            conc = ve.concordance(root, root / "results/repro_anchor.json", None)
            # Existing mechanical label still flags convergence failures as Not reproducible.
            self.assertEqual(conc["values"]["bf_ok"]["paper_vs_anchor"]["label"], "Exact")
            self.assertEqual(conc["values"]["bf_div"]["paper_vs_anchor"]["label"], "Not reproducible")
            self.assertTrue(conc["values"]["bf_div"]["paper_vs_anchor"]["diagnostic_failed"])
            self.assertEqual(conc["values"]["bf_div"]["paper_vs_anchor"]["numerical_label"], "Exact")
            self.assertTrue(conc["values"]["bf_div"]["paper_vs_anchor"]["numerical_within_printed"])
            self.assertEqual(conc["values"]["bf_bad"]["paper_vs_anchor"]["numerical_label"], "Material discrepancy")
            self.assertFalse(conc["values"]["bf_bad"]["paper_vs_anchor"]["numerical_within_printed"])
            ns = conc["numerical_summary"]["paper_vs_anchor"]
            self.assertEqual(ns["computable"], 3)
            self.assertEqual(ns["numerical_exact_printed"], 2)
            self.assertEqual(ns["numerical_exact_tolerance"], 2)
            self.assertEqual(ns["numerical_material"], 1)
            self.assertEqual(ns["diagnostic_flagged"], 2)
            self.assertEqual(ns["diagnostic_flagged_matching_numerical"], 1)

            # Verify Python report helpers expose numerical_summary cleanly.
            write(root / "results/concordance.json", conc)
            write(root / "results/repro_recode.json", {"values": {}})
            write(root / "results/verdicts.json", {"contract": "1.0", "lock": {}, "claims": {}, "checks": {}, "choices": {}})
            write(root / "state/pipeline.json", {"models": {}})
            write(root / "env/packages.json", {"packages": []})
            (root / "results/tier1").mkdir(parents=True, exist_ok=True)
            (root / "results/tier2").mkdir(parents=True, exist_ok=True)
            py_script = """
import sys, types
sys.modules.setdefault("IPython", types.ModuleType("IPython"))
disp = types.ModuleType("IPython.display")
disp.Markdown = lambda x: x
sys.modules.setdefault("IPython.display", disp)
sys.path.insert(0, sys.argv[1])
import quarto_helpers as q
q.load_repro_bundle(sys.argv[2])
assert q.repro_numerical_exact() == 2
assert q.repro_numerical_printed() == 2
assert q.repro_diagnostic_flagged() == 2
assert q.repro_diagnostic_flagged_matching() == 1
"""
            proc = subprocess.run([sys.executable, "-c", py_script, str(REPO / "templates"), str(root)],
                                  capture_output=True, text=True)
            self.assertEqual(proc.returncode, 0, proc.stderr)

    def test_audit_prose_advisories_and_rendered_health(self):
        import audit_prose
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            ms = root / "manuscript/manuscript.qmd"
            supp = root / "manuscript/supplement.qmd"
            ms_html = root / "manuscript/rendered/manuscript.html"
            supp_html = root / "manuscript/rendered/supplement.html"
            setup_r = root / "manuscript/setup.R"
            stale_fig = root / "manuscript/figures/stale_unused.png"
            used_fig = root / "manuscript/figures/used_plot.png"

            write(ms, (
                "# Abstract {#abstract}\n\n"
                "We delve into the original study.\n\n"
                "# Statements\n\n"
                "Original study, social impact and responsibility, AI authorship, transparency, "
                "protocol registration, data and code availability, file-drawer, conflicts of interest, "
                "funding, CRediT, human responsibility [[HUMAN SIGN-OFF: sponsor]].\n"
                "![](figures/used_plot.png)\n"
            ))
            write(supp, "# Supplement\n\nDetails for the original study.\n")
            long_abs = " ".join(["word"] * 245)
            write(ms_html, (
                "<html><body><main>"
                f"<section id='abstract'><h1>Abstract</h1><p>{long_abs}.</p></section>"
                "<section id='results'><h1>Results</h1>"
                "<p>The delivered-basis locked checks and target table used a convergence gate on native execution.</p>"
                "<p>Across pooled experiments, multicultural vignettes shifted belonging and anticipated bias among White participants in the employment setting consistently.</p>"
                "<p>Across pooled experiments, multicultural vignettes shifted belonging and anticipated bias among White respondents in the employment setting substantially.</p>"
                "<p>Across all experimental conditions, survey waves, sensitivity specifications, and participant subgroups in this pooled analysis, the estimated effects across sixteen reported models were 0.11, 0.12, 0.13, 0.14, 0.15, 0.16, 0.17, 0.18, 0.19, 0.20, 0.21, 0.22, 0.23, 0.24, 0.25, and 0.26 standard deviations.</p>"
                "<table><tr><th>Basis</th><th>BF</th></tr><tr><td>A</td><td>10</td></tr></table>"
                "<div class='quarto-float-tbl'><figure><figcaption>Table 1</figcaption><table><tr><th>Ok</th></tr><tr><td>1</td></tr></table></figure></div>"
                "</section></main></body></html>"
            ))
            write(supp_html, (
                "<html><body><main>"
                "<p>This supplement paragraph contains <strong>an inline bold editorial phrase</strong> and a doubled stop..</p>"
                "<div class='quarto-float-tbl'><figure><figcaption>Table S1</figcaption>"
                "<table><tr><th>Check</th><th>Status</th><th>Rule</th></tr>"
                "<tr><td>weakened_uncertain</td><td>Assigned (post-polish)</td><td>BF (claimed , mod )</td></tr>"
                "</table></figure></div>"
                "</main></body></html>"
            ))
            write(setup_r, 'get_f <- function() regmatches(judgements$basis, regexpr("[0-9]+", judgements$basis))\n')
            stale_fig.parent.mkdir(parents=True, exist_ok=True)
            stale_fig.write_bytes(b"png")
            used_fig.write_bytes(b"png")

            res = audit_prose.audit([ms, supp], [ms_html, supp_html], None, base=root)
            self.assertTrue(res["pass"], res["hard_failures"])
            self.assertIn("mechanical", res["scope"])
            soft_details = "\n".join(f"{f['check']}: {f['detail']}" for f in res["soft_findings"])
            for expected_fragment in (
                "A5: advisory word/phrase: delve",
                "A5: pipeline jargon in rendered main prose",
                "A9: rendered abstract is 245 words",
                "A10: near-duplicate sentences",
                "A10: dense numeric paragraph",
                "A10: uncaptioned/unnumbered table: Basis | BF",
                "A10: snake_case tokens in rendered supplement tables",
                "A10: stale 'Assigned' status",
                "A10: blank threshold placeholder",
                "A10: doubled full stop",
                "A10: bold phrases inside running supplement prose",
                "A1: possible regex extraction of numbers from prose field",
                "A10: unreferenced figure file in manuscript/figures/: stale_unused.png",
            ):
                self.assertIn(expected_fragment, soft_details, f"Missing expected soft finding {expected_fragment!r} in:\n{soft_details}")
            # Captioned table and used_plot.png must NOT be flagged.
            self.assertNotIn("used_plot.png", soft_details)
            self.assertNotIn("Ok | 1", soft_details)

    def test_audit_prose_structural_dashboard_and_table_leaks(self):
        import audit_prose
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            ms = root / "manuscript/manuscript.qmd"
            supp = root / "manuscript/supplement.qmd"
            ms_html = root / "manuscript/rendered/manuscript.html"
            supp_html = root / "manuscript/rendered/supplement.html"
            write(ms, (
                "# Abstract {#abstract}\n\nPlain abstract text about the original study.\n\n"
                "# Statements\n\n"
                "Original study, social impact and responsibility, AI authorship, transparency, "
                "protocol registration, data and code availability, file-drawer, conflicts of interest, "
                "funding, CRediT, human responsibility [[HUMAN SIGN-OFF: sponsor]].\n"
            ))
            write(supp, "# Supplement\n\nAudit supplement translating Stata's `mixed ... || study:` command.\n")
            long_para = " ".join(["methodological"] * 185) + "."
            long_note = "Note. " + " ".join(["detail"] * 85) + "."
            long_sent = "Word " + " ".join(["word"] * 37) + "."
            many_long_sents = " ".join([long_sent] * 16)
            pre_results_pad = " ".join(["background"] * 1400) + "."
            write(ms_html, (
                "<html><body><main>"
                "<section id='abstract'>\n<h1>Abstract</h1>\n<p>" + " ".join(["summary"] * 195) + ".</p>\n</section>"
                "<section id='methods'><h1>2 Methods</h1>"
                f"<p>{pre_results_pad}</p>"
                f"<p>{long_para}</p>"
                "<div class='quarto-float-tbl'><figure><figcaption>Table 1</figcaption>"
                "<table><tr><th>Check</th><th>Claims</th><th>Left est.</th><th>Role</th></tr>"
                "<tr><td>T1-01</td><td>C1</td><td>-0.20</td><td>Core; outcome-blind</td></tr></table></figure></div>"
                f"<div class='exhibit-note'><p>{long_note}</p></div>"
                "</section>"
                "<section id='results'><h1>4 Results</h1>"
                f"<p>{many_long_sents}</p>"
                "<p>Our synthetic executability check and planning memos verified decision-bearing layers.</p>"
                "</section>"
                "<section id='statements'><h1>Statements</h1>"
                "<div class='quarto-float-tbl'><figure><figcaption>Table A</figcaption>"
                "<table><tr><th>ID</th></tr><tr><td>T1-99</td></tr></table></figure></div>"
                "</section></main></body></html>"
            ))
            write(supp_html, (
                "<html><body><main>"
                "<div class='quarto-float-tbl'><figure><figcaption>Table S1</figcaption>"
                "<table><tr><th>Check</th></tr><tr><td>T1-01</td></tr></table></figure></div>"
                "</main></body></html>"
            ))
            res = audit_prose.audit([ms, supp], [ms_html, supp_html], None, base=root)
            self.assertTrue(res["pass"], res["hard_failures"])
            soft_details = "\n".join(f"{f['check']}: {f['detail']}" for f in res["soft_findings"])
            for expected_fragment in (
                "A9: heavy pre-Results wall",
                "A10: internal IDs in main-text tables",
                "A10: pipeline taxonomy labels in main-text tables",
                "A10: exhibit note too long",
                "A10: long prose paragraph",
                "A10: high mean sentence length",
                "A10: too many long sentences",
                "A5: pipeline jargon in rendered main prose",
            ):
                self.assertIn(expected_fragment, soft_details, f"Missing {expected_fragment!r} in:\n{soft_details}")
            # Statements table ID T1-99 must NOT be counted as a main-text table ID;
            # 195-word abstract and backticked Stata `mixed` must NOT false-positive.
            self.assertNotIn("T1-99", soft_details)
            self.assertNotIn("advisory evaluative term: mixed", soft_details)
            self.assertNotIn("summary summary", soft_details)
            self.assertEqual(res["metrics"]["manuscript/rendered/manuscript.html"]["paragraphs_over_175"], 3)
            m = res["metrics"]["manuscript/rendered/manuscript.html"]
            self.assertGreater(m["pre_results_whitespace_words"], 1350)
            self.assertGreaterEqual(m["main_table_internal_ids"], 2)
            self.assertGreaterEqual(m["main_table_taxonomy_hits"], 2)
            self.assertEqual(m["long_exhibit_notes"], 1)


class BlindingAndPriorWorkflowTest(WorkflowTest):
    """Tests for prior_knowledge gating (--blind-to-prior), unrestricted online ReviScope, LLM tool-log audit & split routing."""
    test_full_path = test_preflight_reports_each_failure = None
    test_reviscope_track = test_reviscope_failure_is_recorded = test_reviscope_flag_in_a_shared_stage_passes_nothing = None

    def test_prior_knowledge_packet_gating_and_lock(self):
        # Default study (blind_to_prior=False): intake/prior_knowledge.md enters 2A/2B/2C packets and is frozen by lock_plan.
        self.intake()
        s = self.study
        self.assertFalse(read(s / "state/pipeline.json")["blind_to_prior"])
        write(s / "intake/prior_knowledge.md", "# Prior published critiques\nPublished reanalysis found cluster issue.\n")
        write(s / "protocol/postlock_external_candidates.md", "# Post-lock external candidates\n\n## PX-01 (critical)\n")
        folder_2a, _ = self.packet("2A", "2A-prior")
        self.assertTrue((folder_2a / "intake/prior_knowledge.md").is_file())
        self.assertFalse((folder_2a / "protocol/postlock_external_candidates.md").exists())
        # Complete minimal Step 2 files and verify lock_plan freezes both prior_knowledge.md and postlock_external_candidates.md.
        write(s / "protocol/proposals/memo_a.md", "a\n")
        write(s / "protocol/proposals/memo_b.md", "b\n")
        write(s / "protocol/proposals/memo_c.md", "c\n")
        write(s / "protocol/shortlist.md", "keep\n")
        self.wait_reviscope()
        self.reviscope("collect")
        folder_2b, _ = self.packet("2B", "2B-prior")
        self.assertTrue((folder_2b / "intake/prior_knowledge.md").is_file())
        self.assertFalse((folder_2b / "protocol/postlock_external_candidates.md").exists())
        write(s / "protocol/tier1_plan.md", "C1 C2 C3 B1 T1-01 T1-02 X-01")
        write(s / "protocol/checks.json", make_plan())
        write(s / "review/step2_audit.md", "LOCK: PASS\n")
        folder_2c, _ = self.packet("2C", "2C-prior")
        self.assertTrue((folder_2c / "intake/prior_knowledge.md").is_file())
        self.assertFalse((folder_2c / "protocol/postlock_external_candidates.md").exists())
        self.tool("lock_plan", "receipt")
        receipt = read(s / "protocol/lock_receipt.json")
        self.assertIn("intake/prior_knowledge.md", receipt["files"])
        self.assertIn("protocol/postlock_external_candidates.md", receipt["files"])
        self.commit("lock-prior")
        self.tool("lock_plan", "tag")
        self.tool("lock_plan", "verify")
        # Tampering with either optional locked file breaks lock_plan verify.
        write(s / "intake/prior_knowledge.md", "tampered\n")
        self.assertIn("differs from the locked version", self.tool("lock_plan", "verify", ok=False))
        self.git("checkout", "--", "studies/demo/intake/prior_knowledge.md")
        write(s / "protocol/postlock_external_candidates.md", "tampered\n")
        self.assertIn("differs from the locked version", self.tool("lock_plan", "verify", ok=False))
        self.git("checkout", "--", "studies/demo/protocol/postlock_external_candidates.md")
        self.tool("lock_plan", "verify")

        # Benchmark study (--blind-to-prior): build_packet mechanically strips intake/prior_knowledge.md from 2A/2B/2C.
        self.script("init_study", "bench", "--studies-dir", self.repo / "studies",
                    "--pdf", self.base / "paper.pdf", "--repo", "https://example.org/r2", "--blind-to-prior")
        b = self.repo / "studies/bench"
        self.assertTrue(read(b / "state/pipeline.json")["blind_to_prior"])
        write(b / "intake/claims.md", "# C1\n")
        write(b / "intake/targets.yaml", "values:\n  b1: {kind: coef, page: 1, claim: C1, describes: x}\n")
        write(b / "intake/prior_knowledge.md", "Secret prior critique that must be withheld.\n")
        write(b / "dossier/schema_summary.md", "x, y\n")
        write(b / "dossier/code_static/code.R", "print(1)\n")
        write(b / "env/packages.json", {"packages": []})
        write(b / "env/ENVIRONMENT.md", "R\n")
        write(b / "protocol/proposals/memo_a.md", "a\n")
        write(b / "protocol/proposals/memo_b.md", "b\n")
        write(b / "protocol/proposals/memo_c.md", "c\n")
        write(b / "protocol/shortlist.md", "keep\n")
        write(b / "protocol/external_candidates.md", "# External candidates\n\nNone.\n")
        write(b / "protocol/tier1_plan.md", "C1\n")
        write(b / "protocol/checks.json", make_plan())
        self.commit("bench-setup")
        for role in ("2A", "2B", "2C"):
            pkt = Path(self.script("build_packet", "build", "--study", b, "--role", role).strip())
            self.assertFalse((pkt / "intake/prior_knowledge.md").exists(), f"{role} leaked prior_knowledge.md under --blind-to-prior")

    def test_reviscope_online_export_audit_and_split_routing(self):
        s = self.study
        write(s / "protocol/shortlist.md", "keep\n")
        # start works WITHOUT --block.
        self.reviscope("start", "--title", "A Synthetic Paper")
        self.assertEqual(self.wait_reviscope(), "complete")
        review_path = Path(read(s / "provenance/reviscope.json")["run"]) / "out/review.json"
        sources = read(review_path)["sources"]
        findings = [
            self.finding("design:1:blind", severity="critical"),
            self.finding("measurement:1:prior", severity="major"),
            self.finding("statistical_inference:1:data", severity="critical"),
            self.finding("consistency:1:ambig", severity="major"),
            self.finding("design:0:dropped", status="unresolved"),
        ]
        stages = [
            {"name": "study_map", "status": "completed", "tool_calls": [
                {"sequence": 1, "stage": "study_map", "kind": "search", "query": "methodological background",
                 "output": "x" * 1200}
            ]},
            {"name": "review-statistical_inference", "status": "completed", "tool_calls": [
                {"sequence": 1, "stage": "review-statistical_inference", "kind": "fetch",
                 "url": "https://osf.io/abcde/script.R", "output": "loaded script"},
                {"sequence": 2, "stage": "review-statistical_inference", "kind": "search",
                 "query": "incomplete call", "output": "[incomplete]"}
            ]},
        ]
        write(review_path, {"metadata": {"engine_version": "0.test"}, "sources": sources, "findings": findings, "stages": stages})

        # export-audit refuses writing inside the study directory.
        self.assertIn("outside the study directory", self.reviscope("export-audit", "--out", s / "leak.json", ok=False))
        export_path = Path(self.reviscope("export-audit").strip())
        self.assertTrue(export_path.is_file())
        self.assertFalse(export_path.is_relative_to(s))
        exported = read(export_path)
        self.assertEqual([f["id"] for f in exported["eligible_findings"]],
                         ["design:1:blind", "measurement:1:prior", "statistical_inference:1:data", "consistency:1:ambig"])
        self.assertEqual(exported["excluded_before_audit"], {"design:0:dropped": "not supported by its verifier"})
        self.assertEqual(exported["total_tool_calls"], 3)
        self.assertTrue(exported["stages"][0]["tool_calls"][0]["output_preview"].endswith("… [truncated]"))
        self.assertTrue(any("call never finished" in g for g in exported["provenance_gaps"]))

        # Audit validation errors: missing finding, wrong sha256, contradictory shared_stage_contamination.
        bad_audit = self.base / "bad_audit.json"
        write(bad_audit, {"auditor": "test-auditor", "review_sha256": exported["review_sha256"], "summary": "incomplete",
                          "findings": {"design:1:blind": {"classification": "outcome_blind", "reason": "clean"}}})
        self.assertIn("missing classifications", self.reviscope("collect", "--blinding-audit", bad_audit, ok=False))

        write(bad_audit, {"auditor": "test-auditor", "review_sha256": "0" * 64, "summary": "stale",
                          "findings": {f["id"]: {"classification": "outcome_blind", "reason": "ok"} for f in exported["eligible_findings"]}})
        self.assertIn("does not match", self.reviscope("collect", "--blinding-audit", bad_audit, ok=False))

        write(bad_audit, {"auditor": "test-auditor", "review_sha256": exported["review_sha256"],
                          "shared_stage_contamination": True, "summary": "shared stage saw data",
                          "findings": {f["id"]: {"classification": "outcome_blind", "reason": "ok"} for f in exported["eligible_findings"]}})
        self.assertIn("shared_stage_contamination is true", self.reviscope("collect", "--blinding-audit", bad_audit, ok=False))

        # Valid split blinding audit routes outcome_blind + prior_informed -> X-, data_aware + ambiguous -> PX-.
        good_audit = self.base / "good_audit.json"
        write(good_audit, {
            "auditor": "gemini-4-neon",
            "review_sha256": exported["review_sha256"],
            "shared_stage_contamination": False,
            "summary": "Statistical inference stage fetched OSF script; design clean; measurement saw commentary.",
            "findings": {
                "design:1:blind": {"classification": "outcome_blind", "reason": "No target-paper fetches in design stage."},
                "measurement:1:prior": {"classification": "prior_informed", "reason": "Read published commentary only."},
                "statistical_inference:1:data": {"classification": "data_aware", "reason": "Fetched OSF script.R in review-statistical_inference#1."},
                "consistency:1:ambig": {"classification": "ambiguous", "reason": "Unrecorded fetch output could not rule out code access."},
            },
        })
        out = self.reviscope("collect", "--blinding-audit", good_audit)
        self.assertIn("2 candidate(s), 2 post-lock", out)
        self.assertIn("blinding audit split", out)
        ext_text = (s / "protocol/external_candidates.md").read_text()
        post_text = (s / "protocol/postlock_external_candidates.md").read_text()
        self.assertIn("## X-01 (critical)", ext_text)
        self.assertIn("- **Blinding status:** outcome-blind", ext_text)
        self.assertIn("## X-02 (major)", ext_text)
        self.assertIn("- **Blinding status:** prior-informed", ext_text)
        self.assertFalse(re.search("llm|gpt|claude|reviscope", ext_text, re.I))
        self.assertIn("## PX-01 (critical)", post_text)
        self.assertIn("- **Blinding status:** data-aware", post_text)
        self.assertIn("Fetched OSF script.R", post_text)
        self.assertIn("## PX-02 (major)", post_text)
        self.assertIn("- **Blinding status:** ambiguous", post_text)
        ledger = read(s / "provenance/reviscope.json")
        self.assertEqual(ledger["candidates"], {"X-01": "design:1:blind", "X-02": "measurement:1:prior"})
        self.assertEqual(ledger["postlock_candidates"], {"PX-01": "statistical_inference:1:data", "PX-02": "consistency:1:ambig"})
        self.assertEqual(ledger["audit"]["mode"], "llm_tool_log")
        self.assertEqual(ledger["audit"]["verdict"], "split")
        self.assertEqual(ledger["postlock_candidates_sha256"], sha(s / "protocol/postlock_external_candidates.md"))

    def test_reviscope_blind_to_prior_routes_prior_informed_postlock(self):
        self.script("init_study", "bench-rev", "--studies-dir", self.repo / "studies",
                    "--pdf", self.base / "paper.pdf", "--repo", "https://example.org/r3", "--blind-to-prior")
        b = self.repo / "studies/bench-rev"
        write(b / "protocol/shortlist.md", "keep\n")
        self.script("reviscope_track", "start", "--study", b, "--title", "Bench Paper")
        for _ in range(100):
            if self.script("reviscope_track", "status", "--study", b).strip() != "running":
                break
            time.sleep(0.05)
        review_path = Path(read(b / "provenance/reviscope.json")["run"]) / "out/review.json"
        sources = read(review_path)["sources"]
        write(review_path, {"metadata": {"engine_version": "0.test"}, "sources": sources, "stages": [],
                            "findings": [self.finding("design:1:blind"), self.finding("measurement:1:prior")]})
        export_path = Path(self.script("reviscope_track", "export-audit", "--study", b).strip())
        exported = read(export_path)
        self.assertTrue(exported["blind_to_prior"])
        audit_path = self.base / "bench_audit.json"
        write(audit_path, {
            "auditor": "gemini-4-neon", "review_sha256": exported["review_sha256"], "summary": "One prior-informed finding.",
            "findings": {
                "design:1:blind": {"classification": "outcome_blind", "reason": "No target searches."},
                "measurement:1:prior": {"classification": "prior_informed", "reason": "Cited prior commentary."},
            },
        })
        out = self.script("reviscope_track", "collect", "--study", b, "--blinding-audit", audit_path)
        self.assertIn("1 candidate(s), 1 post-lock", out)
        ledger = read(b / "provenance/reviscope.json")
        self.assertEqual(ledger["candidates"], {"X-01": "design:1:blind"})
        self.assertEqual(ledger["postlock_candidates"], {"PX-01": "measurement:1:prior"})

    def test_reviscope_legacy_fallback_routes_flagged_postlock(self):
        s = self.study
        write(s / "protocol/shortlist.md", "keep\n")
        self.findings(self.finding("design:1:ok"), self.finding("measurement:1:flagged", severity="critical"))
        write(self.audit, [{"verdict": "flagged", "tool_calls": 4, "reasons": [
            "review-measurement#1: fetched URL of the benchmark paper: https://osf.io/abcde/"]}])
        self.reviscope("start", "--title", "A Synthetic Paper", "--block", "10.1234/x")
        self.assertEqual(self.wait_reviscope(), "complete")
        out = self.reviscope("collect")
        self.assertIn("1 candidate(s), 1 post-lock", out)
        ledger = read(s / "provenance/reviscope.json")
        self.assertEqual(ledger["candidates"], {"X-01": "design:1:ok"})
        self.assertEqual(ledger["postlock_candidates"], {"PX-01": "measurement:1:flagged"})
        self.assertIn("## PX-01 (critical)", (s / "protocol/postlock_external_candidates.md").read_text())

    def test_report_helpers_blinding_and_prior_origin(self):
        import types
        s = self.study
        write(s / "intake/original_values.yaml", 'values:\n  b1: {value: "0.50", decimals: 2}\n')
        write(s / "results/repro_anchor.json", {"values": {"b1": {"value": 0.5}}})
        write(s / "results/repro_recode.json", {"values": {"b1": {"value": 0.5}}})
        write(s / "results/concordance.json", {"summary": {}, "values": {}})
        write(s / "results/verdicts.json", {"contract": "1.0", "lock": {}, "claims": {}, "checks": {}, "choices": {}})
        plan = make_plan()
        plan["checks"][0]["origin"] = ["prior_knowledge", "X-01"]
        plan["checks"][0]["blinding"] = "prior_informed"
        plan["checks"][0]["legs"][1]["role"] = "separate"
        write(s / "protocol/checks.json", plan)
        write(s / "env/packages.json", {"packages": []})
        (s / "results/tier1").mkdir(parents=True, exist_ok=True)
        (s / "results/tier2").mkdir(parents=True, exist_ok=True)

        # Verify Python helper directly (stubbing IPython.display if absent from tool venv).
        py_script = """
import sys, types
sys.modules.setdefault("IPython", types.ModuleType("IPython"))
disp = types.ModuleType("IPython.display")
disp.Markdown = lambda x: x
sys.modules.setdefault("IPython.display", disp)
sys.path.insert(0, sys.argv[1])
import quarto_helpers as q
q.load_repro_bundle(sys.argv[2])
orig = q.tbl_origin()
assert orig[0]["Proposed in"] == "Prior published critique; X-01", orig
assert orig[0]["Blinding"] == "prior informed", orig
assert orig[1]["Blinding"] == "outcome blind", orig
chk = q.tbl_checks()
assert chk[0]["Blinding"] == "prior informed" and chk[1]["Blinding"] == "outcome blind", chk
"""
        self.call(sys.executable, "-c", py_script, REPO / "templates", s)

        r_lib = os.environ.get("R_LIBS", "").split(":")[0] or (
            str(REPO / "templates/render_env/library") if (REPO / "templates/render_env/library").is_dir() else "")
        if r_lib:
            r_script = """
args <- commandArgs(TRUE)
.libPaths(c(args[3], .libPaths()))
source(args[1])
load_repro_bundle(args[2])
orig <- tbl_origin()
stopifnot(orig[["Proposed in"]][1] == "Prior published critique; X-01")
stopifnot(orig$Blinding[1] == "prior informed", orig$Blinding[2] == "outcome blind")
chk <- tbl_checks()
stopifnot(chk$Blinding[1] == "prior informed", chk$Blinding[2] == "outcome blind")
"""
            self.call("Rscript", "--vanilla", "-e", r_script, REPO / "templates/quarto_helpers.R", s, r_lib)

    def test_translated_and_partial_reproduction_end_to_end(self):
        # Init study with --original-lang stata --lang r -> state records translated=True, original_lang='stata'.
        self.script("init_study", "stata-partial", "--studies-dir", self.repo / "studies",
                    "--pdf", self.base / "paper.pdf", "--repo", "https://doi.org/10.5281/zenodo.7668245",
                    "--lang", "r", "--original-lang", "stata")
        st = self.repo / "studies/stata-partial"
        state = read(st / "state/pipeline.json")
        self.assertEqual((state["lang"], state["original_lang"], state["translated"]), ("r", "stata", True))

        # Populate minimal intake + locked plan where C1 is open, C2 is partial, C3 is restricted (INPS exempted).
        write(st / "intake/claims.md", "# Claims\n")
        write(st / "intake/targets.yaml", yaml.safe_dump({"values": {
            "b1": {"kind": "coef", "page": 2, "claim": "C1", "describes": "open municipal effect"},
            "n1": {"kind": "coef", "page": 8, "claim": "C3", "describes": "restricted INPS wage effect"},
        }}))
        write(st / "intake/original_values.yaml", yaml.safe_dump({"values": {
            "b1": {"kind": "coef", "page": 2, "claim": "C1", "describes": "open municipal effect", "value": "0.50", "decimals": 2},
            "n1": {"kind": "coef", "page": 8, "claim": "C3", "describes": "restricted INPS wage effect", "value": "0.12", "decimals": 2},
        }}))
        write(st / "intake/reconcile_report.json", {"pass": True})
        write(st / "dossier/schema_summary.md", "Open: municipal. Restricted: INPS.\n")
        write(st / "env/packages.json", {"packages": [{"name": "fixest", "version": "0.12.1"}]})
        write(st / "protocol/proposals/memo_a.md", "a\n")
        write(st / "protocol/shortlist.md", "keep\n")
        write(st / "protocol/external_candidates.md", "# External candidates\n\n## X-01 (major)\n\n- **Concern:** x\n")
        plan = make_plan()
        plan["claims"][0]["availability"] = "open"
        plan["claims"][1]["availability"] = "partial"
        plan["claims"][2]["availability"] = "restricted"
        plan["claims"][2]["untested_reason"] = "Restricted INPS administrative microdata exempted from release."
        write(st / "protocol/checks.json", plan)
        write(st / "protocol/tier1_plan.md", "C1 C2 C3 B1 T1-01 T1-02 X-01\n")
        write(st / "review/step2_audit.md", "LOCK: PASS\n")
        write(st / "data/raw/open.csv", "x,y\n1,2\n")
        self.script("blind_seal", "seal", "--study", st, "--key", self.base / "keys/stata-partial.key")
        self.script("lock_plan", "receipt", "--study", st)
        self.commit("stata-partial-lock")
        self.script("lock_plan", "tag", "--study", st)
        self.script("blind_seal", "unseal", "--study", st, "--key", self.base / "keys/stata-partial.key")

        # Export translated anchor and clean-room recode with restricted_data null on n1.
        restricted = {"value": None, "cause_code": "restricted_data", "cause": "INPS microdata exempted (paper p. 1)"}
        write(st / "results/repro_anchor.json", {
            "anchor_mode": "translated", "original_lang": "stata",
            "values": {"b1": {"value": 0.50}, "n1": restricted},
        })
        write(st / "results/repro_recode.json", {"values": {"b1": {"value": 0.50}, "n1": restricted}})
        self.script("verdict_engine", "concordance", "--study", st)
        conc = read(st / "results/concordance.json")
        self.assertEqual((conc["anchor_mode"], conc["original_lang"], conc["reproduction_scope"]), ("translated", "stata", "partial"))
        self.assertEqual(conc["unattributed"], [])
        self.assertEqual(conc["summary"]["paper_vs_anchor"]["computable"], 1)
        self.assertEqual(conc["summary"]["paper_vs_anchor"]["unavailable_source_records"], ["n1"])
        self.assertEqual(conc["values"]["n1"]["paper_vs_anchor"]["cause_code"], "restricted_data")

        # Produce Tier 1 results & verdicts -> verifies partial scope + translated anchor_mode + restricted Untested claim.
        cell = {"evidence_status": "eligible", "route": "primary", "gate": {"pass": True}}
        base = {"execution_status": "complete", "checks_sha256": sha(st / "protocol/checks.json"), "seed": 1, "n_rows": 100}
        write(st / "results/tier1/T1-01.json", {"id": "T1-01", **base, "cells": {"main": {**cell, "anchor": est(.5, .3, .7), "alternative": est(.45, .2, .7)}}})
        write(st / "results/tier1/T1-02.json", {"id": "T1-02", **base, "cells": {"main": {**cell, "anchor": {"bf10": 12}, "alternative": {"bf10": 15}}}})
        write(st / "review/judgements.json", {
            "legs": {},
            "claims": {c: {"takeaway": f"Takeaway {c}"} for c in ("C1", "C2", "C3")},
            "choices": {"B1": {"position": "Inferior", "basis": "cluster"}},
        })
        self.script("verdict_engine", "verdicts", "--study", st)
        self.script("verdict_engine", "verdicts", "--study", st, "--check")
        verdicts = read(st / "results/verdicts.json")
        self.assertEqual((verdicts["anchor_mode"], verdicts["original_lang"], verdicts["reproduction_scope"]), ("translated", "stata", "partial"))
        self.assertEqual({k: (v["availability"], v["label"]) for k, v in verdicts["claims"].items()},
                         {"C1": ("open", "Robust"), "C2": ("partial", "Qualified"), "C3": ("restricted", "Untested")})

        # Verify Python helper renders translated headers and clean restricted-data labels.
        py_script = """
import sys, types
sys.modules.setdefault("IPython", types.ModuleType("IPython"))
disp = types.ModuleType("IPython.display")
disp.Markdown = lambda x: x
sys.modules.setdefault("IPython.display", disp)
sys.path.insert(0, sys.argv[1])
import quarto_helpers as q
q.load_repro_bundle(sys.argv[2])
assert q.anchor_mode() == "translated"
assert q.repro_scope() == "partial"
tc = q.tbl_concordance()
assert "Translated code" in tc[0] and "Reported vs translated code" in tc[0], tc[0]
assert any(r["Reported vs translated code"] == "restricted data" for r in tc), tc
ts = {r["Claim"]: r for r in q.tbl_summary()}
assert ts["C3"]["Reproduced"] == "Unavailable (1)", ts["C3"]
sc = {r["Claim"]: r for r in q.tbl_scorecard()}
assert "Not computable from released records (1 restricted/unavailable)" in sc["C3"]["Reported values reproduced"], sc["C3"]
"""
        self.call(sys.executable, "-c", py_script, REPO / "templates", st)

    def test_methods_recode_data_only_end_to_end(self):
        # Init study with --original-lang none --lang r -> state records original_code=False, translated=False, anchor_mode='methods_recode'.
        self.script("init_study", "data-only-recode", "--studies-dir", self.repo / "studies",
                    "--pdf", self.base / "paper.pdf", "--repo", "https://osf.io/8u6bm/",
                    "--lang", "r", "--original-lang", "none")
        st = self.repo / "studies/data-only-recode"
        state = read(st / "state/pipeline.json")
        self.assertEqual((state["lang"], state["original_lang"], state["original_code"], state["translated"], state["anchor_mode"]),
                         ("r", "none", False, False, "methods_recode"))

        write(st / "intake/claims.md", "# Claims\n")
        write(st / "intake/targets.yaml", yaml.safe_dump({"values": {
            "b1": {"kind": "coef", "page": 2, "claim": "C1", "describes": "main effect from open data"},
            "n1": {"kind": "count", "page": 3, "claim": "C1", "describes": "sample size"},
        }}))
        write(st / "intake/original_values.yaml", yaml.safe_dump({"values": {
            "b1": {"kind": "coef", "page": 2, "claim": "C1", "describes": "main effect from open data", "value": "0.50", "decimals": 2},
            "n1": {"kind": "count", "page": 3, "claim": "C1", "describes": "sample size", "value": "100", "decimals": 0},
        }}))
        write(st / "intake/reconcile_report.json", {"pass": True})
        write(st / "intake/inventory.json", {"files": [{"path": "data/raw/open.csv", "sha256": "abc"}]})
        write(st / "dossier/schema_summary.md", "Open data only; no original scripts released.\n")
        write(st / "dossier/code_static/SCREENING.md", "Exhaustive check confirmed no original analysis code was released.\n")
        write(st / "env/packages.json", {"packages": [{"name": "lme4", "version": "1.1-35"}]})
        write(st / "protocol/proposals/memo_a.md", "a\n")
        write(st / "protocol/shortlist.md", "keep\n")
        write(st / "protocol/external_candidates.md", "# External candidates\n\n## X-01 (major)\n\n- **Concern:** x\n")
        plan = make_plan()
        plan["claims"] = [plan["claims"][0]]
        plan["claims"][0]["statistic_ids"] = ["b1", "n1"]
        plan["checks"] = [plan["checks"][0]]
        plan["checks"][0]["legs"] = [plan["checks"][0]["legs"][0]]
        plan["choices"][0]["claims"] = ["C1"]
        write(st / "protocol/checks.json", plan)
        write(st / "protocol/tier1_plan.md", "C1 B1 T1-01 X-01\n")
        write(st / "review/step2_audit.md", "LOCK: PASS\n")
        write(st / "data/raw/upstream/open.csv", "x,y\n1,2\n")
        write(st / "data/raw/open.csv", "x,y\n1,2\n")
        self.script("blind_seal", "seal", "--study", st, "--key", self.base / "keys/data-only-recode.key")
        self.script("lock_plan", "receipt", "--study", st)
        self.commit("data-only-recode-lock")
        self.script("lock_plan", "tag", "--study", st)
        self.script("blind_seal", "unseal", "--study", st, "--key", self.base / "keys/data-only-recode.key")
        shutil.copytree(st / "data/raw/upstream", st / "original")

        # Verify build_packet check --role 3A passes with paper/claims/original data and no original scripts.
        self.script("build_packet", "check", "--study", st, "--role", "3A")

        write(st / "results/repro_anchor.json", {
            "anchor_mode": "methods_recode", "original_lang": "none",
            "values": {"b1": {"value": 0.50}, "n1": {"value": 100}},
        })
        write(st / "results/repro_recode.json", {"values": {"b1": {"value": 0.50}, "n1": {"value": 100}}})
        self.script("verdict_engine", "concordance", "--study", st)
        conc = read(st / "results/concordance.json")
        self.assertEqual((conc["anchor_mode"], conc["original_lang"], conc["reproduction_scope"]), ("methods_recode", "none", "full"))
        self.assertIn("primary-recode", conc["paper_rule"])
        self.assertEqual(conc["unattributed"], [])

        cell = {"evidence_status": "eligible", "route": "primary", "gate": {"pass": True}}
        base = {"execution_status": "complete", "checks_sha256": sha(st / "protocol/checks.json"), "seed": 1, "n_rows": 100}
        write(st / "results/tier1/T1-01.json", {"id": "T1-01", **base, "cells": {"main": {**cell, "anchor": est(.5, .3, .7), "alternative": est(.45, .2, .7)}}})
        write(st / "review/judgements.json", {
            "legs": {},
            "claims": {"C1": {"takeaway": "Takeaway C1"}},
            "choices": {"B1": {"position": "Inferior", "basis": "cluster"}},
        })
        self.script("verdict_engine", "verdicts", "--study", st)
        self.script("verdict_engine", "verdicts", "--study", st, "--check")
        verdicts = read(st / "results/verdicts.json")
        self.assertEqual((verdicts["anchor_mode"], verdicts["original_lang"]), ("methods_recode", "none"))

        py_script = """
import sys, types
sys.modules.setdefault("IPython", types.ModuleType("IPython"))
disp = types.ModuleType("IPython.display")
disp.Markdown = lambda x: x
sys.modules.setdefault("IPython.display", disp)
sys.path.insert(0, sys.argv[1])
import quarto_helpers as q
q.load_repro_bundle(sys.argv[2])
assert q.anchor_mode() == "methods_recode"
tc = q.tbl_concordance()
assert "Primary recode" in tc[0] and "Reported vs primary recode" in tc[0], tc[0]
assert "Independent recode" in tc[0] and "Reported vs independent recode" in tc[0], tc[0]
t1 = q.tbl_tier1()
assert "Primary recode anchor" in t1[0], t1[0]
tm = {r["Role"]: r["CRediT contribution"] for r in q.tbl_models()}
assert "Methods-based recode" in tm["3A"], tm["3A"]
"""
        self.call(sys.executable, "-c", py_script, REPO / "templates", st)

        r_lib = os.environ.get("R_LIBS", "").split(":")[0] or (
            str(REPO / "templates/render_env/library") if (REPO / "templates/render_env/library").is_dir() else "")
        if r_lib:
            r_script = """
args <- commandArgs(TRUE)
.libPaths(c(args[3], .libPaths()))
source(args[1])
load_repro_bundle(args[2])
stopifnot(anchor_mode() == "methods_recode")
tc <- tbl_concordance()
stopifnot(all(c("Primary recode", "Independent recode", "Reported vs primary recode", "Reported vs independent recode") %in% names(tc)))
t1 <- tbl_tier1()
stopifnot("Primary recode anchor" %in% names(t1))
tm <- tbl_models()
stopifnot(grepl("Methods-based recode", tm[["CRediT contribution"]][tm$Role == "3A"]))
"""
            self.call("Rscript", "--vanilla", "-e", r_script, REPO / "templates/quarto_helpers.R", st, r_lib)


if __name__ == "__main__":
    unittest.main()
