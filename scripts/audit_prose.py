#!/usr/bin/env python3
"""Audit Quarto prose for Rubric 3 mechanical checks and report editorial advisories.

Supply the manuscript first, then optional supplements. A11 applies to the main
manuscript. --rendered adds HTML, DOCX or text for A4 and rendered-surface checks
without linting computed numbers. A4 associates literal labels with claim/check IDs
in text or headings.

Scope: mechanical prose, formatting, and label-consistency checks only. Passing this
audit does not verify semantic accuracy, unit comparability, baseline provenance, or
construct referents.
"""
import argparse
from collections import Counter
from html.parser import HTMLParser
from pathlib import Path
import re

from update_tasks import read_json, save_json

AUDIT_SCOPE = (
    "mechanical and structural prose dashboard only; "
    "zero advisories never certifies readability, absence of conceptual pipeline leaks, "
    "semantic accuracy, unit comparability, baseline provenance, or construct referents"
)

ADVISORY_PHRASES = """delve|crucial|crucially|landscape|tapestry|interplay|intricate|intricacies|nuanced|
sheds light|shed light|underscore|underscores|showcase|showcases|serves as|stands as|aligns with|
leverage|multifaceted|holistic|realm|navigate|a testament|paving the way|plays a key role|
plays a crucial role|plays a vital role|plays a pivotal role|valuable insights|it is important to note|
it should be noted|taken together|may potentially|might possibly|could potentially|could suggest|
appears to suggest|to some extent|somewhat|arguably|further research is needed|future research is needed|
should be interpreted with caution|warrants caution|it remains to be seen|the authors failed to|
flawed|questionable|careless|sloppy|fatal|debunk""".replace("\n", "").split("|")
PATTERNS = [
    re.compile(r"\b(?:" + "|".join(re.escape(s).replace(r"\ ", r"\s+") for s in ADVISORY_PHRASES) + r")\b", re.I),
    re.compile(r"(?:^|(?<=[.!?])\s+)(?:Importantly|Interestingly|Notably),", re.I | re.M),
    re.compile(r"\bboth\b[^.!?\n]*?\bmerits?\b", re.I),
    re.compile(r"\bnot only\b[^.!?\n]*?\bbut also\b", re.I),
]
PIPELINE_JARGON = [
    re.compile(r"\b(?:delivered[- ]basis|locked checks?|target table|draw gate|step\s+[1-7][a-f]\b|tier\s*[12]\b|repro_(?:anchor|recode)|anchor_mode|cell_logic)\b", re.I),
    re.compile(r"\bnative\s+(?:execution|run|rerun|code|script|fit|anchor|software)\b", re.I),
    re.compile(r"\b(?:script|code|reproduction|analysis|anchor|pipeline)\s+runners?\b|\brunner\s+(?:script|code|output|file|log)\b", re.I),
    re.compile(r"\b(?:check|comparison|core|separate|eligible|failed|unresolved|locked|registered)\s+(?:cells?|legs?)\b", re.I),
    re.compile(r"\b(?:convergence|divergence|pass|fail|locked|registered|diagnostic|primary)\s+gates?\b", re.I),
    re.compile(r"\b(?:analytical|decision|null|threat|evaluation|registered|locked)\s+frames?\b", re.I),
    re.compile(r"\bharmonised\s+(?:target|method|label|concordance|count|classification)s?\b", re.I),
    re.compile(r"\boriented\b", re.I),
    re.compile(r"\b(?:model|fit|rerun|specification|value|estimate|refit|original)\s+anchors?\b|\banchor\s+(?:model|fit|rerun|specification|value|estimate|refit|run|code|script)\b", re.I),
    re.compile(r"\b(?:synthetic executability|planning memos?|synthesising model|decision-bearing|verification layers?|half-estimate|clean-room|sample-flow bridge|rebuilt same-sample)\b", re.I),
    re.compile(r"\bour\s+runner\b", re.I),
]
MAIN_TABLE_ID = re.compile(r"\b(?:T[12]-\d{2}(?:-(?:S?C)\d+(?:-[A-Z])?)?|CAND-\d+|P?X-\d{2}|S?C\d+(?:-[A-Z])?|[BF]\d+)\b")
MAIN_TABLE_TAXONOMY = re.compile(
    r"(?:\b(?:outcome[- ]blind|prior[- ]informed|changed estimand|same[- ]estimand|"
    r"delivered[- ]basis)\b|\b(?:left|right)\s+est\.|"
    r"\bsensitivity\s*\((?:changed estimand|diagnostic)\)|"
    r"^(?:core(?:\s*[/;].*)?|sensitivity\s*\(.*\))$)",
    re.I,
)
RESULTS_HEADING = re.compile(r"^(?:\d+(?:\.\d+)*\.?\s+)?results\b", re.I)
ABSTRACT_HEADING = re.compile(r"^(?:\d+(?:\.\d+)*\.?\s+)?abstract\b", re.I)
INTRO_HEADING = re.compile(r"^(?:\d+(?:\.\d+)*\.?\s+)?introduction\b", re.I)
TOP_SECTION_HEADING = re.compile(
    r"^(?:(?:\d+\.?\s+)?(?:abstract|introduction|original study|methods|computational reproduction|"
    r"results|discussion|social impact|statements|references)\b|\d+\s+[A-Z])",
    re.I,
)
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
SNAKE_CASE = re.compile(r"\b[a-z][a-z0-9]*(?:_[a-z0-9]+)+\b")
BLANK_THRESHOLD = re.compile(r"\(\s*claimed\s*,\s*mod(?:erate)?\s*\)|\bclaimed\s*,\s*(?:mod|moderate)\s*\)", re.I)
DOUBLE_PERIOD = re.compile(r"(?<!\.)\.\.(?!\.)")
PROSE_REGEX_EXTRACT = re.compile(r"\b(?:regmatches|regexpr|gregexpr|str_extract(?:_all)?|re\.(?:search|findall|match))\b")
PROSE_FIELD_HINT = re.compile(r"\b(?:rationale|basis|judgements?|takeaway|finding|reason|notes?|comment|explanation|summary_text)\b", re.I)
STOPWORDS = frozenset({
    "a", "an", "and", "are", "as", "at", "be", "been", "being", "but", "by", "did", "do", "does",
    "for", "from", "had", "has", "have", "in", "into", "is", "it", "its", "of", "on", "or", "our",
    "that", "the", "their", "them", "there", "these", "they", "this", "those", "to", "was", "we",
    "were", "which", "while", "with", "would",
})
IMAGE_SUFFIXES = frozenset({".png", ".pdf", ".svg", ".jpg", ".jpeg"})


