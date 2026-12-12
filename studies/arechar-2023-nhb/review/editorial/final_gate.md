# Final Gate (Stage 6F): diff-scoped regression check of 6C → 6E

**Outcome: four sentence-level regressions introduced by 6E need one targeted fix.** No number, exhibit, verdict, or table is wrong; no page is clipped or broken. Two of the four sit at the canonical home of a Protected Distinction (`#5`, `#6`), one garbles the scoping sentence that `#13` protects, and one reverses input and output in the Table S2 note. All four are prose-only edits that need no new computation.

Scope inspected: `git diff 5017f36 0be3fe2` for `manuscript/manuscript.qmd`, `supplement.qmd`, `setup.R` and `_quarto.yml`; `round2_editorial.md` and `round2_disposition.md`; all 15 Protected Distinctions against the post-6E rendered PDFs; `results/prose_audit.json` and `results/verdicts.json`; and rasters of every changed page (manuscript pp. 1–14; supplement pp. S1–S15, S17, S19, S28–S29) at 100 dpi in the session scratch directory under `/tmp`, removed afterwards. Rendered-output hashes match `results/render_receipt.json`.

## Items for the micro-fix

### 1. Registered fail criterion misstated (`#5` canonical home)

- **Location:** `manuscript/manuscript.qmd` line 55, §2.2 paragraph 3 (rendered p. 3). Sentence added in 6E.
- **Quote:** "A comparison fails only if its interval lies wholly on the wrong side or excludes the benchmark."
- **Problem:** The registered rule (`rubrics/verdict_calibration.md`; Supplement Section A: `does_not_hold` if `u < 0`, or `l ≤ 0 ≤ u < δ`) requires the interval to cross the null *and* fall short of the benchmark. Without that condition, the sentence labels as failed an interval that excludes the null with an estimate below the benchmark, which the registered rule labels `weakened_smaller`, and it contradicts Supplement Section A. No reported comparison carries either label, so no result changes.
- **Fix:** "A comparison fails only if its interval lies wholly on the wrong side of the null, or crosses the null without reaching the benchmark."

### 2. `CR.dta` caveat narrowed to row order (`#6` canonical home)

- **Location:** `manuscript/manuscript.qmd` line 75, §3 paragraph 3 (rendered p. 4).
- **Quote:** "replaced here by corresponding `CR.csv` fields whose exact match to the unreleased file's row order cannot be verified"
- **Problem:** 6C read "unreleased `CR.dta` contents and row order cannot be independently verified", and `#6` protects "exact contents/row order". Dropping "contents" implies the field contents were verified and only the ordering was not. Table S6 still states "contents/row order unverifiable", so main text and supplement now differ.
- **Fix:** "replaced here by corresponding `CR.csv` fields; the unreleased file's contents and row order cannot be verified."

### 3. Limitation turned into a premise in the Discussion synthesis (`#13` canonical home)

- **Location:** `manuscript/manuscript.qmd` line 192, §5 paragraph 1, last sentence (rendered p. 12).
- **Quote:** "Because all checks reuse one experiment rather than providing independent replication, they show that pooled averages are not artefacts of omitted ratio variance, shared headlines, pre-task inattention, or partial ratings."
- **Problem:** Reusing one experiment is not the reason the checks show this; it is the limit on what they show. 6C had the limit as a concession ("while reusing one experiment rather than providing independent replication"). The 6E rewrite keeps the words but loses the restriction.
- **Fix:** "Because all checks reuse one experiment, they show only that pooled averages are not artefacts of omitted ratio variance, shared headlines, pre-task inattention, or partial ratings; they do not provide independent replication."

### 4. Table S2 note reverses the verdict engine's input and output

- **Location:** `manuscript/supplement.qmd` line 60, Table S2 note, last sentence (rendered p. S3).
- **Quote:** "Formal verdicts are computed deterministically by `scripts/verdict_engine.py` from `results/verdicts.json`."
- **Problem:** `results/verdicts.json` is the file the engine writes, from saved check results and `review/judgements.json`. 6C read "from saved JSON results".
- **Fix:** "Formal verdicts are computed deterministically by `scripts/verdict_engine.py` from saved JSON results and stored in `results/verdicts.json`."

