#!/usr/bin/env python3
"""Render Quarto outputs (plus merged manuscript_with_supplement.pdf), check evaluation and compare manuscript numbers.

Requires Quarto (including Typst), pdftotext and pdfunite. Rendered HTML is self-contained.
A failed render leaves the previous verified outputs intact and writes a failed receipt.
"""
import argparse
from datetime import datetime
from html.parser import HTMLParser
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import xml.etree.ElementTree as ET
import zipfile

from update_tasks import save_json, sha, utc


class ArticleText(HTMLParser):
    void = {"area", "base", "br", "col", "embed", "hr", "img", "input", "link", "meta", "param", "source", "track", "wbr"}
    blocks = {"p", "section", "div", "header", "h1", "h2", "h3", "h4", "h5", "h6", "td", "th", "caption",
              "figcaption", "li", "tr", "dt", "dd", "pre", "blockquote", "br"}

    def __init__(self, skip_code=False, skip_tables=False):
        super().__init__(convert_charrefs=True)
        self.skip_code = skip_code
        self.skip_tables = skip_tables
        self.stack = []
        self.parts, self.main_parts = [], []
        self.in_document_date = False

    def add(self, data):
        if not any(hidden for _, hidden in self.stack):
            self.parts.append(data)
            if any(tag == "main" for tag, _ in self.stack):
                self.main_parts.append(data)

    def handle_starttag(self, tag, attrs):
        info = dict(attrs)
        hidden = (tag in ("head", "script", "style", "nav", "noscript", "button")
                  or (self.skip_code and tag in ("pre", "code"))
                  or (self.skip_tables and tag in ("table", "caption", "figcaption"))
                  or info.get("role") in ("navigation", "doc-backlink", "doc-noteref")
                  or info.get("aria-hidden") == "true" or "hidden" in info)
        if tag == "p" and "date" in info.get("class", "").split():
            self.in_document_date = True
        if tag in self.blocks:
            self.add("\n")
        if tag not in self.void:
            self.stack.append((tag, hidden))

    def handle_endtag(self, tag):
        if tag == "p":
            self.in_document_date = False
        for i in range(len(self.stack) - 1, -1, -1):
            if self.stack[i][0] == tag:
                del self.stack[i:]
                break
        if tag in self.blocks:
            self.add("\n")

    def handle_data(self, data):
        if self.stack and self.stack[-1][0] == "code" and re.match(r"^(?:r\s|\{(?:r|python)\})", data):
            data = chr(96) + data
        if self.in_document_date:
            for fmt in ("%d %B %Y", "%B %d, %Y", "%d %b %Y"):
                try:
                    data = datetime.strptime(data.strip(), fmt).date().isoformat()
                    break
                except ValueError:
                    continue
        self.add(data)


W = "{http://schemas.openxmlformats.org/wordprocessingml/2006/main}"


def extract(path, skip_code=False, skip_tables=False):
    if path.suffix.lower() == ".html":
        parser = ArticleText(skip_code=skip_code, skip_tables=skip_tables)
        parser.feed(path.read_text())
        parser.close()
        return "".join(parser.main_parts or parser.parts)
    if path.suffix.lower() == ".docx":
        with zipfile.ZipFile(path) as archive:
            paragraphs = []
            for part in ("word/document.xml", "word/footnotes.xml", "word/endnotes.xml"):
                if part not in archive.namelist():
                    continue
                for para in ET.fromstring(archive.read(part)).iter(W + "p"):
                    text = []
                    for node in para.iter():
                        if node.tag in (W + "t", "{http://schemas.openxmlformats.org/officeDocument/2006/math}t"):
                            text.append(node.text or "")
                        elif node.tag in (W + "tab", W + "br"):
                            text.append(" ")
                        elif node.tag in (W + "footnoteReference", W + "endnoteReference"):
                            text.append(" ")  # DOCX note IDs and HTML display numbers are different.
                    paragraphs.append("".join(text))
            return "\n".join(paragraphs)
    if path.suffix.lower() == ".pdf":
        return subprocess.run(["pdftotext", "-layout", str(path), "-"], check=True, capture_output=True, text=True).stdout
    return path.read_text()


NUMERIC = re.compile(r"(?<!\d)[+-]?(?:\d+(?:,\d{3})*(?:\.\d+)?|\.\d+)(?:[eE][+-]?\d+)?%?")
BT = chr(96)
LEAK = re.compile(r"\bNaN\b|\bNA_(?:integer|real|character)_\b|(?m:^\s*Error in [^\n]*\(.*\)\s*:|^\s*Error:\s)"
                  r"|Traceback \(most recent call last\)|\?@(?:fig|tbl|sec)-\w+|" + BT + r"(?:r\s|\{(?:r|python)\})")
BARE_NA = re.compile(r"\bNA\b")
UNRESOLVED = re.compile(r"(?i)citeproc: citation \S+ not found|unable to resolve crossref")


def find_leak(text):
    if match := LEAK.search(text):
        return match.group().strip()
    # "Negative affect (NA)" defines an abbreviation; otherwise NA is a missing value.
    if "(NA)" not in text and (match := BARE_NA.search(text)):
        return match.group()
    return None


LOG_ERROR = re.compile(r"(?im)^\s*(?:ERROR(?:\b|:)|Error in\b|Quitting from lines|Traceback \(most recent call last\))")


def tokens(text):
    return NUMERIC.findall(text.replace("−", "-").replace("\u00a0", " "))