class HtmlStructureAudit(HTMLParser):
    """Inspect rendered HTML for abstract words, uncaptioned tables, and supplement table/prose health."""
    void = {"area", "base", "br", "col", "embed", "hr", "img", "input", "link", "meta", "param", "source", "track", "wbr"}

    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.stack = []
        self.abstract_depth = 0
        self.abstract_parts = []
        self.figure_stack = []   # list of dicts {"has_caption": bool}
        self.table_stack = []    # list of dicts {"has_caption": bool, "cells": []}
        self.current_cell = None
        self.in_code = 0
        self.p_stack = []        # list of dicts {"text": [], "bold": [], "in_note": bool}
        self.current_bold = None
        self.uncaptioned_tables = []
        self.table_cells = []    # (cell_text, has_code)
        self.main_table_cells = []
        self.main_exhibit_notes = []
        self.in_stop_section = False
        self.current_heading = None
        self.prose_paragraphs = []
        self.bold_in_prose = []

    def _hidden(self):
        return any(hidden for _, hidden in self.stack)

    def handle_starttag(self, tag, attrs):
        info = dict(attrs)
        classes = set(info.get("class", "").split())
        hidden = (tag in ("head", "script", "style", "nav", "noscript", "button")
                  or info.get("role") in ("navigation", "doc-backlink", "doc-noteref")
                  or info.get("aria-hidden") == "true" or "hidden" in info)
        if tag in ("h1", "h2") and not self._hidden():
            self.current_heading = []
        if tag == "section":
            if self.abstract_depth or info.get("id") == "abstract":
                self.abstract_depth += 1
        if tag == "figure" or (tag == "div" and ("quarto-float-tbl" in classes or "quarto-float" in classes)):
            self.figure_stack.append({"has_caption": False, "tag": tag})
        if tag in ("caption", "figcaption") and not self._hidden():
            if self.table_stack and tag == "caption":
                self.table_stack[-1]["has_caption"] = True
            if self.figure_stack:
                self.figure_stack[-1]["has_caption"] = True
        if tag == "table" and not self._hidden():
            self.table_stack.append({"has_caption": False, "cells": []})
        if tag in ("td", "th") and self.table_stack and not self._hidden():
            self.current_cell = {"parts": [], "has_code": False}
        if tag in ("code", "pre"):
            self.in_code += 1
            if self.current_cell is not None:
                self.current_cell["has_code"] = True
        if tag == "p" and not self.table_stack and not self._hidden():
            in_note = any("exhibit-note" in cls for _, cls in getattr(self, "_div_classes", []))
            self.p_stack.append({"parts": [], "bold": [], "in_note": in_note})
        if tag == "div":
            self._div_classes = getattr(self, "_div_classes", [])
            self._div_classes.append((tag, classes))
        if tag in ("strong", "b") and self.p_stack and not self.table_stack and not self._hidden():
            self.current_bold = []
        if tag not in self.void:
            self.stack.append((tag, hidden))

    def handle_endtag(self, tag):
        for i in range(len(self.stack) - 1, -1, -1):
            if self.stack[i][0] == tag:
                del self.stack[i:]
                break
        if tag in ("h1", "h2") and self.current_heading is not None:
            htxt = re.sub(r"\s+", " ", "".join(self.current_heading)).strip()
            if MAIN_STOP_SECTION.search(htxt):
                self.in_stop_section = True
            self.current_heading = None
        if tag == "section" and self.abstract_depth:
            self.abstract_depth -= 1
        if tag in ("code", "pre") and self.in_code:
            self.in_code -= 1
        if tag in ("td", "th") and self.current_cell is not None:
            txt = re.sub(r"\s+", " ", "".join(self.current_cell["parts"])).strip()
            if self.table_stack:
                self.table_stack[-1]["cells"].append(txt)
            self.table_cells.append((txt, self.current_cell["has_code"]))
            if not self.in_stop_section:
                self.main_table_cells.append((txt, self.current_cell["has_code"]))
            self.current_cell = None
        if tag == "table" and self.table_stack:
            tbl = self.table_stack.pop()
            parent_captioned = any(f["has_caption"] for f in self.figure_stack)
            if not tbl["has_caption"] and not parent_captioned:
                preview = " | ".join(c for c in tbl["cells"][:4] if c)
                self.uncaptioned_tables.append(preview or "(empty table)")
        if tag == "div" and getattr(self, "_div_classes", None):
            self._div_classes.pop()
        if self.figure_stack and self.figure_stack[-1]["tag"] == tag:
            self.figure_stack.pop()
        if tag in ("strong", "b") and self.current_bold is not None:
            btxt = re.sub(r"\s+", " ", "".join(self.current_bold)).strip()
            if self.p_stack and btxt:
                self.p_stack[-1]["bold"].append(btxt)
            self.current_bold = None
        if tag == "p" and self.p_stack:
            p = self.p_stack.pop()
            ptxt = re.sub(r"\s+", " ", "".join(p["parts"])).strip()
            if ptxt:
                self.prose_paragraphs.append(ptxt)
                if not self.in_stop_section and (p["in_note"] or re.match(r"^Note\.\s+", ptxt)):
                    self.main_exhibit_notes.append(ptxt)
                if not p["in_note"] and not re.match(r"^(?:Table|Figure)\s+S?\d+\b", ptxt):
                    for b in p["bold"]:
                        if len(WORD.findall(b)) >= 3 or len(b) >= 18:
                            if not re.match(r"^(?:Note\.|Table\s+S?\d+|Figure\s+S?\d+)", b, re.I):
                                self.bold_in_prose.append(b)

    def handle_data(self, data):
        if self._hidden():
            return
        if self.current_heading is not None:
            self.current_heading.append(data)
        if self.abstract_depth:
            self.abstract_parts.append(data)
        if self.current_cell is not None:
            self.current_cell["parts"].append(data)
        if self.p_stack and not self.in_code:
            self.p_stack[-1]["parts"].append(data)
        if self.current_bold is not None:
            self.current_bold.append(data)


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