## What passed

**1. Protected Distinctions.** `#1`–`#4`, `#7`–`#12`, `#14` and `#15` are intact at their canonical homes, with no inversion and nothing pushed into the Abstract. `#5`, `#6` and `#13` keep every listed element except as noted in items 1–3.

- `#1`: the Abstract carries every listed distinction in plain words (up to 20 of 45 headlines; "of Sharing baseline" on both 15.5% and 7.1%; intervention-only ratio error and reweighting; 79 of 81 with zero diagnostic failures; two of four every-country predictors; 14 negative estimates against 5 intervals; 13 panels against all on the fixed bank). It adds no width-rule, tie-credit or variance-mechanism detail from `#5`, `#7`–`#9`.
- `#3`: the Sharing-control counts in §2.1 and the Table 2 note (8,631 raters; 170,511 ratings) are bound to results, agree with Table S9 (8,672 screened in less 41 with zero ratings), and are unchanged from the 6C render. The 8,487 / 167,561 printed in `round1_disposition.md` never appeared in either render.
- `#8`: "equally defensible" became "Our checks treat those choices as defensible and ask a stronger inferential question". This moves the adjective from our checks to the authors' choices, but it matches the frozen positions for choices `B3` and `B4` (both "Equally defensible") and keeps the no-author-error reading.
- `#7`: "illustrative" was dropped from the 14- and 15-country crossings in §4.1; "retrospective", "first observed crossings", the straddling intervals and "neither establishes a minimum crowd size" remain.

**2. Diff regressions and mechanical breaks.** Apart from items 1–4, none found.

- Ratings in Table 4 match `results/verdicts.json` for all nine claims, as do the cell counts (61/64, 15/16, 5/16 with 11 unresolved, 13/16; 76 of 80 in the Abstract and §4.2).
- The Table 2 / Table 3 split maps each column to the same result fields as former Table 2; values agree with §4.3, §4.4, Table 4 and Table S8. Half-rerun benchmark values in §2.2 (0.008; 0.017–0.025; 0.086; 0.038) follow from the Table 2–3 rerun estimates.
- New §4.5 baselines (*r* = 0.762, 0.908) match `results/tier1/T1-06.json` and Table S8.
- Table numbering and cross-references are consistent after the split (Tables 1–4, Figures 1–2; Table 4 note cites "Tables 2–3"; Figure 2 note cites Table 3). The supplement cites no main-text table numbers. All 4 main and 18 supplement tables are numbered and captioned; no unresolved references or template residue in PDF or HTML.
- Titles agree across manuscript, supplement and `codecheck.yml`; "Guarantees" is gone from all three.
- Abstract is 210 rendered words and keeps the Style D sequence (original claim attributed to the abstract; reproduction and error scope; core update; unresolved items; closing calibration). `prose_audit.json` passes with 0 hard failures and the two expected `A10` advisories from the Table 4 note.
- Table S2's rebuilt column matches `verdicts.json` leg labels row by row, with `†`/`‡` markers and "0 failed" on every row.

**3. Visual sanity.** No clipped, overlapping or broken exhibit on any changed page. Tables 1–4 each sit unbroken with their notes on one page (pp. 4, 9, 10, 11). Figure 2 fills its landscape page (p. 8) with legible labels. Figure S1's two-line legend is fully inside the plot area (p. S13), and its open and filled circles match the stated counts (9 of 16 Prompt and 1 of 16 Tips delta-method intervals exclude zero). Table S17 breaks cleanly across pp. S28–S29 with a repeated header.

## Non-blocking notes (not counted)

- The benchmark is "half-rerun benchmark" in the main text and Table S2 note but still "half-baseline benchmark" in Supplement Section A and "half-baseline margin" in the Table S8 note. Renaming the two supplement mentions in the same pass would align them.
- Manuscript p. 7 is about three-quarters blank before the landscape Figure 2 page, and p. 3 about one-third blank before Table 1. This is whitespace from unbreakable exhibits, not a break.

GATE: MICRO-FIX (4 items)
