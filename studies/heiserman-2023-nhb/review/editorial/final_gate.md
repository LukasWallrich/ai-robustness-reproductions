# Final regression gate (Step 6F, recheck after the micro-fix)

**Outcome.** The earlier blocking item M1 (Abstract, final sentence) is resolved. One blocking item remains (R1): the Supplement Section F sentence that introduces Table S21 says the final gate (`6F`) is listed as scheduled, while the table rendered alongside the micro-fix lists it as completed. Everything else passes. All eighteen Protected Distinctions are intact at their canonical homes, no number or label regressed between the post-6C commit (`891d4b0`) and the current commit (`7385cfa`), and every changed page of the rendered PDFs is visually clean.

Page numbers refer to `manuscript/rendered/manuscript_with_supplement.pdf` (main text pp. 1–13, supplement pp. S1–S19). `#k` refers to the Protected Distinctions in `review/editorial/round1_disposition.md`, read with the two corrections recorded under S19 in `round2_disposition.md` (46 outcome-blind findings; disadvantaged control-slope interval [−0.25, 0.01]).

## 1. Abstract: what one reading gives

The abstract changed, so I read `review/editorial/abstract.txt` before any edit log.

**Main finding, in my words.** Workers in five online experiments were told either that a neutral manager would give a bonus to the top performer, or that a biased manager favoured one colour group and could override performance. Both groups under the biased manager put in less effort than the neutral group, and the disfavoured group put in less than the favoured group. An R translation of the authors' Stata script and workbook recovered these directions, and the three pooled effort differences held up in preregistered reanalyses.

**Its limit, in my words.** Comparisons with the neutral manager change two things at once (favouritism, and the loss of a guaranteed performance rule), so only the disfavoured-versus-favoured difference (−0.27 SD, 95% CI [−0.49, −0.06]) isolates being disfavoured. The belief pathway is an association on a measured, unmanipulated variable that a modest hypothetical confounder could account for, so causal mediation cannot be tested. The manager vignette had no comparison arm and no follow-up decisions, so it cannot show that the effort gap feeds back into managers' judgements.

**Against §1.2 of `rubrics/style_and_editorial.md`.** The abstract opens with the question, says who was compared and what happened, states translation and partial manager coverage plainly, carries one magnitude with its unit and reference group, and ends on the inference and its limits. At 210 rendered words it is inside the 160–210 target. I could state the finding and each of the three limits, with its reason, without the body.

**M1, checked in the revised text.** The abstract now ends: "…and a modest hypothetical confounder could account for the association, leaving causal mediation untestable. Lacking a comparison arm or follow-up decisions, the manager vignette cannot test a self-fulfilling prophecy." Each untestable claim has its own reason and its own study, matching §4.2 and §4.4. The micro-fix diff (`ebcac19` → `7385cfa`) touches only these two sentences of `manuscript/manuscript.qmd`; both inline-bound values and every other sentence are unchanged.

## 2. Blocking item

### R1 · `manuscript/supplement.qmd` line 338 — Section F, second sentence, against Table S21 (p. S18)

- **Quote.** "Stages completed through final editorial polish (6E) are marked completed; the downstream diff-scoped final gate (6F), cold clean-room replay (7), and human sign-off are listed transparently as scheduled rather than completed work."
- **What the table shows.** Table S21, row `6F`: stage status "Completed". Only row `7` reads "Scheduled (downstream)".
- **How it arose.** Table S21 takes each Stage 6 status from whether that substage's artefact exists (`tbl_s_models_status()` in `manuscript/report_helpers.R`; the artefact for `6F` is this file). The post-6E render predated this file, so the row read "Scheduled (downstream)" and agreed with the sentence. The micro-fix re-render found the first gate report on disk and switched the row to "Completed". The sentence is hand-written and still names `6F` as scheduled. Step 6E introduced the stage names when it replaced 6C's state-neutral wording ("…that have not yet run are listed transparently as scheduled").
- **Why it matters.** The sentence and the table it introduces contradict each other on the same page, in the section that discloses which AI roles have finished (rubric §2.1(7): assigned versus completed roles). Once this gate passes, the table is right and the sentence is wrong. The same contradiction will appear for stage `7` at any later render.
- **Fix goal.** Make the sentence true of Table S21 in every pipeline state: describe the rule (recorded stages are marked completed; stages not yet run are scheduled; human sign-off is pending) without hard-coding which stages are in which state. One illustrative wording: "Stages with recorded outputs are marked completed; stages that have not yet run, and human sign-off, are listed as scheduled or pending rather than completed work."
- **Guardrails.** Change this sentence only. Table S21, its note, the helper, and the main-text CRediT statement stay as they are. Human sign-off stays pending. Re-render all six outputs and re-extract `review/editorial/supplement.txt`; the diff should show this sentence and nothing else.

## 3. Protected Distinctions in the current text

Each entry was checked in the rendered text at its canonical home, not only in the audit table of `round2_disposition.md`.

