#!/usr/bin/env python3
"""Run ReviScope on the published paper and route sourced ideas to pre-lock or post-lock review.

check         The command, profile and subscription logins work; no metered API key is used.
start         Copy the paper (and intake/supplement.pdf, intake/preregistration.pdf) outside the
              repository and start the review there in the background. A second start resumes it.
status        running, complete, partial or failed.
export-audit  Export eligible findings and recorded stage tool calls outside the repository for
              an independent LLM blinding audit.
collect       After protocol/shortlist.md is fixed: apply the LLM blinding audit (--blinding-audit)
              or fall back to the URL/query audit, write up to ten blinded pre-lock candidates to
              protocol/external_candidates.md (X-01..), and route data-aware/ambiguous findings to
              protocol/postlock_external_candidates.md (PX-01..) for Step 4A post-lock review.

The state is in provenance/reviscope.json; the run stays in <packet root>/<slug>-reviscope.
REVISCOPE_BIN names the command. Models run through subscription CLIs, in a shell that cannot
read the home directory. They can search the web freely; the post-run tool-call-log audit
classifies each finding as outcome_blind, prior_informed, data_aware, or ambiguous and routes
it accordingly.
"""
import argparse
import json
import os
from pathlib import Path
import re
import subprocess
import tempfile

from build_packet import packet_root
from update_tasks import atomic, make_event, read_json, record, recover, save_json, sha, study_lock, utc

DEFAULT_BIN = "~/Documents/Coding/coarse-socpsy/.venv/bin/reviscope"
PROFILES = ("quantitative_social_science", "social_psychology", "education")
MODULES = ("design", "measurement", "statistical_inference", "consistency", "interpretation", "overview", "blind_spots")
SUPPORTED = ("llm_supported", "supported", "recomputed", "verified_deterministic")
CLASSIFICATIONS = ("outcome_blind", "prior_informed", "data_aware", "ambiguous")
METERED = ("ANTHROPIC_API_KEY", "ANTHROPIC_AUTH_TOKEN", "OPENAI_API_KEY", "CODEX_API_KEY", "OPENROUTER_API_KEY")
GAP = re.compile(r"call never finished|fetch without a recorded page URL|stage failed|no tool-call provenance")
MODEL_STAGES = re.compile(r"^(study_map|review-.+|verification(?:-.+)?|editorial|judge|cluster|cluster-merge|normalize.*)$")
LIMIT = 10
OUTPUT_PREVIEW_LIMIT = 800
SOURCES = {"paper": "intake/paper.pdf", "supplement": "intake/supplement.pdf", "preregistration": "intake/preregistration.pdf"}


def binary():
    path = Path(os.environ.get("REVISCOPE_BIN", DEFAULT_BIN)).expanduser()
    if not path.is_file():
        raise ValueError(f"ReviScope not found at {path}; set REVISCOPE_BIN")
    return path


def environment():
    return {k: v for k, v in os.environ.items() if k not in METERED}


def output(*cmd):
    try:
        proc = subprocess.run([str(c) for c in cmd], capture_output=True, text=True, env=environment())
    except OSError as exc:
        return False, str(exc)
    return proc.returncode == 0, (proc.stdout + proc.stderr).strip()


def check(settings):
    """Return a list of problems."""
    try:
        ok, listed = output(binary(), "profiles")
    except ValueError as exc:
        return [str(exc)]
    problems = [] if ok and settings["profile"] in listed.split() else [f"profile {settings['profile']} not available: {listed[:200]}"]
    ok, text = output("codex", "login", "status")
    if not ok or "ChatGPT" not in text:
        problems.append("codex is not signed in with a ChatGPT subscription")
    ok, text = output("claude", "auth", "status")
    if not ok or not re.search(r'"authMethod":\s*"claude.ai"', text):
        problems.append("claude is not signed in with a claude.ai subscription")
    return problems


def run_dir(root):
    path = packet_root() / f"{root.name}-reviscope"
    if path.resolve().is_relative_to(Path(__file__).resolve().parents[1]):
        raise ValueError("the packet root must lie outside the repository")
    return path


def ledger(root):
    path = root / "provenance/reviscope.json"
    return read_json(path) if path.is_file() else {"attempts": 0}


def running(data):
    try:
        os.kill(data["pid"], 0)
        return True
    except (KeyError, ProcessLookupError):
        return False


