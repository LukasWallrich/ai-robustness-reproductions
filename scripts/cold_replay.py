#!/usr/bin/env python3
"""Manifest, snapshot and role-based comparison for the Step 7 cold replay.

replay.json at the study root declares:
  generated  globs of outputs the documented commands regenerate
  retained   globs of inputs kept during replay (locked plan, judgements, adjudications)
  roles      first-match rules for JSON leaves and renders that are not exact:
             {"path": glob, "leaf": glob of /-joined keys, "role": ..., "reason": ...}
Roles: closed_form (default for numbers), iterative (relative 1e-3 or absolute "tol"),
tolerance (absolute "tol", justified by MCSE or replicate spread), ignore (timings, paths,
build information only). Strings, booleans, nulls, key sets and list lengths match exactly.

manifest   write results/MANIFEST.sha256 over the study's tracked files (refuses tracked raw inputs)
verify     check the manifest, coverage, JSON precision, codecheck.yml and README versions
snapshot   copy generated outputs to a read-only reference directory and delete them
compare    compare regenerated outputs with the reference, optionally saving them outside the repo
recompare  compare deposited outputs with saved regenerated outputs when only packaging/roles changed
"""
import argparse
from fnmatch import fnmatch
import json
import math
import os
from pathlib import Path
import re
import shutil
import struct
import subprocess
import zlib

import yaml

from update_tasks import atomic, read_json, save_json, sha, utc
from verify_render import extract, tokens

REPO = Path(__file__).resolve().parents[1]
MANIFEST = "results/MANIFEST.sha256"
# The manifest cannot list itself, files written after the audit, or the live board.
UNLISTED = (MANIFEST, "SIGNOFF.md", "review/final_audit*.md", "TASKS.md", "state/*", "provenance/*")
OUTPUT_AREAS = ("results/*", "manuscript/rendered/*", "manuscript/figures/*")
RAW_INPUTS = ("data/raw/*", "original/*")
RECOMPARE_META = "REGENERATED.json"
RECOMPARE_ALLOWED = (*UNLISTED, "replay.json", "codecheck.yml", "submission/*", "README.md")
PIPELINE_INFRA = ("scripts/*", "rubrics/*", "templates/*", "pyproject.toml", "uv.lock", ".python-version")

ISO_TIMESTAMP = re.compile(r"\b\d{4}-\d{2}-\d{2}[T ]\d{2}:\d{2}:\d{2}\.\d+(?:Z|[+-]\d{2}:\d{2})?\b")
DOI_TOKEN = re.compile(r"\b10\.\d{4,9}/[^\s\"'<>]+")
FLOAT_TOKEN = re.compile(r"(?<![A-Za-z0-9_.])[+-]?(?:(?:\d+\.\d+|\.\d+)(?:[eE][+-]?\d+)?|\d+[eE][+-]?\d+)(?![A-Za-z0-9_]|\.\d)")


def git_run(root, *args, check=True):
    proc = subprocess.run(["git", "-C", str(root), *args], capture_output=True, text=True)
    if check and proc.returncode:
        raise ValueError(proc.stderr.strip() or f"git {args[0]} failed")
    return proc.stdout if check else proc


def repo_top(root):
    return Path(git_run(root, "rev-parse", "--show-toplevel").strip()).resolve()


def study_prefix(root):
    return git_run(root, "rev-parse", "--show-prefix").strip()


def tracked(root):
    out = git_run(root, "ls-files", "-z")
    return sorted(n for n in out.split("\0") if n)


def matches(name, patterns):
    return any(fnmatch(name, p) for p in patterns)


def listed(root):
    return [n for n in tracked(root) if not matches(n, UNLISTED)]


def spec_of(root):
    spec = read_json(root / "replay.json")
    for role in spec["roles"]:
        if role["role"] not in ("iterative", "tolerance", "ignore") or not str(role.get("reason", "")).strip():
            raise ValueError("each role needs iterative, tolerance or ignore, and a reason")
        if role["role"] == "tolerance" and not float(role["tol"]) > 0:
            raise ValueError("tolerance roles need a positive tol")
    return spec


def significant_digits(token):
    mantissa = re.split(r"[eE]", token, maxsplit=1)[0].lstrip("+-")
    return len(mantissa.replace(".", "").lstrip("0"))


