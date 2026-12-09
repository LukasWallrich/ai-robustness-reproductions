# Rubric 3: Style and Editorial Review (v1.0)

## 1. Abstract

150–250 words, for a reader who opens nothing else:

1. What the original study tested, in whom, and what it concluded (attributing each claim to its actual location — e.g., original abstract vs. results — without conflating them).
2. Briefly what we did (computational rerun, independent recode, locked robustness checks).
3. The result most likely to change what that reader believes, with its estimate and interval in the study's units (stating each headline estimate once rather than repeating it across clauses).
4. The other focal findings, strongest first.
5. The one uncertainty that could change the main conclusion, plus one concise clause on computational reproduction naming a non-reproducing block only if it bears on a claim.

Reproduction counts, formal verdict category labels, registration details and check IDs stay out of the abstract. Keep software names out of the abstract unless a software bug is itself a core finding, in which case name the package once in plain terms and mark whether it was discovered after registration.

## 2. Prose

1. British English throughout (including table headers and captions: *standardised*, *normalised*), APA 7, first person plural, active voice, and a neutral matter-of-fact tone (no patronising editorial praise such as *"deserves credit"* or *"candidly noted"*). Papers are **AI-authored by the agent team** with a concise AI Authorship & CRediT statement in main-text Statements referring to the full model-by-role CRediT table in Supplement Section F, alongside a clear statement of human oversight/sponsorship.
2. Each paragraph opens by stating what it establishes.
3. Order by how much a result should change belief, not by check number.
4. Every comparison carries its estimates or intervals, using one consistent sign convention across abstract, prose, tables and figures. Never use the internal shorthand *"oriented"* in human-facing prose; report natural signs wherever possible, or write plainly *"multiplied by −1 where a negative association was predicted"*.
5. **Formal verdict categories stay in Supplement A, not ordinary prose.** `Robust`, `Qualified`, `Fragile`, `Not supported`, `Indeterminate` and `Untested` are mechanical classification categories reserved for the Supplement A scorecard. Never use `indeterminate`, `fragile` or `robust` loosely as ordinary adjectives or nouns in prose, and do not anchor the main Results on a mechanical verdict table. In running text, describe the concrete empirical result directly — what held, what shifted, by how much, and why. Put the full six-tier decision algorithm (and distinctions such as `weakened_uncertain` vs. `does_not_hold`) in Supplement A.
6. **No internal IDs or unexplained jargon in prose or headings.** Refer to focal claims, checks and choices in plain English in section headings and running prose; keep internal IDs (`C1-A`, `T1-01`, `B3`, `X-01`, `F1`, `SC2`) in tables and supplement cross-references. Use **"registered checks"** / **"pre-registered analysis plan"** (registered via a timestamped GitHub release before unsealing the data) instead of opaque internal terms like *"locked checks"*, *"anchor"*, *"Tier 1"*, *"cells"*, *"legs"*, or *"draw gate"*. Whenever any statistical test or diagnostic is introduced (such as *joint significance*, *floor effects*, or *bias-corrected vs. percentile intervals*), briefly state in plain English **what it checks and why it matters for the substantive conclusion**. Keep raw study file paths, item variable codes and code-font formatting off ordinary numbers in main prose.
7. **Distinguish printed-precision agreement from tolerance agreement, and assess author-code correctness.** Never describe MCSE-toleranced `Exact` concordance matches as *"exactly as printed"*; distinguish values matching at printed precision (`repro_exact_printed()`) from values falling within rounding plus Monte Carlo tolerance (`repro_count("Exact")`). In Computational Reproduction, report separately: (a) runtime/dependency bit-rot, (b) third-party software bugs, and (c) whether the original authors' own code faithfully implemented their stated data cleaning, scoring, exclusions and models.
8. At most one qualification per claim in the main text; details go in the supplement. State a point once, where it belongs — do not re-narrate the same results across Introduction, Results, tables and Discussion, and never repeat a sentence verbatim across sections. If cited page locators refer to an accepted manuscript or preprint whose pagination differs from the published journal range, state that once at first use (in a brief note). Do not exile a high-consequence software-bug discovery to a bureaucratic appendix heading: explain the mechanism once clearly before referencing bug-corrected results, and note upstream fix status from an authoritative release note or issue tracker when verifiable (logged in `review/reference_check.json`).
9. No bullet lists in Introduction, Results or Discussion. No summarising paragraph endings, rhetorical triplets or "not only … but also". At most one em dash per 1,000 words. Write concise, breathable sentences (target mean ≤ 26 words, ≤ 25% over 35 words, and at most one numeric parenthetical per sentence where a table carries the numbers) rather than compressing every detail into dense 40-word chains. Keep table and figure captions concise (≤ 65 words; move detailed notes to prose or the supplement).
10. Every empirical number and every phrase that depends on a fit, gate or fallback comes from saved output through the helpers.
11. **Length, exhibits and main-vs-supplement balance.** Target roughly 3,500–4,800 main-text words **including main-text tables** (excluding Statements and References). This is a pipeline target, not a journal limit. Follow **APA 7 exhibit formatting** across all outputs: place **both figure titles and table titles above the exhibit** (**Figure X** / **Table X** in bold on line 1, *italicised short title* on line 2, visually distinct from body prose), and place explanatory legends, abbreviations and notes in a concise `::: {.exhibit-note}` `*Note.* ...` block beneath the exhibit. In Methods, include a clean **Table 1 of Registered Checks and Their Justification** (`tbl_registered_checks()`: plain check name, assumption/threat tested, justification, core vs. sensitivity). Open Results directly with **Figure 1** (one enlarged, legible headline figure generated from saved JSON) and plain-language findings, supported by a concise results table where helpful. Move the mechanical formal-rating scorecard (`tbl_summary()`), overlapping target-count fractions, verbose specification specs (item codes, recoding formulas), verbatim claim and choice ledgers (always pairing each contested choice with its articulated alternative), revealed memo authorship (`tbl_origin()` in Supplement Section E), the combined AI roles and CRediT table (`tbl_models()`, plus `tbl_packages()` in Supplement Section F), full operational transformation formulas and secondary/contrast panels to Supplement A–F. Avoid padding Supplement A with a redundant verbose prose glossary when plain English is already used in prose and labels are defined inline. Introduce AI authorship plainly in Methods on first mention, keep the main-text AI Authorship & CRediT statement brief (2–3 sentences referring to Supplement Section F), and in **Social Impact and Responsibility**, reflect on both the target study's claims *and* the social impact and risks of this AI-authored reproduction itself.
12. **Close minor analytical gaps rather than caveating around them.** When a diagnostic or review finding reveals a small, self-contained analytical gap (such as missing uncertainty on a reported estimate or a straightforward follow-up check), compute it via Step 4A → 4B rather than leaving an avoidable caveat in prose.