def status(root, data):
    run = run_dir(root)
    if not data["attempts"]:
        return "not started"
    if not (run / "exit").is_file():
        return "running" if running(data) else "failed"
    code = int((run / "exit").read_text().strip() or 1)
    if code in (0, 2) and (run / "out/review.json").is_file():
        return {0: "complete", 2: "partial"}[code]
    return "failed"


def start(root, args):
    state = read_json(root / "state/pipeline.json")
    data = ledger(root)
    if (root / "protocol/external_candidates.md").exists():
        raise ValueError("already collected")
    if status(root, data) in ("running", "complete"):
        raise ValueError(f"the run is {status(root, data)}")
    if problems := check(state["reviscope"]):
        raise ValueError("; ".join(problems))
    run = run_dir(root)
    if data["attempts"] == 0 and run.exists():
        raise ValueError(f"{run} exists from another study; remove it first")
    (run / "in").mkdir(parents=True, exist_ok=True)
    inputs = {}
    for kind, name in SOURCES.items():
        if (root / name).is_file():
            copy = run / "in" / f"{kind}.pdf"
            copy.write_bytes((root / name).read_bytes())
            inputs[name] = sha(copy)
    (run / "exit").unlink(missing_ok=True)
    reviewer, verifier = (state["models"][f"reviscope-{k}"] for k in ("reviewer", "verifier"))
    cmd = [str(binary()), "review", "in/paper.pdf", "--profile", state["reviscope"]["profile"], "--no-metacheck",
           "--backend", "codex", "--model", reviewer["model"], "--effort", reviewer["options"]["reasoningEffort"],
           "--verifier-backend", "claude", "--verifier-model", verifier["model"],
           "--verifier-effort", verifier["options"]["effort"], "--out", "out"]
    for kind in ("supplement", "preregistration"):
        if (run / f"in/{kind}.pdf").is_file():
            cmd += [f"--{kind}", f"in/{kind}.pdf"]
    with (run / "driver.log").open("ab") as log:
        # The exit code is written by the shell, so it survives the coordinator's session.
        proc = subprocess.Popen(["sh", "-c", '"$@"; echo $? > exit.tmp && mv exit.tmp exit', "sh", *cmd], cwd=run,
                                stdin=subprocess.DEVNULL, stdout=log, stderr=log, env=environment(), start_new_session=True)
    data.update(pid=proc.pid, started=utc(), attempts=data["attempts"] + 1, run=str(run), inputs=inputs, title=args.title,
                blocked=sorted({*args.block, *([state["repo"]] if "." in (state.get("repo") or "") else [])}), command=cmd)
    save_json(root / "provenance/reviscope.json", data)
    return f"started attempt {data['attempts']} in {run}"


def exclusions(audit):
    """Modules, or everything, that a recorded tool call could have contaminated.

    Gaps in the record (a call that never finished) exclude nothing; they are kept in the ledger.
    """
    modules, everything = set(), None
    for reason in audit["reasons"]:
        if GAP.search(reason):
            continue
        stage = re.split(r"[#:]", reason, maxsplit=1)[0]
        match = re.match(r"(?:review|verification)-([a-z_]+?)(?:-\d+(?:-tables)?)?$", stage)
        if match:
            modules.add(match.group(1))
        else:
            everything = reason
    return modules, everything


def eligible_findings(review):
    """Split publishable critical/major findings into methodologically eligible vs non-audit drops."""
    eligible, dropped = [], {}
    for row in review.get("findings", []):
        if row.get("merged_into") or row.get("editorial_disposition") != "publish" or row.get("severity") not in ("critical", "major"):
            continue  # ordinary editorial selection, not a quarantine
        why = ("not supported by its verifier" if row.get("status") not in SUPPORTED else
               f"module {row['module']} is not methodological" if row.get("module") not in MODULES else
               "no located quotation" if not row.get("evidence") else None)
        if why:
            dropped[row["id"]] = why
        else:
            eligible.append(row)
    return eligible, dropped


