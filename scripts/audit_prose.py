#!/usr/bin/env python3
"""Audit Quarto prose for Rubric 3 hard checks and report editorial soft checks.

Supply the manuscript first, then optional supplements. A11 applies to the main
manuscript. --rendered adds HTML, DOCX or text for A4 without linting computed
numbers. A4 associates literal labels with claim/check IDs in text or headings.
"""
import argparse
from collections import Counter
from pathlib import Path
import re

from update_tasks import read_json, save_json

BANNED = """delve|crucial|crucially|landscape|tapestry|interplay|intricate|intricacies|nuanced|
sheds light|shed light|underscore|underscores|showcase|showcases|serves as|stands as|aligns with|
leverage|multifaceted|holistic|realm|navigate|a testament|paving the way|plays a key role|
plays a crucial role|plays a vital role|plays a pivotal role|valuable insights|it is important to note|
it should be noted|taken together|may potentially|might possibly|could potentially|could suggest|
appears to suggest|to some extent|somewhat|arguably|further research is needed|future research is needed|
should be interpreted with caution|warrants caution|it remains to be seen|the authors failed to|
flawed|questionable|careless|sloppy|fatal|debunk""".replace("\n", "").split("|")
PATTERNS = [
    re.compile(r"\b(?:" + "|".join(re.escape(s).replace(r"\ ", r"\s+") for s in BANNED) + r")\b", re.I),
    re.compile(r"(?:^|(?<=[.!?])\s+)(?:Importantly|Interestingly|Notably),", re.I | re.M),
    re.compile(r"\bboth\b[^.!?\n]*?\bmerits?\b", re.I),
    re.compile(r"\bnot only\b[^.!?\n]*?\bbut also\b", re.I),
]
REQUIRED = {
    "original study disclosure": r"\boriginal (?:study|paper|analysis|article)\b",
    "social impact and responsibility": r"\bsocial impact\s*(?:&|and)\s*responsibility\b",
    "AI use": r"\b(?:AI|artificial intelligence)\s+(?:use|roles?|disclosure|assistance|authorship|agent\s+team)|\buse of (?:AI|artificial intelligence)\b",
    "transparency or open practices": r"\b(?:transparency|open (?:science|practices))\b",
    "protocol or preregistration": r"\b(?:protocol|pre[- ]?registration)\b",
    "data and code availability": r"\bdata\s*(?:&|and|/)\s*code\s+(?:availability|access)|\bavailability of data and code\b|\bdata,? code and reproducibility\b",
    "file drawer": r"\bfile[- ]drawer\b",
    "conflicts of interest": r"\b(?:conflicts? of interest|competing interests?|COI)\b",
    "funding": r"\b(?:funding|financial support)\b",
    "CRediT": r"\b(?:CRediT|author contributions?)\b",
    "human responsibility": r"\b(?:human (?:author\w*|responsibility|sign[- ]off)|author\w* (?:assume|take|accept)\w* (?:full )?responsibility)\b",
}
CLAIM = ("Robust", "Qualified", "Fragile", "Not supported", "Indeterminate", "Untested")
CHECK = ("holds", "weakened_smaller", "weakened_uncertain", "does_not_hold", "indeterminate")
BT = chr(96)
FENCE = re.compile(r"^[ \t]*(" + BT + r"{3,}|~{3,}).*?\n.*?^[ \t]*\1[ \t]*$", re.M | re.S)
INLINE = re.compile(BT + r"+(?:\{(?:r|python)\}|r|python)\s+[^" + BT + r"\n]*" + BT + r"+")
ID = re.compile(r"\b(?:T[12]-\d{2}(?:-(?:S?C)\d+(?:-[A-Z])?)?|T[12]-C\d+(?:-\d+)?|CAND-\d+|X-\d{2}|S?C\d+(?:-[A-Z])?|B\d+)\b")
SECONDARY_ID = re.compile(r"SC\d+(?:-[A-Z])?")
WORD = re.compile(r"\b[^\W\d_]+(?:[’'-][^\W\d_]+)*\b")
HEAD = re.compile(r"^#{1,6}\s+(.+)$")
NUM = re.compile(r"(?<![\w.])[-−+]?(?:\d+(?:[.,]\d+)*|\.\d+)(?:%|\b)")
TECHNICAL = re.compile(r"\b(?:cluster[- ]robust|robust (?:standard errors?|regression))\b", re.I)
CODE_SPAN = re.compile(r"(?<!`)" + BT + r"([^" + BT + r"\n]+)" + BT + r"(?!`)")
CODE_NUM = re.compile(r"^(?:[A-Za-z]{1,4}\s*[=≈<>≤≥]\s*)?[-−+]?(?:\d+(?:[.,]\d+)*|\.\d+)%?$")
RAW_PATH = re.compile(r"\b(?:intake|protocol|results|analysis|dossier|review|provenance|state)/[\w./-]+")
US_SPELLING = re.compile(r"\b(?:standardiz\w*|normaliz\w*|generaliz\w*|prioritiz\w*|categoriz\w*|summariz\w*|analyz\w*|behavior\w*|favor(?:ed|ing|s|able|ably)?|color\w*|model(?:ed|ing))\b", re.I)
MAIN_STOP_SECTION = re.compile(r"^(?:\d+(?:\.\d+)*\.?\s+)?(?:references|statements|disclosures|availability|funding|credit|acknowledg|file.drawer)\b", re.I)
CAPTION_LINE = re.compile(r'^\s*#\|\s*(?:tbl|fig)-cap:\s*"(.*)"\s*$', re.M)
ABBREV_DOT = re.compile(r"\b(?:pp?|vs|al|e\.g|i\.e|Fig|Tbl|Sec|Vol|No|Dr|Prof|Mr|Mrs|Ms|St)\.", re.I)
PAREN_GROUP = re.compile(r"\([^()\n]{2,}\)")
PRIME_POSSESSIVE = re.compile(r"\d\u2032s\b")