`scripts/audit_prose.py --advisory-style` lists stock phrases, stacked hedges, category-word leakage, ID density, rendered word count, sentence compression, caption length, duplicate sentences and editorial advisories; judge each in context.

## 3. HARD and SOFT

Step 6 runs **sequentially** with problem-focused (non-prescriptive) reviews and a final regression gate:
1. **6A Accuracy & Spine Audit** (Astra, writing `review/editorial/round1_review.md`) → **6B Accuracy Revision** (Neon, resolving all accuracy/spine findings into `review/editorial/round1_disposition.md` and re-rendering all six outputs including `manuscript_with_supplement.pdf`).
2. **6C Editorial, Parsimony & Reader-Experience Review** (Fable, reading the accuracy-final rendered PDFs and writing `review/editorial/round2_editorial.md`) → **6D Editorial Polish & Release Package** (Neon, resolving all editorial findings into `review/editorial/round2_disposition.md` without introducing accuracy regressions, visually verifying every PDF page, and completing the release package).
3. **6E Final Style & Accuracy Regression Gate** (Fable, read-only check of the post-6D rendered PDFs writing `review/editorial/final_gate.md`, ending with `GATE: PASS` or `GATE: MICRO-FIX (<n> items)`). Triggers at most one targeted 6D micro-fix only for genuine newly introduced regressions, garbled prose or accuracy slips.

**Problem-focused, non-prescriptive reviews:** Reviewers in 6A and 6C diagnose the **exact defect, evidence, and scientific/editorial goal**, rather than writing rigid sentence-level patch scripts that force the reviser to stitch awkward prose together. Supply exact replacement wording only where a specific number, formula, technical definition or citation is wrong.