def _is_version_metadata(leaf):
    """Calendar-style package versions (e.g. CRAN timeDate 4052.112) live under environment/packages or version keys."""
    return (fnmatch(leaf, "*/environment/*") or fnmatch(leaf, "*/packages/*")
            or bool(re.search(r"(^|[_\-])version\b", leaf.rsplit("/", 1)[-1], re.I)))


def precision_problems(root, spec, names):
    """Fast heuristic guard for the result-contract rule that computed numbers never appear in strings.

    Flags any non-ignored generated JSON string leaf embedding a decimal or exponent number token with
    7 or more significant digits (outside retained original transcriptions and package/environment metadata).
    """
    problems = []

    def scan(name, node, leaf=""):
        if role_for(spec, name, leaf or "/")["role"] == "ignore":
            return
        if name == "results/concordance.json" and fnmatch(leaf, "/values/*/original/*"):
            return
        if isinstance(node, dict):
            for key in sorted(node):
                scan(name, node[key], f"{leaf}/{key}")
        elif isinstance(node, list):
            for i, item in enumerate(node):
                scan(name, item, f"{leaf}/{i}")
        elif isinstance(node, str):
            if _is_version_metadata(leaf):
                return
            cleaned = DOI_TOKEN.sub("", ISO_TIMESTAMP.sub("", node))
            for match in FLOAT_TOKEN.finditer(cleaned):
                sig = significant_digits(match.group(0))
                if sig >= 7:
                    problems.append(
                        f"{name}:{leaf} string contains high-precision numeric token {match.group(0)!r} "
                        f"({sig} significant digits); store computed numbers as JSON numbers or declare an ignore role"
                    )
                    break

    for name in names:
        if matches(name, spec["generated"]) and name.endswith(".json") and (root / name).is_file():
            scan(name, read_json(root / name))
    return problems


def codecheck_problems(root):
    """Check that codecheck.yml parses and every manifest path exists within the study."""
    path = root / "codecheck.yml"
    if path.is_symlink() or not path.is_file():
        return ["codecheck.yml is missing or a symlink"]
    try:
        data = yaml.safe_load(path.read_text())
    except yaml.YAMLError as exc:
        return [f"codecheck.yml failed to parse: {exc}"]
    if not isinstance(data, dict) or not isinstance(data.get("manifest"), list) or not data["manifest"]:
        return ["codecheck.yml needs a non-empty manifest list"]
    problems = []
    for i, entry in enumerate(data["manifest"]):
        rel = entry.get("file") if isinstance(entry, dict) else None
        if not isinstance(rel, str) or not rel.strip():
            problems.append(f"codecheck.yml manifest[{i}] needs a file path")
            continue
        target = root / rel.strip()
        if target.is_symlink() or not target.resolve().is_relative_to(root):
            problems.append(f"codecheck.yml manifest[{i}] path {rel!r} is a symlink or escapes the study")
        elif not target.is_file():
            problems.append(f"codecheck.yml manifest[{i}] path {rel!r} does not exist")
    return problems


def _read_python_version(path):
    for line in path.read_text().splitlines():
        line = line.split("#", 1)[0].strip()
        if line:
            ver = re.sub(r"^(?:c?python[-@\s]?)", "", line, flags=re.I)
            match = re.match(r"(\d+\.\d+(?:\.\d+)?)", ver)
            return match.group(1) if match else None
    return None


def pinned_runtimes(root, names):
    """Return ([(source, version)], parse_problems) for runtime versions pinned in lockfiles."""
    pins, problems = [], []
    for name in names:
        if not name.startswith("env/"):
            continue
        path = root / name
        if not path.is_file():
            continue
        base = path.name
        if base.startswith("renv") and base.endswith(".lock"):
            try:
                data = read_json(path)
            except (OSError, ValueError) as exc:
                problems.append(f"{name} could not be parsed for R version: {exc}")
                continue
            if not isinstance(data, dict):
                problems.append(f"{name} could not be parsed for R version: expected a JSON object")
                continue
            r_block = data.get("R")
            version = str(r_block.get("Version", "")).strip() if isinstance(r_block, dict) else ""
            if version:
                pins.append((name, version))
        elif base == ".python-version":
            ver = _read_python_version(path)
            if ver:
                pins.append((name, ver))
        elif base.startswith("uv") and base.endswith(".lock"):
            match = re.search(r'^requires-python\s*=\s*"==\s*(\d+\.\d+(?:\.\d+)?)(?:\.\*)?"', path.read_text(), re.M)
            if match:
                pins.append((name, match.group(1)))
    top_py = repo_top(root) / ".python-version"
    repo_py = top_py if top_py.is_file() else REPO / ".python-version"
    if repo_py.is_file():
        ver = _read_python_version(repo_py)
        if ver:
            pins.append((".python-version (pipeline)", ver))
    return pins, problems