| `#k` | Home | Status | Evidence in the current text |
|---|---|---|---|
| #1 | Abstract, §5 | Intact | (a) "Comparing disfavoured against favoured workers holds discretion constant and still shows lower effort"; §5 para 2 matches. (b) "Separately, participants with management experience told one group worked 12% harder than the other". (c) "excluded workers". The single magnitude matches Table 2 (−0.27 [−0.49, −0.06]) |
| #2 | Abstract, §4.2, §5 | Intact | Associations "survived"/"persisted"; the confounder is "modest hypothetical" in the Abstract and ρ* = 0.16 is a "modest hypothetical residual correlation" under a linear single-mediator model in §4.2 and §5. "Could account for the association" does not say any adjustment removed it |
| #3 | §2.1 | Intact | Promised rules against actual full-bonus payment (pp. 1896–1897); Study 6 sample, randomised colour, 1–7 items (six, six, three), −3 to +3 recoding matching the release |
| #4 | §2.3, Statements, Supplement E | Intact | §2.3: paper-only remit, partial run, both breaches, quarantine, "no call ever reached raw worker outcomes". Counts (682, 46, 11, ten plus one) and stage IDs are in Supplement E, p. S15 |
| #5 | §2.3, Table 3 | Intact | "No robustness check was registered or run for Study 6"; four means 1.08–1.69 kept apart from warmth 0.43 [0.26, 0.59]; Table 3 title and note repeat it |
| #6 | §2.3, Supplement C | Intact | "Three verification layers stay strictly separate"; tolerances and draw cutoffs (4,950/5,000; 19,800/20,000; none for `T1-06`) are in Supplement C, p. S10 |
| #7 | §3 | Intact | Torka et al. (2026) Tables 6–7 credited; centred means 1.08–1.69 against uncentred 5.42 and 5.69 in Supplementary Table 25 |
| #8 | §3 | Intact | 1,184 / 102 and 1,042 / 101 and 1,041; "the Figure 2 caption convention stays unresolved" |
| #9 | §3, Supplement B | Intact | Four categories kept apart in plain words, plus "No third-party package defect"; commands and line numbers 232, 241, 233, 242, 303, 304 remain in Supplement B |
| #10 | Supplement D, §3 | Intact | Partition 6 + 2 + 5 + 40 = 53 across `K18`, `K8`, `K22` and the mediation and effort classes, separate from print discrepancies; §3 summary names all four blocks |
| #11 | §4.1, Figure 2 | Intact | (a) benchmark met, intervals exclude zero, "do not rule out effects less than half as large", bound −0.01; (b) 51.2%, 49.9%, 49.9%, also printed in Figure 2; (c) −0.33 against −0.30; (d) credits on pp. 1893, 1896 and Torka Table 10; (e) Fisher *p* = .124 with the caveat; (f) Supplementary Table 20 rationale unverified without dismissing other grounds (see suggestion 2) |
| #12 | §4.2, Figure 1 note | Intact | (a) mixed outcome; (b) both TNIEs more negative and excluding zero, PNIE [−0.19, 0.01] and [−0.25, 0.01]; (c) *F*(2, 933) = 1.03, *p* = .357 on all 939; (d) endpoint reduction, clustering and incomplete profiles kept apart (32.5 above 25); (e) +0.4 pp [−2.0, 2.9]; (f) 0.0011 |
| #13 | §4.2, §5 | Intact | (a) direct −0.21 and indirect −0.05 [−0.08, −0.02]; (b) −33.5 pp [−234.3, −0.2], 0.42% against 2.5%; (c) both Fieller intervals overlap 50%; (d) stress never measured |
| #14 | §4.3, §5 | Intact | (a) "for Studies 4 and 5 only", pooled *n* = 844; (b) *r* = .91 and SI §4; (c) widths about 0.33 SD, "slightly smaller point estimates", raw-attempt intervals already spanning zero; (d) accuracy caveat and Study 3 |
| #15 | §4.4, Table 3 | Intact | 119 recruited, 107 analysed, deposit of 107 aligned records, printed-precision reproduction including "promote or award a bonus", three untestable design limits |
| #16 | §5 | Intact | "Without a category-neutral discretionary arm, the data cannot test…", against the gap that "holds discretion constant" |
| #17 | §5.1, §3, Supplement D | Intact | Eight planned checks; "one retrospective diagnostic" covers both Study 4 anomalies; Table S16 note says no ticket alters a rating |
| #18 | Tables 2–3, Supplement B–D | Intact | Table 2: pooled and pairwise *n* (701, 696, 685), mapped *d* with no *p* against observed *A*, untransformed attempts comparator, † on `T1-05`, `T1-06`, `T1-08`, *z* against *t*(935). Study 6 direction key sits in the Table 3 note. Table S9 keeps `Trans. vs. recode`; Table S12 keeps four samples; `T2-02` percentage-excess definition and the Poisson-versus-NB2 divergence are present |

No distinction was inverted or blurred, and none was pushed back into the Abstract or Methods: the abstract carries one effect size, and §2.3 carries no tolerances or audit counts.