A finding is **HARD** if, left alone, a reader would believe something the evidence does not support, miss something it does, or have to wade through a compressed pipeline ledger to extract the science:
- **Accuracy & spine (6A):** a wrong number, sign, label or status; describing MCSE-toleranced matches as *"exactly as printed"*; a claim or title stronger or weaker than the registered rules license (including phrasing an uncertain interval as absence); an abstract that hides the consequential result or uncertainty or misattributes a claim's source; misattribution to the original authors or unexplained manuscript-vs-journal page numbers; missing substantive author-code correctness assessment; a required analysis missing or presented as optional; missing operational details in the supplement needed to reconcile reported intervals or transformations; a missing required statement (including AI authorship and model-specific CRediT).
- **Editorial & parsimony (6C):** formal verdict categories (`Indeterminate`, `Fragile`, `Robust`, etc.) used loosely as ordinary prose words or cluttering main text instead of Supplement A; internal IDs (`C1`, `T1-01`, `B1`, `X-01`, `F1`) in section headings or repeatedly hijacking prose, or unexplained statistical/pipeline jargon (*"locked checks"*, *"oriented"*, unexplained *"joint significance"*); rendered main text (including tables, excluding Statements and References) bloated beyond ~5,500 words, or compressed into dense 30+-word multi-parenthetical sentences, >65-word captions, or repeated multi-section narration; checks or diagnostics reported without stating why they matter; headline findings or a software-bug discovery buried or forward-referenced before being explained; silent sign-convention flips, prose contradicting reported numbers, or category-slip headings; typographic/visual defects (`\d′s` prime apostrophes, clipped/cramped exhibits, mixed UK/US spelling); Social Impact & Responsibility failing to reflect on this reproduction article itself.

Everything else is **SOFT**. Each HARD finding quotes the passage, explains the problem and evidence, and states the goal of the fix.

One accuracy cycle (`6A → 6B`), one editorial cycle (`6C → 6D`), and one lightweight final gate (`6E`, with at most one micro-fix if needed). The reviser may reject a finding with evidence. Only a dispute about a focal conclusion goes further (to the coordinator, who asks a fresh Opus delegate to apply the registered text). A finding that needs new analysis goes to Step 4A, then 4B, then back.

## 4. Checklist

Automated (`verify_render.py`, `audit_prose.py`):

| ID | Hard | Criterion |
|---|---|---|
| A1 | Yes | No hand-typed empirical digits in prose (structural numbers allowed; `<!-- allow-num: 1–7 -->` for a design constant on that line) |
| A2 | Yes | Every quoted original value resolves in `intake/original_values.yaml` (the helpers stop otherwise) |
| A3 | Yes | All six outputs render (including merged `manuscript_with_supplement.pdf`) with the pinned library, no evaluation leak, unresolved citation, cross-reference or PDF prime-apostrophe defect (`\d′s`), and equal numbers in HTML and DOCX |
| A4 | Yes | Labels in tables and prose match `results/verdicts.json` |
| A11 | Yes | Required statements present, sign-off placeholders for author-only fields, no other placeholder left |
| A5, A9, A10 | No | Stock phrases, lowercase category words (`robust`, `fragile`, `indeterminate`), rendered length including tables, sentence compression, caption length, duplicate sentences, category words in main prose, IDs in headings/prose, mixed UK/US spelling, raw paths, code-font numbers, lists, openings and em dashes |

Judged:

| ID | Owner | Hard | Criterion |
|---|---|---|---|
| M1 | Astra, 6A | Yes | Each focal claim gets its strongest supported sentence, with construct scope and live uncertainty; the summary table says what was tested |
| M2 | Astra, 6A | Yes | Hedges have sources; shifts of estimate and of criterion are separated; MCSE-toleranced matches are not called *"exactly as printed"* |
| M3 | Astra, 6A | Yes | No invented caveat after a claim that held |
| M4 | Astra, 6A | Yes | Sentences about tables, figures and fit status match saved output; supplement specifies operational details needed to reconcile reported intervals and transformations |
| M5 | Astra, 6A | Yes | Disagreements are fair, credit authors' caveats without patronising praise, attribute claims to the exact original section/edition and count a shared choice once |
| M6 | Astra, 6A | Yes | Tier 2 findings are marked retrospective and never rewrite a label |
| M7 | Astra, 6A | Yes | Methods prose matches the plan and the design. The code itself was audited in 4B |
| M8 | Fable, 6C | Yes | Concrete empirical prose (formal verdict categories kept in tables and briefly explained, never ordinary prose words); concise breathable sentences (not compressed multi-parenthetical chains); no duplicate narration or forward-referenced bugs; plain headings; single sign convention |
| M9 | Fable, 6C | Yes | Clean main-vs-supplement division (~3,500–4,800 rendered main words including tables; concise captions ≤ 65 words; enlarged uncluttered main figure; no protocol machinery in main text); every section of the supplement cited |
| M10 | Neon, 4B | Yes | Executed specifications match the plan; shared assumptions, sample changes and cross-check failure modes recorded |
| M11 | Astra, 6A | Yes | From the abstract alone a reader recovers the comparison, what was done, the consequential update and the consequential uncertainty |
| M12 | Neon, 5; checked 6A | Yes | Every reference verified against an authoritative record (`review/reference_check.json`); an unverified DOI is omitted |
| M13 | Neon, 5; checked 6A | Yes | Warnings, fallbacks and exclusions reported accurately |