def readme_runtime_problems(root, names):
    """Confirm each runtime version pinned in the lockfiles appears verbatim in README.md."""
    readme_path = root / "README.md"
    if readme_path.is_symlink() or not readme_path.is_file():
        return ["README.md is missing or a symlink"]
    readme = readme_path.read_text()
    pins, problems = pinned_runtimes(root, names)
    for source, version in pins:
        pattern = (rf"(?<![\d.]){re.escape(version)}(?:\.\d+)?(?!\d|\.\d)" if version.count(".") == 1
                   else rf"(?<![\d.]){re.escape(version)}(?!\d|\.\d)")
        if not re.search(pattern, readme):
            problems.append(f"README.md does not record runtime version {version} pinned in {source}")
    return problems


def raw_input_problems(root):
    """Refuse tracked files under data/raw/ or original/; inputs stay gitignored."""
    return [f"{n} is a raw input and must stay untracked (git rm --cached); README.md documents retrieval"
            for n in tracked(root) if matches(n, RAW_INPUTS)]


def coverage(root, spec):
    names = tracked(root)
    problems = [f"no tracked file matches generated pattern {p}" for p in spec["generated"] if not any(fnmatch(n, p) for n in names)]
    problems += [f"{n} is in an output area but neither generated nor retained" for n in names
                 if matches(n, OUTPUT_AREAS) and n != MANIFEST and not matches(n, spec["generated"] + spec["retained"])]
    problems += [f"{n} is both generated and retained" for n in names if matches(n, spec["generated"]) and matches(n, spec["retained"])]
    problems += [f"{n} lies inside a checkpoints/ directory; checkpoints must remain untracked"
                 for n in names if "checkpoints" in Path(n).parts[:-1]]
    problems += precision_problems(root, spec, names)
    problems += codecheck_problems(root)
    problems += readme_runtime_problems(root, names)
    return problems


def verify(root):
    recorded = dict(reversed(line.split("  ", 1)) for line in (root / MANIFEST).read_text().splitlines())
    problems = coverage(root, spec_of(root))
    names = listed(root)
    problems += [f"{n} is tracked but not in the manifest" for n in sorted(set(names) - set(recorded))]
    problems += [f"{n} is in the manifest but not tracked" for n in sorted(set(recorded) - set(names))]
    for name, digest in recorded.items():
        path = root / name
        if path.is_symlink() or not path.resolve().is_relative_to(root):
            problems.append(f"{name} is a symlink or escapes the study")
        elif not path.is_file() or sha(path) != digest:
            problems.append(f"{name} digest mismatch")
    return problems


def png_pixels(path):
    """Header and decompressed scanlines: equal when the pinned graphics stack drew the same raster."""
    data = path.read_bytes()
    if data[:8] != b"\x89PNG\r\n\x1a\n":
        raise ValueError(f"{path.name} is not a PNG")
    pos, header, body = 8, b"", []
    while pos < len(data):
        size = struct.unpack(">I", data[pos:pos + 4])[0]
        kind, chunk = data[pos + 4:pos + 8], data[pos + 8:pos + 8 + size]
        if kind in (b"IHDR", b"PLTE", b"tRNS"):
            header += chunk
        elif kind == b"IDAT":
            body.append(chunk)
        pos += 12 + size
    return header, zlib.decompress(b"".join(body))


def role_for(spec, name, leaf):
    for role in spec["roles"]:
        if fnmatch(name, role["path"]) and fnmatch(leaf, role.get("leaf", "*")):
            return role
    return {"role": "closed_form"}