def select(review, audit):
    modules, everything = exclusions(audit)
    kept, dropped = [], {}
    for row in review["findings"]:
        if row.get("merged_into") or row.get("editorial_disposition") != "publish" or row.get("severity") not in ("critical", "major"):
            continue  # ordinary editorial selection, not a quarantine
        why = (f"tool-use audit: {everything}" if everything else
               f"tool-use audit: stage for {row['module']}" if row["module"] in modules else
               "not supported by its verifier" if row.get("status") not in SUPPORTED else
               f"module {row['module']} is not methodological" if row["module"] not in MODULES else
               "no located quotation" if not row.get("evidence") else None)
        if why:
            dropped[row["id"]] = why
        else:
            kept.append(row)
    kept.sort(key=lambda row: row["severity"] != "critical")
    dropped.update({row["id"]: f"beyond the first {LIMIT}" for row in kept[LIMIT:]})
    return kept[:LIMIT], dropped


def flatten_stages(review):
    stages = review.get("stages", [])
    if isinstance(stages, dict):
        return [stage for group in stages.values() for stage in group]
    return stages if isinstance(stages, list) else []


def summarize_output(value):
    if value is None:
        return ""
    if isinstance(value, str):
        text = value
    else:
        try:
            text = json.dumps(value, ensure_ascii=False)
        except TypeError:
            text = str(value)
    return text if len(text) <= OUTPUT_PREVIEW_LIMIT else text[:OUTPUT_PREVIEW_LIMIT] + "… [truncated]"


def extract_stage_calls(review):
    """Summarize all recorded stage tool calls and provenance gaps for an external blinding auditor."""
    summaries, gaps, total_calls = [], [], 0
    for stage in flatten_stages(review):
        name = stage.get("name", "?")
        raw_calls = stage.get("tool_calls", [])
        if MODEL_STAGES.match(name):
            if stage.get("status") == "failed":
                gaps.append(f"{name}: stage failed ({stage.get('error') or 'no error recorded'}); tool calls may be incomplete")
            elif stage.get("cache_key") and "tool_calls" not in stage:
                gaps.append(f"{name}: no tool-call provenance recorded")
        calls = []
        for call in raw_calls:
            total_calls += 1
            incomplete = str(call.get("output", "")).startswith("[incomplete")
            if MODEL_STAGES.match(name):
                if incomplete:
                    gaps.append(f"{name}#{call.get('sequence')}: call never finished")
                elif (call.get("kind") == "fetch" and not call.get("url") and not call.get("opened_urls")
                      and not call.get("error")):
                    gaps.append(f"{name}#{call.get('sequence')}: fetch without a recorded page URL")
            calls.append({
                "sequence": call.get("sequence"),
                "stage": call.get("stage") or name,
                "kind": call.get("kind"),
                "query": call.get("query"),
                "url": call.get("url"),
                "opened_urls": call.get("opened_urls") or [],
                "result_urls": call.get("result_urls") or [],
                "command": call.get("command"),
                "error": call.get("error"),
                "incomplete": incomplete,
                "output_preview": summarize_output(call.get("output")),
            })
        summaries.append({
            "name": name,
            "status": stage.get("status"),
            "error": stage.get("error"),
            "tool_call_count": len(calls),
            "tool_calls": calls,
        })
    return summaries, total_calls, gaps


def load_verified_review(data, run):
    review_path = run / "out/review.json"
    review = read_json(review_path)
    wanted = set(data["inputs"].values())
    if not wanted <= {s.get("sha256") for s in review.get("sources", [])}:
        raise ValueError("review.json was not made from this study's paper")
    return review, sha(review_path)


def export_audit(root, args):
    data, run = ledger(root), run_dir(root)
    now = status(root, data)
    if now in ("running", "not started"):
        raise ValueError(f"the run is {now}")
    if now == "failed":
        raise ValueError("the run failed; no review.json to audit")
    if now != "complete" and data["attempts"] < 2:
        raise ValueError(f"the run is {now}; run start once more, which resumes it")
    review, review_sha = load_verified_review(data, run)
    eligible, non_audit_dropped = eligible_findings(review)
    stages, total_calls, gaps = extract_stage_calls(review)
    state = read_json(root / "state/pipeline.json")
    out_path = args.out.resolve() if args.out else (run / "blinding_audit_input.json")
    if out_path.is_relative_to(root):
        raise ValueError("export-audit output must lie outside the study directory")
    payload = {
        "study": root.name,
        "title": data.get("title"),
        "repo": state.get("repo"),
        "blocked": data.get("blocked", []),
        "blind_to_prior": bool(state.get("blind_to_prior", False)),
        "status": now,
        "review_sha256": review_sha,
        "exported_at": utc(),
        "total_tool_calls": total_calls,
        "provenance_gaps": gaps,
        "eligible_findings": [
            {k: row.get(k) for k in ("id", "module", "severity", "status", "claim", "rationale",
                                     "counterargument", "remedy", "evidence", "external_evidence")}
            for row in eligible
        ],
        "excluded_before_audit": non_audit_dropped,
        "stages": stages,
        "expected_output_schema": {
            "auditor": "string (model or role identifier)",
            "review_sha256": review_sha,
            "shared_stage_contamination": "boolean (true if a shared upstream stage like study_map saw data/code/results)",
            "summary": "string (one-sentence summary of tool-call exposure)",
            "findings": {
                "<finding_id>": {
                    "classification": "outcome_blind | prior_informed | data_aware | ambiguous",
                    "reason": "string citing the relevant stage tool calls or absence of exposure",
                }
            },
        },
    }
    out_path.parent.mkdir(parents=True, exist_ok=True)
    save_json(out_path, payload)
    return str(out_path)


