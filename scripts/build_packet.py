#!/usr/bin/env python3
"""Build, check and collect the allowlisted input packet for one dispatch.

build    Packet roles: copy exactly the allowlisted files into
         <packet root>/<study>/<role>/, laid out like the study directory.
check    Checkout roles: confirm every required input exists.
collect  Verify the packet inputs are unchanged, then copy back only the declared outputs.

All three write provenance/packets/<role>.json with SHA-256 digests. The packet root is
R2_PACKET_ROOT or ~/.cache/ai-repro-packets, outside the repository. On a shared host this
fixes what a delegate is given and what comes back. It is a scoped read contract, not a
security boundary: the delegate's account could still open other paths.
"""
import argparse
import hashlib
import os
from pathlib import Path
import shutil

from update_tasks import head_commit, read_json, save_json, sha, utc

REPO = Path(__file__).resolve().parents[1]
ROLES = {k: v for k, v in read_json(Path(__file__).with_name("packets.json")).items() if not k.startswith("_")}
# Never copied into a packet, whatever the allowlist says.
FORBIDDEN = ("original/", "data/raw/upstream/", "protocol/proposals/raw_", "reviscope.json", ".key", "memo_map",
             "postlock_external_candidates.md", "blinding_audit")


# Restored environments are rebuilt from lockfiles and never travel.
RESTORED = ("env/render/library/", "env/render/.venv/", "env/renv/library/", "env/.venv/")


def packet_root():
    return Path(os.environ.get("R2_PACKET_ROOT", "~/.cache/ai-repro-packets")).expanduser()


def expand(root, entries):
    """Return (files, missing required entries)."""
    files, missing = set(), []
    excluded = [*RESTORED, *(e[1:] for e in entries if e.startswith("!"))]
    for entry in entries:
        if entry.startswith("!"):
            continue
        optional = entry.startswith("?")
        name = entry.lstrip("?")
        path = root / name
        found = [p for p in sorted(path.rglob("*")) if p.is_file()] if name.endswith("/") and path.is_dir() else (
            [path] if path.is_file() else [])
        names = {p.relative_to(root).as_posix() for p in found}
        names = {n for n in names if not any(n == e or n.startswith(e) for e in excluded)}
        if not names and not optional:
            missing.append(name)
        files |= names
    return sorted(files), missing


def receipt_path(root, role, label):
    return root / "provenance/packets" / f"{label or role}.json"


def build(root, role, label):
    spec = ROLES[role]
    if spec["mode"] != "packet":
        raise ValueError(f"{role} works in the study checkout; use check")
    files, missing = expand(root, spec["read"])
    state_path = root / "state/pipeline.json"
    if role in ("2A", "2B", "2C") and state_path.is_file() and read_json(state_path).get("blind_to_prior"):
        files = [n for n in files if n != "intake/prior_knowledge.md"]
    if role == "2B" and ("protocol/external_candidates.md" in files) != ("protocol/shortlist.md" in files):
        raise ValueError("2B first fixes protocol/shortlist.md from the memos; then reviscope_track.py collect writes "
                         "protocol/external_candidates.md for the plan")
    if missing:
        raise ValueError(f"{role} packet lacks {', '.join(missing)}")
    for name in files:
        if any(token in name for token in FORBIDDEN):
            raise ValueError(f"{name} may not enter a packet")
        if (root / name).is_symlink():
            raise ValueError(f"{name} is a symlink")
    dest = packet_root() / root.name / (label or role)
    if dest.exists():
        raise ValueError(f"{dest} exists; collect or remove that packet first, or use --label for a new dispatch")
    if dest.resolve().is_relative_to(REPO) or dest.resolve().is_relative_to(root):
        raise ValueError("the packet root must lie outside the repository")
    inputs = {}
    for base, names in ((root, files), (REPO, spec["repo"])):
        for name in names:
            out = dest / name
            out.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(base / name, out)
            inputs[name] = sha(out)
    record = {"study": root.name, "role": role, "label": label or role, "built": utc(), "commit": head_commit(root),
              "packet": str(dest), "boundary": "scoped read contract on a shared host", "inputs": inputs, "write": spec["write"]}
    save_json(dest / "PACKET.json", record)
    save_json_parent(receipt_path(root, role, label), record)
    return dest