def walk(spec, name, ref, new, leaf, out):
    role = role_for(spec, name, leaf or "/")
    if role["role"] == "ignore":
        out["ignored"].append(f"{name}:{leaf}")
        return
    if isinstance(ref, dict) and isinstance(new, dict):
        if ref.keys() != new.keys():
            out["failures"].append(f"{name}:{leaf} keys differ: {sorted(ref.keys() ^ new.keys())}")
        for key in ref.keys() & new.keys():
            walk(spec, name, ref[key], new[key], f"{leaf}/{key}", out)
    elif isinstance(ref, list) and isinstance(new, list):
        if len(ref) != len(new):
            out["failures"].append(f"{name}:{leaf} length {len(ref)} became {len(new)}")
        for i, (a, b) in enumerate(zip(ref, new)):
            walk(spec, name, a, b, f"{leaf}/{i}", out)
    elif type(ref) in (int, float) and type(new) in (int, float):
        out["numbers"] += 1
        if isinstance(ref, int) and isinstance(new, int) and role["role"] == "closed_form":
            ok = ref == new
        elif not (math.isfinite(ref) and math.isfinite(new)):
            ok = ref == new
        else:
            tol = {"closed_form": max(1e-10, 1e-8 * max(abs(ref), abs(new))),
                   "iterative": float(role.get("tol", max(1e-3 * abs(ref), 1e-8))),
                   "tolerance": float(role.get("tol", 0))}[role["role"]]
            ok = abs(ref - new) <= tol
        if not ok:
            out["failures"].append(f"{name}:{leaf} {ref!r} became {new!r} ({role['role']})")
    elif ref != new or type(ref) is not type(new):
        out["failures"].append(f"{name}:{leaf} {ref!r} became {new!r}")


def _compare_trees(spec, names, ref_dir, cand_dir, skip_extra=()):
    out = {"timestamp": utc(), "failures": [], "ignored": [], "numbers": 0, "files": 0}
    if not names:
        raise ValueError("the reference directory is empty")
    for name in names:
        ref, new = ref_dir / name, cand_dir / name
        out["files"] += 1
        if not new.is_file():
            out["failures"].append(f"{name} was not regenerated")
        elif ref.suffix == ".json":
            walk(spec, name, read_json(ref), read_json(new), "", out)
        elif ref.suffix == ".png":
            if png_pixels(ref) != png_pixels(new):
                role = role_for(spec, name, "/")
                (out["ignored"] if role["role"] == "ignore" else out["failures"]).append(f"{name} pixels differ")
        elif ref.suffix in (".html", ".docx", ".pdf"):
            # Formats embed build metadata; compare what a reader sees.
            if extract(ref).split() != extract(new).split():
                role = role_for(spec, name, "/")
                same_count = len(tokens(extract(ref))) == len(tokens(extract(new)))
                ok = role["role"] == "ignore" and same_count
                (out["ignored"] if ok else out["failures"]).append(f"{name} text differs")
        elif sha(ref) != sha(new):
            out["failures"].append(f"{name} bytes differ")
    extra = [n for n in (p.relative_to(cand_dir).as_posix() for p in cand_dir.rglob("*") if p.is_file())
             if n not in skip_extra and matches(n, spec["generated"]) and n not in names]
    out["failures"] += [f"{n} is a new generated output" for n in extra]
    out["failures"] += _check_gates_and_labels(ref_dir, cand_dir)
    out["pass"] = not out["failures"]
    return out


def compare(root, reference):
    spec = spec_of(root)
    names = sorted(p.relative_to(reference).as_posix() for p in reference.rglob("*") if p.is_file())
    return _compare_trees(spec, names, reference, root)


def _validate_save_dest(root, dest):
    top = repo_top(root)
    resolved = dest.resolve()
    if resolved.is_relative_to(top) or resolved.is_relative_to(root) or resolved.exists():
        raise ValueError("the --save directory must be a new directory outside the repository")
    return resolved


