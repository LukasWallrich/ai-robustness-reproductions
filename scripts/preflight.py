#!/usr/bin/env python3
"""Check that this host can run a study before anything is dispatched.

Exercises real imports and child processes rather than looking commands up, then records
the host and tool versions in state/pipeline.json and the full result in
state/preflight.json. Model availability is not checked here: the coordinator compares
state/pipeline.json with T3's orchestrator_capabilities.
"""
import argparse
import os
from pathlib import Path
import platform
import re
import subprocess
import sys
import tempfile

import reviscope_track
from update_tasks import read_json, record, make_event, recover, save_json, sha, study_lock, utc

REPO = Path(__file__).resolve().parents[1]


def run(*cmd, cwd=None):
    try:
        proc = subprocess.run([str(c) for c in cmd], capture_output=True, text=True, cwd=cwd)
    except OSError as exc:
        return False, str(exc)
    return proc.returncode == 0, (proc.stdout + proc.stderr).strip()


def writable(path):
    path = Path(path).expanduser()
    path.mkdir(mode=0o700, parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(dir=path):
        pass
    if path.resolve().is_relative_to(REPO):
        raise ValueError(f"{path} must lie outside the repository")


def same_paper(root, other, state):
    """Earlier outputs for the same paper would be readable by every delegate that starts in a checkout."""
    if read_json(other / "state/pipeline.json").get("repo") == state.get("repo") and state.get("repo"):
        return True
    papers = [p / "intake/paper.pdf" for p in (root, other)]
    return all(p.is_file() for p in papers) and sha(papers[0]) == sha(papers[1])


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--study", required=True, type=Path)
    parser.add_argument("--allow-dirty", action="store_true", help="Permit uncommitted pipeline sources (development only)")
    args = parser.parse_args()
    root = args.study.resolve()
    checks = []

    def add(name, ok, detail=""):
        checks.append({"check": name, "pass": bool(ok), "detail": str(detail)[:600]})

    try:
        state = read_json(root / "state/pipeline.json")
        add("study board", state.get("pipeline") == "1.0" and list(state["stages"]) == [f"S{i}" for i in range(1, 8)], state.get("pipeline"))
        add("paper", (root / "intake/paper.pdf").is_file(), "intake/paper.pdf")
        add("materials", bool(state.get("repo")), state.get("repo"))
        others = [p.parents[1] for p in sorted(root.parent.glob("*/state/pipeline.json")) if p.parents[1] != root]
        clash = [p.name for p in others if same_paper(root, p, state)]
        add("no earlier study of this paper in the checkout", not clash, clash or "none")
        wanted = {"coordinator", "1A", "1B", "2A-design", "2A-data", "2A-inference", "2B", "2C", "3A", "3B", "4A", "4B", "7",
                  "reviscope-reviewer", "reviscope-verifier"}
        present = set(state.get("models", {}))
        missing = sorted(wanted - present)
        if not ({"5A", "5B", "5C"} <= present or "5" in present):
            missing.extend(sorted({"5A", "5B", "5C"} - present))
        if not ({"6A", "6B", "6C", "6D", "6E"} <= present
                or {"6A", "6B", "6C", "6D", "6E", "6F"} <= present
                or {"6A", "6B", "6C", "6D"} <= present
                or {"6A-accuracy", "6A-editorial", "6B"} <= present):
            missing.extend(sorted({"6A", "6B", "6C", "6D", "6E"} - present))
        add("model bindings", not missing, missing)
        coordinator = state.get("models", {}).get("coordinator", {})
        add("coordinator effort", coordinator.get("options", {}).get("thought_level") == "xhigh", coordinator)
    except (OSError, KeyError, ValueError) as exc:
        add("study board", False, exc)
        state = {}
    ok, head = run("git", "-C", root, "rev-parse", "HEAD")
    add("git commit", ok, head)
    ok, dirty = run("git", "-C", REPO, "status", "--porcelain", "--", "BRIEFS.md", "PIPELINE.md", "rubrics", "scripts", "templates", "pyproject.toml", "uv.lock")
    add("pipeline sources committed", ok and (not dirty or args.allow_dirty), dirty or "clean")
    add("pipeline baseline", state.get("baseline_commit") not in (None, "uncommitted"), state.get("baseline_commit"))
    add("python", sys.version_info >= (3, 11), platform.python_version())
    try:
        import yaml
        add("pyyaml", yaml.__version__ == "6.0.3", f"{yaml.__version__}; run tools with: uv run --locked python")
    except ImportError as exc:
        add("pyyaml", False, exc)
    versions = {"python": platform.python_version()}
    for name, cmd in {"uv": ("uv", "--version"), "git": ("git", "--version"), "openssl": ("openssl", "version"),
                      "quarto": ("quarto", "--version"), "typst": ("quarto", "typst", "--version"), "make": ("make", "--version"),
                      "pdftotext": ("pdftotext", "-v"), "pdftoppm": ("pdftoppm", "-v"), "pdfunite": ("pdfunite", "-v"),
                      **({} if state.get("lang") == "python" else {
                          "R": ("Rscript", "--vanilla", "-e", "cat(as.character(getRversion()))")})}.items():
        ok, out = run(*cmd)
        versions[name] = out.splitlines()[0] if out else ""
        add(name, ok, versions[name])
    lock, python = root / "env/render/renv.lock", root / "env/render/.venv/bin/python"
    if state.get("lang") == "python":
        ok, out = run(python, "-c", "import ipykernel, nbclient, yaml, sys; print(sys.prefix)")
        add("report library loads from env/render", ok and str(root / "env/render/.venv") in out, out or "run: make restore-report")
    elif lock.is_file():
        pinned = re.search(r'"Version":\s*"([^"]+)"', lock.read_text()).group(1)
        add("R matches report lock", versions.get("R") == pinned, f"{versions.get('R')} vs {pinned}")
        # Run from manuscript/ so its .Rprofile decides the library, exactly as Quarto will.
        ok, out = run("Rscript", "-e", 'for (p in c("knitr","rmarkdown","jsonlite","yaml","digest")) loadNamespace(p); '
                      'cat(normalizePath(find.package("yaml")))', cwd=root / "manuscript")
        library = str((root / "env/render/library").resolve())
        add("report library loads from env/render", ok and library in out, out or "run: make restore-report")
    else:
        add("report lock", False, "env/render/renv.lock missing")
    if state.get("reviscope"):
        problems = reviscope_track.check(state["reviscope"])
        add("ReviScope and its subscription logins", not problems, "; ".join(problems) or "ready")
    for name, env, default in (("key directory", "R2_KEY_DIR", "~/.cache/ai-repro-keys"),
                               ("packet directory", "R2_PACKET_ROOT", "~/.cache/ai-repro-packets")):
        path = os.environ.get(env, default)
        try:
            writable(path)
            add(name, True, path)
        except (OSError, ValueError) as exc:
            add(name, False, exc)
    try:
        fields = {k: int(v.split()[0]) for k, v in (line.split(":", 1) for line in Path("/proc/meminfo").read_text().splitlines())}
        ram = round(fields["MemTotal"] / 1024**2, 1)
    except (OSError, ValueError, KeyError):
        ram = None
    host = {"name": platform.node(), "system": platform.platform(), "cores": os.cpu_count(), "ram_gib": ram, "tools": versions}
    passed = all(c["pass"] for c in checks)
    save_json(root / "state/preflight.json", {"timestamp": utc(), "pass": passed, "host": host, "checks": checks})
    if state:
        with study_lock(root):
            recover(root)
            state = read_json(root / "state/pipeline.json")
            state["host"] = host
            record(root, state, make_event("preflight", "coordinator", "pass" if passed else "fail", {},
                                           {"state/preflight.json": sha(root / "state/preflight.json")}))
    for c in checks:
        print(("ok  " if c["pass"] else "FAIL"), c["check"], "-", c["detail"])
    return int(not passed)


if __name__ == "__main__":
    raise SystemExit(main())