def apply_blinding_audit(eligible, non_audit_dropped, audit_doc, review_sha, blind_to_prior, total_calls):
    if not isinstance(audit_doc, dict):
        raise ValueError("blinding audit must be a JSON object")
    auditor = audit_doc.get("auditor")
    summary = audit_doc.get("summary")
    if not isinstance(auditor, str) or not auditor.strip():
        raise ValueError("blinding audit needs a non-empty 'auditor' string")
    if not isinstance(summary, str) or not summary.strip():
        raise ValueError("blinding audit needs a non-empty 'summary' string")
    if audit_doc.get("review_sha256") and audit_doc["review_sha256"] != review_sha:
        raise ValueError("blinding audit review_sha256 does not match this run's review.json")
    shared = bool(audit_doc.get("shared_stage_contamination", False))
    findings_map = audit_doc.get("findings")
    if not isinstance(findings_map, dict):
        raise ValueError("blinding audit needs a 'findings' object")
    eligible_ids = {row["id"] for row in eligible}
    missing = sorted(eligible_ids - set(findings_map))
    if missing:
        raise ValueError(f"blinding audit is missing classifications for: {', '.join(missing)}")
    extra = sorted(set(findings_map) - eligible_ids)
    if extra:
        raise ValueError(f"blinding audit names unknown/ineligible finding IDs: {', '.join(extra)}")

    prelock_allowed = ("outcome_blind",) if blind_to_prior else ("outcome_blind", "prior_informed")
    kept, postlock = [], []
    dropped = dict(non_audit_dropped)
    classifications, reasons = {}, {}
    for row in eligible:
        fid = row["id"]
        entry = findings_map[fid]
        if not isinstance(entry, dict):
            raise ValueError(f"blinding audit entry for {fid} must be an object")
        cls = entry.get("classification")
        reason = entry.get("reason")
        if cls not in CLASSIFICATIONS:
            raise ValueError(f"blinding audit classification for {fid} must be one of {CLASSIFICATIONS}, got {cls!r}")
        if not isinstance(reason, str) or not reason.strip():
            raise ValueError(f"blinding audit entry for {fid} needs a non-empty 'reason'")
        if shared and cls == "outcome_blind":
            raise ValueError(f"{fid}: shared_stage_contamination is true, so no finding may be classified outcome_blind")
        classifications[fid] = cls
        reasons[fid] = flat(reason)
        if cls in prelock_allowed:
            kept.append(row)
        else:
            postlock.append(row)
            dropped[fid] = f"routed to post-lock ({cls}): {flat(reason)}"

    kept.sort(key=lambda row: row["severity"] != "critical")
    postlock.sort(key=lambda row: row["severity"] != "critical")
    dropped.update({row["id"]: f"beyond the first {LIMIT}" for row in kept[LIMIT:]})
    for row in postlock[LIMIT:]:
        dropped[row["id"]] = f"{dropped[row['id']]} (beyond the first {LIMIT} post-lock)"

    if not eligible:
        verdict = "clean"
    elif not shared and all(classifications[row["id"]] == "outcome_blind" for row in eligible):
        verdict = "clean"
    elif not kept and postlock:
        verdict = "flagged"
    elif postlock:
        verdict = "split"
    else:
        verdict = "prior_informed"

    audit_record = {
        "mode": "llm_tool_log",
        "auditor": auditor.strip(),
        "verdict": verdict,
        "shared_stage_contamination": shared,
        "summary": flat(summary),
        "tool_calls": total_calls,
        "findings": {fid: {"classification": classifications[fid], "reason": reasons[fid]} for fid in sorted(classifications)},
    }
    return kept[:LIMIT], postlock[:LIMIT], dropped, classifications, reasons, audit_record