def save_regenerated(root, dest):
    """Archive regenerated outputs and their SHA-256 digests outside the repository."""
    spec = spec_of(root)
    dest = _validate_save_dest(root, dest)
    found = sorted(p.relative_to(root).as_posix() for p in root.rglob("*")
                   if (p.is_file() or p.is_symlink()) and matches(p.relative_to(root).as_posix(), spec["generated"]))
    if not found:
        raise ValueError("no generated outputs found to save")
    for name in found:
        if (root / name).is_symlink() or not (root / name).resolve().is_relative_to(root):
            raise ValueError(f"{name} is a symlink or escapes the study")
    dest.mkdir(parents=True, exist_ok=True)
    digests = {}
    for name in found:
        out_path = dest / name
        out_path.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(root / name, out_path)
        os.chmod(out_path, 0o444)
        digests[name] = sha(out_path)
    meta = {"study": root.name, "commit": git_run(root, "rev-parse", "HEAD").strip(),
            "timestamp": utc(), "files": digests}
    meta_path = dest / RECOMPARE_META
    save_json(meta_path, meta)
    os.chmod(meta_path, 0o444)
    return meta, sha(meta_path)


def _command_blocks(text):
    """Extract all CommonMark fenced code blocks and indented code lines from Markdown."""
    blocks, fence, buf = [], None, []
    for line in text.splitlines():
        if fence is None:
            match = re.match(r"^ {0,3}(`{3,}|~{3,})", line)
            if match:
                fence = (match.group(1)[0], len(match.group(1)))
                buf = [line]
            elif line.startswith(("    ", "\t")) and line.strip():
                blocks.append(("indented", line))
        else:
            buf.append(line)
            ch, length = fence
            if re.match(rf"^ {{0,3}}{re.escape(ch)}{{{length},}}[ \t]*$", line):
                blocks.append(("fenced", "\n".join(buf)))
                fence, buf = None, []
    if fence is not None:
        blocks.append(("fenced", "\n".join(buf)))
    return blocks


def _git_dirty_paths(root):
    raw = git_run(root, "status", "--porcelain", "-z", "--untracked-files=all")
    paths, items, i = [], raw.split("\0"), 0
    while i < len(items):
        entry = items[i]
        if not entry:
            i += 1
            continue
        code, path = entry[:2], entry[3:]
        paths.append(path)
        if code[0] in ("R", "C") or code[1] in ("R", "C"):
            i += 1
            if i < len(items) and items[i]:
                paths.append(items[i])
        i += 1
    return paths


def _check_gates_and_labels(dep_dir, cand_dir):
    """Confirm verdicts labels match and regenerated Tier 1 gates passed, regardless of replay.json roles."""
    failures = []
    dep_v, cand_v = dep_dir / "results/verdicts.json", cand_dir / "results/verdicts.json"
    if dep_v.is_file() and cand_v.is_file():
        dep, cand = read_json(dep_v), read_json(cand_v)
        if not isinstance(dep, dict) or not isinstance(cand, dict):
            failures.append("results/verdicts.json must be a JSON object")
        else:
            for group in ("claims", "checks"):
                dg, cg = dep.get(group) or {}, cand.get(group) or {}
                if not isinstance(dg, dict) or not isinstance(cg, dict):
                    failures.append(f"results/verdicts.json {group} must be an object")
                    continue
                dep_labels = {k: v.get("label") if isinstance(v, dict) else v for k, v in dg.items()}
                cand_labels = {k: v.get("label") if isinstance(v, dict) else v for k, v in cg.items()}
                if dep_labels != cand_labels:
                    failures.append(f"results/verdicts.json {group} labels differ between deposited and regenerated outputs")
    tier1_dir = cand_dir / "results/tier1"
    if tier1_dir.is_dir():
        for path in sorted(tier1_dir.glob("*.json")):
            run = read_json(path)
            if not isinstance(run, dict):
                failures.append(f"regenerated {path.name} is not a JSON object")
                continue
            if run.get("execution_status") != "complete":
                failures.append(f"regenerated {path.name} execution_status is {run.get('execution_status')!r}")
            cells = run.get("cells")
            if not isinstance(cells, dict):
                failures.append(f"regenerated {path.name} cells is not an object")
                continue
            for cell_name, cell in cells.items():
                if not isinstance(cell, dict):
                    failures.append(f"regenerated {path.name}:{cell_name} is not an object")
                    continue
                gate = cell.get("gate")
                if cell.get("evidence_status") == "eligible" and (not isinstance(gate, dict) or gate.get("pass") is not True):
                    failures.append(f"regenerated {path.name}:{cell_name} gate did not pass")
    return failures