def content_tokens(sentence):
    return {w.casefold() for w in WORD.findall(sentence) if len(w) > 2 and w.casefold() not in STOPWORDS}


def find_near_duplicates(sentences, threshold=0.75, min_words=15, min_shared=8):
    """Return pairs of distinct sentences with high content-word Jaccard overlap."""
    candidates = []
    for sent in sentences:
        if len(WORD.findall(sent)) < min_words:
            continue
        norm = re.sub(r"\s+", " ", sent.casefold()).strip()
        toks = content_tokens(sent)
        if len(toks) >= min_shared:
            candidates.append((norm, sent, toks))
    hits, seen_pairs = [], set()
    for i in range(len(candidates)):
        norm_a, sent_a, toks_a = candidates[i]
        for j in range(i + 1, len(candidates)):
            norm_b, sent_b, toks_b = candidates[j]
            if norm_a == norm_b:
                continue  # exact duplicates reported separately
            shared = len(toks_a & toks_b)
            if shared < min_shared:
                continue
            jac = shared / len(toks_a | toks_b)
            if jac >= threshold:
                key = tuple(sorted((norm_a[:80], norm_b[:80])))
                if key not in seen_pairs:
                    seen_pairs.add(key)
                    hits.append((jac, sent_a, sent_b))
    return hits