def flat(text):
    return re.sub(r"\s+", " ", str(text)).strip()


def _render_items(items, prefix, classifications=None, reasons=None):
    lines = []
    for i, row in enumerate(items, 1):
        lines += ["", f"## {prefix}-{i:02d} ({row['severity']})", ""]
        if classifications and row["id"] in classifications:
            cls = classifications[row["id"]]
            if cls == "prior_informed" and prefix == "X":
                status_line = ("prior-informed (not outcome-blind; may inform a core check only as a methodological "
                               "correction; equally defensible checks must have role separate)")
            elif cls == "outcome_blind":
                status_line = "outcome-blind"
            else:
                status_line = cls.replace("_", "-")
            lines.append(f"- **Blinding status:** {status_line}")
        if reasons and row["id"] in reasons:
            lines.append(f"- **Routing reason:** {flat(reasons[row['id']])}")
        lines += [f"- **{label}:** {flat(row[key])}" for label, key in
                  (("Concern", "claim"), ("Reasoning", "rationale"), ("Counterargument", "counterargument"), ("Suggested remedy", "remedy"))
                  if row.get(key)]
        for e in row["evidence"]:
            where = f"{str(e.get('source_id', 'source')).rsplit('-', 1)[0]}, p. {e['page']}" if e.get("page") else str(e.get("source_id", "source")).rsplit("-", 1)[0]
            lines.append(f"- **Source ({where}):** “{flat(e['quote'])}”")
    return lines


def render(kept, note, classifications=None):
    lines = ["# External candidates", "", "Ideas from a paper-only reviewer that saw no data, code, memo or earlier result. They are unproven "
             "hypotheses with no vote and no protection. Severity is the reviewer's opinion.", "", note]
    lines += _render_items(kept, "X", classifications=classifications)
    return "\n".join(lines) + "\n"


def render_postlock(postlock, note, classifications=None, reasons=None):
    lines = ["# Post-lock external candidates", "",
             "Ideas from the paper-only external review whose generating or verifying stage may have inspected the "
             "study's released code, data, supplement, or (in blind-to-prior mode) prior published critiques. "
             "Forbidden from Step 2 pre-lock planning packets; reviewed post-lock in Step 4A as data-aware Tier 2 "
             "diagnostic candidates only (never promoted to Tier 1).", "", note]
    lines += _render_items(postlock, "PX", classifications=classifications, reasons=reasons)
    return "\n".join(lines) + "\n"


def audit_calls(data, run):
    engine = binary().parents[2]
    with tempfile.TemporaryDirectory() as temp:
        out = Path(temp) / "audit.json"
        cmd = [binary().parent / "python", engine / "eval/audit_tool_use.py", run / "out", "--title", data["title"], "--json", out]
        for url in data["blocked"]:
            cmd += ["--block", url]
        ok, text = output(*cmd)
        if not out.is_file():
            raise ValueError(f"tool-use audit failed: {text[-800:]}")
        return read_json(out)[0]