## 4. Diff regressions and mechanical breaks

- **Numbers.** Every numeric token in the current supplement also appears in the post-6C supplement. In the main text the only new values are the six interval limits for the three single-item rows of Table 3, which match the printed and translated values in Table S9, and reformatted *p* values (.124, .036). Values that left the main text remain in Supplement B–E, Tables S14–S15 or Figure 2, with one exception noted in suggestion 2.
- **Table 2.** All 38 estimate cells are identical to the post-6C table and match `results/tier1/T1-01.json`–`T1-08.json`, row label by row label. The mediation rows now list disadvantaged before advantaged, and labels moved with their values (`T1-02`: −0.21 disadvantaged, −0.19 advantaged; `T1-05`: −0.22 and −0.19; `T1-06`: −0.19 and −0.14). The three Study 6 rows moved unchanged to Table 3.
- **Abstract against tables and body.** No contradiction. −0.27 [−0.49, −0.06] is the Knapp–Hartung row of Table 2; "107 retained managers" and "twelve excluded" match §2.2 and §4.4; the two closing limits match §4.2 and §4.4.
- **6D HARD fixes, checked in the text.** S01: plain design description, one magnitude on the within-discretion comparison, one set of labels, no check names, and each limit tied to its study. S02: §2.3 keeps the three decision-relevant statements and the yardstick. S03: §2.2 retitled; the three freshly standardised checks explained in words. S04: both indirect-effect definitions explained and weighed together. S05: Table 2 landscape with one quantity per column; Study 6 in its own Table 3. S06: §4.3 heading and §5 agree with the body on registration scope.
- **Syntax and exhibits.** No leaked inline code, unresolved citation or cross-reference, or stray markup in the PDF text; the only bracketed placeholders are the five required human sign-off fields. Tables 1–3, Figures 1–2 and Tables S1–S22 are numbered and titled. `manuscript/figures/` holds one file, which is referenced. R1 is the only text-against-exhibit contradiction.
- **Audits.** `results/prose_audit.json` passes with no hard or soft findings (4,587 source main words, 210 rendered abstract words, no uncaptioned supplement table). `results/verdicts.json` is unchanged since Step 4B: C1–C3 Qualified and C4 Untested, matching Table S4, and no formal rating word is used as a rating in the main prose. `results/render_receipt.json` hashes match all six rendered files, with 1,009 numeric tokens in both HTML and DOCX.

## 5. Visual sanity of changed pages

Against the post-6C render, 30 of 32 pages changed (all but pp. S6 and S7). Against the post-6E render, only p. 1 (Abstract) and p. S18 (Table S21) changed. The separate `manuscript.pdf` and `supplement.pdf` match the combined file page for page in text, so I rasterised the combined file and inspected all 30 pages.

- Nothing is clipped, overprinted or broken across a page.
- p. 1: the two extra abstract words did not move the Introduction or any later page break.
- Table 1 (p. 4) and Table 3 (p. 10) sit whole with their notes. Table 2 (p. 8) fits one landscape page with one line per row. The white space at the foot of pp. 3 and 5 comes from keeping Table 1 and Figure 1 unbroken.
- Figure 2 (p. 7) shows all weights and intervals without overlap. Figure 1 (p. 6) legend labels match its note.
- Table S9 (pp. S8–S9) in compact portrait is dense but legible, with its note attached. Tables S10–S15 (pp. S11–S13) and S16–S22 are clean. ρ* and the Supplement C formulas render as mathematics.

## 6. Non-blocking suggestions

1. §2.3 says "Two primary checks" and Figure 1 says "registered primary alternatives", while Table 1 labels the same two checks "Core" and its note says "Core checks govern…". "Primary" is also used two sentences later for the verification layer. One term for `T1-01` and `T1-02` across text, table and figure would help.
2. #11(f) keeps its distinction, but the script locator that 6C gave in §4.1 (released code lines 320–348) now appears nowhere in the manuscript or supplement. Supplement Section B already lists the other script line numbers and could hold it.
3. Figure 1 note: "distinct from the translated KHB helper in Supplement Section C" reads as though the helper lives in Section C; Supplement Section A places it in Section B, and Section C explains the difference.

## 7. Record

- **Inspected.** `git diff 891d4b0 7385cfa` and `git diff ebcac19 7385cfa` for `manuscript/manuscript.qmd`, `manuscript/supplement.qmd` and `manuscript/report_helpers.R`; text snapshots at `3a17f91` (post-6C), `560163b` (post-6E) and `1b6fb43` (current); `review/editorial/round2_editorial.md`, `round2_disposition.md` (including the post-6F micro-fix row), `round1_disposition.md`; `results/prose_audit.json`, `results/verdicts.json`, `results/render_receipt.json`, `results/tier1/T1-01.json`–`T1-08.json`; the three rendered PDFs.
- **Rasters.** Changed pages were rasterised to a temporary directory under `/tmp` and the PNGs removed.
- **Not changed.** No manuscript, supplement, analysis or results file.

GATE: MICRO-FIX (1 items)