def literal_use(match, sentence):
    term = match.group().casefold()
    if term == "landscape":
        return bool(re.search(r"\b(?:rural|urban|physical|coastal|mountain|natural|forested|agricultural|in|to|as|wide|page)\s+$",
                              sentence[:match.start()], re.I) or
                    re.match(r"\s+(?:photograph|painting|image|orientation|page|pages|table|tables|layout|format)s?\b",
                             sentence[match.end():], re.I))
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


def check_prose_regex_scraping(code_text, path, flag, dest):
    """Advisory guard against regex-parsing numeric values out of prose fields in helpers or chunks."""
    lines = code_text.splitlines()
    for idx, line in enumerate(lines):
        if not PROSE_REGEX_EXTRACT.search(line):
            continue
        window = "\n".join(lines[max(0, idx - 2):min(len(lines), idx + 3)])
        if PROSE_FIELD_HINT.search(window):
            flag(dest, "A1", path,
                 f"possible regex extraction of numbers from prose field (line {idx + 1}): {line.strip()[:90]}")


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

    source_raw_texts = []
    claim_ids = [k for k, (group, _) in expected.items() if group == "claims"]
    for index, path in enumerate([*paths, *rendered]):
        is_source = index < len(paths)
        html_source = None
        if path.suffix.lower() in (".html", ".docx"):
            from verify_render import extract
            raw = extract(path)
            if path.suffix.lower() == ".html":
                html_source = path.read_text()
        else:
            raw = path.read_text()
        if is_source:
            source_raw_texts.append(raw)
            for fence in FENCE.finditer(raw):
                check_prose_regex_scraping(fence.group(0), path, flag, soft)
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
                protected_line = CODE_SPAN.sub(lambda m: m.group(0).replace(".", "\u0000"), line_text)
                for raw_sentence in re.split(r"(?<=[.!?])\s+", protected_line):
                    sentence = raw_sentence.replace("\u0000", ".")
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
                    # Editorial word/phrase advisories for Step 6A/6E editing passes (always soft).
                    unquoted = CODE_SPAN.sub("", sentence)
                    for pat in PATTERNS:
                        for m in pat.finditer(unquoted):
                            if not literal_use(m, unquoted):
                                flag(soft, "A5", path, f"advisory word/phrase: {m.group().strip()}")
                    for m in re.finditer(r"\b(?:inconclusive|mixed|failed to (?:replicate|reproduce)|casts? doubt|undermines?)\b", unquoted, re.I):
                        term = m.group().lower()
                        actual = expected.get(associated(m.start()), (None, None))[1]
                        ok = ((term == "inconclusive" and actual == "Indeterminate")
                              or (term == "mixed" and actual == "Indeterminate" and
                                  (len(hits) >= 2 or bool(re.search(r"\bwhereas\b|\bwhile\b|:", sentence))))
                              or (term.startswith(("cast", "undermine")) and actual == "Not supported"))
                        if not ok:
                            flag(soft, "A5", path, f"advisory evaluative term: {m.group()}")
                    for m in re.finditer(r"\brobust(?:ly)?\b", clean, re.I):
                        markup = " *“”‘’" + chr(34) + chr(39) + chr(96)
                        before = clean[:m.start()].rstrip(markup)
                        after = clean[m.end():].lstrip(markup)
                        label_use = (not after or after[0] in ".,;:|)]" or
                                     re.search(r"\b(?:is|was|remains|label(?:led)?|verdict|rated|classified as)\s*[:=]?\s*$",
                                               before, re.I) or
                                     re.match(r"^(?:to|against|across|under)\b", after, re.I))
                        if m.group() != "Robust" or not label_use:
                            flag(soft, "A5", path, f"advisory category-like word: {m.group()}")
                    if not is_table_line:
                        for m in re.finditer(r"\b(?:indeterminate|fragile)\b", unquoted):
                            if not (m.group() == "indeterminate" and hits):
                                flag(soft, "A5", path, f"category word used in prose: {m.group()}")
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
                if not 2200 <= main_words <= 4200:
                    flag(soft, "A9", path, f"{main_words} main-text words outside 3,000-3,800 target (soft band 2,200-4,200)")
                if prose_id_count > 15:
                    flag(soft, "A10", path, f"{prose_id_count} internal IDs in main prose; use plain names in main text/tables and keep IDs in Supplement A")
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
        else:
            is_main_rendered = bool(paths and path.stem == paths[0].stem)
            is_supp_rendered = bool((len(paths) > 1 and path.stem == paths[1].stem) or "supplement" in path.stem.lower())
            html_audit = None
            if html_source is not None:
                html_audit = HtmlStructureAudit()
                html_audit.feed(html_source)
                html_audit.close()
                for preview in html_audit.uncaptioned_tables:
                    flag(soft, "A10", path, f"uncaptioned/unnumbered table: {preview[:80]}")
                stale_assigned = [c for c, _ in html_audit.table_cells if re.search(r"\bAssigned\b", c)]
                if stale_assigned:
                    flag(soft, "A10", path, f"stale 'Assigned' status in {len(stale_assigned)} table cell(s): {stale_assigned[0][:80]}")
                for ptxt in html_audit.prose_paragraphs:
                    if DOUBLE_PERIOD.search(ptxt) and "http" not in ptxt:
                        flag(soft, "A10", path, f"doubled full stop in rendered prose: {ptxt[:85]}")
                    if BLANK_THRESHOLD.search(ptxt):
                        flag(soft, "A10", path, f"blank threshold placeholder in rendered text: {ptxt[:85]}")
                for ctxt, _ in html_audit.table_cells:
                    if BLANK_THRESHOLD.search(ctxt):
                        flag(soft, "A10", path, f"blank threshold placeholder in table cell: {ctxt[:85]}")
            if is_main_rendered:
                rendered_lines = []
                for line in raw.splitlines():
                    if MAIN_STOP_SECTION.match(line.strip()):
                        break
                    rendered_lines.append(line)
                rendered_main_text = "\n".join(rendered_lines)
                rendered_main_words = len(WORD.findall(rendered_main_text))
                rendered_main_ws_words = len(rendered_main_text.split())
                # Structural section breakdown and pre-Results share (whitespace words).
                section_ws = Counter()
                cur_sec = "Preamble"
                saw_results = False
                pre_results_ws = 0
                methods_repro_ws = 0
                for line in rendered_lines:
                    s = line.strip()
                    if not s:
                        continue
                    if len(s.split()) <= 14 and not re.search(r"[.!?]$", s) and TOP_SECTION_HEADING.match(s):
                        cur_sec = s
                        if RESULTS_HEADING.match(s):
                            saw_results = True
                        continue
                    wcnt = len(s.split())
                    section_ws[cur_sec] += wcnt
                    if not saw_results and cur_sec != "Preamble" and not ABSTRACT_HEADING.match(cur_sec):
                        pre_results_ws += wcnt
                        if not INTRO_HEADING.match(cur_sec):
                            methods_repro_ws += wcnt
                for m in PRIME_POSSESSIVE.finditer(rendered_main_text):
                    flag(soft, "A10", path, f"prime character in digit possessive: {m.group()!r}")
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
                prose_main_text = "\n".join(prose_main_lines)
                # Pipeline jargon advisories on rendered main prose.
                jargon_hits = []
                for pat in PIPELINE_JARGON:
                    for m in pat.finditer(prose_main_text):
                        jargon_hits.append(m.group().strip())
                if jargon_hits:
                    top_jargon = ", ".join(f"{k} ({v}x)" for k, v in Counter(j.lower() for j in jargon_hits).most_common(10))
                    flag(soft, "A5", path, f"pipeline jargon in rendered main prose: {top_jargon}")
                # Main-text table ID, taxonomy, and exhibit-note checks (HTML only).
                table_id_hits, table_tax_hits, long_notes = [], [], []
                if html_audit is not None:
                    for ctxt, _ in html_audit.main_table_cells:
                        table_id_hits.extend(MAIN_TABLE_ID.findall(ctxt))
                        table_tax_hits.extend(m.group().strip() for m in MAIN_TABLE_TAXONOMY.finditer(ctxt))
                    if table_id_hits:
                        top_ids = ", ".join(f"{k} ({v}x)" for k, v in Counter(table_id_hits).most_common(8))
                        flag(soft, "A10", path, f"internal IDs in main-text tables ({len(table_id_hits)}): {top_ids}")
                    if table_tax_hits:
                        top_tax = ", ".join(f"{k} ({v}x)" for k, v in Counter(t.lower() for t in table_tax_hits).most_common(8))
                        flag(soft, "A10", path, f"pipeline taxonomy labels in main-text tables ({len(table_tax_hits)}): {top_tax}")
                    for ntxt in html_audit.main_exhibit_notes:
                        nw = len(ntxt.split())
                        if nw > 80:
                            long_notes.append({"words": nw, "snippet": ntxt[:80]})
                            flag(soft, "A10", path, f"exhibit note too long ({nw} words; target <= 80): {ntxt[:80]}...")
                # Exact and near-duplicate sentences.
                prose_sents = split_prose_sentences(prose_main_text)
                seen_sents = Counter()
                for sent in prose_sents:
                    if len(WORD.findall(sent)) >= 12:
                        norm = re.sub(r"\s+", " ", sent.casefold()).strip()
                        seen_sents[norm] += 1
                for dup, cnt in sorted(seen_sents.items()):
                    if cnt >= 2:
                        flag(soft, "A10", path, f"duplicate sentence ({cnt}x) in main prose: {dup[:100]}")
                for jac, sent_a, sent_b in find_near_duplicates(prose_sents):
                    flag(soft, "A10", path, f"near-duplicate sentences ({jac:.0%} overlap): {sent_a[:65]} ... / {sent_b[:65]} ...")
                # Local paragraph empirical numeric density and paragraph length.
                para_density, long_paras = [], []
                max_para_ws = 0
                abs_norm = ""
                if html_audit is not None:
                    abs_raw = re.sub(r"\s+", " ", "".join(html_audit.abstract_parts)).strip()
                    abs_norm = re.sub(r"^Abstract\b\s*", "", abs_raw, flags=re.I).strip()
                for pblock in re.split(r"\n\s*\n", prose_main_text):
                    pline = re.sub(r"\s+", " ", pblock).strip()
                    pwords = len(WORD.findall(pline))
                    pws = len(pline.split())
                    is_abstract_para = bool(abs_norm and pline == abs_norm)
                    if not is_abstract_para and pws > max_para_ws:
                        max_para_ws = pws
                    if pws > 175 and not is_abstract_para and not re.match(r"^(?:Note\.|Abstract\b)", pline):
                        long_paras.append({"words": pws, "snippet": pline[:85]})
                        flag(soft, "A10", path, f"long prose paragraph ({pws} words; target <= 175): {pline[:85]}...")
                    if pwords < 25:
                        continue
                    stripped_struct = re.sub(
                        r"\b(?:tables?|figures?|sections?|stud(?:y|ies)|tiers?|steps?)\s+[A-Z]?\d+(?:[.–-]\d+)*[a-z]?\b"
                        r"|(?<![\d.])(?:19|20)\d{2}\b|\b(?:90|95|99)\s*%|\b(?:pp?\.|pages?)\s*\d+(?:[.–,-]\s?\d+)*\b",
                        "", pline, flags=re.I)
                    pnums = len(NUM.findall(stripped_struct))
                    rate100 = round(100.0 * pnums / pwords, 1)
                    para_density.append({"numbers": pnums, "words": pwords, "per_100_words": rate100, "snippet": pline[:90]})
                    if pnums >= 11 and rate100 >= 11.0:
                        flag(soft, "A10", path, f"dense numeric paragraph ({pnums} empirical numbers in {pwords} words): {pline[:85]}...")
                para_density.sort(key=lambda r: (r["numbers"], r["per_100_words"]), reverse=True)
                metrics_entry = {
                    "rendered_main_words": rendered_main_words,
                    "rendered_main_whitespace_words": rendered_main_ws_words,
                    "section_whitespace_words": dict(section_ws),
                    "max_paragraph_words": max_para_ws,
                    "paragraphs_over_175": len(long_paras),
                }
                if saw_results and rendered_main_ws_words > 0:
                    pre_pct = round(100.0 * pre_results_ws / rendered_main_ws_words, 1)
                    metrics_entry["pre_results_whitespace_words"] = pre_results_ws
                    metrics_entry["methods_and_repro_whitespace_words"] = methods_repro_ws
                    metrics_entry["pre_results_share_pct"] = pre_pct
                    if methods_repro_ws > 1000 or (rendered_main_ws_words >= 1500 and pre_pct > 38.0):
                        flag(soft, "A9", path, f"heavy pre-Results wall (Methods + Computational Reproduction = {methods_repro_ws} words, target <= 1,000; total before Results = {pre_results_ws} words, {pre_pct}%)")
                if html_audit is not None:
                    metrics_entry["main_table_internal_ids"] = len(table_id_hits)
                    metrics_entry["main_table_taxonomy_hits"] = len(table_tax_hits)
                    metrics_entry["long_exhibit_notes"] = len(long_notes)
                if para_density:
                    metrics_entry["top_numeric_paragraphs"] = para_density[:5]
                if html_audit is not None:
                    abs_text = re.sub(r"\s+", " ", "".join(html_audit.abstract_parts)).strip()
                    abs_body = re.sub(r"^Abstract\b\s*", "", abs_text, flags=re.I)
                    abs_words = len(abs_body.split()) if abs_body else 0
                    if abs_words:
                        metrics_entry["rendered_abstract_words"] = abs_words
                        if abs_words > 230 or abs_words < 130:
                            flag(soft, "A9", path, f"rendered abstract is {abs_words} words (Style D target 160-210; envelope 140-230)")
                if len(prose_sents) >= 15:
                    lengths = [len(WORD.findall(s)) for s in prose_sents]
                    mean_sw = round(sum(lengths) / len(lengths), 1)
                    pct_35 = round(100.0 * sum(n > 35 for n in lengths) / len(lengths), 1)
                    multi_paren = sum(len(PAREN_GROUP.findall(s)) >= 3 for s in prose_sents)
                    metrics_entry.update({
                        "prose_sentences": len(prose_sents),
                        "mean_sentence_words": mean_sw,
                        "pct_sentences_over_35": pct_35,
                        "multi_paren_sentences": multi_paren,
                    })
                    if mean_sw > 24.0:
                        flag(soft, "A10", path, f"high mean sentence length ({mean_sw} words; target <= 24)")
                    if pct_35 > 12.0:
                        flag(soft, "A10", path, f"too many long sentences ({pct_35}% over 35 words; target <= 12%)")
                    if multi_paren > 10:
                        flag(soft, "A10", path, f"dense parentheticals: {multi_paren} sentences contain 3+ parentheticals (target <= 10)")
                metrics[shown(path)] = metrics_entry
                if not 2200 <= rendered_main_ws_words <= 4200:
                    flag(soft, "A9", path, f"{rendered_main_ws_words} rendered main-text whitespace words (including tables) outside 3,000-3,800 target (soft band 2,200-4,200)")
            elif is_supp_rendered and html_audit is not None:
                snake_tokens = sorted({
                    m.group()
                    for ctxt, has_code in html_audit.table_cells if not has_code
                    for m in SNAKE_CASE.finditer(ctxt)
                    if not re.search(r"[/\\]|\.(?:json|csv|ya?ml|qmd|md|py|r|sh|txt)\b", ctxt, re.I)
                })
                if snake_tokens:
                    sample = ", ".join(snake_tokens[:8])
                    extra = f" (+{len(snake_tokens) - 8} more)" if len(snake_tokens) > 8 else ""
                    flag(soft, "A10", path, f"snake_case tokens in rendered supplement tables ({len(snake_tokens)}): {sample}{extra}")
                if html_audit.bold_in_prose:
                    sample = "; ".join(html_audit.bold_in_prose[:4])
                    flag(soft, "A10", path, f"bold phrases inside running supplement prose ({len(html_audit.bold_in_prose)}): {sample[:100]}")
                metrics[shown(path)] = {
                    "rendered_words": len(WORD.findall(raw)),
                    "uncaptioned_tables": len(html_audit.uncaptioned_tables),
                    "snake_case_table_tokens": len(snake_tokens),
                    "bold_in_prose": len(html_audit.bold_in_prose),
                }

    if base is not None:
        setup_r = base / "manuscript/setup.R"
        if setup_r.is_file():
            setup_text = setup_r.read_text()
            source_raw_texts.append(setup_text)
            check_prose_regex_scraping(setup_text, setup_r, flag, soft)
        fig_dir = base / "manuscript/figures"
        if fig_dir.is_dir():
            combined_src = "\n".join(source_raw_texts)
            for fig in sorted(fig_dir.iterdir()):
                if fig.is_file() and fig.suffix.lower() in IMAGE_SUFFIXES and fig.name not in combined_src:
                    flag(soft, "A10", fig, f"unreferenced figure file in manuscript/figures/: {fig.name}")

    return {"pass": not hard, "scope": AUDIT_SCOPE, "hard_failures": hard, "soft_findings": soft, "metrics": metrics}


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("qmd", nargs="*", type=Path)
    parser.add_argument("--study", type=Path, help="Defaults to both manuscript QMD files in study")
    parser.add_argument("--rendered", action="append", default=[], type=Path)
    parser.add_argument("--verdicts", type=Path, help="Computed verdicts JSON for A4")
    parser.add_argument("--advisory-style", action="store_true",
                        help="Accepted for compatibility (A5 word/phrase flags are always reported as soft advisories)")
    parser.add_argument("--out", type=Path, required=True)
    args = parser.parse_args()
    paths = args.qmd or ([args.study / f"manuscript/{s}.qmd" for s in ("manuscript", "supplement")] if args.study else [])
    if not paths:
        parser.error("supply QMD paths or --study")
    try:
        result = audit(paths, args.rendered, read_json(args.verdicts) if args.verdicts else None, args.study)
        save_json(args.out, result)
    except (OSError, KeyError, ValueError) as exc:
        parser.exit(2, f"Prose audit failed: {exc}\n")
    print(f"{len(result['hard_failures'])} hard failures; {len(result['soft_findings'])} soft findings")
    return int(not result["pass"])


if __name__ == "__main__":
    raise SystemExit(main())