def collect(root, args):
    if not (root / "protocol/shortlist.md").is_file():
        raise ValueError("fix protocol/shortlist.md from the three memos first")
    target = root / "protocol/external_candidates.md"
    postlock_target = root / "protocol/postlock_external_candidates.md"
    data, run = ledger(root), run_dir(root)
    if target.exists():
        raise ValueError("already collected")
    now = status(root, data)
    if now in ("running", "not started"):
        raise ValueError(f"the run is {now}")
    if now != "complete" and data["attempts"] < 2:
        raise ValueError(f"the run is {now}; run start once more, which resumes it")
    state = read_json(root / "state/pipeline.json")
    blind_to_prior = bool(state.get("blind_to_prior", False))
    kept, postlock, dropped, audit = [], [], {}, None
    classifications, reasons = {}, {}
    if now == "failed":
        if args.blinding_audit:
            raise ValueError("cannot apply --blinding-audit to a failed run")
        tail = (run / "driver.log").read_text(errors="replace")[-400:] if (run / "driver.log").is_file() else ""
        data["reason"] = flat(tail) or "no output"
        note = "No candidates: the review did not finish after two attempts."
        postlock_note = "No post-lock candidates: the review did not finish after two attempts."
    else:
        review, review_sha = load_verified_review(data, run)
        base_note = ("All review stages finished." if now == "complete"
                     else "The review is partial: some stages did not finish, so a missing topic is not a clean one.")
        if args.blinding_audit:
            eligible, non_audit_dropped = eligible_findings(review)
            _, total_calls, _ = extract_stage_calls(review)
            audit_doc = read_json(args.blinding_audit)
            kept, postlock, dropped, classifications, reasons, audit = apply_blinding_audit(
                eligible, non_audit_dropped, audit_doc, review_sha, blind_to_prior, total_calls)
            data.update(review_sha256=review_sha, engine=review["metadata"].get("engine_version"), audit=audit)
        else:
            audit = audit_calls(data, run)
            kept, dropped = select(review, audit)
            eligible, _ = eligible_findings(review)
            flagged_rows = [row for row in eligible if str(dropped.get(row["id"], "")).startswith("tool-use audit:")]
            flagged_rows.sort(key=lambda row: row["severity"] != "critical")
            postlock = flagged_rows[:LIMIT]
            classifications = {row["id"]: "url_flagged" for row in postlock}
            reasons = {row["id"]: dropped[row["id"]] for row in postlock}
            data.update(review_sha256=review_sha, engine=review["metadata"].get("engine_version"),
                        audit={k: audit[k] for k in ("verdict", "reasons", "tool_calls")})
        note = base_note
        if not kept:
            note += " No candidates passed the filter."
        if postlock:
            note += f" {len(postlock)} additional candidate(s) were routed to post-lock review."
        postlock_note = base_note + (f" {len(postlock)} candidate(s) routed for Step 4A post-lock diagnostic review."
                                     if postlock else " No candidates were routed to post-lock review.")
    atomic(target, render(kept, note, classifications=classifications if args.blinding_audit else None))
    atomic(postlock_target, render_postlock(postlock, postlock_note, classifications=classifications, reasons=reasons))
    data.update(
        status=now, collected=utc(),
        candidates={f"X-{i:02d}": row["id"] for i, row in enumerate(kept, 1)},
        postlock_candidates={f"PX-{i:02d}": row["id"] for i, row in enumerate(postlock, 1)},
        excluded=dropped,
        candidates_sha256=sha(target),
        postlock_candidates_sha256=sha(postlock_target),
    )
    data.pop("pid", None)
    save_json(root / "provenance/reviscope.json", data)
    with study_lock(root):
        recover(root)
        record(root, read_json(root / "state/pipeline.json"), make_event(
            "reviscope", "reviscope", f"{now}: {len(kept)} candidates, {len(postlock)} post-lock", data["inputs"],
            {"protocol/external_candidates.md": sha(target), "protocol/postlock_external_candidates.md": sha(postlock_target)}))
    audit_label = "blinding audit" if args.blinding_audit else "tool-use audit"
    return (f"{now}: {len(kept)} candidate(s), {len(postlock)} post-lock, {len(dropped)} excluded"
            + (f"; {audit_label} {audit['verdict']}" if audit else ""))


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("action", choices=("check", "start", "status", "export-audit", "collect"))
    parser.add_argument("--study", required=True, type=Path)
    parser.add_argument("--title", help="start: exact title of the paper")
    parser.add_argument("--block", action="append", default=[], help="start: optional DOI or URL hints for legacy URL audit (repeatable)")
    parser.add_argument("--out", type=Path, help="export-audit: output JSON path outside the study directory")
    parser.add_argument("--blinding-audit", type=Path, help="collect: LLM blinding-audit JSON deciding pre-lock vs post-lock routing")
    args = parser.parse_args()
    root = args.study.resolve()
    if args.action == "start" and not args.title:
        parser.error("start needs --title")
    try:
        if args.action == "check":
            problems = check(read_json(root / "state/pipeline.json")["reviscope"])
            if problems:
                raise ValueError("; ".join(problems))
            print("ReviScope ready")
        else:
            dispatch = {"start": start, "export-audit": export_audit, "collect": collect,
                        "status": lambda r, a: status(r, ledger(r))}
            print(dispatch[args.action](root, args))
    except (OSError, KeyError, ValueError) as exc:
        parser.exit(1, f"ReviScope {args.action} failed: {exc}\n")


if __name__ == "__main__":
    main()
