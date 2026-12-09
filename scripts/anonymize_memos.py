#!/usr/bin/env python3
"""Anonymise the three Step 2A memos for the cull.

Removes provider, model and lens identifiers, shuffles with a fresh seed and writes
protocol/proposals/memo_{a,b,c}.md. The mapping, seed and raw memos go to a private 0600
file outside the repository until the lock tag exists; --reveal then copies the mapping
and raw memos into the study. Wording and reasoning style can still hint at an author.
"""
import argparse
import json
import os
from pathlib import Path
import random
import re
import secrets

from update_tasks import atomic, read_json, save_json, sha, utc

NAMES = ("gemini", "neon", "antigravity", "deepmind", "openai", "gpt", "codex", "astra", "anthropic", "claude",
         "opus", "fable", "sonnet")
IDENTITY = re.compile(r"\b(?:" + "|".join(NAMES) + r")(?:[-_ ]?\d[\w.\-]*)?\b", re.I)
# Lens names map one-to-one to a vendor, so lens lines and headings are dropped entirely.
LENS_LINE = re.compile(r"^(?:.*\b(?:primary|assigned)?\s*lens\b.*|\W*(?:my|your|the)?\s*(?:primary|assigned)\s+focus\b.*)$", re.I | re.M)
LENS_NAMES = re.compile(
    r"\b(?:"
    r"Design,?\s*Identification\s*(?:&|and)\s*Test[\s\-–—]+Theory\s*Alignment|"
    r"Design\s*(?:&|and)\s*Identification|"
    r"Data\s*Processing,?\s*(?:Variable\s+)?Coding\s*(?:&|and)\s*Missingness|"
    r"Data,?\s*Code\s*(?:&|and)\s*Missingness|"
    r"Analytical\s*Good\s*Practice\s*(?:&|and)\s*(?:Statistical\s*)?Inference|"
    r"Inference\s*(?:&|and)\s*Measurement"
    r")\b",
    re.I,
)


def scrub(text):
    text, lens = LENS_LINE.subn("", text)
    text, names = LENS_NAMES.subn("[removed]", text)
    text, ids = IDENTITY.subn("[removed]", text)
    return text.strip() + "\n", {"lens_lines": lens, "lens_names": names, "identifiers": ids}


def private_map(root):
    base = Path(os.environ.get("R2_KEY_DIR", "~/.cache/ai-repro-keys")).expanduser()
    return base / f"{root.name}.memo_map.json"


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--study", required=True, type=Path)
    parser.add_argument("--memo", action="append", default=[], metavar="ALIAS=PATH", help="Three collected memos")
    parser.add_argument("--reveal", action="store_true", help="After the lock tag, copy the map and raw memos into the study")
    args = parser.parse_args()
    root = args.study.resolve()
    folder, hidden = root / "protocol/proposals", private_map(root)
    try:
        if args.reveal:
            from lock_plan import verify
            verify(root)
            data = read_json(hidden)
            for row in data["memos"].values():
                atomic(folder / f"raw_{row['alias']}.md", row["raw"])
            save_json(folder / "memo_map.json", {"seed": data["seed"], "created": data["created"], "memos": {
                k: {x: v[x] for x in ("alias", "raw_sha256", "memo_sha256", "removed")} for k, v in data["memos"].items()}})
            print("Revealed the memo map after lock")
            return
        pairs = dict(item.split("=", 1) for item in args.memo)
        if len(pairs) != 3:
            raise ValueError("supply exactly three --memo ALIAS=PATH values with distinct aliases")
        if hidden.exists() or list(folder.glob("memo_?.md")):
            raise ValueError("anonymised memos already exist; they are fixed once written")
        texts = {alias: Path(path).expanduser().read_text() for alias, path in pairs.items()}
        if any(not t.strip() for t in texts.values()):
            raise ValueError("empty memo")
        seed = secrets.randbits(32)
        order = sorted(texts)
        random.Random(seed).shuffle(order)
        folder.mkdir(parents=True, exist_ok=True)
        data = {"seed": seed, "created": utc(), "memos": {}}
        for letter, alias in zip("abc", order):
            clean, removed = scrub(texts[alias])
            path = folder / f"memo_{letter}.md"
            atomic(path, clean)
            data["memos"][letter] = {"alias": alias, "raw": texts[alias], "raw_sha256": sha(Path(pairs[alias]).expanduser()),
                                     "memo_sha256": sha(path), "removed": removed}
        hidden.parent.mkdir(mode=0o700, parents=True, exist_ok=True)
        save_json(hidden, data, 0o600)
        print(json.dumps({k: v["removed"] for k, v in data["memos"].items()}))
    except (OSError, KeyError, ValueError) as exc:
        parser.exit(1, f"Anonymisation failed: {exc}\n")


if __name__ == "__main__":
    main()