def save_json_parent(path, obj):
    path.parent.mkdir(parents=True, exist_ok=True)
    save_json(path, obj)


def check(root, role, label):
    files, missing = expand(root, ROLES[role]["read"])
    missing += [n for n in ROLES[role]["repo"] if not (REPO / n).is_file()]
    if missing:
        raise ValueError(f"{role} lacks {', '.join(missing)}")
    # A digest of the sorted listing keeps large raw-data receipts short but verifiable.
    inputs = {n: sha(root / n) for n in files}
    save_json_parent(receipt_path(root, role, label), {
        "study": root.name, "role": role, "label": label or role, "checked": utc(), "commit": head_commit(root),
        "boundary": "study checkout; scoped read contract", "inputs": inputs,
        "listing_sha256": hashlib.sha256("\n".join(f"{v}  {k}" for k, v in inputs.items()).encode()).hexdigest(),
        "repo": {n: sha(REPO / n) for n in ROLES[role]["repo"]}, "write": ROLES[role]["write"]})


def collect(root, role, label, only, replace):
    dest = packet_root() / root.name / (label or role)
    record = read_json(dest / "PACKET.json")
    changed = [n for n, digest in record["inputs"].items()
               if n not in record["write"] and not any(w.endswith("/") and n.startswith(w) for w in record["write"])
               and (not (dest / n).is_file() or sha(dest / n) != digest)]
    if changed:
        raise ValueError(f"packet inputs changed: {', '.join(changed)}")
    outputs, missing = expand(dest, record["write"])
    stray = [p.relative_to(dest).as_posix() for p in sorted(dest.rglob("*")) if p.is_file()]
    skip = ("__pycache__/", "env/renv/", ".venv/")
    stray = [n for n in stray if n not in record["inputs"] and n not in outputs and n != "PACKET.json"
             and not any(s in n for s in skip)]
    if only:
        unknown = sorted(set(only) - set(outputs))
        if unknown:
            raise ValueError(f"not produced by {role}: {', '.join(unknown)}")
        outputs = only
    for name in outputs:
        if (dest / name).is_symlink():
            raise ValueError(f"{name} is a symlink")
        target = root / name
        if target.exists() and sha(target) != sha(dest / name) and not replace:
            raise ValueError(f"{name} already exists and differs; pass --replace after inspecting both")
    for name in outputs:
        target = root / name
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(dest / name, target)
    done = read_json(receipt_path(root, role, label)) if receipt_path(root, role, label).is_file() else record
    done.setdefault("outputs", {}).update({n: sha(root / n) for n in outputs})
    done.update(collected=utc(), not_produced=missing, undeclared_files=stray)
    save_json_parent(receipt_path(root, role, label), done)
    return outputs, missing, stray


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("action", choices=("build", "check", "collect"))
    parser.add_argument("--study", required=True, type=Path)
    parser.add_argument("--role", required=True, choices=sorted(ROLES))
    parser.add_argument("--label", help="Distinguish repeat dispatches, such as 2A-neon or 2B-revision")
    parser.add_argument("--only", action="append", default=[], help="collect: copy back only this output (repeatable)")
    parser.add_argument("--replace", action="store_true", help="collect: overwrite a differing study file")
    args = parser.parse_args()
    root = args.study.resolve()
    try:
        if args.action == "build":
            print(build(root, args.role, args.label))
        elif args.action == "check":
            check(root, args.role, args.label)
            print(f"{args.role} inputs present")
        else:
            outputs, missing, stray = collect(root, args.role, args.label, args.only, args.replace)
            print(f"Collected {len(outputs)} file(s)")
            if missing and not args.only:
                print("not produced: " + ", ".join(missing))
            if stray:
                print("left in the packet (not declared outputs): " + ", ".join(stray[:20]))
    except (OSError, KeyError, ValueError) as exc:
        parser.exit(1, f"Packet {args.action} failed: {exc}\n")


if __name__ == "__main__":
    main()