def render(root, receipt, html_only=False):
    folder = root / "manuscript"
    target = folder / "rendered"
    config = folder / "_quarto.yml"
    # Quarto skips project discovery below dot-directories such as T3 worktrees unless inputs are listed.
    if not re.search(r"^  render:\s*$", config.read_text() if config.is_file() else "", re.M):
        raise ValueError("manuscript/_quarto.yml must list project: render: inputs")
    library = root / "env/render/library"
    library = library.resolve() if library.is_dir() else None
    if library is None and (root / "env/render/renv.lock").is_file():
        raise ValueError("report library missing; run make restore-report from the study root")
    python = root / "env/render/.venv/bin/python"  # not resolved: the symlink is what selects the environment
    if not python.is_file() and (root / "env/render/uv.lock").is_file():
        raise ValueError("report environment missing; run make restore-report from the study root")
    if library:
        receipt["report_library"] = {"lock_sha256": sha(root / "env/render/renv.lock"), "path": "env/render/library"}
    if python.is_file():
        receipt["report_library"] = {"lock_sha256": sha(root / "env/render/uv.lock"), "path": "env/render/.venv"}
    target.mkdir(exist_ok=True)
    jobs = (("manuscript", ("html",)), ("supplement", ("html",))) if html_only else (
        ("manuscript", ("html", "typst", "docx")), ("supplement", ("html", "typst"))
    )
    with tempfile.TemporaryDirectory(prefix="scratch-render-", dir=folder) as temp:
        stage = Path(temp)
        for doc, formats in jobs:
            for fmt in formats:
                suffix = "pdf" if fmt == "typst" else fmt
                name = f"{doc}.{suffix}"
                cmd = ["quarto", "render", f"{doc}.qmd", "--to", fmt, "--execute", "--no-cache",
                       "--no-clean", "--output-dir", stage.name]
                if fmt == "html":
                    cmd.extend(["-M", "embed-resources:true"])
                env = {**os.environ, "QUARTO_LOG_LEVEL": "WARNING"}
                if library:
                    env.update(R_LIBS=str(library), R_LIBS_USER=str(library), R_LIBS_SITE="NULL")
                if python.is_file():
                    cmd.append("--no-execute-daemon")
                    env.pop("PYTHONPATH", None)
                    env.update(QUARTO_PYTHON=str(python), JUPYTER_PREFER_ENV_PATH="1", PYTHONDONTWRITEBYTECODE="1")
                proc = subprocess.run(cmd, cwd=folder, capture_output=True, text=True, env=env)
                log = proc.stdout + proc.stderr
                if unresolved := UNRESOLVED.search(log):
                    raise ValueError(f"{name}: {unresolved.group()}")
                if proc.returncode or LOG_ERROR.search(log):
                    raise ValueError(f"{name}: Quarto evaluation failed\n{log[-3500:]}")
                path = stage / name
                if not path.is_file() or path.stat().st_size == 0:
                    raise ValueError(f"Quarto did not produce {name}")
                rendered = extract(path, skip_code=(fmt == "html" and doc == "supplement"))
                if leak := find_leak(rendered):
                    raise ValueError(f"{name}: leaked evaluation token {leak!r}")
                if fmt == "typst" and (prime := re.search(r"\d\u2032s\b", rendered)):
                    raise ValueError(f"{name}: prime symbol in digit possessive {prime.group()!r}; use a curly apostrophe or Typst #show rule")
                receipt["outputs"][name] = sha(path)
        if html_only:
            html = tokens(extract(stage / "manuscript.html"))
            receipt["numeric_tokens"] = {"html": len(html)}
        else:
            html, docx = [tokens(extract(stage / f"manuscript.{ext}")) for ext in ("html", "docx")]
            receipt["numeric_tokens"] = {"html": len(html), "docx": len(docx)}
            if html != docx:
                i = next((i for i, (a, b) in enumerate(zip(html, docx)) if a != b), min(len(html), len(docx)))
                raise ValueError(f"numeric mismatch at token {i + 1}; HTML {html[i:i+5]}, DOCX {docx[i:i+5]}")
            if not shutil.which("pdfunite"):
                raise ValueError("pdfunite (poppler-utils) is required to build manuscript_with_supplement.pdf")
            merged = stage / "manuscript_with_supplement.pdf"
            proc = subprocess.run(["pdfunite", str(stage / "manuscript.pdf"), str(stage / "supplement.pdf"), str(merged)],
                                  capture_output=True, text=True)
            if proc.returncode or not merged.is_file() or merged.stat().st_size == 0:
                raise ValueError(f"pdfunite failed for manuscript_with_supplement.pdf: {proc.stderr.strip()}")
            receipt["outputs"]["manuscript_with_supplement.pdf"] = sha(merged)
        for name in receipt["outputs"]:
            os.replace(stage / name, target / name)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--study", required=True, type=Path)
    parser.add_argument("--out", type=Path, help="Defaults to results/render_receipt.json")
    parser.add_argument("--html-only", action="store_true", help="Render HTML only (drafting in Step 5)")
    args = parser.parse_args()
    root = args.study.resolve()
    receipt = {"timestamp": utc(), "pass": False, "html_only": args.html_only, "outputs": {}}
    try:
        render(root, receipt, html_only=args.html_only)
        receipt["pass"] = True
    except (OSError, ValueError, zipfile.BadZipFile, ET.ParseError, subprocess.SubprocessError) as exc:
        receipt["error"] = str(exc)
    save_json(args.out or root / "results/render_receipt.json", receipt)
    if not receipt["pass"]:
        parser.exit(1, receipt["error"] + "\n")
    count = len(receipt["outputs"])
    print(f"Verified {count} output(s) and {receipt['numeric_tokens']['html']} manuscript numeric tokens")


if __name__ == "__main__":
    main()
