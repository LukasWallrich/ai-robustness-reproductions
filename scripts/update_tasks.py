#!/usr/bin/env python3
"""Record a stage decision and regenerate the study task board."""
import argparse
from contextlib import contextmanager
from datetime import datetime, timezone
import fcntl
import hashlib
import json
import os
from pathlib import Path
import subprocess
import tempfile
import uuid

STAGES = [
    "Intake and scoping", "Environment, acquisition and blind packet", "Tier 1 ideation",
    "Review and adjudication", "Pre-lock double implementation", "Lock and unseal",
    "Computational reproduction", "Tier 1 execution and verification", "Tier 2 diagnostics",
    "Blind verdict elicitation", "Manuscript and supplement", "Editorial review",
    "Cold audit and release",
]
V1_STAGES = (
    "Intake, environment and blind packet",
    "Blinded Tier 1 ideation, cull, audit and lock",
    "Computational reproduction and clean-room recode",
    "Tier 1 and Tier 2 execution, audit and verdicts",
    "Manuscript and supplement",
    "Editorial review, revision and packaging",
    "Cold clean-room audit",
)
STATUSES = ("pending", "in_progress", "completed", "blocked", "not_submission_ready")


def utc():
    return datetime.now(timezone.utc).isoformat()


def sha(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def atomic(path, content, mode=0o644):
    with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as tmp:
        name = Path(tmp.name)
        try:
            tmp.write(content.encode())
            tmp.flush()
            os.fchmod(tmp.fileno(), mode)
            os.fsync(tmp.fileno())
            os.replace(name, path)
        finally:
            name.unlink(missing_ok=True)


def save_json(path, obj, mode=0o644):
    atomic(path, json.dumps(obj, indent=2, ensure_ascii=False, allow_nan=False) + "\n", mode)


def read_json(path):
    return json.loads(path.read_text())


@contextmanager
def study_lock(root):
    fd = os.open(root / "state", os.O_RDONLY)
    try:
        fcntl.flock(fd, fcntl.LOCK_EX)
        yield
    finally:
        os.close(fd)


def board(state):
    lines = [f"# Tasks for {state['slug']}", "", "| Stage | Task | Status | Attempts | Receipts |",
             "|---|---|---|---:|---|"]
    for stage, row in state["stages"].items():
        receipts = ", ".join(row["receipts"])
        lines.append(f"| {stage} | {row['name']} | {row['status']} | {row['attempts']} | {receipts} |")
    return "\n".join(lines) + "\n"


def record(root, state, event):
    """The pending record makes a multi-file update replayable after interruption."""
    pending = root / "state/.pending.json"
    save_json(pending, {"state": state, "event": event})
    recover(root)


def recover(root):
    pending = root / "state/.pending.json"
    if not pending.exists():
        return
    tx = read_json(pending)
    event = tx["event"]
    log = root / "provenance/log.jsonl"
    # Preserve complete earlier entries and repair a partial final append.
    with log.open("a+b") as stream:
        stream.seek(0)
        last = None
        while line := stream.readline():
            if not line.endswith(b"\n"):
                stream.truncate(stream.tell() - len(line))
                break
            last = json.loads(line)
        if last is None or last.get("event_id") != event["event_id"]:
            stream.write((json.dumps(event, ensure_ascii=False) + "\n").encode())
            stream.flush()
            os.fsync(stream.fileno())
    save_json(root / "state/pipeline.json", tx["state"])
    atomic(root / "TASKS.md", board(tx["state"]))
    pending.unlink()


def head_commit(root):
    proc = subprocess.run(["git", "-C", str(root), "rev-parse", "HEAD"], capture_output=True, text=True)
    return proc.stdout.strip() if proc.returncode == 0 else "uncommitted"


def make_event(task, model, decision, inputs, outputs):
    return dict(event_id=uuid.uuid4().hex, timestamp=utc(), task_id=task, model=model,
                decision=decision, input_hashes=inputs, output_hashes=outputs)


def hashes(root, names):
    return {str((root / n).resolve().relative_to(root)): sha(root / n) for n in names}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--study", required=True, type=Path, help="Study directory")
    parser.add_argument("--stage", required=True, help="Stage ID on this study's board (S1-S7 for version 1.0)")
    parser.add_argument("--status", choices=STATUSES, required=True)
    parser.add_argument("--attempt", action="store_true", help="Count a new attempt (automatic on entering in_progress)")
    parser.add_argument("--receipt", action="append", default=[], help="Study-relative receipt file (repeatable)")
    parser.add_argument("--input", action="append", default=[], help="Hash an input file (repeatable)")
    parser.add_argument("--output", action="append", default=[], help="Hash an output file (repeatable)")
    parser.add_argument("--model", default="coordinator")
    parser.add_argument("--task-id", help="Provenance task identifier (defaults to stage)")
    parser.add_argument("--decision", help="Decision or gate rationale (defaults to status)")
    args = parser.parse_args()
    root = args.study.resolve()
    try:
        with study_lock(root):
            recover(root)
            state = read_json(root / "state/pipeline.json")
            if args.stage not in state["stages"]:
                raise ValueError(f"unknown stage {args.stage}; this board has {', '.join(state['stages'])}")
            row = state["stages"][args.stage]
            if state.get("pipeline") == "1.0" and args.status == "completed":
                earlier = list(state["stages"])[:list(state["stages"]).index(args.stage)]
                unfinished = [s for s in earlier if state["stages"][s]["status"] != "completed"]
                if unfinished:
                    raise ValueError(f"{args.stage} cannot complete before {', '.join(unfinished)}")
                if not (args.receipt or row["receipts"]):
                    raise ValueError("a completed stage needs at least one --receipt")
                if (root / "review/BLOCKER.md").exists():
                    raise ValueError("review/BLOCKER.md is present; resolve it or record the stage as blocked")
            inputs = hashes(root, args.input)
            outputs = hashes(root, args.output + args.receipt)
            if args.attempt or (args.status == "in_progress" and row["status"] != args.status):
                row["attempts"] += 1
            row["status"] = args.status
            row["receipts"].update(hashes(root, args.receipt))
            event = make_event(args.task_id or args.stage, args.model, args.decision or args.status, inputs, outputs)
            event.update(commit=head_commit(root), stage=args.stage, status=args.status, attempt=row["attempts"])
            record(root, state, event)
    except (OSError, KeyError, ValueError) as exc:
        parser.exit(1, f"State update failed: {exc}\n")


if __name__ == "__main__":
    main()
