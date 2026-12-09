#!/usr/bin/env python3
"""Validate, receipt, tag and verify the Tier 1 lock of a version 1.0 study.

receipt: validate protocol/checks.json, require LOCK: PASS in the audit and a sealed raw
  directory, then write protocol/lock_receipt.json with a digest of every locked input.
tag: require those files committed at HEAD, then create the annotated tag <slug>-tier1-lock.
release: push the verified tag and publish a timestamped GitHub release attaching the
  registered plan files, recording the release URL in protocol/registration_release.json.
verify: tag exists, is an ancestor of HEAD, holds the receipt, and every locked file is
  byte-identical to the tag. blind_seal.py unseal runs this check.
The tag is never moved; publishing a GitHub release gives it an external public timestamp.
"""
import argparse
import hashlib
from pathlib import Path
import re
import shutil
import subprocess

from reconcile_values import index_values, load_yaml
from update_tasks import read_json, save_json, sha, study_lock, utc

LOCKED = ("protocol/tier1_plan.md", "protocol/checks.json", "intake/claims.md", "intake/targets.yaml",
          "intake/original_values.yaml", "dossier/schema_summary.md", "review/step2_audit.md",
          "protocol/shortlist.md", "protocol/external_candidates.md", "env/packages.json", "data/.sealed_manifest.json")
RECEIPT = "protocol/lock_receipt.json"
REPO = Path(__file__).resolve().parents[1]
STANDARDS = ("rubrics/selection_and_standing.md", "rubrics/verdict_calibration.md", "rubrics/result_contract.md",
             "scripts/claim_rules.py", "scripts/verdict_engine.py")


def git(root, *args, check=True, binary=False):
    proc = subprocess.run(["git", "-C", str(root), *args], capture_output=True, text=not binary)
    if check and proc.returncode:
        raise ValueError((proc.stderr if not binary else proc.stderr.decode()).strip() or f"git {args[0]} failed")
    return proc.stdout if check else proc


def prefix(root):
    return git(root, "rev-parse", "--show-prefix").strip()


def tag_name(root):
    return f"{root.name}-tier1-lock"


def locked_files(root):
    optional = [name for name in ("intake/prior_knowledge.md", "protocol/postlock_external_candidates.md") if (root / name).is_file()]
    return [*LOCKED, *optional, *sorted(p.relative_to(root).as_posix() for p in (root / "protocol/proposals").glob("memo_?.md"))]


def receipt(root):
    import claim_rules
    if git(root, "tag", "--list", tag_name(root)).strip():
        raise ValueError("the lock tag already exists")
    if (root / "data/raw").exists():
        raise ValueError("data/raw is present; seal it before locking")
    if read_json(root / "intake/reconcile_report.json").get("pass") is not True:
        raise ValueError("intake/reconcile_report.json does not record a clean reconciliation")
    plan = read_json(root / "protocol/checks.json")
    notes = claim_rules.validate(plan, index_values(load_yaml(root / "intake/targets.yaml")))
    prose = (root / "protocol/tier1_plan.md").read_text()
    candidates = re.findall(r"^## (X-\d{2})\b", (root / "protocol/external_candidates.md").read_text(), re.M)
    wanted = [row["id"] for group in ("claims", "secondary_claims", "checks", "choices") for row in plan.get(group, [])] + candidates
    absent = [key for key in wanted
              if not re.search(r"(?<![\w-])" + re.escape(key) + r"(?![\w])", prose)]
    if absent:
        raise ValueError(f"tier1_plan.md never mentions {', '.join(absent)}")
    if not re.search(r"^LOCK: PASS\s*$", (root / "review/step2_audit.md").read_text(), re.M):
        raise ValueError("review/step2_audit.md has no line reading LOCK: PASS")
    save_json(root / RECEIPT, {"contract": "1.0", "study": root.name, "locked_at": utc(),
                               "audited_plan_sha256": sha(root / "protocol/tier1_plan.md"),
                               "files": {name: sha(root / name) for name in locked_files(root)},
                               "standards": {name: sha(REPO / name) for name in STANDARDS if (REPO / name).is_file()},
                               "notes": notes})


