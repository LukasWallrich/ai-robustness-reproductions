#!/usr/bin/env python3
"""Create a new study workspace and its first provenance record."""
import argparse
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

from reviscope_track import PROFILES, SOURCES
from update_tasks import STAGES, V1_STAGES, head_commit, make_event, record, sha

REPO = Path(__file__).resolve().parents[1]
DIRECTORIES = """state intake/codebook env/render data/raw dossier/code_static protocol/proposals
analysis/01_anchor analysis/02_recode analysis/03_tier1 analysis/04_tier2 analysis/05_figures
results/tier1 results/tier2 manuscript/figures manuscript/rendered review/editorial submission
provenance/packets""".split()
LEGACY_DIRECTORIES = """state intake original env data/raw data/derived dossier/code_static quarantine
protocol/proposals analysis/01_anchor analysis/02_recode analysis/03_tier1 analysis/03_tier1_cross
analysis/04_tier2 results/tier1 results/tier2 manuscript/figures manuscript/rendered
review/blind_verdicts review/editorial submission provenance/briefs""".split()
# Report starters by language: source template -> study file.
REPORT = {"r": {"manuscript_skeleton.qmd": "manuscript/manuscript.qmd", "supplement_skeleton.qmd": "manuscript/supplement.qmd",
                "setup.R": "manuscript/setup.R", "quarto_helpers.R": "manuscript/quarto_helpers.R",
                "render_env/manuscript.Rprofile": "manuscript/.Rprofile",
                "render_env/renv.lock": "env/render/renv.lock", "render_env/restore.R": "env/render/restore.R"},
          "python": {"manuscript_skeleton_py.qmd": "manuscript/manuscript.qmd", "supplement_skeleton_py.qmd": "manuscript/supplement.qmd",
                     "quarto_helpers.py": "manuscript/quarto_helpers.py", "render_env_py/pyproject.toml": "env/render/pyproject.toml",
                     "render_env_py/uv.lock": "env/render/uv.lock", "render_env_py/.python-version": "env/render/.python-version"}}
COPIES = {"_quarto.yml": "manuscript/_quarto.yml", "apa.csl": "manuscript/apa.csl", "SIGNOFF.md": "SIGNOFF.md", "Makefile": "Makefile", "study_README.md": "README.md", "codecheck.yml": "codecheck.yml",
          "replay.json": "replay.json", "r2_checklist.md": "submission/r2_checklist_and_badges.md"}
# Planned bindings (PIPELINE.md section 2). The coordinator confirms availability before dispatch.
NEON = {"provider": "antigravity", "model": "gemini-4-neon"}
MODELS = {"coordinator": {**NEON, "options": {"thought_level": "xhigh"}},
          **{role: {**NEON, "options": {"thought_level": "high"}} for role in ("2A-design", "2C", "3B", "4B", "5A", "5C", "6B", "6E")},
          **{role: {"provider": "codex", "model": "gpt-6.2-sol", "options": {"reasoningEffort": "medium"}} for role in ("1A", "3A", "7")},
          **{role: {"provider": "codex", "model": "gpt-6.3-astra", "options": {"reasoningEffort": "high"}} for role in ("2A-data", "4A", "6A", "6D")},
          **{role: {"provider": "claudeAgent", "model": "claude-opus-5-5", "options": {"effort": "high"}} for role in ("1B", "2A-inference")},
          **{role: {"provider": "claudeAgent", "model": "claude-fable-5-2", "options": {"effort": "high"}} for role in ("2B", "5B", "6C")},
          # Run by scripts/reviscope_track.py through subscription CLIs, not by delegate_task.
          "reviscope-reviewer": {"provider": "codex", "model": "gpt-6.2-sol", "options": {"reasoningEffort": "high"}},
          "reviscope-verifier": {"provider": "claude", "model": "claude-opus-5-5", "options": {"effort": "high"}}}


