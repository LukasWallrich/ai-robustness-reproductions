#!/usr/bin/env python3
"""Append a structured substep event to <study>/provenance/log.jsonl (coordinator only)."""
import argparse
import json
import os
from pathlib import Path

from update_tasks import head_commit, make_event, recover, study_lock


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--study", required=True, type=Path)
    for name in ("stage", "role", "model", "provider", "decision"):
        parser.add_argument("--" + name, required=True)
    parser.add_argument("--commit", help="Defaults to HEAD")
    parser.add_argument("--task-id", help="Delegate task ID returned by T3")
    parser.add_argument("--host", default=os.uname().nodename)
    args = parser.parse_args()
    study = args.study.resolve()
    log_path = study / "provenance" / "log.jsonl"
    try:
        with study_lock(study):
            recover(study)
            event = make_event(args.task_id or args.stage, args.model, args.decision, {}, {})
            event.update(stage=args.stage, role=args.role, provider=args.provider, host=args.host,
                         commit=args.commit or head_commit(study))
            with log_path.open("a", encoding="utf-8") as fh:
                fh.write(json.dumps(event, ensure_ascii=False) + "\n")
                fh.flush()
                os.fsync(fh.fileno())
    except (OSError, ValueError) as exc:
        parser.exit(1, f"Logging failed: {exc}\n")
    print(f"Logged {args.stage} ({args.model}) to {log_path}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