def recompare(root, saved):
    """Mechanically verify compare-only eligibility and compare deposited outputs against saved ones."""
    top = repo_top(root)
    saved = saved.resolve()
    if saved.is_relative_to(top) or saved.is_relative_to(root):
        raise ValueError("the --saved directory must lie outside the repository")
    meta_path = saved / RECOMPARE_META
    if not saved.is_dir() or meta_path.is_symlink() or not meta_path.is_file():
        raise ValueError(f"{saved} is missing {RECOMPARE_META}")
    meta_sha = sha(meta_path)
    meta = read_json(meta_path)
    if meta.get("study") != root.name or not meta.get("commit") or not isinstance(meta.get("files"), dict):
        raise ValueError(f"{meta_path} does not match study {root.name}")
    problems = verify(root)
    if problems:
        raise ValueError("; ".join(problems[:20]))
    recorded = meta["files"]
    on_disk = []
    for p in sorted(saved.rglob("*")):
        if p.is_symlink():
            raise ValueError(f"saved output {p.relative_to(saved).as_posix()} is a symlink")
        if p.is_file():
            rel = p.relative_to(saved).as_posix()
            if rel != RECOMPARE_META:
                on_disk.append(rel)
    if set(on_disk) != set(recorded):
        raise ValueError("saved outputs differ from REGENERATED.json file list")
    for name, digest in recorded.items():
        path = saved / name
        if not path.resolve().is_relative_to(saved) or sha(path) != digest:
            raise ValueError(f"saved output {name} failed digest check")

    prior = meta["commit"]
    head = git_run(root, "rev-parse", "HEAD").strip()
    if git_run(root, "merge-base", "--is-ancestor", prior, head, check=False).returncode != 0:
        raise ValueError(f"saved commit {prior} is not an ancestor of HEAD {head}")
    prefix = study_prefix(root)
    dirty = _git_dirty_paths(root)
    bad_dirty = [p for p in dirty if not (p.startswith(prefix) and fnmatch(p[len(prefix):], "review/final_audit*.md"))]
    if bad_dirty:
        raise ValueError(f"worktree has uncommitted changes outside review/final_audit*.md: {', '.join(bad_dirty[:10])}")

    # Saved metadata cannot self-certify: its digest must be recorded in a committed prior-attempt audit file at HEAD.
    review_tree = git_run(top, "ls-tree", "-r", "--name-only", "-z", head, "--", f"{prefix}review", check=False)
    audit_paths = ([p for p in review_tree.stdout.split("\0")
                    if p and p.startswith(prefix) and fnmatch(p[len(prefix):], "review/final_audit_attempt*.md")]
                   if review_tree.returncode == 0 else [])
    certified_by = [p[len(prefix):] for p in audit_paths if meta_sha in git_run(top, "show", f"{head}:{p}")]
    if not certified_by:
        raise ValueError(f"REGENERATED.json digest {meta_sha} is not recorded in any committed review/final_audit_attempt*.md at HEAD")

    spec = spec_of(root)
    old_spec = spec
    ineligible = []
    changed = [p for p in git_run(root, "diff", "--name-only", "-z", prior, head).split("\0") if p]
    for path in changed:
        if not path.startswith(prefix):
            if matches(path, PIPELINE_INFRA):
                ineligible.append(f"pipeline source {path} changed since {prior[:12]}")
            continue
        rel = path[len(prefix):]
        if not matches(rel, RECOMPARE_ALLOWED):
            ineligible.append(f"{rel} changed since {prior[:12]}")
            continue
        if rel == "README.md":
            old_p = git_run(root, "show", f"{prior}:{path}", check=False)
            new_p = git_run(root, "show", f"{head}:{path}", check=False)
            if old_p.returncode != 0 or new_p.returncode != 0 or _command_blocks(old_p.stdout) != _command_blocks(new_p.stdout):
                ineligible.append("README.md command blocks changed")
        elif rel == "replay.json":
            old_p = git_run(root, "show", f"{prior}:{path}", check=False)
            if old_p.returncode != 0:
                ineligible.append("prior commit lacks replay.json")
                continue
            old_spec = json.loads(old_p.stdout)
            if {k: v for k, v in old_spec.items() if k != "roles"} != {k: v for k, v in spec.items() if k != "roles"}:
                ineligible.append("replay.json changed outside roles")
    if ineligible:
        raise ValueError("compare-only re-audit ineligible; full recomputation required: " + "; ".join(ineligible[:20]))

    names = [n for n in tracked(root) if matches(n, spec["generated"])]
    report = _compare_trees(spec, names, root, saved, skip_extra=(RECOMPARE_META,))
    report.update(
        mode="recompare",
        reused_commit=prior,
        current_commit=head,
        saved=str(saved),
        saved_meta_sha256=meta_sha,
        certified_by=certified_by,
        saved_digests=recorded,
        added_roles=[r for r in spec["roles"] if r not in old_spec["roles"]],
        removed_roles=[r for r in old_spec["roles"] if r not in spec["roles"]],
    )
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("action", choices=("manifest", "verify", "snapshot", "compare", "recompare"))
    parser.add_argument("--study", required=True, type=Path)
    parser.add_argument("--reference", type=Path, help="snapshot/compare: directory outside the repository")
    parser.add_argument("--save", type=Path, help="compare: archive regenerated outputs and digests outside the repository")
    parser.add_argument("--saved", type=Path, help="recompare: saved regenerated outputs directory from an earlier attempt")
    parser.add_argument("--out", type=Path, help="compare/recompare: report path")
    args = parser.parse_args()
    root = args.study.resolve()
    try:
        if args.action == "manifest":
            problems = coverage(root, spec_of(root)) + raw_input_problems(root)
            if problems:
                raise ValueError("; ".join(problems))
            names = listed(root)
            atomic(root / MANIFEST, "".join(f"{sha(root / n)}  {n}\n" for n in names))
            print(f"Manifest lists {len(names)} files")
        elif args.action == "verify":
            problems = verify(root)
            if problems:
                raise ValueError("; ".join(problems[:20]))
            print("Manifest and replay coverage verified")
        elif args.action == "recompare":
            if args.saved is None:
                parser.error("--saved is required")
            saved = args.saved.resolve()
            report = recompare(root, saved)
            save_json(args.out or saved.with_suffix(".recompare.json"), report)
            for role in report["added_roles"]:
                print(f"ADDED ROLE {role['path']}:{role.get('leaf', '*')} ({role['role']}): {role['reason']}")
            for line in report["failures"][:40]:
                print("FAIL", line)
            print(f"{report['files']} files, {report['numbers']} numbers, {len(report['failures'])} failures, "
                  f"{len(report['ignored'])} ignored (reused {report['reused_commit'][:12]})")
            return int(not report["pass"])
        else:
            if args.reference is None:
                parser.error("--reference is required")
            ref = args.reference.resolve()
            if args.action == "snapshot":
                if ref.is_relative_to(root) or ref.exists():
                    raise ValueError("the reference must be a new directory outside the study")
                problems = verify(root)
                if problems:
                    raise ValueError("; ".join(problems[:20]))
                names = [n for n in tracked(root) if matches(n, spec_of(root)["generated"])]
                for name in names:
                    (ref / name).parent.mkdir(parents=True, exist_ok=True)
                    shutil.copyfile(root / name, ref / name)
                    os.chmod(ref / name, 0o444)
                for name in names:
                    (root / name).unlink()
                print(f"Moved {len(names)} generated outputs to {ref}")
            else:
                if args.save is not None:
                    _validate_save_dest(root, args.save)
                report = compare(root, ref)
                if args.save is not None:
                    meta, meta_sha = save_regenerated(root, args.save)
                    report["saved"] = str(args.save.resolve())
                    report["saved_meta_sha256"] = meta_sha
                    report["saved_digests"] = meta["files"]
                    print(f"Saved regenerated outputs to {args.save.resolve()} (REGENERATED.json sha256: {meta_sha})")
                save_json(args.out or ref.with_suffix(".compare.json"), report)
                for line in report["failures"][:40]:
                    print("FAIL", line)
                print(f"{report['files']} files, {report['numbers']} numbers, {len(report['failures'])} failures, {len(report['ignored'])} ignored")
                return int(not report["pass"])
    except (OSError, KeyError, ValueError, subprocess.SubprocessError, zlib.error) as exc:
        parser.exit(1, f"Cold replay {args.action} failed: {exc}\n")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