def create_tag(root):
    data = read_json(root / RECEIPT)
    base = prefix(root)
    for name, digest in {**data["files"], RECEIPT: sha(root / RECEIPT)}.items():
        if sha(root / name) != digest:
            raise ValueError(f"{name} changed after the receipt; write a new receipt")
        blob = git(root, "show", f"HEAD:{base}{name}", binary=True)
        if hashlib.sha256(blob).hexdigest() != digest:
            raise ValueError(f"{name} is not committed at HEAD")
    if git(root, "tag", "--list", tag_name(root)).strip():
        raise ValueError("the lock tag already exists and is never moved")
    git(root, "tag", "-a", tag_name(root), "-m", f"Tier 1 plan lock for {root.name}")


def verify(root):
    tag, base = tag_name(root), prefix(root)
    if git(root, "cat-file", "-t", f"refs/tags/{tag}", check=False).returncode:
        raise ValueError(f"git tag {tag} is missing")
    if git(root, "merge-base", "--is-ancestor", tag, "HEAD", check=False).returncode:
        raise ValueError(f"{tag} is not an ancestor of HEAD")
    data = read_json(root / RECEIPT)
    missing = set(LOCKED) - set(data.get("files", {}))
    if missing:
        raise ValueError(f"lock receipt omits {', '.join(sorted(missing))}")
    for name, digest in {**data["files"], RECEIPT: sha(root / RECEIPT)}.items():
        blob = git(root, "show", f"{tag}:{base}{name}", binary=True)
        if hashlib.sha256(blob).hexdigest() != digest or sha(root / name) != digest:
            raise ValueError(f"{name} differs from the locked version")
    return data


def changed_standards(data):
    """Pipeline rules edited since the lock. Report them; they need a dated amendment."""
    return sorted(name for name, digest in data.get("standards", {}).items()
                  if not (REPO / name).is_file() or sha(REPO / name) != digest)


def lock_metadata(root):
    data = verify(root)
    tag = tag_name(root)
    return {"tag": tag, "commit": git(root, "rev-list", "-n", "1", tag).strip(), "locked_at": data["locked_at"],
            "plan_sha256": data["files"]["protocol/tier1_plan.md"], "checks_sha256": data["files"]["protocol/checks.json"],
            "standards_changed_since_lock": changed_standards(data)}


def create_release(root, repo=None, push=True):
    data = verify(root)
    tag = tag_name(root)
    if not shutil.which("gh"):
        raise ValueError("gh CLI is required to publish a GitHub registration release")
    if push:
        git(root, "push", "origin", tag)
    assets = [str(root / p) for p in ("protocol/tier1_plan.md", "protocol/checks.json",
                                      RECEIPT, "intake/claims.md", "intake/targets.yaml") if (root / p).is_file()]
    notes = (f"Registered robustness analysis plan for `{root.name}` (sealed before raw data access).\n\n"
             f"- Tag: `{tag}`\n"
             f"- Plan SHA-256: `{data['files']['protocol/tier1_plan.md']}`\n"
             f"- Checks SHA-256: `{data['files']['protocol/checks.json']}`\n")
    cmd = ["gh", "release", "create", tag, "--title", f"Registered analysis plan: {root.name}", "--notes", notes, *assets]
    if repo:
        cmd[3:3] = ["--repo", repo]
    proc = subprocess.run(cmd, cwd=root, capture_output=True, text=True)
    if proc.returncode:
        raise ValueError(proc.stderr.strip() or "gh release create failed")
    url = next((line.strip() for line in reversed(proc.stdout.splitlines()) if line.strip().startswith("http")), proc.stdout.strip())
    save_json(root / "protocol/registration_release.json",
              {"study": root.name, "tag": tag, "published_at": utc(), "url": url,
               "plan_sha256": data["files"]["protocol/tier1_plan.md"]})
    return data


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("action", choices=("receipt", "tag", "release", "verify"))
    parser.add_argument("--study", required=True, type=Path)
    parser.add_argument("--repo", help="GitHub owner/repo for release (defaults to current remote)")
    parser.add_argument("--no-push", action="store_true", help="release: skip git push origin <tag>")
    args = parser.parse_args()
    root = args.study.resolve()
    try:
        with study_lock(root):
            if args.action == "release":
                data = create_release(root, repo=args.repo, push=not args.no_push)
            else:
                data = {"receipt": receipt, "tag": create_tag, "verify": verify}[args.action](root)
    except (OSError, KeyError, TypeError, ValueError) as exc:
        parser.exit(1, f"Lock {args.action} failed: {exc}\n")
    for name in changed_standards(data or {}):
        print(f"note: {name} changed since the lock; record why in protocol/amendments.md")
    print(f"Lock {args.action} complete for {root.name}")


if __name__ == "__main__":
    main()