def split_prose_sentences(text):
    """Split rendered prose paragraphs into sentences without breaking on common abbreviations or decimals."""
    sentences = []
    for block in re.split(r"\n+", text):
        line = re.sub(r"\s+", " ", block).strip()
        if not line or len(WORD.findall(line)) < 6:
            continue
        if not re.search(r"[.!?][\"”’)\]]*$", line):
            continue  # headings and short labels
        protected = ABBREV_DOT.sub(lambda m: m.group().replace(".", "\u0000"), line)
        protected = re.sub(r"(?<=\d)\.(?=\d)", "\u0000", protected)
        for part in re.split(r"(?<=[.!?])[\"”’)\]]*\s+(?=[A-Z“\"(])", protected):
            sent = part.replace("\u0000", ".").strip()
            if len(WORD.findall(sent)) >= 4:
                sentences.append(sent)
    return sentences

def literal_use(match, sentence):
    term = match.group().casefold()
    if term == "landscape":
        return bool(re.search(r"\b(?:rural|urban|physical|coastal|mountain|natural|forested|agricultural)\s+$",
                              sentence[:match.start()], re.I) or
                    re.match(r"\s+(?:photograph|painting|image|orientation)s?\b", sentence[match.end():], re.I))
    if term == "navigate":
        return bool(re.match(r"\s+(?:(?:the|an?|their)\s+)?(?:roads?|routes?|rivers?|mazes?|trails?|menus?|terrain|map)\b",
                             sentence[match.end():], re.I))
    return False



def strip_qmd(text):
    text = re.sub(r"\A(?:\ufeff)?---[ \t]*\r?\n.*?^(?:---|\.\.\.)[ \t]*$", "", text, count=1, flags=re.S | re.M)
    text = FENCE.sub("\n", text)
    text = re.sub(r"<!--(?!\s*allow-num:).*?-->", "", text, flags=re.I | re.S)
    text = re.sub(r"\{[#.][^}\n]*\}", "", text)
    text = re.sub(r"(?<!!)\[([^\]\n]+)\]\([^)\n]+\)", r"\1", text)
    return re.sub(r"(?<!\w)@[\w][\w:./-]*", "", text)