ORIGINAL_LANGS = ("r", "python", "stata", "sas", "spss", "matlab", "julia", "other", "none")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("slug")
    parser.add_argument("--pdf", type=Path, help="Copy a supplied paper into intake/paper.pdf")
    parser.add_argument("--supplement", type=Path, action="append", default=[],
                        help="The paper's published supplement PDF (repeatable; merged in order with pdfunite)")
    parser.add_argument("--preregistration", type=Path, help="The paper's preregistration (PDF)")
    parser.add_argument("--lang", choices=("r", "python"), default="r",
                        help="Language of the pinned analysis and report runtime (r or python)")
    parser.add_argument("--original-lang", choices=ORIGINAL_LANGS, default=None,
                        help="Language of the original authors' release when different from --lang (triggers Step 3A translation, or dual Methods-based clean-room recode when 'none')")
    parser.add_argument("--profile", choices=PROFILES, default=PROFILES[0], help="ReviScope discipline profile")
    parser.add_argument("--repo", help="Upstream materials URL or archive path")
    parser.add_argument("--pipeline", choices=("1.0", "prototype"), default="1.0",
                        help="1.0 (default), or the historical 13-stage YAML-card prototype board")
    parser.add_argument("--blind-to-prior", action="store_true",
                        help="Benchmark mode: keep Step 2 blind to prior published critiques/reanalyses (compile intake/prior_knowledge.md in Step 3A instead of Step 1)")
    parser.add_argument("--studies-dir", type=Path, default=Path("studies"))
    args = parser.parse_args()
    if not re.fullmatch(r"[a-zA-Z0-9][a-zA-Z0-9_-]*", args.slug):
        parser.error("Use a single slug containing letters, digits, hyphens or underscores")
    target = args.studies_dir / args.slug
    if target.exists() or target.is_symlink():
        parser.exit(1, f"Study already exists: {target}\n")
    v1 = args.pipeline == "1.0"
    try:
        args.studies_dir.mkdir(parents=True, exist_ok=True)
        with tempfile.TemporaryDirectory(dir=args.studies_dir) as temporary:
            root = Path(temporary) / args.slug
            for name in DIRECTORIES if v1 else LEGACY_DIRECTORIES:
                (root / name).mkdir(parents=True, exist_ok=True)
            outputs = {}
            for src, dst in ({**REPORT[args.lang], **COPIES} if v1 else {}).items():
                shutil.copyfile(REPO / "templates" / src, root / dst)
                if not src.endswith((".R", ".Rprofile", ".lock", ".csl", ".py")) and "{{SLUG}}" in (root / dst).read_text():
                    (root / dst).write_text((root / dst).read_text().replace("{{SLUG}}", args.slug))
                outputs[dst] = sha(root / dst)
            (root / "manuscript/refs.bib").touch()
            inputs = {}
            for source, kind in ((args.pdf, "paper"), (args.preregistration, "preregistration")):
                if source:
                    name = SOURCES[kind]
                    shutil.copyfile(source, root / name)
                    outputs[name] = sha(root / name)
            if args.supplement:
                name = SOURCES["supplement"]
                if len(args.supplement) == 1:
                    src = args.supplement[0]
                    shutil.copyfile(src, root / name)
                    inputs[f"supplement:{src.name}"] = sha(src)
                else:
                    if not shutil.which("pdfunite"):
                        parser.exit(1, "Initialisation failed: multiple --supplement PDFs require pdfunite (poppler-utils)\n")
                    for idx, src in enumerate(args.supplement, 1):
                        key = f"supplement:{src.name}"
                        if key in inputs:
                            key = f"supplement:{idx}:{src.name}"
                        inputs[key] = sha(src)
                    proc = subprocess.run(["pdfunite", *(str(p) for p in args.supplement), str(root / name)],
                                          capture_output=True, text=True)
                    if proc.returncode:
                        parser.exit(1, f"Initialisation failed: pdfunite exited {proc.returncode}: {(proc.stderr or proc.stdout).strip()}\n")
                outputs[name] = sha(root / name)
            stages = enumerate(V1_STAGES, start=1) if v1 else enumerate(STAGES)
            state = {"slug": args.slug, "repo": args.repo, "pipeline": args.pipeline}
            if v1:
                original_lang = args.original_lang or args.lang
                original_code = original_lang != "none"
                translated = original_code and (original_lang != args.lang)
                anchor_mode = "methods_recode" if not original_code else ("translated" if translated else "native")
                state.update(baseline_commit=head_commit(REPO), models=MODELS, host={}, lang=args.lang,
                             original_lang=original_lang, original_code=original_code, translated=translated,
                             anchor_mode=anchor_mode, blind_to_prior=bool(args.blind_to_prior),
                             reviscope={"profile": args.profile})
            else:
                state["models"] = {}
            state["stages"] = {f"S{i}": {"name": name, "status": "pending", "attempts": 0, "receipts": {}} for i, name in stages}
            record(root, state, make_event("init", "coordinator", "initialised", inputs, outputs))
            root.rename(target)
    except OSError as exc:
        parser.exit(1, f"Initialisation failed: {exc}\n")
    print(target)


if __name__ == "__main__":
    main()
