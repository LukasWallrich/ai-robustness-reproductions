#!/usr/bin/env python3
"""Plain-text snapshots for the editorial review, and verification of its quotations.

extract  From manuscript/rendered/*.html write review/editorial/abstract.txt,
         manuscript.txt and supplement.txt, with the HTML digests in snapshot.json.
verify   Every line '- Verbatim quote: "..."' in the review must occur in a snapshot
         taken from the current HTML. Whitespace is collapsed; nothing else is forgiven.
"""
import argparse
from pathlib import Path
import re

from update_tasks import atomic, read_json, save_json, sha
from verify_render import ArticleText, extract

QUOTE = re.compile(r'^\s*-\s*Verbatim quote:\s*["“](.+)["”]\s*$', re.M)


class Section(ArticleText):
    """Collect the text of one section, by id."""

    def __init__(self, wanted):
        super().__init__()
        self.wanted, self.depth, self.found = wanted, 0, []

    def handle_starttag(self, tag, attrs):
        if tag == "section":
            if self.depth or dict(attrs).get("id") == self.wanted:
                self.depth += 1
        super().handle_starttag(tag, attrs)

    def handle_endtag(self, tag):
        super().handle_endtag(tag)
        if tag == "section" and self.depth:
            self.depth -= 1

    def add(self, data):
        super().add(data)
        if self.depth and not any(hidden for _, hidden in self.stack):
            self.found.append(data)


def tidy(text):
    return re.sub(r"\n{3,}", "\n\n", re.sub(r"[ \t]+", " ", text)).strip() + "\n"


def flat(text):
    return re.sub(r"\s+", " ", text).strip()


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("action", choices=("extract", "verify"))
    parser.add_argument("--study", required=True, type=Path)
    parser.add_argument("--review", type=Path, help="verify: default review/editorial/round1_review.md")
    args = parser.parse_args()
    root = args.study.resolve()
    folder, rendered = root / "review/editorial", root / "manuscript/rendered"
    try:
        if args.action == "extract":
            folder.mkdir(parents=True, exist_ok=True)
            section = Section("abstract")
            section.feed((rendered / "manuscript.html").read_text())
            abstract = tidy("".join(section.found))
            if len(abstract.split()) < 20:
                raise ValueError("no Abstract section found in manuscript.html")
            atomic(folder / "abstract.txt", abstract)
            for name in ("manuscript", "supplement"):
                atomic(folder / f"{name}.txt", tidy(extract(rendered / f"{name}.html")))
            save_json(folder / "snapshot.json", {f"{n}.html": sha(rendered / f"{n}.html") for n in ("manuscript", "supplement")})
            print(f"Abstract {len(abstract.split())} words; snapshots written")
            return 0
        snapshot = read_json(folder / "snapshot.json")
        stale = [n for n, digest in snapshot.items() if sha(rendered / n) != digest]
        if stale:
            raise ValueError(f"snapshots are stale for {', '.join(stale)}")
        corpus = flat(" ".join((folder / f"{n}.txt").read_text() for n in ("abstract", "manuscript", "supplement")))
        quotes = QUOTE.findall((args.review or folder / "round1_review.md").read_text())
        bad = [q for q in quotes if flat(q) not in corpus]
        for q in bad:
            print("not found:", q)
        print(f"{len(quotes) - len(bad)} of {len(quotes)} quotations verified")
        if not quotes:
            raise ValueError("the review contains no verbatim quotation lines")
        return int(bool(bad))
    except (OSError, ValueError) as exc:
        parser.exit(2, f"Review text {args.action} failed: {exc}\n")


if __name__ == "__main__":
    raise SystemExit(main())