def prose_lines(text):
    for line in text.splitlines():
        # An allowance covers the listed literals on its own line only.
        tags = re.findall(r"<!--\s*allow-num:\s*(.*?)-->", line, flags=re.I)
        plain = re.sub(r"<!--\s*allow-num:.*?-->", "", line, flags=re.I)
        numeric = INLINE.sub("", plain)
        allowed = {n for tag in tags for n in NUM.findall(tag)}
        numeric = NUM.sub(lambda m: "" if m.group() in allowed else m.group(), numeric)
        numeric = ID.sub("", numeric)
        numeric = re.sub(r"\b(?:tables?|figures?|sections?|stud(?:y|ies)|tiers?|steps?)\s+[A-Z]?\d+(?:[.–-]\d+)*[a-z]?\b", "", numeric, flags=re.I)
        numeric = re.sub(r"(?<![\d.])(?:19|20)\d{2}\b|\b(?:90|95|99)\s*%|\bR[²2]\b", "", numeric)
        numeric = re.sub(r"\b(?:pp?\.|pages?|footnotes?|supplement|APA|CODECHECK|TOP)\s*v?\d+(?:[.–,-]\s?\d+)*\b|\b\d+\s*dpi\b", "", numeric, flags=re.I)
        yield plain, numeric


def audit(paths, rendered, verdicts, base=None):
    hard, soft, metrics = [], [], {}
    expected = {}
    if verdicts:
        for group in ("checks", "claims"):
            for key, row in verdicts[group].items():
                expected[key] = (group, row["label"])
    literal_ids = [re.escape(k) for k in sorted(expected, key=len, reverse=True)]
    id_regex = re.compile(r"(?<![\w-])(?:" + "|".join([*literal_ids, ID.pattern]) + r")(?![\w-])")


    def shown(path):
        if base:
            try:
                return path.resolve().relative_to(base.resolve()).as_posix()
            except ValueError:
                pass
        return str(path)

    def flag(dest, code, path, detail):
        dest.append({"check": code, "file": shown(path), "detail": detail})

    claim_ids = [k for k, (group, _) in expected.items() if group == "claims"]
    for index, path in enumerate([*paths, *rendered]):
        is_source = index < len(paths)
        if path.suffix.lower() in (".html", ".docx"):
            from verify_render import extract
            raw = extract(path)
        else:
            raw = path.read_text()
        text = strip_qmd(raw) if is_source else raw
        if is_source:
            for m in re.finditer(r"\[\[(?!HUMAN SIGN-OFF:)[^\]]*\]\]", raw):
                flag(hard, "A11", path, f"unresolved placeholder {m.group()[:80]}")
            if index == 0:
                for cap_match in CAPTION_LINE.finditer(raw):
                    cap_words = len(WORD.findall(cap_match.group(1)))
                    if cap_words > 65:
                        flag(soft, "A10", path, f"caption too long ({cap_words} words; target <= 65 words): {cap_match.group(1)[:80]}...")
        heading_id = None
        section = "Preamble"
        counts = Counter()
        body, openings = [], []
        prose_id_count = 0
        main_body_for_checks = []
        for para in re.split(r"\n\s*\n", text):
            lines = list(prose_lines(para))
            plain = "\n".join(l for l, _ in lines)
            if verdicts:
                for key in re.findall(r"(?:verdict_label|verdict_sentence|claim_label|check_label)\(\s*['\"]([^'\"]+)", plain):
                    if key not in expected:
                        flag(hard, "A4", path, f"unknown verdict ID {key}")
            plain = INLINE.sub("", plain)
            if not plain.strip():
                continue
            if is_source:
                for _, numeric in lines:
                    for m in NUM.finditer(numeric):
                        flag(hard, "A1", path, f"literal {m.group()} in {numeric.strip()}")
            for line in plain.splitlines():
                heading = HEAD.match(line)
                if heading:
                    title = heading.group(1).strip()
                    raw_ids = id_regex.findall(title)
                    ids = [x for x in raw_ids if not SECONDARY_ID.fullmatch(x)]
                    if line.startswith("# ") or raw_ids:
                        heading_id = ids[0] if len(ids) == 1 else None
                    if line.startswith("# ") or section == "Preamble":
                        section = title
                    if is_source and index == 0 and raw_ids and not MAIN_STOP_SECTION.search(section):
                        flag(soft, "A10", path, f"internal ID in heading {title!r}: {', '.join(raw_ids)}")
                    openings = []
                    continue
                if not line.lstrip().startswith("|"):
                    counts[section] += len(WORD.findall(line))
                    if is_source and index == 0 and not MAIN_STOP_SECTION.search(section):
                        prose_id_count += len(ID.findall(line))
                        main_body_for_checks.append(line)
                if is_source and re.match(r"\s*(?:[-*+]|\d+[.)])\s+", line) and re.search(r"\b(Introduction|Results|Discussion)\b", section, re.I):
                    flag(soft, "A10", path, f"list in {section}: {line.strip()}")
            body.append(plain)
            if not plain.startswith("#"):
                first = WORD.search(plain)
                if first:
                    openings.append(first.group().casefold())
                    if is_source and len(openings) >= 3 and len(set(openings[-3:])) == 1:
                        flag(soft, "A10", path, f"three paragraph openings with {first.group()}")
            local_id = heading_id
            for line_text in plain.splitlines():
                is_table_line = line_text.lstrip().startswith("|")
                for sentence in re.split(r"(?<=[.!?])\s+", line_text):
                    if not sentence.strip():
                        continue
                    hits = list(id_regex.finditer(sentence))
                    verdict_hits = [m for m in hits if not SECONDARY_ID.fullmatch(m.group())]
                    if verdict_hits:
                        local_id = verdict_hits[-1].group()
                    def associated(pos):
                        prior = [m for m in hits if m.start() <= pos]
                        return prior[-1].group() if prior else hits[0].group() if hits else local_id
                    clean = TECHNICAL.sub("", sentence)
                    if verdicts:
                        for m in re.finditer(r"\b(?:" + "|".join(CLAIM + CHECK) + r")\b", sentence):
                            key, label = associated(m.start()), m.group()
                            # Engine labels double as ordinary words; they count only beside a check ID.
                            if label in CHECK and not hits:
                                continue
                            if not key and label in CLAIM and len(claim_ids) == 1:
                                key = claim_ids[0]
                            if key and key not in expected and SECONDARY_ID.fullmatch(key):
                                if label in CLAIM:
                                    flag(hard, "A4", path, f"secondary claim {key} carries no verdict")
                                continue
                            if key and key not in expected:
                                flag(hard, "A4", path, f"unknown verdict ID {key}")
                                continue
                            if not key:
                                if label in CLAIM and re.search(r"\b(?:claim|verdict|label)", sentence, re.I):
                                    # Plain prose may omit IDs, provided some claim really carries the label.
                                    real = label in {w for g, w in expected.values() if g == "claims"}
                                    flag(soft if real else hard, "A4", path, f"unattributed verdict {label!r}")
                                continue
                            group, wanted = expected[key]
                            candidates = CLAIM if group == "claims" else CHECK
                            if label not in candidates:
                                continue
                            if any(t.start() <= m.start() < t.end() for t in TECHNICAL.finditer(sentence)):
                                continue
                            if label != wanted:
                                flag(hard, "A4", path, f"{key} says {label!r}, expected {wanted!r}")
                    if not is_source:
                        continue
                    for pat in PATTERNS:
                        for m in pat.finditer(sentence):
                            if not literal_use(m, sentence):
                                flag(hard, "A5", path, m.group().strip())
                    for m in re.finditer(r"\b(?:inconclusive|mixed|failed to (?:replicate|reproduce)|casts? doubt|undermines?)\b", sentence, re.I):
                        term = m.group().lower()
                        actual = expected.get(associated(m.start()), (None, None))[1]
                        ok = ((term == "inconclusive" and actual == "Indeterminate")
                              or (term == "mixed" and actual == "Indeterminate" and
                                  (len(hits) >= 2 or bool(re.search(r"\bwhereas\b|\bwhile\b|:", sentence))))
                              or (term.startswith(("cast", "undermine")) and actual == "Not supported"))
                        if not ok:
                            flag(hard, "A5", path, m.group())
                    for m in re.finditer(r"\brobust(?:ly)?\b", clean, re.I):
                        markup = " *“”‘’" + chr(34) + chr(39) + chr(96)
                        before = clean[:m.start()].rstrip(markup)
                        after = clean[m.end():].lstrip(markup)
                        label_use = (not after or after[0] in ".,;:|)]" or
                                     re.search(r"\b(?:is|was|remains|label(?:led)?|verdict|rated|classified as)\s*[:=]?\s*$",
                                               before, re.I) or
                                     re.match(r"^(?:to|against|across|under)\b", after, re.I))
                        if m.group() != "Robust" or not label_use:
                            flag(hard, "A5", path, m.group())
                    if not is_table_line:
                        unquoted = CODE_SPAN.sub("", sentence)
                        for m in re.finditer(r"\b(?:indeterminate|fragile)\b", unquoted):
                            if not (m.group() == "indeterminate" and hits):
                                flag(hard, "A5", path, f"category word used in prose: {m.group()}")
                        if index == 0 and not MAIN_STOP_SECTION.search(section):
                            for m in re.finditer(r"\b(?:" + "|".join(CLAIM) + r")\b", unquoted):
                                if any(t.start() <= m.start() < t.end() for t in TECHNICAL.finditer(unquoted)):
                                    continue
                                flag(soft, "A10", path, f"verdict category {m.group()!r} in main prose; keep categories in tables and describe concrete results")
        if is_source:
            words = sum(counts.values())
            rate = sum(p.count("—") for p in body) * 1000 / max(words, 1)
            main_words = sum(n for s, n in counts.items() if not MAIN_STOP_SECTION.search(s))
            metrics[shown(path)] = {"section_words": dict(counts), "words": words, "main_words": main_words,
                                  "em_dashes_per_1000": round(rate, 3)}
            if rate > 1:
                flag(soft, "A10", path, f"{rate:.2f} em dashes per thousand words")
            if index == 0:
                if not 3500 * .85 <= main_words <= 4800 * 1.15:
                    flag(soft, "A9", path, f"{main_words} main-text words outside target budget")
                if prose_id_count > 15:
                    flag(soft, "A10", path, f"{prose_id_count} internal IDs in main prose; use plain names in text and keep IDs in tables/supplement")
                main_prose = "\n".join(main_body_for_checks)
                for m in RAW_PATH.finditer(main_prose):
                    flag(soft, "A10", path, f"raw study path in main prose: {m.group()}")
                for m in CODE_SPAN.finditer(main_prose):
                    if CODE_NUM.fullmatch(m.group(1).strip()):
                        flag(soft, "A10", path, f"code-font number in main prose: `{m.group(1)}`")
                for word in sorted({m.group() for m in US_SPELLING.finditer(main_prose)}):
                    flag(soft, "A10", path, f"US spelling in British-English manuscript: {word}")
                if "[[HUMAN SIGN-OFF:" not in raw:
                    flag(hard, "A11", path, "no [[HUMAN SIGN-OFF: ...]] placeholder for author-only statements")
                for name, pattern in REQUIRED.items():
                    if not re.search(pattern, "\n".join(body), re.I):
                        flag(hard, "A11", path, "missing " + name)
        elif paths and path.stem == paths[0].stem:
            # Count rendered main-text words including tables (stopping at Statements or References).
            rendered_lines = []
            for line in raw.splitlines():
                if MAIN_STOP_SECTION.match(line.strip()):
                    break
                rendered_lines.append(line)
            rendered_main_text = "\n".join(rendered_lines)
            rendered_main_words = len(WORD.findall(rendered_main_text))
            for m in PRIME_POSSESSIVE.finditer(rendered_main_text):
                flag(soft, "A10", path, f"prime character in digit possessive: {m.group()!r}")
            # Prose-only metrics (excluding table cells when HTML) for compression and duplicate-sentence guards.
            if path.suffix.lower() == ".html":
                from verify_render import extract as extract_doc
                prose_raw = extract_doc(path, skip_tables=True)
            else:
                prose_raw = raw
            prose_main_lines = []
            for line in prose_raw.splitlines():
                if MAIN_STOP_SECTION.match(line.strip()):
                    break
                prose_main_lines.append(line)
            prose_sents = split_prose_sentences("\n".join(prose_main_lines))
            seen_sents = Counter()
            for sent in prose_sents:
                if len(WORD.findall(sent)) >= 12:
                    norm = re.sub(r"\s+", " ", sent.casefold()).strip()
                    seen_sents[norm] += 1
            for dup, cnt in sorted(seen_sents.items()):
                if cnt >= 2:
                    flag(soft, "A10", path, f"duplicate sentence ({cnt}x) in main prose: {dup[:100]}")
            metrics_entry = {"rendered_main_words": rendered_main_words}
            if len(prose_sents) >= 15:
                lengths = [len(WORD.findall(s)) for s in prose_sents]
                mean_len = sum(lengths) / len(lengths)
                pct_long = 100.0 * sum(n > 35 for n in lengths) / len(lengths)
                multi_paren = sum(len(PAREN_GROUP.findall(s)) >= 3 for s in prose_sents)
                metrics_entry.update({
                    "prose_sentences": len(prose_sents),
                    "mean_sentence_words": round(mean_len, 1),
                    "pct_sentences_over_35": round(pct_long, 1),
                    "multi_paren_sentences": multi_paren,
                })
                if mean_len > 26.0:
                    flag(soft, "A10", path, f"compressed prose: mean sentence length {mean_len:.1f} words (target <= 26)")
                if pct_long > 25.0:
                    flag(soft, "A10", path, f"compressed prose: {pct_long:.1f}% of sentences exceed 35 words (target <= 25%)")
                if multi_paren > 10:
                    flag(soft, "A10", path, f"dense parentheticals: {multi_paren} sentences contain 3+ parentheticals (target <= 10)")
            metrics[shown(path)] = metrics_entry
            if not 3500 * .80 <= rendered_main_words <= 4800 * 1.15:
                flag(soft, "A9", path, f"{rendered_main_words} rendered main-text words (including tables) outside target budget")
    return {"pass": not hard, "hard_failures": hard, "soft_findings": soft, "metrics": metrics}


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("qmd", nargs="*", type=Path)
    parser.add_argument("--study", type=Path, help="Defaults to both manuscript QMD files in study")
    parser.add_argument("--rendered", action="append", default=[], type=Path)
    parser.add_argument("--verdicts", type=Path, help="Computed verdicts JSON for A4")
    parser.add_argument("--advisory-style", action="store_true", help="Report A5 style hits as soft advisories instead of hard failures")
    parser.add_argument("--out", type=Path, required=True)
    args = parser.parse_args()
    paths = args.qmd or ([args.study / f"manuscript/{s}.qmd" for s in ("manuscript", "supplement")] if args.study else [])
    if not paths:
        parser.error("supply QMD paths or --study")
    try:
        result = audit(paths, args.rendered, read_json(args.verdicts) if args.verdicts else None, args.study)
        if args.advisory_style:
            moved = [x for x in result["hard_failures"] if x["check"] == "A5"]
            result["hard_failures"] = [x for x in result["hard_failures"] if x["check"] != "A5"]
            result["soft_findings"].extend(moved)
            result["pass"] = not result["hard_failures"]
        save_json(args.out, result)
    except (OSError, KeyError, ValueError) as exc:
        parser.exit(2, f"Prose audit failed: {exc}\n")
    print(f"{len(result['hard_failures'])} hard failures; {len(result['soft_findings'])} soft findings")
    return int(not result["pass"])


if __name__ == "__main__":
    raise SystemExit(main())
